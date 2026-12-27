program test_data_integrity;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, untSysExUtils, untUtils;

type
  TByteArray = array of byte;

procedure Check(const ACondition: boolean; const AMessage: string);
begin
  if not ACondition then
  begin
    WriteLn(StdErr, 'FAIL: ', AMessage);
    Halt(1);
  end;
end;

procedure CreateEmptyFile(const AFileName: string);
var
  S: TFileStream;
begin
  S := TFileStream.Create(AFileName, fmCreate);
  S.Free;
end;

var
  Stream: TMemoryStream;
  A, B: TByteArray;
  Files: TStringList;
  TestDir: string;
begin
  Stream := TMemoryStream.Create;
  Files := TStringList.Create;
  TestDir := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'pss-revive-data-integrity-tests';

  try
    Check(Yamaha7BitChecksumFromSum(0) = 0,
      'Yamaha checksum for a zero sum is zero');
    Check(Yamaha7BitChecksumFromSum(1) = 127,
      'Yamaha checksum complements a sum of one');
    Check(Yamaha7BitChecksumFromSum(127) = 1,
      'Yamaha checksum for sum 127 is one');
    Check(Yamaha7BitChecksumFromSum(128) = 0,
      'Yamaha checksum wraps sums at 128 to zero');
    Check(Yamaha7BitChecksumFromSum(129) = 127,
      'Yamaha checksum wraps sums above 128 correctly');

    Check(StrToSysExStream('F0 43 00 7F F7', Stream),
      'spaced hexadecimal SysEx with zero byte parses');
    Check(Stream.Size = 5, 'parsed SysEx has five bytes');
    Check(Stream.ReadByte = $F0, 'first byte is F0');
    Check(Stream.ReadByte = $43, 'second byte is 43');
    Check(Stream.ReadByte = $00, 'zero byte is preserved');
    Check(Stream.ReadByte = $7F, 'fourth byte is 7F');
    Check(Stream.ReadByte = $F7, 'last byte is F7');

    Check(StrToSysExStream('0xF0, 0x43; 00 7f f7', Stream),
      '0x prefixes and mixed separators parse');
    Check(Stream.Size = 5, 'prefixed input has five bytes');

    Stream.Clear;
    Stream.WriteByte($55);
    Check(not StrToSysExStream('F0 43 0G 7F F7', Stream),
      'invalid hexadecimal digit is rejected');
    Check(Stream.Size = 1, 'failed parse leaves destination unchanged');
    Check(PByte(Stream.Memory)^ = $55, 'destination contents remain unchanged');

    Check(not StrToSysExStream('F0 43 7F', Stream),
      'too-short SysEx is rejected');
    Check(not StrToSysExStream('F0 43 00 7F F', Stream),
      'odd number of hex digits is rejected');

    SetLength(A, 3);
    SetLength(B, 3);
    A[0] := 1; A[1] := 2; A[2] := 3;
    B[0] := 1; B[1] := 2; B[2] := 3;
    Check(SameArrays(A, B), 'identical arrays compare equal');

    B[2] := 4;
    Check(not SameArrays(A, B), 'different final element is detected');
    B[2] := 3;
    B[0] := 9;
    Check(not SameArrays(A, B), 'different first element is detected');

    SetLength(B, 2);
    Check(not SameArrays(A, B), 'different array lengths are detected');
    SetLength(A, 0);
    SetLength(B, 0);
    Check(SameArrays(A, B), 'two empty arrays compare equal');

    if DirectoryExists(TestDir) then
      DeleteFile(TestDir + PathDelim + 'voice.syx');
    ForceDirectories(TestDir);
    CreateEmptyFile(TestDir + PathDelim + 'voice.syx');
    CreateEmptyFile(TestDir + PathDelim + 'voice.syx.backup');
    CreateEmptyFile(TestDir + PathDelim + 'voice.VED');
    CreateEmptyFile(TestDir + PathDelim + 'voice.mbk');
    CreateEmptyFile(TestDir + PathDelim + 'voice.lib.txt');
    ForceDirectories(TestDir + PathDelim + 'folder.syx');

    Files.Clear;
    FindSYX(TestDir, Files);
    Check((Files.Count = 1) and (Files[0] = 'voice.syx'),
      'SYX discovery matches exact extension and excludes directories');

    Files.Clear;
    FindImportable(TestDir, Files);
    Check((Files.Count = 2) and (Files.IndexOf('voice.VED') >= 0) and
      (Files.IndexOf('voice.mbk') >= 0),
      'import discovery matches exact supported extensions');

    WriteLn('PSS-Revive data integrity tests passed.');
  finally
    Files.Free;
    Stream.Free;
    DeleteFile(TestDir + PathDelim + 'voice.syx');
    DeleteFile(TestDir + PathDelim + 'voice.syx.backup');
    DeleteFile(TestDir + PathDelim + 'voice.VED');
    DeleteFile(TestDir + PathDelim + 'voice.mbk');
    DeleteFile(TestDir + PathDelim + 'voice.lib.txt');
    RemoveDir(TestDir + PathDelim + 'folder.syx');
    RemoveDir(TestDir);
  end;
end.
