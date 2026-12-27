# PSS MIDI Monitor (Lazarus GUI)

A standalone two-pane MIDI monitor and sender.

- Left pane: editable hexadecimal MIDI sequence and SEND button.
- Right pane: timestamped incoming short MIDI messages and complete SysEx.
- Backend and input/output ports are discovered at runtime; unavailable
  optional backends are not offered.
- On Windows, PortMidi is presented as the Windows Multimedia backend because
  PortMidi uses the Windows Multimedia MIDI host interface there. RtMidi is
  offered separately when its runtime DLL is available.
- Place `portmidi.dll` and/or `rtmidi.dll` next to the application executable
  on Windows. The transport explicitly checks the executable directory first
  and then falls back to the normal DLL search path. The provided build scripts
  create the matching x64 or Win32 runtime DLLs.
- On Linux, macOS and BSD, PortMidi/RtMidi are offered only when their runtime
  libraries and supported host APIs are present.

Open `midi_monitor.lpr` in Lazarus. The application uses the repository MIDI
units and the LCL; no form resource file is required.

Hex input accepts whitespace, commas or semicolons between bytes, with or
without a `0x` prefix. It supports complete SysEx frames and concatenated
short MIDI messages. The output port is opened for each SEND operation.

## Windows packaging

From a PowerShell prompt at the repository root:

```powershell
.\scripts\package-midi-monitor-windows.ps1 -Architecture x64 -BuildBackendDlls
```

The script builds the Lazarus application, builds the optional PortMidi and
RtMidi DLLs when requested, and stages the executable plus available DLLs
together in `tools/midi-monitor/dist/x64`. This keeps each runtime DLL in the
same directory as the executable that loads it. Use `Win32` for a 32-bit
Lazarus build.
