#!/usr/bin/env bash
# Linux, project after first Godot 4.8 import. No campaign or normal player profiles.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache" E2_REPORT="$work/pairs.json"
python3 qa/hafen/regionen.py
run(){
    local label=$1
    shift
    timeout 240 godot --headless --audio-driver Dummy --fixed-fps 60 --path "$PWD/game" "$@" > "$work/$label.log" 2>&1 || { tail -30 "$work/$label.log"; exit 1; }
    if grep -m5 -E 'ERROR:|^SCRIPT ERROR|^CHECK |^FAIL' "$work/$label.log"; then exit 2; fi
    printf '%s  ' "$label"
    tail -1 "$work/$label.log" | cut -c1-150
}
run a02 --script res://arvenna/a02/bau/a02_randtest.gd
run orte --script "$PWD/qa/e2/ortstest/orte.gd"
run naht --script "$PWD/qa/e2/grenzen.gd"
run extras --script "$PWD/qa/hafen/regionen.gd"
cat "$work/extras.log"
for script in a01_e3_probe a03_e3 a05_e3_test a07_nachtest a10_e3_probe a11_e3_test a12_e3_probe; do
    run "${script:0:3}" --script "res://arvenna/${script:0:3}/bau/$script.gd"
done
run a04 res://arvenna/a04/bau/test.tscn -- --a04-abend
run a06_before --script res://arvenna/a06/bau/a06_e3_probe.gd -- before
run a06_after --script res://arvenna/a06/bau/a06_e3_probe.gd -- after
run a08 res://arvenna/a08/bau/test.tscn -- --a08_check --a08_e3
run a09 res://arvenna/a09/bau/test.tscn -- a09_e3
