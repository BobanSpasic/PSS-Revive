{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Author: Boban Spasic

 Unit description:
 In the beginning, all the SQL-related functions were par of the untMain,
 that made the unit less readable.
 Now, all the SQL-related functions and procedures are in this unit/class.
}

unit untSQLProxy;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, SQLite3Conn, SQLDB, SQLite3DS, DB,
  Dialogs, Controls, Grids;

type
  TSQLProxy = class(TPersistent)
  private
    procedure RefreshGrid(sgDB: TStringGrid; const Filter: string;
      Filtered: Boolean);
    SQLite3Con: TSQLite3Connection;
    SQLTrans: TSQLTransaction;
    SQLQuery: TSQLQuery;
  public
    constructor Create;
    destructor Destroy; override;
    procedure CreateTables;
    procedure Connect;
    procedure AddVoice(aID, aName: string; var aData: TMemoryStream);
    procedure GetVoice(aID: string; var msData: TMemoryStream);
    procedure DeleteVoice(aID: string);
    procedure Vacuum;
    procedure CleanTable(ATable: string);
    procedure Commit(aID, aName: string);
    procedure GUIGridRefresh(sgDB: TStringGrid);
    procedure GUIGridRefreshFiltered(sgDB: TStringGrid; Filter: string);
    function GetDbFileName: string;
    procedure SetDbFileName(DbFileName: string);
    property DbFileName: string read GetDbFileName write SetDbFileName;
    function GetVoiceCount: integer;
    procedure GetVoiceList(var sl: TStringList);
  end;

implementation

constructor TSQLProxy.Create;
begin
  inherited;
  SQLite3Con := TSQLite3Connection.Create(nil);
  SQLTrans := TSQLTransaction.Create(nil);
  SQLQuery := TSQLQuery.Create(nil);
  SQLite3Con.Transaction := SQLTrans;
  SQLite3Con.AlwaysUseBigint := False;
  SQLite3Con.Connected := False;
  SQLite3Con.KeepConnection := False;
  SQLite3Con.LoginPrompt := False;
  SQLTrans.Active := False;
  SQLTrans.DataBase := SQLite3Con;
  SQLQuery.DataBase := SQLite3Con;
  SQLQuery.Transaction := SQLTrans;
end;

destructor TSQLProxy.Destroy;
begin
  if SQLite3Con.Connected then SQLite3Con.Connected := False;
  FreeAndNil(SQLQuery);
  FreeAndNil(SQLTrans);
  FreeAndNil(SQLite3Con);
  inherited;
end;

function TSQLProxy.GetDbFileName: string;
begin
  Result := SQLite3Con.DatabaseName;
end;

procedure TSQLProxy.SetDbFileName(DbFileName: string);
begin
  SQLite3Con.DatabaseName := DbFileName;
end;

procedure TSQLProxy.CreateTables;
begin
  if not SQLite3Con.Connected then
  begin
    ShowMessage('No database file assigned');
    Exit;
  end;

  SQLQuery.Close;
  SQLQuery.SQL.Text :=
    'CREATE TABLE IF NOT EXISTS VOICES (ID VARCHAR(64) UNIQUE NOT NULL, NAME VARCHAR(32) NOT NULL, DATA BLOB)';
  SQLTrans.StartTransaction;
  try
    SQLQuery.ExecSQL;
    SQLTrans.Commit;
  except
    if SQLTrans.Active then SQLTrans.Rollback;
    raise;
  end;
end;

procedure TSQLProxy.Connect;
begin
  SQLite3Con.Connected := True;
end;

procedure TSQLProxy.AddVoice(aID, aName: string; var aData: TMemoryStream);
var
  aExists: boolean;
  aExName: string;
