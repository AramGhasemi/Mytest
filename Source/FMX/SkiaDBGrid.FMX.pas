unit SkiaDBGrid.FMX;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
  FMX.Types, FMX.Controls, FMX.Graphics, FMX.Forms, FMX.StdCtrls, FMX.Edit,
  FMX.Objects, Data.DB, FMX.Bind.Navigator, Skia, Skia.FMX, SkiaDBGrid.Common;

type
  TSkiaDBGridFMX = class(TControl)
  private
    FDataLink: TDataLink;
    FColumns: TSkiaDBGridColumns;
    FOptions: TSkiaDBGridOptions;
    FSelectedIndex: Integer;
    FTopRow: Integer;
    FRowHeight: Single;
    FTitleHeight: Single;
    FIndicatorWidth: Single;
    FDefaultColWidth: Single;
    FFixedColor: TAlphaColor;
    FSelectedColor: TAlphaColor;
    FAlternateColor: TAlphaColor;
    FGridLineColor: TAlphaColor;
    FTitleFont: TFont;
    FScrollBarVert: TScrollBar;
    FScrollBarHorz: TScrollBar;
    FHorzOffset: Single;
    FEditing: Boolean;
    FEditControl: TEdit;
    
    procedure SetDataSource(const Value: TDataSource);
    function GetDataSource: TDataSource;
    procedure SetColumns(const Value: TSkiaDBGridColumns);
    procedure SetOptions(const Value: TSkiaDBGridOptions);
    procedure SetRowHeight(const Value: Single);
    procedure SetTitleHeight(const Value: Single);
    procedure SetTitleFont(const Value: TFont);
    procedure DataChanged(Sender: TObject);
    procedure ActiveChanged(Sender: TObject);
    procedure LayoutChanged(Sender: TObject);
    procedure CreateScrollBars;
    procedure UpdateScrollBars;
    procedure OnVertScroll(Sender: TObject);
    procedure OnHorzScroll(Sender: TObject);
    function GetVisibleRowCount: Integer;
    function GetTotalWidth: Single;
    procedure DrawGrid(ACanvas: ISkCanvas);
    procedure DrawTitleCell(ACanvas: ISkCanvas; ACol: Integer; const ARect: TRectF);
    procedure DrawIndicatorCell(ACanvas: ISkCanvas; ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
    procedure DrawDataCell(ACanvas: ISkCanvas; ACol, ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
    function GetCellRect(ACol, ARow: Integer): TRectF;
    procedure BeginEdit(ACol, ARow: Integer);
    procedure EndEdit(Accept: Boolean);
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Single); override;
    procedure KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure InvalidateGrid;
  published
    property Align;
    property Anchors;
    property ClipChildren default False;
    property ClipParent default False;
    property Columns: TSkiaDBGridColumns read FColumns write SetColumns;
    property Cursor default crDefault;
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DefaultColWidth: Single read FDefaultColWidth write FDefaultColWidth;
    property DesignVisible default True;
    property DragMode default TDragMode.dmManual;
    property EnableDragHighlight default True;
    property Enabled default True;
    property FixedColor: TAlphaColor read FFixedColor write FFixedColor;
    property GridLineColor: TAlphaColor read FGridLineColor write FGridLineColor;
    property Locked default False;
    property Height;
    property HitTest default True;
    property Opacity;
    property Options: TSkiaDBGridOptions read FOptions write SetOptions;
    property Padding;
    property PopupMenu;
    property Position;
    property RotationAngle;
    property RotationCenter;
    property RowHeight: Single read FRowHeight write SetRowHeight;
    property Scale;
    property SelectedColor: TAlphaColor read FSelectedColor write FSelectedColor;
    property AlternateColor: TAlphaColor read FAlternateColor write FAlternateColor;
    property Size;
    property TabOrder;
    property TitleFont: TFont read FTitleFont write SetTitleFont;
    property TitleHeight: Single read FTitleHeight write SetTitleHeight;
    property Visible default True;
    property Width;
    property OnClick;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnPainting;
    property OnPaint;
    property OnResize;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Skia Data Controls', [TSkiaDBGridFMX]);
end;

{ TSkiaDBGridFMX }

constructor TSkiaDBGridFMX.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 400;
  Height := 300;
  HitTest := True;
  
  FDataLink := TDataLink.Create;
  FDataLink.OnDataChange := DataChanged;
  FDataLink.OnActiveChange := ActiveChanged;
  
  FColumns := TSkiaDBGridColumns.Create(Self);
  FOptions := DefaultGridOptions;
  FRowHeight := 24;
  FTitleHeight := 24;
  FIndicatorWidth := 24;
  FDefaultColWidth := 64;
  FSelectedIndex := -1;
  FTopRow := 0;
  FHorzOffset := 0;
  FFixedColor := $FFF5F5F5;
  FSelectedColor := $FFE3F2FD;
  FAlternateColor := $FFFAFAFA;
  FGridLineColor := $FFE0E0E0;
  
  FTitleFont := TFont.Create;
  FTitleFont.Style := [TFontStyle.fsBold];
  
  FEditControl := TEdit.Create(Self);
  FEditControl.Parent := Self;
  FEditControl.Visible := False;
  FEditControl.StyledSettings := [];
  
  CreateScrollBars;
end;

destructor TSkiaDBGridFMX.Destroy;
begin
  FDataLink.Free;
  FColumns.Free;
  FTitleFont.Free;
  inherited;
end;

procedure TSkiaDBGridFMX.CreateScrollBars;
begin
  if not Assigned(FScrollBarVert) then
  begin
    FScrollBarVert := TScrollBar.Create(Self);
    FScrollBarVert.Parent := Self;
    FScrollBarVert.Orientation := TOrientation.Vertical;
    FScrollBarVert.OnChange := OnVertScroll;
  end;
  
  if not Assigned(FScrollBarHorz) then
  begin
    FScrollBarHorz := TScrollBar.Create(Self);
    FScrollBarHorz.Parent := Self;
    FScrollBarHorz.Orientation := TOrientation.Horizontal;
    FScrollBarHorz.OnChange := OnHorzScroll;
  end;
end;

procedure TSkiaDBGridFMX.DataChanged(Sender: TObject);
begin
  InvalidateGrid;
end;

procedure TSkiaDBGridFMX.ActiveChanged(Sender: TObject);
begin
  if FDataLink.Active then
  begin
    // Auto-create columns from dataset fields
    if (FColumns.Count = 0) and Assigned(FDataLink.DataSet) then
    begin
      for var I := 0 to FDataLink.DataSet.FieldCount - 1 do
      begin
        var Col := FColumns.Add;
        Col.FieldName := FDataLink.DataSet.Fields[I].FieldName;
        Col.Title.Caption := FDataLink.DataSet.Fields[I].DisplayLabel;
        Col.Width := Max(FDataLink.DataSet.Fields[I].DisplayWidth * 7, 64);
      end;
    end;
  end;
  UpdateScrollBars;
  InvalidateGrid;
end;

procedure TSkiaDBGridFMX.LayoutChanged(Sender: TObject);
begin
  InvalidateGrid;
end;

function TSkiaDBGridFMX.GetDataSource: TDataSource;
begin
  Result := FDataLink.DataSource;
end;

procedure TSkiaDBGridFMX.SetDataSource(const Value: TDataSource);
begin
  FDataLink.DataSource := Value;
  if Value <> nil then
    Value.FreeNotification(Self);
end;

procedure TSkiaDBGridFMX.SetColumns(const Value: TSkiaDBGridColumns);
begin
  FColumns.Assign(Value);
end;

procedure TSkiaDBGridFMX.SetOptions(const Value: TSkiaDBGridOptions);
begin
  if FOptions <> Value then
  begin
    FOptions := Value;
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridFMX.SetRowHeight(const Value: Single);
begin
  if FRowHeight <> Value then
  begin
    FRowHeight := Value;
    UpdateScrollBars;
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridFMX.SetTitleHeight(const Value: Single);
begin
  if FTitleHeight <> Value then
  begin
    FTitleHeight := Value;
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridFMX.SetTitleFont(const Value: TFont);
begin
  FTitleFont.Assign(Value);
  InvalidateGrid;
end;

function TSkiaDBGridFMX.GetVisibleRowCount: Integer;
var
  ClientHeight: Single;
begin
  ClientHeight := Height;
  if dgTitles in FOptions then
    ClientHeight := ClientHeight - FTitleHeight;
  Result := Trunc(ClientHeight / FRowHeight);
end;

function TSkiaDBGridFMX.GetTotalWidth: Single;
var
  TotalWidth: Single;
begin
  TotalWidth := 0;
  if dgIndicator in FOptions then
    TotalWidth := FIndicatorWidth;
  
  for var I := 0 to FColumns.Count - 1 do
    if FColumns[I].Visible then
      TotalWidth := TotalWidth + FColumns[I].Width;
  
  Result := TotalWidth;
end;

procedure TSkiaDBGridFMX.UpdateScrollBars;
var
  VisibleRows, TotalRows: Integer;
  TotalWidth, ClientWidth: Single;
  SBWidth: Single;
begin
  SBWidth := 16; // Standard scrollbar width
  
  // Vertical scrollbar
  if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
  begin
    VisibleRows := GetVisibleRowCount;
    TotalRows := FDataLink.DataSet.RecordCount;
    
    if TotalRows > VisibleRows then
    begin
      FScrollBarVert.Visible := True;
      FScrollBarVert.SetBounds(Width - SBWidth, 0, SBWidth, Height - SBWidth);
      FScrollBarVert.Min := 0;
      FScrollBarVert.Max := TotalRows - 1;
      FScrollBarVert.ViewportSize := VisibleRows;
      FScrollBarVert.Value := FTopRow;
    end
    else
      FScrollBarVert.Visible := False;
  end
  else
    FScrollBarVert.Visible := False;
  
  // Horizontal scrollbar
  TotalWidth := GetTotalWidth;
  ClientWidth := Width;
  if FScrollBarVert.Visible then
    ClientWidth := ClientWidth - SBWidth;
  
  if TotalWidth > ClientWidth then
  begin
    FScrollBarHorz.Visible := True;
    FScrollBarHorz.SetBounds(0, Height - SBWidth, ClientWidth, SBWidth);
    FScrollBarHorz.Min := 0;
    FScrollBarHorz.Max := TotalWidth - ClientWidth;
    FScrollBarHorz.ViewportSize := ClientWidth;
    FScrollBarHorz.Value := FHorzOffset;
  end
  else
    FScrollBarHorz.Visible := False;
end;

procedure TSkiaDBGridFMX.OnVertScroll(Sender: TObject);
begin
  FTopRow := Trunc(FScrollBarVert.Value);
  if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
  begin
    FDataLink.DataSet.MoveBy(FTopRow - FDataLink.DataSet.RecNo + 1);
  end;
  InvalidateGrid;
end;

procedure TSkiaDBGridFMX.OnHorzScroll(Sender: TObject);
begin
  FHorzOffset := FScrollBarHorz.Value;
  InvalidateGrid;
end;

procedure TSkiaDBGridFMX.Resize;
begin
  inherited;
  UpdateScrollBars;
end;

procedure TSkiaDBGridFMX.Paint;
var
  Surface: ISkSurface;
  Canvas: ISkCanvas;
  Image: ISkImage;
  Bitmap: TBitmap;
begin
  inherited;
  
  Surface := TSkSurface.MakeRaster(Trunc(Width), Trunc(Height));
  if Assigned(Surface) then
  begin
    Canvas := Surface.Canvas;
    DrawGrid(Canvas);
    
    // Convert surface to FMX bitmap and draw
    Image := Surface.MakeImageSnapshot;
    if Assigned(Image) then
    begin
      Bitmap := TBitmap.Create(Trunc(Width), Trunc(Height));
      try
        Image.ReadPixels(TSkImageInfo.Create(Trunc(Width), Trunc(Height)), 
          Bitmap.ScanLine[Bitmap.Height - 1], Bitmap.Width * 4, 0, 0);
        Self.Canvas.BeginScene;
        try
          Self.Canvas.DrawBitmap(Bitmap, RectF(0, 0, Width, Height), 
            RectF(0, 0, Width, Height), 1.0);
        finally
          Self.Canvas.EndScene;
        end;
      finally
        Bitmap.Free;
      end;
    end;
  end;
end;

procedure TSkiaDBGridFMX.DrawGrid(ACanvas: ISkCanvas);
var
  Paint: ISkPaint;
  Rect: TRectF;
  X, Y: Single;
  VisibleRows: Integer;
  DataSet: TDataSet;
  BookMark: TBookmark;
begin
  // Clear background
  Paint := TSkPaint.Create;
  Paint.Color := TAlphaColors.White;
  ACanvas.DrawRect(TRectF.Create(0, 0, Width, Height), Paint);
  
  Y := 0;
  
  // Draw title row
  if dgTitles in FOptions then
  begin
    X := 0;
    if dgIndicator in FOptions then
    begin
      Rect := TRectF.Create(X - FHorzOffset, Y, X - FHorzOffset + FIndicatorWidth, Y + FTitleHeight);
      DrawTitleCell(ACanvas, -1, Rect);
      X := X + FIndicatorWidth;
    end;
    
    for var I := 0 to FColumns.Count - 1 do
    begin
      if FColumns[I].Visible then
      begin
        Rect := TRectF.Create(X - FHorzOffset, Y, X - FHorzOffset + FColumns[I].Width, Y + FTitleHeight);
        DrawTitleCell(ACanvas, I, Rect);
        X := X + FColumns[I].Width;
      end;
    end;
    Y := Y + FTitleHeight;
  end;
  
  // Draw data rows
  if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
  begin
    DataSet := FDataLink.DataSet;
    BookMark := DataSet.GetBookmark;
    try
      DataSet.MoveBy(FTopRow - DataSet.RecNo + 1);
      VisibleRows := GetVisibleRowCount;
      
      for var J := 0 to VisibleRows - 1 do
      begin
        if DataSet.EOF then
          Break;
          
        X := 0;
        
        // Indicator column
        if dgIndicator in FOptions then
        begin
          Rect := TRectF.Create(X - FHorzOffset, Y, X - FHorzOffset + FIndicatorWidth, Y + FRowHeight);
          var State: TSkiaDBGridDrawState := [];
          if J = (FDataLink.ActiveRecord) then
            State := State + [gdSelected, gdFocused];
          DrawIndicatorCell(ACanvas, J, Rect, State);
          X := X + FIndicatorWidth;
        end;
        
        // Data columns
        for var I := 0 to FColumns.Count - 1 do
        begin
          if FColumns[I].Visible then
          begin
            Rect := TRectF.Create(X - FHorzOffset, Y, X - FHorzOffset + FColumns[I].Width, Y + FRowHeight);
            var State: TSkiaDBGridDrawState := [];
            if (dgRowSelect in FOptions) and (J = FDataLink.ActiveRecord) then
              State := State + [gdRowSelected];
            if (I = FSelectedIndex) and (J = FDataLink.ActiveRecord) then
              State := State + [gdSelected, gdFocused];
            DrawDataCell(ACanvas, I, J, Rect, State);
            X := X + FColumns[I].Width;
          end;
        end;
        
        Y := Y + FRowHeight;
        DataSet.Next;
      end;
    finally
      if DataSet.BookmarkValid(BookMark) then
        DataSet.GotoBookmark(BookMark);
      DataSet.FreeBookmark(BookMark);
    end;
  end;
end;

procedure TSkiaDBGridFMX.DrawTitleCell(ACanvas: ISkCanvas; ACol: Integer; const ARect: TRectF);
var
  Paint: ISkPaint;
  TextPaint: ISkPaint;
  Font: ISkFont;
  Text: string;
  TextBounds: TRectF;
  X, Y: Single;
begin
  // Draw background
  Paint := TSkPaint.Create;
  Paint.Color := FFixedColor;
  ACanvas.DrawRect(ARect, Paint);
  
  // Draw border
  if dgColLines in FOptions then
  begin
    Paint.Color := FGridLineColor;
    Paint.Style := TSkPaintStyle.Stroke;
    Paint.StrokeWidth := 1;
    ACanvas.DrawLine(TPointF.Create(ARect.Right, ARect.Top), TPointF.Create(ARect.Right, ARect.Bottom), Paint);
  end;
  if dgRowLines in FOptions then
  begin
    ACanvas.DrawLine(TPointF.Create(ARect.Left, ARect.Bottom), TPointF.Create(ARect.Right, ARect.Bottom), Paint);
  end;
  
  // Draw text
  if ACol >= 0 then
  begin
    Text := FColumns[ACol].Title.Caption;
    if Text = '' then
      Text := FColumns[ACol].FieldName;
      
    Font := TSkFont.Create(TSkTypeface.MakeDefault, FTitleFont.Size);
    TextPaint := TSkPaint.Create;
    TextPaint.Color := TAlphaColorRec.Black;
    
    Font.MeasureText(Text, TextBounds, TextPaint);
    
    case FColumns[ACol].Title.Alignment of
      taLeftJustify: X := ARect.Left + 4;
      taRightJustify: X := ARect.Right - TextBounds.Width - 4;
      taCenter: X := ARect.Left + (ARect.Width - TextBounds.Width) / 2;
    else
      X := ARect.Left + 4;
    end;
    
    Y := ARect.Top + (ARect.Height + TextBounds.Height) / 2;
    ACanvas.DrawSimpleText(Text, X, Y, Font, TextPaint);
  end;
end;

procedure TSkiaDBGridFMX.DrawIndicatorCell(ACanvas: ISkCanvas; ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
var
  Paint: ISkPaint;
  Path: ISkPath;
  CenterX, CenterY: Single;
begin
  // Draw background
  Paint := TSkPaint.Create;
  Paint.Color := FFixedColor;
  ACanvas.DrawRect(ARect, Paint);
  
  // Draw border
  if dgColLines in FOptions then
  begin
    Paint.Color := FGridLineColor;
    Paint.Style := TSkPaintStyle.Stroke;
    Paint.StrokeWidth := 1;
    ACanvas.DrawLine(TPointF.Create(ARect.Right, ARect.Top), TPointF.Create(ARect.Right, ARect.Bottom), Paint);
  end;
  if dgRowLines in FOptions then
  begin
    ACanvas.DrawLine(TPointF.Create(ARect.Left, ARect.Bottom), TPointF.Create(ARect.Right, ARect.Bottom), Paint);
  end;
  
  // Draw arrow for current row
  if gdSelected in AState then
  begin
    CenterX := ARect.Left + ARect.Width / 2;
    CenterY := ARect.Top + ARect.Height / 2;
    
    Path := TSkPath.Create;
    Path.MoveTo(CenterX - 4, CenterY - 6);
    Path.LineTo(CenterX - 4, CenterY + 6);
    Path.LineTo(CenterX + 4, CenterY);
    Path.Close;
    
    Paint.Style := TSkPaintStyle.Fill;
    Paint.Color := TAlphaColorRec.Black;
    ACanvas.DrawPath(Path, Paint);
  end;
end;

procedure TSkiaDBGridFMX.DrawDataCell(ACanvas: ISkCanvas; ACol, ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
var
  Paint: ISkPaint;
  TextPaint: ISkPaint;
  Font: ISkFont;
  Text: string;
  TextBounds: TRectF;
  X, Y: Single;
  Field: TField;
  BgColor: TAlphaColor;
begin
  // Determine background color
  if gdRowSelected in AState then
    BgColor := FSelectedColor
  else if (ARow mod 2 = 1) then
    BgColor := FAlternateColor
  else
    BgColor := FColumns[ACol].Color;
  
  // Draw background
  Paint := TSkPaint.Create;
  Paint.Color := BgColor;
  ACanvas.DrawRect(ARect, Paint);
  
  // Draw border
  if dgColLines in FOptions then
  begin
    Paint.Color := FGridLineColor;
    Paint.Style := TSkPaintStyle.Stroke;
    Paint.StrokeWidth := 1;
    ACanvas.DrawLine(TPointF.Create(ARect.Right, ARect.Top), TPointF.Create(ARect.Right, ARect.Bottom), Paint);
  end;
  if dgRowLines in FOptions then
  begin
    ACanvas.DrawLine(TPointF.Create(ARect.Left, ARect.Bottom), TPointF.Create(ARect.Right, ARect.Bottom), Paint);
  end;
  
  // Draw text
  if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
  begin
    Field := FDataLink.DataSet.FindField(FColumns[ACol].FieldName);
    if Assigned(Field) then
    begin
      Text := Field.DisplayText;
      
      Font := TSkFont.Create(TSkTypeface.MakeDefault, 12);
      TextPaint := TSkPaint.Create;
      TextPaint.Color := TAlphaColorRec.Black;
      
      Font.MeasureText(Text, TextBounds, TextPaint);
      
      case FColumns[ACol].Alignment of
        taLeftJustify: X := ARect.Left + 4;
        taRightJustify: X := ARect.Right - TextBounds.Width - 4;
        taCenter: X := ARect.Left + (ARect.Width - TextBounds.Width) / 2;
      else
        X := ARect.Left + 4;
      end;
      
      Y := ARect.Top + (ARect.Height + TextBounds.Height) / 2;
      ACanvas.DrawSimpleText(Text, X, Y, Font, TextPaint);
    end;
  end;
end;

function TSkiaDBGridFMX.GetCellRect(ACol, ARow: Integer): TRectF;
var
  X, Y: Single;
begin
  X := 0;
  Y := 0;
  
  if dgTitles in FOptions then
    Y := FTitleHeight;
  
  if dgIndicator in FOptions then
    X := FIndicatorWidth;
  
  for var I := 0 to ACol - 1 do
    if (I < FColumns.Count) and FColumns[I].Visible then
      X := X + FColumns[I].Width;
  
  Y := Y + ARow * FRowHeight;
  
  Result := TRectF.Create(X - FHorzOffset, Y, X - FHorzOffset + FColumns[ACol].Width, Y + FRowHeight);
end;

procedure TSkiaDBGridFMX.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  Col, Row: Integer;
  CellX, CellY: Single;
begin
  inherited;
  
  // Determine clicked cell
  CellY := Y;
  if dgTitles in FOptions then
  begin
    if CellY < FTitleHeight then
      Exit; // Clicked on title
    CellY := CellY - FTitleHeight;
  end;
  
  Row := Trunc(CellY / FRowHeight);
  
  CellX := X + FHorzOffset;
  if dgIndicator in FOptions then
  begin
    if CellX < FIndicatorWidth then
      Exit; // Clicked on indicator
    CellX := CellX - FIndicatorWidth;
  end;
  
  Col := -1;
  var TotalWidth: Single := 0;
  for var I := 0 to FColumns.Count - 1 do
  begin
    if FColumns[I].Visible then
    begin
      if CellX < TotalWidth + FColumns[I].Width then
      begin
        Col := I;
        Break;
      end;
      TotalWidth := TotalWidth + FColumns[I].Width;
    end;
  end;
  
  if (Col >= 0) and (Row >= 0) then
  begin
    FSelectedIndex := Col;
    
    // Move dataset to clicked row
    if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
    begin
      FDataLink.DataSet.MoveBy(Row - FDataLink.ActiveRecord);
    end;
    
    if (dgEditing in FOptions) and (Button = TMouseButton.mbLeft) and (ssDouble in Shift) then
      BeginEdit(Col, Row);
    
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridFMX.MouseMove(Shift: TShiftState; X, Y: Single);
begin
  inherited;
end;

procedure TSkiaDBGridFMX.KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
begin
  inherited;
  
  if not Assigned(FDataLink.DataSet) or not FDataLink.DataSet.Active then
    Exit;
  
  case Key of
    vkUp:
      begin
        FDataLink.DataSet.Prior;
        InvalidateGrid;
      end;
    vkDown:
      begin
        FDataLink.DataSet.Next;
        InvalidateGrid;
      end;
    vkLeft:
      if FSelectedIndex > 0 then
      begin
        Dec(FSelectedIndex);
        InvalidateGrid;
      end;
    vkRight:
      if FSelectedIndex < FColumns.Count - 1 then
      begin
        Inc(FSelectedIndex);
        InvalidateGrid;
      end;
    vkPrior: // Page Up
      begin
        FDataLink.DataSet.MoveBy(-GetVisibleRowCount);
        InvalidateGrid;
      end;
    vkNext: // Page Down
      begin
        FDataLink.DataSet.MoveBy(GetVisibleRowCount);
        InvalidateGrid;
      end;
    vkHome:
      begin
        if ssCtrl in Shift then
          FDataLink.DataSet.First
        else
          FSelectedIndex := 0;
        InvalidateGrid;
      end;
    vkEnd:
      begin
        if ssCtrl in Shift then
          FDataLink.DataSet.Last
        else
          FSelectedIndex := FColumns.Count - 1;
        InvalidateGrid;
      end;
    vkF2, vkReturn:
      if dgEditing in FOptions then
        BeginEdit(FSelectedIndex, FDataLink.ActiveRecord);
    vkDelete:
      if dgEditing in FOptions then
        FDataLink.DataSet.Delete;
    vkInsert:
      if dgEditing in FOptions then
        FDataLink.DataSet.Insert;
  end;
end;

procedure TSkiaDBGridFMX.BeginEdit(ACol, ARow: Integer);
var
  CellRect: TRectF;
  Field: TField;
begin
  if not (dgEditing in FOptions) then
    Exit;
    
  if not Assigned(FDataLink.DataSet) or not FDataLink.DataSet.Active then
    Exit;
    
  if (ACol < 0) or (ACol >= FColumns.Count) then
    Exit;
    
  if FColumns[ACol].ReadOnly then
    Exit;
  
  Field := FDataLink.DataSet.FindField(FColumns[ACol].FieldName);
  if not Assigned(Field) or Field.ReadOnly then
    Exit;
  
  CellRect := GetCellRect(ACol, ARow);
  
  FEditControl.Position.X := CellRect.Left;
  FEditControl.Position.Y := CellRect.Top;
  FEditControl.Width := CellRect.Width;
  FEditControl.Height := CellRect.Height;
  FEditControl.Text := Field.AsString;
  FEditControl.Visible := True;
  FEditControl.SetFocus;
  FEditControl.SelectAll;
  
  FEditing := True;
end;

procedure TSkiaDBGridFMX.EndEdit(Accept: Boolean);
var
  Field: TField;
begin
  if not FEditing then
    Exit;
    
  if Accept and Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
  begin
    if FSelectedIndex < FColumns.Count then
    begin
      Field := FDataLink.DataSet.FindField(FColumns[FSelectedIndex].FieldName);
      if Assigned(Field) and not Field.ReadOnly then
      begin
        if FDataLink.DataSet.State in [dsEdit, dsInsert] then
          Field.AsString := FEditControl.Text
        else
        begin
          FDataLink.DataSet.Edit;
          Field.AsString := FEditControl.Text;
          FDataLink.DataSet.Post;
        end;
      end;
    end;
  end;
  
  FEditControl.Visible := False;
  FEditing := False;
  SetFocus;
  InvalidateGrid;
end;

procedure TSkiaDBGridFMX.InvalidateGrid;
begin
  Repaint;
end;

end.
