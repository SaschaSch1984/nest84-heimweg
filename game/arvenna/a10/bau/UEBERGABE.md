# HEIMWEG-ARVENNA-E2-2612 · A10 Serevia
Privater Rohbau für Sakura und 01. E3 und Torfreigaben bleiben offen.

## Herkunft und Abgrenzung
Die Übergabe basiert auf dem integrierten A10-Modul aus der privaten 0.8.16 E1. Geprüft wurden Archiv-CRC, Übereinstimmung der E1-Dateien, die Prüfliste des ergänzenden Pakets, der A10-Einzelauftrag, die gemeinsamen Regeln, START.md und BAUREGELN.md. Die Referenzregion, der Gesamtplan und die Lückenliste im E2-Paket sind bytegleich mit den vorliegenden Originalen.

| Quelle | SHA-256 |
|---|---|
| Endgültige Baufreigabe HEIMWEG-Sakura-Arvenna-E2-2612.zip · 98.268 Byte | 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268 |
| Integrierte 0.8.16 E1 · 52.058.294 Byte | a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953 |
| Lückenliste | f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a |
| Eigene E1-Lieferung | 9f91a068533fe260f8387bb829399a5444ad7ee6e1d57c060732c8d6d04ccf27 |
| HW-ARV-01 Plan | 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6 |
| region.json unverändert | 797a605f1b3206d18c4bc760d27d23737c4c2e535effc96dc8649ca246189e22 |
| 0.8.15 Herkunft laut Bauvorgabe | 193db00b19d7d641d1d22c51f4cd9497e2e11959b0d89330d37b697a5adf9db4 |

## Einbauhinweise und Dateiliste
Das ZIP enthält nur das Delta unter game/arvenna/a10/bau/. Über die integrierte E1 legen. Keine Löschwünsche, keine gekoppelten Zellen. Die Datei a10_dateien.sha256 führt alle übrigen Lieferdateien einzeln. Keine Änderungen an gemeinsamen Systemen. Geometrie, Farben und Texte sind eigene Projektarbeit zur Verwendung und Bearbeitung durch 01.

- region.tscn hat neutralen Ursprung. 1.495 Zellen unter cells/ mit Position in Gebietskoordinaten. Globalen Ursprung (19456, 10240) einmal am Elternknoten anwenden. Für Einzelbetrieb nur die Zellen aus inhalt.json auf einen leeren Knoten setzen. Eine vollständige Region und zusätzliche Einzelzellen ergäben doppelte Körper. Keine Freigabeliste gesetzt.
- a10_formen.json und a10_markt.gd erhalten den E1-Markt. Fahrbahnrechtecke mit 2,6833 und 1,7107 m Überstand wurden durch zellweise geschnittene Flächen ersetzt. a10_land.gd baut Gelände, Fahrbahn und örtliche Formen auf. Physikkörper an P07 und P08 sind zur Naht ausgerichtet. An P08 endet ein eigener ebener 64-m-Abschnitt bündig am Grenzwert.
- inhalt.json enthält das Raster, Orte, Straßen, Arbeitswege, 48 Sperrflächen und lokale Interaktionspunkte. Die Pfade sind Mittellinien. Keine inselweite Navigation. JSON beim Export berücksichtigen. Testprotokolle und CSV nur für die Prüfung verwenden.
- a10_test.gd ergänzt die bestehende test.tscn. a10_probe.gd und a10_zellprobe.gd sind eigenständige Prüfläufe. a10_waage.gd erzeugt die folgende orthografische Softwareprojektion der Godot-Meshes.

![Waage im Rohbau, Godot Image, kein GL-Screenshot](a10_waage.png)

## Gebaut und lokal durchlaufen
Die Geländeform folgt dem Polygon mit groben Höhenzügen, Waldsäumen und einem Inlandsteich südlich der Handelsorte. Waldkörper und Teichoberfläche sind visuelle Platzhalter ohne Sperrwirkung, Uferphysik oder Schwimmfunktion. Es gibt keine Brücke oder getrennte Stockwerke im Rohbau. Geschlossene Lager, Stadthäuser, Stall, Wände, Wagen und Arbeitsmöbel bleiben gesperrt. Die offene Marktwerkstatt und die Hallen sind zugänglich. Keine Gegner oder dauerhaften Spielwirkungen.

1. a10_road_01 von P19 über die breite Einfahrt Serevia (2304, −3584), Pelluca (−384, −1664), Merisande (−2816, −128) zu P07 und zurück. Mittellinie maximal rund 0,52 % Steigung im Metervergleich. Der Wagenhof und die Herberge wurden nach einer ersten Blockade versetzt.
2. a10_road_02 von P15 über Pelluca zum Umschlagplatz Waage (−128, 768) und zurück. Maximal rund 1,76 %. Bestehende Gildenaußenstelle mit Balkenwaage, Warenbörse, Kartenstand und Übergabe (−128, 770).
3. a10_road_03 von Serevia über den Markt zu P08 und zurück. Maximal rund 0,73 %. Der Wagenhofzugang im Stadtmarkt bleibt über den E1-Weg erhalten.
4. Von den jeweiligen Ankern über a10_hofgasse nach (−362, −1697), a10_gastweg nach (−2799, −159) und a10_waagweg nach (−108, 788), jeweils hin und zurück.

