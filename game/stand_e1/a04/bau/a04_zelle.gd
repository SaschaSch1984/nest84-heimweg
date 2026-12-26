extends Node3D

var meshes := {}
var layers := {}

func _ready():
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
				label.rotation.y = PI
				label.text = row[8]
				label.font_size = 40
				label.pixel_size = size.x
				label.modulate = Color("ffe6a3")
			"light":
				var lamp = OmniLight3D.new()
				parent.add_child(lamp)
				lamp.position = point
				lamp.omni_range = 8
				lamp.light_color = Color("ffaf49")
				lamp.light_energy = 4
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
				if row[10] or point.y < 0:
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
		if paint in ["ffd65e","ffbb56"]:
			mat.emission_enabled = true
			mat.emission = Color(paint)
		mesh.material = mat
		meshes[key] = mesh
	return meshes[key]

func a04_details(reduziert):
	if layers.has("Details"):
		layers.Details.visible = not reduziert
