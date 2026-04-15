unit uDMData;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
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
    FInitialized: Boolean;
    procedure InitializeIfNeeded;
    procedure EnsureDatabaseReady;
    procedure BeginWriteOperation;
    procedure EndWriteOperation;
    procedure OpenApplicationsQuery(const ACompany, AStatus: string; AOnlyTodayFollowUp: Boolean);
  public
    procedure AfterConstruction; override;
    procedure RefreshApplications;
    procedure ApplyFilter(const ACompany, AStatus: string; AOnlyTodayFollowUp: Boolean);
    function InsertApplication(const ACompanyName, APosition, AStatus, ACompanyWebsite,
      AJobLink, ASalaryExpectation, ALocation, AResumeVersion, ANotes: string;
      const ADateSent, AFollowUpDate: TDateTime; const AHasFollowUpDate: Boolean): Integer;
    procedure UpdateApplication(const AID: Integer; const ACompanyName, APosition, AStatus,
      ACompanyWebsite, AJobLink, ASalaryExpectation, ALocation, AResumeVersion, ANotes: string;
      const ADateSent, AFollowUpDate: TDateTime; const AHasFollowUpDate: Boolean);
    procedure DeleteApplicationByID(const AID: Integer);
  end;

var
  DMData: TDMData;

implementation

{$R *.dfm}

procedure TDMData.AfterConstruction;
begin
  inherited;
  InitializeIfNeeded;
end;

procedure TDMData.InitializeIfNeeded;
begin
  if FInitialized then
    Exit;

  EnsureDatabaseReady;
  RefreshApplications;
  FInitialized := True;
end;

procedure TDMData.DataModuleCreate(Sender: TObject);
begin
  InitializeIfNeeded;
end;

procedure TDMData.EnsureDatabaseReady;
var
  DBPath, DBDir: string;
  ExeDir, LegacyDBPath: string;
begin
  ExeDir := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));

  // In Delphi IDE debug runs, prefer the project-root Data folder.
  if SameText(ExtractFileName(ExeDir), 'Debug') and
     SameText(ExtractFileName(ExtractFileDir(ExeDir)), 'Win32') then
    DBDir := IncludeTrailingPathDelimiter(ExtractFileDir(ExtractFileDir(ExeDir))) + 'Data'
  else
    DBDir := IncludeTrailingPathDelimiter(ExeDir) + 'Data';

  DBPath := IncludeTrailingPathDelimiter(DBDir) + 'CVTracker.db';
  LegacyDBPath := IncludeTrailingPathDelimiter(ExeDir) + 'Data\CVTracker.db';

  // 確保 Data 資料夾存在
  if not DirectoryExists(DBDir) then
    ForceDirectories(DBDir);

  // Auto-migrate from legacy Win32\Debug\Data path if needed.
  if (not FileExists(DBPath)) and FileExists(LegacyDBPath) and
     (not SameText(ExpandFileName(DBPath), ExpandFileName(LegacyDBPath))) then
    TFile.Copy(LegacyDBPath, DBPath, True);

  // 設定 SQLite 連線
  FDConnection1.Params.Clear;
  FDConnection1.Params.DriverID := 'SQLite';
  FDConnection1.Params.Database := DBPath;
  FDConnection1.LoginPrompt := False;
  qryApplications.Connection := FDConnection1;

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

procedure TDMData.OpenApplicationsQuery(const ACompany, AStatus: string; AOnlyTodayFollowUp: Boolean);
var
  HasWhere: Boolean;
  StatusFilter: string;
begin
  qryApplications.Close;
  qryApplications.SQL.Clear;

  qryApplications.SQL.Add('SELECT ID, CompanyName, Position, DateSent, Status, FollowUpDate, Notes, CreatedAt, UpdatedAt');
  qryApplications.SQL.Add('FROM CV_Applications');

  StatusFilter := Trim(AStatus);
  if SameText(StatusFilter, 'All') or SameText(StatusFilter, '全部') then
    StatusFilter := '';

  HasWhere := False;

  if Trim(ACompany) <> '' then
  begin
    qryApplications.SQL.Add('WHERE CompanyName LIKE :pCompany');
    HasWhere := True;
  end;

  if StatusFilter <> '' then
  begin
    if HasWhere then
      qryApplications.SQL.Add('AND Status = :pStatus')
    else
    begin
      qryApplications.SQL.Add('WHERE Status = :pStatus');
      HasWhere := True;
    end;
  end;

  if AOnlyTodayFollowUp then
  begin
    if HasWhere then
      qryApplications.SQL.Add('AND date(FollowUpDate) = date(''now'', ''localtime'')')
    else
      qryApplications.SQL.Add('WHERE date(FollowUpDate) = date(''now'', ''localtime'')');
  end;

  qryApplications.SQL.Add('ORDER BY DateSent DESC, ID DESC');

  if Trim(ACompany) <> '' then
    qryApplications.ParamByName('pCompany').AsString := '%' + Trim(ACompany) + '%';

  if StatusFilter <> '' then
    qryApplications.ParamByName('pStatus').AsString := StatusFilter;

  qryApplications.Open;
end;

