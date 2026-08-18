#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SRC_SKILLS="$REPO_ROOT/.claude/skills"
NAMESPACE="sangfor-sop"
UI_LANG="en"
LANG_OVERRIDE=""

if [ ! -d "$SRC_SKILLS" ]; then
  echo "error: skills source not found: $SRC_SKILLS" >&2
  exit 1
fi

detect_lang() {
  local raw
  if [ -n "$LANG_OVERRIDE" ]; then
    raw="$LANG_OVERRIDE"
  else
    raw="${LANG:-${LC_MESSAGES:-${LC_ALL:-en}}}"
  fi
  raw="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]')"
  case "$raw" in
    zh*|*zh_cn*|*zh-hans*|*zh_hant*|*chinese*)
      UI_LANG="zh"
      ;;
    *)
      UI_LANG="en"
      ;;
  esac
}

t() {
  case "$UI_LANG:$1" in
    zh:error_unsupported_tool) echo "错误：不支持的工具：$2" ;;
    zh:installed_symlink) echo "[$2] 已安装（软链接）：$3 -> $4" ;;
    zh:installed_dir) echo "[$2] 已安装（目录/文件）：$3" ;;
    zh:not_installed) echo "[$2] 未安装" ;;
    zh:installed_ok) echo "[$2] 安装完成：$3 -> $4" ;;
    zh:removed_ok) echo "[$2] 已卸载：$3" ;;
    zh:already_absent) echo "[$2] 已是未安装：$3" ;;
    zh:error_unsupported_action) echo "错误：不支持的动作：$2" ;;
    zh:menu_action) echo "请选择操作：" ;;
    zh:menu_install) echo "  1) 安装" ;;
    zh:menu_uninstall) echo "  2) 卸载" ;;
    zh:menu_quit) echo "  3) 退出" ;;
    zh:input_1_3) echo "输入 [1-3]: " ;;
    zh:menu_target) echo "请选择目标工具：" ;;
    zh:input_1_4) echo "输入 [1-4]: " ;;
    zh:input_1_6) echo "输入 [1-6]: " ;;
    zh:usage) cat <<'USAGE_ZH'
用法：
  bash scripts/bash/sangfor-sop.sh                     # 交互模式
  bash scripts/bash/sangfor-sop.sh install            # 交互选择工具
  bash scripts/bash/sangfor-sop.sh uninstall          # 交互选择工具

  bash scripts/bash/sangfor-sop.sh install cursor
  bash scripts/bash/sangfor-sop.sh install claude
  bash scripts/bash/sangfor-sop.sh install codex
  bash scripts/bash/sangfor-sop.sh install gemini
  bash scripts/bash/sangfor-sop.sh install copilot
  bash scripts/bash/sangfor-sop.sh install all

  bash scripts/bash/sangfor-sop.sh uninstall cursor
  bash scripts/bash/sangfor-sop.sh uninstall claude
  bash scripts/bash/sangfor-sop.sh uninstall codex
  bash scripts/bash/sangfor-sop.sh uninstall gemini
  bash scripts/bash/sangfor-sop.sh uninstall copilot
  bash scripts/bash/sangfor-sop.sh uninstall all

  # 语言覆盖（可选）
  bash scripts/bash/sangfor-sop.sh --lang zh
  bash scripts/bash/sangfor-sop.sh --lang en install cursor

说明（macOS/Linux）：
  - 技能：~/<工具>/skills/sangfor-sop -> 本仓库 .claude/skills
  - 钩子：Claude/Codex 安装 SessionStart + UserPromptSubmit；Gemini 安装 SessionStart；Copilot 安装 instructions；Cursor 仅装用户级 User Rule（无 hook）
