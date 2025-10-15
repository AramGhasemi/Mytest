unit SkiaDBGrid.Features;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, DB, Variants,
  Generics.Collections, Generics.Defaults,
  SkiaDBGrid.Base, SkiaDBGrid.Renderer;

type
  // Cell editing support
  TSkiaDBGridCellEditor = class abstract
  private
    FGrid: TSkiaDBGridBase;
    FColumn: TSkiaDBGridColumn;
    FRow: Integer;
    FActive: Boolean;
    FModified: Boolean;
  protected
    procedure DoShow; virtual; abstract;
    procedure DoHide; virtual; abstract;
    procedure DoSetBounds(const Rect: TRect); virtual; abstract;
    function DoGetValue: Variant; virtual; abstract;
    procedure DoSetValue(const Value: Variant); virtual; abstract;
    function DoValidate: Boolean; virtual;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure Show(Column: TSkiaDBGridColumn; Row: Integer; const Rect: TRect);
    procedure Hide;
    procedure SetBounds(const Rect: TRect);
    function GetValue: Variant;
    procedure SetValue(const Value: Variant);
    function Validate: Boolean;
    procedure ApplyEdit;
    procedure CancelEdit;
    
    property Grid: TSkiaDBGridBase read FGrid;
    property Column: TSkiaDBGridColumn read FColumn;
    property Row: Integer read FRow;
    property Active: Boolean read FActive;
    property Modified: Boolean read FModified write FModified;
  end;

  // Text editor
  TSkiaDBGridTextEditor = class(TSkiaDBGridCellEditor)
  private
    FEdit: TEdit;
  protected
    procedure DoShow; override;
    procedure DoHide; override;
    procedure DoSetBounds(const Rect: TRect); override;
    function DoGetValue: Variant; override;
    procedure DoSetValue(const Value: Variant); override;
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditExit(Sender: TObject);
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
  end;

  // Combo box editor
  TSkiaDBGridComboEditor = class(TSkiaDBGridCellEditor)
  private
    FCombo: TComboBox;
    FItems: TStringList;
  protected
    procedure DoShow; override;
    procedure DoHide; override;
    procedure DoSetBounds(const Rect: TRect); override;
    function DoGetValue: Variant; override;
    procedure DoSetValue(const Value: Variant); override;
    procedure ComboChange(Sender: TObject);
    procedure ComboKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    property Items: TStringList read FItems;
  end;

  // Date picker editor
  TSkiaDBGridDateEditor = class(TSkiaDBGridCellEditor)
  private
    FDatePicker: TDateTimePicker;
  protected
    procedure DoShow; override;
    procedure DoHide; override;
    procedure DoSetBounds(const Rect: TRect); override;
    function DoGetValue: Variant; override;
    procedure DoSetValue(const Value: Variant); override;
    procedure DatePickerChange(Sender: TObject);
    procedure DatePickerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
  end;

  // Check box editor
  TSkiaDBGridCheckEditor = class(TSkiaDBGridCellEditor)
  private
    FCheckBox: TCheckBox;
  protected
    procedure DoShow; override;
    procedure DoHide; override;
    procedure DoSetBounds(const Rect: TRect); override;
    function DoGetValue: Variant; override;
    procedure DoSetValue(const Value: Variant); override;
    procedure CheckBoxClick(Sender: TObject);
    procedure CheckBoxKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
  end;

  // Editor factory
  TSkiaDBGridEditorFactory = class
  private
    FGrid: TSkiaDBGridBase;
    FEditors: TDictionary<TSkiaDBGridColumnType, TSkiaDBGridCellEditor>;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    function GetEditor(ColumnType: TSkiaDBGridColumnType): TSkiaDBGridCellEditor;
    procedure RegisterEditor(ColumnType: TSkiaDBGridColumnType; Editor: TSkiaDBGridCellEditor);
  end;

  // Find and replace functionality
  TSkiaDBGridFindReplace = class
  private
    FGrid: TSkiaDBGridBase;
    FFindText: string;
    FReplaceText: string;
    FCaseSensitive: Boolean;
    FWholeWords: Boolean;
    FSearchColumns: TList<TSkiaDBGridColumn>;
    FCurrentPosition: TPoint;
    FFoundPositions: TList<TPoint>;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    function FindNext(const SearchText: string): Boolean;
    function FindPrevious: Boolean;
    function ReplaceNext(const SearchText, ReplaceText: string): Boolean;
    function ReplaceAll(const SearchText, ReplaceText: string): Integer;
    procedure ShowFindDialog;
    procedure ShowReplaceDialog;
    
    property FindText: string read FFindText write FFindText;
    property ReplaceText: string read FReplaceText write FReplaceText;
    property CaseSensitive: Boolean read FCaseSensitive write FCaseSensitive;
    property WholeWords: Boolean read FWholeWords write FWholeWords;
    property SearchColumns: TList<TSkiaDBGridColumn> read FSearchColumns;
  end;

  // Clipboard operations
  TSkiaDBGridClipboard = class
  private
    FGrid: TSkiaDBGridBase;
    FIncludeHeaders: Boolean;
    FSelectedOnly: Boolean;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    
    procedure Copy;
    procedure Cut;
    procedure Paste;
    function CanPaste: Boolean;
    procedure CopyToClipboard(IncludeHeaders: Boolean = True; SelectedOnly: Boolean = True);
    procedure PasteFromClipboard;
    
    property IncludeHeaders: Boolean read FIncludeHeaders write FIncludeHeaders;
    property SelectedOnly: Boolean read FSelectedOnly write FSelectedOnly;
  end;

  // Printing support
  TSkiaDBGridPrinter = class
  private
    FGrid: TSkiaDBGridBase;
    FTitle: string;
    FMargins: TRect;
    FHeaderFont: TFont;
    FDataFont: TFont;
    FShowGridLines: Boolean;
    FShowHeaders: Boolean;
    FFitToPage: Boolean;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure Print;
    procedure PrintPreview;
    procedure PrintSetup;
    
    property Title: string read FTitle write FTitle;
    property Margins: TRect read FMargins write FMargins;
    property HeaderFont: TFont read FHeaderFont write FHeaderFont;
    property DataFont: TFont read FDataFont write FDataFont;
    property ShowGridLines: Boolean read FShowGridLines write FShowGridLines;
    property ShowHeaders: Boolean read FShowHeaders write FShowHeaders;
    property FitToPage: Boolean read FFitToPage write FFitToPage;
  end;

  // Column auto-sizing
  TSkiaDBGridAutoSizer = class
  private
    FGrid: TSkiaDBGridBase;
    FSampleSize: Integer;
    FMinColumnWidth: Integer;
    FMaxColumnWidth: Integer;
    FPadding: Integer;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    
    procedure AutoSizeColumn(Column: TSkiaDBGridColumn);
    procedure AutoSizeAllColumns;
    procedure AutoSizeVisibleColumns;
    procedure FitColumnsToWidth;
    
    property SampleSize: Integer read FSampleSize write FSampleSize;
    property MinColumnWidth: Integer read FMinColumnWidth write FMinColumnWidth;
    property MaxColumnWidth: Integer read FMaxColumnWidth write FMaxColumnWidth;
    property Padding: Integer read FPadding write FPadding;
  end;

  // Data summary and statistics
  TSkiaDBGridSummary = class
  private
    FGrid: TSkiaDBGridBase;
    FSummaryRow: Boolean;
    FSummaryPosition: TVerticalAlignment;
    FSummaryFunctions: TDictionary<TSkiaDBGridColumn, string>;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure AddSummaryFunction(Column: TSkiaDBGridColumn; const Func: string);
    procedure RemoveSummaryFunction(Column: TSkiaDBGridColumn);
    function CalculateSummary(Column: TSkiaDBGridColumn): Variant;
    procedure UpdateSummaries;
    
    property SummaryRow: Boolean read FSummaryRow write FSummaryRow;
    property SummaryPosition: TVerticalAlignment read FSummaryPosition write FSummaryPosition;
  end;

  // Grouping functionality
  TSkiaDBGridGroup = class
  private
    FColumn: TSkiaDBGridColumn;
    FValue: Variant;
    FStartRow: Integer;
    FEndRow: Integer;
    FExpanded: Boolean;
    FLevel: Integer;
  public
    property Column: TSkiaDBGridColumn read FColumn write FColumn;
    property Value: Variant read FValue write FValue;
    property StartRow: Integer read FStartRow write FStartRow;
    property EndRow: Integer read FEndRow write FEndRow;
    property Expanded: Boolean read FExpanded write FExpanded;
    property Level: Integer read FLevel write FLevel;
  end;

  TSkiaDBGridGrouping = class
  private
    FGrid: TSkiaDBGridBase;
    FGroupColumns: TList<TSkiaDBGridColumn>;
    FGroups: TList<TSkiaDBGridGroup>;
    FShowGroupHeaders: Boolean;
    FGroupHeaderHeight: Integer;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure AddGroupColumn(Column: TSkiaDBGridColumn);
    procedure RemoveGroupColumn(Column: TSkiaDBGridColumn);
    procedure ClearGroupColumns;
    procedure BuildGroups;
    procedure ExpandGroup(Group: TSkiaDBGridGroup);
    procedure CollapseGroup(Group: TSkiaDBGridGroup);
    procedure ExpandAll;
    procedure CollapseAll;
    
    property GroupColumns: TList<TSkiaDBGridColumn> read FGroupColumns;
    property Groups: TList<TSkiaDBGridGroup> read FGroups;
    property ShowGroupHeaders: Boolean read FShowGroupHeaders write FShowGroupHeaders;
    property GroupHeaderHeight: Integer read FGroupHeaderHeight write FGroupHeaderHeight;
  end;

  // Enhanced grid with all features
  TSkiaDBGridEnhanced = class(TSkiaDBGridBase)
  private
    FEditorFactory: TSkiaDBGridEditorFactory;
    FCurrentEditor: TSkiaDBGridCellEditor;
    FFindReplace: TSkiaDBGridFindReplace;
    FClipboard: TSkiaDBGridClipboard;
    FPrinter: TSkiaDBGridPrinter;
    FAutoSizer: TSkiaDBGridAutoSizer;
    FSummary: TSkiaDBGridSummary;
    FGrouping: TSkiaDBGridGrouping;
    
    // Editing properties
    FAllowEdit: Boolean;
    FAllowInsert: Boolean;
    FAllowDelete: Boolean;
    FAutoEdit: Boolean;
    FConfirmDelete: Boolean;
    
    // Events
    FOnBeforeEdit: TNotifyEvent;
    FOnAfterEdit: TNotifyEvent;
    FOnBeforeInsert: TNotifyEvent;
    FOnAfterInsert: TNotifyEvent;
    FOnBeforeDelete: TNotifyEvent;
    FOnAfterDelete: TNotifyEvent;
    FOnValidateEdit: TNotifyEvent;
    
    procedure SetAllowEdit(const Value: Boolean);
    procedure StartEdit(Column: TSkiaDBGridColumn; Row: Integer);
    procedure EndEdit(Accept: Boolean);
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DblClick; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Editing methods
    procedure Edit;
    procedure Insert;
    procedure Delete;
    procedure Post;
    procedure Cancel;
    
    // Feature access
    property EditorFactory: TSkiaDBGridEditorFactory read FEditorFactory;
    property FindReplace: TSkiaDBGridFindReplace read FFindReplace;
    property Clipboard: TSkiaDBGridClipboard read FClipboard;
    property Printer: TSkiaDBGridPrinter read FPrinter;
    property AutoSizer: TSkiaDBGridAutoSizer read FAutoSizer;
    property Summary: TSkiaDBGridSummary read FSummary;
    property Grouping: TSkiaDBGridGrouping read FGrouping;
    
  published
    // Editing properties
    property AllowEdit: Boolean read FAllowEdit write SetAllowEdit default True;
    property AllowInsert: Boolean read FAllowInsert write FAllowInsert default True;
    property AllowDelete: Boolean read FAllowDelete write FAllowDelete default True;
    property AutoEdit: Boolean read FAutoEdit write FAutoEdit default False;
    property ConfirmDelete: Boolean read FConfirmDelete write FConfirmDelete default True;
    
    // Events
    property OnBeforeEdit: TNotifyEvent read FOnBeforeEdit write FOnBeforeEdit;
    property OnAfterEdit: TNotifyEvent read FOnAfterEdit write FOnAfterEdit;
    property OnBeforeInsert: TNotifyEvent read FOnBeforeInsert write FOnBeforeInsert;
    property OnAfterInsert: TNotifyEvent read FOnAfterInsert write FOnAfterInsert;
    property OnBeforeDelete: TNotifyEvent read FOnBeforeDelete write FOnBeforeDelete;
    property OnAfterDelete: TNotifyEvent read FOnAfterDelete write FOnAfterDelete;
    property OnValidateEdit: TNotifyEvent read FOnValidateEdit write FOnValidateEdit;
  end;

