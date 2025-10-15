unit SkiaDBGrid.Common;

interface

uses
  System.SysUtils, System.Classes, System.Types, Data.DB;

type
  TSkiaDBGridColumn = class;
  TSkiaDBGridColumns = class;
  TSkiaDBGridDrawState = set of (gdSelected, gdFocused, gdFixed, gdRowSelected);
  
  TSkiaDBGridOption = (
    dgEditing,           // Allow editing
    dgAlwaysShowEditor,  // Always show editor
    dgTitles,            // Show column titles
    dgIndicator,         // Show indicator column
    dgColumnResize,      // Allow column resizing
    dgColLines,          // Show column lines
    dgRowLines,          // Show row lines
    dgTabs,              // Tab navigation
    dgRowSelect,         // Select entire row
    dgAlwaysShowSelection, // Always show selection
    dgConfirmDelete,     // Confirm deletion
    dgCancelOnExit,      // Cancel edit on exit
    dgMultiSelect        // Allow multi-selection
  );
  TSkiaDBGridOptions = set of TSkiaDBGridOption;

  TSkiaDBGridAlignment = (taLeftJustify, taRightJustify, taCenter);
  
  TSkiaDBGridColumnTitle = class(TPersistent)
  private
    FCaption: string;
    FAlignment: TSkiaDBGridAlignment;
    FColor: Cardinal;
    FFont: TFont;
    FColumn: TSkiaDBGridColumn;
    procedure SetCaption(const Value: string);
    procedure SetAlignment(const Value: TSkiaDBGridAlignment);
    procedure SetColor(const Value: Cardinal);
    procedure SetFont(const Value: TFont);
  public
    constructor Create(AColumn: TSkiaDBGridColumn);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Alignment: TSkiaDBGridAlignment read FAlignment write SetAlignment default taLeftJustify;
    property Caption: string read FCaption write SetCaption;
    property Color: Cardinal read FColor write SetColor default $FFF5F5F5;
    property Font: TFont read FFont write SetFont;
  end;

  TSkiaDBGridColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FWidth: Integer;
    FTitle: TSkiaDBGridColumnTitle;
    FVisible: Boolean;
    FReadOnly: Boolean;
    FAlignment: TSkiaDBGridAlignment;
    FColor: Cardinal;
    FFont: TFont;
    procedure SetFieldName(const Value: string);
    procedure SetWidth(const Value: Integer);
    procedure SetVisible(const Value: Boolean);
    procedure SetReadOnly(const Value: Boolean);
    procedure SetAlignment(const Value: TSkiaDBGridAlignment);
    procedure SetColor(const Value: Cardinal);
    procedure SetFont(const Value: TFont);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Alignment: TSkiaDBGridAlignment read FAlignment write SetAlignment default taLeftJustify;
    property Color: Cardinal read FColor write SetColor default $FFFFFFFF;
    property FieldName: string read FFieldName write SetFieldName;
    property Font: TFont read FFont write SetFont;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property Title: TSkiaDBGridColumnTitle read FTitle write FTitle;
    property Visible: Boolean read FVisible write SetVisible default True;
    property Width: Integer read FWidth write SetWidth default 64;
  end;

  TSkiaDBGridColumns = class(TCollection)
  private
    FGrid: TComponent;
    function GetColumn(Index: Integer): TSkiaDBGridColumn;
    procedure SetColumn(Index: Integer; const Value: TSkiaDBGridColumn);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AGrid: TComponent);
    function Add: TSkiaDBGridColumn;
    property Items[Index: Integer]: TSkiaDBGridColumn read GetColumn write SetColumn; default;
  end;

const
  DefaultGridOptions = [dgEditing, dgTitles, dgIndicator, dgColumnResize, 
                        dgColLines, dgRowLines, dgTabs, dgConfirmDelete, 
                        dgCancelOnExit];

implementation

{ TSkiaDBGridColumnTitle }

constructor TSkiaDBGridColumnTitle.Create(AColumn: TSkiaDBGridColumn);
begin
  inherited Create;
  FColumn := AColumn;
  FAlignment := taLeftJustify;
  FColor := $FFF5F5F5;
  FFont := TFont.Create;
  FFont.Style := [fsBold];
end;

