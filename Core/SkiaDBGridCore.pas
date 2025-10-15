unit SkiaDBGridCore;

interface

uses
  System.Classes, System.Types, System.UITypes, System.Generics.Collections,
  Data.DB, SkiaDBGridTypes, SkiaDBGridData, SkiaDBGridColumns, 
  SkiaDBGridSelection, SkiaDBGridEditing, SkiaDBGridNavigation, 
  SkiaDBGridStyles, SkiaDBGridRenderer;

type
  TSkiaDBGridCore = class(TComponent)
  private
    FData: TSkiaDBGridData;
    FColumns: TSkiaDBGridColumns;
    FSelection: TSkiaDBGridSelection;
    FEditing: TSkiaDBGridEditing;
    FNavigation: TSkiaDBGridNavigation;
    FStyles: TSkiaDBGridStyles;
    FRenderer: TSkiaDBGridRenderer;
    
    FOnCellDraw: TSkiaCellDrawEvent;
    FOnColumnDraw: TSkiaColumnDrawEvent;
    FOnCellClick: TSkiaCellClickEvent;
    FOnCellSelect: TSkiaCellSelectEvent;
    FOnCellEdit: TSkiaCellEditEvent;
    FOnColumnResize: TSkiaColumnResizeEvent;
    FOnRowHeight: TSkiaRowHeightEvent;
    FOnColumnWidth: TSkiaColumnWidthEvent;
    
    FRowHeight: Integer;
    FHeaderHeight: Integer;
    FColumnWidth: Integer;
    FBorderWidth: Integer;
    FScrollBarWidth: Integer;
    
    FVisibleRows: Integer;
    FVisibleColumns: Integer;
    FTotalRows: Integer;
    FTotalColumns: Integer;
    
    FCurrentRow: Integer;
    FCurrentColumn: Integer;
    FTopRow: Integer;
    FLeftColumn: Integer;
    
    FSelectionMode: TSkiaSelectionMode;
    FEditMode: TSkiaEditMode;
    FNavigationMode: TSkiaNavigationMode;
    FGridState: TSkiaGridState;
    
    FShowHeader: Boolean;
    FShowGridLines: Boolean;
    FShowSelection: Boolean;
    FShowFocus: Boolean;
    FShowScrollBars: Boolean;
    FAllowResize: Boolean;
    FAllowSort: Boolean;
    FAllowEdit: Boolean;
    FAllowMultiSelect: Boolean;
    
    procedure SetRowHeight(const Value: Integer);
    procedure SetHeaderHeight(const Value: Integer);
    procedure SetColumnWidth(const Value: Integer);
    procedure SetBorderWidth(const Value: Integer);
    procedure SetScrollBarWidth(const Value: Integer);
    procedure SetCurrentRow(const Value: Integer);
    procedure SetCurrentColumn(const Value: Integer);
    procedure SetTopRow(const Value: Integer);
    procedure SetLeftColumn(const Value: Integer);
    procedure SetSelectionMode(const Value: TSkiaSelectionMode);
    procedure SetEditMode(const Value: TSkiaEditMode);
    procedure SetNavigationMode(const Value: TSkiaNavigationMode);
    procedure SetShowHeader(const Value: Boolean);
    procedure SetShowGridLines(const Value: Boolean);
    procedure SetShowSelection(const Value: Boolean);
    procedure SetShowFocus(const Value: Boolean);
    procedure SetShowScrollBars(const Value: Boolean);
    procedure SetAllowResize(const Value: Boolean);
    procedure SetAllowSort(const Value: Boolean);
    procedure SetAllowEdit(const Value: Boolean);
    procedure SetAllowMultiSelect(const Value: Boolean);
    
    procedure UpdateMetrics;
    procedure UpdateVisibleArea;
    procedure UpdateSelection;
    procedure UpdateEditing;
    procedure UpdateNavigation;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Data operations
    procedure SetDataSource(ADataSource: TDataSource);
    function GetDataSource: TDataSource;
    procedure RefreshData;
    procedure RefreshColumns;
    procedure RefreshGrid;
    
    // Grid operations
    procedure Paint(Canvas: TSkiaCanvas; const ClientRect: TRect);
    procedure Invalidate;
    procedure InvalidateCell(const Row, Column: Integer);
    procedure InvalidateRow(const Row: Integer);
    procedure InvalidateColumn(const Column: Integer);
    procedure InvalidateSelection;
    
    // Navigation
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
    
    // Selection
    procedure SelectRow(const Row: Integer; const AddToSelection: Boolean = False);
    procedure SelectColumn(const Column: Integer; const AddToSelection: Boolean = False);
    procedure SelectCell(const Row, Column: Integer; const AddToSelection: Boolean = False);
    procedure SelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer);
    procedure SelectAll;
    procedure ClearSelection;
    procedure InvertSelection;
    
    // Editing
    procedure StartEdit;
    procedure StopEdit;
    procedure CancelEdit;
    procedure CommitEdit;
    function IsEditing: Boolean;
    function CanEdit: Boolean;
    
    // Column operations
    procedure AddColumn(const FieldName, Title: string; const Width: Integer = 100);
    procedure RemoveColumn(const Index: Integer);
    procedure MoveColumn(const FromIndex, ToIndex: Integer);
    procedure ResizeColumn(const Index: Integer; const NewWidth: Integer);
    procedure ShowColumn(const Index: Integer);
    procedure HideColumn(const Index: Integer);
    procedure SortColumn(const Index: Integer; const Direction: TSkiaSortDirection);
    
    // Utility functions
    function GetCellRect(const Row, Column: Integer): TRect;
    function GetCellAt(const X, Y: Integer): TPoint;
    function GetColumnAt(const X: Integer): Integer;
    function GetRowAt(const Y: Integer): Integer;
    function GetCellData(const Row, Column: Integer): string;
    function GetCellState(const Row, Column: Integer): TSkiaCellState;
    function IsCellSelected(const Row, Column: Integer): Boolean;
    function IsCellVisible(const Row, Column: Integer): Boolean;
    function IsRowVisible(const Row: Integer): Boolean;
    function IsColumnVisible(const Column: Integer): Boolean;
    
    // Properties
    property Data: TSkiaDBGridData read FData;
    property Columns: TSkiaDBGridColumns read FColumns;
    property Selection: TSkiaDBGridSelection read FSelection;
    property Editing: TSkiaDBGridEditing read FEditing;
    property Navigation: TSkiaDBGridNavigation read FNavigation;
    property Styles: TSkiaDBGridStyles read FStyles;
    property Renderer: TSkiaDBGridRenderer read FRenderer;
    
    property RowHeight: Integer read FRowHeight write SetRowHeight default DEFAULT_ROW_HEIGHT;
    property HeaderHeight: Integer read FHeaderHeight write SetHeaderHeight default DEFAULT_HEADER_HEIGHT;
    property ColumnWidth: Integer read FColumnWidth write SetColumnWidth default DEFAULT_COLUMN_WIDTH;
    property BorderWidth: Integer read FBorderWidth write SetBorderWidth default DEFAULT_BORDER_WIDTH;
    property ScrollBarWidth: Integer read FScrollBarWidth write SetScrollBarWidth default DEFAULT_SCROLLBAR_WIDTH;
    
    property VisibleRows: Integer read FVisibleRows;
    property VisibleColumns: Integer read FVisibleColumns;
    property TotalRows: Integer read FTotalRows;
    property TotalColumns: Integer read FTotalColumns;
    
    property CurrentRow: Integer read FCurrentRow write SetCurrentRow;
    property CurrentColumn: Integer read FCurrentColumn write SetCurrentColumn;
    property TopRow: Integer read FTopRow write SetTopRow;
    property LeftColumn: Integer read FLeftColumn write SetLeftColumn;
    
    property SelectionMode: TSkiaSelectionMode read FSelectionMode write SetSelectionMode default smSingle;
    property EditMode: TSkiaEditMode read FEditMode write SetEditMode default emInPlace;
    property NavigationMode: TSkiaNavigationMode read FNavigationMode write SetNavigationMode default nmTab;
    property GridState: TSkiaGridState read FGridState;
    
    property ShowHeader: Boolean read FShowHeader write SetShowHeader default True;
    property ShowGridLines: Boolean read FShowGridLines write SetShowGridLines default True;
    property ShowSelection: Boolean read FShowSelection write SetShowSelection default True;
    property ShowFocus: Boolean read FShowFocus write SetShowFocus default True;
    property ShowScrollBars: Boolean read FShowScrollBars write SetShowScrollBars default True;
    property AllowResize: Boolean read FAllowResize write SetAllowResize default True;
    property AllowSort: Boolean read FAllowSort write SetAllowSort default True;
    property AllowEdit: Boolean read FAllowEdit write SetAllowEdit default True;
    property AllowMultiSelect: Boolean read FAllowMultiSelect write SetAllowMultiSelect default False;
    
    // Events
    property OnCellDraw: TSkiaCellDrawEvent read FOnCellDraw write FOnCellDraw;
    property OnColumnDraw: TSkiaColumnDrawEvent read FOnColumnDraw write FOnColumnDraw;
    property OnCellClick: TSkiaCellClickEvent read FOnCellClick write FOnCellClick;
    property OnCellSelect: TSkiaCellSelectEvent read FOnCellSelect write FOnCellSelect;
    property OnCellEdit: TSkiaCellEditEvent read FOnCellEdit write FOnCellEdit;
    property OnColumnResize: TSkiaColumnResizeEvent read FOnColumnResize write FOnColumnResize;
    property OnRowHeight: TSkiaRowHeightEvent read FOnRowHeight write FOnRowHeight;
    property OnColumnWidth: TSkiaColumnWidthEvent read FOnColumnWidth write FOnColumnWidth;
  end;

