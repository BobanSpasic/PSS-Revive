unit MidiBackendPortMidiAPI;

{$mode objfpc}{$H+}
{$packrecords c}

interface

uses Dynlibs, CTypes, SysUtils;

type
  TPmError = CInt;
  TPmDeviceID = CInt;
  TPmTimestamp = CInt32;
  TPmMessage = CInt32;
  TPortMidiStream = Pointer;
  PPortMidiStream = ^TPortMidiStream;
  TPmEvent = record
    message_: TPmMessage;
    timestamp: TPmTimestamp;
  end;
  PPmEvent = ^TPmEvent;
  TPmDeviceInfo = record
    structVersion: CInt;
    interf: PChar;
    name: PChar;
    input: CInt;
    output: CInt;
    opened: CInt;
  end;
  PPMDeviceInfo = ^TPmDeviceInfo;

const
  pmNoDevice = -1;
  pmNoError = 0;
  pmGotData = 1;
  pmHostError = -10000;
  pmInvalidDeviceId = -9999;
  pmInsufficientMemory = -9998;
  pmBufferTooSmall = -9997;
  pmBufferOverflow = -9996;
  pmBadPtr = -9995;
  pmBadData = -9994;
  pmInternalError = -9993;
  pmBufferMaxSize = -9992;

type
  TPmInitialize = function: TPmError; cdecl;
  TPmTerminate = function: TPmError; cdecl;
  TPmCountDevices = function: CInt; cdecl;
  TPmGetDeviceInfo = function(id: TPmDeviceID): PPMDeviceInfo; cdecl;
  TPmOpenInput = function(stream: PPortMidiStream; inputDevice: TPmDeviceID;
    inputDriverInfo: Pointer; bufferSize: CInt32; timeProc: Pointer;
    timeInfo: Pointer): TPmError; cdecl;
  TPmOpenOutput = function(stream: PPortMidiStream; outputDevice: TPmDeviceID;
    outputDriverInfo: Pointer; bufferSize: CInt32; timeProc: Pointer;
    timeInfo: Pointer; latency: CInt32): TPmError; cdecl;
  TPmClose = function(stream: TPortMidiStream): TPmError; cdecl;
  TPmPoll = function(stream: TPortMidiStream): TPmError; cdecl;
  TPmRead = function(stream: TPortMidiStream; buffer: PPmEvent;
    length: CInt32): CInt; cdecl;
  TPmWriteShort = function(stream: TPortMidiStream; when: TPmTimestamp;
    msg: CInt32): TPmError; cdecl;
  TPmWriteSysEx = function(stream: TPortMidiStream; when: TPmTimestamp;
    msg: PChar): TPmError; cdecl;
  TPmGetErrorText = function(errnum: TPmError): PChar; cdecl;

var
  Pm_Initialize: TPmInitialize = nil;
  Pm_Terminate: TPmTerminate = nil;
  Pm_CountDevices: TPmCountDevices = nil;
  Pm_GetDeviceInfo: TPmGetDeviceInfo = nil;
  Pm_OpenInput: TPmOpenInput = nil;
  Pm_OpenOutput: TPmOpenOutput = nil;
  Pm_Close: TPmClose = nil;
  Pm_Poll: TPmPoll = nil;
  Pm_Read: TPmRead = nil;
  Pm_WriteShort: TPmWriteShort = nil;
  Pm_WriteSysEx: TPmWriteSysEx = nil;
  Pm_GetErrorText: TPmGetErrorText = nil;

function PortMidiAvailable: Boolean;
function PortMidiErrorText(AError: TPmError): string;
function PortMidiMessage(AStatus, AData1, AData2: CInt): CInt32;
function InitializePortMidi: TPmError;
procedure TerminatePortMidi;

implementation

var
  PortMidiHandle: TLibHandle = dynlibs.NilHandle;
  PortMidiInitialized: Boolean = False;

function Resolve(const AName: PChar): Pointer;
begin
  Result := GetProcedureAddress(PortMidiHandle, AName);
end;

function LoadPortMidi: Boolean;
var
  Names: array[0..7] of string;
  I: Integer;
