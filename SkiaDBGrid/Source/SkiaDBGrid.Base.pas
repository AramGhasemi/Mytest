unit SkiaDBGrid.Base;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, DB,
  {$IFDEF SKIA}
  Skia, Skia.FMX,
  {$ENDIF}
  {$IFDEF VCL}
  Windows, Messages, Forms, Dialogs,
  {$ENDIF}
  {$IFDEF FMX}
  FMX.Types, FMX.Controls, FMX.Graphics, FMX.Forms,
  {$ENDIF}
  Variants, Generics.Collections;

type
  TSkiaDBGridColumnType = (ctText, ctNumber, ctDate, ctBoolean, ctMemo, ctImage);
  TSkiaDBGridSortOrder = (soNone, soAscending, soDescending);
  TSkiaDBGridSelectionMode = (smSingle, smMultiple, smRange);
  
  // Forward declarations
  TSkiaDBGridBase = class;
  TSkiaDBGridColumn = class;
  TSkiaDBGridColumns = class;
  
  // Events
  TSkiaDBGridCellDrawEvent = procedure(Sender: TObject; const Canvas: TCanvas; 
    const Rect: TRect; DataCol, DataRow: Integer; Column: TSkiaDBGridColumn; 
    State: TGridDrawState) of object;
  TSkiaDBGridCellClickEvent = procedure(Sender: TObject; Column: TSkiaDBGridColumn; 
    Row: Integer) of object;
  TSkiaDBGridColumnResizeEvent = procedure(Sender: TObject; Column: TSkiaDBGridColumn) of object;
  TSkiaDBGridSortEvent = procedure(Sender: TObject; Column: TSkiaDBGridColumn; 
    var SortOrder: TSkiaDBGridSortOrder) of object;

  // Column class
  TSkiaDBGridColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FTitle: string;
    FWidth: Integer;
    FMinWidth: Integer;
    FMaxWidth: Integer;
    FVisible: Boolean;
    FReadOnly: Boolean;
    FColumnType: TSkiaDBGridColumnType;
    FSortOrder: TSkiaDBGridSortOrder;
    FAlignment: TAlignment;
    FFont: TFont;
    FColor: TColor;
    FTag: NativeInt;
    procedure SetWidth(const Value: Integer);
    procedure SetVisible(const Value: Boolean);
    procedure SetTitle(const Value: string);
    procedure SetFieldName(const Value: string);
    procedure SetFont(const Value: TFont);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    function GetField: TField;
    property Grid: TSkiaDBGridBase read GetGrid;
  published
    property FieldName: string read FFieldName write SetFieldName;
    property Title: string read FTitle write SetTitle;
    property Width: Integer read FWidth write SetWidth default 80;
    property MinWidth: Integer read FMinWidth write FMinWidth default 20;
    property MaxWidth: Integer read FMaxWidth write FMaxWidth default 500;
    property Visible: Boolean read FVisible write SetVisible default True;
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property ColumnType: TSkiaDBGridColumnType read FColumnType write FColumnType default ctText;
    property SortOrder: TSkiaDBGridSortOrder read FSortOrder write FSortOrder default soNone;
    property Alignment: TAlignment read FAlignment write FAlignment default taLeftJustify;
    property Font: TFont read FFont write SetFont;
    property Color: TColor read FColor write FColor default clWindow;
    property Tag: NativeInt read FTag write FTag default 0;
  end;

  // Columns collection
  TSkiaDBGridColumns = class(TCollection)
  private
    FGrid: TSkiaDBGridBase;
    function GetColumn(Index: Integer): TSkiaDBGridColumn;
    procedure SetColumn(Index: Integer; const Value: TSkiaDBGridColumn);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    function Add: TSkiaDBGridColumn;
    function Insert(Index: Integer): TSkiaDBGridColumn;
    function FindByFieldName(const FieldName: string): TSkiaDBGridColumn;
    property Items[Index: Integer]: TSkiaDBGridColumn read GetColumn write SetColumn; default;
    property Grid: TSkiaDBGridBase read FGrid;
  end;

  // Base grid class
  TSkiaDBGridBase = class(TCustomControl)
  private
    // Data source
    FDataSource: TDataSource;
    FDataLink: TFieldDataLink;
    
    // Columns
    FColumns: TSkiaDBGridColumns;
    
    // Visual properties
    FGridLineWidth: Integer;
    FGridLineColor: TColor;
    FHeaderHeight: Integer;
    FRowHeight: Integer;
    FAlternateRowColor: TColor;
    FSelectedRowColor: TColor;
    FHeaderColor: TColor;
    FHeaderFont: TFont;
    
    // Selection
    FSelectionMode: TSkiaDBGridSelectionMode;
    FSelectedRows: TList<Integer>;
    FCurrentRow: Integer;
    FCurrentCol: Integer;
    
    // Scrolling
    FHorzScrollBar: Boolean;
    FVertScrollBar: Boolean;
    FScrollBarWidth: Integer;
    FTopRow: Integer;
    FLeftCol: Integer;
    
    // Editing
    FReadOnly: Boolean;
    FAllowInsert: Boolean;
    FAllowDelete: Boolean;
    FAllowEdit: Boolean;
    
    // Events
    FOnCellDraw: TSkiaDBGridCellDrawEvent;
    FOnCellClick: TSkiaDBGridCellClickEvent;
    FOnColumnResize: TSkiaDBGridColumnResizeEvent;
    FOnSort: TSkiaDBGridSortEvent;
    
    // Internal
    FUpdateCount: Integer;
    FNeedRecalc: Boolean;
    
    procedure SetDataSource(const Value: TDataSource);
    procedure SetColumns(const Value: TSkiaDBGridColumns);
    procedure SetGridLineColor(const Value: TColor);
    procedure SetGridLineWidth(const Value: Integer);
    procedure SetHeaderHeight(const Value: Integer);
    procedure SetRowHeight(const Value: Integer);
    procedure SetHeaderFont(const Value: TFont);
    procedure DataChanged;
    procedure RecordChanged(Field: TField);
    procedure UpdateScrollBars;
    procedure CalcSizesNeeded;
  protected
    // Abstract methods to be implemented by VCL/FMX versions
    procedure Paint; override; abstract;
    procedure Resize; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    
    // Virtual methods
    virtual procedure CreateParams(var Params: TCreateParams); virtual;
    virtual procedure DrawCell(Canvas: TCanvas; const Rect: TRect; 
      DataCol, DataRow: Integer; Column: TSkiaDBGridColumn; State: TGridDrawState); virtual;
    virtual procedure DrawHeader(Canvas: TCanvas; const Rect: TRect; 
      Column: TSkiaDBGridColumn); virtual;
    virtual procedure DrawBackground(Canvas: TCanvas; const Rect: TRect); virtual;
    
    // Mouse and keyboard handling
    virtual procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); virtual;
    virtual procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); virtual;
    virtual procedure MouseMove(Shift: TShiftState; X, Y: Integer); virtual;
    virtual procedure KeyDown(var Key: Word; Shift: TShiftState); virtual;
    
    // Calculation methods
    function GetVisibleColumns: TList<TSkiaDBGridColumn>;
    function GetColumnRect(Column: TSkiaDBGridColumn): TRect;
    function GetCellRect(Col, Row: Integer): TRect;
    function GetHeaderRect(Column: TSkiaDBGridColumn): TRect;
    function ColumnFromX(X: Integer): TSkiaDBGridColumn;
    function RowFromY(Y: Integer): Integer;
    
    // Data methods
    function GetRecordCount: Integer;
    function GetFieldValue(Field: TField): Variant;
    procedure SetFieldValue(Field: TField; const Value: Variant);
    
    property UpdateCount: Integer read FUpdateCount;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Public methods
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure Invalidate; override;
    procedure InvalidateCell(Col, Row: Integer);
    procedure InvalidateColumn(Column: TSkiaDBGridColumn);
    procedure InvalidateRow(Row: Integer);
    
    // Navigation
    procedure First;
    procedure Last;
    procedure Next;
    procedure Prior;
    procedure MoveBy(Distance: Integer);
    procedure GotoBookmark(Bookmark: TBookmark);
    
    // Selection
    procedure SelectAll;
    procedure ClearSelection;
    procedure SelectRow(Row: Integer; Extend: Boolean = False);
    function IsRowSelected(Row: Integer): Boolean;
    
    // Sorting
    procedure SortByColumn(Column: TSkiaDBGridColumn; Order: TSkiaDBGridSortOrder);
    
    // Properties
    property Canvas;
    property DataSource: TDataSource read FDataSource write SetDataSource;
    property CurrentRow: Integer read FCurrentRow;
    property CurrentCol: Integer read FCurrentCol;
    property SelectedRows: TList<Integer> read FSelectedRows;
    property RecordCount: Integer read GetRecordCount;
    
  published
    // Visual properties
    property Columns: TSkiaDBGridColumns read FColumns write SetColumns;
    property GridLineWidth: Integer read FGridLineWidth write SetGridLineWidth default 1;
    property GridLineColor: TColor read FGridLineColor write SetGridLineColor default clSilver;
    property HeaderHeight: Integer read FHeaderHeight write SetHeaderHeight default 24;
    property RowHeight: Integer read FRowHeight write SetRowHeight default 20;
    property AlternateRowColor: TColor read FAlternateRowColor write FAlternateRowColor default clNone;
    property SelectedRowColor: TColor read FSelectedRowColor write FSelectedRowColor default clHighlight;
    property HeaderColor: TColor read FHeaderColor write FHeaderColor default clBtnFace;
    property HeaderFont: TFont read FHeaderFont write SetHeaderFont;
    
    // Selection
    property SelectionMode: TSkiaDBGridSelectionMode read FSelectionMode write FSelectionMode default smSingle;
    
    // Scrolling
    property HorzScrollBar: Boolean read FHorzScrollBar write FHorzScrollBar default True;
    property VertScrollBar: Boolean read FVertScrollBar write FVertScrollBar default True;
    
    // Editing
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property AllowInsert: Boolean read FAllowInsert write FAllowInsert default True;
    property AllowDelete: Boolean read FAllowDelete write FAllowDelete default True;
    property AllowEdit: Boolean read FAllowEdit write FAllowEdit default True;
    
    // Events
    property OnCellDraw: TSkiaDBGridCellDrawEvent read FOnCellDraw write FOnCellDraw;
    property OnCellClick: TSkiaDBGridCellClickEvent read FOnCellClick write FOnCellClick;
    property OnColumnResize: TSkiaDBGridColumnResizeEvent read FOnColumnResize write FOnColumnResize;
    property OnSort: TSkiaDBGridSortEvent read FOnSort write FOnSort;
    
    // Standard control properties
    property Align;
    property Anchors;
    property Color;
    property Enabled;
    property Font;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    
    // Events
    property OnClick;
    property OnDblClick;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

