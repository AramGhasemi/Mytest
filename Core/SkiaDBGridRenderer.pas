unit SkiaDBGridRenderer;

interface

uses
  System.Classes, System.Types, System.UITypes, System.Generics.Collections,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridRenderer = class(TComponent)
  private
    FGrid: TSkiaDBGridCore;
    FCanvas: TSkiaCanvas;
    FClientRect: TRect;
    FVisibleRect: TRect;
    FHeaderRect: TRect;
    FDataRect: TRect;
    FScrollBarRect: TRect;
    FVerticalScrollBarRect: TRect;
    FHorizontalScrollBarRect: TRect;
    FOnRenderStart: TNotifyEvent;
    FOnRenderEnd: TNotifyEvent;
    FOnCellRender: TSkiaCellDrawEvent;
    FOnHeaderRender: TSkiaColumnDrawEvent;
    FOnBackgroundRender: TNotifyEvent;
    FOnBorderRender: TNotifyEvent;
    FOnScrollBarRender: TNotifyEvent;
    
    procedure SetCanvas(const Value: TSkiaCanvas);
    procedure SetClientRect(const Value: TRect);
    procedure SetVisibleRect(const Value: TRect);
    procedure SetHeaderRect(const Value: TRect);
    procedure SetDataRect(const Value: TRect);
    procedure SetScrollBarRect(const Value: TRect);
    procedure SetVerticalScrollBarRect(const Value: TRect);
    procedure SetHorizontalScrollBarRect(const Value: TRect);
    
    procedure UpdateRects;
    procedure UpdateVisibleRect;
    procedure UpdateHeaderRect;
    procedure UpdateDataRect;
    procedure UpdateScrollBarRects;
    
    function GetCellRect(const Row, Column: Integer): TRect;
    function GetHeaderRect(const Column: Integer): TRect;
    function GetScrollBarRect(const Orientation: TSkiaGridOrientation): TRect;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Rendering operations
    procedure Paint(Canvas: TSkiaCanvas; const ClientRect: TRect);
    procedure RenderBackground;
    procedure RenderBorder;
    procedure RenderHeader;
    procedure RenderData;
    procedure RenderScrollBars;
    procedure RenderCell(const Row, Column: Integer; const CellRect: TRect);
    procedure RenderHeaderCell(const Column: Integer; const HeaderRect: TRect);
    procedure RenderSelection;
    procedure RenderFocus;
    procedure RenderHighlight;
    procedure RenderDisabled;
    
    // Rendering utilities
    procedure BeginRender;
    procedure EndRender;
    procedure ClearCanvas;
    procedure SetClipRect(const Rect: TRect);
    procedure ClearClipRect;
    procedure SaveState;
    procedure RestoreState;
    
    // Rendering queries
    function GetCellAt(const X, Y: Integer): TPoint;
    function GetColumnAt(const X: Integer): Integer;
    function GetRowAt(const Y: Integer): Integer;
    function IsCellVisible(const Row, Column: Integer): Boolean;
    function IsRowVisible(const Row: Integer): Boolean;
    function IsColumnVisible(const Column: Integer): Boolean;
    function GetVisibleCellRange: TRect;
    function GetVisibleRowRange: TRange;
    function GetVisibleColumnRange: TRange;
    
    // Rendering information
    function GetCellState(const Row, Column: Integer): TSkiaCellState;
    function GetCellData(const Row, Column: Integer): string;
    function GetCellStyle(const Row, Column: Integer): TSkiaCellStyle;
    function GetHeaderStyle(const Column: Integer): TSkiaHeaderStyle;
    function GetGridStyle: TSkiaGridStyle;
    
    // Rendering events
    procedure DoRenderStart;
    procedure DoRenderEnd;
    procedure DoCellRender(const Row, Column: Integer; const CellRect: TRect);
    procedure DoHeaderRender(const Column: Integer; const HeaderRect: TRect);
    procedure DoBackgroundRender;
    procedure DoBorderRender;
    procedure DoScrollBarRender;
    
    // Properties
    property Grid: TSkiaDBGridCore read FGrid;
    property Canvas: TSkiaCanvas read FCanvas write SetCanvas;
    property ClientRect: TRect read FClientRect write SetClientRect;
    property VisibleRect: TRect read FVisibleRect write SetVisibleRect;
    property HeaderRect: TRect read FHeaderRect write SetHeaderRect;
    property DataRect: TRect read FDataRect write SetDataRect;
    property ScrollBarRect: TRect read FScrollBarRect write SetScrollBarRect;
    property VerticalScrollBarRect: TRect read FVerticalScrollBarRect write SetVerticalScrollBarRect;
    property HorizontalScrollBarRect: TRect read FHorizontalScrollBarRect write SetHorizontalScrollBarRect;
    
    // Events
    property OnRenderStart: TNotifyEvent read FOnRenderStart write FOnRenderStart;
    property OnRenderEnd: TNotifyEvent read FOnRenderEnd write FOnRenderEnd;
    property OnCellRender: TSkiaCellDrawEvent read FOnCellRender write FOnCellRender;
    property OnHeaderRender: TSkiaColumnDrawEvent read FOnHeaderRender write FOnHeaderRender;
    property OnBackgroundRender: TNotifyEvent read FOnBackgroundRender write FOnBackgroundRender;
    property OnBorderRender: TNotifyEvent read FOnBorderRender write FOnBorderRender;
    property OnScrollBarRender: TNotifyEvent read FOnScrollBarRender write FOnScrollBarRender;
  end;

