unit SkiaDBGridColumns;

interface

uses
  System.Classes, System.Types, System.Generics.Collections, Data.DB,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FTitle: string;
    FWidth: Integer;
    FMinWidth: Integer;
    FMaxWidth: Integer;
    FVisible: Boolean;
    FReadOnly: Boolean;
    FAlignment: TSkiaColumnAlignment;
    FColumnType: TSkiaColumnType;
    FFormat: string;
    FTag: Integer;
    FField: TField;
    FIndex: Integer;
    
    procedure SetFieldName(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetWidth(const Value: Integer);
    procedure SetMinWidth(const Value: Integer);
    procedure SetMaxWidth(const Value: Integer);
    procedure SetVisible(const Value: Boolean);
    procedure SetReadOnly(const Value: Boolean);
    procedure SetAlignment(const Value: TSkiaColumnAlignment);
    procedure SetColumnType(const Value: TSkiaColumnType);
    procedure SetFormat(const Value: string);
    procedure SetTag(const Value: Integer);
    procedure SetField(const Value: TField);
    procedure SetIndex(const Value: Integer);
    
    procedure UpdateField;
    procedure UpdateWidth;
    
  protected
    function GetDisplayName: string; override;
    
  public
    constructor Create(Collection: TCollection); override;
    destructor Destroy; override;
    
    procedure Assign(Source: TPersistent); override;
    
    function GetField: TField;
    function GetFieldName: string;
    function GetTitle: string;
    function GetWidth: Integer;
    function GetMinWidth: Integer;
    function GetMaxWidth: Integer;
    function GetVisible: Boolean;
    function GetReadOnly: Boolean;
    function GetAlignment: TSkiaColumnAlignment;
    function GetColumnType: TSkiaColumnType;
    function GetFormat: string;
    function GetTag: Integer;
    function GetIndex: Integer;
    
    procedure SetFieldName(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetWidth(const Value: Integer);
    procedure SetMinWidth(const Value: Integer);
    procedure SetMaxWidth(const Value: Integer);
    procedure SetVisible(const Value: Boolean);
    procedure SetReadOnly(const Value: Boolean);
    procedure SetAlignment(const Value: TSkiaColumnAlignment);
    procedure SetColumnType(const Value: TSkiaColumnType);
    procedure SetFormat(const Value: string);
    procedure SetTag(const Value: Integer);
    procedure SetIndex(const Value: Integer);
    
    function IsValid: Boolean;
    function CanResize: Boolean;
    function CanSort: Boolean;
    function CanEdit: Boolean;
    function CanSelect: Boolean;
    
    property Field: TField read FField write SetField;
    property FieldName: string read FFieldName write SetFieldName;
    property Title: string read FTitle write SetTitle;
    property Width: Integer read FWidth write SetWidth;
    property MinWidth: Integer read FMinWidth write SetMinWidth;
    property MaxWidth: Integer read FMaxWidth write SetMaxWidth;
    property Visible: Boolean read FVisible write SetVisible;
    property ReadOnly: Boolean read FReadOnly write SetReadOnly;
    property Alignment: TSkiaColumnAlignment read FAlignment write SetAlignment;
    property ColumnType: TSkiaColumnType read FColumnType write SetColumnType;
    property Format: string read FFormat write SetFormat;
    property Tag: Integer read FTag write SetTag;
    property Index: Integer read FIndex write SetIndex;
  end;

  TSkiaDBGridColumns = class(TCollection)
  private
    FGrid: TSkiaDBGridCore;
    FOnColumnChanged: TNotifyEvent;
    FOnColumnAdded: TNotifyEvent;
    FOnColumnRemoved: TNotifyEvent;
    FOnColumnMoved: TNotifyEvent;
    FOnColumnResized: TNotifyEvent;
    
    function GetColumn(Index: Integer): TSkiaDBGridColumn;
    procedure SetColumn(Index: Integer; const Value: TSkiaDBGridColumn);
    
    procedure ColumnChanged(Sender: TObject);
    procedure ColumnAdded(Sender: TObject);
    procedure ColumnRemoved(Sender: TObject);
    procedure ColumnMoved(Sender: TObject);
    procedure ColumnResized(Sender: TObject);
    
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
    
  public
    constructor Create(AGrid: TSkiaDBGridCore);
    destructor Destroy; override;
    
    // Column management
    function Add: TSkiaDBGridColumn;
    function AddColumn(const FieldName, Title: string; const Width: Integer = 100): TSkiaDBGridColumn;
    function Insert(Index: Integer): TSkiaDBGridColumn;
    procedure Delete(Index: Integer);
    procedure Clear;
    procedure Move(CurIndex, NewIndex: Integer);
    
    // Column operations
    function FindColumn(const FieldName: string): TSkiaDBGridColumn;
    function FindColumnByField(const Field: TField): TSkiaDBGridColumn;
    function GetColumnCount: Integer;
    function GetVisibleColumnCount: Integer;
    function GetTotalWidth: Integer;
    function GetVisibleWidth: Integer;
    
    // Column utilities
    procedure Refresh;
    procedure RefreshFields;
    procedure RefreshWidths;
    procedure RefreshVisibility;
    procedure RefreshAlignment;
    procedure RefreshTypes;
    
    // Column properties
    procedure SetColumnWidth(const Index: Integer; const Width: Integer);
    procedure SetColumnVisible(const Index: Integer; const Visible: Boolean);
    procedure SetColumnAlignment(const Index: Integer; const Alignment: TSkiaColumnAlignment);
    procedure SetColumnType(const Index: Integer; const ColumnType: TSkiaColumnType);
    procedure SetColumnFormat(const Index: Integer; const Format: string);
    procedure SetColumnReadOnly(const Index: Integer; const ReadOnly: Boolean);
    
    // Column sorting
    procedure SortColumn(const Index: Integer; const Direction: TSkiaSortDirection);
    procedure SortByField(const FieldName: string; const Direction: TSkiaSortDirection);
    procedure ClearSort;
    
    // Column resizing
    procedure ResizeColumn(const Index: Integer; const NewWidth: Integer);
    procedure AutoSizeColumn(const Index: Integer);
    procedure AutoSizeAllColumns;
    procedure ResetColumnWidths;
    
    // Column visibility
    procedure ShowColumn(const Index: Integer);
    procedure HideColumn(const Index: Integer);
    procedure ShowAllColumns;
    procedure HideAllColumns;
    procedure ToggleColumnVisibility(const Index: Integer);
    
    // Column movement
    procedure MoveColumn(const FromIndex, ToIndex: Integer);
    procedure MoveColumnToFront(const Index: Integer);
    procedure MoveColumnToBack(const Index: Integer);
    procedure MoveColumnLeft(const Index: Integer);
    procedure MoveColumnRight(const Index: Integer);
    
    // Column validation
    function IsValidColumn(const Index: Integer): Boolean;
    function IsVisibleColumn(const Index: Integer): Boolean;
    function IsReadOnlyColumn(const Index: Integer): Boolean;
    function CanResizeColumn(const Index: Integer): Boolean;
    function CanSortColumn(const Index: Integer): Boolean;
    function CanEditColumn(const Index: Integer): Boolean;
    
    // Column information
    function GetColumnInfo(const Index: Integer): TSkiaColumnInfo;
    function GetColumnRect(const Index: Integer): TRect;
    function GetColumnAt(const X: Integer): Integer;
    function GetColumnWidth(const Index: Integer): Integer;
    function GetColumnTitle(const Index: Integer): string;
    function GetColumnFieldName(const Index: Integer): string;
    function GetColumnField(const Index: Integer): TField;
    
    // Properties
    property Columns[Index: Integer]: TSkiaDBGridColumn read GetColumn write SetColumn; default;
    property Grid: TSkiaDBGridCore read FGrid;
    property Count: Integer read GetColumnCount;
    property VisibleCount: Integer read GetVisibleColumnCount;
    property TotalWidth: Integer read GetTotalWidth;
    property VisibleWidth: Integer read GetVisibleWidth;
    
    // Events
    property OnColumnChanged: TNotifyEvent read FOnColumnChanged write FOnColumnChanged;
    property OnColumnAdded: TNotifyEvent read FOnColumnAdded write FOnColumnAdded;
    property OnColumnRemoved: TNotifyEvent read FOnColumnRemoved write FOnColumnRemoved;
    property OnColumnMoved: TNotifyEvent read FOnColumnMoved write FOnColumnMoved;
    property OnColumnResized: TNotifyEvent read FOnColumnResized write FOnColumnResized;
  end;

implementation

{ TSkiaDBGridColumn }

constructor TSkiaDBGridColumn.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FFieldName := '';
  FTitle := '';
  FWidth := 100;
  FMinWidth := 20;
  FMaxWidth := 1000;
  FVisible := True;
  FReadOnly := False;
  FAlignment := caLeft;
  FColumnType := ctText;
  FFormat := '';
  FTag := 0;
  FField := nil;
  FIndex := -1;
end;

destructor TSkiaDBGridColumn.Destroy;
begin
  inherited Destroy;
end;

function TSkiaDBGridColumn.GetDisplayName: string;
begin
  if FTitle <> '' then
    Result := FTitle
  else if FFieldName <> '' then
    Result := FFieldName
  else
    Result := Format('Column %d', [Index]);
end;

procedure TSkiaDBGridColumn.Assign(Source: TPersistent);
begin
  if Source is TSkiaDBGridColumn then
  begin
    FFieldName := TSkiaDBGridColumn(Source).FFieldName;
    FTitle := TSkiaDBGridColumn(Source).FTitle;
    FWidth := TSkiaDBGridColumn(Source).FWidth;
    FMinWidth := TSkiaDBGridColumn(Source).FMinWidth;
    FMaxWidth := TSkiaDBGridColumn(Source).FMaxWidth;
    FVisible := TSkiaDBGridColumn(Source).FVisible;
    FReadOnly := TSkiaDBGridColumn(Source).FReadOnly;
    FAlignment := TSkiaDBGridColumn(Source).FAlignment;
    FColumnType := TSkiaDBGridColumn(Source).FColumnType;
    FFormat := TSkiaDBGridColumn(Source).FFormat;
    FTag := TSkiaDBGridColumn(Source).FTag;
    FField := TSkiaDBGridColumn(Source).FField;
    FIndex := TSkiaDBGridColumn(Source).FIndex;
  end
  else
    inherited Assign(Source);
end;

procedure TSkiaDBGridColumn.SetFieldName(const Value: string);
begin
  if FFieldName <> Value then
  begin
    FFieldName := Value;
    UpdateField;
  end;
end;

procedure TSkiaDBGridColumn.SetTitle(const Value: string);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetWidth(const Value: Integer);
begin
  if FWidth <> Value then
  begin
    FWidth := Value;
    UpdateWidth;
  end;
end;

procedure TSkiaDBGridColumn.SetMinWidth(const Value: Integer);
begin
  if FMinWidth <> Value then
  begin
    FMinWidth := Value;
    UpdateWidth;
  end;
end;

procedure TSkiaDBGridColumn.SetMaxWidth(const Value: Integer);
begin
  if FMaxWidth <> Value then
  begin
    FMaxWidth := Value;
    UpdateWidth;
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

procedure TSkiaDBGridColumn.SetReadOnly(const Value: Boolean);
begin
  if FReadOnly <> Value then
  begin
    FReadOnly := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetAlignment(const Value: TSkiaColumnAlignment);
begin
  if FAlignment <> Value then
  begin
    FAlignment := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetColumnType(const Value: TSkiaColumnType);
begin
  if FColumnType <> Value then
  begin
    FColumnType := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetFormat(const Value: string);
begin
  if FFormat <> Value then
  begin
    FFormat := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetTag(const Value: Integer);
begin
  if FTag <> Value then
  begin
    FTag := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetField(const Value: TField);
begin
  if FField <> Value then
  begin
    FField := Value;
    if Assigned(FField) then
    begin
      FFieldName := FField.FieldName;
      FTitle := FField.DisplayName;
    end;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetIndex(const Value: Integer);
begin
  if FIndex <> Value then
  begin
    FIndex := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.UpdateField;
begin
  if Assigned(FGrid) and Assigned(FGrid.Data) and Assigned(FGrid.Data.Dataset) then
  begin
    FField := FGrid.Data.GetFieldByName(FFieldName);
    if Assigned(FField) and (FTitle = '') then
      FTitle := FField.DisplayName;
  end
  else
    FField := nil;
  Changed(False);
end;

procedure TSkiaDBGridColumn.UpdateWidth;
begin
  if FWidth < FMinWidth then
    FWidth := FMinWidth
  else if FWidth > FMaxWidth then
    FWidth := FMaxWidth;
  Changed(False);
end;

function TSkiaDBGridColumn.GetField: TField;
begin
  Result := FField;
end;

function TSkiaDBGridColumn.GetFieldName: string;
begin
  Result := FFieldName;
end;

function TSkiaDBGridColumn.GetTitle: string;
begin
  Result := FTitle;
end;

function TSkiaDBGridColumn.GetWidth: Integer;
begin
  Result := FWidth;
end;

function TSkiaDBGridColumn.GetMinWidth: Integer;
begin
  Result := FMinWidth;
end;

function TSkiaDBGridColumn.GetMaxWidth: Integer;
begin
  Result := FMaxWidth;
end;

function TSkiaDBGridColumn.GetVisible: Boolean;
begin
  Result := FVisible;
end;

function TSkiaDBGridColumn.GetReadOnly: Boolean;
begin
  Result := FReadOnly;
end;

function TSkiaDBGridColumn.GetAlignment: TSkiaColumnAlignment;
begin
  Result := FAlignment;
end;

function TSkiaDBGridColumn.GetColumnType: TSkiaColumnType;
begin
  Result := FColumnType;
end;

function TSkiaDBGridColumn.GetFormat: string;
begin
  Result := FFormat;
end;

function TSkiaDBGridColumn.GetTag: Integer;
begin
  Result := FTag;
end;

function TSkiaDBGridColumn.GetIndex: Integer;
begin
  Result := FIndex;
end;

function TSkiaDBGridColumn.IsValid: Boolean;
begin
  Result := (FFieldName <> '') and (FWidth > 0) and (FWidth >= FMinWidth) and (FWidth <= FMaxWidth);
end;

function TSkiaDBGridColumn.CanResize: Boolean;
begin
  Result := True;
end;

function TSkiaDBGridColumn.CanSort: Boolean;
begin
  Result := Assigned(FField) and FField.CanModify;
end;

function TSkiaDBGridColumn.CanEdit: Boolean;
begin
  Result := Assigned(FField) and FField.CanModify and not FReadOnly;
end;

function TSkiaDBGridColumn.CanSelect: Boolean;
begin
  Result := True;
end;

{ TSkiaDBGridColumns }

constructor TSkiaDBGridColumns.Create(AGrid: TSkiaDBGridCore);
begin
  inherited Create(TSkiaDBGridColumn);
  FGrid := AGrid;
end;

destructor TSkiaDBGridColumns.Destroy;
begin
  inherited Destroy;
end;

function TSkiaDBGridColumns.GetOwner: TPersistent;
begin
  Result := FGrid;
end;

procedure TSkiaDBGridColumns.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if Assigned(FOnColumnChanged) then
    FOnColumnChanged(Self);
end;

function TSkiaDBGridColumns.GetColumn(Index: Integer): TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited GetItem(Index));
end;

procedure TSkiaDBGridColumns.SetColumn(Index: Integer; const Value: TSkiaDBGridColumn);
begin
  inherited SetItem(Index, Value);
end;

procedure TSkiaDBGridColumns.ColumnChanged(Sender: TObject);
begin
  if Assigned(FOnColumnChanged) then
    FOnColumnChanged(Self);
end;

procedure TSkiaDBGridColumns.ColumnAdded(Sender: TObject);
begin
  if Assigned(FOnColumnAdded) then
    FOnColumnAdded(Self);
end;

procedure TSkiaDBGridColumns.ColumnRemoved(Sender: TObject);
begin
  if Assigned(FOnColumnRemoved) then
    FOnColumnRemoved(Self);
end;

procedure TSkiaDBGridColumns.ColumnMoved(Sender: TObject);
begin
  if Assigned(FOnColumnMoved) then
    FOnColumnMoved(Self);
end;

procedure TSkiaDBGridColumns.ColumnResized(Sender: TObject);
begin
  if Assigned(FOnColumnResized) then
    FOnColumnResized(Self);
end;

// Column management
function TSkiaDBGridColumns.Add: TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Add);
  Result.FIndex := Count - 1;
  if Assigned(FOnColumnAdded) then
    FOnColumnAdded(Self);