implementation

uses
  {$IFDEF MSWINDOWS}
  Windows, Printers, Clipbrd,
  {$ENDIF}
  Dialogs, StdCtrls, ComCtrls, Math;

{ TSkiaDBGridCellEditor }

constructor TSkiaDBGridCellEditor.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FActive := False;
  FModified := False;
end;

destructor TSkiaDBGridCellEditor.Destroy;
begin
  if FActive then
    Hide;
  inherited Destroy;
end;

procedure TSkiaDBGridCellEditor.ApplyEdit;
var
  Field: TField;
  Value: Variant;
begin
  if not FActive or not FModified then
    Exit;
    
  if Validate then
  begin
    Field := FColumn.GetField;
    if Assigned(Field) and not Field.ReadOnly then
    begin
      Value := GetValue;
      if not Field.DataSet.State in dsEditModes then
        Field.DataSet.Edit;
      Field.Value := Value;
    end;
    FModified := False;
  end;
end;

procedure TSkiaDBGridCellEditor.CancelEdit;
begin
  if FActive then
  begin
    FModified := False;
    Hide;
  end;
end;

function TSkiaDBGridCellEditor.DoValidate: Boolean;
begin
  Result := True; // Default implementation
end;

function TSkiaDBGridCellEditor.GetValue: Variant;
begin
  if FActive then
    Result := DoGetValue
  else
    Result := Null;
