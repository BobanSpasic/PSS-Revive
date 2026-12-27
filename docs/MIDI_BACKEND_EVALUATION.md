# MIDI backend evaluation

Status: implementation record for the `midi-transport-rtmidi-evaluation` branch.

## Immediate change: unify MIDI output

The first migration step is to route **Windows MIDI output through the same PortMidi transport layer already used on Linux**. This removes the separate Windows output implementation from the active application path without changing the GUI's send operations.

- New shared unit: `units/MIDI_Layer/MidiBackendPortMidi.pas`.
- Windows and Linux output use `MidiBackendPortMidi.MidiOutput`.
- Windows and Linux now use the same PortMidi output implementation.
- MIDI input now uses a dedicated PortMidi polling worker or an application-owned RtMidi worker that manages RtMidi's native callback thread. Both deliver complete variable-length messages.
- RtMidi output is implemented through the RtMidi C API as well, so the selected backend applies consistently to input and output.
- Input short-message and SysEx events are queued to the LCL main thread before application callbacks execute. The worker thread never updates GUI controls. The short-message callback is now delivered reliably but remains a no-op in the application, as it was previously; the existing application behavior consumes received PSS SysEx voice dumps.
- PortMidi and RtMidi are dynamically loaded optional libraries. The application offers only the backends whose shared libraries and required API symbols are available.
- The old Windows Multimedia MIDI implementation remains in the repository as unused legacy code.
- Windows can enable either or both backends by placing matching-architecture `portmidi.dll` and/or `rtmidi.dll` beside the executable. Build scripts are `scripts/build-portmidi-windows.ps1` and `scripts/build-rtmidi-windows.ps1`.

Both backends are selectable now. Keep them available until actual MIDI loopback and hardware tests establish which backend is more reliable on each supported platform.

The GUI continues to depend on a small, consistent output API for enumeration, open/close, short messages and SysEx.

## Why

PSS-Revive currently has two unrelated transports:

- Windows output previously used `ext_units/midi.pas`, using Windows Multimedia MIDI APIs; it now uses `units/MIDI_Layer/MidiBackendPortMidi.pas`.
- Linux output previously used `units/MIDI_Layer/MidiBackendPortMidiLegacy.pas`; it now uses the same `units/MIDI_Layer/MidiBackendPortMidi.pas`.
- Windows Multimedia input and output code is no longer in the active application path.

The GUI contains conditional compilation and assumes PortMidi-style return codes even when using the Windows wrapper. A unified backend can reduce platform-specific behavior and make transmission/input fixes testable in one place.

RtMidi provides a C++ API and an upstream C interface (`rtmidi_c.h` / `rtmidi_c.cpp`) specifically intended for language bindings. The C interface exposes device enumeration, open/close, raw-message send and input callbacks. This is preferable to writing a custom C++ ABI bridge for Free Pascal. RtMidi supports Windows Multimedia, Linux ALSA and JACK, and macOS CoreMIDI; available APIs are selected at build time.

## Source findings: existing transmission defects

### Linux / PortMidi

File: `units/MIDI_Layer/MidiBackendPortMidiLegacy.pas` (original implementation; corrected common implementation is now `units/MIDI_Layer/MidiBackendPortMidi.pas`).

1. `TMidiOutput` has one shared `stream` field, even though each device's stream is also stored in `FDevices.Objects[]`.
2. `Open` writes the new stream into the shared field. Opening another output overwrites the first stream reference.
3. `Close` can close the shared stream and then close the same handle again through `FDevices.Objects[aDeviceIndex]`.
4. `PutShort` uses the shared stream rather than the selected device's stored handle.
5. `SendSysEx` has no defined error result when the requested device is not open; it also indexes the device list without validating the index.
6. The device list is a snapshot taken when the singleton is constructed. It is not refreshed after MIDI devices are connected/disconnected.
7. `IsOpen` asks PortMidi about a raw device index and dereferences the result without checking for nil. The stored open handle is a more reliable source for this class.

These are code-level defects independent of which MIDI library is ultimately selected.

### Windows / Multimedia MIDI

File: `ext_units/midi.pas`, `TMidiOutput.SendSysEx`.

