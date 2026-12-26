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
	a12_surfaces(rows.faces)
	if name in ["a12_134_30","a12_133_31","a12_133_30","a12_135_52","a12_130_61","a12_131_61","a12_143_45"]:
		preload("a12_innen.gd").new().populate(self)
	for sign_data in rows.signs:
		signboard(sign_data[3],Vector3(sign_data[0],sign_data[1],sign_data[2]))
	for row in rows.objects:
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
		npc.position = Vector3(15,1.06,-13)
		for s in [-1,1]:
			part(npc,Vector3(.14*s,.31,0),Vector3(.21,.62,.27),"302937")
			part(npc,Vector3(.33*s,1,0),Vector3(.16,.64,.28),"14575a")
		part(npc,Vector3(0,.98,0),Vector3(.53,.8,.42),"14575a")
		part(npc,Vector3(0,1.56,0),Vector3(.41,.44,.41),"ce8a60")
		part(npc,Vector3(0,1.81,0),Vector3(.55,.18,.52),"952e20")
	elif name == "a12_142_45":
		signboard("↖  Wellenfels",Vector3(-7,3.7,-2.86))

func signboard(title: String,pos: Vector3):
	var label := Label3D.new()
	label.position = pos
	label.visibility_range_end = 58
	label.outline_size = 10
	label.outline_modulate = Color("142e34")
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	if title.begins_with("◇ Zollhaus"):
		label.position += Vector3(0,.18,.87)
	elif title.begins_with("Wellenfels"):
		label.position.z += .65
	elif title.begins_with("Glasruine ·"):
		label.position+=Vector3(5.8,.9,-1.15)
	elif title.begins_with("↙"):
		label.position.x += 6.5
		label.text="↙ Südklippen   ·   Ostkap ↘   ·   Graustein ↑"
	
	label.text = title
	label.font_size = 56
	label.pixel_size = .007 if pos.x>0 else .0085
	if title.begins_with("↙") or title.begins_with("Glasruine ·"):
		label.pixel_size=.007
	label.modulate = Color("fff0bc")
	add_child(label)

func a12_surfaces(faces: Array):
	var groups := {}
	var solids := PackedVector3Array()
	for face in faces:
		var tint: String = face[0]
		if not groups.has(tint):
			groups[tint] = []
		var polygon := PackedVector3Array()
		for pt in face[2]:
			polygon.append(Vector3(pt[0],pt[1],pt[2]))
		for i in range(1,polygon.size()-1):
			var tri := PackedVector3Array([polygon[0],polygon[i],polygon[i+1]])
			if (tri[1]-tri[0]).cross(tri[2]-tri[0]).length_squared()<0.00000001:
				continue
			groups[tint].append_array(Array(tri))
			if face[1]:
				solids.append_array(tri)
	for tint in groups:
		if groups[tint].is_empty():
			continue
		var builder := SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in groups[tint]:
			builder.add_vertex(v)
		builder.generate_normals()
		var node := MeshInstance3D.new()
		node.mesh = builder.commit()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		node.material_override = mat
		get_node("a12_weg" if tint=="d6b780" else "a12_boden").add_child(node)
	if not solids.is_empty():
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(solids)
		var collider := CollisionShape3D.new()
		collider.shape = shape
		var body := StaticBody3D.new()
		body.add_child(collider)
		$a12_boden.add_child(body)
