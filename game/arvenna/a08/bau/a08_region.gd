extends Node3D
var a08_once:Callable
var data
var letter=false
func _ready():
	data=JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/inhalt.json"))

	# Standalone mode only. 01 can attach cells before entering the tree.
	if get_child_count()==0:
		for spec in data.cells:
			add_child(load(get_script().resource_path.get_base_dir().path_join(spec.path)).instantiate())

func a08_state(hour:int,low:bool,successor:bool=false):
	var p=data.hooks[1].schedule[0 if hour>=6 and hour<18 else 1].xz
	for cell in get_children():
		if cell.a08_grove: cell.a08_grove.visible=not low
		if cell.a08_trim: cell.a08_trim.visible=not low
		if not cell.get("detail"): continue
		cell.detail.visible=not low
		if cell.rider: cell.rider.position=Vector3(p[0]+4608,0,p[1]-3328)
		if cell.a08_archive:cell.a08_archive.text="Veyrath · Folgesiegel" if successor else "König Edric · Veyrath"
		if cell.seal:
			cell.seal.material_override=cell.seal.material_override.duplicate()
			cell.seal.material_override.albedo_color=Color("205771" if successor else "922d40")

func a08_near(local:Vector3):
	var hook=data.hooks[0]
	return local.distance_to(Vector3(hook.xz[0],20,hook.xz[1]))<=hook.radius

func a08_use(local:Vector3):
	if not a08_near(local): return ""
	if not letter:
		if not a08_once.is_valid(): return data.dialogues[0].text
		var status=a08_once.call("a08_brief")
		if status not in ["accepted","already"]: return data.dialogues[0].text
		letter=true
	return data.dialogues[1].text
