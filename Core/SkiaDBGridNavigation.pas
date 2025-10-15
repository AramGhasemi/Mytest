unit SkiaDBGridNavigation;

interface

uses
  System.Classes, System.Types, System.Generics.Collections,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridNavigation = class(TComponent)
  private
    FGrid: TSkiaDBGridCore;
    FNavigationMode: TSkiaNavigationMode;
    FCurrentRow: Integer;
    FCurrentColumn: Integer;
    FTopRow: Integer;
    FLeftColumn: Integer;
    FVisibleRows: Integer;
    FVisibleColumns: Integer;
    FTotalRows: Integer;
    FTotalColumns: Integer;
    FRowHeight: Integer;
    FColumnWidth: Integer;
    FHeaderHeight: Integer;
    FScrollBarWidth: Integer;
    FOnNavigationChanged: TNotifyEvent;
    FOnRowChanged: TNotifyEvent;
    FOnColumnChanged: TNotifyEvent;
    FOnPositionChanged: TNotifyEvent;
    
    procedure SetNavigationMode(const Value: TSkiaNavigationMode);
    procedure SetCurrentRow(const Value: Integer);
    procedure SetCurrentColumn(const Value: Integer);
    procedure SetTopRow(const Value: Integer);
    procedure SetLeftColumn(const Value: Integer);
    procedure SetVisibleRows(const Value: Integer);
    procedure SetVisibleColumns(const Value: Integer);
    procedure SetTotalRows(const Value: Integer);
    procedure SetTotalColumns(const Value: Integer);
    procedure SetRowHeight(const Value: Integer);
    procedure SetColumnWidth(const Value: Integer);
    procedure SetHeaderHeight(const Value: Integer);
    procedure SetScrollBarWidth(const Value: Integer);
    
    procedure UpdateNavigation;
    procedure UpdateCurrentPosition;
    procedure UpdateVisibleArea;
    procedure UpdateScrollPosition;
    
    function GetCanNavigateUp: Boolean;
    function GetCanNavigateDown: Boolean;
    function GetCanNavigateLeft: Boolean;
    function GetCanNavigateRight: Boolean;
    function GetCanNavigateHome: Boolean;
    function GetCanNavigateEnd: Boolean;
    function GetCanNavigatePageUp: Boolean;
    function GetCanNavigatePageDown: Boolean;
    function GetCanNavigatePageLeft: Boolean;
    function GetCanNavigatePageRight: Boolean;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Navigation operations
    procedure GoToRow(const Row: Integer);
    procedure GoToColumn(const Column: Integer);
    procedure GoToCell(const Row, Column: Integer);
    procedure GoToFirstRow;
    procedure GoToLastRow;
    procedure GoToFirstColumn;
    procedure GoToLastColumn;
    procedure GoToNextRow;
    procedure GoToPreviousRow;
    procedure GoToNextColumn;
    procedure GoToPreviousColumn;
    procedure GoToNextPage;
    procedure GoToPreviousPage;
    procedure GoToNextPageLeft;
    procedure GoToPreviousPageLeft;
    procedure GoToNextPageRight;
    procedure GoToPreviousPageRight;
    
    // Scrolling operations
    procedure ScrollToRow(const Row: Integer);
    procedure ScrollToColumn(const Column: Integer);
    procedure ScrollToCell(const Row, Column: Integer);
    procedure ScrollUp(const Rows: Integer = 1);
    procedure ScrollDown(const Rows: Integer = 1);
    procedure ScrollLeft(const Columns: Integer = 1);
    procedure ScrollRight(const Columns: Integer = 1);
    procedure ScrollPageUp;
    procedure ScrollPageDown;
    procedure ScrollPageLeft;
    procedure ScrollPageRight;
    procedure ScrollToTop;
    procedure ScrollToBottom;
    procedure ScrollToLeft;
    procedure ScrollToRight;
    
    // Position operations
    procedure MoveTo(const Row, Column: Integer);
    procedure MoveUp(const Rows: Integer = 1);
    procedure MoveDown(const Rows: Integer = 1);
    procedure MoveLeft(const Columns: Integer = 1);
    procedure MoveRight(const Columns: Integer = 1);
    procedure MoveHome;
    procedure MoveEnd;
    procedure MovePageUp;
    procedure MovePageDown;
    procedure MovePageLeft;
    procedure MovePageRight;
    
    // Navigation queries
    function IsRowVisible(const Row: Integer): Boolean;
    function IsColumnVisible(const Column: Integer): Boolean;
    function IsCellVisible(const Row, Column: Integer): Boolean;
    function GetVisibleRowRange: TRange;
    function GetVisibleColumnRange: TRange;
    function GetVisibleCellRange: TRect;
    function GetRowAt(const Y: Integer): Integer;
    function GetColumnAt(const X: Integer): Integer;
    function GetCellAt(const X, Y: Integer): TPoint;
    function GetRowRect(const Row: Integer): TRect;
    function GetColumnRect(const Column: Integer): TRect;
    function GetCellRect(const Row, Column: Integer): TRect;
    
    // Navigation utilities
    procedure EnsureVisible(const Row, Column: Integer);
    procedure EnsureRowVisible(const Row: Integer);
    procedure EnsureColumnVisible(const Column: Integer);
    procedure CenterOnCell(const Row, Column: Integer);
    procedure CenterOnRow(const Row: Integer);
    procedure CenterOnColumn(const Column: Integer);
    procedure FitToWindow;
    procedure FitToContent;
    
    // Navigation validation
    function CanNavigateTo(const Row, Column: Integer): Boolean;
    function CanNavigateToRow(const Row: Integer): Boolean;
    function CanNavigateToColumn(const Column: Integer): Boolean;
    function CanScrollTo(const Row, Column: Integer): Boolean;
    function CanScrollToRow(const Row: Integer): Boolean;
    function CanScrollToColumn(const Column: Integer): Boolean;
    
    // Navigation events
    procedure DoNavigationChanged;
    procedure DoRowChanged;
    procedure DoColumnChanged;
    procedure DoPositionChanged;
    
    // Properties
    property Grid: TSkiaDBGridCore read FGrid;
    property NavigationMode: TSkiaNavigationMode read FNavigationMode write SetNavigationMode;
    property CurrentRow: Integer read FCurrentRow write SetCurrentRow;
    property CurrentColumn: Integer read FCurrentColumn write SetCurrentColumn;
    property TopRow: Integer read FTopRow write SetTopRow;
    property LeftColumn: Integer read FLeftColumn write SetLeftColumn;
    property VisibleRows: Integer read FVisibleRows write SetVisibleRows;
    property VisibleColumns: Integer read FVisibleColumns write SetVisibleColumns;
    property TotalRows: Integer read FTotalRows write SetTotalRows;
    property TotalColumns: Integer read FTotalColumns write SetTotalColumns;
    property RowHeight: Integer read FRowHeight write SetRowHeight;
    property ColumnWidth: Integer read FColumnWidth write SetColumnWidth;
    property HeaderHeight: Integer read FHeaderHeight write SetHeaderHeight;
    property ScrollBarWidth: Integer read FScrollBarWidth write SetScrollBarWidth;
    
    property CanNavigateUp: Boolean read GetCanNavigateUp;
    property CanNavigateDown: Boolean read GetCanNavigateDown;
    property CanNavigateLeft: Boolean read GetCanNavigateLeft;
    property CanNavigateRight: Boolean read GetCanNavigateRight;
    property CanNavigateHome: Boolean read GetCanNavigateHome;
    property CanNavigateEnd: Boolean read GetCanNavigateEnd;
    property CanNavigatePageUp: Boolean read GetCanNavigatePageUp;
    property CanNavigatePageDown: Boolean read GetCanNavigatePageDown;
    property CanNavigatePageLeft: Boolean read GetCanNavigatePageLeft;
    property CanNavigatePageRight: Boolean read GetCanNavigatePageRight;
    
    // Events
    property OnNavigationChanged: TNotifyEvent read FOnNavigationChanged write FOnNavigationChanged;
    property OnRowChanged: TNotifyEvent read FOnRowChanged write FOnRowChanged;
    property OnColumnChanged: TNotifyEvent read FOnColumnChanged write FOnColumnChanged;
    property OnPositionChanged: TNotifyEvent read FOnPositionChanged write FOnPositionChanged;
  end;

