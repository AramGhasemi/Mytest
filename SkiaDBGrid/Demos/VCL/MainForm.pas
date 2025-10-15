unit MainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, Vcl.Menus, Vcl.ToolWin, Data.DB, Vcl.DBCtrls, Vcl.Grids, Vcl.DBGrids,
  SkiaDBGrid.VCL, SkiaDBGrid.Features, DataModule;

type
  TMainForm = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    SkiaDBGrid1: TSkiaDBGridVCL;
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    StatusBar1: TStatusBar;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    Edit1: TMenuItem;
    View1: TMenuItem;
    Tools1: TMenuItem;
    Help1: TMenuItem;
    New1: TMenuItem;
    Open1: TMenuItem;
    Save1: TMenuItem;
    SaveAs1: TMenuItem;
    N1: TMenuItem;
    Exit1: TMenuItem;
    Copy1: TMenuItem;
    Cut1: TMenuItem;
    Paste1: TMenuItem;
    N2: TMenuItem;
    Find1: TMenuItem;
    Replace1: TMenuItem;
    ModernTheme1: TMenuItem;
    AutoSizeColumns1: TMenuItem;
    ExporttoCSV1: TMenuItem;
    ExporttoPDF1: TMenuItem;
    N3: TMenuItem;
    Print1: TMenuItem;
    PrintPreview1: TMenuItem;
    About1: TMenuItem;
    DBNavigator1: TDBNavigator;
    Panel4: TPanel;
    Label1: TLabel;
    ComboBox1: TComboBox;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Exit1Click(Sender: TObject);
    procedure Copy1Click(Sender: TObject);
    procedure Cut1Click(Sender: TObject);
    procedure Paste1Click(Sender: TObject);
    procedure Find1Click(Sender: TObject);
    procedure Replace1Click(Sender: TObject);
    procedure ModernTheme1Click(Sender: TObject);
    procedure AutoSizeColumns1Click(Sender: TObject);
    procedure ExporttoCSV1Click(Sender: TObject);
    procedure ExporttoPDF1Click(Sender: TObject);
    procedure Print1Click(Sender: TObject);
    procedure PrintPreview1Click(Sender: TObject);
    procedure About1Click(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure CheckBox1Click(Sender: TObject);
    procedure CheckBox2Click(Sender: TObject);
    procedure CheckBox3Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure SkiaDBGrid1CellClick(Sender: TObject; Column: TSkiaDBGridColumn; Row: Integer);
    procedure SkiaDBGrid1Sort(Sender: TObject; Column: TSkiaDBGridColumn; var SortOrder: TSkiaDBGridSortOrder);
  private
    FEnhancedGrid: TSkiaDBGridEnhanced;
    procedure SetupGrid;
    procedure SetupSampleData;
    procedure UpdateStatusBar;
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

uses
  Skia, Skia.Vcl, SkiaDBGrid.Base;

{$R *.dfm}

procedure TMainForm.About1Click(Sender: TObject);
begin
  ShowMessage('Skia DBGrid VCL Demo' + #13#10 +
              'Version 1.0' + #13#10 +
              'Modern database grid component with Skia rendering' + #13#10#13#10 +
              'Features:' + #13#10 +
              '• High-performance Skia rendering' + #13#10 +
              '• Modern UI themes' + #13#10 +
              '• Advanced data binding' + #13#10 +
              '• Rich editing capabilities' + #13#10 +
              '• Export/Import functionality' + #13#10 +
              '• Cross-platform compatibility');
end;

procedure TMainForm.AutoSizeColumns1Click(Sender: TObject);
begin
  SkiaDBGrid1.AutoSizeColumns;
end;

procedure TMainForm.Button1Click(Sender: TObject);
begin
  // Add new record
  if Assigned(SkiaDBGrid1.DataSource) and Assigned(SkiaDBGrid1.DataSource.DataSet) then
  begin
    SkiaDBGrid1.DataSource.DataSet.Append;
    UpdateStatusBar;
  end;
end;

procedure TMainForm.Button2Click(Sender: TObject);
begin
  // Delete current record
  if Assigned(SkiaDBGrid1.DataSource) and Assigned(SkiaDBGrid1.DataSource.DataSet) then
  begin
    if MessageDlg('Delete current record?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      SkiaDBGrid1.DataSource.DataSet.Delete;
      UpdateStatusBar;
    end;
  end;
end;

procedure TMainForm.Button3Click(Sender: TObject);
begin
  // Refresh data
  if Assigned(SkiaDBGrid1.DataSource) and Assigned(SkiaDBGrid1.DataSource.DataSet) then
  begin
    SkiaDBGrid1.DataSource.DataSet.Refresh;
    UpdateStatusBar;
  end;
end;

procedure TMainForm.CheckBox1Click(Sender: TObject);
begin
  // Toggle grid lines
  if CheckBox1.Checked then
    SkiaDBGrid1.GridLineWidth := 1
  else
    SkiaDBGrid1.GridLineWidth := 0;
end;

procedure TMainForm.CheckBox2Click(Sender: TObject);
begin
  // Toggle alternate row colors
  if CheckBox2.Checked then
    SkiaDBGrid1.AlternateRowColor := $F0F0F0
  else
    SkiaDBGrid1.AlternateRowColor := clNone;
end;

procedure TMainForm.CheckBox3Click(Sender: TObject);
begin
  // Toggle read-only mode
  SkiaDBGrid1.ReadOnly := CheckBox3.Checked;
end;

procedure TMainForm.ComboBox1Change(Sender: TObject);
begin
  // Change selection mode
  case ComboBox1.ItemIndex of
    0: SkiaDBGrid1.SelectionMode := smSingle;
    1: SkiaDBGrid1.SelectionMode := smMultiple;
    2: SkiaDBGrid1.SelectionMode := smRange;
  end;
end;

procedure TMainForm.Copy1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.Clipboard.Copy;
end;

procedure TMainForm.Cut1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.Clipboard.Cut;
end;

procedure TMainForm.ExporttoCSV1Click(Sender: TObject);
var
  SaveDialog: TSaveDialog;
begin
  SaveDialog := TSaveDialog.Create(Self);
  try
    SaveDialog.Filter := 'CSV Files (*.csv)|*.csv|All Files (*.*)|*.*';
    SaveDialog.DefaultExt := 'csv';
    if SaveDialog.Execute then
      SkiaDBGrid1.ExportToCSV(SaveDialog.FileName);
  finally
    SaveDialog.Free;
  end;
end;

procedure TMainForm.ExporttoPDF1Click(Sender: TObject);
var
  SaveDialog: TSaveDialog;
begin
  SaveDialog := TSaveDialog.Create(Self);
  try
    SaveDialog.Filter := 'PDF Files (*.pdf)|*.pdf|All Files (*.*)|*.*';
    SaveDialog.DefaultExt := 'pdf';
    if SaveDialog.Execute then
      SkiaDBGrid1.ExportToPDF(SaveDialog.FileName);
  finally
    SaveDialog.Free;
  end;
end;

procedure TMainForm.Exit1Click(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.Find1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.FindReplace.ShowFindDialog;
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  // Initialize Skia
  GlobalUseSkia := True;
  
  // Setup the grid
  SetupGrid;
  SetupSampleData;
  UpdateStatusBar;
  
  // Initialize controls
  ComboBox1.ItemIndex := 0;
  CheckBox1.Checked := True;
  CheckBox2.Checked := False;
  CheckBox3.Checked := False;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  // Cleanup
end;

procedure TMainForm.ModernTheme1Click(Sender: TObject);
begin
  ModernTheme1.Checked := not ModernTheme1.Checked;
  SkiaDBGrid1.UseModernTheme := ModernTheme1.Checked;
end;

procedure TMainForm.Paste1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.Clipboard.Paste;
end;

procedure TMainForm.Print1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.Printer.Print;
end;

procedure TMainForm.PrintPreview1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.Printer.PrintPreview;
end;

procedure TMainForm.Replace1Click(Sender: TObject);
begin
  if Assigned(FEnhancedGrid) then
    FEnhancedGrid.FindReplace.ShowReplaceDialog;
end;

procedure TMainForm.SetupGrid;
var
  Column: TSkiaDBGridColumn;
begin
  // Connect to data module
  SkiaDBGrid1.DataSource := DataModule1.DataSource1;
  
  // Setup columns
  SkiaDBGrid1.Columns.Clear;
  
  // ID Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'ID';
  Column.Title := 'ID';
  Column.Width := 60;
  Column.ColumnType := ctNumber;
  Column.Alignment := taRightJustify;
  Column.ReadOnly := True;
  
  // Name Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'Name';
  Column.Title := 'Customer Name';
  Column.Width := 150;
  Column.ColumnType := ctText;
  
  // Email Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'Email';
  Column.Title := 'Email Address';
  Column.Width := 200;
  Column.ColumnType := ctText;
  
  // Phone Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'Phone';
  Column.Title := 'Phone Number';
  Column.Width := 120;
  Column.ColumnType := ctText;
  
  // Date Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'CreateDate';
  Column.Title := 'Created';
  Column.Width := 100;
  Column.ColumnType := ctDate;
  
  // Active Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'Active';
  Column.Title := 'Active';
  Column.Width := 60;
  Column.ColumnType := ctBoolean;
  Column.Alignment := taCenter;
  
  // Balance Column
  Column := SkiaDBGrid1.Columns.Add;
  Column.FieldName := 'Balance';
  Column.Title := 'Balance';
  Column.Width := 100;
  Column.ColumnType := ctNumber;
  Column.Alignment := taRightJustify;
  
  // Set grid properties
  SkiaDBGrid1.UseModernTheme := True;
  SkiaDBGrid1.GridLineColor := clSilver;
  SkiaDBGrid1.GridLineWidth := 1;
  SkiaDBGrid1.HeaderHeight := 32;
  SkiaDBGrid1.RowHeight := 24;
  SkiaDBGrid1.SelectedRowColor := $FFD4A4;
  SkiaDBGrid1.HeaderColor := $F0F0F0;
  
  // Create enhanced grid for advanced features
  FEnhancedGrid := TSkiaDBGridEnhanced.Create(Self);
  // Note: In a real implementation, you would replace SkiaDBGrid1 with FEnhancedGrid
end;

procedure TMainForm.SetupSampleData;
begin
  // Data will be setup in the data module
  DataModule1.CreateSampleData;
end;

procedure TMainForm.SkiaDBGrid1CellClick(Sender: TObject; Column: TSkiaDBGridColumn; Row: Integer);
begin
  UpdateStatusBar;
end;

procedure TMainForm.SkiaDBGrid1Sort(Sender: TObject; Column: TSkiaDBGridColumn; var SortOrder: TSkiaDBGridSortOrder);
begin
  // Handle sorting
  if Assigned(SkiaDBGrid1.DataSource) and Assigned(SkiaDBGrid1.DataSource.DataSet) then
  begin
    case SortOrder of
      soAscending:
        SkiaDBGrid1.DataSource.DataSet.IndexFieldNames := Column.FieldName;
      soDescending:
        SkiaDBGrid1.DataSource.DataSet.IndexFieldNames := Column.FieldName + ' DESC';
    else
      SkiaDBGrid1.DataSource.DataSet.IndexFieldNames := '';
    end;
  end;
end;

procedure TMainForm.UpdateStatusBar;
var
  RecCount: Integer;
  RecNo: Integer;
begin
  if Assigned(SkiaDBGrid1.DataSource) and Assigned(SkiaDBGrid1.DataSource.DataSet) and
     SkiaDBGrid1.DataSource.DataSet.Active then
  begin
    RecCount := SkiaDBGrid1.DataSource.DataSet.RecordCount;
    RecNo := SkiaDBGrid1.DataSource.DataSet.RecNo;
    StatusBar1.Panels[0].Text := Format('Record %d of %d', [RecNo, RecCount]);
    StatusBar1.Panels[1].Text := Format('Selected: %d', [SkiaDBGrid1.SelectedRows.Count]);
  end
  else
  begin
    StatusBar1.Panels[0].Text := 'No data';
    StatusBar1.Panels[1].Text := '';
  end;
end;

end.