end;

procedure TSkiaDBGridCellEditor.Hide;
begin
  if FActive then
  begin
    DoHide;
    FActive := False;
  end;
end;

procedure TSkiaDBGridCellEditor.SetBounds(const Rect: TRect);
begin
  if FActive then
    DoSetBounds(Rect);
end;

procedure TSkiaDBGridCellEditor.SetValue(const Value: Variant);
begin
  if FActive then
  begin
    DoSetValue(Value);
    FModified := False;
  end;
end;

procedure TSkiaDBGridCellEditor.Show(Column: TSkiaDBGridColumn; Row: Integer; const Rect: TRect);
var
  Field: TField;
begin
  FColumn := Column;
  FRow := Row;
  FModified := False;
  
  DoShow;
  DoSetBounds(Rect);
  
  // Set initial value from field
  Field := Column.GetField;
  if Assigned(Field) then
    DoSetValue(Field.Value)
  else
    DoSetValue(Null);
    
  FActive := True;
end;

function TSkiaDBGridCellEditor.Validate: Boolean;
begin
  Result := DoValidate;
end;

{ TSkiaDBGridTextEditor }

constructor TSkiaDBGridTextEditor.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create(AGrid);
  FEdit := TEdit.Create(nil);
  FEdit.Visible := False;
  FEdit.Parent := FGrid;
  FEdit.OnKeyDown := EditKeyDown;
  FEdit.OnExit := EditExit;
end;

destructor TSkiaDBGridTextEditor.Destroy;
begin
  FEdit.Free;
  inherited Destroy;
end;

function TSkiaDBGridTextEditor.DoGetValue: Variant;
begin
  Result := FEdit.Text;
end;

procedure TSkiaDBGridTextEditor.DoHide;
begin
  FEdit.Visible := False;
end;

procedure TSkiaDBGridTextEditor.DoSetBounds(const Rect: TRect);
begin
  FEdit.BoundsRect := Rect;
end;

procedure TSkiaDBGridTextEditor.DoSetValue(const Value: Variant);
begin
  if VarIsNull(Value) then
    FEdit.Text := ''
  else
    FEdit.Text := VarToStr(Value);
end;

