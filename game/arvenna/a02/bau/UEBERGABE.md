# A02 · Kesselbrück | HEIMWEG-ARVENNA-E2-2612

Privater Rohbau für Sakura und 01. Alle drei Orte, drei Vertragsstraßen und der Wartungssteig sind lokal erreichbar. Keine Torfreigabe. Keine Änderung von Kampagne, anderen Gebieten, Speicherständen oder gemeinsamem Loader. Das endgültige Baufreigabepaket wurde berücksichtigt. E3 wartet auf die persönliche Rückmeldung von 01.

## Entscheidung für 01

Die Ortsprobe in `ort_e1.gd` erwartet bereits vor dem Eintritt in den Szenenbaum jede Zelle genau einmal als direktes Kind. Deshalb enthält `region.tscn` alle 1.515 Zellen. Wurzel und Zellwurzeln sind neutral. Die Liste `cells` in `inhalt.json` benutzt die Kombination `grid` und `file` von 0.8.16.

Für den Zellbetrieb bitte ausschließlich den leeren `a02_stream.tscn` oder einen leeren Node3D an `_attach_cells` übergeben. Der unveränderte Aufruf von `mount` mit Komplettszene und zusätzlichen Zellen würde Flächen verdoppeln. Keine gleichzeitige Nutzung beider Betriebsarten. Die Vorschau bleibt ohne `gate_ready` auf dem bisherigen Ersatzmodell. Keine Löschwünsche, keine zwangsweise gekoppelten Zellen. Nachbarzellen vor Überfahrt vorladen.

**Koordinaten.** Die frühere Selbstverschiebung in `_ready` entfällt. Nur das Geometriekind `a02_child/a02_hof` trägt (−128, 0, 0). Die Zelle selbst liegt bei (0, 0, 0). Alle übrigen Meshpunkte sind direkt gebietslokal. Der Atlas addiert (10752, −9216) genau einmal zur lokalen X/Z-Position. Beim Ortsbesuch gibt es keine Welttranslation. Im Torbetrieb verwendet 01 die lokale Torposition für die Drehung und Verschiebung. Rasterindex = floor(Weltkoordinate / 256). Beispiel Brückenmitte lokal (−128, 56), weltweit (10624, −9160), Zelle (41, −36). Die E1-Ortsprobe beginnt unverändert bei (−162, 48,08, 56).

## Lokaler Stand

| Abschnitt | Ergebnis |
| --- | --- |
| Kesselbrück | E1-Kessel, gestufte Bögen, Wasserfall, Lastenaufzug, Maurerhalle und zwei offene Durchfahrten. Deck Y 48, Steg Y 40. Die Brüstungen am Stadtrand lassen die Trasse frei. |
| Steinlager | Bauhof am Anker (−2816, 1024) auf Y 36 mit Wendeplatz, Hallen, Material, Hammer und Brief. Übergabepunkt (−2814, 1018) sechs Meter nördlich der E1-Vormerkung, außerhalb der Fahrbahn. Außendienst der vorhandenen Gilde. Nur Hinweistext. |
| Fallsteg | Platz auf Y 136 bei (896, −2816), Klippen, Wasserfall, Becken und Schuppen. Abzweig (896, −2688) über (800, −2688) und (800, −2816) bis (856, −2816) auf Y 146. |
| Gelände | 1.514 Geländezellen und eine Kesselzelle. 117.606 Geländedreiecke mit identischer Physik, groben Felsstufen, Waldgruppen und Wasserflächen. Grundriss einschließlich Kesselkachel rund 94,99 km². Küstenumriss beschnitten, See bei 01. |
| Straßen | 6 m breite Fahrbahnen mit gemeinsamen Abschnitten. Die Höhen werden auf den letzten Metern vor Abzweigungen abgeflacht. Wartungssteig 2,4 m breit. Alle Wegpunkte stehen in `inhalt.json`. |

Die Gebäudekörper sind im Rohbau geschlossen. Die Halle am Brückenkopf und der Botenplatz sind zugänglich. Die optionale Stegsperre betrifft nur den unteren Weg. Die Fuß- und Wagenebenen am Kreuzungspunkt benötigen getrennte Höhenfilter. Die XZ-Projektionen in `blocks` allein reichen für die Wegsuche nicht. `a02_layers`, die 3D-Wegpunkte und die Physikkörper zeigen die Zuordnung. Der Steghinweis reagiert auf Y 40, nicht auf Y 48.

