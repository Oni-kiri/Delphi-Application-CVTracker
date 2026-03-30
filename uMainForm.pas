unit uMainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs;

type
  TMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

uses uDMData;

{$R *.dfm}

procedure TMainForm.FormCreate(Sender: TObject);
begin
  ShowMessage('FormCreate 已執行');

  if not Assigned(DMData) then
  begin
    DMData := TDMData.Create(Self);
    ShowMessage('DMData 物件已建立');

    // 強制呼叫 DataModuleCreate
    DMData.DataModuleCreate(nil);
    ShowMessage('DataModuleCreate 已強制執行');
  end;
end;

end.
