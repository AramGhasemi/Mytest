unit SkiaDBGrid.FMX;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Graphics, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  FMX.Objects, FMX.Layouts, FMX.ScrollBox, FMX.Grid, Data.DB, Data.Bind.Components,
  Data.Bind.DBScope, Data.Bind.EngExt, Fmx.Bind.DBEngExt, System.Rtti,
  System.Bindings.Outputs, Fmx.Bind.Editors, Data.Bind.Grid,
  {$IFDEF SKIA}
  Skia, Skia.FMX,
  {$ENDIF}
  SkiaDBGrid.Base, SkiaDBGrid.Renderer;

type
  TSkiaDBGridFMX = class(TControl)
  private
    // Core components
    FDataSource: TDataSource;
    FColumns: TSkiaDBGridColumns;
    FRenderer: TSkiaDBGridRenderer;
    FModernRenderer: TSkiaDBGridModernRenderer;
    
    // Visual properties
    FGridLineWidth: Single;
    FGridLineColor: TAlphaColor;
    FHeaderHeight: Single;
    FRowHeight: Single;
    FAlternateRowColor: TAlphaColor;
    FSelectedRowColor: TAlphaColor;
    FHeaderColor: TAlphaColor;
    FHeaderFont: TFont;
    FUseModernTheme: Boolean;
    
    // Selection and navigation
    FSelectionMode: TSkiaDBGridSelectionMode;
    FSelectedRows: TList<Integer>;
    FCurrentRow: Integer;
    FCurrentCol: Integer;
    FTopRow: Integer;
    FLeftCol: Integer;
    
    // Interaction
    FHoveredCell: TPoint;
    FResizingColumn: TSkiaDBGridColumn;
    FResizeStartX: Single;
    FResizeStartWidth: Integer;
    FReadOnly: Boolean;
    FAllowColumnResize: Boolean;
    FAllowSorting: Boolean;
    
    // Events
    FOnCellDraw: TSkiaDBGridCellDrawEvent;
    FOnCellClick: TSkiaDBGridCellClickEvent;
    FOnColumnResize: TSkiaDBGridColumnResizeEvent;
    FOnSort: TSkiaDBGridSortEvent;
    
    // Scrolling
    FVertScrollBar: TScrollBar;
    FHorzScrollBar: TScrollBar;
    FScrollBarWidth: Single;
    
    // Internal
    FUpdateCount: Integer;
    FNeedRecalc: Boolean;
    
    // Property setters
    procedure SetDataSource(const Value: TDataSource);
    procedure SetColumns(const Value: TSkiaDBGridColumns);
    procedure SetGridLineColor(const Value: TAlphaColor);
    procedure SetGridLineWidth(const Value: Single);
    procedure SetHeaderHeight(const Value: Single);
    procedure SetRowHeight(const Value: Single);
    procedure SetHeaderFont(const Value: TFont);
    procedure SetUseModernTheme(const Value: Boolean);
    
    // Data handling
    procedure DataChanged;
    procedure RecordChanged(Field: TField);
    
    // Internal methods
    procedure CreateScrollBars;
    procedure UpdateScrollBars;
    procedure CalcSizesNeeded;
    function GetVisibleColumns: TList<TSkiaDBGridColumn>;
    function GetColumnRect(Column: TSkiaDBGridColumn): TRectF;
    function GetCellRect(Col, Row: Integer): TRectF;
    function GetHeaderRect(Column: TSkiaDBGridColumn): TRectF;
    function ColumnFromX(X: Single): TSkiaDBGridColumn;
    function RowFromY(Y: Single): Integer;
    function GetRecordCount: Integer;
    function IsOverColumnBorder(X, Y: Single): Boolean;
    function GetColumnFromBorder(X: Single): TSkiaDBGridColumn;
    procedure UpdateHoveredCell(X, Y: Single);
    
  protected
    // FMX overrides
    procedure Paint; override;
    procedure Resize; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    
    // Mouse handling
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Single); override;
    procedure MouseWheel(Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean); override;
    
    // Keyboard handling
    procedure KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState); override;
    
    // Touch handling (for mobile platforms)
    procedure CMGesture(var EventInfo: TGestureEventInfo); override;
    
    // Drawing methods
    procedure DrawSkiaContent(Canvas: ISkCanvas);
    procedure DrawCells(Canvas: ISkCanvas);
    procedure DrawHeaders(Canvas: ISkCanvas);
    procedure DrawScrollBars(Canvas: ISkCanvas);
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Public methods
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure RefreshData;
    procedure AutoSizeColumns;
    
    // Navigation
    procedure First;
    procedure Last;
    procedure Next;
    procedure Prior;
    procedure MoveBy(Distance: Integer);
    
    // Selection
    procedure SelectAll;
    procedure ClearSelection;
    procedure SelectRow(Row: Integer; Extend: Boolean = False);
    function IsRowSelected(Row: Integer): Boolean;
    
    // Sorting
    procedure SortByColumn(Column: TSkiaDBGridColumn; Order: TSkiaDBGridSortOrder);
    
    // Export
    procedure ExportToCSV(const FileName: string);
    procedure SaveToStream(Stream: TStream; Format: string = 'CSV');
    
    // Properties
    property DataSource: TDataSource read FDataSource write SetDataSource;
    property CurrentRow: Integer read FCurrentRow;
    property CurrentCol: Integer read FCurrentCol;
    property SelectedRows: TList<Integer> read FSelectedRows;
    property RecordCount: Integer read GetRecordCount;
    
  published
    // Visual properties
    property Columns: TSkiaDBGridColumns read FColumns write SetColumns;
    property GridLineWidth: Single read FGridLineWidth write SetGridLineWidth;
    property GridLineColor: TAlphaColor read FGridLineColor write SetGridLineColor;
    property HeaderHeight: Single read FHeaderHeight write SetHeaderHeight;
    property RowHeight: Single read FRowHeight write SetRowHeight;
    property AlternateRowColor: TAlphaColor read FAlternateRowColor write FAlternateRowColor;
    property SelectedRowColor: TAlphaColor read FSelectedRowColor write FSelectedRowColor;
    property HeaderColor: TAlphaColor read FHeaderColor write FHeaderColor;
    property HeaderFont: TFont read FHeaderFont write SetHeaderFont;
    property UseModernTheme: Boolean read FUseModernTheme write SetUseModernTheme default True;
    
    // Selection
    property SelectionMode: TSkiaDBGridSelectionMode read FSelectionMode write FSelectionMode default smSingle;
    
    // Behavior
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property AllowColumnResize: Boolean read FAllowColumnResize write FAllowColumnResize default True;
    property AllowSorting: Boolean read FAllowSorting write FAllowSorting default True;
    
    // Events
    property OnCellDraw: TSkiaDBGridCellDrawEvent read FOnCellDraw write FOnCellDraw;
    property OnCellClick: TSkiaDBGridCellClickEvent read FOnCellClick write FOnCellClick;
    property OnColumnResize: TSkiaDBGridColumnResizeEvent read FOnColumnResize write FOnColumnResize;
    property OnSort: TSkiaDBGridSortEvent read FOnSort write FOnSort;
    
    // Standard control properties
    property Align;
    property Anchors;
    property ClipChildren default True;
    property ClipParent default False;
    property Cursor default crDefault;
    property DragMode default dmManual;
    property EnableDragHighlight default True;
    property Enabled default True;
    property Locked default False;
    property Height;
    property HitTest default True;
    property Padding;
    property Opacity;
    property Margins;
    property PopupMenu;
    property Position;
    property RotationAngle;
    property RotationCenter;
    property Scale;
    property Size;
    property TouchTargetExpansion;
    property Visible default True;
    property Width;
    
    // Events
    property OnApplyStyleLookup;
    property OnDragEnter;
    property OnDragLeave;
    property OnDragOver;
    property OnDragDrop;
    property OnClick;
    property OnDblClick;
    property OnEnter;
    property OnExit;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnKeyDown;
    property OnKeyUp;
    property OnCanFocus;
    property OnPainting;
    property OnPaint;
    property OnResize;
  end;

  // FMX-specific exporter
  TSkiaDBGridFMXExporter = class
  private
    FGrid: TSkiaDBGridFMX;
  public
    constructor Create(AGrid: TSkiaDBGridFMX);
    procedure ExportToCSV(const FileName: string);
    procedure ExportToPDF(const FileName: string);
    procedure SaveToStream(Stream: TStream; Format: string = 'CSV');
  end;

