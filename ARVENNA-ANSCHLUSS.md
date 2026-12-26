# HW-ARV-01 · Anschluss an Heimweg 0.8.16

**Für Sakura und die Gebietschats A01 bis A12.** Bestehende Gebietsaufträge behalten ihre Grundlage. Die zwölf unveränderten Dateien `game/arvenna/aNN/region.json` sind die Verträge. Die Prüfsummen in `game/arvenna/index.json` entsprechen den ursprünglichen Gebietsplänen. Die Vorlagen bleiben auf der gemeinsam vereinbarten 0.8.15. Die Hauptentwicklung integriert in 0.8.16. Kein Gebietschat muss eine Hauptfassung kopieren.

## Zuständigkeiten

Pro Gebiet nur den Inhalt von `game/arvenna/aNN/bau/` privat zurückgeben. Die Bauvorgaben HW-ARV-01 einschließlich der Lage, des 32-m-Randstreifens, der Schutzfläche in A05, der Kennungen und der Abnahmestufen gelten weiter. Nur 01 ändert die zentralen Dateien, Spielstände, Meldungen, Kartenrechte, Währungen und Veröffentlichungen. Zusammengeführte Inhalte werden mit dem Projekt exportiert. Die Laufzeit lädt keinen fremden Code aus dem Ordner Pakete.

## Freigabe einer Testnaht

Die bisherigen leeren Vorlagen sind gültige Entwürfe. Für einen begehbaren Übergang fügt 01 nach Sichtung und gemeinsamer Nahtprüfung in `bau/inhalt.json` das optionale Feld `gate_ready` hinzu. Es enthält die abgenommenen Wegkennungen dieser Seite. Eine fehlende oder unvollständige Freigabe zeigt weiter das Planungsmodell. Beispiel eines Ausschnitts der A05-Vorlage für P14, ausschließlich zur Erläuterung der Schnittstelle.

```json
{
  "schema": "arvenna.entwurf/1",
  "id": "a05",
  "plan_id": "HW-ARV-01",
  "origin_m": [0, 0],
  "gate_ready": ["P14"],
  "cells": [
    {"grid": [6, 17], "file": "a05_6_17.tscn"}
  ]
}
```

- `bau/region.tscn` hat einen Node3D als Wurzel ohne eigene Kamera, Zeit, Weltbeleuchtung, Spieler oder UI. Verwende einen neutralen Wurzel-Transform. Positioniere die Geometrie in lokalen Gebietsmetern. `origin_m` wird nur für die Umrechnung von Weltpositionen verwendet.
- `cells` darf bei einer kleinen ersten Testszene leer bleiben. Sonst liefert jede Zelle genau einen Node3D unter `bau/cells/`. Die Koordinaten von `grid` ergeben sich aus dem ganzzahligen Abrunden von Welt-X und Welt-Z geteilt durch 256. Auch bei negativen Werten gilt floor. Der Dateiname beginnt mit dem Gebietspräfix. Keine Pfade oder mehrfach eingehängten Zellen. Die Position der Zelle ist bereits gebietslokal. Dieselbe Zelle darf nicht zusätzlich in region.tscn stecken.
- Bei P14 liegt die gemeinsame Mitte in Weltmetern bei X 1664, Y 8, Z 4462,9917. Die Wurzel wird auf die Wegmitte und die Außenrichtung der jeweiligen Seite ausgerichtet. Gegenüberliegende Punkte müssen dieselbe Kennung, Höhe, Breite, Weltposition und entgegengesetzte Normalen haben. Die letzten 24 m bleiben je Seite gerade und eben. Die Straße ist 6 m breit und hat beiderseits 3 m freien Seitenraum.
- Die Wegprobe nutzt ein Fenster von 184 m je Richtung um den Übergang. Nur schneidende Arbeitskacheln werden geladen. Die Gegenseite wird bei weniger als 56 m Abstand zugeladen und jenseits von 70 m wieder freigegeben. Das Startbild befindet sich 22 m vor der Grenze. Beide Seiten sind dort bereits sichtbar. Die Kampagne bleibt für die Rückkehr im Speicher.
- Aktuell lädt die Probe Szenen synchron beim Betreten des Bereichs. Sie folgt einer ebenen Testspur mit fester Höhe. Geländefolge, freie Bewegung abseits des Weges, Wagen, Interaktionspunkte, Hindernislisten, dauerhafte Fernreisen, Wetter- und Beleuchtungswechsel in den neuen Orten bleiben für die spätere Integration. Liefere diese Daten weiterhin gemäß Bauvorgaben mit. Kein Laufzeitzugriff auf beliebige ZIPs oder eine zweite project.godot.

## Abnahme vor dem Zusammenführen

`python3 qa/regions816.py` erstellt eine entbehrliche Kopie mit synthetischen Zellen. Es prüft die Ausrichtung aller 40 Fahrtrichtungen und den erneuten Aufbau nach dem Entladen. Dieser Test belegt die Schnittstelle. Für die spätere Freigabe jeder echten Lieferung folgen die Prüfungen im gelieferten Gelände einschließlich Randhöhen, beider Richtungen, Sicht, Kollision, reduziertem Detail und Bildrate. `FULL=1` bei `qa/arvenna816.gd` prüft die 20 Begegnungspunkte im aktuellen Projekt. Das 8-MiB-Limit gilt weiterhin. Gespeichert werden die letzte Gebietswahl und die Kennungen bereits vermessener Wege.

## Messung am bestehenden Stadtrand für A05

Die Datei [a05-kanten-0816.json](integration/a05-kanten-0816.json) enthält vier Höhenfelder mit je 81 Messwerten, erzeugt aus dem bestehenden Spiel mit `qa/edges816.gd`. Jede Zeile enthält X, Z, Höhe Y in Metern und die Prüfung auf ein blockierendes Objekt. Gemessen wurde im 4-m-Abstand von der Außenkante bis 32 m nach innen und 16 m beiderseits der Mitte. Die Werte gehören zum alten Spielgelände und bleiben getrennt von den verbindlichen Übergängen P01 bis P20.

| Lage | X | Z | Höhe am Rand | Höhe 32 m weiter innen |
| --- | ---: | ---: | ---: | ---: |
| Nord | 18 | −1.024 | 97,47 m | 98,42 m |
| Ost | 1.024 | −147 | 62,30 m | 65,50 m |
| Süd | 240 | 1.024 | 76,70 m | 42,79 m |
| West | −1.024 | −220 | 85,37 m | 66,79 m |

**Abstimmung mit A05.** An allen vier Mittellinien waren die Messpunkte frei von blockierenden Objekten. Für einen Wagen müssen Steigung und Kurven gesondert geprüft werden. Der Südweg steigt von innen auf 32 m um 33,91 m. Auch der Westen ist steil. Vor einer Öffnung in der Kampagne prüft 01 einen längeren Anstieg mit Kehren oder eine Brückenlösung auf der Bestandsseite. Die Gebietschats übernehmen die Anschlusspositionen unverändert und melden ihre Geländeprofile an Sakura. Bis zur gemeinsamen Abnahme bleibt die Bestandsgrenze geschlossen.

Der erste gemeinsame Test mit zugeliefertem Gelände ist A05 ↔ A09 über P14. P20 verbindet dieselben zwei Gebiete an anderer Stelle und bleibt separat. Als zweite Strecke folgt A05 ↔ A06 über P04. Für diese Testrunde genügt das kleine Anschlussarchiv oder die gleichnamige Anleitung aus dem Godot-Quellprojekt.
