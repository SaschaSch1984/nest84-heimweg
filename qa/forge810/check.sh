#!/usr/bin/env bash
# Run from an unmodified 0.8.9 tree plus the private module. Never touch a real player profile.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
engine="${GODOT:-godot}"
version="$("$engine" --version)"
[[ "$version" == 4.8* ]] || { echo "Godot 4.8 benötigt, gefunden $version"; exit 3; }
out="${1:-$(mktemp -d /tmp/forge810-log.XXXXXXXX)}"
mkdir -p "$out"
out="$(realpath "$out")"
echo "Godot $version"
run_check() (
    set -e
    name="$1"
    shift
    temp="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
    trap 'rm -rf -- "$temp"' EXIT
    export XDG_DATA_HOME="$temp" XDG_CONFIG_HOME="$temp/config" XDG_CACHE_HOME="$temp/cache"
    if ! timeout 240 "$engine" --headless --audio-driver Dummy --path game "$@" >"$out/$name.log" 2>&1 ||
        grep -Eq '^FAIL|ERROR:|^WARNING:' "$out/$name.log"; then
        tail -40 "$out/$name.log"
        exit 1
    fi
    if [[ "$name" != import ]]; then tail -n 1 "$out/$name.log"; fi
)
python3 scripts/check-baseline.py
run_check import --import
for check in core_test effects_test ui_test visual_test bridge_test; do
    run_check "$check" --script "$PWD/qa/forge810/$check.gd"
done
printf 'Alle fünf Modulprüfungen erfolgreich. Protokolle unter %s\n' "$out"
