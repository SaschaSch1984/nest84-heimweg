extends Node3D

var a06_data: Dictionary
var a06_lene := Node3D.new()

func _ready():
	var path: String = get_script().resource_path.get_base_dir().path_join("inhalt.json")
	a06_data = JSON.parse_string(FileAccess.get_file_as_string(path))
	a06_lene.name = "a06_Lene"
	add_child(a06_lene)
	for item in [[0,.76,0,.53,.94,.4,"296955"],[0,1.46,0,.39,.45,.39,"da9668"],[0,1.67,0,.47,.21,.46,"633427"],[0,.83,.21,.42,.64,.04,"f3c585"],[0,1.25,0,.54,.12,.43,"bc4827"]]:
		a06_part(item)
	for s in [-1,1]:
		a06_part([s*.14,.16,0,.19,.32,.28,"51322c"])
		a06_part([s*.33,.97,0,.15,.54,.23,"f9d59b"])
		a06_part([s*.09,1.48,.20,.045,.06,.02,"362728"])
	a06_hour(9)

func a06_part(item):
	var piece := MeshInstance3D.new()
	piece.mesh = BoxMesh.new()
	piece.mesh.size = Vector3(item[3],item[4],item[5])
	piece.mesh.material = StandardMaterial3D.new()
	piece.mesh.material.albedo_color = Color(item[6])
	piece.position = Vector3(item[0],item[1],item[2])
	a06_lene.add_child(piece)

func a06_hour(hour: int):
	var r: Dictionary = a06_data.resident
	var n := 0
	for i in r.hours.size():
		if hour >= r.hours[i]:
			n = i
	a06_lene.position = Vector3(r.xz[n][0],r.y[n],r.xz[n][1])

func a06_low(low: bool):
	for cell in get_children():
		if cell.has_node("a06_Details"):
			cell.get_node("a06_Details").visible = not low

func a06_near(p: Vector3) -> String:
	var distance := 1.8
	var id := ""
	for h in a06_data.hooks:
		var d := p.distance_to(Vector3(h.xz[0],h.y,h.xz[1]))
		if absf(p.y-h.y) < 0.55 and d < distance:
			id = h.id
			distance = d
	if p.distance_to(a06_lene.position) < distance:
		id = "a06_lene"
	return id

func a06_read(id: String) -> String:
	for row in a06_data.dialogues:
		if row.key == ["a06", "dialogues", id]:
			return row.text
	return ""
