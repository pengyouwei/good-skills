#!/usr/bin/env bash
# Install / uninstall Sangfor SOP Cursor User Rule file (POSIX).
# User Rules in Cursor Settings are synced via hooks/lib/sync-cursor-user-rule.py when Cursor is available.
set -euo pipefail

HOOK_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ACTION="${1:-}"
SRC="${HOOK_DIR}/cursor-sangfor-sop-entry.user-rule.md"
DST="${HOME}/.cursor/instructions/sangfor-sop-entry.user-rule.md"
META="${HOME}/.cursor/instructions/.sangfor-sop-user-rule.meta.json"
MARKER='@sangfor-sop-suite:sangfor-sop/v1'

usage() {
  echo "usage: install-cursor-user-rule.sh <install|uninstall>" >&2
  exit 1
}

[[ "$ACTION" == install || "$ACTION" == uninstall ]] || usage

install_file() {
  if [[ ! -f "$SRC" ]]; then
    echo "install-cursor-user-rule: missing source: $SRC" >&2
    return 1
  fi
  mkdir -p "$(dirname "$DST")"
  cp -f "$SRC" "$DST"
  if command -v python3 >/dev/null 2>&1; then
    python3 "${HOOK_DIR}/lib/sync-cursor-user-rule.py" install "$SRC" "$DST" "$META" || true
  fi
}

uninstall_file() {
  if [[ -f "$DST" ]] && head -n 3 "$DST" | grep -qF "$MARKER"; then
    rm -f "$DST"
  elif [[ -f "$DST" ]]; then
    echo "install-cursor-user-rule: refuse to remove non-suite file: $DST" >&2
  fi
  if command -v python3 >/dev/null 2>&1; then
    python3 "${HOOK_DIR}/lib/sync-cursor-user-rule.py" uninstall "$META" || true
  fi
  rm -f "$META"
}

case "$ACTION" in
  install) install_file ;;
  uninstall) uninstall_file ;;
esac
