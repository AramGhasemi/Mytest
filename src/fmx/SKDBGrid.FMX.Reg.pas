unit SKDBGrid.FMX.Reg;

interface

uses
  System.Classes,
  SKDBGrid.FMX;

procedure Register;

implementation

uses
  DesignIntf;

procedure Register;
begin
  RegisterComponents('Skia DB', [TSkDBGridFMX]);
end;

end.
