unit SkiaDBGrid.DataBinding;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, DB, Variants, Generics.Collections,
  SkiaDBGrid.Base;

type
  // Enhanced data link for Skia DBGrid
  TSkiaDBGridDataLink = class(TDataLink)
  private
    FGrid: TSkiaDBGridBase;
    FFieldCount: Integer;
    FFieldMap: TList<Integer>;
    FModified: Boolean;
    FInUpdateData: Boolean;
    FSparseMap: Boolean;
    FLayoutFromDataset: Boolean;
    procedure SetLayoutFromDataset(const Value: Boolean);
  protected
    procedure ActiveChanged; override;
    procedure DataSetChanged; override;
    procedure DataSetScrolled(Distance: Integer); override;
    procedure FocusControl(Field: TFieldRef); override;
    procedure EditingChanged; override;
    procedure LayoutChanged; override;
    procedure RecordChanged(Field: TField); override;
    procedure UpdateData; override;
    function GetDefaultFields: Boolean; virtual;
    procedure BuildFieldMap;
    procedure ClearFieldMap;
    function GetMappedIndex(ColIndex: Integer): Integer;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    function AddMapping(const FieldName: string): Boolean;
    procedure ClearMapping;
    procedure Reset;
    
    property DefaultFields: Boolean read GetDefaultFields;
    property FieldCount: Integer read FFieldCount;
    property FieldMap: TList<Integer> read FFieldMap;
    property Grid: TSkiaDBGridBase read FGrid;
    property LayoutFromDataset: Boolean read FLayoutFromDataset write SetLayoutFromDataset;
    property SparseMap: Boolean read FSparseMap write FSparseMap;
  end;

  // Field mapping for automatic column generation
  TSkiaDBGridFieldMapper = class
  private
    FGrid: TSkiaDBGridBase;
    FDataLink: TSkiaDBGridDataLink;
    FAutoCreateColumns: Boolean;
    FFieldTypes: TDictionary<TFieldType, TSkiaDBGridColumnType>;
    procedure InitializeFieldTypes;
    function GetColumnTypeFromField(Field: TField): TSkiaDBGridColumnType;
    function GetAlignmentFromField(Field: TField): TAlignment;
  public
    constructor Create(AGrid: TSkiaDBGridBase; ADataLink: TSkiaDBGridDataLink);
    destructor Destroy; override;
    
    procedure CreateColumnsFromDataSet;
    procedure UpdateColumnProperties;
    procedure MapFieldToColumn(Field: TField; Column: TSkiaDBGridColumn);
    
    property AutoCreateColumns: Boolean read FAutoCreateColumns write FAutoCreateColumns;
  end;

  // Data validation and editing support
  TSkiaDBGridValidator = class
  private
    FGrid: TSkiaDBGridBase;
    FValidationRules: TDictionary<string, TFunc<Variant, Boolean>>;
    FErrorMessages: TDictionary<string, string>;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure AddValidationRule(const FieldName: string; Rule: TFunc<Variant, Boolean>; 
      const ErrorMessage: string = '');
    procedure RemoveValidationRule(const FieldName: string);
    function ValidateField(const FieldName: string; const Value: Variant): Boolean;
    function GetValidationError(const FieldName: string): string;
    procedure ClearValidationRules;
  end;

  // Data filtering and searching
  TSkiaDBGridFilter = class
  private
    FGrid: TSkiaDBGridBase;
    FFilterText: string;
    FFilterFields: TStringList;
    FCaseSensitive: Boolean;
    FWholeWords: Boolean;
    FUseRegEx: Boolean;
    FOriginalFilter: string;
    procedure ApplyFilter;
    procedure RestoreFilter;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure SetFilter(const FilterText: string; Fields: array of string);
    procedure ClearFilter;
    procedure QuickSearch(const SearchText: string);
    
    property FilterText: string read FFilterText;
    property FilterFields: TStringList read FFilterFields;
    property CaseSensitive: Boolean read FCaseSensitive write FCaseSensitive;
    property WholeWords: Boolean read FWholeWords write FWholeWords;
    property UseRegEx: Boolean read FUseRegEx write FUseRegEx;
  end;

  // Data export functionality
  TSkiaDBGridExportFormat = (efCSV, efXML, efJSON, efExcel, efPDF);
  
  TSkiaDBGridExporter = class
  private
    FGrid: TSkiaDBGridBase;
    FIncludeHeaders: Boolean;
    FSelectedRowsOnly: Boolean;
    FVisibleColumnsOnly: Boolean;
    procedure ExportToCSV(const FileName: string);
    procedure ExportToXML(const FileName: string);
    procedure ExportToJSON(const FileName: string);
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    
    procedure ExportData(const FileName: string; Format: TSkiaDBGridExportFormat);
    procedure ExportToStream(Stream: TStream; Format: TSkiaDBGridExportFormat);
    function GetExportData(Format: TSkiaDBGridExportFormat): string;
    
    property IncludeHeaders: Boolean read FIncludeHeaders write FIncludeHeaders;
    property SelectedRowsOnly: Boolean read FSelectedRowsOnly write FSelectedRowsOnly;
    property VisibleColumnsOnly: Boolean read FVisibleColumnsOnly write FVisibleColumnsOnly;
  end;

  // Data import functionality
  TSkiaDBGridImporter = class
  private
    FGrid: TSkiaDBGridBase;
    FCreateMissingFields: Boolean;
    FUpdateExistingRecords: Boolean;
    FKeyFields: TStringList;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure ImportFromCSV(const FileName: string);
    procedure ImportFromXML(const FileName: string);
    procedure ImportFromJSON(const FileName: string);
    procedure ImportFromStream(Stream: TStream; Format: TSkiaDBGridExportFormat);
    
    property CreateMissingFields: Boolean read FCreateMissingFields write FCreateMissingFields;
    property UpdateExistingRecords: Boolean read FUpdateExistingRecords write FUpdateExistingRecords;
    property KeyFields: TStringList read FKeyFields;
  end;

  // Advanced sorting support
  TSkiaDBGridSortManager = class
  private
    FGrid: TSkiaDBGridBase;
    FSortColumns: TList<TSkiaDBGridColumn>;
    FSortOrders: TList<TSkiaDBGridSortOrder>;
    FMultiColumnSort: Boolean;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    procedure AddSortColumn(Column: TSkiaDBGridColumn; Order: TSkiaDBGridSortOrder);
    procedure RemoveSortColumn(Column: TSkiaDBGridColumn);
    procedure ClearSort;
    procedure ApplySort;
    function IsSorted(Column: TSkiaDBGridColumn): Boolean;
    function GetSortOrder(Column: TSkiaDBGridColumn): TSkiaDBGridSortOrder;
    
    property MultiColumnSort: Boolean read FMultiColumnSort write FMultiColumnSort;
    property SortColumns: TList<TSkiaDBGridColumn> read FSortColumns;
    property SortOrders: TList<TSkiaDBGridSortOrder> read FSortOrders;
  end;

