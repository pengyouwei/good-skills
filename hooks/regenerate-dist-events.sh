#!/usr/bin/env bash
# Maintainer-only: refresh hooks/dist/events/* from manifest.json (needs ruby or python3).
set -euo pipefail
HOOK_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$HOOK_DIR"

if command -v ruby >/dev/null 2>&1; then
  ruby -rjson -e '
    require "fileutils"
    m = JSON.parse(File.read("manifest.json"))
    m["platforms"].each do |plat, defn|
      next if plat == "copilot"
      expected = defn["events"].keys
      dir = "dist/events/#{plat}"
      if Dir.exist?(dir)
        Dir.glob("#{dir}/*.json").each do |f|
          ev = File.basename(f, ".json")
          unless expected.include?(ev)
            File.delete(f)
            puts "removed stale dist event: #{f}"
          end
        end
      end
      defn["events"].each do |ev, entry|
        path = "dist/events/#{plat}/#{ev}.json"
        FileUtils.mkdir_p(File.dirname(path))
        lines = JSON.pretty_generate(entry).split("\n").map { |l| "        #{l}" }
        File.write(path, lines.join("\n") + "\n")
      end
    end
    puts "regenerated dist/events from manifest.json"
  '
elif command -v python3 >/dev/null 2>&1; then
  python3 <<'PY'
import json, os, glob
m = json.load(open("manifest.json"))
for plat, defn in m["platforms"].items():
    if plat == "copilot":
        continue
    expected = set(defn["events"].keys())
    dirp = f"dist/events/{plat}"
    if os.path.isdir(dirp):
        for f in glob.glob(f"{dirp}/*.json"):
            ev = os.path.splitext(os.path.basename(f))[0]
            if ev not in expected:
                os.remove(f)
                print(f"removed stale dist event: {f}")
    for ev, entry in defn["events"].items():
        p = f"dist/events/{plat}/{ev}.json"
        os.makedirs(os.path.dirname(p), exist_ok=True)
        body = json.dumps(entry, indent=2).split("\n")
        open(p, "w").write("\n".join("        " + l for l in body) + "\n")
print("regenerated dist/events from manifest.json")
PY
else
  echo "regenerate-dist-events: need ruby or python3 (maintainer only)" >&2
  exit 1
fi
