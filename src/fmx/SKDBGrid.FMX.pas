unit SKDBGrid.FMX;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Types,
  System.UITypes,
  Skia,
  FMX.Types,
  FMX.Controls,
  Data.DB,
  Skia.FMX,
  SKDBGrid.Types,
  SKDBGrid.DataLink;

type
  TSkDBGridFMX = class(TControl)
  private
    FPaintBox: TSkPaintBox;
    FDataLink: TSkDBGridLink;
    FColumns: TSkDBGridColumns;
    FStyle: TSkDBGridStyle;
    FAlternatingRows: Boolean;
    procedure PaintBoxDraw(Sender: TObject; const Canvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
    procedure DataActiveChanged;
    procedure DataLayoutChanged;
    procedure DataChanged;
    procedure DataScrolled;
    procedure EnsureDefaultStyle;
    procedure EnsureDefaultColumns;
    procedure SetDataSource(const Value: TDataSource);
    function GetDataSource: TDataSource;
    procedure SetColumns(const Value: TSkDBGridColumns);
    procedure SetAlternatingRows(const Value: Boolean);
    procedure InvalidateGrid;
    procedure MoveSelectionBy(Offset: Integer);
    procedure HandleMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean);
  protected
    procedure DoKeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Align;
    property Anchors;
    property HitTest default True;
    property CanFocus default True;
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property Columns: TSkDBGridColumns read FColumns write SetColumns;
    property AlternatingRows: Boolean read FAlternatingRows write SetAlternatingRows default True;
    property Width;
    property Height;
    property Position;
  end;

implementation

{ TSkDBGridFMX }

constructor TSkDBGridFMX.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 400;
  Height := 240;
  HitTest := True;
  CanFocus := True;

  FAlternatingRows := True;
  FStyle.InitDefaults;

  FColumns := TSkDBGridColumns.Create(Self);

  FDataLink := TSkDBGridLink.Create;
  FDataLink.OnActiveChanged := DataActiveChanged;
  FDataLink.OnLayoutChanged := DataLayoutChanged;
  FDataLink.OnDataChanged := DataChanged;
  FDataLink.OnScrolled := DataScrolled;

  FPaintBox := TSkPaintBox.Create(Self);
  FPaintBox.Align := TAlignLayout.Contents;
  FPaintBox.OnDraw := PaintBoxDraw;
  FPaintBox.OnMouseWheel := HandleMouseWheel;
  AddObject(FPaintBox);
end;

destructor TSkDBGridFMX.Destroy;
begin
  FColumns.Free;
  FDataLink.Free;
  inherited;
end;

procedure TSkDBGridFMX.DataActiveChanged;
begin
  EnsureDefaultColumns;
  InvalidateGrid;
end;

procedure TSkDBGridFMX.DataChanged;
begin
  InvalidateGrid;
end;

procedure TSkDBGridFMX.DataLayoutChanged;
begin
  EnsureDefaultColumns;
  InvalidateGrid;
end;

procedure TSkDBGridFMX.DataScrolled;
begin
  InvalidateGrid;
end;

procedure TSkDBGridFMX.DoKeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
const
  VK_UP = $26;
  VK_DOWN = $28;
  VK_PRIOR = $21;
  VK_NEXT = $22;
begin
  inherited;
  case Key of
    VK_UP: MoveSelectionBy(-1);
    VK_DOWN: MoveSelectionBy(1);
    VK_PRIOR: MoveSelectionBy(-10);
    VK_NEXT: MoveSelectionBy(10);
  end;
end;

procedure TSkDBGridFMX.EnsureDefaultColumns;
var
  I: Integer;
  Col: TSkDBGridColumn;
  DS: TDataSet;
