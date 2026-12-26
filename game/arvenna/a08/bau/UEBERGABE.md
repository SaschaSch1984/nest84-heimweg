# A08 Graustein · HEIMWEG-ARVENNA-E2-2612
Privater Rohbau von der Garnison zur Werft für Sakura und 01. Das endgültige Freigabepaket mit 00-Sakura.md, Auftrag A08, Profilvorlage und Referenz ist berücksichtigt. Alle Prüfsummen seines SHA256SUMS-Verzeichnisses und beide ZIP-CRCs geprüft.

## Herkunft und SHA-256
- E2-Aufträge 98.268 Bytes 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- Integrierte Basis 0.8.16 E1 52.058.294 Bytes a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- Lückenliste f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a
- Eigene E1-Lieferung 3c7d9c954a146b5d2b2c6c1bad32d5dfd86ec420ec30ac040a7a38e7974dbda9. 13 Dateien bei Eingang gegen integration/e1-originale.sha256 geprüft.
- HW-ARV-01 Plan 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6 aus 0.8.15
- region.json unverändert 4e05a2420082dbc351c145578f82e1855dcbfa7f8d113890527bdb1cdc25593a
- Die Dateiliste a08_dateien.sha256 erfasst alle Änderungen außer sich selbst. Keine Löschwünsche, keine Pflichtkopplungen, keine Cachedateien. Eigenes prozedurales Material für HEIMWEG, zur Nutzung und Bearbeitung im Projekt. Flächen offline mit GEOS zugeschnitten. Keine zusätzliche Laufzeitbibliothek.

## Aufbau
Das Modul ergänzt game/arvenna/a08/bau/ der privaten Basis. Ursprung [35840,256] einmal außen anwenden. region.tscn bleibt neutral und lädt bei leerem Wurzelknoten alle 1551 Zellen genau einmal. Für Ausschnitte Zellen vor Eintritt in den Baum über grid und file anhängen wie in _attach_cells. Nachträgliches Anhängen an die Vollszene würde doppeln. Die vier E1-Zellen tragen ihre eigene lokale Lage. Die weiteren Szenen speichern lokale Meter im Geometriefeld. Eine Zelle enthält je eine gemeinsame Geländeform für Fahrbahn und Umgebung. Zur Laufzeit inhalt.json mitliefern.

| Abschnitt | Stand |
|---|---|
| Graustein | E1 mit Schalter, Ankunftsfläche und Hofzugang zu Edrics Regierungssitz. Den Torbogen geteilt. Pferd und Wache nach Norden versetzt. Kanzleieingang 3 m frei bei 4 m Pflaster. |
| Reiterhof | Garnison, Platz für Pferdewechsel, Remise und Übergabe bei [-1392,-631]. Bestehende Außenstelle Grauwölfe und Ährensiegel. Die Handelsstraße verlässt den Hof zuerst nach Osten. |
| Ostwerft | Küstenlager, Lotsenhaus und grober Kai bis zum Küstensaum. Keine Seefläche, Schifffahrt oder grenzüberschreitenden Bauwerke. |
| a08_road_01 bis 04 | Zuordnung unter a08_network. Vier 6-m-Verbindungen sowie örtliche Zugänge. Alle drei Nähte lokal angebunden. Kein freigegebener Durchgang. |
| Gelände | Gesamtes Polygon mit Höhenzügen, Waldsaum als ausblendbare Kulisse und Uferabfall. Offene Arbeitsbereiche. Geschlossene Baukörper ohne Innenausbau. Keine weiteren künstlichen Durchgangssperren oder Gegner. |

## Messungen
Profile.csv übernimmt alle 243 Sollpositionen aus Auftraege/A08/Profile.csv unverändert. Die ältere integration/e2-profile.csv hat keine A08-Zeilen. Gemessen in Godot an der lokalen X/Z-Position durch senkrechte Physikstrahlen. Bei Fehlstellen an Dreieckskanten mit anderer Strahllänge am selben X/Z nachgeprüft. Alle 243 Treffer innerhalb 1 mm. Belag nach Trasse, Wasser nach Uferlage, keine Wettersimulation. 6 m breite Straße, mindestens 3 m freie Schulter beidseits, letzte 24 m eben. Alle Gegenseiten offen.

| Naht | Welt X/Z | Normale | Y | Koordination |
|---|---|---|---|---|
| P06 | 30536.0622 / 2048 | −1 / 0 | 14 | A07 |
| P13 | 33152 / −4668.2059 | 0 / −1 | 29 | A04 |
| P17 | 35328 / 4462.9917 | 0 / +1 | 15 | A08 über Sakura an A12 |

