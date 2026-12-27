unit untRtMidiAPI;

{$mode objfpc}{$H+}
{$packrecords c}

interface

uses Dynlibs, SysUtils;

type
  PRtMidiWrapper = ^TRtMidiWrapper;
  TRtMidiWrapper = record
    Ptr: Pointer;
  end;
  PRtMidiWrapper6 = ^TRtMidiWrapper6;
  TRtMidiWrapper6 = record
    Ptr: Pointer;
    Data: Pointer;
    Ok: Boolean;
    Msg: PChar;
  end;
  PRtMidiWrapper61 = ^TRtMidiWrapper61;
  TRtMidiWrapper61 = record
    Ptr: Pointer;
    CallbackProxy: Pointer;
    ErrorCallbackProxy: Pointer;
    Ok: Boolean;
    Msg: PChar;
  end;
  TRtMidiHandle = PRtMidiWrapper;

  TRtMidiCreateDefault = function: TRtMidiHandle; cdecl;
  TRtMidiCreateInput = function(Api: LongInt; ClientName: PChar; QueueSizeLimit: Cardinal): TRtMidiHandle; cdecl;
  TRtMidiCreateOutput = function(Api: LongInt; ClientName: PChar): TRtMidiHandle; cdecl;
  TRtMidiFree = procedure(Device: TRtMidiHandle); cdecl;
  TRtMidiPortCount = function(Device: TRtMidiHandle): Cardinal; cdecl;
  TRtMidiPortName = function(Device: TRtMidiHandle; PortNumber: Cardinal;
    Buffer: PChar; BufferLength: PLongInt): LongInt; cdecl;
  TRtMidiOpenPort = procedure(Device: TRtMidiHandle; PortNumber: Cardinal;
    PortName: PChar); cdecl;
  TRtMidiClosePort = procedure(Device: TRtMidiHandle); cdecl;
  TRtMidiIgnoreTypes = procedure(Device: TRtMidiHandle; MidiSysEx,
    MidiTime, MidiSense: Boolean); cdecl;
  TRtMidiGetMessage = function(Device: TRtMidiHandle; MessageData: PByte;
    MessageSize: PSizeUInt): Double; cdecl;
  TRtMidiCCallback = procedure(TimeStamp: Double; MessageData: PByte;
    MessageSize: SizeUInt; UserData: Pointer); cdecl;
  TRtMidiSetCallback = procedure(Device: TRtMidiHandle;
    Callback: TRtMidiCCallback; UserData: Pointer); cdecl;
  TRtMidiCancelCallback = procedure(Device: TRtMidiHandle); cdecl;
  TRtMidiSendMessage = function(Device: TRtMidiHandle; MessageData: PByte;
    MessageLength: LongInt): LongInt; cdecl;
  TRtMidiGetCompiledApi = function(Apis: PLongInt; ApiCount: Cardinal): LongInt; cdecl;
  TRtMidiGetVersion = function: PChar; cdecl;

var
  rtmidi_in_create_default: TRtMidiCreateDefault = nil;
  rtmidi_in_create: TRtMidiCreateInput = nil;
  rtmidi_out_create: TRtMidiCreateOutput = nil;
  rtmidi_in_free: TRtMidiFree = nil;
  rtmidi_in_get_port_count: TRtMidiPortCount = nil;
  rtmidi_in_get_port_name: TRtMidiPortName = nil;
  rtmidi_open_port: TRtMidiOpenPort = nil;
  rtmidi_close_port: TRtMidiClosePort = nil;
  rtmidi_in_ignore_types: TRtMidiIgnoreTypes = nil;
  rtmidi_in_get_message: TRtMidiGetMessage = nil;
  rtmidi_in_set_callback: TRtMidiSetCallback = nil;
  rtmidi_in_cancel_callback: TRtMidiCancelCallback = nil;
  rtmidi_out_create_default: TRtMidiCreateDefault = nil;
  rtmidi_out_free: TRtMidiFree = nil;
  rtmidi_out_get_port_count: TRtMidiPortCount = nil;
  rtmidi_out_get_port_name: TRtMidiPortName = nil;
  rtmidi_out_send_message: TRtMidiSendMessage = nil;
  rtmidi_get_compiled_api: TRtMidiGetCompiledApi = nil;
  rtmidi_get_version: TRtMidiGetVersion = nil;

function RtMidiAvailable: Boolean;
function RtMidiApiAvailable(Api: LongInt): Boolean;
function RtMidiCreateInputForApi(Api: LongInt): TRtMidiHandle;
function RtMidiCreateOutputForApi(Api: LongInt): TRtMidiHandle;
function RtMidiDeviceOK(Device: TRtMidiHandle): Boolean;
function RtMidiVersion: string;
function RtMidiErrorText(Device: TRtMidiHandle): string;
function RtMidiPortName(Device: TRtMidiHandle; PortNumber: Cardinal): string;
function RtMidiCheck(Device: TRtMidiHandle; const Operation: string): Boolean;

implementation

