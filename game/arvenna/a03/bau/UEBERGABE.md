# A03 · Grauwehr | Signalfeuer und Pass
HEIMWEG-ARVENNA-E2-2612 · privater Rohbau für Sakura und 01

## Herkunft
Das endgültige Auftragspaket HEIMWEG-Sakura-Arvenna-E2-2612.zip (98.268 Bytes) ist berücksichtigt. CRC und alle 42 SHA-256-Einträge geprüft. 00-Sakura.md, A03/Auftrag.md, A03/Profile.csv und A03/Referenz/region.json ergänzen die E1-Lückenliste und BAUREGELN.
- Auftragspaket SHA-256 `712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268`
- Private integrierte 0.8.16 E1, 52.058.294 Bytes, CRC geprüft, SHA-256 `a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953`
- Eigene E1 SHA-256 `22d365476e113737e0ae3d0e2ea66f5571bd975cbdbe37dd620caaa98f68fe7a`. Gemeinsame Dateien der A03-Kopie vor Arbeit bytegleich.
- Plan HW-ARV-01 aus 0.8.15 SHA-256 `511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6`
- region.json unverändert und außerhalb der Lieferung, SHA-256 `317338df1d9c6b5ad9ad4360a7f1c842ebd8347c1cf4af5cfcba128e7a31e0d6`

## Einbau und Kollision
Nur das eigene Delta über die integrierte E1-Kopie legen. a03_SHA256SUMS.txt ist die Dateiliste mit Prüfsummen ab bau, ausgenommen die Prüfliste selbst. Keine Löschung oder zwingende Kopplung für Kollisionen. Neue Modelle, Flächen, Farben und Skripte sind Eigenarbeit. Das E1-Bild bleibt historisch und zeigt keine E2-Abnahme.

Die Ursprungstransformation (21760, −8960) genau einmal außen anwenden. region.tscn bleibt lokal neutral. Vor Eintritt in den Baum kann 01 mit grid und file die gewünschten Zellen einhängen. Bei bereits vorhandenen Kindern entfällt das Nachladen. Eine allein gestartete Region instanziiert in _ready jede Zelle genau einmal. Für leeren Streamingstart vor Eintritt a03_stream setzen. Geometrie liegt bereits in Ortskoordinaten. Keine zusätzliche Zellverschiebung. a03_land.gd erzeugt die sichtbare Fläche aus dem Kollisionsnetz und den Belag aus zugeschnittenen Dreiecken. Für die Vorschau sind sämtliche 1.525 Zellen geladen. Später nur Nahbereich laden. Die Rampenoptik hängt am Mittelpunkt, deshalb im Sichtbereich mindestens einen Ring Nachbarzellen vorhalten. Physische Prismen enden exakt am Raster.

Die alte Überlappung von 20 m wurde aufgeteilt. Hof Y 56 und Wehrgang Y 60 mit getrennten blocks und blocks_og. Die Rampe verbindet die Ebenen, unter dem Tor bleibt der Durchlass frei. blocks dient der groben X/Z-Prüfung, die körperliche Höhe entscheidet. Keine Änderung der zentralen Wegsuche. Mara und Meldungen bleiben Ortsattrappen. Keine neuen Spielwirkungen.

## Begehbarer Umfang und erste Probe
- a03_road_01 beginnt an P02 (−5974,3984 / 384). Über Weidehöfe und Saumtiere bei (−2944 / 1920), Y 77, zum Hof (0 / −256). Von dort durch das Tor zur befestigten Nordwacht (2688 / −2688), Y 182. Feuer über dem Turm bei (2699 / −2694). Freier Physikstrahl zum Feuer ab Weide und Wehrgang. Die versetzte östliche Scheune lässt den Blick frei.
- Ab Hof zum Pult (−6 / −260), mit E abholen. T wechselt den Mustertag. Zur Heilstube von Süden über (12 / −250) nach (12 / −258). Zur Rampe durch den Hof über (0 / −243), dann (−14 / −243) bis (−14 / −268). Oben nach (9 / −268), E für die Beobachtung. Die Nordwacht hat einen weiteren lokalen Beobachtungspunkt bei (2688 / −2697). Keine doppelten Gilden oder Gutschriften.
- a03_road_02 führt südlich der Heilstube zu P03, a03_road_03 nach Süden zu P12. Auf allen drei Straßen liegen die Zwischenpunkte in a03_strassen. Keine beabsichtigte Straßensperre. Vorhanden sind ein grobes Höhenfeld, Waldgruppen, Weideteich, Wachbaukörper und Wendeplätze. Der Teich ist eine flache Sichtfläche ohne Wassersimulation. Keine ausgearbeiteten Innenräume der neuen Höfe oder Türme.