end;

function TSkiaDBGridColumns.AddColumn(const FieldName, Title: string; const Width: Integer = 100): TSkiaDBGridColumn;
begin
  Result := Add;
  Result.FieldName := FieldName;
  Result.Title := Title;
  Result.Width := Width;
end;

function TSkiaDBGridColumns.Insert(Index: Integer): TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Insert(Index));
  Result.FIndex := Index;
  if Assigned(FOnColumnAdded) then
    FOnColumnAdded(Self);
end;

procedure TSkiaDBGridColumns.Delete(Index: Integer);
begin
  inherited Delete(Index);
  if Assigned(FOnColumnRemoved) then
    FOnColumnRemoved(Self);
end;

procedure TSkiaDBGridColumns.Clear;
begin
  inherited Clear;
  if Assigned(FOnColumnRemoved) then
    FOnColumnRemoved(Self);
end;

procedure TSkiaDBGridColumns.Move(CurIndex, NewIndex: Integer);
begin
  inherited Move(CurIndex, NewIndex);
  if Assigned(FOnColumnMoved) then
    FOnColumnMoved(Self);
end;

// Column operations
function TSkiaDBGridColumns.FindColumn(const FieldName: string): TSkiaDBGridColumn;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Count - 1 do
  begin
    if Columns[I].FieldName = FieldName then
    begin
      Result := Columns[I];
      Break;
    end;
  end;
