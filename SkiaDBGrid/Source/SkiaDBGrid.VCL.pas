unit SkiaDBGrid.VCL;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, DB, DBCtrls,
  {$IFDEF SKIA}
  Skia, Skia.Vcl,
  {$ENDIF}
  SkiaDBGrid.Base, SkiaDBGrid.Renderer;

type
  TSkiaDBGridVCL = class(TSkiaDBGridBase)
  private
    FSkiaSurface: ISkSurface;
    FSkiaCanvas: ISkCanvas;
    FRenderer: TSkiaDBGridRenderer;
    FModernRenderer: TSkiaDBGridModernRenderer;
    FUseModernTheme: Boolean;
    FHoveredCell: TPoint;
    FResizingColumn: TSkiaDBGridColumn;
    FResizeStartX: Integer;
    FResizeStartWidth: Integer;
    
    // Windows messages
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure WMSetCursor(var Message: TWMSetCursor); message WM_SETCURSOR;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    
    procedure CreateSkiaSurface;
    procedure UpdateHoveredCell(X, Y: Integer);
    function IsOverColumnBorder(X, Y: Integer): Boolean;
    function GetColumnFromBorder(X: Integer): TSkiaDBGridColumn;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure Resize; override;
    
    // Mouse handling
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    
    // Keyboard handling
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    
    // Custom drawing
    procedure DrawSkiaContent;
    procedure DrawCells;
    procedure DrawHeaders;
    procedure DrawScrollBars;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Public methods
    procedure RefreshData;
    procedure AutoSizeColumns;
    procedure ExportToCSV(const FileName: string);
    procedure ExportToPDF(const FileName: string);
    procedure Print;
    
  published
    property UseModernTheme: Boolean read FUseModernTheme write FUseModernTheme default True;
  end;

  // Helper class for data export
  TSkiaDBGridExporter = class
  private
    FGrid: TSkiaDBGridVCL;
  public
    constructor Create(AGrid: TSkiaDBGridVCL);
    procedure ExportToCSV(const FileName: string);
    procedure ExportToPDF(const FileName: string);
    procedure ExportToExcel(const FileName: string);
  end;

procedure Register;

implementation

uses
  Math, Clipbrd, ComObj;

procedure Register;
begin
  RegisterComponents('Skia DBGrid', [TSkiaDBGridVCL]);
end;

{ TSkiaDBGridVCL }

constructor TSkiaDBGridVCL.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  FUseModernTheme := True;
  FHoveredCell := Point(-1, -1);
  FResizingColumn := nil;
  
  // Create renderers
  FRenderer := TSkiaDBGridRenderer.Create(Self);
  FModernRenderer := TSkiaDBGridModernRenderer.Create(Self);
  
  // Set control style for better performance
  ControlStyle := ControlStyle + [csOpaque, csDoubleClicks, csReplicatable];
  
  // Create Skia surface
  CreateSkiaSurface;
end;

destructor TSkiaDBGridVCL.Destroy;
begin
  FModernRenderer.Free;
  FRenderer.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridVCL.AutoSizeColumns;
var
  I: Integer;
  Column: TSkiaDBGridColumn;
  MaxWidth: Integer;
  TextWidth: Integer;
  Field: TField;
  Bookmark: TBookmark;
  RecCount: Integer;
  SampleCount: Integer;
