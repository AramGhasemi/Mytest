unit SkDBGrid.FMX.Reg;

interface

procedure Register;

implementation

uses
  System.Classes,
  SkDBGrid.FMX;

procedure Register;
begin
  RegisterComponents('Skia DB', [TSkDBGridFMX]);
end;

end.
