unit SkVclDbGrid.Reg;

interface

procedure Register;

implementation

uses
  System.Classes,
  SkVclDbGrid;

procedure Register;
begin
  RegisterComponents('Skia DB', [TSkVclDbGrid]);
end;

end.
