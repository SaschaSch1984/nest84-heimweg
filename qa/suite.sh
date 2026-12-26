#!/usr/bin/env bash
set -euo pipefail
base="$(cd "$(dirname "$0")" && pwd)"
game="$(realpath "${1:-$base/../game}")"
target="${2:-$base}"
mkdir -p "$target"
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
for t in contracts equipment skills grimoire_test saga_test simme_test domain_test legion_test pacts_test arts_test academy_test classes_test berufe_test lives_test interiors_qa wohnen rosen spur mirror_test grove_test portrait_test outfit_test nav; do
  export XDG_DATA_HOME="$temp/$t"
  mkdir -p "$XDG_DATA_HOME"
  run_test "$t"
done
