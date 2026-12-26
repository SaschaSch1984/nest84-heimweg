# HEIMWEG-ARVENNA-E2-2612 · A09 Kranichmark

Privater Rohbau für Sakura und 01. Die endgültige Freigabe 00-Sakura.md und Auftraege/A09/Auftrag.md ist berücksichtigt. Keine Torfreigabe, keine E3-Arbeit, keine dauerhafte Spielwirkung. Änderungen über das integrierte E1-Projekt legen. Keine Löschung. Vollständige relative Dateiliste mit SHA-256 in a09_pruefung/a09_dateien.sha256 (ohne sich selbst).

## Herkunft · SHA-256

- 0.8.16 E1 integriert, 52.058.294 Bytes, CRC geprüft, a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- E1 A09 fd2762d050418da9234f96be6e6a54dd2484faf8df825f92d3596acc7e5c8e89. Alle elf gelieferten Dateien vor Bearbeitung bytegleich.
- Lückenliste f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a
- Freigabepaket 98.268 Bytes, CRC und interne Prüfsummen geprüft, 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- HW-ARV-01 aus 0.8.15, Plan 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- region.json 8c70946481cd99682cb5bb303fb3ef28a125a96d29d48f97159a2e4a3195e6be. Original, Integration und neue Referenz bytegleich. Gesperrte Datei liegt außerhalb dieser Lieferung.

## Aufbau

region.tscn hat neutralen Ursprung. a09_region.gd lädt beim Eintritt ohne vorab montierte Kinder genau 1.574 Szenen. Bei vorher montierten Zellen überspringt der Knoten die Vollansicht. 01 muss für den Zellbetrieb vor Baumbeitritt bestücken. Keine zweite Instanz nachträglich laden. Die bestehende Caldris-Zelle trägt jetzt selbst ihre Position. Neue Zellen tragen lokale A09-Geometrie im neutralen Knoten. Ursprung [10496,9216] nur einmal extern anwenden. grid und file entsprechen dem Loader, index und scene dienen bisherigen Lesern. Keine gekoppelten Zellen. Flächenvergleich des triangulierten Grundrisses einschließlich E1-Kachel und Wasser mit den Polygonpunkten weicht weniger als 0,001 m² ab. Der gespeicherte area_m2-Wert liegt rund 0,72 m² unter der Polygonrechnung. Plan unangetastet.

cells/a09_weg.gd erzeugt Boden, 6-m-Trassen, Plätze und vereinfachte Baukörper aus den Zellwerten. Grobe Höhenzüge und Waldgruppen, Uferbecken auf Y 0, Spanten in Iscalena, Markt in Nacreva, Speicher und E1-Herberge in Caldris, Relais mit Zeichen, Tisch und lokaler Textprobe sowie Kranichhof mit Anwesen. Wegweiser markieren die nächsten Orte. Gebäudehüllen bleiben geschlossen, der E1-Tresen ist zugänglich. Geometrie und Skripte sind Eigenarbeit für HEIMWEG. Keine externe Laufzeitbibliothek nötig.

inhalt.json enthält die Teilwege in paths und die fünf geordneten Vertragstrassen in routes_e2. Beide Zufahrten zu Caldris teilen die letzten 128 m. 189 Sperrflächen mit Höhen und 10 Dachflächen in blocks_og. Die E1-ID a09_tresen bleibt in Dialog und Hook bestehen. Typ und ID zusammen verwenden. JSON beim Export berücksichtigen.

## Start und Prüfung

Im entpackten Projekt game/arvenna/a09/bau/test.tscn per F6. WASD, rechts ziehen, E Interaktion, Pos1 Hof, N Tageszeit, R Regen, L reduzierte E1-Details. Nur in der Vorschau springen die Tasten 1 bis 7 nach P14 mit 40 m Abstand, Iscalena, Nacreva, Relais, Kranichhof, P20 mit 40 m Abstand und P07 mit rund 41 m Abstand.

    godot --headless --path game --fixed-fps 60 res://arvenna/a09/bau/test.tscn -- a09_e2
    godot --headless --path game --fixed-fps 60 res://arvenna/a09/bau/test.tscn -- a09_check

