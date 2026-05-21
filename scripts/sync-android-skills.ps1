[CmdletBinding()]
param(
  [string]$Source
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$SkillNames = @(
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

function Resolve-SkillSource {
  param(
    [Parameter(Mandatory = $true)][string]$Root,
    [Parameter(Mandatory = $true)][string]$Name
  )

  $candidates = @(
    (Join-Path $Root $Name),
    (Join-Path (Join-Path $Root "skills") $Name)
  )

  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath (Join-Path $candidate "SKILL.md") -PathType Leaf) {
      return $candidate
    }
  }

  $match = Get-ChildItem -LiteralPath $Root -Recurse -Force -File -Filter "SKILL.md" |
    Where-Object { $_.Directory.Name -eq $Name } |
    Select-Object -First 1

  if ($match) {
    return $match.Directory.FullName
  }

  throw "Could not find skill '$Name' under '$Root'."
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$destinationRoot = Join-Path $repoRoot "skills"
$repoFull = [System.IO.Path]::GetFullPath($repoRoot)
$destinationFull = [System.IO.Path]::GetFullPath($destinationRoot)
if (-not $destinationFull.StartsWith($repoFull, [System.StringComparison]::OrdinalIgnoreCase)) {
  throw "Refusing to write outside repository root: $destinationFull"
}

$tempRoot = $null
if ([string]::IsNullOrWhiteSpace($Source)) {
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git was not found on PATH. Pass -Source with a local android/skills checkout."
  }

  $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("android-skills-" + [guid]::NewGuid().ToString("N"))
  Write-Host "Cloning https://github.com/android/skills.git to $tempRoot"
  & git clone --depth 1 https://github.com/android/skills.git $tempRoot
  if ($LASTEXITCODE -ne 0) {
    throw "Failed to clone android/skills."
  }
  $Source = $tempRoot
}

try {
  New-Item -ItemType Directory -Force -Path $destinationRoot | Out-Null
  foreach ($name in $SkillNames) {
    $sourcePath = Resolve-SkillSource -Root $Source -Name $name
    $destinationPath = Join-Path $destinationRoot $name
    $destinationPathFull = [System.IO.Path]::GetFullPath($destinationPath)
    if (-not $destinationPathFull.StartsWith($destinationFull, [System.StringComparison]::OrdinalIgnoreCase)) {
      throw "Refusing to remove outside skills directory: $destinationPathFull"
    }
    if (Test-Path -LiteralPath $destinationPath) {
      Remove-Item -LiteralPath $destinationPath -Recurse -Force
    }
    Copy-Item -LiteralPath $sourcePath -Destination $destinationPath -Recurse
    Write-Host "Synced $name"
  }
}
finally {
  if ($tempRoot -and (Test-Path -LiteralPath $tempRoot)) {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
  }
}
