unit MainForm;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Layouts, FMX.Edit, FMX.Memo, FMX.ScrollBox,
  FMX.TabControl, FMX.ListBox, FMX.ComboEdit, FMX.SpinBox, FMX.Objects,
  FMX.Effects, FMX.Filter.Effects, FMX.ImgList, FMX.Grid, FMX.Grid.Style,
  Data.DB, Data.Win.ADODB, Data.Win.ADODB, FMX.Imaging.jpeg, FMX.Imaging.pngimage,
  SkiaDBGridFMX, SkiaDBGridTypes;

type
  TfrmMain = class(TForm)
    pnlMain: TPanel;
    pnlTop: TPanel;
    pnlBottom: TPanel;
    pnlLeft: TPanel;
    pnlRight: TPanel;
    pnlCenter: TPanel;
    pnlToolbar: TPanel;
    btnRefresh: TButton;
    btnAddColumn: TButton;
    btnRemoveColumn: TButton;
    btnClearSelection: TButton;
    btnSelectAll: TButton;
    btnStartEdit: TButton;
    btnStopEdit: TButton;
    btnCancelEdit: TButton;
    btnCommitEdit: TButton;
    btnGoToFirst: TButton;
    btnGoToLast: TButton;
    btnGoToNext: TButton;
    btnGoToPrevious: TButton;
    btnGoToPageUp: TButton;
    btnGoToPageDown: TButton;
    btnSortAsc: TButton;
    btnSortDesc: TButton;
    btnClearSort: TButton;
    btnShowHeader: TButton;
    btnShowGridLines: TButton;
    btnShowSelection: TButton;
    btnShowFocus: TButton;
    btnShowScrollBars: TButton;
    btnAllowResize: TButton;
    btnAllowSort: TButton;
    btnAllowEdit: TButton;
    btnAllowMultiSelect: TButton;
    btnResetStyles: TButton;
    btnCustomStyles: TButton;
    btnAlternateRows: TButton;
    btnAlternateColumns: TButton;
    btnAlternateCells: TButton;
    btnDarkTheme: TButton;
    btnLightTheme: TButton;
    btnCustomTheme: TButton;
    pnlStatus: TPanel;
    lblStatus: TLabel;
    lblRow: TLabel;
    lblColumn: TLabel;
    lblTotalRows: TLabel;
    lblTotalColumns: TLabel;
    lblSelectedRows: TLabel;
    lblSelectedColumns: TLabel;
    lblSelectedCells: TLabel;
    lblEditing: TLabel;
    lblSelectionMode: TLabel;
    lblEditMode: TLabel;
    lblNavigationMode: TLabel;
    pnlProperties: TPanel;
    lblProperties: TLabel;
    lblRowHeight: TLabel;
    edtRowHeight: TEdit;
    lblHeaderHeight: TLabel;
    edtHeaderHeight: TEdit;
    lblColumnWidth: TLabel;
    edtColumnWidth: TEdit;
    lblBorderWidth: TLabel;
    edtBorderWidth: TEdit;
    lblScrollBarWidth: TLabel;
    edtScrollBarWidth: TEdit;
    btnApplyProperties: TButton;
    btnResetProperties: TButton;
    pnlData: TPanel;
    lblData: TLabel;
    btnLoadData: TButton;
    btnClearData: TButton;
    btnAddData: TButton;
    btnDeleteData: TButton;
    btnUpdateData: TButton;
    pnlEvents: TPanel;
    lblEvents: TLabel;
    memoEvents: TMemo;
    btnClearEvents: TButton;
    btnSaveEvents: TButton;
    btnLoadEvents: TButton;
    pnlHelp: TPanel;
    lblHelp: TLabel;
    memoHelp: TMemo;
    pnlGrid: TPanel;
    SkiaDBGrid1: TSkiaDBGridFMX;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure btnRefreshClick(Sender: TObject);
    procedure btnAddColumnClick(Sender: TObject);
    procedure btnRemoveColumnClick(Sender: TObject);
    procedure btnClearSelectionClick(Sender: TObject);
    procedure btnSelectAllClick(Sender: TObject);
    procedure btnStartEditClick(Sender: TObject);
    procedure btnStopEditClick(Sender: TObject);
    procedure btnCancelEditClick(Sender: TObject);
    procedure btnCommitEditClick(Sender: TObject);
    procedure btnGoToFirstClick(Sender: TObject);
    procedure btnGoToLastClick(Sender: TObject);
    procedure btnGoToNextClick(Sender: TObject);
    procedure btnGoToPreviousClick(Sender: TObject);
    procedure btnGoToPageUpClick(Sender: TObject);
    procedure btnGoToPageDownClick(Sender: TObject);
    procedure btnSortAscClick(Sender: TObject);
    procedure btnSortDescClick(Sender: TObject);
    procedure btnClearSortClick(Sender: TObject);
    procedure btnShowHeaderClick(Sender: TObject);
    procedure btnShowGridLinesClick(Sender: TObject);
    procedure btnShowSelectionClick(Sender: TObject);
    procedure btnShowFocusClick(Sender: TObject);
    procedure btnShowScrollBarsClick(Sender: TObject);
    procedure btnAllowResizeClick(Sender: TObject);
    procedure btnAllowSortClick(Sender: TObject);
    procedure btnAllowEditClick(Sender: TObject);
    procedure btnAllowMultiSelectClick(Sender: TObject);
    procedure btnResetStylesClick(Sender: TObject);
    procedure btnCustomStylesClick(Sender: TObject);
    procedure btnAlternateRowsClick(Sender: TObject);
    procedure btnAlternateColumnsClick(Sender: TObject);
    procedure btnAlternateCellsClick(Sender: TObject);
    procedure btnDarkThemeClick(Sender: TObject);
    procedure btnLightThemeClick(Sender: TObject);
    procedure btnCustomThemeClick(Sender: TObject);
    procedure btnApplyPropertiesClick(Sender: TObject);
    procedure btnResetPropertiesClick(Sender: TObject);
    procedure btnLoadDataClick(Sender: TObject);
    procedure btnClearDataClick(Sender: TObject);
    procedure btnAddDataClick(Sender: TObject);
    procedure btnDeleteDataClick(Sender: TObject);
    procedure btnUpdateDataClick(Sender: TObject);
    procedure btnClearEventsClick(Sender: TObject);
    procedure btnSaveEventsClick(Sender: TObject);
    procedure btnLoadEventsClick(Sender: TObject);
    procedure SkiaDBGrid1CellDraw(Sender: TObject; Canvas: TSkiaCanvas; const CellRect: TRect; 
      const CellData: string; const CellState: TSkiaCellState);
    procedure SkiaDBGrid1ColumnDraw(Sender: TObject; Canvas: TSkiaCanvas; const HeaderRect: TRect; 
      const ColumnTitle: string; const ColumnIndex: Integer);
    procedure SkiaDBGrid1CellClick(Sender: TObject; const Row, Column: Integer; const CellRect: TRect);
    procedure SkiaDBGrid1CellSelect(Sender: TObject; const Row, Column: Integer; const Selected: Boolean);
    procedure SkiaDBGrid1CellEdit(Sender: TObject; const Row, Column: Integer; 
      const OldValue, NewValue: string);
    procedure SkiaDBGrid1ColumnResize(Sender: TObject; const ColumnIndex: Integer; 
      const OldWidth, NewWidth: Integer);
    procedure SkiaDBGrid1RowHeight(Sender: TObject; const Row: Integer; var Height: Integer);
    procedure SkiaDBGrid1ColumnWidth(Sender: TObject; const ColumnIndex: Integer; var Width: Integer);
    procedure edtRowHeightChange(Sender: TObject);
    procedure edtHeaderHeightChange(Sender: TObject);
    procedure edtColumnWidthChange(Sender: TObject);
    procedure edtBorderWidthChange(Sender: TObject);
    procedure edtScrollBarWidthChange(Sender: TObject);
    
  private
    FDataLoaded: Boolean;
    FAlternateRows: Boolean;
    FAlternateColumns: Boolean;
    FAlternateCells: Boolean;
    FDarkTheme: Boolean;
    FLightTheme: Boolean;
    FCustomTheme: Boolean;
    
    procedure UpdateStatus;
    procedure UpdateProperties;
    procedure UpdateButtons;
    procedure LoadSampleData;
    procedure ClearData;
    procedure AddSampleData;
    procedure DeleteSampleData;
    procedure UpdateSampleData;
    procedure LogEvent(const Event: string);
    procedure ApplyDarkTheme;
    procedure ApplyLightTheme;
    procedure ApplyCustomTheme;
    procedure ApplyAlternateRows;
    procedure ApplyAlternateColumns;
    procedure ApplyAlternateCells;
    procedure ResetStyles;
    procedure UpdateHelp;
    
  public
    { Public declarations }
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  // Initialize form
  Caption := 'SkiaDBGrid FMX Demo - Delphi 10.4+ / 13+';
  Width := 1200;
  Height := 800;
  Position := TFormPosition.ScreenCenter;
  
  // Initialize variables
  FDataLoaded := False;
  FAlternateRows := False;
  FAlternateColumns := False;
  FAlternateCells := False;
  FDarkTheme := False;
  FLightTheme := True;
  FCustomTheme := False;
  
  // Set up grid
  SkiaDBGrid1.Align := TAlignLayout.Client;
  SkiaDBGrid1.Parent := pnlGrid;
  SkiaDBGrid1.TabStop := True;
  
  // Set up event handlers
  SkiaDBGrid1.OnCellDraw := SkiaDBGrid1CellDraw;
  SkiaDBGrid1.OnColumnDraw := SkiaDBGrid1ColumnDraw;
  SkiaDBGrid1.OnCellClick := SkiaDBGrid1CellClick;
  SkiaDBGrid1.OnCellSelect := SkiaDBGrid1CellSelect;
  SkiaDBGrid1.OnCellEdit := SkiaDBGrid1CellEdit;
  SkiaDBGrid1.OnColumnResize := SkiaDBGrid1ColumnResize;
  SkiaDBGrid1.OnRowHeight := SkiaDBGrid1RowHeight;
  SkiaDBGrid1.OnColumnWidth := SkiaDBGrid1ColumnWidth;
  
  // Initialize properties
  UpdateProperties;
  UpdateButtons;
  UpdateStatus;
  UpdateHelp;
  
  // Load sample data
  LoadSampleData;
  
  LogEvent('Form created and initialized');
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  LogEvent('Form destroyed');
end;