Test mit getrenntem HOME und XDG-Verzeichnissen, Linux x86_64, Godot 4.8.stable.official.6b1d9928d, isolierte A09-Kopie samt unveränderter Projektkonfiguration. a09_probe.gd liest a09_soll.json aus der endgültigen Vorlage und schreibt nur die beiden Prüf-CSV in den Test-Nutzerordner. Keine Kampagne geladen. Die Laufprobe verwendet beschleunigte move_and_slide-Aufrufe zu festen Schritten, keine Echtzeitmessung.

- P14 → Iscalena → Nacreva → Caldris → Relais → Kranichhof → P07 und zurück, 21.377 m einfach. P20 → Kranichhof separat 6.640 m einfach. Uferwege von Caldris 1.047 m, Nacreva 576 m, Iscalena 262 m, jeweils zurück. Die Kapsel hält etwa eine Körperbreite vor den Außenkanten. Messstrahlen reichen bis zur Naht.
- 179.414 Bewegungsaufrufe einschließlich Relaisprobe, 300 Rasterwechsel im geladenen Gebiet, 0 Fehler. Separat Zellen 6/17, 6/18, 6/17 entfernt, Bodenverlust geprüft, wieder geladen und Boden sowie Gesamtzahl erneut bestätigt. Kein Nachweis für den zentralen Streamingbetrieb.
- Caldris lokal [−879,2060] aus Y 6 auf Boden 4, aus Y 100 auf Dach 11,57. Herbergstür, Tresen, Miro, Rampe in beiden Richtungen, Sperren am Wagen, an der Hauswand und Kaimauer in der E1-Probe. Vier Zustände Tag, Nacht, Regen, reduzierte Details ohne Laufwegfehler. Relais am Tisch [392,136] per lokaler Interaktion erreicht.
- a09_pruefung/a09_result.txt und a09_alt.txt sind die Testausgaben. a09_wege.svg ist eine Planprojektion, kein Bildschirmfoto. Das frühere Caldris-Bild dokumentiert nur E1. GL-Fenster und manuelle Eingabe bleiben offen.

## Profile und offene Punkte

a09_pruefung/Profile.csv enthält alle 243 Originalpositionen einschließlich neun Nahtpunkten pro Tor. Alle Sollhöhen getroffen. Zusätzlich 2.475 Höhenstrahlen über die freien 12 m im Abstand 0,5 m quer und 1 m längs bis 32 m. P20 hatte zunächst einen fehlenden Treffer am inneren Dreiecksknoten. P14 und P20 verwenden jetzt je eine durchgehende ebene Kollisionsfläche aus zwei Dreiecken. Beide Enden sind auf den ursprünglichen Rand begrenzt.

| Tor | Welt X / Z | A09 außen X / Z | Y | Abstimmung |
|---|---|---|---|---|
| P14 | 1664 / 4462,9917 | 0 / −1 | 8 | zuerst A05 |
| P20 | 7552 / 4462,9917 | 0 / −1 | 14 | separat A05 |
| P07 | 15167,7356 / 9344 | 1 / 0 | 24 | A09 über Sakura an A10, nach P14 |

a09_pruefung/a09_rand.csv umfasst 120.078 Abfragen entlang aller 53 Kanten. Index ab 0 gemäß region.json, je Kante ab kleinerer X/Z-Ecke alle 4 m plus Endpunkt, innen 0 bis 32 m alle 4 m. Koordinaten aus dem Plan, Physik mit Godot-Standardpräzision. Belag und Gewässer sind Entwurfsangaben. Leer bedeutet kein physischer Ray-Treffer. Von 5.625 leeren Feldern entfallen acht auf das nordwestliche Ende des A05-Streifens außerhalb des Polygons, die übrigen auf Küstenabschnitte einschließlich Wasser, schräger Grenzkanten und Eckversätze. Beide gemeinsamen Nahtlinien selbst sind vollständig getroffen. Kante 49 A10 und Kante 50 A05. Offene Küstenproben und Wasserabgrenzung vor Freigabe nachprüfen.

Nur die eigene Hälfte ist getestet. 01 prüft nach Gegenlieferung beide Richtungen, echtes Gespann, Entladen bei Fahrt, Leistung, Wetter, Spielstände, Windows und die Verbindung zur Kampagne. Wasser ist reine Rohbaufläche ohne Schifffahrt. Kein zentraler Grenzschutz oder Reiseauslöser. Außerhalb der Fläche setzt nur die Vorschau die Figur nach einem Fall zurück. Keine Freigabe gemeinsamer Übergänge. Seekarten, Lotsen, Aureliano und weiterer Feinschliff warten auf 01.