implementation

uses
  {$IFDEF MSWINDOWS}
  ComObj,
  {$ENDIF}
  StrUtils, RegularExpressions;

{ TSkiaDBGridDataLink }

constructor TSkiaDBGridDataLink.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FFieldMap := TList<Integer>.Create;
  FLayoutFromDataset := True;
  VisualControl := True;
end;

destructor TSkiaDBGridDataLink.Destroy;
begin
  ClearFieldMap;
  FFieldMap.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridDataLink.ActiveChanged;
begin
  ClearFieldMap;
  if Active and FLayoutFromDataset then
    LayoutChanged
  else
    FGrid.Invalidate;
end;

function TSkiaDBGridDataLink.AddMapping(const FieldName: string): Boolean;
var
  Field: TField;
  FieldNo: Integer;
begin
  Result := False;
  if not Active then Exit;
  
  Field := DataSet.FindField(FieldName);
  if Assigned(Field) then
  begin
    FieldNo := Field.Index;
    FFieldMap.Add(FieldNo);
    Inc(FFieldCount);
    Result := True;
  end;
end;

procedure TSkiaDBGridDataLink.BuildFieldMap;
var
  I: Integer;
  Field: TField;
begin
  if not Active then Exit;
  
  ClearFieldMap;
  
  if FLayoutFromDataset then
  begin
    // Build map from all visible fields
    for I := 0 to DataSet.FieldCount - 1 do
    begin
      Field := DataSet.Fields[I];
      if Field.Visible then
      begin
        FFieldMap.Add(I);
        Inc(FFieldCount);
      end;
    end;
  end
  else
  begin
    // Build map from grid columns
    for I := 0 to FGrid.Columns.Count - 1 do
    begin
      Field := FGrid.Columns[I].GetField;
      if Assigned(Field) then
      begin
        FFieldMap.Add(Field.Index);
        Inc(FFieldCount);
      end
      else
      begin
        FFieldMap.Add(-1); // Invalid field
        Inc(FFieldCount);
      end;
    end;
  end;
  
  FSparseMap := FFieldCount <> DataSet.FieldCount;
