# MIDI backend evaluation

Status: staged migration record for the `midi-transport-rtmidi-evaluation` branch.

## Immediate change: unify MIDI output

The first migration step is to route **Windows MIDI output through the same PortMidi transport layer already used on Linux**. This removes the separate Windows output implementation from the active application path without changing the GUI's send operations.

- New shared unit: `units/untPortMIDI.pas`.
- Windows and Linux output use `untPortMIDI.MidiOutput`.
- Windows input remains on the existing Multimedia implementation for now because the GUI uses its MIDI and SysEx callbacks.
- Linux input remains on the existing PortMidi input wrapper.
- The old Windows `TMidiOutput` implementation remains in `ext_units/midi.pas` as unused legacy code during this step.
- Windows now requires a matching-architecture `portmidi.dll`. Build instructions are in the README and `scripts/build-portmidi-windows.ps1`.

This is an intermediate consolidation, not the final RtMidi decision. Once the shared output path is built and tested on both platforms, compare it against RtMidi using the same diagnostic test corpus. Do not remove legacy input code or switch to RtMidi until the replacement passes.

The GUI continues to depend on a small, consistent output API for enumeration, open/close, short messages and SysEx.

## Why

PSS-Revive currently has two unrelated transports:

- Windows output previously used `ext_units/midi.pas`, using Windows Multimedia MIDI APIs; it now uses `units/untPortMIDI.pas`.
- Linux output previously used `units/untLinuxMIDI.pas`; it now uses the same `units/untPortMIDI.pas`.
- Windows input still uses the legacy Windows Multimedia input code.

The GUI contains conditional compilation and assumes PortMidi-style return codes even when using the Windows wrapper. A unified backend can reduce platform-specific behavior and make transmission/input fixes testable in one place.

RtMidi provides a C++ API and an upstream C interface (`rtmidi_c.h` / `rtmidi_c.cpp`) specifically intended for language bindings. The C interface exposes device enumeration, open/close, raw-message send, input callbacks and queue-based input. This is preferable to writing a custom C++ ABI bridge for Free Pascal. RtMidi supports Windows Multimedia, Linux ALSA and JACK, and macOS CoreMIDI; available APIs are selected at build time.

## Source findings: existing transmission defects

### Linux / PortMidi

File: `units/untLinuxMIDI.pas` (original implementation; corrected common implementation is now `units/untPortMIDI.pas`).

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

## RtMidi integration considerations (next evaluation stage)

- Use upstream `rtmidi_c.h` and `rtmidi_c.cpp`, not a hand-written Pascal-to-C++ class ABI.
- Build the RtMidi library and C wrapper for each target, preferably as a bundled/shared dependency with documented runtime requirements.
- Use one `RtMidiOut` object per open output connection and one `RtMidiIn` object per input connection. RtMidi objects each represent a single connection.
- Use `rtmidi_out_send_message` for both short messages and complete SysEx byte arrays. Pass the exact byte count; do not rely on null termination.
- Read the wrapper's `ok` / `msg` error state immediately after each operation. Each device object should be used from one thread because the C wrapper clears/frees its last error message on calls.
- Use a sufficiently large input queue and preserve complete variable-length SysEx messages. Do not impose the old fixed 72-byte input limit.
- On Linux, ALSA is the default practical backend. JACK should be optional rather than a mandatory dependency.
- On Windows, initially use RtMidi's Windows Multimedia API for compatibility. Evaluate Windows MIDI Services separately once the baseline path works.
- RtMidi sends messages immediately and does not provide PortMidi-style timestamp scheduling. PSS-Revive currently sends immediate librarian/editor messages, so this is not a blocker. If timed MIDI playback is added later, scheduling should be implemented as a separate layer.

## Migration sequence

1. Consolidate output on PortMidi (implemented in this branch).
2. Build and package the official PortMidi runtime for Windows (build script added; runtime packaging still needs validation).
3. Add a diagnostic utility/test that enumerates ports, opens/closes each port, sends short messages and sends concatenated SysEx frames.
4. Test on Linux with ALSA loopback/virtual MIDI and on Windows with a loopback or MIDI monitor before using a physical keyboard.
5. Correct and unify input handling, including callback/thread behavior.
6. Compare the shared PortMidi implementation against RtMidi using the same test corpus.
7. Switch to RtMidi only if it demonstrates a practical reliability or maintenance advantage.
8. Remove legacy backends only in a later, separately reviewed change.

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

- `untPortMIDI` now owns one PortMidi stream per selected device for both input and output.
- Opening a second output no longer overwrites the first stream; closing a port closes only that port's handle.
- Short messages use the requested device's stream.
- SysEx sending validates all frames before sending and splits concatenated messages at each F7. This is required because a PSS-x80 bank dump is five separate F0...F7 messages in one stream, while PortMidi's SysEx send call sends one message at a time.
- Invalid device indices, unopened ports, empty streams and malformed/incomplete SysEx return explicit PortMidi errors.
- `tests/test_portmidi_transport.lpr` exercises nil/empty input, valid single-frame messages, five-frame bank streams, high-bit payload bytes, nested F0 bytes, missing F7 and data preceding F0.
- GitHub Actions compiles and runs the Pascal transport validation on Linux and builds the official x64 PortMidi DLL on Windows.
- These checks verify compilation, frame validation and DLL production; they do not yet verify a Windows Lazarus application build, actual MIDI loopback transmission or a physical keyboard.
