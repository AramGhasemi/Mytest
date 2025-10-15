unit SkDBGrid.VCL;

{$SCOPEDENUMS ON}

interface

uses
  System.Classes,
  System.Types,
  System.SysUtils,
  System.Math,
  System.StrUtils,
  Vcl.Controls,
  Vcl.Graphics,
  Data.DB,
  Skia.Vcl,
  Skia,
  SkDBGrid.Columns,
  SkDBGrid.Styles,
  SkDBGrid.DataLink;

type
  TSkDBGridVCL = class(TSkPaintBox, ISkDBGridDataOwner)
  private
    FDataSource: TDataSource;
    FDataLink: TSkDBGridDataLink;
    FColumns: TSkDBGridColumns;
    FStyle: TSkDBGridStyle;
    FRowCountVisible: Integer;
    FTopRowIndex: Integer;
    FSelectedRowIndex: Integer;
    procedure SetDataSource(const Value: TDataSource);
    procedure SetColumns(const Value: TSkDBGridColumns);
    procedure SetStyle(const Value: TSkDBGridStyle);
    procedure PaintSurface(const Sender: TObject; const Canvas: ISkCanvas; const Dest: TRectF; const Opacity: Single);
    procedure UpdateVisibleRowCount;
  protected
    // ISkDBGridDataOwner
    procedure DataChanged;
    procedure ActiveChanged;
    procedure EditingChanged;
    procedure LayoutChanged;
    procedure RecordChanged(const Field: TField);
    // VCL overrides
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property DataSource: TDataSource read FDataSource write SetDataSource;
    property Columns: TSkDBGridColumns read FColumns write SetColumns;
    property Style: TSkDBGridStyle read FStyle write SetStyle stored False;
  end;
implementation

{ TSkDBGridVCL }

procedure TSkDBGridVCL.ActiveChanged;
begin
  Invalidate;
end;

constructor TSkDBGridVCL.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  HitTest := True;
  Width := 400;
  Height := 240;

  FColumns := TSkDBGridColumns.Create(Self);
  FStyle := TSkDBGridStyle.CreateDefault;
  FDataLink := TSkDBGridDataLink.Create(Self);

  OnDraw := PaintSurface;
end;

destructor TSkDBGridVCL.Destroy;
begin
  FreeAndNil(FDataLink);
  FreeAndNil(FColumns);
  inherited;
end;

procedure TSkDBGridVCL.DataChanged;
begin
  Invalidate;
end;

procedure TSkDBGridVCL.EditingChanged;
begin
  Invalidate;
end;

procedure TSkDBGridVCL.LayoutChanged;
begin
  Invalidate;
end;

procedure TSkDBGridVCL.PaintSurface(const Sender: TObject; const Canvas: ISkCanvas; const Dest: TRectF; const Opacity: Single);
var
  Paint: ISkPaint;
  HeaderRect: TRectF;
  RowRect: TRectF;
  RowIndex: Integer;
  RowTop: Single;
  IsAlt: Boolean;
  TextBlob: ISkTextBlob;
  Typeface: ISkTypeface;
  ColIndex: Integer;
  X: Single;
  Field: TField;
  Col: TSkDBGridColumn;
  DataSet: TDataSet;
  SavedPos: TBookmark;
  HeaderX: Single;
  HeaderText: string;
  CellRect: TRectF;
  GridLinePaint: ISkPaint;
  TextPaint: ISkPaint;
  I: Integer;
