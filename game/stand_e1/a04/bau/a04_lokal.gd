extends Node3D
signal a04_ereignis(id)
var daten
var eda = Node3D.new()

func _ready():
	daten = JSON.parse_string(FileAccess.get_file_as_string(scene_file_path.get_base_dir().path_join("inhalt.json")))
	add_child(eda)
	eda.name = "a04_eda"
	for row in [[0,.63,0,.61,1.18,.43,"225856"],[0,1.42,0,.42,.46,.39,"d69769"],[0,1.68,0,.5,.18,.49,"773a23"],[0,.74,-.23,.47,.69,.04,"ebce91"],[-.36,1,0,.15,.54,.27,"b67046"],[.36,1,0,.15,.54,.27,"b67046"],[-.11,1.45,-.2,.06,.05,.04,"322735"],[.11,1.45,-.2,.06,.05,.04,"322735"]]:
		var part = MeshInstance3D.new()
		eda.add_child(part)
		part.mesh = BoxMesh.new()
		part.mesh.size = Vector3(row[3],row[4],row[5])
		part.position = Vector3(row[0],row[1],row[2])
		part.mesh.material = StandardMaterial3D.new()
		part.mesh.material.albedo_color = Color(row[6])
	a04_stunde(12)

func a04_stunde(h):
	var xz = daten.hooks[1].schedule[0 if h>=6 and h<20 else 1].xz
	eda.position = Vector3(xz[0],36,xz[1])

func a04_nahe(p):
	var local = to_local(p)
	if local.distance_to(Vector3(-1284,36,752)) < 2.8:
		return 0
	if local.distance_to(eda.position)<3.1 and local.z<762.5 and local.z>756.3:
		return 1
	return -1

func a04_lesen(p):
	var i = a04_nahe(p)
	if i<0:
		return ""
	a04_ereignis.emit(daten.hooks[i].event)
	return daten.dialogues[i].text