end;

procedure TSkiaDBGridDataLink.ClearFieldMap;
begin
  FFieldMap.Clear;
  FFieldCount := 0;
  FSparseMap := False;
end;

procedure TSkiaDBGridDataLink.ClearMapping;
begin
  ClearFieldMap;
end;

procedure TSkiaDBGridDataLink.DataSetChanged;
begin
  if not FInUpdateData then
  begin
    BuildFieldMap;
    FGrid.Invalidate;
  end;
end;

procedure TSkiaDBGridDataLink.DataSetScrolled(Distance: Integer);
begin
  FGrid.Invalidate;
end;

procedure TSkiaDBGridDataLink.EditingChanged;
begin
  FGrid.Invalidate;
end;

procedure TSkiaDBGridDataLink.FocusControl(Field: TFieldRef);
begin
  if Assigned(Field) and Assigned(Field^) then
  begin
    // Focus the column containing this field
    // Implementation depends on the specific grid
  end;
end;

function TSkiaDBGridDataLink.GetDefaultFields: Boolean;
begin
  Result := FLayoutFromDataset;
end;

function TSkiaDBGridDataLink.GetMappedIndex(ColIndex: Integer): Integer;
begin
  Result := -1;
  if (ColIndex >= 0) and (ColIndex < FFieldMap.Count) then
    Result := FFieldMap[ColIndex];
end;

procedure TSkiaDBGridDataLink.LayoutChanged;
begin
  BuildFieldMap;
  if FLayoutFromDataset and Assigned(FGrid) then
  begin
    // Auto-create columns from dataset fields
    // This will be handled by the field mapper
  end;
  FGrid.Invalidate;
end;

procedure TSkiaDBGridDataLink.RecordChanged(Field: TField);
begin
  FGrid.Invalidate;
end;

procedure TSkiaDBGridDataLink.Reset;
begin
  if FModified then
  begin
    RecordChanged(nil);
    FModified := False;
  end;
end;

procedure TSkiaDBGridDataLink.SetLayoutFromDataset(const Value: Boolean);
begin
  if FLayoutFromDataset <> Value then
  begin
    FLayoutFromDataset := Value;
    if Active then
      LayoutChanged;
  end;
end;

procedure TSkiaDBGridDataLink.UpdateData;
begin
  FInUpdateData := True;
  try
    // Update modified data
    if FModified then
    begin
      // Implementation for updating modified cell data
      FModified := False;
    end;
  finally
    FInUpdateData := False;
  end;
end;

{ TSkiaDBGridFieldMapper }

constructor TSkiaDBGridFieldMapper.Create(AGrid: TSkiaDBGridBase; ADataLink: TSkiaDBGridDataLink);
begin
  inherited Create;
  FGrid := AGrid;
  FDataLink := ADataLink;
  FAutoCreateColumns := True;
  FFieldTypes := TDictionary<TFieldType, TSkiaDBGridColumnType>.Create;
  InitializeFieldTypes;
end;

destructor TSkiaDBGridFieldMapper.Destroy;
begin
  FFieldTypes.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridFieldMapper.CreateColumnsFromDataSet;
var
  I: Integer;
  Field: TField;
  Column: TSkiaDBGridColumn;
begin
  if not FAutoCreateColumns or not FDataLink.Active then
    Exit;
    
  FGrid.BeginUpdate;
  try
    // Clear existing columns if layout from dataset
    if FDataLink.LayoutFromDataset then
      FGrid.Columns.Clear;
      
    // Create columns for each visible field
    for I := 0 to FDataLink.DataSet.FieldCount - 1 do
    begin
      Field := FDataLink.DataSet.Fields[I];
      if Field.Visible then
      begin
        Column := FGrid.Columns.Add;
        MapFieldToColumn(Field, Column);
      end;
    end;
    
  finally
    FGrid.EndUpdate;
  end;
