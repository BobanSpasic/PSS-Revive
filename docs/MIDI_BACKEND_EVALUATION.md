# MIDI backend evaluation

Status: decision record for the `midi-transport-rtmidi-evaluation` branch.

## Decision

Adopt **RtMidi as the preferred cross-platform MIDI backend**, behind a small Pascal-facing transport interface. Keep the existing Windows Multimedia and Linux PortMidi implementations available temporarily as reference/fallback backends until RtMidi passes the same device, short-message and SysEx tests on supported platforms.

Do not rewrite the GUI around RtMidi. The GUI should depend on a backend-neutral API for enumeration, open/close, short messages, SysEx and input callbacks.

## Why

PSS-Revive currently has two unrelated transports:

- Windows: `ext_units/midi.pas`, using Windows Multimedia MIDI APIs.
- Unix/Linux: `units/untLinuxMIDI.pas`, using PortMidi.

The GUI contains conditional compilation and assumes PortMidi-style return codes even when using the Windows wrapper. A unified backend can reduce platform-specific behavior and make transmission/input fixes testable in one place.

RtMidi provides a C++ API and an upstream C interface (`rtmidi_c.h` / `rtmidi_c.cpp`) specifically intended for language bindings. The C interface exposes device enumeration, open/close, raw-message send, input callbacks and queue-based input. This is preferable to writing a custom C++ ABI bridge for Free Pascal. RtMidi supports Windows Multimedia, Linux ALSA and JACK, and macOS CoreMIDI; available APIs are selected at build time.

## Source findings: existing transmission defects

### Linux / PortMidi

File: `units/untLinuxMIDI.pas`.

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

## RtMidi integration considerations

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

1. Add a backend-neutral Pascal interface and preserve the current GUI behavior.
2. Add an RtMidi C binding unit with explicit handle ownership, bounds checks and useful error text.
3. Add a diagnostic utility/test that enumerates ports, opens/closes each port, sends short messages and sends a known SysEx frame.
4. Test on Linux with ALSA loopback/virtual MIDI and on Windows with a loopback or MIDI monitor before using a physical keyboard.
5. Run the same tests against the legacy backends to establish a baseline.
6. Switch the GUI default to RtMidi only after both platform paths pass.
7. Remove legacy backends only in a later, separately reviewed change.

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