end;

function TSkiaDBGridColumns.FindColumnByField(const Field: TField): TSkiaDBGridColumn;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Count - 1 do
  begin
    if Columns[I].Field = Field then
    begin
      Result := Columns[I];
      Break;
    end;
  end;
end;

function TSkiaDBGridColumns.GetColumnCount: Integer;
begin
  Result := Count;
end;

function TSkiaDBGridColumns.GetVisibleColumnCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Count - 1 do
  begin
    if Columns[I].Visible then
      Inc(Result);
  end;
end;

function TSkiaDBGridColumns.GetTotalWidth: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Count - 1 do
  begin
    Inc(Result, Columns[I].Width);
  end;
end;

function TSkiaDBGridColumns.GetVisibleWidth: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Count - 1 do
  begin
    if Columns[I].Visible then
      Inc(Result, Columns[I].Width);
  end;
end;

// Column utilities
procedure TSkiaDBGridColumns.Refresh;
begin
  RefreshFields;
  RefreshWidths;
  RefreshVisibility;
  RefreshAlignment;
  RefreshTypes;
end;

procedure TSkiaDBGridColumns.RefreshFields;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    Columns[I].UpdateField;
  end;
end;

procedure TSkiaDBGridColumns.RefreshWidths;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    Columns[I].UpdateWidth;
  end;
