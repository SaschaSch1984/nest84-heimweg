# Heimweg 0.8.16 · Prüfbericht Arvenna E2

**26. Dezember 2026 · privat · Hauptentwicklung 01.** Für lokale Detailarbeiten sind elf Gebiete freigegeben. A02 muss den Kesselrand sichern. Alle Übergänge bleiben im Spiel auf den Testbetrieb begrenzt. Es wurde kein `gate_ready` gesetzt. Kapitel, Altstadt, Gebietskontrakte, Titelversion und Veröffentlichungen bleiben erhalten.

## Inhalt und Laufzeit

Alle zwölf Modularchive der Sammelübergabe mit SHA-256 `144b6b4b75ef73ada82e42d592f948c4e5dc40c0d88243b46c0f479fbfa3bb8c` wurden genau einmal über den privaten E1-Stand gelegt. Alle 20.172 Originaldateien sind bytegleich. Die Prüfung umfasst CRC, SHA, Pfade, Modulgrenzen, registrierte Dateien, Skript-UIDs und die zwölf Prüfsummen von region.json. Die CSV-Nachweise tragen eigene Importdateien mit keep. Es entstanden keine Godot-Übersetzungsdateien daraus. Die Mess-CSV liegen im Quellpaket. Für den Export bleiben die Szenen im Textformat, da die gleichzeitige Konvertierung aller Zellen hier die Speichergrenze erreichte.

Der Lader in `game/wege_e2` führt die Wegeprobe fort. Er sucht im globalen 256-m-Raster, rundet negative Koordinaten ab, benutzt 137 m Suchradius und bis zu 190 m Vorausschau. Er hält bereits betretene Zellen bis 245 m, begrenzt auf 32 Wurzeln und fünf parallele Ressourcenanfragen. Das Zeitbudget von 1,8 ms je Schritt ist weich. Es wird jeweils höchstens ein Teil eingebunden. Erst nach den Physikschritten wird dessen Boden freigegeben. Der gemeinsame Container bleibt neutral. Der Lader setzt den Gebietsoffset einmal und erhält die lokalen Zellpositionen. Für die E1-Bucht kommt ihr eigener lokaler Versatz hinzu. Neun gekoppelte A05-Zellen werden zusammen angefordert. Die Nela-Steuerung sitzt einmal auf der Strandgruppe. Reale E2-Zellen und E2-Vollregion laufen nie gleichzeitig. Die bisherige Ortsauswahl lädt separat aus `game/stand_e1`.

Die beiden PCK-Dateien sind bytegleich, SHA-256 `46349667a8a30f2fe520ee295212c8ad32c16bcaa14be2bcd31b5ce681012866`. Alle 18.433 registrierten Szenen wurden pro Export einzeln geladen, unter dem Gebietsoffset in den Szenenbaum eingehängt und wieder freigegeben. 6.152 davon besitzen eigene lokale Versätze. Eine Vorprobe hatte diese irrtümlich als Fehler bewertet und die Szenen vor dem Eintritt in den Baum freigegeben. Erst der Test mit vollständigem Eintritt prüft auch die Initialisierung. Keine Transformationsfehler oder offenen Physikkörper in diesem Test. Wie viele Flächen pro Zelle erreichbar sind, ergibt sich daraus nicht.

## Gemeinsame Grenzen

Die Quelldaten enthalten 1.602 von 1.620 paarweise numerischen Profilwerten. Die Physikprüfung ist eine eigene Messung. Je Seite wurden 81 Einzelstrahlen im 4-m-Raster auf die eigene Kollisionsschicht gerichtet. Insgesamt trafen 3.164 von 3.240 direkt. Mit beiden Seiten treffen an jeder Naht alle neun exakten Grenzpunkte von −16 bis +16 m. Die Messreihe steht in `Grenzen.json`. Darin ist `edge` das Neunerraster und `edge_hit` das feinere Raster von −6 bis +6 m.

