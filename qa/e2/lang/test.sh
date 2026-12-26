#!/usr/bin/env bash
# Usage: bash test.sh /path/to/Heimweg [lift|initial|ray]
set -euo pipefail
src="$(cd "${1:?0.8.16 E2 project path required}" && pwd)"
qa="$(cd "$(dirname "$0")" && pwd)"
mode="${2:-lift}"
case "$mode" in lift|initial|ray);; *) exit 2;; esac
test -f "$src/game/wege_e2/probewagen.gd"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/heim-test.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache" XDG_CONFIG_HOME="$tmp/config"
cp -a "$src/game" "$tmp/game"
if [[ ! -d "$tmp/game/.godot/imported" ]]; then
    godot --headless --path "$tmp/game" --editor --import >"$tmp/import.log" 2>&1 || { tail -25 "$tmp/import.log"; exit 1; }
fi
for module in achsen fahrprobe;do
    godot --headless --audio-driver Dummy --path "$tmp/game" --fixed-fps 60 --script "$qa/$module.gd" -- "$tmp" "$mode" |& tee "$tmp/$module.log"
    if grep -Eq 'ERROR:|^Missing Y' "$tmp/$module.log";then exit 1;fi
    if [[ "$module" == achsen ]];then
        sha256sum "$tmp/achsen.json"
        if [[ -f "$src/game/wege_e2/achsen.json" ]];then
            cmp "$tmp/achsen.json" "$src/game/wege_e2/achsen.json"
        else
            cmp "$tmp/achsen.json" "$qa/achsen.json"
        fi
    fi
done
grep -qx 'E2 600m tests=24 failures=0' "$tmp/fahrprobe.log"