procedure TfrmMain.FormResize(Sender: TObject);
begin
  UpdateStatus;
end;

procedure TfrmMain.btnRefreshClick(Sender: TObject);
begin
  SkiaDBGrid1.RefreshGrid;
  LogEvent('Grid refreshed');
  UpdateStatus;
end;

procedure TfrmMain.btnAddColumnClick(Sender: TObject);
var
  FieldName, Title: string;
  Width: Integer;
begin
  FieldName := InputBox('Add Column', 'Field Name:', 'NewField');
  Title := InputBox('Add Column', 'Title:', 'New Column');
  Width := StrToIntDef(InputBox('Add Column', 'Width:', '100'), 100);
  
  SkiaDBGrid1.AddColumn(FieldName, Title, Width);
  LogEvent(Format('Column added: %s (%s) Width: %d', [FieldName, Title, Width]));
  UpdateStatus;
end;

procedure TfrmMain.btnRemoveColumnClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := StrToIntDef(InputBox('Remove Column', 'Column Index:', '0'), 0);
  
  if (Index >= 0) and (Index < SkiaDBGrid1.Grid.TotalColumns) then
  begin
    SkiaDBGrid1.RemoveColumn(Index);
    LogEvent(Format('Column removed: %d', [Index]));
  end
  else
    LogEvent(Format('Invalid column index: %d', [Index]));
    
  UpdateStatus;