USAGE_ZH
      ;;
    zh:status_title) echo "当前安装状态：" ;;
    zh:cancelled) echo "已取消。" ;;
    zh:error_invalid_action) echo "错误：非法动作：$2" ;;
    zh:error_invalid_tool) echo "错误：非法工具：$2" ;;
    zh:error_invalid_lang) echo "错误：非法语言参数：$2（仅支持 zh 或 en）" ;;
    zh:cursor_legacy_hooks_purged) echo "[cursor] 已清理历史 hook（现仅 User Rule + skills）" ;;
    zh:cursor_user_rule_installed) echo "[cursor] 已安装 User Rule 正文：~/.cursor/instructions/sangfor-sop-entry.user-rule.md" ;;
    zh:cursor_user_rule_sync_hint) echo "[cursor] 请在 Agent 中说「同步 sangfor cursor user rule」以写入 Settings → User Rules" ;;
    zh:cursor_user_rule_install_failed) echo "[cursor] 警告：User Rule 文件安装失败" ;;
    zh:cursor_user_rule_removed) echo "[cursor] 已移除用户级 User Rule 文件；若 Settings 中仍有规则请手动删除" ;;
    zh:cursor_hooks_stale_json_warning) echo "[cursor] 警告：未能自动更新 ~/.cursor/hooks.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目，见 hooks/dist/README.md" ;;
    zh:cursor_config_status) echo "[cursor] $2" ;;
    zh:claude_hooks_json_updated) echo "[claude] 已合并用户级 hooks：~/.claude/settings.json（SessionStart + UserPromptSubmit）" ;;
    zh:claude_hooks_merge_failed) echo "[claude] 警告：settings.json hooks 合并失败（已复制脚本）。请重装或手动编辑 ~/.claude/settings.json" ;;
    zh:claude_hooks_python_missing) echo "[claude] 警告：未找到 awk，跳过 settings.json hooks 合并。脚本已复制，请参阅 hooks/dist/README.md" ;;
    zh:claude_hooks_scripts_removed) echo "[claude] 已移除用户级 hook 脚本并尝试更新 settings.json" ;;
    zh:claude_hooks_stale_json_warning) echo "[claude] 警告：未能自动更新 ~/.claude/settings.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目" ;;
    zh:claude_hooks_status) echo "[claude hooks] $2 | $3" ;;
    zh:codex_hooks_json_updated) echo "[codex] 已合并用户级 hooks：~/.codex/hooks.json（SessionStart + UserPromptSubmit）并启用 features.hooks=true" ;;
    zh:codex_hooks_trust_notice) echo "[codex] 下一步：重启/打开 Codex 后运行 /hooks，review 并 trust 新的 Sangfor hook；未 trust 前 Codex 会跳过这些非托管 hooks" ;;
    zh:codex_hooks_merge_failed) echo "[codex] 警告：hooks/config 合并失败（脚本已复制）。请重装或手动编辑 ~/.codex/hooks.json 与 ~/.codex/config.toml" ;;
    zh:codex_hooks_python_missing) echo "[codex] 警告：未找到 awk，跳过 hooks/config 合并。脚本已复制，请参阅 hooks/README.md" ;;
    zh:codex_hooks_scripts_removed) echo "[codex] 已移除用户级 hook 脚本并尝试更新 hooks.json" ;;
    zh:codex_hooks_stale_json_warning) echo "[codex] 警告：未能自动更新 ~/.codex/hooks.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目" ;;
    zh:codex_hooks_status) echo "[codex hooks] $2 | $3 | $4" ;;
    zh:gemini_hooks_json_updated) echo "[gemini] 已合并用户级 hooks：~/.gemini/settings.json（SessionStart）" ;;
    zh:gemini_hooks_merge_failed) echo "[gemini] 警告：settings.json hooks 合并失败（已复制脚本）。请重装或手动编辑 ~/.gemini/settings.json" ;;
    zh:gemini_hooks_python_missing) echo "[gemini] 警告：未找到 awk，跳过 settings.json 合并。脚本已复制，请参阅 hooks/dist/README.md" ;;
    zh:gemini_hooks_scripts_removed) echo "[gemini] 已移除用户级 hook 脚本并尝试更新 settings.json" ;;
    zh:gemini_hooks_stale_json_warning) echo "[gemini] 警告：未能自动更新 ~/.gemini/settings.json。请手动移除含 sangfor-sop-run-hook.cmd 的条目" ;;
    zh:gemini_hooks_status) echo "[gemini hooks] $2 | $3" ;;
    zh:copilot_hooks_updated) echo "[copilot] 已安装 instructions：~/.copilot/instructions/sangfor-sop-entry.instructions.md，并清理历史 hook 脚本" ;;
    zh:copilot_hooks_merge_failed) echo "[copilot] 警告：instructions 安装失败" ;;
    zh:copilot_hooks_scripts_removed) echo "[copilot] 已移除 Sangfor instructions / hooks 文件" ;;
    zh:copilot_hooks_status) echo "[copilot instructions] $2" ;;

    en:error_unsupported_tool) echo "error: unsupported tool: $2" ;;
    en:installed_symlink) echo "[$2] installed (symlink): $3 -> $4" ;;
    en:installed_dir) echo "[$2] installed (dir/file): $3" ;;
    en:not_installed) echo "[$2] not installed" ;;
    en:installed_ok) echo "[$2] installed: $3 -> $4" ;;
    en:removed_ok) echo "[$2] removed: $3" ;;
    en:already_absent) echo "[$2] already absent: $3" ;;
    en:error_unsupported_action) echo "error: unsupported action: $2" ;;
    en:menu_action) echo "Choose action:" ;;
    en:menu_install) echo "  1) install" ;;
    en:menu_uninstall) echo "  2) uninstall" ;;
    en:menu_quit) echo "  3) quit" ;;
    en:input_1_3) echo "Input [1-3]: " ;;
    en:menu_target) echo "Choose target:" ;;
    en:input_1_4) echo "Input [1-4]: " ;;
    en:input_1_6) echo "Input [1-6]: " ;;
    en:usage) cat <<'USAGE_EN'
