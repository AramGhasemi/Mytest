unit MainForm;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.TabControl, FMX.ListBox,
  FMX.Edit, FMX.DateTimeCtrls, FMX.ScrollBox, FMX.Memo, Data.DB,
  SkiaDBGrid.FMX, DataModule;

type
  TMainForm = class(TForm)
    Layout1: TLayout;
    Layout2: TLayout;
    Layout3: TLayout;
    SkiaDBGrid1: TSkiaDBGridFMX;
    ToolBar1: TToolBar;
    Label1: TLabel;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    StatusBar1: TStatusBar;
    TabControl1: TTabControl;
    TabItem1: TTabItem;
    TabItem2: TTabItem;
    TabItem3: TTabItem;
    
    // Settings tab
    Layout4: TLayout;
    Label2: TLabel;
    Switch1: TSwitch;
    Label3: TLabel;
    Switch2: TSwitch;
    Label4: TLabel;
    Switch3: TSwitch;
    Label5: TLabel;
    ComboBox1: TComboBox;
    Label6: TLabel;
    TrackBar1: TTrackBar;
    Label7: TLabel;
    TrackBar2: TTrackBar;
    
    // Export tab
    Layout5: TLayout;
    Button6: TButton;
    Button7: TButton;
    Button8: TButton;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    
    // About tab
    Layout6: TLayout;
    Memo1: TMemo;
    
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button7Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Switch1Switch(Sender: TObject);
    procedure Switch2Switch(Sender: TObject);
    procedure Switch3Switch(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure TrackBar1Change(Sender: TObject);
    procedure TrackBar2Change(Sender: TObject);
    procedure CheckBox1Change(Sender: TObject);
    procedure CheckBox2Change(Sender: TObject);
    procedure CheckBox3Change(Sender: TObject);
    procedure SkiaDBGrid1CellClick(Sender: TObject; Column: TSkiaDBGridColumn; Row: Integer);
  private
    procedure SetupGrid;
    procedure SetupSampleData;
    procedure UpdateStatusBar;
    procedure SetupUI;
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

uses
  Skia, Skia.FMX, SkiaDBGrid.Base, System.IOUtils;

{$R *.fmx}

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
    if MessageDlg('Delete current record?', TMsgDlgType.mtConfirmation, 
                  [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) = mrYes then
    begin
      SkiaDBGrid1.DataSource.DataSet.Delete;
      UpdateStatusBar;
    end;
  end;
end;

procedure TMainForm.Button3Click(Sender: TObject);
begin
  // Refresh data
  SkiaDBGrid1.RefreshData;
  UpdateStatusBar;
end;

procedure TMainForm.Button4Click(Sender: TObject);
begin
  // Auto-size columns
  SkiaDBGrid1.AutoSizeColumns;
end;

procedure TMainForm.Button5Click(Sender: TObject);
begin
  // Select all
  SkiaDBGrid1.SelectAll;
  UpdateStatusBar;
end;

procedure TMainForm.Button6Click(Sender: TObject);
var
  FileName: string;
begin
  // Export to CSV
  FileName := TPath.Combine(TPath.GetDocumentsPath, 'export.csv');
  try
    SkiaDBGrid1.ExportToCSV(FileName);
    ShowMessage('Data exported to: ' + FileName);
  except
    on E: Exception do
      ShowMessage('Export failed: ' + E.Message);
  end;
end;

procedure TMainForm.Button7Click(Sender: TObject);
begin
  // Export to JSON (using stream)
  var Stream := TStringStream.Create;
  try
    SkiaDBGrid1.SaveToStream(Stream, 'JSON');
    ShowMessage('JSON Export:' + #13#10 + Stream.DataString);
  finally
    Stream.Free;
  end;
end;

procedure TMainForm.Button8Click(Sender: TObject);
begin
  // Print (not implemented in demo)
  ShowMessage('Print functionality would be implemented here');
end;

procedure TMainForm.CheckBox1Change(Sender: TObject);
begin
  // Include headers in export
  // This would be connected to the exporter settings
end;

procedure TMainForm.CheckBox2Change(Sender: TObject);
begin
  // Selected rows only
  // This would be connected to the exporter settings
end;

procedure TMainForm.CheckBox3Change(Sender: TObject);
begin
  // Visible columns only
  // This would be connected to the exporter settings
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

procedure TMainForm.FormCreate(Sender: TObject);
begin
  // Initialize Skia
  GlobalUseSkia := True;
  
  // Setup the UI
  SetupUI;
  
  // Setup the grid
  SetupGrid;
  SetupSampleData;
  UpdateStatusBar;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  // Cleanup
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
  SkiaDBGrid1.GridLineColor := TAlphaColorRec.Silver;
  SkiaDBGrid1.GridLineWidth := 1;
  SkiaDBGrid1.HeaderHeight := 32;
  SkiaDBGrid1.RowHeight := 28;
  SkiaDBGrid1.SelectedRowColor := $FFFFD4A4;
  SkiaDBGrid1.HeaderColor := $FFF0F0F0;
  SkiaDBGrid1.AllowColumnResize := True;
  SkiaDBGrid1.AllowSorting := True;
end;

procedure TMainForm.SetupSampleData;
begin
  // Data will be setup in the data module
  DataModule1.CreateSampleData;
end;

procedure TMainForm.SetupUI;
begin
  // Setup toolbar buttons
  Button1.Text := 'Add';
  Button2.Text := 'Delete';
  Button3.Text := 'Refresh';
  Button4.Text := 'Auto Size';
  Button5.Text := 'Select All';
  
  // Setup tab control
  TabItem1.Text := 'Settings';
  TabItem2.Text := 'Export';
  TabItem3.Text := 'About';
  
  // Setup settings tab
  Label2.Text := 'Modern Theme:';
  Switch1.IsChecked := True;
  Label3.Text := 'Grid Lines:';
  Switch2.IsChecked := True;
  Label4.Text := 'Read Only:';
  Switch3.IsChecked := False;
  Label5.Text := 'Selection Mode:';
  ComboBox1.Items.Clear;
  ComboBox1.Items.Add('Single');
  ComboBox1.Items.Add('Multiple');
  ComboBox1.Items.Add('Range');
  ComboBox1.ItemIndex := 0;
  Label6.Text := 'Row Height:';
  TrackBar1.Min := 20;
  TrackBar1.Max := 50;
  TrackBar1.Value := 28;
  Label7.Text := 'Header Height:';
  TrackBar2.Min := 24;
  TrackBar2.Max := 60;
  TrackBar2.Value := 32;
  
  // Setup export tab
  Button6.Text := 'Export CSV';
  Button7.Text := 'Export JSON';
  Button8.Text := 'Print';
  CheckBox1.Text := 'Include Headers';
  CheckBox1.IsChecked := True;
  CheckBox2.Text := 'Selected Rows Only';
  CheckBox2.IsChecked := False;
  CheckBox3.Text := 'Visible Columns Only';
  CheckBox3.IsChecked := True;
  
  // Setup about tab
  Memo1.Lines.Clear;
  Memo1.Lines.Add('Skia DBGrid FMX Demo');
  Memo1.Lines.Add('Version 1.0');
  Memo1.Lines.Add('');
  Memo1.Lines.Add('Modern database grid component with Skia rendering for FireMonkey');
  Memo1.Lines.Add('');
  Memo1.Lines.Add('Features:');
  Memo1.Lines.Add('• High-performance Skia rendering');
  Memo1.Lines.Add('• Modern UI themes');
  Memo1.Lines.Add('• Cross-platform compatibility');
  Memo1.Lines.Add('• Touch-friendly interface');
  Memo1.Lines.Add('• Advanced data binding');
  Memo1.Lines.Add('• Rich editing capabilities');
  Memo1.Lines.Add('• Export/Import functionality');
  Memo1.Lines.Add('• Mobile gesture support');
  Memo1.Lines.Add('');
  Memo1.Lines.Add('Supported Platforms:');
  Memo1.Lines.Add('• Windows');
  Memo1.Lines.Add('• macOS');
  Memo1.Lines.Add('• iOS');
  Memo1.Lines.Add('• Android');
  Memo1.Lines.Add('• Linux');
  Memo1.ReadOnly := True;
end;

procedure TMainForm.SkiaDBGrid1CellClick(Sender: TObject; Column: TSkiaDBGridColumn; Row: Integer);
begin
  UpdateStatusBar;
end;

procedure TMainForm.Switch1Switch(Sender: TObject);
begin
  // Toggle modern theme
  SkiaDBGrid1.UseModernTheme := Switch1.IsChecked;
end;

procedure TMainForm.Switch2Switch(Sender: TObject);
begin
  // Toggle grid lines
  if Switch2.IsChecked then
    SkiaDBGrid1.GridLineWidth := 1
  else
    SkiaDBGrid1.GridLineWidth := 0;
end;

procedure TMainForm.Switch3Switch(Sender: TObject);
begin
  // Toggle read-only mode
  SkiaDBGrid1.ReadOnly := Switch3.IsChecked;
end;

procedure TMainForm.TrackBar1Change(Sender: TObject);
begin
  // Change row height
  SkiaDBGrid1.RowHeight := TrackBar1.Value;
end;

procedure TMainForm.TrackBar2Change(Sender: TObject);
begin
  // Change header height
  SkiaDBGrid1.HeaderHeight := TrackBar2.Value;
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
    StatusBar1.Text := Format('Record %d of %d | Selected: %d', 
                             [RecNo, RecCount, SkiaDBGrid1.SelectedRows.Count]);
  end
  else
  begin
    StatusBar1.Text := 'No data';
  end;
end;

end.