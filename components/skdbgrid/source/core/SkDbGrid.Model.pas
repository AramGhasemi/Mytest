unit SkDbGrid.Model;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Generics.Collections,
  Data.DB,
  SkDbGrid.Types,
  SkDbGrid.Columns,
  SkDbGrid.DataLink;

type
  // Simple view model to aggregate dataset + columns + options
  TSkDbGridModel = class(TPersistent)
  private
    FDataLink: TSkDbGridDataLink;
    FDataSource: TDataSource;
    FColumns: TSkDbGridColumns;
    FOptions: TSkDbGridOptions;
    FStyle: TSkDbGridStyle;
    FRowHeight: Single;
    FHeaderHeight: Single;
    FOnChange: TNotifyEvent;
    FTopRecNo: Integer;
    FSelectedRecNo: Integer;
    procedure SetDataSource(const Value: TDataSource);
    procedure SetColumns(const Value: TSkDbGridColumns);
    procedure SetOptions(const Value: TSkDbGridOptions);
    procedure SetStyle(const Value: TSkDbGridStyle);
    procedure DataChanged(Sender: TObject);
    procedure LayoutChanged(Sender: TObject);
    procedure ActiveChanged(Sender: TObject);
    procedure ClampTopRecNo;
  protected
    procedure AssignTo(Dest: TPersistent); override;
    procedure DoChange;
  public
    constructor Create(AOwner: TPersistent);
    destructor Destroy; override;
    function IsActive: Boolean;
    function RowCountEstimate(AvailableHeight: Single): Integer;
    function VisibleColumns: TArray<TSkDbGridColumn>;
    property DataLink: TSkDbGridDataLink read FDataLink;
    procedure ScrollBy(const Delta: Integer);
    procedure SelectRowAtVisibleIndex(const VisibleIndex: Integer);
    procedure AutoFitColumnWidths(const TotalClientWidth: Single);
    property TopRecNo: Integer read FTopRecNo write FTopRecNo;
    property SelectedRecNo: Integer read FSelectedRecNo write FSelectedRecNo;
  published
    property DataSource: TDataSource read FDataSource write SetDataSource;
    property Columns: TSkDbGridColumns read FColumns write SetColumns;
    property Options: TSkDbGridOptions read FOptions write SetOptions;
    property Style: TSkDbGridStyle read FStyle write SetStyle;
    property RowHeight: Single read FRowHeight write FRowHeight;
    property HeaderHeight: Single read FHeaderHeight write FHeaderHeight;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

implementation

{ TSkDbGridModel }

procedure TSkDbGridModel.ActiveChanged(Sender: TObject);
begin
  DoChange;
end;

procedure TSkDbGridModel.AssignTo(Dest: TPersistent);
begin
  if Dest is TSkDbGridModel then
  begin
    TSkDbGridModel(Dest).FOptions := FOptions;
    TSkDbGridModel(Dest).FRowHeight := FRowHeight;
    TSkDbGridModel(Dest).FHeaderHeight := FHeaderHeight;
    TSkDbGridModel(Dest).FColumns.Assign(FColumns);
    TSkDbGridModel(Dest).FStyle.Assign(FStyle);
    TSkDbGridModel(Dest).DoChange;
  end
  else
    inherited;
end;

constructor TSkDbGridModel.Create(AOwner: TPersistent);
begin
  inherited Create;
  FColumns := TSkDbGridColumns.Create(AOwner);
  FStyle := TSkDbGridStyle.Create;
  FDataLink := TSkDbGridDataLink.Create;
  FDataLink.OnActiveChanged := ActiveChanged;
  FDataLink.OnDataChanged := DataChanged;
  FDataLink.OnLayoutChanged := LayoutChanged;
  FRowHeight := 24;
  FHeaderHeight := 28;
  FOptions := [goHeader, goVertLines, goHorzLines, goAutoFitColumns, goAlternatingRowColors, goGridLinesSkiaAA];
  FTopRecNo := 1;
  FSelectedRecNo := 1;
end;

destructor TSkDbGridModel.Destroy;
begin
  FColumns.Free;
  FStyle.Free;
  FDataLink.Free;
  inherited;
