unit SkiaDBGridStyles;

interface

uses
  System.Classes, System.Types, System.UITypes, System.Generics.Collections,
  SkiaDBGridTypes, SkiaDBGridCore;

type
  TSkiaDBGridStyles = class(TComponent)
  private
    FGrid: TSkiaDBGridCore;
    FDefaultStyle: TSkiaGridStyle;
    FHeaderStyle: TSkiaHeaderStyle;
    FCellStyle: TSkiaCellStyle;
    FSelectionStyle: TSkiaCellStyle;
    FFocusStyle: TSkiaCellStyle;
    FHighlightStyle: TSkiaCellStyle;
    FDisabledStyle: TSkiaCellStyle;
    FAlternateRowStyle: TSkiaCellStyle;
    FAlternateColumnStyle: TSkiaCellStyle;
    FAlternateCellStyle: TSkiaCellStyle;
    FOnStyleChanged: TNotifyEvent;
    FOnCellStyleChanged: TNotifyEvent;
    FOnHeaderStyleChanged: TNotifyEvent;
    FOnSelectionStyleChanged: TNotifyEvent;
    FOnFocusStyleChanged: TNotifyEvent;
    FOnHighlightStyleChanged: TNotifyEvent;
    FOnDisabledStyleChanged: TNotifyEvent;
    FOnAlternateRowStyleChanged: TNotifyEvent;
    FOnAlternateColumnStyleChanged: TNotifyEvent;
    FOnAlternateCellStyleChanged: TNotifyEvent;
    
    procedure SetDefaultStyle(const Value: TSkiaGridStyle);
    procedure SetHeaderStyle(const Value: TSkiaHeaderStyle);
    procedure SetCellStyle(const Value: TSkiaCellStyle);
    procedure SetSelectionStyle(const Value: TSkiaCellStyle);
    procedure SetFocusStyle(const Value: TSkiaCellStyle);
    procedure SetHighlightStyle(const Value: TSkiaCellStyle);
    procedure SetDisabledStyle(const Value: TSkiaCellStyle);
    procedure SetAlternateRowStyle(const Value: TSkiaCellStyle);
    procedure SetAlternateColumnStyle(const Value: TSkiaCellStyle);
    procedure SetAlternateCellStyle(const Value: TSkiaCellStyle);
    
    procedure UpdateDefaultStyle;
    procedure UpdateHeaderStyle;
    procedure UpdateCellStyle;
    procedure UpdateSelectionStyle;
    procedure UpdateFocusStyle;
    procedure UpdateHighlightStyle;
    procedure UpdateDisabledStyle;
    procedure UpdateAlternateRowStyle;
    procedure UpdateAlternateColumnStyle;
    procedure UpdateAlternateCellStyle;
    
    function GetStyleForCell(const Row, Column: Integer; const State: TSkiaCellState): TSkiaCellStyle;
    function GetStyleForHeader(const Column: Integer): TSkiaHeaderStyle;
    function GetStyleForGrid: TSkiaGridStyle;
    
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    
    // Style operations
    procedure ResetStyles;
    procedure ResetDefaultStyle;
    procedure ResetHeaderStyle;
    procedure ResetCellStyle;
    procedure ResetSelectionStyle;
    procedure ResetFocusStyle;
    procedure ResetHighlightStyle;
    procedure ResetDisabledStyle;
    procedure ResetAlternateRowStyle;
    procedure ResetAlternateColumnStyle;
    procedure ResetAlternateCellStyle;
    
    // Style utilities
    procedure ApplyStyle(const Style: TSkiaCellStyle; const Canvas: TSkiaCanvas; const Rect: TRect);
    procedure ApplyHeaderStyle(const Style: TSkiaHeaderStyle; const Canvas: TSkiaCanvas; const Rect: TRect);
    procedure ApplyGridStyle(const Style: TSkiaGridStyle; const Canvas: TSkiaCanvas; const Rect: TRect);
    
    // Style queries
    function GetCellStyle(const Row, Column: Integer; const State: TSkiaCellState): TSkiaCellStyle;
    function GetHeaderStyle(const Column: Integer): TSkiaHeaderStyle;
    function GetGridStyle: TSkiaGridStyle;
    function GetAlternateRowStyle(const Row: Integer): TSkiaCellStyle;
    function GetAlternateColumnStyle(const Column: Integer): TSkiaCellStyle;
    function GetAlternateCellStyle(const Row, Column: Integer): TSkiaCellStyle;
    
    // Style customization
    procedure SetCellBackgroundColor(const Color: TAlphaColor);
    procedure SetCellTextColor(const Color: TAlphaColor);
    procedure SetCellFont(const FontName: string; const FontSize: Single; const FontStyle: TFontStyles);
    procedure SetCellAlignment(const Alignment: TSkiaColumnAlignment);
    procedure SetCellPadding(const Padding: TRectF);
    
    procedure SetHeaderBackgroundColor(const Color: TAlphaColor);
    procedure SetHeaderTextColor(const Color: TAlphaColor);
    procedure SetHeaderFont(const FontName: string; const FontSize: Single; const FontStyle: TFontStyles);
    procedure SetHeaderAlignment(const Alignment: TSkiaColumnAlignment);
    procedure SetHeaderPadding(const Padding: TRectF);
    procedure SetHeaderHeight(const Height: Single);
    procedure SetHeaderSeparatorColor(const Color: TAlphaColor);
    
    procedure SetSelectionColor(const Color: TAlphaColor);
    procedure SetFocusColor(const Color: TAlphaColor);
    procedure SetHighlightColor(const Color: TAlphaColor);
    procedure SetDisabledColor(const Color: TAlphaColor);
    
    procedure SetAlternateRowColor(const Color: TAlphaColor);
    procedure SetAlternateColumnColor(const Color: TAlphaColor);
    procedure SetAlternateCellColor(const Color: TAlphaColor);
    
    // Style events
    procedure DoStyleChanged;
    procedure DoCellStyleChanged;
    procedure DoHeaderStyleChanged;
    procedure DoSelectionStyleChanged;
    procedure DoFocusStyleChanged;
    procedure DoHighlightStyleChanged;
    procedure DoDisabledStyleChanged;
    procedure DoAlternateRowStyleChanged;
    procedure DoAlternateColumnStyleChanged;
    procedure DoAlternateCellStyleChanged;
    
    // Properties
    property Grid: TSkiaDBGridCore read FGrid;
    property DefaultStyle: TSkiaGridStyle read FDefaultStyle write SetDefaultStyle;
    property HeaderStyle: TSkiaHeaderStyle read FHeaderStyle write SetHeaderStyle;
    property CellStyle: TSkiaCellStyle read FCellStyle write SetCellStyle;
    property SelectionStyle: TSkiaCellStyle read FSelectionStyle write SetSelectionStyle;
    property FocusStyle: TSkiaCellStyle read FFocusStyle write SetFocusStyle;
    property HighlightStyle: TSkiaCellStyle read FHighlightStyle write SetHighlightStyle;
    property DisabledStyle: TSkiaCellStyle read FDisabledStyle write SetDisabledStyle;
    property AlternateRowStyle: TSkiaCellStyle read FAlternateRowStyle write SetAlternateRowStyle;
    property AlternateColumnStyle: TSkiaCellStyle read FAlternateColumnStyle write SetAlternateColumnStyle;
    property AlternateCellStyle: TSkiaCellStyle read FAlternateCellStyle write SetAlternateCellStyle;
    
    // Events
    property OnStyleChanged: TNotifyEvent read FOnStyleChanged write FOnStyleChanged;
    property OnCellStyleChanged: TNotifyEvent read FOnCellStyleChanged write FOnCellStyleChanged;
    property OnHeaderStyleChanged: TNotifyEvent read FOnHeaderStyleChanged write FOnHeaderStyleChanged;
    property OnSelectionStyleChanged: TNotifyEvent read FOnSelectionStyleChanged write FOnSelectionStyleChanged;
    property OnFocusStyleChanged: TNotifyEvent read FOnFocusStyleChanged write FOnFocusStyleChanged;
    property OnHighlightStyleChanged: TNotifyEvent read FOnHighlightStyleChanged write FOnHighlightStyleChanged;
    property OnDisabledStyleChanged: TNotifyEvent read FOnDisabledStyleChanged write FOnDisabledStyleChanged;
    property OnAlternateRowStyleChanged: TNotifyEvent read FOnAlternateRowStyleChanged write FOnAlternateRowStyleChanged;
    property OnAlternateColumnStyleChanged: TNotifyEvent read FOnAlternateColumnStyleChanged write FOnAlternateColumnStyleChanged;
    property OnAlternateCellStyleChanged: TNotifyEvent read FOnAlternateCellStyleChanged write FOnAlternateCellStyleChanged;
  end;