implementation

{ TSkiaDBGridColumn }

constructor TSkiaDBGridColumn.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FWidth := 80;
  FMinWidth := 20;
  FMaxWidth := 500;
  FVisible := True;
  FReadOnly := False;
  FColumnType := ctText;
  FSortOrder := soNone;
  FAlignment := taLeftJustify;
  FFont := TFont.Create;
  FColor := clWindow;
  FTag := 0;
end;

destructor TSkiaDBGridColumn.Destroy;
begin
  FFont.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridColumn.Assign(Source: TPersistent);
begin
  if Source is TSkiaDBGridColumn then
  begin
    FFieldName := TSkiaDBGridColumn(Source).FieldName;
    FTitle := TSkiaDBGridColumn(Source).Title;
    FWidth := TSkiaDBGridColumn(Source).Width;
    FMinWidth := TSkiaDBGridColumn(Source).MinWidth;
    FMaxWidth := TSkiaDBGridColumn(Source).MaxWidth;
    FVisible := TSkiaDBGridColumn(Source).Visible;
    FReadOnly := TSkiaDBGridColumn(Source).ReadOnly;
    FColumnType := TSkiaDBGridColumn(Source).ColumnType;
    FSortOrder := TSkiaDBGridColumn(Source).SortOrder;
    FAlignment := TSkiaDBGridColumn(Source).Alignment;
    FFont.Assign(TSkiaDBGridColumn(Source).Font);
    FColor := TSkiaDBGridColumn(Source).Color;
    FTag := TSkiaDBGridColumn(Source).Tag;
  end else
    inherited Assign(Source);
