#!/usr/bin/env bash
# Run bash qa/migrate812.sh /path/to/0.8.12. Work on disposable project
# copies, leaving both checkouts (including their import caches) untouched.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
export XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
trap 'rm -rf -- "$XDG_DATA_HOME"' EXIT
export XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
for version in 812 816; do
    src="$here"
    if [[ "$version" == 812 ]]; then src="${1:?Pass the directory containing the old game and Pakete directories}"; fi
    work="$XDG_DATA_HOME/h$version"
    mkdir "$work"
    cp -a -- "$src/game" "$src/Pakete" "$work/"
    if [[ ! -d "$work/game/.godot/imported" ]]; then
        timeout 180 godot --headless --path "$work/game" --import >"$work/import.log" 2>&1 || { tail -35 "$work/import.log"; exit 1; }
    fi
    log="$work/check.log"
    timeout 210 godot --headless --path "$work/game" --script "$here/qa/migration_0812.gd" >"$log" 2>&1 || { tail -50 "$log"; exit 1; }
    cat "$log"
    if grep -Eq '^FAIL|ERROR:' "$log" || ! grep -q "^MIGRATION_$version .* failures=0$" "$log"; then exit 1; fi
    if [[ "$version" == 812 ]]; then
        sha256sum "$XDG_DATA_HOME"/NEST84/Heimweg/heimweg_0812_{1,2}.sav{,.bak} >"$XDG_DATA_HOME/old.sha256"
    fi
done
sha256sum --quiet -c "$XDG_DATA_HOME/old.sha256"
echo 'Verified both original primary files and both backups byte-for-byte.'
