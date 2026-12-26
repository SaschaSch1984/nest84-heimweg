#!/usr/bin/env bash
set -eu
qa="$(cd "$(dirname "$0")" && pwd)"
game="$(cd "$qa/../../../game" && pwd)"
tmp="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
trap 'rm -rf -- "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" GODOT_SILENCE_ROOT_WARNING=1
timeout 150 godot --headless --audio-driver Dummy --path "$game" --fixed-fps 60 --script "$qa/windpass.gd"
