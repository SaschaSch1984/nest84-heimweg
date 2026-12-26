#!/usr/bin/env bash
# Usage: bash qa/figures813/measure.sh /path/to/imported/original [/path/to/new/output]
set -euo pipefail
probe=$(cd "$(dirname "$0")" && pwd)
integrated=$(cd "$probe/../.." && pwd)
original=$(cd "${1:?Original 0.8.12 mit game/ und Pakete/ angeben}" && pwd)
test -f "$original/game/project.godot"
test ! -e "$original/game/figures813"
test -f "$integrated/game/figures813/motion.gd"
if [[ $# -ge 2 ]]; then
    mkdir "$2"
    output="$(cd "$2" && pwd)"
else
    output="$(mktemp -d /tmp/figures813-metrics.XXXXXXXX)"
fi
session=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$session"' EXIT
for tag in base-c work-c work-d base-d; do
    project="$original"
    if [[ "$tag" == work-* ]]; then project="$integrated"; fi
    export XDG_DATA_HOME="$session/$tag"
    export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
    mkdir -p "$XDG_DATA_HOME"
    log="$output/$tag.log"
    if ! timeout 180 godot --headless --audio-driver Dummy --path "$project/game" --script "$probe/measure.gd" >"$log" 2>&1 ||
        grep -Eq '^FAIL|ERROR:' "$log" || [[ $(grep -c '^METRIC ' "$log") != 3 ]]; then
        tail -10 "$log"
        exit 1
    fi
done
python3 "$probe/timing.py" "$output"
printf '%s\n' "$output"
