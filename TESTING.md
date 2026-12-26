# E2 · aktuelle Prüfreihe

[Anleitung, Ergebnisse und Grenzen](integration/wege/WEGE.md). Die Abschnitte darunter gehören zu früheren Prüfreihen.

# Private Prüfung · Arvenna E1 · 26. Dezember 2026

Ausgangsprojekt Heimweg-0.8.16-Godot.zip mit SHA-256 `b424965e8b4da81613c9fd009bf4819544b31c742c6f60bd14f180c7857a499c`. E1-Sammelarchiv mit SHA-256 `f433b74c4a3f9299e7aa509698a4ffbc28599ae68d0c8210497e5a9aef0fd227`. Der Originalplan, die zwölf Verträge und das Regionsverzeichnis stimmen mit den Referenzen überein. Die Importdateien von Godot sind zusätzlich zu den unveränderten 175 Quelldateien enthalten.

## Erneut prüfen unter Linux

Godot 4.8 Standard. In der Projektwurzel mit Bash ausführen. Für jeden Lauf einen leeren, temporären Profilordner verwenden.

```bash
set -eu
work=$(mktemp -d /tmp/heim-test.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/import" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
sha256sum -c integration/e1-originale.sha256
python3 scripts/check-baseline.py
python3 -B tools/sprachen.py --check
godot --headless --path game --editor --import
python3 qa/manifest_e1.py --json > "$work/cells.json"
for check in seams_e1 adapter_inputs_e1 sites_e1; do
    XDG_DATA_HOME="$work/$check" godot --headless --audio-driver Dummy --path game --script "$PWD/qa/$check.gd"
done
E1_LOW=1 XDG_DATA_HOME="$work/low" godot --headless --audio-driver Dummy --path game --script "$PWD/qa/sites_e1.gd"
```

Für den Fenstertest in derselben Shell ein Verzeichnis mit `mkdir "$work/shots"` anlegen und `SHOTS="$work/shots" XDG_DATA_HOME="$work/window" godot --rendering-method gl_compatibility --audio-driver Dummy --path game --script "$PWD/qa/sites_e1.gd"` ausführen. Ausgewählte Aufnahmen liegen in `docs/e1/`. Die Dateien im temporären Verzeichnis verschwinden beim Beenden der Shell.

Für die zwei versionsübergreifenden Läufe separat die jeweiligen unveränderten Projekte auspacken. `bash qa/sites_legacy_e1.sh /pfad/zu/0.8.15/game` und `bash qa/carry_e1.sh /pfad/zu/0.8.16-vor-E1/game` erzeugen Testprofile. Die private Ausgabe lässt sich mit Exportvorlagen und `bash scripts/e1-desktop.sh v0.8.16 /absoluter/neuer/ausgabeordner` erstellen. Die Prüfwerte der ausgelieferten ZIPs stehen in `integration/desktop-e1.sha256`.

## Ergebnisse und offene Prüfungen

| Prüfung | Beobachtung |
|---|---|
| Instanzen und Eingaben | 12 Ortsproben mit 61 eindeutigen Zellinstanzen, 52 lokale Interaktionsproben, 42 Dialogschlüssel. Neue UI-Texte und lokale Lesetexte in Englisch ergänzt. Kein Anspruch auf vollständig übersetzte Gebietsmodule. |
| A06 | Zwei 0.8.15-Profile mit und ohne Haus. In der Probe mit dem Testkörper von X −640, Z −1498 über die Treppe bis X −648,95, Z −1518 auf Y 27,02 gelaufen. Wohnungstext ohne Kosten oder Beitritt. Gespeichert und geladen wurde am ursprünglichen Kampagnenort, danach A05 im Atlas ausgewählt. |
| 0.8.16 vor E1 | Zwei Teststände mit Sicherungen. Nach Speichern in eigenen Plätzen und Neuladen vier übereinstimmende SHA-256-Werte der Originale. |
| P14, P04, P20 und 17 weitere Anschlüsse | 12 positive Ortskontrollen. 0 Treffer auf 40 Seiten mit je 81 Rand- und 325 Zufahrtsabfragen. Der Prüfstatus „absent“ sperrt die Abnahme fachlich. Kein fertiger Übergang, keine durchgehende Reise, kein Wagenversuch. Die 40 Richtungen aus der älteren Prüfung betreffen das Planmodell. |
| Zellen | `integration/e1-cells.json` enthält globale Rasterindizes und lokale Positionen nach Initialisierung. In E1 stellt der Loader die ganze Region einmal bereit. Sichtbare und physische Überstände sind konservative Projektionen auf das 256-m-Raster, keine Belege für eine Verletzung von Gebietsgrenzen. |
| Weitere Befunde | A04 Weg 2 trifft an zwei Stellen eine Mauer. A05 Feuertiegel hat gut 85 m Höhenunterschied zur Altstadt. Bei der Wegeplanung mehrere Ebenen in A02, A03, A06, A09 und A11 berücksichtigen. |
| Darstellung | Linux mit X11, OpenGL-Kompatibilität und Mesa llvmpipe. 510 Prüfungen einschließlich Bildschaltflächen. Niedrige Detailstufe separat ohne Fenster geprüft. Regen, native Windows-Ausführung, RTX-Bildrate, echte Reise und dauerhafte Interaktionen der Ortsproben sind offen. |
| Exporte | Linux ausführbar gestartet. Beide PCK-Dateien mit dem Linux-Editor geprüft. Je 234 Prüfungen der Ortsproben, 801 im Wegemodell, 31 Karten-, 113 Miet- und 65 Wirtschaftsprüfungen ohne Fehler. Danach im Testskript je zwölf Prüfungen der Detailstufe ergänzt. |

