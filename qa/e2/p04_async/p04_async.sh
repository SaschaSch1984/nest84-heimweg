#!/usr/bin/env bash
# Isolated comparison. Builds two test profiles, never reads or writes production user data.
set -euo pipefail
old="$(cd "${1:?original 0.8.15 root required}" && pwd)"
src="$(cd "${2:?private 0.8.16 E2 root required}" && pwd)"
test -f "$old/game/project.godot"
test -f "$src/game/arvenna/a06/bau/a06_land.gd"
qa="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
trap 'rm -rf -- "$work"' EXIT
export XDG_CACHE_HOME="$work/cache" XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/play"
for version in 815 816; do
    dest="$work/h$version"
    mkdir "$dest"
    source="$old"
    [[ "$version" = 816 ]] && source="$src"
    (cd "$source"; tar --exclude='game/.godot' --exclude='game/arvenna/a??/bau' -cf - game Pakete) | (cd "$dest"; tar -xf -)
    if [[ "$version" = 816 ]]; then
        for id in a05 a06; do cp -a "$src/game/arvenna/$id/bau" "$dest/game/arvenna/$id/"; done
        sha256sum "$dest/game/wege_e2/"{vorlauf.gd,zellen.json} | sed -E 's|  .*/|  |'
    fi
    if [[ ! -d "$dest/game/.godot/imported" ]]; then
        timeout 120 godot --headless --path "$dest/game" --editor --import >"$dest/import.log" 2>&1 || { tail -20 "$dest/import.log"; exit 1; }
    fi
    if [[ "$version" = 815 ]];then
        timeout 210 godot --headless --audio-driver Dummy --path "$dest/game" --script "$src/qa/migration816.gd" -- create >"$dest/check.log" 2>&1 || { tail -35 "$dest/check.log";exit 1; }
        grep '^MIGRATION816 create .* failures=0$' "$dest/check.log"
        save="$XDG_DATA_HOME/NEST84/Heimweg"
        sha256sum "$save"/heimweg_0813_{1,2}.sav{,.bak} >"$work/old.sha256"
        export XDG_DATA_HOME="$work/clone"
        mkdir -p "$XDG_DATA_HOME/NEST84"
        cp -a "$save" "$XDG_DATA_HOME/NEST84/Heimweg"
        cloned="$XDG_DATA_HOME/NEST84/Heimweg"
        sha256sum "$cloned"/heimweg_0813_{1,2}.sav{,.bak} >"$work/copy.sha256"
    else
        for phase in out back;do
           log="$dest/check.log"
           timeout 220 godot --headless --fixed-fps 60 --audio-driver Dummy --path "$dest/game" --script "$qa/p04_async.gd" -- "$phase" >"$log" 2>&1 || { tail -40 "$log";exit 1; }
           cat "$log"
           grep -q "^P04 ASYNC $phase .* failures=0$" "$log"
           if grep -Eq '^FAIL|ERROR:' "$log"; then exit 1; fi
        done
    fi
    if grep -Eq '^FAIL|ERROR:' "$dest/check.log"; then tail -35 "$dest/check.log";exit 1; fi
done
sha256sum --quiet -c "$work/old.sha256" "$work/copy.sha256"
echo 'Verified SHA-256 of both old test profiles, their backups, and all four copies.'
