param(
    [ValidateSet("x64", "Win32")]
    [string]$Architecture = "x64",
    [switch]$BuildBackendDlls
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$projectDir = Join-Path $repoRoot "tools\midi-monitor"
$projectFile = Join-Path $projectDir "midi_monitor.lpi"
$distDir = Join-Path $projectDir "dist\$Architecture"

$lazbuild = Get-Command lazbuild -ErrorAction SilentlyContinue
if ($null -eq $lazbuild) {
    throw "lazbuild was not found. Add the Lazarus installation directory to PATH."
}

if ($BuildBackendDlls) {
    & (Join-Path $PSScriptRoot "build-portmidi-windows.ps1") -Architecture $Architecture
    & (Join-Path $PSScriptRoot "build-rtmidi-windows.ps1") -Architecture $Architecture
}

& $lazbuild.Source --build-all $projectFile
if ($LASTEXITCODE -ne 0) { throw "Lazarus MIDI monitor build failed." }

$exeCandidates = @(
    (Join-Path $projectDir "midi_monitor.exe"),
    (Join-Path $projectDir "midi_monitor")
)
$exe = $exeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($null -eq $exe) {
    throw "Could not find the MIDI monitor executable in $projectDir."
}

New-Item -ItemType Directory -Force -Path $distDir | Out-Null
Copy-Item -Force $exe $distDir
foreach ($dll in @(
    (Join-Path $repoRoot "bin\PortMidi\$Architecture\portmidi.dll"),
    (Join-Path $repoRoot "bin\RtMidi\$Architecture\rtmidi.dll")
)) {
    if (Test-Path $dll) { Copy-Item -Force $dll $distDir }
}
Write-Host "Packaged MIDI monitor and available backend DLLs in $distDir"
