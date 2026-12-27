program test_portmidi_transport;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, untPortMIDI, untPortMidiDyn;

procedure Check(const ACondition: boolean; const AMessage: string);
begin
  if not ACondition then
  begin
    WriteLn(StdErr, 'FAIL: ', AMessage);
    Halt(1);
  end;
end;

procedure AddFrame(AStream: TMemoryStream);
begin
  AStream.WriteByte($F0);
  AStream.WriteByte($43);
  AStream.WriteByte($00);
  AStream.WriteByte($7F);
  AStream.WriteByte($F7);
end;

var
  Stream: TMemoryStream;
  I: integer;
begin
  Stream := TMemoryStream.Create;
  try
    Check(ValidateSysExStream(nil) = pmBadPtr, 'nil stream rejected');

    Check(ValidateSysExStream(Stream) = pmBadData, 'empty stream rejected');

    AddFrame(Stream);
    Check(ValidateSysExStream(Stream) = pmNoError, 'single complete frame accepted');

    Stream.Clear;
    for I := 1 to 5 do
      AddFrame(Stream);
    Check(ValidateSysExStream(Stream) = pmNoError,
      'five concatenated bank frames accepted');

    Stream.Clear;
    Stream.WriteByte($F0);
    Stream.WriteByte($43);
    Stream.WriteByte($80);
    Stream.WriteByte($F7);
    Check(ValidateSysExStream(Stream) = pmBadData,
      'high-bit payload byte rejected');

    Stream.Clear;
    Stream.WriteByte($F0);
    Stream.WriteByte($43);
    Stream.WriteByte($F0);
    Stream.WriteByte($F7);
    Check(ValidateSysExStream(Stream) = pmBadData,
      'nested start byte rejected');

    Stream.Clear;
    Stream.WriteByte($F0);
    Stream.WriteByte($43);
    Check(ValidateSysExStream(Stream) = pmBadData,
      'unterminated frame rejected');

    Stream.Clear;
    Stream.WriteByte($43);
    Stream.WriteByte($F7);
    Check(ValidateSysExStream(Stream) = pmBadData,
      'data before F0 rejected');

    WriteLn('PortMidi transport validation tests passed.');
    WriteLn('Detected MIDI output ports: ', MidiOutput.Devices.Count);
  finally
    Stream.Free;
    MidiInput.CloseAll;
    MidiOutput.CloseAll;
  end;
end.
