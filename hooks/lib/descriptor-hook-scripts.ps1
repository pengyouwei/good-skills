# Find/remove hook scripts by embedded suite descriptor (not filename globs).

function Get-ManifestField([string]$ManifestPath, [string]$Field) {
  foreach ($line in (Get-Content -LiteralPath $ManifestPath -Encoding UTF8)) {
    if ($line -match ('"' + [regex]::Escape($Field) + '"\s*:\s*"([^"]+)"')) {
      return $Matches[1]
    }
  }
  return ''
}

function Get-ScriptDescriptorPrefix([string]$ManifestPath) {
  $prefix = Get-ManifestField $ManifestPath 'scriptDescriptorPrefix'
  if ($prefix) { return $prefix }
  return (Get-ManifestField $ManifestPath 'scriptDescriptor')
}

function Test-FileHasDescriptor([string]$FilePath, [string]$Prefix) {
  if (-not (Test-Path -LiteralPath $FilePath)) { return $false }
  return (Select-String -LiteralPath $FilePath -SimpleMatch $Prefix -Quiet)
}

function Get-DescriptorHookPaths([string]$DstDir, [string]$Prefix) {
  $out = @()
  foreach ($dir in @($DstDir, (Join-Path $DstDir 'lib'))) {
    if (-not (Test-Path -LiteralPath $dir)) { continue }
    foreach ($item in (Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue)) {
      if (Test-FileHasDescriptor $item.FullName $Prefix) {
        $rel = $item.FullName.Substring($DstDir.Length).TrimStart('\', '/')
        $out += $rel
      }
    }
  }
  return $out
}

function Remove-RetiredDescriptorHookScripts([string]$DstDir, [string]$ManifestPath, [string[]]$CurrentPaths) {
  $prefix = Get-ScriptDescriptorPrefix $ManifestPath
  if (-not $prefix) { return }
  $current = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach ($p in $CurrentPaths) {
    if (-not [string]::IsNullOrWhiteSpace($p)) { [void]$current.Add($p) }
  }
  foreach ($rel in (Get-DescriptorHookPaths $DstDir $prefix)) {
    if ($current.Contains($rel)) { continue }
    Remove-Item -LiteralPath (Join-Path $DstDir ($rel -replace '/', '\')) -Force -ErrorAction SilentlyContinue
  }
}

function Remove-AllDescriptorHookScripts([string]$DstDir, [string]$ManifestPath) {
  $prefix = Get-ScriptDescriptorPrefix $ManifestPath
  if (-not $prefix) { return $false }
  $paths = @(Get-DescriptorHookPaths $DstDir $prefix)
  if ($paths.Count -eq 0) { return $false }
  foreach ($rel in $paths) {
    Remove-Item -LiteralPath (Join-Path $DstDir ($rel -replace '/', '\')) -Force -ErrorAction SilentlyContinue
  }
  return $true
}

function Remove-EmptyHooksLibDir([string]$DstDir) {
  $libDir = Join-Path $DstDir 'lib'
  if (-not (Test-Path -LiteralPath $libDir)) { return }
  if (-not (Get-ChildItem -LiteralPath $libDir -ErrorAction SilentlyContinue)) {
    Remove-Item -LiteralPath $libDir -Force -ErrorAction SilentlyContinue
  }
}
