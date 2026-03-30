unit uDMData;

interface

uses
  System.SysUtils, System.Classes,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef, FireDAC.Stan.ExprFuncs,
  FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.ConsoleUI.Wait,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  Data.DB, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  Vcl.Dialogs, FireDAC.VCLUI.Wait;                     // ← 這裡加上這一行！！！

type
  TDMData = class(TDataModule)
    FDConnection1: TFDConnection;
    qryApplications: TFDQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DMData: TDMData;

implementation

{$R *.dfm}

procedure TDMData.DataModuleCreate(Sender: TObject);
var
  DBPath, DBDir: string;
begin
  // 建立資料夾路徑
  DBDir := ExtractFilePath(ParamStr(0)) + 'Data';
  DBPath := DBDir + '\CVTracker.db';

  // 確保 Data 資料夾存在
  if not DirectoryExists(DBDir) then
    ForceDirectories(DBDir);

  // 設定 SQLite 連線
  FDConnection1.Params.Clear;
  FDConnection1.Params.DriverID := 'SQLite';
  FDConnection1.Params.Database := DBPath;
  FDConnection1.LoginPrompt := False;

  try
    FDConnection1.Connected := True;

    // 如果資料表不存在，就建立它
    if FDConnection1.ExecSQLScalar('SELECT COUNT(*) FROM sqlite_master WHERE type=''table'' AND name=''CV_Applications''') = 0 then
    begin
      FDConnection1.ExecSQL(
        'CREATE TABLE CV_Applications (' +
        '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
        '  CompanyName TEXT NOT NULL,' +
        '  Position TEXT,' +
        '  DateSent DATE,' +
        '  Status TEXT DEFAULT ''已投遞'',' +
        '  CompanyWebsite TEXT,' +
        '  JobLink TEXT,' +
        '  SalaryExpectation TEXT,' +
        '  Location TEXT,' +
        '  ResumeVersion TEXT,' +
        '  Notes TEXT,' +
        '  FollowUpDate DATE,' +
        '  CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,' +
        '  UpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP' +
        ');'
      );
      ShowMessage('✅ 資料庫建立成功！' + sLineBreak +
                  '檔案位置：' + DBPath);
    end
    else
    begin
      ShowMessage('資料表已存在，無需重新建立。');
    end;

  except
    on E: Exception do
      ShowMessage('❌ 資料庫錯誤：' + E.Message);
  end;
end;
end.