Usage:
  bash scripts/bash/sangfor-sop.sh                     # interactive
  bash scripts/bash/sangfor-sop.sh install            # interactive tool selection
  bash scripts/bash/sangfor-sop.sh uninstall          # interactive tool selection

  bash scripts/bash/sangfor-sop.sh install cursor
  bash scripts/bash/sangfor-sop.sh install claude
  bash scripts/bash/sangfor-sop.sh install codex
  bash scripts/bash/sangfor-sop.sh install gemini
  bash scripts/bash/sangfor-sop.sh install copilot
  bash scripts/bash/sangfor-sop.sh install all

  bash scripts/bash/sangfor-sop.sh uninstall cursor
  bash scripts/bash/sangfor-sop.sh uninstall claude
  bash scripts/bash/sangfor-sop.sh uninstall codex
  bash scripts/bash/sangfor-sop.sh uninstall gemini
  bash scripts/bash/sangfor-sop.sh uninstall copilot
  bash scripts/bash/sangfor-sop.sh uninstall all

  # language override (optional)
  bash scripts/bash/sangfor-sop.sh --lang zh
  bash scripts/bash/sangfor-sop.sh --lang en install cursor

Notes (macOS/Linux):
  - Skills: ~/<tool>/skills/sangfor-sop -> repo .claude/skills
  - Hooks: Claude/Codex install SessionStart + UserPromptSubmit; Gemini installs SessionStart; Copilot installs instructions; Cursor installs User Rule only (no hooks)
