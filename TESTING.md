# Heimweg 0.8.14 · Testing

Use Godot 4.8 Standard and a temporary profile. Run commands from the repository root. The release archives include the desktop runtime. Development also needs the editor and matching export templates.

## Reproduce the local checks

```bash
python3 scripts/check-baseline.py
python3 -B tools/sprachen.py --check
export XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
godot --headless --path game --import
bash qa/suite.sh game "$(mktemp -d /tmp/heim-results.XXXXXXXX)"
```

The runner uses disposable data folders. Chronicle and tower share one profile, in that order. The remaining programs can also run individually in fresh profiles. The CI selection is in [scripts/ci-test.sh](scripts/ci-test.sh).

On Linux with a display, use a fresh profile for each of the following commands. The first exercise uses real mouse, keyboard and touch events with 3D rendering disabled. The other exercises capture live scenes through the compatibility renderer.

```bash
HEIM_TEST_UI_ONLY=1 XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)" godot --audio-driver Dummy --path game --resolution 1280x720 --script "$PWD/qa/input.gd"
export SHOTS="$(mktemp -d /tmp/heim-capture.XXXXXXXX)"
for scene in guide814 blick813; do
  XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)" godot --audio-driver Dummy --path game --rendering-method gl_compatibility --resolution 1280x720 --script "$PWD/qa/$scene.gd"
done
```

## Coverage for this revision

The local run covered all 88 distinct programs listed in [qa/suite.sh](qa/suite.sh) across separate runs. The world test was repeated after an intermediate script error. The input fixture was updated to visit a live blacksmith before choosing a profession. It now completes 119 actions. The final graphic runs used Mesa software rendering at 1280 × 720.

| Program | What it checks |
| --- | --- |
| [language814](qa/language814.gd) | Selection, persistence, invalid packs, placeholder validation and fallback |
| [guide814](qa/guide814.gd) | Menu controls and bounds, directions, collection distance, archive migration and separate saves |
| [work814](qa/work814.gd) | Workshop access, leaving before a purchase, inventory changes and physical service locations |
| [time814](qa/time814.gd) | Time skipping, chapter boundaries, reloads and profile isolation |
| [chronicle](qa/chronicle.gd) and [tower](qa/tower.gd) | Lina's storyline and subsequent combat progression |

The previous-project checks require **separate** source folders. Use `bash qa/profil813.sh /path/to/0.8.13`, `bash qa/migrate812.sh /path/to/0.8.12` and `bash qa/pack810.sh /path/to/0.8.9/game`. The latter removes and restores Mondhain in a disposable copy. The mail migration explicitly compares the prior world state, the old letters moved into the personal archive and their read status. Original and backup files stayed byte-identical in the three exercises.

## Desktop exports

Run `bash scripts/release-desktop.sh v0.8.14 "$(mktemp -d)"` with both desktop export templates installed. The script validates the version, executable formats and ZIP integrity, then writes SHA256SUMS.txt. Extract the entire folder for each platform.

Both exported resource packs ran language814, guide814, time814, work814 and guild813 with the Linux Godot runtime. The Linux executable also started under X11. Native Windows startup, hardware frame rates and extended play sessions remain manual checks. The English glossary check covers dictionary consistency. It cannot certify full-game translation or all text widths.
