program CVTracker;

uses
  Vcl.Forms,
  uMainForm in 'uMainForm.pas' {MainForm},
  uDMData in 'uDMData.pas' {DMData: TDataModule};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TDMData, DMData);
  Application.Run;
end.
