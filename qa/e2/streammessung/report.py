from pathlib import Path
import math,csv,json,statistics as st
out=Path('out')
def p95(nums):return sorted(nums)[math.ceil(.95*len(nums))-1]
summary=[];frames=[];matrix=[]
for n in [0,2]:
 raw=json.loads((out/f'P14_{n}.json').read_text())
 assert len(raw['summary'])==2 and all(any(k.startswith(a+'_') for k in raw['keys']) for a in ['a05','a09'])
 assert raw['changes']==4
 assert 'ERROR' not in (out/f'P14_{n}.log').read_text()
 for row in raw['summary']:
  k=row[1];r=[v for v in raw['frames'] if v[1]==k]
  assert len(r)==row[2]
  assert len([x for x in r if x[7]==0])==401
  assert [x[4] for x in r if x[7]==0]==list(range(-300,301,3))+list(range(297,-301,-3))
  assert len([x for x in r if x[7]])==row[3]+row[4]
  assert sum(x[10] for x in r)==row[6]>0 and sum(x[11] for x in r)==row[7]>0
  ts=[x[8] for x in r]
  for x,y in zip([ts[0],st.mean(ts),p95(ts),max(ts)],row[8:12]):assert abs(x-y)<1e-5
  load=[x[9] for x in r]
  run=[x[8] for x in r if x[3]>0]
  flight=[x for x in r if x[3]>0]
  act=[x[8] for x in flight if x[10] or x[11]]
  assert act
  row+= [max(x[12] for x in r),max(x[13] for x in r),st.mean(load),p95(load),max(load),st.mean(run),p95(run),max(run),len(act),st.mean(act),p95(act),max(act)]
  summary.append(row);frames.extend(r)
  matrix.append((n,k,len(r),row[3],row[4],row[6],row[7],row[9],row[10],row[11],row[12],row[13]))
def csv_out(filename,head,rows):
 with open(filename,'w') as f:
  w=csv.writer(f);w.writerow(head.split());w.writerows(rows)
csv_out('P14_Bildzeiten.csv','figures run frame step_m signed_m actual_x actual_z wait frame_ms loader_ms created freed held_cells io weather',frames)
csv_out('P14_Summen.csv','figures run frames waits_initial waits_during no_ray_hit created freed first_ms avg_ms p95_ms max_ms rss_end_mib peak_rss_sofar_mib max_cells max_io loader_avg_ms loader_p95_ms loader_max_ms after_start_avg_ms after_start_p95_ms after_start_peak_ms active_frames_after_start active_avg_ms active_p95_ms active_max_ms',summary)
def de(v):return ('%.2f'%v).replace('.',',')
with open('P14_STREAM.md','w') as f:
 f.write('''# P14 · E2-Streckenprüfung im X11-Fenster

26.12.2026 · 01 · Privater Integrationsstand · Godot 4.8 Standard. Die Dateien in basis.sha256 identifizieren Lader, Katalog, Ortsdaten und Figurenskripte der Prüfung.

Die Kamera folgt der Straße von A05 bei Cindaro über P14 nach A09 und zurück. Die letzten 300 m von a05_road_03 und die ersten 300 m von a09_e2_weg_0 sind die Grundlage. 401 Positionen in Schritten von 3 m ergeben 1.200 m pro Durchlauf mit zwei Nahtquerungen. Der A05- und der A09-Ursprung werden je einmal berücksichtigt, die Testszene ist um P14 zentriert. Die Fahrt ist für eine Lastprobe beschleunigt. Die 90 m/s im Vorausschauparameter sind ein simuliertes Signal.

## Ergebnisse einschließlich der Startphase

Zeitangaben in ms. Die beiden Wartezahlen zählen gezeichnete Bilder vor dem Start bzw. mit angehaltener Kamera unterwegs. Das erste gezeichnete Bild ist Teil der Messung. RSS und bisheriges Prozessmaximum aus /proc/self/status in MiB.

| Figuren | Lauf | Bilder | Startwarten | Unterwegs | Geladen | Entfernt | Mittel | p95 | Spitze | RSS | RAM-Max. |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
''')
 for n,k,length,hold,wait,added,freed,*vals in matrix:
  f.write(f'| {n} | {"Kalt" if k==1 else "Wiederholt"} | {length} | {hold} | {wait} | {added} | {freed} | '+' | '.join(de(x) for x in vals)+' |\n')
 f.write('''
## Unterwegs

Die nächsten Zahlen schließen den kompletten ersten Standort einschließlich der Startwartebilder aus. Die Werte der letzten beiden Spalten beziehen sich nur auf Bilder, in denen mindestens eine Zelle eingehängt oder freigegeben wurde. Der Lader selbst wird als Ausschnitt jedes Bildes separat in der CSV gemessen.

| Figuren | Lauf | Mittel | p95 | Spitze | Bilder mit Zellwechsel | p95 bei Zellwechsel | Spitze bei Zellwechsel |
|---:|---|---:|---:|---:|---:|---:|---:|
''')
 for row in summary:
  n,k=row[:2];avg,p,top,active,_,p2,max2=row[-7:]
  f.write(f'| {n} | {"Kalt" if k==1 else "Wiederholt"} | {de(avg)} | {de(p)} | {de(top)} | {active} | {de(p2)} | {de(max2)} |\n')
 f.write('''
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
''')
 f.write('\nInsgesamt '+str(sum(r[5] for r in summary))+' Messpositionen ohne Strahltreffer bei 1.604 freigegebenen Positionen.\n')
print(len(frames),'frames')
for row in summary:print(row)