implementation

{ TSkiaDBGridCore }

constructor TSkiaDBGridCore.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  // Initialize default values
  FRowHeight := DEFAULT_ROW_HEIGHT;
  FHeaderHeight := DEFAULT_HEADER_HEIGHT;
  FColumnWidth := DEFAULT_COLUMN_WIDTH;
  FBorderWidth := DEFAULT_BORDER_WIDTH;
  FScrollBarWidth := DEFAULT_SCROLLBAR_WIDTH;
  
  FVisibleRows := 0;
  FVisibleColumns := 0;
  FTotalRows := 0;
  FTotalColumns := 0;
  
  FCurrentRow := 0;
  FCurrentColumn := 0;
  FTopRow := 0;
  FLeftColumn := 0;
  
  FSelectionMode := smSingle;
  FEditMode := emInPlace;
  FNavigationMode := nmTab;
  FGridState := gsNormal;
  
  FShowHeader := True;
  FShowGridLines := True;
  FShowSelection := True;
  FShowFocus := True;
  FShowScrollBars := True;
  FAllowResize := True;
  FAllowSort := True;
  FAllowEdit := True;
  FAllowMultiSelect := False;
  
  // Create sub-components
  FData := TSkiaDBGridData.Create(Self);
  FColumns := TSkiaDBGridColumns.Create(Self);
  FSelection := TSkiaDBGridSelection.Create(Self);
  FEditing := TSkiaDBGridEditing.Create(Self);
  FNavigation := TSkiaDBGridNavigation.Create(Self);
  FStyles := TSkiaDBGridStyles.Create(Self);
  FRenderer := TSkiaDBGridRenderer.Create(Self);
  
  // Set up relationships
  FData.Grid := Self;
  FColumns.Grid := Self;
  FSelection.Grid := Self;
  FEditing.Grid := Self;
  FNavigation.Grid := Self;
  FStyles.Grid := Self;
  FRenderer.Grid := Self;
  
  UpdateMetrics;