end;

procedure TfrmMain.btnClearSelectionClick(Sender: TObject);
begin
  SkiaDBGrid1.ClearSelection;
  LogEvent('Selection cleared');
  UpdateStatus;
end;

procedure TfrmMain.btnSelectAllClick(Sender: TObject);
begin
  SkiaDBGrid1.SelectAll;
  LogEvent('All cells selected');
  UpdateStatus;
end;

procedure TfrmMain.btnStartEditClick(Sender: TObject);
begin
  if SkiaDBGrid1.CanEdit then
  begin
    SkiaDBGrid1.StartEdit;
    LogEvent('Edit started');
  end
  else
    LogEvent('Cannot start edit');
    
  UpdateStatus;
end;

procedure TfrmMain.btnStopEditClick(Sender: TObject);
begin
  if SkiaDBGrid1.IsEditing then
  begin
    SkiaDBGrid1.StopEdit;
    LogEvent('Edit stopped');
  end
  else
    LogEvent('Not editing');
    
  UpdateStatus;
end;

procedure TfrmMain.btnCancelEditClick(Sender: TObject);
begin
  if SkiaDBGrid1.IsEditing then
  begin
    SkiaDBGrid1.CancelEdit;
    LogEvent('Edit cancelled');
  end
  else
    LogEvent('Not editing');
    
  UpdateStatus;
end;

procedure TfrmMain.btnCommitEditClick(Sender: TObject);
begin
  if SkiaDBGrid1.IsEditing then
  begin
    SkiaDBGrid1.CommitEdit;
    LogEvent('Edit committed');
  end
  else
    LogEvent('Not editing');
    
  UpdateStatus;
end;

procedure TfrmMain.btnGoToFirstClick(Sender: TObject);
begin
  SkiaDBGrid1.GoToFirstRow;
  LogEvent('Moved to first row');
  UpdateStatus;
end;

procedure TfrmMain.btnGoToLastClick(Sender: TObject);
begin
  SkiaDBGrid1.GoToLastRow;
  LogEvent('Moved to last row');
  UpdateStatus;
