#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
godot --version
run() {
  local data
  data=$(mktemp -d "$work/qa.XXXXXX")
  XDG_DATA_HOME="$data" XDG_CONFIG_HOME="$data/config" godot --headless "$@"
}
run --path "game" --import
run --path "game" --script "$root/qa/classes_test.gd"
run --path "game" --script "$root/qa/arts_test.gd"
run --path "game" --script "$root/qa/pacts_test.gd"
run --path "game" --script "$root/qa/academy_test.gd"
run --path "game" --script "$root/qa/grimoire_test.gd"

for test in saga_test simme_test domain_test legion_test; do
  run --path "game" --script "$root/qa/$test.gd"
done
