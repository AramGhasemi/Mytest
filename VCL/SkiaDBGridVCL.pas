unit SkiaDBGridVCL;

interface

uses
  System.Classes, System.Types, System.UITypes, System.Generics.Collections,
  VCL.Controls, VCL.Graphics, VCL.StdCtrls, VCL.Forms, VCL.Menus,
  Data.DB, Skia, Skia.VCL,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridVCL = class(TCustomControl)
  private
    FGrid: TSkiaDBGridCore;
    FSkiaControl: TSkiaControl;
    FCanvas: TSkiaCanvas;
    FFont: TSkiaFont;
    FBrush: TSkiaBrush;
    FPen: TSkiaPen;
    FOnCellDraw: TSkiaCellDrawEvent;
    FOnColumnDraw: TSkiaColumnDrawEvent;
    FOnCellClick: TSkiaCellClickEvent;
    FOnCellSelect: TSkiaCellSelectEvent;
    FOnCellEdit: TSkiaCellEditEvent;
    FOnColumnResize: TSkiaColumnResizeEvent;
    FOnRowHeight: TSkiaRowHeightEvent;
    FOnColumnWidth: TSkiaColumnWidthEvent;
    
    procedure SetDataSource(const Value: TDataSource);
    function GetDataSource: TDataSource;
    procedure SetRowHeight(const Value: Integer);
    function GetRowHeight: Integer;
    procedure SetHeaderHeight(const Value: Integer);
    function GetHeaderHeight: Integer;
    procedure SetColumnWidth(const Value: Integer);
    function GetColumnWidth: Integer;
    procedure SetBorderWidth(const Value: Integer);
    function GetBorderWidth: Integer;
    procedure SetScrollBarWidth(const Value: Integer);
    function GetScrollBarWidth: Integer;
    procedure SetCurrentRow(const Value: Integer);
    function GetCurrentRow: Integer;
    procedure SetCurrentColumn(const Value: Integer);
    function GetCurrentColumn: Integer;
    procedure SetTopRow(const Value: Integer);
    function GetTopRow: Integer;
    procedure SetLeftColumn(const Value: Integer);
    function GetLeftColumn: Integer;
    procedure SetSelectionMode(const Value: TSkiaSelectionMode);
    function GetSelectionMode: TSkiaSelectionMode;
    procedure SetEditMode(const Value: TSkiaEditMode);
    function GetEditMode: TSkiaEditMode;
    procedure SetNavigationMode(const Value: TSkiaNavigationMode);
    function GetNavigationMode: TSkiaNavigationMode;
    procedure SetShowHeader(const Value: Boolean);
    function GetShowHeader: Boolean;
    procedure SetShowGridLines(const Value: Boolean);
    function GetShowGridLines: Boolean;
    procedure SetShowSelection(const Value: Boolean);
    function GetShowSelection: Boolean;
    procedure SetShowFocus(const Value: Boolean);
    function GetShowFocus: Boolean;
    procedure SetShowScrollBars(const Value: Boolean);
    function GetShowScrollBars: Boolean;
    procedure SetAllowResize(const Value: Boolean);
    function GetAllowResize: Boolean;
    procedure SetAllowSort(const Value: Boolean);
    function GetAllowSort: Boolean;
    procedure SetAllowEdit(const Value: Boolean);
    function GetAllowEdit: Boolean;
    procedure SetAllowMultiSelect(const Value: Boolean);
    function GetAllowMultiSelect: Boolean;
    
    procedure OnGridCellDraw(Sender: TObject; Canvas: TSkiaCanvas; const CellRect: TRect; 
      const CellData: string; const CellState: TSkiaCellState);
    procedure OnGridColumnDraw(Sender: TObject; Canvas: TSkiaCanvas; const HeaderRect: TRect; 
      const ColumnTitle: string; const ColumnIndex: Integer);
    procedure OnGridCellClick(Sender: TObject; const Row, Column: Integer; const CellRect: TRect);
    procedure OnGridCellSelect(Sender: TObject; const Row, Column: Integer; const Selected: Boolean);
    procedure OnGridCellEdit(Sender: TObject; const Row, Column: Integer; 
      const OldValue, NewValue: string);
    procedure OnGridColumnResize(Sender: TObject; const ColumnIndex: Integer; 
      const OldWidth, NewWidth: Integer);
    procedure OnGridRowHeight(Sender: TObject; const Row: Integer; var Height: Integer);
    procedure OnGridColumnWidth(Sender: TObject; const ColumnIndex: Integer; var Width: Integer);
    
    procedure UpdateSkiaControl;
    procedure UpdateCanvas;
    procedure UpdateFont;
    procedure UpdateBrush;
    procedure UpdatePen;
    
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Grid operations
    procedure RefreshData;
    procedure RefreshColumns;
    procedure RefreshGrid;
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
    property Grid: TSkiaDBGridCore read FGrid;
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property RowHeight: Integer read GetRowHeight write SetRowHeight;
    property HeaderHeight: Integer read GetHeaderHeight write SetHeaderHeight;
    property ColumnWidth: Integer read GetColumnWidth write SetColumnWidth;
    property BorderWidth: Integer read GetBorderWidth write SetBorderWidth;
    property ScrollBarWidth: Integer read GetScrollBarWidth write SetScrollBarWidth;
    property CurrentRow: Integer read GetCurrentRow write SetCurrentRow;
    property CurrentColumn: Integer read GetCurrentColumn write SetCurrentColumn;
    property TopRow: Integer read GetTopRow write SetTopRow;
    property LeftColumn: Integer read GetLeftColumn write SetLeftColumn;
    property SelectionMode: TSkiaSelectionMode read GetSelectionMode write SetSelectionMode;
    property EditMode: TSkiaEditMode read GetEditMode write SetEditMode;
    property NavigationMode: TSkiaNavigationMode read GetNavigationMode write SetNavigationMode;
    property ShowHeader: Boolean read GetShowHeader write SetShowHeader;
    property ShowGridLines: Boolean read GetShowGridLines write SetShowGridLines;
    property ShowSelection: Boolean read GetShowSelection write SetShowSelection;
    property ShowFocus: Boolean read GetShowFocus write SetShowFocus;
    property ShowScrollBars: Boolean read GetShowScrollBars write SetShowScrollBars;
    property AllowResize: Boolean read GetAllowResize write SetAllowResize;
    property AllowSort: Boolean read GetAllowSort write SetAllowSort;
    property AllowEdit: Boolean read GetAllowEdit write SetAllowEdit;
    property AllowMultiSelect: Boolean read GetAllowMultiSelect write SetAllowMultiSelect;
    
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

