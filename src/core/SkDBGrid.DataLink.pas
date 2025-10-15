unit SkDBGrid.DataLink;

{$SCOPEDENUMS ON}

interface

uses
  System.Classes,
  Data.DB;

type
  ISkDBGridDataOwner = interface
    ['{E4D4E9B7-0A9F-4A8A-BDDB-7E62F9C3E7A1}']
    procedure DataChanged;
    procedure ActiveChanged;
    procedure EditingChanged;
    procedure LayoutChanged;
    procedure RecordChanged(const Field: TField);
  end;

  TSkDBGridDataLink = class(TDataLink)
  private
    FOwner: ISkDBGridDataOwner;
  protected
    procedure ActiveChanged; override;
    procedure DataSetChanged; override;
    procedure EditingChanged; override;
    procedure LayoutChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    constructor Create(const AOwner: ISkDBGridDataOwner);
    property Owner: ISkDBGridDataOwner read FOwner;
  end;

implementation

{ TSkDBGridDataLink }

procedure TSkDBGridDataLink.ActiveChanged;
begin
  inherited;
  if FOwner <> nil then
    FOwner.ActiveChanged;
end;

constructor TSkDBGridDataLink.Create(const AOwner: ISkDBGridDataOwner);
begin
  inherited Create;
  FOwner := AOwner;
  VisualControl := True;
end;

procedure TSkDBGridDataLink.DataSetChanged;
begin
  inherited;
  if FOwner <> nil then
    FOwner.DataChanged;
end;

procedure TSkDBGridDataLink.EditingChanged;
begin
  inherited;
  if FOwner <> nil then
    FOwner.EditingChanged;
end;

procedure TSkDBGridDataLink.LayoutChanged;
begin
  inherited;
  if FOwner <> nil then
    FOwner.LayoutChanged;
end;

procedure TSkDBGridDataLink.RecordChanged(Field: TField);
begin
  inherited;
  if FOwner <> nil then
    FOwner.RecordChanged(Field);
end;

end.
