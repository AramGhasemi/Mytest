unit SkiaDBGridData;

interface

uses
  System.Classes, System.Types, System.Generics.Collections, Data.DB,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridData = class(TComponent)
  private
    FGrid: TSkiaDBGridCore;
    FDataSource: TDataSource;
    FDataset: TDataset;
    FFieldList: TList<TField>;
    FRecordList: TList<TBookmark>;
    FCurrentRecord: Integer;
    FRecordCount: Integer;
    FFieldCount: Integer;
    FIsDataChanged: Boolean;
    FOnDataChanged: TNotifyEvent;
    FOnRecordChanged: TNotifyEvent;
    FOnFieldChanged: TNotifyEvent;
    
    procedure SetDataSource(const Value: TDataSource);
    procedure SetDataset(const Value: TDataset);
    procedure SetCurrentRecord(const Value: Integer);
    
    procedure DataSourceChange(Sender: TObject);
    procedure DataSourceStateChange(Sender: TObject);
    procedure DataSourceDataChange(Sender: TObject; Field: TField);
    procedure DataSourceUpdateData(Sender: TObject);
    
    procedure DatasetAfterOpen(DataSet: TDataSet);
    procedure DatasetBeforeClose(DataSet: TDataSet);
    procedure DatasetAfterScroll(DataSet: TDataSet);
    procedure DatasetAfterPost(DataSet: TDataSet);
    procedure DatasetAfterCancel(DataSet: TDataSet);
    procedure DatasetAfterDelete(DataSet: TDataSet);
    procedure DatasetAfterInsert(DataSet: TDataSet);
    procedure DatasetAfterEdit(DataSet: TDataSet);
    
    procedure UpdateFieldList;
    procedure UpdateRecordList;
    procedure UpdateRecordCount;
    procedure UpdateFieldCount;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Data operations
    procedure Refresh;
    procedure RefreshFields;
    procedure RefreshRecords;
    procedure RefreshCurrentRecord;
    
    // Record operations
    function GetRecordCount: Integer;
    function GetFieldCount: Integer;
    function GetCurrentRecord: Integer;
    function GetRecordIndex(const Bookmark: TBookmark): Integer;
    function GetBookmark(const RecordIndex: Integer): TBookmark;
    function IsValidRecord(const RecordIndex: Integer): Boolean;
    function IsValidField(const FieldIndex: Integer): Boolean;
    
    // Field operations
    function GetField(const FieldIndex: Integer): TField;
    function GetFieldByName(const FieldName: string): TField;
    function GetFieldIndex(const FieldName: string): Integer;
    function GetFieldName(const FieldIndex: Integer): string;
    function GetFieldType(const FieldIndex: Integer): TFieldType;
    function GetFieldSize(const FieldIndex: Integer): Integer;
    function GetFieldDisplayName(const FieldIndex: Integer): string;
    
    // Cell operations
    function GetCellData(const Row, Column: Integer): string;
    function GetCellDataAsString(const Row, Column: Integer): string;
    function GetCellDataAsInteger(const Row, Column: Integer): Integer;
    function GetCellDataAsFloat(const Row, Column: Integer): Double;
    function GetCellDataAsBoolean(const Row, Column: Integer): Boolean;
    function GetCellDataAsDateTime(const Row, Column: Integer): TDateTime;
    function GetCellDataAsVariant(const Row, Column: Integer): Variant;
    
    procedure SetCellData(const Row, Column: Integer; const Value: string);
    procedure SetCellDataAsString(const Row, Column: Integer; const Value: string);
    procedure SetCellDataAsInteger(const Row, Column: Integer; const Value: Integer);
    procedure SetCellDataAsFloat(const Row, Column: Integer; const Value: Double);
    procedure SetCellDataAsBoolean(const Row, Column: Integer; const Value: Boolean);
    procedure SetCellDataAsDateTime(const Row, Column: Integer; const Value: TDateTime);
    procedure SetCellDataAsVariant(const Row, Column: Integer; const Value: Variant);
    
    // Navigation
    function GoToRecord(const RecordIndex: Integer): Boolean;
    function GoToFirstRecord: Boolean;
    function GoToLastRecord: Boolean;
    function GoToNextRecord: Boolean;
    function GoToPreviousRecord: Boolean;
    function GoToRecordByBookmark(const Bookmark: TBookmark): Boolean;
    
    // State checking
    function IsEmpty: Boolean;
    function IsActive: Boolean;
    function CanModify: Boolean;
    function CanInsert: Boolean;
    function CanDelete: Boolean;
    function CanEdit: Boolean;
    function IsEditing: Boolean;
    function IsInserting: Boolean;
    function IsDeleting: Boolean;
    
    // Data source properties
    property DataSource: TDataSource read FDataSource write SetDataSource;
    property Dataset: TDataset read FDataset write SetDataset;
    property CurrentRecord: Integer read FCurrentRecord write SetCurrentRecord;
    property RecordCount: Integer read FRecordCount;
    property FieldCount: Integer read FFieldCount;
    property IsDataChanged: Boolean read FIsDataChanged;
    
    // Events
    property OnDataChanged: TNotifyEvent read FOnDataChanged write FOnDataChanged;
    property OnRecordChanged: TNotifyEvent read FOnRecordChanged write FOnRecordChanged;
    property OnFieldChanged: TNotifyEvent read FOnFieldChanged write FOnFieldChanged;
  end;

