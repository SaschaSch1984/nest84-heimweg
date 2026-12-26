"""Private design only. Never modifies the scene or opens a gate."""
import csv,json,sys
from pathlib import Path
src=Path(__file__).parent
sample=Path(sys.argv[1]) if len(sys.argv)>1 else src/'gesamt.log'
east=next(r for r in (json.loads(row[5:]) for row in sample.read_text().splitlines() if row.startswith('EXIT ')) if r['gate']=='Bestand Ost')
y0=east['start_y']
assert y0==21 and east['old']=='(1024.0, -147.0)' and east['start_at']=='(828.0, -147.0)' and not east['blocked_mid']
old={p[0]:p[1] for p in east['old_profile']}
edge=east['strip'][0]
slope=(east['center'][1]-east['center'][0])
def sample_at(x,endpoint):
    # Horizontal departure. Match the first metre of E2 at the outside end.
    t=(x-828)/196
    return y0+(endpoint-y0)*(3*t*t-2*t**3)+196*slope*(t**3-t*t)
rows=[]
for x in range(828,1025):
    crown=sample_at(x,edge[1])
    rows.append([x,-147,old.get(x,''),round(crown,5),round(sample_at(x,edge[3]),5),round(sample_at(x,edge[2]),5),int(x in east['blocked_12m'])])
assert rows[0][3]==21 and rows[-1][3:6]==[edge[1],edge[3],edge[2]]
grades=[(b[3]-a[3])*100 for a,b in zip(rows,rows[1:])]
assert max(grades)<=0 and abs(grades[-1]-slope*100)<.1
print(f'X 828 to 1024. Maximum grade {abs(min(grades)):.3f} %. At X1024 {grades[-1]:.3f} % then {slope*100:.3f} %.')
with (src/'Ostprofil.csv').open('w',newline='') as f:
    w=csv.writer(f,delimiter=';')
    w.writerow(['X','Z','Messung_alt_Y_wenn_vorhanden','Entwurf_Mitte_Y','Entwurf_Nord_Y','Entwurf_Sued_Y','Hindernis_in_12m'])
    w.writerows(rows)
