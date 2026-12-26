# Heimweg 0.8.16 · E2 Wege

**Privater Stand der Hauptentwicklung vom 26. Dezember 2026.** Er setzt auf der gemeinsamen E2-Fassung mit Quellarchiv-SHA-256 `ddcf76540f7af305bac6ad8dfb45c2224a16d9e0e8093f93bcc8cb843f194540` auf. Die elf Freigaben zur örtlichen Ausgestaltung, die offene Korrektur von A02 und die Zuständigkeit der Gebietschats ändern sich dadurch nicht. Alle 20.172 Dateien der ursprünglichen E2-Module sind erhalten. Die Figurenarbeit von 03 läuft separat. Keine Veröffentlichung und kein geöffnetes Kampagnentor.

## Was spielbar ist

Die Anleitung [Arvenna E2](../../ARVENNA-E2.md) erklärt den Zugang. Wähle im Atlas von Aurecanto P14, P04 oder P20, dann E2 prüfen. **Pos1** setzt die Probe 300 m vor die Grenze. Die drei Strecken sind in beiden Richtungen auf jeweils 600 m verlängert. Der normale Einstieg bleibt 20 m vor der Grenze. Die Kamera folgt den Kurven. Die übrigen 17 Übergänge bleiben auf je 40 m begrenzt.

Die Straßenmitten stammen aus sechs Originalwegen der Gebiete A05, A06 und A09. Jede Strecke hat 601 Höhenmessungen in Abständen von einem Meter. Der Prüfwagen wertet vor jedem Schritt vier Radpositionen und seinen Kollisionskörper samt Deichsel aus. Die Kapsel über den langen Wegen hat 24 mm Freiraum. Mit 2 mm Freiraum stoppte sie auf P20 seitlich auf einer 16 mm hohen Unebenheit. Die eigentliche Kampagnenfigur wird dadurch nicht angehoben. Ortskoordinaten, Wohnungsbesitz und Weltzeit bleiben beim Ausprobieren unverändert. Die Ausgabe schreibt in dieselben privaten E2-Speicherplätze. F5 und F9 im Streckenmodus nutzen ausschließlich die zugehörigen Prüfpositionen.

Die Fortschrittsleiste ist auf die jeweilige Route normiert. F3 zeigt die Zeit pro gezeichnetem Bild, jeweils über bis zu 120 Bilder, sowie die maximale Zeit seit dem Messstart. Gemessen wird zwischen Godot-Signalen am Ende des Zeichnens. Der Wert enthält CPU-Zeit und mögliche Synchronisationspausen. Die Laderzeit ist die Arbeit in einem Logikschritt. F4 ändert die 3D-Auflösung auf 75 Prozent je Achse und schaltet die Schatten des Testausschnitts ab. Das bedeutet etwa 44 Prozent weniger Bildpunkte für diesen Ausschnitt. Die restliche Oberfläche behält ihre Größe. Der Regenschalter R nutzt eine eigene Materialkopie. Der animierte Niederschlag der Probe bewegt drei Ebenen mit gemeinsamem Puffer. In der Kampagne arbeitet weiterhin das vorhandene Wettersystem.

## Leistungsuntersuchung

Alle Angaben beruhen auf Linux mit Godot 4.8 Standard. Es gibt keine native Windows-Messung, keinen Test auf einer RTX 3070 und keine garantierte FPS-Zahl. Das Labor und der aktuelle Programmtest messen verschiedene Dinge.

### Lader

Für eine örtliche Probe werden nur die beiden benötigten Gebietstabellen gelesen. Der Index wird je Gebiet wiederverwendet. Live-Knoten, Reihenfolge und Freigabezustand bleiben beim einzelnen Lader. Beim Zurücklegen von weniger als zwei Metern kann die Auswahl wiederverwendet werden, sofern auch das prognostizierte Ziel weniger als zwei Meter abweicht. Richtungsänderungen mit deutlicher Zielverschiebung und explizite Ladeanforderungen berechnen die Auswahl erneut. Offene Anfragen werden weiter abgeholt. Vor einem Schritt bleibt die Boden- und Bereitschaftsprüfung erhalten.

Drei frische Prozesse pro Fassung, je 15 erneute Öffnungen und zwei simulierte 1.200-m-Läufe bei 60 Schritten pro Sekunde. Verglichen wurde die Zeit im Controller ohne Grafikfenster. Median der drei Startwerte beziehungsweise der sechs Rundenstatistiken. Auf der Fahrt waren je Runde 13 Einbindungen und 13 Freigaben erforderlich. Die Zahl der Untersuchungen von Ein- und Aushängen ist klein.

| Messgröße | E2 | E2 Wege |
|---|---:|---:|
| Erstes Anlegen des P14-Index | 16,060 ms | 7,700 ms |
| Erneutes Anlegen im selben Prozess, Mittel | 6,979 ms | 0,047 ms |
| Zeit pro Laderaufruf, Mittel | 22,01 µs | 3,83 µs |
| p95 aller Laderaufrufe | 35,5 µs | 31,0 µs |
| p95 nur der Aufrufe mit Zellwechsel | 327,0 µs | 446,5 µs |