destructor TSkiaDBGridColumnTitle.Destroy;
begin
  FFont.Free;
  inherited;
end;

procedure TSkiaDBGridColumnTitle.Assign(Source: TPersistent);
begin
  if Source is TSkiaDBGridColumnTitle then
  begin
    FCaption := TSkiaDBGridColumnTitle(Source).Caption;
    FAlignment := TSkiaDBGridColumnTitle(Source).Alignment;
    FColor := TSkiaDBGridColumnTitle(Source).Color;
    FFont.Assign(TSkiaDBGridColumnTitle(Source).Font);
  end
  else
    inherited;
end;

procedure TSkiaDBGridColumnTitle.SetAlignment(const Value: TSkiaDBGridAlignment);
begin
  if FAlignment <> Value then
  begin
    FAlignment := Value;
  end;
end;

procedure TSkiaDBGridColumnTitle.SetCaption(const Value: string);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
  end;
end;

procedure TSkiaDBGridColumnTitle.SetColor(const Value: Cardinal);
begin
  if FColor <> Value then
  begin
    FColor := Value;
  end;
end;

procedure TSkiaDBGridColumnTitle.SetFont(const Value: TFont);
begin
  FFont.Assign(Value);
end;

{ TSkiaDBGridColumn }

constructor TSkiaDBGridColumn.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FTitle := TSkiaDBGridColumnTitle.Create(Self);
  FWidth := 64;
  FVisible := True;
  FReadOnly := False;
  FAlignment := taLeftJustify;
  FColor := $FFFFFFFF;
  FFont := TFont.Create;
end;

destructor TSkiaDBGridColumn.Destroy;
begin
  FTitle.Free;
  FFont.Free;
  inherited;
end;

procedure TSkiaDBGridColumn.Assign(Source: TPersistent);
begin
  if Source is TSkiaDBGridColumn then
  begin
    FFieldName := TSkiaDBGridColumn(Source).FieldName;
    FWidth := TSkiaDBGridColumn(Source).Width;
    FVisible := TSkiaDBGridColumn(Source).Visible;
    FReadOnly := TSkiaDBGridColumn(Source).ReadOnly;
    FAlignment := TSkiaDBGridColumn(Source).Alignment;
    FColor := TSkiaDBGridColumn(Source).Color;
    FFont.Assign(TSkiaDBGridColumn(Source).Font);
    FTitle.Assign(TSkiaDBGridColumn(Source).Title);
  end
  else
    inherited;
end;

function TSkiaDBGridColumn.GetDisplayName: string;
begin
  if FFieldName <> '' then
    Result := FFieldName
  else
    Result := inherited GetDisplayName;
end;

procedure TSkiaDBGridColumn.SetAlignment(const Value: TSkiaDBGridAlignment);
begin
  if FAlignment <> Value then
  begin
    FAlignment := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetColor(const Value: Cardinal);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetFieldName(const Value: string);
begin
  if FFieldName <> Value then
  begin
    FFieldName := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetFont(const Value: TFont);
begin
  FFont.Assign(Value);
  Changed(False);
end;

procedure TSkiaDBGridColumn.SetReadOnly(const Value: Boolean);
begin
  if FReadOnly <> Value then
  begin
    FReadOnly := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetVisible(const Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetWidth(const Value: Integer);
begin
  if FWidth <> Value then
  begin
    FWidth := Value;
    Changed(False);
  end;
end;

{ TSkiaDBGridColumns }

constructor TSkiaDBGridColumns.Create(AGrid: TComponent);
begin
  inherited Create(TSkiaDBGridColumn);
  FGrid := AGrid;
end;

function TSkiaDBGridColumns.Add: TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Add);
end;

function TSkiaDBGridColumns.GetColumn(Index: Integer): TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Items[Index]);
end;

function TSkiaDBGridColumns.GetOwner: TPersistent;
begin
  Result := FGrid;
end;

procedure TSkiaDBGridColumns.SetColumn(Index: Integer; const Value: TSkiaDBGridColumn);
begin
  Items[Index].Assign(Value);
end;

procedure TSkiaDBGridColumns.Update(Item: TCollectionItem);
begin
  inherited;
  if FGrid <> nil then
    TComponent(FGrid).Invalidate;
end;

end.
