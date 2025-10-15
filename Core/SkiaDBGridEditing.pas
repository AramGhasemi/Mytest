unit SkiaDBGridEditing;

interface

uses
  System.Classes, System.Types, System.Generics.Collections,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridEditing = class(TComponent)
  private
    FGrid: TSkiaDBGridCore;
    FEditMode: TSkiaEditMode;
    FIsEditing: Boolean;
    FIsInserting: Boolean;
    FIsDeleting: Boolean;
    FCurrentRow: Integer;
    FCurrentColumn: Integer;
    FEditText: string;
    FOriginalValue: string;
    FEditRect: TRect;
    FEditControl: TControl;
    FOnEditStart: TNotifyEvent;
    FOnEditEnd: TNotifyEvent;
    FOnEditCancel: TNotifyEvent;
    FOnEditCommit: TNotifyEvent;
    FOnEditChange: TNotifyEvent;
    FOnEditKeyDown: TKeyEvent;
    FOnEditKeyUp: TKeyEvent;
    FOnEditKeyPress: TKeyPressEvent;
    
    procedure SetEditMode(const Value: TSkiaEditMode);
    procedure SetIsEditing(const Value: Boolean);
    procedure SetIsInserting(const Value: Boolean);
    procedure SetIsDeleting(const Value: Boolean);
    procedure SetCurrentRow(const Value: Integer);
    procedure SetCurrentColumn(const Value: Integer);
    procedure SetEditText(const Value: string);
    procedure SetOriginalValue(const Value: string);
    procedure SetEditRect(const Value: TRect);
    procedure SetEditControl(const Value: TControl);
    
    procedure UpdateEditControl;
    procedure UpdateEditText;
    procedure UpdateEditRect;
    procedure UpdateEditState;
    
    function GetCanEdit: Boolean;
    function GetCanInsert: Boolean;
    function GetCanDelete: Boolean;
    function GetCanCommit: Boolean;
    function GetCanCancel: Boolean;
    function GetHasChanges: Boolean;
    function GetIsValid: Boolean;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Editing operations
    procedure StartEdit;
    procedure StopEdit;
    procedure CancelEdit;
    procedure CommitEdit;
    procedure BeginInsert;
    procedure EndInsert;
    procedure BeginDelete;
    procedure EndDelete;
    
    // Edit control operations
    procedure CreateEditControl;
    procedure DestroyEditControl;
    procedure ShowEditControl;
    procedure HideEditControl;
    procedure FocusEditControl;
    procedure UpdateEditControlPosition;
    procedure UpdateEditControlSize;
    procedure UpdateEditControlText;
    procedure UpdateEditControlFont;
    procedure UpdateEditControlColor;
    
    // Edit validation
    function ValidateEdit: Boolean;
    function ValidateEditText: Boolean;
    function ValidateEditValue: Boolean;
    function ValidateEditRange: Boolean;
    function ValidateEditFormat: Boolean;
    function ValidateEditRequired: Boolean;
    
    // Edit utilities
    procedure UndoEdit;
    procedure RedoEdit;
    procedure ClearEdit;
    procedure SelectAllEdit;
    procedure CopyEdit;
    procedure CutEdit;
    procedure PasteEdit;
    procedure DeleteEdit;
    procedure BackspaceEdit;
    
    // Edit events
    procedure DoEditStart;
    procedure DoEditEnd;
    procedure DoEditCancel;
    procedure DoEditCommit;
    procedure DoEditChange;
    procedure DoEditKeyDown(Key: Word; Shift: TShiftState);
    procedure DoEditKeyUp(Key: Word; Shift: TShiftState);
    procedure DoEditKeyPress(Key: Char);
    
    // Properties
    property Grid: TSkiaDBGridCore read FGrid;
    property EditMode: TSkiaEditMode read FEditMode write SetEditMode;
    property IsEditing: Boolean read FIsEditing write SetIsEditing;
    property IsInserting: Boolean read FIsInserting write SetIsInserting;
    property IsDeleting: Boolean read FIsDeleting write SetIsDeleting;
    property CurrentRow: Integer read FCurrentRow write SetCurrentRow;
    property CurrentColumn: Integer read FCurrentColumn write SetCurrentColumn;
    property EditText: string read FEditText write SetEditText;
    property OriginalValue: string read FOriginalValue write SetOriginalValue;
    property EditRect: TRect read FEditRect write SetEditRect;
    property EditControl: TControl read FEditControl write SetEditControl;
    
    property CanEdit: Boolean read GetCanEdit;
    property CanInsert: Boolean read GetCanInsert;
    property CanDelete: Boolean read GetCanDelete;
    property CanCommit: Boolean read GetCanCommit;
    property CanCancel: Boolean read GetCanCancel;
    property HasChanges: Boolean read GetHasChanges;
    property IsValid: Boolean read GetIsValid;
    
    // Events
    property OnEditStart: TNotifyEvent read FOnEditStart write FOnEditStart;
    property OnEditEnd: TNotifyEvent read FOnEditEnd write FOnEditEnd;
    property OnEditCancel: TNotifyEvent read FOnEditCancel write FOnEditCancel;
    property OnEditCommit: TNotifyEvent read FOnEditCommit write FOnEditCommit;
    property OnEditChange: TNotifyEvent read FOnEditChange write FOnEditChange;
    property OnEditKeyDown: TKeyEvent read FOnEditKeyDown write FOnEditKeyDown;
    property OnEditKeyUp: TKeyEvent read FOnEditKeyUp write FOnEditKeyUp;
    property OnEditKeyPress: TKeyPressEvent read FOnEditKeyPress write FOnEditKeyPress;
  end;

