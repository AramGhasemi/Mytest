unit SkDbGrid.Types;

interface

uses
  System.Classes,
  System.SysUtils,
  System.UITypes,
  System.Types;

type
  TSkDbGridOption = (
    goHeader,
    goIndicator,
    goRowSelect,
    goColMoving,
    goColSizing,
    goEditing,
    goVertLines,
    goHorzLines,
    goMultiSelect,
    goRowNumbers,
    goAutoFitColumns,
    goGridLinesSkiaAA,
    goAlternatingRowColors
  );

  TSkDbGridOptions = set of TSkDbGridOption;

  TSkDbGridSortOrder = (
    soNone,
    soAscending,
    soDescending
  );

  // Simple record for cell addressing
  TSkDbGridCell = record
    Col: Integer;
    Row: Integer;
  end;

  // Visual style configuration shared by VCL and FMX controls
  TSkDbGridStyle = class(TPersistent)
  private
    FBackgroundColor: TAlphaColor;
    FHeaderColor: TAlphaColor;
    FHeaderTextColor: TAlphaColor;
    FGridLineColor: TAlphaColor;
    FTextColor: TAlphaColor;
    FSelectionColor: TAlphaColor;
    FSelectionTextColor: TAlphaColor;
    FAlternatingRowColor: TAlphaColor;
    FFontSize: Single;
    FGridLineThickness: Single;
    FOnChange: TNotifyEvent;
    procedure DoChange;
    procedure SetAlphaColor(var Target: TAlphaColor; const Value: TAlphaColor);
    procedure SetFontSize(const Value: Single);
    procedure SetGridLineThickness(const Value: Single);
  protected
    procedure AssignTo(Dest: TPersistent); override;
  public
    constructor Create;
  published
    property BackgroundColor: TAlphaColor read FBackgroundColor write SetAlphaColor;
    property HeaderColor: TAlphaColor read FHeaderColor write SetAlphaColor;
    property HeaderTextColor: TAlphaColor read FHeaderTextColor write SetAlphaColor;
    property GridLineColor: TAlphaColor read FGridLineColor write SetAlphaColor;
    property TextColor: TAlphaColor read FTextColor write SetAlphaColor;
    property SelectionColor: TAlphaColor read FSelectionColor write SetAlphaColor;
    property SelectionTextColor: TAlphaColor read FSelectionTextColor write SetAlphaColor;
    property AlternatingRowColor: TAlphaColor read FAlternatingRowColor write SetAlphaColor;
    property FontSize: Single read FFontSize write SetFontSize;
    property GridLineThickness: Single read FGridLineThickness write SetGridLineThickness;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

implementation

{ TSkDbGridStyle }

procedure TSkDbGridStyle.AssignTo(Dest: TPersistent);
begin
  if Dest is TSkDbGridStyle then
  begin
    TSkDbGridStyle(Dest).FBackgroundColor := FBackgroundColor;
    TSkDbGridStyle(Dest).FHeaderColor := FHeaderColor;
    TSkDbGridStyle(Dest).FHeaderTextColor := FHeaderTextColor;
    TSkDbGridStyle(Dest).FGridLineColor := FGridLineColor;
    TSkDbGridStyle(Dest).FTextColor := FTextColor;
    TSkDbGridStyle(Dest).FSelectionColor := FSelectionColor;
    TSkDbGridStyle(Dest).FSelectionTextColor := FSelectionTextColor;
    TSkDbGridStyle(Dest).FAlternatingRowColor := FAlternatingRowColor;
    TSkDbGridStyle(Dest).FFontSize := FFontSize;
    TSkDbGridStyle(Dest).FGridLineThickness := FGridLineThickness;
    TSkDbGridStyle(Dest).DoChange;
  end
  else
    inherited;
end;

constructor TSkDbGridStyle.Create;
begin
  inherited Create;
  // Reasonable defaults
  FBackgroundColor := $FFFFFFFF; // white
  FHeaderColor := $FFF2F2F2;     // light gray
  FHeaderTextColor := $FF000000; // black
  FGridLineColor := $FFDDDDDD;   // light gray
  FTextColor := $FF1E1E1E;       // near-black
  FSelectionColor := $FF0A84FF;  // blue selection
  FSelectionTextColor := $FFFFFFFF; // white
  FAlternatingRowColor := $FFF9F9F9; // very light gray
  FFontSize := 12;
  FGridLineThickness := 1;
end;

procedure TSkDbGridStyle.DoChange;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TSkDbGridStyle.SetAlphaColor(var Target: TAlphaColor; const Value: TAlphaColor);
begin
  if Target <> Value then
  begin
    Target := Value;
    DoChange;
  end;
end;

procedure TSkDbGridStyle.SetFontSize(const Value: Single);
begin
  if Abs(FFontSize - Value) > 0.01 then
  begin
    FFontSize := Value;
    DoChange;
  end;
end;

procedure TSkDbGridStyle.SetGridLineThickness(const Value: Single);
begin
  if Abs(FGridLineThickness - Value) > 0.01 then
  begin
    FGridLineThickness := Value;
    DoChange;
  end;
end;

end.
