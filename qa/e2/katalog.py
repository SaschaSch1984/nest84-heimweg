from pathlib import Path
import json, hashlib, re,collections, csv
top=Path(__file__).resolve().parents[2]
game=top/'game'
reports=top/'integration/e2'
art=game/'wege_e2'
root=game/'arvenna'
allrows={}
inputs=[]
sha=lambda x:hashlib.sha256(x.read_bytes()).hexdigest()
data=lambda x:json.loads(x.read_bytes())
ids={}
for i in game.rglob('*.uid'):
 if '.godot' in i.parts:continue
 k=i.read_text().strip()
 assert k not in ids,(k,i,ids.get(k))
 ids[k]=i
for r in data(root/'index.json')['districts']:
 id=r['id'];path=root/id
 assert sha(path/'region.json')==r['sha256']
 plan=data(path/'region.json')
 folder=path/'bau'
 info=data(folder/'inhalt.json')
 assert info['origin_m']==plan['origin_m'] and info['id']==id and info['plan_id']=='HW-ARV-01' and not info.get('gate_ready')
 files=set()
 cells={}
 for v in info['cells']:
  grid=tuple(v.get('grid',v.get('index')))
  assert len(grid)==2 and all(isinstance(z,int) for z in grid)
  file=v.get('file') or v['scene'].split('/')[-1]
  assert re.fullmatch(id+r'_[a-zA-Z0-9_]+\.tscn',file) and (folder/'cells'/file).is_file()
  assert grid not in cells and file not in files
  if 'scene' in v:assert 'cells/'+file==v['scene']
  files.add(file)
  cells[grid]=[grid[0],grid[1],file[:-5]]
 expect=set(p.name for p in (folder/'cells').glob('*.tscn'))
 csvs=sorted(folder.rglob('*.csv'))
 for c in csvs:assert 'importer="keep"' in c.with_suffix('.csv.import').read_text()
 print(id,len(files),'extra',len(expect-files),list(expect-files)[:3])
 row={'origin':plan['origin_m'],'cells':list(cells.values()),'paired':info.get('a05_coupled_e1',[]),'gates':plan['gates']}
 allrows[id]=row
 inputs.append([id,len(files),len(expect-files),len(csvs),sha(path/'region.json'),sha(folder/'inhalt.json')])
assert sum(len(o['cells']) for o in allrows.values())==18433
(art/'zellen.json').write_text(json.dumps(allrows,separators=(',',':')))
with (reports/'Bestand.csv').open('w',newline='') as f:csv.writer(f,delimiter=';').writerows([['Gebiet','Zellen','zusätzliche Szenen','CSV','SHA Region','SHA Inhalt']]+inputs)
# Compact district copies for scoped streaming. The complete catalogue remains
# the single reference for global audits and historical tools.
for id,row in allrows.items():
 (art/(id+'.json')).write_text(json.dumps(row,separators=(',',':')))
