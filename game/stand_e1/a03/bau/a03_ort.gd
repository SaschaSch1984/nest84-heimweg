extends Node3D
var a03_mara := Node3D.new()
var a03_brief: Array

func _ready():
	a03_brief = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("a03_meldung.json")))
	a03_mara.name = "a03_Mara"
	add_child(a03_mara)
	for part in [[0,.82,.59,.95,.42,"236060"],[0,1.52,.4,.45,.4,"c38d64"],[0,1.76,.49,.19,.48,"762c24"],[0,1.29,.62,.12,.45,"efa347"],[-.15,.22,.21,.44,.28,"47312b"],[.15,.22,.21,.44,.28,"47312b"]]:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(part[2],part[3],part[4])
		m.material_override = StandardMaterial3D.new()
		m.material_override.albedo_color = Color(part[5])
		m.position = Vector3(part[0],part[1],0)
		a03_mara.add_child(m)
	a03_schicht(10)

func a03_schicht(stunde:int):
	a03_mara.position = Vector3(-6,56,-262.3) if stunde>=6 and stunde<18 else Vector3(12,56,-257)

func a03_details(voll:bool):
	for cell in get_children():
		if cell.has_node("a03_Details"):
			cell.get_node("a03_Details").visible = voll

func a03_am_pult(welt:Vector3)->bool:
	var p := to_local(welt)
	return absf(p.x+6)<1.9 and absf(p.y-56)<.6 and p.z>-260.5 and p.z< -258.4

func a03_abholen(welt:Vector3,tag:int)->String:
	if not a03_am_pult(welt): return ""
	var antwort := "Heute liegt keine Meldung vor."
	for brief in a03_brief:
		if tag>=brief.tag: antwort = brief.text
	return antwort