The method calls `midiOutPrepareHeader`, then `midiOutLongMsg`, then immediately calls `midiOutUnprepareHeader`. Windows documents that the application must wait until the driver has finished with the buffer before unpreparing it. If the transmission is asynchronous, immediate unprepare can return `MIDIERR_STILLPLAYING`; worse, the local `MIDIHDR` and the caller's stream can go out of scope while the driver still owns the buffer. The code also overwrites the result after each call, so it returns the unprepare result rather than preserving the initial send result.

This is a strong candidate for Windows SysEx transmission failures and must be fixed even if the project temporarily retains the native backend.

## RtMidi integration

- Use upstream `rtmidi_c.h` and `rtmidi_c.cpp`, not a hand-written Pascal-to-C++ class ABI.
- Build the RtMidi library and C wrapper for each target, preferably as a bundled/shared dependency with documented runtime requirements.
- Use one `RtMidiOut` object per open output connection and one `RtMidiIn` object per input connection. RtMidi objects each represent a single connection.
- Use `rtmidi_out_send_message` for both short messages and complete SysEx byte arrays. Pass the exact byte count; do not rely on null termination.
- Read the wrapper's `ok` / `msg` error state immediately after each operation. Each device object should be used from one thread because the C wrapper clears/frees its last error message on calls.
- Use RtMidi's callback API to preserve complete variable-length SysEx messages without a fixed receive buffer. Do not impose the old fixed 72-byte input limit.
- On Linux, ALSA is the default practical backend. JACK should be optional rather than a mandatory dependency.
- On Windows, initially use RtMidi's Windows Multimedia API for compatibility. Evaluate Windows MIDI Services separately once the baseline path works.
- RtMidi sends messages immediately and does not provide PortMidi-style timestamp scheduling. PSS-Revive currently sends immediate librarian/editor messages, so this is not a blocker. If timed MIDI playback is added later, scheduling should be implemented as a separate layer.

## Migration sequence

1. Unify Windows and Linux output on PortMidi (implemented).
2. Add dynamically loaded PortMidi and RtMidi APIs so missing optional libraries do not prevent startup (implemented).
3. Add threaded PortMidi and RtMidi input, including full SysEx collection and main-thread event delivery (implemented).
4. Add RtMidi output and a Settings selector applying the chosen backend to input and output (implemented).
5. Add a port refresh action for device hotplug/reconnect (implemented).
6. Build and package both Windows runtime DLLs with reproducible scripts and CI artifacts (implemented).
7. Add hardware/loopback diagnostics and test real short-message and SysEx traffic on each platform (next).
8. Review macOS and BSD runtime library naming and test on those operating systems (next).

## Required transmission tests

- No output devices present.
- Device connected after application start; refresh list and discover it.
- Invalid and stale device index.
- Open one output, send short messages, close once.
- Open two outputs simultaneously; verify each sends to the intended destination.
- Send a short SysEx frame and a larger SysEx frame.
- Send consecutive SysEx messages without truncation, interleaving or stale bytes.
- Close while idle and while a send is pending.
- Unplug/replug device and verify useful error handling.
- Confirm exact transmitted bytes with a loopback or MIDI monitor, including F0 and F7.
- Ensure the UI remains responsive during bulk transmission.

## References

- RtMidi upstream: https://github.com/thestk/rtmidi
- RtMidi tutorial/API: https://caml.music.mcgill.ca/~gary/rtmidi/
- RtMidi C interface: https://github.com/thestk/rtmidi/blob/master/rtmidi_c.h
- PortMidi device API: https://portmidi.github.io/portmidi_docs/group__grp__device.html
- Windows `midiOutLongMsg`: https://learn.microsoft.com/en-us/windows/win32/api/mmeapi/nf-mmeapi-midioutlongmsg
- Windows `midiOutUnprepareHeader`: https://learn.microsoft.com/en-us/windows/win32/api/mmeapi/nf-mmeapi-midioutunprepareheader


## Current branch implementation notes

- `MidiBackendPortMidi` owns one PortMidi stream per selected output device. Each PortMidi input reader owns its own stream in its worker thread.
- Opening a second output no longer overwrites the first stream; closing a port closes only that port's handle.
- Short messages use the requested device's stream.
- SysEx sending validates all frames before sending and splits concatenated messages at each F7. This is required because a PSS-x80 bank dump is five separate F0...F7 messages in one stream, while PortMidi's SysEx send call sends one message at a time.
- Invalid device indices, unopened ports, empty streams and malformed/incomplete SysEx return explicit PortMidi errors.
- `tests/test_portmidi_transport.lpr` exercises nil/empty input, valid single-frame messages, five-frame bank streams, high-bit payload bytes, nested F0 bytes, missing F7 and data preceding F0.
- GitHub Actions compiles and runs the Pascal transport tests on Linux against distro RtMidi 6.0 and a separately built RtMidi 6.1, and builds both official x64 runtime DLLs on Windows.
- These checks verify compilation, frame validation and DLL production; they do not yet verify a Windows Lazarus application build, actual MIDI loopback transmission or a physical keyboard.