### Arbeitsdaten für E2

`integration/e1-gates.json` dokumentiert beide lokalen Anschlusspunkte, Weltkoordinaten, Orientierung und Distanzuntergrenzen zu Kollisions- und Sichtgeometrie. `integration/e2-profile.csv` enthält je 81 Koordinaten pro Seite für P14, P04 und P20. Das 4-m-Raster ist ein Startausschnitt je Übergang. Der vollständige gemeinsame Rand einschließlich Endpunkt bleibt abzustimmen. `gate_y` ist die Vorgabe am Übergang. `road_target_y` gilt für Rasterpunkte auf der geraden Fahrbahn. Für die tatsächliche Abnahme die ganze Breite samt Seitenstreifen prüfen. `measured_y`, `surface` und `water` sind von den Nachbarn gemeinsam zu befüllen. Die Datei enthält keine erfundenen Höhenmessungen.

---

# Heimweg 0.8.16 · Testing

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
for scene in stadt815 guide814 blick813; do
  XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)" godot --audio-driver Dummy --path game --rendering-method gl_compatibility --resolution 1280x720 --script "$PWD/qa/$scene.gd"
done
```

## 0.8.16 focused tests

Use separate disposable profiles under /tmp/heim-test.XXXXXXXX for each execution. In addition to the suite above, run these checks with the original 0.8.15 game in a separate directory.

```bash
bash qa/migration816.sh /path/to/0.8.15/game
python3 qa/regions816.py
XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)" FULL=1 godot --headless --path game --script "$PWD/qa/arvenna816.gd"
```

- charts816 exercises acquisition, balances, failed saves, field surveys, legacy access, editing and reload.
- lease816 exercises tours, door access, rent, renewal, buying, refunds, time skips, inventory protection and persistence.
- economy816 exercises sign-off, location, elapsed play time, settlement, demand and progression.
- arvenna816 exercises the map, keyboard shortcuts, the travel sandbox, near and far sides, player restoration and save continuity. FULL=1 includes all 20 transitions. The default is P14.
- regions816 uses disposable substitute scenes to test grid cells, coordinates and both directions independently of authored terrain. This is separate from tests of the shipped game.
- migration816 uses genuine 0.8.15 saves with and without ownership, plus backup recovery and a new character.

## Prior city checks from 0.8.15

This is a targeted playtest. It covered 28 distinct test programs, plus 119 actions in the graphical input test. The complete historical suite remains available in qa/suite.sh. A dedicated navigation run passed 810 routes. The renderer used the Linux compatibility backend with Mesa software rendering at 1280 × 720.

| Program | What it checks |
| --- | --- |
| [stadt815](qa/stadt815.gd) | Sixteen icons, menu hitboxes, language, route selection and filters, collected mail, courier and quest states, empty chests, photo mode, incident expiry and a gallery of 3D views |
| [nav](qa/nav.gd) | Routes and arrival at existing destinations |
| [municipal812](qa/municipal812.gd) | Simulated city events and their duration |
| [light810](qa/light810.gd) | Lighting toggles, weather and environments |
| [work814](qa/work814.gd) | Access to physical services on arrival and after leaving |
| [guide814](qa/guide814.gd) | Wayfinder actions, postal collection and saves |

The city scenes use generated test characters. The incident list in the test includes injected civic states for coverage. Normal play only displays active events. The screenshots packaged in docs/0815 use the default city state.

The previous-project checks require **separate** source folders. Use `bash qa/profil813.sh /path/to/0.8.14` or `bash qa/profil813.sh /path/to/0.8.13`, `bash qa/migrate812.sh /path/to/0.8.12` and `bash qa/pack810.sh /path/to/0.8.9/game`. The latter removes and restores Mondhain in a disposable copy. The mail migration explicitly compares the prior world state, the old letters moved into the personal archive and their read status. Original and backup files stayed byte-identical in these exercises.

## Desktop exports

Run `bash scripts/release-desktop.sh v0.8.16 "$(mktemp -d)"` with both desktop export templates installed. The script validates the version, executable formats and ZIP integrity, then writes SHA256SUMS.txt. Extract the entire folder for each platform.

Recheck the extracted Linux executable under X11 and both .pck files with the Linux Godot runtime. Cross-exporting and testing a Windows resource pack on Linux does not verify native Windows startup. Dedicated GPU frame rates and extended play sessions need separate measurements.

## Local test record for the private build

Godot 4.8 Standard on Linux x86-64. In each of the two extracted desktop resource packs the headless checks passed for arvenna816 (782 assertions, 20 routes), charts816 (31), lease816 (113), economy816 (65) and language814 (30). The Windows pack was loaded with Linux Godot. The Linux executable started under X11 with Mesa llvmpipe. No native Windows test or RTX measurement was made. The desktop ZIP digests are in [desktop-0816.sha256](integration/desktop-0816.sha256).

The synthetic district fixture passed 642 assertions in 40 directions. The in-game X11 pass checked layout and the P14 preview. The previous-version tests passed with 0.8.15, including two prior profiles and their backups, and separately with 0.8.11 to 0.8.14. The 0.8.9 Mondhain fixture was loaded, suspended and restored in a copy. The prior 0.8.13/14 test initially expected the old filenames to rotate. Its revised checks require the old primary and fallback bytes to stay untouched and the recovered data to be saved to a different file.

The targeted regression checks include navigation, city signs, bridges, existing travel destinations, lighting, the companion quest, time, mail, crafting and combat. The entire historical suite was not run for this private build. The current edge heights and physical blocker checks can be regenerated by running qa/edges816.gd in an empty temporary profile and saving the JSON after the EDGES prefix.
