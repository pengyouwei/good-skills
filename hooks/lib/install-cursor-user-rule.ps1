# Install / uninstall Sangfor SOP Cursor User Rule file (Windows).
param(
  [Parameter(Mandatory = $true, Position = 0)]
  [ValidateSet('install', 'uninstall')]
  [string]$Action
)

$ErrorActionPreference = 'Stop'
$HookDir = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $HookDir 'cursor-sangfor-sop-entry.user-rule.md'
$Dst = Join-Path $HOME '.cursor\instructions\sangfor-sop-entry.user-rule.md'
$Meta = Join-Path $HOME '.cursor\instructions\.sangfor-sop-user-rule.meta.json'
$Marker = '@sangfor-sop-suite:sangfor-sop/v1'

function Install-CursorUserRuleFile {
  if (-not (Test-Path -LiteralPath $Src)) {
    throw "missing source: $Src"
  }
  $dstDir = Split-Path -Parent $Dst
  if (-not (Test-Path $dstDir)) {
    New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
  }
  Copy-Item -LiteralPath $Src -Destination $Dst -Force
  $py = Get-Command python3 -ErrorAction SilentlyContinue
  if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
  if ($py) {
    & $py.Source (Join-Path $PSScriptRoot 'sync-cursor-user-rule.py') install $Src $Dst $Meta
  }
}

function Uninstall-CursorUserRuleFile {
  if (Test-Path -LiteralPath $Dst) {
    $head = Get-Content -LiteralPath $Dst -TotalCount 3 -Raw -ErrorAction SilentlyContinue
    if ($head -like "*$Marker*") {
      Remove-Item -LiteralPath $Dst -Force
    } else {
      Write-Warning "refuse to remove non-suite file: $Dst"
    }
  }
  $py = Get-Command python3 -ErrorAction SilentlyContinue
  if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
  if ($py) {
    & $py.Source (Join-Path $PSScriptRoot 'sync-cursor-user-rule.py') uninstall $Meta
  }
  if (Test-Path -LiteralPath $Meta) {
    Remove-Item -LiteralPath $Meta -Force
  }
}

switch ($Action) {
  'install' { Install-CursorUserRuleFile }
  'uninstall' { Uninstall-CursorUserRuleFile }
}
