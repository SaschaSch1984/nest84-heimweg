#!/usr/bin/env bash
# The integrated project should contain the original Pakete/ and qa/ folders.
set -euo pipefail
probe=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$probe/../.." && pwd)
temp=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$temp"' EXIT
export XDG_CONFIG_HOME="$temp/config"
export XDG_CACHE_HOME="$temp/cache"
unset RIVAL_CAPTURE CAPTURE_ROOT CAPTURE_SCRIPT SAMPLES SHOTS
run_case() {
    local name="$1" log="$temp/$1.log"
    export XDG_DATA_HOME="$temp/$name"
    mkdir -p "$XDG_DATA_HOME"
    if ! timeout 180 godot --headless --audio-driver Dummy --path "$root/game" --script "$probe/$name.gd" >"$log" 2>&1 || grep -Eq 'ERROR:|^FAIL|^WARNING:' "$log"; then
        tail -n 40 "$log"
        return 1
    fi
    grep -vE '^Godot Engine|^Heimweg 0.8.16|^$' "$log"
}
export XDG_DATA_HOME="$temp/import"
godot --version
godot --headless --path "$root/game" --import >"$temp/import.log" 2>&1 || { tail -n 25 "$temp/import.log"; exit 1; }
if grep -E 'ERROR:|^FAIL' "$temp/import.log";then exit 1;fi
for name in motion market people beasts combat813; do run_case "$name"; done
echo "Heimweg figures OK"