implementation

{ TSkiaDBGridNavigation }

constructor TSkiaDBGridNavigation.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGrid := nil;
  FNavigationMode := nmTab;
  FCurrentRow := 0;
  FCurrentColumn := 0;
  FTopRow := 0;
  FLeftColumn := 0;
  FVisibleRows := 0;
  FVisibleColumns := 0;
  FTotalRows := 0;
  FTotalColumns := 0;
  FRowHeight := DEFAULT_ROW_HEIGHT;
  FColumnWidth := DEFAULT_COLUMN_WIDTH;
  FHeaderHeight := DEFAULT_HEADER_HEIGHT;
  FScrollBarWidth := DEFAULT_SCROLLBAR_WIDTH;
end;

destructor TSkiaDBGridNavigation.Destroy;
begin
  inherited Destroy;
end;

procedure TSkiaDBGridNavigation.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
  end;
end;

procedure TSkiaDBGridNavigation.SetNavigationMode(const Value: TSkiaNavigationMode);
begin
  if FNavigationMode <> Value then
  begin
    FNavigationMode := Value;
    UpdateNavigation;
  end;
end;

procedure TSkiaDBGridNavigation.SetCurrentRow(const Value: Integer);
begin
  if FCurrentRow <> Value then
  begin
    FCurrentRow := Value;
    UpdateCurrentPosition;
    DoRowChanged;
  end;
