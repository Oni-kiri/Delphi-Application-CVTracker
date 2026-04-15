unit uMainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Grids, Vcl.ComCtrls;

type
  TMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FilterPanel: TPanel;
    EditorPanel: TPanel;
    ButtonPanel: TPanel;
    GridPanel: TPanel;
    lblFilterCompany: TLabel;
    lblFilterStatus: TLabel;
    lblCompanyName: TLabel;
    lblPosition: TLabel;
    lblEditStatus: TLabel;
    lblDateSent: TLabel;
    lblFollowUpDate: TLabel;
    lblWebsite: TLabel;
    lblJobLink: TLabel;
    lblSalary: TLabel;
    lblLocation: TLabel;
    lblResume: TLabel;
    lblNotes: TLabel;
    edtFilterCompany: TEdit;
    cbFilterStatus: TComboBox;
    chkToday: TCheckBox;
    edtCompanyName: TEdit;
    edtPosition: TEdit;
    cbEditStatus: TComboBox;
    dtpDateSent: TDateTimePicker;
    dtpFollowUpDate: TDateTimePicker;
    edtWebsite: TEdit;
    edtJobLink: TEdit;
    edtSalary: TEdit;
    edtLocation: TEdit;
    edtResume: TEdit;
    memoNotes: TMemo;
    btnApplyFilter: TButton;
    btnRefresh: TButton;
    btnNew: TButton;
    btnSave: TButton;
    btnDelete: TButton;
    Grid: TStringGrid;
    FSelectedID: Integer;
    procedure BuildUI;
    procedure LoadStatusOptions;
    procedure RefreshList;
    procedure PopulateGrid;
    procedure SelectGridRowByID(const AID: Integer);
    procedure ClearEditor;
    procedure LoadEditorFromSelected;
    procedure ShowActionDone(const AMessage: string);
    procedure ApplyFilterClick(Sender: TObject);
    procedure RefreshClick(Sender: TObject);
    procedure NewClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure GridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

uses uDMData;

{$R *.dfm}