## Einstieg und Tests

Das ZIP über eine isolierte Kopie der privaten E1-Fassung entpacken. Befehle im Ordner oberhalb von game ausführen. Separates Nutzerdatenverzeichnis verwenden. In der Werkstatt öffnet F6 die gewählte test.tscn. 1 startet am Brückenkopf, 2 am Botenplatz, 3 am Wartungsabzweig. WASD und Maus bewegen die Figur, E liest, N wechselt Licht und Tageszustand, R schaltet Partikelregen, L die Detailstufe und B die untere Sperre.

```sh
godot --path game res://arvenna/a02/bau/test.tscn
godot --path game --headless --fixed-fps 60 res://arvenna/a02/bau/test.tscn -- --check
godot --path game --headless --fixed-fps 60 --script res://arvenna/a02/bau/a02_pruefung.gd -- @walk
godot --path game --headless --fixed-fps 60 --script res://arvenna/a02/bau/a02_pruefung.gd -- @wechsel
godot --path game --headless --fixed-fps 60 --script res://arvenna/a02/bau/a02_pruefung.gd -- @profile
```

Gemessen unter Linux x86_64 mit Godot 4.8.stable.official.6b1d9928d, headless. Das Projekt ist für GL Compatibility konfiguriert. Die integrierte Ortsprobe verwendet den unveränderten Code von 01 für Start, Figur, Bewegung und Lesen, mit minimalem Testkontext ohne Kampagne. Die Langstrecken laufen beschleunigt mit bis zu 0,6 m pro Physikschritt, Stege bis 0,15 m. Die Zeitmessung ist kein Leistungsnachweis.

1. Vom Steinlager ostwärts über (−1712, 1024), (−1712, 560), (−832, 560), (−832, 56) zur oberen Brücke. Dann über (448, 56), (448, −1136), (896, −1136) nach Fallsteg. Hin- und Rückweg jeweils ca. 7.553,5 m. Am Wartungsabzweig die ursprünglich zu hohe Startposition an die Fahrbahn angeglichen und die Senke vor der Aussicht entfernt.
2. P01 bis P02 je Richtung ca. 11.861 m. Kesselbrück bis P11 ca. 6.924 m. Wartungssteig ca. 280 m, untere Brücke einschließlich Rampen ca. 198 m. Jeweils beide Richtungen geprüft, ebenso der Zugang zum Botenplatz. Null Fehler. Interaktionen am Hof und am Steg sowie bei Marten geprüft.
3. Die lokale E1-Runde bei Tag, Nacht, Partikelregen und reduzierten Details prüft zusätzlich die blockierte Brüstung, den gesperrten Steg und die freie obere Straße. Keine dauerhaften Zustände. Die Langstrecken liefen bei Tag.
4. 13.051 Mesh- und Kollisionsgrenzen geprüft. Keine Überstände über 1 mm. Der alte 4-cm-Überstand der Brüstungsabschlüsse entfällt. Fünf Entlade- und Wiederladeproben einschließlich Rückkehr zum oberen Brückenkopf. Vor jedem Wiederladen blieb die Bodenabfrage leer. Separates lokales 3×3-Fenster auf der ersten Strecke hin und zurück mit 183 geladenen, 174 entladenen und neun aktiven Zellen. Dieser Versuch simuliert die Zellwahl, er schaltet den gemeinsamen Loader nicht frei.
5. 34.536 Strahlen auf der Mitte und beidseits 5 cm innerhalb der Wegkanten, Abstand höchstens 2 m. Maximale gemessene Längssteigungen 2,94 %, 3,19 %, 2,85 % und 12,51 % am Wartungssteig, aufgerundet. 975 weitere Strahlen auf dem letzten 24-m-Abschnitt einschließlich ±6 m quer. Kein Sollhöhenfehler über 5 mm.

## Profile und offene Anschlüsse

| Tor | Koordination | Welt X/Z | Normale X/Z | Y | A02 |
| --- | --- | --- | --- | --- | --- |
| P01 | A01 | 5477,2386 / −8192 | −1 / 0 | 32 | 81/81 |
| P02 | A02 mit A03 | 15785,6016 / −8576 | 1 / 0 | 52 | 81/81 |
| P11 | A02 mit A06 | 13056 / −4668,2059 | 0 / 1 | 38 | 81/81 |

