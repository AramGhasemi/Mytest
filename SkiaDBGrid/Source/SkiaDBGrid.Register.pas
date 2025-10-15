unit SkiaDBGrid.Register;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, DesignIntf, DesignEditors, ComponentDesigner,
  {$IFDEF VCL}
  SkiaDBGrid.VCL,
  {$ENDIF}
  {$IFDEF FMX}
  SkiaDBGrid.FMX,
  {$ENDIF}
  SkiaDBGrid.Base, SkiaDBGrid.Features;

type
  // Column collection editor
  TSkiaDBGridColumnsEditor = class(TCollectionEditor)
  protected
    function GetColumnClass: TCollectionItemClass; override;
  public
    function GetVerbCount: Integer; override;
    function GetVerb(Index: Integer): string; override;
    procedure ExecuteVerb(Index: Integer); override;
  end;

  // Column property editor
  TSkiaDBGridColumnPropertyEditor = class(TClassProperty)
  public
    procedure Edit; override;
    function GetAttributes: TPropertyAttributes; override;
    function GetValue: string; override;
  end;

  // DataSource property editor
  TSkiaDBGridDataSourcePropertyEditor = class(TComponentProperty)
  public
    procedure GetValues(Proc: TGetStrProc); override;
  end;

  // Component editor for the grid
  TSkiaDBGridComponentEditor = class(TDefaultEditor)
  public
    function GetVerbCount: Integer; override;
    function GetVerb(Index: Integer): string; override;
    procedure ExecuteVerb(Index: Integer); override;
    procedure Edit; override;
  end;

procedure Register;

implementation

uses
  {$IFDEF VCL}
  Forms, Dialogs, Controls, DB, DBCtrls,
  {$ENDIF}
  {$IFDEF FMX}
  FMX.Forms, FMX.Dialogs, FMX.Controls, Data.DB,
  {$ENDIF}
  TypInfo, Variants;

procedure Register;
begin
  {$IFDEF VCL}
  RegisterComponents('Skia DBGrid', [TSkiaDBGridVCL, TSkiaDBGridEnhanced]);
  RegisterComponentEditor(TSkiaDBGridVCL, TSkiaDBGridComponentEditor);
  RegisterComponentEditor(TSkiaDBGridEnhanced, TSkiaDBGridComponentEditor);
  RegisterPropertyEditor(TypeInfo(TSkiaDBGridColumns), TSkiaDBGridVCL, 'Columns', TSkiaDBGridColumnsEditor);
  RegisterPropertyEditor(TypeInfo(TDataSource), TSkiaDBGridVCL, 'DataSource', TSkiaDBGridDataSourcePropertyEditor);
  {$ENDIF}
  
  {$IFDEF FMX}
  RegisterComponents('Skia DBGrid', [TSkiaDBGridFMX]);
  RegisterComponentEditor(TSkiaDBGridFMX, TSkiaDBGridComponentEditor);
  RegisterPropertyEditor(TypeInfo(TSkiaDBGridColumns), TSkiaDBGridFMX, 'Columns', TSkiaDBGridColumnsEditor);
  RegisterPropertyEditor(TypeInfo(TDataSource), TSkiaDBGridFMX, 'DataSource', TSkiaDBGridDataSourcePropertyEditor);
  {$ENDIF}
end;

{ TSkiaDBGridColumnsEditor }

procedure TSkiaDBGridColumnsEditor.ExecuteVerb(Index: Integer);
var
  Grid: TSkiaDBGridBase;
  I: Integer;
  Column: TSkiaDBGridColumn;
  Field: TField;
begin
  Grid := TSkiaDBGridColumns(Collection).Grid;
  if not Assigned(Grid) then
    Exit;
    
  case Index of
    0: // Add Column
      begin
        Collection.Add;
        Designer.Modified;
      end;
    1: // Delete Column
      begin
        if Collection.Count > 0 then
        begin
          Collection.Delete(Collection.Count - 1);
          Designer.Modified;
        end;
      end;
    2: // Add All Fields
      begin
        if Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) then
        begin
          Grid.BeginUpdate;
          try
            Collection.Clear;
            for I := 0 to Grid.DataSource.DataSet.FieldCount - 1 do
            begin
              Field := Grid.DataSource.DataSet.Fields[I];
              if Field.Visible then
              begin
                Column := TSkiaDBGridColumn(Collection.Add);
                Column.FieldName := Field.FieldName;
                Column.Title := Field.DisplayLabel;
                Column.Width := Max(Field.DisplayWidth * 8, 80);
                Column.ReadOnly := Field.ReadOnly;
                
                // Set column type based on field type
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
          finally
            Grid.EndUpdate;
          end;
          Designer.Modified;
        end
        else
          ShowMessage('No DataSource or DataSet assigned');
      end;
    3: // Clear All Columns
      begin
        if MessageDlg('Delete all columns?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          Collection.Clear;
          Designer.Modified;
        end;
      end;
    4: // Auto Size Columns
      begin
        if Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) and Grid.DataSource.DataSet.Active then
        begin
          {$IFDEF VCL}
          if Grid is TSkiaDBGridVCL then
            TSkiaDBGridVCL(Grid).AutoSizeColumns;
          {$ENDIF}
          {$IFDEF FMX}
          if Grid is TSkiaDBGridFMX then
            TSkiaDBGridFMX(Grid).AutoSizeColumns;
          {$ENDIF}
          Designer.Modified;
        end
        else
          ShowMessage('DataSet must be active to auto-size columns');
      end;
  end;