procedure Register;

implementation

uses
  System.Math, System.IOUtils, FMX.Platform;

procedure Register;
begin
  RegisterComponents('Skia DBGrid', [TSkiaDBGridFMX]);
end;

{ TSkiaDBGridFMX }

constructor TSkiaDBGridFMX.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  // Initialize collections
  FColumns := TSkiaDBGridColumns.Create(nil); // Will be set properly later
  FSelectedRows := TList<Integer>.Create;
  
  // Initialize visual properties
  FGridLineWidth := 1;
  FGridLineColor := TAlphaColorRec.Silver;
  FHeaderHeight := 32;
  FRowHeight := 24;
  FAlternateRowColor := TAlphaColorRec.Null;
  FSelectedRowColor := TAlphaColorRec.Highlight;
  FHeaderColor := TAlphaColorRec.Lightgray;
  FHeaderFont := TFont.Create;
  FHeaderFont.Family := 'Segoe UI';
  FHeaderFont.Size := 12;
  FUseModernTheme := True;
  
  // Initialize behavior
  FSelectionMode := smSingle;
  FReadOnly := False;
  FAllowColumnResize := True;
  FAllowSorting := True;
  FScrollBarWidth := 16;
  
  // Initialize state
  FCurrentRow := -1;
  FCurrentCol := -1;
  FTopRow := 0;
  FLeftCol := 0;
  FUpdateCount := 0;
  FNeedRecalc := True;
  FHoveredCell := Point(-1, -1);
  
  // Create renderers
  FRenderer := TSkiaDBGridRenderer.Create(nil);
  FModernRenderer := TSkiaDBGridModernRenderer.Create(nil);
  
  // Set default size
  Width := 400;
  Height := 300;
  
  // Set control properties
  CanFocus := True;
  ClipChildren := True;
  HitTest := True;
  
  // Create scroll bars
  CreateScrollBars;
