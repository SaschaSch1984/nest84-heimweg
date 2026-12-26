from pathlib import Path
import sys,json,shutil,hashlib
game=Path(sys.argv[1]).resolve();path=Path('probe');path.mkdir(exist_ok=True)
def copy(file):
 p=path / file.relative_to(game)
 p.parent.mkdir(parents=True,exist_ok=True)
 shutil.copy2(file,p)
for src in game.rglob('*'):
 if '.godot' in src.parts or 'arvenna' in src.parts:continue
 if src.suffix in ('.gd','.gdshader','.json') and src.is_file():copy(src)
(path/'project.godot').write_text('''config_version=5
[application]
config/name="Arvenna P14 P04 Test"
[display]
window/size/viewport_width=800
window/size/viewport_height=450
window/vsync/vsync_mode=0
[rendering]
renderer/rendering_method="gl_compatibility"
''')
gates={}
for area in ('a05','a09','a06'):
 base=game/'arvenna'/area
 plan=json.loads((base/'region.json').read_text())
 for f in (base/'bau').rglob('*.gd'):copy(f)
 data=json.loads((base/'bau/inhalt.json').read_text())
 copy(base/'bau/inhalt.json')
 for g in plan['gates']:
  gate=g['id']
  if gate not in ('P14','P04','P20'): continue
  rec=gates.setdefault(gate,dict(anchor=[g['world_m'][0],g['y'],g['world_m'][1]],normal=g['outward'],cells=[]))
  assert rec['anchor']==[g['world_m'][0],g['y'],g['world_m'][1]]
  x,z=g['world_m']
  for c in data['cells']:
   u,v=c.get('grid',c.get('index'))
   if abs(u*256+128-x)>128+168 or abs(v*256+128-z)>128+168:continue
   f=base/'bau'/(c['scene'] if 'scene' in c else 'cells/'+c['file'])
   copy(f)
   for sibling in [f.with_suffix('.json'),f.with_suffix('.txt')]:
    if sibling.is_file():copy(sibling)
   rec['cells'].append([plan['origin_m'][0]-x,-g['y'],plan['origin_m'][1]-z,'res://'+f.relative_to(game).as_posix()])
for gate,row in gates.items():print(gate,len(row['cells']),row['normal'])
(path/'gates.json').write_text(json.dumps(gates))