implementation

{ TSkiaDBGridStyles }

constructor TSkiaDBGridStyles.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FGrid := nil;
  
  // Initialize default styles
  FDefaultStyle.BackgroundColor := DEFAULT_BACKGROUND_COLOR;
  FDefaultStyle.BorderColor := DEFAULT_BORDER_COLOR;
  FDefaultStyle.BorderWidth := DEFAULT_BORDER_WIDTH;
  FDefaultStyle.CellStyle.BackgroundColor := DEFAULT_BACKGROUND_COLOR;
  FDefaultStyle.CellStyle.TextColor := DEFAULT_TEXT_COLOR;
  FDefaultStyle.CellStyle.FontName := 'Arial';
  FDefaultStyle.CellStyle.FontSize := 10;
  FDefaultStyle.CellStyle.FontStyle := [];
  FDefaultStyle.CellStyle.Alignment := caLeft;
  FDefaultStyle.CellStyle.Padding := TRectF.Create(2, 2, 2, 2);
  FDefaultStyle.HeaderStyle.BackgroundColor := DEFAULT_HEADER_BACKGROUND_COLOR;
  FDefaultStyle.HeaderStyle.TextColor := DEFAULT_HEADER_TEXT_COLOR;
  FDefaultStyle.HeaderStyle.FontName := 'Arial';
  FDefaultStyle.HeaderStyle.FontSize := 10;
  FDefaultStyle.HeaderStyle.FontStyle := [fsBold];
  FDefaultStyle.HeaderStyle.Alignment := caLeft;
  FDefaultStyle.HeaderStyle.Padding := TRectF.Create(2, 2, 2, 2);
  FDefaultStyle.HeaderStyle.Height := DEFAULT_HEADER_HEIGHT;
  FDefaultStyle.HeaderStyle.SeparatorColor := DEFAULT_BORDER_COLOR;
  FDefaultStyle.SelectionColor := DEFAULT_SELECTION_COLOR;
  FDefaultStyle.FocusColor := DEFAULT_FOCUS_COLOR;
  FDefaultStyle.HighlightColor := DEFAULT_HIGHLIGHT_COLOR;
  FDefaultStyle.DisabledColor := DEFAULT_DISABLED_COLOR;
  
  // Initialize other styles
  FHeaderStyle := FDefaultStyle.HeaderStyle;
  FCellStyle := FDefaultStyle.CellStyle;
  FSelectionStyle := FDefaultStyle.CellStyle;
  FSelectionStyle.BackgroundColor := FDefaultStyle.SelectionColor;
  FFocusStyle := FDefaultStyle.CellStyle;
  FFocusStyle.BackgroundColor := FDefaultStyle.FocusColor;
  FHighlightStyle := FDefaultStyle.CellStyle;
  FHighlightStyle.BackgroundColor := FDefaultStyle.HighlightColor;
  FDisabledStyle := FDefaultStyle.CellStyle;
  FDisabledStyle.BackgroundColor := FDefaultStyle.DisabledColor;
  FAlternateRowStyle := FDefaultStyle.CellStyle;
  FAlternateColumnStyle := FDefaultStyle.CellStyle;
  FAlternateCellStyle := FDefaultStyle.CellStyle;