end;

function TSkiaDBGridColumn.GetDisplayName: string;
begin
  if FTitle <> '' then
    Result := FTitle
  else if FFieldName <> '' then
    Result := FFieldName
  else
    Result := inherited GetDisplayName;
end;

function TSkiaDBGridColumn.GetField: TField;
var
  Grid: TSkiaDBGridBase;
begin
  Result := nil;
  Grid := TSkiaDBGridColumns(Collection).Grid;
  if Assigned(Grid) and Assigned(Grid.DataSource) and 
     Assigned(Grid.DataSource.DataSet) and (FFieldName <> '') then
    Result := Grid.DataSource.DataSet.FindField(FFieldName);
end;

function TSkiaDBGridColumn.GetGrid: TSkiaDBGridBase;
begin
  Result := TSkiaDBGridColumns(Collection).Grid;
end;

procedure TSkiaDBGridColumn.SetFieldName(const Value: string);
begin
  if FFieldName <> Value then
  begin
    FFieldName := Value;
    if FTitle = '' then
      FTitle := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetFont(const Value: TFont);
begin
  FFont.Assign(Value);
  Changed(False);
end;

procedure TSkiaDBGridColumn.SetTitle(const Value: string);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    Changed(False);
  end;
end;

procedure TSkiaDBGridColumn.SetVisible(const Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    Changed(True);
  end;
end;

procedure TSkiaDBGridColumn.SetWidth(const Value: Integer);
var
  NewWidth: Integer;
begin
  NewWidth := Value;
  if NewWidth < FMinWidth then
    NewWidth := FMinWidth
  else if NewWidth > FMaxWidth then
    NewWidth := FMaxWidth;
    
  if FWidth <> NewWidth then
  begin
    FWidth := NewWidth;
    Changed(True);
  end;
end;

{ TSkiaDBGridColumns }

constructor TSkiaDBGridColumns.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create(TSkiaDBGridColumn);
  FGrid := AGrid;
end;

function TSkiaDBGridColumns.Add: TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Add);
end;

