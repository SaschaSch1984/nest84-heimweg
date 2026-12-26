# Heimweg 0.8.10 · Licht über Aurecanto

Die spielbare Alpha ergänzt die Feinschmiede und die lebendige Wildnis. [Neu in 0.8.10](NEU-0810.md) beschreibt den Einstieg und die Grenzen der Alpha. Die Tests stehen in [TESTING.md](TESTING.md).

## Gemeinsame Schnittstellen

- `game/smith.gd` verwaltet Kosten, Werkzeug, Original, Besitz, Treffer und Tagesrettung. Die Waffenkammer öffnet die Feinschmiede. Der Block `s.forge810` enthält Metadaten zu bestehenden Textschlüsseln. Die Ausrüstungsgrafik liegt in `game/forge_style.gd`.
- `game/fauna_link.gd` bindet reguläre Begegnungen an `s.wildlife810`. Die dynamischen Ziele bleiben bei `wild86.gd`. `fieldbook810.gd` zeigt Beobachtungen und Pflege im Wildnisbuch. `ecology/feeding.gd` trennt Probe und Verbrauch.
- Die beiden neuen Blöcke sind optional und starten mit `v=1`. Geschrieben wird zentral in `game/main.gd`. Das vollständige Dateiformat einschließlich Längenfeld muss unter 8 MiB bleiben. Umschmieden, Verkauf und Einschmelzen werden bei einem Schreibfehler rückgängig gemacht.
- Wenn Wildtiere sich gegenseitig besiegen, erhält der Spieler keine Belohnung. `fight.gd` bestätigt den Sieg einmal. Die Zuordnung für den Vorrat bleibt bei `arsenal.salvage`. Der Materialhinweis der Schmiede ist keine zweite Gutschrift.

- `g.polish.surface_state(under_roof)` liefert eine Kopie mit `wetness`, `snow`, `mud`, `wind`, `indoors` und `detail` von 0 bis 3. Unter Dach übergibt der Aufrufer `true`. Globale Wettereinstellungen liegen bei der Hauptentwicklung. Änderungen an gemeinsam genutzten Meshen oder Materialien würden alle Exemplare betreffen.
- `game/coins810.gd` verwendet `s.coins` in ganzen Kupferstücken. `short` und `full` formatieren, `total` und `split` rechnen um. `debit` prüft und bucht bei Erfolg genau einmal ab. Der Vorschauwert in der Geldbörse verändert keinen Bestand. Die Kasse beim Kauf bleibt beim Hauptspiel.
- Im Nahkampf prüft `fight.gd` zum Kontaktzeitpunkt Reichweite und Ziel. Bei einer Rolle, einem Wechsel oder einem Szenenübergang kann der Schlag verfallen. Belohnung und Verwertung laufen weiterhin über den bestehenden einzelnen Siegpfad. `heimweg.pack/1`, Katalogreihenfolge und `hw_front` bleiben unverändert.
- Der Leuchtturm liest Ilvis vorhandene Antworten. Licht, Wald und Spuren schreiben keine eigenen Felder in den Spielstand.

Die Versionsnummer steht in [game/project.godot](game/project.godot). Der Vergleich mit [integration/baseline.json](integration/baseline.json) läuft beim Testen automatisch.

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

Diese Integration schreibt eigene Dateien nach dem Muster `heimweg_0810_N.sav`. Ein neuer Platz sucht zuerst in 0.8.9, dann in 0.8.8, 0.8.7 und älteren Hauptversionen. Die ursprünglichen Dateien und Sicherungen bleiben erhalten. Separate Testprofile der beiden Sonderfassungen gehören weiterhin zur jeweiligen Testfassung.
