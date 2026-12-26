# Figurenvergleich mit räumlichen Aufzeichnungen

Die Testszene beginnt über das vorhandene `main.tscn`. Die Kamera, die im Spiel sichtbaren 3D-Modelle und ihre Gelenkstellungen stammen aus dem jeweils geprüften Stand. Für einen direkten Vergleich brauchen beide Durchgänge dieselbe Fassung des Testskripts, dieselbe Spielgeschwindigkeit, Kamerafahrt, Auflösung und Bildfolge. Die zweite Bildserie bekommt den identischen Beleuchtungsaufbau.

## Aussagekraft der Aufnahmen

Die hier erzeugten Bilder sind **separate 3D-Darstellungen der erfassten Spielzustände**. Das System konnte keinen Grafikdesktop öffnen. Bei einem Versuch mit `--display-driver headless --rendering-method gl_compatibility --rendering-driver opengl3` meldete der Godot-Prozess zwar die Methode, das Testfenster hatte aber keinen aktiven Grafikadapter. Der Texturzugriff auf das Fenster ergab im Dummy-Renderer kein Bild. Die gemeldeten null Zeichenaufrufe sind kein gültiger Leistungswert.

`capture.gd` liest aus der laufenden Hauptszene die sichtbaren MeshInstance3D-Knoten und MultiMesh-Instanzen. Es speichert die Dreiecke jeder verwendeten Oberfläche einmal im Arbeitsverzeichnis und für jedes Bild die aktuellen Welttransformationen, Farben, ausgewählten Materialparameter und die perspektivische Kamera. Der Test darf eine ungefähre Sichtweite vorgeben. Knoten aus der Benutzeroberfläche, Bildschirmfilter, Partikel und Hilfsobjekte unter der Kamera werden ausgelassen. Versteckte oder zum Entfernen vorgemerkte Objekte werden übersprungen.

`render.py` liest die Aufzeichnung und rastert die vollständige Geometrie in einer lokalen OpenGL-ES-3-Umgebung. Im Prüflauf kam Mesa 25.0.7 mit llvmpipe und LLVM 19.1.7 auf Linux zum Einsatz. Die Aufnahmen zeigen das Spiel mit einer eigenen Beleuchtung und eigener Schattenkarte. Der Renderer liest für die folgenden Oberflächen die jeweiligen Vertex- und Fragmentfunktionen direkt aus dem Spielprojekt und bindet sie mit einem vereinfachten Material- und Lichtmodell ein.

- Gesichter und Kleidung aus `portrait812` und `tailoring812` sowie die neuen Funktionen aus `people_face` und `people_weave`.
- Fell, Schuppen und Narben aus `look_coat`, Rivalenmerkmale aus `beasts_mark`.
- Ausrüstung aus `visual_weather` und Oberflächen der Umgebung aus `study`.

Wasser, Vegetationsmasken, Niederschlag und Fernnebel sind angenähert. Für übrige Materialien gelten Grund- und Vertexfarben. Das Schattenbild entsteht aus den Dreiecken vor einer zusätzlichen Shader-Verformung. Die tatsächliche Darstellung des Spiels kann insbesondere bei Licht, Transparenz, Überlagerungen, Stoff, Vegetation und Reflexionen abweichen. Die Wiederholungen und die Bewegungen bleiben im geometrischen Vergleich prüfbar. Die Zeiten der Aufzeichnung, die Dauer der Rasterung und die Zahl der gespeicherten Oberflächen messen weder Godots Bildrate noch die Zeichenaufrufe einer Desktop-GPU.

## Vergleich wiederholen

Benötigt werden Godot 4.8 Standard sowie Python 3 mit NumPy, Pillow und den Linux-Bibliotheken für EGL und OpenGL ES 3. Das Beispiel läuft im Stamm der integrierten Testkopie. Der angegebene Ausgabepfad wird neu angelegt. Für die Referenzmessung auf einen separat entpackten, unveränderten 0.8.12-Projektstamm mit dem Unterordner `game` verweisen. Die temporären Benutzerprofile enthalten zu Beginn keine Spielstände. Die folgenden Befehle setzen das Marktskript mit den beiden Umgebungsvariablen voraus.

