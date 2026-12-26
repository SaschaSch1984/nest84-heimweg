# A06 · Kleehagen · Über der Werkstatt
HEIMWEG-ARVENNA-E2-2612 · privat für Sakura und 01 · Rohbau zur Prüfung

## Einspielen
Die Änderungen über die private 0.8.16-E1-Fassung legen. Keine Löschwünsche. Datei für Datei mit SHA-256 in a06_Dateien.sha256, außer dieser Liste selbst. Alle Pfade im ZIP beginnen mit game/arvenna/a06/bau/. Die unveränderten E1-Dateien wie test.tscn, UIDs und das alte E1-Bild verbleiben im Basisprojekt. Das E1-Bild ist eine historische Softwareprojektion, kein Nachweis für E2.

## Quellen
- Endgültiges Freigabepaket HEIMWEG-Sakura-Arvenna-E2-2612.zip, 98.268 Bytes, SHA-256 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268. CRC und 42 interne Prüfsummen geprüft. 00-Sakura.md, A06-Einzelauftrag und Profilvorlage berücksichtigt. Lückenliste aus 01 und ursprüngliche BAUREGELN gelesen.
- Heimweg-0.8.16-E1-Godot.zip, 52.058.294 Bytes, SHA-256 a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953. CRC, A06-Einträge gegen integration/e1-originale.sha256 und eigene E1-Dateien geprüft.
- HW-ARV-A06-E1.zip eba860dd74f1524407df2d7ee2944978ac1edd6c2839cdaad3d3709e4615b886
- HW-ARV-01 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- region.json c8ae1200b0ca203dd5838ff445160a0e44e7893b856a6e6bd39d11e62f5a2dc8, bytegleich mit A06-Referenz und ursprünglichem Vertrag.

## Umbau
Die Bodenplatte der oberen Räume endet jetzt auf Y 27,00. Der untere Boden liegt auf Y 23,99. blocks und blocks_og beschreiben getrennte X/Z-Projektionen aus den 3D-Formen im jeweiligen Höhenband. Die obere Verbindung über das Treppenpodest bleibt offen. Bei Treppe, Wangen und Möbeln hat die 3D-Kollision Vorrang. Kein Zusammenführen der Projektionen. Die Plausibilitätsprüfung der Stockwerke deckt den Weg und die Interaktionen ab, keine flächendeckende Navigationsfreigabe.

Die Schlüssel in inhalt.json verwenden [Gebiet, Datentyp, ID]. a06_web bleibt für paths, hooks und dialogues erhalten. a06_read löst allein den Dialogschlüssel auf. Die Besichtigung ist reiner Lesetext, plan_e3 sind getrennte Vorschläge. Kein Vertrag, Kauf, Schlüssel, Postversand oder Kartenerwerb im Modul. Der Posten ist eine Außenstelle. Der Aushang vergibt keine Quest.

region.tscn hat einen neutralen Ursprung. Das Weltgitter umfasst X 38 bis 78 und Z −19 bis 17. Pro Zelle eine Instanz mit bezirkslokaler Geometrie. [14848,0] einmal durch 01 addieren. a06_land.gd erzeugt sichtbares Gelände und Kollision aus demselben Dreiecksnetz. Die beiden E1-Halbzellen sind auf den verbleibenden Flächen ergänzt. Statische Prüfung von Raster, Dreiecksflächen und Lage ergibt 94.988.581,49 m² aus den gerundeten Polygonkoordinaten. Die Wege liegen auf dem Gelände. Randhöhen außerhalb der Torfelder sind eigene Vorschläge. Grobe Höhenzüge, Waldsäume, Wegweiser und Mühlteich sind gesetzt. Der Teich ist ein einfaches flaches Modell ohne Wassersimulation. Keine absichtlich gesperrte Straßenpassage. Nur eigene Geometrie, Farben und Texte.

- a06_road_01 verbindet die westliche Zufahrt mit dem gedeckten Markt, dem Vorplatz in Kleehagen, der Mühle und dem östlichen Tor. Durchgang unter dem Marktdach mit 5 m Höhe. Die Mühlrad- und Marktmodelle sind statisch. Die Marktwerkstätten und Pächterhöfe haben getrennte Zugänge und seitliche Grenzen.
- a06_road_02 führt vom Vorplatz über den Ostbogen am Ortsanker nach Norden. a06_road_03 zweigt bei Mühlenrain nach Süden ab. Genaue Achsen in paths. Innenkurven sind im Rohbau rechtwinklig geführt. Schleppkurven und Wendeflächen müssen mit dem Wagen geprüft werden.
- Markthallendach an Z 512 auf zwei eigene Zellen verteilt. Beide Hälften [47,1] und [47,2] gemeinsam betrachten. Kleehagen [55,−7] und [55,−6] bilden den E1-Ort. Grenzübertritte zu A05, A07, A02, A10 bleiben geschlossen.

## Profilübergabe
Profile.csv enthält die 324 A06-Zeilen der endgültigen Vorlage in Originalreihenfolge. Die ersten 81 gehören zu P04 und decken den älteren Ausschnitt integration/e2-profile.csv ab. a06_Rand.csv ergänzt 87.948 Abfragen. W/E laufen ab kleinstem Z, N/S ab kleinstem X. lateral_m ist dort der Abstand vom kleineren Eckpunkt. Alle 4 m und letzter Endpunkt, Tiefe 0 bis 32 m in 4-m-Schritten. Messwerte durch Godot-Physik, Belag aus der lokal gebauten Fahrbahnbreite und Grasfläche, kein Wasser im Streifen. 215 Strahlen auf der äußeren Ost- oder Südkante benötigten eine neue Starthöhe bei identischer X/Z-Position. Alle Messfelder belegt. Angaben zur Gegenseite sind offen.

