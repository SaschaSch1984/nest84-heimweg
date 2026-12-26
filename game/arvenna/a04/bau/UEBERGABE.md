# A04 · Dornwacht · HEIMWEG-ARVENNA-E2-2612
Privater Rohbau für Sakura und 01. Keine Tor- oder E3-Freigabe. Alle Positionen sind A04-lokal in Metern. 01 wendet den Ursprung [33536, −8192] einmal an.

## Herkunft und Integrität
Grundlage sind die unveränderten A04-Dateien der privaten 0.8.16 E1, die Lückenliste von 01, die ursprünglichen BAUREGELN und das endgültige Freigabepaket mit 00-Sakura.md und Auftraege/A04. CRC und alle 42 Einträge des Freigabemanifests geprüft. Eigene E1-Lieferung mit der integrierten Kopie verglichen. Gemeinsame Dateien, Spielstände und region.json bleiben unberührt. SHA-256 der Eingänge

- 0.8.16 E1 (52.058.294 Bytes) a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- E2-Auftrag (98.268 Bytes) 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- E1 A04 56a191f61e118a284c4317404719ecfc690d266c087a485ac21cb1d322c93769
- HW-ARV-01 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- region.json 5757688fa037abd3716e021cd78f8af318382ba37f5f86eb5d42bd79482f8b69
- Historische Basis 0.8.15 laut Plan 193db00b19d7d641d1d22c51f4cd9497e2e11959b0d89330d37b697a5adf9db4

## Priorität 1
Abschnitt 2 von a04_weg_2 behält die Mittellinie (−1240, 778) bis (−1157, 723). In a04_126_m30 den Mauerkörper geteilt, Zinnen und störende Stämme entfernt. Der Rückstrahl traf einen Baum vor der Mauer. Bei Y 37 trafen zuvor beide Richtungen je 61 von 61 Strahlen. Mittentreffer (−1221,74, 765,90) und (−1169,372, 731,1981). Danach je null Treffer bei 10 cm Abstand einschließlich beider Ränder, dazu null statt zwölf Überlappungen in einem 6 m breiten Prüfkörper von Y 36,1 bis 39,9. Für die Gegenprobe nur a04_korridor.gd in eine unveränderte E1-Kopie legen. Protokolle in pruefung/a04_tests.txt.

## Umfang und Einstieg
Nur geänderte Dateien über die Basis legen. SHA256SUMS.txt listet alle gelieferten Dateien außer sich selbst relativ zum Paketstamm. Keine Löschwünsche und keine zwingend gekoppelten Zellen. Die 1.548 einzeln erreichbaren Zellen enthalten zugeschnittenen Boden, Beläge und gegebenenfalls Inventar. In region.tscn steht jede einmal. Für Zellbetrieb einen leeren Elternknoten verwenden, keine zweite Instanz auf die Komplettszene setzen. grid/file und index/path bezeichnen jeweils dasselbe. Beim Export JSON einschließen. Prüfdateien sind vom Godot-Import ausgenommen. Keine Autoloads, Kameras, Leuchten oder globalen Klassen im Spielmodul. Eigene Primitivmodelle und Geometrie für HEIMWEG zur Bearbeitung durch 01. Text zur Kerbe aus START.md.

- Grobes 64-m-Höhenraster mit Zuschnitt am Polygon, Küstenabfall auf Meeresnull, Höhenzügen, Waldsaum, Lichtung, Hang am Schlund, Mühlteich als flache Markierung. Meer und Wasserlogik bei 01.
- Dornwacht mit Tor, Gildenlaternen und Schiefem Rad. Weidensteg mit offenem Lagerhaus für Mara, Weidenkrug und Mühle im Norden. Schlund mit Gildenzeichen, Unterstand und Übergabetisch. Keine zusätzliche Gilde. Weidenkrug nach erster Kollisionsprobe aus der Zufahrt gerückt. Keine absichtliche Straßensperre.
- a04_road_01 über a04_weg_0 und a04_weg_2, a04_road_02 über a04_weg_3, a04_road_03 über a04_weg_1 und a04_road_04 über a04_weg_4. Hauptwege 6 m. Ortszugänge als lichte Fußbreiten in inhalt.json. Sperren und Zugänge geometrisch gegengeprüft. Keine erzwungenen Karten, Quest- oder Wirtschaftseffekte.

In einer isolierten Kopie das Godot-Projekt öffnen und arvenna/a04/bau/test.tscn per F6 starten. WASD, Maus, E, N, R, L, Pos1. 1 bis 4 springen zu Rad, Weidensteg, Schlund und Grauforst. Aus dem Paketstamm mit separatem XDG_DATA_HOME reproduzierbar