function TSkiaDBGridColumns.FindByFieldName(const FieldName: string): TSkiaDBGridColumn;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Count - 1 do
    if SameText(Items[I].FieldName, FieldName) then
    begin
      Result := Items[I];
      Break;
    end;
end;

function TSkiaDBGridColumns.GetColumn(Index: Integer): TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Items[Index]);
end;

function TSkiaDBGridColumns.GetOwner: TPersistent;
begin
  Result := FGrid;
end;

function TSkiaDBGridColumns.Insert(Index: Integer): TSkiaDBGridColumn;
begin
  Result := TSkiaDBGridColumn(inherited Insert(Index));
end;

procedure TSkiaDBGridColumns.SetColumn(Index: Integer; const Value: TSkiaDBGridColumn);
begin
  Items[Index].Assign(Value);
end;

procedure TSkiaDBGridColumns.Update(Item: TCollectionItem);
begin
  if Assigned(FGrid) then
  begin
    FGrid.FNeedRecalc := True;
    FGrid.Invalidate;
  end;
end;

{ TSkiaDBGridBase }

constructor TSkiaDBGridBase.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  // Initialize collections
  FColumns := TSkiaDBGridColumns.Create(Self);
  FSelectedRows := TList<Integer>.Create;
  
  // Initialize data link
  FDataLink := TFieldDataLink.Create;
  FDataLink.OnDataChange := DataChanged;
  FDataLink.OnRecordChange := RecordChanged;
  
  // Initialize visual properties
  FGridLineWidth := 1;
  FGridLineColor := clSilver;
  FHeaderHeight := 24;
  FRowHeight := 20;
  FAlternateRowColor := clNone;
  FSelectedRowColor := clHighlight;
  FHeaderColor := clBtnFace;
  FHeaderFont := TFont.Create;
  
  // Initialize behavior
  FSelectionMode := smSingle;
  FHorzScrollBar := True;
  FVertScrollBar := True;
  FScrollBarWidth := 17;
  FReadOnly := False;
  FAllowInsert := True;
  FAllowDelete := True;
  FAllowEdit := True;
  
  // Initialize state
  FCurrentRow := -1;
  FCurrentCol := -1;
  FTopRow := 0;
  FLeftCol := 0;
  FUpdateCount := 0;
  FNeedRecalc := True;
  
  // Set default size
  Width := 300;
  Height := 200;
  
  // Set control style
  ControlStyle := ControlStyle + [csOpaque, csDoubleClicks];
  TabStop := True;
