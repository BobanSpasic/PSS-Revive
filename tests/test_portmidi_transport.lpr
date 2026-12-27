program test_portmidi_transport;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, MidiBackendPortMidi, MidiBackendPortMidiAPI, MidiBackend,
  MidiInputFrontend, MidiProtocol;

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
  Check(RtMidiApiForBackend(mibRtMidi) = 0,
    'automatic RtMidi backend uses unspecified API');
  Check(RtMidiApiForBackend(mibCoreMidi) = 1,
    'CoreMIDI maps to RtMidi API 1');
  Check(RtMidiApiForBackend(mibAlsa) = 2,
    'ALSA maps to RtMidi API 2');
  Check(RtMidiApiForBackend(mibJack) = 3,
    'JACK maps to RtMidi API 3');
  Check(MidiBackendFromName('CoreMIDI') = mibCoreMidi,
    'CoreMIDI backend name round-trips');
  Check(MidiBackendFromName('ALSA Sequencer') = mibAlsa,
    'ALSA backend name round-trips');
  Check(MidiBackendFromName('JACK MIDI') = mibJack,
    'JACK backend name round-trips');

  Stream := TMemoryStream.Create;
  try
    Check(MidiProtocol.IsValidMidiShortMessage($90, 60, 100),
      'three-byte channel voice message accepted');
    Check(MidiProtocol.IsValidMidiShortMessage($C0, 10, 0),
      'two-byte program change accepted');
    Check(MidiProtocol.IsValidMidiShortMessage($F2, 1, 2),
      'three-byte song position accepted');
    Check(MidiProtocol.IsValidMidiShortMessage($F6, 0, 0),
      'one-byte tune request accepted');
    Check(MidiProtocol.IsValidMidiShortMessage($F8, 0, 0),
      'MIDI clock accepted');
    Check(not MidiProtocol.IsValidMidiShortMessage($90, $80, 0),
      'channel data byte with high bit set rejected');
    Check(not MidiProtocol.IsValidMidiShortMessage($C0, $80, 0),
      'invalid program change data byte rejected');
    Check(not MidiProtocol.IsValidMidiShortMessage($F0, 0, 0),
      'SysEx start rejected as short message');
    Check(not MidiProtocol.IsValidMidiShortMessage($F7, 0, 0),
      'SysEx end rejected as short message');
    Check(not MidiProtocol.IsValidMidiShortMessage($F4, 0, 0),
      'undefined system common status rejected');
    Check(not MidiProtocol.IsValidMidiShortMessage($F9, 0, 0),
      'undefined real-time status rejected');

    Check(not MidiProtocol.ValidateMidiSysExStream(nil), 'nil stream rejected');

    Check(not MidiProtocol.ValidateMidiSysExStream(Stream), 'empty stream rejected');

    AddFrame(Stream);
    Check(MidiProtocol.ValidateMidiSysExStream(Stream), 'single complete frame accepted');

    Stream.Clear;
    for I := 1 to 5 do
      AddFrame(Stream);
    Check(MidiProtocol.ValidateMidiSysExStream(Stream),
      'five concatenated bank frames accepted');

    Stream.Clear;
    Stream.WriteByte($F0);
    Stream.WriteByte($43);
    Stream.WriteByte($80);
    Stream.WriteByte($F7);
    Check(not MidiProtocol.ValidateMidiSysExStream(Stream),
      'high-bit payload byte rejected');

    Stream.Clear;
    Stream.WriteByte($F0);
    Stream.WriteByte($43);
    Stream.WriteByte($F0);
    Stream.WriteByte($F7);
    Check(not MidiProtocol.ValidateMidiSysExStream(Stream),
      'nested start byte rejected');

    Stream.Clear;
    Stream.WriteByte($F0);
    Stream.WriteByte($43);
    Check(not MidiProtocol.ValidateMidiSysExStream(Stream),
      'unterminated frame rejected');

    Stream.Clear;
    Stream.WriteByte($43);
    Stream.WriteByte($F7);
    Check(not MidiProtocol.ValidateMidiSysExStream(Stream),
      'data before F0 rejected');

    WriteLn('PortMidi transport validation tests passed.');
    WriteLn('Detected MIDI output ports: ', MidiOutput.Devices.Count);
  finally
    Stream.Free;
    MidiInput.CloseAll;
    MidiOutput.CloseAll;
  end;
end.