end;

procedure TSkiaDBGridNavigation.SetCurrentColumn(const Value: Integer);
begin
  if FCurrentColumn <> Value then
  begin
    FCurrentColumn := Value;
    UpdateCurrentPosition;
    DoColumnChanged;
  end;
end;

procedure TSkiaDBGridNavigation.SetTopRow(const Value: Integer);
begin
  if FTopRow <> Value then
  begin
    FTopRow := Value;
    UpdateVisibleArea;
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.SetLeftColumn(const Value: Integer);
begin
  if FLeftColumn <> Value then
  begin
    FLeftColumn := Value;
    UpdateVisibleArea;
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.SetVisibleRows(const Value: Integer);
begin
  if FVisibleRows <> Value then
  begin
    FVisibleRows := Value;
    UpdateVisibleArea;
  end;
end;

procedure TSkiaDBGridNavigation.SetVisibleColumns(const Value: Integer);
begin
  if FVisibleColumns <> Value then
  begin
    FVisibleColumns := Value;
    UpdateVisibleArea;
  end;
end;

procedure TSkiaDBGridNavigation.SetTotalRows(const Value: Integer);
begin
  if FTotalRows <> Value then
  begin
    FTotalRows := Value;
    UpdateNavigation;
  end;
end;

procedure TSkiaDBGridNavigation.SetTotalColumns(const Value: Integer);
begin
  if FTotalColumns <> Value then
  begin
    FTotalColumns := Value;
    UpdateNavigation;
  end;
end;

procedure TSkiaDBGridNavigation.SetRowHeight(const Value: Integer);
begin
  if FRowHeight <> Value then
  begin
    FRowHeight := Value;
    UpdateVisibleArea;
  end;
end;

procedure TSkiaDBGridNavigation.SetColumnWidth(const Value: Integer);
begin
  if FColumnWidth <> Value then
  begin
    FColumnWidth := Value;
    UpdateVisibleArea;
  end;
end;

procedure TSkiaDBGridNavigation.SetHeaderHeight(const Value: Integer);
begin
  if FHeaderHeight <> Value then
  begin
    FHeaderHeight := Value;
    UpdateVisibleArea;
  end;
end;

procedure TSkiaDBGridNavigation.SetScrollBarWidth(const Value: Integer);
begin
  if FScrollBarWidth <> Value then
  begin
    FScrollBarWidth := Value;
    UpdateVisibleArea;
  end;
end;

procedure TSkiaDBGridNavigation.UpdateNavigation;
begin
  // Update navigation state based on current mode
  case FNavigationMode of
    nmNone:
      // No navigation allowed
      ;
    nmTab:
      // Tab navigation
      ;
    nmArrow:
      // Arrow key navigation
      ;
    nmMouse:
      // Mouse navigation
      ;
    nmKeyboard:
      // Keyboard navigation
      ;
  end;
end;