end;

destructor TSkiaDBGridStyles.Destroy;
begin
  inherited Destroy;
end;

procedure TSkiaDBGridStyles.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
  begin
    if AComponent = FGrid then
      FGrid := nil;
  end;
end;

procedure TSkiaDBGridStyles.SetDefaultStyle(const Value: TSkiaGridStyle);
begin
  if FDefaultStyle <> Value then
  begin
    FDefaultStyle := Value;
    UpdateDefaultStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetHeaderStyle(const Value: TSkiaHeaderStyle);
begin
  if FHeaderStyle <> Value then
  begin
    FHeaderStyle := Value;
    UpdateHeaderStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetCellStyle(const Value: TSkiaCellStyle);
begin
  if FCellStyle <> Value then
  begin
    FCellStyle := Value;
    UpdateCellStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetSelectionStyle(const Value: TSkiaCellStyle);
begin
  if FSelectionStyle <> Value then
  begin
    FSelectionStyle := Value;
    UpdateSelectionStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetFocusStyle(const Value: TSkiaCellStyle);
begin
  if FFocusStyle <> Value then
  begin
    FFocusStyle := Value;
    UpdateFocusStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetHighlightStyle(const Value: TSkiaCellStyle);
begin
  if FHighlightStyle <> Value then
  begin
    FHighlightStyle := Value;
    UpdateHighlightStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetDisabledStyle(const Value: TSkiaCellStyle);
