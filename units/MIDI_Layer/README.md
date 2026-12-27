# PSS MIDI Transport (reusable Free Pascal units)

This directory documents the reusable MIDI transport package included in this
repository. The transport units have no dependency on PSS-Revive's voice,
database, editor, or LCL form units. They can be used by Lazarus applications,
plain Free Pascal programs, and other FPC GUI applications.

## Package contents

The reusable MIDI layer lives entirely in `units/MIDI_Layer/`. The Lazarus runtime package is `MidiLayer.lpk`. The source files are grouped by role:


- `MidiBackend`: shared backend identifiers, availability checks, and display-name mapping.
- `MidiProtocol`: provider-independent short-message and SysEx validation.
- `MidiBackendPortMidiAPI`: optional, dynamically loaded PortMidi C API binding.
- `MidiBackendRtMidiAPI`: optional, dynamically loaded RtMidi C API binding.
- `MidiBackendPortMidi`: PortMidi-specific device streams, input/output operations, and low-level helpers.
- `MidiBackendRtMidi`: RtMidi-specific output implementation.
- `MidiInputFrontend`: backend-neutral threaded input, SysEx assembly, and event delivery.
- `MidiDeviceFrontend`: backend-neutral input/output device enumeration. This is the public enumeration frontend; applications should not enumerate by calling either vendor API directly.
- `MidiOutputFrontend`: backend-neutral output facade with a consistent open, send, close, and error API.

The three frontend units (`MidiInputFrontend`, `MidiOutputFrontend`, and `MidiDeviceFrontend`) are peers. They use the shared `TMidiBackend` type from `MidiBackend`, while `MidiProtocol` provides provider-independent message and SysEx validation. The PortMidi and RtMidi implementation units are independent; neither backend depends on the other. Application code should enumerate devices through `TMidiDeviceEnumerator` in `MidiDeviceFrontend`; it should not call vendor API enumeration functions directly. `MidiBackendPortMidiLegacy.pas` is the legacy static-PortMidi compatibility unit and is intentionally excluded from the reusable package.

No PortMidi or RtMidi library is statically linked. Install the runtime library
for the backend you intend to use; the application can check
`PortMidiAvailable`, `RtMidiAvailable`, or `RtMidiApiAvailable` at runtime. The explicit supported RtMidi API choices are CoreMIDI and ALSA Sequencer; the automatic RtMidi option asks RtMidi to select its preferred supported compiled API. JACK remains experimental and is not currently exposed in the UI.


## Device enumeration frontend

Use the same backend-neutral enumerator for either input or output lists. PortMidi's native device ID is available separately because its input worker needs that identifier; RtMidi uses the selected list index.

```pascal
var
  Devices: TMidiDeviceEnumerator;
begin
  Devices := TMidiDeviceEnumerator.Create(mibPortMidi);
  try
    Devices.Refresh;
    // Use Devices.Inputs / Devices.Outputs in the UI.
    // For PortMidi input, pass Devices.PortMidiInputDeviceID(Index)
    // to TMidiInputReader.Create.
  finally
    Devices.Free;
  end;
end;
```

## MIDI input thread and GUI notification

Create `TMidiInputReader` with the selected backend, device index, PortMidi
device ID (use `pmNoDevice` for any RtMidi API), and event handlers. Select
`mibCoreMidi` or `mibAlsa` to force that native API; `mibRtMidi`
retains automatic API selection. `mibJack` is reserved for future testing and
currently reports unavailable. Call
`StartAndWait` to start the worker and wait only for the port-open result.
MIDI reception then continues on a background thread.

The worker **never calls GUI controls**. It copies/assembles incoming data,
places an event in a protected queue, and schedules `DispatchPending` using
Free Pascal's `TThread.Queue`. The queued handler runs on the main thread.
This is not a Windows message API: it is part of the cross-platform FPC thread
runtime and works on Windows, Linux, macOS and BSD.

Example:

```pascal
procedure TMainForm.SysExReceived(const ADeviceIndex: Integer;
  const AStream: TMemoryStream);
begin
  // This handler is dispatched on the main/UI thread.
  // Consume or copy AStream here; it is owned by the transport and is freed
  // immediately after this handler returns.
  Memo1.Lines.Add(Format('Received SysEx: %d bytes', [AStream.Size]));
end;

procedure TMainForm.StartMidiInput;
begin
  FInput := TMidiInputReader.Create(mibPortMidi, 0,
    MidiInput.DeviceID(0), @MidiShortReceived, @SysExReceived, @MidiError);
  if not FInput.StartAndWait then
    raise Exception.Create(FInput.ErrorText);
end;
```

The event signatures are declared in `MidiInputFrontend`:
- `TOnMidiInData`: short MIDI messages.
- `TOnSysExData`: complete SysEx messages.
- `TOnMidiInputError`: asynchronous input errors.