implementation

{ TSkiaDBGridData }

constructor TSkiaDBGridData.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFieldList := TList<TField>.Create;
  FRecordList := TList<TBookmark>.Create;
  FCurrentRecord := 0;
  FRecordCount := 0;
  FFieldCount := 0;
  FIsDataChanged := False;
end;

destructor TSkiaDBGridData.Destroy;
begin
  FRecordList.Free;
  FFieldList.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridData.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FDataSource then
      DataSource := nil;
  end;
end;

procedure TSkiaDBGridData.SetDataSource(const Value: TDataSource);
begin
  if FDataSource <> Value then
  begin
    if Assigned(FDataSource) then
    begin
      FDataSource.OnStateChange := nil;
      FDataSource.OnDataChange := nil;
      FDataSource.OnUpdateData := nil;
    end;
    
    FDataSource := Value;
    
    if Assigned(FDataSource) then
    begin
      FDataSource.OnStateChange := DataSourceStateChange;
      FDataSource.OnDataChange := DataSourceDataChange;
      FDataSource.OnUpdateData := DataSourceUpdateData;
      FDataSource.FreeNotification(Self);
    end;
    
    SetDataset(FDataSource.DataSet);
  end;
end;

procedure TSkiaDBGridData.SetDataset(const Value: TDataset);
begin
  if FDataset <> Value then
  begin
    if Assigned(FDataset) then
    begin
      FDataset.AfterOpen := nil;
      FDataset.BeforeClose := nil;
      FDataset.AfterScroll := nil;
      FDataset.AfterPost := nil;
      FDataset.AfterCancel := nil;
      FDataset.AfterDelete := nil;
      FDataset.AfterInsert := nil;
      FDataset.AfterEdit := nil;
    end;
    
    FDataset := Value;
    
    if Assigned(FDataset) then
    begin
      FDataset.AfterOpen := DatasetAfterOpen;
      FDataset.BeforeClose := DatasetBeforeClose;
      FDataset.AfterScroll := DatasetAfterScroll;
      FDataset.AfterPost := DatasetAfterPost;
      FDataset.AfterCancel := DatasetAfterCancel;
      FDataset.AfterDelete := DatasetAfterDelete;
      FDataset.AfterInsert := DatasetAfterInsert;
      FDataset.AfterEdit := DatasetAfterEdit;
      FDataset.FreeNotification(Self);
    end;
    
    Refresh;
  end;
end;

procedure TSkiaDBGridData.SetCurrentRecord(const Value: Integer);
begin
  if FCurrentRecord <> Value then
  begin
    FCurrentRecord := Value;
    if Assigned(FOnRecordChanged) then
      FOnRecordChanged(Self);
  end;
end;

procedure TSkiaDBGridData.DataSourceChange(Sender: TObject);
begin
  SetDataset(FDataSource.DataSet);
end;

procedure TSkiaDBGridData.DataSourceStateChange(Sender: TObject);
begin
  Refresh;
