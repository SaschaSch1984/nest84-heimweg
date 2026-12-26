"""Generate disposable authored districts and exercise both directions of all seams."""
import json, math, os, shutil, subprocess, tempfile
from pathlib import Path
src = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix="heim-test.",dir="/tmp") as name:
    temp = Path(name)
    game = temp / "game"
    shutil.copytree(src/"game",game)
    shutil.copytree(src/"Pakete",temp/"Pakete")
    for p in (game/"arvenna").glob("a??/region.json"):
        row = json.loads(p.read_text())
        d = p.parent/"bau"
        # Exclude existing work entirely from this disposable fixture.
        if d.exists():
            shutil.rmtree(d)
        (d/"cells").mkdir(parents=True)
        proof = {"id":row["id"], "origin_m":row["origin_m"],
                 "schema":"arvenna.entwurf/1","plan_id":"HW-ARV-01",
                 "gate_ready":[g["id"] for g in row["gates"]],"cells":[]}
        src_header='[gd_scene format=3]\n\n[node name="Test" type="Node3D"]\n'
        (d/"region.tscn").write_text(src_header)
        used=set()
        for g in row["gates"]:
            grid = tuple(math.floor(n/256) for n in g["world_m"])
            assert grid not in used
            used.add(grid)
            f = '%s_%s.tscn' % (row['id'],g['id'])
            proof['cells'].append({'grid':grid,'file':f})
            x,z=g['xz']
            dx,dz=g['outward']
            (d/"cells"/f).write_text(src_header.replace('"Test"', '"'+g["id"]+'"')+
                f'position = Vector3({x}, {g["y"]}, {z})\n\n'+
                '[node name="Inland" type="Node3D" parent="."]\n'+
                f'position = Vector3({-dx*12}, 0, {-dz*12})\n')
        # A missing remote cell is out of range and must never be read.
        proof["cells"].append({"grid":[500,500],"file":row["id"]+"_remote.tscn"})
        (d/"inhalt.json").write_text(json.dumps(proof))
    env=dict(os.environ,XDG_DATA_HOME=name,XDG_CONFIG_HOME=name+'/cfg',XDG_CACHE_HOME=name+'/cache')
    cmd=['godot','--headless','--audio-driver','Dummy','--path',str(game)]
    if not (game/".godot"/"imported").exists():
        subprocess.run(cmd+['--import'],check=True,env=env,timeout=240)
    subprocess.run(cmd+['--script',str(src/'qa'/'regions816.gd')],check=True,env=env,timeout=240)
