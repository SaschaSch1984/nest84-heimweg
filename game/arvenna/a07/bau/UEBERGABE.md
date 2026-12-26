# A07 · Rabenfurt | E2 · Der Knoten der sechs Wege

Privater Rohbau für Sakura und 01. HEIMWEG-ARVENNA-E2-2612. Kein Übergang freigegeben. Keine Änderungen an Kampagne oder Nachbargebieten.

## Einbau durch 01

Das Delta ab game/arvenna/a07/bau/ über den privaten Stand 0.8.16 E1 legen. Unveränderte E1-Dateien einschließlich test.tscn und der UID-Dateien bleiben erforderlich. Keine Löschwünsche. a07_Dateien.txt nennt alle Lieferpfade. Grundlage und SHA-256

- Heimweg-0.8.16-E1-Godot.zip · 52058294 Byte · a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- E2-Briefing · 98268 Byte · 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- E1 A07 · 64ff1330a25183c914416c95f1544ed410b5e77ca75055c5bc45ac506ee11f69
- Plan · 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- region.json unverändert · b01c99f03056ffb6dc288e1bef0ec04b58751012ea0be144b333d4bf3e62b76a

region.tscn steht bei null. 1554 verschiedene Rasterfelder (X 78 bis 119, Z −19 bis 17) tragen ihre lokalen Positionen am jeweiligen Zellroot, auch die erhaltene Steinfurt-Szene. Weltversatz (25344,0) einmal an der Region anbringen. Randflächen sind beschnitten. inhalt.json nennt file für das Laden unter cells/ und scene relativ zu bau/. Im Zellbetrieb leeren Träger verwenden. Die Komplettszene enthält bereits alle Zellen. Der E1-Loader würde beim zusätzlichen Anhängen über _attach_cells doppelte Körper erzeugen. Zentral durch 01 trennen. Keine hart gekoppelten Zellen. Geteilte Häuser und Waldsäume brauchen die sichtbaren Nachbarfelder. Keine Übergänge in gate_ready eingetragen.

## Stand und Route

Fünf sechs Meter breite Straßen mit insgesamt 31,044 km Mittellinien inklusive gemeinsamer Abschnitte. 70 Wegweiser, Höhenzüge, Waldgruppen, Fluss und Siedlungen. Eigene einfache Godot-Geometrie und Farbmaterialien wie in E1. Die grobe Landschaft und Beläge an den Grenzen sind Vorschläge für die Abstimmung. Die nordwestliche Straße verlässt Steinfurt im Westen, die südliche über die Furt. Gesperrt sind Wasser außerhalb der beiden Querungen, Baukörper, Theke, Ringmauer und geschlossene Häuser. Der Speicher ist von Westen zugänglich. Maren Holt und die Meldung sind räumliche Platzhalter ohne Buchung.

1. P18 (3328,−4668.2059) → Steinfurt (2176,−2176) → Speicher (1792,−1280) → Versunkene Krone (−640,1280) → Rabenfurt (−2048,2048) → P19 (−3200,4462.9917). Zurück in umgekehrter Folge.
2. Ab Steinfurt P12, ab Speicher P16, ab Krone P06, ab Rabenfurt P05 jeweils hin und zurück. Genaue Knicke in inhalt.json unter a07_road_01 bis a07_road_05. Die Querung der Straßen 03 und 04 ist niveaugleich.
3. Beim Speicher von (1796,−1277) zur offenen Theke (1802,−1277), E bei (1800,−1277). Die E1-Idee wurde 3 m südlich an die offene Tür verschoben. Südöffnung der Ruine bei X −648 von Z 1266 bis 1245, Marktplatz bei X −2048 von Z 2048 bis 2022. Alle drei Zugänge auch rückwärts.

## Messungen

a07_Profile.csv.txt und a07_Rand.csv.txt sind semikolongetrennte CSV mit zusätzlicher Endung gegen den automatischen Godot-Sprachimport. Die identischen CSV liegen separat bei Sakura. a07_Test.txt enthält die Godot-Ausgaben. Nur die A07-Seite ist gemessen. Keine Annahme über Nachbarhöhen. Die Vorlagenkoordinaten, Normalen und gate_y bleiben erhalten. Rand N/S von kleinerem X, W/O von kleinerem Z, jeweils 4 m samt Endpunkt und 0 bis 32 m Tiefe in 4-m-Schritten. Belag aus der Trasse, trocken am Rand.

