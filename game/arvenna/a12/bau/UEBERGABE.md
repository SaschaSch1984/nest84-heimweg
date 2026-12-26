# HW-ARV-A12-E2 · Ostkap · Die verborgene Bucht

Privater Rohbau für Sakura und 01 unter HEIMWEG-ARVENNA-E2-2612. Keine Tor- oder Detailfreigabe. Maßstab 1 m, Osten +X, Süden +Z. Gebietslokale Geometrie bei neutralem Szenenursprung. 01 positioniert die Region einmal bei (34816, 0, 9984). Die Zellwurzeln enthalten ihre Verschiebung bereits.

## Herkunft und Dateiübersicht

- 0.8.16 E1 Godot, 52.058.294 Bytes, CRC geprüft · a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- Eigene E1 · 7576f4e7b90da621b9ca199abb391fde75c49ae94170d93020a98ac78277d3fd
- Lückenliste · f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a
- E2-Freigabepaket, 98.268 Bytes, CRC und SHA256SUMS geprüft · 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- HW-ARV-01, Plan aus 0.8.15 · 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- region.json unverändert, identisch mit der A12-Referenz · 30babed64e9ac0e53fc4c88b7edaa4f8f9e6858db861d0263add3706322a8cb9

Interne Verteilungsregeln, A12-Auftrag, BAUREGELN und A12-Profilvorlage berücksichtigt. Nur geänderte und neue Dateien als Auflage für die private E1. Die vollständige Dateiliste samt Hashes steht in a12_SHA256SUMS.txt, ausgenommen das Verzeichnis der Prüfsummen selbst. Keine Löschwünsche, keine Kopplungspflicht. Eigene einfache Modelle und Texte zur Nutzung und Bearbeitung in HEIMWEG. Geometrieschnitt und Triangulation mit lokalem GEOS, keine externe Abhängigkeit zur Laufzeit.

## Stand

1.557 Einzelzellen à maximal 256 m mit zugeschnittenem Boden, Höhenzügen, groben Waldgruppen, Küstenrand und Wasserflächen. Die vier E1-Straßenüberstände bis 3 m sind am Raster geteilt. Der Schutt am Tor ist ebenfalls geteilt. Vollansicht über region.tscn mit jeder Zelle einmal. Für Einzelbetrieb cells aus inhalt.json (grid, file, scene) direkt an eine leere Wurzel hängen. Die E1-Funktion _attach_cells darf die Zellen nicht an die schon vollständige Szene anhängen. Der Umbau des zentralen Laders liegt bei 01.

- a12_road_01 verläuft von P17 durch Wellenfels mit Obstgarten, Fischerhäusern und Trockengestellen zum Hafen, weiter zur Zollstelle und in den Ruinengarten. Die Abschnitte in paths enthalten Punkte in X/Z und Höhen in Metern. a12_weg_0 verläuft in Gegenrichtung zur Planreihenfolge. Der verschüttete Durchgang südlich der Glasruine bleibt absichtlich blockiert. Der Pfad östlich davon führt zur Bucht und zurück.
- a12_road_02 verbindet Wellenfels mit P09. Die gespeicherte Reihenfolge beginnt bei P09.
- a12_road_03 zweigt südlich des Hafens zum Küstenpunkt ab. Der Bogen um die Mole ist eine lokale Trassenanpassung. Die See jenseits der Grenze bleibt frei. Küstenstraße, Bucht und Wellenbrecher sind Rohformen. Wasserführung und Schifffahrtsanschluss mit 01 abstimmen.
- Zollhaus · Kartenprüfung ist als Außenstelle mit zugänglichem Tisch bei (−128, 6, 3441) angelegt. E ruft dort eine lokale Rückmeldung ab. Die Hafenprobe bleibt erhalten. Kartenbesitz, Fälschung, Buchung, Quest und dauerhafte Folgen sind offen. Keine neuen Gilden, Gegner oder Speichervorgänge.

## Profilübergabe an A11 und A08 über Sakura