end;

destructor TSkiaDBGridFMX.Destroy;
begin
  FVertScrollBar.Free;
  FHorzScrollBar.Free;
  FModernRenderer.Free;
  FRenderer.Free;
  FSelectedRows.Free;
  FColumns.Free;
  FHeaderFont.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridFMX.AutoSizeColumns;
var
  I: Integer;
  Column: TSkiaDBGridColumn;
  MaxWidth: Single;
  TextWidth: Single;
  Field: TField;
  Bookmark: TBookmark;
  RecCount: Integer;
  SampleCount: Integer;
  TextLayout: TTextLayout;
begin
  if not Assigned(DataSource) or not Assigned(DataSource.DataSet) or 
     not DataSource.DataSet.Active then
    Exit;
    
  BeginUpdate;
  try
    TextLayout := TTextLayoutManager.DefaultTextLayout.Create;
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
            
          // Measure header text
          TextLayout.BeginUpdate;
          TextLayout.Font.Assign(FHeaderFont);
          TextLayout.Text := Column.Title;
          TextLayout.EndUpdate;
          MaxWidth := TextLayout.TextRect.Width + 20; // Header width + padding
          
          // Sample data rows
          DataSource.DataSet.First;
          while not DataSource.DataSet.Eof and (DataSource.DataSet.RecNo <= SampleCount) do
          begin
            TextLayout.BeginUpdate;
            TextLayout.Font.Assign(Column.Font);
            TextLayout.Text := Field.AsString;
            TextLayout.EndUpdate;
            TextWidth := TextLayout.TextRect.Width + 10; // Data width + padding
            
            if TextWidth > MaxWidth then
              MaxWidth := TextWidth;
            DataSource.DataSet.Next;
          end;
          
          // Apply constraints
          if MaxWidth < Column.MinWidth then
            MaxWidth := Column.MinWidth
          else if MaxWidth > Column.MaxWidth then
            MaxWidth := Column.MaxWidth;
            
          Column.Width := Round(MaxWidth);
        end;
        
      finally
        if DataSource.DataSet.BookmarkValid(Bookmark) then
          DataSource.DataSet.GotoBookmark(Bookmark);
        DataSource.DataSet.FreeBookmark(Bookmark);
      end;
    finally
      TextLayout.Free;
    end;
  finally
    EndUpdate;
  end;
end;

procedure TSkiaDBGridFMX.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TSkiaDBGridFMX.CalcSizesNeeded;
begin
  if FNeedRecalc then
  begin
    UpdateScrollBars;
    FNeedRecalc := False;
  end;
end;

procedure TSkiaDBGridFMX.ClearSelection;
begin
  FSelectedRows.Clear;
  Repaint;
end;

