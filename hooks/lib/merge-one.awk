# Merge one Sangfor hook event into a JSON config (POSIX awk).
#   awk -v event=sessionStart -v markers='a|b|c' -v action=install|uninstall
#       [-v entryfile=path] -f merge-one.awk config.json

BEGIN {
  if (action == "install" && entryfile != "") {
    entry_n = 0
    while ((getline l < entryfile) > 0)
      entry_lines[++entry_n] = l
    close(entryfile)
  }
}

{
  lines[++n] = $0
}

END {
  i = 1
  key = "\"" event "\""
  empty_inline = key "[[:space:]]*:[[:space:]]*\\[[[:space:]]*\\]"
  key_open = key "[[:space:]]*:[[:space:]]*\\["

  while (i <= n) {
    if (lines[i] ~ empty_inline) {
      indent = lines[i]
      sub(/[^ ].*/, "", indent)
      if (action == "install" && entry_n > 0) {
        print indent key ": ["
        for (j = 1; j <= entry_n; j++) print entry_lines[j]
        print indent array_close_suffix(i)
      }
      i++
      continue
    }

    if (lines[i] ~ key_open) {
      indent = lines[i]
      sub(/[^ ].*/, "", indent)
      i++
      had = 0
      while (i <= n && lines[i] !~ /^[[:space:]]*\][[:space:]]*,?[[:space:]]*$/) {
        block = grab_object(i)
        i = block_end
        if (block_is_sangfor(block)) continue
        if (!had) {
          print indent key ": ["
        } else {
          print ","
        }
        print block
        had = 1
      }
      if (action == "install" && entry_n > 0) {
        if (!had) {
          print indent key ": ["
        } else {
          print ","
        }
        for (j = 1; j <= entry_n; j++) print entry_lines[j]
        had = 1
      }
      if (had) {
        if (i <= n && lines[i] ~ /^[[:space:]]*\][[:space:]]*,?[[:space:]]*$/) {
          print indent array_close_suffix(i)
          i++
        } else {
          print indent "]"
        }
      } else if (i <= n && lines[i] ~ /^[[:space:]]*\][[:space:]]*,?[[:space:]]*$/) {
        i++
      }
      continue
    }

    print lines[i]
    i++
  }
}

function block_is_sangfor(block,    ms, n, i, m) {
  if (markers == "") return 0
  n = split(markers, ms, "|")
  for (i = 1; i <= n; i++) {
    m = ms[i]
    if (m != "" && index(block, m) > 0) return 1
  }
  return 0
}

function brace_delta(line,    tmp, o, c) {
  tmp = line
  o = gsub(/\{/, "&", tmp)
  tmp = line
  c = gsub(/\}/, "&", tmp)
  return o - c
}

function array_close_suffix(idx,    j) {
  for (j = idx; j <= n; j++) {
    if (lines[j] ~ /^[[:space:]]*$/) continue
    if (lines[j] ~ /^[[:space:]]*\}[[:space:]]*,?[[:space:]]*$/) return "]"
    return "],"
  }
  return "],"
}

function grab_object(start,    i, depth, buf, line) {
  i = start
  depth = 0
  buf = ""
  while (i <= n) {
    line = lines[i]
    buf = buf (buf == "" ? "" : "\n") line
    depth += brace_delta(line)
    i++
    if (depth <= 0) break
  }
  block_end = i
  return buf
}