begin
  DS := FDataLink.DataSet;
  if (FColumns.Count = 0) and (DS <> nil) and DS.Active then
  begin
    FColumns.BeginUpdate;
    try
      FColumns.Clear;
      for I := 0 to DS.Fields.Count - 1 do
      begin
        Col := FColumns.Add;
        Col.FieldName := DS.Fields[I].FieldName;
        if DS.Fields[I].DisplayLabel <> '' then
          Col.Title := DS.Fields[I].DisplayLabel
        else
          Col.Title := DS.Fields[I].FieldName;
        Col.Width := 120;
      end;
    finally
      FColumns.EndUpdate;
    end;
  end;
end;

procedure TSkDBGridFMX.EnsureDefaultStyle;
begin
  if FStyle.RowHeight <= 0 then
    FStyle.InitDefaults;
end;

function TSkDBGridFMX.GetDataSource: TDataSource;
begin
  Result := FDataLink.DataSource;
end;

procedure TSkDBGridFMX.HandleMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean);
var
  Steps: Integer;
begin
  Steps := WheelDelta div 120;
  if Steps <> 0 then
  begin
    MoveSelectionBy(-Steps);
    Handled := True;
  end;
end;

procedure TSkDBGridFMX.InvalidateGrid;
begin
  if Assigned(FPaintBox) then
    FPaintBox.Redraw;
end;

procedure TSkDBGridFMX.MoveSelectionBy(Offset: Integer);
var
  I: Integer;
  DS: TDataSet;
begin
  DS := FDataLink.DataSet;
  if (DS = nil) or not DS.Active or (Offset = 0) then Exit;

  FDataLink.DisableEnableControlsSafely(True);
  try
    if Offset > 0 then
      for I := 1 to Offset do
      begin
        if DS.EOF then Break;
        DS.Next;
      end
    else
      for I := -1 downto Offset do
      begin
        if DS.BOF then Break;
        DS.Prior;
      end;
  finally
    FDataLink.DisableEnableControlsSafely(False);
  end;
end;

