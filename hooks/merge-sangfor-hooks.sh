#!/usr/bin/env bash
# Merge Sangfor hooks on macOS / Linux — bash + POSIX awk only (no jq/ruby/python).
set -euo pipefail

HOOK_DIR="$(cd "$(dirname "$0")" && pwd)"
ACTION="${1:-}"
CONFIG_MARKERS_PIPE=""
PLATFORM="${2:-}"
TMP_EVENT_DIRS=""

cleanup_tmp_events() {
  local d
  while IFS= read -r d; do
    [[ -n "$d" ]] && rm -rf "$d"
  done <<EOF
${TMP_EVENT_DIRS}
EOF
  return 0
}

trap cleanup_tmp_events EXIT

usage() {
  echo "usage: merge-sangfor-hooks.sh <install|uninstall> <cursor|claude|codex|gemini|copilot>" >&2
  exit 1
}

[[ "$ACTION" == install || "$ACTION" == uninstall ]] || usage
[[ -n "$PLATFORM" ]] || usage

load_config_markers_pipe() {
  local line
  CONFIG_MARKERS_PIPE=""
  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    if [[ -z "$CONFIG_MARKERS_PIPE" ]]; then
      CONFIG_MARKERS_PIPE="$line"
    else
      CONFIG_MARKERS_PIPE="${CONFIG_MARKERS_PIPE}|${line}"
    fi
  done < <(bash "${HOOK_DIR}/lib/read-config-markers.sh" "${HOOK_DIR}/manifest.json")
}

load_config_markers_pipe

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v pwsh >/dev/null 2>&1; then
      exec pwsh -NoProfile -File "${HOOK_DIR}/merge-sangfor-hooks.ps1" "$ACTION" -Platform "$PLATFORM"
    elif command -v powershell.exe >/dev/null 2>&1; then
      exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${HOOK_DIR}/merge-sangfor-hooks.ps1" "$ACTION" -Platform "$PLATFORM"
    elif command -v powershell >/dev/null 2>&1; then
      exec powershell -NoProfile -ExecutionPolicy Bypass -File "${HOOK_DIR}/merge-sangfor-hooks.ps1" "$ACTION" -Platform "$PLATFORM"
    fi
    echo "merge-sangfor-hooks: on Windows use scripts\\cmd\\sangfor-sop.cmd install ${PLATFORM}" >&2
    exit 2
    ;;
esac

if ! command -v awk >/dev/null 2>&1; then
  echo "merge-sangfor-hooks: awk not found (required on POSIX systems)" >&2
  exit 2
fi

config_rel() {
  case "$1" in
    cursor) echo ".cursor/hooks.json" ;;
    claude) echo ".claude/settings.json" ;;
    codex)  echo ".codex/hooks.json" ;;
    gemini) echo ".gemini/settings.json" ;;
    *) return 1 ;;
  esac
}

install_copilot() {
  local src="${HOOK_DIR}/copilot-sangfor-sop-entry.instructions.md"
  local dst="${HOME}/.copilot/instructions/sangfor-sop-entry.instructions.md"
  mkdir -p "$(dirname "$dst")"
  cp -f "$src" "$dst"
}

copilot_descriptor_prefix() {
  sed -n 's/.*"scriptDescriptorPrefix"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
    "${HOOK_DIR}/manifest.json" | head -1
}

