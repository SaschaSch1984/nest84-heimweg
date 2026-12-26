#!/usr/bin/env bash
# Isolated. Does not read the user's profiles or generate data in the source project.
set -euo pipefail
qa="$(cd "$(dirname "$0")" && pwd)"
src="$(cd "${1:-"$qa/../../.."}" && pwd)"
base="$src/qa/e2/ausgang/Ostprofil.csv"
test -f "$base"
test -f "$src/game/ost/achse.json"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/heim-test.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache" XDG_CONFIG_HOME="$tmp/config"
cp -a "$src/game" "$tmp/game"
if [[ ! -d "$tmp/game/.godot/imported" ]]; then
    godot --headless --path "$tmp/game" --editor --import >"$tmp/import.log" 2>&1 || { tail -25 "$tmp/import.log"; exit 1; }
fi
for module in scan maptest fahrt;do
    godot --headless --audio-driver Dummy --path "$tmp/game" --fixed-fps 60 --script "$qa/$module.gd" -- "$tmp" |& tee "$tmp/$module.log"
    if grep -Eq 'ERROR:|^missing ' "$tmp/$module.log";then exit 1;fi
    if [[ "$module" == scan ]];then
        python3 "$qa/reduzieren.py" "$base" "$tmp/rays.csv" "$tmp/fresh.json"
        cmp "$tmp/fresh.json" "$tmp/game/ost/achse.json"
        (cd "$tmp/game"; sha256sum ost/achse.json ost/achse.gd ost/osttor.gd wege_e2/vorlauf.gd)
    fi
done
grep -qx 'MAP count=.* failures=0' "$tmp/maptest.log"
grep -qx 'E2 RUNS 6 failures=0' "$tmp/fahrt.log"