procedure TSkiaDBGridTextEditor.DoShow;
begin
  FEdit.Visible := True;
  FEdit.SetFocus;
end;

procedure TSkiaDBGridTextEditor.EditExit(Sender: TObject);
begin
  ApplyEdit;
end;

procedure TSkiaDBGridTextEditor.EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN:
      begin
        ApplyEdit;
        Hide;
        Key := 0;
      end;
    VK_ESCAPE:
      begin
        CancelEdit;
        Key := 0;
      end;
  else
    FModified := True;
  end;
end;

{ TSkiaDBGridComboEditor }

constructor TSkiaDBGridComboEditor.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create(AGrid);
  FCombo := TComboBox.Create(nil);
  FCombo.Visible := False;
  FCombo.Parent := FGrid;
  FCombo.OnChange := ComboChange;
  FCombo.OnKeyDown := ComboKeyDown;
  FItems := TStringList.Create;
end;

destructor TSkiaDBGridComboEditor.Destroy;
begin
  FItems.Free;
  FCombo.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridComboEditor.ComboChange(Sender: TObject);
begin
  FModified := True;
end;

procedure TSkiaDBGridComboEditor.ComboKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN:
      begin
        ApplyEdit;
        Hide;
        Key := 0;
      end;
    VK_ESCAPE:
      begin
        CancelEdit;
        Key := 0;
      end;
  end;
end;

function TSkiaDBGridComboEditor.DoGetValue: Variant;
begin
  Result := FCombo.Text;
end;

procedure TSkiaDBGridComboEditor.DoHide;
begin
  FCombo.Visible := False;
end;

procedure TSkiaDBGridComboEditor.DoSetBounds(const Rect: TRect);
begin
  FCombo.BoundsRect := Rect;
end;

procedure TSkiaDBGridComboEditor.DoSetValue(const Value: Variant);
begin
  FCombo.Items.Assign(FItems);
  if VarIsNull(Value) then
    FCombo.ItemIndex := -1
  else
    FCombo.Text := VarToStr(Value);
end;

procedure TSkiaDBGridComboEditor.DoShow;
begin
  FCombo.Visible := True;
  FCombo.SetFocus;
end;

{ TSkiaDBGridDateEditor }

constructor TSkiaDBGridDateEditor.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create(AGrid);
  FDatePicker := TDateTimePicker.Create(nil);
  FDatePicker.Visible := False;
  FDatePicker.Parent := FGrid;
  FDatePicker.OnChange := DatePickerChange;
  FDatePicker.OnKeyDown := DatePickerKeyDown;
end;

destructor TSkiaDBGridDateEditor.Destroy;
begin
  FDatePicker.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridDateEditor.DatePickerChange(Sender: TObject);
begin
  FModified := True;
end;

procedure TSkiaDBGridDateEditor.DatePickerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_RETURN:
      begin
        ApplyEdit;
        Hide;
        Key := 0;
      end;
    VK_ESCAPE:
      begin
        CancelEdit;
        Key := 0;
      end;
  end;
end;

function TSkiaDBGridDateEditor.DoGetValue: Variant;
begin
  Result := FDatePicker.Date;
end;

procedure TSkiaDBGridDateEditor.DoHide;
begin
  FDatePicker.Visible := False;
end;

procedure TSkiaDBGridDateEditor.DoSetBounds(const Rect: TRect);
begin
  FDatePicker.BoundsRect := Rect;
end;

procedure TSkiaDBGridDateEditor.DoSetValue(const Value: Variant);
begin
  if VarIsNull(Value) then
    FDatePicker.Date := Now
  else
    FDatePicker.Date := VarToDateTime(Value);
end;

procedure TSkiaDBGridDateEditor.DoShow;
begin
  FDatePicker.Visible := True;
  FDatePicker.SetFocus;
end;

{ TSkiaDBGridCheckEditor }

constructor TSkiaDBGridCheckEditor.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create(AGrid);
  FCheckBox := TCheckBox.Create(nil);
  FCheckBox.Visible := False;
  FCheckBox.Parent := FGrid;
  FCheckBox.OnClick := CheckBoxClick;
  FCheckBox.OnKeyDown := CheckBoxKeyDown;
end;

destructor TSkiaDBGridCheckEditor.Destroy;
begin
  FCheckBox.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridCheckEditor.CheckBoxClick(Sender: TObject);
begin
  FModified := True;
  ApplyEdit; // Auto-apply for checkboxes
end;

procedure TSkiaDBGridCheckEditor.CheckBoxKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_SPACE:
      begin
        FCheckBox.Checked := not FCheckBox.Checked;
        CheckBoxClick(Sender);
        Key := 0;
      end;
    VK_ESCAPE:
      begin
        CancelEdit;
        Key := 0;
      end;
  end;
end;

function TSkiaDBGridCheckEditor.DoGetValue: Variant;
begin
  Result := FCheckBox.Checked;
end;

procedure TSkiaDBGridCheckEditor.DoHide;
begin
  FCheckBox.Visible := False;
end;

procedure TSkiaDBGridCheckEditor.DoSetBounds(const Rect: TRect);
begin
  FCheckBox.BoundsRect := Rect;
end;

procedure TSkiaDBGridCheckEditor.DoSetValue(const Value: Variant);
begin
  if VarIsNull(Value) then
    FCheckBox.Checked := False
  else
    FCheckBox.Checked := VarToBool(Value);
end;

procedure TSkiaDBGridCheckEditor.DoShow;
begin
  FCheckBox.Visible := True;
  FCheckBox.SetFocus;
end;

{ TSkiaDBGridEditorFactory }

