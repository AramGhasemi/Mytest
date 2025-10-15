unit SkiaDBGridSelection;

interface

uses
  System.Classes, System.Types, System.Generics.Collections,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridSelection = class(TComponent)
  private
    FGrid: TSkiaDBGridCore;
    FSelectionMode: TSkiaSelectionMode;
    FMultiSelect: Boolean;
    FCurrentRow: Integer;
    FCurrentColumn: Integer;
    FSelectedRows: TList<Integer>;
    FSelectedColumns: TList<Integer>;
    FSelectedCells: TList<TPoint>;
    FSelectionStart: TPoint;
    FSelectionEnd: TPoint;
    FIsSelecting: Boolean;
    FOnSelectionChanged: TNotifyEvent;
    FOnCellSelected: TSkiaCellSelectEvent;
    FOnRowSelected: TNotifyEvent;
    FOnColumnSelected: TNotifyEvent;
    
    procedure SetSelectionMode(const Value: TSkiaSelectionMode);
    procedure SetMultiSelect(const Value: Boolean);
    procedure SetCurrentRow(const Value: Integer);
    procedure SetCurrentColumn(const Value: Integer);
    procedure SetSelectionStart(const Value: TPoint);
    procedure SetSelectionEnd(const Value: TPoint);
    procedure SetIsSelecting(const Value: Boolean);
    
    procedure UpdateSelection;
    procedure UpdateCurrentCell;
    procedure UpdateSelectedRows;
    procedure UpdateSelectedColumns;
    procedure UpdateSelectedCells;
    
    function GetSelectedRowCount: Integer;
    function GetSelectedColumnCount: Integer;
    function GetSelectedCellCount: Integer;
    function GetHasSelection: Boolean;
    function GetHasRowSelection: Boolean;
    function GetHasColumnSelection: Boolean;
    function GetHasCellSelection: Boolean;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Selection operations
    procedure ClearSelection;
    procedure SelectAll;
    procedure InvertSelection;
    procedure SelectRow(const Row: Integer; const AddToSelection: Boolean = False);
    procedure SelectColumn(const Column: Integer; const AddToSelection: Boolean = False);
    procedure SelectCell(const Row, Column: Integer; const AddToSelection: Boolean = False);
    procedure SelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer);
    procedure SelectRangeByPoints(const StartPoint, EndPoint: TPoint);
    
    // Selection queries
    function IsRowSelected(const Row: Integer): Boolean;
    function IsColumnSelected(const Column: Integer): Boolean;
    function IsCellSelected(const Row, Column: Integer): Boolean;
    function IsRangeSelected(const StartRow, StartColumn, EndRow, EndColumn: Integer): Boolean;
    function IsPointSelected(const Point: TPoint): Boolean;
    
    // Selection information
    function GetSelectedRows: TArray<Integer>;
    function GetSelectedColumns: TArray<Integer>;
    function GetSelectedCells: TArray<TPoint>;
    function GetSelectionBounds: TRect;
    function GetSelectionCount: Integer;
    function GetFirstSelectedRow: Integer;
    function GetLastSelectedRow: Integer;
    function GetFirstSelectedColumn: Integer;
    function GetLastSelectedColumn: Integer;
    function GetFirstSelectedCell: TPoint;
    function GetLastSelectedCell: TPoint;
    
    // Selection utilities
    procedure ExtendSelection(const Row, Column: Integer);
    procedure ContractSelection(const Row, Column: Integer);
    procedure MoveSelection(const DeltaRow, DeltaColumn: Integer);
    procedure ResizeSelection(const DeltaRow, DeltaColumn: Integer);
    procedure AnchorSelection(const Row, Column: Integer);
    procedure UnanchorSelection;
    
    // Selection validation
    function CanSelectRow(const Row: Integer): Boolean;
    function CanSelectColumn(const Column: Integer): Boolean;
    function CanSelectCell(const Row, Column: Integer): Boolean;
    function CanSelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer): Boolean;
    function CanExtendSelection(const Row, Column: Integer): Boolean;
    function CanContractSelection(const Row, Column: Integer): Boolean;
    
    // Selection events
    procedure DoSelectionChanged;
    procedure DoCellSelected(const Row, Column: Integer; const Selected: Boolean);
    procedure DoRowSelected(const Row: Integer);
    procedure DoColumnSelected(const Column: Integer);
    
    // Properties
    property Grid: TSkiaDBGridCore read FGrid;
    property SelectionMode: TSkiaSelectionMode read FSelectionMode write SetSelectionMode;
    property MultiSelect: Boolean read FMultiSelect write SetMultiSelect;
    property CurrentRow: Integer read FCurrentRow write SetCurrentRow;
    property CurrentColumn: Integer read FCurrentColumn write SetCurrentColumn;
    property SelectionStart: TPoint read FSelectionStart write SetSelectionStart;
    property SelectionEnd: TPoint read FSelectionEnd write SetSelectionEnd;
    property IsSelecting: Boolean read FIsSelecting write SetIsSelecting;
    
    property SelectedRowCount: Integer read GetSelectedRowCount;
    property SelectedColumnCount: Integer read GetSelectedColumnCount;
    property SelectedCellCount: Integer read GetSelectedCellCount;
    property HasSelection: Boolean read GetHasSelection;
    property HasRowSelection: Boolean read GetHasRowSelection;
    property HasColumnSelection: Boolean read GetHasColumnSelection;
    property HasCellSelection: Boolean read GetHasCellSelection;
    
    // Events
    property OnSelectionChanged: TNotifyEvent read FOnSelectionChanged write FOnSelectionChanged;
    property OnCellSelected: TSkiaCellSelectEvent read FOnCellSelected write FOnCellSelected;
    property OnRowSelected: TNotifyEvent read FOnRowSelected write FOnRowSelected;
    property OnColumnSelected: TNotifyEvent read FOnColumnSelected write FOnColumnSelected;
  end;