procedure TMainForm.BuildUI;
begin
  Caption := 'CVTracker MVP';
  Width := 1200;
  Height := 760;
  Position := poScreenCenter;

  FilterPanel := TPanel.Create(Self);
  FilterPanel.Parent := Self;
  FilterPanel.Align := alTop;
  FilterPanel.Height := 76;

  lblFilterCompany := TLabel.Create(Self);
  lblFilterCompany.Parent := FilterPanel;
  lblFilterCompany.Caption := 'Company';
  lblFilterCompany.Left := 12;
  lblFilterCompany.Top := 14;

  edtFilterCompany := TEdit.Create(Self);
  edtFilterCompany.Parent := FilterPanel;
  edtFilterCompany.Left := 72;
  edtFilterCompany.Top := 10;
  edtFilterCompany.Width := 180;

  lblFilterStatus := TLabel.Create(Self);
  lblFilterStatus.Parent := FilterPanel;
  lblFilterStatus.Caption := 'Status';
  lblFilterStatus.Left := 264;
  lblFilterStatus.Top := 14;

  cbFilterStatus := TComboBox.Create(Self);
  cbFilterStatus.Parent := FilterPanel;
  cbFilterStatus.Left := 314;
  cbFilterStatus.Top := 10;
  cbFilterStatus.Width := 140;
  cbFilterStatus.Style := csDropDownList;

  chkToday := TCheckBox.Create(Self);
  chkToday.Parent := FilterPanel;
  chkToday.Left := 470;
  chkToday.Top := 12;
  chkToday.Caption := 'Only today follow-up';

  btnApplyFilter := TButton.Create(Self);
  btnApplyFilter.Parent := FilterPanel;
  btnApplyFilter.Left := 12;
  btnApplyFilter.Top := 40;
  btnApplyFilter.Width := 90;
  btnApplyFilter.Caption := 'Apply Filter';
  btnApplyFilter.OnClick := ApplyFilterClick;

  btnRefresh := TButton.Create(Self);
  btnRefresh.Parent := FilterPanel;
  btnRefresh.Left := 108;
  btnRefresh.Top := 40;
  btnRefresh.Width := 90;
  btnRefresh.Caption := 'Refresh';
  btnRefresh.OnClick := RefreshClick;

  btnNew := TButton.Create(Self);
  btnNew.Parent := FilterPanel;
  btnNew.Left := 204;
  btnNew.Top := 40;
  btnNew.Width := 90;
  btnNew.Caption := 'Clear';
  btnNew.OnClick := NewClick;

  btnSave := TButton.Create(Self);
  btnSave.Parent := FilterPanel;
  btnSave.Left := 300;
  btnSave.Top := 40;
  btnSave.Width := 90;
  btnSave.Caption := 'Add';
  btnSave.OnClick := SaveClick;

  btnDelete := TButton.Create(Self);
  btnDelete.Parent := FilterPanel;
  btnDelete.Left := 396;
  btnDelete.Top := 40;
  btnDelete.Width := 90;
  btnDelete.Caption := 'Delete';
  btnDelete.OnClick := DeleteClick;

  EditorPanel := TPanel.Create(Self);
  EditorPanel.Parent := Self;
  EditorPanel.Align := alTop;
  EditorPanel.Height := 230;

  lblCompanyName := TLabel.Create(Self);
  lblCompanyName.Parent := EditorPanel;
  lblCompanyName.Caption := 'Company Name';
  lblCompanyName.Left := 12;
  lblCompanyName.Top := 12;

  edtCompanyName := TEdit.Create(Self);
  edtCompanyName.Parent := EditorPanel;
  edtCompanyName.Left := 120;
  edtCompanyName.Top := 8;
  edtCompanyName.Width := 240;

  lblPosition := TLabel.Create(Self);
  lblPosition.Parent := EditorPanel;
  lblPosition.Caption := 'Position';
  lblPosition.Left := 380;
  lblPosition.Top := 12;

  edtPosition := TEdit.Create(Self);
  edtPosition.Parent := EditorPanel;
  edtPosition.Left := 440;
  edtPosition.Top := 8;
  edtPosition.Width := 220;

  lblEditStatus := TLabel.Create(Self);
  lblEditStatus.Parent := EditorPanel;
  lblEditStatus.Caption := 'Status';
  lblEditStatus.Left := 680;
  lblEditStatus.Top := 12;

  cbEditStatus := TComboBox.Create(Self);
  cbEditStatus.Parent := EditorPanel;
  cbEditStatus.Left := 730;
  cbEditStatus.Top := 8;
  cbEditStatus.Width := 140;
  cbEditStatus.Style := csDropDownList;

  lblDateSent := TLabel.Create(Self);
  lblDateSent.Parent := EditorPanel;
  lblDateSent.Caption := 'Date Sent';
  lblDateSent.Left := 12;
  lblDateSent.Top := 44;

  dtpDateSent := TDateTimePicker.Create(Self);
  dtpDateSent.Parent := EditorPanel;
  dtpDateSent.Left := 120;
  dtpDateSent.Top := 40;
  dtpDateSent.Width := 140;
  dtpDateSent.Date := Date;
  dtpDateSent.Kind := dtkDate;

  lblFollowUpDate := TLabel.Create(Self);
  lblFollowUpDate.Parent := EditorPanel;
  lblFollowUpDate.Caption := 'Follow Up';
  lblFollowUpDate.Left := 280;
  lblFollowUpDate.Top := 44;

  dtpFollowUpDate := TDateTimePicker.Create(Self);
  dtpFollowUpDate.Parent := EditorPanel;
  dtpFollowUpDate.Left := 360;
  dtpFollowUpDate.Top := 40;
  dtpFollowUpDate.Width := 140;
  dtpFollowUpDate.Kind := dtkDate;
  dtpFollowUpDate.ShowCheckbox := True;
  dtpFollowUpDate.Checked := False;

  lblWebsite := TLabel.Create(Self);
  lblWebsite.Parent := EditorPanel;
  lblWebsite.Caption := 'Website';
  lblWebsite.Left := 12;
  lblWebsite.Top := 76;

  edtWebsite := TEdit.Create(Self);
  edtWebsite.Parent := EditorPanel;
  edtWebsite.Left := 120;
  edtWebsite.Top := 72;
  edtWebsite.Width := 240;

  lblJobLink := TLabel.Create(Self);
  lblJobLink.Parent := EditorPanel;
  lblJobLink.Caption := 'Job Link';
  lblJobLink.Left := 380;
  lblJobLink.Top := 76;

  edtJobLink := TEdit.Create(Self);
  edtJobLink.Parent := EditorPanel;
  edtJobLink.Left := 440;
  edtJobLink.Top := 72;
  edtJobLink.Width := 430;

  lblSalary := TLabel.Create(Self);
  lblSalary.Parent := EditorPanel;
  lblSalary.Caption := 'Salary';
  lblSalary.Left := 12;
  lblSalary.Top := 108;

  edtSalary := TEdit.Create(Self);
  edtSalary.Parent := EditorPanel;
  edtSalary.Left := 120;
  edtSalary.Top := 104;
  edtSalary.Width := 240;

  lblLocation := TLabel.Create(Self);
  lblLocation.Parent := EditorPanel;
  lblLocation.Caption := 'Location';
  lblLocation.Left := 380;
  lblLocation.Top := 108;

  edtLocation := TEdit.Create(Self);
  edtLocation.Parent := EditorPanel;
  edtLocation.Left := 440;
  edtLocation.Top := 104;
  edtLocation.Width := 220;

  lblResume := TLabel.Create(Self);
  lblResume.Parent := EditorPanel;
  lblResume.Caption := 'Resume';
  lblResume.Left := 680;
  lblResume.Top := 108;

  edtResume := TEdit.Create(Self);
  edtResume.Parent := EditorPanel;
  edtResume.Left := 730;
  edtResume.Top := 104;
  edtResume.Width := 140;

  lblNotes := TLabel.Create(Self);
  lblNotes.Parent := EditorPanel;
  lblNotes.Caption := 'Notes';
  lblNotes.Left := 12;
  lblNotes.Top := 140;

  memoNotes := TMemo.Create(Self);
  memoNotes.Parent := EditorPanel;
  memoNotes.Left := 120;
  memoNotes.Top := 136;
  memoNotes.Width := 750;
  memoNotes.Height := 66;
  memoNotes.ScrollBars := ssVertical;

  ButtonPanel := TPanel.Create(Self);
  ButtonPanel.Parent := EditorPanel;
  ButtonPanel.Align := alBottom;
  ButtonPanel.Height := 34;

  GridPanel := TPanel.Create(Self);
  GridPanel.Parent := Self;
  GridPanel.Align := alClient;

  Grid := TStringGrid.Create(Self);
  Grid.Parent := GridPanel;
  Grid.Align := alClient;
  Grid.FixedRows := 1;
  Grid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected];
  Grid.ColCount := 8;
  Grid.RowCount := 2;
  Grid.OnSelectCell := GridSelectCell;
  Grid.Cells[0, 0] := 'ID';
  Grid.Cells[1, 0] := 'CompanyName';
  Grid.Cells[2, 0] := 'Position';
  Grid.Cells[3, 0] := 'DateSent';
  Grid.Cells[4, 0] := 'Status';
  Grid.Cells[5, 0] := 'FollowUpDate';
  Grid.Cells[6, 0] := 'Notes';
  Grid.Cells[7, 0] := 'UpdatedAt';
  Grid.ColWidths[0] := 60;
  Grid.ColWidths[1] := 180;
  Grid.ColWidths[2] := 160;
  Grid.ColWidths[3] := 90;
  Grid.ColWidths[4] := 120;
  Grid.ColWidths[5] := 90;
  Grid.ColWidths[6] := 240;
  Grid.ColWidths[7] := 140;
