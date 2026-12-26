#!/usr/bin/env bash
# Standalone cross-version check. Usage: bash qa/migration816.sh /path/to/h815/game
set -euo pipefail
if [[ $# != 1 || ! -f "$1/project.godot" ]]; then
    echo "Usage: $0 /path/to/h815/game" >&2
    exit 2
fi
qa="$(cd "$(dirname "$0")" && pwd)"
old="$(cd "$1" && pwd)"
work="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
trap 'rm -rf -- "$work"' EXIT
export XDG_CACHE_HOME="$work/cache" XDG_CONFIG_HOME="$work/config"
export XDG_DATA_HOME="$work/play"
# Only run in private project copies. Even editor import metadata stays local.
prepare(){
    local source="$1" target="$work/h$2"
    mkdir "$target"
    cp -a -- "$source" "$target/game"
    if [[ -d "$source/../Pakete" ]]; then cp -a -- "$source/../Pakete" "$target/"; fi
    if [[ ! -d "$target/game/.godot/imported" ]]; then
        timeout 180 godot --headless --path "$target/game" --import >"$target/import.log" 2>&1 || { tail -35 "$target/import.log"; exit 1; }
    fi
}
check_game(){
    local log="$work/$2.log"
    if ! timeout 240 godot --headless --audio-driver Dummy --path "$work/h$1/game" --script "$qa/migration816.gd" -- "$2" >"$log" 2>&1 ||
        grep -Eq '^FAIL|ERROR:' "$log" || ! grep -Eq "^MIGRATION816 $2 checks=[1-9][0-9]* failures=0$" "$log"; then
        tail -65 "$log"
        exit 1
    fi
    grep '^MIGRATION816 ' "$log"
}
prepare "$old" 815
prepare "$qa/../game" 816
check_game 815 create
save="$XDG_DATA_HOME/NEST84/Heimweg"
sha256sum "$save"/heimweg_0813_{1,2}.sav{,.bak} >"$work/old.sha256"
check_game 816 upgrade
sha256sum --quiet -c "$work/old.sha256"
echo 'Verified both 0.8.15 saves and both backups (SHA-256).'
# A second profile with only the old backups. No original file is removed.
export XDG_DATA_HOME="$work/backup"
mkdir -p "$XDG_DATA_HOME/NEST84/Heimweg"
cp -- "$save"/heimweg_0813_{1,2}.sav.bak "$XDG_DATA_HOME/NEST84/Heimweg/"
check_game 816 backup
for i in 1 2; do
    cmp -- "$save/heimweg_0813_$i.sav.bak" "$XDG_DATA_HOME/NEST84/Heimweg/heimweg_0813_$i.sav.bak"
done
sha256sum --quiet -c "$work/old.sha256"
echo 'Verified recovery from both isolated 0.8.15 backups.'
