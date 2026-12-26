$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

python --version
if (-not (Get-Command scons -ErrorAction SilentlyContinue)) {
    throw "SCons not found. Run: python -m pip install scons"
}
if (-not (Get-Command cl -ErrorAction SilentlyContinue)) {
    throw "MSVC compiler not found. Run this script from Visual Studio 2022 Developer PowerShell."
}

scons platform=windows target=editor arch=x86_64 production=yes
$Expected = Join-Path $Root "bin\sinus_engine.windows.editor.x86_64.exe"
if (-not (Test-Path $Expected)) {
    throw "Build completed without the expected output: $Expected"
}
Write-Host "Sinus Engine built: $Expected" -ForegroundColor Green
