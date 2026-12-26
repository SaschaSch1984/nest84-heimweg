#!/usr/bin/env bash
set -euo pipefail
base="$(cd "$(dirname "$0")" && pwd)"
game="$(realpath "${1:-$base/../game}")"
target="${2:-$base}"
mkdir -p "$target/figures813"
export XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
temp="$XDG_DATA_HOME"
trap 'rm -rf "$temp"' EXIT
run_test() {
  testname=$1
  shift
  if ! timeout 240 godot --headless --audio-driver Dummy --path "$game" --script "$base/$testname.gd" -- "$@" > "$target/$testname.log" 2>&1 || grep -Eq 'ERROR:|^FAIL' "$target/$testname.log"; then
     echo "FAIL $testname"
     grep -m5 -A3 'ERROR:\|^FAIL' "$target/$testname.log" || tail -10 "$target/$testname.log"
     exit 1
  fi
  grep -Ei 'failures|NAVIGATION passed|TOWER kills|INTERIORS targets|dragon active' "$target/$testname.log" || tail -6 "$target/$testname.log"
}
run_test chronicle
run_test tower slow
for t in contracts equipment skills grimoire_test saga_test moped_test domain_test legion_test pacts_test arts_test academy_test classes_test berufe_test lives_test interiors_qa wohnen rosen spur mirror_test grove_test portrait_test outfit_test nav city_test citizens_test change_test hound_test world_test orchard_test bodies86 lands86 people86 valley86 packs87 routes88 study88 evolution89 evo_ui89 ecology_catalog ecology_book ecology_play subspecies89 arsenal_finish_test materials_test materials89 bestiary_arsenal_test gear87_test custom87 arsenal_combat_test arsenal_items_test arsenal_models_test arsenal_ui_test coins810 forest810 motion810 light810 bestiary_test bestiary_encounter bestiary_combat bestiary_ui forge_style fauna_integration smith_integration joint810 packs811 realms811 roadfolk811 belt811 starter812 hands812 municipal812 people812 threat812 rivals813 guild813 frontier813 chronicle813 figures813/motion figures813/market figures813/people figures813/beasts figures813/combat813 language814 guide814 time814 work814 stadt815 lease816 charts816 economy816 arvenna816; do
  export XDG_DATA_HOME="$temp/$t"
  if [[ "$t" == arvenna816 ]]; then export FULL=1; fi
  mkdir -p "$XDG_DATA_HOME"
  run_test "$t"
done
