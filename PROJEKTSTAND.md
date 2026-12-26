# Heimweg 0.8.9 · Glut und Gebein

Gemeinsame Basis für Hauptspiel, Bestiarium und Waffenkammer ist [main](https://github.com/SaschaSch1984/nest84-heimweg/tree/main). Die Versionsnummer steht in [game/project.godot](game/project.godot). Der Vergleich mit [integration/baseline.json](integration/baseline.json) läuft beim Testen automatisch.

| Bereich | Integrierter Stand | Schnittstelle |
| --- | --- | --- |
| Hauptspiel | Freies Lernen aus 0.8.8, vier Formen je einsetzbarer Kunst | Stabile Kunst-ID in Grimoire, Lernplan und Evolution |
| Bestiarium | Unterarten 1.1 mit 100 Grundarten und 448 Unterarten | Grundart für Quest und Beute, Form für Aussehen, Werte und Verhalten |
| Waffenkammer | Waffenkammer 2.0 mit 1.387 Grundmustern, 81 Werkstoffen und 106.207 zusätzlichen Ausführungen | Textschlüssel für Ausrüstung und Material, numerische IDs nur innerhalb eines Spielstands |
| Erweiterungen | Mondhain ergänzt zwei Gegner und zwei Ausrüstungsstücke | JSON nach [heimweg.pack/1](PACKFORMAT.md) |

## Änderungen zusammenführen

1. Vor dem Start den aktuellen Commit auf main prüfen. Den gemeinsamen Quellstand für alle drei Bereiche verwenden. Frühere Sonderfassungen auf Basis von 0.8.6 sind historische Teststände.
2. Für neue Inhalte mit vorhandenen Vorlagen ein JSON-Paket mit eigener Kennung erstellen. Der [Baukasten](Baukasten.html) und die beiden Textvorlagen im Ordner docs kennen dieselbe Schnittstelle. Eigene Ausrüstung verwendet die ursprünglichen 1.380 Vorlagen. Individuell gestaltete Paketstücke behalten ihre festgelegte Ausführung.
3. Neue Gegner können über das Feld `drop` auf den Textschlüssel eines neuen Gegenstands verweisen. Die Reihenfolge bekannter Vorlagen und Künste bleibt erhalten. Bestehende Spielstände kennen die numerischen IDs gepackter Gegenstände bereits. `hw_front` hält den bisherigen Bereich frei.
4. Bei einer Änderung an mehreren Bereichen zusammen testen. Den gemeinsamen Versionsstand pro fertiger Ausgabe einmal erhöhen. Vor einer Veröffentlichung angeben, welche Artefakte getestet wurden.

## Prüfen

Mit Godot 4.8 Standard und Python 3 im Suchpfad aus dem Projektordner ausführen.

```bash
python3 scripts/check-baseline.py
bash scripts/ci-test.sh
bash qa/cross87.sh
```

Der Pakettest verbindet einen Silberwolf aus dem Gegnerpaket und ein Silberwams aus dem Ausrüstungspaket. Die längeren Spieltests laufen mit `bash qa/suite.sh game "$(mktemp -d)"`. Die Verfahren für Originalspielstände stehen in [TESTING.md](TESTING.md).

## Spielstände

Der Hauptzweig schreibt eigene Dateien nach dem Muster `heimweg_089_N.sav`. Ein neuer Platz sucht zuerst in 0.8.8, dann in 0.8.7 und älteren Hauptversionen. Die ursprünglichen Dateien und Sicherungen bleiben erhalten. Separate Testprofile der beiden Sonderfassungen gehören weiterhin zur jeweiligen Testfassung.