constructor TSkiaDBGridEditorFactory.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FEditors := TDictionary<TSkiaDBGridColumnType, TSkiaDBGridCellEditor>.Create;
  
  // Register default editors
  RegisterEditor(ctText, TSkiaDBGridTextEditor.Create(AGrid));
  RegisterEditor(ctNumber, TSkiaDBGridTextEditor.Create(AGrid));
  RegisterEditor(ctDate, TSkiaDBGridDateEditor.Create(AGrid));
  RegisterEditor(ctBoolean, TSkiaDBGridCheckEditor.Create(AGrid));
  RegisterEditor(ctMemo, TSkiaDBGridTextEditor.Create(AGrid));
end;

destructor TSkiaDBGridEditorFactory.Destroy;
var
  Editor: TSkiaDBGridCellEditor;
begin
  for Editor in FEditors.Values do
    Editor.Free;
  FEditors.Free;
  inherited Destroy;
end;

function TSkiaDBGridEditorFactory.GetEditor(ColumnType: TSkiaDBGridColumnType): TSkiaDBGridCellEditor;
begin
  if not FEditors.TryGetValue(ColumnType, Result) then
    Result := FEditors[ctText]; // Default to text editor
end;

procedure TSkiaDBGridEditorFactory.RegisterEditor(ColumnType: TSkiaDBGridColumnType; Editor: TSkiaDBGridCellEditor);
begin
  FEditors.AddOrSetValue(ColumnType, Editor);
end;

{ TSkiaDBGridFindReplace }

constructor TSkiaDBGridFindReplace.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FSearchColumns := TList<TSkiaDBGridColumn>.Create;
  FFoundPositions := TList<TPoint>.Create;
  FCurrentPosition := Point(-1, -1);
end;

destructor TSkiaDBGridFindReplace.Destroy;
begin
  FFoundPositions.Free;
  FSearchColumns.Free;
  inherited Destroy;
end;

function TSkiaDBGridFindReplace.FindNext(const SearchText: string): Boolean;
var
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Field: TField;
  FieldText: string;
  StartRow, StartCol: Integer;
  Bookmark: TBookmark;
begin
  Result := False;
  FFindText := SearchText;
  
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active or (SearchText = '') then
    Exit;
    
  // If no search columns specified, search all visible text columns
  if FSearchColumns.Count = 0 then
  begin
    for I := 0 to FGrid.Columns.Count - 1 do
      if FGrid.Columns[I].Visible and (FGrid.Columns[I].ColumnType = ctText) then
        FSearchColumns.Add(FGrid.Columns[I]);
  end;
  
  Bookmark := FGrid.DataSource.DataSet.GetBookmark;
  try
    // Start search from current position
    StartRow := Max(0, FCurrentPosition.Y);
    StartCol := Max(0, FCurrentPosition.X + 1);
    
    FGrid.DataSource.DataSet.First;
    FGrid.DataSource.DataSet.MoveBy(StartRow);
    
    J := StartRow;
    while not FGrid.DataSource.DataSet.Eof do
    begin
      for I := StartCol to FSearchColumns.Count - 1 do
      begin
        Column := FSearchColumns[I];
        Field := Column.GetField;
        if Assigned(Field) then
        begin
          FieldText := Field.AsString;
          if not FCaseSensitive then
          begin
            FieldText := UpperCase(FieldText);
            SearchText := UpperCase(SearchText);
          end;
          
          if FWholeWords then
          begin
            if SameText(FieldText, SearchText) then
            begin
              FCurrentPosition := Point(I, J);
              Result := True;
              Exit;
            end;
          end
          else
          begin
            if Pos(SearchText, FieldText) > 0 then
            begin
              FCurrentPosition := Point(I, J);
              Result := True;
              Exit;
            end;
          end;
        end;
      end;
      
      StartCol := 0; // Reset column for next row
      FGrid.DataSource.DataSet.Next;
      Inc(J);
    end;
    
  finally
    if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
      FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
    FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
  end;
end;

function TSkiaDBGridFindReplace.FindPrevious: Boolean;
begin
  // TODO: Implement find previous
  Result := False;
end;

function TSkiaDBGridFindReplace.ReplaceAll(const SearchText, ReplaceText: string): Integer;
begin
  // TODO: Implement replace all
  Result := 0;
end;

function TSkiaDBGridFindReplace.ReplaceNext(const SearchText, ReplaceText: string): Boolean;
begin
  // TODO: Implement replace next
  Result := False;
end;

procedure TSkiaDBGridFindReplace.ShowFindDialog;
begin
  // TODO: Show find dialog
end;

procedure TSkiaDBGridFindReplace.ShowReplaceDialog;
begin
  // TODO: Show replace dialog
end;

{ TSkiaDBGridClipboard }

constructor TSkiaDBGridClipboard.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FIncludeHeaders := True;
  FSelectedOnly := True;
end;

function TSkiaDBGridClipboard.CanPaste: Boolean;
begin
  {$IFDEF MSWINDOWS}
  Result := Clipboard.HasFormat(CF_TEXT);
  {$ELSE}
  Result := False; // TODO: Implement for other platforms
  {$ENDIF}
end;

procedure TSkiaDBGridClipboard.Copy;
begin
  CopyToClipboard(FIncludeHeaders, FSelectedOnly);
end;

