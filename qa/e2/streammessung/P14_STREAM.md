# P14 · E2-Streckenprüfung im X11-Fenster

26.12.2026 · 01 · Privater Integrationsstand · Godot 4.8 Standard. Die Dateien in basis.sha256 identifizieren Lader, Katalog, Ortsdaten und Figurenskripte der Prüfung.

Die Kamera folgt der Straße von A05 bei Cindaro über P14 nach A09 und zurück. Die letzten 300 m von a05_road_03 und die ersten 300 m von a09_e2_weg_0 sind die Grundlage. 401 Positionen in Schritten von 3 m ergeben 1.200 m pro Durchlauf mit zwei Nahtquerungen. Der A05- und der A09-Ursprung werden je einmal berücksichtigt, die Testszene ist um P14 zentriert. Die Fahrt ist für eine Lastprobe beschleunigt. Die 90 m/s im Vorausschauparameter sind ein simuliertes Signal.

## Ergebnisse einschließlich der Startphase

Zeitangaben in ms. Die beiden Wartezahlen zählen gezeichnete Bilder vor dem Start bzw. mit angehaltener Kamera unterwegs. Das erste gezeichnete Bild ist Teil der Messung. RSS und bisheriges Prozessmaximum aus /proc/self/status in MiB.

| Figuren | Lauf | Bilder | Startwarten | Unterwegs | Geladen | Entfernt | Mittel | p95 | Spitze | RSS | RAM-Max. |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | Kalt | 410 | 9 | 0 | 21 | 12 | 13,16 | 16,71 | 817,88 | 367,51 | 367,51 |
| 0 | Wiederholt | 401 | 0 | 0 | 15 | 15 | 8,66 | 13,74 | 63,53 | 367,61 | 367,61 |
| 2 | Kalt | 410 | 9 | 0 | 21 | 12 | 16,03 | 16,77 | 854,39 | 444,79 | 444,79 |
| 2 | Wiederholt | 401 | 0 | 0 | 15 | 15 | 10,68 | 15,07 | 40,83 | 444,89 | 444,89 |

## Unterwegs

Die nächsten Zahlen schließen den kompletten ersten Standort einschließlich der Startwartebilder aus. Die Werte der letzten beiden Spalten beziehen sich nur auf Bilder, in denen mindestens eine Zelle eingehängt oder freigegeben wurde. Der Lader selbst wird als Ausschnitt jedes Bildes separat in der CSV gemessen.

| Figuren | Lauf | Mittel | p95 | Spitze | Bilder mit Zellwechsel | p95 bei Zellwechsel | Spitze bei Zellwechsel |
|---:|---|---:|---:|---:|---:|---:|---:|
| 0 | Kalt | 11,11 | 16,54 | 255,62 | 27 | 15,96 | 218,45 |
| 0 | Wiederholt | 8,67 | 13,74 | 63,53 | 29 | 14,23 | 14,90 |
| 2 | Kalt | 12,00 | 16,14 | 281,24 | 27 | 26,89 | 225,54 |
| 2 | Wiederholt | 10,68 | 15,07 | 40,83 | 29 | 16,08 | 17,81 |

## Methode

- Je Bild ruft die Probe den echten asynchronen Lader wege_e2/vorlauf.gd mit Weltposition und Vorblick auf. Die Bewegung setzt erst fort, wenn coverage den aktuellen Umkreis als bereit meldet. Der Sensor prüft nach jeder freigegebenen Position eine vertikale Kollision. Ein Treffer ist noch kein Beleg für richtige Steigung oder Wagenfreiheit.
- Pro Figurenzahl ein eigener Prozess mit neuen lokalen Godot- und Mesa-Cacheverzeichnissen, ohne geleerten Linux-Dateicache. Erster Lauf mit leerem Lader. Unmittelbare Wiederholung mit vorhandenem Bestand. Für jede Besetzung bleiben beide Richtungen und die originale Sonne–Regen–Sonne-Umschaltung von sky.gd gleich. Das Testprogramm setzt die Tages- und Jahreszeit. Wahlweise zwei identische bewegte E1-Modelle mit voller Nahstufe. Es laufen keine Kampagne oder NPC-Wegfindung.
- Die Messung startet nach Erzeugung des Zellindex und der Figuren, deren Zeiten getrennt in den Logdateien stehen. Reale Zeitdifferenzen ab RenderingServer.frame_post_draw einschließlich jeweils eines Ladeschrittes. Das erste Intervall beginnt unmittelbar vor dem ersten Ladeschritt. p95 ist der aufgerundete 95-Prozent-Rang. Wartebilder betreffen nur die geprüfte Ladebedingung. Auch ohne Wartebild kann eine hohe Einzelbildzeit ruckeln.
- Linux x86-64, CPU AMD EPYC 9V45, Mesa 25.0.7 llvmpipe, LLVM 19.1.7, OpenGL 4.5 Compatibility, X11, 800 × 450, drei Softwarethreads, ohne MSAA und Schatten. Das Umschalten von VSync wird nicht unterstützt. Geteilte Maschine, keine RTX-, Windows- oder GPU-Prognose.

## Wiederholung

In einer frischen Kopie unter Linux mit Xorg, Dummy-Videotreiber, Mesa, xauth, mcookie, xdpyinfo, flock, Python 3 und Godot 4.8 ausführen. Die folgenden Schritte ersetzen die mitgelieferten Ergebnisse in der Kopie.

```bash
python3 setup.py /pfad/zur/E2/game
bash display.sh bash run.sh
python3 report.py
```

Insgesamt 0 Messpositionen ohne Strahltreffer bei 1.604 freigegebenen Positionen.

## Engpässe im vorliegenden Lauf

In beiden Kaltläufen traten nach dem Start an denselben Streckenpunkten lange Einzelbilder auf. Bei Wegmeter 117 dauerte ein Bild mit zwei Figuren 281,24 ms, davon 0,054 ms in tick, ohne eine in diesem Schritt eingehängte oder freigegebene Zelle. Am ersten Regenbild bei Meter 402 waren es 225,54 ms, davon 0,342 ms in tick, mit einer entladenen Zelle. Die Zeitanteile legen eine getrennte Messung der ersten Darstellung von Materialvarianten und Niederschlag nahe. Ein exklusiver Verursacher ist bisher nicht nachgewiesen. In der Wiederholung mit zwei Figuren lag die höchste Bildzeit auf der Strecke bei 40,83 ms.
