#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
python3 scripts/check-baseline.py
work=$(mktemp -d /tmp/heim-test.XXXXXXXX)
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

for test in bestiary_test bestiary_combat bestiary_ui bestiary_encounter saga_test moped_test domain_test legion_test city_test citizens_test change_test hound_test world_test orchard_test bodies86 lands86 people86 valley86 packs87 routes88 study88 evolution89 evo_ui89 ecology_catalog ecology_book ecology_play subspecies89 arsenal_finish_test materials_test materials89 bestiary_arsenal_test gear87_test custom87 arsenal_combat_test arsenal_items_test arsenal_models_test arsenal_ui_test coins810 forest810 motion810 light810 forge_style fauna_integration smith_integration joint810; do
  run --path "game" --script "$root/qa/$test.gd"
done