begin
  if FDisabledStyle <> Value then
  begin
    FDisabledStyle := Value;
    UpdateDisabledStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetAlternateRowStyle(const Value: TSkiaCellStyle);
begin
  if FAlternateRowStyle <> Value then
  begin
    FAlternateRowStyle := Value;
    UpdateAlternateRowStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetAlternateColumnStyle(const Value: TSkiaCellStyle);
begin
  if FAlternateColumnStyle <> Value then
  begin
    FAlternateColumnStyle := Value;
    UpdateAlternateColumnStyle;
  end;
end;

procedure TSkiaDBGridStyles.SetAlternateCellStyle(const Value: TSkiaCellStyle);
begin
  if FAlternateCellStyle <> Value then
  begin
    FAlternateCellStyle := Value;
    UpdateAlternateCellStyle;
  end;
end;

procedure TSkiaDBGridStyles.UpdateDefaultStyle;
begin
  DoStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateHeaderStyle;
begin
  DoHeaderStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateCellStyle;
begin
  DoCellStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateSelectionStyle;
begin
  DoSelectionStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateFocusStyle;
begin
  DoFocusStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateHighlightStyle;
begin
  DoHighlightStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateDisabledStyle;
begin
  DoDisabledStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateAlternateRowStyle;
begin
  DoAlternateRowStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateAlternateColumnStyle;
begin
  DoAlternateColumnStyleChanged;
end;

procedure TSkiaDBGridStyles.UpdateAlternateCellStyle;
begin
  DoAlternateCellStyleChanged;
end;

function TSkiaDBGridStyles.GetStyleForCell(const Row, Column: Integer; const State: TSkiaCellState): TSkiaCellStyle;
begin
  case State of
    csNormal:
      Result := FCellStyle;
    csSelected:
      Result := FSelectionStyle;
    csFocused:
      Result := FFocusStyle;
    csEditing:
      Result := FCellStyle; // Use normal style for editing
    csHighlighted:
      Result := FHighlightStyle;
    csDisabled:
      Result := FDisabledStyle;
    else
      Result := FCellStyle;
  end;
end;

