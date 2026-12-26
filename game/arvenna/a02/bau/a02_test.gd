extends Node3D
@onready var cell = $a02_child/a02_child
var player := CharacterBody3D.new()
var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var hud := Label.new()
var rain := CPUParticles3D.new()
var night := false
var low := false
var closed := false
var auto := false
var start := Vector3(-162,48.04,56)

func _ready() -> void:
	add_child(player)
	var hit := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .32
	capsule.height = 1.75
	hit.shape = capsule
	hit.position.y = .88
	player.add_child(hit)
	player.floor_snap_length = .4
	player.position = start
	player.add_child(camera)
	camera.position.y = 1.63
	camera.rotation.y = -1.32
	add_child(sun)
	sun.rotation_degrees = Vector3(-47,-38,0)
	sun.shadow_enabled = true
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("c7dce5")
	add_child(hud)
	hud.position = Vector2(18,16)
	hud.add_theme_color_override("font_outline_color",Color.BLACK)
	hud.add_theme_constant_override("outline_size",6)
	player.add_child(rain)
	rain.position.y = 6
	rain.amount = 650
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(8,1,8)
	rain.gravity = Vector3(0,-25,0)
	var drop := BoxMesh.new()
	drop.size = Vector3(.012,.26,.012)
	rain.mesh = drop
	rain.emitting = false
	refresh()
	auto = "--check" in OS.get_cmdline_user_args() or "--bild" in OS.get_cmdline_user_args()
	if auto:
		call_deferred("check")
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func refresh() -> void:
	cell.a02_set_state(22 if night else 10,low,closed)
	sun.light_energy = .16 if night else 1.0
	camera.environment.ambient_light_energy = .34 if night else .85
	camera.environment.background_color = Color("172837" if night else "9dcbd6")
	hud.text = "Kesselbrück   ·   WASD / Maus    E Lesen    1–3 Orte    N Nacht    R Regen    L Details    B Sperre    Pos1 Start    Esc Maus"

func _unhandled_input(event: InputEvent) -> void:
	if auto: return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera.rotation.y -= event.relative.x*.003
		camera.rotation.x = clampf(camera.rotation.x-event.relative.y*.003,-1.45,1.45)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_N: night = not night
			KEY_L: low = not low
			KEY_R: rain.emitting = not rain.emitting
			KEY_B: closed = not closed
			KEY_HOME,KEY_1: player.position = start
			KEY_2: player.position = Vector3(-2814,36.08,1018)
			KEY_3: player.position = Vector3(896,136.08,-2688)
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
			KEY_E:
				var line: String = cell.a02_talk(player.position)
				hud.text = line if line else "Kein Hinweis in Reichweite."
				return
		refresh()

func walk(dir: Vector3, delta: float) -> void:
	player.velocity = dir*6 + Vector3.UP*(player.velocity.y-23*delta)
	player.move_and_slide()

func _physics_process(delta: float) -> void:
	if auto: return
	var dir := Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	walk(dir.normalized().rotated(Vector3.UP,camera.rotation.y),delta)

func travel(points: Array, blocked := false) -> bool:
	player.position = points.front()+Vector3.UP*.05
	player.velocity = Vector3.ZERO
	for point in points.slice(1):
		for tick in range(2200):
			await get_tree().physics_frame
			var diff: Vector3 = point-player.position
			diff.y = 0
			if diff.length()<.13 and abs(player.position.y-point.y)<.22: break
			walk(diff.normalized(),1.0/60)
			if tick>20 and player.get_position_delta().length()<.001:
				if not blocked: print("Stopp ",player.position," Ziel ",point)
				return blocked and player.position.distance_to(point)<5
			if tick==2199: return false
	return not blocked

func check() -> void:
	Engine.max_fps = 0
	await get_tree().physics_frame
	if "--bild" in OS.get_cmdline_user_args():
		var painter = load(get_script().resource_path.get_base_dir().path_join("a02_bild.gd")).new()
		painter.draw_scene(cell,camera)
		get_tree().quit()
		return
	var errors := 0
	for mode in range(4):
		night = mode==1
		low = mode==3
		rain.emitting = mode==2
		closed = false
		refresh()
		var route := [start]
		for pt in cell.a02_data.paths[1].xyz:
			route.append(Vector3(pt[0],pt[1],pt[2]))
		route.append(Vector3(-94,48,56))
		if not await travel(route): errors+=1
		route.reverse()
		if not await travel(route): errors+=1
		var m: Vector3 = cell.a02_worker.global_position
		if not await travel([start,Vector3(m.x,48,56),m+Vector3.BACK]): errors+=1
		if cell.a02_talk(player.position)=="" or cell.a02_talk(start)!="": errors+=1
		closed = true
		refresh()
		if not await travel([Vector3(-128,40,75),Vector3(-128,40,68)],true): errors+=1
		if not await travel([Vector3(-128,48,56),Vector3(-128,48,51)],true): errors+=1
		if not await travel([Vector3(-220,48,56),Vector3(-36,48,56),Vector3(-220,48,56)]): errors+=1
		print("Modus ",mode," Fehler kumuliert ",errors)
	get_tree().quit(1 if errors else 0)