begin
  if not Assigned(DataSource) or not Assigned(DataSource.DataSet) or 
     not DataSource.DataSet.Active then
    Exit;
    
  BeginUpdate;
  try
    Bookmark := DataSource.DataSet.GetBookmark;
    try
      RecCount := DataSource.DataSet.RecordCount;
      SampleCount := Min(RecCount, 100); // Sample first 100 records for performance
      
      for I := 0 to Columns.Count - 1 do
      begin
        Column := Columns[I];
        if not Column.Visible then
          Continue;
          
        Field := Column.GetField;
        if not Assigned(Field) then
          Continue;
          
        MaxWidth := Canvas.TextWidth(Column.Title) + 20; // Header width + padding
        
        // Sample data rows
        DataSource.DataSet.First;
        while not DataSource.DataSet.Eof and (DataSource.DataSet.RecNo <= SampleCount) do
        begin
          TextWidth := Canvas.TextWidth(Field.AsString) + 10; // Data width + padding
          if TextWidth > MaxWidth then
            MaxWidth := TextWidth;
          DataSource.DataSet.Next;
        end;
        
        // Apply constraints
        if MaxWidth < Column.MinWidth then
          MaxWidth := Column.MinWidth
        else if MaxWidth > Column.MaxWidth then
          MaxWidth := Column.MaxWidth;
          
        Column.Width := MaxWidth;
      end;
      
    finally
      if DataSource.DataSet.BookmarkValid(Bookmark) then
        DataSource.DataSet.GotoBookmark(Bookmark);
      DataSource.DataSet.FreeBookmark(Bookmark);
    end;
  finally
    EndUpdate;
  end;
end;

procedure TSkiaDBGridVCL.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TSkiaDBGridVCL.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHoveredCell := Point(-1, -1);
  Invalidate;
end;

procedure TSkiaDBGridVCL.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_CLIPCHILDREN;
  Params.ExStyle := Params.ExStyle or WS_EX_COMPOSITED;
end;

procedure TSkiaDBGridVCL.CreateSkiaSurface;
var
  Info: TSkImageInfo;
begin
  if (Width > 0) and (Height > 0) then
  begin
    Info := TSkImageInfo.Create(Width, Height, TSkColorType.BGRA8888, TSkAlphaType.Premul);
    FSkiaSurface := TSkSurface.MakeRaster(Info);
    if Assigned(FSkiaSurface) then
      FSkiaCanvas := FSkiaSurface.Canvas;
  end;
end;

procedure TSkiaDBGridVCL.DrawCells;
var
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  CellRect: TRectF;
  Field: TField;
  Text: string;
  DataRow: Integer;
  State: TGridDrawState;
  Bookmark: TBookmark;
  VisibleRows: Integer;
  CurrentRenderer: TSkiaDBGridRenderer;
begin
  if not Assigned(DataSource) or not Assigned(DataSource.DataSet) or 
     not DataSource.DataSet.Active then
    Exit;
    
  Columns := GetVisibleColumns;
  try
    VisibleRows := (ClientHeight - HeaderHeight) div RowHeight;
    
    // Choose renderer
    if FUseModernTheme then
      CurrentRenderer := FModernRenderer
    else
      CurrentRenderer := FRenderer;
      
    Bookmark := DataSource.DataSet.GetBookmark;
    try
      // Move to top visible record
      DataSource.DataSet.First;
      DataSource.DataSet.MoveBy(TopRow);
      
      DataRow := TopRow;
      J := 0;
      
      while not DataSource.DataSet.Eof and (J < VisibleRows) do
      begin
        for I := 0 to Columns.Count - 1 do
        begin
          Column := Columns[I];
          Field := Column.GetField;
          
          if Assigned(Field) then
            Text := Field.AsString
          else
            Text := '';
            
          CellRect := TRectF.Create(GetCellRect(I, DataRow));
          
          // Determine cell state
          State := [];
          if IsRowSelected(DataRow) then
            Include(State, gsSelected);
          if (FHoveredCell.X = I) and (FHoveredCell.Y = DataRow) then
            Include(State, gsFocused);
            
          // Draw cell
          if FUseModernTheme and (CurrentRenderer is TSkiaDBGridModernRenderer) then
          begin
            TSkiaDBGridModernRenderer(CurrentRenderer).DrawModernCell(
              CellRect, Text, Column.Color, Font.Color, Column.Font, 
              Column.Alignment, gsSelected in State, gsFocused in State);
          end
          else
          begin
            CurrentRenderer.DrawCell(CellRect, Text, Column.Color, Font.Color, 
                                   Column.Font, Column.Alignment, gsSelected in State);
          end;
          
          // Draw grid lines
          if GridLineWidth > 0 then
            CurrentRenderer.DrawGridLines(CellRect, GridLineColor, GridLineWidth);
        end;
        
        DataSource.DataSet.Next;
        Inc(DataRow);
        Inc(J);
      end;
      
    finally
      if DataSource.DataSet.BookmarkValid(Bookmark) then
        DataSource.DataSet.GotoBookmark(Bookmark);
      DataSource.DataSet.FreeBookmark(Bookmark);
    end;
    
  finally
    Columns.Free;
  end;
