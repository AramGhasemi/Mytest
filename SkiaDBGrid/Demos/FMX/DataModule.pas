unit DataModule;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient;

type
  TDataModule1 = class(TDataModule)
    ClientDataSet1: TClientDataSet;
    DataSource1: TDataSource;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private declarations }
  public
    procedure CreateSampleData;
  end;

var
  DataModule1: TDataModule1;

implementation

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

procedure TDataModule1.CreateSampleData;
var
  I: Integer;
  Names: array[0..19] of string = (
    'John Smith', 'Mary Johnson', 'Robert Brown', 'Patricia Davis', 'Michael Wilson',
    'Linda Miller', 'William Moore', 'Elizabeth Taylor', 'David Anderson', 'Barbara Thomas',
    'Richard Jackson', 'Susan White', 'Joseph Harris', 'Jessica Martin', 'Thomas Thompson',
    'Sarah Garcia', 'Christopher Martinez', 'Karen Robinson', 'Charles Clark', 'Nancy Rodriguez'
  );
  Domains: array[0..4] of string = ('gmail.com', 'yahoo.com', 'hotmail.com', 'outlook.com', 'company.com');
  Cities: array[0..9] of string = ('New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix',
    'Philadelphia', 'San Antonio', 'San Diego', 'Dallas', 'San Jose');
begin
  if ClientDataSet1.Active then
    ClientDataSet1.Close;
    
  // Define fields
  ClientDataSet1.FieldDefs.Clear;
  ClientDataSet1.FieldDefs.Add('ID', ftAutoInc);
  ClientDataSet1.FieldDefs.Add('Name', ftString, 100);
  ClientDataSet1.FieldDefs.Add('Email', ftString, 150);
  ClientDataSet1.FieldDefs.Add('Phone', ftString, 20);
  ClientDataSet1.FieldDefs.Add('CreateDate', ftDateTime);
  ClientDataSet1.FieldDefs.Add('Active', ftBoolean);
  ClientDataSet1.FieldDefs.Add('Balance', ftCurrency);
  
  ClientDataSet1.CreateDataSet;
  
  // Add sample records
  for I := 0 to 149 do // More records for mobile demo
  begin
    ClientDataSet1.Append;
    ClientDataSet1.FieldByName('Name').AsString := Names[I mod Length(Names)] + ' ' + IntToStr(I + 1);
    ClientDataSet1.FieldByName('Email').AsString := 
      StringReplace(LowerCase(ClientDataSet1.FieldByName('Name').AsString), ' ', '.', [rfReplaceAll]) + 
      '@' + Domains[I mod Length(Domains)];
    ClientDataSet1.FieldByName('Phone').AsString := Format('(%d%d%d) %d%d%d-%d%d%d%d', 
      [Random(9) + 1, Random(10), Random(10), Random(9) + 1, Random(10), Random(10),
       Random(10), Random(10), Random(10), Random(10)]);
    ClientDataSet1.FieldByName('CreateDate').AsDateTime := Now - Random(365 * 2); // Last 2 years
    ClientDataSet1.FieldByName('Active').AsBoolean := Random(10) > 1; // 80% active
    ClientDataSet1.FieldByName('Balance').AsCurrency := Random(50000) - Random(10000); // -10000 to 40000
    ClientDataSet1.Post;
  end;
  
  ClientDataSet1.First;
end;

procedure TDataModule1.DataModuleCreate(Sender: TObject);
begin
  // Initialize random seed for sample data
  Randomize;
end;

end.