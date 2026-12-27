unit MidiProtocol;

{$mode objfpc}{$H+}

interface

uses Classes, SysUtils;

function IsValidMidiShortMessage(AStatus, AData1, AData2: Byte): Boolean;
function ValidateMidiSysExStream(const AStream: TMemoryStream): Boolean;

implementation

function IsValidMidiShortMessage(AStatus, AData1, AData2: Byte): Boolean;
begin
  case AStatus of
    $80..$BF, $E0..$EF:
      Result := (AData1 < $80) and (AData2 < $80);
    $C0..$DF:
      Result := AData1 < $80;
    $F1, $F3:
      Result := AData1 < $80;
    $F2:
      Result := (AData1 < $80) and (AData2 < $80);
    $F6, $F8, $FA, $FB, $FC, $FE, $FF:
      Result := True;
  else
    // F0/F7 belong to SysEx framing; F4/F5 and F9/FD are undefined.
    Result := False;
  end;
end;

function ValidateMidiSysExStream(const AStream: TMemoryStream): Boolean;
var
  Data: PByte;
  DataSize, Offset: PtrInt;
begin
  Result := False;
  if AStream = nil then Exit;
  DataSize := AStream.Size;
  if DataSize <= 0 then Exit;
  Data := PByte(AStream.Memory);
  Offset := 0;
  while Offset < DataSize do
  begin
    if Data[Offset] <> $F0 then Exit;
    Inc(Offset);
    while (Offset < DataSize) and (Data[Offset] <> $F7) do
    begin
      if (Data[Offset] > $7F) or (Data[Offset] = $F0) then Exit;
      Inc(Offset);
    end;
    if Offset >= DataSize then Exit;
    Inc(Offset);
  end;
  Result := True;
end;

end.