end;

procedure TSkiaDBGridVCL.DrawHeaders;
var
  I: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  HeaderRect: TRectF;
  CurrentRenderer: TSkiaDBGridRenderer;
begin
  Columns := GetVisibleColumns;
  try
    // Choose renderer
    if FUseModernTheme then
      CurrentRenderer := FModernRenderer
    else
      CurrentRenderer := FRenderer;
      
    for I := 0 to Columns.Count - 1 do
    begin
      Column := Columns[I];
      HeaderRect := TRectF.Create(GetHeaderRect(Column));
      
      if FUseModernTheme and (CurrentRenderer is TSkiaDBGridModernRenderer) then
      begin
        TSkiaDBGridModernRenderer(CurrentRenderer).DrawModernHeader(
          HeaderRect, Column.Title, Column.SortOrder, 
          (FHoveredCell.X = I) and (FHoveredCell.Y = -1));
      end
      else
      begin
        CurrentRenderer.DrawHeader(HeaderRect, Column.Title, HeaderColor, 
                                 HeaderFont.Color, HeaderFont, Column.SortOrder);
      end;
    end;
    
  finally
    Columns.Free;
  end;
end;

procedure TSkiaDBGridVCL.DrawScrollBars;
var
  ScrollRect: TRectF;
  ThumbRect: TRectF;
  CurrentRenderer: TSkiaDBGridRenderer;
begin
  // Choose renderer
  if FUseModernTheme then
    CurrentRenderer := FModernRenderer
  else
    CurrentRenderer := FRenderer;
    
  // Vertical scrollbar
  if VertScrollBar and (GetRecordCount > 0) then
  begin
    ScrollRect := TRectF.Create(ClientWidth - ScrollBarWidth, HeaderHeight, 
                               ClientWidth, ClientHeight);
    CurrentRenderer.DrawBackground(ScrollRect, clBtnFace);
    
    // Calculate thumb position and size
    ThumbRect := ScrollRect;
    ThumbRect.Inflate(-2, -2);
    // TODO: Calculate actual thumb position based on scroll position
    
    if FUseModernTheme then
      CurrentRenderer.DrawRoundedRect(ThumbRect, clScrollBar, 4)
    else
      CurrentRenderer.DrawBackground(ThumbRect, clScrollBar);
  end;
  
  // Horizontal scrollbar
  if HorzScrollBar then
  begin
    ScrollRect := TRectF.Create(0, ClientHeight - ScrollBarWidth, 
                               ClientWidth, ClientHeight);
    CurrentRenderer.DrawBackground(ScrollRect, clBtnFace);
    
    // Calculate thumb position and size
    ThumbRect := ScrollRect;
    ThumbRect.Inflate(-2, -2);
    // TODO: Calculate actual thumb position based on scroll position
    
    if FUseModernTheme then
      CurrentRenderer.DrawRoundedRect(ThumbRect, clScrollBar, 4)
    else
      CurrentRenderer.DrawBackground(ThumbRect, clScrollBar);
  end;
end;

procedure TSkiaDBGridVCL.DrawSkiaContent;
var
  CurrentRenderer: TSkiaDBGridRenderer;
begin
  if not Assigned(FSkiaCanvas) then
    Exit;
    
  // Choose renderer
  if FUseModernTheme then
    CurrentRenderer := FModernRenderer
  else
    CurrentRenderer := FRenderer;
    
  // Begin rendering
  CurrentRenderer.BeginRender(FSkiaCanvas, ClientWidth, ClientHeight);
  try
    // Clear background
    CurrentRenderer.DrawBackground(TRectF.Create(0, 0, ClientWidth, ClientHeight), Color);
    
    // Draw components
    DrawHeaders;
    DrawCells;
    DrawScrollBars;
    
  finally
    CurrentRenderer.EndRender;
  end;
