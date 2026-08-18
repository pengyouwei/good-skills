#!/usr/bin/env bash
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
state_file="$repo_root/.sangfor-sop/sop-state.json"
policy_file="$repo_root/tools/sop-policy.json"
revision=$(sed -n 's/.*"revision": "\([^"]*\)".*/\1/p' "$policy_file")
tree() { git write-tree; }
fail() { printf 'SOP gate: %s\n' "$1" >&2; exit 1; }
read_field() { sed -n "s/.*\"$1\": \"\([^\"]*\)\".*/\1/p" "$state_file"; }
write_state() {
  mkdir -p "$(dirname "$state_file")"
  printf '{\n  "revision": "%s",\n  "tree": "%s",\n  "lifecycle": "%s",\n  "todo_snapshot": "%s",\n  "full_verify": "%s",\n  "push_authorization": "%s"\n}\n' "$revision" "$1" "$2" "$3" "$4" "$5" > "$state_file"
}
case "${1:-}" in
  init) write_state "$(tree)" "L-Entry" "present" "pending" "pending" ;;
  verify) [[ -r "$state_file" ]] || fail "missing .sangfor-sop/sop-state.json; run sop-state.sh init and record verification"
    [[ "$(read_field revision)" == "$revision" ]] || fail "policy revision changed; refresh SOP state"
    [[ "$(read_field tree)" == "$(tree)" ]] || fail "Git tree changed; full-verify receipt is stale"
    [[ "$(read_field todo_snapshot)" == "present" ]] || fail "platform Todo snapshot is missing"
    [[ "$(read_field full_verify)" == "valid" ]] || fail "full-verify receipt is missing or invalid"
    if [[ "${2:-}" == push && "$(read_field push_authorization)" != "authorized" ]]; then fail "explicit current-cycle push authorization is required"; fi ;;
  record-verify) [[ -r "$state_file" ]] || fail "initialize SOP state first"; write_state "$(tree)" "L-Verify" "present" "valid" "pending" ;;
  authorize-push) [[ -r "$state_file" ]] || fail "initialize SOP state first"; write_state "$(read_field tree)" "L-Close" "present" "$(read_field full_verify)" "authorized" ;;
  *) printf 'usage: %s init|record-verify|authorize-push|verify [push]\n' "$0" >&2; exit 2 ;;
esac