end;

procedure TSkDbGridModel.DataChanged(Sender: TObject);
begin
  ClampTopRecNo;
  DoChange;
end;

procedure TSkDbGridModel.DoChange;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function TSkDbGridModel.IsActive: Boolean;
begin
  Result := Assigned(FDataLink.DataSet) and FDataLink.Active;
end;

procedure TSkDbGridModel.LayoutChanged(Sender: TObject);
begin
  if Assigned(FDataLink.DataSet) then
    FColumns.SyncFromDataSet(FDataLink.DataSet);
  ClampTopRecNo;
  DoChange;
end;

function TSkDbGridModel.RowCountEstimate(AvailableHeight: Single): Integer;
begin
  if FRowHeight > 0 then
    Result := Max(0, Trunc((AvailableHeight - FHeaderHeight) / FRowHeight))
  else
    Result := 0;
end;

procedure TSkDbGridModel.SetColumns(const Value: TSkDbGridColumns);
begin
  FColumns.Assign(Value);
  DoChange;
end;

procedure TSkDbGridModel.SetDataSource(const Value: TDataSource);
begin
  FDataSource := Value;
  FDataLink.DataSource := Value;
  FTopRecNo := 1;
  FSelectedRecNo := 1;
  LayoutChanged(Self);
end;

procedure TSkDbGridModel.SetOptions(const Value: TSkDbGridOptions);
begin
  FOptions := Value;
  DoChange;
end;

procedure TSkDbGridModel.SetStyle(const Value: TSkDbGridStyle);
begin
  FStyle.Assign(Value);
end;

function TSkDbGridModel.VisibleColumns: TArray<TSkDbGridColumn>;
var
  i: Integer;
  List: TList<TSkDbGridColumn>;
begin
  List := TList<TSkDbGridColumn>.Create;
  try
    for i := 0 to FColumns.Count - 1 do
      if FColumns[i].Visible then
        List.Add(FColumns[i]);
    Result := List.ToArray;
  finally
    List.Free;
  end;
end;

procedure TSkDbGridModel.ClampTopRecNo;
var
  DS: TDataSet;
  MaxTop: Integer;
begin
  DS := FDataLink.DataSet;
  if (DS = nil) or (not DS.Active) then
  begin
    FTopRecNo := 1;
    FSelectedRecNo := 1;
    Exit;
  end;
  if DS.RecordCount > 0 then
  begin
    if FTopRecNo < 1 then
      FTopRecNo := 1
    else if FTopRecNo > DS.RecordCount then
      FTopRecNo := DS.RecordCount;

    if FSelectedRecNo < 1 then
      FSelectedRecNo := 1
    else if FSelectedRecNo > DS.RecordCount then
      FSelectedRecNo := DS.RecordCount;

    MaxTop := DS.RecordCount; // refined by view later
    if FTopRecNo > MaxTop then
      FTopRecNo := MaxTop;
  end
  else
  begin
    FTopRecNo := 1;
    FSelectedRecNo := 1;
  end;
end;

procedure TSkDbGridModel.ScrollBy(const Delta: Integer);
begin
  FTopRecNo := FTopRecNo + Delta;
  ClampTopRecNo;
  DoChange;
end;

procedure TSkDbGridModel.SelectRowAtVisibleIndex(const VisibleIndex: Integer);
begin
  FSelectedRecNo := FTopRecNo + VisibleIndex;
  ClampTopRecNo;
  DoChange;
end;

procedure TSkDbGridModel.AutoFitColumnWidths(const TotalClientWidth: Single);
var
  Visible: TArray<TSkDbGridColumn>;
  Sum: Single;
  Col: TSkDbGridColumn;
begin
  if not (goAutoFitColumns in FOptions) then
    Exit;
  Visible := VisibleColumns;
  if Length(Visible) = 0 then Exit;
  Sum := 0;
  for Col in Visible do
    Sum := Sum + Max(1, Col.Width);
  if Sum <= 0 then Exit;
  for Col in Visible do
    Col.Width := Round((Col.Width / Sum) * TotalClientWidth);
  DoChange;
end;

end.