{ TSkiaDBGridVCL }

constructor TSkiaDBGridVCL.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  // Create Skia control
  FSkiaControl := TSkiaControl.Create(Self);
  FSkiaControl.Parent := Self;
  FSkiaControl.Align := alClient;
  
  // Create grid core
  FGrid := TSkiaDBGridCore.Create(Self);
  FGrid.FreeNotification(Self);
  
  // Set up event handlers
  FGrid.OnCellDraw := OnGridCellDraw;
  FGrid.OnColumnDraw := OnGridColumnDraw;
  FGrid.OnCellClick := OnGridCellClick;
  FGrid.OnCellSelect := OnGridCellSelect;
  FGrid.OnCellEdit := OnGridCellEdit;
  FGrid.OnColumnResize := OnGridColumnResize;
  FGrid.OnRowHeight := OnGridRowHeight;
  FGrid.OnColumnWidth := OnGridColumnWidth;
  
  // Initialize Skia objects
  FCanvas := nil;
  FFont := TSkiaFont.Create;
  FBrush := TSkiaBrush.Create;
  FPen := TSkiaPen.Create;
  
  // Set default properties
  Width := 300;
  Height := 200;
  TabStop := True;
  DoubleBuffered := True;
  
  UpdateSkiaControl;
end;

destructor TSkiaDBGridVCL.Destroy;
begin
  FPen.Free;
  FBrush.Free;
  FFont.Free;
  FCanvas := nil;
  FSkiaControl.Free;
  FGrid.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridVCL.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
  end;
end;

procedure TSkiaDBGridVCL.SetDataSource(const Value: TDataSource);
begin
  FGrid.SetDataSource(Value);
end;