end;

destructor TSkiaDBGridBase.Destroy;
begin
  FDataLink.Free;
  FSelectedRows.Free;
  FColumns.Free;
  FHeaderFont.Free;
  inherited Destroy;
end;

procedure TSkiaDBGridBase.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TSkiaDBGridBase.CalcSizesNeeded;
begin
  if FNeedRecalc then
  begin
    UpdateScrollBars;
    FNeedRecalc := False;
  end;
end;

procedure TSkiaDBGridBase.ClearSelection;
begin
  FSelectedRows.Clear;
  Invalidate;
end;

function TSkiaDBGridBase.ColumnFromX(X: Integer): TSkiaDBGridColumn;
var
  I: Integer;
  CurX: Integer;
  Columns: TList<TSkiaDBGridColumn>;
begin
  Result := nil;
  Columns := GetVisibleColumns;
  try
    CurX := 0;
    for I := 0 to Columns.Count - 1 do
    begin
      Inc(CurX, Columns[I].Width);
      if X <= CurX then
      begin
        Result := Columns[I];
        Break;
      end;
    end;
  finally
    Columns.Free;
  end;
end;

procedure TSkiaDBGridBase.DataChanged;
begin
  FNeedRecalc := True;
  if FUpdateCount = 0 then
    Invalidate;
end;

procedure TSkiaDBGridBase.DoEnter;
begin
  inherited DoEnter;
  Invalidate;
end;

procedure TSkiaDBGridBase.DoExit;
begin
  inherited DoExit;
  Invalidate;
end;

procedure TSkiaDBGridBase.DrawBackground(Canvas: TCanvas; const Rect: TRect);
begin
  Canvas.Brush.Color := Color;
  Canvas.FillRect(Rect);
end;

procedure TSkiaDBGridBase.DrawCell(Canvas: TCanvas; const Rect: TRect;
  DataCol, DataRow: Integer; Column: TSkiaDBGridColumn; State: TGridDrawState);
var
  Field: TField;
  Text: string;
  TextRect: TRect;
begin
  // Get field value
  Field := Column.GetField;
  if Assigned(Field) then
    Text := Field.AsString
  else
    Text := '';
    
  // Set colors
  if gsSelected in State then
  begin
    Canvas.Brush.Color := FSelectedRowColor;
    Canvas.Font.Color := clHighlightText;
  end
  else if (FAlternateRowColor <> clNone) and Odd(DataRow) then
  begin
    Canvas.Brush.Color := FAlternateRowColor;
    Canvas.Font.Color := Font.Color;
  end
  else
  begin
    Canvas.Brush.Color := Column.Color;
    Canvas.Font.Color := Font.Color;
  end;
  
  // Fill background
  Canvas.FillRect(Rect);
  
  // Draw text
  Canvas.Font.Assign(Column.Font);
  TextRect := Rect;
  InflateRect(TextRect, -2, -1);
  
  case Column.Alignment of
    taLeftJustify: SetTextAlign(Canvas.Handle, TA_LEFT);
    taRightJustify: SetTextAlign(Canvas.Handle, TA_RIGHT);
    taCenter: SetTextAlign(Canvas.Handle, TA_CENTER);
  end;
  
  Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, Text);
  
  // Call custom draw event
  if Assigned(FOnCellDraw) then
    FOnCellDraw(Self, Canvas, Rect, DataCol, DataRow, Column, State);