end;

procedure TMainForm.LoadStatusOptions;
begin
  cbFilterStatus.Items.Clear;
  cbEditStatus.Items.Clear;

  cbFilterStatus.Items.Add('All');
  cbFilterStatus.Items.Add('Applied');
  cbFilterStatus.Items.Add('Viewed');
  cbFilterStatus.Items.Add('Interviewing');
  cbFilterStatus.Items.Add('Offer');
  cbFilterStatus.Items.Add('Rejected');
  cbFilterStatus.ItemIndex := 0;

  cbEditStatus.Items.Assign(cbFilterStatus.Items);
  cbEditStatus.ItemIndex := 1;
end;

procedure TMainForm.PopulateGrid;
var
  RowIndex: Integer;
begin
  Grid.RowCount := 2;
  Grid.FixedRows := 1;

  if not DMData.qryApplications.Active then
    Exit;

  Grid.RowCount := DMData.qryApplications.RecordCount + 1;
  RowIndex := 1;
  DMData.qryApplications.First;

  while not DMData.qryApplications.Eof do
  begin
    Grid.Cells[0, RowIndex] := DMData.qryApplications.FieldByName('ID').AsString;
    Grid.Cells[1, RowIndex] := DMData.qryApplications.FieldByName('CompanyName').AsString;
    Grid.Cells[2, RowIndex] := DMData.qryApplications.FieldByName('Position').AsString;
    Grid.Cells[3, RowIndex] := DMData.qryApplications.FieldByName('DateSent').AsString;
    Grid.Cells[4, RowIndex] := DMData.qryApplications.FieldByName('Status').AsString;
    Grid.Cells[5, RowIndex] := DMData.qryApplications.FieldByName('FollowUpDate').AsString;
    Grid.Cells[6, RowIndex] := DMData.qryApplications.FieldByName('Notes').AsString;
    Grid.Cells[7, RowIndex] := DMData.qryApplications.FieldByName('UpdatedAt').AsString;
    Inc(RowIndex);
    DMData.qryApplications.Next;
  end;

  if Grid.RowCount > 1 then
    Grid.Row := 1;

  Grid.Repaint;
