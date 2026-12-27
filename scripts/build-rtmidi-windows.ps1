param(
    [ValidateSet("x64", "Win32")]
    [string]$Architecture = "x64",
    [string]$OutputDirectory = ""
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $OutputDirectory = Join-Path $repoRoot "bin\RtMidi\$Architecture"
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$workRoot = Join-Path $repoRoot "build\rtmidi"
$sourceDir = Join-Path $workRoot "source"
$buildDir = Join-Path $workRoot "build"

if (-not (Test-Path (Join-Path $sourceDir "CMakeLists.txt"))) {
    New-Item -ItemType Directory -Force -Path $workRoot | Out-Null
    git clone --depth 1 --branch 6.1.0 https://github.com/thestk/rtmidi.git $sourceDir
    if ($LASTEXITCODE -ne 0) { throw "Could not clone official RtMidi 6.1.0 source." }
}

cmake -S $sourceDir -B $buildDir -A $Architecture -DBUILD_SHARED_LIBS=ON -DRTMIDI_API_WINMM=ON -DRTMIDI_API_WMS=OFF -DRTMIDI_API_JACK=OFF -DRTMIDI_API_CORE=OFF -DRTMIDI_API_ALSA=OFF -DRTMIDI_INSTALL=OFF -DRTMIDI_BUILD_MODULES=OFF
if ($LASTEXITCODE -ne 0) { throw "RtMidi CMake configuration failed." }

cmake --build $buildDir --config Release --target rtmidi
if ($LASTEXITCODE -ne 0) { throw "RtMidi build failed." }

$dll = Get-ChildItem -Path $buildDir -Filter "rtmidi.dll" -Recurse | Select-Object -First 1
if ($null -eq $dll) { throw "RtMidi DLL was not produced." }
Copy-Item -Force $dll.FullName (Join-Path $OutputDirectory "rtmidi.dll")
Write-Host "RtMidi 6.1.0 DLL copied to $OutputDirectory"
Write-Host "Place rtmidi.dll beside PSS_Revive.exe to enable the RtMidi backend."
