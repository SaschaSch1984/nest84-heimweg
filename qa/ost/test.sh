#!/usr/bin/env bash
# One profile for the two separate processes, no access to the real save directory.
set -euo pipefail
top=$(cd "$(dirname "$0")/../.." && pwd)
cd "$top"
t=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$t"' EXIT
export XDG_DATA_HOME="$t/data" XDG_CONFIG_HOME="$t/config" XDG_CACHE_HOME="$t/cache" GODOT_SILENCE_ROOT_WARNING=1
cmd=(--path "$top/game")
if [[ -n "${1:-}" ]];then
    test -f "$1"
    cmd=(--main-pack "$1")
elif [[ ! -d game/.godot/imported ]];then
    godot --headless --import --path game >"$t/import.log" 2>&1 || { tail -20 "$t/import.log";exit 1; }
    if grep -m5 -E '^ERROR:|^SCRIPT ERROR:' "$t/import.log";then exit 2;fi
fi
unset OST_SHOTS
runs=(out back)
if [[ "${2:-}" = continuous ]];then runs=(both);fi
for phase in "${runs[@]}"; do
    echo "PHASE $phase"
    export OST_MODE="$phase"
    timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 "${cmd[@]}" --script "$top/qa/ost/reise.gd" 2>&1 |tee "$t/$phase.log"
    if grep -m5 -E 'ERROR:|^FAIL|^STOP ' "$t/$phase.log";then exit 2;fi
    grep -Eq '^(FINISH|OUT) 0 errors' "$t/$phase.log"
done