end;

procedure TMainForm.SelectGridRowByID(const AID: Integer);
var
  RowIndex: Integer;
begin
  for RowIndex := 1 to Grid.RowCount - 1 do
  begin
    if StrToIntDef(Grid.Cells[0, RowIndex], 0) = AID then
    begin
      Grid.TopRow := RowIndex;
      Grid.Row := RowIndex;
      LoadEditorFromSelected;
      Exit;
    end;
  end;
end;

procedure TMainForm.RefreshList;
begin
  DMData.ApplyFilter(Trim(edtFilterCompany.Text), cbFilterStatus.Text, chkToday.Checked);
  PopulateGrid;
end;

procedure TMainForm.ClearEditor;
begin
  FSelectedID := 0;
  edtCompanyName.Clear;
  edtPosition.Clear;
  cbEditStatus.ItemIndex := 1;
  dtpDateSent.Date := Date;
  dtpFollowUpDate.Checked := False;
  dtpFollowUpDate.Date := Date;
  edtWebsite.Clear;
  edtJobLink.Clear;
  edtSalary.Clear;
  edtLocation.Clear;
  edtResume.Clear;
  memoNotes.Clear;
end;

procedure TMainForm.LoadEditorFromSelected;
begin
  if (FSelectedID = 0) or not DMData.qryApplications.Active then
    Exit;

  if DMData.qryApplications.Locate('ID', FSelectedID, []) then
  begin
    edtCompanyName.Text := DMData.qryApplications.FieldByName('CompanyName').AsString;
    edtPosition.Text := DMData.qryApplications.FieldByName('Position').AsString;
    cbEditStatus.Text := DMData.qryApplications.FieldByName('Status').AsString;
    dtpDateSent.Date := DMData.qryApplications.FieldByName('DateSent').AsDateTime;
    if DMData.qryApplications.FieldByName('FollowUpDate').IsNull then
      dtpFollowUpDate.Checked := False
    else
    begin
      dtpFollowUpDate.Checked := True;
      dtpFollowUpDate.Date := DMData.qryApplications.FieldByName('FollowUpDate').AsDateTime;
    end;
    edtWebsite.Text := DMData.qryApplications.FieldByName('CompanyWebsite').AsString;
    edtJobLink.Text := DMData.qryApplications.FieldByName('JobLink').AsString;
    edtSalary.Text := DMData.qryApplications.FieldByName('SalaryExpectation').AsString;
    edtLocation.Text := DMData.qryApplications.FieldByName('Location').AsString;
    edtResume.Text := DMData.qryApplications.FieldByName('ResumeVersion').AsString;
    memoNotes.Text := DMData.qryApplications.FieldByName('Notes').AsString;
  end;