USAGE_EN
      ;;
    en:status_title) echo "Current installation status:" ;;
    en:cancelled) echo "Cancelled." ;;
    en:error_invalid_action) echo "error: invalid action: $2" ;;
    en:error_invalid_tool) echo "error: invalid tool: $2" ;;
    en:error_invalid_lang) echo "error: invalid lang: $2 (supported: zh|en)" ;;
    en:cursor_legacy_hooks_purged) echo "[cursor] purged legacy hooks (User Rule + skills only now)" ;;
    en:cursor_user_rule_installed) echo "[cursor] installed User Rule body: ~/.cursor/instructions/sangfor-sop-entry.user-rule.md" ;;
    en:cursor_user_rule_sync_hint) echo "[cursor] say in Agent: sync sangfor cursor user rule — to add Settings → User Rules" ;;
    en:cursor_user_rule_install_failed) echo "[cursor] warning: User Rule file install failed" ;;
    en:cursor_user_rule_removed) echo "[cursor] removed user User Rule file; delete any remaining rule in Cursor Settings → Rules" ;;
    en:cursor_hooks_stale_json_warning) echo "[cursor] warning: could not update ~/.cursor/hooks.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually — see hooks/dist/README.md" ;;
    en:cursor_config_status) echo "[cursor] $2" ;;
    en:claude_hooks_json_updated) echo "[claude] merged user hooks: ~/.claude/settings.json (SessionStart + UserPromptSubmit)" ;;
    en:claude_hooks_merge_failed) echo "[claude] warning: settings.json hook merge failed (scripts copied). Reinstall or edit ~/.claude/settings.json manually" ;;
    en:claude_hooks_python_missing) echo "[claude] warning: awk not found; skipped settings.json hook merge. Scripts copied — see hooks/dist/README.md" ;;
    en:claude_hooks_scripts_removed) echo "[claude] removed user hook scripts and attempted settings.json update" ;;
    en:claude_hooks_stale_json_warning) echo "[claude] warning: could not update ~/.claude/settings.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually" ;;
    en:claude_hooks_status) echo "[claude hooks] $2 | $3" ;;
    en:codex_hooks_json_updated) echo "[codex] merged user hooks: ~/.codex/hooks.json (SessionStart + UserPromptSubmit) and enabled features.hooks=true" ;;
    en:codex_hooks_trust_notice) echo "[codex] next step: restart/open Codex and run /hooks, then review and trust the new Sangfor hooks; Codex skips these non-managed hooks until trusted" ;;
    en:codex_hooks_merge_failed) echo "[codex] warning: hooks/config merge failed (scripts copied). Reinstall or edit ~/.codex/hooks.json and ~/.codex/config.toml manually" ;;
    en:codex_hooks_python_missing) echo "[codex] warning: awk not found; skipped hooks/config merge. Scripts copied — see hooks/README.md" ;;
    en:codex_hooks_scripts_removed) echo "[codex] removed user hook scripts and attempted hooks.json update" ;;
    en:codex_hooks_stale_json_warning) echo "[codex] warning: could not update ~/.codex/hooks.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually" ;;
    en:codex_hooks_status) echo "[codex hooks] $2 | $3 | $4" ;;
    en:gemini_hooks_json_updated) echo "[gemini] merged user hooks: ~/.gemini/settings.json (SessionStart)" ;;
    en:gemini_hooks_merge_failed) echo "[gemini] warning: settings.json hook merge failed (scripts copied). Reinstall or edit ~/.gemini/settings.json manually" ;;
    en:gemini_hooks_python_missing) echo "[gemini] warning: awk not found; skipped settings.json merge. Scripts copied — see hooks/dist/README.md" ;;
    en:gemini_hooks_scripts_removed) echo "[gemini] removed user hook scripts and attempted settings.json update" ;;
    en:gemini_hooks_stale_json_warning) echo "[gemini] warning: could not update ~/.gemini/settings.json automatically. Remove entries containing sangfor-sop-run-hook.cmd manually" ;;
    en:gemini_hooks_status) echo "[gemini hooks] $2 | $3" ;;
    en:copilot_hooks_updated) echo "[copilot] installed instructions: ~/.copilot/instructions/sangfor-sop-entry.instructions.md and cleaned legacy hook scripts" ;;
    en:copilot_hooks_merge_failed) echo "[copilot] warning: instructions install failed" ;;
    en:copilot_hooks_scripts_removed) echo "[copilot] removed Sangfor instructions / hook files" ;;
    en:copilot_hooks_status) echo "[copilot instructions] $2" ;;
  esac
}

hook_status_lbl() {
  local kind="$1" state="$2" name="${3:-}"
  case "$UI_LANG:${kind}:${state}" in
    zh:scripts:ok) printf '%s' "脚本:已安装" ;;
    zh:scripts:missing) printf '%s' "脚本:未完整" ;;
    zh:config:ok) printf '%s' "${name}:已合并" ;;
    zh:config:missing) printf '%s' "${name}:未合并" ;;
    zh:feature:ok) printf '%s' "hooks:已启用" ;;
    zh:feature:missing) printf '%s' "hooks:未启用" ;;
    zh:instructions:ok) printf '%s' "instructions:已安装" ;;
    zh:instructions:missing) printf '%s' "instructions:未安装" ;;
    en:scripts:ok) printf '%s' "scripts:installed" ;;
    en:scripts:missing) printf '%s' "scripts:incomplete" ;;
    en:config:ok) printf '%s' "${name}:merged" ;;
    en:config:missing) printf '%s' "${name}:not merged" ;;
    en:feature:ok) printf '%s' "hooks:enabled" ;;
    en:feature:missing) printf '%s' "hooks:not enabled" ;;
    en:instructions:ok) printf '%s' "instructions:installed" ;;
    en:instructions:missing) printf '%s' "instructions:missing" ;;
  esac
}