end;

procedure TSkiaDBGridColumns.RefreshVisibility;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    // Update visibility based on field availability
    if Assigned(Columns[I].Field) then
      Columns[I].Visible := True
    else
      Columns[I].Visible := False;
  end;
end;

procedure TSkiaDBGridColumns.RefreshAlignment;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    // Update alignment based on field type
    if Assigned(Columns[I].Field) then
    begin
      case Columns[I].Field.DataType of
        ftInteger, ftSmallint, ftWord, ftLargeint, ftFloat, ftCurrency, ftBCD, ftFMTBcd:
          Columns[I].Alignment := caRight;
        else
          Columns[I].Alignment := caLeft;
      end;
    end;
  end;
end;

procedure TSkiaDBGridColumns.RefreshTypes;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    // Update column type based on field type
    if Assigned(Columns[I].Field) then
    begin
      case Columns[I].Field.DataType of
        ftInteger, ftSmallint, ftWord, ftLargeint:
          Columns[I].ColumnType := ctNumber;
        ftFloat, ftCurrency, ftBCD, ftFMTBcd:
          Columns[I].ColumnType := ctNumber;
        ftDate:
          Columns[I].ColumnType := ctDate;
        ftTime:
          Columns[I].ColumnType := ctTime;
        ftDateTime, ftTimeStamp:
          Columns[I].ColumnType := ctDateTime;
        ftBoolean:
          Columns[I].ColumnType := ctBoolean;
        ftBlob, ftGraphic, ftOraBlob, ftOraClob:
          Columns[I].ColumnType := ctImage;
        else
          Columns[I].ColumnType := ctText;
      end;
    end;
  end;
