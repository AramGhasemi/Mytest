unit SKDBGrid.VCL.Reg;

interface

uses
  System.Classes,
  SKDBGrid.VCL;

procedure Register;

implementation

uses
  DesignIntf;

procedure Register;
begin
  RegisterComponents('Skia DB', [TSkDBGridVCL]);
end;

end.