The SysEx stream is **borrowed for the duration of the callback**. Do not free
it or retain the pointer; call `CopyFrom` / `SaveToStream` into an
application-owned stream if it must outlive the callback.

### GUI event-loop requirements

- **Lazarus/LCL:** use the normal LCL application loop. LCL services queued
  thread calls on the main thread.
- **Plain FPC console program:** call `CheckSynchronize` regularly in the
  main loop (the monitor example does this).
- **Other FPC GUI frameworks:** their main loop must service FPC's
  synchronization queue, typically by calling `CheckSynchronize` from a
  main-thread timer/event-loop hook. Never call GUI methods from the MIDI
  callback thread.

The worker can be stopped with `StopAndWait`; stop it before destroying the
form or its event-handler target. Free the reader before unloading the
transport units.

## Output example

For most applications, use `TMidiOutputTransport` from `MidiOutputFrontend`.
It presents the same Boolean-returning send API for both backends:

```pascal
var
  MidiOut: TMidiOutputTransport;
  SysEx: TMemoryStream;
begin
  MidiOut := TMidiOutputTransport.Create(mibPortMidi); // or mibRtMidi
  try
    if MidiOut.Devices.Count = 0 then
      raise Exception.Create('No MIDI output devices');
    if not MidiOut.Open(0) then
      raise Exception.Create(MidiOut.ErrorText);
    if not MidiOut.SendShort($90, 60, 100) then
      raise Exception.Create(MidiOut.ErrorText);
    // SendSysEx accepts one or more concatenated complete F0...F7 frames.
    SysEx := TMemoryStream.Create;
    try
      SysEx.WriteByte($F0);
      SysEx.WriteByte($7D); // educational / non-commercial manufacturer ID
      SysEx.WriteByte($01);
      SysEx.WriteByte($F7);
      if not MidiOut.SendSysEx(SysEx) then
        raise Exception.Create(MidiOut.ErrorText);
    finally
      SysEx.Free;
    end;
  finally
    MidiOut.Free; // closes the selected output port
  end;
end;
```

The lower-level backend classes remain available when an application needs
backend-specific functions. For reference, direct PortMidi output looks like this:

```pascal
var
  OutPort: Integer;
  Err: PmError;
begin
  MidiOutput.Refresh;
  OutPort := 0; // selected item from MidiOutput.Devices
  Err := MidiOutput.Open(OutPort);
  if Err <> pmNoError then
    raise Exception.Create(MidiErrorText(Err));
  try
    Err := MidiOutput.SendShort(OutPort, $90, 60, 100);
    if Err <> pmNoError then
      raise Exception.Create(MidiErrorText(Err));
    // SendSysEx accepts one or more concatenated complete F0...F7 frames.
  finally
    MidiOutput.Close(OutPort);
  end;
end;
```

RtMidi output:

```pascal
var
  OutPort: TRtMidiOutput;
begin
  OutPort := TRtMidiOutput.Create;
  try
    OutPort.Refresh;
    if not OutPort.Open(0) then
      raise Exception.Create(OutPort.ErrorText);
    if not OutPort.SendShort($90, 60, 100) then
      raise Exception.Create(OutPort.ErrorText);
    // SendSysEx accepts complete F0...F7 frames.
  finally
    OutPort.Free;
  end;
end;
```

`MidiOutputFrontend` is the recommended unified facade. It uses PortMidi for
`mibPortMidi` and the selected RtMidi API for `mibRtMidi`, `mibCoreMidi`,
`mibAlsa`. `TRtMidiOutput.Create` also accepts an optional API
identifier (0 = automatic, 1 = CoreMIDI, 2 = ALSA; 3 = JACK is experimental) for lower-level
use.

## Build and dependencies

Open `units/MIDI_Layer/MidiLayer.lpk` in Lazarus and add it as a dependency to the
application package/project. For command-line FPC builds, add the repository's
`units/MIDI_Layer` directory to the unit search path, for example:

```sh
fpc -Fu/path/to/PSS-Revive/units your_app.lpr
```

On Unix, programs using threads should include `cthreads` as the first unit
in the program's `uses` clause. Runtime libraries must match the process
architecture. The Windows build scripts in `../../scripts` produce Win32 and x64 DLLs. Linux
ALSA and macOS CoreMIDI are built against RtMidi's native APIs; see
[the platform matrix](../../docs/MIDI_BACKENDS.md).

## Lifecycle and threading rules

1. Open/close and send operations should be serialized by the application;
   do not call them concurrently on the same output object.
2. Each `TMidiInputReader` owns its input connection and worker lifecycle.
3. RtMidi's native callback copies the exact message bytes and queues them;
   it does not call the RtMidi C wrapper from the callback thread.
4. Stop and free input readers before destroying callback targets or
   terminating the application.
5. Do not unload PortMidi/RtMidi while any transport object is alive.

See [the backend evaluation](../../docs/MIDI_BACKEND_EVALUATION.md) for
implementation details and known platform/hardware test limitations.