`messung/Profile.csv` übernimmt die 243 Sollpositionen des endgültigen Einzelauftrags. Die Messungen stammen von der lokalen Kollisionsoberfläche. Alle drei Straßen verlaufen am Tor gerade und waagerecht. Die letzte Gerade ist jeweils mindestens 24 m lang. Neben den 6 m Schotter sind je 3 m frei.

`messung/a02_rand.csv` ergänzt alle 28 Polygonkanten in der Reihenfolge der gesperrten Datei, nullbasiert. Kante 24 ist West, 25 Süd, 26 Ost. Die übrigen Kanten verlaufen an der Küste. Start ist jeweils der lexikografisch kleinere Weltpunkt. Der Endpunkt ist zusätzlich enthalten. Tiefe 0 bis 32 m in 4-m-Schritten nach innen. Die Südseite enthält auch den Abschnitt westlich des gemeinsamen A06-Rands. Für die Paarabnahme mit A06 den gemeinsamen Teil ab Welt-X 9730,7778 gesondert abgleichen.

89.523 Proben, davon 88.058 direkte Treffer. Bei 1.465 Leerstellen bleibt measured_y leer. 1.441 Kontrollstrahlen 2 cm weiter innen trafen Boden, getrennt in control_2cm_inward_y. Darunter sind zwei Stellen an der Südkante bei Welt-X 10621,2386 und 11561,2386. Die 24 verbleibenden Proben liegen nach Polygonprüfung außerhalb des Gebiets an schrägen Ecken. Dort wurde kein fremdes Gelände ergänzt. Die exakten Randtreffer und die Geländeprofile mit den Nachbarn bleiben über Sakura abzugleichen. Die Kennzeichnungen für Belag und Wasser beziehen sich auf den Rohbau.

**Offen für 01** sind die beidseitige Abnahme aller drei Übergänge mit Figur und Wagen, Bildschirmprüfung beim Entladen, Fensterbetrieb, Leistung, native Windows-/RTX-Prüfung, Wetterwechsel der Kampagne, Speichern, Neuladen, Rückfahrt und Altprofil. Die Geländeformen abseits der geprüften Wege sind grob und nicht vollständig abgelaufen. Keine Detailfreigabe beantragt für zentrale Systeme. Höhenkarten und ergründete Sperrhinweise erst nach E3-Freigabe.

## Dateien und Herkunft

`messung/DATEIEN.sha256` listet jede gelieferte Datei außer der Liste selbst mit SHA-256 ab ZIP-Wurzel. Die Protokolle liegen im selben Ordner. `a02_wege.svg` ist eine schematische Projektion der lokalen Wegdaten. Kein Bildschirmfoto. Das Bild im unveränderten E1-Bestand zeigt den alten Stand. Die vorhandene Testszene nutzt das aktualisierte Testskript. E1-UIDs bleiben erhalten. Alle Ergänzungen bestehen aus eigenen Formen, Daten und Texten für HEIMWEG.

| Quelle | SHA-256 |
| --- | --- |
| E2-Freigabepaket, 98.268 Bytes, CRC und interne Liste geprüft | 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268 |
| 0.8.16 E1, 52.058.294 Bytes, CRC geprüft | a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953 |
| E1-Lückenliste | f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a |
| A02 E1, alle neun Dateien vor Beginn bytegleich | bdab2601e6a318e9746bb48188a8dc493e066d92f6398fd57f5d73080b1de54a |
| HW-ARV-01 | 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6 |
| A02 region.json unverändert | ebcd5139eee2fe1cea6d88304e4635e2801b7c02f460e2c83e7abad98669ff7c |
| Ursprüngliche Werkstatt A02 mit BAUREGELN.md | f6f3ef1130d04ba4969e66c625abd78c42bed9c33465d8573e0ea409a1419f90 |

### Zusatzprofil für A06

`messung/a02_a06.csv` startet am gemeinsamen Südabschnitt bei X 9730,7778 und endet bei 15785,6016. Der Ursprung des 4-m-Rasters unterscheidet sich hier von dem der ganzen A02-Südkante. Von 13.635 Proben liefern zwei bei Tiefe null keinen exakten Treffer (Welt-X 11554,7778 und 11558,7778). Beide haben 2 cm weiter innen einen Kontrollwert. Erneut messen mit demselben Prüfbefehl und dem Parameter `@paar`. Die Rohdaten unter messung sind durch .gdignore vom automatischen Import ausgenommen. Die Prüfroutinen schreiben ausschließlich ins getrennte Testprofil.
