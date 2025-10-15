unit SKDBGrid.Types;

interface

uses
  System.Classes,
  System.Types,
  System.UITypes;

 type
  TSkDBGridAlignment = (gaLeft, gaCenter, gaRight);

  TSkDBGridColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FTitle: string;
    FWidth: Integer;
    FAlignment: TSkDBGridAlignment;
  public
    constructor Create(Collection: TCollection); override;
  published
    property FieldName: string read FFieldName write FFieldName;
    property Title: string read FTitle write FTitle;
    property Width: Integer read FWidth write FWidth default 120;
    property Alignment: TSkDBGridAlignment read FAlignment write FAlignment default gaLeft;
  end;

  TSkDBGridColumns = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TSkDBGridColumn;
    procedure SetItem(Index: Integer; const Value: TSkDBGridColumn);
  public
    constructor Create(AOwner: TPersistent); reintroduce;
    function Add: TSkDBGridColumn;
    property Items[Index: Integer]: TSkDBGridColumn read GetItem write SetItem; default;
  end;

  TSkDBGridColors = record
    HeaderBackground: TAlphaColor;
    HeaderText: TAlphaColor;
    RowBackground: TAlphaColor;
    AlternatingRowBackground: TAlphaColor;
    GridLines: TAlphaColor;
    SelectionBackground: TAlphaColor;
    SelectionText: TAlphaColor;
    procedure InitDefaults;
  end;

  TSkDBGridStyle = record
    Colors: TSkDBGridColors;
    HeaderHeight: Single;
    RowHeight: Single;
    FontSize: Single;
    procedure InitDefaults;
  end;

implementation

{ TSkDBGridColumn }

constructor TSkDBGridColumn.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FWidth := 120;
  FAlignment := gaLeft;
end;

{ TSkDBGridColumns }

function TSkDBGridColumns.Add: TSkDBGridColumn;
begin
  Result := inherited Add as TSkDBGridColumn;
end;

constructor TSkDBGridColumns.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TSkDBGridColumn);
end;

function TSkDBGridColumns.GetItem(Index: Integer): TSkDBGridColumn;
begin
  Result := inherited GetItem(Index) as TSkDBGridColumn;
end;

procedure TSkDBGridColumns.SetItem(Index: Integer; const Value: TSkDBGridColumn);
begin
  inherited SetItem(Index, Value);
end;

{ TSkDBGridColors }

procedure TSkDBGridColors.InitDefaults;
begin
  HeaderBackground := $FFEFEFF1; // light gray
  HeaderText := TAlphaColors.Black;
  RowBackground := TAlphaColorRec.White;
  AlternatingRowBackground := $FFF7F7F8;
  GridLines := $FFDDDDDF;
  SelectionBackground := $FFCCE5FF; // light blue
  SelectionText := TAlphaColors.Black;
end;

{ TSkDBGridStyle }

procedure TSkDBGridStyle.InitDefaults;
begin
  Colors.InitDefaults;
  HeaderHeight := 28;
  RowHeight := 24;
  FontSize := 12;
end;

end.