begin
  Result := False;
  {$IFDEF WINDOWS}
  Names[0] := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'portmidi.dll';
  Names[1] := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'libportmidi.dll';
  Names[2] := 'portmidi.dll'; Names[3] := 'libportmidi.dll';
  {$ELSE}
    {$IFDEF DARWIN}
    Names[0] := 'libportmidi.dylib';
    Names[1] := '/opt/homebrew/lib/libportmidi.dylib';
    Names[2] := '/usr/local/lib/libportmidi.dylib';
    Names[3] := 'portmidi';
    {$ELSE}
    Names[0] := 'libportmidi.so';
    Names[1] := '/usr/local/lib/libportmidi.so';
    Names[2] := 'libportmidi.so.2';
    Names[3] := 'libportmidi.so.0';
    Names[4] := 'portmidi';
    {$ENDIF}
  {$ENDIF}
  for I := Low(Names) to High(Names) do
    if Names[I] <> '' then
    begin
      PortMidiHandle := LoadLibrary(Names[I]);
      if PortMidiHandle <> dynlibs.NilHandle then Break;
    end;
  if PortMidiHandle = dynlibs.NilHandle then Exit;

  Pointer(Pm_Initialize) := Resolve('Pm_Initialize');
  Pointer(Pm_Terminate) := Resolve('Pm_Terminate');
  Pointer(Pm_CountDevices) := Resolve('Pm_CountDevices');
  Pointer(Pm_GetDeviceInfo) := Resolve('Pm_GetDeviceInfo');
  Pointer(Pm_OpenInput) := Resolve('Pm_OpenInput');
  Pointer(Pm_OpenOutput) := Resolve('Pm_OpenOutput');
  Pointer(Pm_Close) := Resolve('Pm_Close');
  Pointer(Pm_Poll) := Resolve('Pm_Poll');
  Pointer(Pm_Read) := Resolve('Pm_Read');
  Pointer(Pm_WriteShort) := Resolve('Pm_WriteShort');
  Pointer(Pm_WriteSysEx) := Resolve('Pm_WriteSysEx');
  Pointer(Pm_GetErrorText) := Resolve('Pm_GetErrorText');

  Result := Assigned(Pm_Initialize) and Assigned(Pm_Terminate) and
    Assigned(Pm_CountDevices) and Assigned(Pm_GetDeviceInfo) and
    Assigned(Pm_OpenInput) and Assigned(Pm_OpenOutput) and
    Assigned(Pm_Close) and Assigned(Pm_Poll) and Assigned(Pm_Read) and
    Assigned(Pm_WriteShort) and Assigned(Pm_WriteSysEx) and
    Assigned(Pm_GetErrorText);
  if not Result then
  begin
    UnloadLibrary(PortMidiHandle);
    PortMidiHandle := dynlibs.NilHandle;
    Pm_Initialize := nil; Pm_Terminate := nil;
    Pm_CountDevices := nil; Pm_GetDeviceInfo := nil;
    Pm_OpenInput := nil; Pm_OpenOutput := nil;
    Pm_Close := nil; Pm_Poll := nil; Pm_Read := nil;
    Pm_WriteShort := nil; Pm_WriteSysEx := nil;
    Pm_GetErrorText := nil;
  end;
end;

function PortMidiAvailable: Boolean;
begin
  Result := PortMidiInitialized;
end;

function InitializePortMidi: TPmError;
begin
  if PortMidiHandle = dynlibs.NilHandle then Exit(pmHostError);
  if PortMidiInitialized then Exit(pmNoError);
  Result := Pm_Initialize();
  PortMidiInitialized := Result = pmNoError;
end;

procedure TerminatePortMidi;
begin
  if PortMidiInitialized then
  begin
    Pm_Terminate();
    PortMidiInitialized := False;
  end;
end;

function PortMidiErrorText(AError: TPmError): string;
var
  P: PChar;
begin
  if Assigned(Pm_GetErrorText) then
  begin
    P := Pm_GetErrorText(AError);
    if P <> nil then Exit(StrPas(P));
  end;
  Result := 'PortMidi unavailable or error ' + IntToStr(AError);
end;

function PortMidiMessage(AStatus, AData1, AData2: CInt): CInt32;
begin
  Result := (AStatus and $FF) or ((AData1 and $FF) shl 8) or
    ((AData2 and $FF) shl 16);
end;

initialization
  if LoadPortMidi then InitializePortMidi;

finalization
  TerminatePortMidi;
  if PortMidiHandle <> dynlibs.NilHandle then UnloadLibrary(PortMidiHandle);

end.
