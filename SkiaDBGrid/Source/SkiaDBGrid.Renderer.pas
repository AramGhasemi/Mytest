unit SkiaDBGrid.Renderer;

{$IFDEF FPC}
  {$mode delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls,
  {$IFDEF SKIA}
  Skia, Skia.FMX,
  {$ENDIF}
  SkiaDBGrid.Base;

type
  // Skia rendering context
  TSkiaRenderContext = record
    Canvas: ISkCanvas;
    Paint: ISkPaint;
    Font: ISkFont;
    Typeface: ISkTypeface;
    Width: Single;
    Height: Single;
  end;

  // Skia renderer class
  TSkiaDBGridRenderer = class
  private
    FContext: TSkiaRenderContext;
    FGrid: TSkiaDBGridBase;
    FAntiAlias: Boolean;
    FSubPixelText: Boolean;
    procedure SetupPaint;
    procedure SetupFont(const FontName: string; Size: Single; Style: TFontStyles);
    function ColorToSkColor(Color: TColor): TSkColor;
    function AlignmentToSkTextAlign(Alignment: TAlignment): TSkTextAlign;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    destructor Destroy; override;
    
    // Rendering methods
    procedure BeginRender(Canvas: ISkCanvas; Width, Height: Single);
    procedure EndRender;
    
    procedure DrawBackground(const Rect: TRectF; Color: TColor);
    procedure DrawCell(const Rect: TRectF; const Text: string; 
      BackColor, TextColor: TColor; Font: TFont; Alignment: TAlignment;
      Selected: Boolean = False);
    procedure DrawHeader(const Rect: TRectF; const Text: string; 
      BackColor, TextColor: TColor; Font: TFont; SortOrder: TSkiaDBGridSortOrder);
    procedure DrawGridLines(const Rect: TRectF; LineColor: TColor; LineWidth: Single);
    procedure DrawSelection(const Rect: TRectF; Color: TColor; Alpha: Byte = 128);
    procedure DrawSortIndicator(const Rect: TRectF; SortOrder: TSkiaDBGridSortOrder; Color: TColor);
    procedure DrawFocusRect(const Rect: TRectF; Color: TColor);
    
    // Gradient and effects
    procedure DrawGradientBackground(const Rect: TRectF; StartColor, EndColor: TColor; 
      Vertical: Boolean = True);
    procedure DrawRoundedRect(const Rect: TRectF; Color: TColor; CornerRadius: Single);
    procedure DrawShadow(const Rect: TRectF; Color: TColor; BlurRadius: Single; 
      OffsetX, OffsetY: Single);
    
    // Text measurement
    function MeasureText(const Text: string; Font: TFont): TSizeF;
    function GetTextHeight(Font: TFont): Single;
    
    // Properties
    property AntiAlias: Boolean read FAntiAlias write FAntiAlias;
    property SubPixelText: Boolean read FSubPixelText write FSubPixelText;
  end;

  // Modern theme renderer
  TSkiaDBGridModernRenderer = class(TSkiaDBGridRenderer)
  private
    FAccentColor: TColor;
    FDarkMode: Boolean;
    function GetThemeColor(BaseColor: TColor): TColor;
  public
    constructor Create(AGrid: TSkiaDBGridBase);
    
    procedure DrawModernCell(const Rect: TRectF; const Text: string; 
      BackColor, TextColor: TColor; Font: TFont; Alignment: TAlignment;
      Selected, Hovered: Boolean);
    procedure DrawModernHeader(const Rect: TRectF; const Text: string; 
      SortOrder: TSkiaDBGridSortOrder; Hovered: Boolean);
    
    property AccentColor: TColor read FAccentColor write FAccentColor;
    property DarkMode: Boolean read FDarkMode write FDarkMode;
  end;

implementation

{ TSkiaDBGridRenderer }

constructor TSkiaDBGridRenderer.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create;
  FGrid := AGrid;
  FAntiAlias := True;
  FSubPixelText := True;
  
  // Initialize Skia objects
  FContext.Paint := TSkPaint.Create;
  FContext.Font := TSkFont.Create;
  FContext.Typeface := TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal);
end;

destructor TSkiaDBGridRenderer.Destroy;
begin
  // Skia objects are automatically freed by interface reference counting
  inherited Destroy;
end;

function TSkiaDBGridRenderer.AlignmentToSkTextAlign(Alignment: TAlignment): TSkTextAlign;
begin
  case Alignment of
    taLeftJustify: Result := TSkTextAlign.Left;
    taRightJustify: Result := TSkTextAlign.Right;
    taCenter: Result := TSkTextAlign.Center;
  else
    Result := TSkTextAlign.Left;
  end;
