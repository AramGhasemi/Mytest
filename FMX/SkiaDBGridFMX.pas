unit SkiaDBGridFMX;

interface

uses
  System.Classes, System.Types, System.UITypes, System.Generics.Collections,
  FMX.Controls, FMX.Graphics, FMX.StdCtrls, FMX.Forms, FMX.Menus,
  Data.DB, Skia, Skia.FMX,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridFMX = class(TControl)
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
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Single); override;
    procedure KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; var KeyChar: WideChar; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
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
    function GetCellAt(const X, Y: Single): TPoint;
    function GetColumnAt(const X: Single): Integer;
    function GetRowAt(const Y: Single): Integer;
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

{ TSkiaDBGridFMX }

constructor TSkiaDBGridFMX.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  // Create Skia control
  FSkiaControl := TSkiaControl.Create(Self);
  FSkiaControl.Parent := Self;
  FSkiaControl.Align := TAlignLayout.Client;
  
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
  
  UpdateSkiaControl;
end;

destructor TSkiaDBGridFMX.Destroy;
begin
  FPen.Free;
  FBrush.Free;
  FFont.Free;
  FCanvas := nil;
  FSkiaControl.Free;
  FGrid.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridFMX.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
  end;
end;

procedure TSkiaDBGridFMX.SetDataSource(const Value: TDataSource);
begin
  FGrid.SetDataSource(Value);
end;

function TSkiaDBGridFMX.GetDataSource: TDataSource;
begin
  Result := FGrid.GetDataSource;
end;

procedure TSkiaDBGridFMX.SetRowHeight(const Value: Integer);
begin
  FGrid.RowHeight := Value;
end;

function TSkiaDBGridFMX.GetRowHeight: Integer;
begin
  Result := FGrid.RowHeight;
end;

procedure TSkiaDBGridFMX.SetHeaderHeight(const Value: Integer);
begin
  FGrid.HeaderHeight := Value;
end;

function TSkiaDBGridFMX.GetHeaderHeight: Integer;
begin
  Result := FGrid.HeaderHeight;
end;

procedure TSkiaDBGridFMX.SetColumnWidth(const Value: Integer);
begin
  FGrid.ColumnWidth := Value;
end;

function TSkiaDBGridFMX.GetColumnWidth: Integer;
begin
  Result := FGrid.ColumnWidth;
end;

procedure TSkiaDBGridFMX.SetBorderWidth(const Value: Integer);
begin
  FGrid.BorderWidth := Value;
end;

function TSkiaDBGridFMX.GetBorderWidth: Integer;
begin
  Result := FGrid.BorderWidth;
end;

procedure TSkiaDBGridFMX.SetScrollBarWidth(const Value: Integer);
begin
  FGrid.ScrollBarWidth := Value;
end;

function TSkiaDBGridFMX.GetScrollBarWidth: Integer;
begin
  Result := FGrid.ScrollBarWidth;
end;

procedure TSkiaDBGridFMX.SetCurrentRow(const Value: Integer);
begin
  FGrid.CurrentRow := Value;
end;

function TSkiaDBGridFMX.GetCurrentRow: Integer;
begin
  Result := FGrid.CurrentRow;
end;

procedure TSkiaDBGridFMX.SetCurrentColumn(const Value: Integer);
begin
  FGrid.CurrentColumn := Value;
end;

function TSkiaDBGridFMX.GetCurrentColumn: Integer;
begin
  Result := FGrid.CurrentColumn;
end;

procedure TSkiaDBGridFMX.SetTopRow(const Value: Integer);
begin
  FGrid.TopRow := Value;
end;

function TSkiaDBGridFMX.GetTopRow: Integer;
begin
  Result := FGrid.TopRow;
end;

procedure TSkiaDBGridFMX.SetLeftColumn(const Value: Integer);
begin
  FGrid.LeftColumn := Value;
end;

function TSkiaDBGridFMX.GetLeftColumn: Integer;
begin
  Result := FGrid.LeftColumn;
end;

procedure TSkiaDBGridFMX.SetSelectionMode(const Value: TSkiaSelectionMode);
begin
  FGrid.SelectionMode := Value;
end;

function TSkiaDBGridFMX.GetSelectionMode: TSkiaSelectionMode;
begin
  Result := FGrid.SelectionMode;
end;

procedure TSkiaDBGridFMX.SetEditMode(const Value: TSkiaEditMode);
begin
  FGrid.EditMode := Value;
end;