function TSkiaDBGridVCL.GetDataSource: TDataSource;
begin
  Result := FGrid.GetDataSource;
end;

procedure TSkiaDBGridVCL.SetRowHeight(const Value: Integer);
begin
  FGrid.RowHeight := Value;
end;

function TSkiaDBGridVCL.GetRowHeight: Integer;
begin
  Result := FGrid.RowHeight;
end;

procedure TSkiaDBGridVCL.SetHeaderHeight(const Value: Integer);
begin
  FGrid.HeaderHeight := Value;
end;

function TSkiaDBGridVCL.GetHeaderHeight: Integer;
begin
  Result := FGrid.HeaderHeight;
end;

procedure TSkiaDBGridVCL.SetColumnWidth(const Value: Integer);
begin
  FGrid.ColumnWidth := Value;
end;

function TSkiaDBGridVCL.GetColumnWidth: Integer;
begin
  Result := FGrid.ColumnWidth;
end;

procedure TSkiaDBGridVCL.SetBorderWidth(const Value: Integer);
begin
  FGrid.BorderWidth := Value;
end;

function TSkiaDBGridVCL.GetBorderWidth: Integer;
begin
  Result := FGrid.BorderWidth;
end;

procedure TSkiaDBGridVCL.SetScrollBarWidth(const Value: Integer);
begin
  FGrid.ScrollBarWidth := Value;
end;

function TSkiaDBGridVCL.GetScrollBarWidth: Integer;
begin
  Result := FGrid.ScrollBarWidth;
end;

procedure TSkiaDBGridVCL.SetCurrentRow(const Value: Integer);
begin
  FGrid.CurrentRow := Value;
end;

function TSkiaDBGridVCL.GetCurrentRow: Integer;
begin
  Result := FGrid.CurrentRow;
end;

procedure TSkiaDBGridVCL.SetCurrentColumn(const Value: Integer);
begin
  FGrid.CurrentColumn := Value;
end;

function TSkiaDBGridVCL.GetCurrentColumn: Integer;
begin
  Result := FGrid.CurrentColumn;
end;

procedure TSkiaDBGridVCL.SetTopRow(const Value: Integer);
begin
  FGrid.TopRow := Value;
end;

function TSkiaDBGridVCL.GetTopRow: Integer;
begin
  Result := FGrid.TopRow;
end;

procedure TSkiaDBGridVCL.SetLeftColumn(const Value: Integer);
begin
  FGrid.LeftColumn := Value;
end;

function TSkiaDBGridVCL.GetLeftColumn: Integer;
begin
  Result := FGrid.LeftColumn;
end;

procedure TSkiaDBGridVCL.SetSelectionMode(const Value: TSkiaSelectionMode);
begin
  FGrid.SelectionMode := Value;
end;

function TSkiaDBGridVCL.GetSelectionMode: TSkiaSelectionMode;
begin
  Result := FGrid.SelectionMode;
end;

procedure TSkiaDBGridVCL.SetEditMode(const Value: TSkiaEditMode);
begin
  FGrid.EditMode := Value;
end;

function TSkiaDBGridVCL.GetEditMode: TSkiaEditMode;
begin
  Result := FGrid.EditMode;
end;

procedure TSkiaDBGridVCL.SetNavigationMode(const Value: TSkiaNavigationMode);
begin
  FGrid.NavigationMode := Value;
end;

function TSkiaDBGridVCL.GetNavigationMode: TSkiaNavigationMode;
begin
  Result := FGrid.NavigationMode;
end;

procedure TSkiaDBGridVCL.SetShowHeader(const Value: Boolean);
begin
  FGrid.ShowHeader := Value;
end;

function TSkiaDBGridVCL.GetShowHeader: Boolean;
begin
  Result := FGrid.ShowHeader;
end;

procedure TSkiaDBGridVCL.SetShowGridLines(const Value: Boolean);
begin
  FGrid.ShowGridLines := Value;
end;

function TSkiaDBGridVCL.GetShowGridLines: Boolean;
begin
  Result := FGrid.ShowGridLines;
end;

procedure TSkiaDBGridVCL.SetShowSelection(const Value: Boolean);
begin
  FGrid.ShowSelection := Value;
