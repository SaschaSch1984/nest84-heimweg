extends Node3D
signal a08_event(id:String)
var data
var letter=false
func _ready():
	data=JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/inhalt.json"))

func a08_state(hour:int,low:bool,successor:bool=false):
	var p=data.hooks[1].schedule[0 if hour>=6 and hour<18 else 1].xz
	for cell in get_children():
		cell.detail.visible=not low
		if cell.rider: cell.rider.position=Vector3(p[0]+4608,0,p[1]-3328)
		if cell.seal:
			cell.seal.material_override=cell.seal.material_override.duplicate()
			cell.seal.material_override.albedo_color=Color("205771" if successor else "922d40")

func a08_near(local:Vector3):
	var hook=data.hooks[0]
	return local.distance_to(Vector3(hook.xz[0],20,hook.xz[1]))<=hook.radius

func a08_use(local:Vector3):
	if not a08_near(local): return ""
	if not letter:
		letter=true
		a08_event.emit(data.hooks[0].event)
	return data.dialogues[1].text
