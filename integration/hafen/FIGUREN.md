# Figuren03 E2 am Westkai

Quelle `HEIMWEG-Figuren03-E2.zip`, SHA-256 `0766aa38ceb8a471b1f2edaa57945346a015b3e3cbbfdb2472a2633d8928a245`. Das Gesamtdelta enthält bereits die Figurenvorstufe E1. Alle 15 Laufzeitdateien und 15 Prüfdateien stimmen mit dem Liefermanifest überein. Keine Überschneidung von Pfaden oder UIDs. Die beiden Exportprofile erfassen das Geometriearchiv `game/figures813/e2_meshes.bin` (33.224.932 Bytes).

Der Anschluss an den privaten Osttor-Stand wurde einmal eingespielt. `actors.gd` und `mirror.gd` entsprechen den Prüfsummen von 03. In `hud.gd` verwendet die Inventarpuppe das Heldenprofil. In `main.gd` wurden nur Vorbereitung, Held, Figurenfabrik und Rollenzuordnung angepasst. Die Wege- und Speicherlogik bleibt erhalten. Der Postkahn erkennt seinen Fährmann über den Knotennamen. Neue Personen nutzen `make_actor` oder `new_npc`, bei getrenntem Aufbau `setup(id, "person")`.

## Prüfung im Arbeitsstand

Godot 4.8 Standard unter Linux, headless. Sechs Modulprüfungen mit 40.568 Einzelprüfungen ohne Fehler, darunter 200 Varianten, 1.406 Gelenkteile, 2.740 Ferngeometrien und die Kontaktpunkte an Waffen und Gepäck. Die zusätzliche Probe der echten Figurenfabrik bestand 20 Prüfungen zu Held, Theo, Bestiarium, Sonderrollen, Postkahn und Ersatz eines NPC ohne doppelte Instanz. Sie verwendet ein kleines Testgitter ohne Weltaufbau und Spielstände.

```bash
bash qa/figures813/e2_probe.sh "$PWD" "$(mktemp -d)" test
godot --headless --audio-driver Dummy --path game --script "$PWD/qa/figures813/e2_kai_bridge.gd"
```

Der Figurentest bewertet weder den gesamten Hafen noch die Bildrate. Bei dichter Belegung bleiben der erste Wechsel ins Nahmodell und die wiederholte Erzeugung von Personen auf Zielhardware zu messen. 03 meldete dazu einzelne langsamere Messungen im eigenen Testaufbau. Bestehende Instanzen beim Zellwechsel möglichst behalten.
