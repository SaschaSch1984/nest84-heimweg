# P14 · Zwei teure erste Bilder vorziehen

Der kleine Zusatz zeichnet für zwei Bilder einen Buchstaben auf einer 3D-Tafel und einen einzigen Tropfen des echten Wettermodells. Das geschieht verdeckt, während der Lader die ersten Zellen einhängt. Es gibt keine zusätzliche Wartezeitvorgabe. Die Zeit der ersten Bilder steckt im gemessenen Startaufwand.

## Ergebnis

Alle Zeiten in Millisekunden. Für „Start“ zählen Aufbau der Materialprobe und sämtliche Bilder am Startort bis einschließlich des ersten freien Bildes. Die fünf folgenden Spalten betreffen die Strecke ab dem ersten 3-m-Schritt. „Gesamt“ umfasst beides. Die Zeilen zeigen pro Variante den Median aus drei frischen Prozessen, auch für die jeweils größte Einzelbildzeit. Jede Wiederholung kommt aus demselben Prozess wie der jeweilige Erstlauf. Die Messwerte aller Einzelläufe stehen in messung.csv und bilder.csv.

| Fahrt | Probe | Start | Mittel | p95 | Spitze | Schild bei 117 m | Regen bei 402 m | Gesamt | RAM-Spitze MiB |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Erste | aus | 1880,67 | 12,42 | 16,39 | 238,34 | 204,50 | 238,34 | 6870,84 | 447,14 |
| Erste | an | 2214,39 | 11,49 | 17,30 | 33,98 | 7,93 | 13,36 | 6811,94 | 447,57 |
| Erneut | aus | 10,28 | 11,73 | 18,13 | 57,14 | 8,68 | 16,30 | 4704,49 | 447,71 |
| Erneut | an | 15,24 | 10,74 | 15,62 | 49,10 | 9,34 | 15,66 | 4316,42 | 447,86 |

Der Start dauerte mit der Probe im Median rund 334 ms länger. Dafür lagen die beiden reproduzierbaren Spitzen während der Fahrt in allen drei Durchgängen mit Probe unter 14 ms. Die p95-Zeit des ersten Laufs stieg im Median um rund 0,91 ms. Einzelne andere Spitzen blieben, darunter 113,30 ms bei Meter 1161. Für die kurze Ladephase lohnt sich dieser Tausch hier, wenn das Vermeiden der beiden starken Unterbrechungen Priorität hat. In allen sechs Vergleichsprozessen gab es nach der Startfreigabe keine Wartebilder wegen fehlender Zellabdeckung. Sämtliche Bodenstrahlen trafen.
 
Zwei ergänzende Einzelversuche trennen die Effekte. Mit dem Buchstaben allein benötigten die Bilder am Schild und bei Regenbeginn 9,05 und 261,93 ms. Mit dem Tropfen allein lagen dieselben Bilder bei 198,70 und 13,75 ms. Diese beiden Einzelversuche stehen außerhalb der Median-Tabelle. In der Variante „rain1“ entfernt das Skript den Buchstaben vor dem ersten Zeichnen.

## Einbau und Grenzen

- In „warmup_e2.gd“ liefert „mount(cam, weather.fine_drop)“ einen kleinen Node3D unter der aktuellen Kamera. In einem Bereich ohne dynamischen Niederschlag reicht „mount(cam)“. Für Headless-Läufe ist der Rückgabewert null. Die Probe ändert weder Uhrzeit noch Wetter, Kollisionskörper, Speicherstände oder Zellregister.
- Einmal beim Öffnen des Viewports einsetzen, während das Ladebild bereits deckt. Die Kamera muss tatsächlich in der Szene zeichnen. Nach zwei abgeschlossenen Bildern den Knoten mit „hide()“ unsichtbar machen. Vor dem Einblenden der Strecke mindestens ein weiteres Bild zeichnen. Die Kamera nimmt die Probe beim Freigeben mit. Der Benchmark nutzt eine vollflächige schwarze 2D-Maske für beide Gruppen. Ein im HUD ausgesparter, separat weiterzeichnender SubViewport kann denselben Zweck erfüllen.
- Das A05-Schild „Porto Salice · Cindaro“ in a05_e2_6_17 liegt nahe X 1606,36 und Z 4376,00. Die Kamera passiert dort die 60-m-Sichtgrenze bei Streckenmeter 117. Bei Meter 402 aktiviert die Probe den ersten Regen. Weitere dynamische Effekte, Abendschatten und unterschiedliche Materialkonfigurationen sind nicht abgedeckt.
- Die Messung belegt den Effekt der kombinierten Probe auf dem angegebenen Software-Renderer. Bei bereits gefüllten Treibercaches oder auf anderer Hardware kann der Zusatz geringer ausfallen oder entfallen. Kein allgemeiner FPS-Gewinn und keine Messung der gesamten Kampagne.

## Messaufbau

- Godot 4.8 Standard, Linux x86-64, X11, 800 × 450, OpenGL 4.5 Compatibility, Mesa 25.0.7 llvmpipe mit LLVM 19.1.7, drei Softwarethreads, AMD EPYC 9V45, geteilte Maschine. Keine Hardware-GPU, kein Windows. Schatten und MSAA aus. Das Ändern der vertikalen Synchronisation meldet der Treiber als nicht unterstützt.
- P14, A05 nach A09, 300 m vor bis 300 m hinter der Grenzlinie, dann zurück. Der beschleunigte Kameraflug fährt die echten Wege in 3-m-Schritten ab. Zwei bewegte E1-Figuren, echter Zelllader und wirkliches Wettermodul mit kontrollierter Uhrzeit. Die Kamera wartet auf „coverage“, die Probe prüft je freigegebener Position einen vertikalen Bodentreffer. Der Test ersetzt keine Wagen- oder Begehbarkeitsprüfung.
- Die erste Runde beginnt nach Aufbau des Index und der zwei Figuren. Deren Aufbauzeiten stehen separat in den Logs. Bildzeiten sind Differenzen zwischen „RenderingServer.frame_post_draw“-Signalen, ab dem ersten Ladeschritt einschließlich „tick“. Das 95. Perzentil verwendet den aufgerundeten Rang. Der RAM-Wert kommt aus VmHWM in /proc/self/status. Die Spalte „Vorlauf_ms“ der CSV enthält allein den CPU-Aufbau der Probe. Ihr tatsächlicher Zeichenaufwand steckt bereits in den Startbildern.
- Frische Prozesse mit jeweils neuen lokalen Godot- und Mesa-Cacheordnern, Reihenfolge aus, an, an, aus, aus, an. Linux-Dateicache unverändert. „basis.sha256“ markiert den getesteten Stand. Für die beiden zusätzlichen Einzelversuche erhielt p14.gd zwei weitere Modi ohne Änderung der beiden Hauptvarianten. Spätere Änderungen am Hauptlader erfordern eine neue Messung.

## Wiederholung

In einem frischen Verzeichnis eine Kopie der Skripte und xorg.conf ablegen. Godot 4.8, Xorg mit Dummy-Videotreiber, Mesa, xauth, mcookie, xdpyinfo, flock und Python 3 vorausgesetzt. Den Pfad zum game-Verzeichnis der privaten E2-Basis einsetzen.

```bash
python3 setup.py /pfad/zur/E2/game
bash display.sh bash run.sh off1 on1 on2 off2 off3 on3 label1 rain1
python3 report.py
```
