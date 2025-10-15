unit SKDBGrid.DataLink;

interface

uses
  System.Classes,
  Data.DB;

type
  TSkDBGridDataChangeEvent = procedure of object;

  TSkDBGridLink = class(TDataLink)
  private
    FOnActiveChanged: TSkDBGridDataChangeEvent;
    FOnLayoutChanged: TSkDBGridDataChangeEvent;
    FOnDataChanged: TSkDBGridDataChangeEvent;
    FOnScrolled: TSkDBGridDataChangeEvent;
    function GetDataSource: TDataSource;
    procedure SetDataSource(const Value: TDataSource);
  protected
    procedure ActiveChanged; override;
    procedure DataSetChanged; override;
    procedure DataSetScrolled(Distance: Integer); override;
    procedure RecordChanged(Field: TField); override;
  public
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    function IsActive: Boolean;
    function RecordCountSafe: Integer;
    function GetFieldByNameSafe(const AFieldName: string): TField;
    function GetFieldValueAsString(const AFieldName: string): string;
    function SaveBookmark: TBookmark;
    procedure RestoreBookmark(const ABookmark: TBookmark);
    procedure DisableEnableControlsSafely(const ADisable: Boolean);
  public
    property OnActiveChanged: TSkDBGridDataChangeEvent read FOnActiveChanged write FOnActiveChanged;
    property OnLayoutChanged: TSkDBGridDataChangeEvent read FOnLayoutChanged write FOnLayoutChanged;
    property OnDataChanged: TSkDBGridDataChangeEvent read FOnDataChanged write FOnDataChanged;
    property OnScrolled: TSkDBGridDataChangeEvent read FOnScrolled write FOnScrolled;
  end;

implementation

{ TSkDBGridLink }

procedure TSkDBGridLink.ActiveChanged;
begin
  inherited;
  if Assigned(FOnActiveChanged) then FOnActiveChanged();
end;

procedure TSkDBGridLink.DataSetChanged;
begin
  inherited;
  if Assigned(FOnLayoutChanged) then FOnLayoutChanged();
  if Assigned(FOnDataChanged) then FOnDataChanged();
end;

procedure TSkDBGridLink.DataSetScrolled(Distance: Integer);
begin
  inherited;
  if Assigned(FOnScrolled) then FOnScrolled();
end;

procedure TSkDBGridLink.DisableEnableControlsSafely(const ADisable: Boolean);
begin
  if (DataSet <> nil) then
  begin
    if ADisable then DataSet.DisableControls else DataSet.EnableControls;
  end;
end;

function TSkDBGridLink.GetDataSource: TDataSource;
begin
  Result := inherited DataSource;
end;

function TSkDBGridLink.GetFieldByNameSafe(const AFieldName: string): TField;
begin
  Result := nil;
  if (DataSet <> nil) and (AFieldName <> '') then
  begin
    try
      Result := DataSet.FieldByName(AFieldName);
    except
      Result := nil;
    end;
  end;
end;

function TSkDBGridLink.GetFieldValueAsString(const AFieldName: string): string;
var
  F: TField;
begin
  F := GetFieldByNameSafe(AFieldName);
  if F <> nil then
    Result := F.AsString
  else
    Result := '';
end;

function TSkDBGridLink.IsActive: Boolean;
begin
  Result := (DataSource <> nil) and (DataSet <> nil) and DataSet.Active;
end;

function TSkDBGridLink.RecordCountSafe: Integer;
begin
  if (DataSet <> nil) then
  begin
    try
      Result := DataSet.RecordCount;
    except
      Result := 0;
    end;
  end
  else
    Result := 0;
end;

procedure TSkDBGridLink.RecordChanged(Field: TField);
begin
  inherited;
  if Assigned(FOnDataChanged) then FOnDataChanged();
end;

procedure TSkDBGridLink.RestoreBookmark(const ABookmark: TBookmark);
begin
  if (DataSet <> nil) and (ABookmark <> nil) then
  begin
    try
      DataSet.GotoBookmark(ABookmark);
    finally
      DataSet.FreeBookmark(ABookmark);
    end;
  end;
end;

function TSkDBGridLink.SaveBookmark: TBookmark;
begin
  Result := nil;
  if (DataSet <> nil) and DataSet.Active then
    Result := DataSet.GetBookmark;
end;

procedure TSkDBGridLink.SetDataSource(const Value: TDataSource);
begin
  inherited DataSource := Value;
end;

end.