## Threaded input and selectable backends

### PortMidi input

- The input worker opens its own PortMidi stream and polls it without blocking the GUI.
- Each `PmEvent` is decoded as four packed bytes. SysEx bytes are accumulated across events until F7; realtime bytes may be delivered separately while a SysEx frame is in progress.
- Completed SysEx frames are delivered as owned `TMemoryStream` objects. The queued event owns and frees the stream after the main-thread callback returns.
- The worker closes its own stream when stopped, avoiding concurrent read/close calls from different threads.

### RtMidi input

- Uses the upstream RtMidi C API callback. RtMidi delivers each complete MIDI message on its native input thread, including the exact message length.
- No fixed receive buffer is used, so large SysEx messages are copied at their actual size before the callback returns.
- The application-owned worker thread creates, opens, cancels and frees the RtMidi wrapper. The RtMidi callback thread only copies the supplied message and places it on the application's thread-safe event queue; it never calls the C API wrapper.
- Supports the C wrapper layouts used by RtMidi 6.0 and 6.1+ and checks the compiled platform APIs before offering the backend.

### RtMidi output

- Uses `rtmidi_out_send_message` with exact byte lengths.
- Concatenated bank streams are validated and split at each F7, just as in the PortMidi output path.
- RtMidi sends short messages immediately; the application does not currently use timestamp scheduling.

### Runtime availability

- PortMidi is loaded dynamically from `portmidi.dll`, `libportmidi.so` or `libportmidi.dylib` (plus versioned Linux SONAMEs).
- RtMidi is loaded dynamically from `rtmidi.dll`, `librtmidi.so` / versioned SONAMEs or `librtmidi.dylib`.
- The Settings selector lists only successfully loaded backends.
- On Windows, the CI workflow builds both x64 DLLs and publishes them as separate artifacts. Install either or both beside the executable.
- On Linux/macOS/BSD, install the desired system library and make it visible through the platform dynamic-loader search path.

### Verification status

The Linux CI job compiles the transport and threaded-input units, tests invalid-device startup/shutdown, exercises RtMidi output enumeration, and validates SysEx framing. It tests both RtMidi 6.0 (system package) and 6.1 (built from source). The Windows CI job builds the PortMidi and RtMidi x64 DLLs.

These are build/runtime-loader checks, not proof of real MIDI traffic. No MIDI loopback device or physical PSS keyboard has yet been used in CI. Input open/close, actual short messages, large SysEx reception, reconnect behavior and GUI responsiveness still need loopback and hardware verification.


## Standalone MIDI input monitor

A console diagnostic program is available at `tests/midi_monitor.lpr`. It uses the same threaded input reader as the application, but reports incoming traffic directly to the terminal. This allows MIDI input to be checked without loading the Lazarus GUI or invoking the PSS voice-dump parser.

Compile it from the repository root:

```sh
mkdir -p build/midi-monitor
fpc -Fu./units -Fu./ext_units -FU./build/midi-monitor -FE./build/midi-monitor tests/midi_monitor.lpr
```

List available input ports:

```sh
./build/midi-monitor/midi_monitor --list
```

Monitor a selected input for 30 seconds (device indices are the indices shown by `--list`):

```sh
./build/midi-monitor/midi_monitor --backend portmidi --device 0
./build/midi-monitor/midi_monitor --backend rtmidi --device 0 --seconds 60
```

Use `--seconds 0` to monitor until interrupted. Short MIDI messages are printed as hexadecimal bytes. SysEx messages are reported with their full byte length and the first 32 bytes; the diagnostic intentionally avoids dumping potentially huge messages in full. The monitor does not transmit data or modify the synthesizer.

The CI pipeline compiles the monitor and runs its help path, but does not attempt to open a physical MIDI port. Real device, loopback, large-SysEx and reconnect tests remain manual verification tasks.
