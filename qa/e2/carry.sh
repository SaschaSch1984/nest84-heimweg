#!/usr/bin/env bash
# Take an actual E1 0.8.16 Godot project. Keep the two checkouts untouched.
set -euo pipefail
qa="$(cd "$(dirname "$0")/.." && pwd)"
previous="$(cd "${1:?Pass the E1 0.8.16 game directory}" && pwd)"
test -f "$previous/ort_e1.gd"
grep -Fxq 'config/version="0.8.16"' "$previous/project.godot"
work=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
for stage in old new; do
    src="$previous"
    if [[ $stage == new ]]; then src="$qa/../game"; fi
    mkdir "$work/$stage"
    mkdir "$work/$stage/game"
    (cd "$src"; tar --exclude='./.godot/exported' --exclude='./.godot/editor' -cf - .) | (cd "$work/$stage/game"; tar -xf -)
    cp -a -- "$src/../Pakete" "$work/$stage/Pakete"
    if [[ ! -d "$work/$stage/game/.godot/imported" ]]; then
        godot --headless --path "$work/$stage/game" --import >"$work/importlog" 2>&1 || exit 1
    fi
    timeout 240 godot --headless --audio-driver Dummy --path "$work/$stage/game" --script "$qa/e2/carry.gd" -- "$stage" >"$work/log" 2>&1 || { tail -24 "$work/log";exit 1; }
    cat "$work/log"
    if grep -Eq '^FAIL|ERROR:' "$work/log";then exit 1;fi
    if [[ $stage == old ]];then
        sha256sum "$XDG_DATA_HOME"/NEST84/Heimweg/heimweg_e1_0816_{1,2}.sav{,.bak} >"$work/source"
    fi
done
sha256sum -c "$work/source"
