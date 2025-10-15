unit SkDBGrid.VCL.Reg;

interface

procedure Register;

implementation

uses
  System.Classes,
  SkDBGrid.VCL;

procedure Register;
begin
  RegisterComponents('Skia DB', [TSkDBGridVCL]);
end;

end.
