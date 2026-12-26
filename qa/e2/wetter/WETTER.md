# Niederschlag · Vergleich der Tick-Zeit

Ein kleiner Eingriff in sky.gd typisiert die lokalen Werte der Tropfenschleife. Der Zugriff auf das MultiMesh und die Fallgeschwindigkeit bei Regen oder Gewitter liegen vor der Schleife. Die 780 Einzelaufrufe und ihre Reihenfolge bleiben erhalten. Es gibt keine Änderung am Shader, an der Anzahl, an den Zufallsabrufen oder an der Zeitintegration.

## Messung

Mikrosekunden pro Aufruf von sky.tick. Die Prozentangabe vergleicht die Mediane. Gemessen wurde mit Godot 4.8 Standard auf Linux x86-64, AMD EPYC 9V45, ohne grafische Ausgabe. Drei getrennte Prozesse führten nach 70 Schritten Aufwärmen jeweils 20 Blöcke mit je 75 Aufrufen pro Zustand und Version aus. Die Reihenfolge beider Versionen wechselte je Block. Die Tabelle verwendet je Version alle 60 Blockmittelwerte. p95 ist deren aufgerundeter 95-Prozent-Rang.

| Wetter | Median vorher | p95 vorher | Median danach | p95 danach | Zeitersparnis |
|---|---:|---:|---:|---:|---:|
| Regen | 314,4 | 511,9 | 122,3 | 154,3 | 61,1 % |
| Schnee | 394,9 | 463,9 | 210,4 | 251,8 | 46,7 % |
| Gewitter | 317,1 | 430,3 | 121,6 | 170,8 | 61,7 % |

Der Zeitvorteil liegt hier bei knapp 0,2 ms je aktivem Wetterschritt. Die Probe misst die CPU-Zeit unter den Bedingungen des isolierten Skripts. Die vollständige Bildzeit einschließlich Grafiktreiber, GPU und restlicher Spielwelt bleibt offen.

## Gleichheit

Je Durchlauf prüft das Skript 1.440 Zeitschritte mit sieben verschiedenen Schrittweiten. Darin enthalten sind Sonne, Regen, Schnee, Gewitter, ein Hof mit einfacher Darstellung und ein Innenraum. Ein zusätzlicher Prüflauf vor der Zeitmessung zeichnet die an das MultiMesh übergebenen Werte auf. Sämtliche 748.800 Transform3D-Werte und die Tropfenpositionen stimmen in der binären Serialisierung überein. Das Skript vergleicht auch die drei Parameter des Niederschlags-Shaders, die Auswahl des Meshes, Sichtbarkeit, Zeit- und Wetterdaten, Zufallszustand, Blitzzeit und Donnerereignisse. In allen drei Läufen trat ein Donnerschlag auf. Keine Bildvergleichsprüfung. Die Zeitmessung läuft ohne die Aufzeichnung der Transformationen.

## Reproduktion

Die Dateien sky.gd und neu.gd entsprechen dem alten bzw. optimierten Stand. Der Patch betrifft ausschließlich game/sky.gd. In einer separaten Kopie dieses kleinen Prüfprojekts mit Bash, GNU sed, timeout, Godot 4.8 und Python 3 ausführen.

```bash
sha256sum -c basis.sha256
for i in 1 2 3
do
  bash run.sh >"test$i.log" 2>&1 || exit 1
done
python3 report.py
```