procedure TSkiaDBGridFMX.CMGesture(var EventInfo: TGestureEventInfo);
begin
  // Handle touch gestures for mobile platforms
  case EventInfo.GestureID of
    igiPan:
      begin
        // Handle panning for scrolling
        if EventInfo.Flags and TInteractiveGestureFlag.gfBegin <> 0 then
        begin
          // Start pan
        end
        else if EventInfo.Flags and TInteractiveGestureFlag.gfEnd <> 0 then
        begin
          // End pan
        end
        else
        begin
          // Continue pan - scroll the grid
          FTopRow := Max(0, FTopRow - Round(EventInfo.Distance / FRowHeight));
          Repaint;
        end;
      end;
    igiZoom:
      begin
        // Handle pinch-to-zoom (could adjust row height or font size)
        // Not implemented in this version
      end;
  end;
  inherited CMGesture(EventInfo);
end;

function TSkiaDBGridFMX.ColumnFromX(X: Single): TSkiaDBGridColumn;
var
  I: Integer;
  CurX: Single;
  Columns: TList<TSkiaDBGridColumn>;
begin
  Result := nil;
  Columns := GetVisibleColumns;
  try
    CurX := 0;
    for I := 0 to Columns.Count - 1 do
    begin
      CurX := CurX + Columns[I].Width;
      if X <= CurX then
      begin
        Result := Columns[I];
        Break;
      end;
    end;
  finally
    Columns.Free;
  end;
end;

procedure TSkiaDBGridFMX.CreateScrollBars;
begin
  // Vertical scroll bar
  FVertScrollBar := TScrollBar.Create(Self);
  FVertScrollBar.Parent := Self;
  FVertScrollBar.Orientation := TOrientation.Vertical;
  FVertScrollBar.Align := TAlignLayout.Right;
  FVertScrollBar.Width := FScrollBarWidth;
  FVertScrollBar.OnChange := procedure(Sender: TObject)
    begin
      FTopRow := Round(FVertScrollBar.Value);
      Repaint;
    end;
    
  // Horizontal scroll bar
  FHorzScrollBar := TScrollBar.Create(Self);
  FHorzScrollBar.Parent := Self;
  FHorzScrollBar.Orientation := TOrientation.Horizontal;
  FHorzScrollBar.Align := TAlignLayout.Bottom;
  FHorzScrollBar.Height := FScrollBarWidth;
  FHorzScrollBar.OnChange := procedure(Sender: TObject)
    begin
      FLeftCol := Round(FHorzScrollBar.Value);
      Repaint;
    end;
end;

procedure TSkiaDBGridFMX.DataChanged;
begin
  FNeedRecalc := True;
  if FUpdateCount = 0 then
    Repaint;
end;

procedure TSkiaDBGridFMX.DoEnter;
begin
  inherited DoEnter;
  Repaint;
end;

procedure TSkiaDBGridFMX.DoExit;
begin
  inherited DoExit;
  Repaint;
end;

procedure TSkiaDBGridFMX.DrawCells(Canvas: ISkCanvas);
var
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  CellRect: TRectF;
  Field: TField;
  Text: string;
  DataRow: Integer;
  Selected: Boolean;
  Hovered: Boolean;
  Bookmark: TBookmark;
  VisibleRows: Integer;
  CurrentRenderer: TSkiaDBGridRenderer;
begin
  if not Assigned(DataSource) or not Assigned(DataSource.DataSet) or 
     not DataSource.DataSet.Active then
    Exit;
    
  Columns := GetVisibleColumns;
  try
    VisibleRows := Trunc((Height - HeaderHeight - FScrollBarWidth) / RowHeight);
    
    // Choose renderer
    if FUseModernTheme then
      CurrentRenderer := FModernRenderer
    else
      CurrentRenderer := FRenderer;
      
    CurrentRenderer.BeginRender(Canvas, Width, Height);
    try
      Bookmark := DataSource.DataSet.GetBookmark;
      try
        // Move to top visible record
        DataSource.DataSet.First;
        DataSource.DataSet.MoveBy(FTopRow);
        
        DataRow := FTopRow;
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
              
            CellRect := GetCellRect(I, DataRow);
            
            // Determine cell state
            Selected := IsRowSelected(DataRow);
            Hovered := (FHoveredCell.X = I) and (FHoveredCell.Y = DataRow);
            
            // Draw cell
            if FUseModernTheme and (CurrentRenderer is TSkiaDBGridModernRenderer) then
            begin
              TSkiaDBGridModernRenderer(CurrentRenderer).DrawModernCell(
                CellRect, Text, TColorRec.ColorToRGB(Column.Color), 
                TColorRec.ColorToRGB(Font.Color), Column.Font, 
                Column.Alignment, Selected, Hovered);
            end
            else
            begin
              CurrentRenderer.DrawCell(CellRect, Text, 
                                     TColorRec.ColorToRGB(Column.Color), 
                                     TColorRec.ColorToRGB(Font.Color), 
                                     Column.Font, Column.Alignment, Selected);
            end;
            
            // Draw grid lines
            if FGridLineWidth > 0 then
              CurrentRenderer.DrawGridLines(CellRect, 
                                          TColorRec.ColorToRGB(FGridLineColor), 
                                          FGridLineWidth);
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
      CurrentRenderer.EndRender;
    end;
    
  finally
    Columns.Free;
  end;
