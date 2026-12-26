"""Non-writing assertions on real, empty templates and synthetic in-memory variants."""
import sys
sys.dont_write_bytecode = True
from pathlib import Path
from copy import deepcopy
from profile_e2 import AREAS, GATES, check, contracts, read_files

if __name__ == '__main__':
    if not __debug__:
        sys.exit('Bitte ohne -O starten')
    plan = contracts(Path(sys.argv[2]) if len(sys.argv)>2 else Path('game/arvenna'))
    inputs = read_files(Path(sys.argv[1]), AREAS)
    real = check(plan, inputs)
    assert len(real) == 20 and all(real[k] == (1, 0, {}, []) for k in GATES), real
    print('Originale · 20 Paare · 3240 Positionen · 20 offen · keine Rasterfehler')
    fake = deepcopy(inputs)
    for area, rows in fake.items():
        for r in rows:
            r[10:13] = [r[8], 'Kies', 'trocken']
    report = check(plan, fake)
    assert all(report[k] == (0,162,{},[]) for k in GATES)
    pair = {a: [r for r in fake[a] if r[0]=='P14'] for a in plan['P14']}
    def status(data):
        return check(plan, data, 'P14')['P14'][0]
    assert status({'a05':pair['a05']}) == 1
    assert status({}) == 1
    for d, t, col, val, expected in [
        (0,0,10,'',1), (0,0,11,'',1), (0,0,12,'',1), (0,0,10,'NaN',2),
        (0,-16,10,'7.99',2), (0,16,11,'Sand',2), (0,16,12,'See',2),
        (24,0,10,'7.99',2), (24,0,9,'',2), (24,0,8,'9',2),
        (4,0,5,'4458.9917',2), (0,0,6,'1664',2), (4,0,2,'5',2),
        (0,0,10,'8,0000',0), (28,0,10,'9',0), (4,8,11,'Sand',0)]:
        data=deepcopy(pair)
        row=next(r for r in data['a09'] if r[2:4]==[str(d),str(t)])
        row[col]=val
        assert status(data)==expected,(d,t,col,val)
    data = deepcopy(pair)
    data['a09'].pop()
    assert status(data)==1
    data['a09'].append(data['a09'][0])
    assert status(data)==2
    print('Synthetisch · 20 vollständige Paare · 20 Varianten auf P14 bestanden')
