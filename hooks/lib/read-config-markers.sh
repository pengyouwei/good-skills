#!/usr/bin/env bash
# Print config strip markers from manifest.json (one per line, deduped).
# SSOT: marker + suiteId + hookScripts basenames + explicit configMarkers.
set -euo pipefail
MANIFEST="${1:?manifest path}"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

sed -n 's/.*"marker"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$MANIFEST" | head -1 >>"$TMP"
sed -n 's/.*"suiteId"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$MANIFEST" | head -1 >>"$TMP"
is_json_array_noise() {
  case "$1" in
    hookScripts|configMarkers|legacyConfigMarkers|"") return 0 ;;
  esac
  return 1
}

sed -n '/"hookScripts"/,/]/p' "$MANIFEST" | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p' | while IFS= read -r path; do
  is_json_array_noise "$path" && continue
  basename "$path"
done >>"$TMP"
sed -n '/"configMarkers"/,/]/p' "$MANIFEST" | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p' | while IFS= read -r extra; do
  is_json_array_noise "$extra" && continue
  printf '%s\n' "$extra"
done >>"$TMP"
sed -n '/"legacyConfigMarkers"/,/]/p' "$MANIFEST" | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p' | while IFS= read -r legacy; do
  is_json_array_noise "$legacy" && continue
  printf '%s\n' "$legacy"
done >>"$TMP"

awk 'NF && !seen[$0]++' "$TMP"