| Tor | Partner | Welt X / Z | Normale X / Z | Y gemessen | Koordination |
|---|---|---|---|---|---|
| P19 | A10 | 22144 / 4462.9917 | 0 / 1 | 24 | A07 |
| P18 | A04 | 28672 / −4668.2059 | 0 / −1 | 32 | A04 |
| P05 | A06 | 20133.42 / 640 | −1 / 0 | 23 | A06 |
| P06 | A08 | 30536.0622 / 2048 | 1 / 0 | 14 | A07 |
| P12 | A03 | 24064 / −4668.2059 | 0 / −1 | 43 | A03 |
| P16 | A11 | 26240 / 4462.9917 | 0 / 1 | 25 | A07 |

486 Torproben innerhalb 5 mm Solltoleranz. 87948 Randproben. An der exakten Außenkante trafen 27 Torstrahlen (P05, P12 und P18) und 5272 Randstrahlen die einseitige Dreiecksfläche von Godot nicht. Für diese Zeilen steht unter measured_y der ausdrücklich in remarks markierte Ersatzwert 5 mm innerhalb von A07. Bei Eckpunkten gilt der Versatz pro betroffener Achse. Diese Werte belegen keinen exakten beidseitigen Kontakt. Keine Lücken nach Ersatzmessung. 2496 zusätzliche Bodenproben in 1-m-Schritten von 1 bis 32 m Tiefe und −6 bis +6 m quer lagen auf Sollhöhe. Alle Zufahrten sind auf den letzten 24 m gerade, ohne Objekte. Zwei Messläufe ergaben bytegleiche CSV.

## Reproduktion und Grenzen

Linux x86_64, Godot Standard 4.8.stable.official.6b1d9928d, isolierte Nutzerdaten. Aus dem Projektordner mit separatem Testprofil ausführen. Die Messung schreibt ausschließlich die zwei CSV im Testprofil.

    godot --headless --path game --fixed-fps 60 res://arvenna/a07/bau/test.tscn -- --check
    godot --headless --path game --script res://arvenna/a07/bau/a07_messung.gd

In Godot test.tscn mit F6 starten. WASD, Maus, E, N Tag/Nacht, R Regen, L E1-Details, F Fragmentprobe, Pos1 zurück. Das Testprojekt startet regulär die Kampagne. Für die Ortsprobe direkt die Testszene wählen.

- Die Testfigur lief mit move_and_slide über Furt und Steg in beiden Richtungen, prüfte Sperren, Eimer und Jette bei Tag und Nacht, jeweils trocken und mit aktivierter Regenoption, nachts im Regen mit reduzierten Details. Beide Fragmentfolgen lokal geprüft. Die drei zusätzlichen Ortswege und die Meldung liefen ebenfalls fehlerfrei. Furt, Steg und Ufer Y 30, Wasseroberfläche Y 29,66 zwischen Z −2181 und −2171.
- 62190 einzelne Bewegungen der Prüfkapsel per move_and_collide auf fünf Straßen und drei Zugängen. Bodenstrahlen mittig und 12 cm innerhalb beider Ränder, höchstens 1 m Schritt. Die Kapsel folgt 3,5 cm über Grund abschnittsweise ab 0,5 m vom jeweiligen Endpunkt. Das ist ein Kollisionslauf ohne durchgehende Spielereingabe. Größte gemessene Längssteigung rund 4,78 Prozent. Ein Haus an der nördlichen Speicherzufahrt kollidierte im ersten Lauf. Nach Versatz nach Osten blieben beide Richtungen ohne Befund.
- Offen für 01 sind die jeweils andere Seite, Grenzkontakt, Wagenfahrt, echte Zellwechsel mit Rückkehr, Saves, Wetter und Leistung im Fenster, Windows und RTX. Headless prüft keine Beleuchtung, Bildrate oder Regenoptik. Keine neue Fensteraufnahme. Das vorhandene E1-Bild zeigt nur Steinfurt.
- Offen bis zur individuellen E3-Freigabe bleiben stimmige Innenräume, Figuren, Animationen, Vegetation und Materialien sowie die Schatzskizze am Ringwall. Gildenposten als Außenstelle, Zustellung, Kartenrechte, Belohnungen, Sprache, Tagesablauf und Persistenz bleiben zentral.