implementation

{ TSkiaDBGridSelection }

constructor TSkiaDBGridSelection.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGrid := nil;
  FSelectionMode := smSingle;
  FMultiSelect := False;
  FCurrentRow := 0;
  FCurrentColumn := 0;
  FSelectedRows := TList<Integer>.Create;
  FSelectedColumns := TList<Integer>.Create;
  FSelectedCells := TList<TPoint>.Create;
  FSelectionStart := Point(0, 0);
  FSelectionEnd := Point(0, 0);
  FIsSelecting := False;
end;

destructor TSkiaDBGridSelection.Destroy;
begin
  FSelectedCells.Free;
  FSelectedColumns.Free;
  FSelectedRows.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridSelection.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
  end;
end;

procedure TSkiaDBGridSelection.SetSelectionMode(const Value: TSkiaSelectionMode);
begin
  if FSelectionMode <> Value then
  begin
    FSelectionMode := Value;
    UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.SetMultiSelect(const Value: Boolean);
begin
  if FMultiSelect <> Value then
  begin
    FMultiSelect := Value;
    if not FMultiSelect then
      ClearSelection;
  end;
end;

procedure TSkiaDBGridSelection.SetCurrentRow(const Value: Integer);
begin
  if FCurrentRow <> Value then
  begin
    FCurrentRow := Value;
    UpdateCurrentCell;
  end;
end;

procedure TSkiaDBGridSelection.SetCurrentColumn(const Value: Integer);
begin
  if FCurrentColumn <> Value then
  begin
    FCurrentColumn := Value;
    UpdateCurrentCell;
  end;
end;

procedure TSkiaDBGridSelection.SetSelectionStart(const Value: TPoint);
begin
  if FSelectionStart <> Value then
  begin
    FSelectionStart := Value;
    UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.SetSelectionEnd(const Value: TPoint);
