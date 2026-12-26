#!/usr/bin/env bash
# Run bash qa/profil813.sh /path/to/Heimweg-0.8.13-Gesamt-Godot.
# The older game uses a separate save prefix. Only disposable working copies see a save.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
old=$(cd "${1:?Pass the 0.8.13 or 0.8.14 project root}" && pwd)
previous=0.8.13
if [[ -e "$old/game/guide814.gd" ]]; then previous=0.8.14; fi
for src in "$old" "$here"; do
    version=0.8.16
    if [[ "$src" == "$old" ]]; then version=$previous; fi
    grep -Fxq "config/version=\"$version\"" "$src/game/project.godot"
    test -f "$src/game/rivals813.gd"
    test -f "$src/Pakete/mondhain.json"
done
test ! -e "$old/game/stadtzeichen815.gd"
test -f "$here/game/stadtzeichen815.gd"
work=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
for stage in vorab integriert; do
    src="$old"
    if [[ $stage == integriert ]]; then src="$here"; fi
    export XDG_DATA_HOME="$work/$stage"
    export XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
    mkdir "$XDG_DATA_HOME"
    cp -a -- "$src/game" "$src/Pakete" "$XDG_DATA_HOME/"
    game="$XDG_DATA_HOME/game"
    log="$XDG_DATA_HOME/check.log"
    if [[ ! -d "$game/.godot/imported" ]]; then
        timeout 210 godot --headless --path "$game" --import >"$log" 2>&1 || { tail -35 "$log"; exit 1; }
        if grep -E '^FAIL|ERROR:' "$log"; then exit 1; fi
    fi
    if [[ $stage == integriert ]]; then
        dir="$XDG_DATA_HOME/NEST84/Heimweg"
        mkdir -p -- "$dir"
        cp -- "$work/vorab/NEST84/Heimweg"/heimweg_0813_1.sav{,.bak} "$dir/"
        # Slot 2 simulates an interruption on an independent copy of the old save.
        cp -- "$dir/heimweg_0813_1.sav.bak" "$dir/heimweg_0813_2.sav.bak"
        printf 'oops' >"$dir/heimweg_0813_2.sav"
    fi
    timeout 240 godot --headless --audio-driver Dummy --path "$game" --script "$here/qa/profil813.gd" -- "$stage" >"$log" 2>&1 || { tail -55 "$log"; exit 1; }
    cat "$log"
    if grep -Eq '^FAIL|ERROR:' "$log" || ! grep -q "^PROFILE813 $stage .*failures=0$" "$log"; then exit 1; fi
    if [[ $stage == vorab ]]; then
        sha256sum "$XDG_DATA_HOME/NEST84/Heimweg"/heimweg_0813_1.sav{,.bak} >"$work/original.sha256"
    fi
done
sha256sum --quiet -c "$work/original.sha256"
echo "PROFILE813 OK. $previous save and backup byte-identical."
