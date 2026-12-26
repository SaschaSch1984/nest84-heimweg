#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
python3 scripts/check-baseline.py
python3 -B tools/sprachen.py --check
work=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
godot --version
run() {
  local data
  data=$(mktemp -d "$work/qa.XXXXXX")
  XDG_DATA_HOME="$data" XDG_CONFIG_HOME="$data/config" godot --headless "$@"
}
run --path "game" --import
HEIM_BAKE_E2=1 run --path "game" --script "$root/qa/figures813/e2_bake.gd"
test -s game/figures813/e2_meshes.bin
run --path "game" --script "$root/qa/classes_test.gd"
run --path "game" --script "$root/qa/arts_test.gd"
run --path "game" --script "$root/qa/pacts_test.gd"
run --path "game" --script "$root/qa/academy_test.gd"
run --path "game" --script "$root/qa/grimoire_test.gd"

for test in bestiary_test bestiary_combat bestiary_ui bestiary_encounter saga_test moped_test domain_test legion_test city_test citizens_test change_test hound_test world_test orchard_test bodies86 lands86 people86 valley86 packs87 routes88 study88 evolution89 evo_ui89 ecology_catalog ecology_book ecology_play subspecies89 arsenal_finish_test materials_test materials89 bestiary_arsenal_test gear87_test custom87 arsenal_combat_test arsenal_items_test arsenal_models_test arsenal_ui_test coins810 forest810 motion810 light810 forge_style fauna_integration smith_integration joint810 packs811 realms811 roadfolk811 belt811 starter812 hands812 municipal812 people812 threat812 rivals813 guild813 frontier813 chronicle813 figures813/market figures813/motion figures813/people figures813/beasts figures813/combat813 language814 guide814 time814 work814 stadt815 lease816 charts816 economy816 arvenna816; do
  run --path "game" --script "$root/qa/$test.gd"
done

bash qa/hafen/test.sh
bash qa/ost/test.sh "" continuous