function TSkiaDBGridStyles.GetStyleForHeader(const Column: Integer): TSkiaHeaderStyle;
begin
  Result := FHeaderStyle;
end;

function TSkiaDBGridStyles.GetStyleForGrid: TSkiaGridStyle;
begin
  Result := FDefaultStyle;
end;

// Style operations
procedure TSkiaDBGridStyles.ResetStyles;
begin
  ResetDefaultStyle;
  ResetHeaderStyle;
  ResetCellStyle;
  ResetSelectionStyle;
  ResetFocusStyle;
  ResetHighlightStyle;
  ResetDisabledStyle;
  ResetAlternateRowStyle;
  ResetAlternateColumnStyle;
  ResetAlternateCellStyle;
end;

procedure TSkiaDBGridStyles.ResetDefaultStyle;
begin
  // Reset to default values
  FDefaultStyle.BackgroundColor := DEFAULT_BACKGROUND_COLOR;
  FDefaultStyle.BorderColor := DEFAULT_BORDER_COLOR;
  FDefaultStyle.BorderWidth := DEFAULT_BORDER_WIDTH;
  FDefaultStyle.CellStyle.BackgroundColor := DEFAULT_BACKGROUND_COLOR;
  FDefaultStyle.CellStyle.TextColor := DEFAULT_TEXT_COLOR;
  FDefaultStyle.CellStyle.FontName := 'Arial';
  FDefaultStyle.CellStyle.FontSize := 10;
  FDefaultStyle.CellStyle.FontStyle := [];
  FDefaultStyle.CellStyle.Alignment := caLeft;
  FDefaultStyle.CellStyle.Padding := TRectF.Create(2, 2, 2, 2);
  FDefaultStyle.HeaderStyle.BackgroundColor := DEFAULT_HEADER_BACKGROUND_COLOR;
  FDefaultStyle.HeaderStyle.TextColor := DEFAULT_HEADER_TEXT_COLOR;
  FDefaultStyle.HeaderStyle.FontName := 'Arial';
  FDefaultStyle.HeaderStyle.FontSize := 10;
  FDefaultStyle.HeaderStyle.FontStyle := [fsBold];
  FDefaultStyle.HeaderStyle.Alignment := caLeft;
  FDefaultStyle.HeaderStyle.Padding := TRectF.Create(2, 2, 2, 2);
  FDefaultStyle.HeaderStyle.Height := DEFAULT_HEADER_HEIGHT;
  FDefaultStyle.HeaderStyle.SeparatorColor := DEFAULT_BORDER_COLOR;
  FDefaultStyle.SelectionColor := DEFAULT_SELECTION_COLOR;
  FDefaultStyle.FocusColor := DEFAULT_FOCUS_COLOR;
  FDefaultStyle.HighlightColor := DEFAULT_HIGHLIGHT_COLOR;
  FDefaultStyle.DisabledColor := DEFAULT_DISABLED_COLOR;
  UpdateDefaultStyle;
end;

procedure TSkiaDBGridStyles.ResetHeaderStyle;
begin
  FHeaderStyle := FDefaultStyle.HeaderStyle;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.ResetCellStyle;
begin
  FCellStyle := FDefaultStyle.CellStyle;
  UpdateCellStyle;
end;

procedure TSkiaDBGridStyles.ResetSelectionStyle;
begin
  FSelectionStyle := FDefaultStyle.CellStyle;
  FSelectionStyle.BackgroundColor := FDefaultStyle.SelectionColor;
  UpdateSelectionStyle;
end;

procedure TSkiaDBGridStyles.ResetFocusStyle;
begin
  FFocusStyle := FDefaultStyle.CellStyle;
  FFocusStyle.BackgroundColor := FDefaultStyle.FocusColor;
  UpdateFocusStyle;
end;

procedure TSkiaDBGridStyles.ResetHighlightStyle;
begin
  FHighlightStyle := FDefaultStyle.CellStyle;
  FHighlightStyle.BackgroundColor := FDefaultStyle.HighlightColor;
  UpdateHighlightStyle;