end;

destructor TSkiaDBGridCore.Destroy;
begin
  FRenderer.Free;
  FStyles.Free;
  FNavigation.Free;
  FEditing.Free;
  FSelection.Free;
  FColumns.Free;
  FData.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridCore.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FData.DataSource then
      FData.DataSource := nil;
  end;
end;

procedure TSkiaDBGridCore.SetRowHeight(const Value: Integer);
begin
  if FRowHeight <> Value then
  begin
    FRowHeight := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetHeaderHeight(const Value: Integer);
begin
  if FHeaderHeight <> Value then
  begin
    FHeaderHeight := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetColumnWidth(const Value: Integer);
begin
  if FColumnWidth <> Value then
  begin
    FColumnWidth := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetBorderWidth(const Value: Integer);
begin
  if FBorderWidth <> Value then
  begin
    FBorderWidth := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetScrollBarWidth(const Value: Integer);
begin
  if FScrollBarWidth <> Value then
  begin
    FScrollBarWidth := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetCurrentRow(const Value: Integer);
begin
  if FCurrentRow <> Value then
  begin
    FCurrentRow := Value;
    UpdateSelection;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetCurrentColumn(const Value: Integer);
begin
  if FCurrentColumn <> Value then
  begin
    FCurrentColumn := Value;
    UpdateSelection;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetTopRow(const Value: Integer);
