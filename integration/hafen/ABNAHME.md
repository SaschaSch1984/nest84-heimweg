# Heimweg 0.8.16 · Westkai am 26. Dezember 2026

**Private Testfassung.** Laufende Osttor-Grundlage mit den über Sakura gelieferten Fachständen. GitHub und NEST84 behalten ihren bisherigen Stand. Der Westkai in der Spielwelt liegt in der Altstadt. Der A05-Ortsanker am Wasser außerhalb der Stadt hat einen anderen Ursprung und bleibt unverändert.

## Was gemeinsam geprüft wurde

| Bereich | Ergebnis | Beleg |
|---|---|---|
| Spieldaten | Beide Godot-4.8-Exporte lieferten dieselben 131.578.288 Bytes. Beide Downloadarchive mit CRC, Inhaltsvergleich der Spieldaten und unter Linux gesetztem Ausführungsrecht geprüft. | [SHA-256 der Spieldaten](Spieldaten.sha256), [Downloadarchive](Downloads.txt) |
| Hafen im exportierten Spiel | Zwei Prozesse. Südweg → Hafenmeisterin → fünf Halte auf der Heimkehr → Fuhrhof → Lehrling → Fähre → Werftmeister. Speichern und Laden am Südufer, Reuse behalten, Rückfahrt, einmalig 18 Kupfer, zwei weitere Überfahrten und Rückkehr zum alten Westkai. 1.116 und 810 Simulationsschritte, jeweils null Fehler. Keine neuen Instanzen von Held, Theo, Welt, Schiff oder Fähre während der einzelnen Reisen. Abstand zu Theo höchstens 1,65 m. Arbeitswege tagsüber, Regen- und Nachtruhe separat geprüft. | [Kampagne](Kampagne.txt) |
| Sonderfälle | Eigener Probelauf ohne Mondhain. Stadtplan und Wegskizze, verweigerte Besichtigung bei Feindschaft, früher Ausstieg am ersten Halt, kein vorzeitig erscheinender Theo, leere Fähre vom gegenüberliegenden Ufer anfordern. | [Zugang](Zugang.txt) |
| Bestehende Oststraße | Gemeinsames exportiertes Paket in einer laufenden Partie vom Südweg durch den Windpass über P04 bis zur kostenlosen Besichtigung in Kleehagen und zurück. Regen und Umkehr, 18.638 Simulationsschritte, 92.921 Wegproben, ohne Fehler. | [Osttor](Osttor.txt) |
| Altdaten | Zwei isolierte, mit 0.8.15 erzeugte Teststände, ihre Sicherungen und vier Kopien mit SHA-256 verglichen. Getrennte P04-Prüfstrecke mit Neustart und Besichtigung. Eigentümer behält 12.345 Kupfer und Haus, zweites Profil 9.999 Kupfer ohne Haus. 34 + 626 + 638 Prüfungen. Die Testfigur auf dieser Strecke ist unabhängig von der Kampagnenposition. | [Profilprobe](Profilprobe.txt) |
| Gebiete | Alle elf E3-Lieferungen und A02 P0 einmal eingespielt. 199 Deltapfade. 20.268 regionale Dateiprüfsummen, zwölf Verträge, 18.433 registrierte Zellen. Insgesamt 327 eindeutige UID-Dateien im gesamten Spielprojekt. Die 120 kontrollierten Läufe betreffen die 20 Grenzabschnitte. Sie erlauben keine Aussage über jede Straße der Insel. | [Befunde je Gebiet](REGIONEN.md), [Einzeltests](Regionen-Test.txt), [Delta](regionen.json) |
| Heimkehr | Einmalig übernommener Rumpf, 6.481 Einzelprüfungen einschließlich der physikalischen Gangwayprobe. Der Spielrundgang folgt den vermessenen Wegen. | [Liegeplatz und Grenzen](SCHIFF.md) |
| Personen | Figuren03 E2 einmal eingebunden. Die E1-Teile sind enthalten. 40.568 Modulprüfungen und 20 weitere zur Figurenfabrik. | [Details](FIGUREN.md) |

## Sichtprüfung und Grenzen

Linux, Godot 4.8 Standard, OpenGL Compatibility mit Mesa llvmpipe. Der erste Versuch mit voller Sichtweite wurde beim Rendern vom System beendet. Die Wiederholung mit 124 m Kamerareichweite für die Prüfbilder deckte Bäume im Wasser und die alte Schaumlinie auf. Beides korrigiert und erneut im Grafikfenster geprüft. Die [Aufnahmen](Bilder) stammen aus dem Spielprojekt bei 1.152 × 648 Pixeln, mit ausgeblendeter Oberfläche und teilweise versetzter Kamera. Anschließend wurden Ufersicherung für Theo, Rücksetzen des Fotomodus und das Ablegen des Transportguts nachgeschärft. Die abschließenden Kampagnenprüfungen liefen mit dem exportierten Paket ohne Grafikfenster. Das native Linux-Programm startete mit eigenem Fenster bis zum Menü. Der Grafiktreiber meldete fehlende VSync-Unterstützung. [Durchlauf](Fenster.txt) und [Linux-Start](Linux.txt).

Keine native Windows-Prüfung, keine RTX-Messung, keine Bildratenzusage. Die Hafenreise findet im bestehenden Weltknoten statt. Die Heimkehr fährt noch nicht durch die beiden alten Brücken. Hauptdeck als geführter Besuch, kein Unterdeck. 22,4 Prozent Rampensteigung, Tavias selbstständiger Landgang ungeprüft. Ein Spielstand während einer Hafenetappe führt zum letzten sicheren Anleger. Die Fähigkeiten der neuen Personen und die regionalen Tagesabläufe werden je Gebiet weiterentwickelt. In Rabenfurt weicht ein Lauf mit gleichförmigen Schritten ab. Am Ostkap bleibt der separate direkte Schubversuch offen. Vor Freigabe weiterer Inselrouten die Details in REGIONEN.md beachten.

## Wiederholen

In der Projektwurzel mit Godot 4.8 Standard, Bash und Python 3 ausführen. Die Spieltests verwenden eigene temporäre Profile. Für das exportierte Spiel den absoluten Pfad zu Heimweg.pck als erstes Argument an das jeweilige Testskript übergeben.

```bash
godot --headless --path game --editor --import
python3 scripts/check-baseline.py
python3 qa/hafen/regionen.py
bash qa/hafen/test.sh
bash qa/ost/test.sh "" continuous
godot --headless --fixed-fps 60 --path game --script "$PWD/qa/hafen/schiff/test.gd"
bash qa/hafen/regionen.sh
```

Der frühere Test der Profilkopien benötigt zusätzlich die originale 0.8.15-Projektwurzel, siehe `qa/e2/p04_async/LIESMICH.md`. Die älteren Berichte in `integration/e2`, `integration/wege` und `integration/ost` dokumentieren ihre jeweiligen Ausgaben. Für diesen Stand gelten die Protokolle hier.
