unit SkiaDBGridTypes;

interface

uses
  System.Classes, System.Types, System.UITypes, System.Generics.Collections,
  Data.DB, FMX.Graphics, VCL.Graphics;

type
  // Platform abstraction types
  TSkiaCanvas = class;
  TSkiaFont = class;
  TSkiaBrush = class;
  TSkiaPen = class;

  // Grid orientation
  TSkiaGridOrientation = (goVertical, goHorizontal);

  // Column types
  TSkiaColumnType = (ctText, ctNumber, ctDate, ctTime, ctDateTime, ctBoolean, ctImage, ctCustom);

  // Selection modes
  TSkiaSelectionMode = (smNone, smSingle, smMulti, smRow, smColumn, smCell);

  // Editing modes
  TSkiaEditMode = (emNone, emInPlace, emModal, emPopup);

  // Navigation modes
  TSkiaNavigationMode = (nmNone, nmTab, nmArrow, nmMouse, nmKeyboard);

  // Grid states
  TSkiaGridState = (gsNormal, gsSelecting, gsEditing, gsScrolling, gsResizing, gsDragging);

  // Column alignment
  TSkiaColumnAlignment = (caLeft, caCenter, caRight);

  // Sort direction
  TSkiaSortDirection = (sdNone, sdAscending, sdDescending);

  // Cell states
  TSkiaCellState = (csNormal, csSelected, csFocused, csEditing, csHighlighted, csDisabled);

  // Event types
  TSkiaCellDrawEvent = procedure(Sender: TObject; Canvas: TSkiaCanvas; const CellRect: TRect; 
    const CellData: string; const CellState: TSkiaCellState) of object;
  TSkiaColumnDrawEvent = procedure(Sender: TObject; Canvas: TSkiaCanvas; const HeaderRect: TRect; 
    const ColumnTitle: string; const ColumnIndex: Integer) of object;
  TSkiaCellClickEvent = procedure(Sender: TObject; const Row, Column: Integer; 
    const CellRect: TRect) of object;
  TSkiaCellSelectEvent = procedure(Sender: TObject; const Row, Column: Integer; 
    const Selected: Boolean) of object;
  TSkiaCellEditEvent = procedure(Sender: TObject; const Row, Column: Integer; 
    const OldValue, NewValue: string) of object;
  TSkiaColumnResizeEvent = procedure(Sender: TObject; const ColumnIndex: Integer; 
    const OldWidth, NewWidth: Integer) of object;
  TSkiaRowHeightEvent = procedure(Sender: TObject; const Row: Integer; 
    var Height: Integer) of object;
  TSkiaColumnWidthEvent = procedure(Sender: TObject; const ColumnIndex: Integer; 
    var Width: Integer) of object;

  // Style information
  TSkiaCellStyle = record
    BackgroundColor: TAlphaColor;
    TextColor: TAlphaColor;
    FontName: string;
    FontSize: Single;
    FontStyle: TFontStyles;
    Alignment: TSkiaColumnAlignment;
    Padding: TRectF;
  end;

  TSkiaHeaderStyle = record
    BackgroundColor: TAlphaColor;
    TextColor: TAlphaColor;
    FontName: string;
    FontSize: Single;
    FontStyle: TFontStyles;
    Alignment: TSkiaColumnAlignment;
    Padding: TRectF;
    Height: Single;
    SeparatorColor: TAlphaColor;
  end;

  TSkiaGridStyle = record
    BackgroundColor: TAlphaColor;
    BorderColor: TAlphaColor;
    BorderWidth: Single;
    CellStyle: TSkiaCellStyle;
    HeaderStyle: TSkiaHeaderStyle;
    SelectionColor: TAlphaColor;
    FocusColor: TAlphaColor;
    HighlightColor: TAlphaColor;
    DisabledColor: TAlphaColor;
  end;

  // Column information
  TSkiaColumnInfo = record
    FieldName: string;
    Title: string;
    Width: Integer;
    MinWidth: Integer;
    MaxWidth: Integer;
    Visible: Boolean;
    ReadOnly: Boolean;
    Alignment: TSkiaColumnAlignment;
    ColumnType: TSkiaColumnType;
    Format: string;
    Tag: Integer;
  end;

  // Cell information
  TSkiaCellInfo = record
    Row: Integer;
    Column: Integer;
    Data: string;
    State: TSkiaCellState;
    Rect: TRect;
    Field: TField;
  end;

  // Selection information
  TSkiaSelection = record
    StartRow: Integer;
    StartColumn: Integer;
    EndRow: Integer;
    EndColumn: Integer;
    MultiSelect: Boolean;
  end;

  // Grid metrics
  TSkiaGridMetrics = record
    RowHeight: Integer;
    HeaderHeight: Integer;
    ColumnWidth: Integer;
    BorderWidth: Integer;
    ScrollBarWidth: Integer;
    VisibleRows: Integer;
    VisibleColumns: Integer;
    TotalRows: Integer;
    TotalColumns: Integer;
  end;

  // Platform abstraction classes
  TSkiaCanvas = class
  public
    procedure DrawRect(const Rect: TRectF; const Brush: TSkiaBrush; const Pen: TSkiaPen = nil); virtual; abstract;
    procedure DrawText(const Text: string; const Rect: TRectF; const Font: TSkiaFont; 
      const Brush: TSkiaBrush; const Alignment: TSkiaColumnAlignment); virtual; abstract;
    procedure DrawLine(const StartPoint, EndPoint: TPointF; const Pen: TSkiaPen); virtual; abstract;
    procedure FillRect(const Rect: TRectF; const Brush: TSkiaBrush); virtual; abstract;
    procedure ClipRect(const Rect: TRectF); virtual; abstract;
    procedure Unclip; virtual; abstract;
    function MeasureText(const Text: string; const Font: TSkiaFont): TSizeF; virtual; abstract;
  end;

  TSkiaFont = class
  public
    Name: string;
    Size: Single;
    Style: TFontStyles;
    Color: TAlphaColor;
  end;

  TSkiaBrush = class
  public
    Color: TAlphaColor;
    Style: TBrushStyle;
  end;

  TSkiaPen = class
  public
    Color: TAlphaColor;
    Width: Single;
    Style: TPenStyle;
  end;

  // Constants
const
  DEFAULT_ROW_HEIGHT = 20;
  DEFAULT_HEADER_HEIGHT = 25;
  DEFAULT_COLUMN_WIDTH = 100;
  DEFAULT_BORDER_WIDTH = 1;
  DEFAULT_SCROLLBAR_WIDTH = 17;

  // Default colors
  DEFAULT_BACKGROUND_COLOR = $FFFFFFFF;
  DEFAULT_TEXT_COLOR = $FF000000;
  DEFAULT_HEADER_BACKGROUND_COLOR = $FFE0E0E0;
  DEFAULT_HEADER_TEXT_COLOR = $FF000000;
  DEFAULT_SELECTION_COLOR = $FF3399FF;
  DEFAULT_FOCUS_COLOR = $FF0066CC;
  DEFAULT_HIGHLIGHT_COLOR = $FFFFE0B3;
  DEFAULT_DISABLED_COLOR = $FFCCCCCC;
  DEFAULT_BORDER_COLOR = $FF808080;

implementation

end.