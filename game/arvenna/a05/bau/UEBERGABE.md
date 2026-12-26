# A05 · Aurecanto · Außenwege
HEIMWEG-ARVENNA-E2-2612 · Rohbau für Sakura und 01 · privat

**Erste gemeinsame Probe mit A09 an P14.** Die Zufahrt beginnt an der gesperrten Südseite und führt über Porto Salice und Cindaro bis Welt (1664 / 4462,9917) auf Y 8. Alle Ergebnisse beziehen sich auf die eigene Seite. Die Freigabe der Tore und der Detailarbeit liegt bei 01.

![Draufsicht als Projektion aus den Zellflächen mit hervorgehobenen Wegen](a05_e2_uebersicht.png)

Die Übersicht ist eine berechnete Projektion der Zellgeometrie mit beschriftetem Wegenetz. Die Linienbreite ist zur Orientierung vergrößert. Die Karte dient der Prüfung. Es gibt keine neue Spielkarte. Das frühere E1-Bild bleibt unverändert.

## Herkunft
SHA-256 der geprüften Quellen
- Privates Heimweg-0.8.16-E1-Godot.zip · 52.058.294 Byte · CRC OK · a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- HEIMWEG-Sakura-Arvenna-E2-2612.zip · 98.268 Byte · CRC und interne Prüfliste OK · 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- A05-Einzelauftrag, 00-Sakura und A05/Profile.csv aus dem Freigabepaket eingearbeitet. Lückenliste entspricht Pruefung/E1-Lueckenliste.md · f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a
- E1-Modul · eb8be19e09d7ab7227b3d70222946dbb88905660f0944040f4ee7022161e04e3 · alle 18 E1-Dateien in 0.8.16 vor Beginn bytegleich
- HW-ARV-01 aus 0.8.15 · Plan 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- Originale BAUREGELN.md · e0849be5e612d3c38abf3751c3120dcb9965a9458c31163863231a9cacc53bda
- region.json · 77cbd9643d973eff0e4d20aa5fa8c1b621e82352ed2b12f90e1c3eb9f10c0d71 · unverändert
- Bestandskanten.json entspricht integration/a05-kanten-0816.json · b7cb37533f1e239092fb8b89c48b4be053403432438046411848753b409cef8a

## Lieferumfang und Zellbetrieb
Delta zum integrierten E1-Stand. SHA256SUMS.txt listet alle gelieferten Dateien außer der Prüfliste selbst mit Pfaden ab Paketwurzel. Keine Löschwünsche. Nur unter game/arvenna/a05/bau/ ergänzen. Profile.csv und Rand.csv sind Prüfunterlagen für 01. Beim Editorimport von der automatischen Übersetzungsverarbeitung ausnehmen. Die Tests lesen die Rohdateien.

region.tscn hat Ursprung Null. 1498 verschiedene Indizes mit je einer Zellinstanz. Entweder die Region direkt öffnen oder inhalt.json einzeln laden. Geometrie in lokalen A05-Metern, die Region liegt bei Welt 0/0. Keine zusätzliche Rasterverschiebung. E1-Körper am Raster in 80 Kollisionsprismen zerlegt. Vorher bis 10 m Überstand, jetzt 0 m in der Prüfung aller Boxecken, Prismen und Terrainpunkte. Keine geprüfte Ecke im Inneren des Schutzquadrats. Die neun ursprünglichen Zellen sind in a05_coupled_e1 separat benannt. Ihre sichtbaren E1-Modelle behalten die alten IDs und können die Zellkante überschreiten. Für ihre Darstellung als Gruppe laden. Die Physik ist am Raster geteilt. Der Regionalcontroller hängt Nela in die Strandzelle ein. 01 muss beim Einzelbetrieb die Bindung bei Rückkehr herstellen.

Die neuen Flächen sind eigene, grobe Dreiecksnetze mit 128-m-Grundraster und feineren Straßenkanten. Felsiges Hochland, Wiesen, Waldstreifen, Sand und flache Hafenbecken sind Entwürfe. Wasserflächen auf Y 0 sind lokale flache Probekollisionen. Wasserverhalten, Schiffsrouten, Erosion und finale Böschungen bleiben offen. Keine neue Brücke oder Spielebene.

## Straßen, Orte und Sperren
- 03 führt ab (240 / 1056) über den Gespannhof (384 / 2176) und den Hafenhof (768 / 3840) an P14. In Porto Salice sind Fläche und seitliche Stangen für das Abstellen angelegt. Cindaro erhält Blick und Weg zum Wasser.
- 02 führt ab (1056 / −147) über das Wegehaus (5632 / 128) nach P04. 05 zweigt getrennt nach P20 ab. Die offene Außenstelle hat ein Zeichen und einen Übergabepunkt (5650 / 143). Nur ein Hinweis auf Mira. Nela und Außenstelle vergeben keine Karte, Post oder sonstige Werte.
- 01 verbindet den gesperrten Nordanlauf (18 / −1056) über (2048 / −2432) mit P10. Die Liste ist aus der Stadt hinaus orientiert. 06 und 07 verbinden Nordknoten, Wegehaus, Ostweg und Porto Salice.
- 04 bleibt der gesonderte Westweg zum Stadtstrand. 08 führt über die Öffnung in der alten Ufersperre an die Küstenlinie. 09 und 10 führen von den Höfen ans Wasser. Größte rechnerische Längsneigung laut Wegpunkten rund 3,74 % an 09. Keine Aussage zur Wagentauglichkeit.
- Bestand West (−1024 / −220) hat Y 85,3687 gegen A05 Y 0,14. Differenz 85,2287 m. Die Altseite bei X −992 hat Y 66,7911. Sperre a05_5_1_11 bleibt an Ort und Stelle. Süd (240 / 1024) hat Y 76,6969, innen bei Z 992 nur 42,7876. Zum vorläufigen Südweg auf Y 8 fehlen 68,6969 m Höhe. Nord hat Y 97,4671 und Ost Y 62,2961. Die letzten 32 m vor Süd, Nord und Ost bleiben für 01 zurückgestellt. Sperren vor den drei Anschlüssen. Keine Trasse durch die Altstadt. 01 muss Höhe, sichere Anstiege, seitliche Umgehung und Rückfahrt vor dem Öffnen klären.