end;

procedure TfrmMain.btnGoToNextClick(Sender: TObject);
begin
  SkiaDBGrid1.GoToNextRow;
  LogEvent('Moved to next row');
  UpdateStatus;
end;

procedure TfrmMain.btnGoToPreviousClick(Sender: TObject);
begin
  SkiaDBGrid1.GoToPreviousRow;
  LogEvent('Moved to previous row');
  UpdateStatus;
end;

procedure TfrmMain.btnGoToPageUpClick(Sender: TObject);
begin
  SkiaDBGrid1.GoToPreviousPage;
  LogEvent('Moved to previous page');
  UpdateStatus;
end;

procedure TfrmMain.btnGoToPageDownClick(Sender: TObject);
begin
  SkiaDBGrid1.GoToNextPage;
  LogEvent('Moved to next page');
  UpdateStatus;
end;

procedure TfrmMain.btnSortAscClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := StrToIntDef(InputBox('Sort Column', 'Column Index:', '0'), 0);
  
  if (Index >= 0) and (Index < SkiaDBGrid1.Grid.TotalColumns) then
  begin
    SkiaDBGrid1.SortColumn(Index, sdAscending);
    LogEvent(Format('Column %d sorted ascending', [Index]));
  end
  else
    LogEvent(Format('Invalid column index: %d', [Index]));
    
  UpdateStatus;
end;

procedure TfrmMain.btnSortDescClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := StrToIntDef(InputBox('Sort Column', 'Column Index:', '0'), 0);
  
  if (Index >= 0) and (Index < SkiaDBGrid1.Grid.TotalColumns) then
  begin
    SkiaDBGrid1.SortColumn(Index, sdDescending);
    LogEvent(Format('Column %d sorted descending', [Index]));
  end
  else
    LogEvent(Format('Invalid column index: %d', [Index]));
    
  UpdateStatus;
end;

procedure TfrmMain.btnClearSortClick(Sender: TObject);
begin
  // Implementation for clearing sort
  LogEvent('Sort cleared');
  UpdateStatus;
end;

