#Requires -Version 5.1
# Windows PowerShell 5.x parses .ps1 as system ANSI unless UTF-8 BOM is present; keep this file UTF-8 with BOM so zh strings stay valid.
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = (Resolve-Path (Join-Path $ScriptDir '..\..')).Path
$SrcSkills = Join-Path $RepoRoot '.claude\skills'
$Namespace = 'sangfor-sop'
$script:UiLang = 'en'
$script:LangOverride = ''
$ManifestPath = Join-Path $RepoRoot 'hooks\manifest.json'
$script:SangforManifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$script:SangforHookFiles = @($script:SangforManifest.hookScripts)
$script:SangforLegacyHookFiles = @($script:SangforManifest.legacyConfigMarkers)
. (Join-Path $RepoRoot 'hooks\lib\descriptor-hook-scripts.ps1')

if (-not (Test-Path $SrcSkills)) {
  throw "skills source not found: $SrcSkills"
}

function Get-UiLang {
  if (-not [string]::IsNullOrWhiteSpace($script:LangOverride)) {
    return $script:LangOverride.ToLowerInvariant()
  }
  $culture = [System.Globalization.CultureInfo]::CurrentUICulture.Name.ToLowerInvariant()
  if ($culture -like 'zh*') { return 'zh' }
  return 'en'
}

