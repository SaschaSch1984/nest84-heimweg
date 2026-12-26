import ast,statistics,math
from pathlib import Path
data={}
for i in [1,2,3]:
 raw=Path(f"test{i}.log").read_text()
 assert "EQUAL 748800" in raw and not any(w in raw for w in ["FAIL","ERROR","WARNING"])
 for line in raw.splitlines():
  if line[:2] in ["0 ","1 ","2 "]:
   a,b,ls=line.split(" ",2)
   values=ast.literal_eval(ls)
   assert len(values)==20
   data.setdefault((int(a),int(b)),[]).extend(values)
for a,key in enumerate(["Regen","Schnee","Gewitter"]):
 row=[]
 for b in [0,1]:
  t=sorted(data[(a,b)])
  assert len(t)==60
  row+=[statistics.median(t),t[math.ceil(.95*len(t))-1]]
 print("| "+key+" | "+" | ".join(f"{v:.1f}".replace(".",",") for v in row)+f" | {100*(row[0]-row[2])/row[0]:.1f}".replace(".",",")+" % |")
