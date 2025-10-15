unit SkiaDBGrid.Design.PropertyEditors;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, DesignIntf, DesignEditors, TypInfo, DB,
  SkiaDBGrid.Base;

type
  // Field name property editor with dropdown
  TSkiaDBGridFieldNamePropertyEditor = class(TStringProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
    procedure GetValues(Proc: TGetStrProc); override;
  end;

  // Column width property editor with validation
  TSkiaDBGridColumnWidthPropertyEditor = class(TIntegerProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
    procedure SetValue(const Value: string); override;
  end;

  // Color property editor for grid colors
  TSkiaDBGridColorPropertyEditor = class(TColorProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
  end;

  // Font property editor
  TSkiaDBGridFontPropertyEditor = class(TFontProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
  end;

  // Custom column type property editor
  TSkiaDBGridColumnTypePropertyEditor = class(TEnumProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
    function GetValue: string; override;
    procedure GetValues(Proc: TGetStrProc); override;
    procedure SetValue(const Value: string); override;
  end;

  // Alignment property editor
  TSkiaDBGridAlignmentPropertyEditor = class(TEnumProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
    function GetValue: string; override;
    procedure GetValues(Proc: TGetStrProc); override;
    procedure SetValue(const Value: string); override;
  end;

implementation

uses
  Graphics, Controls;

{ TSkiaDBGridFieldNamePropertyEditor }

function TSkiaDBGridFieldNamePropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paValueList, paSortList, paMultiSelect];
end;

procedure TSkiaDBGridFieldNamePropertyEditor.GetValues(Proc: TGetStrProc);
var
  Column: TSkiaDBGridColumn;
  Grid: TSkiaDBGridBase;
  DataSet: TDataSet;
  I: Integer;
begin
  Column := GetComponent(0) as TSkiaDBGridColumn;
  if Assigned(Column) then
  begin
    Grid := TSkiaDBGridColumns(Column.Collection).Grid;
    if Assigned(Grid) and Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) then
    begin
      DataSet := Grid.DataSource.DataSet;
      for I := 0 to DataSet.FieldCount - 1 do
        Proc(DataSet.Fields[I].FieldName);
    end;
  end;
end;

{ TSkiaDBGridColumnWidthPropertyEditor }

function TSkiaDBGridColumnWidthPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paMultiSelect];
end;

procedure TSkiaDBGridColumnWidthPropertyEditor.SetValue(const Value: string);
var
  IntValue: Integer;
  Column: TSkiaDBGridColumn;
begin
  IntValue := StrToIntDef(Value, 80);
  
  // Validate width constraints
  Column := GetComponent(0) as TSkiaDBGridColumn;
  if Assigned(Column) then
  begin
    if IntValue < Column.MinWidth then
      IntValue := Column.MinWidth
    else if IntValue > Column.MaxWidth then
      IntValue := Column.MaxWidth;
  end;
  
  inherited SetValue(IntToStr(IntValue));
end;

{ TSkiaDBGridColorPropertyEditor }

function TSkiaDBGridColorPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paMultiSelect, paDialog, paValueList, paRevertable];
end;

{ TSkiaDBGridFontPropertyEditor }

function TSkiaDBGridFontPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paMultiSelect, paSubProperties, paDialog, paReadOnly];
end;

{ TSkiaDBGridColumnTypePropertyEditor }

function TSkiaDBGridColumnTypePropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paMultiSelect, paValueList, paSortList, paRevertable];
end;

function TSkiaDBGridColumnTypePropertyEditor.GetValue: string;
begin
  case TSkiaDBGridColumnType(GetOrdValue) of
    ctText: Result := 'Text';
    ctNumber: Result := 'Number';
    ctDate: Result := 'Date';
    ctBoolean: Result := 'Boolean';
    ctMemo: Result := 'Memo';
    ctImage: Result := 'Image';
  else
    Result := 'Text';
  end;
end;

procedure TSkiaDBGridColumnTypePropertyEditor.GetValues(Proc: TGetStrProc);
begin
  Proc('Text');
  Proc('Number');
  Proc('Date');
  Proc('Boolean');
  Proc('Memo');
  Proc('Image');
end;

procedure TSkiaDBGridColumnTypePropertyEditor.SetValue(const Value: string);
var
  ColumnType: TSkiaDBGridColumnType;
begin
  if SameText(Value, 'Text') then
    ColumnType := ctText
  else if SameText(Value, 'Number') then
    ColumnType := ctNumber
  else if SameText(Value, 'Date') then
    ColumnType := ctDate
  else if SameText(Value, 'Boolean') then
    ColumnType := ctBoolean
  else if SameText(Value, 'Memo') then
    ColumnType := ctMemo
  else if SameText(Value, 'Image') then
    ColumnType := ctImage
  else
    ColumnType := ctText;
    
  SetOrdValue(Ord(ColumnType));
end;

{ TSkiaDBGridAlignmentPropertyEditor }

function TSkiaDBGridAlignmentPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paMultiSelect, paValueList, paSortList, paRevertable];
end;

function TSkiaDBGridAlignmentPropertyEditor.GetValue: string;
begin
  case TAlignment(GetOrdValue) of
    taLeftJustify: Result := 'Left';
    taRightJustify: Result := 'Right';
    taCenter: Result := 'Center';
  else
    Result := 'Left';
  end;
end;

procedure TSkiaDBGridAlignmentPropertyEditor.GetValues(Proc: TGetStrProc);
begin
  Proc('Left');
  Proc('Right');
  Proc('Center');
end;

procedure TSkiaDBGridAlignmentPropertyEditor.SetValue(const Value: string);
var
  Alignment: TAlignment;
begin
  if SameText(Value, 'Left') then
    Alignment := taLeftJustify
  else if SameText(Value, 'Right') then
    Alignment := taRightJustify
  else if SameText(Value, 'Center') then
    Alignment := taCenter
  else
    Alignment := taLeftJustify;
    
  SetOrdValue(Ord(Alignment));
end;

end.