end;

procedure TSkiaDBGridVCL.ExportToCSV(const FileName: string);
var
  Exporter: TSkiaDBGridExporter;
begin
  Exporter := TSkiaDBGridExporter.Create(Self);
  try
    Exporter.ExportToCSV(FileName);
  finally
    Exporter.Free;
  end;
end;

procedure TSkiaDBGridVCL.ExportToPDF(const FileName: string);
var
  Exporter: TSkiaDBGridExporter;
begin
  Exporter := TSkiaDBGridExporter.Create(Self);
  try
    Exporter.ExportToPDF(FileName);
  finally
    Exporter.Free;
  end;
end;

function TSkiaDBGridVCL.GetColumnFromBorder(X: Integer): TSkiaDBGridColumn;
var
  I: Integer;
  CurX: Integer;
  Columns: TList<TSkiaDBGridColumn>;
begin
  Result := nil;
  Columns := GetVisibleColumns;
  try
    CurX := 0;
    for I := 0 to Columns.Count - 1 do
    begin
      Inc(CurX, Columns[I].Width);
      if Abs(X - CurX) <= 3 then // 3 pixel tolerance
      begin
        Result := Columns[I];
        Break;
      end;
    end;
  finally
    Columns.Free;
  end;
end;

function TSkiaDBGridVCL.IsOverColumnBorder(X, Y: Integer): Boolean;
begin
  Result := (Y <= HeaderHeight) and Assigned(GetColumnFromBorder(X));
end;