end;

procedure TSkiaDBGridFMX.DrawHeaders(Canvas: ISkCanvas);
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
      
    CurrentRenderer.BeginRender(Canvas, Width, Height);
    try
      for I := 0 to Columns.Count - 1 do
      begin
        Column := Columns[I];
        HeaderRect := GetHeaderRect(Column);
        
        if FUseModernTheme and (CurrentRenderer is TSkiaDBGridModernRenderer) then
        begin
          TSkiaDBGridModernRenderer(CurrentRenderer).DrawModernHeader(
            HeaderRect, Column.Title, Column.SortOrder, 
            (FHoveredCell.X = I) and (FHoveredCell.Y = -1));
        end
        else
        begin
          CurrentRenderer.DrawHeader(HeaderRect, Column.Title, 
                                   TColorRec.ColorToRGB(FHeaderColor), 
                                   TColorRec.ColorToRGB(FHeaderFont.Color), 
                                   FHeaderFont, Column.SortOrder);
        end;
      end;
    finally
      CurrentRenderer.EndRender;
    end;
    
  finally
    Columns.Free;
  end;
end;

procedure TSkiaDBGridFMX.DrawScrollBars(Canvas: ISkCanvas);
begin
  // Scroll bars are handled by FMX controls, no custom drawing needed
end;

procedure TSkiaDBGridFMX.DrawSkiaContent(Canvas: ISkCanvas);
var
  CurrentRenderer: TSkiaDBGridRenderer;
begin
  // Choose renderer
  if FUseModernTheme then
    CurrentRenderer := FModernRenderer
  else
    CurrentRenderer := FRenderer;
    
  // Begin rendering
  CurrentRenderer.BeginRender(Canvas, Width, Height);
  try
    // Clear background
    CurrentRenderer.DrawBackground(RectF(0, 0, Width, Height), 
                                 TColorRec.ColorToRGB(Fill.Color));
    
    // Draw components
    DrawHeaders(Canvas);
    DrawCells(Canvas);
    
  finally
    CurrentRenderer.EndRender;
  end;
end;

procedure TSkiaDBGridFMX.EndUpdate;
begin
  if FUpdateCount > 0 then
  begin
    Dec(FUpdateCount);
    if FUpdateCount = 0 then
    begin
      CalcSizesNeeded;
      Repaint;
    end;
  end;
end;

procedure TSkiaDBGridFMX.ExportToCSV(const FileName: string);
var
  Exporter: TSkiaDBGridFMXExporter;
begin
  Exporter := TSkiaDBGridFMXExporter.Create(Self);
  try
    Exporter.ExportToCSV(FileName);
  finally
    Exporter.Free;
  end;
end;

procedure TSkiaDBGridFMX.First;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.First;
    FCurrentRow := 0;
    FTopRow := 0;
    Repaint;
  end;
end;

function TSkiaDBGridFMX.GetCellRect(Col, Row: Integer): TRectF;
var
  Columns: TList<TSkiaDBGridColumn>;
  I: Integer;
begin
  Result := RectF(0, 0, 0, 0);
  
  if (Col < 0) or (Row < 0) then
    Exit;
    
  Columns := GetVisibleColumns;
  try
    if Col >= Columns.Count then
      Exit;
      
    // Calculate X position
    Result.Left := 0;
    for I := 0 to Col - 1 do
      Result.Left := Result.Left + Columns[I].Width;
      
    Result.Right := Result.Left + Columns[Col].Width;
    
    // Calculate Y position
    Result.Top := FHeaderHeight + (Row - FTopRow) * FRowHeight;
    Result.Bottom := Result.Top + FRowHeight;
    
  finally
    Columns.Free;
  end;