end;

procedure TSkiaDBGridData.DataSourceDataChange(Sender: TObject; Field: TField);
begin
  RefreshCurrentRecord;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.DataSourceUpdateData(Sender: TObject);
begin
  FIsDataChanged := True;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.DatasetAfterOpen(DataSet: TDataSet);
begin
  Refresh;
end;

procedure TSkiaDBGridData.DatasetBeforeClose(DataSet: TDataSet);
begin
  FFieldList.Clear;
  FRecordList.Clear;
  FCurrentRecord := 0;
  FRecordCount := 0;
  FFieldCount := 0;
  FIsDataChanged := False;
end;

procedure TSkiaDBGridData.DatasetAfterScroll(DataSet: TDataSet);
begin
  if Assigned(FDataset) then
    FCurrentRecord := FDataset.RecNo - 1;
  if Assigned(FOnRecordChanged) then
    FOnRecordChanged(Self);
end;

procedure TSkiaDBGridData.DatasetAfterPost(DataSet: TDataSet);
begin
  FIsDataChanged := False;
  RefreshRecords;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.DatasetAfterCancel(DataSet: TDataSet);
begin
  FIsDataChanged := False;
  RefreshCurrentRecord;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.DatasetAfterDelete(DataSet: TDataSet);
begin
  RefreshRecords;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.DatasetAfterInsert(DataSet: TDataSet);
begin
  FIsDataChanged := True;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.DatasetAfterEdit(DataSet: TDataSet);
begin
  FIsDataChanged := True;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.UpdateFieldList;
begin
  FFieldList.Clear;
  if Assigned(FDataset) and FDataset.Active then
  begin
    FDataset.GetFieldList(FFieldList);
    FFieldCount := FFieldList.Count;
  end
  else
    FFieldCount := 0;
end;

procedure TSkiaDBGridData.UpdateRecordList;
begin
  FRecordList.Clear;
  if Assigned(FDataset) and FDataset.Active then
  begin
    FDataset.DisableControls;
    try
      FDataset.First;
      while not FDataset.Eof do
      begin
        FRecordList.Add(FDataset.GetBookmark);
        FDataset.Next;
      end;
      FRecordCount := FRecordList.Count;
    finally
      FDataset.EnableControls;
    end;
  end
  else
    FRecordCount := 0;
end;

procedure TSkiaDBGridData.UpdateRecordCount;
begin
  if Assigned(FDataset) and FDataset.Active then
    FRecordCount := FDataset.RecordCount
  else
    FRecordCount := 0;
end;

procedure TSkiaDBGridData.UpdateFieldCount;
begin
  if Assigned(FDataset) and FDataset.Active then
    FFieldCount := FDataset.FieldCount
  else
    FFieldCount := 0;
end;

// Data operations
procedure TSkiaDBGridData.Refresh;
begin
  UpdateFieldList;
  UpdateRecordList;
  UpdateRecordCount;
  UpdateFieldCount;
  FIsDataChanged := False;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.RefreshFields;
begin
  UpdateFieldList;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.RefreshRecords;
begin
  UpdateRecordList;
  UpdateRecordCount;
  if Assigned(FOnDataChanged) then
    FOnDataChanged(Self);
end;

procedure TSkiaDBGridData.RefreshCurrentRecord;
begin
  if Assigned(FDataset) and FDataset.Active then
    FCurrentRecord := FDataset.RecNo - 1;
  if Assigned(FOnRecordChanged) then
    FOnRecordChanged(Self);
end;

// Record operations
function TSkiaDBGridData.GetRecordCount: Integer;
begin
  Result := FRecordCount;
end;

function TSkiaDBGridData.GetFieldCount: Integer;
begin
  Result := FFieldCount;
end;

function TSkiaDBGridData.GetCurrentRecord: Integer;
begin
  Result := FCurrentRecord;
end;

function TSkiaDBGridData.GetRecordIndex(const Bookmark: TBookmark): Integer;
begin
  Result := FRecordList.IndexOf(Bookmark);
end;

function TSkiaDBGridData.GetBookmark(const RecordIndex: Integer): TBookmark;
begin
  if (RecordIndex >= 0) and (RecordIndex < FRecordList.Count) then
    Result := FRecordList[RecordIndex]
  else
    Result := nil;
