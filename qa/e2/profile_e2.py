#!/usr/bin/env python3
"""Read-only E2 grid checks. No geometry, save or release changes."""
import argparse
import csv
import hashlib
import io
import json
import re
import sys
import zipfile
from contextlib import nullcontext
from decimal import Decimal
from pathlib import Path

FIELDS = 'gate area depth_m lateral_m world_x world_z local_x local_z gate_y road_target_y measured_y surface water remarks'.split()
AREAS = ['a%02d' % i for i in range(1, 13)]
GATES = ['P%02d' % i for i in range(1, 21)]
GRID = {(d, t) for d in range(0, 33, 4) for t in range(-16, 17, 4)}
LIMIT = 2 * 1024 * 1024


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def number(s):
    require(re.fullmatch(r'[+-]?\d{1,8}(?:[.,]\d{1,12})?', s), 'Ungültige Zahl ' + repr(s[:40]))
    return Decimal(s.replace(',', '.'))


def contracts(root):
    index = json.loads((root / 'index.json').read_bytes())
    areas = {r['id']: r for r in index['districts']}
    require(index['id'] == 'HW-ARV-01' and sorted(areas) == AREAS, 'Plan unvollständig')
    gates = {k: {} for k in GATES}
    for area in AREAS:
        data = (root / area / 'region.json').read_bytes()
        require(hashlib.sha256(data).hexdigest() == areas[area]['sha256'], area + ' Vertrags-Hash')
        doc = json.loads(data, parse_float=Decimal)
        ox, oz = doc['origin_m']
        require(doc['id'] == area and doc['origin_m'] == areas[area]['origin_m'], area + ' Ursprung')
        for g in doc['gates']:
            k = g['id']
            x, z = g['xz']
            require(area not in gates[k] and [x + ox, z + oz] == g['world_m'], k + ' Ursprung oder Duplikat')
            require(g['outward'] in ([0,1],[0,-1],[1,0],[-1,0]), k + ' Richtung')
            require((g['width'], g['straight_m'], g['clear_half_width_m']) == (6,24,6), k + ' Maße')
            gates[k][area] = g
    for k, pair in gates.items():
        require(len(pair) == 2, k + ' Seitenanzahl')
        for area, g in pair.items():
            other = pair[g['to']]
            require(g['to'] != area and other['to'] == area and
                    other['outward'] == [-n for n in g['outward']] and
                    other['world_m'] == g['world_m'] and other['y'] == g['y'], k + ' Gegenrichtung')
    return gates


def read_files(source, areas):
    result = {}
    with (nullcontext(None) if source.is_dir() else zipfile.ZipFile(source)) as z:
        for a in areas:
            name = 'Auftraege/' + a.upper() + '/Profile.csv'
            if z is None:
                f = source / name
                if not f.exists():
                    continue
                require(f.is_file() and f.stat().st_size <= LIMIT, name + ' Dateityp oder Größe')
                data = f.read_bytes()
            else:
                count = z.namelist().count(name)
                if not count:
                    continue
                require(count == 1 and z.getinfo(name).file_size <= LIMIT, name + ' mehrfach oder zu groß')
                data = z.read(name)
            reader = csv.reader(io.StringIO(data.decode('utf-8-sig')), delimiter=';', strict=True)
            require(next(reader, None) == FIELDS, name + ' Kopfzeile')
            result[a] = [list(map(str.strip, row)) for row in reader if row]
    return result


def sample(row, area, g):
    require(len(row) == len(FIELDS) and row[1] == area, 'Spalten oder Gebiet')
    d, t = map(number, row[2:4])
    require((d, t) in GRID, 'Position außerhalb des 4-m-Rasters')
    i, j = g['outward']
    dx, dz = -i*d + abs(j)*t, -j*d + abs(i)*t
    for pos, col in [('world_m', 4), ('xz', 6)]:
        x, z = g[pos]
        require([number(row[col]), number(row[col+1])] == [x + dx, z + dz], pos + ' oder Richtung')
    require(number(row[8]) == g['y'], 'Torhöhe')
    road = d <= 24 and abs(t) <= 3
    require((number(row[9]) == g['y'] if road else not row[9]), 'Fahrbahn-Vorgabe')
    height = number(row[10]) if row[10] else None
    require(not road or height is None or height == g['y'], 'gemessene Fahrbahnhöhe')
    def token(s):
        return None if s.casefold() in ('','?','-','offen','unbekannt','n/a','null') else s.casefold()
    return (int(d), int(t)), (height, token(row[11]), token(row[12]))


def check(gates, rows, selected=None):
    ids = [selected] if selected else GATES
    by_gate = {k: {a: {} for a in gates[k]} for k in ids}
    issues = {k: [] for k in ids}
    for area, table in rows.items():
        for n, row in enumerate(table, 2):
            k = row[0]
            location = f'{area} Zeile {n} {k}'
            require(k in gates and area in gates[k], location + ' falsche Zuordnung')
            if k not in by_gate:
                continue
            try:
                key, value = sample(row, area, gates[k][area])
                bucket = by_gate[k][area]
                require(key not in bucket, 'doppelter Messpunkt')
                bucket[key] = value
            except ValueError as ex:
                issues[k].append(f'{location} · {ex}')
    report = {}
    for k, sides in by_gate.items():
        a, b = sides.values()
        for d, t in sorted(a.keys() & b.keys()):
            if d != 0:
                continue  # Inward offsets are distinct world positions.
            for field, v, w in zip(FIELDS[10:13], a[d,t], b[d,t]):
                if v is not None and w is not None and v != w:
                    issues[k].append(f'{k} · seitlich {t} m · {field} weicht ab')
        count = sum(None not in val for side in sides.values() for val in side.values())
        missing = {area: len(GRID - side.keys()) for area, side in sides.items() if GRID - side.keys()}
        status = 2 if issues[k] else 1 if count != 162 else 0
        report[k] = (status, count, missing, issues[k])
    return report


def main():
    parser = argparse.ArgumentParser(description='Arvenna E2 · Profilvergleich ohne Schreibzugriff')
    parser.add_argument('source', type=Path, help='Sakura-ZIP oder entpacktes Verzeichnis mit Auftraege/')
    parser.add_argument('--plan', type=Path, default=Path('game/arvenna'))
    parser.add_argument('--gate', choices=GATES, help='ein Übergang, etwa P14')
    args = parser.parse_args()
    print('Nur Profilvergleich. Keine Fahrprüfung und keine Freigabe.')
    gates = contracts(args.plan)
    rows = read_files(args.source, gates[args.gate] if args.gate else AREAS)
    report = check(gates, rows, args.gate)
    for k, (code, count, missing, problems) in report.items():
        state = ['KONSISTENT','OFFEN','ABWEICHUNG'][code]
        print(f'{k} {state} · {count}/162 vollständig' + (f' · fehlende Zeilen {missing}' if missing else ''))
        for p in problems[:5]:
            print('  ' + p)
        if len(problems) > 5:
            print('  +', len(problems) - 5, 'weitere')
    return max(r[0] for r in report.values())


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, TypeError, csv.Error, zipfile.BadZipFile, RuntimeError) as error:
        print('Eingabefehler', error, file=sys.stderr)
        sys.exit(2)