implementation

{ TSkiaDBGridEditing }

constructor TSkiaDBGridEditing.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGrid := nil;
  FEditMode := emInPlace;
  FIsEditing := False;
  FIsInserting := False;
  FIsDeleting := False;
  FCurrentRow := 0;
  FCurrentColumn := 0;
  FEditText := '';
  FOriginalValue := '';
  FEditRect := TRect.Empty;
  FEditControl := nil;
end;

destructor TSkiaDBGridEditing.Destroy;
begin
  if FIsEditing then
    CancelEdit;
  DestroyEditControl;
  inherited Destroy;
end;

procedure TSkiaDBGridEditing.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
    if AComponent = FEditControl then
      FEditControl := nil;
  end;
end;

procedure TSkiaDBGridEditing.SetEditMode(const Value: TSkiaEditMode);
begin
  if FEditMode <> Value then
  begin
    FEditMode := Value;
    if FIsEditing then
      UpdateEditControl;
  end;
end;

procedure TSkiaDBGridEditing.SetIsEditing(const Value: Boolean);
begin
  if FIsEditing <> Value then
  begin
    FIsEditing := Value;
    UpdateEditState;
  end;
end;

procedure TSkiaDBGridEditing.SetIsInserting(const Value: Boolean);
begin
  if FIsInserting <> Value then
  begin
    FIsInserting := Value;
    UpdateEditState;
  end;
end;

procedure TSkiaDBGridEditing.SetIsDeleting(const Value: Boolean);
begin
  if FIsDeleting <> Value then
  begin
    FIsDeleting := Value;
    UpdateEditState;
  end;
end;

procedure TSkiaDBGridEditing.SetCurrentRow(const Value: Integer);
begin
  if FCurrentRow <> Value then
  begin
    FCurrentRow := Value;
    UpdateEditRect;
  end;
end;

procedure TSkiaDBGridEditing.SetCurrentColumn(const Value: Integer);
begin
  if FCurrentColumn <> Value then
  begin
    FCurrentColumn := Value;
    UpdateEditRect;
  end;
end;

procedure TSkiaDBGridEditing.SetEditText(const Value: string);
begin
  if FEditText <> Value then
  begin
    FEditText := Value;
    UpdateEditText;
  end;
end;

procedure TSkiaDBGridEditing.SetOriginalValue(const Value: string);
begin
  FOriginalValue := Value;
end;

procedure TSkiaDBGridEditing.SetEditRect(const Value: TRect);
begin
  if FEditRect <> Value then
  begin
    FEditRect := Value;
    UpdateEditRect;
  end;
end;