| Übergang | Seite A | Seite B | Gemeinsame Grenze |
|---|---:|---:|---|
| P14 A05 / A09 | 81 | 81 | 9/9 bei Y 8 |
| P04 A05 / A06 | 81 | 72 | 9/9 bei Y 16 |
| P20 A05 / A09 | 81 | 81 | 9/9 bei Y 14 |
| P01 A01 / A02 | 72 | 81 | 9/9 bei Y 32 |
| P10 A01 / A05 | 76 | 77 | 9/9 bei Y 13 |

Für jedes Paar wurden längs von −24 bis +24 und quer von −6 bis +6 m Bodenstrahlen im Meterabstand geprüft. Alle 12.740 trafen. Die Fahrbahn lag innerhalb 1 cm, der Seitenraum innerhalb 10 cm. Die Freiraumstichproben auf 1 × 3,8 × 1 m ergaben keine Blockaden. Der Nachweis gilt für die getesteten Punkte und Korridore. Die unterschiedlichen Beläge brauchen noch einen gestalterischen Übergang.

- 80 von 80 Querungen über 40 m mit Fußkapsel oder kinematischem Prüfwagen, beide Richtungen. Der Wagen verwendet das vorhandene Modell, Kollisionskasten 1,86 × 2,12 × 2,38 m, Deichsel und vier Bodenproben. Pferd, Federung und Langstreckenfahrt fehlen.
- 40 von 40 zusätzliche Querungen mit Schwerkraft und move_and_slide. Keine verlorenen Bodenframes nach dem Aufsetzen. 20 von 20 Prüfpositionen nach Freigabe und Neuladen der Zellen zurückgeholt.
- Beim ersten Atlastest mit kleinen Schritten blieben Fußproben an P06, P13 und P17 stehen. Nun wird die Zielposition absolut berechnet. Falls ein Strahl exakt auf einer Dreieckskante ausfällt, müssen alle vier diagonal versetzten Stützproben bei ±2,5 cm tragfähig sein und innerhalb 2 cm der Sollhöhe liegen. Die 25-cm-Fahrt brauchte an P06 je Richtung 25 und an P17 je drei dieser Stützprüfungen, keine beim Wagen. `Einzelstrahl.json` ist die frühere Diagnose. Die direkten Profilwerte wurden nie mit Ersatzwerten aufgefüllt.
- Der abschließende Atlastest bestand alle 203 Prüfungen, inklusive Kartenerwerb, Wechsel, Rückfahrt, F5/F9 und unveränderter Kampagne. Die zehn Bilder in `bilder/` stammen aus dem exportierten Spieldatenpaket im GL-Fenster. Diese 256 Prüfungen decken P14, P04 und P20 ab. Die frühere 650er-Planprobe und 246 E1-Ortsprüfungen sind separate Regressionstests.

## Spielstände und Orte

In `qa/e2/p04_async` dokumentiert E2_ZWEITLAUF.txt den zweiten Durchgang. Zwei 0.8.15-Profile wurden im Originalprojekt erzeugt und kopiert. Ein Profil besitzt Haus, Truhe und 12.345 Kupfer, das andere kein Haus und 9.999 Kupfer. Von A05 Wegehaus ging es über P04 und die Markthalle zur Wohnung in Kleehagen. Nach der kostenlosen Besichtigung am Fenster bei Y 27 und dem Speichern endete der Prozess. Ein neuer Prozess lud beide Spielstände und separat die zur Prüfsumme passende Prüfposition und ging zurück. Über beide Slots rund 44 km, 34 + 640 + 638 Prüfungen, vier Grenzquerungen. Der Lader brauchte über die erste Abdeckung hinaus 54 Warteschritte hin und null zurück. Die Simulation war beschleunigt. Besitz, Schlüssel, Geld, Fortschritt, Zeit, Kampagnenposition und sämtliche alten Dateien blieben erhalten. Ein weiterer Test übernahm zwei E1-Speicherstände isoliert. Der reguläre Spielstand speichert keinen neuen Reiseort. Die Altstadt bleibt von dieser Strecke getrennt.