## Prüfen
Linux x86_64, Godot 4.8 Standard 6b1d9928d, isoliertes Benutzerverzeichnis. Aus dem Projektordner mit separatem XDG_DATA_HOME, XDG_CONFIG_HOME und XDG_CACHE_HOME ausführen. Es wurden nur der A10-Bestand und die Projekteinstellungen der integrierten Fassung für die lokale Probe benötigt.

```sh
godot --path game res://arvenna/a10/bau/test.tscn
godot --headless --path game res://arvenna/a10/bau/test.tscn --fixed-fps 60 -- --a10-test
godot --headless --path game --fixed-fps 60 --script res://arvenna/a10/bau/a10_probe.gd
godot --headless --path game --script res://arvenna/a10/bau/a10_zellprobe.gd
```

WASD, Umschalt, Klick und Maus oder Pfeile, E für den nächsten lokalen Text, T Tagesphase, R Testregen, L Detailwechsel, Pos1 Markt. 1–4 wählen die vier Ortsanker in Tabellenfolge, 5–8 setzen die Figur 48 m vor P07, P08, P15 oder P19. Diese Sprünge gibt es nur in der Probe.

- a10_ortstest.txt dokumentiert den Marktweg bei Tag, Nacht, Testregen und reduzierten Details sowie acht Startpositionen. Licht, Regen und Detailzustände laufen headless. Bildqualität, tatsächliche Wetterdarstellung, Eingabe per Hand und Bildrate sind ungeprüft.
- a10_strecke.txt enthält die beschleunigte Kapselprobe mit move_and_slide in Teilstrecken, 0,32 m Radius, 1,8 m Höhe, maximal 0,115 m pro Schritt. Je Hauptstraße beginnt und endet die Kapsel 0,8 m innerhalb der Endpunkte. Ergänzende Bodenstrahlen in der Mitte und bei ±2,99 m mindestens einmal je Meter. Die Steigungswerte vergleichen Bodenhöhen, der vertikale Schrittquotient im Log enthält auch die Kapselkorrektur. Alle Mesh- und Kollisionsgrenzen gegen 256 m geprüft. Vier Einzelzellen ausgebaut, Nachbarboden und leere Seite geprüft, wieder eingesetzt und den Zellrand vorwärts und rückwärts begangen.
- a10_zelltest.txt prüft je Tor zweimal einzeln geladene Zellen im 368-m-Fenster mit dem Weltursprung. Von 0 bis 32 m Tiefe und −6 bis +6 m quer in 1-m-Schritten, insgesamt 3.432 Treffer auf Sollhöhe. Nach jedem Entladen blieb der Torpunkt ohne Körper.

## Messungen und offene Nachbarseiten
Profile.csv übernimmt die 324 Sollpunkte des endgültigen A10-Auftrags. Messung gegen die lokale Physik. Alle Treffer innerhalb 0,000004 m, ohne Gewässer. Festweg 6 m und mindestens 3 m freie Schultern je Seite. Alle Zufahrten sind mindestens 32 m eben und gerade. Keine lokale Sperre auf der Naht. Die Gegenseiten sind offen.

| Tor | Welt X / Z | Normale X / Z | Y | Koordination |
|---|---|---|---|---|
| P07 | 15167,7356 / 9344 | −1 / 0 | 24 | A09 |
| P08 | 23550,3626 / 9216 | 1 / 0 | 31 | A10 über Sakura an A11 |
| P15 | 17920 / 4462,9917 | 0 / −1 | 19 | A06 |
| P19 | 22144 / 4462,9917 | 0 / −1 | 24 | A07 |

border.csv führt alle 22 Polygonkanten gemäß Index des ersten Punkts in region.json. Je Kante beginnt der Abstand am lexikografisch kleineren Endpunkt. Raster 4 m samt Endpunkt, Tiefen 0 bis 32 m nach innen entlang der jeweiligen Normalen. Von 94.401 Abfragen trafen 93.148 direkt. 1.253 Messfelder bleiben leer. 1.188 davon trafen bei 5 mm Versatz nach innen, separat im Bemerkungsfeld. Die übrigen 65 betreffen Ecken und über das Polygon hinausreichende Normalen. Keine Ergänzung durch Schätzwerte. Grenzabgleich, besonders die exakten Außenkanten, mit 01 und Nachbarn offen. Neue CSV-Läufe schreiben nach user:// im Testprofil.

## E3 und Abnahme
a10_use am Drucktisch wurde zweimal und nach Zellneuladen angesprochen. Jeder Aufruf liefert Text und einen temporären Probeabzug. Keine Gutschrift oder Bestandsänderung. Vor echtem Kartenhandel muss 01 Vorlage, Eigentum und Auftragskennung prüfen, Papier und Tinte erst nach Bestätigung genau einmal abbuchen und die Kopie mit derselben Transaktion registrieren. Wiederholung und Laden dürfen keine zweite Wirkung auslösen. Vermerke nur auf Wunsch, gelernte Wege beim Verkauf bewahren. Einzige Gildenkarte bei Mira. Keine lokale Speicherung.

Offen bleiben Fenster, Windows, Wagen, Fahrdynamik, Partnerhälften und beide Richtungen im Gesamtspiel, Ladebetrieb der Kampagne, Wetter, Sprachwechsel, Saves und Rückkehr. Als Nächstes P07 und P19 für die Kettenprüfung reservieren. P08-Profil über Sakura an A11, P15 mit A06. Erst 01 erteilt die separate Freigabe je Übergang und Gebiet. Kein Detailausbau und keine Veröffentlichung.
