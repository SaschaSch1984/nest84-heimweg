# P04, P14 und P20 · 600 m mit Bodenprüfung

Privater Kompatibilitätstest für 0.8.16 E2. Die Quelle sind die Achsen in `bau/inhalt.json` und die tatsächlichen Kollisionen der E2-Zellen A05, A06 und A09. Die Datei `achsen.json` gehört ins Spiel unter `game/wege_e2/achsen.json`, die übrigen Dateien in den Prüfbereich. Der Pfad in der protokollierten Prüfsumme ist gekürzt.

## Wiederholen

```bash
bash test.sh /pfad/zur/0.8.16-E2
```

Der Aufruf benötigt Linux, Bash, Godot 4.8 Standard im Suchpfad, sha256sum und cmp. Er verwendet nur eine temporäre Projektkopie und eigene Benutzerverzeichnisse. Zuerst erzeugt `achsen.gd` alle 1.803 Messpunkte aus den Originalgeometrien neu. Das Skript vergleicht das Ergebnis bytegenau mit `game/wege_e2/achsen.json`, ersatzweise mit der Datei im Prüfverzeichnis. Dann fährt `fahrprobe.gd` die Wege in beiden Richtungen ab. Das Protokoll steht in `ERGEBNIS.txt`.

## Daten und Ergebnis vom 26. Dezember 2026

Jede Strecke hat 601 Weltpositionen [X, Y, Z] im Abstand eines horizontalen Wegmeters. Index 300 liegt auf der Naht. Die Indizes 0 bis 299 liegen in A05, ab 301 in der benachbarten Region. Die Versätze durch den Regionsursprung sind bereits enthalten. Alle 1.803 Bodenstrahlen trafen direkt. Die Ausrichtung folgt der Verbindung zwischen den Punkten drei Meter vor und drei Meter hinter der Prüfposition.

| Übergang | Achsen in Reihenfolge A05 → Nachbar | Knicke relativ zur Naht | Bodenhöhe in m | Größte Differenz unterm Rad |
|---|---|---|---|---|
| P04 | a05_road_02 → a06_road_01 | gerade | 15,532 bis 20,209 | 13,54 mm |
| P14 | a05_road_03 → a09_e2_weg_0 | −64 und +96 m | 8 | 10,01 mm |
| P20 | a05_road_05 → a09_e2_weg_1 | −64 und +273,0083 m | 12,341 bis 14 | 13,13 mm |

Alle **24 Prüfungen bestanden**. Auf jeder Strecke fuhr der Wagen in beide Richtungen auf der Mittelachse. Die Fußkapsel lief in beide Richtungen in der Mitte sowie jeweils 1,6 m seitlich. Insgesamt gab es 108.024 Abfragen unter den vier Rädern und 144.018 unter der Kapsel. Alle Abfragen trafen direkt. Die maximale Abweichung von der Achsenhöhe betrug 16,22 mm zu Fuß. Höchstens 12 Zellwurzeln und fünf parallele Ladeaufträge waren gleichzeitig registriert.

Das Prüfskript nutzt den asynchronen Lader, `probewagen.gd` mit Kapsel bzw. Wagenkasten und Deichsel, vier Radmesspunkte, `check_floor` sowie eine eigene Schleife mit dreidimensionalem `move_and_collide`. Es setzt die Kapselmitte im Test auf 0,924 m, entsprechend 24 mm Freiraum über der Achsenhöhe. Die Hindernisprüfung bleibt aktiv. Das Skript prüft die Geometrie unabhängig von der späteren Einbindung in die Spieloberfläche. Es simuliert Fahrten mit 8 m/s und Schritte mit 4,5 m/s, gebündelt in bis zu zehn Schritten je Laderaktualisierung. Das liefert keine Bildraten, realen Federwege, Pferdebewegung, Kampagnenreise oder Torfreigabe.

## Warum der Abstand wichtig ist

Zwei optionale Vergleichsläufe reproduzieren die Kollisionen absichtlich und liefern daher einen Fehlerstatus.

- `bash test.sh /pfad/zur/0.8.16-E2 initial` setzt die ursprüngliche Kapselmitte auf 0,902 m. An P20 beim seitlichen Versatz von +1,6 m blockiert die Kapsel in beiden Richtungen am ansteigenden Rand des tatsächlichen Bodens. Vorwärts liegt der erste Stopp rund 271,3 m hinter der Naht, rückwärts bereits am Start. Siehe `NULLPROBE.txt`.
- `bash test.sh /pfad/zur/0.8.16-E2 ray` folgt zusätzlich mit nur einem Strahl unter der Kapsel dem tatsächlichen Boden. Die Kapsel bleibt beidseits der Kurven bei rund −64 m an P14 und P20 hängen. Der Strahl unter dem Mittelpunkt berücksichtigt die Kapselbreite nicht. Siehe `EINZELSTRAHL.txt`.
