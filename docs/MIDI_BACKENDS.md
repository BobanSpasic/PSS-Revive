# MIDI backend architecture and platform support

## Design

PSS-Revive exposes one backend-neutral MIDI transport to the editor and MIDI monitor. The transport owns message validation, SysEx framing, device selection, error reporting, and input-event delivery. Platform APIs are selected behind that interface; the application should not need platform-specific code.

The current native API integrations use the RtMidi C interface with an explicit API identifier. This is intentional: RtMidi is the portability adapter, while the selected API is still the operating system's native MIDI subsystem.

## Current backend choices

| Backend label | Native API | Intended platform | Runtime selection |
|---|---|---|---|
| PortMidi | PortMidi host implementation | Windows, Linux, macOS, and other PortMidi builds | Dynamic PortMidi library |
| RtMidi (automatic) | RtMidi's compiled default selection | Any platform for which the installed RtMidi library has a working API | Dynamic RtMidi library |
| ALSA Sequencer | ALSA sequencer | Linux; potentially other systems providing ALSA compatibility | Explicit RtMidi API 2 |
| CoreMIDI | Apple CoreMIDI | macOS | Explicit RtMidi API 1 |
| JACK MIDI | JACK MIDI | Linux, macOS, and BSD systems with JACK | Experimental only; hidden from the application until server-startup/error handling is verified |

The application only lists APIs reported by the loaded RtMidi library. An API compiled into the library is not proof that a MIDI device is present; the actual port list may still be empty.

## Architecture and build targets

The project should avoid assuming a single CPU architecture. The current CI coverage being added is:

- Windows: Win32 and x86-64 backend DLL builds.
- Linux: x86-64 and AArch64, with ALSA.
- macOS: x86-64 and Apple Silicon (AArch64), with CoreMIDI.

Free Pascal's target-specific compiler and Lazarus packages still need to be validated for each release target. Runtime library names, executable formats, and backend dependencies must be packaged for the matching OS/CPU pair. A 32-bit binary cannot load a 64-bit backend library, and vice versa.

## BSD status and intended direction

There is no single BSD MIDI API that should be assumed to exist across FreeBSD, OpenBSD, and NetBSD.

- **FreeBSD:** raw MIDI device nodes such as `/dev/umidi*` are available for USB MIDI. The in-kernel MIDI sequencer has been deprecated, so a new backend should not depend on it. JACK and ALSA compatibility layers are alternatives when installed. A future native FreeBSD backend should target the current raw MIDI device interface and handle device discovery/hotplug explicitly.
- **NetBSD:** the native MIDI subsystem exposes raw `/dev/rmidiN` streams and a sequencer interface. Its device API is a distinct implementation target.
- **OpenBSD:** the MIDI device layer and OSS-compatible sequencer interface are documented, but should be treated separately from NetBSD and FreeBSD.
- **Cross-BSD fallback:** PortMidi or RtMidi/JACK can be used when a suitable native runtime is installed. Do not advertise a BSD backend merely because the program was compiled for a BSD target.

No BSD-specific backend is marked implemented or tested yet.

## Haiku roadmap

Haiku has its own MIDI Kit and a newer MIDI 2Kit. The preferred future implementation is a small C/C++ bridge around the supported Haiku MIDI 2Kit API, exposing the same enumeration/open/send/receive contract as the other backends. This avoids binding Pascal directly to C++ classes and allows the bridge to manage native endpoint lifetimes and callbacks.

Haiku support is planned, not implemented. It needs a Haiku build runner or VM, API/version verification, endpoint enumeration tests, and MIDI hardware testing.

## Integration notes

- Backend enum values are persisted by display name in `settings.ini`; legacy `RtMidi` settings continue to map to automatic RtMidi selection.
- The MIDI monitor and editor use the same backend list and mapping helpers.
- Input callbacks are still normalized through the existing queued GUI delivery path.
- Explicit ALSA/CoreMIDI selection uses the same RtMidi input/output wrappers as automatic RtMidi selection.
- JACK API selection remains in the internal enum for future testing, but is currently marked unavailable to the UI because CI exposed a failure when the JACK server is absent.
- A native API selection does not bypass shared short-message or SysEx validation.
- No backend has been verified against physical hardware in this development session.

## References

- RtMidi C API: https://github.com/thestk/rtmidi/blob/master/rtmidi_c.h
- RtMidi API selection and platform notes: https://caml.music.mcgill.ca/~gary/rtmidi/
- FreeBSD MIDI device documentation and current sequencer deprecation: https://cgit.freebsd.org/src/commit/?id=799105f53a9647f86dbf08456260d5850851b6f9
- NetBSD MIDI device API: https://man.netbsd.org/midi.4
- Haiku MIDI 2Kit overview: https://api.haiku.nz/index.html
