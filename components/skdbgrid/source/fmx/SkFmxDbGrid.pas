unit SkFmxDbGrid;

{$SCOPEDENUMS ON}

interface

uses
  System.Classes,
  System.Types,
  System.UITypes,
  System.SysUtils,
  FMX.Types,
  FMX.Controls,
  Data.DB,
  Skia.FMX,
  Skia,
  FMX.Platform,
  SkDbGrid.Types,
  SkDbGrid.Columns,
  SkDbGrid.DataLink,
  SkDbGrid.Model,
  SkDbGrid.Renderer;

type
  TSkFmxDbGrid = class(TControl)
  private
    FPaintBox: TSkPaintBox;
    FModel: TSkDbGridModel;
    FRenderer: TSkDbGridRenderer;
    procedure PaintBoxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    procedure DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean); override;
    procedure KeyDown(var Key: Word; var KeyChar: Char; Shift: TShiftState); override;
    procedure PaintBoxDraw(ASender: TObject; const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
    procedure InvalidateModel(Sender: TObject);
    function GetDataSource: TDataSource;
    procedure SetDataSource(const Value: TDataSource);
    function GetColumns: TSkDbGridColumns;
    procedure SetColumns(const Value: TSkDbGridColumns);
    function GetOptions: TSkDbGridOptions;
    procedure SetOptions(const Value: TSkDbGridOptions);
    function GetStyle: TSkDbGridStyle;
    procedure SetStyle(const Value: TSkDbGridStyle);
    function GetRowHeight: Single;
    procedure SetRowHeight(const Value: Single);
    function GetHeaderHeight: Single;
    procedure SetHeaderHeight(const Value: Single);
  protected
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property Columns: TSkDbGridColumns read GetColumns write SetColumns;
    property Options: TSkDbGridOptions read GetOptions write SetOptions;
    property Style: TSkDbGridStyle read GetStyle write SetStyle;
    property RowHeight: Single read GetRowHeight write SetRowHeight;
    property HeaderHeight: Single read GetHeaderHeight write SetHeaderHeight;
  end;

implementation

type
  TFmxCanvasProvider = class(TInterfacedObject, ICanvasProvider)
  private
    FCanvas: ISkCanvas;
    FScale: Single;
  public
    constructor Create(const ACanvas: ISkCanvas; const AScale: Single);
    function CreateCanvas(const AClipRect: TRectF): ISkCanvas;
    function CreatePaint: ISkPaint;
    function CreateFont(const ASize: Single): ISkFont;
    function CanvasScale: Single;
  end;

{ TFmxCanvasProvider }

function TFmxCanvasProvider.CanvasScale: Single;
begin
  Result := FScale;
end;

constructor TFmxCanvasProvider.Create(const ACanvas: ISkCanvas; const AScale: Single);
begin
  inherited Create;
  FCanvas := ACanvas;
  FScale := AScale;
end;

function TFmxCanvasProvider.CreateCanvas(const AClipRect: TRectF): ISkCanvas;
begin
  Result := FCanvas;
end;

function TFmxCanvasProvider.CreateFont(const ASize: Single): ISkFont;
var
  Typeface: ISkTypeface;
begin
  Typeface := TSkTypeface.MakeDefault;
  Result := TSkFont.Create(Typeface, ASize);
end;

function TFmxCanvasProvider.CreatePaint: ISkPaint;
begin
  Result := TSkPaint.Create;
  Result.AntiAlias := True;
end;

{ TSkFmxDbGrid }

constructor TSkFmxDbGrid.Create(AOwner: TComponent);
begin
  inherited;
  Width := 400;
  Height := 200;

  CanFocus := True;
  HitTest := True;

  FModel := TSkDbGridModel.Create(Self);
  FModel.OnChange := InvalidateModel;
  FRenderer := TSkDbGridRenderer.Create(FModel);

  FPaintBox := TSkPaintBox.Create(Self);
  FPaintBox.Parent := Self;
  FPaintBox.Align := TAlignLayout.Client;
  FPaintBox.OnDraw := PaintBoxDraw;
  FPaintBox.OnMouseDown := PaintBoxMouseDown;
end;

destructor TSkFmxDbGrid.Destroy;
begin
  FRenderer.Free;
  FModel.Free;
  inherited;
end;

function TSkFmxDbGrid.GetColumns: TSkDbGridColumns;
begin
  Result := FModel.Columns;
end;

function TSkFmxDbGrid.GetDataSource: TDataSource;
begin
  Result := FModel.DataSource;
end;

function TSkFmxDbGrid.GetHeaderHeight: Single;
begin
  Result := FModel.HeaderHeight;
end;

function TSkFmxDbGrid.GetOptions: TSkDbGridOptions;
begin
  Result := FModel.Options;
end;

function TSkFmxDbGrid.GetRowHeight: Single;
begin
  Result := FModel.RowHeight;
end;

function TSkFmxDbGrid.GetStyle: TSkDbGridStyle;
begin
  Result := FModel.Style;
end;

procedure TSkFmxDbGrid.InvalidateModel(Sender: TObject);
begin
  FPaintBox.Redraw;
end;

procedure TSkFmxDbGrid.PaintBoxDraw(ASender: TObject; const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  Provider: ICanvasProvider;
  Scale: Single;
  ScreenSvc: IFMXScreenService;
begin
  Scale := 1.0;
  if TPlatformServices.Current.SupportsPlatformService(IFMXScreenService, ScreenSvc) then
    Scale := ScreenSvc.GetScreenScale;
  Provider := TFmxCanvasProvider.Create(ACanvas, Scale);
  FRenderer.Paint(Provider, ADest);
end;

procedure TSkFmxDbGrid.Resize;
begin
  inherited;
  FPaintBox.Redraw;
end;

procedure TSkFmxDbGrid.SetColumns(const Value: TSkDbGridColumns);
begin
  FModel.Columns := Value;
end;

procedure TSkFmxDbGrid.SetDataSource(const Value: TDataSource);
begin
  FModel.DataSource := Value;
end;

procedure TSkFmxDbGrid.SetHeaderHeight(const Value: Single);
begin
  FModel.HeaderHeight := Value;
  FPaintBox.Redraw;
end;

procedure TSkFmxDbGrid.SetOptions(const Value: TSkDbGridOptions);
begin
  FModel.Options := Value;
end;

procedure TSkFmxDbGrid.SetRowHeight(const Value: Single);
begin
  FModel.RowHeight := Value;
  FPaintBox.Redraw;
end;

procedure TSkFmxDbGrid.SetStyle(const Value: TSkDbGridStyle);
begin
  FModel.Style := Value;
end;

procedure TSkFmxDbGrid.PaintBoxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  LocalY: Single;
  RowIndex: Integer;
begin
  LocalY := Y;
  if LocalY < FModel.HeaderHeight then
    Exit;
  RowIndex := Trunc((LocalY - FModel.HeaderHeight) / FModel.RowHeight);
  if RowIndex >= 0 then
    FModel.SelectRowAtVisibleIndex(RowIndex);
end;

procedure TSkFmxDbGrid.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean);
var
  DeltaRows: Integer;
begin
  inherited;
  DeltaRows := -Sign(WheelDelta);
  if DeltaRows <> 0 then
  begin
    FModel.ScrollBy(DeltaRows);
    Handled := True;
  end;
end;

procedure TSkFmxDbGrid.KeyDown(var Key: Word; var KeyChar: Char; Shift: TShiftState);
begin
  inherited;
  case Key of
    vkUp: FModel.ScrollBy(-1);
    vkDown: FModel.ScrollBy(1);
    vkPrior: FModel.ScrollBy(-10);
    vkNext: FModel.ScrollBy(10);
    vkHome: FModel.TopRecNo := 1;
  end;
end;

end.