end;

// Column properties
procedure TSkiaDBGridColumns.SetColumnWidth(const Index: Integer; const Width: Integer);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Width := Width;
    if Assigned(FOnColumnResized) then
      FOnColumnResized(Self);
  end;
end;

procedure TSkiaDBGridColumns.SetColumnVisible(const Index: Integer; const Visible: Boolean);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Visible := Visible;
  end;
end;

procedure TSkiaDBGridColumns.SetColumnAlignment(const Index: Integer; const Alignment: TSkiaColumnAlignment);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Alignment := Alignment;
  end;
end;

procedure TSkiaDBGridColumns.SetColumnType(const Index: Integer; const ColumnType: TSkiaColumnType);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].ColumnType := ColumnType;
  end;
end;

procedure TSkiaDBGridColumns.SetColumnFormat(const Index: Integer; const Format: string);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Format := Format;
  end;
end;

procedure TSkiaDBGridColumns.SetColumnReadOnly(const Index: Integer; const ReadOnly: Boolean);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].ReadOnly := ReadOnly;
  end;
end;

// Column sorting
procedure TSkiaDBGridColumns.SortColumn(const Index: Integer; const Direction: TSkiaSortDirection);
begin
  if IsValidColumn(Index) and CanSortColumn(Index) then
  begin
    // Implementation will be added in the specific platform components
  end;
