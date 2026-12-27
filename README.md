# PSS Revive

PSS Revive is an editor and librarian for Yamaha PSS x80 synths.  
A important part of the project is also the [wiki](https://github.com/BobanSpasic/PSS-Revive/wiki), as a collection of informations about the PSS-x80 series.  
I use PSS-x80 as a common name for Yamaha PortaSound PSS-480, PSS-580, PSS-680 and PSS-780 synth/keyboards.  

Main screen:
![PSS-Revive](https://github.com/BobanSpasic/PSS-Revive/blob/main/doc/screenshot_dev3.png)

Direct editing of the SysEx data:
![PSS-Revive](https://github.com/BobanSpasic/PSS-Revive/blob/main/doc/screenshot_dev4.png)

## ToDo
- Better Envelope graphics

## Dependencies
Windows - SQLite3 (included in download). MIDI is optional: place `portmidi.dll` and/or `rtmidi.dll` beside the executable to enable the corresponding backend.

Linux Qt5 / GTK2 - Libc6, sqlite3 and the selected LCL widgetset libraries. PortMidi and RtMidi are optional runtime libraries; the application detects which are installed and lists only available backends.

macOS - CoreMIDI is provided by the OS. Install PortMidi and/or RtMidi only if you want those additional backends.

BSD - MIDI backends are optional. Install a PortMidi and/or RtMidi package built for the target BSD system. The application lists a backend only when its shared library can be loaded.

## Compiling
Developed by using [Lazarus/Freepascal.](https://www.lazarus-ide.org/)

External components needed to build the PSS Revive are available through Lazarus OPM (Online Package Manager):
- ATShapeLine
- EyeCandyControls
- HashLib4Pascal
- TAChart
- BGRA Controls
- IndustrialStuff
- TK Controls

## Linux notes
libQt5pas distributed with Ubuntu and derivates is know to cause problems. 

Please use the builds from David Bannon: https://github.com/davidbannon/libqt5pas/releases

For Linux on 64-bit PC, you'll need libqt5pas1_2.11-1_amd64.deb 

## Reusable MIDI transport library

The MIDI transport is also packaged for reuse by other Free Pascal/Lazarus applications. Open [`units/MIDI_Layer/PSSMidiTransport.lpk`](units/MIDI_Layer/PSSMidiTransport.lpk) in Lazarus, add it as a project dependency, and follow the [transport API and threading guide](units/MIDI_Layer/README.md). The package contains the dynamic PortMidi/RtMidi bindings, output transports, device enumeration, and threaded MIDI input service; it has no dependency on the PSS editor or its GUI forms.

## MIDI backend selection

Open **Settings → MIDI Backend** to choose PortMidi or RtMidi. The selector contains only backends whose shared library loaded successfully. Input and output use the selected backend consistently.

Both input implementations run in a dedicated worker thread. Incoming short messages and complete SysEx frames are queued to the LCL main thread before application callbacks run; GUI controls are never updated directly from a MIDI worker. Large SysEx input is not constrained by the old Windows 65,535-byte buffer.

Use **Refresh MIDI ports** after connecting, disconnecting or reconnecting an interface. The selected input and output are reopened when their names are still present.

### Windows runtime libraries

Build the optional x64 DLLs from the official sources:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-portmidi-windows.ps1 -Architecture x64
powershell -ExecutionPolicy Bypass -File .\scripts\build-rtmidi-windows.ps1 -Architecture x64
```

Copy `portmidi.dll` and/or `rtmidi.dll` from the respective output folders beside `PSS_Revive.exe`. Use `-Architecture Win32` only for a 32-bit application build. If only one DLL is installed, only that backend appears in Settings.

Linux, macOS and BSD use the system shared-library search path. Missing optional libraries do not prevent the application from starting. See [the MIDI backend notes](docs/MIDI_BACKEND_EVALUATION.md) for implementation details.


## Standalone MIDI monitor

A Lazarus GUI MIDI monitor and sender is available in [tools/midi-monitor](tools/midi-monitor/README.md). It provides an editable hexadecimal transmit pane and a live incoming MIDI pane. On Windows, PortMidi is identified as the Windows Multimedia host backend; optional PortMidi and RtMidi DLLs are loaded from the application directory before the normal DLL search path.
