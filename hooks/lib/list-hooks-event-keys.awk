# List hook event key names directly under a top-level "hooks" object.
# Usage: awk -f list-hooks-event-keys.awk path/to/hooks.json

BEGIN { in_hooks = 0; hooks_depth = 0 }

{
  lines[++n] = $0
}

END {
  for (i = 1; i <= n; i++) {
    if (!in_hooks && lines[i] ~ /"hooks"[[:space:]]*:[[:space:]]*\{/) {
      in_hooks = 1
      hooks_depth = brace_delta(lines[i])
      if (hooks_depth <= 0) hooks_depth = 1
      continue
    }
    if (!in_hooks) continue

    hooks_depth += brace_delta(lines[i])
    if (hooks_depth <= 0) {
      in_hooks = 0
      continue
    }

    if (hooks_depth == 1 && lines[i] ~ /^[[:space:]]*"[^"]+"[[:space:]]*:[[:space:]]*\[/) {
      key = lines[i]
      sub(/^[[:space:]]*"/, "", key)
      sub(/".*/, "", key)
      if (key != "") print key
    }
  }
}

function brace_delta(line,    tmp, o, c) {
  tmp = line
  o = gsub(/\{/, "&", tmp)
  tmp = line
  c = gsub(/\}/, "&", tmp)
  return o - c
}