```sh
godot --headless --path game --script res://arvenna/a04/bau/a04_korridor.gd
godot --headless --path game res://arvenna/a04/bau/test.tscn -- --a04-check
godot --headless --path game --script res://arvenna/a04/bau/a04_probe.gd -- --rand
godot --headless --fixed-fps 60 --path game --script res://arvenna/a04/bau/a04_wechsel.gd
godot --headless --path game res://arvenna/a04/bau/test.tscn -- --a04-bild
```

![CPU-Projektion aus Godot, kein GL-Fensterbild](pruefung/a04_cpu.png)

## Strecken und Prüfumfang
Linux x86_64, Godot 4.8.stable.official.6b1d9928d, headless, isolierte A04-Kopie mit Projektkonfiguration der 0.8.16. Physiktests mit CharacterBody3D. Der Langlauf verwendet beschleunigte Bewegungsaufrufe bei vollständig geladenen Zellen. Die Zellzahl im Laufprotokoll zählt auch Wiedereintritte am Raster.

Vom Schiefen Rad (−1270,758) über (−1270,750), (−1280,750) und für die südlichen und östlichen Abzweige durch das Tor nach (−1280,778). Entlang der Punkte in inhalt.json zum Lagerhaus (4.917,7 m), Unterstand (1.786,1 m), P18 (4.610 m), P13 (2.940,2 m) und über den Waldweg mit Lichtung zu P03 (6.188,4 m). Jeweils zurück, an Übergängen 0,5 m vor der Naht gewendet. Vom Platz in Weidensteg zum Krug und zur Mühle und zurück. Alle Prüfstrecken mit Bodenkontakt. Vier E1-Zellen einzeln entfernt, Bodenabfrage vor und nach Rückkehr, 2.519 statische Körper vor und nach. Der 12,509-m-Belagüberstand entfällt durch Zuschnitt. Maximale AABB-Überschreitung für geprüfte Meshes und Boxen 0 m. Label3D-Schriftbild separat im Fenster prüfen.

Zusätzlicher P03-Test mit einem Schritt je Physiktakt und dynamischem Laden beider Zellenpaare bei X −6400. Nach kurzzeitigem Bodenverlust die ebene Zufahrt in kleinere Dreiecke geteilt. Wiederholungsprobe X −6386 bis −6417 und zurück bei Z 509,4 / 512 / 514,6 fehlerfrei. Keine Nachbarzelle simuliert. Vor Ort in Dornwacht vier E1-Läufe trocken Tag/Nacht sowie Regen Tag/Nacht reduziert mit beiden Interaktionen und 971 abgeglichenen Sperrboxen. Lokale Parameter, keine visuelle Wetterabnahme.

## Profile und offene Punkte
pruefung/Profile.csv enthält alle 243 Zeilen der verbindlichen A04-Vorlage. Jede Höhe stammt aus einem vertikalen Physikstrahl. Erde mittig, Gras seitlich, trocken. Normalen P03 (−1,0), P13 und P18 (0,1). Jeweils 32 m Anlauf in drei Spuren hin und zurück, 12 × 24 m Hindernisprobe über dem waagerechten Belag frei. P03 / A03 Y 45 unter Koordination A03, P13 / A08 Y 29 und P18 / A07 Y 32 unter Koordination A04 über Sakura. Alle Gegenstücke und gemeinsame Beläge zum Abgleich offen. Keine gate_ready-Einträge.

pruefung/a04_rand.csv ergänzt für jede Kante i von boundary[i] zu boundary[(i+1) mod 41] die 4-m-Stationen ab dem kleineren X/Z-Paar bis einschließlich Endpunkt. Neun Tiefen 0 bis 32 m. Kante 37 West, 38 Süd, übrige Küste. 100.386 Positionen, davon 3.396 markierte Nachmessungen an Kollisionsdreiecken mit 2 mm Kantentoleranz. 152 Querprofilpositionen liegen außerhalb des Polygons an spitzen Ecken, per Punkt-in-Polygon geprüft, Höhe absichtlich leer. Oberflächen nach Bauzuweisung. Dateien werden im Testprofil user:// neu erzeugt.

Offen für 01 sind die Paarprüfungen samt echter Laufzeitladung, Wagen, Rückfahrt, Save/Reload und Altprofilen sowie GL-Fenster, Sichtweiten, Leistung, Wetter, Sprachen, manuelle Bedienung und Windows. E3 erst nach Gebietsfreigabe. a04_lesen sendet weiterhin je Aufruf ein Signal, bei zwei Aufrufen zwei. Einmalige Folgen und Wiederholung nach Laden zentral prüfen. Erkundung, korrigierbare Pläne und Geheimhaltung vor Entdeckung bleiben für E3. Keine Veröffentlichung.
