unit SkiaDBGrid.VCL.Design;

interface

uses
  System.SysUtils, System.Classes, DesignIntf, DesignEditors, SkiaDBGrid.VCL;

type
  TSkiaDBGridVCLEditor = class(TComponentEditor)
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
  Vcl.Forms, Vcl.Dialogs, ColnEdit;

procedure Register;
begin
  RegisterComponentEditor(TSkiaDBGridVCL, TSkiaDBGridVCLEditor);
  RegisterPropertyEditor(TypeInfo(TSkiaDBGridColumns), TSkiaDBGridVCL, 
    'Columns', TSkiaDBGridColumnsProperty);
end;

{ TSkiaDBGridVCLEditor }

function TSkiaDBGridVCLEditor.GetVerbCount: Integer;
begin
  Result := 2;
end;

function TSkiaDBGridVCLEditor.GetVerb(Index: Integer): string;
begin
  case Index of
    0: Result := 'Columns Editor...';
    1: Result := 'Auto-Create Columns';
  end;
end;

procedure TSkiaDBGridVCLEditor.ExecuteVerb(Index: Integer);
var
  Grid: TSkiaDBGridVCL;
  I: Integer;
begin
  Grid := Component as TSkiaDBGridVCL;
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
