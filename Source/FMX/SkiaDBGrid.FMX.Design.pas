unit SkiaDBGrid.FMX.Design;

interface

uses
  System.SysUtils, System.Classes, DesignIntf, DesignEditors, SkiaDBGrid.FMX;

type
  TSkiaDBGridFMXEditor = class(TComponentEditor)
  public
    function GetVerbCount: Integer; override;
    function GetVerb(Index: Integer): string; override;
    procedure ExecuteVerb(Index: Integer); override;
  end;

  TSkiaDBGridColumnsProperty = class(TClassProperty)
  public
    procedure Edit; override;
    function GetAttributes: TPropertyAttributes; override;
  end;

procedure Register;

implementation

uses
  FMX.Forms, FMX.Dialogs, ColnEdit;

procedure Register;
begin
  RegisterComponentEditor(TSkiaDBGridFMX, TSkiaDBGridFMXEditor);
  RegisterPropertyEditor(TypeInfo(TSkiaDBGridColumns), TSkiaDBGridFMX, 
    'Columns', TSkiaDBGridColumnsProperty);
end;

{ TSkiaDBGridFMXEditor }

function TSkiaDBGridFMXEditor.GetVerbCount: Integer;
begin
  Result := 2;
end;

function TSkiaDBGridFMXEditor.GetVerb(Index: Integer): string;
begin
  case Index of
    0: Result := 'Columns Editor...';
    1: Result := 'Auto-Create Columns';
  end;
end;

procedure TSkiaDBGridFMXEditor.ExecuteVerb(Index: Integer);
var
  Grid: TSkiaDBGridFMX;
  I: Integer;
begin
  Grid := Component as TSkiaDBGridFMX;
  case Index of
    0: // Show columns editor
      begin
        ShowCollectionEditor(Designer, Component, Grid.Columns, 'Columns');
      end;
    1: // Auto-create columns
      begin
        if Assigned(Grid.DataSource) and Assigned(Grid.DataSource.DataSet) and
           Grid.DataSource.DataSet.Active then
        begin
          Grid.Columns.Clear;
          for I := 0 to Grid.DataSource.DataSet.FieldCount - 1 do
          begin
            var Col := Grid.Columns.Add;
            Col.FieldName := Grid.DataSource.DataSet.Fields[I].FieldName;
            Col.Title.Caption := Grid.DataSource.DataSet.Fields[I].DisplayLabel;
            Col.Width := Grid.DataSource.DataSet.Fields[I].DisplayWidth * 7;
            if Col.Width < 64 then
              Col.Width := 64;
          end;
          Designer.Modified;
        end
        else
          ShowMessage('Please connect to an active DataSource first.');
      end;
  end;
end;

{ TSkiaDBGridColumnsProperty }

procedure TSkiaDBGridColumnsProperty.Edit;
begin
  ShowCollectionEditor(Designer, GetComponent(0), 
    TSkiaDBGridColumns(GetOrdValue), 'Columns');
end;

function TSkiaDBGridColumnsProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog, paReadOnly];
end;

end.