end;

function TSkiaDBGridFieldMapper.GetAlignmentFromField(Field: TField): TAlignment;
begin
  case Field.DataType of
    ftSmallint, ftInteger, ftWord, ftFloat, ftCurrency, ftBCD,
    ftFMTBcd, ftAutoInc, ftLargeint, ftSingle, ftExtended:
      Result := taRightJustify;
    ftBoolean:
      Result := taCenter;
  else
    Result := taLeftJustify;
  end;
end;

function TSkiaDBGridFieldMapper.GetColumnTypeFromField(Field: TField): TSkiaDBGridColumnType;
begin
  if FFieldTypes.TryGetValue(Field.DataType, Result) then
    Exit;
    
  // Default mapping
  case Field.DataType of
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint:
      Result := ctNumber;
    ftFloat, ftCurrency, ftBCD, ftFMTBcd, ftSingle, ftExtended:
      Result := ctNumber;
    ftDate, ftTime, ftDateTime, ftTimeStamp:
      Result := ctDate;
    ftBoolean:
      Result := ctBoolean;
    ftMemo, ftFmtMemo, ftWideMemo:
      Result := ctMemo;
    ftBlob, ftGraphic:
      Result := ctImage;
  else
    Result := ctText;
  end;
end;

procedure TSkiaDBGridFieldMapper.InitializeFieldTypes;
begin
  // Initialize field type mappings
  FFieldTypes.Add(ftString, ctText);
  FFieldTypes.Add(ftWideString, ctText);
  FFieldTypes.Add(ftFixedChar, ctText);
  FFieldTypes.Add(ftFixedWideChar, ctText);
  FFieldTypes.Add(ftSmallint, ctNumber);
  FFieldTypes.Add(ftInteger, ctNumber);
  FFieldTypes.Add(ftWord, ctNumber);
  FFieldTypes.Add(ftBoolean, ctBoolean);
  FFieldTypes.Add(ftFloat, ctNumber);
  FFieldTypes.Add(ftCurrency, ctNumber);
  FFieldTypes.Add(ftBCD, ctNumber);
  FFieldTypes.Add(ftDate, ctDate);
  FFieldTypes.Add(ftTime, ctDate);
  FFieldTypes.Add(ftDateTime, ctDate);
  FFieldTypes.Add(ftAutoInc, ctNumber);
  FFieldTypes.Add(ftBlob, ctImage);
  FFieldTypes.Add(ftMemo, ctMemo);
  FFieldTypes.Add(ftGraphic, ctImage);
  FFieldTypes.Add(ftFmtMemo, ctMemo);
  FFieldTypes.Add(ftFixedChar, ctText);
  FFieldTypes.Add(ftWideString, ctText);
  FFieldTypes.Add(ftLargeint, ctNumber);
  FFieldTypes.Add(ftADT, ctText);
  FFieldTypes.Add(ftArray, ctText);
  FFieldTypes.Add(ftReference, ctText);
  FFieldTypes.Add(ftDataSet, ctText);
  FFieldTypes.Add(ftOraBlob, ctImage);
  FFieldTypes.Add(ftOraClob, ctMemo);
  FFieldTypes.Add(ftVariant, ctText);
  FFieldTypes.Add(ftInterface, ctText);
  FFieldTypes.Add(ftIDispatch, ctText);
  FFieldTypes.Add(ftGuid, ctText);
  FFieldTypes.Add(ftTimeStamp, ctDate);
  FFieldTypes.Add(ftFMTBcd, ctNumber);
  FFieldTypes.Add(ftFixedWideChar, ctText);
  FFieldTypes.Add(ftWideMemo, ctMemo);
  FFieldTypes.Add(ftOraTimeStamp, ctDate);
  FFieldTypes.Add(ftOraInterval, ctText);
  FFieldTypes.Add(ftLongWord, ctNumber);
  FFieldTypes.Add(ftShortint, ctNumber);
  FFieldTypes.Add(ftByte, ctNumber);
  FFieldTypes.Add(ftExtended, ctNumber);
  FFieldTypes.Add(ftConnection, ctText);
  FFieldTypes.Add(ftParams, ctText);
  FFieldTypes.Add(ftStream, ctText);
  FFieldTypes.Add(ftTimeStampOffset, ctDate);
  FFieldTypes.Add(ftObject, ctText);
  FFieldTypes.Add(ftSingle, ctNumber);