uninstall_copilot() {
  local dst="${HOME}/.copilot/instructions/sangfor-sop-entry.instructions.md"
  local prefix legacy
  [[ -f "$dst" ]] || return 0
  prefix="$(copilot_descriptor_prefix)"
  if [[ -n "$prefix" ]] && head -n 5 "$dst" | grep -qF "$prefix"; then
    rm -f "$dst"
    return 0
  fi
  while IFS= read -r legacy; do
    [[ -z "$legacy" ]] && continue
    if head -n 5 "$dst" | grep -qF "$legacy"; then
      rm -f "$dst"
      return 0
    fi
  done < <(sed -n '/"copilotInstructionsLegacyMarkers"/,/]/p' "${HOOK_DIR}/manifest.json" \
    | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p')
  echo "merge-sangfor-hooks: refuse to remove non-suite copilot instructions: $dst" >&2
}

strip_all_sangfor_from_config() {
  local config="$1"
  local events_dir="$2"
  local keys_tmp ev tmp

  [[ -f "$config" ]] || return 0

  keys_tmp="$(mktemp)"
  awk -f "${HOOK_DIR}/lib/list-hooks-event-keys.awk" "$config" >"$keys_tmp" 2>/dev/null || true
  if [[ -d "$events_dir" ]]; then
    shopt -s nullglob
    for ef in "${events_dir}"/*.json; do
      basename "$ef" .json >>"$keys_tmp"
    done
    shopt -u nullglob
  fi

  while IFS= read -r ev; do
    [[ -z "$ev" ]] && continue
    tmp="$(mktemp)"
    awk -v event="$ev" -v markers="$CONFIG_MARKERS_PIPE" -v action=uninstall \
      -f "${HOOK_DIR}/lib/merge-one.awk" "$config" >"$tmp"
    mv "$tmp" "$config"
  done < <(sort -u "$keys_tmp")
  rm -f "$keys_tmp"
}

generate_events_from_manifest() {
  local platform="$1"
  local events_dir="$2"

  mkdir -p "$events_dir"
  awk -v platform="$platform" -v outdir="$events_dir" '
    function brace_delta(line,    tmp, o, c) {
      tmp = line
      o = gsub(/\{/, "&", tmp)
      tmp = line
      c = gsub(/\}/, "&", tmp)
      return o - c
    }
    function flush_event(    path, i, l) {
      if (event == "" || cap_n == 0) return
      path = outdir "/" event ".json"
      for (i = 1; i <= cap_n; i++) {
        l = cap_lines[i]
        if (i == cap_n) sub(/,[[:space:]]*$/, "", l)
        print l > path
      }
      close(path)
      generated++
      event = ""
      cap_n = 0
    }
    {
      line = $0
      if (!in_platform) {
        probe = line
        sub(/^[[:space:]]*"/, "", probe)
        sub(/".*/, "", probe)
        if (probe == platform && line ~ /^[[:space:]]*"[^"]+"[[:space:]]*:[[:space:]]*\{/) {
          in_platform = 1
          platform_depth = brace_delta(line)
        }
        next
      }

      if (!in_events && line ~ /^[[:space:]]*"events"[[:space:]]*:[[:space:]]*\{/) {
        in_events = 1
        events_depth = brace_delta(line)
        next
      }

      if (in_events) {
        if (!capturing && line ~ /^[[:space:]]*"[^"]+"[[:space:]]*:[[:space:]]*\{/) {
          event = line
          sub(/^[[:space:]]*"/, "", event)
          sub(/".*/, "", event)
          out = line
          sub(/^[[:space:]]*"[^"]+"[[:space:]]*:[[:space:]]*/, "        ", out)
          capturing = 1
          capture_depth = brace_delta(line)
          cap_n = 1
          cap_lines[cap_n] = out
          if (capture_depth <= 0) {
            flush_event()
            capturing = 0
          }
          next
        }

        if (capturing) {
          cap_lines[++cap_n] = line
          capture_depth += brace_delta(line)
          if (capture_depth <= 0) {
            flush_event()
            capturing = 0
          }
          next
        }

        events_depth += brace_delta(line)
        if (events_depth <= 0) {
          in_events = 0
        }
        next
      }

      platform_depth += brace_delta(line)
      if (platform_depth <= 0) exit
    }
    END {
      if (capturing) flush_event()
      if (generated < 1) exit 1
    }
  ' "${HOOK_DIR}/manifest.json"
}