procedure TSkiaDBGridNavigation.UpdateCurrentPosition;
begin
  if Assigned(FGrid) then
  begin
    FGrid.CurrentRow := FCurrentRow;
    FGrid.CurrentColumn := FCurrentColumn;
  end;
end;

procedure TSkiaDBGridNavigation.UpdateVisibleArea;
begin
  if Assigned(FGrid) then
  begin
    FGrid.TopRow := FTopRow;
    FGrid.LeftColumn := FLeftColumn;
  end;
end;

procedure TSkiaDBGridNavigation.UpdateScrollPosition;
begin
  // Update scroll position based on current row/column
  if FCurrentRow < FTopRow then
    FTopRow := FCurrentRow
  else if FCurrentRow >= FTopRow + FVisibleRows then
    FTopRow := FCurrentRow - FVisibleRows + 1;
    
  if FCurrentColumn < FLeftColumn then
    FLeftColumn := FCurrentColumn
  else if FCurrentColumn >= FLeftColumn + FVisibleColumns then
    FLeftColumn := FCurrentColumn - FVisibleColumns + 1;
end;

function TSkiaDBGridNavigation.GetCanNavigateUp: Boolean;
begin
  Result := FCurrentRow > 0;
end;

function TSkiaDBGridNavigation.GetCanNavigateDown: Boolean;
begin
  Result := FCurrentRow < FTotalRows - 1;
end;

function TSkiaDBGridNavigation.GetCanNavigateLeft: Boolean;
begin
  Result := FCurrentColumn > 0;
end;

function TSkiaDBGridNavigation.GetCanNavigateRight: Boolean;
begin
  Result := FCurrentColumn < FTotalColumns - 1;
end;

function TSkiaDBGridNavigation.GetCanNavigateHome: Boolean;
begin
  Result := (FCurrentRow > 0) or (FCurrentColumn > 0);
end;

function TSkiaDBGridNavigation.GetCanNavigateEnd: Boolean;
begin
  Result := (FCurrentRow < FTotalRows - 1) or (FCurrentColumn < FTotalColumns - 1);
end;

function TSkiaDBGridNavigation.GetCanNavigatePageUp: Boolean;
begin
  Result := FCurrentRow > 0;
end;

function TSkiaDBGridNavigation.GetCanNavigatePageDown: Boolean;
begin
  Result := FCurrentRow < FTotalRows - 1;
end;

function TSkiaDBGridNavigation.GetCanNavigatePageLeft: Boolean;
begin
  Result := FCurrentColumn > 0;
end;

function TSkiaDBGridNavigation.GetCanNavigatePageRight: Boolean;
begin
  Result := FCurrentColumn < FTotalColumns - 1;
end;

// Navigation operations
procedure TSkiaDBGridNavigation.GoToRow(const Row: Integer);
begin
  if CanNavigateToRow(Row) then
  begin
    FCurrentRow := Row;
    EnsureRowVisible(Row);
    DoRowChanged;
  end;
end;

procedure TSkiaDBGridNavigation.GoToColumn(const Column: Integer);
begin
  if CanNavigateToColumn(Column) then
  begin
    FCurrentColumn := Column;
    EnsureColumnVisible(Column);
    DoColumnChanged;
  end;
end;

procedure TSkiaDBGridNavigation.GoToCell(const Row, Column: Integer);
begin
  if CanNavigateTo(Row, Column) then
  begin
    FCurrentRow := Row;
    FCurrentColumn := Column;
    EnsureVisible(Row, Column);
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.GoToFirstRow;
begin
  GoToRow(0);
end;

procedure TSkiaDBGridNavigation.GoToLastRow;
begin
  GoToRow(FTotalRows - 1);
end;

procedure TSkiaDBGridNavigation.GoToFirstColumn;
begin
  GoToColumn(0);
end;

procedure TSkiaDBGridNavigation.GoToLastColumn;
begin
  GoToColumn(FTotalColumns - 1);
end;

procedure TSkiaDBGridNavigation.GoToNextRow;
begin
  if CanNavigateDown then
    GoToRow(FCurrentRow + 1);
end;

procedure TSkiaDBGridNavigation.GoToPreviousRow;
begin
  if CanNavigateUp then
    GoToRow(FCurrentRow - 1);
end;

procedure TSkiaDBGridNavigation.GoToNextColumn;
begin
  if CanNavigateRight then
    GoToColumn(FCurrentColumn + 1);
