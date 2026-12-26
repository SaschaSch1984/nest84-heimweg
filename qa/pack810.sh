#!/usr/bin/env bash
# Linux, Godot 4.8 Standard. Pass the original 0.8.9 project directory.
# Both source trees are read-only to this test. Only disposable copies are run.
set -euo pipefail
if [[ $# != 1 || ! -f "$1/project.godot" ]]; then
    echo "Usage: bash qa/pack810.sh /path/to/0.8.9/game" >&2
    exit 2
fi
root="$(cd "$(dirname "$0")/.." && pwd)"
previous="$(cd "$1" && pwd)"
grep -q '^config/version="0.8.9"$' "$previous/project.godot"
grep -q '^config/version="0.8.16"$' "$root/game/project.godot"
work="$(mktemp -d /tmp/heim-pack810.XXXXXXXX)"
trap 'rm -rf -- "$work"' EXIT
export GODOT_SILENCE_ROOT_WARNING=1
cd "$work"
use_copy() {
    local source="$1"
    base="$work/$2"
    export XDG_DATA_HOME="$base/data" XDG_CONFIG_HOME="$base/config" XDG_CACHE_HOME="$base/cache"
    mkdir -p "$base/Pakete" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
    cp -a -- "$source" "$base/game"
    cp -- "$root/Pakete/mondhain.json" "$base/Pakete/"
    # Clean source archives have no import cache.
    if [[ ! -s "$base/game/.godot/uid_cache.bin" || ! -d "$base/game/.godot/imported" ]]; then
        timeout 240 godot --headless --audio-driver Dummy --path "$base/game" --import > "$base/import.log" 2>&1 || { tail -60 "$base/import.log"; exit 1; }
        if grep -E '^ERROR:|^SCRIPT ERROR:' "$base/import.log"; then exit 1; fi
    fi
}
run_phase() {
    local phase="$1" log="$work/$1.log"
    if ! timeout 180 godot --headless --audio-driver Dummy --path "$base/game" --script "$root/qa/pack810.gd" -- "$phase" > "$log" 2>&1 ||
        grep -Eq '^ERROR:|^FAIL|^SCRIPT ERROR|^WARNING:' "$log" || ! grep -q "^PACK810 $phase .*failures=0" "$log"; then
        cat "$log"
        exit 1
    fi
    grep -E '^PACK810|^Heimweg ' "$log"
}
godot --version
use_copy "$previous" original
run_phase legacy
original="$XDG_DATA_HOME/NEST84/Heimweg"
use_copy "$root/game" current
profile="$XDG_DATA_HOME/NEST84/Heimweg"
mkdir -p "$profile"
for file in heimweg_089_1.sav heimweg_089_1.sav.bak; do cp -- "$original/$file" "$profile/"; done
verify_original() {
    for file in heimweg_089_1.sav heimweg_089_1.sav.bak; do cmp -- "$original/$file" "$profile/$file"; done
}
run_phase migrate
verify_original
cp -- "$profile/heimweg_e2_0816_1.sav" "$profile/after-forge.bin"
mv -- "$base/Pakete/mondhain.json" "$work/suspended.json"
run_phase absent
verify_original
mv -- "$work/suspended.json" "$base/Pakete/mondhain.json"
run_phase restored
verify_original
cmp -- "$base/Pakete/mondhain.json" "$root/Pakete/mondhain.json"
echo 'PACK810 OK · Original, backup and package byte-identical'
