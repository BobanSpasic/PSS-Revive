param(
    [ValidateSet("x64", "Win32")]
    [string]$Architecture = "x64",
    [string]$OutputDirectory = ""
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $OutputDirectory = Join-Path $repoRoot "bin\PortMidi\$Architecture"
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$workRoot = Join-Path $repoRoot "build\portmidi"
$sourceDir = Join-Path $workRoot "source"
$buildDir = Join-Path $workRoot "build"

if (-not (Test-Path (Join-Path $sourceDir "CMakeLists.txt"))) {
    New-Item -ItemType Directory -Force -Path $workRoot | Out-Null
    git clone --depth 1 --branch v2.0.7 https://github.com/PortMidi/portmidi.git $sourceDir
    if ($LASTEXITCODE -ne 0) { throw "Could not clone official PortMidi v2.0.7 source." }
}

cmake -S $sourceDir -B $buildDir -A $Architecture -DBUILD_SHARED_LIBS=ON -DBUILD_PORTMIDI_TESTS=OFF -DBUILD_JAVA_NATIVE_INTERFACE=OFF -DBUILD_DOC=OFF
if ($LASTEXITCODE -ne 0) { throw "PortMidi CMake configuration failed." }

cmake --build $buildDir --config Release --target portmidi
if ($LASTEXITCODE -ne 0) { throw "PortMidi build failed." }

$dllPath = Join-Path (Join-Path $buildDir "Release") "portmidi.dll"
if (-not (Test-Path $dllPath)) { throw "Expected PortMidi DLL was not produced: $dllPath" }
Copy-Item -Force $dllPath (Join-Path $OutputDirectory "portmidi.dll")
Write-Host "PortMidi DLL copied to $OutputDirectory"
Write-Host "Place portmidi.dll beside PSS_Revive.exe when distributing the application."