```bash
set -euo pipefail
probe="$PWD/qa/figures813"
result="$(mktemp -d /tmp/figures813-capture.XXXXXXXX)"
record_market() (
    set -eu
    export XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
    trap 'rm -rf -- "$XDG_DATA_HOME"' EXIT
    export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
    export CAPTURE_SCRIPT="$probe/capture.gd"
    export CAPTURE_ROOT="$result/$2"
    godot --headless --audio-driver Dummy --path "$1/game" --script "$probe/market.gd"
    python3 "$probe/render.py" "$CAPTURE_ROOT" --width 640 --height 420 \
        --output "$result/$2-png" --ss 2
)
record_market "$PWD" probe
if [[ -n "${ORIGINAL_812:-}" ]]; then
    record_market "$ORIGINAL_812" original
fi
printf '%s\n' "$result"
```

Der Referenzlauf lädt die QA-Skripte von außen. Alle gemeinsamen Basisshader stammen bei unverändertem 0.8.12-Stand und der vorliegenden Testkopie aus denselben Quelldateien. Änderungen an diesen Dateien erfordern für beide Bildserien eine neue Prüfung.

Mit `SAMPLES=1` werden nur die ausgewählten Bilder aufgezeichnet. `--frames 0:10` rendert die ersten zehn Einträge einer Aufzeichnung. `--frames 0,4,8` wählt einzelne Einträge aus. Die PNG-Namen zählen ab null in der Reihenfolge der aufgezeichneten Bilder. `--ss 2` berechnet die doppelte Breite und Höhe vor der Ausgabe für glattere Silhouetten. Dasselbe Bildformat sollte auch bei größeren Einzelbildern erhalten bleiben.

Für eigene Testläufe wird nach dem Erstellen der Szene einmal `rec.begin(absolute_directory, width, height)` aufgerufen. Pro erfasster Pose folgt `rec.frame(g.cam, {"time": seconds, "rain": wetness, "range": 46.0})`. Nach dem letzten Bild schließt `rec.finish()` die Dateien `meshes.bin`, `catalog.json` und `frames.jsonl`. Für Leistungsvergleiche die Aufnahme vollständig deaktivieren und erst nach dem Aufwärmen messen.

## Aufnahme abgleichen

Nach beiden vollständigen Durchläufen die Daten aus dem obigen Beispiel vergleichen. Python 3.10 oder höher prüft die exakt gleiche Kamerafahrt und die Verschiebung des belasteten Fußpunkts. Das Skript berechnet außerdem die Zeichenbefehle der separaten Wiedergabe.

```bash
python3 "$probe/compare.py" "$result/original" "$result/probe"
```

Die Nahaufnahmen des Rivalen verwenden dieselbe Detailstufe auf beiden Seiten des Speicher- und Ladevorgangs. Die QA-Kamera richtet sich an der Körpermitte aus. Das Skript blendet den Helden aus und stellt seine Sichtbarkeit nach dem Bild wieder her. Für die optionalen Nahaufnahmen aus dem integrierten Projektstamm den folgenden Befehl ausführen.

```bash
(
    set -eu
    export XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
    trap 'rm -rf -- "$XDG_DATA_HOME"' EXIT
    export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
    export CAPTURE_SCRIPT="$PWD/qa/figures813/capture.gd"
    export RIVAL_CAPTURE="$(mktemp -d /tmp/figures813-rival.XXXXXXXX)"
    godot --headless --audio-driver Dummy --path game --script "$PWD/qa/figures813/beasts.gd"
    python3 qa/figures813/render.py "$RIVAL_CAPTURE" --width 640 --height 420 --output "$RIVAL_CAPTURE/bilder" --ss 2
    printf '%s\n' "$RIVAL_CAPTURE/bilder"
)
```