end;

procedure TSkiaDBGridNavigation.GoToPreviousColumn;
begin
  if CanNavigateLeft then
    GoToColumn(FCurrentColumn - 1);
end;

procedure TSkiaDBGridNavigation.GoToNextPage;
begin
  if CanNavigatePageDown then
  begin
    var NewRow := FCurrentRow + FVisibleRows;
    if NewRow >= FTotalRows then
      NewRow := FTotalRows - 1;
    GoToRow(NewRow);
  end;
end;

procedure TSkiaDBGridNavigation.GoToPreviousPage;
begin
  if CanNavigatePageUp then
  begin
    var NewRow := FCurrentRow - FVisibleRows;
    if NewRow < 0 then
      NewRow := 0;
    GoToRow(NewRow);
  end;
end;

procedure TSkiaDBGridNavigation.GoToNextPageLeft;
begin
  if CanNavigatePageLeft then
  begin
    var NewColumn := FCurrentColumn - FVisibleColumns;
    if NewColumn < 0 then
      NewColumn := 0;
    GoToColumn(NewColumn);
  end;
end;

procedure TSkiaDBGridNavigation.GoToPreviousPageLeft;
begin
  if CanNavigatePageLeft then
  begin
    var NewColumn := FCurrentColumn - FVisibleColumns;
    if NewColumn < 0 then
      NewColumn := 0;
    GoToColumn(NewColumn);
  end;
end;

procedure TSkiaDBGridNavigation.GoToNextPageRight;
begin
  if CanNavigatePageRight then
  begin
    var NewColumn := FCurrentColumn + FVisibleColumns;
    if NewColumn >= FTotalColumns then
      NewColumn := FTotalColumns - 1;
    GoToColumn(NewColumn);
  end;
end;

procedure TSkiaDBGridNavigation.GoToPreviousPageRight;
begin
  if CanNavigatePageRight then
  begin
    var NewColumn := FCurrentColumn + FVisibleColumns;
    if NewColumn >= FTotalColumns then
      NewColumn := FTotalColumns - 1;
    GoToColumn(NewColumn);
  end;
end;

// Scrolling operations
procedure TSkiaDBGridNavigation.ScrollToRow(const Row: Integer);
begin
  if CanScrollToRow(Row) then
  begin
    FTopRow := Row;
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.ScrollToColumn(const Column: Integer);
begin
  if CanScrollToColumn(Column) then
  begin
    FLeftColumn := Column;
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.ScrollToCell(const Row, Column: Integer);
begin
  ScrollToRow(Row);
  ScrollToColumn(Column);
end;

procedure TSkiaDBGridNavigation.ScrollUp(const Rows: Integer = 1);
begin
  var NewTopRow := FTopRow - Rows;
  if NewTopRow < 0 then
    NewTopRow := 0;
  ScrollToRow(NewTopRow);
end;

procedure TSkiaDBGridNavigation.ScrollDown(const Rows: Integer = 1);
begin
  var NewTopRow := FTopRow + Rows;
  if NewTopRow >= FTotalRows - FVisibleRows then
    NewTopRow := FTotalRows - FVisibleRows;
  if NewTopRow < 0 then
    NewTopRow := 0;
  ScrollToRow(NewTopRow);
end;

procedure TSkiaDBGridNavigation.ScrollLeft(const Columns: Integer = 1);
begin
  var NewLeftColumn := FLeftColumn - Columns;
  if NewLeftColumn < 0 then
    NewLeftColumn := 0;
  ScrollToColumn(NewLeftColumn);
end;

procedure TSkiaDBGridNavigation.ScrollRight(const Columns: Integer = 1);
begin
  var NewLeftColumn := FLeftColumn + Columns;
  if NewLeftColumn >= FTotalColumns - FVisibleColumns then
    NewLeftColumn := FTotalColumns - FVisibleColumns;
  if NewLeftColumn < 0 then
    NewLeftColumn := 0;
  ScrollToColumn(NewLeftColumn);
end;

procedure TSkiaDBGridNavigation.ScrollPageUp;
begin
  ScrollUp(FVisibleRows);
end;

procedure TSkiaDBGridNavigation.ScrollPageDown;
begin
  ScrollDown(FVisibleRows);
end;