end;

procedure TSkiaDBGridBase.DrawHeader(Canvas: TCanvas; const Rect: TRect;
  Column: TSkiaDBGridColumn);
var
  TextRect: TRect;
  SortRect: TRect;
begin
  // Draw header background
  Canvas.Brush.Color := FHeaderColor;
  Canvas.FillRect(Rect);
  
  // Draw header text
  Canvas.Font.Assign(FHeaderFont);
  Canvas.Font.Color := clWindowText;
  
  TextRect := Rect;
  InflateRect(TextRect, -4, -2);
  
  // Reserve space for sort indicator
  if Column.SortOrder <> soNone then
    Dec(TextRect.Right, 16);
    
  Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, Column.Title);
  
  // Draw sort indicator
  if Column.SortOrder <> soNone then
  begin
    SortRect := Rect;
    SortRect.Left := SortRect.Right - 16;
    InflateRect(SortRect, -2, -2);
    
    Canvas.Pen.Color := clWindowText;
    Canvas.Brush.Color := clWindowText;
    
    if Column.SortOrder = soAscending then
    begin
      // Draw up arrow
      Canvas.Polygon([
        Point(SortRect.Left + 4, SortRect.Bottom - 2),
        Point(SortRect.Right - 4, SortRect.Bottom - 2),
        Point(SortRect.Left + 6, SortRect.Top + 2)
      ]);
    end
    else
    begin
      // Draw down arrow
      Canvas.Polygon([
        Point(SortRect.Left + 4, SortRect.Top + 2),
        Point(SortRect.Right - 4, SortRect.Top + 2),
        Point(SortRect.Left + 6, SortRect.Bottom - 2)
      ]);
    end;
  end;
  
  // Draw border
  Canvas.Pen.Color := FGridLineColor;
  Canvas.MoveTo(Rect.Right - 1, Rect.Top);
  Canvas.LineTo(Rect.Right - 1, Rect.Bottom);
  Canvas.MoveTo(Rect.Left, Rect.Bottom - 1);
  Canvas.LineTo(Rect.Right, Rect.Bottom - 1);
end;

procedure TSkiaDBGridBase.EndUpdate;
begin
  if FUpdateCount > 0 then
  begin
    Dec(FUpdateCount);
    if FUpdateCount = 0 then
    begin
      CalcSizesNeeded;
      Invalidate;
    end;
  end;
end;

procedure TSkiaDBGridBase.First;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.First;
    FCurrentRow := 0;
    FTopRow := 0;
    Invalidate;
  end;
end;

function TSkiaDBGridBase.GetCellRect(Col, Row: Integer): TRect;
var
  Columns: TList<TSkiaDBGridColumn>;
  I: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  
  if (Col < 0) or (Row < 0) then
    Exit;
    
  Columns := GetVisibleColumns;
  try
    if Col >= Columns.Count then
      Exit;
      
    // Calculate X position
    Result.Left := 0;
    for I := 0 to Col - 1 do
      Inc(Result.Left, Columns[I].Width);
      
    Result.Right := Result.Left + Columns[Col].Width;
    
    // Calculate Y position
    Result.Top := FHeaderHeight + (Row - FTopRow) * FRowHeight;
    Result.Bottom := Result.Top + FRowHeight;
    
  finally
    Columns.Free;
  end;
end;