end;

function TSkiaDBGridVCL.GetShowSelection: Boolean;
begin
  Result := FGrid.ShowSelection;
end;

procedure TSkiaDBGridVCL.SetShowFocus(const Value: Boolean);
begin
  FGrid.ShowFocus := Value;
end;

function TSkiaDBGridVCL.GetShowFocus: Boolean;
begin
  Result := FGrid.ShowFocus;
end;

procedure TSkiaDBGridVCL.SetShowScrollBars(const Value: Boolean);
begin
  FGrid.ShowScrollBars := Value;
end;

function TSkiaDBGridVCL.GetShowScrollBars: Boolean;
begin
  Result := FGrid.ShowScrollBars;
end;

procedure TSkiaDBGridVCL.SetAllowResize(const Value: Boolean);
begin
  FGrid.AllowResize := Value;
end;

function TSkiaDBGridVCL.GetAllowResize: Boolean;
begin
  Result := FGrid.AllowResize;
end;

procedure TSkiaDBGridVCL.SetAllowSort(const Value: Boolean);
begin
  FGrid.AllowSort := Value;
end;

function TSkiaDBGridVCL.GetAllowSort: Boolean;
begin
  Result := FGrid.AllowSort;
end;

procedure TSkiaDBGridVCL.SetAllowEdit(const Value: Boolean);
begin
  FGrid.AllowEdit := Value;
end;

function TSkiaDBGridVCL.GetAllowEdit: Boolean;
begin
  Result := FGrid.AllowEdit;
end;

procedure TSkiaDBGridVCL.SetAllowMultiSelect(const Value: Boolean);
begin
  FGrid.AllowMultiSelect := Value;
end;

function TSkiaDBGridVCL.GetAllowMultiSelect: Boolean;
begin
  Result := FGrid.AllowMultiSelect;
end;

procedure TSkiaDBGridVCL.OnGridCellDraw(Sender: TObject; Canvas: TSkiaCanvas; const CellRect: TRect; 
  const CellData: string; const CellState: TSkiaCellState);
begin
  if Assigned(FOnCellDraw) then
    FOnCellDraw(Self, Canvas, CellRect, CellData, CellState);
end;

procedure TSkiaDBGridVCL.OnGridColumnDraw(Sender: TObject; Canvas: TSkiaCanvas; const HeaderRect: TRect; 
  const ColumnTitle: string; const ColumnIndex: Integer);
begin
  if Assigned(FOnColumnDraw) then
    FOnColumnDraw(Self, Canvas, HeaderRect, ColumnTitle, ColumnIndex);
end;

procedure TSkiaDBGridVCL.OnGridCellClick(Sender: TObject; const Row, Column: Integer; const CellRect: TRect);
begin
  if Assigned(FOnCellClick) then
    FOnCellClick(Self, Row, Column, CellRect);
end;

procedure TSkiaDBGridVCL.OnGridCellSelect(Sender: TObject; const Row, Column: Integer; const Selected: Boolean);
begin
  if Assigned(FOnCellSelect) then
    FOnCellSelect(Self, Row, Column, Selected);
end;

procedure TSkiaDBGridVCL.OnGridCellEdit(Sender: TObject; const Row, Column: Integer; 
  const OldValue, NewValue: string);
begin
  if Assigned(FOnCellEdit) then
    FOnCellEdit(Self, Row, Column, OldValue, NewValue);
end;

procedure TSkiaDBGridVCL.OnGridColumnResize(Sender: TObject; const ColumnIndex: Integer; 
  const OldWidth, NewWidth: Integer);
begin
  if Assigned(FOnColumnResize) then
    FOnColumnResize(Self, ColumnIndex, OldWidth, NewWidth);
end;

procedure TSkiaDBGridVCL.OnGridRowHeight(Sender: TObject; const Row: Integer; var Height: Integer);
begin
  if Assigned(FOnRowHeight) then
    FOnRowHeight(Self, Row, Height);
end;

procedure TSkiaDBGridVCL.OnGridColumnWidth(Sender: TObject; const ColumnIndex: Integer; var Width: Integer);
begin
  if Assigned(FOnColumnWidth) then
    FOnColumnWidth(Self, ColumnIndex, Width);
