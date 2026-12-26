#!/usr/bin/env bash
# Two processes share one disposable profile. Optional argument is an absolute pack path.
set -euo pipefail
top=$(cd "$(dirname "$0")/../.." && pwd)
cd "$top"
t=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$t"' EXIT
export XDG_DATA_HOME="$t/data" XDG_CONFIG_HOME="$t/config" XDG_CACHE_HOME="$t/cache" GODOT_SILENCE_ROOT_WARNING=1
unset KAI_SHOTS
cmd=(--path "$top/game")
if [[ -n "${1:-}" ]];then
 test -f "$1"
 cmd=(--main-pack "$1")
elif [[ ! -d game/.godot/imported ]];then
 godot --headless --import --path game >"$t/import.log" 2>&1 || { tail -20 "$t/import.log";exit 1; }
 if grep -m5 -E 'ERROR:|^SCRIPT ERROR:' "$t/import.log";then exit 2;fi
fi
for phase in out back;do
 echo "PHASE $phase"
 export KAI_MODE="$phase"
 timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 "${cmd[@]}" --script "$top/qa/hafen/test.gd" 2>&1 |tee "$t/$phase.log"
 if grep -m5 -E 'ERROR:|^FAIL' "$t/$phase.log";then exit 2;fi
 grep -Eq '^FINISH 0 errors' "$t/$phase.log"
done
export XDG_DATA_HOME="$t/check" KAI_MODE=access
timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 "${cmd[@]}" --script "$top/qa/hafen/zugang.gd" 2>&1 |tee "$t/access.log"
if grep -m5 -E 'ERROR:|^FAIL' "$t/access.log";then exit 2;fi
grep -Eq '^ACCESS 0 errors' "$t/access.log"
