import sys,json,hashlib,shutil
from pathlib import Path
src=Path(sys.argv[1]).resolve();test=Path('probe')
if test.exists():
 raise SystemExit('Frischen Ordner verwenden. probe existiert bereits.')
test.mkdir()
(test/'project.godot').write_text('''config_version=5
[application]
config/name="Arvenna P14 Vorlauf"
[display]
window/size/viewport_width=800
window/size/viewport_height=450
window/vsync/vsync_mode=0
[rendering]
renderer/rendering_method="gl_compatibility"
''')
for path in src.rglob('*'):
 k=path.relative_to(src)
 if '.godot' in k.parts or not path.is_file():continue
 if 'arvenna' in k.parts and k.parts[1] not in ('a05','a09'):continue
 if path.suffix not in ('.gd','.gdshader','.json','.tscn'):continue
 (test/k).parent.mkdir(exist_ok=True,parents=True)
 shutil.copy2(path,test/k)
with open('basis.sha256','w') as f:
 for name in ['wege_e2/vorlauf.gd','wege_e2/zellen.json','arvenna/a05/bau/inhalt.json','arvenna/a09/bau/inhalt.json','actors.gd','figures813/people.gd','sky.gd']:
  f.write(hashlib.sha256((test/name).read_bytes()).hexdigest()+'  '+name+'\n')
shutil.copy2('warmup_e2.gd',test/'wege_e2/warmup_e2.gd')
