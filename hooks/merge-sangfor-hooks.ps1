#Requires -Version 5.1
<#
.SYNOPSIS
  Merge Sangfor SOP hooks into tool config (no Python). Reads hooks/manifest.json.
.EXAMPLE
  .\merge-sangfor-hooks.ps1 install -Platform cursor
#>
param(
  [Parameter(Mandatory = $true, Position = 0)]
  [ValidateSet('install', 'uninstall')]
  [string]$Action,
  [Parameter(Mandatory = $true)]
  [ValidateSet('cursor', 'claude', 'codex', 'gemini', 'copilot')]
  [string]$Platform,
  [string]$ConfigPath = ''
)

$ErrorActionPreference = 'Stop'
$HooksDir = $PSScriptRoot
$ManifestPath = Join-Path $HooksDir 'manifest.json'
$Manifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json

function Add-ConfigMarker([System.Collections.Generic.List[string]]$List, [string]$Value) {
  if ($Value -and -not $List.Contains($Value)) { [void]$List.Add($Value) }
}

function Get-ConfigMarkers {
  $out = [System.Collections.Generic.List[string]]::new()
  Add-ConfigMarker $out ([string]$Manifest.marker)
  Add-ConfigMarker $out ([string]$Manifest.suiteId)
  foreach ($path in @($Manifest.hookScripts)) {
    if (-not $path) { continue }
    $base = Split-Path -Leaf ($path -replace '/', '\')
    Add-ConfigMarker $out $base
  }
  foreach ($m in @($Manifest.configMarkers)) {
    Add-ConfigMarker $out ([string]$m)
  }
  foreach ($m in @($Manifest.legacyConfigMarkers)) {
    Add-ConfigMarker $out ([string]$m)
  }
  return ,$out.ToArray()
}

function Test-SangforHookEntry($Entry) {
  if ($null -eq $Entry) { return $false }
  foreach ($marker in (Get-ConfigMarkers)) {
    $cmd = $Entry.command
    if ($cmd -and ($cmd.ToString() -like "*$marker*")) { return $true }
    $name = $Entry.name
    if ($name -and ($name.ToString() -like "*$marker*")) { return $true }
  }
  return $false
}

function Expand-HomePath([string]$Rel) {
  if ($Rel -match '^~') { return Join-Path $HOME ($Rel.Substring(1).TrimStart('/', '\')) }
  if ($Rel -match '^\.') { return Join-Path $HOME $Rel }
  return $Rel
}

function Get-DefaultConfigPath {
  if ($ConfigPath) { return $ConfigPath }
  $rel = $Manifest.platforms.$Platform.configRel
  return (Join-Path $HOME ($rel -replace '/', '\'))
}

function Remove-SangforFromList($Items) {
  $out = @()
  foreach ($e in @($Items)) {
    if ($null -eq $e) { continue }
    if (Test-SangforHookEntry $e) { continue }
    $out += $e
  }
  return ,$out
}

function Remove-SangforFromClaudeGroups($Groups) {
  $out = @()
  foreach ($g in @($Groups)) {
    if ($null -eq $g) { continue }
    $hooks = @($g.hooks | Where-Object { -not (Test-SangforHookEntry $_) })
    if ($hooks.Count -eq 0) { continue }
    $ng = [ordered]@{}
    $g.PSObject.Properties | ForEach-Object { $ng[$_.Name] = $_.Value }
    $ng.hooks = $hooks
    $out += [pscustomobject]$ng
  }
  return ,$out
}

function Load-ConfigDoc([string]$Path, [string]$Style) {
  if (-not (Test-Path -LiteralPath $Path)) {
    if ($Style -eq 'cursor') { return @{ version = 1; hooks = @{} } }
    return @{}
  }
  $doc = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($Style -eq 'cursor') {
    if (-not $doc.version) { $doc | Add-Member -NotePropertyName version -NotePropertyValue 1 -Force }
    if (-not $doc.hooks) { $doc | Add-Member -NotePropertyName hooks -NotePropertyValue ([ordered]@{}) -Force }
  }
  return $doc
}

function Save-ConfigDoc($Doc, [string]$Path) {
  $dir = Split-Path -Parent $Path
  if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  ($Doc | ConvertTo-Json -Depth 20) + "`n" | Set-Content -LiteralPath $Path -Encoding UTF8
}

function Strip-AllSangforFromDoc {
  param($Doc, [string]$Style)
  if (-not $Doc.hooks) { return $Doc }
  $hooks = $Doc.hooks
  if ($hooks -isnot [System.Collections.IDictionary]) {
    $h = [ordered]@{}
    $hooks.PSObject.Properties | ForEach-Object { $h[$_.Name] = $_.Value }
    $hooks = $h
  }
  foreach ($key in @($hooks.Keys)) {
    if ($Style -eq 'cursor') {
      $merged = @(Remove-SangforFromList @($hooks.$key))
      if ($merged.Count -gt 0) { $hooks.$key = $merged } else { $hooks.Remove($key) | Out-Null }
    } else {
      $merged = @(Remove-SangforFromClaudeGroups @($hooks.$key))
      if ($merged.Count -gt 0) { $hooks.$key = $merged } else { $hooks.Remove($key) | Out-Null }
    }
  }
  $Doc.hooks = $hooks
  return $Doc
}

function Install-PlatformHooks {
  param($Doc, $PlatformDef, [string]$Style)
  $events = $PlatformDef.events
  $Doc = Strip-AllSangforFromDoc $Doc $Style

  if ($Style -eq 'cursor') {
    $hooks = $Doc.hooks
    if ($hooks -isnot [System.Collections.IDictionary]) {
      $h = [ordered]@{}
      if ($null -ne $hooks) {
        $hooks.PSObject.Properties | ForEach-Object { $h[$_.Name] = $_.Value }
      }
      $hooks = $h
    }
    foreach ($prop in $events.PSObject.Properties) {
      $key = $prop.Name
      $entry = $prop.Value
      $existing = @()
      if ($hooks.$key) { $existing = @($hooks.$key) }
      $existing += $entry
      $hooks.$key = $existing
    }
    $Doc.hooks = $hooks
    return $Doc
  }

  if (-not $Doc.hooks) { $Doc | Add-Member -NotePropertyName hooks -NotePropertyValue ([ordered]@{}) -Force }
  $hooks = $Doc.hooks
  foreach ($prop in $events.PSObject.Properties) {
    $key = $prop.Name
    $entry = $prop.Value
    $existing = @()
    if ($hooks.$key) { $existing = @($hooks.$key) }
    $existing += $entry
    $hooks.$key = $existing
  }
  $Doc.hooks = $hooks
  return $Doc
}

function Uninstall-PlatformHooks {
  param($Doc, [string]$Style)
  return (Strip-AllSangforFromDoc $Doc $Style)
}

function Install-CopilotInstructions {
  $src = Join-Path $HooksDir $Manifest.copilotInstructions
  $dst = Join-Path $HOME '.copilot\instructions\sangfor-sop-entry.instructions.md'
  if (-not (Test-Path -LiteralPath $src)) { throw "missing template $src" }
  $dir = Split-Path -Parent $dst
  if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  Copy-Item -LiteralPath $src -Destination $dst -Force
}

function Test-CopilotInstructionsOwnedBySuite([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) { return $false }
  $prefix = $Manifest.scriptDescriptorPrefix
  if (-not $prefix) { $prefix = $Manifest.scriptDescriptor }
  $head = (Get-Content -LiteralPath $Path -TotalCount 5 -Raw -ErrorAction SilentlyContinue)
  if ($prefix -and $head -like "*$prefix*") { return $true }
  foreach ($legacy in @($Manifest.copilotInstructionsLegacyMarkers)) {
    if ($legacy -and $head -like "*$legacy*") { return $true }
  }
  return $false
}

function Uninstall-CopilotInstructions {
  $dst = Join-Path $HOME '.copilot\instructions\sangfor-sop-entry.instructions.md'
  if (-not (Test-Path -LiteralPath $dst)) { return }
  if (-not (Test-CopilotInstructionsOwnedBySuite $dst)) {
    Write-Warning "refuse to remove non-suite copilot instructions: $dst"
    return
  }
  Remove-Item -LiteralPath $dst -Force
}

if ($Platform -eq 'copilot') {
  if ($Action -eq 'install') { Install-CopilotInstructions } else { Uninstall-CopilotInstructions }
  exit 0
}

# Cursor: User Rules only — install/uninstall both purge legacy SessionStart hooks.
if ($Platform -eq 'cursor') {
  $path = Join-Path $HOME '.cursor\hooks.json'
  $doc = Load-ConfigDoc $path 'cursor'
  $doc = Uninstall-PlatformHooks $doc 'cursor'
  if (Test-Path -LiteralPath $path) { Save-ConfigDoc $doc $path }
  exit 0
}

$path = Get-DefaultConfigPath
if ($Action -eq 'uninstall' -and -not (Test-Path -LiteralPath $path)) {
  exit 0
}
$style = $Manifest.platforms.$Platform.style
$def = $Manifest.platforms.$Platform
$doc = Load-ConfigDoc $path $style
if ($Action -eq 'install') {
  $doc = Install-PlatformHooks $doc $def $style
} else {
  $doc = Uninstall-PlatformHooks $doc $style
}
Save-ConfigDoc $doc $path
exit 0
