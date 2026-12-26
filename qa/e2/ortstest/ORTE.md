# E2 · Ortsprüfung der Hauptentwicklung

**Basis** · 0.8.16 E1 mit allen zwölf E2-Deltas aus dem Sammelarchiv mit SHA-256 `144b6b4b75ef73ada82e42d592f948c4e5dc40c0d88243b46c0f479fbfa3bb8c`. Godot 4.8 Standard, Linux, ohne Grafikfenster. Messwerte in `orte.json`.

**Ergebnis.** Alle 18.433 registrierten Zellpfade existieren. 45 von 45 neuen bzw. überarbeiteten Orten hatten dieselbe Kennung und X/Z-Lage wie der jeweilige Vertrag. Der 46. Eintrag ist die geschützte Altstadt von Aurecanto. Je Ort wurden nur die Zellen im Umkreis des 32 × 32 m großen Prüffelds geladen, die neun Strandzellen in A05 als Gruppe. Nach vollständigem Entladen war der zentrale Strahl frei. Nach erneutem Laden stimmten die Ergebnisse an allen 45 Orten wieder überein.

Die exakten Ortsanker trafen jeweils eine Kollisionsfläche. 2.183 von 2.205 senkrechten Stichproben lieferten einen Treffer. Untersucht wurden je Achse −8, −4, −0,25, 0, 0,25, 4 und 8 m relativ zum Ortsanker. Ein Treffer kann auch ein Dach sein. Das ist keine Abnahme jedes Weges, der Gebäudenavigation oder einer Gebietsgrenze.

## Vor einer Freigabe korrigieren

**A02 · Kesselbrück.** Der Marker (−128 / 0) liegt unmittelbar an der Kante des Kessels. 21 von 49 Strahlen trafen keine Fläche. Bei X −128 und lokalem Z 1 bis 10 traf auch die Nachmessung in 1-m-Schritten keine Fläche. Die Spielfigur kann direkt von der Nordseite in den Wasserfall laufen. Eine Kapsel mit Radius 0,33 und Höhe 1,80 m läuft ab (−128, 48,65, −5) mit 4 m/s in Richtung +Z bei Schwerkraft 22 m/s². Nach Bodenkontakt verliert sie bei Z 0,249 m den Halt. Der Test bricht nach dem Sturz auf Y 34,84 m bei Z 4,57 m ab. Die Prüfung umfasst beide angrenzenden Zellen.

A02 sichert in `a02_bau.gd` den zugänglichen Kesselrand sichtbar und physisch und prüft den seitlichen Zugang. 01 wählt einen sicheren Einstieg am Brückenkopf und bietet den Vertragsanker nicht als Spawnposition an. Die Vertragskoordinaten bleiben erhalten. Am tatsächlichen Brückenkreuz (−128 / 56) wurden die Ebenen Y 48 und Y 40 einzeln nachgewiesen und mit einer Kapsel je etwa 9 m durchquert. Beide müssen nach der Korrektur frei bleiben.

## Einschätzung für die Detailarbeit

Diese Tabelle bewertet die lokalen Ortsproben. Die Entscheidung über einzelne E3-Bereiche und alle Tore trifft 01 zusätzlich anhand der gemeinsamen Tests. Die nachfolgenden Risikohinweise zu Randmessungen stammen aus den jeweiligen Übergaben.

| Gebiet | Treffer | Empfehlung und nächste Probe |
|---|---:|---|
| A01 | 196/196 | Innenorte für Details geeignet. Nur der alten Bucht einmal den Versatz (−3884 / −896) geben. P01/P10 mit 01 gegenprüfen. |
| A02 | 126/147 | Vor Details Kesselrand wie oben sichern. |
| A03 | 147/147 | Innenorte geeignet. Pult im Wehrort und Nordwacht als getrennte Punkte erhalten. Randmessungen mit Ersatzwerten gesondert markieren. |
| A04 | 196/196 | Waldwegkorrektur bestätigt. Abschnitt 2 in beiden Richtungen je 0 von 61 Strahlen bei Y 37 blockiert. Je 0 Überlappungen der 6 m breiten Box zwischen Y 36,1 und 39,9. Innenorte geeignet. Außerhalb des Polygons liegende Randproben nicht als Gelände werten. |
| A05 | 196/196 | Strand, Porto Salice, Cindaro und Wegehaus für Details geeignet. West bei X −1025,1, Ost X 1056,5, Süd Z 1056,5 und Nord Z −1056,5 bleiben gesperrt. 01 plant die Höhenanschlüsse separat. |
| A06 | 147/147 | Innenorte geeignet. Die Ortsmitte von Kleehagen trifft Y 23,99. Wohnungsprobe und Besitz gesondert prüfen. |
| A07 | 196/196 | Innenorte geeignet. Ersatzstrahlen an P05, P12 und P18 separat ausweisen. |
| A08 | 147/147 | Innenorte geeignet. E3-Schalterfunktion an 01 binden und offene Küstenmessungen getrennt behandeln. |
| A09 | 244/245 | Innenorte geeignet. In Nacreva (−3583,75 / −1536) fällt ein exakter Strahl aus. Alle vier Kontrollen 1 cm daneben treffen. Die Kapsel überquerte die Stelle in beiden Richtungen ohne Blockade auf Y 8. 01 muss bei Einzelstrahlausfällen mit einem Körpertest prüfen. Keinen Ersatzwert als exakten Treffer eintragen. |
| A10 | 196/196 | Innenorte geeignet. Teich bleibt laut Übergabe optischer Rohbau. Ufersicherung vor Interaktionen prüfen. |
| A11 | 196/196 | Innenorte geeignet. Am Leuchtfeuer Y 9 und Südkai Y 1. Stützen und Treppenzugänge separat prüfen. |
| A12 | 196/196 | Innenorte geeignet. Vom Start (−1280, 9, 5776) blockiert die Kapsel bei Z 5778,17 am vorgesehenen verschütteten Durchgang. Sperre bewahren. |

## Anschluss und Wiederholung

A05 benötigt für Nela einen leeren Elternknoten, dem vor dem Einhängen alle neun Zellen aus `a05_coupled_e1` und das Skript `a05_region.gd` zugewiesen werden. Anschließend die Uhrzeit über `a05_hour` setzen. Bei 9, 20 und erneut 9 Uhr erschien nach dem Wiederladen jeweils genau eine Nela, tags bei (−1954 / −1406), abends bei (−1978 / −1414). Das Gespräch war am richtigen Ort möglich und wurde aus der Ferne abgewiesen. Dieser Nachweis gilt für den beschriebenen Prüfaufbau.

Mit Linux, Godot 4.8, Python 3 und der integrierten E2-Kopie ausführen.

```bash
bash orte.sh /pfad/zur/E2/game > wiederholung.json
```

Der Test nutzt ein temporäres Projekt mit Verweis auf den vorhandenen Ordner `arvenna` und isolierte Nutzerdaten. Er prüft die eingelesenen Ortsdaten, Wiederholbarkeit und Sperren. Ein erfolgreicher Programmlauf kann den dokumentierten Gefahrenbefund enthalten. Der Wert `a02.gravity` ist für die erneute Sichtung bestimmt. Physische Abnahme erfordert einen sicheren Halt am Rand oder eine tragende begehbare Alternative.
