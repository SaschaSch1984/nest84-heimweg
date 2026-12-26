# E2 · Drei Übergänge im Grafikfenster

26.12.2026 · Private technische Prüfung von 01 · Godot 4.8 Standard unter Linux x86-64, X11, OpenGL 4.5 Compatibility, Mesa llvmpipe 25.0.7, LLVM 19.1.7, 256 Bit. Die geteilte Umgebung meldet AMD EPYC 9V45 mit neun verfügbaren logischen CPUs. Für den Softwarerenderer gilt LP_NUM_THREADS=3. 800 × 450 Pixel, keine Schatten, kein MSAA, keine FPS-Grenze. Das Umschalten von VSync wird vom Treiber nicht unterstützt.

## Bildzeiten in Millisekunden

Jede Zeile enthält 120 wirklich gezeichnete Bilder. Die beiden Durchläufe zeigen dieselbe Kamerabewegung von 12 m vor dem Übergang bis 12 m dahinter und wieder zurück. Das erste Bild ist im Mittel, im 95. Perzentil und im Maximum enthalten. Der RSS-Wert am Ende und der bisherige Spitzenwert des kompletten Godot-Prozesses stehen in MiB. Die Zeit zum Einlesen und Einhängen der Zellen und zum Erzeugen der Figuren steht separat im CSV.

| Tor | Figuren | Lauf | Erstes Bild | Mittel | p95 | Spitze | RSS | Spitzen-RSS |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| P14 | 0 | kalt | 728,40 | 22,21 | 42,68 | 728,40 | 331,3 | 331,3 |
| P14 | 0 | erneut | 19,86 | 22,08 | 44,99 | 64,00 | 332,3 | 332,3 |
| P14 | 2 | kalt | 1647,81 | 27,94 | 19,34 | 1647,81 | 408,5 | 408,5 |
| P14 | 2 | erneut | 9,84 | 11,35 | 16,07 | 40,64 | 409,5 | 409,5 |
| P14 | 16 | kalt | 2073,55 | 50,28 | 46,15 | 2073,55 | 438,4 | 449,4 |
| P14 | 16 | erneut | 26,51 | 29,11 | 34,42 | 138,28 | 439,6 | 450,1 |
| P04 | 0 | kalt | 858,58 | 18,82 | 14,15 | 858,58 | 325,9 | 325,9 |
| P04 | 0 | erneut | 11,17 | 9,65 | 14,61 | 17,03 | 326,9 | 326,9 |
| P04 | 2 | kalt | 2012,19 | 36,40 | 36,10 | 2012,19 | 404,4 | 404,4 |
| P04 | 2 | erneut | 12,34 | 12,31 | 17,12 | 32,92 | 404,9 | 404,9 |
| P04 | 16 | kalt | 1615,06 | 42,39 | 46,37 | 1615,06 | 429,1 | 440,6 |
| P04 | 16 | erneut | 24,99 | 26,38 | 35,18 | 55,14 | 430,4 | 451,0 |
| P20 | 0 | kalt | 870,93 | 19,45 | 18,19 | 870,93 | 331,2 | 331,2 |
| P20 | 0 | erneut | 9,70 | 9,95 | 15,09 | 26,89 | 332,2 | 332,2 |
| P20 | 2 | kalt | 1609,30 | 28,00 | 20,07 | 1609,30 | 408,3 | 408,3 |
| P20 | 2 | erneut | 10,46 | 12,92 | 23,87 | 42,74 | 409,9 | 409,9 |
| P20 | 16 | kalt | 1657,56 | 44,46 | 55,42 | 1657,56 | 439,2 | 450,5 |
| P20 | 16 | erneut | 26,87 | 25,42 | 31,01 | 33,60 | 440,2 | 450,7 |

## Versuchsaufbau

- Jede Kombination aus Tor und Besetzung startet in einem frischen Prozess mit getrennten leeren Godot- und Mesa-Cacheverzeichnissen. Das Betriebssystem darf Dateiinhalt im Cache halten. Der Kaltlauf beginnt nach der Fensterinitialisierung und nach dem synchronen Aufbau der Szene, unmittelbar vor dem ersten Zeichnen der neuen Geometrie. Der zweite Durchlauf behält dieselben Ressourcen im Speicher.
- P14 und P20 laden je zwölf echte E2-Zellen von A05/A09. P04 lädt neun von A05/A06. Es gibt keine doppelte Vollregion. Die Wurzeln sind um den gemeinsamen Torpunkt zentriert. Die Position eines Gebietes ist sein Ursprung abzüglich der Weltkoordinate des Tores. Je 241 senkrechte Mittellinienstrahlen über 28,8 m müssen innerhalb von 20 cm zur Zielhöhe treffen.
- In den Messläufen gehen 0, 2 oder 16 identische animierte E1-Modelle vom Typ man vor der Kamera. Körperpose und Figurensteuerung laufen je Bild mit festem Animationsschritt 1/30 s und voller Nahstufe. Es gibt keine Wegfindung, Kampflogik oder Gebiets-KI. Die Beleuchtung, Nebel, 780 Regentropfen und ihre Animation erzeugen sky.gd und precip810.gdshader aus dem Spiel. Die Sequenz besteht in jedem Lauf aus 40 Bildern Sonne, 40 Regen und 40 Sonne. Jahreszeit und Tagesablauf sind für die Probe über einen Testadapter vorgegeben. Die separate Umgebungspolitur ist ausgesetzt.
- Die Messuhr liest Time.get_ticks_usec() beim Signal RenderingServer.frame_post_draw. Das sind reale Zeitintervalle der Fensteranwendung einschließlich CPU-Arbeit. Sie messen weder die Präsentation am Monitor noch isolierte GPU-Zeit. Das p95 ist Rang 114 von 120. Aufnahmen entstehen außerhalb der Messstrecke. Die Werte für den Speicher stammen aus /proc/self/status, VmRSS und VmHWM.
- Die Stichproben zeigen insbesondere Kaltstartspitzen und die Kosten dichter Figurenansammlungen. Ein einzelner stark ausgelasteter Durchlauf kann sogar mit weniger Figuren langsamer sein. Die Geometrie bleibt während der Strecke geladen. Diese Zahlen sind keine Messung des fortlaufenden Nachladens, einer Kampagne, von Windows oder einer RTX 3070. Aus der Kamerafahrt folgt keine Freigabe für Fußgänger oder Wagen.

## Wiederholen

In einer frischen Kopie dieses Ordners unter Linux mit Godot 4.8 Standard, Python 3, Xorg, Dummy-Videotreiber, Mesa, xauth, mcookie, xdpyinfo und flock ausführen. Die Projektwurzel für den ersten Befehl muss die unveränderten Figurenskripte der 0.8.16 E1 mit den eingespielten E2-Gebietsdateien enthalten.

```bash
python3 setup.py /pfad/zur/integrierten/E2/game
bash display.sh bash run.sh P14 P04 P20
python3 report.py
```

Der Durchlauf erstellt einen isolierten Projektordner probe und schreibt Rohdaten in out. In diesem Ordner liegen auch die PNG-Aufnahmen. Die letzte Zahl im Namen steht für Sonne (0) oder Regen (1). Nach der Ausführung prüft report.py die Intervalle, das Wetter und die Bodenstrahlen erneut. Die Ausgabe ersetzt die mitgelieferten Messungen in der Arbeitskopie.