end;

function TSkiaDBGridColumnsEditor.GetColumnClass: TCollectionItemClass;
begin
  Result := TSkiaDBGridColumn;
end;

function TSkiaDBGridColumnsEditor.GetVerb(Index: Integer): string;
begin
  case Index of
    0: Result := 'Add Column';
    1: Result := 'Delete Column';
    2: Result := 'Add All Fields';
    3: Result := 'Clear All Columns';
    4: Result := 'Auto Size Columns';
  else
    Result := '';
  end;
end;

function TSkiaDBGridColumnsEditor.GetVerbCount: Integer;
begin
  Result := 5;
end;

{ TSkiaDBGridColumnPropertyEditor }

procedure TSkiaDBGridColumnPropertyEditor.Edit;
begin
  ShowCollectionEditor(Designer, Component, GetPropInfo, 'Columns');
end;

function TSkiaDBGridColumnPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog, paReadOnly];
end;

function TSkiaDBGridColumnPropertyEditor.GetValue: string;
var
  Columns: TSkiaDBGridColumns;
begin
  Columns := TSkiaDBGridColumns(GetOrdValue);
  if Assigned(Columns) then
    Result := Format('(%s)', [Columns.ClassName])
  else
    Result := '(None)';
end;

{ TSkiaDBGridDataSourcePropertyEditor }

procedure TSkiaDBGridDataSourcePropertyEditor.GetValues(Proc: TGetStrProc);
var
  I: Integer;
  Component: TComponent;
begin
  // Add all TDataSource components from the form
  if Assigned(Designer) and Assigned(Designer.GetRoot) then
  begin
    for I := 0 to Designer.GetRoot.ComponentCount - 1 do
    begin
      Component := Designer.GetRoot.Components[I];
      if Component is TDataSource then
        Proc(Component.Name);
    end;
  end;
end;

{ TSkiaDBGridComponentEditor }

procedure TSkiaDBGridComponentEditor.Edit;
begin
  ShowCollectionEditor(Designer, Component, Component.ClassInfo, 'Columns');
end;

procedure TSkiaDBGridComponentEditor.ExecuteVerb(Index: Integer);
var
  Grid: TSkiaDBGridBase;
begin
  Grid := Component as TSkiaDBGridBase;
  
  case Index of
    0: // Columns Editor
      Edit;
    1: // Add All Fields
      begin
        if Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) then
        begin
          // This will be handled by the columns editor
          ShowMessage('Use the Columns editor to add all fields');
        end
        else
          ShowMessage('No DataSource or DataSet assigned');
      end;
    2: // Auto Size Columns
      begin
        if Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) and Grid.DataSource.DataSet.Active then
        begin
          {$IFDEF VCL}
          if Grid is TSkiaDBGridVCL then
            TSkiaDBGridVCL(Grid).AutoSizeColumns;
          {$ENDIF}
          {$IFDEF FMX}
          if Grid is TSkiaDBGridFMX then
            TSkiaDBGridFMX(Grid).AutoSizeColumns;
          {$ENDIF}
          Designer.Modified;
        end
        else
          ShowMessage('DataSet must be active to auto-size columns');
      end;
    3: // Test Connection
      begin
        if Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) then
        begin
          try
            if not Grid.DataSource.DataSet.Active then
              Grid.DataSource.DataSet.Open;
            ShowMessage(Format('Successfully connected. Record count: %d', [Grid.DataSource.DataSet.RecordCount]));
          except
            on E: Exception do
              ShowMessage('Connection failed: ' + E.Message);
          end;
        end
        else
          ShowMessage('No DataSource or DataSet assigned');
      end;
  end;
end;

function TSkiaDBGridComponentEditor.GetVerb(Index: Integer): string;
begin
  case Index of
    0: Result := 'Columns Editor...';
    1: Result := 'Add All Fields';
    2: Result := 'Auto Size Columns';
    3: Result := 'Test Connection';
  else
    Result := '';
  end;
end;

function TSkiaDBGridComponentEditor.GetVerbCount: Integer;
begin
  Result := 4;
end;

end.