procedure TSkiaDBGridClipboard.CopyToClipboard(IncludeHeaders, SelectedOnly: Boolean);
var
  Text: string;
  Lines: TStringList;
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  Field: TField;
  Line: string;
  Bookmark: TBookmark;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  Lines := TStringList.Create;
  try
    Columns := FGrid.GetVisibleColumns;
    try
      // Add header if requested
      if IncludeHeaders then
      begin
        Line := '';
        for I := 0 to Columns.Count - 1 do
        begin
          if I > 0 then
            Line := Line + #9; // Tab separator
          Line := Line + Columns[I].Title;
        end;
        Lines.Add(Line);
      end;
      
      // Add data
      Bookmark := FGrid.DataSource.DataSet.GetBookmark;
      try
        FGrid.DataSource.DataSet.First;
        J := 0;
        while not FGrid.DataSource.DataSet.Eof do
        begin
          // Check if we should include this row
          if SelectedOnly and not FGrid.IsRowSelected(J) then
          begin
            FGrid.DataSource.DataSet.Next;
            Inc(J);
            Continue;
          end;
          
          Line := '';
          for I := 0 to Columns.Count - 1 do
          begin
            Column := Columns[I];
            Field := Column.GetField;
            
            if I > 0 then
              Line := Line + #9; // Tab separator
              
            if Assigned(Field) then
              Line := Line + Field.AsString;
          end;
          Lines.Add(Line);
          
          FGrid.DataSource.DataSet.Next;
          Inc(J);
        end;
        
      finally
        if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
          FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
        FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
      end;
      
    finally
      Columns.Free;
    end;
    
    Text := Lines.Text;
    
    {$IFDEF MSWINDOWS}
    Clipboard.AsText := Text;
    {$ENDIF}
    
  finally
    Lines.Free;
  end;
end;

procedure TSkiaDBGridClipboard.Cut;
begin
  Copy;
  // TODO: Implement cut (delete selected rows)
end;

procedure TSkiaDBGridClipboard.Paste;
begin
  PasteFromClipboard;
end;

procedure TSkiaDBGridClipboard.PasteFromClipboard;
begin
  // TODO: Implement paste from clipboard
end;

{ TSkiaDBGridPrinter }

constructor TSkiaDBGridPrinter.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FTitle := 'Data Grid Report';
  FMargins := Rect(50, 50, 50, 50); // Default margins in pixels
  FHeaderFont := TFont.Create;
  FDataFont := TFont.Create;
  FShowGridLines := True;
  FShowHeaders := True;
  FFitToPage := True;
end;

destructor TSkiaDBGridPrinter.Destroy;
begin
  FDataFont.Free;
  FHeaderFont.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridPrinter.Print;
begin
  // TODO: Implement printing
  ShowMessage('Print functionality not yet implemented');
end;

procedure TSkiaDBGridPrinter.PrintPreview;
begin
  // TODO: Implement print preview
  ShowMessage('Print preview not yet implemented');
end;

procedure TSkiaDBGridPrinter.PrintSetup;
begin
  // TODO: Show print setup dialog
  ShowMessage('Print setup not yet implemented');
end;

{ TSkiaDBGridAutoSizer }

constructor TSkiaDBGridAutoSizer.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FSampleSize := 100;
  FMinColumnWidth := 50;
  FMaxColumnWidth := 300;
  FPadding := 10;
end;

procedure TSkiaDBGridAutoSizer.AutoSizeAllColumns;
var
  I: Integer;
begin
  for I := 0 to FGrid.Columns.Count - 1 do
    AutoSizeColumn(FGrid.Columns[I]);
end;

procedure TSkiaDBGridAutoSizer.AutoSizeColumn(Column: TSkiaDBGridColumn);
var
  MaxWidth: Integer;
  TextWidth: Integer;
  Field: TField;
  Bookmark: TBookmark;
  SampleCount: Integer;
  RecCount: Integer;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active or not Column.Visible then
    Exit;
    
  Field := Column.GetField;
  if not Assigned(Field) then
    Exit;
    
  MaxWidth := FGrid.Canvas.TextWidth(Column.Title) + FPadding; // Header width
  
  Bookmark := FGrid.DataSource.DataSet.GetBookmark;
  try
    RecCount := FGrid.DataSource.DataSet.RecordCount;
    SampleCount := Min(RecCount, FSampleSize);
    
    FGrid.DataSource.DataSet.First;
    while not FGrid.DataSource.DataSet.Eof and (FGrid.DataSource.DataSet.RecNo <= SampleCount) do
    begin
      TextWidth := FGrid.Canvas.TextWidth(Field.AsString) + FPadding;
      if TextWidth > MaxWidth then
        MaxWidth := TextWidth;
      FGrid.DataSource.DataSet.Next;
    end;
    
  finally
    if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
      FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
    FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
  end;
  
  // Apply constraints
  if MaxWidth < FMinColumnWidth then
    MaxWidth := FMinColumnWidth
  else if MaxWidth > FMaxColumnWidth then
    MaxWidth := FMaxColumnWidth;
    
  Column.Width := MaxWidth;
end;

procedure TSkiaDBGridAutoSizer.AutoSizeVisibleColumns;
var
  I: Integer;
begin
  for I := 0 to FGrid.Columns.Count - 1 do
    if FGrid.Columns[I].Visible then
      AutoSizeColumn(FGrid.Columns[I]);
end;

procedure TSkiaDBGridAutoSizer.FitColumnsToWidth;
var
  I: Integer;
  TotalWidth: Integer;
  AvailableWidth: Integer;
  VisibleColumns: TList<TSkiaDBGridColumn>;
  NewWidth: Integer;