begin
  if FSelectionEnd <> Value then
  begin
    FSelectionEnd := Value;
    UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.SetIsSelecting(const Value: Boolean);
begin
  if FIsSelecting <> Value then
  begin
    FIsSelecting := Value;
    if not FIsSelecting then
      UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.UpdateSelection;
begin
  case FSelectionMode of
    smNone:
      ClearSelection;
    smSingle:
      begin
        ClearSelection;
        SelectCell(FCurrentRow, FCurrentColumn, False);
      end;
    smMulti:
      begin
        if not FMultiSelect then
          ClearSelection;
        SelectCell(FCurrentRow, FCurrentColumn, FMultiSelect);
      end;
    smRow:
      begin
        ClearSelection;
        SelectRow(FCurrentRow, False);
      end;
    smColumn:
      begin
        ClearSelection;
        SelectColumn(FCurrentColumn, False);
      end;
    smCell:
      begin
        ClearSelection;
        SelectCell(FCurrentRow, FCurrentColumn, False);
      end;
  end;
  DoSelectionChanged;
end;

procedure TSkiaDBGridSelection.UpdateCurrentCell;
begin
  if Assigned(FGrid) then
  begin
    FGrid.CurrentRow := FCurrentRow;
    FGrid.CurrentColumn := FCurrentColumn;
  end;
end;

procedure TSkiaDBGridSelection.UpdateSelectedRows;
begin
  FSelectedRows.Clear;
  if FSelectionMode in [smRow, smMulti] then
  begin
    if FIsSelecting then
    begin
      // Add rows in the selection range
      for var I := Min(FSelectionStart.Y, FSelectionEnd.Y) to Max(FSelectionStart.Y, FSelectionEnd.Y) do
      begin
        if CanSelectRow(I) then
          FSelectedRows.Add(I);
      end;
    end
    else
    begin
      // Add current row
      if CanSelectRow(FCurrentRow) then
        FSelectedRows.Add(FCurrentRow);
    end;
  end;
end;

procedure TSkiaDBGridSelection.UpdateSelectedColumns;
begin
  FSelectedColumns.Clear;
  if FSelectionMode in [smColumn, smMulti] then
  begin
    if FIsSelecting then
    begin
      // Add columns in the selection range
      for var I := Min(FSelectionStart.X, FSelectionEnd.X) to Max(FSelectionStart.X, FSelectionEnd.X) do
      begin
        if CanSelectColumn(I) then
          FSelectedColumns.Add(I);
      end;
    end
    else
    begin
      // Add current column
      if CanSelectColumn(FCurrentColumn) then
        FSelectedColumns.Add(FCurrentColumn);
    end;
  end;
end;

procedure TSkiaDBGridSelection.UpdateSelectedCells;
begin
  FSelectedCells.Clear;
  if FSelectionMode in [smCell, smMulti] then
  begin
    if FIsSelecting then
    begin
      // Add cells in the selection range
      for var Row := Min(FSelectionStart.Y, FSelectionEnd.Y) to Max(FSelectionStart.Y, FSelectionEnd.Y) do
      begin
        for var Col := Min(FSelectionStart.X, FSelectionEnd.X) to Max(FSelectionStart.X, FSelectionEnd.X) do
        begin
          if CanSelectCell(Row, Col) then
            FSelectedCells.Add(Point(Col, Row));
        end;
      end;
    end
    else
    begin
      // Add current cell
      if CanSelectCell(FCurrentRow, FCurrentColumn) then
        FSelectedCells.Add(Point(FCurrentColumn, FCurrentRow));
    end;
  end;
end;

function TSkiaDBGridSelection.GetSelectedRowCount: Integer;
begin
  Result := FSelectedRows.Count;
end;

function TSkiaDBGridSelection.GetSelectedColumnCount: Integer;
begin
  Result := FSelectedColumns.Count;
end;