begin
  if not SQLite3Con.Connected then
  begin
    ShowMessage('No database file assigned');
    Exit;
  end;
  if not Assigned(aData) then
    raise EArgumentNilException.Create('Voice data stream is not assigned');

  aExists := False;
  aExName := '';
  SQLQuery.Close;
  SQLQuery.SQL.Text := 'SELECT NAME FROM VOICES WHERE ID = :AID';
  SQLQuery.Params.ParamByName('AID').AsString := aID;
  SQLTrans.StartTransaction;
  try
    SQLQuery.Open;
    if not SQLQuery.EOF then
    begin
      aExName := SQLQuery.FieldByName('NAME').AsString;
      aExists := Trim(aName) <> Trim(aExName);
    end;
    SQLQuery.Close;
    SQLTrans.Commit;
  except
    SQLQuery.Close;
    if SQLTrans.Active then SQLTrans.Rollback;
    raise;
  end;

  if aExists and (MessageDlg('Duplicate', aName + ' is a duplicate of ' +
    aExName + #13#10 + 'Overwrite?', mtConfirmation, mbYesNo, 0) = mrNo) then
    Exit;

  SQLQuery.SQL.Text :=
    'INSERT OR REPLACE INTO VOICES (ID, NAME, DATA) VALUES (:AID, :AName, :AData)';
  SQLQuery.Params.ParamByName('AID').AsString := aID;
  SQLQuery.Params.ParamByName('AName').AsString := aName;
  aData.Position := 0;
  SQLQuery.Params.ParamByName('AData').LoadFromStream(aData, ftBlob);
  SQLTrans.StartTransaction;
  try
    SQLQuery.ExecSQL;
    SQLTrans.Commit;
  except
    if SQLTrans.Active then SQLTrans.Rollback;
    raise;
  end;
end;

procedure TSQLProxy.GetVoice(aID: string; var msData: TMemoryStream);
begin
  if not SQLite3Con.Connected then Exit;
  if not Assigned(msData) then
    raise EArgumentNilException.Create('Voice data stream is not assigned');

  SQLQuery.Close;
  SQLQuery.SQL.Text := 'SELECT DATA FROM VOICES WHERE ID = :AID';
  SQLQuery.Params.ParamByName('AID').AsString := aID;
  SQLTrans.StartTransaction;
  try
    SQLQuery.Open;
    if not SQLQuery.EOF and not SQLQuery.FieldByName('DATA').IsNull then
      TBlobField(SQLQuery.FieldByName('DATA')).SaveToStream(msData);
    SQLQuery.Close;
    SQLTrans.Commit;
  except
    SQLQuery.Close;
    if SQLTrans.Active then SQLTrans.Rollback;
    raise;
  end;
end;

procedure TSQLProxy.DeleteVoice(aID: string);
begin
  if SQLite3Con.Connected then
  begin
    SQLQuery.Close;
    SQLQuery.SQL.Text := 'DELETE FROM VOICES WHERE ID = :AID';
    SQLQuery.Params.ParamByName('AID').AsString := aID;
    SQLTrans.StartTransaction;
    try
      SQLQuery.ExecSQL;
      SQLTrans.Commit;
    except
      if SQLTrans.Active then SQLTrans.Rollback;
      raise;
    end;
  end
  else
    ShowMessage('No database file assigned');
end;

procedure TSQLProxy.RefreshGrid(sgDB: TStringGrid; const Filter: string;
  Filtered: Boolean);
var
  sl: TStringList;
  i: integer;
begin
  if not SQLite3Con.Connected then
  begin
    ShowMessage('No database file assigned');
    Exit;
  end;

  sgDB.RowCount := 1;
  sgDB.BeginUpdate;
  sl := TStringList.Create;
  try
    sl.Delimiter := ';';
    SQLQuery.Close;
    if Filtered then
    begin
      SQLQuery.SQL.Text := 'SELECT NAME, ID FROM VOICES WHERE NAME LIKE :FILTER';
      SQLQuery.Params.ParamByName('FILTER').AsString := '%' + Filter + '%';
    end
    else
      SQLQuery.SQL.Text := 'SELECT NAME, ID FROM VOICES';
    SQLTrans.StartTransaction;
    try
      SQLQuery.Open;
      while not SQLQuery.EOF do
      begin
        sl.Add('"' + SQLQuery.FieldByName('NAME').AsString + '";"' +
          SQLQuery.FieldByName('ID').AsString + '"');
        SQLQuery.Next;
      end;
      SQLQuery.Close;
      SQLTrans.Commit;
    except
      SQLQuery.Close;
      if SQLTrans.Active then SQLTrans.Rollback;
      raise;
    end;

    sgDB.RowCount := sl.Count + 1;
    for i := 0 to sl.Count - 1 do
    begin
      sgDB.Rows[i + 1].Delimiter := ';';
      sgDB.Rows[i + 1].QuoteChar := '"';
      sgDB.Rows[i + 1].StrictDelimiter := True;
      sgDB.Rows[i + 1].DelimitedText := sl[i];
    end;
  finally
    sl.Free;
    sgDB.EndUpdate(True);
  end;
end;

procedure TSQLProxy.GUIGridRefresh(sgDB: TStringGrid);
begin
  RefreshGrid(sgDB, '', False);
end;

procedure TSQLProxy.GUIGridRefreshFiltered(sgDB: TStringGrid; Filter: string);
begin
  RefreshGrid(sgDB, Filter, True);
end;

procedure TSQLProxy.Commit(aID, aName: string);
var
  aExists: boolean;
  msData: TMemoryStream;
begin
  if not SQLite3Con.Connected then
  begin
    ShowMessage('No database file assigned');
    Exit;
  end;

  msData := TMemoryStream.Create;
  try
    aExists := False;
    SQLQuery.Close;
    SQLQuery.SQL.Text := 'SELECT DATA FROM VOICES WHERE ID = :AID';
    SQLQuery.Params.ParamByName('AID').AsString := aID;
    SQLTrans.StartTransaction;
    try
      SQLQuery.Open;
      if not SQLQuery.EOF then
      begin
        if not SQLQuery.FieldByName('DATA').IsNull then
          TBlobField(SQLQuery.FieldByName('DATA')).SaveToStream(msData);
        aExists := True;
      end;
      SQLQuery.Close;
      SQLTrans.Commit;
    except
      SQLQuery.Close;
      if SQLTrans.Active then SQLTrans.Rollback;
      raise;
    end;

    if aExists then
    begin
      msData.Position := 0;
      SQLQuery.SQL.Text :=
        'INSERT OR REPLACE INTO VOICES (ID, NAME, DATA) VALUES (:AID, :AName, :AData)';
      SQLQuery.Params.ParamByName('AID').AsString := aID;
      SQLQuery.Params.ParamByName('AName').AsString := aName;
      SQLQuery.Params.ParamByName('AData').LoadFromStream(msData, ftBlob);
      SQLTrans.StartTransaction;
      try
        SQLQuery.ExecSQL;
        SQLTrans.Commit;
      except
        if SQLTrans.Active then SQLTrans.Rollback;
        raise;
      end;
    end;
  finally
    msData.Free;
  end;
end;

procedure TSQLProxy.Vacuum;
var
  tmpDataset: TSqlite3Dataset;
  wasConnected: boolean;
begin
  wasConnected := SQLite3Con.Connected;
  tmpDataset := nil;
  try
    if wasConnected then
    begin
      SQLQuery.Close;
      if SQLTrans.Active then SQLTrans.Commit;
      SQLite3Con.Close;
    end;

    tmpDataset := TSqlite3Dataset.Create(nil);
    tmpDataset.FileName := SQLite3Con.DatabaseName;
    tmpDataset.ExecSQL('VACUUM;');
  finally
    FreeAndNil(tmpDataset);
    if wasConnected and (not SQLite3Con.Connected) then
      SQLite3Con.Connected := True;
  end;
end;

procedure TSQLProxy.CleanTable(ATable: string);
begin
  // Only the application-owned voice table is supported. Never interpolate
  // arbitrary caller-provided identifiers into SQL.
  if not SameText(Trim(ATable), 'VOICES') then
    raise EArgumentException.Create('Unsupported database table: ' + ATable);

  if SQLite3Con.Connected then
  begin
    SQLQuery.Close;
    SQLQuery.SQL.Text := 'DELETE FROM VOICES';
    SQLTrans.StartTransaction;
    try
      SQLQuery.ExecSQL;
      SQLTrans.Commit;
    except
      if SQLTrans.Active then SQLTrans.Rollback;
      raise;
    end;
  end
  else
    ShowMessage('No database file assigned');
end;

function TSQLProxy.GetVoiceCount: integer;
begin
  Result := 0;
  if not SQLite3Con.Connected then Exit;

  SQLQuery.Close;
  SQLQuery.SQL.Text := 'SELECT COUNT(*) AS cnt FROM VOICES';
  SQLTrans.StartTransaction;
  try
    SQLQuery.Open;
    Result := SQLQuery.Fields[0].AsInteger;
    SQLQuery.Close;
    SQLTrans.Commit;
  except
    SQLQuery.Close;
    if SQLTrans.Active then SQLTrans.Rollback;
    raise;
  end;
end;

procedure TSQLProxy.GetVoiceList(var sl: TStringList);
begin
  if not SQLite3Con.Connected then
  begin
    ShowMessage('No database file assigned');
    Exit;
  end;

  SQLQuery.Close;
  SQLQuery.SQL.Text := 'SELECT ID, NAME FROM VOICES';
  SQLTrans.StartTransaction;
  try
    SQLQuery.Open;
    while not SQLQuery.EOF do
    begin
      sl.AddPair(SQLQuery.FieldByName('ID').AsString,
        SQLQuery.FieldByName('NAME').AsString);
      SQLQuery.Next;
    end;
    SQLQuery.Close;
    SQLTrans.Commit;
  except
    SQLQuery.Close;
    if SQLTrans.Active then SQLTrans.Rollback;
    raise;
  end;
end;

end.