var
  RtMidiLibrary: TLibHandle = dynlibs.NilHandle;
  RtMidiUsesWrapper61: Boolean = False;
  RtMidiVersionText: string = '';

function Resolve(const AName: PChar): Pointer;
begin
  Result := GetProcedureAddress(RtMidiLibrary, AName);
end;

function IsRtMidi61OrNewer(const AVersion: string): Boolean;
var
  P1, P2, Major, Minor: Integer;
  MinorText: string;
begin
  P1 := Pos('.', AVersion);
  if P1 = 0 then Exit(False);
  P2 := Pos('.', Copy(AVersion, P1 + 1, MaxInt));
  if P2 > 0 then
    MinorText := Copy(AVersion, P1 + 1, P2 - 1)
  else
    MinorText := Copy(AVersion, P1 + 1, MaxInt);
  Major := StrToIntDef(Copy(AVersion, 1, P1 - 1), 0);
  Minor := StrToIntDef(MinorText, 0);
  Result := (Major > 6) or ((Major = 6) and (Minor >= 1));
end;

function LoadRtMidi: Boolean;
var
  Names: array[0..9] of string;
  I: Integer;
begin
  Result := False;
  {$IFDEF WINDOWS}
  Names[0] := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'rtmidi.dll';
  Names[1] := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'librtmidi.dll';
  Names[2] := 'rtmidi.dll'; Names[3] := 'librtmidi.dll';
  {$ELSE}
    {$IFDEF DARWIN}
    Names[0] := 'librtmidi.dylib';
    Names[1] := '/opt/homebrew/lib/librtmidi.dylib';
    Names[2] := '/usr/local/lib/librtmidi.dylib';
    Names[3] := 'librtmidi.8.dylib';
    Names[4] := '/opt/homebrew/lib/librtmidi.8.dylib';
    Names[5] := '/usr/local/lib/librtmidi.8.dylib';
    Names[6] := 'rtmidi';
    {$ELSE}
    Names[0] := 'librtmidi.so';
    Names[1] := '/usr/local/lib/librtmidi.so';
    Names[2] := 'librtmidi.so.8';
    Names[3] := 'librtmidi.so.7';
    Names[4] := 'librtmidi.so.6';
    Names[5] := '/usr/local/lib/librtmidi.so.7';
    Names[6] := 'rtmidi';
    {$ENDIF}
  {$ENDIF}
  for I := Low(Names) to High(Names) do
    if Names[I] <> '' then
    begin
      RtMidiLibrary := LoadLibrary(Names[I]);
      if RtMidiLibrary <> dynlibs.NilHandle then Break;
    end;
  if RtMidiLibrary = dynlibs.NilHandle then Exit;

  Pointer(rtmidi_in_create_default) := Resolve('rtmidi_in_create_default');
  Pointer(rtmidi_in_create) := Resolve('rtmidi_in_create');
  Pointer(rtmidi_out_create) := Resolve('rtmidi_out_create');
  Pointer(rtmidi_in_free) := Resolve('rtmidi_in_free');
  Pointer(rtmidi_in_get_port_count) := Resolve('rtmidi_get_port_count');
  Pointer(rtmidi_in_get_port_name) := Resolve('rtmidi_get_port_name');
  Pointer(rtmidi_open_port) := Resolve('rtmidi_open_port');
  Pointer(rtmidi_close_port) := Resolve('rtmidi_close_port');
  Pointer(rtmidi_in_ignore_types) := Resolve('rtmidi_in_ignore_types');
  Pointer(rtmidi_in_get_message) := Resolve('rtmidi_in_get_message');
  Pointer(rtmidi_in_set_callback) := Resolve('rtmidi_in_set_callback');
  Pointer(rtmidi_in_cancel_callback) := Resolve('rtmidi_in_cancel_callback');
  Pointer(rtmidi_out_create_default) := Resolve('rtmidi_out_create_default');
  Pointer(rtmidi_out_free) := Resolve('rtmidi_out_free');
  Pointer(rtmidi_out_get_port_count) := Resolve('rtmidi_get_port_count');
  Pointer(rtmidi_out_get_port_name) := Resolve('rtmidi_get_port_name');
  Pointer(rtmidi_out_send_message) := Resolve('rtmidi_out_send_message');
  Pointer(rtmidi_get_compiled_api) := Resolve('rtmidi_get_compiled_api');
  Pointer(rtmidi_get_version) := Resolve('rtmidi_get_version');

  Result := Assigned(rtmidi_in_create_default) and Assigned(rtmidi_in_create) and
    Assigned(rtmidi_out_create) and Assigned(rtmidi_in_free) and
    Assigned(rtmidi_in_get_port_count) and Assigned(rtmidi_in_get_port_name) and
    Assigned(rtmidi_open_port) and Assigned(rtmidi_close_port) and
    Assigned(rtmidi_in_ignore_types) and Assigned(rtmidi_in_get_message) and
    Assigned(rtmidi_in_set_callback) and Assigned(rtmidi_in_cancel_callback) and
    Assigned(rtmidi_out_create_default) and Assigned(rtmidi_out_free) and
    Assigned(rtmidi_out_get_port_count) and Assigned(rtmidi_out_get_port_name) and
    Assigned(rtmidi_out_send_message) and Assigned(rtmidi_get_compiled_api) and
    Assigned(rtmidi_get_version);
  if not Result then
  begin
    UnloadLibrary(RtMidiLibrary);
    RtMidiLibrary := dynlibs.NilHandle;
    rtmidi_in_create_default := nil; rtmidi_in_create := nil;
    rtmidi_out_create := nil; rtmidi_in_free := nil;
    rtmidi_in_get_port_count := nil; rtmidi_in_get_port_name := nil;
    rtmidi_open_port := nil; rtmidi_close_port := nil;
    rtmidi_in_ignore_types := nil; rtmidi_in_get_message := nil;
    rtmidi_in_set_callback := nil; rtmidi_in_cancel_callback := nil;
    rtmidi_out_create_default := nil; rtmidi_out_free := nil;
    rtmidi_out_get_port_count := nil; rtmidi_out_get_port_name := nil;
    rtmidi_out_send_message := nil; rtmidi_get_compiled_api := nil;
    rtmidi_get_version := nil;
  end
  else
  begin
    RtMidiVersionText := StrPas(rtmidi_get_version());
    RtMidiUsesWrapper61 := IsRtMidi61OrNewer(RtMidiVersionText);
  end;
