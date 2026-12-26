extends Node3D

var data = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/inhalt.json"))

var a12_text = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/a12_texte.json"))

func _ready():
	a12_hour(10)
	for route in data.paths:
		var path := Path3D.new()
		path.name = route.id
		path.curve = Curve3D.new()
		for i in route.points.size():
			var pt = route.points[i]
			path.curve.add_point(Vector3(pt[0],route.y[i] if route.has("y") else 1,pt[1]))
		add_child(path)

func a12_hour(hour: int):
	for slot in data.hooks[0].schedule:
		if hour>=slot.hour:
			$a12_143_45/a12_mara.position = Vector3(slot.xz[0]-1792,1.06,slot.xz[1]-1664)

func a12_details(low: bool):
	for cell in get_children():
		if cell.has_node("a12_detail"):
			cell.get_node("a12_detail").visible = not low

func a12_check(local: Vector3, copy: bool) -> String:
	if local.distance_to(Vector3(-128,6,3441)) <= 2.2:
		return a12_text.a12_posten.a12_sichtung
	if local.distance_to(Vector3(-1280,9,5777))<=2.3:
		return a12_text.a12_tor.a12_umkehr
	if local.distance_to(Vector3(-492,11,-2060))<=2.3:
		return a12_text.a12_netze.a12_fischer
	var hook = data.hooks[1]
	if local.distance_to(Vector3(hook.xz[0],1,hook.xz[1])) > hook.radius:
		return ""
	return a12_text.a12_pruefung[data.dialogues[int(copy)].id]
