unit SkDbGrid.Renderer;

interface

uses
  System.Types,
  System.UITypes,
  System.SysUtils,
  System.Generics.Collections,
  Data.DB,
  Skia,
  SkDbGrid.Types,
  SkDbGrid.Columns,
  SkDbGrid.Model;

type
  // Platform-agnostic Skia renderer. Consume a canvas provider to draw
  ICanvasProvider = interface
    ['{09B427DA-778B-4BBE-BC60-1BF7D1C2BEEE}']
    function CreateCanvas(const AClipRect: TRectF): ISkCanvas;
    function CreatePaint: ISkPaint;
    function CreateFont(const ASize: Single): ISkFont;
    function CanvasScale: Single;
  end;

  TSkDbGridRenderer = class
  private
    FModel: TSkDbGridModel;
  public
    constructor Create(const AModel: TSkDbGridModel);
    procedure Paint(const Provider: ICanvasProvider; const Bounds: TRectF);
  end;

implementation

function MakeColor(const A: Byte; const R: Byte; const G: Byte; const B: Byte): TAlphaColor; inline;
begin
  Result := (TAlphaColor(A) shl 24) or (TAlphaColor(R) shl 16) or (TAlphaColor(G) shl 8) or TAlphaColor(B);
end;

{ TSkDbGridRenderer }

constructor TSkDbGridRenderer.Create(const AModel: TSkDbGridModel);
begin
  inherited Create;
  FModel := AModel;
end;

procedure TSkDbGridRenderer.Paint(const Provider: ICanvasProvider; const Bounds: TRectF);
var
  Canvas: ISkCanvas;
  Paint: ISkPaint;
  Font: ISkFont;
  Style: TSkDbGridStyle;
  Columns: TArray<TSkDbGridColumn>;
  RowY, HeaderBottom: Single;
  i, VisibleRowCount: Integer;
  DataSet: TDataSet;
  RowRect, CellRect: TRectF;
  ColLeft: Single;
  IsOddRow: Boolean;
  TextBlob: ISkTextBlob;
  CellText: string;
  X, Y: Single;
  GridLinePaint: ISkPaint;
  Scale: Single;
  StartIndex: Integer;
  SavedBookmark: TBookmark;
  TotalWidth: Single;
  function BaselineY(const R: TRectF): Single;
  begin
    Result := R.Top + (R.Height + Font.Size) * 0.5 - (2 * Scale);
  end;
