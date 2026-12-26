import json,csv,math,statistics
from pathlib import Path
M=statistics.mean
def p95(t):return sorted(t)[math.ceil(.95*len(t))-1]
with open("messung.csv","w") as f,open("bilder.csv","w") as b:
 c=csv.writer(f)
 e=csv.writer(b)
 c.writerow("Versuch Runde Vorlauf_ms Startort_ms Vorlauf_plus_Startort_ms Mittel_Fahrt_ms p95_Fahrt_ms Spitze_Fahrt_ms Meter_Spitze 117m_ms Regenbeginn_402m_ms Gesamt_ms RSS_MiB HWM_MiB Startwarten Fahrwarten Fehlstrahlen".split())
 e.writerow("Versuch Figuren Runde Bild Meter Distanz WeltX WeltZ Blockade Bild_ms tick_ms Eintritt Austritt Geladen Anfragen Wetter".split())
 for p in sorted(Path('out').glob('*/P14_2.json')):
  d=json.loads(p.read_bytes())
  for r in d['frames']: e.writerow([p.parent.name]+r)
  for kr in d['summary']:
   k=kr[1]
   a=[r for r in d['frames'] if r[1]==k]
   run=[r for r in a if r[3]>0]
   t=[r[8] for r in run]
   warm=d['warm_us']/1000 if k==1 else 0
   setup=sum(r[8] for r in a if r[3]==0)
   line=[p.parent.name,k,warm,setup,warm+setup,M(t),p95(t),max(t),run[t.index(max(t))][3],*[max(r[8] for r in a if r[3]==key) for key in [117,402]],warm+setup+sum(t),*kr[12:],*kr[3:6]]
   line=[round(q,3) if type(q)==float else q for q in line]
   print(*line)
   if k==1: print('Max',[(r[3],round(r[8],1)) for r in sorted(run,key=lambda r:-r[8])[:5]])
   c.writerow(line)
lines=list(csv.reader(open("messung.csv")))
def values(mode,k,idx):
 return [float(r[idx]) for r in lines[1:] if r[0][:-1]==mode and r[1]==str(k)]
def txt(x):return f"{x:.2f}".replace(".",",")
def mid(mode,k,idx):return statistics.median(values(mode,k,idx))
rows=[]
for k in (1,2):
 for mode in ('off','on'):
  row=['Erste' if k==1 else 'Erneut','aus' if mode=='off' else 'an']
  row+=[txt(mid(mode,k,i)) for i in [4,5,6,7,9,10,11,13]]
  rows.append('| '+' | '.join(row)+' |')
print(*rows,sep='\n')
