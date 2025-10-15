unit DataModule;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient;

type
  TDataModule1 = class(TDataModule)
    ClientDataSet1: TClientDataSet;
    DataSource1: TDataSource;
    ClientDataSet1ID: TAutoIncField;
    ClientDataSet1Name: TStringField;
    ClientDataSet1Email: TStringField;
    ClientDataSet1Phone: TStringField;
    ClientDataSet1CreateDate: TDateTimeField;
    ClientDataSet1Active: TBooleanField;
    ClientDataSet1Balance: TCurrencyField;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private declarations }
  public
    procedure CreateSampleData;
  end;

var
  DataModule1: TDataModule1;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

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
begin
  if ClientDataSet1.Active then
    ClientDataSet1.Close;
    
  ClientDataSet1.CreateDataSet;
  
  // Add sample records
  for I := 0 to 99 do
  begin
    ClientDataSet1.Append;
    ClientDataSet1Name.AsString := Names[I mod Length(Names)] + ' ' + IntToStr(I + 1);
    ClientDataSet1Email.AsString := StringReplace(LowerCase(ClientDataSet1Name.AsString), ' ', '.', [rfReplaceAll]) + 
                                   '@' + Domains[I mod Length(Domains)];
    ClientDataSet1Phone.AsString := Format('(%d%d%d) %d%d%d-%d%d%d%d', 
      [Random(9) + 1, Random(10), Random(10), Random(9) + 1, Random(10), Random(10),
       Random(10), Random(10), Random(10), Random(10)]);
    ClientDataSet1CreateDate.AsDateTime := Now - Random(365);
    ClientDataSet1Active.AsBoolean := Random(10) > 2; // 70% active
    ClientDataSet1Balance.AsCurrency := Random(10000) - Random(5000); // -5000 to 5000
    ClientDataSet1.Post;
  end;
  
  ClientDataSet1.First;
end;

procedure TDataModule1.DataModuleCreate(Sender: TObject);
begin
  // Initialize the dataset structure
  if not ClientDataSet1.Active then
  begin
    ClientDataSet1.FieldDefs.Clear;
    ClientDataSet1.FieldDefs.Add('ID', ftAutoInc);
    ClientDataSet1.FieldDefs.Add('Name', ftString, 100);
    ClientDataSet1.FieldDefs.Add('Email', ftString, 150);
    ClientDataSet1.FieldDefs.Add('Phone', ftString, 20);
    ClientDataSet1.FieldDefs.Add('CreateDate', ftDateTime);
    ClientDataSet1.FieldDefs.Add('Active', ftBoolean);
    ClientDataSet1.FieldDefs.Add('Balance', ftCurrency);
  end;
end;

end.