implementation

{ TSkiaDBGridRenderer }

constructor TSkiaDBGridRenderer.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGrid := nil;
  FCanvas := nil;
  FClientRect := TRect.Empty;
  FVisibleRect := TRect.Empty;
  FHeaderRect := TRect.Empty;
  FDataRect := TRect.Empty;
  FScrollBarRect := TRect.Empty;
  FVerticalScrollBarRect := TRect.Empty;
  FHorizontalScrollBarRect := TRect.Empty;
end;

destructor TSkiaDBGridRenderer.Destroy;
begin
  inherited Destroy;
end;

procedure TSkiaDBGridRenderer.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
  end;
end;

procedure TSkiaDBGridRenderer.SetCanvas(const Value: TSkiaCanvas);
begin
  FCanvas := Value;
end;

procedure TSkiaDBGridRenderer.SetClientRect(const Value: TRect);
begin
  if FClientRect <> Value then
  begin
    FClientRect := Value;
    UpdateRects;
  end;
end;

procedure TSkiaDBGridRenderer.SetVisibleRect(const Value: TRect);
begin
  if FVisibleRect <> Value then
  begin
    FVisibleRect := Value;
    UpdateVisibleRect;
  end;
end;

procedure TSkiaDBGridRenderer.SetHeaderRect(const Value: TRect);
begin
  if FHeaderRect <> Value then
  begin
    FHeaderRect := Value;
    UpdateHeaderRect;
  end;
end;

procedure TSkiaDBGridRenderer.SetDataRect(const Value: TRect);
begin
  if FDataRect <> Value then
  begin
    FDataRect := Value;
    UpdateDataRect;
  end;
end;

procedure TSkiaDBGridRenderer.SetScrollBarRect(const Value: TRect);
begin
  if FScrollBarRect <> Value then
  begin
    FScrollBarRect := Value;
    UpdateScrollBarRects;
  end;
end;

procedure TSkiaDBGridRenderer.SetVerticalScrollBarRect(const Value: TRect);
begin
  if FVerticalScrollBarRect <> Value then
  begin
    FVerticalScrollBarRect := Value;
    UpdateScrollBarRects;
  end;
end;

procedure TSkiaDBGridRenderer.SetHorizontalScrollBarRect(const Value: TRect);
begin
  if FHorizontalScrollBarRect <> Value then
  begin
    FHorizontalScrollBarRect := Value;
    UpdateScrollBarRects;
  end;
end;

procedure TSkiaDBGridRenderer.UpdateRects;
begin
  UpdateVisibleRect;
  UpdateHeaderRect;
  UpdateDataRect;
  UpdateScrollBarRects;
