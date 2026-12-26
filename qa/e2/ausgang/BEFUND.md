# Altstadt und A05 · Diagnose für 01

Zwei getrennte Physikwelten, unveränderte Sperren. Auf dem privaten E2-Stand mit Godot 4.8 headless reproduzierbar über `bash probe.sh /pfad/zum/game` auf Linux. Je Test frisches temporäres Nutzerverzeichnis. Die vier `EXIT`-Zeilen prüfen den gesperrten Istzustand. Die zehn `PATH`-Zeilen enthalten Messdaten zur Auswertung. Ein erfolgreicher Programmlauf erteilt keine Durchfahrtsfreigabe.

| Anschluss am Bestandsrand X/Z | Altstadt Y | E2 Y am selben X/Z | Stufe in m | Physische Sperre von außen |
|---|---:|---:|---:|---|
| Nord 18 / −1024 | 97,4671 | 8,9836 | 88,4835 | Z −1056,5 |
| Ost 1024 / −147 | 62,2961 | 9,2571 | 53,0390 | X 1056,5 |
| Süd 240 / 1024 | 76,6969 | 8,5855 | 68,1114 | Z 1056,5 |
| West −1024 / −220 | 85,3687 | 0,1400 | 85,2287 | X −1025,1 |

Innen endet `main.gd:passable` hart bei ±1024 m. Der künstliche Bergrand beginnt in `land_routes.gd:height` ab 905 m. Außen treffen 13 von 13 horizontalen Strahlen je Ausgang eine Sperre. Alle acht kurzen Anfahrten von außen mit Fußkapsel oder Prüfwagen enden am Körperkontakt. Am Westende stoppt die Kapsel bereits vor der eigentlichen Sperre an einem Bauteil. Eine Öffnung braucht physische und logische Änderungen.

**Erste Wahl Ost.** Ab bestehender Straße (828, −147) auf Y 21 bis (1056, −147) auf Y 8 stehen 228 m für durchschnittlich 5,70 % Gefälle zur Verfügung. Am Ortsrand X 1024 liegen die E2-Treffer quer dazu bei Y 9,3345 / 9,2571 / 9,1797 (Z −150 / −147 / −144). Diese Höhen und reale Außengeometrie bei der Planung berücksichtigen. Alle 197 geprüften Punkte der Innenachse im Meterraster waren frei. Bei 11 Stationen waren Seitenpunkte innerhalb ±6 m belegt. Wegen des hohen künstlichen Bergwalls sollte 01 mit A05 einen begrenzten Einschnitt oder eine überdeckte Rampe planen. Ein Tunnel benötigt getrennte Boden- und Deckenabfragen. Für Süd ab (240,804) ergäben sich 4,33 %, aber bereits fünf Innenpunkte der Mittelachse sind gesperrt. Nord und West lägen geradlinig bei 28,77 und 18,57 %.

**Netz ab östlichem Straßenanfang.** Abgelesen aus `arvenna/a05/bau/inhalt.json`, summierte XZ-Längen entlang gemeinsamer Wegpunkte. Zum westlichen Strand gibt es hier keine Durchgangsstraße.

| Ziel | Straßen ab Ost | Länge |
|---|---|---:|
| P14 nach Kranichmark | 07, 03 ab Porto Salice | 5,70 km |
| P04 nach Kleehagen | 02 über Wegehaus | 8,68 km |
| P20 nach Kranichmark | 02, 05 | 9,33 km |
| P10 nach Hellerbucht | 02, 06, 01 | 10,85 km |

**Bodenprüfung.** Auf allen zehn A05-Straßen wurden 31.244 Stationen im Abstand von höchstens 1 m pro Segment untersucht, die ersten vier und letzten drei Stichproben je Weg ausgenommen. Kanten und Endpunkte brauchen gesonderte Fahrten. Der E2-Lader fordert etwa alle 95 m das nächste Fenster an und wartet jeweils auf Deckung. Das misst keine Bildrate. 25 direkte Mittelstrahlen auf Straße 01 an X 2048 verfehlten die Kante. Alle vier diagonal um ±2,5 cm nachgesetzten Kontrollen trafen pro Fall passenden Boden. Auch seitlich ±0,824 m blieb kein unbestätigter Punkt. Die Prüfschachtel (2 × 2,3 × 1,04 m, Unterkante +0,20 m) traf auf Straße 09 an 27 Stationen Terrain, wenn man der linearen Sollhöhe folgte. Mit lokal gemessener Bodenhöhe blieben dort null Treffer. Abweichung zur Sollhöhe bis 14,89 cm auf Straße 09 und 11,31 cm auf 10.

**Nächste Abnahme.** 01 muss in der Kampagne die Zuständigkeit für Höhe, Kollisionsprüfung, Wegfindung, Kartenposition und Speichern durchgängig regeln. Auf beiden Seiten Zellen vorhalten, Bewegung nur bei bestätigtem Boden. Erst nach einem Hin- und Rückweg zu Fuß und mit Wagen, schnellem Umkehren, Speichern und Laden an beiden Rändern sowie kalter und warmer Fahrt mit Bildzeitmessung über eine Freigabe entscheiden.
