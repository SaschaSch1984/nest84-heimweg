"""Read-only preflight for the integrated local E3 districts. Never regenerate the map."""
import hashlib
import json
from pathlib import Path
top = Path(__file__).resolve().parents[2]
game = top / 'game'
def load(p):
    return json.loads(p.read_bytes())
def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
original = {p: h for h,p in (s.split('  ',1) for s in (top/'integration/e2/Module.sha256').read_text().splitlines())}
manifest = load(top/'integration/hafen/regionen.json')
assert len(original)==20172 and len(manifest['files'])==199
for name,item in manifest['files'].items():
    assert name.startswith('game/arvenna/'+item['area'].lower()+'/bau/')
    if name in original:
        assert original[name]==item['base']
    original[name]=item['delta']
for name,h in {**original,**manifest['contracts']}.items():
    assert sha(top/name)==h,name
catalogue = load(game/'wege_e2/zellen.json')
total=0
keys=set()
for entry in load(game/'arvenna/index.json')['districts']:
    area=entry['id']
    folder=game/'arvenna'/area
    assert sha(folder/'region.json')==entry['sha256']
    plan=load(folder/'region.json')
    local=load(folder/'bau/inhalt.json')
    assert local['origin_m']==plan['origin_m'] and local['id']==area and not local.get('gate_ready')
    cells=[]
    for row in local['cells']:
        loc=row.get('grid',row.get('index'))
        file=row.get('file') or row['scene'].split('/')[-1]
        assert file not in keys and (folder/'bau/cells'/file).is_file()
        keys.add(file)
        cells.append([*loc,file[:-5]])
    for p in (folder/'bau').rglob('*.csv'):
        assert 'importer="keep"' in p.with_suffix('.csv.import').read_text(),p
    expected=dict(origin=plan['origin_m'],cells=cells,paired=local.get('a05_coupled_e1',[]),gates=plan['gates'])
    assert expected==catalogue[area]==load(game/'wege_e2'/f'{area}.json'),area
    total+=len(cells)
    print(area,len(cells),'OK')
assert total==18433
print(len(original),'verified module hashes, 12 contracts,',total,'registered cells')
