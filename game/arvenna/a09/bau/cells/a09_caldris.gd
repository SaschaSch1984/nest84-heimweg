extends Node3D

var a09_meshes := {}
var a09_parts := {}
var a09_miro := Node3D.new()
var a09_data: Dictionary

func _ready():
	var folder := scene_file_path.get_base_dir()
	a09_data = JSON.parse_string(FileAccess.get_file_as_string(folder + "/../inhalt.json"))
	var forms: Array = JSON.parse_string(FileAccess.get_file_as_string(folder + "/a09_formen.json"))
	for f in forms:
		var group: String = f[0]
		if not a09_parts.has(group):
			var node := StaticBody3D.new()
			node.name = "a09_" + group
			add_child(node)
			a09_parts[group] = node
		var pos := Vector3(f[1][0], f[1][1], f[1][2])
		var size_m := Vector3(f[2][0], f[2][1], f[2][2])
		var mesh := a09_box(a09_parts[group], pos, size_m, f[3])
		mesh.rotation = Vector3(f[5], 0, f[6])
		if group == "detail":
			mesh.visibility_range_end = 90
		if f[4]:
			var hit := CollisionShape3D.new()
			hit.name = "a09_hit_" + str(mesh.get_index())
			hit.shape = BoxShape3D.new()
			hit.shape.size = size_m
			hit.position = pos
			hit.rotation = mesh.rotation
			a09_parts[group].add_child(hit)
	a09_miro.name = "a09_miro"
	add_child(a09_miro)
	a09_box(a09_miro, Vector3(0,0.55,0), Vector3(0.52,1.1,0.4), "20485c")
	a09_box(a09_miro, Vector3(0,1.27,0), Vector3(0.7,0.58,0.5), "de702b")
	a09_box(a09_miro, Vector3(0,1.73,0), Vector3(0.39,0.39,0.39), "db996f")
	a09_box(a09_miro, Vector3(0,1.95,0), Vector3(0.56,0.16,0.56), "20485c")
	a09_hour(10)

func a09_box(parent: Node3D, p: Vector3, s: Vector3, tint: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if not a09_meshes.has(tint):
		var cube := BoxMesh.new()
		cube.material = StandardMaterial3D.new()
		cube.material.albedo_color = Color(tint)
		a09_meshes[tint] = cube
	m.mesh = a09_meshes[tint]
	m.name = "a09_form_" + str(parent.get_child_count())
	parent.add_child(m)
	m.position = p
	m.scale = s
	return m

func a09_hour(hour: int):
	var hook: Dictionary = a09_data.hooks[0]
	var day := hour >= int(hook.dienst[0]) and hour < int(hook.dienst[1])
	var at: Array = hook.tag if day else hook.nacht
	a09_miro.position = Vector3(at[0]+896, 1 if day else 4, at[1]-2048)

func a09_interact(local_feet: Vector3) -> String:
	if local_feet.distance_to(a09_miro.position) <= 2.4:
		return "Miro  ·  " + a09_data.dialogues[0].text
	if local_feet.distance_to(Vector3(17,4,8)) <= 2.2:
		return a09_data.dialogues[1].text
	return ""