function TSkiaDBGridBase.GetColumnRect(Column: TSkiaDBGridColumn): TRect;
var
  Columns: TList<TSkiaDBGridColumn>;
  I: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  
  Columns := GetVisibleColumns;
  try
    I := Columns.IndexOf(Column);
    if I >= 0 then
    begin
      Result.Left := 0;
      while I > 0 do
      begin
        Dec(I);
        Inc(Result.Left, Columns[I].Width);
      end;
      Result.Right := Result.Left + Column.Width;
      Result.Top := 0;
      Result.Bottom := ClientHeight;
    end;
  finally
    Columns.Free;
  end;
end;

function TSkiaDBGridBase.GetFieldValue(Field: TField): Variant;
begin
  if Assigned(Field) then
    Result := Field.Value
  else
    Result := Null;
end;

function TSkiaDBGridBase.GetHeaderRect(Column: TSkiaDBGridColumn): TRect;
begin
  Result := GetColumnRect(Column);
  Result.Bottom := FHeaderHeight;
end;

function TSkiaDBGridBase.GetRecordCount: Integer;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
    Result := FDataSource.DataSet.RecordCount
  else
    Result := 0;
end;

function TSkiaDBGridBase.GetVisibleColumns: TList<TSkiaDBGridColumn>;
var
  I: Integer;
begin
  Result := TList<TSkiaDBGridColumn>.Create;
  for I := 0 to FColumns.Count - 1 do
    if FColumns[I].Visible then
      Result.Add(FColumns[I]);
end;

procedure TSkiaDBGridBase.GotoBookmark(Bookmark: TBookmark);
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.GotoBookmark(Bookmark);
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.Invalidate;
begin
  if FUpdateCount = 0 then
    inherited Invalidate;
end;

procedure TSkiaDBGridBase.InvalidateCell(Col, Row: Integer);
var
  R: TRect;
begin
  R := GetCellRect(Col, Row);
  InvalidateRect(Handle, @R, False);
end;

procedure TSkiaDBGridBase.InvalidateColumn(Column: TSkiaDBGridColumn);
var
  R: TRect;
begin
  R := GetColumnRect(Column);
  InvalidateRect(Handle, @R, False);
end;

procedure TSkiaDBGridBase.InvalidateRow(Row: Integer);
var
  R: TRect;
begin
  R := Rect(0, FHeaderHeight + (Row - FTopRow) * FRowHeight, 
            ClientWidth, FHeaderHeight + (Row - FTopRow + 1) * FRowHeight);
  InvalidateRect(Handle, @R, False);
end;

function TSkiaDBGridBase.IsRowSelected(Row: Integer): Boolean;
begin
  Result := FSelectedRows.Contains(Row);
end;

