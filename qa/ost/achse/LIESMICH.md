# Osttor bis Kleehagen · Achse und Boden

Getestet mit Godot 4.8 Standard auf Linux ohne Grafikfenster. `bash qa/ost/achse/test.sh` genügt aus dem Projektstamm. Der Lauf verwendet Bash, Python 3, Godot, sha256sum und cmp. Alle Importdateien, Rohmessungen und Spielnutzerdaten der Prüfung bleiben in einer temporären Kopie.

## Spielschnittstelle

`preload("res://ost/achse.gd").new()` liefert die Streckenachse. Der Wert `d` bezeichnet Meter entlang der horizontalen, ursprünglich eckigen Straßen. Die Bewegung setzt die Kurven als quadratische Bögen mit durchgängiger Tangente um. Die gesamte Strecke ist in dieser Einteilung 15.811,26 m lang. Der tatsächlich zurückgelegte räumliche Weg in der Mitte beträgt rund 15.804,30 m. Beim Weg über die Kurven bleibt die Zuordnung zu den benannten Punkten erhalten.

- `pos(d, side)` liefert die absolute Weltposition X/Y/Z auf dem Boden. Positive Seitenwerte folgen `tangent(d).orthogonal()`. Der Ursprung von A06 ist bereits berücksichtigt.
- `tangent(d)` liefert die normierte Richtung in X/Z. `nearest(q)` projiziert eine Weltposition X/Z auf die Strecke. Der Rückweg verwendet dieselbe Achse mit abnehmender Distanz.
- `width(d)` liefert die sichere halbe Breite. Die Achse erlaubt beidseitig bis zu 2 m. Zu den engen Kurven hin verengt sie sich auf 1,3 m und vor der Tür im Obergeschoss auf 0,5 m je Seite. `pos` begrenzt sowohl Seitenabstand als auch Weglänge.
- `length()` und `LENGTH` liefern die obere Grenze. Die Konstanten in `ORTE` verzeichnen die Stationen.

| Station | Distanz vom Osttor | Lage |
|---|---:|---|
| osttor | 0 m | Welt X 828, Y 21, Z −147 |
| rand | 196 m | X 1024, Übergang zur geladenen A05-Zelle |
| abzweig | 228 m | Beginn der Straße a05_road_02 |
| wegehaus | 4.812,26 m | Anschluss der übrigen A05-Wege |
| p04 | 8.911,03 m | Übergang A05/A06 bei Y 16 |
| markthalle | 11.724,26 m | Marktzentrum unter dem geteilten Dach |
| kleehagen | 15.783,26 m | Kurve vom Vorplatz zur Treppe |
| treppe | 15.788,26 m | Fuß der Treppe, begehbare Rampe |
| wohnung | 15.811,26 m | Obergeschoss am Fenster X 14199, Y 27, Z −1518 |

## Prüfumfang

`scan.gd` vermisst die E2-Kollisionsflächen ab X 1024 entlang der Straßen a05_road_02, a06_road_01 und a06_treppe bis zum oberen Interaktionspunkt a06_zimmer. Der Eingang im Erdgeschoss liegt 3,01 m tiefer. Der Messstrahl tastet im Höhenband der vorangehenden Station, damit die Probe am richtigen Stockwerk bleibt. Vom inneren Tor bis zur Naht speist sich die Achse aus dem bestehenden `qa/e2/ausgang/Ostprofil.csv`. Die Differenz am gemeinsamen Rand liegt bei höchstens 0,01 mm. `reduzieren.py` interpoliert zwischen fünf Höhenwerten je Querschnitt und erhält alle inneren Messstationen. Die äußerste zulässige Abweichung durch die Reduktion der Längsprofile beträgt 0,1 mm an den vermessenen Punkten. Der Test erzeugt die ausgelieferte Datei `game/ost/achse.json` bytegleich neu.

`maptest.gd` prüft die Umkehrfunktion pro Meter und verdichtet die Messungen in allen Kurven. `fahrt.gd` nutzt die echte Fahrbahn aus `osttor.gd`, lädt Zellen mit `vorlauf.gd` und schaltet den östlichen Sperrbalken vor dem Einhängen über `Gate.unlock` frei. Es gibt keine komplette Regionsinstanz. Die Figur ist eine 1,80 m hohe Prüfkapsel mit Radius 0,32 m und 42 mm Spiel unter ihrem Körper. Sie wird mit `move_and_collide` geführt. Bodenabfragen und Kollisionen erfolgen auch auf der Treppe und durch die Tür. Unter dem Wohnungsfenster werden beide Stockwerke getrennt geprüft.

Die Bodenprüfung trennt die Fahrbahn von der restlichen Kampagne. Sie schließt weder den innerstädtischen Weg zum Tor noch Menüs, Spielstände, Begleiter, Kampf, Bildrate oder einen spielbaren Wagen ein. Die Prüfungen der eigentlichen Kampagne erfolgen durch die Hauptentwicklung.

## Ergebnis

Alle 84.105 Höhenstrahlen trafen direkt. Insgesamt gingen 17.017 Querschnitte mit fünf Höhen in die Aufbereitung ein. Die fertige Datei enthält 236 Querschnitte. Bei 61.290 Rückprojektionen betrug der größte Fehler 2,34 mm. Die sechs Läufe auf der Achse und an den beiden Seiten in beiden Richtungen umfassten insgesamt 276.282 Bodenabfragen. Keine Lücke oder Sperre, größte Höhenabweichung 9,08 mm am Übergang bei X 1045. Beide Etagen wurden in jedem Durchgang bestätigt. Der Lader hielt höchstens zwölf Zellwurzeln gleichzeitig. Details und Prüfsummen stehen in `ERGEBNIS.txt`.