end;

procedure TSkiaDBGridRenderer.UpdateVisibleRect;
begin
  FVisibleRect := FClientRect;
  if Assigned(FGrid) and FGrid.ShowScrollBars then
  begin
    if FGrid.TotalRows > FGrid.VisibleRows then
      FVisibleRect.Right := FVisibleRect.Right - FGrid.ScrollBarWidth;
    if FGrid.TotalColumns > FGrid.VisibleColumns then
      FVisibleRect.Bottom := FVisibleRect.Bottom - FGrid.ScrollBarWidth;
  end;
end;

procedure TSkiaDBGridRenderer.UpdateHeaderRect;
begin
  if Assigned(FGrid) and FGrid.ShowHeader then
  begin
    FHeaderRect := FVisibleRect;
    FHeaderRect.Bottom := FHeaderRect.Top + FGrid.HeaderHeight;
  end
  else
    FHeaderRect := TRect.Empty;
end;

procedure TSkiaDBGridRenderer.UpdateDataRect;
begin
  FDataRect := FVisibleRect;
  if Assigned(FGrid) and FGrid.ShowHeader then
    FDataRect.Top := FDataRect.Top + FGrid.HeaderHeight;
end;

procedure TSkiaDBGridRenderer.UpdateScrollBarRects;
begin
  if Assigned(FGrid) and FGrid.ShowScrollBars then
  begin
    FVerticalScrollBarRect := FClientRect;
    FVerticalScrollBarRect.Left := FVisibleRect.Right;
    FVerticalScrollBarRect.Right := FClientRect.Right;
    
    FHorizontalScrollBarRect := FClientRect;
    FHorizontalScrollBarRect.Top := FVisibleRect.Bottom;
    FHorizontalScrollBarRect.Bottom := FClientRect.Bottom;
    
    FScrollBarRect := FVerticalScrollBarRect;
    FScrollBarRect.Union(FHorizontalScrollBarRect);
  end
  else
  begin
    FVerticalScrollBarRect := TRect.Empty;
    FHorizontalScrollBarRect := TRect.Empty;
    FScrollBarRect := TRect.Empty;
  end;
end;

function TSkiaDBGridRenderer.GetCellRect(const Row, Column: Integer): TRect;
begin
  if Assigned(FGrid) then
  begin
    var CellWidth := FGrid.Columns.GetColumnWidth(Column);
    var CellHeight := FGrid.RowHeight;
    var X := (Column - FGrid.LeftColumn) * CellWidth;
    var Y := (Row - FGrid.TopRow) * CellHeight;
    Result := Rect(X, Y, X + CellWidth, Y + CellHeight);
  end
  else
    Result := TRect.Empty;
end;

function TSkiaDBGridRenderer.GetHeaderRect(const Column: Integer): TRect;
begin
  if Assigned(FGrid) then
  begin
    var CellWidth := FGrid.Columns.GetColumnWidth(Column);
    var X := (Column - FGrid.LeftColumn) * CellWidth;
    Result := Rect(X, 0, X + CellWidth, FGrid.HeaderHeight);
  end
  else
    Result := TRect.Empty;
end;

function TSkiaDBGridRenderer.GetScrollBarRect(const Orientation: TSkiaGridOrientation): TRect;
begin
  case Orientation of
    goVertical:
      Result := FVerticalScrollBarRect;
    goHorizontal:
      Result := FHorizontalScrollBarRect;
    else
      Result := TRect.Empty;
  end;
end;

// Rendering operations
procedure TSkiaDBGridRenderer.Paint(Canvas: TSkiaCanvas; const ClientRect: TRect);
begin
  FCanvas := Canvas;
  FClientRect := ClientRect;
  UpdateRects;
  
  BeginRender;
  try
    RenderBackground;
    RenderBorder;
    RenderHeader;
    RenderData;
    RenderScrollBars;
  finally
    EndRender;
  end;
end;

