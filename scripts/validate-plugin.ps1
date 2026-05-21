[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $repoRoot ".codex-plugin/plugin.json"
$skillsRoot = Join-Path $repoRoot "skills"

if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
  throw "Missing manifest: $manifestPath"
}

$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($manifest.name -ne "android-dev") {
  throw "Expected plugin name android-dev, got '$($manifest.name)'."
}
if ($manifest.skills -ne "./skills/") {
  throw "Expected skills path './skills/', got '$($manifest.skills)'."
}
if (-not (Test-Path -LiteralPath $skillsRoot -PathType Container)) {
  throw "Missing skills directory: $skillsRoot"
}

$skillFiles = Get-ChildItem -LiteralPath $skillsRoot -Directory |
  ForEach-Object {
    $path = Join-Path $_.FullName "SKILL.md"
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
      throw "Missing SKILL.md in $($_.FullName)"
    }
    $content = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    if ($content -notmatch "(?m)^name:\s*([A-Za-z0-9_-]+)\s*$") {
      throw "Missing name frontmatter in $path"
    }
    [pscustomobject]@{
      Directory = $_.Name
      Name = $Matches[1]
      Path = $path
    }
  }

$missingLinks = @()
Get-ChildItem -LiteralPath $skillsRoot -Recurse -File -Filter "*.md" | ForEach-Object {
  $file = $_
  $content = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
  foreach ($match in [regex]::Matches($content, "\[[^\]]+\]\(([^)]+)\)")) {
    $target = $match.Groups[1].Value.Trim()
    if ($target -eq "" -or $target.StartsWith("#")) {
      continue
    }
    if ($target -match "^[a-zA-Z][a-zA-Z0-9+.-]*:") {
      continue
    }
    $target = ($target -split "#", 2)[0]
    if ($target -eq "") {
      continue
    }
    $targetPath = Join-Path $file.Directory.FullName $target
    if (-not (Test-Path -LiteralPath $targetPath)) {
      $missingLinks += "$($file.FullName) -> $target"
    }
  }
}

if ($missingLinks.Count -gt 0) {
  throw "Missing local markdown references:`n$($missingLinks -join "`n")"
}

$duplicates = $skillFiles | Group-Object Name | Where-Object { $_.Count -gt 1 }
if ($duplicates) {
  $names = ($duplicates | ForEach-Object { $_.Name }) -join ", "
  throw "Duplicate skill names found: $names"
}

$expectedScripts = @(
  "verify-android-cli.ps1",
  "install-android-cli.ps1",
  "sync-android-skills.ps1"
)

foreach ($script in $expectedScripts) {
  $path = Join-Path $PSScriptRoot $script
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    throw "Missing script: $path"
  }
}

Write-Host "Validated $($skillFiles.Count) bundled Android skills."