end;

procedure TSkiaDBGridColumns.SortByField(const FieldName: string; const Direction: TSkiaSortDirection);
var
  Column: TSkiaDBGridColumn;
begin
  Column := FindColumn(FieldName);
  if Assigned(Column) then
    SortColumn(Column.Index, Direction);
end;

procedure TSkiaDBGridColumns.ClearSort;
begin
  // Implementation will be added in the specific platform components
end;

// Column resizing
procedure TSkiaDBGridColumns.ResizeColumn(const Index: Integer; const NewWidth: Integer);
begin
  if IsValidColumn(Index) and CanResizeColumn(Index) then
  begin
    Columns[Index].Width := NewWidth;
    if Assigned(FOnColumnResized) then
      FOnColumnResized(Self);
  end;
end;

procedure TSkiaDBGridColumns.AutoSizeColumn(const Index: Integer);
begin
  if IsValidColumn(Index) then
  begin
    // Implementation will be added in the specific platform components
  end;
end;

procedure TSkiaDBGridColumns.AutoSizeAllColumns;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    AutoSizeColumn(I);
  end;
end;

procedure TSkiaDBGridColumns.ResetColumnWidths;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    Columns[I].Width := 100; // Default width
  end;
end;

// Column visibility
procedure TSkiaDBGridColumns.ShowColumn(const Index: Integer);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Visible := True;
  end;
end;

procedure TSkiaDBGridColumns.HideColumn(const Index: Integer);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Visible := False;
  end;
end;

procedure TSkiaDBGridColumns.ShowAllColumns;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    Columns[I].Visible := True;
  end;
end;

procedure TSkiaDBGridColumns.HideAllColumns;
var
  I: Integer;
begin
  for I := 0 to Count - 1 do
  begin
    Columns[I].Visible := False;
  end;
end;

procedure TSkiaDBGridColumns.ToggleColumnVisibility(const Index: Integer);
begin
  if IsValidColumn(Index) then
  begin
    Columns[Index].Visible := not Columns[Index].Visible;
  end;
end;

// Column movement
procedure TSkiaDBGridColumns.MoveColumn(const FromIndex, ToIndex: Integer);
begin
  if IsValidColumn(FromIndex) and IsValidColumn(ToIndex) then
  begin
    Move(FromIndex, ToIndex);
    if Assigned(FOnColumnMoved) then
      FOnColumnMoved(Self);
  end;
end;

