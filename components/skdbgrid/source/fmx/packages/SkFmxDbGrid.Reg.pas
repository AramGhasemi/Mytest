unit SkFmxDbGrid.Reg;

interface

procedure Register;

implementation

uses
  System.Classes,
  SkFmxDbGrid;

procedure Register;
begin
  RegisterComponents('Skia DB', [TSkFmxDbGrid]);
end;

end.