| Tor | Partner | Welt X / Z | Auswärts X / Z | Y gemessen in m | Profilführung |
|---|---|---|---|---|---|
| P04 | A05 | 9730,7778 / 128 | −1 / 0 | 16,00000 bis 16,00001 | A05 |
| P05 | A07 | 20133,42 / 640 | 1 / 0 | 23,00000 | A06 |
| P11 | A02 | 13056 / −4668,2059 | 0 / −1 | 38,00000 | A02 |
| P15 | A10 | 17920 / 4462,9917 | 0 / 1 | 19,00000 | A06 |

Vorschlag für alle vier Torfelder über Sakura abgleichen. Verdichteter Kies auf 6 m, Gras an den Seiten, trocken, 32 m eben und gerade. 01 entscheidet über die Nahtfreigabe.

## Wiederholung unter Linux
Godot 4.8.stable.official.6b1d9928d unter Linux x86_64 headless. Ausgangspunkt ist die isolierte 0.8.16-Projektkopie mit A06, originalem project.godot und ort_e1.gd. Getrennte leere Nutzerdaten verwenden. Aus dem Ordner über game ausführen.

    godot --headless --path game --fixed-fps 60 --script res://arvenna/a06/bau/a06_pruefung.gd
    godot --headless --path game --script res://arvenna/a06/bau/a06_wechsel.gd
    godot --headless --path game --fixed-fps 60 res://arvenna/a06/bau/test.tscn -- a06_check

Für die Messwiederholung Profile.csv und a06_Rand.csv mit nur einer Kopfzeile in einer separaten Arbeitsdatei verbinden. Dem ersten Befehl -- a06_profile und deren absoluten Pfad anhängen. Messwerte in gleicher Reihenfolge unter user://a06_rays.txt im isolierten Testverzeichnis. Keine Spielerprofile einlesen. Manuell test.tscn mit F6 starten. WASD, Maus und E. T wechselt Tageszeit, R Regen, L Details, Pos1 führt zurück nach Kleehagen.

- a06_walk.txt enthält alle lokalen Fußpositionen und Aktions-IDs. Der unveränderte 0.8.16-Ortslader ort_e1.start nahm 1.517 eindeutige Zellen an. Testhülle mit isoliertem SubViewport und Testwerten für Tageszeit und Anzeige. Keine Kampagne. Zwei Strahlen bei X −649 / Z −1518 trafen Y 23,990002 und 26,999998. Der Test verwendet ort_e1.move mit der Originalkapsel und ort_e1.read_at. 95 Prüfpunkte, 58.364 Bewegungsaufrufe, 100 verschiedene betretene Rasterzellen, 202 Rasterwechsel plus Ersterfassung. In Orten 5 m/s, Überland beschleunigt mit bis zu 72 m/s und gebündelten Schritten. Keine Echtzeit- oder Leistungsangabe.
- Route ab Kleehagen über die Treppe, links zur Wohnung, hinunter zu Tischlerei und Weberei. Vom Vorplatz über Markthalle bis 0,6 m vor P04. Zurück durch Drechslerei, Schalter, Wohnungsanschlag und Sattelhof zur Wohnung. Über den Ostbogen bis P11 und zurück. Nach Mühlenrain in beide Höfe und die Mühle, bis P15 und zurück, bis P05 und zurück nach Kleehagen. Torwenden bleiben 0,6 m auf eigener Seite.
- a06_wechsel.txt prüft die lokalen Zellen im 368-m-Fenster je Tor zweimal mit Entladen dazwischen. 3.432 vertikale Abfragen in 1-m-Abständen, Tiefe 0 bis 32, seitlich −6 bis +6, Sollhöhe und Normale. Je Durchgang freier 12 × 24 m Korridor von 0,08 bis 4,08 m über Boden sowie nach Entladen fehlende Kollision am Kontrollpunkt. Null Fehler. a06_Messung.txt enthält die Gesamtzahl der Profilstrahlen.
- a06_local.txt prüft zusätzlich die ursprüngliche Testszene mit viermal 20 Punkten einschließlich Werkbankstopp, Treppe, Türen und Textantworten. 9 Uhr, 21 Uhr, 12 Uhr mit Regen-Schalter, 9 Uhr mit reduzierten Details. Nur Schaltlogik und Bewegungsprüfung, kein GL-Bild und keine Sichtabnahme.

## An 01 und Sakura
Keine Freigabemarkierung gesetzt. Der Ortslader prüft vor dem Einhängen alle Zellen der region.tscn. Der separate Nahtlader in arvenna816.gd würde bei späterer Freischaltung weitere Nahzellen an diese bereits vollständige Wurzel hängen. Vor der Freischaltung bitte durch 01 das doppelte Laden vermeiden und die Leistung des Vollgebiets prüfen. Die lokalen Entladetests verwenden ausschließlich die betroffenen eigenen Zellen. Sie ersetzen keine gemeinsame Streamingprobe.

Ausstehend sind der Abgleich mit allen vier Gegenseiten, reale Hin- und Rückfahrt mit Figur und Wagen, Fensterbetrieb, Sichtprüfung von Wetter und Details, Windows, Leistung und Export. P04 nach P14 mit kopiertem Altprofil gemeinsam durch 01 prüfen. Von A05 über das Wegehaus durch die Markthalle zur kostenlosen Besichtigung, speichern, laden, zurück nach A05. Geld, Schlüssel, Eigentum, Quests und Fortschritt vergleichen. Keine Integration, Veröffentlichung oder E3-Arbeit vor Freigabe.