function TSkiaDBGridSelection.GetSelectedCellCount: Integer;
begin
  Result := FSelectedCells.Count;
end;

function TSkiaDBGridSelection.GetHasSelection: Boolean;
begin
  Result := (FSelectedRows.Count > 0) or (FSelectedColumns.Count > 0) or (FSelectedCells.Count > 0);
end;

function TSkiaDBGridSelection.GetHasRowSelection: Boolean;
begin
  Result := FSelectedRows.Count > 0;
end;

function TSkiaDBGridSelection.GetHasColumnSelection: Boolean;
begin
  Result := FSelectedColumns.Count > 0;
end;

function TSkiaDBGridSelection.GetHasCellSelection: Boolean;
begin
  Result := FSelectedCells.Count > 0;
end;

// Selection operations
procedure TSkiaDBGridSelection.ClearSelection;
begin
  FSelectedRows.Clear;
  FSelectedColumns.Clear;
  FSelectedCells.Clear;
  FSelectionStart := Point(0, 0);
  FSelectionEnd := Point(0, 0);
  FIsSelecting := False;
  DoSelectionChanged;
end;

procedure TSkiaDBGridSelection.SelectAll;
begin
  if Assigned(FGrid) then
  begin
    case FSelectionMode of
      smRow:
        for var I := 0 to FGrid.TotalRows - 1 do
          SelectRow(I, True);
      smColumn:
        for var I := 0 to FGrid.TotalColumns - 1 do
          SelectColumn(I, True);
      smCell:
        for var Row := 0 to FGrid.TotalRows - 1 do
        begin
          for var Col := 0 to FGrid.TotalColumns - 1 do
            SelectCell(Row, Col, True);
        end;
    end;
  end;
end;

procedure TSkiaDBGridSelection.InvertSelection;
begin
  if Assigned(FGrid) then
  begin
    case FSelectionMode of
      smRow:
        for var I := 0 to FGrid.TotalRows - 1 do
        begin
          if IsRowSelected(I) then
            FSelectedRows.Remove(I)
          else
            SelectRow(I, True);
        end;
      smColumn:
        for var I := 0 to FGrid.TotalColumns - 1 do
        begin
          if IsColumnSelected(I) then
            FSelectedColumns.Remove(I)
          else
            SelectColumn(I, True);
        end;
      smCell:
        for var Row := 0 to FGrid.TotalRows - 1 do
        begin
          for var Col := 0 to FGrid.TotalColumns - 1 do
          begin
            if IsCellSelected(Row, Col) then
              FSelectedCells.Remove(Point(Col, Row))
            else
              SelectCell(Row, Col, True);
          end;
        end;
    end;
  end;
end;

procedure TSkiaDBGridSelection.SelectRow(const Row: Integer; const AddToSelection: Boolean = False);
begin
  if CanSelectRow(Row) then
  begin
    if not AddToSelection then
      ClearSelection;
    
    if not FSelectedRows.Contains(Row) then
    begin
      FSelectedRows.Add(Row);
      DoRowSelected(Row);
    end;
    
    DoSelectionChanged;
  end;
end;

procedure TSkiaDBGridSelection.SelectColumn(const Column: Integer; const AddToSelection: Boolean = False);
begin
  if CanSelectColumn(Column) then
  begin
    if not AddToSelection then
      ClearSelection;
    
    if not FSelectedColumns.Contains(Column) then
    begin
      FSelectedColumns.Add(Column);
      DoColumnSelected(Column);
    end;
    
    DoSelectionChanged;
  end;
end;

procedure TSkiaDBGridSelection.SelectCell(const Row, Column: Integer; const AddToSelection: Boolean = False);
begin
  if CanSelectCell(Row, Column) then
  begin
    if not AddToSelection then
      ClearSelection;
    
    var CellPoint := Point(Column, Row);
    if not FSelectedCells.Contains(CellPoint) then
    begin
      FSelectedCells.Add(CellPoint);
      DoCellSelected(Row, Column, True);
    end;
    
    DoSelectionChanged;
  end;