end;

procedure TSkiaDBGridRenderer.BeginRender(Canvas: ISkCanvas; Width, Height: Single);
begin
  FContext.Canvas := Canvas;
  FContext.Width := Width;
  FContext.Height := Height;
  
  // Save canvas state
  Canvas.Save;
  
  // Setup default paint properties
  SetupPaint;
end;

function TSkiaDBGridRenderer.ColorToSkColor(Color: TColor): TSkColor;
var
  RGB: TColorRef;
begin
  RGB := ColorToRGB(Color);
  Result := TSkColor.Create(GetRValue(RGB), GetGValue(RGB), GetBValue(RGB), 255);
end;

procedure TSkiaDBGridRenderer.DrawBackground(const Rect: TRectF; Color: TColor);
begin
  FContext.Paint.Color := ColorToSkColor(Color);
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawRect(TSkRect.Create(Rect), FContext.Paint);
end;

procedure TSkiaDBGridRenderer.DrawCell(const Rect: TRectF; const Text: string;
  BackColor, TextColor: TColor; Font: TFont; Alignment: TAlignment; Selected: Boolean);
var
  TextRect: TRectF;
  TextY: Single;
begin
  // Draw background
  if Selected then
    DrawSelection(Rect, BackColor, 180)
  else
    DrawBackground(Rect, BackColor);
  
  // Setup font
  SetupFont(Font.Name, Font.Size, Font.Style);
  
  // Calculate text position
  TextRect := Rect;
  TextRect.Inflate(-4, -2);
  TextY := TextRect.Top + (TextRect.Height - GetTextHeight(Font)) / 2;
  
  // Draw text
  FContext.Paint.Color := ColorToSkColor(TextColor);
  FContext.Paint.Style := TSkPaintStyle.Fill;
  
  case Alignment of
    taLeftJustify:
      FContext.Canvas.DrawSimpleText(Text, TextRect.Left, TextY, FContext.Font, FContext.Paint);
    taRightJustify:
      FContext.Canvas.DrawSimpleText(Text, TextRect.Right, TextY, FContext.Font, FContext.Paint);
    taCenter:
      FContext.Canvas.DrawSimpleText(Text, TextRect.Left + TextRect.Width / 2, TextY, FContext.Font, FContext.Paint);
  end;
end;

procedure TSkiaDBGridRenderer.DrawFocusRect(const Rect: TRectF; Color: TColor);
begin
  FContext.Paint.Color := ColorToSkColor(Color);
  FContext.Paint.Style := TSkPaintStyle.Stroke;
  FContext.Paint.StrokeWidth := 2;
  FContext.Paint.PathEffect := TSkPathEffect.MakeDash([5, 5], 0);
  
  FContext.Canvas.DrawRect(TSkRect.Create(Rect), FContext.Paint);
  
  // Reset path effect
  FContext.Paint.PathEffect := nil;
end;

procedure TSkiaDBGridRenderer.DrawGradientBackground(const Rect: TRectF;
  StartColor, EndColor: TColor; Vertical: Boolean);
var
  Shader: ISkShader;
  Colors: TArray<TSkColor>;
  Points: TArray<TSkPoint>;
begin
  Colors := [ColorToSkColor(StartColor), ColorToSkColor(EndColor)];
  
  if Vertical then
    Points := [TSkPoint.Create(Rect.Left, Rect.Top), TSkPoint.Create(Rect.Left, Rect.Bottom)]
  else
    Points := [TSkPoint.Create(Rect.Left, Rect.Top), TSkPoint.Create(Rect.Right, Rect.Top)];
    
  Shader := TSkShader.MakeLinearGradient(Points[0], Points[1], Colors, nil, TSkTileMode.Clamp);
  
  FContext.Paint.Shader := Shader;
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawRect(TSkRect.Create(Rect), FContext.Paint);
  
  // Reset shader
  FContext.Paint.Shader := nil;
end;

procedure TSkiaDBGridRenderer.DrawGridLines(const Rect: TRectF; LineColor: TColor; LineWidth: Single);
begin
  FContext.Paint.Color := ColorToSkColor(LineColor);
  FContext.Paint.Style := TSkPaintStyle.Stroke;
  FContext.Paint.StrokeWidth := LineWidth;
  
  // Draw horizontal line (bottom)
  FContext.Canvas.DrawLine(TSkPoint.Create(Rect.Left, Rect.Bottom), 
                          TSkPoint.Create(Rect.Right, Rect.Bottom), FContext.Paint);
  
  // Draw vertical line (right)
  FContext.Canvas.DrawLine(TSkPoint.Create(Rect.Right, Rect.Top), 
                          TSkPoint.Create(Rect.Right, Rect.Bottom), FContext.Paint);