procedure TSkiaDBGridRenderer.RenderBackground;
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    var Style := FGrid.Styles.GetGridStyle;
    var Brush := TSkiaBrush.Create;
    try
      Brush.Color := Style.BackgroundColor;
      FCanvas.FillRect(FClientRect, Brush);
    finally
      Brush.Free;
    end;
    
    DoBackgroundRender;
  end;
end;

procedure TSkiaDBGridRenderer.RenderBorder;
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    var Style := FGrid.Styles.GetGridStyle;
    var Pen := TSkiaPen.Create;
    try
      Pen.Color := Style.BorderColor;
      Pen.Width := Style.BorderWidth;
      FCanvas.DrawRect(FClientRect, nil, Pen);
    finally
      Pen.Free;
    end;
    
    DoBorderRender;
  end;
end;

procedure TSkiaDBGridRenderer.RenderHeader;
begin
  if Assigned(FCanvas) and Assigned(FGrid) and FGrid.ShowHeader then
  begin
    for var I := 0 to FGrid.TotalColumns - 1 do
    begin
      if FGrid.Columns.IsVisibleColumn(I) then
      begin
        var HeaderRect := GetHeaderRect(I);
        RenderHeaderCell(I, HeaderRect);
      end;
    end;
  end;
end;

procedure TSkiaDBGridRenderer.RenderData;
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    for var Row := FGrid.TopRow to FGrid.TopRow + FGrid.VisibleRows - 1 do
    begin
      for var Col := FGrid.LeftColumn to FGrid.LeftColumn + FGrid.VisibleColumns - 1 do
      begin
        if FGrid.Columns.IsVisibleColumn(Col) then
        begin
          var CellRect := GetCellRect(Row, Col);
          RenderCell(Row, Col, CellRect);
        end;
      end;
    end;
  end;
end;

procedure TSkiaDBGridRenderer.RenderScrollBars;
begin
  if Assigned(FCanvas) and Assigned(FGrid) and FGrid.ShowScrollBars then
  begin
    // Render vertical scrollbar
    if FGrid.TotalRows > FGrid.VisibleRows then
    begin
      // Implementation will be added in the specific platform components
    end;
    
    // Render horizontal scrollbar
    if FGrid.TotalColumns > FGrid.VisibleColumns then
    begin
      // Implementation will be added in the specific platform components
    end;
    
    DoScrollBarRender;
  end;
end;

procedure TSkiaDBGridRenderer.RenderCell(const Row, Column: Integer; const CellRect: TRect);
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    var CellState := GetCellState(Row, Column);
    var CellStyle := GetCellStyle(Row, Column);
    var CellData := GetCellData(Row, Column);
    
    // Apply cell style
    FGrid.Styles.ApplyStyle(CellStyle, FCanvas, CellRect);
    
    // Render cell content
    var Font := TSkiaFont.Create;
    try
      Font.Name := CellStyle.FontName;
      Font.Size := CellStyle.FontSize;
      Font.Style := CellStyle.FontStyle;
      Font.Color := CellStyle.TextColor;
      
      var Brush := TSkiaBrush.Create;
      try
        Brush.Color := CellStyle.TextColor;
        FCanvas.DrawText(CellData, CellRect, Font, Brush, CellStyle.Alignment);
      finally
        Brush.Free;
      end;
    finally
      Font.Free;
    end;
    
    DoCellRender(Row, Column, CellRect);
  end;
end;

procedure TSkiaDBGridRenderer.RenderHeaderCell(const Column: Integer; const HeaderRect: TRect);
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    var HeaderStyle := GetHeaderStyle(Column);
    var HeaderTitle := FGrid.Columns.GetColumnTitle(Column);
    
    // Apply header style
    FGrid.Styles.ApplyHeaderStyle(HeaderStyle, FCanvas, HeaderRect);
    
    // Render header content
    var Font := TSkiaFont.Create;
    try
      Font.Name := HeaderStyle.FontName;
      Font.Size := HeaderStyle.FontSize;
      Font.Style := HeaderStyle.FontStyle;
      Font.Color := HeaderStyle.TextColor;
      
      var Brush := TSkiaBrush.Create;
      try
        Brush.Color := HeaderStyle.TextColor;
        FCanvas.DrawText(HeaderTitle, HeaderRect, Font, Brush, HeaderStyle.Alignment);
      finally
        Brush.Free;
      end;
    finally
      Font.Free;
    end;
    
    DoHeaderRender(Column, HeaderRect);
  end;