function TSkiaDBGridFMX.GetEditMode: TSkiaEditMode;
begin
  Result := FGrid.EditMode;
end;

procedure TSkiaDBGridFMX.SetNavigationMode(const Value: TSkiaNavigationMode);
begin
  FGrid.NavigationMode := Value;
end;

function TSkiaDBGridFMX.GetNavigationMode: TSkiaNavigationMode;
begin
  Result := FGrid.NavigationMode;
end;

procedure TSkiaDBGridFMX.SetShowHeader(const Value: Boolean);
begin
  FGrid.ShowHeader := Value;
end;

function TSkiaDBGridFMX.GetShowHeader: Boolean;
begin
  Result := FGrid.ShowHeader;
end;

procedure TSkiaDBGridFMX.SetShowGridLines(const Value: Boolean);
begin
  FGrid.ShowGridLines := Value;
end;

function TSkiaDBGridFMX.GetShowGridLines: Boolean;
begin
  Result := FGrid.ShowGridLines;
end;

procedure TSkiaDBGridFMX.SetShowSelection(const Value: Boolean);
begin
  FGrid.ShowSelection := Value;
end;

function TSkiaDBGridFMX.GetShowSelection: Boolean;
begin
  Result := FGrid.ShowSelection;
end;

procedure TSkiaDBGridFMX.SetShowFocus(const Value: Boolean);
begin
  FGrid.ShowFocus := Value;
end;

function TSkiaDBGridFMX.GetShowFocus: Boolean;
begin
  Result := FGrid.ShowFocus;
end;

procedure TSkiaDBGridFMX.SetShowScrollBars(const Value: Boolean);
begin
  FGrid.ShowScrollBars := Value;
end;

function TSkiaDBGridFMX.GetShowScrollBars: Boolean;
begin
  Result := FGrid.ShowScrollBars;
end;

procedure TSkiaDBGridFMX.SetAllowResize(const Value: Boolean);
begin
  FGrid.AllowResize := Value;
end;

function TSkiaDBGridFMX.GetAllowResize: Boolean;
begin
  Result := FGrid.AllowResize;
end;

procedure TSkiaDBGridFMX.SetAllowSort(const Value: Boolean);
begin
  FGrid.AllowSort := Value;
end;

function TSkiaDBGridFMX.GetAllowSort: Boolean;
begin
  Result := FGrid.AllowSort;
end;

procedure TSkiaDBGridFMX.SetAllowEdit(const Value: Boolean);
begin
  FGrid.AllowEdit := Value;
end;

function TSkiaDBGridFMX.GetAllowEdit: Boolean;
begin
  Result := FGrid.AllowEdit;
end;

procedure TSkiaDBGridFMX.SetAllowMultiSelect(const Value: Boolean);
begin
  FGrid.AllowMultiSelect := Value;
end;

function TSkiaDBGridFMX.GetAllowMultiSelect: Boolean;
begin
  Result := FGrid.AllowMultiSelect;
end;

procedure TSkiaDBGridFMX.OnGridCellDraw(Sender: TObject; Canvas: TSkiaCanvas; const CellRect: TRect; 
  const CellData: string; const CellState: TSkiaCellState);
begin
  if Assigned(FOnCellDraw) then
    FOnCellDraw(Self, Canvas, CellRect, CellData, CellState);
end;

procedure TSkiaDBGridFMX.OnGridColumnDraw(Sender: TObject; Canvas: TSkiaCanvas; const HeaderRect: TRect; 
  const ColumnTitle: string; const ColumnIndex: Integer);
begin
  if Assigned(FOnColumnDraw) then
    FOnColumnDraw(Self, Canvas, HeaderRect, ColumnTitle, ColumnIndex);
end;

procedure TSkiaDBGridFMX.OnGridCellClick(Sender: TObject; const Row, Column: Integer; const CellRect: TRect);
begin
  if Assigned(FOnCellClick) then
    FOnCellClick(Self, Row, Column, CellRect);
end;

procedure TSkiaDBGridFMX.OnGridCellSelect(Sender: TObject; const Row, Column: Integer; const Selected: Boolean);
begin
  if Assigned(FOnCellSelect) then
    FOnCellSelect(Self, Row, Column, Selected);
end;

procedure TSkiaDBGridFMX.OnGridCellEdit(Sender: TObject; const Row, Column: Integer; 
  const OldValue, NewValue: string);
begin
  if Assigned(FOnCellEdit) then
    FOnCellEdit(Self, Row, Column, OldValue, NewValue);
end;

