{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Author: Boban Spasic

 Unit description:
 A couple of functions and procedures for general use in other units.
 Functions are ripped from midi.pas in order to be usable in *nix IFDEFs
}

unit untSysExUtils;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

function SysExStreamToStr(const aStream: TMemoryStream): ansistring;
function StrToSysExStream(const aString: ansistring;
  const aStream: TMemoryStream): boolean;
function Yamaha7BitChecksumFromSum(const ASum: integer): byte;
function Conv7to8(MSB7, LSB7: byte): integer;
function Conv8to7(MSB8, LSB8: byte; var MSB7, LSB7: byte): boolean;

implementation

function Yamaha7BitChecksumFromSum(const ASum: integer): byte;
begin
  // Yamaha checksum: (payload sum + checksum) mod 128 must equal zero.
  Result := byte((128 - (ASum and $7F)) and $7F);
end;

function SysExStreamToStr(const aStream: TMemoryStream): ansistring;
var
  i: integer;
begin
  Result := '';
  aStream.Position := 0;
  for i := 0 to aStream.Size - 1 do
    Result := Result + Format('%.2x ', [byte(pansichar(aStream.Memory)[i])]);
end;

function HexNibble(const AChar: AnsiChar): integer;
begin
  case AChar of
    '0'..'9': Result := Ord(AChar) - Ord('0');
    'A'..'F': Result := Ord(AChar) - Ord('A') + 10;
  else
    Result := -1;
  end;
end;

function StrToSysExStream(const aString: ansistring;
  const aStream: TMemoryStream): boolean;
var
  lStr: ansistring;
  i, HiNibble, LoNibble: integer;
  TempStream: TMemoryStream;
  C: AnsiChar;
begin
  Result := False;
  if not Assigned(aStream) then Exit;

  // Accept contiguous hex or byte-separated hex. "0x" prefixes are optional.
  // Build and validate the complete payload before changing the destination.
  lStr := '';
  i := 1;
  while i <= Length(aString) do
  begin
    C := UpCase(aString[i]);
    if (C = ' ') or (C = #9) or (C = #10) or (C = #13) or
       (C = ',') or (C = ';') then
      Inc(i)
    else if (C = '0') and (i < Length(aString)) and
      (UpCase(aString[i + 1]) = 'X') then
      Inc(i, 2)
    else
    begin
      if HexNibble(C) < 0 then Exit;
      lStr := lStr + C;
      Inc(i);
    end;
  end;

  // A SysEx frame has at least five bytes; each byte needs two hex digits.
  if (Length(lStr) < 10) or ((Length(lStr) mod 2) <> 0) then Exit;

  TempStream := TMemoryStream.Create;
  try
    i := 1;
    while i <= Length(lStr) do
    begin
      HiNibble := HexNibble(lStr[i]);
      LoNibble := HexNibble(lStr[i + 1]);
      if (HiNibble < 0) or (LoNibble < 0) then Exit;
      TempStream.WriteByte((HiNibble shl 4) or LoNibble);
      Inc(i, 2);
    end;

    aStream.Size := 0;
    TempStream.Position := 0;
    aStream.CopyFrom(TempStream, TempStream.Size);
    aStream.Position := 0;
    Result := True;
  finally
    TempStream.Free;
  end;
end;

//ToDo - test these two functions
function Conv7to8(MSB7, LSB7: byte): integer;
var
  MSB, LSB: byte;
begin
  MSB := MSB7 and 127;
  LSB := LSB7 and 127;
  Result := MSB * 128 + LSB;
end;

function Conv8to7(MSB8, LSB8: byte; var MSB7, LSB7: byte): boolean;
var
  CB: byte;
begin
  Result := False;
  if (MSB8 * 256 + LSB8) > 16383 then exit
  else
  begin
    LSB7 := LSB8 and 127;
    CB := (LSB8 and 128) shr 7;
    MSB7 := (MSB8 shl 1) + CB;
    Result := True;
  end;
end;

end.
