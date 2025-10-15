unit SkiaDBGrid.Design.Editors;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, ComCtrls, Buttons,
  Graphics, DB, DesignIntf, DesignEditors,
  SkiaDBGrid.Base;

type
  // Column editor form
  TSkiaDBGridColumnEditorForm = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    ColumnsList: TListView;
    PropertyPanel: TPanel;
    
    // Buttons
    AddBtn: TButton;
    DeleteBtn: TButton;
    MoveUpBtn: TButton;
    MoveDownBtn: TButton;
    AddAllBtn: TButton;
    ClearAllBtn: TButton;
    OKBtn: TButton;
    CancelBtn: TButton;
    
    // Property editors
    FieldNameEdit: TEdit;
    TitleEdit: TEdit;
    WidthEdit: TEdit;
    VisibleCheck: TCheckBox;
    ReadOnlyCheck: TCheckBox;
    ColumnTypeCombo: TComboBox;
    AlignmentCombo: TComboBox;
    
    // Labels
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure AddBtnClick(Sender: TObject);
    procedure DeleteBtnClick(Sender: TObject);
    procedure MoveUpBtnClick(Sender: TObject);
    procedure MoveDownBtnClick(Sender: TObject);
    procedure AddAllBtnClick(Sender: TObject);
    procedure ClearAllBtnClick(Sender: TObject);
    procedure ColumnsListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure PropertyChange(Sender: TObject);
    procedure OKBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
  private
    FColumns: TSkiaDBGridColumns;
    FGrid: TSkiaDBGridBase;
    FUpdating: Boolean;
    procedure UpdateColumnsList;
    procedure UpdateProperties;
    procedure ApplyProperties;
    function GetSelectedColumn: TSkiaDBGridColumn;
  public
    property Columns: TSkiaDBGridColumns read FColumns write FColumns;
    property Grid: TSkiaDBGridBase read FGrid write FGrid;
  end;

  // Field selection dialog
  TSkiaDBGridFieldSelectionForm = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    FieldsList: TCheckListBox;
    SelectAllBtn: TButton;
    SelectNoneBtn: TButton;
    OKBtn: TButton;
    CancelBtn: TButton;
    Label1: TLabel;
    
    procedure FormCreate(Sender: TObject);
    procedure SelectAllBtnClick(Sender: TObject);
    procedure SelectNoneBtnClick(Sender: TObject);
    procedure OKBtnClick(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
  private
    FDataSet: TDataSet;
  public
    property DataSet: TDataSet read FDataSet write FDataSet;
    function GetSelectedFields: TStringList;
  end;

function EditSkiaDBGridColumns(AColumns: TSkiaDBGridColumns; AGrid: TSkiaDBGridBase): Boolean;
function SelectDataSetFields(ADataSet: TDataSet): TStringList;

implementation

uses
  Dialogs, TypInfo;

{$R *.dfm}

function EditSkiaDBGridColumns(AColumns: TSkiaDBGridColumns; AGrid: TSkiaDBGridBase): Boolean;
var
  Form: TSkiaDBGridColumnEditorForm;
begin
  Result := False;
  Form := TSkiaDBGridColumnEditorForm.Create(nil);
  try
    Form.Columns := AColumns;
    Form.Grid := AGrid;
    Form.UpdateColumnsList;
    Result := Form.ShowModal = mrOK;
  finally
    Form.Free;
  end;
end;

function SelectDataSetFields(ADataSet: TDataSet): TStringList;
var
  Form: TSkiaDBGridFieldSelectionForm;
begin
  Result := nil;
  Form := TSkiaDBGridFieldSelectionForm.Create(nil);
  try
    Form.DataSet := ADataSet;
    if Form.ShowModal = mrOK then
      Result := Form.GetSelectedFields;
  finally
    Form.Free;
  end;
end;

{ TSkiaDBGridColumnEditorForm }

procedure TSkiaDBGridColumnEditorForm.AddAllBtnClick(Sender: TObject);
var
  Fields: TStringList;
  I: Integer;
  Column: TSkiaDBGridColumn;
  Field: TField;
begin
  if not Assigned(FGrid) or not Assigned(FGrid.DataSource) or 
     not Assigned(FGrid.DataSource.DataSet) then
  begin
    ShowMessage('No DataSet available');
    Exit;
  end;
  
  Fields := SelectDataSetFields(FGrid.DataSource.DataSet);
  if Assigned(Fields) then
  try
    for I := 0 to Fields.Count - 1 do
    begin
      Field := FGrid.DataSource.DataSet.FindField(Fields[I]);
      if Assigned(Field) then
      begin
        Column := FColumns.Add;
        Column.FieldName := Field.FieldName;
        Column.Title := Field.DisplayLabel;
        Column.Width := Max(Field.DisplayWidth * 8, 80);
        Column.ReadOnly := Field.ReadOnly;
        Column.Visible := Field.Visible;
        
        // Set column type and alignment based on field type
        case Field.DataType of
          ftSmallint, ftInteger, ftWord, ftFloat, ftCurrency, ftBCD,
          ftFMTBcd, ftAutoInc, ftLargeint, ftSingle, ftExtended:
            begin
              Column.ColumnType := ctNumber;
              Column.Alignment := taRightJustify;
            end;
          ftDate, ftTime, ftDateTime, ftTimeStamp:
            Column.ColumnType := ctDate;
          ftBoolean:
            begin
              Column.ColumnType := ctBoolean;
              Column.Alignment := taCenter;
            end;
          ftMemo, ftFmtMemo, ftWideMemo:
            Column.ColumnType := ctMemo;
          ftBlob, ftGraphic:
            Column.ColumnType := ctImage;
        else
          Column.ColumnType := ctText;
        end;
      end;
    end;
    UpdateColumnsList;
  finally
    Fields.Free;
  end;
end;

procedure TSkiaDBGridColumnEditorForm.AddBtnClick(Sender: TObject);
var
  Column: TSkiaDBGridColumn;
  Item: TListItem;
begin
  Column := FColumns.Add;
  Column.Title := 'Column' + IntToStr(Column.Index + 1);
  
  Item := ColumnsList.Items.Add;
  Item.Caption := Column.Title;
  Item.SubItems.Add(Column.FieldName);
  Item.SubItems.Add(IntToStr(Column.Width));
  Item.SubItems.Add(BoolToStr(Column.Visible, True));
  Item.Data := Column;
  
  Item.Selected := True;
  UpdateProperties;
end;

procedure TSkiaDBGridColumnEditorForm.ApplyProperties;
var
  Column: TSkiaDBGridColumn;
begin
  Column := GetSelectedColumn;
  if not Assigned(Column) or FUpdating then
    Exit;
    
  Column.FieldName := FieldNameEdit.Text;
  Column.Title := TitleEdit.Text;
  Column.Width := StrToIntDef(WidthEdit.Text, 80);
  Column.Visible := VisibleCheck.Checked;
  Column.ReadOnly := ReadOnlyCheck.Checked;
  Column.ColumnType := TSkiaDBGridColumnType(ColumnTypeCombo.ItemIndex);
  Column.Alignment := TAlignment(AlignmentCombo.ItemIndex);
  
  // Update list item
  if Assigned(ColumnsList.Selected) then
  begin
    ColumnsList.Selected.Caption := Column.Title;
    ColumnsList.Selected.SubItems[0] := Column.FieldName;
    ColumnsList.Selected.SubItems[1] := IntToStr(Column.Width);
    ColumnsList.Selected.SubItems[2] := BoolToStr(Column.Visible, True);
  end;
end;

procedure TSkiaDBGridColumnEditorForm.CancelBtnClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TSkiaDBGridColumnEditorForm.ClearAllBtnClick(Sender: TObject);
begin
  if MessageDlg('Delete all columns?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FColumns.Clear;
    UpdateColumnsList;
  end;
end;

procedure TSkiaDBGridColumnEditorForm.ColumnsListSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  if Selected then
    UpdateProperties;
end;

procedure TSkiaDBGridColumnEditorForm.DeleteBtnClick(Sender: TObject);
var
  Column: TSkiaDBGridColumn;
  Index: Integer;
begin
  Column := GetSelectedColumn;
  if Assigned(Column) then
  begin
    Index := Column.Index;
    Column.Free;
    UpdateColumnsList;
    
    // Select next item
    if Index < ColumnsList.Items.Count then
      ColumnsList.Items[Index].Selected := True
    else if ColumnsList.Items.Count > 0 then
      ColumnsList.Items[ColumnsList.Items.Count - 1].Selected := True;
  end;
end;

procedure TSkiaDBGridColumnEditorForm.FormCreate(Sender: TObject);
begin
  // Initialize column type combo
  ColumnTypeCombo.Items.Clear;
  ColumnTypeCombo.Items.Add('Text');
  ColumnTypeCombo.Items.Add('Number');
  ColumnTypeCombo.Items.Add('Date');
  ColumnTypeCombo.Items.Add('Boolean');
  ColumnTypeCombo.Items.Add('Memo');
  ColumnTypeCombo.Items.Add('Image');
  
  // Initialize alignment combo
  AlignmentCombo.Items.Clear;
  AlignmentCombo.Items.Add('Left');
  AlignmentCombo.Items.Add('Right');
  AlignmentCombo.Items.Add('Center');
  
  // Setup list view
  ColumnsList.ViewStyle := vsReport;
  ColumnsList.Columns.Clear;
  ColumnsList.Columns.Add.Caption := 'Title';
  ColumnsList.Columns.Add.Caption := 'Field Name';
  ColumnsList.Columns.Add.Caption := 'Width';
  ColumnsList.Columns.Add.Caption := 'Visible';
  
  // Set column widths
  ColumnsList.Columns[0].Width := 120;
  ColumnsList.Columns[1].Width := 120;
  ColumnsList.Columns[2].Width := 60;
  ColumnsList.Columns[3].Width := 60;
  
  FUpdating := False;
end;

procedure TSkiaDBGridColumnEditorForm.FormDestroy(Sender: TObject);
begin
  // Cleanup
end;

function TSkiaDBGridColumnEditorForm.GetSelectedColumn: TSkiaDBGridColumn;
begin
  Result := nil;
  if Assigned(ColumnsList.Selected) then
    Result := TSkiaDBGridColumn(ColumnsList.Selected.Data);
end;

procedure TSkiaDBGridColumnEditorForm.MoveDownBtnClick(Sender: TObject);
var
  Column: TSkiaDBGridColumn;
  Index: Integer;
begin
  Column := GetSelectedColumn;
  if Assigned(Column) and (Column.Index < FColumns.Count - 1) then
  begin
    Index := Column.Index;
    Column.Index := Index + 1;
    UpdateColumnsList;
    ColumnsList.Items[Index + 1].Selected := True;
  end;
end;

procedure TSkiaDBGridColumnEditorForm.MoveUpBtnClick(Sender: TObject);
var
  Column: TSkiaDBGridColumn;
  Index: Integer;
begin
  Column := GetSelectedColumn;
  if Assigned(Column) and (Column.Index > 0) then
  begin
    Index := Column.Index;
    Column.Index := Index - 1;
    UpdateColumnsList;
    ColumnsList.Items[Index - 1].Selected := True;
  end;
end;

procedure TSkiaDBGridColumnEditorForm.OKBtnClick(Sender: TObject);
begin
  ApplyProperties;
  ModalResult := mrOK;
end;

procedure TSkiaDBGridColumnEditorForm.PropertyChange(Sender: TObject);
begin
  ApplyProperties;
end;

procedure TSkiaDBGridColumnEditorForm.UpdateColumnsList;
var
  I: Integer;
  Column: TSkiaDBGridColumn;
  Item: TListItem;
begin
  ColumnsList.Items.Clear;
  
  for I := 0 to FColumns.Count - 1 do
  begin
    Column := FColumns[I];
    Item := ColumnsList.Items.Add;
    Item.Caption := Column.Title;
    Item.SubItems.Add(Column.FieldName);
    Item.SubItems.Add(IntToStr(Column.Width));
    Item.SubItems.Add(BoolToStr(Column.Visible, True));
    Item.Data := Column;
  end;
  
  // Update button states
  DeleteBtn.Enabled := ColumnsList.Items.Count > 0;
  MoveUpBtn.Enabled := False;
  MoveDownBtn.Enabled := False;
  
  if ColumnsList.Items.Count > 0 then
    ColumnsList.Items[0].Selected := True;
end;

procedure TSkiaDBGridColumnEditorForm.UpdateProperties;
var
  Column: TSkiaDBGridColumn;
begin
  Column := GetSelectedColumn;
  
  FUpdating := True;
  try
    if Assigned(Column) then
    begin
      FieldNameEdit.Text := Column.FieldName;
      TitleEdit.Text := Column.Title;
      WidthEdit.Text := IntToStr(Column.Width);
      VisibleCheck.Checked := Column.Visible;
      ReadOnlyCheck.Checked := Column.ReadOnly;
      ColumnTypeCombo.ItemIndex := Ord(Column.ColumnType);
      AlignmentCombo.ItemIndex := Ord(Column.Alignment);
      
      // Update button states
      MoveUpBtn.Enabled := Column.Index > 0;
      MoveDownBtn.Enabled := Column.Index < FColumns.Count - 1;
      
      PropertyPanel.Enabled := True;
    end
    else
    begin
      FieldNameEdit.Text := '';
      TitleEdit.Text := '';
      WidthEdit.Text := '';
      VisibleCheck.Checked := False;
      ReadOnlyCheck.Checked := False;
      ColumnTypeCombo.ItemIndex := -1;
      AlignmentCombo.ItemIndex := -1;
      
      PropertyPanel.Enabled := False;
    end;
  finally
    FUpdating := False;
  end;
end;

{ TSkiaDBGridFieldSelectionForm }

procedure TSkiaDBGridFieldSelectionForm.CancelBtnClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TSkiaDBGridFieldSelectionForm.FormCreate(Sender: TObject);
begin
  // Setup form
end;

function TSkiaDBGridFieldSelectionForm.GetSelectedFields: TStringList;
var
  I: Integer;
begin
  Result := TStringList.Create;
  for I := 0 to FieldsList.Items.Count - 1 do
    if FieldsList.Checked[I] then
      Result.Add(FieldsList.Items[I]);
end;

procedure TSkiaDBGridFieldSelectionForm.OKBtnClick(Sender: TObject);
begin
  ModalResult := mrOK;
end;

procedure TSkiaDBGridFieldSelectionForm.SelectAllBtnClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to FieldsList.Items.Count - 1 do
    FieldsList.Checked[I] := True;
end;

procedure TSkiaDBGridFieldSelectionForm.SelectNoneBtnClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to FieldsList.Items.Count - 1 do
    FieldsList.Checked[I] := False;
end;

end.