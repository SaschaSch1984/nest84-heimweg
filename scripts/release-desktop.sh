#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
tag=${1:?Usage: release-desktop.sh vMAJOR.MINOR.PATCH ABSOLUTE_OUTPUT_DIRECTORY}
out=${2:?Missing output directory}
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$out" == /* ]]
mkdir -p "$out"
version=${tag#v}
project=game
product=Heimweg
# Prevent packaging a different game version under this tag.
grep -Fxq "config/version=\"$version\"" "$project/project.godot" || { echo "Version mismatch for $tag" >&2; exit 1; }
godot --headless --path "$root/$project" --import
HEIM_BAKE_E2=1 godot --headless --path "$root/$project" --script "$root/qa/figures813/e2_bake.gd"
test -s "$root/$project/figures813/e2_meshes.bin"
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
# Preserve the project and engine license notices in the standalone archives.
for platform in Windows Linux; do
  folder="$temp/$product-$version-$platform-x64"
  mkdir -p "$folder"
  if [[ "$platform" == Windows ]]; then
    exe="$folder/$product.exe"
  else
    exe="$folder/$product.x86_64"
  fi
  godot --headless --path "$root/$project" --export-release "$platform" "$exe"
  test -s "$exe"
  test -s "$folder/$product.pck"
  if [[ "$platform" == Linux ]]; then
    chmod +x "$exe"
    file "$exe" | grep -q 'ELF.*64-bit'
  else
    file "$exe" | grep -q 'PE32+'
  fi
  cp "$root/HAFEN.md" "$root/OSTTOR.md" "$root/ARVENNA-E2.md" "$root/NEU-0810.md" "$root/NEU-0811.md" "$root/NEU-0812.md" "$root/NEU-0813.md" "$root/NEU-0814.md" "$root/NEU-0815.md" "$root/NEU-0816.md" "$root/SPRACHEN.md" "$root/PROJEKTSTAND.md" "$root/ANLEITUNG.txt" "$root/LICENSE" "$root/THIRD_PARTY_NOTICES.md" "$folder/"
  cp -r "$root/$project/LICENSES" "$root/Pakete" "$root/Sprachen" "$root/docs" "$folder/"
  cp "$root/Baukasten.html" "$root/PACKFORMAT.md" "$root/GEGNER.md" "$root/AUSRUESTUNG.md" "$root/BESTIARIUM.txt" "$folder/"
  cp "$root/docs/Weltentwurf.html" "$folder/"
  if [[ -d "$root/$project/art" ]]; then
    find "$root/$project/art" -maxdepth 1 -type f \( -iname '*OFL*.txt' -o -iname '*license*.txt' \) -exec cp {} "$folder/LICENSES/" \;
  fi
  printf '%s\n' "Heimweg $tag (unsigned alpha). Extract the complete folder and start $(basename "$exe"). See ANLEITUNG.txt for controls." > "$folder/START.txt"
  (cd "$temp"; zip -qr "$out/$product-$version-$platform-x64.zip" "$(basename "$folder")")
  unzip -tq "$out/$product-$version-$platform-x64.zip"
done
(cd "$out"; sha256sum -- "$product-$version-Windows-x64.zip" "$product-$version-Linux-x64.zip" > SHA256SUMS.txt)