end;

procedure TSkiaDBGridRenderer.RenderSelection;
begin
  if Assigned(FCanvas) and Assigned(FGrid) and FGrid.ShowSelection then
  begin
    // Implementation will be added in the specific platform components
  end;
end;

procedure TSkiaDBGridRenderer.RenderFocus;
begin
  if Assigned(FCanvas) and Assigned(FGrid) and FGrid.ShowFocus then
  begin
    // Implementation will be added in the specific platform components
  end;
end;

procedure TSkiaDBGridRenderer.RenderHighlight;
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    // Implementation will be added in the specific platform components
  end;
end;

procedure TSkiaDBGridRenderer.RenderDisabled;
begin
  if Assigned(FCanvas) and Assigned(FGrid) then
  begin
    // Implementation will be added in the specific platform components
  end;
end;

// Rendering utilities
procedure TSkiaDBGridRenderer.BeginRender;
begin
  DoRenderStart;
end;

procedure TSkiaDBGridRenderer.EndRender;
begin
  DoRenderEnd;
end;

procedure TSkiaDBGridRenderer.ClearCanvas;
begin
  if Assigned(FCanvas) then
  begin
    var Brush := TSkiaBrush.Create;
    try
      Brush.Color := TAlphaColorRec.White;
      FCanvas.FillRect(FClientRect, Brush);
    finally
      Brush.Free;
    end;
  end;
end;

procedure TSkiaDBGridRenderer.SetClipRect(const Rect: TRect);
begin
  if Assigned(FCanvas) then
    FCanvas.ClipRect(Rect);
end;

procedure TSkiaDBGridRenderer.ClearClipRect;
begin
  if Assigned(FCanvas) then
    FCanvas.Unclip;
end;

procedure TSkiaDBGridRenderer.SaveState;
begin
  // Implementation will be added in the specific platform components
end;

procedure TSkiaDBGridRenderer.RestoreState;
begin
  // Implementation will be added in the specific platform components
end;

// Rendering queries
function TSkiaDBGridRenderer.GetCellAt(const X, Y: Integer): TPoint;
begin
  if Assigned(FGrid) then
  begin
    var Row := GetRowAt(Y);
    var Column := GetColumnAt(X);
    Result := Point(Column, Row);
  end
  else
    Result := Point(-1, -1);
end;

function TSkiaDBGridRenderer.GetColumnAt(const X: Integer): Integer;
begin
  if Assigned(FGrid) then
  begin
    var ColumnWidth := FGrid.ColumnWidth;
    Result := FGrid.LeftColumn + (X div ColumnWidth);
  end
  else
    Result := -1;
end;

function TSkiaDBGridRenderer.GetRowAt(const Y: Integer): Integer;
begin
  if Assigned(FGrid) then
  begin
    var RowHeight := FGrid.RowHeight;
    Result := FGrid.TopRow + (Y div RowHeight);
  end
  else
    Result := -1;
end;

function TSkiaDBGridRenderer.IsCellVisible(const Row, Column: Integer): Boolean;
begin
  Result := IsRowVisible(Row) and IsColumnVisible(Column);
end;