end;

function RtMidiVersion: string;
begin
  Result := RtMidiVersionText;
end;

function RtMidiDeviceOK(Device: TRtMidiHandle): Boolean;
begin
  if Device = nil then Exit(False);
  if RtMidiUsesWrapper61 then
    Result := PRtMidiWrapper61(Device)^.Ok
  else
    Result := PRtMidiWrapper6(Device)^.Ok;
end;

function RtMidiApiAvailable(Api: LongInt): Boolean;
var
  Count, I: LongInt;
  Apis: array of LongInt;
begin
  Result := False;
  if RtMidiLibrary = dynlibs.NilHandle then Exit;
  Count := rtmidi_get_compiled_api(nil, 0);
  if Count <= 0 then Exit;
  SetLength(Apis, Count);
  Count := rtmidi_get_compiled_api(@Apis[0], Length(Apis));
  if Count <= 0 then Exit;
  for I := 0 to Count - 1 do
    if Apis[I] = Api then Exit(True);
end;

function RtMidiAvailable: Boolean;
begin
  Result := RtMidiApiAvailable(1) or RtMidiApiAvailable(2) or
    RtMidiApiAvailable(3) or RtMidiApiAvailable(4);
end;

function RtMidiCreateInputForApi(Api: LongInt): TRtMidiHandle;
begin
  if Api = 0 then
    Result := rtmidi_in_create_default()
  else
    Result := rtmidi_in_create(Api, 'PSS-Revive', 1024);
end;

function RtMidiCreateOutputForApi(Api: LongInt): TRtMidiHandle;
begin
  if Api = 0 then
    Result := rtmidi_out_create_default()
  else
    Result := rtmidi_out_create(Api, 'PSS-Revive');
end;

function RtMidiErrorText(Device: TRtMidiHandle): string;
begin
  if Device = nil then
    Result := 'RtMidi did not return a device handle'
  else if not RtMidiDeviceOK(Device) then
    // The RtMidi C wrapper's message pointer is not guaranteed to outlive
    // the caught C++ exception. Do not dereference it after the call returns.
    Result := 'RtMidi backend initialization or operation failed'
  else
    Result := '';
end;

function RtMidiCheck(Device: TRtMidiHandle; const Operation: string): Boolean;
begin
  Result := (Device <> nil) and (RtMidiDeviceOK(Device)) and (Device^.Ptr <> nil);
  if not Result and (Device <> nil) and (not RtMidiDeviceOK(Device)) then
    raise Exception.Create(Operation + ': ' + RtMidiErrorText(Device));
  if not Result then
    raise Exception.Create(Operation + ': RtMidi device could not be created');
end;

function RtMidiPortName(Device: TRtMidiHandle; PortNumber: Cardinal): string;
var
  N: LongInt;
  Buffer: array of Char;
begin
  N := 0;
  rtmidi_in_get_port_name(Device, PortNumber, nil, @N);
  if (not RtMidiDeviceOK(Device)) or (N <= 0) then
    raise Exception.Create('Could not query RtMidi port name: ' + RtMidiErrorText(Device));
  SetLength(Buffer, N + 1);
  rtmidi_in_get_port_name(Device, PortNumber, @Buffer[0], @N);
  if not RtMidiDeviceOK(Device) then
    raise Exception.Create('Could not read RtMidi port name: ' + RtMidiErrorText(Device));
  Result := StrPas(@Buffer[0]);
end;

initialization
  LoadRtMidi;

finalization
  if RtMidiLibrary <> dynlibs.NilHandle then UnloadLibrary(RtMidiLibrary);

end.