dst_root_for() {
  case "$1" in
    cursor) echo "$HOME/.cursor/skills" ;;
    claude) echo "$HOME/.claude/skills" ;;
    codex)  echo "$HOME/.codex/skills" ;;
    gemini) echo "$HOME/.gemini/skills" ;;
    copilot) echo "$HOME/.copilot/skills" ;;
    *)
      t error_unsupported_tool "$1" >&2
      exit 1
      ;;
  esac
}

dst_path_for() {
  local tool="$1"
  echo "$(dst_root_for "$tool")/$NAMESPACE"
}

# Hook script list: hooks/manifest.json hookScripts (SSOT).
HOOK_SCRIPTS_LIST="$REPO_ROOT/hooks/lib/hook-scripts-from-manifest.sh"
HOOKS_MANIFEST="$REPO_ROOT/hooks/manifest.json"
DESCRIPTOR_HOOK_LIB="$REPO_ROOT/hooks/lib/descriptor-hook-scripts.sh"
# shellcheck source=hooks/lib/descriptor-hook-scripts.sh
source "$DESCRIPTOR_HOOK_LIB"

READ_CONFIG_MARKERS="$REPO_ROOT/hooks/lib/read-config-markers.sh"

load_manifest_hook_scripts() {
  bash "$HOOK_SCRIPTS_LIST"
}

load_legacy_hook_script_names() {
  sed -n '/"legacyConfigMarkers"/,/]/p' "$HOOKS_MANIFEST" \
    | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p' || true
}