begin
  if FTopRow <> Value then
  begin
    FTopRow := Value;
    UpdateVisibleArea;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetLeftColumn(const Value: Integer);
begin
  if FLeftColumn <> Value then
  begin
    FLeftColumn := Value;
    UpdateVisibleArea;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetSelectionMode(const Value: TSkiaSelectionMode);
begin
  if FSelectionMode <> Value then
  begin
    FSelectionMode := Value;
    UpdateSelection;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetEditMode(const Value: TSkiaEditMode);
begin
  if FEditMode <> Value then
  begin
    FEditMode := Value;
    UpdateEditing;
  end;
end;

procedure TSkiaDBGridCore.SetNavigationMode(const Value: TSkiaNavigationMode);
begin
  if FNavigationMode <> Value then
  begin
    FNavigationMode := Value;
    UpdateNavigation;
  end;
end;

procedure TSkiaDBGridCore.SetShowHeader(const Value: Boolean);
begin
  if FShowHeader <> Value then
  begin
    FShowHeader := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetShowGridLines(const Value: Boolean);
begin
  if FShowGridLines <> Value then
  begin
    FShowGridLines := Value;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetShowSelection(const Value: Boolean);
begin
  if FShowSelection <> Value then
  begin
    FShowSelection := Value;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetShowFocus(const Value: Boolean);
begin
  if FShowFocus <> Value then
  begin
    FShowFocus := Value;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetShowScrollBars(const Value: Boolean);
begin
  if FShowScrollBars <> Value then
  begin
    FShowScrollBars := Value;
    UpdateMetrics;
    Invalidate;
  end;
end;

procedure TSkiaDBGridCore.SetAllowResize(const Value: Boolean);
begin
  FAllowResize := Value;
end;

procedure TSkiaDBGridCore.SetAllowSort(const Value: Boolean);
begin
  FAllowSort := Value;
end;

procedure TSkiaDBGridCore.SetAllowEdit(const Value: Boolean);
begin
  FAllowEdit := Value;
end;

procedure TSkiaDBGridCore.SetAllowMultiSelect(const Value: Boolean);
begin
  FAllowMultiSelect := Value;
end;

