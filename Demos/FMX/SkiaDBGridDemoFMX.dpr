program SkiaDBGridDemoFMX;

uses
  System.StartUpCopy,
  FMX.Forms,
  SkiaDBGridFMX in '..\..\FMX\SkiaDBGridFMX.pas',
  SkiaDBGridCore in '..\..\Core\SkiaDBGridCore.pas',
  SkiaDBGridTypes in '..\..\Core\SkiaDBGridTypes.pas',
  SkiaDBGridData in '..\..\Core\SkiaDBGridData.pas',
  SkiaDBGridColumns in '..\..\Core\SkiaDBGridColumns.pas',
  SkiaDBGridSelection in '..\..\Core\SkiaDBGridSelection.pas',
  SkiaDBGridEditing in '..\..\Core\SkiaDBGridEditing.pas',
  SkiaDBGridNavigation in '..\..\Core\SkiaDBGridNavigation.pas',
  SkiaDBGridStyles in '..\..\Core\SkiaDBGridStyles.pas',
  SkiaDBGridRenderer in '..\..\Core\SkiaDBGridRenderer.pas',
  MainForm in 'MainForm.pas' {frmMain};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.