procedure TSkiaDBGridBase.KeyDown(var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_UP: Prior;
    VK_DOWN: Next;
    VK_HOME: First;
    VK_END: Last;
    VK_PRIOR: MoveBy(-10);
    VK_NEXT: MoveBy(10);
  end;
  inherited KeyDown(Key, Shift);
end;

procedure TSkiaDBGridBase.Last;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Last;
    FCurrentRow := GetRecordCount - 1;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Column: TSkiaDBGridColumn;
  Row: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  
  if not Focused then
    SetFocus;
    
  if Y < FHeaderHeight then
  begin
    // Header click - sorting
    Column := ColumnFromX(X);
    if Assigned(Column) then
    begin
      if Column.SortOrder = soAscending then
        SortByColumn(Column, soDescending)
      else
        SortByColumn(Column, soAscending);
    end;
  end
  else
  begin
    // Cell click
    Column := ColumnFromX(X);
    Row := RowFromY(Y);
    
    if Assigned(Column) and (Row >= 0) then
    begin
      SelectRow(Row, ssShift in Shift);
      FCurrentCol := GetVisibleColumns.IndexOf(Column);
      FCurrentRow := Row;
      
      if Assigned(FOnCellClick) then
        FOnCellClick(Self, Column, Row);
    end;
  end;
end;

procedure TSkiaDBGridBase.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  // TODO: Implement column resizing
end;

procedure TSkiaDBGridBase.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TSkiaDBGridBase.MoveBy(Distance: Integer);
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.MoveBy(Distance);
    Inc(FCurrentRow, Distance);
    if FCurrentRow < 0 then
      FCurrentRow := 0
    else if FCurrentRow >= GetRecordCount then
      FCurrentRow := GetRecordCount - 1;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.Next;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Next;
    if not FDataSource.DataSet.Eof then
      Inc(FCurrentRow);
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.Prior;
begin
  if Assigned(FDataSource) and Assigned(FDataSource.DataSet) then
  begin
    FDataSource.DataSet.Prior;
    if not FDataSource.DataSet.Bof then
      Dec(FCurrentRow);
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.RecordChanged(Field: TField);
begin
  if FUpdateCount = 0 then
    Invalidate;
end;

procedure TSkiaDBGridBase.Resize;
begin
  inherited Resize;
  FNeedRecalc := True;
  UpdateScrollBars;
end;

function TSkiaDBGridBase.RowFromY(Y: Integer): Integer;
begin
  if Y < FHeaderHeight then
    Result := -1
  else
    Result := FTopRow + (Y - FHeaderHeight) div FRowHeight;
end;

procedure TSkiaDBGridBase.SelectAll;
var
  I: Integer;
begin
  if FSelectionMode = smMultiple then
  begin
    FSelectedRows.Clear;
    for I := 0 to GetRecordCount - 1 do
      FSelectedRows.Add(I);
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.SelectRow(Row: Integer; Extend: Boolean);
begin
  case FSelectionMode of
    smSingle:
      begin
        FSelectedRows.Clear;
        FSelectedRows.Add(Row);
      end;
    smMultiple:
      begin
        if not Extend then
          FSelectedRows.Clear;
        if FSelectedRows.Contains(Row) then
          FSelectedRows.Remove(Row)
        else
          FSelectedRows.Add(Row);
      end;
    smRange:
      begin
        // TODO: Implement range selection
        FSelectedRows.Clear;
        FSelectedRows.Add(Row);
      end;
  end;
  Invalidate;
end;

procedure TSkiaDBGridBase.SetColumns(const Value: TSkiaDBGridColumns);
begin
  FColumns.Assign(Value);
end;

procedure TSkiaDBGridBase.SetDataSource(const Value: TDataSource);
begin
  if FDataSource <> Value then
  begin
    FDataSource := Value;
    FDataLink.DataSource := Value;
    FNeedRecalc := True;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.SetFieldValue(Field: TField; const Value: Variant);
begin
  if Assigned(Field) and not Field.ReadOnly then
    Field.Value := Value;
end;

procedure TSkiaDBGridBase.SetGridLineColor(const Value: TColor);
begin
  if FGridLineColor <> Value then
  begin
    FGridLineColor := Value;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.SetGridLineWidth(const Value: Integer);
begin
  if FGridLineWidth <> Value then
  begin
    FGridLineWidth := Value;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.SetHeaderFont(const Value: TFont);
begin
  FHeaderFont.Assign(Value);
  Invalidate;
end;

procedure TSkiaDBGridBase.SetHeaderHeight(const Value: Integer);
begin
  if FHeaderHeight <> Value then
  begin
    FHeaderHeight := Value;
    FNeedRecalc := True;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.SetRowHeight(const Value: Integer);
begin
  if FRowHeight <> Value then
  begin
    FRowHeight := Value;
    FNeedRecalc := True;
    Invalidate;
  end;
end;

procedure TSkiaDBGridBase.SortByColumn(Column: TSkiaDBGridColumn;
  Order: TSkiaDBGridSortOrder);
begin
  // Clear other column sort orders
  for var I := 0 to FColumns.Count - 1 do
    if FColumns[I] <> Column then
      FColumns[I].FSortOrder := soNone;
      
  Column.FSortOrder := Order;
  
  if Assigned(FOnSort) then
    FOnSort(Self, Column, Order);
    
  Invalidate;
end;

procedure TSkiaDBGridBase.UpdateScrollBars;
begin
  // TODO: Implement scroll bar calculations
end;

end.