Die regelmäßig anfallende Arbeit sinkt. Einzelne Zellwechsel bleiben teuer, die letzte Zeile wurde in dieser Stichprobe schlechter. Der Lader begrenzt die Arbeit auf einen Zellaufbau oder -abbau pro Aufruf, maximal fünf parallele Anfragen und höchstens 32 aktive Zellwurzeln. Sein Zeitbudget von 1,8 ms ist weich, da sich der Aufbau einer einzelnen Szene noch nicht unterbrechen lässt. Als Nächstes lohnt die Aufteilung besonders großer Dekorationsgruppen. Die Rohwerte stehen in vor1 bis vor3 und neu1 bis neu3.

### Erste Sicht auf Schilder und Regen

Die kontrollierte Messung isolierte das Vorzeichnen auf dem vorherigen E2-Lader, vor dem Umbau des Index. Bei geöffnetem Ladebild werden ein 3D-Schriftzeichen und ein Regentropfen zwei Bilder gezeichnet und dann verdeckt. Die aktuelle Probe benutzt diesen Baustein vor der ersten sichtbaren Szene. Der Test lief in einem echten X11-Fenster mit Mesa llvmpipe 25.0.7 auf AMD EPYC 9V45, 800 × 450, drei Softwarethreads, zwei animierten Bestandsfiguren und beschleunigter Kamerafahrt über P14.

| Median aus je drei Kaltläufen | Ohne Vorzeichnen | Mit Vorzeichnen |
|---|---:|---:|
| Start bis zur Abfahrt | 1.880,67 ms | 2.214,39 ms |
| Längstes Bild unterwegs | 238,34 ms | 33,98 ms |
| Erstes Schild | 204,50 ms | 7,93 ms |
| Erster Regen | 238,34 ms | 13,36 ms |
| Mittleres Bild unterwegs | 12,42 ms | 11,49 ms |
| p95 unterwegs | 16,39 ms | 17,30 ms |

Der Median der Spitzen ist kein Höchstwert über alle Läufe. Der stärkste einzelne Ausschlag mit Vorzeichnen betrug 113,30 ms. Der zusätzliche Startaufwand von rund 334 ms ging mit deutlich kleineren Spitzen an beiden untersuchten Stellen einher. Der p95 verbesserte sich im Kaltvergleich nicht. Einzelproben und Rohbilder sind unter [Vorzeichnen](../../qa/e2/vorwaermen/P14_VORZEICHNEN.md) erläutert.

### Wetter im Hauptspiel

Die Wetterschleife liest konstante Werte pro Schritt einmal und nutzt typisierte lokale Variablen. Sie behält die 780 Tropfen und deren Reihenfolge bei. Im isolierten Vergleich lag die mittlere Ersparnis in der Größenordnung von 0,19 ms pro aktivem Wetterschritt. Die Mediane bei Regen waren 314,4 und 122,3 µs, bei Schnee 394,9 und 210,4 µs, bei Gewitter 317,1 und 121,6 µs. Je Durchgang waren 748.800 Transformationswerte und die Tropfenpositionen identisch. Details in [Wetter](../../qa/e2/wetter/WETTER.md).

## Was die freie Insel noch verhindert

Die Kampagne grenzt bei ±1.024 m ab. Die Geländefunktion baut schon ab 905 m einen künstlichen Gebirgsrand auf. Außen kommen vier physische Sperren hinzu. Alle acht kurzen Anfahrten von außen endeten am Hindernis. Die Stufen zwischen den getrennt geladenen Welten betragen an denselben X/Z-Punkten im Norden 88,48 m, im Westen 85,23 m, im Süden 68,11 m und im Osten 53,04 m. [Messpunkte und Straßennetz](../../qa/e2/ausgang/BEFUND.md)

