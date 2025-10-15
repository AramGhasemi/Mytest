unit SkDBGrid.Columns;

{$SCOPEDENUMS ON}

interface

uses
  System.Classes,
  System.SysUtils,
  Data.DB;

 type
  // Represents a single grid column bound to a dataset field.
  TSkDBGridColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FTitle: string;
    FWidth: Integer;
    FVisible: Boolean;
    FReadOnly: Boolean;
  protected
    procedure AssignTo(Dest: TPersistent); override;
  public
    constructor Create(Collection: TCollection); override;
  published
    property FieldName: string read FFieldName write FFieldName;
    property Title: string read FTitle write FTitle;
    property Width: Integer read FWidth write FWidth default 120;
    property Visible: Boolean read FVisible write FVisible default True;
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
  end;

  // Collection of grid columns
  TSkDBGridColumns = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TSkDBGridColumn;
    procedure SetItem(Index: Integer; const Value: TSkDBGridColumn);
  public
    constructor Create(AOwner: TPersistent); reintroduce;
    function Add: TSkDBGridColumn;
    function FindByFieldName(const AFieldName: string): TSkDBGridColumn;
    property Items[Index: Integer]: TSkDBGridColumn read GetItem write SetItem; default;
  end;

implementation

{ TSkDBGridColumn }

procedure TSkDBGridColumn.AssignTo(Dest: TPersistent);
var
  D: TSkDBGridColumn;
begin
  if Dest is TSkDBGridColumn then
  begin
    D := TSkDBGridColumn(Dest);
    D.FFieldName := FFieldName;
    D.FTitle := FTitle;
    D.FWidth := FWidth;
    D.FVisible := FVisible;
    D.FReadOnly := FReadOnly;
  end
  else
    inherited;
end;

constructor TSkDBGridColumn.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FFieldName := '';
  FTitle := '';
  FWidth := 120;
  FVisible := True;
  FReadOnly := False;
end;

{ TSkDBGridColumns }

function TSkDBGridColumns.Add: TSkDBGridColumn;
begin
  Result := TSkDBGridColumn(inherited Add);
end;

constructor TSkDBGridColumns.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TSkDBGridColumn);
end;

function TSkDBGridColumns.FindByFieldName(const AFieldName: string): TSkDBGridColumn;
var
  I: Integer;
  C: TSkDBGridColumn;
begin
  Result := nil;
  for I := 0 to Count - 1 do
  begin
    C := GetItem(I);
    if SameText(C.FieldName, AFieldName) then
      Exit(C);
  end;
end;

function TSkDBGridColumns.GetItem(Index: Integer): TSkDBGridColumn;
begin
  Result := TSkDBGridColumn(inherited GetItem(Index));
end;

procedure TSkDBGridColumns.SetItem(Index: Integer; const Value: TSkDBGridColumn);
begin
  inherited SetItem(Index, Value);
end;

end.