begin
  VisibleColumns := FGrid.GetVisibleColumns;
  try
    if VisibleColumns.Count = 0 then
      Exit;
      
    TotalWidth := 0;
    for I := 0 to VisibleColumns.Count - 1 do
      Inc(TotalWidth, VisibleColumns[I].Width);
      
    AvailableWidth := FGrid.ClientWidth;
    if AvailableWidth <= TotalWidth then
      Exit; // Already fits or too wide
      
    // Distribute extra width proportionally
    for I := 0 to VisibleColumns.Count - 1 do
    begin
      NewWidth := Round(VisibleColumns[I].Width * AvailableWidth / TotalWidth);
      if NewWidth < FMinColumnWidth then
        NewWidth := FMinColumnWidth;
      VisibleColumns[I].Width := NewWidth;
    end;
    
  finally
    VisibleColumns.Free;
  end;
end;

{ TSkiaDBGridSummary }

constructor TSkiaDBGridSummary.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FSummaryFunctions := TDictionary<TSkiaDBGridColumn, string>.Create;
  FSummaryRow := False;
  FSummaryPosition := taAlignBottom;
end;

destructor TSkiaDBGridSummary.Destroy;
begin
  FSummaryFunctions.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridSummary.AddSummaryFunction(Column: TSkiaDBGridColumn; const Func: string);
begin
  FSummaryFunctions.AddOrSetValue(Column, UpperCase(Func));
end;

function TSkiaDBGridSummary.CalculateSummary(Column: TSkiaDBGridColumn): Variant;
var
  Func: string;
  Field: TField;
  Sum: Double;
  Count: Integer;
  Min, Max: Variant;
  Bookmark: TBookmark;
begin
  Result := Null;
  
  if not FSummaryFunctions.TryGetValue(Column, Func) or
     not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  Field := Column.GetField;
  if not Assigned(Field) then
    Exit;
    
  Bookmark := FGrid.DataSource.DataSet.GetBookmark;
  try
    Sum := 0;
    Count := 0;
    Min := Null;
    Max := Null;
    
    FGrid.DataSource.DataSet.First;
    while not FGrid.DataSource.DataSet.Eof do
    begin
      if not Field.IsNull then
      begin
        Inc(Count);
        
        if Func = 'SUM' then
          Sum := Sum + Field.AsFloat
        else if Func = 'AVG' then
          Sum := Sum + Field.AsFloat
        else if Func = 'MIN' then
        begin
          if VarIsNull(Min) or (Field.Value < Min) then
            Min := Field.Value;
        end
        else if Func = 'MAX' then
        begin
          if VarIsNull(Max) or (Field.Value > Max) then
            Max := Field.Value;
        end;
      end;
      
      FGrid.DataSource.DataSet.Next;
    end;
    
    case Func of
      'COUNT': Result := Count;
      'SUM': Result := Sum;
      'AVG': if Count > 0 then Result := Sum / Count;
      'MIN': Result := Min;
      'MAX': Result := Max;
    end;
    
  finally
    if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
      FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
    FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
  end;
end;

procedure TSkiaDBGridSummary.RemoveSummaryFunction(Column: TSkiaDBGridColumn);
begin
  FSummaryFunctions.Remove(Column);
end;

procedure TSkiaDBGridSummary.UpdateSummaries;
begin
  if FSummaryRow then
    FGrid.Invalidate;
end;

{ TSkiaDBGridGrouping }

constructor TSkiaDBGridGrouping.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FGroupColumns := TList<TSkiaDBGridColumn>.Create;
  FGroups := TList<TSkiaDBGridGroup>.Create;
  FShowGroupHeaders := True;
  FGroupHeaderHeight := 20;
end;

destructor TSkiaDBGridGrouping.Destroy;
var
  I: Integer;
begin
  for I := 0 to FGroups.Count - 1 do
    FGroups[I].Free;
  FGroups.Free;
  FGroupColumns.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridGrouping.AddGroupColumn(Column: TSkiaDBGridColumn);
begin
  if FGroupColumns.IndexOf(Column) < 0 then
  begin
    FGroupColumns.Add(Column);
    BuildGroups;
  end;
end;

procedure TSkiaDBGridGrouping.BuildGroups;
begin
  // TODO: Implement group building
end;

procedure TSkiaDBGridGrouping.ClearGroupColumns;
begin
  FGroupColumns.Clear;
  BuildGroups;
end;

procedure TSkiaDBGridGrouping.CollapseAll;
var
  I: Integer;
begin
  for I := 0 to FGroups.Count - 1 do
    FGroups[I].Expanded := False;
  FGrid.Invalidate;
end;

procedure TSkiaDBGridGrouping.CollapseGroup(Group: TSkiaDBGridGroup);
begin
  if Assigned(Group) then
  begin
    Group.Expanded := False;
    FGrid.Invalidate;
  end;
end;

procedure TSkiaDBGridGrouping.ExpandAll;
var
  I: Integer;
begin
  for I := 0 to FGroups.Count - 1 do
    FGroups[I].Expanded := True;
  FGrid.Invalidate;
end;

procedure TSkiaDBGridGrouping.ExpandGroup(Group: TSkiaDBGridGroup);
begin
  if Assigned(Group) then
  begin
    Group.Expanded := True;
    FGrid.Invalidate;
  end;
end;

procedure TSkiaDBGridGrouping.RemoveGroupColumn(Column: TSkiaDBGridColumn);
begin
  FGroupColumns.Remove(Column);
  BuildGroups;
end;

{ TSkiaDBGridEnhanced }

