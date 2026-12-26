"""Check the project, exports, pack fixture and both catalogs against one baseline."""
from pathlib import Path
import json
import re
root = Path(__file__).resolve().parents[1]
def read(path):
    return (root / path).read_text(encoding="utf-8")
def data(path):
    return json.loads(read(path))
def require(ok, message):
    if not ok:
        raise SystemExit("Baseline mismatch - " + message)
spec = data("integration/baseline.json")
version = spec["version"]
require('config/version="' + version + '"' in read("game/project.godot").splitlines(), "Godot version")
require(re.findall(r'application/(?:file|product)_version="(.*?)"', read("game/export_presets.cfg")) == [version + ".0"] * 2, "desktop version")
require('var FILE="user://' + spec["save"] + '1.sav"' in read("game/main.gd"), "save prefix")
require(version in read("PROJEKTSTAND.md").splitlines()[0], "development notes")
require(version in read("ANLEITUNG.txt").splitlines()[1], "user guide")
arm = spec["armory"]
catalog = data("game/arsenal/catalog.json")
keys = [d["key"] for d in catalog]
require(len(keys) == len(set(keys)) == arm["designs"], "armory designs")
require(keys == data("game/arsenal/plans.json")["bases"], "blueprint order")
require(len(data("game/arsenal/materials.json")["materials"]) == arm["materials"], "material catalog")
pack = data("Pakete/mondhain.json")
require(pack["format"] == spec["format"] and pack["id"] == spec["fixture"]["id"], "example pack")
for name in ("enemies", "gear"):
    require(len(pack[name]) == spec["fixture"][name], name)
require(all(d["template"] in keys[:arm["pack_templates"]] for d in pack["gear"]), "pack templates")
for script in ("evolution89", "evolution_ui", "ecology/diet", "ecology/lineages", "arsenal/arsenal"):
    require((root / "game" / (script + ".gd")).is_file(), script)
for test in ("evo_ui89", "evolution89", "subspecies89", "materials89", "materials_test"):
    require((root / "qa" / (test + ".gd")).is_file() and test in read("scripts/ci-test.sh").split(), test)
print("Heimweg", version, "·", spec["format"], "· baseline OK")