end;

procedure TSkiaDBGridFieldMapper.MapFieldToColumn(Field: TField; Column: TSkiaDBGridColumn);
begin
  Column.FieldName := Field.FieldName;
  Column.Title := Field.DisplayLabel;
  Column.Width := Max(Field.DisplayWidth * 8, 50); // Approximate width
  Column.ReadOnly := Field.ReadOnly;
  Column.ColumnType := GetColumnTypeFromField(Field);
  Column.Alignment := GetAlignmentFromField(Field);
  Column.Visible := Field.Visible;
end;

procedure TSkiaDBGridFieldMapper.UpdateColumnProperties;
var
  I: Integer;
  Column: TSkiaDBGridColumn;
  Field: TField;
begin
  for I := 0 to FGrid.Columns.Count - 1 do
  begin
    Column := FGrid.Columns[I];
    Field := Column.GetField;
    if Assigned(Field) then
      MapFieldToColumn(Field, Column);
  end;
end;

{ TSkiaDBGridValidator }

constructor TSkiaDBGridValidator.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FValidationRules := TDictionary<string, TFunc<Variant, Boolean>>.Create;
  FErrorMessages := TDictionary<string, string>.Create;
end;

destructor TSkiaDBGridValidator.Destroy;
begin
  FErrorMessages.Free;
  FValidationRules.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridValidator.AddValidationRule(const FieldName: string;
  Rule: TFunc<Variant, Boolean>; const ErrorMessage: string);
begin
  FValidationRules.AddOrSetValue(FieldName, Rule);
  if ErrorMessage <> '' then
    FErrorMessages.AddOrSetValue(FieldName, ErrorMessage)
  else
    FErrorMessages.AddOrSetValue(FieldName, 'Invalid value for field ' + FieldName);
end;

procedure TSkiaDBGridValidator.ClearValidationRules;
begin
  FValidationRules.Clear;
  FErrorMessages.Clear;
end;

function TSkiaDBGridValidator.GetValidationError(const FieldName: string): string;
begin
  if not FErrorMessages.TryGetValue(FieldName, Result) then
    Result := 'Validation error';
end;

procedure TSkiaDBGridValidator.RemoveValidationRule(const FieldName: string);
begin
  FValidationRules.Remove(FieldName);
  FErrorMessages.Remove(FieldName);
end;

function TSkiaDBGridValidator.ValidateField(const FieldName: string;
  const Value: Variant): Boolean;
var
  Rule: TFunc<Variant, Boolean>;
begin
  Result := True;
  if FValidationRules.TryGetValue(FieldName, Rule) then
    Result := Rule(Value);
end;

{ TSkiaDBGridFilter }

constructor TSkiaDBGridFilter.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FFilterFields := TStringList.Create;
  FCaseSensitive := False;
  FWholeWords := False;
  FUseRegEx := False;
end;

destructor TSkiaDBGridFilter.Destroy;
begin
  FFilterFields.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridFilter.ApplyFilter;
var
  Filter: string;
  I: Integer;
  FieldFilter: string;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) then
    Exit;
    
  if FFilterText = '' then
  begin
    RestoreFilter;
    Exit;
  end;
  
  // Store original filter
  if FOriginalFilter = '' then
    FOriginalFilter := FGrid.DataSource.DataSet.Filter;
    
  Filter := '';
  
  if FUseRegEx then
  begin
    // Regular expression filtering (database dependent)
    // This is a simplified implementation
    for I := 0 to FFilterFields.Count - 1 do
    begin
      if I > 0 then
        Filter := Filter + ' OR ';
      Filter := Filter + Format('%s LIKE ''%s''', [FFilterFields[I], FFilterText]);
    end;
  end
  else
  begin
    // Standard SQL LIKE filtering
    for I := 0 to FFilterFields.Count - 1 do
    begin
      if I > 0 then
        Filter := Filter + ' OR ';
        
      if FWholeWords then
        FieldFilter := FFilterText
      else
        FieldFilter := '*' + FFilterText + '*';
        
      if FCaseSensitive then
        Filter := Filter + Format('%s LIKE ''%s''', [FFilterFields[I], FieldFilter])
      else
        Filter := Filter + Format('UPPER(%s) LIKE UPPER(''%s'')', [FFilterFields[I], FieldFilter]);
    end;
  end;
  
  FGrid.DataSource.DataSet.Filter := Filter;
  FGrid.DataSource.DataSet.Filtered := True;