constructor TSkiaDBGridEnhanced.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  FEditorFactory := TSkiaDBGridEditorFactory.Create(Self);
  FFindReplace := TSkiaDBGridFindReplace.Create(Self);
  FClipboard := TSkiaDBGridClipboard.Create(Self);
  FPrinter := TSkiaDBGridPrinter.Create(Self);
  FAutoSizer := TSkiaDBGridAutoSizer.Create(Self);
  FSummary := TSkiaDBGridSummary.Create(Self);
  FGrouping := TSkiaDBGridGrouping.Create(Self);
  
  FAllowEdit := True;
  FAllowInsert := True;
  FAllowDelete := True;
  FAutoEdit := False;
  FConfirmDelete := True;
end;

destructor TSkiaDBGridEnhanced.Destroy;
begin
  FGrouping.Free;
  FSummary.Free;
  FAutoSizer.Free;
  FPrinter.Free;
  FClipboard.Free;
  FFindReplace.Free;
  FEditorFactory.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridEnhanced.Cancel;
begin
  if Assigned(FCurrentEditor) then
    FCurrentEditor.CancelEdit;
end;

procedure TSkiaDBGridEnhanced.DblClick;
begin
  inherited DblClick;
  if FAutoEdit and FAllowEdit then
    Edit;
end;

procedure TSkiaDBGridEnhanced.Delete;
begin
  if not FAllowDelete or not Assigned(DataSource) or not Assigned(DataSource.DataSet) then
    Exit;
    
  if FConfirmDelete then
  begin
    if MessageDlg('Delete current record?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
  end;
  
  if Assigned(FOnBeforeDelete) then
    FOnBeforeDelete(Self);
    
  DataSource.DataSet.Delete;
  
  if Assigned(FOnAfterDelete) then
    FOnAfterDelete(Self);
end;

procedure TSkiaDBGridEnhanced.Edit;
var
  Column: TSkiaDBGridColumn;
  Rect: TRect;
begin
  if not FAllowEdit or not Assigned(DataSource) or not Assigned(DataSource.DataSet) then
    Exit;
    
  if CurrentCol >= 0 then
  begin
    Column := GetVisibleColumns[CurrentCol];
    if Assigned(Column) and not Column.ReadOnly then
    begin
      Rect := GetCellRect(CurrentCol, CurrentRow);
      StartEdit(Column, CurrentRow);
    end;
  end;
end;

procedure TSkiaDBGridEnhanced.EndEdit(Accept: Boolean);
begin
  if Assigned(FCurrentEditor) then
  begin
    if Accept then
      FCurrentEditor.ApplyEdit
    else
      FCurrentEditor.CancelEdit;
      
    FCurrentEditor.Hide;
    FCurrentEditor := nil;
    
    if Assigned(FOnAfterEdit) then
      FOnAfterEdit(Self);
  end;
end;

procedure TSkiaDBGridEnhanced.Insert;
begin
  if not FAllowInsert or not Assigned(DataSource) or not Assigned(DataSource.DataSet) then
    Exit;
    
  if Assigned(FOnBeforeInsert) then
    FOnBeforeInsert(Self);
    
  DataSource.DataSet.Insert;
  
  if Assigned(FOnAfterInsert) then
    FOnAfterInsert(Self);
end;

procedure TSkiaDBGridEnhanced.KeyDown(var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_F2: if FAllowEdit then Edit;
    VK_INSERT: if FAllowInsert then Insert;
    VK_DELETE: if FAllowDelete then Delete;
    VK_F3: FFindReplace.FindNext(FFindReplace.FindText);
    Ord('F'): if ssCtrl in Shift then FFindReplace.ShowFindDialog;
    Ord('H'): if ssCtrl in Shift then FFindReplace.ShowReplaceDialog;
    Ord('C'): if ssCtrl in Shift then FClipboard.Copy;
    Ord('X'): if ssCtrl in Shift then FClipboard.Cut;
    Ord('V'): if ssCtrl in Shift then FClipboard.Paste;
    Ord('P'): if ssCtrl in Shift then FPrinter.Print;
  end;
  
  inherited KeyDown(Key, Shift);
end;

procedure TSkiaDBGridEnhanced.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  
  if FAutoEdit and FAllowEdit and (Button = mbLeft) and 
     (Y > HeaderHeight) and not (ssDouble in Shift) then
  begin
    // Start edit on single click if AutoEdit is enabled
    Edit;
  end;
end;

procedure TSkiaDBGridEnhanced.Post;
begin
  if Assigned(DataSource) and Assigned(DataSource.DataSet) and 
     (DataSource.DataSet.State in dsEditModes) then
  begin
    if Assigned(FCurrentEditor) then
      FCurrentEditor.ApplyEdit;
    DataSource.DataSet.Post;
  end;
end;

procedure TSkiaDBGridEnhanced.SetAllowEdit(const Value: Boolean);
begin
  if FAllowEdit <> Value then
  begin
    FAllowEdit := Value;
    if not Value and Assigned(FCurrentEditor) then
      EndEdit(False);
  end;
end;

procedure TSkiaDBGridEnhanced.StartEdit(Column: TSkiaDBGridColumn; Row: Integer);
var
  Editor: TSkiaDBGridCellEditor;
  Rect: TRect;
begin
  if Assigned(FCurrentEditor) then
    EndEdit(True);
    
  if Assigned(FOnBeforeEdit) then
    FOnBeforeEdit(Self);
    
  Editor := FEditorFactory.GetEditor(Column.ColumnType);
  if Assigned(Editor) then
  begin
    Rect := GetCellRect(GetVisibleColumns.IndexOf(Column), Row);
    Editor.Show(Column, Row, Rect);
    FCurrentEditor := Editor;
  end;
end;

end.