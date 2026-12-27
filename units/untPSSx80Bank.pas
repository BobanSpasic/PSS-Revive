{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Author: Boban Spasic

 Unit description:
 Class implementing PSSx80 Voice Bank Data and related functions for 32 Voices.

 See the comments in the untPSSx80Voice about the Checksumm and CalculateHash functions.
}

unit untPSSx80Bank;

{$mode ObjFPC}{$H+}


interface

uses
  Classes, SysUtils, TypInfo, untPSSx80Voice;

type
  TPSSx80_VMEM_BankDump = array [1..32] of TPSSx80_VMEM_Dump;

type
  TPSSx80BankContainer = class(TPersistent)
  private
    FPSSx80BankParams: array [1..5] of TPSSx80VoiceContainer;
  public
    constructor Create;
    destructor Destroy; override;
    function GetVoice(aVoiceNr: integer;
      var FPSSx80Voice: TPSSx80VoiceContainer): boolean;
    function SetVoice(aVoiceNr: integer;
      var FPSSx80Voice: TPSSx80VoiceContainer): boolean;
    function GetVCED(aVoiceNr: integer): TPSSx80_VCED_Params;
    function LoadBankFromStream(var aStream: TMemoryStream; Position: integer): boolean;
    function GetVoiceName(aVoiceNr: integer): string;
    procedure SetVoiceName(aVoiceNr: integer; aName: string);
    function SaveBankToSysExFile(aFile: string): boolean;
    procedure SysExBankToStream(var aStream: TMemoryStream);
    procedure AppendSysExBankToStream(var aStream: TMemoryStream);
    procedure InitBank;
  end;

implementation

constructor TPSSx80BankContainer.Create;
var
  i: integer;
begin
  inherited;
  for i := 1 to 5 do
  begin
    FPSSx80BankParams[i] := TPSSx80VoiceContainer.Create;
    FPSSx80BankParams[i].InitVoice;
  end;
end;

destructor TPSSx80BankContainer.Destroy;
var
  i: integer;
begin
  for i := 5 downto 1 do
    if Assigned(FPSSx80BankParams[i]) then
      FPSSx80BankParams[i].Destroy;
  inherited;
end;

function TPSSx80BankContainer.GetVoice(aVoiceNr: integer;
  var FPSSx80Voice: TPSSx80VoiceContainer): boolean;
begin
  Result := False;
  if (aVoiceNr < Low(FPSSx80BankParams)) or
    (aVoiceNr > High(FPSSx80BankParams)) then Exit;
  if not Assigned(FPSSx80Voice) or not Assigned(FPSSx80BankParams[aVoiceNr]) then
    Exit;
  FPSSx80Voice.Set_VMEM_Params(FPSSx80BankParams[aVoiceNr].Get_VMEM_Params);
  Result := True;
end;

function TPSSx80BankContainer.SetVoice(aVoiceNr: integer;
  var FPSSx80Voice: TPSSx80VoiceContainer): boolean;
begin
  Result := False;
  if (aVoiceNr < Low(FPSSx80BankParams)) or
    (aVoiceNr > High(FPSSx80BankParams)) then Exit;
  if not Assigned(FPSSx80Voice) or not Assigned(FPSSx80BankParams[aVoiceNr]) then
    Exit;
  FPSSx80BankParams[aVoiceNr].Set_VMEM_Params(FPSSx80Voice.Get_VMEM_Params);
  FPSSx80BankParams[aVoiceNr].FPSSx80_VCED_Params.BANK := aVoiceNr - 1;
  FPSSx80BankParams[aVoiceNr].FPSSx80_VMEM_Params.BANK := aVoiceNr - 1;
  Result := True;
end;

function TPSSx80BankContainer.LoadBankFromStream(var aStream: TMemoryStream;
  Position: integer): boolean;
var
  i: integer;
  TempVoices: array[1..5] of TPSSx80VoiceContainer;