Die Ortsprüfung in `qa/e2/ortstest` verglich 45 Orte nach Entladen und erneutem Laden. 2.183 von 2.205 Strahlen trafen, einschließlich möglicher Dachtreffer. 21 Ausfälle betreffen den Kesselrand von A02. Der dort reproduzierte Sturz ist vor E3 zu korrigieren. In Nacreva A09 fehlt ein einzelner Treffer, beide Kapselrichtungen waren frei. Die vier A05-Sperren und die Blockade am Ostkap bleiben bestehen. Die Nela-Tests prüften mehrfache Stundenwechsel und jeweils genau eine Instanz.

## Bildzeiten

Linux x86-64, Godot 4.8 Standard, X11, OpenGL Compatibility, Mesa llvmpipe 25.0.7 auf AMD EPYC 9V45, drei Renderthreads. 800 × 450 ohne Schatten für die beiden gesonderten Messreihen. Zeiten in ms zwischen gerenderten Bildern, einschließlich Startphase. RSS in MiB. Details und Rohdaten in `qa/e2/streammessung` und `qa/e2/figurenmessung`.

| Szene | Figuren | Lauf | Mittel | p95 | Maximum | Höchster RSS |
|---|---:|---|---:|---:|---:|---:|
| P14, 1.200 m mit Zellwechsel | 0 | kalt | 13,16 | 16,71 | 817,88 | 367,51 |
| P14, 1.200 m mit Zellwechsel | 0 | wiederholt | 8,66 | 13,74 | 63,53 | 367,61 |
| P14, 1.200 m mit Zellwechsel | 2 | kalt | 16,03 | 16,77 | 854,39 | 444,79 |
| P14, 1.200 m mit Zellwechsel | 2 | wiederholt | 10,68 | 15,07 | 40,83 | 444,89 |
| P14, vorab geladen | 2 | wiederholt | 11,35 | 16,07 | 40,64 | 409,5 |
| P14, vorab geladen | 16 | wiederholt | 29,11 | 34,42 | 138,28 | 450,1 |

Beim P14-Streckentest wartete der Lader beim Kaltstart neun Bilder, unterwegs null. Dennoch lagen die Spitzen unterwegs bei 281,24 ms und am ersten Regenbild bei 225,54 ms. Die Laderarbeit in diesen Bildern lag unter 0,35 ms. Als Nächstes sollen Material- und Regenvorbereitung jeweils getrennt gemessen werden. In den festen drei Szenen P14, P04 und P20 wurden 0, 2 und 16 animierte Bestandsfiguren mit Sonne, Regen und erneuter Sonne verglichen. 2.160 Bildintervalle plus 1.622 auf der Streamingstrecke. Die Kamera bewegt sich beschleunigt, die Figuren haben keine Wegfindung. Das aufwendigste erste Bild dauerte 2.073,55 ms. Der größte RSS lag bei 451 MiB. Es ist kein Messwert für die volle Kampagne. Der native Linux-Start wurde im GL-Fenster geprüft. Windows-Spieldaten wurden mit Godot unter Linux geprüft. Ein nativer Windows-Test und eine Messung auf der RTX 3070 stehen aus.

## Wiederholen

In einer frischen Kopie ab Projektwurzel unter Linux mit Godot 4.8 Standard und Python 3. Die letzten zwei Zeilen benötigen das jeweilige ältere Quellprojekt. Die GL-Läufe sind in ihren Messordnern beschrieben. Das lokale Exportscript benötigt passende Godot-Vorlagen. Bei den hier erzeugten Paketen kam ein eigener Spieldatenexport je Plattform neben die vorhandenen passenden 4.8-Startdateien.

```bash
python3 qa/e2/katalog.py
bash qa/e2/test.sh
bash qa/e2/ortstest/orte.sh game
bash qa/e2/carry.sh /pfad/zur/E1/game
bash qa/e2/p04_async/p04_async.sh /pfad/zur/0.8.15 .
```