procedure TSkiaDBGridVCL.KeyDown(var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_F5: RefreshData;
    VK_A: if ssCtrl in Shift then SelectAll;
    VK_C: if ssCtrl in Shift then
    begin
      // Copy selected data to clipboard
      // TODO: Implement clipboard copy
    end;
  end;
  
  inherited KeyDown(Key, Shift);
end;

procedure TSkiaDBGridVCL.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if IsOverColumnBorder(X, Y) then
    begin
      // Start column resize
      FResizingColumn := GetColumnFromBorder(X);
      if Assigned(FResizingColumn) then
      begin
        FResizeStartX := X;
        FResizeStartWidth := FResizingColumn.Width;
        SetCapture(Handle);
        Exit;
      end;
    end;
  end;
  
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TSkiaDBGridVCL.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewWidth: Integer;
begin
  // Handle column resizing
  if Assigned(FResizingColumn) and (GetCapture = Handle) then
  begin
    NewWidth := FResizeStartWidth + (X - FResizeStartX);
    if NewWidth >= FResizingColumn.MinWidth then
    begin
      FResizingColumn.Width := NewWidth;
      if Assigned(OnColumnResize) then
        OnColumnResize(Self, FResizingColumn);
    end;
    Exit;
  end;
  
  // Update hovered cell
  UpdateHoveredCell(X, Y);
  
  inherited MouseMove(Shift, X, Y);
end;

procedure TSkiaDBGridVCL.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if Assigned(FResizingColumn) then
  begin
    ReleaseCapture;
    FResizingColumn := nil;
  end;
  
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TSkiaDBGridVCL.Paint;
begin
  // Don't call inherited - we handle all painting
  if Assigned(FSkiaSurface) then
  begin
    DrawSkiaContent;
    
    // Draw to Windows DC
    var Image := FSkiaSurface.MakeImageSnapshot;
    if Assigned(Image) then
    begin
      var Bitmap := TSkBitmap.Create;
      try
        Bitmap.InstallPixels(Image.ImageInfo, Image.PeekPixels.Addr, Image.PeekPixels.RowBytes);
        Bitmap.DrawToCanvas(Canvas, Rect(0, 0, Width, Height));
      finally
        Bitmap.Free;
      end;
    end;
  end;
end;

procedure TSkiaDBGridVCL.Print;
begin
  // TODO: Implement printing functionality
  ShowMessage('Print functionality not yet implemented');
end;

procedure TSkiaDBGridVCL.RefreshData;
begin
  if Assigned(DataSource) and Assigned(DataSource.DataSet) then
  begin
    DataSource.DataSet.Refresh;
    Invalidate;
  end;
end;

procedure TSkiaDBGridVCL.Resize;
begin
  inherited Resize;
  CreateSkiaSurface;
end;

procedure TSkiaDBGridVCL.UpdateHoveredCell(X, Y: Integer);
var
  NewHoveredCell: TPoint;
  Column: TSkiaDBGridColumn;
  Row: Integer;
begin
  Column := ColumnFromX(X);
  Row := RowFromY(Y);
  
  if Assigned(Column) then
    NewHoveredCell.X := GetVisibleColumns.IndexOf(Column)
  else
    NewHoveredCell.X := -1;
    
  if Y <= HeaderHeight then
    NewHoveredCell.Y := -1 // Header row
  else
    NewHoveredCell.Y := Row;
    
  if (NewHoveredCell.X <> FHoveredCell.X) or (NewHoveredCell.Y <> FHoveredCell.Y) then
  begin
    FHoveredCell := NewHoveredCell;
    Invalidate;
  end;
end;

procedure TSkiaDBGridVCL.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1; // Don't erase background
end;

procedure TSkiaDBGridVCL.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS or DLGC_WANTCHARS;
end;

procedure TSkiaDBGridVCL.WMPaint(var Message: TWMPaint);
begin
  inherited;
end;

procedure TSkiaDBGridVCL.WMSetCursor(var Message: TWMSetCursor);
var
  P: TPoint;
begin
  GetCursorPos(P);
  P := ScreenToClient(P);
  
  if IsOverColumnBorder(P.X, P.Y) then
  begin
    SetCursor(LoadCursor(0, IDC_SIZEWE));
    Message.Result := 1;
  end
  else
    inherited;
end;

procedure TSkiaDBGridVCL.WMSize(var Message: TWMSize);
begin
  inherited;
  CreateSkiaSurface;
end;

{ TSkiaDBGridExporter }

constructor TSkiaDBGridExporter.Create(AGrid: TSkiaDBGridVCL);
begin
  inherited Create;
  FGrid := AGrid;
end;

procedure TSkiaDBGridExporter.ExportToCSV(const FileName: string);
var
  CSV: TStringList;
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  HeaderLine: string;
  DataLine: string;
  Field: TField;
  Bookmark: TBookmark;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  CSV := TStringList.Create;
  try
    Columns := FGrid.GetVisibleColumns;
    try
      // Write header
      HeaderLine := '';
      for I := 0 to Columns.Count - 1 do
      begin
        if I > 0 then
          HeaderLine := HeaderLine + ',';
        HeaderLine := HeaderLine + '"' + StringReplace(Columns[I].Title, '"', '""', [rfReplaceAll]) + '"';
      end;
      CSV.Add(HeaderLine);
      
      // Write data
      Bookmark := FGrid.DataSource.DataSet.GetBookmark;
      try
        FGrid.DataSource.DataSet.First;
        while not FGrid.DataSource.DataSet.Eof do
        begin
          DataLine := '';
          for I := 0 to Columns.Count - 1 do
          begin
            Column := Columns[I];
            Field := Column.GetField;
            
            if I > 0 then
              DataLine := DataLine + ',';
              
            if Assigned(Field) then
              DataLine := DataLine + '"' + StringReplace(Field.AsString, '"', '""', [rfReplaceAll]) + '"'
            else
              DataLine := DataLine + '""';
          end;
          CSV.Add(DataLine);
          FGrid.DataSource.DataSet.Next;
        end;
        
      finally
        if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
          FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
        FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
      end;
      
    finally
      Columns.Free;
    end;
    
    CSV.SaveToFile(FileName);
    
  finally
    CSV.Free;
  end;
end;

procedure TSkiaDBGridExporter.ExportToExcel(const FileName: string);
begin
  // TODO: Implement Excel export using OLE automation
  ShowMessage('Excel export not yet implemented');
end;

procedure TSkiaDBGridExporter.ExportToPDF(const FileName: string);
begin
  // TODO: Implement PDF export using Skia
  ShowMessage('PDF export not yet implemented');
end;

end.