begin
  Result := False;
  if not Assigned(aStream) then Exit;
  if (Position < 0) or (Position > aStream.Size) then Exit;
  if (Position >= aStream.Size) then Exit;
  if (aStream.Size - Position) < (5 * 72) then Exit;

  // The caller may have scanned the stream to locate the bank. Always
  // restore the requested bank offset before reading its five voices.
  aStream.Position := Position;

  for i := 1 to 5 do TempVoices[i] := nil;
  try
    // Parse all five frames into temporary objects first. The live bank is
    // changed only after every voice has been read successfully.
    for i := 1 to 5 do
    begin
      TempVoices[i] := TPSSx80VoiceContainer.Create;
      if not TempVoices[i].Load_VMEM_FromStream(aStream, aStream.Position) then
        Exit;
      TempVoices[i].FPSSx80_VCED_Params.BANK := i - 1;
      TempVoices[i].FPSSx80_VMEM_Params.BANK := i - 1;
    end;

    for i := 1 to 5 do
    begin
      if not Assigned(FPSSx80BankParams[i]) then Exit;
    end;

    for i := 1 to 5 do
    begin
      FPSSx80BankParams[i].Set_VMEM_Params(TempVoices[i].Get_VMEM_Params);
      FPSSx80BankParams[i].FPSSx80_VCED_Params.BANK := i - 1;
      FPSSx80BankParams[i].FPSSx80_VMEM_Params.BANK := i - 1;
    end;
    Result := True;
  finally
    for i := 1 to 5 do
      TempVoices[i].Free;
  end;
end;

function TPSSx80BankContainer.GetVoiceName(aVoiceNr: integer): string;
begin
  Result := '';
  if (aVoiceNr >= Low(FPSSx80BankParams)) and
    (aVoiceNr <= High(FPSSx80BankParams)) and
    Assigned(FPSSx80BankParams[aVoiceNr]) then
    Result := FPSSx80BankParams[aVoiceNr].GetVoiceName;
end;

function TPSSx80BankContainer.GetVCED(aVoiceNr: integer): TPSSx80_VCED_Params;
begin
  FillChar(Result, SizeOf(Result), 0);
  if (aVoiceNr >= Low(FPSSx80BankParams)) and
    (aVoiceNr <= High(FPSSx80BankParams)) and
    Assigned(FPSSx80BankParams[aVoiceNr]) then
    Result := FPSSx80BankParams[aVoiceNr].Get_VCED_Params;
end;

procedure TPSSx80BankContainer.SetVoiceName(aVoiceNr: integer; aName: string);
begin
  if (aVoiceNr >= Low(FPSSx80BankParams)) and
    (aVoiceNr <= High(FPSSx80BankParams)) and
    Assigned(FPSSx80BankParams[aVoiceNr]) then
    FPSSx80BankParams[aVoiceNr].SetVoiceName(aName);
end;

function TPSSx80BankContainer.SaveBankToSysExFile(aFile: string): boolean;
var
  tmpStream: TMemoryStream;
  i: integer;
begin
  tmpStream := TMemoryStream.Create;
  try
    Result := True;
    for i := 1 to 5 do
    begin
      tmpStream.WriteByte($F0);
      tmpStream.WriteByte($43);
      tmpStream.WriteByte($76);
      tmpStream.WriteByte($00);
      if FPSSx80BankParams[i].Save_VMEM_ToStream(i - 1, tmpStream) = False then
        Result := False;
      tmpStream.WriteByte(FPSSx80BankParams[i].GetChecksum);
      tmpStream.WriteByte($F7);
    end;
    if Result = True then
      tmpStream.SaveToFile(aFile);
  finally
    tmpStream.Free;
  end;
end;

procedure TPSSx80BankContainer.SysExBankToStream(var aStream: TMemoryStream);
var
  i: integer;
begin
  aStream.Clear;
  aStream.Position := 0;
  for i := 1 to 5 do
  begin
    aStream.WriteByte($F0);
    aStream.WriteByte($43);
    aStream.WriteByte($76);
    aStream.WriteByte($00);
    FPSSx80BankParams[i].Save_VMEM_ToStream(i - 1, aStream);
    aStream.WriteByte(FPSSx80BankParams[i].GetChecksum);
    aStream.WriteByte($F7);
  end;
end;

procedure TPSSx80BankContainer.AppendSysExBankToStream(var aStream: TMemoryStream);
var
  i: integer;
begin
  for i := 1 to 5 do
  begin
    aStream.WriteByte($F0);
    aStream.WriteByte($43);
    aStream.WriteByte($76);
    aStream.WriteByte($00);
    FPSSx80BankParams[i].Save_VMEM_ToStream(i - 1, aStream);
    aStream.WriteByte(FPSSx80BankParams[i].GetChecksum);
    aStream.WriteByte($F7);
  end;
end;

procedure TPSSx80BankContainer.InitBank;
var
  i: integer;
begin
  for i := 1 to 5 do
    FPSSx80BankParams[i].InitVoice;
end;

end.