end;

function TSkiaDBGridFMX.GetColumnFromBorder(X: Single): TSkiaDBGridColumn;
var
  I: Integer;
  CurX: Single;
  Columns: TList<TSkiaDBGridColumn>;
begin
  Result := nil;
  Columns := GetVisibleColumns;
  try
    CurX := 0;
    for I := 0 to Columns.Count - 1 do
    begin
      CurX := CurX + Columns[I].Width;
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

function TSkiaDBGridFMX.GetColumnRect(Column: TSkiaDBGridColumn): TRectF;
var
  Columns: TList<TSkiaDBGridColumn>;
  I: Integer;
begin
  Result := RectF(0, 0, 0, 0);
  
  Columns := GetVisibleColumns;
  try
    I := Columns.IndexOf(Column);
    if I >= 0 then
    begin
      Result.Left := 0;
      while I > 0 do
      begin
        Dec(I);
        Result.Left := Result.Left + Columns[I].Width;
      end;
      Result.Right := Result.Left + Column.Width;
      Result.Top := 0;
      Result.Bottom := Height;
    end;
  finally
    Columns.Free;
  end;
end;

function TSkiaDBGridFMX.GetHeaderRect(Column: TSkiaDBGridColumn): TRectF;
begin
  Result := GetColumnRect(Column);
  Result.Bottom := FHeaderHeight;
end;

function TSkiaDBGridFMX.GetRecordCount: Integer;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
    Result := FDataSource.DataSet.RecordCount
  else
    Result := 0;
end;

function TSkiaDBGridFMX.GetVisibleColumns: TList<TSkiaDBGridColumn>;
var
  I: Integer;
begin
  Result := TList<TSkiaDBGridColumn>.Create;
  for I := 0 to FColumns.Count - 1 do
    if FColumns[I].Visible then
      Result.Add(FColumns[I]);
end;

function TSkiaDBGridFMX.IsOverColumnBorder(X, Y: Single): Boolean;
begin
  Result := FAllowColumnResize and (Y <= FHeaderHeight) and 
            Assigned(GetColumnFromBorder(X));
end;

function TSkiaDBGridFMX.IsRowSelected(Row: Integer): Boolean;
begin
  Result := FSelectedRows.Contains(Row);
end;

procedure TSkiaDBGridFMX.KeyDown(var Key: Word; var KeyChar: WideChar;
  Shift: TShiftState);
begin
  case Key of
    vkUp: Prior;
    vkDown: Next;
    vkHome: First;
    vkEnd: Last;
    vkPrior: MoveBy(-10);
    vkNext: MoveBy(10);
    vkF5: RefreshData;
  end;
  
  if (KeyChar = 'A') and (ssCtrl in Shift) then
  begin
    SelectAll;
    KeyChar := #0;
  end;
  
  inherited KeyDown(Key, KeyChar, Shift);
end;

procedure TSkiaDBGridFMX.Last;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Last;
    FCurrentRow := GetRecordCount - 1;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Single);
var
  Column: TSkiaDBGridColumn;
  Row: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  
  if not IsFocused then
    SetFocus;
    
  if Button = TMouseButton.mbLeft then
  begin
    if IsOverColumnBorder(X, Y) then
    begin
      // Start column resize
      FResizingColumn := GetColumnFromBorder(X);
      if Assigned(FResizingColumn) then
      begin
        FResizeStartX := X;
        FResizeStartWidth := FResizingColumn.Width;
        Exit;
      end;
    end;
    
    if Y < FHeaderHeight then
    begin
      // Header click - sorting
      Column := ColumnFromX(X);
      if Assigned(Column) and FAllowSorting then
      begin
        if Column.SortOrder = soAscending then
          SortByColumn(Column, soDescending)
        else
          SortByColumn(Column, soAscending);
      end;
    end
    else
    begin
      // Cell click
      Column := ColumnFromX(X);
      Row := RowFromY(Y);
      
      if Assigned(Column) and (Row >= 0) then
      begin
        SelectRow(Row, ssShift in Shift);
        FCurrentCol := GetVisibleColumns.IndexOf(Column);
        FCurrentRow := Row;
        
        if Assigned(FOnCellClick) then
          FOnCellClick(Self, Column, Row);
      end;
    end;
  end;
end;

