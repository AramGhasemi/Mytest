unit SkVclDbGrid;

{$SCOPEDENUMS ON}

interface

uses
  System.Classes,
  System.Types,
  System.UITypes,
  Winapi.Windows,
  Vcl.Controls,
  Vcl.Graphics,
  Data.DB,
  System.SysUtils,
  Vcl.ExtCtrls,
  Skia.Vcl,
  Skia,
  SkDbGrid.Types,
  SkDbGrid.Columns,
  SkDbGrid.DataLink,
  SkDbGrid.Model,
  SkDbGrid.Renderer;

type
  TSkVclDbGrid = class(TCustomControl)
  private
    FPaintBox: TSkPaintBox;
    FModel: TSkDbGridModel;
    FRenderer: TSkDbGridRenderer;
    procedure PaintBoxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    function DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    function DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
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
  TVclCanvasProvider = class(TInterfacedObject, ICanvasProvider)
  private
    FCanvas: ISkCanvas;
  public
    constructor Create(const ACanvas: ISkCanvas);
    function CreateCanvas(const AClipRect: TRectF): ISkCanvas;
    function CreatePaint: ISkPaint;
    function CreateFont(const ASize: Single): ISkFont;
    function CanvasScale: Single;
  end;

{ TVclCanvasProvider }

function TVclCanvasProvider.CanvasScale: Single;
begin
  Result := 1.0;
end;

constructor TVclCanvasProvider.Create(const ACanvas: ISkCanvas);
begin
  inherited Create;
  FCanvas := ACanvas;
end;

function TVclCanvasProvider.CreateCanvas(const AClipRect: TRectF): ISkCanvas;
begin
  Result := FCanvas;
end;

function TVclCanvasProvider.CreateFont(const ASize: Single): ISkFont;
var
  Typeface: ISkTypeface;
begin
  Typeface := TSkTypeface.MakeDefault;
  Result := TSkFont.Create(Typeface, ASize);
end;

function TVclCanvasProvider.CreatePaint: ISkPaint;
begin
  Result := TSkPaint.Create;
  Result.AntiAlias := True;
end;

{ TSkVclDbGrid }

constructor TSkVclDbGrid.Create(AOwner: TComponent);
begin
  inherited;
  Width := 400;
  Height := 200;
  TabStop := True;

  FModel := TSkDbGridModel.Create(Self);
  FModel.OnChange := InvalidateModel;
  FRenderer := TSkDbGridRenderer.Create(FModel);

  FPaintBox := TSkPaintBox.Create(Self);
  FPaintBox.Parent := Self;
  FPaintBox.Align := alClient;
  FPaintBox.OnDraw := PaintBoxDraw;
  FPaintBox.OnMouseDown := PaintBoxMouseDown;
end;

destructor TSkVclDbGrid.Destroy;
begin
  FRenderer.Free;
  FModel.Free;
  inherited;
end;

function TSkVclDbGrid.GetColumns: TSkDbGridColumns;
begin
  Result := FModel.Columns;
end;

function TSkVclDbGrid.GetDataSource: TDataSource;
begin
  Result := FModel.DataSource;
end;

function TSkVclDbGrid.GetHeaderHeight: Single;
begin
  Result := FModel.HeaderHeight;
end;

function TSkVclDbGrid.GetOptions: TSkDbGridOptions;
begin
  Result := FModel.Options;
end;

function TSkVclDbGrid.GetRowHeight: Single;
begin
  Result := FModel.RowHeight;
end;

function TSkVclDbGrid.GetStyle: TSkDbGridStyle;
begin
  Result := FModel.Style;
end;

procedure TSkVclDbGrid.InvalidateModel(Sender: TObject);
begin
  FPaintBox.Redraw;
end;

procedure TSkVclDbGrid.PaintBoxDraw(ASender: TObject; const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  Provider: ICanvasProvider;
begin
  Provider := TVclCanvasProvider.Create(ACanvas);
  FRenderer.Paint(Provider, ADest);
end;

procedure TSkVclDbGrid.Resize;
begin
  inherited;
  FPaintBox.Redraw;
end;

procedure TSkVclDbGrid.SetColumns(const Value: TSkDbGridColumns);
begin
  FModel.Columns := Value;
end;

procedure TSkVclDbGrid.SetDataSource(const Value: TDataSource);
begin
  FModel.DataSource := Value;
end;

procedure TSkVclDbGrid.SetHeaderHeight(const Value: Single);
begin
  FModel.HeaderHeight := Value;
  FPaintBox.Redraw;
end;

procedure TSkVclDbGrid.SetOptions(const Value: TSkDbGridOptions);
begin
  FModel.Options := Value;
end;

procedure TSkVclDbGrid.SetRowHeight(const Value: Single);
begin
  FModel.RowHeight := Value;
  FPaintBox.Redraw;
end;

procedure TSkVclDbGrid.SetStyle(const Value: TSkDbGridStyle);
begin
  FModel.Style := Value;
end;

procedure TSkVclDbGrid.PaintBoxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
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

function TSkVclDbGrid.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  DeltaRows: Integer;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  DeltaRows := -Sign(WheelDelta);
  if DeltaRows <> 0 then
  begin
    FModel.ScrollBy(DeltaRows);
    Result := True;
  end;
end;

function TSkVclDbGrid.DoMouseWheelDown(Shift: TShiftState; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheelDown(Shift, MousePos);
  FModel.ScrollBy(1);
  Result := True;
end;

function TSkVclDbGrid.DoMouseWheelUp(Shift: TShiftState; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheelUp(Shift, MousePos);
  FModel.ScrollBy(-1);
  Result := True;
end;

procedure TSkVclDbGrid.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  case Key of
    VK_UP: FModel.ScrollBy(-1);
    VK_DOWN: FModel.ScrollBy(1);
    VK_PRIOR: FModel.ScrollBy(-10);
    VK_NEXT: FModel.ScrollBy(10);
    VK_HOME: FModel.TopRecNo := 1;
  end;
end;

end.
