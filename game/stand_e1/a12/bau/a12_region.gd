extends Node3D

var data = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/inhalt.json"))

func _ready():
	a12_hour(10)
	for route in data.paths:
		var cell = $a12_142_45 if route.points[1][0]<1792 else $a12_143_45
		var path := Path3D.new()
		path.name = route.id
		path.curve = Curve3D.new()
		for pt in route.points:
			path.curve.add_point(Vector3(pt[0]-1792,1,pt[1]-1664))
		cell.get_node("a12_navigation").add_child(path)

func a12_hour(hour: int):
	for slot in data.hooks[0].schedule:
		if hour>=slot.hour:
			$a12_143_45/a12_mara.position = Vector3(slot.xz[0]-1792,1.06,slot.xz[1]-1664)

func a12_details(low: bool):
	for cell in get_children():
		cell.get_node("a12_detail").visible = not low

func a12_check(local: Vector3, copy: bool) -> String:
	var hook = data.hooks[1]
	if local.distance_to(Vector3(hook.xz[0],1,hook.xz[1])) > hook.radius:
		return ""
	return data.dialogues[int(copy)].text