procedure TSkDBGridFMX.PaintBoxDraw(Sender: TObject; const Canvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  Paint: ISkPaint;
  Font: ISkFont;
  HeadersHeight, RowHeight, Y, X, ColRight: Single;
  ColIndex: Integer;
  DS: TDataSet;
  VisibleRows, RowIndex: Integer;
  SavedBookmark: TBookmark;
  IsFirstRow: Boolean;
  R: TRectF;
  Text: string;
  Column: TSkDBGridColumn;
  CapH: Single;
  TextY: Single;
  BackgroundColor: TAlphaColor;
  TotalWidth: Single;
  ColLeft: Single;
begin
  EnsureDefaultStyle;

  Paint := TSkPaint.Create;
  Paint.AntiAlias := True;

  // Background
  Paint.Color := FStyle.Colors.RowBackground;
  Canvas.DrawRect(ADest, Paint);

  // Prepare font
  Font := TSkFont.Create(TSkTypeface.MakeDefault, FStyle.FontSize);
  CapH := Font.Metrics.CapHeight;

  HeadersHeight := FStyle.HeaderHeight;
  RowHeight := FStyle.RowHeight;

  // Draw header background
  Paint.Color := FStyle.Colors.HeaderBackground;
  Canvas.DrawRect(RectF(ADest.Left, ADest.Top, ADest.Right, ADest.Top + HeadersHeight), Paint);

  // Grid lines paint
  // Header bottom line
  Paint.Color := FStyle.Colors.GridLines;
  Canvas.DrawRect(RectF(ADest.Left, ADest.Top + HeadersHeight - 1, ADest.Right, ADest.Top + HeadersHeight), Paint);

  // Draw headers text and vertical lines
  X := ADest.Left;
  TotalWidth := ADest.Left;
  for ColIndex := 0 to FColumns.Count - 1 do
  begin
    Column := FColumns[ColIndex];
    ColRight := X + Column.Width;

    // Header text
    Paint.Color := FStyle.Colors.HeaderText;
    Text := Column.Title;
    // Vertically center text in header
    TextY := ADest.Top + (HeadersHeight + CapH) * 0.5;
    Canvas.DrawSimpleText(Text, X + 8, TextY, Font, Paint);

    // Vertical gridline
    Paint.Color := FStyle.Colors.GridLines;
    Canvas.DrawRect(RectF(ColRight - 1, ADest.Top, ColRight, ADest.Bottom), Paint);

    X := ColRight;
    TotalWidth := X;
  end;

  // Data rows
  DS := FDataLink.DataSet;
  if (DS = nil) or not DS.Active then
  begin
    // No data message
    Paint.Color := TAlphaColors.Gray;
    Text := 'No data';
    TextY := ADest.Top + HeadersHeight + 8 + CapH;
    Canvas.DrawSimpleText(Text, ADest.Left + 8, TextY, Font, Paint);
    Exit;
  end;

  VisibleRows := Trunc((ADest.Height - HeadersHeight) / RowHeight);
  if VisibleRows < 1 then Exit;

  SavedBookmark := FDataLink.SaveBookmark;
  FDataLink.DisableEnableControlsSafely(True);
  try
    // Start drawing from current record
    Y := ADest.Top + HeadersHeight;
    IsFirstRow := True;

    for RowIndex := 0 to VisibleRows - 1 do
    begin
      // Row background (alternating/selection)
      if IsFirstRow then
        BackgroundColor := FStyle.Colors.SelectionBackground
      else if FAlternatingRows and (RowIndex mod 2 = 1) then
        BackgroundColor := FStyle.Colors.AlternatingRowBackground
      else
        BackgroundColor := FStyle.Colors.RowBackground;

      Paint.Color := BackgroundColor;
      R := RectF(ADest.Left, Y, ADest.Left + TotalWidth, Y + RowHeight);
      Canvas.DrawRect(R, Paint);

      // Row text
      if IsFirstRow then
        Paint.Color := FStyle.Colors.SelectionText
      else
        Paint.Color := TAlphaColors.Black;

      ColLeft := ADest.Left;
      for ColIndex := 0 to FColumns.Count - 1 do
      begin
        Column := FColumns[ColIndex];
        ColRight := ColLeft + Column.Width;
        Text := FDataLink.GetFieldValueAsString(Column.FieldName);
        // Vertical center in row
        TextY := Y + (RowHeight + CapH) * 0.5;
        Canvas.DrawSimpleText(Text, ColLeft + 8, TextY, Font, Paint);

        // Cell bottom gridline
        Paint.Color := FStyle.Colors.GridLines;
        Canvas.DrawRect(RectF(ColLeft, Y + RowHeight - 1, ColRight, Y + RowHeight), Paint);

        ColLeft := ColRight;
        // Restore text color for next cell
        if IsFirstRow then
          Paint.Color := FStyle.Colors.SelectionText
        else
          Paint.Color := TAlphaColors.Black;
      end;

      // Advance to next row
      if (RowIndex < VisibleRows - 1) then
      begin
        if DS.EOF then Break;
        DS.Next;
      end;
      Y := Y + RowHeight;
      IsFirstRow := False;
    end;
  finally
    FDataLink.RestoreBookmark(SavedBookmark);
    FDataLink.DisableEnableControlsSafely(False);
  end;
end;

procedure TSkDBGridFMX.SetAlternatingRows(const Value: Boolean);
begin
  if FAlternatingRows <> Value then
  begin
    FAlternatingRows := Value;
    InvalidateGrid;
  end;
end;

procedure TSkDBGridFMX.SetColumns(const Value: TSkDBGridColumns);
begin
  if Value <> nil then
  begin
    FColumns.Assign(Value);
    InvalidateGrid;
  end;
end;

procedure TSkDBGridFMX.SetDataSource(const Value: TDataSource);
begin
  if FDataLink.DataSource <> Value then
  begin
    FDataLink.DataSource := Value;
    EnsureDefaultColumns;
    InvalidateGrid;
  end;
end;

end.
