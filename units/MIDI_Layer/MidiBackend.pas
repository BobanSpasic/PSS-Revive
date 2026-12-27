unit MidiBackend;

{$mode objfpc}{$H+}

interface

uses SysUtils, MidiBackendPortMidiAPI, MidiBackendRtMidiAPI;

type
  TMidiInputBackend = (mibPortMidi, mibRtMidi, mibCoreMidi, mibAlsa, mibJack);

function RtMidiApiForBackend(ABackend: TMidiInputBackend): LongInt;
function MidiBackendAvailable(ABackend: TMidiInputBackend): Boolean;
function MidiBackendDisplayName(ABackend: TMidiInputBackend): string;
function MidiBackendFromName(const AName: string): TMidiInputBackend;

implementation

function RtMidiApiForBackend(ABackend: TMidiInputBackend): LongInt;
begin
  case ABackend of
    mibCoreMidi: Result := 1;
    mibAlsa: Result := 2;
    mibJack: Result := 3;
  else
    Result := 0;
  end;
end;

function MidiBackendAvailable(ABackend: TMidiInputBackend): Boolean;
begin
  case ABackend of
    mibPortMidi: Result := PortMidiAvailable;
    mibRtMidi: Result := RtMidiAvailable;
    mibJack: Result := False; // Experimental until JACK server lifecycle is tested.
  else
    Result := RtMidiApiAvailable(RtMidiApiForBackend(ABackend));
  end;
end;

function MidiBackendDisplayName(ABackend: TMidiInputBackend): string;
begin
  case ABackend of
    mibPortMidi: Result := 'PortMidi';
    mibRtMidi: Result := 'RtMidi (automatic)';
    mibCoreMidi: Result := 'CoreMIDI';
    mibAlsa: Result := 'ALSA Sequencer';
    mibJack: Result := 'JACK MIDI';
  else
    Result := 'Unknown MIDI backend';
  end;
end;

function MidiBackendFromName(const AName: string): TMidiInputBackend;
begin
  if SameText(AName, 'CoreMIDI') then Exit(mibCoreMidi);
  if SameText(AName, 'ALSA Sequencer') then Exit(mibAlsa);
  if SameText(AName, 'JACK MIDI') then Exit(mibJack);
  if SameText(AName, 'RtMidi') or SameText(AName, 'RtMidi (automatic)') then
    Exit(mibRtMidi);
  Result := mibPortMidi;
end;

end.
