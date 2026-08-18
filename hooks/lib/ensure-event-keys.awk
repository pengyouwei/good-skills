# Ensure hook event keys exist as empty arrays under "hooks" (install prep).
#   awk -v keysfile=path -f ensure-event-keys.awk config.json
# keysfile: one event key per line.

BEGIN {
  while ((getline k < keysfile) > 0) {
    gsub(/^[[:space:]]+|[[:space:]]+$/, "", k)
    if (k != "") want[k] = 1
  }
  close(keysfile)
}

{
  lines[++n] = $0
}

END {
  for (i = 1; i <= n; i++) {
    if (lines[i] ~ /"hooks"[[:space:]]*:[[:space:]]*\{/) {
      hooks_start = i
      hooks_indent = lines[i]
      sub(/"hooks".*/, "", hooks_indent)
      hooks_depth = brace_delta(lines[i])
      if (hooks_depth <= 0) hooks_depth = 1
      for (j = i + 1; j <= n; j++) {
        hooks_depth += brace_delta(lines[j])
        if (lines[j] ~ /^[[:space:]]*"[^"]+"[[:space:]]*:[[:space:]]*\[/) {
          key = lines[j]
          sub(/^[[:space:]]*"/, "", key)
          sub(/".*/, "", key)
          have[key] = 1
        }
        if (hooks_depth <= 0) {
          hooks_end = j
          break
        }
      }
      break
    }
  }

  if (!hooks_start) {
    for (i = 1; i <= n; i++) print lines[i]
    exit
  }

  for (i = 1; i < hooks_start; i++) print lines[i]
  print lines[hooks_start]

  for (i = hooks_start + 1; i < hooks_end; i++) print lines[i]

  for (k in want) {
    if (!have[k]) {
      print hooks_indent "    \"" k "\": [],"
    }
  }

  for (i = hooks_end; i <= n; i++) print lines[i]
}

function brace_delta(line,    tmp, o, c) {
  tmp = line
  o = gsub(/\{/, "&", tmp)
  tmp = line
  c = gsub(/\}/, "&", tmp)
  return o - c
}
