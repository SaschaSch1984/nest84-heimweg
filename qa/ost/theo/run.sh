#!/usr/bin/env bash
set -euo pipefail
case "${1:-test}" in test|stadt|schutz) ;; *) exit 2 ;; esac
here="$(cd "$(dirname "$0")" && pwd)"
game="$(cd "$here/../../../game" && pwd)"
cd "$here"
run="$(mktemp -d "$here/tmp.XXXXXXXX")"
trap 'rm -rf -- "$run"' EXIT
export HOME="$run" XDG_CACHE_HOME="$run/cache" XDG_CONFIG_HOME="$run/config" XDG_DATA_HOME="$run/data" TMPDIR="$run"
timeout 120 godot --headless --audio-driver Dummy --path "$game" --script "$here/${1:-test}.gd" 2>&1 | tee "$run/results"
if grep -Eq '^(FAIL |SCRIPT ERROR:|ERROR:)' "$run/results";then exit 1;fi
