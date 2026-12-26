#!/usr/bin/env bash
# Usage in a private, imported E2 tree
# bash qa/figures813/e2_bench.sh /path/to/E2 /path/to/new-results [2 16 17 32]
# This launcher delegates the virtual GL screen to the E2 project helper.
set -euo pipefail
probe=$(cd "$(dirname "$0")" && pwd)
if (( $# < 2 ));then echo "project and fresh results folder required" >&2; exit 2;fi
tree=$(cd "$1" && pwd)
mkdir "$2"
out=$(cd "$2" && pwd)
shift 2
if (( $# == 0 ));then set -- 2 16 17 32;fi
for n in "$@";do case "$n" in 2|16|17|32) ;; *) exit 2;; esac;done
dir=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$dir"' EXIT
cd "$dir"
bash "$tree/qa/e2/figurenmessung/display.sh" bash -s -- "$tree" "$probe" "$out" "$dir" "$@" <<'RUN'
set -euo pipefail
tree=$1
probe=$2
out=$3
dir=$4
shift 4
for n in "$@"; do
    profile=$(mktemp -d "$dir/n${n}.XXXXXXXX")
    export XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
    export HOME="$profile/home" MESA_SHADER_CACHE_DIR="$profile/mesa" TMPDIR="$profile"
    log="$out/n$n.log"
    if ! timeout 180 godot --audio-driver Dummy --rendering-method gl_compatibility \
        --resolution 800x450 --disable-vsync --path "$tree/game" \
        --script "$probe/e2_bench.gd" -- "$n" "$out/n$n.json" >"$log" 2>&1 ||
        grep -Eq 'ERROR:|^FAIL' "$log" || ! grep -q "^BENCH_E2 n=$n errors=0" "$log";then
        head -24 "$log"
        tail -10 "$log"
        exit 1
    fi
    grep '^BENCH_E2' "$log"
    rm -rf -- "$profile"
done
RUN