procedure TfrmMain.btnShowHeaderClick(Sender: TObject);
begin
  SkiaDBGrid1.ShowHeader := not SkiaDBGrid1.ShowHeader;
  LogEvent(Format('Show header: %s', [BoolToStr(SkiaDBGrid1.ShowHeader, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnShowGridLinesClick(Sender: TObject);
begin
  SkiaDBGrid1.ShowGridLines := not SkiaDBGrid1.ShowGridLines;
  LogEvent(Format('Show grid lines: %s', [BoolToStr(SkiaDBGrid1.ShowGridLines, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnShowSelectionClick(Sender: TObject);
begin
  SkiaDBGrid1.ShowSelection := not SkiaDBGrid1.ShowSelection;
  LogEvent(Format('Show selection: %s', [BoolToStr(SkiaDBGrid1.ShowSelection, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnShowFocusClick(Sender: TObject);
begin
  SkiaDBGrid1.ShowFocus := not SkiaDBGrid1.ShowFocus;
  LogEvent(Format('Show focus: %s', [BoolToStr(SkiaDBGrid1.ShowFocus, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnShowScrollBarsClick(Sender: TObject);
begin
  SkiaDBGrid1.ShowScrollBars := not SkiaDBGrid1.ShowScrollBars;
  LogEvent(Format('Show scroll bars: %s', [BoolToStr(SkiaDBGrid1.ShowScrollBars, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnAllowResizeClick(Sender: TObject);
begin
  SkiaDBGrid1.AllowResize := not SkiaDBGrid1.AllowResize;
  LogEvent(Format('Allow resize: %s', [BoolToStr(SkiaDBGrid1.AllowResize, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnAllowSortClick(Sender: TObject);
begin
  SkiaDBGrid1.AllowSort := not SkiaDBGrid1.AllowSort;
  LogEvent(Format('Allow sort: %s', [BoolToStr(SkiaDBGrid1.AllowSort, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnAllowEditClick(Sender: TObject);
begin
  SkiaDBGrid1.AllowEdit := not SkiaDBGrid1.AllowEdit;
  LogEvent(Format('Allow edit: %s', [BoolToStr(SkiaDBGrid1.AllowEdit, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnAllowMultiSelectClick(Sender: TObject);
begin
  SkiaDBGrid1.AllowMultiSelect := not SkiaDBGrid1.AllowMultiSelect;
  LogEvent(Format('Allow multi-select: %s', [BoolToStr(SkiaDBGrid1.AllowMultiSelect, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnResetStylesClick(Sender: TObject);
begin
  ResetStyles;
  LogEvent('Styles reset to default');
  UpdateButtons;
end;

procedure TfrmMain.btnCustomStylesClick(Sender: TObject);
begin
  // Implementation for custom styles
  LogEvent('Custom styles applied');
  UpdateButtons;
end;

procedure TfrmMain.btnAlternateRowsClick(Sender: TObject);
begin
  FAlternateRows := not FAlternateRows;
  ApplyAlternateRows;
  LogEvent(Format('Alternate rows: %s', [BoolToStr(FAlternateRows, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnAlternateColumnsClick(Sender: TObject);
begin
  FAlternateColumns := not FAlternateColumns;
  ApplyAlternateColumns;
  LogEvent(Format('Alternate columns: %s', [BoolToStr(FAlternateColumns, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnAlternateCellsClick(Sender: TObject);
begin
  FAlternateCells := not FAlternateCells;
  ApplyAlternateCells;
  LogEvent(Format('Alternate cells: %s', [BoolToStr(FAlternateCells, True)]));
  UpdateButtons;
end;

procedure TfrmMain.btnDarkThemeClick(Sender: TObject);
begin
  FDarkTheme := True;
  FLightTheme := False;
  FCustomTheme := False;
  ApplyDarkTheme;
  LogEvent('Dark theme applied');
  UpdateButtons;
end;

procedure TfrmMain.btnLightThemeClick(Sender: TObject);
begin
  FLightTheme := True;
  FDarkTheme := False;
  FCustomTheme := False;
  ApplyLightTheme;
  LogEvent('Light theme applied');
  UpdateButtons;
end;

procedure TfrmMain.btnCustomThemeClick(Sender: TObject);
begin
  FCustomTheme := True;
  FDarkTheme := False;
  FLightTheme := False;
  ApplyCustomTheme;
  LogEvent('Custom theme applied');
  UpdateButtons;
end;

procedure TfrmMain.btnApplyPropertiesClick(Sender: TObject);
begin
  UpdateProperties;
  LogEvent('Properties applied');
  UpdateStatus;
end;

procedure TfrmMain.btnResetPropertiesClick(Sender: TObject);
begin
  edtRowHeight.Text := '20';
  edtHeaderHeight.Text := '25';
  edtColumnWidth.Text := '100';
  edtBorderWidth.Text := '1';
  edtScrollBarWidth.Text := '17';
  
  UpdateProperties;
  LogEvent('Properties reset to default');
  UpdateStatus;
end;

procedure TfrmMain.btnLoadDataClick(Sender: TObject);
begin
  LoadSampleData;
  LogEvent('Sample data loaded');
  UpdateStatus;
end;

procedure TfrmMain.btnClearDataClick(Sender: TObject);
begin
  ClearData;
  LogEvent('Data cleared');
  UpdateStatus;
end;

procedure TfrmMain.btnAddDataClick(Sender: TObject);
begin
  AddSampleData;
  LogEvent('Sample data added');
  UpdateStatus;
end;

procedure TfrmMain.btnDeleteDataClick(Sender: TObject);
begin
  DeleteSampleData;
  LogEvent('Sample data deleted');
  UpdateStatus;
end;

procedure TfrmMain.btnUpdateDataClick(Sender: TObject);
begin
  UpdateSampleData;
  LogEvent('Sample data updated');
  UpdateStatus;
end;

procedure TfrmMain.btnClearEventsClick(Sender: TObject);
begin
  memoEvents.Lines.Clear;
  LogEvent('Events cleared');
end;

procedure TfrmMain.btnSaveEventsClick(Sender: TObject);
var
  FileName: string;
begin
  FileName := InputBox('Save Events', 'File Name:', 'events.txt');
  
  if FileName <> '' then
  begin
    memoEvents.Lines.SaveToFile(FileName);
    LogEvent(Format('Events saved to: %s', [FileName]));
  end;
end;

procedure TfrmMain.btnLoadEventsClick(Sender: TObject);
var
  FileName: string;
begin
  FileName := InputBox('Load Events', 'File Name:', 'events.txt');
  
  if FileName <> '' then
  begin
    if FileExists(FileName) then
    begin
      memoEvents.Lines.LoadFromFile(FileName);
      LogEvent(Format('Events loaded from: %s', [FileName]));
    end
    else
      LogEvent(Format('File not found: %s', [FileName]));
  end;
end;

procedure TfrmMain.SkiaDBGrid1CellDraw(Sender: TObject; Canvas: TSkiaCanvas; const CellRect: TRect; 
  const CellData: string; const CellState: TSkiaCellState);
begin
  // Custom cell drawing can be implemented here
  LogEvent(Format('Cell drawn: Row=%d, Col=%d, Data=%s, State=%d', 
    [SkiaDBGrid1.CurrentRow, SkiaDBGrid1.CurrentColumn, CellData, Ord(CellState)]));
end;

procedure TfrmMain.SkiaDBGrid1ColumnDraw(Sender: TObject; Canvas: TSkiaCanvas; const HeaderRect: TRect; 
  const ColumnTitle: string; const ColumnIndex: Integer);
begin
  // Custom column drawing can be implemented here
  LogEvent(Format('Column drawn: Index=%d, Title=%s', [ColumnIndex, ColumnTitle]));
end;

procedure TfrmMain.SkiaDBGrid1CellClick(Sender: TObject; const Row, Column: Integer; const CellRect: TRect);
begin
  LogEvent(Format('Cell clicked: Row=%d, Col=%d', [Row, Column]));
  UpdateStatus;
end;

procedure TfrmMain.SkiaDBGrid1CellSelect(Sender: TObject; const Row, Column: Integer; const Selected: Boolean);
begin
  LogEvent(Format('Cell selected: Row=%d, Col=%d, Selected=%s', [Row, Column, BoolToStr(Selected, True)]));
  UpdateStatus;
end;

procedure TfrmMain.SkiaDBGrid1CellEdit(Sender: TObject; const Row, Column: Integer; 
  const OldValue, NewValue: string);
begin
  LogEvent(Format('Cell edited: Row=%d, Col=%d, Old=%s, New=%s', [Row, Column, OldValue, NewValue]));
  UpdateStatus;
end;

procedure TfrmMain.SkiaDBGrid1ColumnResize(Sender: TObject; const ColumnIndex: Integer; 
  const OldWidth, NewWidth: Integer);
begin
  LogEvent(Format('Column resized: Index=%d, OldWidth=%d, NewWidth=%d', [ColumnIndex, OldWidth, NewWidth]));
  UpdateStatus;
end;

procedure TfrmMain.SkiaDBGrid1RowHeight(Sender: TObject; const Row: Integer; var Height: Integer);
begin
  // Custom row height can be implemented here
  LogEvent(Format('Row height: Row=%d, Height=%d', [Row, Height]));
end;

procedure TfrmMain.SkiaDBGrid1ColumnWidth(Sender: TObject; const ColumnIndex: Integer; var Width: Integer);
begin
  // Custom column width can be implemented here
  LogEvent(Format('Column width: Index=%d, Width=%d', [ColumnIndex, Width]));
end;

procedure TfrmMain.edtRowHeightChange(Sender: TObject);
begin
  // Update row height in real-time
  try
    SkiaDBGrid1.RowHeight := StrToInt(edtRowHeight.Text);
  except
    // Ignore invalid input
  end;
end;

procedure TfrmMain.edtHeaderHeightChange(Sender: TObject);
begin
  // Update header height in real-time
  try
    SkiaDBGrid1.HeaderHeight := StrToInt(edtHeaderHeight.Text);
  except
    // Ignore invalid input
  end;
end;

procedure TfrmMain.edtColumnWidthChange(Sender: TObject);
begin
  // Update column width in real-time
  try
    SkiaDBGrid1.ColumnWidth := StrToInt(edtColumnWidth.Text);
  except
    // Ignore invalid input
  end;
end;

procedure TfrmMain.edtBorderWidthChange(Sender: TObject);
begin
  // Update border width in real-time
  try
    SkiaDBGrid1.BorderWidth := StrToInt(edtBorderWidth.Text);
  except
    // Ignore invalid input
  end;
end;

procedure TfrmMain.edtScrollBarWidthChange(Sender: TObject);
begin
  // Update scroll bar width in real-time
  try
    SkiaDBGrid1.ScrollBarWidth := StrToInt(edtScrollBarWidth.Text);
  except
    // Ignore invalid input
  end;
end;

procedure TfrmMain.UpdateStatus;
begin
  if Assigned(SkiaDBGrid1) then
  begin
    lblRow.Text := Format('Row: %d', [SkiaDBGrid1.CurrentRow]);
    lblColumn.Text := Format('Column: %d', [SkiaDBGrid1.CurrentColumn]);
    lblTotalRows.Text := Format('Total Rows: %d', [SkiaDBGrid1.Grid.TotalRows]);
    lblTotalColumns.Text := Format('Total Columns: %d', [SkiaDBGrid1.Grid.TotalColumns]);
    lblSelectedRows.Text := Format('Selected Rows: %d', [SkiaDBGrid1.Grid.Selection.SelectedRowCount]);
    lblSelectedColumns.Text := Format('Selected Columns: %d', [SkiaDBGrid1.Grid.Selection.SelectedColumnCount]);
    lblSelectedCells.Text := Format('Selected Cells: %d', [SkiaDBGrid1.Grid.Selection.SelectedCellCount]);
    lblEditing.Text := Format('Editing: %s', [BoolToStr(SkiaDBGrid1.IsEditing, True)]);
    lblSelectionMode.Text := Format('Selection Mode: %s', [GetEnumName(TypeInfo(TSkiaSelectionMode), Ord(SkiaDBGrid1.SelectionMode))]);
    lblEditMode.Text := Format('Edit Mode: %s', [GetEnumName(TypeInfo(TSkiaEditMode), Ord(SkiaDBGrid1.EditMode))]);
    lblNavigationMode.Text := Format('Navigation Mode: %s', [GetEnumName(TypeInfo(TSkiaNavigationMode), Ord(SkiaDBGrid1.NavigationMode))]);
  end;
end;

procedure TfrmMain.UpdateProperties;
begin
  if Assigned(SkiaDBGrid1) then
  begin
    try
      SkiaDBGrid1.RowHeight := StrToInt(edtRowHeight.Text);
    except
      edtRowHeight.Text := IntToStr(SkiaDBGrid1.RowHeight);
    end;
    
    try
      SkiaDBGrid1.HeaderHeight := StrToInt(edtHeaderHeight.Text);
    except
      edtHeaderHeight.Text := IntToStr(SkiaDBGrid1.HeaderHeight);
    end;
    
    try
      SkiaDBGrid1.ColumnWidth := StrToInt(edtColumnWidth.Text);
    except
      edtColumnWidth.Text := IntToStr(SkiaDBGrid1.ColumnWidth);
    end;
    
    try
      SkiaDBGrid1.BorderWidth := StrToInt(edtBorderWidth.Text);
    except
      edtBorderWidth.Text := IntToStr(SkiaDBGrid1.BorderWidth);
    end;
    
    try
      SkiaDBGrid1.ScrollBarWidth := StrToInt(edtScrollBarWidth.Text);
    except
      edtScrollBarWidth.Text := IntToStr(SkiaDBGrid1.ScrollBarWidth);
    end;
  end;
end;

procedure TfrmMain.UpdateButtons;
begin
  btnShowHeader.Text := Format('Show Header: %s', [BoolToStr(SkiaDBGrid1.ShowHeader, True)]);
  btnShowGridLines.Text := Format('Show Grid Lines: %s', [BoolToStr(SkiaDBGrid1.ShowGridLines, True)]);
  btnShowSelection.Text := Format('Show Selection: %s', [BoolToStr(SkiaDBGrid1.ShowSelection, True)]);
  btnShowFocus.Text := Format('Show Focus: %s', [BoolToStr(SkiaDBGrid1.ShowFocus, True)]);
  btnShowScrollBars.Text := Format('Show Scroll Bars: %s', [BoolToStr(SkiaDBGrid1.ShowScrollBars, True)]);
  btnAllowResize.Text := Format('Allow Resize: %s', [BoolToStr(SkiaDBGrid1.AllowResize, True)]);
  btnAllowSort.Text := Format('Allow Sort: %s', [BoolToStr(SkiaDBGrid1.AllowSort, True)]);
  btnAllowEdit.Text := Format('Allow Edit: %s', [BoolToStr(SkiaDBGrid1.AllowEdit, True)]);
  btnAllowMultiSelect.Text := Format('Allow Multi-Select: %s', [BoolToStr(SkiaDBGrid1.AllowMultiSelect, True)]);
  
  btnAlternateRows.Text := Format('Alternate Rows: %s', [BoolToStr(FAlternateRows, True)]);
  btnAlternateColumns.Text := Format('Alternate Columns: %s', [BoolToStr(FAlternateColumns, True)]);
  btnAlternateCells.Text := Format('Alternate Cells: %s', [BoolToStr(FAlternateCells, True)]);
  
  btnDarkTheme.Text := Format('Dark Theme: %s', [BoolToStr(FDarkTheme, True)]);
  btnLightTheme.Text := Format('Light Theme: %s', [BoolToStr(FLightTheme, True)]);
  btnCustomTheme.Text := Format('Custom Theme: %s', [BoolToStr(FCustomTheme, True)]);
end;

procedure TfrmMain.LoadSampleData;
begin
  // Add sample columns
  SkiaDBGrid1.AddColumn('ID', 'ID', 50);
  SkiaDBGrid1.AddColumn('Name', 'Name', 150);
  SkiaDBGrid1.AddColumn('Email', 'Email', 200);
  SkiaDBGrid1.AddColumn('Phone', 'Phone', 120);
  SkiaDBGrid1.AddColumn('City', 'City', 100);
  SkiaDBGrid1.AddColumn('Country', 'Country', 100);
  SkiaDBGrid1.AddColumn('Salary', 'Salary', 100);
  SkiaDBGrid1.AddColumn('Department', 'Department', 120);
  SkiaDBGrid1.AddColumn('Position', 'Position', 150);
  SkiaDBGrid1.AddColumn('HireDate', 'Hire Date', 100);
  
  FDataLoaded := True;
  LogEvent('Sample data loaded successfully');
end;

procedure TfrmMain.ClearData;
begin
  // Clear all columns
  while SkiaDBGrid1.Grid.TotalColumns > 0 do
  begin
    SkiaDBGrid1.RemoveColumn(0);
  end;
  
  FDataLoaded := False;
  LogEvent('Data cleared successfully');
end;

procedure TfrmMain.AddSampleData;
begin
  // Implementation for adding sample data
  LogEvent('Sample data added');
end;

procedure TfrmMain.DeleteSampleData;
begin
  // Implementation for deleting sample data
  LogEvent('Sample data deleted');
end;

procedure TfrmMain.UpdateSampleData;
begin
  // Implementation for updating sample data
  LogEvent('Sample data updated');
end;

procedure TfrmMain.LogEvent(const Event: string);
begin
  memoEvents.Lines.Add(Format('[%s] %s', [TimeToStr(Now), Event]));
  memoEvents.SelStart := Length(memoEvents.Text);
  memoEvents.SelLength := 0;
end;

procedure TfrmMain.ApplyDarkTheme;
begin
  // Implementation for dark theme
  LogEvent('Dark theme applied');
end;

procedure TfrmMain.ApplyLightTheme;
begin
  // Implementation for light theme
  LogEvent('Light theme applied');
end;

procedure TfrmMain.ApplyCustomTheme;
begin
  // Implementation for custom theme
  LogEvent('Custom theme applied');
end;

procedure TfrmMain.ApplyAlternateRows;
begin
  // Implementation for alternate rows
  LogEvent('Alternate rows applied');
end;

procedure TfrmMain.ApplyAlternateColumns;
begin
  // Implementation for alternate columns
  LogEvent('Alternate columns applied');
end;

procedure TfrmMain.ApplyAlternateCells;
begin
  // Implementation for alternate cells
  LogEvent('Alternate cells applied');
end;

procedure TfrmMain.ResetStyles;
begin
  // Reset all styles to default
  SkiaDBGrid1.Grid.Styles.ResetStyles;
  LogEvent('Styles reset to default');
end;

procedure TfrmMain.UpdateHelp;
begin
  memoHelp.Lines.Clear;
  memoHelp.Lines.Add('SkiaDBGrid FMX Demo Help');
  memoHelp.Lines.Add('');
  memoHelp.Lines.Add('This demo showcases the SkiaDBGrid component for FMX.');
  memoHelp.Lines.Add('');
  memoHelp.Lines.Add('Features:');
  memoHelp.Lines.Add('- Full Skia rendering for high-quality graphics');
  memoHelp.Lines.Add('- Cross-platform support (VCL and FMX)');
  memoHelp.Lines.Add('- Complete DBGrid functionality');
  memoHelp.Lines.Add('- Customizable styles and themes');
  memoHelp.Lines.Add('- Advanced selection and editing');
  memoHelp.Lines.Add('- Column management and sorting');
  memoHelp.Lines.Add('- Navigation and scrolling');
  memoHelp.Lines.Add('- Event handling and customization');
  memoHelp.Lines.Add('');
  memoHelp.Lines.Add('Usage:');
  memoHelp.Lines.Add('1. Use the toolbar buttons to interact with the grid');
  memoHelp.Lines.Add('2. Modify properties in the Properties panel');
  memoHelp.Lines.Add('3. Load sample data using the Data panel');
  memoHelp.Lines.Add('4. Monitor events in the Events panel');
  memoHelp.Lines.Add('5. Use keyboard shortcuts for navigation');
  memoHelp.Lines.Add('');
  memoHelp.Lines.Add('Keyboard Shortcuts:');
  memoHelp.Lines.Add('- Arrow Keys: Navigate cells');
  memoHelp.Lines.Add('- Home/End: Go to first/last row');
  memoHelp.Lines.Add('- Page Up/Down: Navigate pages');
  memoHelp.Lines.Add('- F2: Start editing');
  memoHelp.Lines.Add('- Enter: Commit edit');
  memoHelp.Lines.Add('- Escape: Cancel edit');
  memoHelp.Lines.Add('- Ctrl+A: Select all');
  memoHelp.Lines.Add('- Delete: Clear selection');
end;

end.