begin
  Style := FModel.Style;
  Scale := Provider.CanvasScale;

  Canvas := Provider.CreateCanvas(Bounds);
  Paint := Provider.CreatePaint;
  Font := Provider.CreateFont(Style.FontSize * Scale);

  // Background
  Paint.Color := Style.BackgroundColor;
  Canvas.DrawRect(Bounds, Paint);

  // Header
  HeaderBottom := Bounds.Top + FModel.HeaderHeight * Scale;
  if goHeader in FModel.Options then
  begin
    Paint.Color := Style.HeaderColor;
    Canvas.DrawRect(TRectF.Create(Bounds.Left, Bounds.Top, Bounds.Right, HeaderBottom), Paint);

    // Header text and separators
    GridLinePaint := TSkPaint.Create;
    GridLinePaint.AntiAlias := goGridLinesSkiaAA in FModel.Options;
    GridLinePaint.Style := TSkPaintStyle.Stroke;
    GridLinePaint.Color := Style.GridLineColor;
    GridLinePaint.StrokeWidth := Max(1, Style.GridLineThickness * Scale);

    Columns := FModel.VisibleColumns;
    // Auto-fit if requested
    if goAutoFitColumns in FModel.Options then
    begin
      TotalWidth := Bounds.Width;
      FModel.AutoFitColumnWidths(TotalWidth / Scale);
      Columns := FModel.VisibleColumns; // refetch after widths applied
    end;
    ColLeft := Bounds.Left;
    for i := 0 to High(Columns) do
    begin
      CellRect := TRectF.Create(ColLeft, Bounds.Top, ColLeft + Columns[i].Width * Scale, HeaderBottom);

      // Column title
      Paint.Color := Style.HeaderTextColor;
      X := CellRect.Left + 8 * Scale;
      Y := BaselineY(CellRect);
      TextBlob := TSkTextBlob.MakeFromText(Columns[i].Title, Font);
      Canvas.DrawTextBlob(TextBlob, X, Y, Paint);

      // Vertical grid line
      if goVertLines in FModel.Options then
        Canvas.DrawLine(ColLeft + Columns[i].Width * Scale, Bounds.Top, ColLeft + Columns[i].Width * Scale, Bounds.Bottom, GridLinePaint);

      ColLeft := ColLeft + Columns[i].Width * Scale;
    end;

    // Bottom header line
    if goHorzLines in FModel.Options then
      Canvas.DrawLine(Bounds.Left, HeaderBottom, Bounds.Right, HeaderBottom, GridLinePaint);
  end
  else
    HeaderBottom := Bounds.Top;

  // Rows
  DataSet := nil;
  if Assigned(FModel.DataLink) then
    DataSet := FModel.DataLink.DataSet;

  if (DataSet = nil) or not FModel.IsActive then
    Exit;

  VisibleRowCount := FModel.RowCountEstimate(Bounds.Height / Scale);

  RowY := HeaderBottom;
  DataSet.DisableControls;
  try
    // Position dataset to TopRecNo without losing current position
    SavedBookmark := DataSet.GetBookmark;
    try
      // naive positioning by RecNo if available
      if DataSet.RecNo <> FModel.TopRecNo then
      begin
        try
          DataSet.RecNo := FModel.TopRecNo;
        except
          DataSet.First;
          for StartIndex := 1 to FModel.TopRecNo - 1 do
          begin
            if DataSet.Eof then Break;
            DataSet.Next;
          end;
        end;
      end;

      i := 0;
    while (not DataSet.Eof) and (i < VisibleRowCount) do
    begin
      IsOddRow := (i mod 2) = 1;
      RowRect := TRectF.Create(Bounds.Left, RowY, Bounds.Right, RowY + FModel.RowHeight * Scale);
      // Selection background
      if (FModel.SelectedRecNo = (FModel.TopRecNo + i)) then
      begin
        Paint.Color := Style.SelectionColor;
        Canvas.DrawRect(RowRect, Paint);
      end
      else if goAlternatingRowColors in FModel.Options then
      begin
        if IsOddRow then
        begin
          Paint.Color := Style.AlternatingRowColor;
          Canvas.DrawRect(RowRect, Paint);
        end;
      end;

      // Draw cells
      Columns := FModel.VisibleColumns;
      ColLeft := Bounds.Left;
      for var Col in Columns do
      begin
        CellRect := TRectF.Create(ColLeft, RowY, ColLeft + Col.Width * Scale, RowY + FModel.RowHeight * Scale);
        case Col.Alignment of
          TAlignment.taLeftJustify:
            begin
              Paint.TextAlign := TSkTextAlign.Left;
              X := CellRect.Left + 8 * Scale;
            end;
          TAlignment.taRightJustify:
            begin
              Paint.TextAlign := TSkTextAlign.Right;
              X := CellRect.Right - 8 * Scale;
            end;
          TAlignment.taCenter:
            begin
              Paint.TextAlign := TSkTextAlign.Center;
              X := (CellRect.Left + CellRect.Right) * 0.5;
            end;
        else
          begin
            Paint.TextAlign := TSkTextAlign.Left;
            X := CellRect.Left + 8 * Scale;
          end;
        end;
        if (FModel.SelectedRecNo = (FModel.TopRecNo + i)) then
          Paint.Color := Style.SelectionTextColor
        else
          Paint.Color := Style.TextColor;
        CellText := DataSet.FieldByName(Col.FieldName).DisplayText;
        Y := BaselineY(CellRect);
        TextBlob := TSkTextBlob.MakeFromText(CellText, Font);
        // Adjust X for alignment when using TextBlob
        case Col.Alignment of
          TAlignment.taRightJustify:
            X := X; // position already computed to right edge
          TAlignment.taCenter:
            X := X; // centered position computed above
        else
          X := X; // left align
        end;
        // For right/center, offset by measured width
        if Col.Alignment = TAlignment.taRightJustify then
          Canvas.DrawTextBlob(TextBlob, X - Font.MeasureText(CellText).Width, Y, Paint)
        else if Col.Alignment = TAlignment.taCenter then
          Canvas.DrawTextBlob(TextBlob, X - Font.MeasureText(CellText).Width * 0.5, Y, Paint)
        else
          Canvas.DrawTextBlob(TextBlob, X, Y, Paint);

        // Vertical grid line
        if goVertLines in FModel.Options then
          Canvas.DrawLine(ColLeft + Col.Width * Scale, RowRect.Top, ColLeft + Col.Width * Scale, RowRect.Bottom, GridLinePaint);

        ColLeft := ColLeft + Col.Width * Scale;
      end;

      // Horizontal grid line
      if goHorzLines in FModel.Options then
        Canvas.DrawLine(Bounds.Left, RowRect.Bottom, Bounds.Right, RowRect.Bottom, GridLinePaint);

        Inc(i);
        RowY := RowY + FModel.RowHeight * Scale;
        DataSet.Next;
      end;
    finally
      if DataSet.BookmarkValid(SavedBookmark) then
        DataSet.GotoBookmark(SavedBookmark);
      DataSet.FreeBookmark(SavedBookmark);
    end;
  finally
    DataSet.EnableControls;
  end;
end;

end.