Profile.csv enthält die 162 Zeilen der A12-Vorlage, a12_soll.csv deren Original. Bei P09 (30648.2969, 11008) gilt Y 26, Normale (−1,0), bei P17 (35328, 4462.9917) Y 15, Normale (0,−1). Die Zufahrten sind innerhalb 32 m eben und gerade mit 6 m Fahrbahn und über 3 m freiem Rand je Seite. Alle 162 Strahlen trafen die Sollhöhe.

a12_rand.csv ergänzt beide gemeinsamen Kanten. Gemessen ab der kleineren X/Z-Ecke alle 4 m samt Endpunkt, jeweils 0 bis 32 m landeinwärts in 4-m-Schritten. 25.155 Zeilen im Westen und 23.850 im Norden. 19 Punkte am östlichen Ende des Nordstreifens liegen jenseits des schrägen Küstenrandes. Diese Höhen sind leer. Die Geländehöhen sind A12-Vorschläge zur beidseitigen Abstimmung. Nachbarprofile und Übergänge bleiben offen.

## Reproduktion und Befund

Privates ZIP neben game/ auf die 0.8.16-E1-Kopie legen und entpacken. Mit getrenntem XDG-Testprofil unter Linux in Godot 4.8 Standard starten. Die Probe schreibt die beiden CSV im eigenen Arbeitsmodul neu.

```sh
godot --headless --path game --fixed-fps 60 --script res://arvenna/a12/bau/a12_probe.gd
godot --path game res://arvenna/a12/bau/test.tscn
```

WASD bewegt die Figur, Umschalt beschleunigt. Pos1 setzt zum Hafen zurück. 1 bis 5 springen zu P17, Wellenfels, Zollhaus, Glasruine und P09. N schaltet Nacht, R Regen, L reduzierte Details.

Der lokale Prüfer instanziert test.tscn, setzt die Modi per Tastenereignis und führt die Kapselfigur in beschleunigten move_and_slide-Schritten. P17 → Wellenfels → Ostkap bei Tag, Küstenabzweig hin und zurück bei Nacht, Zollhaus und Schalter bei Regen, dann reduzierte Details bis zur Ruine, gegen das geschlossene Tor, zur Bucht und zurück über Ostkap und Wellenfels nach P09, von dort über Wellenfels zurück nach P17. Umkehr 0,75 m vor den Toren und 1 m vor der Küstenkante. 78.740 Bewegungsschritte, 198 Rasterwechsel im geladenen Gebiet, null Prüffehler. Der größte Abstand vom nächsten angeforderten Schritt betrug 0,132 m gerundet aufwärts. Stichproben längs der Wege in höchstens 1 m Abstand auf der Mitte und bei ±2,99 m, insgesamt 56.520 Treffer innerhalb der Höhentoleranz. Der schmale Zugang zum Schalter wurde nur mit der Figur getestet.

Keine Mesh- oder Kollisionsüberstände oberhalb 2 mm. Beide Hafenzellen einzeln entfernt und wieder instanziert. Die Nachbarseite behielt Boden, die entladene Seite wurde frei. Nach Rückkehr erneut 64 bzw. 112 statische Körper. Rohprotokoll in a12_pruefung.txt.

![Hafen · orthografische CPU-Projektion aus Godot](a12_e2.png)

Die Projektion aus a12_view.gd zeigt zwei Hafenzellen ohne UI und Schrift. Keine Fensterprüfung, keine Beurteilung von Licht, Kameraführung, Niederschlag, Grafikleistung oder Sichtweiten. Die Modi waren im Headless-Test aktiv. Keine vollständige Laufzeitmessung, automatische Fernzellenverwaltung, Wagenfahrt, native Windows-Prüfung, Speicherprobe, Gegenrichtung aus fremdem Gebiet oder gemeinsame Torabnahme. Die Wegproben decken keine beliebigen Querfeldeinwege ab. Als Nächstes stimmen A11 und A08 die Randhöhen über Sakura ab, 01 prüft das Laden und beide Zufahrten. Feinschliff und Geheimkarten erst nach individueller E3-Freigabe.