function T([string]$Key, [object[]]$MsgArgs = @()) {
  $k = "$($script:UiLang):$Key"
  switch ($k) {
    'zh:error_unsupported_tool' { return "错误：不支持的工具：$($MsgArgs[0])" }
    'zh:installed_link' { return "[$($MsgArgs[0])] 已安装（链接）：$($MsgArgs[1]) -> $($MsgArgs[2])" }
    'zh:installed_dir' { return "[$($MsgArgs[0])] 已安装（目录/文件）：$($MsgArgs[1])" }
    'zh:not_installed' { return "[$($MsgArgs[0])] 未安装" }
    'zh:installed_ok' { return "[$($MsgArgs[0])] 安装完成：$($MsgArgs[1]) -> $($MsgArgs[2])" }
    'zh:removed_ok' { return "[$($MsgArgs[0])] 已卸载：$($MsgArgs[1])" }
    'zh:already_absent' { return "[$($MsgArgs[0])] 已是未安装：$($MsgArgs[1])" }
    'zh:error_unsupported_action' { return "错误：不支持的动作：$($MsgArgs[0])" }
    'zh:usage' { return @"
用法：
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 install
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 uninstall

  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 install cursor|claude|codex|gemini|copilot|all
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 uninstall cursor|claude|codex|gemini|copilot|all

  # 语言覆盖（可选）
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 --lang zh
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 --lang en install cursor

说明（Windows）：
  - 技能：~/<工具>/skills/sangfor-sop -> 本仓库 .claude/skills
  - 钩子：Claude/Codex 安装 SessionStart + UserPromptSubmit；Gemini 安装 SessionStart；Copilot 安装 instructions；Cursor 仅装用户级 User Rule（无 hook）
"@ }
    'zh:menu_action' { return '请选择操作：' }
    'zh:menu_install' { return '  1) 安装' }
    'zh:menu_uninstall' { return '  2) 卸载' }
    'zh:menu_quit' { return '  3) 退出' }
    'zh:input_1_3' { return '输入 [1-3]' }
    'zh:menu_target' { return '请选择目标工具：' }
    'zh:input_1_4' { return '输入 [1-4]' }
    'zh:input_1_6' { return '输入 [1-6]' }
    'zh:status_title' { return '当前安装状态：' }
    'zh:cancelled' { return '已取消。' }
    'zh:error_invalid_action' { return "错误：非法动作：$($MsgArgs[0])" }
    'zh:error_invalid_tool' { return "错误：非法工具：$($MsgArgs[0])" }
    'zh:error_invalid_lang' { return "错误：非法语言参数：$($MsgArgs[0])（仅支持 zh 或 en）" }
    'zh:cursor_legacy_hooks_purged' { return '[cursor] 已清理历史 hook（现仅 User Rule + skills）' }
    'zh:cursor_hooks_stale_json_warning' { return '[cursor] 警告：未能自动更新 ~/.cursor/hooks.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目，见 hooks/dist/README.md' }
    'zh:cursor_user_rule_installed' { return '[cursor] 已安装 User Rule 正文：~/.cursor/instructions/sangfor-sop-entry.user-rule.md' }
    'zh:cursor_user_rule_sync_hint' { return '[cursor] 请在 Agent 中说「同步 sangfor cursor user rule」以写入 Settings → User Rules' }
    'zh:cursor_user_rule_install_failed' { return '[cursor] 警告：User Rule 文件安装失败' }
    'zh:cursor_user_rule_removed' { return '[cursor] 已移除用户级 User Rule 文件；若 Settings 中仍有规则请手动删除' }
    'zh:cursor_config_status' { return "[cursor] $($MsgArgs[0])" }
    'zh:claude_hooks_json_updated' { return '[claude] 已合并用户级 hooks：~/.claude/settings.json（SessionStart + UserPromptSubmit）' }
    'zh:claude_hooks_merge_failed' { return '[claude] 警告：settings.json hooks 合并失败（脚本已复制）。请重装或手动编辑 ~/.claude/settings.json' }
    'zh:claude_hooks_python_missing' { return '[claude] 警告：合并脚本执行失败，跳过 settings.json hooks 合并。脚本已复制，请参阅 hooks/dist/README.md' }
    'zh:claude_hooks_scripts_removed' { return '[claude] 已移除用户级 hook 脚本并尝试更新 settings.json' }
    'zh:claude_hooks_stale_json_warning' { return '[claude] 警告：未能自动更新 ~/.claude/settings.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目' }
    'zh:claude_hooks_status' { return "[claude hooks] $($MsgArgs[0]) | $($MsgArgs[1])" }
    'zh:codex_hooks_json_updated' { return '[codex] 已合并用户级 hooks：~/.codex/hooks.json（SessionStart + UserPromptSubmit）并启用 features.hooks=true' }
    'zh:codex_hooks_trust_notice' { return '[codex] 下一步：重启/打开 Codex 后运行 /hooks，review 并 trust 新的 Sangfor hook；未 trust 前 Codex 会跳过这些非托管 hooks' }
    'zh:codex_hooks_merge_failed' { return '[codex] 警告：hooks/config 合并失败（脚本已复制）。请重装或手动编辑 ~/.codex/hooks.json 与 ~/.codex/config.toml' }
    'zh:codex_hooks_python_missing' { return '[codex] 警告：合并脚本执行失败，跳过 hooks/config 合并' }
    'zh:codex_hooks_scripts_removed' { return '[codex] 已移除用户级 hook 脚本并尝试更新 hooks.json' }
    'zh:codex_hooks_stale_json_warning' { return '[codex] 警告：未能自动更新 ~/.codex/hooks.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目' }
    'zh:codex_hooks_status' { return "[codex hooks] $($MsgArgs[0]) | $($MsgArgs[1]) | $($MsgArgs[2])" }
    'zh:gemini_hooks_json_updated' { return '[gemini] 已合并用户级 hooks：~/.gemini/settings.json（SessionStart）' }
    'zh:gemini_hooks_merge_failed' { return '[gemini] 警告：settings.json hooks 合并失败（脚本已复制）。请重装或手动编辑 ~/.gemini/settings.json' }
    'zh:gemini_hooks_python_missing' { return '[gemini] 警告：合并脚本执行失败，跳过 settings.json 合并。脚本已复制，请参阅 hooks/dist/README.md' }
    'zh:gemini_hooks_scripts_removed' { return '[gemini] 已移除用户级 hook 脚本并尝试更新 settings.json' }
    'zh:gemini_hooks_stale_json_warning' { return '[gemini] 警告：未能自动更新 ~/.gemini/settings.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目' }
    'zh:gemini_hooks_status' { return "[gemini hooks] $($MsgArgs[0]) | $($MsgArgs[1])" }
    'zh:copilot_hooks_updated' { return '[copilot] 已安装 instructions：~/.copilot/instructions/sangfor-sop-entry.instructions.md，并清理历史 hook 脚本' }
    'zh:copilot_hooks_merge_failed' { return '[copilot] 警告：instructions 安装失败，请检查路径' }
    'zh:copilot_hooks_scripts_removed' { return '[copilot] 已移除 Sangfor instructions / hooks 文件' }
    'zh:copilot_hooks_status' { return "[copilot instructions] $($MsgArgs[0])" }

    'en:error_unsupported_tool' { return "error: unsupported tool: $($MsgArgs[0])" }
    'en:installed_link' { return "[$($MsgArgs[0])] installed (link): $($MsgArgs[1]) -> $($MsgArgs[2])" }
    'en:installed_dir' { return "[$($MsgArgs[0])] installed (dir/file): $($MsgArgs[1])" }
    'en:not_installed' { return "[$($MsgArgs[0])] not installed" }
    'en:installed_ok' { return "[$($MsgArgs[0])] installed: $($MsgArgs[1]) -> $($MsgArgs[2])" }
    'en:removed_ok' { return "[$($MsgArgs[0])] removed: $($MsgArgs[1])" }
    'en:already_absent' { return "[$($MsgArgs[0])] already absent: $($MsgArgs[1])" }
    'en:error_unsupported_action' { return "error: unsupported action: $($MsgArgs[0])" }
    'en:usage' { return @"
Usage:
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 install
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 uninstall

  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 install cursor|claude|codex|gemini|copilot|all
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 uninstall cursor|claude|codex|gemini|copilot|all

  # language override (optional)
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 --lang zh
  powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 --lang en install cursor

Notes (Windows):
  - Skills: ~/<tool>/skills/sangfor-sop -> repo .claude/skills
  - Hooks: Claude/Codex install SessionStart + UserPromptSubmit; Gemini installs SessionStart; Copilot installs instructions; Cursor installs User Rule only (no hooks)
"@ }
    'en:menu_action' { return 'Choose action:' }
    'en:menu_install' { return '  1) install' }
    'en:menu_uninstall' { return '  2) uninstall' }
    'en:menu_quit' { return '  3) quit' }
    'en:input_1_3' { return 'Input [1-3]' }
    'en:menu_target' { return 'Choose target:' }
    'en:input_1_4' { return 'Input [1-4]' }
    'en:input_1_6' { return 'Input [1-6]' }
    'en:status_title' { return 'Current installation status:' }
    'en:cancelled' { return 'Cancelled.' }
    'en:error_invalid_action' { return "error: invalid action: $($MsgArgs[0])" }
    'en:error_invalid_tool' { return "error: invalid tool: $($MsgArgs[0])" }
    'en:error_invalid_lang' { return "error: invalid lang: $($MsgArgs[0]) (supported: zh|en)" }
    'en:cursor_legacy_hooks_purged' { return '[cursor] purged legacy hooks (User Rule + skills only now)' }
    'en:cursor_hooks_stale_json_warning' { return '[cursor] warning: could not update ~/.cursor/hooks.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually — see hooks/dist/README.md' }
    'en:cursor_user_rule_installed' { return '[cursor] installed User Rule body: ~/.cursor/instructions/sangfor-sop-entry.user-rule.md' }
    'en:cursor_user_rule_sync_hint' { return '[cursor] say in Agent: sync sangfor cursor user rule — to add Settings → User Rules' }
    'en:cursor_user_rule_install_failed' { return '[cursor] warning: User Rule file install failed' }
    'en:cursor_user_rule_removed' { return '[cursor] removed user User Rule file; delete any remaining rule in Cursor Settings → Rules' }
    'en:cursor_config_status' { return "[cursor] $($MsgArgs[0])" }
    'en:claude_hooks_json_updated' { return '[claude] merged user hooks: ~/.claude/settings.json (SessionStart + UserPromptSubmit)' }
    'en:claude_hooks_merge_failed' { return '[claude] warning: settings.json hook merge failed (scripts copied). Reinstall or edit ~/.claude/settings.json manually' }
    'en:claude_hooks_python_missing' { return '[claude] warning: merge script failed; skipped settings.json hook merge. Scripts copied — see hooks/dist/README.md' }
    'en:claude_hooks_scripts_removed' { return '[claude] removed user hook scripts and attempted settings.json update' }
    'en:claude_hooks_stale_json_warning' { return '[claude] warning: could not update ~/.claude/settings.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually' }
    'en:claude_hooks_status' { return "[claude hooks] $($MsgArgs[0]) | $($MsgArgs[1])" }
    'en:codex_hooks_json_updated' { return '[codex] merged user hooks: ~/.codex/hooks.json (SessionStart + UserPromptSubmit) and enabled features.hooks=true' }
    'en:codex_hooks_trust_notice' { return '[codex] next step: restart/open Codex and run /hooks, then review and trust the new Sangfor hooks; Codex skips these non-managed hooks until trusted' }
    'en:codex_hooks_merge_failed' { return '[codex] warning: hooks/config merge failed (scripts copied). Reinstall or edit ~/.codex/hooks.json and ~/.codex/config.toml manually' }
    'en:codex_hooks_python_missing' { return '[codex] warning: merge script failed; skipped hooks/config merge' }
    'en:codex_hooks_scripts_removed' { return '[codex] removed user hook scripts and attempted hooks.json update' }
    'en:codex_hooks_stale_json_warning' { return '[codex] warning: could not update ~/.codex/hooks.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually' }
    'en:codex_hooks_status' { return "[codex hooks] $($MsgArgs[0]) | $($MsgArgs[1]) | $($MsgArgs[2])" }
    'en:gemini_hooks_json_updated' { return '[gemini] merged user hooks: ~/.gemini/settings.json (SessionStart)' }
    'en:gemini_hooks_merge_failed' { return '[gemini] warning: settings.json hook merge failed (scripts copied). Reinstall or edit ~/.gemini/settings.json manually' }
    'en:gemini_hooks_python_missing' { return '[gemini] warning: merge script failed; skipped settings.json merge. Scripts copied — see hooks/dist/README.md' }
    'en:gemini_hooks_scripts_removed' { return '[gemini] removed user hook scripts and attempted settings.json update' }
    'en:gemini_hooks_stale_json_warning' { return '[gemini] warning: could not update ~/.gemini/settings.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually' }
    'en:gemini_hooks_status' { return "[gemini hooks] $($MsgArgs[0]) | $($MsgArgs[1])" }
    'en:copilot_hooks_updated' { return '[copilot] installed instructions: ~/.copilot/instructions/sangfor-sop-entry.instructions.md and cleaned legacy hook scripts' }
    'en:copilot_hooks_merge_failed' { return '[copilot] warning: instructions install failed; check paths' }
    'en:copilot_hooks_scripts_removed' { return '[copilot] removed Sangfor instructions / hook files' }
    'en:copilot_hooks_status' { return "[copilot instructions] $($MsgArgs[0])" }
  }
  return ''
}

function Get-DstRoot([string]$Tool) {
  switch ($Tool) {
    'cursor' { return (Join-Path $HOME '.cursor\skills') }
    'claude' { return (Join-Path $HOME '.claude\skills') }
    'codex'  { return (Join-Path $HOME '.codex\skills') }
    'gemini' { return (Join-Path $HOME '.gemini\skills') }
    'copilot' { return (Join-Path $HOME '.copilot\skills') }
    default  { throw (T 'error_unsupported_tool' @($Tool)) }
  }
}

function Get-DstPath([string]$Tool) {
  return (Join-Path (Get-DstRoot $Tool) $Namespace)
}

function Remove-PathSafe([string]$Path) {
  if (-not (Test-Path $Path)) { return }
  Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
}

function Test-HooksConfigHasSangfor([string]$Raw) {
  if ([string]::IsNullOrWhiteSpace($Raw)) { return $false }
  $markers = [System.Collections.Generic.List[string]]::new()
  if ($script:SangforManifest.marker) { [void]$markers.Add([string]$script:SangforManifest.marker) }
  if ($script:SangforManifest.suiteId) { [void]$markers.Add([string]$script:SangforManifest.suiteId) }
  foreach ($path in @($script:SangforManifest.hookScripts)) {
    if (-not $path) { continue }
    $base = Split-Path -Leaf ($path -replace '/', '\')
    if ($base -and -not $markers.Contains($base)) { [void]$markers.Add($base) }
  }
  foreach ($m in @($script:SangforManifest.configMarkers)) {
    if ($m -and -not $markers.Contains([string]$m)) { [void]$markers.Add([string]$m) }
  }
  foreach ($m in $markers) {
    if ($Raw -like "*$m*") { return $true }
  }
  return $false
}

function Get-HookStatusLabel([string]$Kind, [string]$State, [string]$Name = '') {
  $k = "$($script:UiLang):${Kind}:${State}"
  switch ($k) {
    'zh:scripts:ok' { return '脚本:已安装' }
    'zh:scripts:missing' { return '脚本:未完整' }
    'zh:config:ok' { return "${Name}:已合并" }
    'zh:config:missing' { return "${Name}:未合并" }
    'zh:feature:ok' { return 'hooks:已启用' }
    'zh:feature:missing' { return 'hooks:未启用' }
    'zh:instructions:ok' { return 'instructions:已安装' }
    'zh:instructions:missing' { return 'instructions:未安装' }
    'en:scripts:ok' { return 'scripts:installed' }
    'en:scripts:missing' { return 'scripts:incomplete' }
    'en:config:ok' { return "${Name}:merged" }
    'en:config:missing' { return "${Name}:not merged" }
    'en:feature:ok' { return 'hooks:enabled' }
    'en:feature:missing' { return 'hooks:not enabled' }
    'en:instructions:ok' { return 'instructions:installed' }
    'en:instructions:missing' { return 'instructions:missing' }
    default { return "${Kind}:${State}" }
  }
}

function Copy-SangforHookScripts([string]$DstDir) {
  $srcDir = Join-Path $RepoRoot 'hooks'
  Remove-RetiredDescriptorHookScripts $DstDir $ManifestPath $script:SangforHookFiles
  foreach ($f in $script:SangforLegacyHookFiles) {
    if ([string]::IsNullOrWhiteSpace($f)) { continue }
    Remove-Item -LiteralPath (Join-Path $DstDir ($f -replace '/', '\')) -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path (Join-Path $DstDir 'lib') ($f -replace '/', '\')) -Force -ErrorAction SilentlyContinue
  }
  foreach ($f in $script:SangforHookFiles) {
    $dest = Join-Path $DstDir ($f -replace '/', '\')
    $parent = Split-Path -Parent $dest
    if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    Copy-Item -LiteralPath (Join-Path $srcDir ($f -replace '/', '\')) -Destination $dest -Force
  }
}

function Remove-SangforHookScripts([string]$DstDir) {
  if (-not (Remove-AllDescriptorHookScripts $DstDir $ManifestPath)) {
    foreach ($f in $script:SangforHookFiles) {
      Remove-Item -LiteralPath (Join-Path $DstDir ($f -replace '/', '\')) -Force -ErrorAction SilentlyContinue
    }
  }
  foreach ($f in $script:SangforLegacyHookFiles) {
    if ([string]::IsNullOrWhiteSpace($f)) { continue }
    Remove-Item -LiteralPath (Join-Path $DstDir ($f -replace '/', '\')) -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path (Join-Path $DstDir 'lib') ($f -replace '/', '\')) -Force -ErrorAction SilentlyContinue
  }
  Remove-EmptyHooksLibDir $DstDir
  if ((Test-Path -LiteralPath $DstDir) -and -not (Get-ChildItem -LiteralPath $DstDir -ErrorAction SilentlyContinue)) {
    Remove-Item -LiteralPath $DstDir -Force -ErrorAction SilentlyContinue
  }
}

function Invoke-SangforHooksMerge([string]$Action, [string]$Platform) {
  $merge = Join-Path $RepoRoot 'hooks\merge-sangfor-hooks.ps1'
  & $merge $Action -Platform $Platform
  if (-not $?) { return $false }
  if ($null -ne $LASTEXITCODE -and $LASTEXITCODE -ne 0) { return $false }
  return $true
}

function Install-CursorUserRule {
  $script = Join-Path $RepoRoot 'hooks\lib\install-cursor-user-rule.ps1'
  try {
    & $script install
    Write-Host (T 'cursor_user_rule_installed')
    Write-Host (T 'cursor_user_rule_sync_hint')
  } catch {
    Write-Host (T 'cursor_user_rule_install_failed')
  }
}

function Uninstall-CursorUserRule {
  $script = Join-Path $RepoRoot 'hooks\lib\install-cursor-user-rule.ps1'
  try {
    & $script uninstall
  } catch {
    # continue
  }
  Write-Host (T 'cursor_user_rule_removed')
}

function Install-SangforCursorConfig {
  Install-CursorUserRule
  Remove-CursorLegacyHooks
}

function Remove-CursorLegacyHooks {
  if (-not (Invoke-SangforHooksMerge 'uninstall' 'cursor')) {
    Write-Host (T 'cursor_hooks_stale_json_warning')
  }
  $dstDir = Join-Path $HOME '.cursor\hooks'
  Remove-SangforHookScripts $dstDir
  Write-Host (T 'cursor_legacy_hooks_purged')
}

function Uninstall-SangforCursorConfig {
  Remove-CursorLegacyHooks
  Uninstall-CursorUserRule
}

function Install-SangforClaudeHooks {
  $dstDir = Join-Path $HOME '.claude\hooks'
  Copy-SangforHookScripts $dstDir
  if (Invoke-SangforHooksMerge 'install' 'claude') {
    Write-Host (T 'claude_hooks_json_updated')
  } else {
    Write-Host (T 'claude_hooks_merge_failed')
  }
}

function Uninstall-SangforClaudeHooks {
  if (-not (Invoke-SangforHooksMerge 'uninstall' 'claude')) {
    Write-Host (T 'claude_hooks_stale_json_warning')
  }
  $dstDir = Join-Path $HOME '.claude\hooks'
  Remove-SangforHookScripts $dstDir
  Write-Host (T 'claude_hooks_scripts_removed')
}

function Enable-CodexHooksFeature {
  $path = Join-Path $HOME '.codex\config.toml'
  if (-not (Test-Path -LiteralPath $path)) {
    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    Set-Content -LiteralPath $path -Value "[features]`nhooks = true`n" -Encoding UTF8
    return
  }

  $lines = Get-Content -LiteralPath $path -Encoding UTF8
  $out = New-Object System.Collections.Generic.List[string]
  $inFeatures = $false
  $featuresSeen = $false
  $wrote = $false

  foreach ($line in $lines) {
    if ($line -match '^\s*\[(.+)\]\s*$') {
      if ($inFeatures -and -not $wrote) {
        $out.Add('hooks = true')
        $wrote = $true
      }
      $inFeatures = ($Matches[1].Trim() -eq 'features')
      if ($inFeatures) { $featuresSeen = $true }
      $out.Add($line)
      continue
    }
    if ($inFeatures -and $line -match '^\s*(hooks|codex_hooks)\s*=') {
      if (-not $wrote) {
        $out.Add('hooks = true')
        $wrote = $true
      }
      continue
    }
    $out.Add($line)
  }

  if ($inFeatures -and -not $wrote) {
    $out.Add('hooks = true')
    $wrote = $true
  }

  if (-not $featuresSeen) {
    if ($out.Count -gt 0 -and $out[$out.Count - 1] -ne '') { $out.Add('') }
    $out.Add('[features]')
    $out.Add('hooks = true')
  }

  ($out -join "`n") + "`n" | Set-Content -LiteralPath $path -Encoding UTF8
}

function Install-SangforCodexHooks {
  $dstDir = Join-Path $HOME '.codex\hooks'
  Copy-SangforHookScripts $dstDir
  if (Invoke-SangforHooksMerge 'install' 'codex') {
    Enable-CodexHooksFeature
    Write-Host (T 'codex_hooks_json_updated')
    Write-Host (T 'codex_hooks_trust_notice')
  } else {
    Write-Host (T 'codex_hooks_merge_failed')
  }
}

function Uninstall-SangforCodexHooks {
  if (-not (Invoke-SangforHooksMerge 'uninstall' 'codex')) {
    Write-Host (T 'codex_hooks_stale_json_warning')
  }
  $dstDir = Join-Path $HOME '.codex\hooks'
  Remove-SangforHookScripts $dstDir
  Write-Host (T 'codex_hooks_scripts_removed')
}

function Install-SangforGeminiHooks {
  $dstDir = Join-Path $HOME '.gemini\hooks'
  Copy-SangforHookScripts $dstDir
  if (Invoke-SangforHooksMerge 'install' 'gemini') {
    Write-Host (T 'gemini_hooks_json_updated')
  } else {
    Write-Host (T 'gemini_hooks_merge_failed')
  }
}

function Uninstall-SangforGeminiHooks {
  if (-not (Invoke-SangforHooksMerge 'uninstall' 'gemini')) {
    Write-Host (T 'gemini_hooks_stale_json_warning')
  }
  $dstDir = Join-Path $HOME '.gemini\hooks'
  Remove-SangforHookScripts $dstDir
  Write-Host (T 'gemini_hooks_scripts_removed')
}

function Install-SangforCopilotHooks {
  if (Invoke-SangforHooksMerge 'install' 'copilot') {
    Remove-SangforHookScripts (Join-Path $HOME '.copilot\hooks')
    Write-Host (T 'copilot_hooks_updated')
  } else {
    Write-Host (T 'copilot_hooks_merge_failed')
  }
}

function Uninstall-SangforCopilotHooks {
  if (-not (Invoke-SangforHooksMerge 'uninstall' 'copilot')) {
    # continue
  }
  Remove-SangforHookScripts (Join-Path $HOME '.copilot\hooks')
  Write-Host (T 'copilot_hooks_scripts_removed')
}

function Show-CursorConfigStatus {
  $userRule = Join-Path $HOME '.cursor\instructions\sangfor-sop-entry.user-rule.md'
  $r = Get-HookStatusLabel 'user-rule' ($(if (Test-Path $userRule) { 'ok' } else { 'missing' }))
  Write-Host (T 'cursor_config_status' @("user-rule: $r"))
}

function Show-ClaudeHooksStatus {
  $hooksDir = Join-Path $HOME '.claude\hooks'
  $hookCmd = Join-Path $hooksDir 'sangfor-sop-run-hook.cmd'
  $hookSession = Join-Path $hooksDir 'sangfor-sop-session-start'
  $settingsJson = Join-Path $HOME '.claude\settings.json'
  $scriptsOk = (Test-Path $hookCmd) -and (Test-Path $hookSession)
  $s = Get-HookStatusLabel 'scripts' ($(if ($scriptsOk) { 'ok' } else { 'missing' }))
  $raw = if (Test-Path $settingsJson) { Get-Content -LiteralPath $settingsJson -Raw -ErrorAction SilentlyContinue } else { '' }
  $j = Get-HookStatusLabel 'config' ($(if (Test-HooksConfigHasSangfor $raw) { 'ok' } else { 'missing' })) 'settings.json'
  Write-Host (T 'claude_hooks_status' @($s, $j))
}

function Show-CodexHooksStatus {
  $hooksDir = Join-Path $HOME '.codex\hooks'
  $hookCmd = Join-Path $hooksDir 'sangfor-sop-run-hook.cmd'
  $hookSession = Join-Path $hooksDir 'sangfor-sop-session-start'
  $hooksJson = Join-Path $HOME '.codex\hooks.json'
  $configToml = Join-Path $HOME '.codex\config.toml'
  $scriptsOk = (Test-Path $hookCmd) -and (Test-Path $hookSession)
  $s = Get-HookStatusLabel 'scripts' ($(if ($scriptsOk) { 'ok' } else { 'missing' }))
  $raw = if (Test-Path $hooksJson) { Get-Content -LiteralPath $hooksJson -Raw -ErrorAction SilentlyContinue } else { '' }
  $j = Get-HookStatusLabel 'config' ($(if (Test-HooksConfigHasSangfor $raw) { 'ok' } else { 'missing' })) 'hooks.json'
  $toml = if (Test-Path $configToml) { Get-Content -LiteralPath $configToml -Raw -ErrorAction SilentlyContinue } else { '' }
  $f = Get-HookStatusLabel 'feature' ($(if ($toml -match '(?m)^\s*(hooks|codex_hooks)\s*=\s*true') { 'ok' } else { 'missing' })) 'features.hooks'
  Write-Host (T 'codex_hooks_status' @($s, $j, $f))
}

function Show-GeminiHooksStatus {
  $hooksDir = Join-Path $HOME '.gemini\hooks'
  $hookCmd = Join-Path $hooksDir 'sangfor-sop-run-hook.cmd'
  $hookSession = Join-Path $hooksDir 'sangfor-sop-session-start'
  $settingsJson = Join-Path $HOME '.gemini\settings.json'
  $scriptsOk = (Test-Path $hookCmd) -and (Test-Path $hookSession)
  $s = Get-HookStatusLabel 'scripts' ($(if ($scriptsOk) { 'ok' } else { 'missing' }))
  $raw = if (Test-Path $settingsJson) { Get-Content -LiteralPath $settingsJson -Raw -ErrorAction SilentlyContinue } else { '' }
  $j = Get-HookStatusLabel 'config' ($(if (Test-HooksConfigHasSangfor $raw) { 'ok' } else { 'missing' })) 'settings.json'
  Write-Host (T 'gemini_hooks_status' @($s, $j))
}

function Show-CopilotHooksStatus {
  $inst = Join-Path $HOME '.copilot\instructions\sangfor-sop-entry.instructions.md'
  $i = Get-HookStatusLabel 'instructions' ($(if (Test-Path $inst) { 'ok' } else { 'missing' }))
  Write-Host (T 'copilot_hooks_status' @($i))
}

function Install-One([string]$Tool) {
  $dstRoot = Get-DstRoot $Tool
  $dstPath = Get-DstPath $Tool

  New-Item -ItemType Directory -Force -Path $dstRoot | Out-Null
  Remove-PathSafe $dstPath

  # Prefer junction for better Windows compatibility (less privilege requirement than symlink).
  New-Item -ItemType Junction -Path $dstPath -Target $SrcSkills | Out-Null
  Write-Host (T 'installed_ok' @($Tool, $dstPath, $SrcSkills))
  if ($Tool -eq 'cursor') {
    Install-SangforCursorConfig
  } elseif ($Tool -eq 'claude') {
    Install-SangforClaudeHooks
  } elseif ($Tool -eq 'codex') {
    Install-SangforCodexHooks
  } elseif ($Tool -eq 'gemini') {
    Install-SangforGeminiHooks
  } elseif ($Tool -eq 'copilot') {
    Install-SangforCopilotHooks
  }
}

function Uninstall-One([string]$Tool) {
  if ($Tool -eq 'cursor') {
    Uninstall-SangforCursorConfig
  } elseif ($Tool -eq 'claude') {
    Uninstall-SangforClaudeHooks
  } elseif ($Tool -eq 'codex') {
    Uninstall-SangforCodexHooks
  } elseif ($Tool -eq 'gemini') {
    Uninstall-SangforGeminiHooks
  } elseif ($Tool -eq 'copilot') {
    Uninstall-SangforCopilotHooks
  }
  $dstPath = Get-DstPath $Tool
  if (Test-Path $dstPath) {
    Remove-PathSafe $dstPath
    Write-Host (T 'removed_ok' @($Tool, $dstPath))
  } else {
    Write-Host (T 'already_absent' @($Tool, $dstPath))
  }
}

function Status-One([string]$Tool) {
  $dstPath = Get-DstPath $Tool
  if (Test-Path $dstPath) {
    $item = Get-Item -LiteralPath $dstPath -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
      $target = $item.Target
      if ($target -is [array]) { $target = $target[0] }
      Write-Host (T 'installed_link' @($Tool, $dstPath, $target))
    } else {
      Write-Host (T 'installed_dir' @($Tool, $dstPath))
    }
  } else {
    Write-Host (T 'not_installed' @($Tool))
  }
  if ($Tool -eq 'cursor') {
    Show-CursorConfigStatus
  } elseif ($Tool -eq 'claude') {
    Show-ClaudeHooksStatus
  } elseif ($Tool -eq 'codex') {
    Show-CodexHooksStatus
  } elseif ($Tool -eq 'gemini') {
    Show-GeminiHooksStatus
  } elseif ($Tool -eq 'copilot') {
    Show-CopilotHooksStatus
  }
}

function Resolve-Tools([string]$ToolArg) {
  if ($ToolArg -eq 'all') { return @('cursor', 'claude', 'codex', 'gemini', 'copilot') }
  return @($ToolArg)
}

function Invoke-Action([string]$Action, [string]$ToolArg) {
  $tools = Resolve-Tools $ToolArg
  foreach ($tool in $tools) {
    switch ($Action) {
      'install'   { Install-One $tool }
      'uninstall' { Uninstall-One $tool }
      default     { throw (T 'error_unsupported_action' @($Action)) }
    }
  }
}

function Show-Usage {
  Write-Host (T 'usage')
}

function Pick-Action {
  Write-Host (T 'menu_action')
  Write-Host (T 'menu_install')
  Write-Host (T 'menu_uninstall')
  Write-Host (T 'menu_quit')
  $choice = Read-Host (T 'input_1_3')
  switch ($choice) {
    '1' { return 'install' }
    '2' { return 'uninstall' }
    '3' { return 'quit' }
    default { return 'quit' }
  }
}

function Pick-Tool {
  Write-Host (T 'menu_target')
  Write-Host '  1) cursor'
  Write-Host '  2) claude'
  Write-Host '  3) codex'
  Write-Host '  4) gemini'
  Write-Host '  5) copilot'
  Write-Host '  6) all'
  $choice = Read-Host (T 'input_1_6')
  switch ($choice) {
    '1' { return 'cursor' }
    '2' { return 'claude' }
    '3' { return 'codex' }
    '4' { return 'gemini' }
    '5' { return 'copilot' }
    '6' { return 'all' }
    default { return 'all' }
  }
}

$remaining = New-Object System.Collections.Generic.List[string]
for ($i = 0; $i -lt $args.Count; $i++) {
  $arg = $args[$i]
  if ($arg -eq '--lang') {
    if ($i + 1 -ge $args.Count) {
      Write-Error (T 'error_invalid_lang' @(''))
      exit 1
    }
    $script:LangOverride = $args[$i + 1]
    $i++
    continue
  }
  if ($arg -like '--lang=*') {
    $script:LangOverride = $arg.Substring(7)
    continue
  }
  [void]$remaining.Add($arg)
}

if (-not [string]::IsNullOrWhiteSpace($script:LangOverride)) {
  $script:LangOverride = $script:LangOverride.ToLowerInvariant()
  if ($script:LangOverride -notin @('zh', 'en')) {
    Write-Error (T 'error_invalid_lang' @($script:LangOverride))
    exit 1
  }
}

$script:UiLang = Get-UiLang

$Action = if ($remaining.Count -ge 1) { $remaining[0].ToLowerInvariant() } else { '' }
$Tool = if ($remaining.Count -ge 2) { $remaining[1].ToLowerInvariant() } else { '' }

if ([string]::IsNullOrWhiteSpace($Action)) {
  Write-Host (T 'status_title')
  Status-One 'cursor'
  Status-One 'claude'
  Status-One 'codex'
  Status-One 'gemini'
  Status-One 'copilot'
  Write-Host ''
  $Action = Pick-Action
}

if ($Action -eq 'quit') {
  Write-Host (T 'cancelled')
  exit 0
}

if ($Action -in @('-h', '--help', 'help')) {
  Show-Usage
  exit 0
}

if ($Action -notin @('install', 'uninstall')) {
  Write-Error (T 'error_invalid_action' @($Action))
  Show-Usage
  exit 1
}

if ([string]::IsNullOrWhiteSpace($Tool)) {
  $Tool = Pick-Tool
}

if ($Tool -notin @('cursor', 'claude', 'codex', 'gemini', 'copilot', 'all')) {
  Write-Error (T 'error_invalid_tool' @($Tool))
  Show-Usage
  exit 1
}

Invoke-Action -Action $Action -ToolArg $Tool