procedure TSkiaDBGridFMX.OnGridColumnResize(Sender: TObject; const ColumnIndex: Integer; 
  const OldWidth, NewWidth: Integer);
begin
  if Assigned(FOnColumnResize) then
    FOnColumnResize(Self, ColumnIndex, OldWidth, NewWidth);
end;

procedure TSkiaDBGridFMX.OnGridRowHeight(Sender: TObject; const Row: Integer; var Height: Integer);
begin
  if Assigned(FOnRowHeight) then
    FOnRowHeight(Self, Row, Height);
end;

procedure TSkiaDBGridFMX.OnGridColumnWidth(Sender: TObject; const ColumnIndex: Integer; var Width: Integer);
begin
  if Assigned(FOnColumnWidth) then
    FOnColumnWidth(Self, ColumnIndex, Width);
end;

procedure TSkiaDBGridFMX.UpdateSkiaControl;
begin
  if Assigned(FSkiaControl) then
  begin
    FSkiaControl.Width := Width;
    FSkiaControl.Height := Height;
  end;
end;

procedure TSkiaDBGridFMX.UpdateCanvas;
begin
  if Assigned(FSkiaControl) then
  begin
    FCanvas := FSkiaControl.Canvas;
  end;
end;

procedure TSkiaDBGridFMX.UpdateFont;
begin
  if Assigned(FFont) then
  begin
    FFont.Name := Font.Family;
    FFont.Size := Font.Size;
    FFont.Style := Font.Style;
    FFont.Color := TAlphaColorRec.Black;
  end;
end;

procedure TSkiaDBGridFMX.UpdateBrush;
begin
  if Assigned(FBrush) then
  begin
    FBrush.Color := TAlphaColorRec.White;
    FBrush.Style := bsSolid;
  end;
end;

procedure TSkiaDBGridFMX.UpdatePen;
begin
  if Assigned(FPen) then
  begin
    FPen.Color := TAlphaColorRec.Black;
    FPen.Width := 1;
    FPen.Style := psSolid;
  end;
end;

procedure TSkiaDBGridFMX.Paint;
begin
  inherited Paint;
  
  if Assigned(FGrid) and Assigned(FCanvas) then
  begin
    UpdateCanvas;
    UpdateFont;
    UpdateBrush;
    UpdatePen;
    
    FGrid.Paint(FCanvas, TRect.Create(0, 0, Width, Height));
  end;
end;

procedure TSkiaDBGridFMX.Resize;
begin
  inherited Resize;
  UpdateSkiaControl;
  if Assigned(FGrid) then
    FGrid.Invalidate;
end;

procedure TSkiaDBGridFMX.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited MouseDown(Button, Shift, X, Y);
  
  if Assigned(FGrid) then
  begin
    var CellPoint := FGrid.GetCellAt(Round(X), Round(Y));
    if (CellPoint.X >= 0) and (CellPoint.Y >= 0) then
    begin
      FGrid.SelectCell(CellPoint.Y, CellPoint.X, ssShift in Shift);
    end;
  end;
end;

procedure TSkiaDBGridFMX.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited MouseUp(Button, Shift, X, Y);
  
  if Assigned(FGrid) then
  begin
    var CellPoint := FGrid.GetCellAt(Round(X), Round(Y));
    if (CellPoint.X >= 0) and (CellPoint.Y >= 0) then
    begin
      FGrid.GoToCell(CellPoint.Y, CellPoint.X);
    end;
  end;
end;

procedure TSkiaDBGridFMX.MouseMove(Shift: TShiftState; X, Y: Single);
begin
  inherited MouseMove(Shift, X, Y);
  
  if Assigned(FGrid) and (ssLeft in Shift) then
  begin
    var CellPoint := FGrid.GetCellAt(Round(X), Round(Y));
    if (CellPoint.X >= 0) and (CellPoint.Y >= 0) then
    begin
      FGrid.SelectCell(CellPoint.Y, CellPoint.X, True);
    end;
  end;
end;

procedure TSkiaDBGridFMX.KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
begin
  inherited KeyDown(Key, KeyChar, Shift);
  
  if Assigned(FGrid) then
  begin
    case Key of
      vkUp:
        FGrid.GoToPreviousRow;
      vkDown:
        FGrid.GoToNextRow;
      vkLeft:
        FGrid.GoToPreviousColumn;
      vkRight:
        FGrid.GoToNextColumn;
      vkHome:
        FGrid.GoToFirstRow;
      vkEnd:
        FGrid.GoToLastRow;
      vkPrior:
        FGrid.GoToPreviousPage;
      vkNext:
        FGrid.GoToNextPage;
      vkF2:
        if FGrid.CanEdit then
          FGrid.StartEdit;
      vkEscape:
        if FGrid.IsEditing then
          FGrid.CancelEdit;
      vkReturn:
        if FGrid.IsEditing then
          FGrid.CommitEdit
        else if FGrid.CanEdit then
          FGrid.StartEdit;
    end;
  end;
