extends Node3D

@export var a09_parts: Array

const A09_KIT = preload("a09_innen.gd")

func _ready():
	var kit := A09_KIT.new()
	var surface := StaticBody3D.new()
	surface.name = "a09_grund"
	add_child(surface)
	var all_faces := PackedVector3Array()
	for i in [0,1,3,4]:
		var raw: Array = a09_parts[i]
		if raw.is_empty(): continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in range(0,raw.size(),3):
			var point := Vector3(raw[j],raw[j+1],raw[j+2])
			st.add_vertex(point)
			if i!=4: all_faces.append(point)
		st.generate_normals()
		var mesh := MeshInstance3D.new()
		mesh.name = ["a09_strasse","a09_land","","a09_platz","a09_wasser"][i]
		mesh.mesh = st.commit()
		mesh.material_override = a09_mat(["c8a570","788852","","bda27a","25788a"][i])
		surface.add_child(mesh)
	if not all_faces.is_empty():
		var hit := CollisionShape3D.new()
		if name == "a09_6_17" or name == "a09_29_17":
			# One flat collision across the pavement and both shoulders.
			var p14 := name == "a09_6_17"
			var x := -8832 if p14 else -2944
			var y := 8 if p14 else 14
			var a := Vector3(x-128,y,-4753.0083)
			var b := Vector3(x+128,y,-4753.0083)
			var c := Vector3(x+128,y,-4608)
			var d := Vector3(x-128,y,-4608)
			all_faces = PackedVector3Array([a,b,c,a,c,d])
		elif name == "a09_27_30":
			# Volle, trockene 256-m-Zelle auf Y 8. Keine Belagskanten in der Physik.
			var nw := Vector3(-3584,8,-1536)
			var ne := Vector3(-3328,8,-1536)
			var se := Vector3(-3328,8,-1280)
			var sw := Vector3(-3584,8,-1280)
			all_faces = PackedVector3Array([nw,ne,se,nw,se,sw])
		hit.shape = ConcavePolygonShape3D.new()
		hit.shape.set_faces(all_faces)
		surface.add_child(hit)
	for item in a09_parts[2]:
		var p := Vector3(item[0],item[1],item[2])
		var size_m := Vector3(item[3],item[4],item[5])
		var id: String = item[7]
		var body := StaticBody3D.new()
		body.name = id
		add_child(body)
		body.position = p + Vector3.UP*size_m.y/2
		if id == "a09_haus_1_1":
			kit.house(body,id,size_m)
			continue
		var hit := CollisionShape3D.new()
		hit.shape = BoxShape3D.new()
		hit.shape.size = size_m
		body.add_child(hit)
		a09_box(body,Vector3.ZERO,size_m,item[6])
		if id.begins_with("a09_schild_"):
			var sign := Label3D.new()
			sign.text = ["Iscalena   /   Werft\nNW Cindaro  ·  NO Nacreva","Nacreva   /   Hafenmarkt\nNW Iscalena  ·  SO Caldris\nSW Hafenmarkt  ·  O Marktwaage","Kranichhof   /   Fürstensitz\nNW Wegehaus  ·  SW Relais  ·  SO Serevia","Relais   /   Hofreiter\nSW Caldris  ·  NO Kranichhof","Caldris   /   Speicher\nS Kai  ·  NW Nacreva  ·  NO Relais"][int(id.right(1))]
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sign.font_size = 34
			sign.modulate = Color("ffe7a8")
			sign.outline_modulate = Color("123a44")
			sign.outline_size = 11
			sign.pixel_size = .006
			sign.visibility_range_end = 75
			sign.position.y = 1.5
			body.add_child(sign)
		elif id.begins_with("a09_typ_0"):
			kit.piece(body,Vector3(0,.68,0),Vector3(2.8,.22,1.3),"ae7a45")
			for side in [-1,1]:
				a09_box(body,Vector3(side*1.22,1.2,0),Vector3(0.24,2.7,2.8),"75432d").rotation.z = -side*0.19
		elif id.begins_with("a09_typ_1"):
			kit.stall(body,size_m.x)
		elif id.begins_with("a09_haus"):
			kit.house(body,id,size_m)
		elif id=="a09_posttisch":
			a09_box(body,Vector3(0,1.6,.35),Vector3(2.8,2,.15),"184e50")
			for side in [-1,1]:
				a09_box(body,Vector3(side*.47,1.6,.23),Vector3(1.13,.14,.1),"ffca53").rotation.z = side*.48
			a09_box(body,Vector3(-.07,1.66,.18),Vector3(.12,.95,.12),"ffca53")
			a09_box(body,Vector3(.14,2.08,.18),Vector3(.51,.12,.12),"ffca53")

func a09_mat(tint: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	return m

func a09_box(parent: Node3D, p: Vector3, s: Vector3, tint: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = BoxMesh.new()
	node.mesh.size = s
	node.material_override = a09_mat(tint)
	parent.add_child(node)
	node.position = p
	return node