end;

function TSkiaDBGridData.IsValidRecord(const RecordIndex: Integer): Boolean;
begin
  Result := (RecordIndex >= 0) and (RecordIndex < FRecordCount);
end;

function TSkiaDBGridData.IsValidField(const FieldIndex: Integer): Boolean;
begin
  Result := (FieldIndex >= 0) and (FieldIndex < FFieldCount);
end;

// Field operations
function TSkiaDBGridData.GetField(const FieldIndex: Integer): TField;
begin
  if IsValidField(FieldIndex) then
    Result := FFieldList[FieldIndex]
  else
    Result := nil;
end;

function TSkiaDBGridData.GetFieldByName(const FieldName: string): TField;
begin
  if Assigned(FDataset) and FDataset.Active then
    Result := FDataset.FindField(FieldName)
  else
    Result := nil;
end;

function TSkiaDBGridData.GetFieldIndex(const FieldName: string): Integer;
var
  Field: TField;
begin
  Field := GetFieldByName(FieldName);
  if Assigned(Field) then
    Result := FFieldList.IndexOf(Field)
  else
    Result := -1;
end;

function TSkiaDBGridData.GetFieldName(const FieldIndex: Integer): string;
var
  Field: TField;
begin
  Field := GetField(FieldIndex);
  if Assigned(Field) then
    Result := Field.FieldName
  else
    Result := '';
end;

function TSkiaDBGridData.GetFieldType(const FieldIndex: Integer): TFieldType;
var
  Field: TField;
begin
  Field := GetField(FieldIndex);
  if Assigned(Field) then
    Result := Field.DataType
  else
    Result := ftUnknown;
end;

function TSkiaDBGridData.GetFieldSize(const FieldIndex: Integer): Integer;
var
  Field: TField;
begin
  Field := GetField(FieldIndex);
  if Assigned(Field) then
    Result := Field.Size
  else
    Result := 0;
end;

function TSkiaDBGridData.GetFieldDisplayName(const FieldIndex: Integer): string;
var
  Field: TField;
begin
  Field := GetField(FieldIndex);
  if Assigned(Field) then
    Result := Field.DisplayName
  else
    Result := '';
end;

// Cell operations
function TSkiaDBGridData.GetCellData(const Row, Column: Integer): string;
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) then
      Result := Field.AsString
    else
      Result := '';
  end
  else
    Result := '';
end;

function TSkiaDBGridData.GetCellDataAsString(const Row, Column: Integer): string;
begin
  Result := GetCellData(Row, Column);
end;

function TSkiaDBGridData.GetCellDataAsInteger(const Row, Column: Integer): Integer;
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) then
      Result := Field.AsInteger
    else
      Result := 0;
  end
  else
    Result := 0;
end;

function TSkiaDBGridData.GetCellDataAsFloat(const Row, Column: Integer): Double;
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) then
      Result := Field.AsFloat
    else
      Result := 0.0;
  end
  else
    Result := 0.0;
end;

function TSkiaDBGridData.GetCellDataAsBoolean(const Row, Column: Integer): Boolean;
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) then
      Result := Field.AsBoolean
    else
      Result := False;
  end
  else
    Result := False;
end;

function TSkiaDBGridData.GetCellDataAsDateTime(const Row, Column: Integer): TDateTime;
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) then
      Result := Field.AsDateTime
    else
      Result := 0.0;
  end
  else
    Result := 0.0;
end;

function TSkiaDBGridData.GetCellDataAsVariant(const Row, Column: Integer): Variant;
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) then
      Result := Field.Value
    else
      Result := Null;
  end
  else
    Result := Null;
end;

procedure TSkiaDBGridData.SetCellData(const Row, Column: Integer; const Value: string);
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) and Field.CanModify then
    begin
      Field.AsString := Value;
      FIsDataChanged := True;
    end;
  end;
end;

procedure TSkiaDBGridData.SetCellDataAsString(const Row, Column: Integer; const Value: string);
begin
  SetCellData(Row, Column, Value);
end;