end;

procedure TSkiaDBGridVCL.UpdateSkiaControl;
begin
  if Assigned(FSkiaControl) then
  begin
    FSkiaControl.Width := Width;
    FSkiaControl.Height := Height;
  end;
end;

procedure TSkiaDBGridVCL.UpdateCanvas;
begin
  if Assigned(FSkiaControl) then
  begin
    FCanvas := FSkiaControl.Canvas;
  end;
end;

procedure TSkiaDBGridVCL.UpdateFont;
begin
  if Assigned(FFont) then
  begin
    FFont.Name := Font.Name;
    FFont.Size := Font.Size;
    FFont.Style := Font.Style;
    FFont.Color := TAlphaColorRec.Black;
  end;
end;

procedure TSkiaDBGridVCL.UpdateBrush;
begin
  if Assigned(FBrush) then
  begin
    FBrush.Color := TAlphaColorRec.White;
    FBrush.Style := bsSolid;
  end;
end;

procedure TSkiaDBGridVCL.UpdatePen;
begin
  if Assigned(FPen) then
  begin
    FPen.Color := TAlphaColorRec.Black;
    FPen.Width := 1;
    FPen.Style := psSolid;
  end;
end;

procedure TSkiaDBGridVCL.Paint;
begin
  inherited Paint;
  
  if Assigned(FGrid) and Assigned(FCanvas) then
  begin
    UpdateCanvas;
    UpdateFont;
    UpdateBrush;
    UpdatePen;
    
    FGrid.Paint(FCanvas, ClientRect);
  end;
end;

procedure TSkiaDBGridVCL.Resize;
begin
  inherited Resize;
  UpdateSkiaControl;
  if Assigned(FGrid) then
    FGrid.Invalidate;
end;

procedure TSkiaDBGridVCL.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  
  if Assigned(FGrid) then
  begin
    var CellPoint := FGrid.GetCellAt(X, Y);
    if (CellPoint.X >= 0) and (CellPoint.Y >= 0) then
    begin
      FGrid.SelectCell(CellPoint.Y, CellPoint.X, ssShift in Shift);
    end;
  end;
end;

procedure TSkiaDBGridVCL.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  
  if Assigned(FGrid) then
  begin
    var CellPoint := FGrid.GetCellAt(X, Y);
    if (CellPoint.X >= 0) and (CellPoint.Y >= 0) then
    begin
      FGrid.GoToCell(CellPoint.Y, CellPoint.X);
    end;
  end;
end;

procedure TSkiaDBGridVCL.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  
  if Assigned(FGrid) and (ssLeft in Shift) then
  begin
    var CellPoint := FGrid.GetCellAt(X, Y);
    if (CellPoint.X >= 0) and (CellPoint.Y >= 0) then
    begin
      FGrid.SelectCell(CellPoint.Y, CellPoint.X, True);
    end;
  end;
end;

procedure TSkiaDBGridVCL.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  
  if Assigned(FGrid) then
  begin
    case Key of
      VK_UP:
        FGrid.GoToPreviousRow;
      VK_DOWN:
        FGrid.GoToNextRow;
      VK_LEFT:
        FGrid.GoToPreviousColumn;
      VK_RIGHT:
        FGrid.GoToNextColumn;
      VK_HOME:
        FGrid.GoToFirstRow;
      VK_END:
        FGrid.GoToLastRow;
      VK_PRIOR:
        FGrid.GoToPreviousPage;
      VK_NEXT:
        FGrid.GoToNextPage;
      VK_F2:
        if FGrid.CanEdit then
          FGrid.StartEdit;
      VK_ESCAPE:
        if FGrid.IsEditing then
          FGrid.CancelEdit;
      VK_RETURN:
        if FGrid.IsEditing then
          FGrid.CommitEdit
        else if FGrid.CanEdit then
          FGrid.StartEdit;
    end;
  end;
end;

procedure TSkiaDBGridVCL.KeyUp(var Key: Word; Shift: TShiftState);
begin
  inherited KeyUp(Key, Shift);
end;

