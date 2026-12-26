extends Node3D

var meshes := {}
var layers := {}

@export var a04_land: String
@export var a04_inventar: bool

func _ready():
	var form = JSON.parse_string(a04_land)
	a04_flaeche(form[0],true)
	a04_flaeche(form[1],false)
	if not a04_inventar:
		return
	var path = scene_file_path.get_basename() + ".json"
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	for row in data:
		var layer = row[9]
		if not layers.has(layer):
			var part = Node3D.new()
			part.name = "a04_" + layer
			add_child(part)
			layers[layer] = part
		var parent = layers[layer]
		var point = Vector3(row[1],row[2],row[3])
		var size = Vector3(row[4],row[5],row[6])
		match row[0]:
			"text":
				var label = Label3D.new()
				parent.add_child(label)
				label.position = point
				label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				label.visibility_range_end = 55
				label.text = row[8]
				label.font_size = 40
				label.pixel_size = size.x
				label.modulate = Color("ffe6a3")
				label.outline_size = 8
				label.outline_modulate = Color("271916")
				label.shaded = false
			_:
				var item = MeshInstance3D.new()
				parent.add_child(item)
				item.mesh = a04_shape(row[0], row[8])
				item.position = point
				if row[0] == "wheel":
					item.rotation.z = row[7]
				else:
					item.rotation.y = row[7]
				item.scale = size
				item.visibility_range_end = 48 if layer == "Details" else (160 if layer == "Forst" else 0)
				if row[10]:
					var body = StaticBody3D.new()
					parent.add_child(body)
					body.position = point
					var col = CollisionShape3D.new()
					col.shape = BoxShape3D.new()
					col.shape.size = size
					body.add_child(col)

func a04_shape(kind, paint):
	var key = kind + paint
	if not meshes.has(key):
		var mesh
		if kind in ["pine","disc"]:
			mesh = CylinderMesh.new()
			mesh.height = 1
			mesh.radial_segments = 8
			mesh.rings = 0
			if kind == "pine":
				mesh.top_radius = 0
		else:
			mesh = BoxMesh.new()
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(paint)
		mat.roughness = 0.94
		if paint in ["292e39","d59743"]:
			mat.metallic = .48
			mat.roughness = .39
		if paint in ["503327","b78150"]:
			mat.roughness = .72
		if paint in ["ffd65e","ffbb56","ffbd64"]:
			mat.emission_enabled = true
			mat.emission = Color(paint)
			mat.emission_energy_multiplier = 1.4 if paint=="ffbd64" else 1.0
		mesh.material = mat
		meshes[key] = mesh
	return meshes[key]

func a04_details(reduziert):
	if layers.has("Details"):
		layers.Details.visible = not reduziert

func a04_flaeche(polygone, boden):
	if polygone.is_empty():
		return
	var builder = SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in polygone:
		var kontur = PackedVector2Array()
		for p in ring:
			kontur.push_back(Vector2(p[0],p[2]))
		var indices = Geometry2D.triangulate_polygon(kontur)
		if indices.is_empty():
			push_error("A04 Polygon " + name + str(ring))
		for i in range(0,indices.size(),3):
			for j in [0,1,2]:
				var p = ring[indices[i+j]]
				var farbe = Color("b99060")
				if boden:
					farbe = Color("768850").lerp(Color("776e63"),clampf((p[1]-36)/80,0,1))
				builder.set_color(farbe)
				builder.add_vertex(Vector3(p[0],p[1],p[2]))
	builder.generate_normals()
	var ding = MeshInstance3D.new()
	ding.name = "a04_boden" if boden else "a04_weg"
	ding.mesh = builder.commit()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ding.material_override = mat
	add_child(ding)
	if boden:
		var body = StaticBody3D.new()
		body.name = "a04_grund"
		add_child(body)
		var col = CollisionShape3D.new()
		var box = ding.get_aabb()
		if box.position.x<=-6400 and box.position.z in [256.0,512.0]:
			# Ebene Naht in kleinen Dreiecken, keine doppelten Flächen.
			var faces = ding.mesh.get_faces()
			var neu = PackedVector3Array()
			for i in range(0,faces.size(),3):
				var a=faces[i]
				var b=faces[i+1]
				var c=faces[i+2]
				var mittel=(a+b+c)/3.0
				if mittel.x > -6336 or abs(mittel.z-512)>64:
					neu.append_array([a,b,c])
			var werte = [box.position.x]
			for i in 21:
				var x=-6417.6435+i*4
				if x>box.position.x+.001 and x<minf(-6336,box.end.x):
					werte.append(x)
			werte.append(minf(-6336,box.end.x))
			var z0 = 448 if box.position.z==256 else 512
			for i in range(1,werte.size()):
				for j in range(z0,z0+64,4):
					var a=Vector3(werte[i-1],45,j)
					var b=Vector3(werte[i],45,j)
					var c=Vector3(werte[i],45,j+4)
					var d=Vector3(werte[i-1],45,j+4)
					neu.append_array([a,b,c,a,c,d])
			col.shape = ConcavePolygonShape3D.new()
			col.shape.set_faces(neu)
		else:
			col.shape = ding.mesh.create_trimesh_shape()
		col.shape.backface_collision = true
		body.add_child(col)