function TSkiaDBGridRenderer.IsRowVisible(const Row: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := (Row >= FGrid.TopRow) and (Row < FGrid.TopRow + FGrid.VisibleRows)
  else
    Result := False;
end;

function TSkiaDBGridRenderer.IsColumnVisible(const Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := (Column >= FGrid.LeftColumn) and (Column < FGrid.LeftColumn + FGrid.VisibleColumns)
  else
    Result := False;
end;

function TSkiaDBGridRenderer.GetVisibleCellRange: TRect;
begin
  if Assigned(FGrid) then
    Result := Rect(FGrid.LeftColumn, FGrid.TopRow, 
                   FGrid.LeftColumn + FGrid.VisibleColumns - 1, 
                   FGrid.TopRow + FGrid.VisibleRows - 1)
  else
    Result := TRect.Empty;
end;

function TSkiaDBGridRenderer.GetVisibleRowRange: TRange;
begin
  if Assigned(FGrid) then
    Result := TRange.Create(FGrid.TopRow, FGrid.TopRow + FGrid.VisibleRows - 1)
  else
    Result := TRange.Empty;
end;

function TSkiaDBGridRenderer.GetVisibleColumnRange: TRange;
begin
  if Assigned(FGrid) then
    Result := TRange.Create(FGrid.LeftColumn, FGrid.LeftColumn + FGrid.VisibleColumns - 1)
  else
    Result := TRange.Empty;
end;

// Rendering information
function TSkiaDBGridRenderer.GetCellState(const Row, Column: Integer): TSkiaCellState;
begin
  if Assigned(FGrid) then
  begin
    if FGrid.IsCellSelected(Row, Column) then
      Result := csSelected
    else if (Row = FGrid.CurrentRow) and (Column = FGrid.CurrentColumn) then
      Result := csFocused
    else if FGrid.Editing.IsEditing and (Row = FGrid.Editing.CurrentRow) and (Column = FGrid.Editing.CurrentColumn) then
      Result := csEditing
    else
      Result := csNormal;
  end
  else
    Result := csNormal;
end;

function TSkiaDBGridRenderer.GetCellData(const Row, Column: Integer): string;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellData(Row, Column)
  else
    Result := '';
end;

function TSkiaDBGridRenderer.GetCellStyle(const Row, Column: Integer): TSkiaCellStyle;
begin
  if Assigned(FGrid) then
  begin
    var CellState := GetCellState(Row, Column);
    Result := FGrid.Styles.GetCellStyle(Row, Column, CellState);
  end
  else
    Result := TSkiaCellStyle.Create;
end;

function TSkiaDBGridRenderer.GetHeaderStyle(const Column: Integer): TSkiaHeaderStyle;
begin
  if Assigned(FGrid) then
    Result := FGrid.Styles.GetHeaderStyle(Column)
  else
    Result := TSkiaHeaderStyle.Create;
end;

function TSkiaDBGridRenderer.GetGridStyle: TSkiaGridStyle;
begin
  if Assigned(FGrid) then
    Result := FGrid.Styles.GetGridStyle
  else
    Result := TSkiaGridStyle.Create;
end;

// Rendering events
procedure TSkiaDBGridRenderer.DoRenderStart;
begin
  if Assigned(FOnRenderStart) then
    FOnRenderStart(Self);
end;

procedure TSkiaDBGridRenderer.DoRenderEnd;
begin
  if Assigned(FOnRenderEnd) then
    FOnRenderEnd(Self);
end;

procedure TSkiaDBGridRenderer.DoCellRender(const Row, Column: Integer; const CellRect: TRect);
begin
  if Assigned(FOnCellRender) then
  begin
    var CellState := GetCellState(Row, Column);
    var CellData := GetCellData(Row, Column);
    FOnCellRender(Self, FCanvas, CellRect, CellData, CellState);
  end;
end;

procedure TSkiaDBGridRenderer.DoHeaderRender(const Column: Integer; const HeaderRect: TRect);
begin
  if Assigned(FOnHeaderRender) then
  begin
    var HeaderTitle := FGrid.Columns.GetColumnTitle(Column);
    FOnHeaderRender(Self, FCanvas, HeaderRect, HeaderTitle, Column);
  end;
end;

procedure TSkiaDBGridRenderer.DoBackgroundRender;
begin
  if Assigned(FOnBackgroundRender) then
    FOnBackgroundRender(Self);
end;

procedure TSkiaDBGridRenderer.DoBorderRender;
begin
  if Assigned(FOnBorderRender) then
    FOnBorderRender(Self);
end;

procedure TSkiaDBGridRenderer.DoScrollBarRender;
begin
  if Assigned(FOnScrollBarRender) then
    FOnScrollBarRender(Self);
end;

end.