## Übergänge und Messdaten
| Tor | Partner | Welt X / Z | Normale X / Z | Y | Koordination |
|---|---|---|---|---|---|
| P02 | A02 | 15785,6016 / −8576 | −1 / 0 | 52 | A02 |
| P03 | A04 | 27118,3565 / −7680 | 1 / 0 | 45 | A03 |
| P12 | A07 | 24064 / −4668,2059 | 0 / 1 | 43 | A03 |

Profile.csv folgt der endgültigen Vorlage mit allen 243 Zeilen. Die 0.8.16-Datei integration/e2-profile.csv enthält selbst nur P04/P14/P20. Alle A03-Torwerte getroffen, maximaler absoluter Höhenfehler unter 0,00004 m. Letzte 24 m gerade und eben, 6 m Weg, je 3 m zusätzlich frei. Im 32-m-Streifen keine Bauten. Belag und Wasser sind aus dem Entwurf ergänzt.

a03_rand.csv führt die 29 Polygonkanten ab Index 0, lexikografisch kleinere Ecke zuerst, 4 m Abstand plus Endpunkt, 0 bis 32 m Tiefe in 4-m-Schritten. Koordinaten in Weltmetern aus Godot-Floatwerten. 97.983 Abfragen, davon 1.791 ohne exakten Treffer direkt auf schrägen Außenkanten. measured_y bleibt dort leer. Separate probe-Spalten enthalten erfolgreiche Messungen 2 cm einwärts, an Ecken ggf. zusätzlich 4 cm längs. Keine fehlenden Treffer ab 4 m Tiefe. Grenzwerte außerhalb der Tore sind Vorschläge zum Abgleich. Alle Nachbarseiten sind offen.

## Reproduktion
Linux, Godot 4.8 Standard 6b1d9928d, isolierte lokale Vorschau mit eigener Profilablage. Im Einzelprojekt ab game starten. Für neue Prüfungen ein separates Nutzerprofil verwenden. Die CSV-Ausgaben landen in user://.

    godot res://arvenna/a03/bau/test.tscn
    godot --headless --fixed-fps 60 --script res://arvenna/a03/bau/a03_e2.gd
    godot --headless --fixed-fps 60 --script res://arvenna/a03/bau/a03_pruefung.gd

WASD und Maus, Pos1 zum Hof, E am Punkt, T Mustertag, N Nacht, R Regen, L Details. Der Direkteinstieg und die beiden Prüfläufe liefen ohne Fenster. Protokolle siehe a03_tests.txt. Die Streckenprüfung beschleunigt den CharacterBody3D mit move_and_slide in Schritten bis 25 cm, setzt ihn zu Beginn jeder Richtung an den Start und endet einen Meter vor der jeweiligen Naht. Die restliche Strecke zum Grenzpunkt prüfen die Höhenstrahlen. Fahrbahnstichproben alle 4 m mittig und bei ±2,98 m. Beim Ortswechsel verschiebt der Test ein 3×3-Zellfenster. Die vier Kernzellen werden zusätzlich einzeln entfernt, auf Restkollision geprüft und wieder eingesetzt. Die gesonderte Ortsprobe deckt Tor, Heilstube, Pult, Schicht, Brüstung, Rampe, Oberdeck und lokale Bedienung in vier Zuständen ab.

## Offen für Sakura und 01
P03 und P12 mit A04 und A07 abgleichen, P02 an A02. Kanten ohne exakten Strahltreffer beidseitig untersuchen. Kein gate_ready. Gemeinsamer Loader, Kampagne, echte Übergänge, Wagen, Fahrt und Rückfahrt mit Profil, Speichern, Windows, RTX, Leistung, GL-Fenster, visuelle Fernlesbarkeit und echtes Wetter stehen aus. Testregen und Detailumschaltung wurden nur lokal in der Ortsprobe geschaltet. Die Wegproben belegen keine Wagenbreite in Kurven. Die Beobachtung am entfernten Posten ist vorbereitet, eine manuelle Bedienprobe dort steht aus. E3 mit beschädigtem Tor, Umleitung, Ausbau und datierten Gildenberichten erst nach Freigabe durch 01. Keine Veröffentlichung.
