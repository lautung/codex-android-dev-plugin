[CmdletBinding()]
param(
  [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not $Force -and (Get-Command android -ErrorAction SilentlyContinue)) {
  $version = (& android --version) -join "`n"
  Write-Host "android CLI is already installed: $version"
  Write-Host "Use -Force to reinstall from the official installer."
  exit 0
}

if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
  throw "curl.exe was not found on PATH."
}

$url = "https://dl.google.com/android/cli/latest/windows_x86_64/install.cmd"
$installer = Join-Path $env:TEMP "android-cli-install.cmd"

Write-Host "Downloading Android CLI installer from $url"
& curl.exe -fsSL $url -o $installer
if ($LASTEXITCODE -ne 0) {
  throw "Failed to download Android CLI installer."
}

Write-Host "Running Android CLI installer: $installer"
& $installer
if ($LASTEXITCODE -ne 0) {
  throw "Android CLI installer failed with exit code $LASTEXITCODE."
}

Write-Host "Android CLI installer completed. Open a new terminal if PATH changes are not visible."