procedure TSkiaDBGridVCL.KeyPress(var Key: Char);
begin
  inherited KeyPress(Key);
  
  if Assigned(FGrid) and FGrid.CanEdit and (Key >= #32) and (Key <= #126) then
  begin
    FGrid.StartEdit;
  end;
end;

procedure TSkiaDBGridVCL.DoEnter;
begin
  inherited DoEnter;
  if Assigned(FGrid) then
    FGrid.Invalidate;
end;

procedure TSkiaDBGridVCL.DoExit;
begin
  inherited DoExit;
  if Assigned(FGrid) then
    FGrid.Invalidate;
end;

procedure TSkiaDBGridVCL.CreateWnd;
begin
  inherited CreateWnd;
  UpdateSkiaControl;
end;

procedure TSkiaDBGridVCL.DestroyWnd;
begin
  inherited DestroyWnd;
end;

// Grid operations
procedure TSkiaDBGridVCL.RefreshData;
begin
  if Assigned(FGrid) then
    FGrid.RefreshData;
end;

procedure TSkiaDBGridVCL.RefreshColumns;
begin
  if Assigned(FGrid) then
    FGrid.RefreshColumns;
end;

procedure TSkiaDBGridVCL.RefreshGrid;
begin
  if Assigned(FGrid) then
    FGrid.RefreshGrid;
end;

procedure TSkiaDBGridVCL.Invalidate;
begin
  inherited Invalidate;
end;

procedure TSkiaDBGridVCL.InvalidateCell(const Row, Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.InvalidateCell(Row, Column);
end;

procedure TSkiaDBGridVCL.InvalidateRow(const Row: Integer);
begin
  if Assigned(FGrid) then
    FGrid.InvalidateRow(Row);
end;

procedure TSkiaDBGridVCL.InvalidateColumn(const Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.InvalidateColumn(Column);
end;

procedure TSkiaDBGridVCL.InvalidateSelection;
begin
  if Assigned(FGrid) then
    FGrid.InvalidateSelection;
end;

// Navigation
procedure TSkiaDBGridVCL.GoToRow(const Row: Integer);
begin
  if Assigned(FGrid) then
    FGrid.GoToRow(Row);
end;

procedure TSkiaDBGridVCL.GoToColumn(const Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.GoToColumn(Column);
end;

procedure TSkiaDBGridVCL.GoToCell(const Row, Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.GoToCell(Row, Column);
end;

procedure TSkiaDBGridVCL.GoToFirstRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToFirstRow;
end;

procedure TSkiaDBGridVCL.GoToLastRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToLastRow;
end;

procedure TSkiaDBGridVCL.GoToFirstColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToFirstColumn;
end;

procedure TSkiaDBGridVCL.GoToLastColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToLastColumn;
end;

procedure TSkiaDBGridVCL.GoToNextRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToNextRow;
end;

procedure TSkiaDBGridVCL.GoToPreviousRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToPreviousRow;
end;

procedure TSkiaDBGridVCL.GoToNextColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToNextColumn;
end;

procedure TSkiaDBGridVCL.GoToPreviousColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToPreviousColumn;
end;

procedure TSkiaDBGridVCL.GoToNextPage;
begin
  if Assigned(FGrid) then
    FGrid.GoToNextPage;
end;

procedure TSkiaDBGridVCL.GoToPreviousPage;
begin
  if Assigned(FGrid) then
    FGrid.GoToPreviousPage;
end;

// Selection
procedure TSkiaDBGridVCL.SelectRow(const Row: Integer; const AddToSelection: Boolean = False);
begin
  if Assigned(FGrid) then
    FGrid.SelectRow(Row, AddToSelection);
end;

procedure TSkiaDBGridVCL.SelectColumn(const Column: Integer; const AddToSelection: Boolean = False);
begin
  if Assigned(FGrid) then
    FGrid.SelectColumn(Column, AddToSelection);
end;

procedure TSkiaDBGridVCL.SelectCell(const Row, Column: Integer; const AddToSelection: Boolean = False);
begin
  if Assigned(FGrid) then
    FGrid.SelectCell(Row, Column, AddToSelection);
end;

procedure TSkiaDBGridVCL.SelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer);
begin
  if Assigned(FGrid) then
    FGrid.SelectRange(StartRow, StartColumn, EndRow, EndColumn);
end;

procedure TSkiaDBGridVCL.SelectAll;
begin
  if Assigned(FGrid) then
    FGrid.SelectAll;
end;

procedure TSkiaDBGridVCL.ClearSelection;
begin
  if Assigned(FGrid) then
    FGrid.ClearSelection;
end;

procedure TSkiaDBGridVCL.InvertSelection;
begin
  if Assigned(FGrid) then
    FGrid.InvertSelection;
end;

// Editing
procedure TSkiaDBGridVCL.StartEdit;
begin
  if Assigned(FGrid) then
    FGrid.StartEdit;
end;

procedure TSkiaDBGridVCL.StopEdit;
begin
  if Assigned(FGrid) then
    FGrid.StopEdit;
end;

procedure TSkiaDBGridVCL.CancelEdit;
begin
  if Assigned(FGrid) then
    FGrid.CancelEdit;
end;

procedure TSkiaDBGridVCL.CommitEdit;
begin
  if Assigned(FGrid) then
    FGrid.CommitEdit;
end;

function TSkiaDBGridVCL.IsEditing: Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsEditing
  else
    Result := False;
end;

function TSkiaDBGridVCL.CanEdit: Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.CanEdit
  else
    Result := False;
end;

// Column operations
procedure TSkiaDBGridVCL.AddColumn(const FieldName, Title: string; const Width: Integer = 100);
begin
  if Assigned(FGrid) then
    FGrid.AddColumn(FieldName, Title, Width);
end;

procedure TSkiaDBGridVCL.RemoveColumn(const Index: Integer);
begin
  if Assigned(FGrid) then
    FGrid.RemoveColumn(Index);
end;

procedure TSkiaDBGridVCL.MoveColumn(const FromIndex, ToIndex: Integer);
begin
  if Assigned(FGrid) then
    FGrid.MoveColumn(FromIndex, ToIndex);
end;

procedure TSkiaDBGridVCL.ResizeColumn(const Index: Integer; const NewWidth: Integer);
begin
  if Assigned(FGrid) then
    FGrid.ResizeColumn(Index, NewWidth);
end;

procedure TSkiaDBGridVCL.ShowColumn(const Index: Integer);
begin
  if Assigned(FGrid) then
    FGrid.ShowColumn(Index);
end;

procedure TSkiaDBGridVCL.HideColumn(const Index: Integer);
begin
  if Assigned(FGrid) then
    FGrid.HideColumn(Index);
end;

procedure TSkiaDBGridVCL.SortColumn(const Index: Integer; const Direction: TSkiaSortDirection);
begin
  if Assigned(FGrid) then
    FGrid.SortColumn(Index, Direction);
end;

// Utility functions
function TSkiaDBGridVCL.GetCellRect(const Row, Column: Integer): TRect;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellRect(Row, Column)
  else
    Result := TRect.Empty;
end;

function TSkiaDBGridVCL.GetCellAt(const X, Y: Integer): TPoint;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellAt(X, Y)
  else
    Result := Point(-1, -1);
end;

function TSkiaDBGridVCL.GetColumnAt(const X: Integer): Integer;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetColumnAt(X)
  else
    Result := -1;
end;

function TSkiaDBGridVCL.GetRowAt(const Y: Integer): Integer;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetRowAt(Y)
  else
    Result := -1;
end;

function TSkiaDBGridVCL.GetCellData(const Row, Column: Integer): string;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellData(Row, Column)
  else
    Result := '';
end;

function TSkiaDBGridVCL.GetCellState(const Row, Column: Integer): TSkiaCellState;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellState(Row, Column)
  else
    Result := csNormal;
end;

function TSkiaDBGridVCL.IsCellSelected(const Row, Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsCellSelected(Row, Column)
  else
    Result := False;
end;

function TSkiaDBGridVCL.IsCellVisible(const Row, Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsCellVisible(Row, Column)
  else
    Result := False;
end;

function TSkiaDBGridVCL.IsRowVisible(const Row: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsRowVisible(Row)
  else
    Result := False;
end;

function TSkiaDBGridVCL.IsColumnVisible(const Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsColumnVisible(Column)
  else
    Result := False;
end;

end.