## Profile
Profile.csv verwendet die 324 Sollpositionen des A05-Auftrags. Die drei Tore der älteren Integration sind darin enthalten. Horizontale Fahrbahn 6 m plus je 3 m hindernisfreie Seite. Die letzten 24 m verlaufen auf Soll-Y in Planrichtung. Die Geraden beginnen schon 64 m vor den Toren. Offene Nachbarseiten sind gekennzeichnet.

|Tor|Partner|Welt X / Z|Y|A05-Normale X / Z|Treffer|
|---|---|---|---|---|---|
|P14|A09|1664 / 4462,9917|8|0 / 1|81 von 81|
|P04|A06|9730,7778 / 128|16|1 / 0|81 von 81|
|P20|A09|7552 / 4462,9917|14|0 / 1|81 von 81|
|P10|A01|2048 / −4298,0617|13|0 / −1|77 von 81|

P10 verlangt eine Abstimmung durch A01. Die schräge Polygonkante schneidet die waagerechte Vorlage. Auf Tiefe 0 liegen X 2032, 2036, 2040 und 2044 außerhalb. Dort stehen keine Ersatzwerte. Alle 320 Treffer liegen auf Zielhöhe. Für die letzten 24 m zusätzlich 1246 vertikale Strahlen im 1-m-Raster einschließlich ±6 m, zwei außerhalb A05 ausgelassen.

Rand.csv enthält alle 24 Kanten nach nullbasiertem Index der region.json. Jeweils Start an der lexikografisch kleineren Ecke, alle 4 m plus Endpunkt, Tiefe 0 bis 32 m entlang der inneren Kantennormalen. 86.309 Treffer aus 87.984 Strahlen. 1663 Fehlstellen direkt auf Außenlinien, 12 im geschützten Altbestand. Fehlende Werte bleiben leer. Strahlen auf exakten Dreieckskanten liefern teils keinen Treffer. Vor der Freigabe offene Linien mit den Partnern abgleichen. Wasserangaben beziehen sich auf die gebauten lokalen Flächen.

## Test und Wiederholung
Linux x86_64, Godot 4.8.stable.official.6b1d9928d, headless, isoliertes Profil. Für lokale Tests den A05-Ordner der integrierten Basis mit dem Delta und der isolierten project.godot des Arbeitsmodells verwenden. Im Ordner game ausführen. A05_WORK muss ein neues leeres Verzeichnis außerhalb des Projekts sein.

```sh
export A05_WORK="$(mktemp -d)"
export HOME="$A05_WORK"
export XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
godot --headless --fixed-fps 60 --path . --script res://arvenna/a05/bau/a05_probe.gd -- --border
godot --headless --max-fps 10000 --fixed-fps 60 --path . res://arvenna/a05/bau/test.tscn -- --a05-check
godot --path . res://arvenna/a05/bau/test.tscn
```

Die ersten beiden Aufrufe sind die automatisierten Proben. Rohprotokolle in a05_pruefung.txt. Die dritte Zeile dient der offenen Fensterprüfung. WASD, Maus, Umschalt, E. Pos1 und Ende springen zu Westweg und Strand. 1 Süd, 2 Porto Salice, 3 Cindaro, 4 Wegehaus, 5 P14, 6 P04, 7 P20, 8 P10. N schaltet Nacht, R Regen und L reduzierte Details.

Die Kapsel mit Radius 0,34 m und Höhe 1,70 m folgt den neun Strecken mit Höhendaten beidseitig per move_and_slide bis 2 m vor den Enden. Beschleunigte Schritte bis 0,48 m. Die Westprobe läuft gesondert durch test.tscn mit 32.059 Schritten, zwei Nela-Gesprächen, Tag und Rückweg bei Nacht, Regen und niedrigen Details. Das prüft Schaltzustände und Physik. Separat geprüft sind die vier stadtseitigen Sperren, Tisch und seitliche Wassersperre. Entladeprobe mit Bodenstrahl vor und nach Entfernung sowie nach Wiederladen und Körperzählung. Zusätzlich P04 über X 9728 vor und nach dem Neuladen der zurückliegenden Zelle.

Offen bleiben GL-Fenster, visuelle Wetterwirkung, Leistung, manuelle Steuerung, Windows, echter Kampagnenloader, Nachbarseiten, Wagen, Speichern und Laden, Altprofile und Wohnungsprüfung. Bei P14 zuerst mit A09 Belag, Wasser und Übergang prüfen. Danach P04 mit A06 und P20 gesondert mit A09. Keine Übergangsfreigabe, keine Detailfreigabe, keine Veröffentlichung.
