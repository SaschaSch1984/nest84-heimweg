#!/bin/bash
set -eu
qa=$(cd "$(dirname "$0")" && pwd)
src="$(cd "${1:?E2 Godot game folder}" && pwd)"
tmp="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
trap 'rm -rf -- "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache"
mkdir "$tmp/probe"
echo 'config_version=5' >"$tmp/probe/project.godot"
ln -s "$src/arvenna" "$tmp/probe/arvenna"
timeout 120 godot --headless --audio-driver Dummy --fixed-fps 60 --path "$tmp/probe" --script "$qa/orte.gd" >"$tmp/run.log" 2>&1 || { head -25 "$tmp/run.log" | cut -c1-195;exit 1; }
if grep -m5 -E 'ERROR:|^SCRIPT ERROR|^CHECK ' "$tmp/run.log";then exit 2;fi
python3 - "$tmp/run.log" <<'PY'
import json,sys,pathlib
lines=pathlib.Path(sys.argv[1]).read_text().splitlines()
r=next(s for s in lines if s.startswith('cells mounted '))
report=json.loads(r.split(' report ')[1])
print(json.dumps(report,indent=2,ensure_ascii=False))
PY
