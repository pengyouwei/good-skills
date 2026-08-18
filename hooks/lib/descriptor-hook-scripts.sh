#!/usr/bin/env bash
# Find/remove hook scripts by embedded suite descriptor (not filename globs).
set -euo pipefail

read_manifest_field() {
  local manifest="$1" field="$2"
  sed -n "s/.*\"${field}\"[[:space:]]*:[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p" "$manifest" | head -1
}

read_script_descriptor_prefix() {
  local manifest="${1:?}"
  local prefix
  prefix="$(read_manifest_field "$manifest" scriptDescriptorPrefix)"
  if [[ -n "$prefix" ]]; then
    printf '%s' "$prefix"
    return 0
  fi
  read_manifest_field "$manifest" scriptDescriptor
}

file_has_descriptor() {
  local file="$1" prefix="$2"
  [[ -f "$file" ]] || return 1
  grep -qF "$prefix" "$file" 2>/dev/null
}

list_descriptor_hook_paths() {
  local dst="$1" prefix="$2"
  local p rel
  for p in "$dst"/*; do
    [[ -f "$p" ]] || continue
    file_has_descriptor "$p" "$prefix" || continue
    rel="${p#"$dst"/}"
    printf '%s\n' "$rel"
  done
  if [[ -d "$dst/lib" ]]; then
    for p in "$dst/lib"/*; do
      [[ -f "$p" ]] || continue
      file_has_descriptor "$p" "$prefix" || continue
      rel="${p#"$dst"/}"
      printf '%s\n' "$rel"
    done
  fi
}

prune_retired_descriptor_hook_scripts() {
  local dst="$1" manifest="$2"
  shift 2
  local prefix current_tmp found
  prefix="$(read_script_descriptor_prefix "$manifest")"
  [[ -n "$prefix" ]] || return 0
  current_tmp="$(mktemp)"
  printf '%s\n' "$@" | awk 'NF' | sort -u >"$current_tmp"
  while IFS= read -r found; do
    [[ -z "$found" ]] && continue
    grep -qxF "$found" "$current_tmp" && continue
    rm -f "$dst/$found"
  done < <(list_descriptor_hook_paths "$dst" "$prefix")
  rm -f "$current_tmp"
}

remove_all_descriptor_hook_scripts() {
  local dst="$1" manifest="$2"
  local prefix had=0 rel
  prefix="$(read_script_descriptor_prefix "$manifest")"
  [[ -n "$prefix" ]] || return 1
  while IFS= read -r rel; do
    [[ -z "$rel" ]] && continue
    rm -f "$dst/$rel"
    had=1
  done < <(list_descriptor_hook_paths "$dst" "$prefix")
  [[ "$had" -eq 1 ]] && return 0
  return 1
}

remove_empty_hooks_lib_dir() {
  local dst="$1"
  [[ -d "$dst/lib" ]] || return 0
  rmdir "$dst/lib" 2>/dev/null || true
}
