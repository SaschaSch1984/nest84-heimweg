#!/usr/bin/env bash
# Builds ONLY local testing archives. Requires Godot 4.8, matching templates and zip.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:-tmp/E2}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
t=$(mktemp -d)
trap 'rm -rf -- "$t"' EXIT
python3 qa/e2/katalog.py
godot --headless --path game --import
for pl in Linux Windows; do
  name=Heimweg-0.8.16-E2-Wege-$pl-x64
  dir="$t/$name"
  mkdir "$dir"
  exe=Heimweg.x86_64
  if [[ "$pl" = Windows ]];then exe=Heimweg.exe; fi
  test ! -e "$dest/$name.zip"
  godot --headless --path game --export-release "$pl" "$dir/$exe"
  cp -r game/LICENSES Pakete Sprachen "$dir/"
  cp ANLEITUNG.txt ARVENNA-E2.md AUSRUESTUNG.md BESTIARIUM.txt GEGNER.md LICENSE THIRD_PARTY_NOTICES.md SPRACHEN.md PACKFORMAT.md NEU-0816.md Baukasten.html "$dir/"
  printf '%s\n' "Privater Test · $exe starten. Siehe ARVENNA-E2.md." >"$dir/START.txt"
  bash qa/e2/test.sh "$dir/Heimweg.pck"
  (cd "$t";zip -qr "$dest/$name.zip" "$name")
  unzip -tq "$dest/$name.zip"
done