end;

procedure TSkiaDBGridFilter.ClearFilter;
begin
  FFilterText := '';
  RestoreFilter;
end;

procedure TSkiaDBGridFilter.QuickSearch(const SearchText: string);
var
  I: Integer;
begin
  FFilterFields.Clear;
  
  // Add all visible text columns to filter
  for I := 0 to FGrid.Columns.Count - 1 do
  begin
    if FGrid.Columns[I].Visible and (FGrid.Columns[I].ColumnType = ctText) then
      FFilterFields.Add(FGrid.Columns[I].FieldName);
  end;
  
  SetFilter(SearchText, []);
end;

procedure TSkiaDBGridFilter.RestoreFilter;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) then
    Exit;
    
  FGrid.DataSource.DataSet.Filter := FOriginalFilter;
  FGrid.DataSource.DataSet.Filtered := FOriginalFilter <> '';
  FOriginalFilter := '';
end;

procedure TSkiaDBGridFilter.SetFilter(const FilterText: string; Fields: array of string);
var
  I: Integer;
begin
  FFilterText := FilterText;
  FFilterFields.Clear;
  
  for I := Low(Fields) to High(Fields) do
    FFilterFields.Add(Fields[I]);
    
  ApplyFilter;
end;

{ TSkiaDBGridExporter }

constructor TSkiaDBGridExporter.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FIncludeHeaders := True;
  FSelectedRowsOnly := False;
  FVisibleColumnsOnly := True;
end;

procedure TSkiaDBGridExporter.ExportData(const FileName: string;
  Format: TSkiaDBGridExportFormat);
begin
  case Format of
    efCSV: ExportToCSV(FileName);
    efXML: ExportToXML(FileName);
    efJSON: ExportToJSON(FileName);
    efExcel: raise Exception.Create('Excel export not implemented');
    efPDF: raise Exception.Create('PDF export not implemented');
  end;
end;

procedure TSkiaDBGridExporter.ExportToCSV(const FileName: string);
var
  CSV: TStringList;
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  HeaderLine: string;
  DataLine: string;
  Field: TField;
  Bookmark: TBookmark;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  CSV := TStringList.Create;
  try
    Columns := FGrid.GetVisibleColumns;
    try
      // Write header
      if FIncludeHeaders then
      begin
        HeaderLine := '';
        for I := 0 to Columns.Count - 1 do
        begin
          if I > 0 then
            HeaderLine := HeaderLine + ',';
          HeaderLine := HeaderLine + '"' + StringReplace(Columns[I].Title, '"', '""', [rfReplaceAll]) + '"';
        end;
        CSV.Add(HeaderLine);
      end;
      
      // Write data
      Bookmark := FGrid.DataSource.DataSet.GetBookmark;
      try
        FGrid.DataSource.DataSet.First;
        J := 0;
        while not FGrid.DataSource.DataSet.Eof do
        begin
          // Check if we should export this row
          if FSelectedRowsOnly and not FGrid.IsRowSelected(J) then
          begin
            FGrid.DataSource.DataSet.Next;
            Inc(J);
            Continue;
          end;
          
          DataLine := '';
          for I := 0 to Columns.Count - 1 do
          begin
            Column := Columns[I];
            Field := Column.GetField;
            
            if I > 0 then
              DataLine := DataLine + ',';
              
            if Assigned(Field) then
              DataLine := DataLine + '"' + StringReplace(Field.AsString, '"', '""', [rfReplaceAll]) + '"'
            else
              DataLine := DataLine + '""';
          end;
          CSV.Add(DataLine);
          FGrid.DataSource.DataSet.Next;
          Inc(J);
        end;
        
      finally
        if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
          FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
        FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
      end;
      
    finally
      Columns.Free;
    end;
    
    CSV.SaveToFile(FileName);
    
  finally
    CSV.Free;
  end;
end;

