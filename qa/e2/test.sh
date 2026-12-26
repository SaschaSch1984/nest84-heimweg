#!/usr/bin/env bash
# Linux. Source project after initial import, or a full path to a particular PCK.
set -euo pipefail
top=$(cd "$(dirname "$0")/../.." && pwd)
cd "$top"
t=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$t"' EXIT
export XDG_DATA_HOME="$t/data" XDG_CONFIG_HOME="$t/config" XDG_CACHE_HOME="$t/cache" GODOT_SILENCE_ROOT_WARNING=1
unset E2_SHOTS
export E2_REPORT="$t/pairs.json"
cmd=(--path "$top/game")
if [[ -n "${1:-}" ]];then
    test -f "$1"
    cmd=(--main-pack "$1")
elif [[ ! -d game/.godot/imported ]];then
    godot --headless --import --path game >"$t/import.log" 2>&1 || { tail -20 "$t/import.log";exit 1; }
    if grep -m5 -E '^ERROR:|^SCRIPT ERROR:' "$t/import.log";then exit 2;fi
fi
python3 scripts/check-baseline.py
for script in zelltest grenzen atlas fahrmodus; do
    export XDG_DATA_HOME="$t/data-$script"
    timeout 300 godot --headless --audio-driver Dummy --fixed-fps 60 "${cmd[@]}" --script "$top/qa/e2/$script.gd" 2>&1 |tee "$t/$script.log"
    if grep -m5 -E 'ERROR:|^FAIL' "$t/$script.log";then exit 2;fi
done