hooks_config_has_sangfor() {
  local config="$1" m
  local -a rg_args=()
  [[ -f "$config" ]] || return 1
  while IFS= read -r m; do
    [[ -z "$m" ]] && continue
    rg_args+=(-e "$m")
  done < <(bash "$READ_CONFIG_MARKERS" "$HOOKS_MANIFEST")
  [[ ${#rg_args[@]} -gt 0 ]] || return 1
  rg -q "${rg_args[@]}" "$config"
}

copy_sangfor_hook_scripts() {
  local dst="$1"
  local src="$REPO_ROOT/hooks"
  local -a current=()
  local f dir
  mkdir -p "$dst"
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    current+=("$f")
  done < <(load_manifest_hook_scripts)

  prune_retired_descriptor_hook_scripts "$dst" "$HOOKS_MANIFEST" "${current[@]}"
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    rm -f "$dst/$f" "$dst/lib/$f"
  done < <(load_legacy_hook_script_names)

  for f in "${current[@]}"; do
    if [[ "$f" == */* ]]; then
      dir="$dst/$(dirname "$f")"
      mkdir -p "$dir"
      cp -f "$src/$f" "$dst/$f"
    else
      cp -f "$src/$f" "$dst/"
    fi
  done
  chmod +x "$dst"/sangfor-sop-run-hook.cmd "$dst"/sangfor-sop-session-start 2>/dev/null || true
}

remove_sangfor_hook_scripts() {
  local dst="$1" had f
  if ! remove_all_descriptor_hook_scripts "$dst" "$HOOKS_MANIFEST"; then
    had=0
  else
    had=1
  fi
  if [[ "$had" != "1" ]]; then
    while IFS= read -r f; do
      [[ -z "$f" ]] && continue
      rm -f "$dst/$f"
    done < <(load_manifest_hook_scripts)
  fi
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    rm -f "$dst/$f" "$dst/lib/$f"
  done < <(load_legacy_hook_script_names)
  remove_empty_hooks_lib_dir "$dst"
  rmdir "$dst" 2>/dev/null || true
}

merge_hooks_platform() {
  local action="$1"
  local platform="$2"
  local src="$REPO_ROOT/hooks"
  bash "$src/merge-sangfor-hooks.sh" "$action" "$platform"
}

install_cursor_user_rule() {
  if bash "$REPO_ROOT/hooks/lib/install-cursor-user-rule.sh" install; then
    t cursor_user_rule_installed
    t cursor_user_rule_sync_hint
  else
    t cursor_user_rule_install_failed >&2
  fi
}

uninstall_cursor_user_rule() {
  bash "$REPO_ROOT/hooks/lib/install-cursor-user-rule.sh" uninstall || true
  t cursor_user_rule_removed
}

install_cursor_config() {
  install_cursor_user_rule
  purge_cursor_legacy_hooks
}

purge_cursor_legacy_hooks() {
  local dst="$HOME/.cursor/hooks"
  merge_hooks_platform uninstall cursor || t cursor_hooks_stale_json_warning >&2
  remove_sangfor_hook_scripts "$dst"
  if hooks_config_has_sangfor "$HOME/.cursor/hooks.json"; then
    t cursor_hooks_stale_json_warning >&2
  fi
  t cursor_legacy_hooks_purged
}

uninstall_cursor_config() {
  purge_cursor_legacy_hooks
  uninstall_cursor_user_rule
}

install_claude_hooks() {
  local dst="$HOME/.claude/hooks"
  copy_sangfor_hook_scripts "$dst"
  if merge_hooks_platform install claude; then
    t claude_hooks_json_updated
  else
    local rc=$?
    if [ "$rc" -eq 2 ]; then
      t claude_hooks_python_missing >&2
    else
      t claude_hooks_merge_failed >&2
    fi
  fi
}

uninstall_claude_hooks() {
  local dst="$HOME/.claude/hooks"
  merge_hooks_platform uninstall claude || t claude_hooks_stale_json_warning >&2
  remove_sangfor_hook_scripts "$dst"
  t claude_hooks_scripts_removed
}

ensure_codex_hooks_feature() {
  local config="$HOME/.codex/config.toml"
  mkdir -p "$(dirname "$config")"
  if [[ ! -f "$config" ]]; then
    printf '[features]\nhooks = true\n' >"$config"
    return 0
  fi

  local tmp
  tmp="$(mktemp)"
  awk '
    function insert_if_needed() {
      if (in_features && !wrote) {
        print "hooks = true"
        wrote = 1
      }
    }
    /^[[:space:]]*\[/ {
      insert_if_needed()
      in_features = ($0 ~ /^[[:space:]]*\[features\][[:space:]]*$/)
      if (in_features) features_seen = 1
      print
      next
    }
    in_features && /^[[:space:]]*(hooks|codex_hooks)[[:space:]]*=/ {
      if (!wrote) {
        print "hooks = true"
        wrote = 1
      }
      next
    }
    { print }
    END {
      insert_if_needed()
      if (!features_seen) {
        print ""
        print "[features]"
        print "hooks = true"
      }
    }
  ' "$config" >"$tmp"
  mv "$tmp" "$config"
}

install_codex_hooks() {
  local dst="$HOME/.codex/hooks"
  copy_sangfor_hook_scripts "$dst"
  if merge_hooks_platform install codex && ensure_codex_hooks_feature; then
    t codex_hooks_json_updated
    t codex_hooks_trust_notice
  else
    local rc=$?
    if [ "$rc" -eq 2 ]; then
      t codex_hooks_python_missing >&2
    else
      t codex_hooks_merge_failed >&2
    fi
  fi
}

uninstall_codex_hooks() {
  local dst="$HOME/.codex/hooks"
  merge_hooks_platform uninstall codex || t codex_hooks_stale_json_warning >&2
  remove_sangfor_hook_scripts "$dst"
  t codex_hooks_scripts_removed
}

install_gemini_hooks() {
  local dst="$HOME/.gemini/hooks"
  copy_sangfor_hook_scripts "$dst"
  if merge_hooks_platform install gemini; then
    t gemini_hooks_json_updated
  else
    local rc=$?
    if [ "$rc" -eq 2 ]; then
      t gemini_hooks_python_missing >&2
    else
      t gemini_hooks_merge_failed >&2
    fi
  fi
}

uninstall_gemini_hooks() {
  local dst="$HOME/.gemini/hooks"
  merge_hooks_platform uninstall gemini || t gemini_hooks_stale_json_warning >&2
  remove_sangfor_hook_scripts "$dst"
  t gemini_hooks_scripts_removed
}

install_copilot_hooks() {
  if merge_hooks_platform install copilot; then
    remove_sangfor_hook_scripts "$HOME/.copilot/hooks"
    t copilot_hooks_updated
  else
    t copilot_hooks_merge_failed >&2
  fi
}

uninstall_copilot_hooks() {
  merge_hooks_platform uninstall copilot || true
  remove_sangfor_hook_scripts "$HOME/.copilot/hooks"
  t copilot_hooks_scripts_removed
}

print_cursor_config_status() {
  local user_rule="$HOME/.cursor/instructions/sangfor-sop-entry.user-rule.md"
  local r

  if [ -f "$user_rule" ]; then
    r="$(hook_status_lbl user-rule ok)"
  else
    r="$(hook_status_lbl user-rule missing)"
  fi
  t cursor_config_status "user-rule: $r"
}

print_claude_hooks_status() {
  local hooks_dir="$HOME/.claude/hooks"
  local hook_cmd="$hooks_dir/sangfor-sop-run-hook.cmd"
  local hook_session="$hooks_dir/sangfor-sop-session-start"
  local settings_json="$HOME/.claude/settings.json"
  local s j

  if [ -f "$hook_cmd" ] && [ -f "$hook_session" ]; then
    s="$(hook_status_lbl scripts ok)"
  else
    s="$(hook_status_lbl scripts missing)"
  fi
  if hooks_config_has_sangfor "$settings_json"; then
    j="$(hook_status_lbl config ok settings.json)"
  else
    j="$(hook_status_lbl config missing settings.json)"
  fi
  t claude_hooks_status "$s" "$j"
}

print_codex_hooks_status() {
  local hooks_dir="$HOME/.codex/hooks"
  local hook_cmd="$hooks_dir/sangfor-sop-run-hook.cmd"
  local hook_session="$hooks_dir/sangfor-sop-session-start"
  local hooks_json="$HOME/.codex/hooks.json"
  local config_toml="$HOME/.codex/config.toml"
  local s j f

  if [ -f "$hook_cmd" ] && [ -f "$hook_session" ]; then
    s="$(hook_status_lbl scripts ok)"
  else
    s="$(hook_status_lbl scripts missing)"
  fi
  if hooks_config_has_sangfor "$hooks_json"; then
    j="$(hook_status_lbl config ok hooks.json)"
  else
    j="$(hook_status_lbl config missing hooks.json)"
  fi
  if [ -f "$config_toml" ] && rg -q "^[[:space:]]*(hooks|codex_hooks)[[:space:]]*=[[:space:]]*true" "$config_toml"; then
    f="$(hook_status_lbl feature ok features.hooks)"
  else
    f="$(hook_status_lbl feature missing features.hooks)"
  fi
  t codex_hooks_status "$s" "$j" "$f"
}

print_gemini_hooks_status() {
  local hooks_dir="$HOME/.gemini/hooks"
  local hook_cmd="$hooks_dir/sangfor-sop-run-hook.cmd"
  local hook_session="$hooks_dir/sangfor-sop-session-start"
  local settings_json="$HOME/.gemini/settings.json"
  local s j

  if [ -f "$hook_cmd" ] && [ -f "$hook_session" ]; then
    s="$(hook_status_lbl scripts ok)"
  else
    s="$(hook_status_lbl scripts missing)"
  fi
  if hooks_config_has_sangfor "$settings_json"; then
    j="$(hook_status_lbl config ok settings.json)"
  else
    j="$(hook_status_lbl config missing settings.json)"
  fi
  t gemini_hooks_status "$s" "$j"
}

print_copilot_hooks_status() {
  local inst="$HOME/.copilot/instructions/sangfor-sop-entry.instructions.md"
  local i

  if [ -f "$inst" ]; then
    i="$(hook_status_lbl instructions ok)"
  else
    i="$(hook_status_lbl instructions missing)"
  fi
  t copilot_hooks_status "$i"
}

print_one() {
  local tool="$1"
  local target
  target="$(dst_path_for "$tool")"
  if [ -L "$target" ]; then
    t installed_symlink "$tool" "$target" "$(readlink "$target")"
  elif [ -e "$target" ]; then
    t installed_dir "$tool" "$target"
  else
    t not_installed "$tool"
  fi
  if [ "$tool" = "cursor" ]; then
    print_cursor_config_status
  elif [ "$tool" = "claude" ]; then
    print_claude_hooks_status
  elif [ "$tool" = "codex" ]; then
    print_codex_hooks_status
  elif [ "$tool" = "gemini" ]; then
    print_gemini_hooks_status
  elif [ "$tool" = "copilot" ]; then
    print_copilot_hooks_status
  fi
}

install_one() {
  local tool="$1"
  local root target
  root="$(dst_root_for "$tool")"
  target="$(dst_path_for "$tool")"

  mkdir -p "$root"
  rm -rf "$target"
  ln -s "$SRC_SKILLS" "$target"
  t installed_ok "$tool" "$target" "$SRC_SKILLS"
  if [ "$tool" = "cursor" ]; then
    install_cursor_config
  elif [ "$tool" = "claude" ]; then
    install_claude_hooks
  elif [ "$tool" = "codex" ]; then
    install_codex_hooks
  elif [ "$tool" = "gemini" ]; then
    install_gemini_hooks
  elif [ "$tool" = "copilot" ]; then
    install_copilot_hooks
  fi
}

uninstall_one() {
  local tool="$1"
  local target
  target="$(dst_path_for "$tool")"

  if [ "$tool" = "cursor" ]; then
    uninstall_cursor_config
  elif [ "$tool" = "claude" ]; then
    uninstall_claude_hooks
  elif [ "$tool" = "codex" ]; then
    uninstall_codex_hooks
  elif [ "$tool" = "gemini" ]; then
    uninstall_gemini_hooks
  elif [ "$tool" = "copilot" ]; then
    uninstall_copilot_hooks
  fi

  if [ -e "$target" ] || [ -L "$target" ]; then
    rm -rf "$target"
    t removed_ok "$tool" "$target"
  else
    t already_absent "$tool" "$target"
  fi
}

run_action() {
  local action="$1"
  local tool="$2"
  local tools=()

  if [ "$tool" = "all" ]; then
    tools=(cursor claude codex gemini copilot)
  else
    tools=("$tool")
  fi

  case "$action" in
    install)
      for t in "${tools[@]}"; do install_one "$t"; done
      ;;
    uninstall)
      for t in "${tools[@]}"; do uninstall_one "$t"; done
      ;;
    *)
      t error_unsupported_action "$action" >&2
      exit 1
      ;;
  esac
}

pick_action_interactive() {
  >&2 t menu_action
  >&2 t menu_install
  >&2 t menu_uninstall
  >&2 t menu_quit
  read -rp "$(t input_1_3)" ans
  case "$ans" in
    1) echo install ;;
    2) echo uninstall ;;
    3) echo quit ;;
    *) echo quit ;;
  esac
}

pick_tool_interactive() {
  >&2 t menu_target
  >&2 echo "  1) cursor"
  >&2 echo "  2) claude"
  >&2 echo "  3) codex"
  >&2 echo "  4) gemini"
  >&2 echo "  5) copilot"
  >&2 echo "  6) all"
  read -rp "$(t input_1_6)" ans
  case "$ans" in
    1) echo cursor ;;
    2) echo claude ;;
    3) echo codex ;;
    4) echo gemini ;;
    5) echo copilot ;;
    6) echo all ;;
    *) echo all ;;
  esac
}

usage() {
  t usage
}

POSITIONAL=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --lang)
      if [ "$#" -lt 2 ]; then
        t error_invalid_lang "" >&2
        exit 1
      fi
      LANG_OVERRIDE="$2"
      shift 2
      ;;
    --lang=*)
      LANG_OVERRIDE="${1#*=}"
      shift
      ;;
    *)
      POSITIONAL+=("$1")
      shift
      ;;
  esac
done

if [ -n "$LANG_OVERRIDE" ]; then
  case "$(printf '%s' "$LANG_OVERRIDE" | tr '[:upper:]' '[:lower:]')" in
    zh|en) ;;
    *)
      t error_invalid_lang "$LANG_OVERRIDE" >&2
      exit 1
      ;;
  esac
fi

detect_lang

ACTION="${POSITIONAL[0]:-}"
TOOL="${POSITIONAL[1]:-}"

if [ -z "$ACTION" ]; then
  t status_title
  print_one cursor
  print_one claude
  print_one codex
  print_one gemini
  print_one copilot
  echo ""
  ACTION="$(pick_action_interactive)"
fi

if [ "$ACTION" = "quit" ]; then
  t cancelled
  exit 0
fi

case "$ACTION" in
  install|uninstall) ;;
  -h|--help|help)
    usage
    exit 0
    ;;
  *)
    t error_invalid_action "$ACTION" >&2
    usage
    exit 1
    ;;
esac

if [ -z "$TOOL" ]; then
  TOOL="$(pick_tool_interactive)"
fi

case "$TOOL" in
  cursor|claude|codex|gemini|copilot|all) ;;
  *)
    t error_invalid_tool "$TOOL" >&2
    usage
    exit 1
    ;;
esac

run_action "$ACTION" "$TOOL"
