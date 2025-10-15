unit SkDbGrid.Columns;

interface

uses
  System.Classes,
  System.SysUtils,
  System.UITypes,
  Data.DB,
  SkDbGrid.Types;

type
  TSkDbGridColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FTitle: string;
    FWidth: Integer;
    FVisible: Boolean;
    FAlignment: TAlignment;
    FSortOrder: TSkDbGridSortOrder;
    procedure SetFieldName(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetWidth(const Value: Integer);
    procedure SetVisible(const Value: Boolean);
    procedure SetAlignment(const Value: TAlignment);
    procedure SetSortOrder(const Value: TSkDbGridSortOrder);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;
  published
    property FieldName: string read FFieldName write SetFieldName;
    property Title: string read FTitle write SetTitle;
    property Width: Integer read FWidth write SetWidth default 100;
    property Visible: Boolean read FVisible write SetVisible default True;
    property Alignment: TAlignment read FAlignment write SetAlignment default TAlignment.taLeftJustify;
    property SortOrder: TSkDbGridSortOrder read FSortOrder write SetSortOrder default TSkDbGridSortOrder.soNone;
  end;

  TSkDbGridColumns = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TSkDbGridColumn;
    procedure SetItem(Index: Integer; const Value: TSkDbGridColumn);
  public
    constructor Create(AOwner: TPersistent);
    function Add: TSkDbGridColumn;
    procedure SyncFromDataSet(ADataSet: TDataSet);
    property Items[Index: Integer]: TSkDbGridColumn read GetItem write SetItem; default;
  end;

implementation

{ TSkDbGridColumn }

constructor TSkDbGridColumn.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FVisible := True;
  FWidth := 100;
  FAlignment := TAlignment.taLeftJustify;
  FSortOrder := TSkDbGridSortOrder.soNone;
end;

function TSkDbGridColumn.GetDisplayName: string;
begin
  if FTitle <> '' then
    Result := FTitle
  else if FFieldName <> '' then
    Result := FFieldName
  else
    Result := inherited GetDisplayName;
end;

procedure TSkDbGridColumn.SetAlignment(const Value: TAlignment);
begin
  FAlignment := Value;
end;

procedure TSkDbGridColumn.SetFieldName(const Value: string);
begin
  FFieldName := Value;
end;

procedure TSkDbGridColumn.SetSortOrder(const Value: TSkDbGridSortOrder);
begin
  FSortOrder := Value;
end;

procedure TSkDbGridColumn.SetTitle(const Value: string);
begin
  FTitle := Value;
end;

procedure TSkDbGridColumn.SetVisible(const Value: Boolean);
begin
  FVisible := Value;
end;

procedure TSkDbGridColumn.SetWidth(const Value: Integer);
begin
  FWidth := Value;
end;

{ TSkDbGridColumns }

function TSkDbGridColumns.Add: TSkDbGridColumn;
begin
  Result := TSkDbGridColumn(inherited Add);
end;

constructor TSkDbGridColumns.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TSkDbGridColumn);
end;

function TSkDbGridColumns.GetItem(Index: Integer): TSkDbGridColumn;
begin
  Result := TSkDbGridColumn(inherited GetItem(Index));
end;

procedure TSkDbGridColumns.SetItem(Index: Integer; const Value: TSkDbGridColumn);
begin
  inherited SetItem(Index, Value);
end;

procedure TSkDbGridColumns.SyncFromDataSet(ADataSet: TDataSet);
var
  Field: TField;
  Column: TSkDbGridColumn;
begin
  if ADataSet = nil then
    Exit;
  BeginUpdate;
  try
    Clear;
    for Field in ADataSet.Fields do
    begin
      Column := Add;
      Column.FieldName := Field.FieldName;
      if Field.DisplayLabel <> '' then
        Column.Title := Field.DisplayLabel
      else
        Column.Title := Field.FieldName;
      case Field.Alignment of
        taLeftJustify: Column.Alignment := TAlignment.taLeftJustify;
        taRightJustify: Column.Alignment := TAlignment.taRightJustify;
        taCenter: Column.Alignment := TAlignment.taCenter;
      else
        Column.Alignment := TAlignment.taLeftJustify;
      end;
      Column.Width := Max(60, Field.DisplayWidth * 8);
      Column.Visible := Field.Visible;
    end;
  finally
    EndUpdate;
  end;
end;

end.
