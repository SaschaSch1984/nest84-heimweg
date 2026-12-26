# Hellerbucht · A01 · E2
HEIMWEG-ARVENNA-E2-2612 · privat für Sakura und 01 · Fischerdorf und Klippe

## Prüfgrundlage
Das endgültige Freigabepaket HEIMWEG-Sakura-Arvenna-E2-2612.zip (98.268 Bytes) wurde einschließlich 00-Sakura.md, A01/Auftrag.md, A01/Profile.csv und der Referenz berücksichtigt. CRC und interne SHA256SUMS geprüft. Die Lückenliste entspricht der Einzeldatei von 01. Für A01 ist keine E1-Zellkorrektur ausgewiesen.

| Datei | SHA-256 |
|---|---|
| Freigabepaket | 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268 |
| Lückenliste | f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a |
| 0.8.16 E1 Godot, 52.058.294 Bytes | a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953 |
| A01 E1 | 3cab91d60099c8cdd0a6330fa5d7a4367dda8701e8288fb733de7dc829d884fb |
| Arvenna HW-ARV-01 | 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6 |
| region.json unverändert | 5668e91217c4c75e573b3ce1749e8c29e54b826cb5b1e1a16a2be89373a82b64 |

## Einbau und Dateien
Änderungen nur unter game/arvenna/a01/bau/. Archiv ab Projektstamm über die private E1-Kopie legen. Keine Löschwünsche. Dateiübersicht mit SHA-256 in messung/Dateiliste.sha256, ausgenommen die Liste selbst. Die Kachel a01_bucht aus E1 bleibt unverändert. 1.542 neue statische Szenen in cells/ ergeben mit ihr 1.543 Zellen. region.tscn ist neutral und lädt jede einmal. inhalt.json enthält je Kachel grid, file, index, scene und origin_xz. Neubauten haben ihre lokale Verschiebung schon im Szenenstamm. Die E1-Bucht erhält wie bisher nur in der Komplettszene ihre Lage (−3884,0,−896). Bei separatem Laden ausschließlich bei der Bucht diesen Wert setzen. Herkunft [256,−8704] einmal auf die Region anwenden. Keine gekoppelten Zellen nötig, bei Grenzfahrten die angrenzenden Zellen vorladen. Komplettszene und Einzelzellen niemals gleichzeitig montieren. Der zentrale Loader bleibt bei 01.

Eigene Rohmodelle und Materialien für HEIMWEG, Bearbeitung im Projekt vorgesehen. Keine importierten Fremdassets. Die Testkamera, Testfigur, Anzeige, Licht und Wetterprobe liegen ausschließlich in a01_e2.tscn und a01_e2.gd. Die bisherige test.tscn bleibt die lokale Buchtprobe.

## Umfang
- Grobrelief über das Gebiet mit 128-m-Grundraster, zugeschnittenen Wegflächen, angedeuteten Höhenzügen und Waldsäumen als Flächenfarbe. Wasserstreifen an der äußeren Küste auf Y 0. Die gemeinsame See und endgültige Uferausformung bleiben offen.
- Hellerbucht mit Dachlinie, Netzen und Arbeitsplatz aus E1. Die Dorfstraße schließt am Plananker an und erreicht 40 m östlich die Verzweigung. Salzsteg hat einen niedrigen Holzbelag, seitliche Trockenplätze und einen überdachten Bootsliegeplatz an Land. Aussicht am Klippenpfad auf Y 38 mit durchgehendem Weg zum Wasser. Die drei Zugänge enden planmäßig an der eigenen Küstengrenze. Keine Überfahrt. Außerhalb der Fläche fehlt Boden, die Vorschau setzt die Figur nach einem Absturz zurück.
- Netzhaus als offene Außenstelle mit Messingraute und Tresen westlich des Ankers. Übergabe lokal [749,780] auf Y 12. Bei der ersten Probe blockierte die Rückwand die P10-Zufahrt. Haus und Übergabe wurden 19 m westwärts verlegt und erneut geprüft. Die Kartenidee bleibt E3. Kein zentraler Kauf oder Besitz.
- Alle fünf Trassen samt Zwischenstücken in inhalt.json. Die Mittellinien sind innen angepasst. Die 24-m-Punkte liegen auf den verlängerten Schlussgeraden. Sollbreite 6 m mit je 3 m freiem Seitenraum an beiden Übergängen. Keine Sperren auf Straßen. Die ersten rund 204 m der Küstenzufahrt 03 ab Dorfverzweigung teilen die Trasse 01.

## Nachspielen
In Godot 4.8 Standard a01_e2.tscn mit F6 starten. WASD geht, Pfeiltasten links/rechts drehen, Umschalt beschleunigt, Pos1 kehrt zum gewählten Start zurück. T wechselt die Zeit, R den Regen und L Sichtweite sowie Details. Die Ziffern entsprechen der technischen Projektion messung/a01_wege.svg. Sie zeigt die Wegdaten, keine Bildschirmaufnahme.