end;

procedure TSkiaDBGridSelection.SelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer);
begin
  if CanSelectRange(StartRow, StartColumn, EndRow, EndColumn) then
  begin
    ClearSelection;
    FSelectionStart := Point(StartColumn, StartRow);
    FSelectionEnd := Point(EndColumn, EndRow);
    FIsSelecting := True;
    UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.SelectRangeByPoints(const StartPoint, EndPoint: TPoint);
begin
  SelectRange(StartPoint.Y, StartPoint.X, EndPoint.Y, EndPoint.X);
end;

// Selection queries
function TSkiaDBGridSelection.IsRowSelected(const Row: Integer): Boolean;
begin
  Result := FSelectedRows.Contains(Row);
end;

function TSkiaDBGridSelection.IsColumnSelected(const Column: Integer): Boolean;
begin
  Result := FSelectedColumns.Contains(Column);
end;

function TSkiaDBGridSelection.IsCellSelected(const Row, Column: Integer): Boolean;
begin
  Result := FSelectedCells.Contains(Point(Column, Row));
end;

function TSkiaDBGridSelection.IsRangeSelected(const StartRow, StartColumn, EndRow, EndColumn: Integer): Boolean;
begin
  Result := False;
  for var Row := StartRow to EndRow do
  begin
    for var Col := StartColumn to EndColumn do
    begin
      if not IsCellSelected(Row, Col) then
        Exit;
    end;
  end;
  Result := True;
end;

function TSkiaDBGridSelection.IsPointSelected(const Point: TPoint): Boolean;
begin
  Result := IsCellSelected(Point.Y, Point.X);
end;

// Selection information
function TSkiaDBGridSelection.GetSelectedRows: TArray<Integer>;
begin
  Result := FSelectedRows.ToArray;
end;

function TSkiaDBGridSelection.GetSelectedColumns: TArray<Integer>;
begin
  Result := FSelectedColumns.ToArray;
end;

function TSkiaDBGridSelection.GetSelectedCells: TArray<TPoint>;
begin
  Result := FSelectedCells.ToArray;
end;

function TSkiaDBGridSelection.GetSelectionBounds: TRect;
begin
  if FSelectedCells.Count > 0 then
  begin
    var MinX := FSelectedCells[0].X;
    var MaxX := FSelectedCells[0].X;
    var MinY := FSelectedCells[0].Y;
    var MaxY := FSelectedCells[0].Y;
    
    for var I := 1 to FSelectedCells.Count - 1 do
    begin
      MinX := Min(MinX, FSelectedCells[I].X);
      MaxX := Max(MaxX, FSelectedCells[I].X);
      MinY := Min(MinY, FSelectedCells[I].Y);
      MaxY := Max(MaxY, FSelectedCells[I].Y);
    end;
    
    Result := Rect(MinX, MinY, MaxX, MaxY);
  end
  else
    Result := TRect.Empty;
end;

function TSkiaDBGridSelection.GetSelectionCount: Integer;
begin
  Result := FSelectedRows.Count + FSelectedColumns.Count + FSelectedCells.Count;
end;

function TSkiaDBGridSelection.GetFirstSelectedRow: Integer;
begin
  if FSelectedRows.Count > 0 then
    Result := FSelectedRows[0]
  else
    Result := -1;
end;

function TSkiaDBGridSelection.GetLastSelectedRow: Integer;
begin
  if FSelectedRows.Count > 0 then
    Result := FSelectedRows[FSelectedRows.Count - 1]
  else
    Result := -1;
end;

function TSkiaDBGridSelection.GetFirstSelectedColumn: Integer;
begin
  if FSelectedColumns.Count > 0 then
    Result := FSelectedColumns[0]
  else
    Result := -1;
end;