procedure TSkiaDBGridFMX.MouseMove(Shift: TShiftState; X, Y: Single);
var
  NewWidth: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  
  // Handle column resizing
  if Assigned(FResizingColumn) then
  begin
    NewWidth := FResizeStartWidth + Round(X - FResizeStartX);
    if NewWidth >= FResizingColumn.MinWidth then
    begin
      FResizingColumn.Width := NewWidth;
      if Assigned(FOnColumnResize) then
        FOnColumnResize(Self, FResizingColumn);
    end;
    Exit;
  end;
  
  // Update cursor for column resizing
  if IsOverColumnBorder(X, Y) then
    Cursor := crSizeWE
  else
    Cursor := crDefault;
  
  // Update hovered cell
  UpdateHoveredCell(X, Y);
end;

procedure TSkiaDBGridFMX.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Single);
begin
  inherited MouseUp(Button, Shift, X, Y);
  
  if Assigned(FResizingColumn) then
    FResizingColumn := nil;
end;

procedure TSkiaDBGridFMX.MouseWheel(Shift: TShiftState; WheelDelta: Integer;
  var Handled: Boolean);
var
  Delta: Integer;
begin
  inherited MouseWheel(Shift, WheelDelta, Handled);
  
  if not Handled then
  begin
    Delta := -Sign(WheelDelta) * 3; // Scroll 3 rows at a time
    MoveBy(Delta);
    Handled := True;
  end;
end;

procedure TSkiaDBGridFMX.MoveBy(Distance: Integer);
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.MoveBy(Distance);
    Inc(FCurrentRow, Distance);
    if FCurrentRow < 0 then
      FCurrentRow := 0
    else if FCurrentRow >= GetRecordCount then
      FCurrentRow := GetRecordCount - 1;
      
    // Update top row for scrolling
    if FCurrentRow < FTopRow then
      FTopRow := FCurrentRow
    else if FCurrentRow >= FTopRow + Trunc((Height - FHeaderHeight) / FRowHeight) then
      FTopRow := FCurrentRow - Trunc((Height - FHeaderHeight) / FRowHeight) + 1;
      
    UpdateScrollBars;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.Next;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Next;
    if not FDataSource.DataSet.Eof then
      Inc(FCurrentRow);
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.Paint;
var
  SkCanvas: ISkCanvas;
begin
  inherited Paint;
  
  // Get Skia canvas from FMX
  if Canvas.BeginScene then
  try
    SkCanvas := TSkCanvasCustom.WrapCanvas(Canvas);
    if Assigned(SkCanvas) then
      DrawSkiaContent(SkCanvas);
  finally
    Canvas.EndScene;
  end;
end;

procedure TSkiaDBGridFMX.Prior;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Prior;
    if not FDataSource.DataSet.Bof then
      Dec(FCurrentRow);
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.RecordChanged(Field: TField);
begin
  if FUpdateCount = 0 then
    Repaint;
end;

procedure TSkiaDBGridFMX.RefreshData;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Refresh;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.Resize;
begin
  inherited Resize;
  FNeedRecalc := True;
  UpdateScrollBars;
end;

function TSkiaDBGridFMX.RowFromY(Y: Single): Integer;
begin
  if Y < FHeaderHeight then
    Result := -1
  else
    Result := FTopRow + Trunc((Y - FHeaderHeight) / FRowHeight);
end;

procedure TSkiaDBGridFMX.SaveToStream(Stream: TStream; Format: string);
var
  Exporter: TSkiaDBGridFMXExporter;
begin
  Exporter := TSkiaDBGridFMXExporter.Create(Self);
  try
    Exporter.SaveToStream(Stream, Format);
  finally
    Exporter.Free;
  end;
end;

procedure TSkiaDBGridFMX.SelectAll;
var
  I: Integer;
begin
  if FSelectionMode = smMultiple then
  begin
    FSelectedRows.Clear;
    for I := 0 to GetRecordCount - 1 do
      FSelectedRows.Add(I);
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SelectRow(Row: Integer; Extend: Boolean);
begin
  case FSelectionMode of
    smSingle:
      begin
        FSelectedRows.Clear;
        FSelectedRows.Add(Row);
      end;
    smMultiple:
      begin
        if not Extend then
          FSelectedRows.Clear;
        if FSelectedRows.Contains(Row) then
          FSelectedRows.Remove(Row)
        else
          FSelectedRows.Add(Row);
      end;
    smRange:
      begin
        // TODO: Implement range selection
        FSelectedRows.Clear;
        FSelectedRows.Add(Row);
      end;
  end;
  Repaint;