procedure TSkiaDBGridColumns.MoveColumnToFront(const Index: Integer);
begin
  if IsValidColumn(Index) then
  begin
    MoveColumn(Index, 0);
  end;
end;

procedure TSkiaDBGridColumns.MoveColumnToBack(const Index: Integer);
begin
  if IsValidColumn(Index) then
  begin
    MoveColumn(Index, Count - 1);
  end;
end;

procedure TSkiaDBGridColumns.MoveColumnLeft(const Index: Integer);
begin
  if IsValidColumn(Index) and (Index > 0) then
  begin
    MoveColumn(Index, Index - 1);
  end;
end;

procedure TSkiaDBGridColumns.MoveColumnRight(const Index: Integer);
begin
  if IsValidColumn(Index) and (Index < Count - 1) then
  begin
    MoveColumn(Index, Index + 1);
  end;
end;

// Column validation
function TSkiaDBGridColumns.IsValidColumn(const Index: Integer): Boolean;
begin
  Result := (Index >= 0) and (Index < Count);
end;

function TSkiaDBGridColumns.IsVisibleColumn(const Index: Integer): Boolean;
begin
  Result := IsValidColumn(Index) and Columns[Index].Visible;
end;

function TSkiaDBGridColumns.IsReadOnlyColumn(const Index: Integer): Boolean;
begin
  Result := IsValidColumn(Index) and Columns[Index].ReadOnly;
end;

function TSkiaDBGridColumns.CanResizeColumn(const Index: Integer): Boolean;
begin
  Result := IsValidColumn(Index) and Columns[Index].CanResize;
end;

function TSkiaDBGridColumns.CanSortColumn(const Index: Integer): Boolean;
begin
  Result := IsValidColumn(Index) and Columns[Index].CanSort;
end;

function TSkiaDBGridColumns.CanEditColumn(const Index: Integer): Boolean;
begin
  Result := IsValidColumn(Index) and Columns[Index].CanEdit;
end;

// Column information
function TSkiaDBGridColumns.GetColumnInfo(const Index: Integer): TSkiaColumnInfo;
begin
  if IsValidColumn(Index) then
  begin
    Result.FieldName := Columns[Index].FieldName;
    Result.Title := Columns[Index].Title;
    Result.Width := Columns[Index].Width;
    Result.MinWidth := Columns[Index].MinWidth;
    Result.MaxWidth := Columns[Index].MaxWidth;
    Result.Visible := Columns[Index].Visible;
    Result.ReadOnly := Columns[Index].ReadOnly;
    Result.Alignment := Columns[Index].Alignment;
    Result.ColumnType := Columns[Index].ColumnType;
    Result.Format := Columns[Index].Format;
    Result.Tag := Columns[Index].Tag;
  end
  else
  begin
    Result.FieldName := '';
    Result.Title := '';
    Result.Width := 0;
    Result.MinWidth := 0;
    Result.MaxWidth := 0;
    Result.Visible := False;
    Result.ReadOnly := False;
    Result.Alignment := caLeft;
    Result.ColumnType := ctText;
    Result.Format := '';
    Result.Tag := 0;
  end;
end;

function TSkiaDBGridColumns.GetColumnRect(const Index: Integer): TRect;
begin
  // Implementation will be added in the specific platform components
  Result := TRect.Empty;
end;

function TSkiaDBGridColumns.GetColumnAt(const X: Integer): Integer;
begin
  // Implementation will be added in the specific platform components
  Result := -1;
end;

function TSkiaDBGridColumns.GetColumnWidth(const Index: Integer): Integer;
begin
  if IsValidColumn(Index) then
    Result := Columns[Index].Width
  else
    Result := 0;
end;

function TSkiaDBGridColumns.GetColumnTitle(const Index: Integer): string;
begin
  if IsValidColumn(Index) then
    Result := Columns[Index].Title
  else
    Result := '';
end;

function TSkiaDBGridColumns.GetColumnFieldName(const Index: Integer): string;
begin
  if IsValidColumn(Index) then
    Result := Columns[Index].FieldName
  else
    Result := '';
end;

function TSkiaDBGridColumns.GetColumnField(const Index: Integer): TField;
begin
  if IsValidColumn(Index) then
    Result := Columns[Index].Field
  else
    Result := nil;
end;

end.