1. Taste 5 für P01 oder 6 für P10. Zum Landesinneren drehen und der sandfarbenen Spur nach Netzhaus folgen. Am Platz 19 m westlich, dann 12 m südlich zum Tresen. Zufahrt wechseln und umkehren.
2. Von 4 nach Nordwesten zum Klippenpfad (3). Dem Abstieg bis zum Strand (9) folgen. Zurück über den Klippenpfad zur Dorfverzweigung. Westlicher Abzweig zum Strand (7), zurück und zur Schenke (1).
3. Südwärts nach Salzsteg (2), am Trockenplatz vorbei zum niedrigen Steg (8). Auf denselben Straßen zurück. An den offenen Außenkanten spätestens 2 m vor dem Ende umkehren.

Befehle ab Projektstamm mit eigenem Testprofil

    godot --headless --path game --script res://arvenna/a01/bau/a01_probe.gd -- --profiles
    godot --headless --path game --fixed-fps 60 res://arvenna/a01/bau/a01_e2.tscn -- --a01-live

## Messung und Befunde
Linux, Godot 4.8.stable.official.6b1d9928d, headless, integrierte A01-Dateien isoliert mit der ursprünglichen lokalen Projektkonfiguration. E1 vor dem Bau in vier Modi ohne Fehler. Protokolle unter messung/. Die genannten Fehlerzähler beziehen sich auf die lokalen Assertions. Leere Randstrahlen werden gesondert ausgewiesen.

- a01_probe.gd testet segmentweise in beide Richtungen mit CharacterBody3D und move_and_collide über dem jeweils gemessenen Boden. Endpunkte an Außenkanten um 2 m zurückgesetzt. 75.496 Bodenpositionen, 50.352 zusätzliche Querproben bei ±2,98 m, 229 Wechsel des Rasterindex einschließlich Segmentneustarts. Keine Abweichungen. Getestet wurden außerdem die Tresensperre, die Kollisionsgrenzen der Zellen und beide Torzufahrten bei 2 bis 32 m Tiefe über ±6 m. An P01 und P10 je eine Zelle zweimal entfernt und wieder geladen. Der Boden verschwand dort und blieb auf der Nachbarzelle erhalten. Nach Rückkehr stimmten Treffer und Zellanzahl.
- a01_e2.tscn bewegt die Kapsel mit move_and_slide an neun Startorten je 5 m vor und zurück. Morgen, Nacht, Regen und reduzierte Details ergaben 36 kurze Läufe ohne Fehler. Die lange Streckenprüfung erfolgt getrennt. Keine Sichtprüfung der Grafik.
- messung/Profile.csv enthält alle 162 Sollzeilen aus dem endgültigen Auftrag. 148 Godot-Treffer, alle innerhalb 2 mm der Sollhöhe. Bei Tiefe 0 blieben an P01 neun und an P10 fünf Felder leer. Beide exakten Tormitten blieben ohne Ray-Treffer. Bereits 1 cm, 10 cm, 50 cm und 1 m landeinwärts trafen die Mittellinien bei Y 32 und 12,99999. P10 hat die Planrichtung +Z bei schräger Polygonkante. Die vier positiven Querabstände bei Tiefe 0 liegen außerhalb von A01. Keine Erweiterung auf A05-Boden.
- messung/A01-Rand.csv ergänzt 51 Kanten in Originalreihenfolge, R00 von boundary[0] zu [1] bis R50 als Schlusskante. Beginn jeweils lexikografisch kleinere X/Z-Ecke. lateral_m ist hier die Laufstrecke auf der Kante alle 4 m samt Endpunkt. depth_m ist der Versatz nach innen von 0 bis 32 m in 4-m-Schritten. Welt- und Lokalwerte getrennt. 89.775 Proben, 83.619 Treffer, 6.156 Leerfelder überwiegend direkt am Außenrand. measured_y enthält nur echte Godot-Treffer. Sollmesh benennt bei Fehlstrahlen die unabhängig interpolierte geometrische Höhe. Belag und Wasser aus den erzeugten Oberflächen. Beide CSV-Dateien wurden mit erneutem Physiklauf abgeglichen.

## Offen bei Sakura und 01
P01 mit A02 bei Welt [5477,2386 / −8192] und P10 mit A05 bei [2048 / −4298,0617] gemeinsam abgleichen. Randstrahlen beider Seiten, schräge P10-Naht, Belag, Wasser und durchgängige Bodenabdeckung zuerst prüfen. Kein grenzüberschreitender Durchgang nachgewiesen. Fenster, Kamerasicht, Tastatur, Performance, Windows, Wagen, reale Wetterwechsel, zentrale Zellverwaltung, Speichern, Laden und Rückreise bleiben ungetestet. Keine Öffnung eines Tors und keine E3-Freigabe. Ausbau der Innenräume, Figuren, Küstenskizzen und Detailvegetation erst nach individueller Rückmeldung von 01.

