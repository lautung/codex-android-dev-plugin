[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RequiredSkills = @(
  "adaptive",
  "agp-9-upgrade",
  "android-cli",
  "appfunctions",
  "camera1-to-camerax",
  "display-glasses-with-jetpack-compose-glimmer",
  "edge-to-edge",
  "engage-sdk-integration",
  "migrate-xml-views-to-jetpack-compose",
  "navigation-3",
  "perfetto-sql",
  "perfetto-trace-analysis",
  "play-billing-library-version-upgrade",
  "r8-analyzer",
  "styles",
  "testing-setup",
  "verified-email"
)

$android = Get-Command android -ErrorAction SilentlyContinue
if (-not $android) {
  throw "android CLI was not found on PATH. Run scripts/install-android-cli.ps1 or install it from https://developer.android.google.cn/tools/agents/android-cli."
}

$version = (& android --version) -join "`n"
if ($LASTEXITCODE -ne 0) {
  throw "android --version failed with exit code $LASTEXITCODE."
}

Write-Host "Android CLI: $version"

$skillOutput = (& android skills list) -join "`n"
if ($LASTEXITCODE -ne 0) {
  throw "android skills list failed with exit code $LASTEXITCODE."
}

$missing = @()
foreach ($skill in $RequiredSkills) {
  if ($skillOutput -notmatch "(?m)^$([regex]::Escape($skill))$") {
    $missing += $skill
  }
}

if ($missing.Count -gt 0) {
  throw "android skills list did not include: $($missing -join ', ')"
}

Write-Host "Android CLI skill registry includes $($RequiredSkills.Count) expected skills."