function TSkiaDBGridSelection.GetLastSelectedColumn: Integer;
begin
  if FSelectedColumns.Count > 0 then
    Result := FSelectedColumns[FSelectedColumns.Count - 1]
  else
    Result := -1;
end;

function TSkiaDBGridSelection.GetFirstSelectedCell: TPoint;
begin
  if FSelectedCells.Count > 0 then
    Result := FSelectedCells[0]
  else
    Result := Point(-1, -1);
end;

function TSkiaDBGridSelection.GetLastSelectedCell: TPoint;
begin
  if FSelectedCells.Count > 0 then
    Result := FSelectedCells[FSelectedCells.Count - 1]
  else
    Result := Point(-1, -1);
end;

// Selection utilities
procedure TSkiaDBGridSelection.ExtendSelection(const Row, Column: Integer);
begin
  if CanExtendSelection(Row, Column) then
  begin
    FSelectionEnd := Point(Column, Row);
    FIsSelecting := True;
    UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.ContractSelection(const Row, Column: Integer);
begin
  if CanContractSelection(Row, Column) then
  begin
    FSelectionEnd := Point(Column, Row);
    FIsSelecting := True;
    UpdateSelection;
  end;
end;

procedure TSkiaDBGridSelection.MoveSelection(const DeltaRow, DeltaColumn: Integer);
begin
  // Implementation will be added in the specific platform components
end;

procedure TSkiaDBGridSelection.ResizeSelection(const DeltaRow, DeltaColumn: Integer);
begin
  // Implementation will be added in the specific platform components
end;

procedure TSkiaDBGridSelection.AnchorSelection(const Row, Column: Integer);
begin
  FSelectionStart := Point(Column, Row);
  FSelectionEnd := Point(Column, Row);
  FIsSelecting := True;
end;

procedure TSkiaDBGridSelection.UnanchorSelection;
begin
  FIsSelecting := False;
  UpdateSelection;
end;

// Selection validation
function TSkiaDBGridSelection.CanSelectRow(const Row: Integer): Boolean;
begin
  Result := Assigned(FGrid) and (Row >= 0) and (Row < FGrid.TotalRows);
end;

function TSkiaDBGridSelection.CanSelectColumn(const Column: Integer): Boolean;
begin
  Result := Assigned(FGrid) and (Column >= 0) and (Column < FGrid.TotalColumns);
end;

function TSkiaDBGridSelection.CanSelectCell(const Row, Column: Integer): Boolean;
begin
  Result := CanSelectRow(Row) and CanSelectColumn(Column);
end;

function TSkiaDBGridSelection.CanSelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer): Boolean;
begin
  Result := CanSelectCell(StartRow, StartColumn) and CanSelectCell(EndRow, EndColumn);
end;

function TSkiaDBGridSelection.CanExtendSelection(const Row, Column: Integer): Boolean;
begin
  Result := CanSelectCell(Row, Column) and FIsSelecting;
end;

function TSkiaDBGridSelection.CanContractSelection(const Row, Column: Integer): Boolean;
begin
  Result := CanSelectCell(Row, Column) and FIsSelecting;
end;

// Selection events
procedure TSkiaDBGridSelection.DoSelectionChanged;
begin
  if Assigned(FOnSelectionChanged) then
    FOnSelectionChanged(Self);
end;

procedure TSkiaDBGridSelection.DoCellSelected(const Row, Column: Integer; const Selected: Boolean);
begin
  if Assigned(FOnCellSelected) then
    FOnCellSelected(Self, Row, Column, Selected);
end;

procedure TSkiaDBGridSelection.DoRowSelected(const Row: Integer);
begin
  if Assigned(FOnRowSelected) then
    FOnRowSelected(Self);
end;

procedure TSkiaDBGridSelection.DoColumnSelected(const Column: Integer);
begin
  if Assigned(FOnColumnSelected) then
    FOnColumnSelected(Self);
end;

end.