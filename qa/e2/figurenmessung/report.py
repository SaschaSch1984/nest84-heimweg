from pathlib import Path
import math,statistics,json,csv
out=Path('out')
summary=[];frames=[]
for gate in ['P14','P04','P20']:
 for n in [0,2,16]:
  file=out/(gate+'_'+str(n)+'.json')
  j=json.loads(file.read_text())
  log=file.with_suffix('.log').read_text()
  assert 'ERROR:' not in log and 'FAIL' not in log
  assert len(j['summary'])==2 and len(j['frames'])==240 and j['changes'] >=4 and j['ray_hits']==241
  for k,row in enumerate(j['summary']):
   assert row[:4]==[gate,n,k+1,120]
   run=j['frames'][k*120:(k+1)*120]
   assert [i[4] for i in run]==[0]*40+[1]*40+[0]*40
   vals=[i[5] for i in run]
   for actual,exp in zip(row[4:8],[vals[0],statistics.mean(vals),sorted(vals)[113],max(vals)]):
    assert abs(actual-exp)<.00001
   assert 200<row[8]<=row[9]
  summary.extend(j['summary']); frames.extend(j['frames'])
def output(name,head,rows):
 with open(name,'w') as f:
  w=csv.writer(f);w.writerow(head.split());w.writerows(rows)
output('summary.csv','gate actors pass frames first_ms mean_ms p95_ms max_ms rss_end_mib peak_rss_process_mib cells_setup_ms actors_setup_ms',summary)
output('frame_times.csv','gate actors pass frame raining post_draw_ms',frames)
with open('MESSUNG.md','w') as f:
 f.write('''# E2 · Drei Übergänge im Grafikfenster

26.12.2026 · Private technische Prüfung von 01 · Godot 4.8 Standard unter Linux x86-64, X11, OpenGL 4.5 Compatibility, Mesa llvmpipe 25.0.7, LLVM 19.1.7, 256 Bit. Die geteilte Umgebung meldet AMD EPYC 9V45 mit neun verfügbaren logischen CPUs. Für den Softwarerenderer gilt LP_NUM_THREADS=3. 800 × 450 Pixel, keine Schatten, kein MSAA, keine FPS-Grenze. Das Umschalten von VSync wird vom Treiber nicht unterstützt.

## Bildzeiten in Millisekunden

Jede Zeile enthält 120 wirklich gezeichnete Bilder. Die beiden Durchläufe zeigen dieselbe Kamerabewegung von 12 m vor dem Übergang bis 12 m dahinter und wieder zurück. Das erste Bild ist im Mittel, im 95. Perzentil und im Maximum enthalten. Der RSS-Wert am Ende und der bisherige Spitzenwert des kompletten Godot-Prozesses stehen in MiB. Die Zeit zum Einlesen und Einhängen der Zellen und zum Erzeugen der Figuren steht separat im CSV.

| Tor | Figuren | Lauf | Erstes Bild | Mittel | p95 | Spitze | RSS | Spitzen-RSS |
|---|---:|---|---:|---:|---:|---:|---:|---:|
''')
 for gate,n,p,count,first,avg,p95,peak,rss,hwm,_,_ in summary:
  line=f'| {gate} | {n} | {"kalt" if p==1 else "erneut"} | {first:.2f} | {avg:.2f} | {p95:.2f} | {peak:.2f} | {rss:.1f} | {hwm:.1f} |'
  f.write(line.replace('.',',')+'\n')
 f.write('''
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
''')
print('OK',len(summary),len(frames))