procedure TSkiaDBGridExporter.ExportToJSON(const FileName: string);
var
  JSON: TStringList;
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  Field: TField;
  Bookmark: TBookmark;
  RowData: string;
  FieldValue: string;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  JSON := TStringList.Create;
  try
    Columns := FGrid.GetVisibleColumns;
    try
      JSON.Add('[');
      
      Bookmark := FGrid.DataSource.DataSet.GetBookmark;
      try
        FGrid.DataSource.DataSet.First;
        J := 0;
        while not FGrid.DataSource.DataSet.Eof do
        begin
          // Check if we should export this row
          if FSelectedRowsOnly and not FGrid.IsRowSelected(J) then
          begin
            FGrid.DataSource.DataSet.Next;
            Inc(J);
            Continue;
          end;
          
          if J > 0 then
            JSON.Add(',');
            
          RowData := '  {';
          for I := 0 to Columns.Count - 1 do
          begin
            Column := Columns[I];
            Field := Column.GetField;
            
            if I > 0 then
              RowData := RowData + ',';
              
            if Assigned(Field) then
            begin
              FieldValue := StringReplace(Field.AsString, '"', '\"', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, #13#10, '\n', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, #13, '\n', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, #10, '\n', [rfReplaceAll]);
            end
            else
              FieldValue := '';
              
            RowData := RowData + Format('"%s":"%s"', [Column.FieldName, FieldValue]);
          end;
          RowData := RowData + '}';
          JSON.Add(RowData);
          
          FGrid.DataSource.DataSet.Next;
          Inc(J);
        end;
        
      finally
        if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
          FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
        FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
      end;
      
      JSON.Add(']');
      
    finally
      Columns.Free;
    end;
    
    JSON.SaveToFile(FileName);
    
  finally
    JSON.Free;
  end;
end;

procedure TSkiaDBGridExporter.ExportToStream(Stream: TStream;
  Format: TSkiaDBGridExportFormat);
var
  Data: string;
  Bytes: TBytes;
begin
  Data := GetExportData(Format);
  Bytes := TEncoding.UTF8.GetBytes(Data);
  Stream.WriteBuffer(Bytes, Length(Bytes));
end;

procedure TSkiaDBGridExporter.ExportToXML(const FileName: string);
var
  XML: TStringList;
  I, J: Integer;
  Column: TSkiaDBGridColumn;
  Columns: TList<TSkiaDBGridColumn>;
  Field: TField;
  Bookmark: TBookmark;
  FieldValue: string;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     not FGrid.DataSource.DataSet.Active then
    Exit;
    
  XML := TStringList.Create;
  try
    Columns := FGrid.GetVisibleColumns;
    try
      XML.Add('<?xml version="1.0" encoding="UTF-8"?>');
      XML.Add('<data>');
      
      Bookmark := FGrid.DataSource.DataSet.GetBookmark;
      try
        FGrid.DataSource.DataSet.First;
        J := 0;
        while not FGrid.DataSource.DataSet.Eof do
        begin
          // Check if we should export this row
          if FSelectedRowsOnly and not FGrid.IsRowSelected(J) then
          begin
            FGrid.DataSource.DataSet.Next;
            Inc(J);
            Continue;
          end;
          
          XML.Add('  <row>');
          for I := 0 to Columns.Count - 1 do
          begin
            Column := Columns[I];
            Field := Column.GetField;
            
            if Assigned(Field) then
            begin
              FieldValue := Field.AsString;
              // Escape XML special characters
              FieldValue := StringReplace(FieldValue, '&', '&amp;', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, '<', '&lt;', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, '>', '&gt;', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, '"', '&quot;', [rfReplaceAll]);
              FieldValue := StringReplace(FieldValue, '''', '&apos;', [rfReplaceAll]);
            end
            else
              FieldValue := '';
              
            XML.Add(Format('    <%s>%s</%s>', [Column.FieldName, FieldValue, Column.FieldName]));
          end;
          XML.Add('  </row>');
          
          FGrid.DataSource.DataSet.Next;
          Inc(J);
        end;
        
      finally
        if FGrid.DataSource.DataSet.BookmarkValid(Bookmark) then
          FGrid.DataSource.DataSet.GotoBookmark(Bookmark);
        FGrid.DataSource.DataSet.FreeBookmark(Bookmark);
      end;
      
      XML.Add('</data>');
      
    finally
      Columns.Free;
    end;
    
    XML.SaveToFile(FileName);
    
  finally
    XML.Free;
  end;
end;

function TSkiaDBGridExporter.GetExportData(Format: TSkiaDBGridExportFormat): string;
var
  Stream: TStringStream;
begin
  Stream := TStringStream.Create('', TEncoding.UTF8);
  try
    ExportToStream(Stream, Format);
    Result := Stream.DataString;
  finally
    Stream.Free;
  end;
end;

{ TSkiaDBGridImporter }

constructor TSkiaDBGridImporter.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FCreateMissingFields := False;
  FUpdateExistingRecords := True;
  FKeyFields := TStringList.Create;
end;

destructor TSkiaDBGridImporter.Destroy;
begin
  FKeyFields.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridImporter.ImportFromCSV(const FileName: string);
begin
  // TODO: Implement CSV import
  raise Exception.Create('CSV import not yet implemented');
end;

procedure TSkiaDBGridImporter.ImportFromJSON(const FileName: string);
begin
  // TODO: Implement JSON import
  raise Exception.Create('JSON import not yet implemented');
end;

procedure TSkiaDBGridImporter.ImportFromStream(Stream: TStream;
  Format: TSkiaDBGridExportFormat);
begin
  // TODO: Implement stream import
  raise Exception.Create('Stream import not yet implemented');
end;

procedure TSkiaDBGridImporter.ImportFromXML(const FileName: string);
begin
  // TODO: Implement XML import
  raise Exception.Create('XML import not yet implemented');
end;

{ TSkiaDBGridSortManager }

constructor TSkiaDBGridSortManager.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FSortColumns := TList<TSkiaDBGridColumn>.Create;
  FSortOrders := TList<TSkiaDBGridSortOrder>.Create;
  FMultiColumnSort := False;
end;

destructor TSkiaDBGridSortManager.Destroy;
begin
  FSortOrders.Free;
  FSortColumns.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridSortManager.AddSortColumn(Column: TSkiaDBGridColumn;
  Order: TSkiaDBGridSortOrder);
var
  Index: Integer;
begin
  Index := FSortColumns.IndexOf(Column);
  if Index >= 0 then
  begin
    // Update existing sort
    FSortOrders[Index] := Order;
  end
  else
  begin
    // Add new sort
    if not FMultiColumnSort then
      ClearSort;
      
    FSortColumns.Add(Column);
    FSortOrders.Add(Order);
  end;
  
  ApplySort;
end;

procedure TSkiaDBGridSortManager.ApplySort;
var
  I: Integer;
  SortStr: string;
  Field: TField;
begin
  if not Assigned(FGrid.DataSource) or not Assigned(FGrid.DataSource.DataSet) or
     (FSortColumns.Count = 0) then
    Exit;
    
  SortStr := '';
  for I := 0 to FSortColumns.Count - 1 do
  begin
    Field := FSortColumns[I].GetField;
    if Assigned(Field) then
    begin
      if I > 0 then
        SortStr := SortStr + '; ';
        
      SortStr := SortStr + Field.FieldName;
      if FSortOrders[I] = soDescending then
        SortStr := SortStr + ' DESC';
    end;
  end;
  
  if SortStr <> '' then
  begin
    FGrid.DataSource.DataSet.IndexFieldNames := SortStr;
  end;
end;

procedure TSkiaDBGridSortManager.ClearSort;
begin
  FSortColumns.Clear;
  FSortOrders.Clear;
  
  if Assigned(FGrid.DataSource) and Assigned(FGrid.DataSource.DataSet) then
    FGrid.DataSource.DataSet.IndexFieldNames := '';
end;

function TSkiaDBGridSortManager.GetSortOrder(Column: TSkiaDBGridColumn): TSkiaDBGridSortOrder;
var
  Index: Integer;
begin
  Index := FSortColumns.IndexOf(Column);
  if Index >= 0 then
    Result := FSortOrders[Index]
  else
    Result := soNone;
end;

function TSkiaDBGridSortManager.IsSorted(Column: TSkiaDBGridColumn): Boolean;
begin
  Result := FSortColumns.IndexOf(Column) >= 0;
end;

procedure TSkiaDBGridSortManager.RemoveSortColumn(Column: TSkiaDBGridColumn);
var
  Index: Integer;
begin
  Index := FSortColumns.IndexOf(Column);
  if Index >= 0 then
  begin
    FSortColumns.Delete(Index);
    FSortOrders.Delete(Index);
    ApplySort;
  end;
end;

end.