end;

procedure TSkiaDBGridStyles.ResetDisabledStyle;
begin
  FDisabledStyle := FDefaultStyle.CellStyle;
  FDisabledStyle.BackgroundColor := FDefaultStyle.DisabledColor;
  UpdateDisabledStyle;
end;

procedure TSkiaDBGridStyles.ResetAlternateRowStyle;
begin
  FAlternateRowStyle := FDefaultStyle.CellStyle;
  UpdateAlternateRowStyle;
end;

procedure TSkiaDBGridStyles.ResetAlternateColumnStyle;
begin
  FAlternateColumnStyle := FDefaultStyle.CellStyle;
  UpdateAlternateColumnStyle;
end;

procedure TSkiaDBGridStyles.ResetAlternateCellStyle;
begin
  FAlternateCellStyle := FDefaultStyle.CellStyle;
  UpdateAlternateCellStyle;
end;

// Style utilities
procedure TSkiaDBGridStyles.ApplyStyle(const Style: TSkiaCellStyle; const Canvas: TSkiaCanvas; const Rect: TRect);
begin
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridStyles.ApplyHeaderStyle(const Style: TSkiaHeaderStyle; const Canvas: TSkiaCanvas; const Rect: TRect);
begin
  // This will be implemented in the specific platform components
end;

procedure TSkiaDBGridStyles.ApplyGridStyle(const Style: TSkiaGridStyle; const Canvas: TSkiaCanvas; const Rect: TRect);
begin
  // This will be implemented in the specific platform components
end;

// Style queries
function TSkiaDBGridStyles.GetCellStyle(const Row, Column: Integer; const State: TSkiaCellState): TSkiaCellStyle;
begin
  Result := GetStyleForCell(Row, Column, State);
end;

function TSkiaDBGridStyles.GetHeaderStyle(const Column: Integer): TSkiaHeaderStyle;
begin
  Result := GetStyleForHeader(Column);
end;

function TSkiaDBGridStyles.GetGridStyle: TSkiaGridStyle;
begin
  Result := GetStyleForGrid;
end;

function TSkiaDBGridStyles.GetAlternateRowStyle(const Row: Integer): TSkiaCellStyle;
begin
  if (Row mod 2) = 0 then
    Result := FAlternateRowStyle
  else
    Result := FCellStyle;
end;

function TSkiaDBGridStyles.GetAlternateColumnStyle(const Column: Integer): TSkiaCellStyle;
begin
  if (Column mod 2) = 0 then
    Result := FAlternateColumnStyle
  else
    Result := FCellStyle;
end;

function TSkiaDBGridStyles.GetAlternateCellStyle(const Row, Column: Integer): TSkiaCellStyle;
begin
  if ((Row + Column) mod 2) = 0 then
    Result := FAlternateCellStyle
  else
    Result := FCellStyle;
end;

// Style customization
procedure TSkiaDBGridStyles.SetCellBackgroundColor(const Color: TAlphaColor);
begin
  FCellStyle.BackgroundColor := Color;
  UpdateCellStyle;
end;

procedure TSkiaDBGridStyles.SetCellTextColor(const Color: TAlphaColor);
begin
  FCellStyle.TextColor := Color;
  UpdateCellStyle;
end;

procedure TSkiaDBGridStyles.SetCellFont(const FontName: string; const FontSize: Single; const FontStyle: TFontStyles);
begin
  FCellStyle.FontName := FontName;
  FCellStyle.FontSize := FontSize;
  FCellStyle.FontStyle := FontStyle;
  UpdateCellStyle;
end;

procedure TSkiaDBGridStyles.SetCellAlignment(const Alignment: TSkiaColumnAlignment);
begin
  FCellStyle.Alignment := Alignment;
  UpdateCellStyle;
end;