1. **Osttor zuerst.** Von X 828 bei Z −147 auf Höhe 21 bis X 1056 auf Straßenhöhe 8 stehen 228 m zur Verfügung. 197 gemessene innere Mittelpunkte sind frei, an elf Stationen sind die Seitenbereiche belegt. Ein Einschnitt mit überdecktem Abschnitt kann den künstlichen Bergrand umgehen. Die Datei Ostprofil.csv unter qa/e2/ausgang beschreibt einen rechnerischen Entwurf bis X 1024. Er nimmt die gemessenen drei Anschlusshöhen auf und erreicht im Meterraster maximal 8,12 Prozent Gefälle. Der anschließende Außenabschnitt ist noch anzupassen. Der Treffer auf Y 9,6 bei X 1056 gehört zur Sperre und darf nicht als Straßenhöhe dienen. Es wurde keine Geometrie im Gebiet verändert.
2. **Ein durchgängiger Spieler.** Die Altstadt verwendet eigene Koordinaten und Bewegungsregeln. 01 muss den Außenbereich im normalen Weltzustand vorladen, Höhe, Bewegung, Kollision, Kamera und Kartenposition zuverlässig übergeben und beim Umkehren zurückschalten. Pro Ort darf nur der zuständige Boden aktiv sein. Fehlende Zellen halten die Bewegung vor der letzten sicheren Fläche an.
3. **Fortschritt außerhalb der Stadt.** Gebiet, Außenposition und letzter sicherer Boden brauchen kompatible Spielstandfelder. Aufgaben, Begegnungen, Zeit, Wetter, Begleiter und Besitz dürfen beim Verlassen und erneuten Laden nicht doppelt ausgelöst werden. Ein geladenes Gebiet allein gibt keine Schnellreise frei.
4. **Erste vollständige Fahrt.** Osttor über Wegehaus und P04 bis zur Wohnung in Kleehagen, zurück nach A05. Zu Fuß und per Wagen, mit Wendemanöver, neuem Prozess und altem Speicherstand. Danach die weiteren Trassen, Ortseingänge und Küsten einzeln prüfen. In A02 ist der Sturz am Kesselrand weiterhin offen. Die Detailarbeiten der anderen Teams bleiben davon getrennt.

## Reproduktion

Unter Linux im entpackten Quellprojekt mit Godot 4.8 Standard und Python 3. Die Laborordner enthalten ihre eigenen Anleitungen und Referenzdaten. Einen Lauf mit anderer Basis kennzeichnen.

```bash
bash qa/e2/test.sh
bash qa/e2/lang/test.sh .
bash qa/e2/ausgang/probe.sh game
python3 qa/e2/ausgang/ostprofil.py
bash qa/e2/p04_async/p04_async.sh /pfad/zur/0.8.15 .
```

Der letzte Befehl erzeugt ausschließlich Wegwerfprofile im älteren Originalprojekt und prüft Kopien. Für die isolierte Taktmessung die Variable AXIS auf den absoluten Pfad von game/wege_e2/achsen.json setzen und qa/e2/takt.gd als externes Skript mit --headless --fixed-fps 60 starten. Das frühere E2-Protokoll unter integration/e2 bleibt als Vergleich erhalten.

## Abnahme dieser Ausgabe

- **Linux- und Windows-Export.** Die beiden Spieldatenpakete haben denselben SHA-256-Wert `9b019e5dee34577a808e35ca19bfefeef4dd5d83d76ac8084f5e1a68ee37f0c6`. Die Plattformprogramme stammen aus den jeweiligen 4.8-Testausgaben. Die Paketprüfung unter Linux hat jede der 18.433 registrierten Zellenszenen separat eingehängt und entfernt. Alle 20 Grenzabschnitte bestanden die bisherige 40-m-Prüfung mit Fußkapsel, Schwerkraft, Wagen und neu geladener Prüfposition. Details im Paketprotokoll.
- **Fahrmodus.** 223 Atlasprüfungen im Paket, zusätzlich 75 Prüfungen auf den langen Strecken. Auf P04, P14 und P20 ging es ab beiden Startseiten 600 m mit dem Wagen hinaus und nach erneutem Laden im Testmodus 600 m zu Fuß zurück. 12 Durchgänge, 7.200 m, jeweils mit Zellwechsel und Wetterumschaltung. Keine Wartezyklen wegen fehlenden Bodens nach dem Start in diesen beschleunigten Proben. Der separate Geometrietest umfasste auch seitliche Gehspuren bei ±1,6 m. Er steht in `qa/e2/lang`. Die 267 Fensterprüfungen verwendeten die aktuelle Projektkopie und schlossen die beiden Auflösungsstufen mit ein. Die Bildschirmfotos unter `bilder/` sind echte Testaufnahmen, keine FPS-Messreihe.
- **Alte Profile.** In einem eigenen Test mit dem neuen Lader gingen zwei kopierte 0.8.15-Teststände mit und ohne Haus vom Wegehaus über die Markthalle zur Wohnung und nach einem Prozessneustart zurück. Die Kampagnenposition blieb zu Hause oder am ursprünglichen Startpunkt. Eine an die Spielstandsprüfsumme gebundene, separate Prüfdatei stellte die Außenposition wieder her. 34 Prüfungen zur Herstellung, 638 auf dem Hinweg und 638 auf dem Rückweg bestanden. Alte Stand- und Sicherungsdateien blieben bytegleich. Die rund 44 km sind eine beschleunigte Entwicklerprobe für beide Profile zusammen. Der spielbare P04-Abschnitt ist 600 m lang.
- **Einordnung.** Die alten Diagnoseprotokolle der E2-Basis und die fehlgeschlagenen Negativkontrollen der Kapselhöhe bleiben als Vergleich erhalten. Die ursprüngliche E2-Abnahme gab lokale Detailarbeiten frei. Für das Öffnen der Stadt und die freie Reise sind weitere Abnahmen erforderlich.
