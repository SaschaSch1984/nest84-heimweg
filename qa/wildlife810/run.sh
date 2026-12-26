#!/usr/bin/env bash
# Linux, Godot 4.8 Standard. No access to the regular user profile.
set -euo pipefail
qa="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$qa/../.." && pwd)"
work="$(mktemp -d /tmp/heim-03.XXXXXXXX)"
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/data"
export XDG_CONFIG_HOME="$work/config"
export XDG_CACHE_HOME="$work/cache"
mkdir -p "$work/probe/Pakete" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
cp -R "$root/game" "$work/probe/game"
cp "$root/Pakete/mondhain.json" "$work/probe/Pakete/"
game="$work/probe/game"
testcase() {
    local script="$1" log="$work/$1.log"
    shift
    if ! timeout 240 godot --headless --audio-driver Dummy --path "$game" --script "$qa/$script.gd" -- "$@" > "$log" 2>&1 || grep -Eq 'ERROR:|^FAIL|^SCRIPT ERROR|^WARNING:' "$log"; then
        cat "$log"
        exit 1
    fi
    grep -vE '^Godot Engine|^Heimweg 0.8.9|^$' "$log"
}
godot --version
godot --headless --audio-driver Dummy --path "$game" --import > "$work/import.log" 2>&1 || { tail -50 "$work/import.log"; exit 1; }
if grep -E 'ERROR:|^FAIL' "$work/import.log"; then exit 1; fi
export XDG_DATA_HOME="$work/mondhain"
mkdir -p "$XDG_DATA_HOME"
testcase pack_cycle new
mv "$work/probe/Pakete/mondhain.json" "$work/reserve.json"
testcase pack_cycle without
mv "$work/reserve.json" "$work/probe/Pakete/mondhain.json"
testcase pack_cycle again
for script in contract behavior tales_test tales_link look real89 food89; do
    export XDG_DATA_HOME="$work/$script"
    mkdir -p "$XDG_DATA_HOME"
    testcase "$script"
done
echo "HEIMWEG 03 / Wildnis OK"
