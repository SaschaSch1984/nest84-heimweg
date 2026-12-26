extends Node3D

func _ready():
	# A pre-mounted subset belongs to the central loader.
	if get_child_count() > 0: return
	var base := scene_file_path.get_base_dir()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base+"/inhalt.json"))
	for spec in data.cells:
		add_child(load(base+"/"+spec.scene).instantiate())