end;

procedure TSkiaDBGridFMX.KeyUp(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
begin
  inherited KeyUp(Key, KeyChar, Shift);
end;

procedure TSkiaDBGridFMX.DoEnter;
begin
  inherited DoEnter;
  if Assigned(FGrid) then
    FGrid.Invalidate;
end;

procedure TSkiaDBGridFMX.DoExit;
begin
  inherited DoExit;
  if Assigned(FGrid) then
    FGrid.Invalidate;
end;

// Grid operations
procedure TSkiaDBGridFMX.RefreshData;
begin
  if Assigned(FGrid) then
    FGrid.RefreshData;
end;

procedure TSkiaDBGridFMX.RefreshColumns;
begin
  if Assigned(FGrid) then
    FGrid.RefreshColumns;
end;

procedure TSkiaDBGridFMX.RefreshGrid;
begin
  if Assigned(FGrid) then
    FGrid.RefreshGrid;
end;

procedure TSkiaDBGridFMX.Invalidate;
begin
  inherited Invalidate;
end;

procedure TSkiaDBGridFMX.InvalidateCell(const Row, Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.InvalidateCell(Row, Column);
end;

procedure TSkiaDBGridFMX.InvalidateRow(const Row: Integer);
begin
  if Assigned(FGrid) then
    FGrid.InvalidateRow(Row);
end;

procedure TSkiaDBGridFMX.InvalidateColumn(const Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.InvalidateColumn(Column);
end;

procedure TSkiaDBGridFMX.InvalidateSelection;
begin
  if Assigned(FGrid) then
    FGrid.InvalidateSelection;
end;

// Navigation
procedure TSkiaDBGridFMX.GoToRow(const Row: Integer);
begin
  if Assigned(FGrid) then
    FGrid.GoToRow(Row);
end;

procedure TSkiaDBGridFMX.GoToColumn(const Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.GoToColumn(Column);
end;

procedure TSkiaDBGridFMX.GoToCell(const Row, Column: Integer);
begin
  if Assigned(FGrid) then
    FGrid.GoToCell(Row, Column);
end;

procedure TSkiaDBGridFMX.GoToFirstRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToFirstRow;
end;

procedure TSkiaDBGridFMX.GoToLastRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToLastRow;
end;

procedure TSkiaDBGridFMX.GoToFirstColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToFirstColumn;
end;

procedure TSkiaDBGridFMX.GoToLastColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToLastColumn;
end;

procedure TSkiaDBGridFMX.GoToNextRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToNextRow;
end;

procedure TSkiaDBGridFMX.GoToPreviousRow;
begin
  if Assigned(FGrid) then
    FGrid.GoToPreviousRow;
end;

procedure TSkiaDBGridFMX.GoToNextColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToNextColumn;
end;

procedure TSkiaDBGridFMX.GoToPreviousColumn;
begin
  if Assigned(FGrid) then
    FGrid.GoToPreviousColumn;
end;

procedure TSkiaDBGridFMX.GoToNextPage;
begin
  if Assigned(FGrid) then
    FGrid.GoToNextPage;
end;

procedure TSkiaDBGridFMX.GoToPreviousPage;
begin
  if Assigned(FGrid) then
    FGrid.GoToPreviousPage;
end;

// Selection
procedure TSkiaDBGridFMX.SelectRow(const Row: Integer; const AddToSelection: Boolean = False);
begin
  if Assigned(FGrid) then
    FGrid.SelectRow(Row, AddToSelection);
end;

procedure TSkiaDBGridFMX.SelectColumn(const Column: Integer; const AddToSelection: Boolean = False);
begin
  if Assigned(FGrid) then
    FGrid.SelectColumn(Column, AddToSelection);
end;

procedure TSkiaDBGridFMX.SelectCell(const Row, Column: Integer; const AddToSelection: Boolean = False);
begin
  if Assigned(FGrid) then
    FGrid.SelectCell(Row, Column, AddToSelection);
end;

procedure TSkiaDBGridFMX.SelectRange(const StartRow, StartColumn, EndRow, EndColumn: Integer);
begin
  if Assigned(FGrid) then
    FGrid.SelectRange(StartRow, StartColumn, EndRow, EndColumn);
end;

procedure TSkiaDBGridFMX.SelectAll;
begin
  if Assigned(FGrid) then
    FGrid.SelectAll;
end;

procedure TSkiaDBGridFMX.ClearSelection;
begin
  if Assigned(FGrid) then
    FGrid.ClearSelection;
end;

procedure TSkiaDBGridFMX.InvertSelection;
begin
  if Assigned(FGrid) then
    FGrid.InvertSelection;
end;

// Editing
procedure TSkiaDBGridFMX.StartEdit;
begin
  if Assigned(FGrid) then
    FGrid.StartEdit;
end;

procedure TSkiaDBGridFMX.StopEdit;
begin
  if Assigned(FGrid) then
    FGrid.StopEdit;
end;

procedure TSkiaDBGridFMX.CancelEdit;
begin
  if Assigned(FGrid) then
    FGrid.CancelEdit;
end;

procedure TSkiaDBGridFMX.CommitEdit;
begin
  if Assigned(FGrid) then
    FGrid.CommitEdit;
end;

function TSkiaDBGridFMX.IsEditing: Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsEditing
  else
    Result := False;
end;

function TSkiaDBGridFMX.CanEdit: Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.CanEdit
  else
    Result := False;
end;

// Column operations
procedure TSkiaDBGridFMX.AddColumn(const FieldName, Title: string; const Width: Integer = 100);
begin
  if Assigned(FGrid) then
    FGrid.AddColumn(FieldName, Title, Width);
end;

procedure TSkiaDBGridFMX.RemoveColumn(const Index: Integer);
begin
  if Assigned(FGrid) then
    FGrid.RemoveColumn(Index);
end;

procedure TSkiaDBGridFMX.MoveColumn(const FromIndex, ToIndex: Integer);
begin
  if Assigned(FGrid) then
    FGrid.MoveColumn(FromIndex, ToIndex);
end;

procedure TSkiaDBGridFMX.ResizeColumn(const Index: Integer; const NewWidth: Integer);
begin
  if Assigned(FGrid) then
    FGrid.ResizeColumn(Index, NewWidth);
end;

procedure TSkiaDBGridFMX.ShowColumn(const Index: Integer);
begin
  if Assigned(FGrid) then
    FGrid.ShowColumn(Index);
end;

procedure TSkiaDBGridFMX.HideColumn(const Index: Integer);
begin
  if Assigned(FGrid) then
    FGrid.HideColumn(Index);
end;

procedure TSkiaDBGridFMX.SortColumn(const Index: Integer; const Direction: TSkiaSortDirection);
begin
  if Assigned(FGrid) then
    FGrid.SortColumn(Index, Direction);
end;

// Utility functions
function TSkiaDBGridFMX.GetCellRect(const Row, Column: Integer): TRect;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellRect(Row, Column)
  else
    Result := TRect.Empty;
end;

function TSkiaDBGridFMX.GetCellAt(const X, Y: Single): TPoint;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellAt(Round(X), Round(Y))
  else
    Result := Point(-1, -1);
end;

function TSkiaDBGridFMX.GetColumnAt(const X: Single): Integer;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetColumnAt(Round(X))
  else
    Result := -1;
end;

function TSkiaDBGridFMX.GetRowAt(const Y: Single): Integer;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetRowAt(Round(Y))
  else
    Result := -1;
end;

function TSkiaDBGridFMX.GetCellData(const Row, Column: Integer): string;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellData(Row, Column)
  else
    Result := '';
end;

function TSkiaDBGridFMX.GetCellState(const Row, Column: Integer): TSkiaCellState;
begin
  if Assigned(FGrid) then
    Result := FGrid.GetCellState(Row, Column)
  else
    Result := csNormal;
end;

function TSkiaDBGridFMX.IsCellSelected(const Row, Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsCellSelected(Row, Column)
  else
    Result := False;
end;

function TSkiaDBGridFMX.IsCellVisible(const Row, Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsCellVisible(Row, Column)
  else
    Result := False;
end;

function TSkiaDBGridFMX.IsRowVisible(const Row: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsRowVisible(Row)
  else
    Result := False;
end;

function TSkiaDBGridFMX.IsColumnVisible(const Column: Integer): Boolean;
begin
  if Assigned(FGrid) then
    Result := FGrid.IsColumnVisible(Column)
  else
    Result := False;
end;

end.