end;

procedure TSkiaDBGridRenderer.DrawHeader(const Rect: TRectF; const Text: string;
  BackColor, TextColor: TColor; Font: TFont; SortOrder: TSkiaDBGridSortOrder);
var
  TextRect: TRectF;
  SortRect: TRectF;
  TextY: Single;
begin
  // Draw gradient background
  DrawGradientBackground(Rect, BackColor, TColor($F0F0F0), True);
  
  // Setup font
  SetupFont(Font.Name, Font.Size, Font.Style);
  
  // Calculate text area
  TextRect := Rect;
  TextRect.Inflate(-6, -2);
  
  // Reserve space for sort indicator
  if SortOrder <> soNone then
  begin
    SortRect := TextRect;
    SortRect.Left := SortRect.Right - 16;
    TextRect.Right := SortRect.Left - 4;
  end;
  
  // Draw text
  TextY := TextRect.Top + (TextRect.Height - GetTextHeight(Font)) / 2;
  FContext.Paint.Color := ColorToSkColor(TextColor);
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawSimpleText(Text, TextRect.Left, TextY, FContext.Font, FContext.Paint);
  
  // Draw sort indicator
  if SortOrder <> soNone then
    DrawSortIndicator(SortRect, SortOrder, TextColor);
  
  // Draw border
  DrawGridLines(Rect, TColor($D0D0D0), 1);
end;

procedure TSkiaDBGridRenderer.DrawRoundedRect(const Rect: TRectF; Color: TColor; CornerRadius: Single);
var
  RoundRect: ISkRoundRect;
begin
  RoundRect := TSkRoundRect.Create;
  RoundRect.SetRectXY(TSkRect.Create(Rect), CornerRadius, CornerRadius);
  
  FContext.Paint.Color := ColorToSkColor(Color);
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawRoundRect(RoundRect, FContext.Paint);
end;

procedure TSkiaDBGridRenderer.DrawSelection(const Rect: TRectF; Color: TColor; Alpha: Byte);
var
  SelectColor: TSkColor;
begin
  SelectColor := ColorToSkColor(Color);
  SelectColor.Alpha := Alpha;
  
  FContext.Paint.Color := SelectColor;
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawRect(TSkRect.Create(Rect), FContext.Paint);
end;

procedure TSkiaDBGridRenderer.DrawShadow(const Rect: TRectF; Color: TColor;
  BlurRadius, OffsetX, OffsetY: Single);
var
  ShadowRect: TRectF;
  Filter: ISkImageFilter;
begin
  ShadowRect := Rect;
  ShadowRect.Offset(OffsetX, OffsetY);
  
  Filter := TSkImageFilter.MakeDropShadow(OffsetX, OffsetY, BlurRadius, BlurRadius, 
                                         ColorToSkColor(Color));
  
  FContext.Paint.ImageFilter := Filter;
  FContext.Paint.Color := ColorToSkColor(Color);
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawRect(TSkRect.Create(ShadowRect), FContext.Paint);
  
  // Reset filter
  FContext.Paint.ImageFilter := nil;
end;

procedure TSkiaDBGridRenderer.DrawSortIndicator(const Rect: TRectF;
  SortOrder: TSkiaDBGridSortOrder; Color: TColor);
var
  Path: ISkPath;
  CenterX, CenterY: Single;
begin
  CenterX := Rect.Left + Rect.Width / 2;
  CenterY := Rect.Top + Rect.Height / 2;
  
  Path := TSkPath.Create;
  
  if SortOrder = soAscending then
  begin
    // Up arrow
    Path.MoveTo(CenterX, CenterY - 4);
    Path.LineTo(CenterX - 4, CenterY + 2);
    Path.LineTo(CenterX + 4, CenterY + 2);
    Path.Close;
  end
  else
  begin
    // Down arrow
    Path.MoveTo(CenterX, CenterY + 4);
    Path.LineTo(CenterX - 4, CenterY - 2);
    Path.LineTo(CenterX + 4, CenterY - 2);
    Path.Close;
  end;
  
  FContext.Paint.Color := ColorToSkColor(Color);
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Canvas.DrawPath(Path, FContext.Paint);
end;

