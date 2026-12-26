extends Node3D

var meshes := {}

func part(parent: Node3D, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	var key := str(size) + tint
	if not meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		mesh.material = mat
		meshes[key] = mesh
	var node := MeshInstance3D.new()
	node.mesh = meshes[key]
	node.position = pos
	parent.add_child(node)
	return node

func _ready():
	for k in ["bau","boden","detail","weg","kai","dach","navigation"]:
		var group := Node3D.new()
		group.name = "a12_" + k
		add_child(group)
	var rows = JSON.parse_string(FileAccess.get_file_as_string(scene_file_path.get_basename()+".json"))
	for row in rows:
		var parent := get_node("a12_"+row[0])
		var pos := Vector3(row[1],row[2],row[3])
		var size := Vector3(row[4],row[5],row[6])
		var node := part(parent,pos,size,row[7])
		node.rotation_degrees = Vector3(0,row[9],row[10])
		if row[0]=="detail":
			node.visibility_range_end = 65
		if row[8]:
			var body := StaticBody3D.new()
			body.position = pos
			var col := CollisionShape3D.new()
			col.shape = BoxShape3D.new()
			col.shape.size = size
			body.add_child(col)
			parent.add_child(body)
	if name == "a12_143_45":
		signboard("◇  Zollhaus · Kartenprüfung",Vector3(15,4.27,-6.32))
		var npc := Node3D.new()
		npc.name = "a12_mara"
		add_child(npc)
		for s in [-1,1]:
			part(npc,Vector3(.14*s,.31,0),Vector3(.21,.62,.27),"302937")
			part(npc,Vector3(.33*s,1,0),Vector3(.16,.64,.28),"14575a")
		part(npc,Vector3(0,.98,0),Vector3(.53,.8,.42),"14575a")
		part(npc,Vector3(0,1.56,0),Vector3(.41,.44,.41),"ce8a60")
		part(npc,Vector3(0,1.81,0),Vector3(.55,.18,.52),"952e20")
	else:
		signboard("↖  Wellenfels",Vector3(-7,3.7,-2.86))

func signboard(title: String,pos: Vector3):
	var label := Label3D.new()
	label.position = pos
	label.text = title
	label.font_size = 56
	label.pixel_size = .007 if pos.x>0 else .013
	label.modulate = Color("fff0bc")
	add_child(label)