end;

procedure TSkiaDBGridFMX.SetColumns(const Value: TSkiaDBGridColumns);
begin
  FColumns.Assign(Value);
end;

procedure TSkiaDBGridFMX.SetDataSource(const Value: TDataSource);
begin
  if FDataSource <> Value then
  begin
    FDataSource := Value;
    FNeedRecalc := True;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SetGridLineColor(const Value: TAlphaColor);
begin
  if FGridLineColor <> Value then
  begin
    FGridLineColor := Value;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SetGridLineWidth(const Value: Single);
begin
  if FGridLineWidth <> Value then
  begin
    FGridLineWidth := Value;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SetHeaderFont(const Value: TFont);
begin
  FHeaderFont.Assign(Value);
  Repaint;
end;

procedure TSkiaDBGridFMX.SetHeaderHeight(const Value: Single);
begin
  if FHeaderHeight <> Value then
  begin
    FHeaderHeight := Value;
    FNeedRecalc := True;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SetRowHeight(const Value: Single);
begin
  if FRowHeight <> Value then
  begin
    FRowHeight := Value;
    FNeedRecalc := True;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SetUseModernTheme(const Value: Boolean);
begin
  if FUseModernTheme <> Value then
  begin
    FUseModernTheme := Value;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.SortByColumn(Column: TSkiaDBGridColumn;
  Order: TSkiaDBGridSortOrder);
begin
  // Clear other column sort orders
  for var I := 0 to FColumns.Count - 1 do
    if FColumns[I] <> Column then
      FColumns[I].FSortOrder := soNone;
      
  Column.FSortOrder := Order;
  
  if Assigned(FOnSort) then
    FOnSort(Self, Column, Order);
    
  Repaint;
end;

procedure TSkiaDBGridFMX.UpdateHoveredCell(X, Y: Single);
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
    
  if Y <= FHeaderHeight then
    NewHoveredCell.Y := -1 // Header row
  else
    NewHoveredCell.Y := Row;
    
  if (NewHoveredCell.X <> FHoveredCell.X) or (NewHoveredCell.Y <> FHoveredCell.Y) then
  begin
    FHoveredCell := NewHoveredCell;
    Repaint;
  end;
end;

procedure TSkiaDBGridFMX.UpdateScrollBars;
var
  RecCount: Integer;
  VisibleRows: Integer;
begin
  RecCount := GetRecordCount;
  VisibleRows := Trunc((Height - FHeaderHeight - FScrollBarWidth) / FRowHeight);
  
  // Update vertical scrollbar
  if RecCount > VisibleRows then
  begin
    FVertScrollBar.Visible := True;
    FVertScrollBar.Min := 0;
    FVertScrollBar.Max := RecCount - VisibleRows;
    FVertScrollBar.Value := FTopRow;
    FVertScrollBar.ViewportSize := VisibleRows;
  end
  else
  begin
    FVertScrollBar.Visible := False;
    FTopRow := 0;
  end;
  
  // TODO: Implement horizontal scrollbar logic
  FHorzScrollBar.Visible := False;
end;

{ TSkiaDBGridFMXExporter }

constructor TSkiaDBGridFMXExporter.Create(AGrid: TSkiaDBGridFMX);
begin
  inherited Create;
  FGrid := AGrid;
end;

procedure TSkiaDBGridFMXExporter.ExportToCSV(const FileName: string);
var
  FileStream: TFileStream;
begin
  FileStream := TFileStream.Create(FileName, fmCreate);
  try
    SaveToStream(FileStream, 'CSV');
  finally
    FileStream.Free;
  end;
end;

procedure TSkiaDBGridFMXExporter.ExportToPDF(const FileName: string);
begin
  // TODO: Implement PDF export using Skia
  raise Exception.Create('PDF export not yet implemented');
end;

procedure TSkiaDBGridFMXExporter.SaveToStream(Stream: TStream; Format: string);
var
  CSV: TStringList;
  I: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  HeaderLine: string;
  DataLine: string;
  Field: TField;
  Bookmark: TBookmark;
  Data: TBytes;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  if SameText(Format, 'CSV') then
  begin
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
      
      Data := TEncoding.UTF8.GetBytes(CSV.Text);
      Stream.WriteBuffer(Data, Length(Data));
      
    finally
      CSV.Free;
    end;
  end
  else
    raise Exception.CreateFmt('Unsupported format: %s', [Format]);
end;

end.