Rand.csv umfasst alle 27 Polygonkanten in Reihenfolge der region.json, ab Index 0. lateral_m misst ab der lexikografisch kleineren Ecke, depth_m nach innen. Raster 4 m bis 32 m mit Endpunkt. Die Kanten 21 Nord, 22 West und 23 Süd haben 67.131 Treffer ohne Lücke. Für A12 den gemeinsamen Teil der Südkante ab Welt-X 30648.2969 mit Sakura abgleichen. Die 96.948 Randpositionen enthalten 1.589 leere Höhen ausschließlich an Küstenkanten (davon 1.542 direkt bei Tiefe null, 47 bei einwärts versetzten Eckprofilen). Kein Ersatzwert. Küstenabschluss, Boden an der Polygonkante und Profilabgleich sind offen.

## Wiederholung in Godot 4.8 Standard unter Linux
Mit getrenntem Testprofil aus dem Projektordner starten. F6 auf bau/test.tscn. 1 Graustein, 2 Reiterhof, 3 Werft, 4 Nordstraße sind reine Testpositionen. WASD und Maus, Esc/M, E am Schalter. N Nacht, R Regen, L reduzierte Details, H Siegelprobe.

```sh
godot --headless --fixed-fps 60 --path game res://arvenna/a08/bau/test.tscn -- --a08_check --a08_profile
```

Profilwiederholung schreibt nur Mess-CSV ins isolierte user://. Testprotokoll a08_pruefung.txt. Godot 4.8.stable.official.6b1d9928d, headless, isolierter A08-Projektausschnitt. Kein Kampagnenstart.

1. 5.460 Mesh- und Kollisionsgrenzen geprüft. Null Überstand über 1 mm. E1-Befund 20 bis 3,6 m. Sichtprüfung im Fenster offen.
2. P13 ab 0,6 m nach innen über Reiterhof und Grausteiner Tor zum Kanzleischalter. Zurück zum Hof, durch die Remise und weiter über Ostwerft bis etwa 1,1 m vor den Küstenendpunkt. Zurück nach P13. P17 und P06 jeweils bis 0,6 m vor die Naht und zurück, Königshof und Lagerzugang hin und zurück. 98.051 Kapselschritte mit move_and_collide, maximal 0,75 m horizontal, 11,5 cm Hub und Absetzprüfung. 375 Rasterzuordnungen einschließlich Start. Maximal gemessene Neigung der Kontaktfläche rund 3,001 Grad. Kein durchgehender Echtzeitlauf. Zusätzlich kein flächiger Schnitt der freien Wegbreiten mit den 35 Blockrechtecken.
3. Vier E1-Zellen und je eine Zelle an allen drei Nähten einzeln entfernt. Bodenprobe verschwindet und trifft nach Neuinstanzierung wieder auf derselben Höhe. 35 Hindernisse per Vertikalstrahl geprüft. Dies ist eine Stichprobe des Entladens. Der Langlauf verwendet die Vollszene.
4. Ankunftsfläche bis Schalter und zurück mit move_and_slide bei 5 m/s in vier Zuständen (Tag, Nacht, Regen an, reduzierte Details). Beleuchtung, Partikel und Bildrate sind headless nicht beurteilt. Das alte Bild a08_blick.png bleibt E1-Softwareprojektion.

## Offene Übergabe an 01
a08_use prüft Nähe. Ohne a08_once-Callback nur Rohtext. Vorschlag für 01 ist eine atomare Prüfung und Buchung je Spielstand, Ereignis a08_brief und ggf. Auftragsinstanz. accepted und already bestätigen denselben Vorgang. Ablehnung lässt den Vorgang wiederholbar. Der lokale Merker dient nur der Anzeige. Die Testattrappe merkt sich einen Schlüssel über Mehrfachaufrufe und eine neue Regionsinstanz hinweg. Kein echter Save, keine Post, keine Belohnung. Zentrale Zeit, Wetter, Sprache, Karten und Chronik sowie alle dauerhaften Wirkungen bleiben bei 01.

Offen sind gemeinsames Streaming in beiden Richtungen, Fenster und Leistung, native Windows-Tests, Wagen, Wetterwechsel, Speichern und Wiederladen mit Profilkopie, Küstenprüfung und Abnahme mit A04/A07/A12. Keine Torfreigabe. Landesakten, Herrscherwechsel, Einrichtung, Figuren und Feinschliff erst nach individueller E3-Freigabe.
