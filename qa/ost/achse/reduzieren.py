"""Reduce five parallel height traces with a shared vertical error bound."""
import csv, json, sys
from pathlib import Path
src, runs, target = map(Path, sys.argv[1:4])
interior = []
with src.open() as f:
    rows = csv.reader(f, delimiter=';')
    next(rows)
    for x,z,_,middle,north,south,_ in rows:
        center = float(middle)
        neg, pos = (float(south) - center) / 3, (float(north) - center) / 3
        interior.append([int(x)-828, center, round(center+2*neg,5), round(center+2*pos,5), round(center+neg,5), round(center+pos,5)])
with runs.open() as f:
    outer = [list(map(float,row)) for row in csv.reader(f)]
assert max(abs(i-j) for i,j in zip(interior[-1],outer[0]))<.00002, (interior[-1],outer[0])
trace=interior[:-1]+outer
assert len(trace)==17017 and trace[-1][0]==15811.255774
assert all(a[0]<b[0] for a,b in zip(trace,trace[1:]))
selected=set(range(len(interior))) | {len(trace)-1}
segments=[(len(interior)-1,len(trace)-1)]
while segments:
    first,last=segments.pop()
    a,b=trace[first],trace[last]
    high=0.
    k=-1
    for j in range(first+1,last):
        point=trace[j]
        weight=(point[0]-a[0])/(b[0]-a[0])
        error=max(abs(point[i]-((1-weight)*a[i]+weight*b[i])) for i in range(1,6))
        if error>high:
            high=error
            k=j
    if high>.00010:
        segments.extend([(first,k),(k,last)])
        selected.add(k)
profile=[trace[i] for i in sorted(selected)]
target.write_text(json.dumps(profile,separators=(',',':'))+'\n')
print(f'Profile {len(trace)} rows, {len(selected)} retained, max deviation 0.1 mm at sample stations.')