procedure TSkiaDBGridEditing.SetEditControl(const Value: TControl);
begin
  if FEditControl <> Value then
  begin
    if Assigned(FEditControl) then
      FEditControl.FreeNotification(Self);
    
    FEditControl := Value;
    
    if Assigned(FEditControl) then
      FEditControl.FreeNotification(Self);
    
    UpdateEditControl;
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditControl;
begin
  if FIsEditing then
  begin
    if not Assigned(FEditControl) then
      CreateEditControl;
    
    if Assigned(FEditControl) then
    begin
      UpdateEditControlPosition;
      UpdateEditControlSize;
      UpdateEditControlText;
      UpdateEditControlFont;
      UpdateEditControlColor;
      ShowEditControl;
      FocusEditControl;
    end;
  end
  else
  begin
    HideEditControl;
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditText;
begin
  if Assigned(FEditControl) then
  begin
    UpdateEditControlText;
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditRect;
begin
  if Assigned(FGrid) then
  begin
    FEditRect := FGrid.GetCellRect(FCurrentRow, FCurrentColumn);
    UpdateEditControlPosition;
    UpdateEditControlSize;
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditState;
begin
  if Assigned(FGrid) then
  begin
    FGrid.GridState := gsEditing;
  end;
end;

function TSkiaDBGridEditing.GetCanEdit: Boolean;
begin
  Result := Assigned(FGrid) and FGrid.AllowEdit and FGrid.Data.CanEdit;
end;

function TSkiaDBGridEditing.GetCanInsert: Boolean;
begin
  Result := Assigned(FGrid) and FGrid.Data.CanInsert;
end;

function TSkiaDBGridEditing.GetCanDelete: Boolean;
begin
  Result := Assigned(FGrid) and FGrid.Data.CanDelete;
end;

function TSkiaDBGridEditing.GetCanCommit: Boolean;
begin
  Result := FIsEditing and ValidateEdit;
end;

function TSkiaDBGridEditing.GetCanCancel: Boolean;
begin
  Result := FIsEditing;
end;

function TSkiaDBGridEditing.GetHasChanges: Boolean;
begin
  Result := FEditText <> FOriginalValue;
end;

function TSkiaDBGridEditing.GetIsValid: Boolean;
begin
  Result := ValidateEdit;
end;

// Editing operations
procedure TSkiaDBGridEditing.StartEdit;
begin
  if CanEdit and not FIsEditing then
  begin
    FIsEditing := True;
    FEditText := FGrid.GetCellData(FCurrentRow, FCurrentColumn);
    FOriginalValue := FEditText;
    FEditRect := FGrid.GetCellRect(FCurrentRow, FCurrentColumn);
    
    CreateEditControl;
    UpdateEditControl;
    
    DoEditStart;
  end;
end;

procedure TSkiaDBGridEditing.StopEdit;
begin
  if FIsEditing then
  begin
    if CanCommit then
      CommitEdit
    else
      CancelEdit;
  end;
end;

procedure TSkiaDBGridEditing.CancelEdit;
begin
  if FIsEditing then
  begin
    FIsEditing := False;
    FIsInserting := False;
    FIsDeleting := False;
    
    FEditText := FOriginalValue;
    DestroyEditControl;
    
    DoEditCancel;
  end;
end;

procedure TSkiaDBGridEditing.CommitEdit;
begin
  if FIsEditing and CanCommit then
  begin
    FIsEditing := False;
    FIsInserting := False;
    FIsDeleting := False;
    
    // Update the data
    FGrid.SetCellData(FCurrentRow, FCurrentColumn, FEditText);
    
    DestroyEditControl;
    
    DoEditCommit;
  end;
end;

procedure TSkiaDBGridEditing.BeginInsert;
begin
  if CanInsert then
  begin
    FIsInserting := True;
    FIsEditing := True;
    FEditText := '';
    FOriginalValue := '';
    
    CreateEditControl;
    UpdateEditControl;
    
    DoEditStart;
  end;
end;

procedure TSkiaDBGridEditing.EndInsert;
begin
  if FIsInserting then
  begin
    if CanCommit then
      CommitEdit
    else
      CancelEdit;
  end;
end;

procedure TSkiaDBGridEditing.BeginDelete;
begin
  if CanDelete then
  begin
    FIsDeleting := True;
    FIsEditing := True;
    FEditText := '';
    FOriginalValue := FGrid.GetCellData(FCurrentRow, FCurrentColumn);
    
    CreateEditControl;
    UpdateEditControl;
    
    DoEditStart;
  end;
end;

procedure TSkiaDBGridEditing.EndDelete;
begin
  if FIsDeleting then
  begin
    if CanCommit then
      CommitEdit
    else
      CancelEdit;
  end;
end;

// Edit control operations
procedure TSkiaDBGridEditing.CreateEditControl;
begin
  if not Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
    // For now, we'll just set up the basic structure
  end;