procedure TSkiaDBGridNavigation.ScrollPageLeft;
begin
  ScrollLeft(FVisibleColumns);
end;

procedure TSkiaDBGridNavigation.ScrollPageRight;
begin
  ScrollRight(FVisibleColumns);
end;

procedure TSkiaDBGridNavigation.ScrollToTop;
begin
  ScrollToRow(0);
end;

procedure TSkiaDBGridNavigation.ScrollToBottom;
begin
  ScrollToRow(FTotalRows - FVisibleRows);
end;

procedure TSkiaDBGridNavigation.ScrollToLeft;
begin
  ScrollToColumn(0);
end;

procedure TSkiaDBGridNavigation.ScrollToRight;
begin
  ScrollToColumn(FTotalColumns - FVisibleColumns);
end;

// Position operations
procedure TSkiaDBGridNavigation.MoveTo(const Row, Column: Integer);
begin
  GoToCell(Row, Column);
end;

procedure TSkiaDBGridNavigation.MoveUp(const Rows: Integer = 1);
begin
  GoToRow(FCurrentRow - Rows);
end;

procedure TSkiaDBGridNavigation.MoveDown(const Rows: Integer = 1);
begin
  GoToRow(FCurrentRow + Rows);
end;

procedure TSkiaDBGridNavigation.MoveLeft(const Columns: Integer = 1);
begin
  GoToColumn(FCurrentColumn - Columns);
end;

procedure TSkiaDBGridNavigation.MoveRight(const Columns: Integer = 1);
begin
  GoToColumn(FCurrentColumn + Columns);
end;

procedure TSkiaDBGridNavigation.MoveHome;
begin
  GoToCell(0, 0);
end;

procedure TSkiaDBGridNavigation.MoveEnd;
begin
  GoToCell(FTotalRows - 1, FTotalColumns - 1);
end;

procedure TSkiaDBGridNavigation.MovePageUp;
begin
  GoToPreviousPage;
end;

procedure TSkiaDBGridNavigation.MovePageDown;
begin
  GoToNextPage;
end;

procedure TSkiaDBGridNavigation.MovePageLeft;
begin
  GoToPreviousPageLeft;
end;

procedure TSkiaDBGridNavigation.MovePageRight;
begin
  GoToNextPageRight;
end;

// Navigation queries
function TSkiaDBGridNavigation.IsRowVisible(const Row: Integer): Boolean;
begin
  Result := (Row >= FTopRow) and (Row < FTopRow + FVisibleRows);
end;

function TSkiaDBGridNavigation.IsColumnVisible(const Column: Integer): Boolean;
begin
  Result := (Column >= FLeftColumn) and (Column < FLeftColumn + FVisibleColumns);
end;

function TSkiaDBGridNavigation.IsCellVisible(const Row, Column: Integer): Boolean;
begin
  Result := IsRowVisible(Row) and IsColumnVisible(Column);
end;

function TSkiaDBGridNavigation.GetVisibleRowRange: TRange;
begin
  Result := TRange.Create(FTopRow, FTopRow + FVisibleRows - 1);
end;

function TSkiaDBGridNavigation.GetVisibleColumnRange: TRange;
begin
  Result := TRange.Create(FLeftColumn, FLeftColumn + FVisibleColumns - 1);
end;

function TSkiaDBGridNavigation.GetVisibleCellRange: TRect;
begin
  Result := Rect(FLeftColumn, FTopRow, FLeftColumn + FVisibleColumns - 1, FTopRow + FVisibleRows - 1);
end;

function TSkiaDBGridNavigation.GetRowAt(const Y: Integer): Integer;
begin
  Result := FTopRow + (Y div FRowHeight);
end;

function TSkiaDBGridNavigation.GetColumnAt(const X: Integer): Integer;
begin
  Result := FLeftColumn + (X div FColumnWidth);
end;

function TSkiaDBGridNavigation.GetCellAt(const X, Y: Integer): TPoint;
begin
  Result := Point(GetColumnAt(X), GetRowAt(Y));
end;

function TSkiaDBGridNavigation.GetRowRect(const Row: Integer): TRect;
begin
  Result := Rect(0, (Row - FTopRow) * FRowHeight, FColumnWidth * FVisibleColumns, (Row - FTopRow + 1) * FRowHeight);