procedure TSkiaDBGridStyles.SetCellPadding(const Padding: TRectF);
begin
  FCellStyle.Padding := Padding;
  UpdateCellStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderBackgroundColor(const Color: TAlphaColor);
begin
  FHeaderStyle.BackgroundColor := Color;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderTextColor(const Color: TAlphaColor);
begin
  FHeaderStyle.TextColor := Color;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderFont(const FontName: string; const FontSize: Single; const FontStyle: TFontStyles);
begin
  FHeaderStyle.FontName := FontName;
  FHeaderStyle.FontSize := FontSize;
  FHeaderStyle.FontStyle := FontStyle;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderAlignment(const Alignment: TSkiaColumnAlignment);
begin
  FHeaderStyle.Alignment := Alignment;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderPadding(const Padding: TRectF);
begin
  FHeaderStyle.Padding := Padding;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderHeight(const Height: Single);
begin
  FHeaderStyle.Height := Height;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetHeaderSeparatorColor(const Color: TAlphaColor);
begin
  FHeaderStyle.SeparatorColor := Color;
  UpdateHeaderStyle;
end;

procedure TSkiaDBGridStyles.SetSelectionColor(const Color: TAlphaColor);
begin
  FSelectionStyle.BackgroundColor := Color;
  UpdateSelectionStyle;
end;

procedure TSkiaDBGridStyles.SetFocusColor(const Color: TAlphaColor);
begin
  FFocusStyle.BackgroundColor := Color;
  UpdateFocusStyle;
end;

procedure TSkiaDBGridStyles.SetHighlightColor(const Color: TAlphaColor);
begin
  FHighlightStyle.BackgroundColor := Color;
  UpdateHighlightStyle;
end;

procedure TSkiaDBGridStyles.SetDisabledColor(const Color: TAlphaColor);
begin
  FDisabledStyle.BackgroundColor := Color;
  UpdateDisabledStyle;
end;

procedure TSkiaDBGridStyles.SetAlternateRowColor(const Color: TAlphaColor);
begin
  FAlternateRowStyle.BackgroundColor := Color;
  UpdateAlternateRowStyle;
end;

procedure TSkiaDBGridStyles.SetAlternateColumnColor(const Color: TAlphaColor);
begin
  FAlternateColumnStyle.BackgroundColor := Color;
  UpdateAlternateColumnStyle;
end;

procedure TSkiaDBGridStyles.SetAlternateCellColor(const Color: TAlphaColor);
begin
  FAlternateCellStyle.BackgroundColor := Color;
  UpdateAlternateCellStyle;
end;

// Style events
procedure TSkiaDBGridStyles.DoStyleChanged;
begin
  if Assigned(FOnStyleChanged) then
    FOnStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoCellStyleChanged;
begin
  if Assigned(FOnCellStyleChanged) then
    FOnCellStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoHeaderStyleChanged;
begin
  if Assigned(FOnHeaderStyleChanged) then
    FOnHeaderStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoSelectionStyleChanged;
begin
  if Assigned(FOnSelectionStyleChanged) then
    FOnSelectionStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoFocusStyleChanged;
begin
  if Assigned(FOnFocusStyleChanged) then
    FOnFocusStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoHighlightStyleChanged;
begin
  if Assigned(FOnHighlightStyleChanged) then
    FOnHighlightStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoDisabledStyleChanged;
begin
  if Assigned(FOnDisabledStyleChanged) then
    FOnDisabledStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoAlternateRowStyleChanged;
begin
  if Assigned(FOnAlternateRowStyleChanged) then
    FOnAlternateRowStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoAlternateColumnStyleChanged;
begin
  if Assigned(FOnAlternateColumnStyleChanged) then
    FOnAlternateColumnStyleChanged(Self);
end;

procedure TSkiaDBGridStyles.DoAlternateCellStyleChanged;
begin
  if Assigned(FOnAlternateCellStyleChanged) then
    FOnAlternateCellStyleChanged(Self);
end;

end.