procedure TSkiaDBGridRenderer.EndRender;
begin
  // Restore canvas state
  FContext.Canvas.Restore;
  FContext.Canvas := nil;
end;

function TSkiaDBGridRenderer.GetTextHeight(Font: TFont): Single;
var
  Metrics: TSkFontMetrics;
begin
  SetupFont(Font.Name, Font.Size, Font.Style);
  FContext.Font.GetMetrics(Metrics);
  Result := Metrics.Descent - Metrics.Ascent;
end;

function TSkiaDBGridRenderer.MeasureText(const Text: string; Font: TFont): TSizeF;
var
  Bounds: TSkRect;
begin
  SetupFont(Font.Name, Font.Size, Font.Style);
  FContext.Paint.MeasureText(Text, Bounds);
  Result.Width := Bounds.Width;
  Result.Height := Bounds.Height;
end;

procedure TSkiaDBGridRenderer.SetupFont(const FontName: string; Size: Single; Style: TFontStyles);
var
  FontStyle: TSkFontStyle;
begin
  // Convert font style
  if fsBold in Style then
    FontStyle := TSkFontStyle.Bold
  else if fsItalic in Style then
    FontStyle := TSkFontStyle.Italic
  else
    FontStyle := TSkFontStyle.Normal;
    
  // Create typeface if needed
  if (FContext.Typeface = nil) or 
     (FContext.Typeface.FamilyName <> FontName) or
     (FContext.Typeface.FontStyle <> FontStyle) then
  begin
    FContext.Typeface := TSkTypeface.MakeFromName(FontName, FontStyle);
  end;
  
  // Setup font
  FContext.Font.Typeface := FContext.Typeface;
  FContext.Font.Size := Size;
  FContext.Font.Subpixel := FSubPixelText;
end;

procedure TSkiaDBGridRenderer.SetupPaint;
begin
  FContext.Paint.AntiAlias := FAntiAlias;
  FContext.Paint.Style := TSkPaintStyle.Fill;
  FContext.Paint.StrokeWidth := 1;
end;

{ TSkiaDBGridModernRenderer }

constructor TSkiaDBGridModernRenderer.Create(AGrid: TSkiaDBGridBase);
begin
  inherited Create(AGrid);
  FAccentColor := $FF0078D4; // Windows 11 accent color
  FDarkMode := False;
end;

procedure TSkiaDBGridModernRenderer.DrawModernCell(const Rect: TRectF;
  const Text: string; BackColor, TextColor: TColor; Font: TFont;
  Alignment: TAlignment; Selected, Hovered: Boolean);
var
  CellRect: TRectF;
begin
  CellRect := Rect;
  CellRect.Inflate(-1, -1);
  
  if Selected then
  begin
    // Modern selection with accent color
    DrawRoundedRect(CellRect, GetThemeColor(FAccentColor), 3);
    DrawCell(CellRect, Text, clNone, clWhite, Font, Alignment, False);
  end
  else if Hovered then
  begin
    // Subtle hover effect
    DrawRoundedRect(CellRect, GetThemeColor($F5F5F5), 3);
    DrawCell(CellRect, Text, clNone, GetThemeColor(TextColor), Font, Alignment, False);
  end
  else
  begin
    DrawCell(Rect, Text, GetThemeColor(BackColor), GetThemeColor(TextColor), Font, Alignment, False);
  end;
end;

procedure TSkiaDBGridModernRenderer.DrawModernHeader(const Rect: TRectF;
  const Text: string; SortOrder: TSkiaDBGridSortOrder; Hovered: Boolean);
var
  HeaderRect: TRectF;
  BackColor: TColor;
begin
  HeaderRect := Rect;
  
  if Hovered then
    BackColor := GetThemeColor($E5E5E5)
  else
    BackColor := GetThemeColor($F8F8F8);
    
  // Modern flat header with subtle gradient
  DrawGradientBackground(HeaderRect, BackColor, GetThemeColor($EEEEEE), True);
  
  // Draw header content
  DrawHeader(HeaderRect, Text, BackColor, GetThemeColor(clWindowText), 
            FGrid.HeaderFont, SortOrder);
end;

function TSkiaDBGridModernRenderer.GetThemeColor(BaseColor: TColor): TColor;
begin
  if FDarkMode then
  begin
    // Convert colors for dark theme
    case BaseColor of
      clWindow: Result := $2D2D30;
      clWindowText: Result := $FFFFFF;
      clBtnFace: Result := $3F3F46;
      clHighlight: Result := FAccentColor;
    else
      Result := BaseColor;
    end;
  end
  else
    Result := BaseColor;
end;

end.