end;

function TSkiaDBGridNavigation.GetColumnRect(const Column: Integer): TRect;
begin
  Result := Rect((Column - FLeftColumn) * FColumnWidth, 0, (Column - FLeftColumn + 1) * FColumnWidth, FRowHeight * FVisibleRows);
end;

function TSkiaDBGridNavigation.GetCellRect(const Row, Column: Integer): TRect;
begin
  Result := Rect((Column - FLeftColumn) * FColumnWidth, (Row - FTopRow) * FRowHeight, 
                 (Column - FLeftColumn + 1) * FColumnWidth, (Row - FTopRow + 1) * FRowHeight);
end;

// Navigation utilities
procedure TSkiaDBGridNavigation.EnsureVisible(const Row, Column: Integer);
begin
  EnsureRowVisible(Row);
  EnsureColumnVisible(Column);
end;

procedure TSkiaDBGridNavigation.EnsureRowVisible(const Row: Integer);
begin
  if not IsRowVisible(Row) then
  begin
    if Row < FTopRow then
      FTopRow := Row
    else if Row >= FTopRow + FVisibleRows then
      FTopRow := Row - FVisibleRows + 1;
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.EnsureColumnVisible(const Column: Integer);
begin
  if not IsColumnVisible(Column) then
  begin
    if Column < FLeftColumn then
      FLeftColumn := Column
    else if Column >= FLeftColumn + FVisibleColumns then
      FLeftColumn := Column - FVisibleColumns + 1;
    DoPositionChanged;
  end;
end;

procedure TSkiaDBGridNavigation.CenterOnCell(const Row, Column: Integer);
begin
  CenterOnRow(Row);
  CenterOnColumn(Column);
end;

procedure TSkiaDBGridNavigation.CenterOnRow(const Row: Integer);
begin
  FTopRow := Row - FVisibleRows div 2;
  if FTopRow < 0 then
    FTopRow := 0;
  DoPositionChanged;
end;

procedure TSkiaDBGridNavigation.CenterOnColumn(const Column: Integer);
begin
  FLeftColumn := Column - FVisibleColumns div 2;
  if FLeftColumn < 0 then
    FLeftColumn := 0;
  DoPositionChanged;
end;

procedure TSkiaDBGridNavigation.FitToWindow;
begin
  // Implementation will be added in the specific platform components
end;

procedure TSkiaDBGridNavigation.FitToContent;
begin
  // Implementation will be added in the specific platform components
end;

// Navigation validation
function TSkiaDBGridNavigation.CanNavigateTo(const Row, Column: Integer): Boolean;
begin
  Result := (Row >= 0) and (Row < FTotalRows) and (Column >= 0) and (Column < FTotalColumns);
end;

function TSkiaDBGridNavigation.CanNavigateToRow(const Row: Integer): Boolean;
begin
  Result := (Row >= 0) and (Row < FTotalRows);
end;

function TSkiaDBGridNavigation.CanNavigateToColumn(const Column: Integer): Boolean;
begin
  Result := (Column >= 0) and (Column < FTotalColumns);
end;

function TSkiaDBGridNavigation.CanScrollTo(const Row, Column: Integer): Boolean;
begin
  Result := CanNavigateTo(Row, Column);
end;

function TSkiaDBGridNavigation.CanScrollToRow(const Row: Integer): Boolean;
begin
  Result := CanNavigateToRow(Row);
end;

function TSkiaDBGridNavigation.CanScrollToColumn(const Column: Integer): Boolean;
begin
  Result := CanNavigateToColumn(Column);
end;

// Navigation events
procedure TSkiaDBGridNavigation.DoNavigationChanged;
begin
  if Assigned(FOnNavigationChanged) then
    FOnNavigationChanged(Self);
end;

procedure TSkiaDBGridNavigation.DoRowChanged;
begin
  if Assigned(FOnRowChanged) then
    FOnRowChanged(Self);
end;

procedure TSkiaDBGridNavigation.DoColumnChanged;
begin
  if Assigned(FOnColumnChanged) then
    FOnColumnChanged(Self);
end;

procedure TSkiaDBGridNavigation.DoPositionChanged;
begin
  if Assigned(FOnPositionChanged) then
    FOnPositionChanged(Self);
end;

end.