prepare_events_dir() {
  local platform="$1"
  local events_dir="${HOOK_DIR}/dist/events/${platform}"
  local tmp_events

  if [[ -d "$events_dir" ]]; then
    shopt -s nullglob
    local files=("${events_dir}"/*.json)
    shopt -u nullglob
    if [[ ${#files[@]} -gt 0 ]]; then
      printf '%s\n' "$events_dir"
      return 0
    fi
  fi

  tmp_events="$(mktemp -d)"
  TMP_EVENT_DIRS="${TMP_EVENT_DIRS}
${tmp_events}"
  generate_events_from_manifest "$platform" "$tmp_events"
  printf '%s\n' "$tmp_events"
}

ensure_hooks_config_root() {
  local config="$1"
  local bootstrap="$2"

  if [[ ! -f "$config" ]]; then
    if [[ -f "$bootstrap" ]]; then
      cp -f "$bootstrap" "$config"
    else
      printf '{\n  "hooks": {\n  }\n}\n' >"$config"
    fi
  elif ! grep -q '"hooks"' "$config" 2>/dev/null; then
    if [[ -f "$bootstrap" ]]; then
      cp -f "$bootstrap" "$config"
    else
      printf '{\n  "hooks": {\n  }\n}\n' >"$config"
    fi
  fi
}

merge_events() {
  local platform="$1"
  local config="$2"
  local events_dir
  local ef event tmp

  if [[ "$ACTION" != install ]]; then
    [[ -f "$config" ]] || return 0
    events_dir="$(mktemp -d)"
    TMP_EVENT_DIRS="${TMP_EVENT_DIRS}
${events_dir}"
    strip_all_sangfor_from_config "$config" "$events_dir"
    tmp="$(mktemp)"
    awk -f "${HOOK_DIR}/lib/fix-trailing-comma.awk" "$config" >"$tmp"
    mv "$tmp" "$config"
    return 0
  fi

  events_dir="$(prepare_events_dir "$platform")"

  mkdir -p "$(dirname "$config")"
  local bootstrap="${HOOK_DIR}/dist/bootstrap/${platform}-hooks.json"
  ensure_hooks_config_root "$config" "$bootstrap"

  strip_all_sangfor_from_config "$config" "$events_dir"

  local keys_tmp
  keys_tmp="$(mktemp)"
  shopt -s nullglob
  for ef in "${events_dir}"/*.json; do
    basename "$ef" .json >>"$keys_tmp"
  done
  shopt -u nullglob
  tmp="$(mktemp)"
  awk -v keysfile="$keys_tmp" -f "${HOOK_DIR}/lib/ensure-event-keys.awk" "$config" >"$tmp"
  mv "$tmp" "$config"
  rm -f "$keys_tmp"

  shopt -s nullglob
  for ef in "${events_dir}"/*.json; do
    event="$(basename "$ef" .json)"
    tmp="$(mktemp)"
    awk -v event="$event" -v markers="$CONFIG_MARKERS_PIPE" -v action=install -v entryfile="$ef" \
      -f "${HOOK_DIR}/lib/merge-one.awk" "$config" >"$tmp"
    mv "$tmp" "$config"
  done
  shopt -u nullglob

  tmp="$(mktemp)"
  awk -f "${HOOK_DIR}/lib/fix-trailing-comma.awk" "$config" >"$tmp"
  mv "$tmp" "$config"
}

if [[ "$PLATFORM" == copilot ]]; then
  if [[ "$ACTION" == install ]]; then install_copilot; else uninstall_copilot; fi
  exit 0
fi

# Cursor: User Rules only — install/uninstall both purge legacy SessionStart hooks.
if [[ "$PLATFORM" == cursor ]]; then
  config="${HOME}/.cursor/hooks.json"
  events_dir="$(mktemp -d)"
  TMP_EVENT_DIRS="${TMP_EVENT_DIRS}
${events_dir}"
  strip_all_sangfor_from_config "$config" "$events_dir"
  if [[ -f "$config" ]]; then
    tmp="$(mktemp)"
    awk -f "${HOOK_DIR}/lib/fix-trailing-comma.awk" "$config" >"$tmp"
    mv "$tmp" "$config"
  fi
  exit 0
fi

rel="$(config_rel "$PLATFORM")" || usage
config="${HOME}/${rel}"
merge_events "$PLATFORM" "$config"
