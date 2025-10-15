unit SkDBGrid.Styles;

{$SCOPEDENUMS ON}

interface

uses
  System.Types;

// All colors are ARGB ($AARRGGBB)

type
  TSkDBGridStyle = record
    BackgroundColor: Cardinal;
    HeaderBackgroundColor: Cardinal;
    HeaderTextColor: Cardinal;
    TextColor: Cardinal;
    AlternatingRowBackgroundColor: Cardinal;
    SelectedRowBackgroundColor: Cardinal;
    GridLineColor: Cardinal;
    HeaderHeight: Single;
    RowHeight: Single;
    FontFamily: string;
    FontSize: Single;
    class function CreateDefault: TSkDBGridStyle; static;
  end;

implementation

{ TSkDBGridStyle }

class function TSkDBGridStyle.CreateDefault: TSkDBGridStyle;
begin
  Result.BackgroundColor := $FFFFFFFF;           // White
  Result.HeaderBackgroundColor := $FFF0F0F0;     // Light gray
  Result.HeaderTextColor := $FF333333;           // Dark gray
  Result.TextColor := $FF222222;                 // Almost black
  Result.AlternatingRowBackgroundColor := $FFF9F9F9;
  Result.SelectedRowBackgroundColor := $FFD6E4FF; // Light blue
  Result.GridLineColor := $FFE0E0E0;
  Result.HeaderHeight := 28;
  Result.RowHeight := 24;
  Result.FontFamily := 'Segoe UI';
  Result.FontSize := 10.0;
end;

end.