begin
  // Background
  Paint := TSkPaint.Create;
  Paint.Color := FStyle.BackgroundColor;
  Canvas.DrawRect(Dest, Paint);

  // Header
  HeaderRect := RectF(Dest.Left, Dest.Top, Dest.Right, Dest.Top + FStyle.HeaderHeight);
  Paint.Color := FStyle.HeaderBackgroundColor;
  Canvas.DrawRect(HeaderRect, Paint);

  // Header text
  Typeface := TSkTypeface.MakeFromName(FStyle.FontFamily, TSkFontStyle.Normal);
  TextPaint := TSkPaint.Create;
  TextPaint.Color := FStyle.HeaderTextColor;
  TextPaint.AntiAlias := True;

  HeaderX := HeaderRect.Left + 8;
  for ColIndex := 0 to FColumns.Count - 1 do
  begin
    Col := FColumns[ColIndex];
    if not Col.Visible then
      Continue;
    HeaderText := IfThen(Col.Title <> '', Col.Title, Col.FieldName);
    TextBlob := TSkTextBlob.MakeFromText(HeaderText, TSkFont.Create(Typeface, FStyle.FontSize));
    Canvas.DrawTextBlob(TextBlob, HeaderX, HeaderRect.Top + FStyle.HeaderHeight - 8, TextPaint);
    HeaderX := HeaderX + Col.Width;
  end;

  // Grid lines paint
  GridLinePaint := TSkPaint.Create;
  GridLinePaint.Color := FStyle.GridLineColor;
  GridLinePaint.StrokeWidth := 1;

  // Rows
  UpdateVisibleRowCount;
  RowTop := HeaderRect.Bottom;
  DataSet := nil;
  if Assigned(FDataSource) then
    DataSet := FDataSource.DataSet;

  if (DataSet <> nil) and DataSet.Active then
  begin
    SavedPos := DataSet.GetBookmark;
    try
      DataSet.DisableControls;
      try
        if not DataSet.BOF then
          DataSet.First;
        // Apply vertical scroll offset
        for I := 0 to FTopRowIndex - 1 do
        begin
          if DataSet.Eof then Break;
          DataSet.Next;
        end;
        for RowIndex := 0 to FRowCountVisible - 1 do
        begin
          if DataSet.Eof then
            Break;

          RowRect := RectF(Dest.Left, RowTop, Dest.Right, RowTop + FStyle.RowHeight);
          IsAlt := (RowIndex mod 2) = 1;

          // Row background
          if (RowIndex = FSelectedRowIndex) then
            Paint.Color := FStyle.SelectedRowBackgroundColor
          else if IsAlt then
            Paint.Color := FStyle.AlternatingRowBackgroundColor
          else
            Paint.Color := FStyle.BackgroundColor;

          Canvas.DrawRect(RowRect, Paint);

          // Cells
          X := RowRect.Left + 8;
          for ColIndex := 0 to FColumns.Count - 1 do
          begin
            Col := FColumns[ColIndex];
            if not Col.Visible then
              Continue;
            Field := nil;
            if (Col.FieldName <> '') and (DataSet.FindField(Col.FieldName) <> nil) then
              Field := DataSet.FieldByName(Col.FieldName);

            CellRect := RectF(X, RowRect.Top, X + Col.Width, RowRect.Bottom);

            // Text
            TextPaint.Color := FStyle.TextColor;
            if Field <> nil then
            begin
              TextBlob := TSkTextBlob.MakeFromText(Field.DisplayText, TSkFont.Create(Typeface, FStyle.FontSize));
              Canvas.DrawTextBlob(TextBlob, X, RowRect.Bottom - 6, TextPaint);
            end;

            // Vertical grid line
            Canvas.DrawLine(PointF(CellRect.Right, CellRect.Top), PointF(CellRect.Right, CellRect.Bottom), GridLinePaint);

            X := X + Col.Width;
          end;

          // Horizontal grid line
          Canvas.DrawLine(PointF(RowRect.Left, RowRect.Bottom), PointF(RowRect.Right, RowRect.Bottom), GridLinePaint);

          RowTop := RowTop + FStyle.RowHeight;
          DataSet.Next;
        end;
      finally
        DataSet.EnableControls;
      end;
    finally
      if DataSet.BookmarkValid(SavedPos) then
        DataSet.GotoBookmark(SavedPos);
      DataSet.FreeBookmark(SavedPos);
    end;
  end;
end;

procedure TSkDBGridVCL.RecordChanged(const Field: TField);
begin
  Invalidate;
end;

procedure TSkDBGridVCL.Resize;
begin
  inherited;
  UpdateVisibleRowCount;
  Invalidate;
end;

procedure TSkDBGridVCL.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ClickedRow: Integer;
  DS: TDataSet;
  I, Steps: Integer;
begin
  inherited;
  if Y < FStyle.HeaderHeight then
    Exit;

  ClickedRow := Trunc((Y - FStyle.HeaderHeight) / FStyle.RowHeight);
  if ClickedRow < 0 then
    Exit;

  FSelectedRowIndex := ClickedRow;

  DS := nil;
  if Assigned(FDataSource) then
    DS := FDataSource.DataSet;

  if (DS <> nil) and DS.Active then
  begin
    Steps := FTopRowIndex + ClickedRow;
    DS.DisableControls;
    try
      if not DS.BOF then
        DS.First;
      for I := 0 to Steps - 1 do
      begin
        if DS.Eof then Break;
        DS.Next;
      end;
    finally
      DS.EnableControls;
    end;
  end;

  Invalidate;
end;

function TSkDBGridVCL.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if WheelDelta < 0 then
    Inc(FTopRowIndex)
  else if WheelDelta > 0 then
    FTopRowIndex := Max(0, FTopRowIndex - 1);
  Invalidate;
  Result := True;
end;

procedure TSkDBGridVCL.SetColumns(const Value: TSkDBGridColumns);
begin
  FColumns.Assign(Value);
  Invalidate;
end;

procedure TSkDBGridVCL.SetDataSource(const Value: TDataSource);
begin
  if FDataSource = Value then
    Exit;
  FDataSource := Value;
  FDataLink.DataSource := FDataSource;
  Invalidate;
end;

procedure TSkDBGridVCL.UpdateVisibleRowCount;
var
  ClientHeightF: Single;
begin
  ClientHeightF := Height;
  FRowCountVisible := Trunc(Max(0, (ClientHeightF - FStyle.HeaderHeight) / FStyle.RowHeight));
end;

procedure TSkDBGridVCL.SetStyle(const Value: TSkDBGridStyle);
begin
  FStyle := Value;
  UpdateVisibleRowCount;
  Invalidate;
end;

end.