end;

procedure TSkiaDBGridEditing.DestroyEditControl;
begin
  if Assigned(FEditControl) then
  begin
    FEditControl.Free;
    FEditControl := nil;
  end;
end;

procedure TSkiaDBGridEditing.ShowEditControl;
begin
  if Assigned(FEditControl) then
  begin
    FEditControl.Visible := True;
  end;
end;

procedure TSkiaDBGridEditing.HideEditControl;
begin
  if Assigned(FEditControl) then
  begin
    FEditControl.Visible := False;
  end;
end;

procedure TSkiaDBGridEditing.FocusEditControl;
begin
  if Assigned(FEditControl) then
  begin
    FEditControl.SetFocus;
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditControlPosition;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditControlSize;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditControlText;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditControlFont;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.UpdateEditControlColor;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

// Edit validation
function TSkiaDBGridEditing.ValidateEdit: Boolean;
begin
  Result := ValidateEditText and ValidateEditValue and ValidateEditRange and 
            ValidateEditFormat and ValidateEditRequired;
end;

function TSkiaDBGridEditing.ValidateEditText: Boolean;
begin
  Result := True; // Basic validation - can be overridden
end;

function TSkiaDBGridEditing.ValidateEditValue: Boolean;
begin
  Result := True; // Basic validation - can be overridden
end;

function TSkiaDBGridEditing.ValidateEditRange: Boolean;
begin
  Result := True; // Basic validation - can be overridden
end;

function TSkiaDBGridEditing.ValidateEditFormat: Boolean;
begin
  Result := True; // Basic validation - can be overridden
end;

function TSkiaDBGridEditing.ValidateEditRequired: Boolean;
begin
  Result := True; // Basic validation - can be overridden
end;

// Edit utilities
procedure TSkiaDBGridEditing.UndoEdit;
begin
  if FIsEditing then
  begin
    FEditText := FOriginalValue;
    UpdateEditText;
  end;
end;

procedure TSkiaDBGridEditing.RedoEdit;
begin
  // Implementation will be added in the specific platform components
end;

procedure TSkiaDBGridEditing.ClearEdit;
begin
  if FIsEditing then
  begin
    FEditText := '';
    UpdateEditText;
  end;
end;

procedure TSkiaDBGridEditing.SelectAllEdit;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.CopyEdit;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.CutEdit;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.PasteEdit;
begin
  if Assigned(FEditControl) then
  begin
    // This will be implemented in the specific platform components
  end;
end;

procedure TSkiaDBGridEditing.DeleteEdit;
begin
  if FIsEditing then
  begin
    FEditText := '';
    UpdateEditText;
  end;
end;

procedure TSkiaDBGridEditing.BackspaceEdit;
begin
  if FIsEditing and (Length(FEditText) > 0) then
  begin
    FEditText := Copy(FEditText, 1, Length(FEditText) - 1);
    UpdateEditText;
  end;
end;

// Edit events
procedure TSkiaDBGridEditing.DoEditStart;
begin
  if Assigned(FOnEditStart) then
    FOnEditStart(Self);
end;

procedure TSkiaDBGridEditing.DoEditEnd;
begin
  if Assigned(FOnEditEnd) then
    FOnEditEnd(Self);
end;

procedure TSkiaDBGridEditing.DoEditCancel;
begin
  if Assigned(FOnEditCancel) then
    FOnEditCancel(Self);
end;

procedure TSkiaDBGridEditing.DoEditCommit;
begin
  if Assigned(FOnEditCommit) then
    FOnEditCommit(Self);
end;

procedure TSkiaDBGridEditing.DoEditChange;
begin
  if Assigned(FOnEditChange) then
    FOnEditChange(Self);
end;

procedure TSkiaDBGridEditing.DoEditKeyDown(Key: Word; Shift: TShiftState);
begin
  if Assigned(FOnEditKeyDown) then
    FOnEditKeyDown(Self, Key, Shift);
end;

procedure TSkiaDBGridEditing.DoEditKeyUp(Key: Word; Shift: TShiftState);
begin
  if Assigned(FOnEditKeyUp) then
    FOnEditKeyUp(Self, Key, Shift);
end;

procedure TSkiaDBGridEditing.DoEditKeyPress(Key: Char);
begin
  if Assigned(FOnEditKeyPress) then
    FOnEditKeyPress(Self, Key);
end;

end.