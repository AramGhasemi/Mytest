unit SkiaDBGrid.VCL;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.Types,
  System.Math, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Data.DB,
  Vcl.DBCtrls, Skia, Skia.Vcl, SkiaDBGrid.Common;

type
  TSkiaDBGridVCL = class(TCustomControl)
  private
    FDataLink: TDataLink;
    FColumns: TSkiaDBGridColumns;
    FOptions: TSkiaDBGridOptions;
    FSelectedIndex: Integer;
    FTopRow: Integer;
    FRowHeight: Integer;
    FTitleHeight: Integer;
    FIndicatorWidth: Integer;
    FDefaultColWidth: Integer;
    FColLines: Boolean;
    FRowLines: Boolean;
    FFixedColor: Cardinal;
    FSelectedColor: Cardinal;
    FAlternateColor: Cardinal;
    FGridLineColor: Cardinal;
    FTitleFont: TFont;
    FScrollBarVert: TScrollBar;
    FScrollBarHorz: TScrollBar;
    FHorzOffset: Integer;
    FEditing: Boolean;
    FEditControl: TEdit;
    
    procedure SetDataSource(const Value: TDataSource);
    function GetDataSource: TDataSource;
    procedure SetColumns(const Value: TSkiaDBGridColumns);
    procedure SetOptions(const Value: TSkiaDBGridOptions);
    procedure SetRowHeight(const Value: Integer);
    procedure SetTitleHeight(const Value: Integer);
    procedure SetTitleFont(const Value: TFont);
    procedure DataChanged(Sender: TObject);
    procedure ActiveChanged(Sender: TObject);
    procedure LayoutChanged(Sender: TObject);
    procedure CreateScrollBars;
    procedure UpdateScrollBars;
    procedure OnVertScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    procedure OnHorzScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    function GetVisibleRowCount: Integer;
    function GetTotalWidth: Integer;
    procedure DrawGrid(ACanvas: ISkCanvas);
    procedure DrawCell(ACanvas: ISkCanvas; ACol, ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
    procedure DrawIndicatorCell(ACanvas: ISkCanvas; ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
    procedure DrawTitleCell(ACanvas: ISkCanvas; ACol: Integer; const ARect: TRectF);
    procedure DrawDataCell(ACanvas: ISkCanvas; ACol, ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
    function GetCellRect(ACol, ARow: Integer): TRect;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure BeginEdit(ACol, ARow: Integer);
    procedure EndEdit(Accept: Boolean);
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure CreateWnd; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure InvalidateGrid;
    function DataSetScrolled: Boolean;
  published
    property Align;
    property Anchors;
    property Color;
    property Columns: TSkiaDBGridColumns read FColumns write SetColumns;
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property DefaultColWidth: Integer read FDefaultColWidth write FDefaultColWidth default 64;
    property FixedColor: Cardinal read FFixedColor write FFixedColor default $FFF5F5F5;
    property Font;
    property GridLineColor: Cardinal read FGridLineColor write FGridLineColor default $FFE0E0E0;
    property Options: TSkiaDBGridOptions read FOptions write SetOptions default DefaultGridOptions;
    property ParentColor;
    property ParentFont;
    property RowHeight: Integer read FRowHeight write SetRowHeight default 24;
    property SelectedColor: Cardinal read FSelectedColor write FSelectedColor default $FFE3F2FD;
    property AlternateColor: Cardinal read FAlternateColor write FAlternateColor default $FFFAFAFA;
    property TabOrder;
    property TabStop default True;
    property TitleFont: TFont read FTitleFont write SetTitleFont;
    property TitleHeight: Integer read FTitleHeight write SetTitleHeight default 24;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Skia Data Controls', [TSkiaDBGridVCL]);
end;

{ TSkiaDBGridVCL }

constructor TSkiaDBGridVCL.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents, csDoubleClicks];
  Width := 400;
  Height := 300;
  TabStop := True;
  ParentColor := False;
  Color := clWindow;
  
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
  FTitleFont.Style := [fsBold];
  
  FEditControl := TEdit.Create(Self);
  FEditControl.Parent := Self;
  FEditControl.Visible := False;
  FEditControl.BorderStyle := bsNone;
  
  CreateScrollBars;
end;

destructor TSkiaDBGridVCL.Destroy;
begin
  FDataLink.Free;
  FColumns.Free;
  FTitleFont.Free;
  FScrollBarVert.Free;
  FScrollBarHorz.Free;
  inherited;
end;

procedure TSkiaDBGridVCL.CreateWnd;
begin
  inherited;
  CreateScrollBars;
  UpdateScrollBars;
end;

procedure TSkiaDBGridVCL.CreateScrollBars;
begin
  if not Assigned(FScrollBarVert) then
  begin
    FScrollBarVert := TScrollBar.Create(Self);
    FScrollBarVert.Parent := Self;
    FScrollBarVert.Kind := sbVertical;
    FScrollBarVert.OnScroll := OnVertScroll;
  end;
  
  if not Assigned(FScrollBarHorz) then
  begin
    FScrollBarHorz := TScrollBar.Create(Self);
    FScrollBarHorz.Parent := Self;
    FScrollBarHorz.Kind := sbHorizontal;
    FScrollBarHorz.OnScroll := OnHorzScroll;
  end;
end;

procedure TSkiaDBGridVCL.DataChanged(Sender: TObject);
begin
  InvalidateGrid;
end;

procedure TSkiaDBGridVCL.ActiveChanged(Sender: TObject);
begin
  if FDataLink.Active then
  begin
    // Auto-create columns from dataset fields
    if (FColumns.Count = 0) and Assigned(FDataLink.DataSet) then
    begin
      var I: Integer;
      for I := 0 to FDataLink.DataSet.FieldCount - 1 do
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

procedure TSkiaDBGridVCL.LayoutChanged(Sender: TObject);
begin
  InvalidateGrid;
end;

function TSkiaDBGridVCL.GetDataSource: TDataSource;
begin
  Result := FDataLink.DataSource;
end;

procedure TSkiaDBGridVCL.SetDataSource(const Value: TDataSource);
begin
  FDataLink.DataSource := Value;
  if Value <> nil then
    Value.FreeNotification(Self);
end;

procedure TSkiaDBGridVCL.SetColumns(const Value: TSkiaDBGridColumns);
begin
  FColumns.Assign(Value);
end;

procedure TSkiaDBGridVCL.SetOptions(const Value: TSkiaDBGridOptions);
begin
  if FOptions <> Value then
  begin
    FOptions := Value;
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridVCL.SetRowHeight(const Value: Integer);
begin
  if FRowHeight <> Value then
  begin
    FRowHeight := Value;
    UpdateScrollBars;
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridVCL.SetTitleHeight(const Value: Integer);
begin
  if FTitleHeight <> Value then
  begin
    FTitleHeight := Value;
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridVCL.SetTitleFont(const Value: TFont);
begin
  FTitleFont.Assign(Value);
  InvalidateGrid;
end;

function TSkiaDBGridVCL.GetVisibleRowCount: Integer;
var
  ClientHeight: Integer;
begin
  ClientHeight := Height;
  if dgTitles in FOptions then
    ClientHeight := ClientHeight - FTitleHeight;
  Result := ClientHeight div FRowHeight;
end;

function TSkiaDBGridVCL.GetTotalWidth: Integer;
var
  I, TotalWidth: Integer;
begin
  TotalWidth := 0;
  if dgIndicator in FOptions then
    TotalWidth := FIndicatorWidth;
  
  for I := 0 to FColumns.Count - 1 do
    if FColumns[I].Visible then
      TotalWidth := TotalWidth + FColumns[I].Width;
  
  Result := TotalWidth;
end;

procedure TSkiaDBGridVCL.UpdateScrollBars;
var
  VisibleRows, TotalRows: Integer;
  TotalWidth, ClientWidth: Integer;
  SBWidth: Integer;
begin
  if not HandleAllocated then
    Exit;
    
  SBWidth := GetSystemMetrics(SM_CXVSCROLL);
  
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
      FScrollBarVert.PageSize := VisibleRows;
      FScrollBarVert.Position := FTopRow;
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
    FScrollBarHorz.PageSize := ClientWidth;
    FScrollBarHorz.Position := FHorzOffset;
  end
  else
    FScrollBarHorz.Visible := False;
end;

procedure TSkiaDBGridVCL.OnVertScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
begin
  FTopRow := ScrollPos;
  if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
  begin
    FDataLink.DataSet.MoveBy(ScrollPos - FDataLink.DataSet.RecNo + 1);
  end;
  InvalidateGrid;
end;

procedure TSkiaDBGridVCL.OnHorzScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
begin
  FHorzOffset := ScrollPos;
  InvalidateGrid;
end;

procedure TSkiaDBGridVCL.WMSize(var Message: TWMSize);
begin
  inherited;
  UpdateScrollBars;
end;

procedure TSkiaDBGridVCL.Resize;
begin
  inherited;
  UpdateScrollBars;
end;

procedure TSkiaDBGridVCL.Paint;
var
  Surface: ISkSurface;
  Canvas: ISkCanvas;
begin
  Surface := TSkSurface.MakeRaster(Width, Height);
  if Assigned(Surface) then
  begin
    Canvas := Surface.Canvas;
    DrawGrid(Canvas);
    
    // Draw surface to VCL canvas
    var Bitmap := TBitmap.Create;
    try
      Bitmap.SetSize(Width, Height);
      Surface.ReadPixels(TSkImageInfo.Create(Width, Height), Bitmap.ScanLine[Bitmap.Height - 1], 
        Bitmap.Width * 4, 0, 0);
      Self.Canvas.Draw(0, 0, Bitmap);
    finally
      Bitmap.Free;
    end;
  end;
end;

procedure TSkiaDBGridVCL.DrawGrid(ACanvas: ISkCanvas);
var
  Paint: ISkPaint;
  Rect: TRectF;
  I, J: Integer;
  X, Y: Single;
  VisibleRows: Integer;
  DataSet: TDataSet;
  BookMark: TBookmark;
begin
  // Clear background
  Paint := TSkPaint.Create;
  Paint.Color := Color;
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
    
    for I := 0 to FColumns.Count - 1 do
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
      
      for J := 0 to VisibleRows - 1 do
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
        for I := 0 to FColumns.Count - 1 do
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

procedure TSkiaDBGridVCL.DrawTitleCell(ACanvas: ISkCanvas; ACol: Integer; const ARect: TRectF);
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
    TextPaint.Color := FTitleFont.Color;
    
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

procedure TSkiaDBGridVCL.DrawIndicatorCell(ACanvas: ISkCanvas; ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
var
  Paint: ISkPaint;
  Path: ISkPath;
  CenterX, CenterY: Single;
begin
  // Draw background
  Paint := TSkPaint.Create;
  if gdSelected in AState then
    Paint.Color := FFixedColor
  else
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
    Paint.Color := $FF000000;
    ACanvas.DrawPath(Path, Paint);
  end;
end;

procedure TSkiaDBGridVCL.DrawDataCell(ACanvas: ISkCanvas; ACol, ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
var
  Paint: ISkPaint;
  TextPaint: ISkPaint;
  Font: ISkFont;
  Text: string;
  TextBounds: TRectF;
  X, Y: Single;
  Field: TField;
  BgColor: Cardinal;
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
      
      Font := TSkFont.Create(TSkTypeface.MakeDefault, Self.Font.Size);
      TextPaint := TSkPaint.Create;
      TextPaint.Color := Self.Font.Color;
      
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

procedure TSkiaDBGridVCL.DrawCell(ACanvas: ISkCanvas; ACol, ARow: Integer; const ARect: TRectF; AState: TSkiaDBGridDrawState);
begin
  // Generic cell drawing - can be overridden
end;

function TSkiaDBGridVCL.GetCellRect(ACol, ARow: Integer): TRect;
var
  X, Y: Integer;
  I: Integer;
begin
  X := 0;
  Y := 0;
  
  if dgTitles in FOptions then
    Y := FTitleHeight;
  
  if dgIndicator in FOptions then
    X := FIndicatorWidth;
  
  for I := 0 to ACol - 1 do
    if (I < FColumns.Count) and FColumns[I].Visible then
      X := X + FColumns[I].Width;
  
  Y := Y + ARow * FRowHeight;
  
  Result := TRect.Create(X - FHorzOffset, Y, X - FHorzOffset + FColumns[ACol].Width, Y + FRowHeight);
end;

procedure TSkiaDBGridVCL.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  CellX, CellY: Integer;
  I: Integer;
begin
  inherited;
  SetFocus;
  
  // Determine clicked cell
  CellY := Y;
  if dgTitles in FOptions then
  begin
    if CellY < FTitleHeight then
      Exit; // Clicked on title
    CellY := CellY - FTitleHeight;
  end;
  
  Row := CellY div FRowHeight;
  
  CellX := X + FHorzOffset;
  if dgIndicator in FOptions then
  begin
    if CellX < FIndicatorWidth then
      Exit; // Clicked on indicator
    CellX := CellX - FIndicatorWidth;
  end;
  
  Col := -1;
  var TotalWidth := 0;
  for I := 0 to FColumns.Count - 1 do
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
    
    if (dgEditing in FOptions) and (Button = mbLeft) and (ssDouble in Shift) then
      BeginEdit(Col, Row);
    
    InvalidateGrid;
  end;
end;

procedure TSkiaDBGridVCL.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited;
end;

procedure TSkiaDBGridVCL.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  
  if not Assigned(FDataLink.DataSet) or not FDataLink.DataSet.Active then
    Exit;
  
  case Key of
    VK_UP:
      begin
        FDataLink.DataSet.Prior;
        InvalidateGrid;
      end;
    VK_DOWN:
      begin
        FDataLink.DataSet.Next;
        InvalidateGrid;
      end;
    VK_LEFT:
      if FSelectedIndex > 0 then
      begin
        Dec(FSelectedIndex);
        InvalidateGrid;
      end;
    VK_RIGHT:
      if FSelectedIndex < FColumns.Count - 1 then
      begin
        Inc(FSelectedIndex);
        InvalidateGrid;
      end;
    VK_PRIOR: // Page Up
      begin
        FDataLink.DataSet.MoveBy(-GetVisibleRowCount);
        InvalidateGrid;
      end;
    VK_NEXT: // Page Down
      begin
        FDataLink.DataSet.MoveBy(GetVisibleRowCount);
        InvalidateGrid;
      end;
    VK_HOME:
      begin
        if ssCtrl in Shift then
          FDataLink.DataSet.First
        else
          FSelectedIndex := 0;
        InvalidateGrid;
      end;
    VK_END:
      begin
        if ssCtrl in Shift then
          FDataLink.DataSet.Last
        else
          FSelectedIndex := FColumns.Count - 1;
        InvalidateGrid;
      end;
    VK_F2, VK_RETURN:
      if dgEditing in FOptions then
        BeginEdit(FSelectedIndex, FDataLink.ActiveRecord);
    VK_DELETE:
      if (dgEditing in FOptions) and not (dgConfirmDelete in FOptions) or
         (MessageDlg('Delete record?', mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
        FDataLink.DataSet.Delete;
    VK_INSERT:
      if dgEditing in FOptions then
        FDataLink.DataSet.Insert;
  end;
end;

procedure TSkiaDBGridVCL.BeginEdit(ACol, ARow: Integer);
var
  CellRect: TRect;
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
  
  FEditControl.Left := CellRect.Left;
  FEditControl.Top := CellRect.Top;
  FEditControl.Width := CellRect.Width;
  FEditControl.Height := CellRect.Height;
  FEditControl.Text := Field.AsString;
  FEditControl.Visible := True;
  FEditControl.SetFocus;
  FEditControl.SelectAll;
  
  FEditing := True;
end;

procedure TSkiaDBGridVCL.EndEdit(Accept: Boolean);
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

procedure TSkiaDBGridVCL.InvalidateGrid;
begin
  if HandleAllocated then
    Invalidate;
end;

function TSkiaDBGridVCL.DataSetScrolled: Boolean;
begin
  Result := False;
  if Assigned(FDataLink.DataSet) and FDataLink.DataSet.Active then
    Result := True;
end;

end.