procedure TSkiaDBGridCore.UpdateMetrics;
begin
  // Update grid metrics based on current settings
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.UpdateVisibleArea;
begin
  // Update visible area calculations
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.UpdateSelection;
begin
  // Update selection state
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.UpdateEditing;
begin
  // Update editing state
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.UpdateNavigation;
begin
  // Update navigation state
  // This will be implemented in the specific platform components
end;

// Data operations
procedure TSkiaDBGridCore.SetDataSource(ADataSource: TDataSource);
begin
  FData.DataSource := ADataSource;
  RefreshData;
end;

function TSkiaDBGridCore.GetDataSource: TDataSource;
begin
  Result := FData.DataSource;
end;

procedure TSkiaDBGridCore.RefreshData;
begin
  FData.Refresh;
  UpdateMetrics;
  Invalidate;
end;

procedure TSkiaDBGridCore.RefreshColumns;
begin
  FColumns.Refresh;
  UpdateMetrics;
  Invalidate;
end;

procedure TSkiaDBGridCore.RefreshGrid;
begin
  RefreshData;
  RefreshColumns;
end;

// Grid operations
procedure TSkiaDBGridCore.Paint(Canvas: TSkiaCanvas; const ClientRect: TRect);
begin
  FRenderer.Paint(Canvas, ClientRect);
end;

procedure TSkiaDBGridCore.Invalidate;
begin
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.InvalidateCell(const Row, Column: Integer);
begin
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.InvalidateRow(const Row: Integer);
begin
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.InvalidateColumn(const Column: Integer);
begin
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridCore.InvalidateSelection;
begin
  // This will be implemented in the specific platform components
end;

// Navigation methods
procedure TSkiaDBGridCore.GoToRow(const Row: Integer);
begin
  FNavigation.GoToRow(Row);
end;

procedure TSkiaDBGridCore.GoToColumn(const Column: Integer);
begin
  FNavigation.GoToColumn(Column);
end;

procedure TSkiaDBGridCore.GoToCell(const Row, Column: Integer);
begin
  FNavigation.GoToCell(Row, Column);
end;

procedure TSkiaDBGridCore.GoToFirstRow;
begin
  FNavigation.GoToFirstRow;
end;

procedure TSkiaDBGridCore.GoToLastRow;
begin
  FNavigation.GoToLastRow;
end;

procedure TSkiaDBGridCore.GoToFirstColumn;
begin
  FNavigation.GoToFirstColumn;
end;

procedure TSkiaDBGridCore.GoToLastColumn;
begin
  FNavigation.GoToLastColumn;
end;

procedure TSkiaDBGridCore.GoToNextRow;
begin
  FNavigation.GoToNextRow;
end;

procedure TSkiaDBGridCore.GoToPreviousRow;
begin
  FNavigation.GoToPreviousRow;
end;

procedure TSkiaDBGridCore.GoToNextColumn;
begin
  FNavigation.GoToNextColumn;
end;

procedure TSkiaDBGridCore.GoToPreviousColumn;
begin
  FNavigation.GoToPreviousColumn;
end;

procedure TSkiaDBGridCore.GoToNextPage;
begin
  FNavigation.GoToNextPage;
end;

procedure TSkiaDBGridCore.GoToPreviousPage;
begin
  FNavigation.GoToPreviousPage;
end;

// Selection methods
procedure TSkiaDBGridCore.SelectRow(const Row: Integer; const AddToSelection: Boolean = False);
begin
  FSelection.SelectRow(Row, AddToSelection);
end;

procedure TSkiaDBGridCore.SelectColumn(const Column: Integer; const AddToSelection: Boolean = False);
begin
  FSelection.SelectColumn(Column, AddToSelection);
end;

procedure TSkiaDBGridCore.SelectCell(const Row, Column: Integer; const AddToSelection: Boolean = False);
begin
  FSelection.SelectCell(Row, Column, AddToSelection);
end;

procedure TSkiaDBGridCore.SelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer);
begin
  FSelection.SelectRange(StartRow, StartColumn, EndRow, EndColumn);