end;

procedure TMainForm.ShowActionDone(const AMessage: string);
begin
  ShowMessage(AMessage);
end;

procedure TMainForm.ApplyFilterClick(Sender: TObject);
begin
  RefreshList;
  ShowActionDone('Filter finished.');
end;

procedure TMainForm.RefreshClick(Sender: TObject);
begin
  edtFilterCompany.Clear;
  cbFilterStatus.ItemIndex := 0;
  chkToday.Checked := False;
  RefreshList;
  ShowActionDone('Refresh done.');
end;

procedure TMainForm.NewClick(Sender: TObject);
begin
  ClearEditor;
  edtCompanyName.SetFocus;
  ShowActionDone('New form ready.');
end;

procedure TMainForm.SaveClick(Sender: TObject);
var
  InsertedID: Integer;
begin
  if Trim(edtCompanyName.Text) = '' then
  begin
    ShowMessage('Company Name is required.');
    Exit;
  end;

  if cbEditStatus.ItemIndex < 0 then
    cbEditStatus.ItemIndex := 0;

  InsertedID := DMData.InsertApplication(
    Trim(edtCompanyName.Text),
    Trim(edtPosition.Text),
    cbEditStatus.Text,
    Trim(edtWebsite.Text),
    Trim(edtJobLink.Text),
    Trim(edtSalary.Text),
    Trim(edtLocation.Text),
    Trim(edtResume.Text),
    memoNotes.Text,
    dtpDateSent.Date,
    dtpFollowUpDate.Date,
    dtpFollowUpDate.Checked);

  ClearEditor;
  RefreshList;
  if InsertedID > 0 then
    SelectGridRowByID(InsertedID);
  ShowActionDone('Add finished. Record shown below.');
end;

procedure TMainForm.DeleteClick(Sender: TObject);
begin
  if FSelectedID = 0 then
  begin
    ShowMessage('Select a record first.');
    Exit;
  end;

  if MessageDlg('Delete current record?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DMData.DeleteApplicationByID(FSelectedID);
    ClearEditor;
    RefreshList;
    ShowActionDone('Delete finished.');
  end;
end;

procedure TMainForm.GridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
begin
  if ARow <= 0 then
    Exit;

  FSelectedID := StrToIntDef(Grid.Cells[0, ARow], 0);
  LoadEditorFromSelected;
end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  if not Assigned(DMData) then
    raise Exception.Create('DMData is not created. Check CreateForm order in CVTracker.dpr.');

  BuildUI;
  LoadStatusOptions;
  ClearEditor;
  RefreshList;
end;

end.