procedure TSkiaDBGridData.SetCellDataAsInteger(const Row, Column: Integer; const Value: Integer);
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) and Field.CanModify then
    begin
      Field.AsInteger := Value;
      FIsDataChanged := True;
    end;
  end;
end;

procedure TSkiaDBGridData.SetCellDataAsFloat(const Row, Column: Integer; const Value: Double);
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) and Field.CanModify then
    begin
      Field.AsFloat := Value;
      FIsDataChanged := True;
    end;
  end;
end;

procedure TSkiaDBGridData.SetCellDataAsBoolean(const Row, Column: Integer; const Value: Boolean);
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) and Field.CanModify then
    begin
      Field.AsBoolean := Value;
      FIsDataChanged := True;
    end;
  end;
end;

procedure TSkiaDBGridData.SetCellDataAsDateTime(const Row, Column: Integer; const Value: TDateTime);
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) and Field.CanModify then
    begin
      Field.AsDateTime := Value;
      FIsDataChanged := True;
    end;
  end;
end;

procedure TSkiaDBGridData.SetCellDataAsVariant(const Row, Column: Integer; const Value: Variant);
var
  Field: TField;
begin
  if IsValidRecord(Row) and IsValidField(Column) then
  begin
    Field := GetField(Column);
    if Assigned(Field) and Field.CanModify then
    begin
      Field.Value := Value;
      FIsDataChanged := True;
    end;
  end;
end;

// Navigation
function TSkiaDBGridData.GoToRecord(const RecordIndex: Integer): Boolean;
begin
  Result := False;
  if IsValidRecord(RecordIndex) and Assigned(FDataset) and FDataset.Active then
  begin
    FDataset.RecNo := RecordIndex + 1;
    FCurrentRecord := RecordIndex;
    Result := True;
  end;
end;

function TSkiaDBGridData.GoToFirstRecord: Boolean;
begin
  Result := False;
  if Assigned(FDataset) and FDataset.Active then
  begin
    FDataset.First;
    FCurrentRecord := 0;
    Result := True;
  end;
end;

function TSkiaDBGridData.GoToLastRecord: Boolean;
begin
  Result := False;
  if Assigned(FDataset) and FDataset.Active then
  begin
    FDataset.Last;
    FCurrentRecord := FRecordCount - 1;
    Result := True;
  end;
end;

function TSkiaDBGridData.GoToNextRecord: Boolean;
begin
  Result := False;
  if Assigned(FDataset) and FDataset.Active and not FDataset.Eof then
  begin
    FDataset.Next;
    Inc(FCurrentRecord);
    Result := True;
  end;
end;

function TSkiaDBGridData.GoToPreviousRecord: Boolean;
begin
  Result := False;
  if Assigned(FDataset) and FDataset.Active and not FDataset.Bof then
  begin
    FDataset.Prior;
    Dec(FCurrentRecord);
    Result := True;
  end;
end;

function TSkiaDBGridData.GoToRecordByBookmark(const Bookmark: TBookmark): Boolean;
begin
  Result := False;
  if Assigned(FDataset) and FDataset.Active and Assigned(Bookmark) then
  begin
    FDataset.GotoBookmark(Bookmark);
    FCurrentRecord := GetRecordIndex(Bookmark);
    Result := True;
  end;
end;

// State checking
function TSkiaDBGridData.IsEmpty: Boolean;
begin
  Result := (FRecordCount = 0) or (not Assigned(FDataset)) or (not FDataset.Active);
end;

function TSkiaDBGridData.IsActive: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active;
end;

function TSkiaDBGridData.CanModify: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and FDataset.CanModify;
end;

function TSkiaDBGridData.CanInsert: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and FDataset.CanModify;
end;

function TSkiaDBGridData.CanDelete: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and FDataset.CanModify;
end;

function TSkiaDBGridData.CanEdit: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and FDataset.CanModify;
end;

function TSkiaDBGridData.IsEditing: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and FDataset.State in [dsEdit, dsInsert];
end;

function TSkiaDBGridData.IsInserting: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and (FDataset.State = dsInsert);
end;

function TSkiaDBGridData.IsDeleting: Boolean;
begin
  Result := Assigned(FDataset) and FDataset.Active and (FDataset.State = dsDelete);
end;

end.