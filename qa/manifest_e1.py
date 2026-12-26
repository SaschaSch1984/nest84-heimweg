"""Reproduce E1 scene/manifest checks. Requires Godot 4.8 Standard on PATH.

Run python3 qa/manifest_e1.py [--json] from an unpacked source project.
Only the 12 E1 directories are copied into a temporary test project. This
tests self-containment and uses no campaign profile. Counts describe nodes
inside cell instances after _ready, excluding region-level NPCs and labels.
Overhangs are conservative X/Z projections of transformed bounding boxes.
They are diagnostics for future streaming, not tests of district boundaries.
--json also reports ray hits. For A04 the columns are path ID, segment
number (one-based), reverse (1 or 0) and hit XYZ, horizontal rays at Y37.
A05, A06, A09 and A11 use sample XZ positions with downward hits in XYZ.
A ray at one elevation does not certify character or wagon clearance.
"""
from pathlib import Path
from collections import Counter
import json
import hashlib
import re
import sys
import os
import tempfile
import subprocess
import shutil

BASE = Path(__file__).resolve().parents[1]
FOLDER = BASE / "game/arvenna"
TOLERANCE = .02


def check(ok, *message):
    if not ok:
        raise ValueError(" ".join(str(x) for x in message))


def data(p):
    return json.loads(p.read_text(encoding="utf-8"))


def cell_info(spec):
    """E1 read-only compatibility. The original data in the game stays intact."""
    if isinstance(spec, str):
        filename, grid = spec, None
    else:
        filename = spec.get("scene") or spec.get("path")
        grid = spec.get("grid", spec.get("index"))
    check(re.fullmatch(r"cells/a\d\d_\w+\.tscn", filename), filename)
    if grid is None:
        # Only A03, A06, A08 and A12 encode indices in filenames.
        # A05's unsigned filenames are not a source for its negative indices.
        check(filename[6:9] in ("a03", "a06", "a08", "a12"), filename)
        grid = [int(x.replace("m", "-")) for x in re.findall(r"_(m?\d+)", filename)]
    check(len(grid) == 2 and all(type(v) is int for v in grid), filename, grid)
    return filename, tuple(grid)


def geometry():
    with tempfile.TemporaryDirectory(prefix="heim-test.") as tmp:
        path = Path(tmp) / "game"
        path.mkdir()
        (path / "project.godot").write_text(
            'config_version=5\n[application]\nconfig/name="E1-Audit"\n', encoding="utf-8")
        for i in range(1, 13):
            segment = "a%02d/bau" % i
            shutil.copytree(FOLDER / segment, path / "arvenna" / segment)
        env = dict(os.environ, XDG_DATA_HOME=tmp + '/data', XDG_CONFIG_HOME=tmp + '/config',
                   XDG_CACHE_HOME=tmp + '/cache', HOME=tmp)
        proc = subprocess.run(["godot", "--headless", "--audio-driver", "Dummy",
                               "--path", str(path), "--script", str(Path(__file__).with_suffix('.gd').resolve())],
                              env=env, encoding="utf-8", stderr=subprocess.STDOUT,
                              stdout=subprocess.PIPE, timeout=120)
        errors = [l for l in proc.stdout.splitlines() if 'ERROR:' in l]
        check(proc.returncode == 0 and not errors, "Godot", proc.returncode, errors[:5])
        return [s.split('\t') for s in proc.stdout.splitlines() if '\t' in s]


def audit(district, readings):
    code = district['id']
    folder = FOLDER / code
    src = folder / 'region.json'
    check(hashlib.sha256(src.read_bytes()).hexdigest() == district['sha256'], code, "contract")
    plan = data(src)
    doc = data(folder / "bau/inhalt.json")
    check(doc.get("schema") == "arvenna.entwurf/1" and doc.get("plan_id") == "HW-ARV-01" and
          code == doc["id"] == plan["id"] and
          doc['origin_m'] == plan['origin_m'] == district['origin_m'], code, "origin or ID")
    ox, oz = doc['origin_m']
    cells = dict(cell_info(spec) for spec in doc['cells'])
    actual = {'cells/' + p.name for p in (folder / 'bau/cells').glob('*.tscn')}
    check(set(cells) == actual and len(set(cells.values())) == len(cells) == len(doc['cells']),
          code, "repeated or missing files or indices")
    stations = {e['id']: e['xz'] for e in plan['places']}
    for p in doc["places"]:
        check(p['id'] not in stations or p['xz'] == stations[p['id']], code, p['id'], 'displaced')
    keys = []
    for field in ("places", "paths", "blocks", "cells", "hooks", "dialogues"):
        ids = [r['id'] for r in doc[field] if isinstance(r, dict) and 'id' in r]
        check(len(ids) == len(set(ids)), code, 'duplicate within', field)
        keys.extend(ids)
    encountered = {}
    boxes = []
    root = False
    rays = []
    for line in readings:
        if line[1] != code:
            continue
        if line[0] == "ROOT":
            check(not root and line[2] == "true" and sorted(json.loads(line[3])) == sorted(cells),
                  code, "non-neutral region root or wrong instances")
            root = True
        elif line[0] == "RAYS":
            rays = json.loads(line[2])
        elif line[0] == "CELL":
            encountered[line[2]] = {'grid': cells[line[2]], 'local_position': json.loads(line[3])}
        elif line[0] == "BOX":
            filename, kind, node, corners = line[2:]
            minimum_x, _, minimum_z, maximum_x, _, maximum_z = json.loads(corners)
            gx, gz = cells[filename]
            # Each node is already in local district space. Apply its origin once.
            x, z = gx * 256 - ox, gz * 256 - oz
            excess = max(0, x - minimum_x, z - minimum_z, maximum_x - (x + 256), maximum_z - (z + 256))
            boxes.append((excess, filename, kind, node))
    check(root and set(encountered) == set(cells) and
          {f for _, f, _, _ in boxes} == set(cells), code, "missing or empty cell")
    report = {"cells": encountered, "rays": rays,
              "reused_across_tables": sorted(k for k, count in Counter(keys).items() if count > 1)}
    for kind in ('mesh', 'shape', 'batch'):
        subset = [row for row in boxes if row[2] == kind]
        over = [row for row in subset if row[0] > TOLERANCE]
        info = {"nodes": len(subset), "overhangs": len(over), "maximum_m": 0.0}
        if over:
            ex, filename, _, node = max(over)
            info.update(maximum_m=round(ex, 3), example_cell=filename, example_node=node,
                        affected_cells=sorted({r[1] for r in over}))
        report[kind] = info
    return report


if __name__ == '__main__':
    rows = geometry()
    index = data(FOLDER / "index.json")
    result = {d["id"]: audit(d, rows) for d in index["districts"]}
    check(len(result) == 12, "expected 12 regions")
    if "--json" in sys.argv:
        print(json.dumps(result, indent=2, ensure_ascii=False))
    else:
        print("E1 · cells · mesh overhangs/nodes · shape overhangs/nodes · max XZ overhang (metres)")
        for code, report in result.items():
            a, b = report["mesh"], report["shape"]
            print(code, len(report["cells"]), f"{a['overhangs']}/{a['nodes']}",
                  f"{b['overhangs']}/{b['nodes']}", max(a['maximum_m'], b['maximum_m']))
