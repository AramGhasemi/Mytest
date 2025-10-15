unit SkDbGrid.DataLink;

interface

uses
  System.Classes,
  Data.DB;

type
  TSkDbGridDataLink = class(TDataLink)
  private
    FOnActiveChanged: TNotifyEvent;
    FOnDataChanged: TNotifyEvent;
    FOnLayoutChanged: TNotifyEvent;
    FOnRecordChanged: TNotifyEvent;
    FOnEditingChanged: TNotifyEvent;
    FOnScrolled: TNotifyEvent;
    procedure Trigger(const Handler: TNotifyEvent);
  protected
    procedure ActiveChanged; override;
    procedure DataSetChanged; override;
    procedure DataSetScrolled(Distance: Integer); override;
    procedure EditingChanged; override;
    procedure LayoutChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnActiveChanged: TNotifyEvent read FOnActiveChanged write FOnActiveChanged;
    property OnDataChanged: TNotifyEvent read FOnDataChanged write FOnDataChanged;
    property OnLayoutChanged: TNotifyEvent read FOnLayoutChanged write FOnLayoutChanged;
    property OnRecordChanged: TNotifyEvent read FOnRecordChanged write FOnRecordChanged;
    property OnEditingChanged: TNotifyEvent read FOnEditingChanged write FOnEditingChanged;
    property OnScrolled: TNotifyEvent read FOnScrolled write FOnScrolled;
  end;

implementation

procedure TSkDbGridDataLink.ActiveChanged;
begin
  Trigger(FOnActiveChanged);
end;

procedure TSkDbGridDataLink.DataSetChanged;
begin
  Trigger(FOnDataChanged);
end;

procedure TSkDbGridDataLink.DataSetScrolled(Distance: Integer);
begin
  Trigger(FOnScrolled);
end;

procedure TSkDbGridDataLink.EditingChanged;
begin
  Trigger(FOnEditingChanged);
end;

procedure TSkDbGridDataLink.LayoutChanged;
begin
  Trigger(FOnLayoutChanged);
end;

procedure TSkDbGridDataLink.RecordChanged(Field: TField);
begin
  Trigger(FOnRecordChanged);
end;

procedure TSkDbGridDataLink.Trigger(const Handler: TNotifyEvent);
begin
  if Assigned(Handler) then
    Handler(Self);
end;

end.
