unit FMX_Example;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  Data.DB, FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  SkiaDBGrid.FMX;

type
  TFormFMXExample = class(TForm)
    DataSource1: TDataSource;
    FDMemTable1: TFDMemTable;
    ToolBar1: TToolBar;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    FSkiaDBGrid: TSkiaDBGridFMX;
    procedure CreateSampleData;
  public
  end;

var
  FormFMXExample: TFormFMXExample;

implementation

{$R *.fmx}

procedure TFormFMXExample.FormCreate(Sender: TObject);
begin
  // Create sample data
  CreateSampleData;
  
  // Create and setup SkiaDBGrid
  FSkiaDBGrid := TSkiaDBGridFMX.Create(Self);
  FSkiaDBGrid.Parent := Self;
  FSkiaDBGrid.Align := TAlignLayout.Client;
  FSkiaDBGrid.DataSource := DataSource1;
  
  // Configure options
  FSkiaDBGrid.Options := [dgEditing, dgTitles, dgIndicator, dgColumnResize, 
                          dgColLines, dgRowLines, dgTabs, dgConfirmDelete];
  
  // Customize appearance
  FSkiaDBGrid.RowHeight := 32;
  FSkiaDBGrid.TitleHeight := 40;
  FSkiaDBGrid.FixedColor := $FFF8F9FA;
  FSkiaDBGrid.SelectedColor := $FFBBDEFB;
  FSkiaDBGrid.AlternateColor := $FFF5F5F5;
  FSkiaDBGrid.GridLineColor := $FFDEDEDE;
  
  // Configure columns
  with FSkiaDBGrid.Columns.Add do
  begin
    FieldName := 'ID';
    Title.Caption := 'ID';
    Width := 60;
    Alignment := taCenter;
    ReadOnly := True;
  end;
  
  with FSkiaDBGrid.Columns.Add do
  begin
    FieldName := 'Name';
    Title.Caption := 'Customer Name';
    Width := 200;
  end;
  
  with FSkiaDBGrid.Columns.Add do
  begin
    FieldName := 'Email';
    Title.Caption := 'Email Address';
    Width := 250;
  end;
  
  with FSkiaDBGrid.Columns.Add do
  begin
    FieldName := 'Phone';
    Title.Caption := 'Phone';
    Width := 120;
  end;
  
  with FSkiaDBGrid.Columns.Add do
  begin
    FieldName := 'City';
    Title.Caption := 'City';
    Width := 150;
  end;
  
  with FSkiaDBGrid.Columns.Add do
  begin
    FieldName := 'Amount';
    Title.Caption := 'Balance';
    Width := 100;
    Alignment := taRightJustify;
  end;
  
  FDMemTable1.Active := True;
end;

procedure TFormFMXExample.CreateSampleData;
begin
  // Create memory table structure
  FDMemTable1.FieldDefs.Clear;
  FDMemTable1.FieldDefs.Add('ID', ftInteger);
  FDMemTable1.FieldDefs.Add('Name', ftString, 100);
  FDMemTable1.FieldDefs.Add('Email', ftString, 100);
  FDMemTable1.FieldDefs.Add('Phone', ftString, 20);
  FDMemTable1.FieldDefs.Add('City', ftString, 50);
  FDMemTable1.FieldDefs.Add('Amount', ftCurrency);
  FDMemTable1.CreateDataSet;
  
  // Add sample data - یک نمونه داده با نام فارسی
  FDMemTable1.AppendRecord([1, 'علی احمدی', 'ali.ahmadi@email.com', '09121234567', 'تهران', 1234.56]);
  FDMemTable1.AppendRecord([2, 'Sarah Johnson', 'sarah.j@email.com', '555-0102', 'Los Angeles', 2345.67]);
  FDMemTable1.AppendRecord([3, 'Michael Brown', 'mbrown@email.com', '555-0103', 'Chicago', 3456.78]);
  FDMemTable1.AppendRecord([4, 'فاطمه کریمی', 'fatemeh.k@email.com', '09129876543', 'اصفهان', 4567.89]);
  FDMemTable1.AppendRecord([5, 'David Wilson', 'dwilson@email.com', '555-0105', 'Phoenix', 5678.90]);
  FDMemTable1.AppendRecord([6, 'Lisa Martinez', 'lisa.m@email.com', '555-0106', 'Philadelphia', 6789.01]);
  FDMemTable1.AppendRecord([7, 'محمد رضایی', 'mohammad.r@email.com', '09131111111', 'مشهد', 7890.12]);
  FDMemTable1.AppendRecord([8, 'Jennifer Rodriguez', 'jennifer.r@email.com', '555-0108', 'San Diego', 8901.23]);
  FDMemTable1.AppendRecord([9, 'William Lee', 'wlee@email.com', '555-0109', 'Dallas', 9012.34]);
  FDMemTable1.AppendRecord([10, 'زهرا محمدی', 'zahra.m@email.com', '09142222222', 'شیراز', 10123.45]);
  FDMemTable1.AppendRecord([11, 'James Anderson', 'janderson@email.com', '555-0111', 'Austin', 11234.56]);
  FDMemTable1.AppendRecord([12, 'Patricia Thomas', 'pthomas@email.com', '555-0112', 'Jacksonville', 12345.67]);
  FDMemTable1.AppendRecord([13, 'حسین عباسی', 'hossein.a@email.com', '09153333333', 'تبریز', 13456.78]);
  FDMemTable1.AppendRecord([14, 'Linda White', 'lwhite@email.com', '555-0114', 'Columbus', 14567.89]);
  FDMemTable1.AppendRecord([15, 'Daniel Harris', 'dharris@email.com', '555-0115', 'Charlotte', 15678.90]);
  
  FDMemTable1.First;
end;

procedure TFormFMXExample.Button1Click(Sender: TObject);
begin
  // Add new record
  FDMemTable1.Append;
  FDMemTable1.FieldByName('ID').AsInteger := FDMemTable1.RecordCount + 1;
  FDMemTable1.Post;
end;

procedure TFormFMXExample.Button2Click(Sender: TObject);
begin
  // Delete current record
  if not FDMemTable1.IsEmpty then
    FDMemTable1.Delete;
end;

procedure TFormFMXExample.Button3Click(Sender: TObject);
begin
  // Refresh grid
  FSkiaDBGrid.InvalidateGrid;
end;

end.