procedure TDMData.RefreshApplications;
begin
  OpenApplicationsQuery('', '全部', False);
end;

procedure TDMData.ApplyFilter(const ACompany, AStatus: string; AOnlyTodayFollowUp: Boolean);
begin
  OpenApplicationsQuery(ACompany, AStatus, AOnlyTodayFollowUp);
end;

procedure TDMData.BeginWriteOperation;
begin
  if qryApplications.Active then
    qryApplications.Close;
end;

procedure TDMData.EndWriteOperation;
begin
  RefreshApplications;
end;

function TDMData.InsertApplication(const ACompanyName, APosition, AStatus, ACompanyWebsite,
  AJobLink, ASalaryExpectation, ALocation, AResumeVersion, ANotes: string;
  const ADateSent, AFollowUpDate: TDateTime; const AHasFollowUpDate: Boolean): Integer;
var
  Query: TFDQuery;
begin
  Result := 0;
  BeginWriteOperation;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection1;
    Query.SQL.Text :=
      'INSERT INTO CV_Applications ' +
      '(CompanyName, Position, DateSent, Status, CompanyWebsite, JobLink, SalaryExpectation, Location, ResumeVersion, Notes, FollowUpDate, CreatedAt, UpdatedAt) ' +
      'VALUES ' +
      '(:CompanyName, :Position, :DateSent, :Status, :CompanyWebsite, :JobLink, :SalaryExpectation, :Location, :ResumeVersion, :Notes, :FollowUpDate, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)';
    Query.ParamByName('CompanyName').AsString := ACompanyName;
    Query.ParamByName('Position').AsString := APosition;
    Query.ParamByName('DateSent').AsDateTime := ADateSent;
    Query.ParamByName('Status').AsString := AStatus;
    Query.ParamByName('CompanyWebsite').AsString := ACompanyWebsite;
    Query.ParamByName('JobLink').AsString := AJobLink;
    Query.ParamByName('SalaryExpectation').AsString := ASalaryExpectation;
    Query.ParamByName('Location').AsString := ALocation;
    Query.ParamByName('ResumeVersion').AsString := AResumeVersion;
    Query.ParamByName('Notes').AsString := ANotes;
    if AHasFollowUpDate then
      Query.ParamByName('FollowUpDate').AsDateTime := AFollowUpDate
    else
      Query.ParamByName('FollowUpDate').Clear;
    Query.ExecSQL;
    Result := FDConnection1.ExecSQLScalar('SELECT last_insert_rowid()');
  finally
    Query.Free;
    EndWriteOperation;
  end;
end;

procedure TDMData.UpdateApplication(const AID: Integer; const ACompanyName, APosition, AStatus,
  ACompanyWebsite, AJobLink, ASalaryExpectation, ALocation, AResumeVersion, ANotes: string;
  const ADateSent, AFollowUpDate: TDateTime; const AHasFollowUpDate: Boolean);
var
  Query: TFDQuery;
begin
  BeginWriteOperation;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection1;
    Query.SQL.Text :=
      'UPDATE CV_Applications SET ' +
      'CompanyName = :CompanyName, ' +
      'Position = :Position, ' +
      'DateSent = :DateSent, ' +
      'Status = :Status, ' +
      'CompanyWebsite = :CompanyWebsite, ' +
      'JobLink = :JobLink, ' +
      'SalaryExpectation = :SalaryExpectation, ' +
      'Location = :Location, ' +
      'ResumeVersion = :ResumeVersion, ' +
      'Notes = :Notes, ' +
      'FollowUpDate = :FollowUpDate, ' +
      'UpdatedAt = CURRENT_TIMESTAMP ' +
      'WHERE ID = :ID';
    Query.ParamByName('ID').AsInteger := AID;
    Query.ParamByName('CompanyName').AsString := ACompanyName;
    Query.ParamByName('Position').AsString := APosition;
    Query.ParamByName('DateSent').AsDateTime := ADateSent;
    Query.ParamByName('Status').AsString := AStatus;
    Query.ParamByName('CompanyWebsite').AsString := ACompanyWebsite;
    Query.ParamByName('JobLink').AsString := AJobLink;
    Query.ParamByName('SalaryExpectation').AsString := ASalaryExpectation;
    Query.ParamByName('Location').AsString := ALocation;
    Query.ParamByName('ResumeVersion').AsString := AResumeVersion;
    Query.ParamByName('Notes').AsString := ANotes;
    if AHasFollowUpDate then
      Query.ParamByName('FollowUpDate').AsDateTime := AFollowUpDate
    else
      Query.ParamByName('FollowUpDate').Clear;
    Query.ExecSQL;
  finally
    Query.Free;
    EndWriteOperation;
  end;
end;

procedure TDMData.DeleteApplicationByID(const AID: Integer);
var
  Query: TFDQuery;
begin
  BeginWriteOperation;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FDConnection1;
    Query.SQL.Text := 'DELETE FROM CV_Applications WHERE ID = :ID';
    Query.ParamByName('ID').AsInteger := AID;
    Query.ExecSQL;
  finally
    Query.Free;
    EndWriteOperation;
  end;
end;

end.
