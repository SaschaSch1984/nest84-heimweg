#!/usr/bin/env bash
set -eu
export XDG_DATA_HOME="$(mktemp -d)"
trap 'rm -rf "$XDG_DATA_HOME"' EXIT
base="$XDG_DATA_HOME/NEST84/Heimweg/Pakete"
mkdir -p "$base"
cp docs/Beispiele/*json "$base/"
godot --headless --path game --script "$PWD/qa/cross87.gd"
