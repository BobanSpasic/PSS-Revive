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
Windows 64 - SQLite3 and PortMidi (both DLLs must be beside the executable)

Linux Qt5 - Libc6, sqlite3, portmidi, libQt5Pas

Linux GTK2 - Libc6, sqlite3, portmidi

FreeBSD - Libc6, sqlite3, portmidi, Qt5Pas and optional alsa_seq_server to access MIDI ports.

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

## Windows notes
MIDI output uses the shared PortMidi transport layer on Windows and Linux. Windows therefore requires a matching-architecture `portmidi.dll` beside `PSS_Revive.exe`. Build it from the official PortMidi v2.0.7 source with:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-portmidi-windows.ps1 -Architecture x64
```

The script places the DLL in `bin\PortMidi\x64`. Copy it beside the application executable for deployment. Use `-Architecture Win32` only for a 32-bit application build.

Windows MIDI input still uses the existing Multimedia System (MMSYSTEM) implementation in this migration step; output is now routed through PortMidi. See [the MIDI backend evaluation](docs/MIDI_BACKEND_EVALUATION.md) for the staged migration plan.
