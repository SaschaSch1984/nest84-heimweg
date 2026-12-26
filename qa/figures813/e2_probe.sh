#!/usr/bin/env bash
# From an integrated E2 tree. Baseline shots can use this script with the E2 root as $1.
# bash qa/figures813/e2_probe.sh /path/to/project /path/to/new-results [test|market|mirror|gallery|world|action|reel]
set -euo pipefail
probe=$(cd "$(dirname "$0")" && pwd)
tree=$(cd "$1" && pwd)
mkdir -p "$2"
out=$(cd "$2" && pwd)
stage=${3:-test}
dir=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$dir"' EXIT
cd "$dir"
export XDG_DATA_HOME="$dir" XDG_CONFIG_HOME="$dir/config" XDG_CACHE_HOME="$dir/cache" MESA_SHADER_CACHE_DIR="$dir/mesa"
run() {
    local logfile="$1"
    shift
    if ! "$@" >"$logfile" 2>&1 || grep -Eq 'ERROR:|^FAIL' "$logfile"; then
        tail -n 16 "$logfile" | cut -c1-240
        exit 1
    fi
    tail -1 "$logfile" | cut -c1-240
}
case "$stage" in
    test)
        for t in e1_face_test e2_heads e1_attire_test e2_cloth e2_motion e2_archive; do
            run "$out/$t.log" timeout 300 godot --headless --audio-driver Dummy --path "$tree/game" --script "$probe/$t.gd"
        done ;;
    market)
        run "$out/market.log" timeout 500 godot --headless --audio-driver Dummy --path "$tree/game" --script "$probe/e2_market.gd" ;;
    reel)
        export E2_REEL="$out/reel" GALLIVM_PERF=no_opt MALLOC_ARENA_MAX=2 MALLOC_TRIM_THRESHOLD_=262144
        run "$out/reel.log" bash "$tree/qa/e2/figurenmessung/display.sh" timeout 780 godot --rendering-method gl_compatibility \
            --resolution 1280x800 --audio-driver Dummy --path "$tree/game" --disable-vsync --fixed-fps 24 --script "$probe/e2_reel.gd" ;;
    mirror|gallery|world|action)
        export E2_STAGE="$stage" E2_OUTPUT="$out/$stage"
        export GALLIVM_PERF=no_opt MALLOC_ARENA_MAX=2 MALLOC_TRIM_THRESHOLD_=262144
        run "$out/$stage.log" bash "$tree/qa/e2/figurenmessung/display.sh" timeout 780 godot --rendering-method gl_compatibility \
            --resolution 1280x800 --audio-driver Dummy --path "$tree/game" --disable-vsync --fixed-fps 24 --script "$probe/e2_views.gd" ;;
    *) echo "unknown case" >&2; exit 2 ;;
esac