end;

procedure TSkiaDBGridCore.SelectAll;
begin
  FSelection.SelectAll;
end;

procedure TSkiaDBGridCore.ClearSelection;
begin
  FSelection.ClearSelection;
end;

procedure TSkiaDBGridCore.InvertSelection;
begin
  FSelection.InvertSelection;
end;

// Editing methods
procedure TSkiaDBGridCore.StartEdit;
begin
  FEditing.StartEdit;
end;

procedure TSkiaDBGridCore.StopEdit;
begin
  FEditing.StopEdit;
end;

procedure TSkiaDBGridCore.CancelEdit;
begin
  FEditing.CancelEdit;
end;

procedure TSkiaDBGridCore.CommitEdit;
begin
  FEditing.CommitEdit;
end;

function TSkiaDBGridCore.IsEditing: Boolean;
begin
  Result := FEditing.IsEditing;
end;

function TSkiaDBGridCore.CanEdit: Boolean;
begin
  Result := FEditing.CanEdit;
end;

// Column operations
procedure TSkiaDBGridCore.AddColumn(const FieldName, Title: string; const Width: Integer = 100);
begin
  FColumns.AddColumn(FieldName, Title, Width);
end;

procedure TSkiaDBGridCore.RemoveColumn(const Index: Integer);
begin
  FColumns.RemoveColumn(Index);
end;

procedure TSkiaDBGridCore.MoveColumn(const FromIndex, ToIndex: Integer);
begin
  FColumns.MoveColumn(FromIndex, ToIndex);
end;

procedure TSkiaDBGridCore.ResizeColumn(const Index: Integer; const NewWidth: Integer);
begin
  FColumns.ResizeColumn(Index, NewWidth);
end;

procedure TSkiaDBGridCore.ShowColumn(const Index: Integer);
begin
  FColumns.ShowColumn(Index);
end;

procedure TSkiaDBGridCore.HideColumn(const Index: Integer);
begin
  FColumns.HideColumn(Index);
end;

procedure TSkiaDBGridCore.SortColumn(const Index: Integer; const Direction: TSkiaSortDirection);
begin
  FColumns.SortColumn(Index, Direction);
end;

// Utility functions
function TSkiaDBGridCore.GetCellRect(const Row, Column: Integer): TRect;
begin
  Result := FRenderer.GetCellRect(Row, Column);
end;

function TSkiaDBGridCore.GetCellAt(const X, Y: Integer): TPoint;
begin
  Result := FRenderer.GetCellAt(X, Y);
end;

function TSkiaDBGridCore.GetColumnAt(const X: Integer): Integer;
begin
  Result := FRenderer.GetColumnAt(X);
end;

function TSkiaDBGridCore.GetRowAt(const Y: Integer): Integer;
begin
  Result := FRenderer.GetRowAt(Y);
end;

function TSkiaDBGridCore.GetCellData(const Row, Column: Integer): string;
begin
  Result := FData.GetCellData(Row, Column);
end;

function TSkiaDBGridCore.GetCellState(const Row, Column: Integer): TSkiaCellState;
begin
  Result := FRenderer.GetCellState(Row, Column);
end;

function TSkiaDBGridCore.IsCellSelected(const Row, Column: Integer): Boolean;
begin
  Result := FSelection.IsCellSelected(Row, Column);
end;

function TSkiaDBGridCore.IsCellVisible(const Row, Column: Integer): Boolean;
begin
  Result := FRenderer.IsCellVisible(Row, Column);
end;

function TSkiaDBGridCore.IsRowVisible(const Row: Integer): Boolean;
begin
  Result := FRenderer.IsRowVisible(Row);
end;

function TSkiaDBGridCore.IsColumnVisible(const Column: Integer): Boolean;
begin
  Result := FRenderer.IsColumnVisible(Column);
end;

end.