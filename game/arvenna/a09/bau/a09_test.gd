extends Node3D

@onready var cell = $a09_region/a09_caldris
var player := CharacterBody3D.new()
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var hud := Label.new()
var rain := CPUParticles3D.new()
var night := false
var dusk := false
var yaw := 0.0
var pitch := -0.12
var response := ""
var args := OS.get_cmdline_user_args()
var testing := false

func _ready():
	cell.add_child(player)
	player.position = Vector3(0,4.05,19)
	player.floor_snap_length = 0.35
	var hit := CollisionShape3D.new()
	hit.shape = CapsuleShape3D.new()
	hit.shape.radius = 0.36
	hit.shape.height = 1.8
	hit.position.y = 0.9
	player.add_child(hit)
	player.add_child(cam)
	cam.position.y = 1.65
	cam.current = true
	add_child(sun)
	sun.rotation_degrees = Vector3(-50,-32,0)
	sun.shadow_enabled = true
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color = Color.WHITE
	player.add_child(rain)
	rain.position.y = 8
	rain.amount = 1400
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(9,1,9)
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(0.016,0.24,0.016)
	rain.gravity = Vector3(-2,-24,0)
	rain.emitting = false
	add_child(hud)
	hud.position = Vector2(18,16)
	hud.add_theme_constant_override("outline_size",6)
	hud.add_theme_color_override("font_outline_color",Color("153344"))
	a09_day(false)
	testing = "a09_check" in args
	if "a09_e3" in args:
		testing = true
		var probe = load(scene_file_path.get_base_dir()+"/a09_e3_probe.gd").new()
		add_child(probe)
		probe.a09_start(self)
		return
	if "a09_e2" in args:
		testing = true
		var probe = load(scene_file_path.get_base_dir()+"/a09_probe.gd").new()
		add_child(probe)
		probe.a09_start(self)
		return
	if testing:
		a09_check()
	elif "a09_image" in args:
		load(scene_file_path.get_base_dir()+"/a09_image.gd").new().a09_render(cell)
		get_tree().quit()

func a09_day(value: bool):
	dusk = false
	sun.light_color = Color.WHITE
	sun.rotation_degrees = Vector3(-50,-32,0)
	night = value
	cell.a09_hour(22 if night else 10)
	sun.light_energy = 0.15 if night else 1.05
	cam.environment.background_color = Color("172440" if night else "9cd7e2")
	cam.environment.ambient_light_energy = 0.28 if night else 0.62

func _input(e):
	if testing:
		return
	if e is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= e.relative.x*0.004
		pitch = clampf(pitch-e.relative.y*0.004,-1.3,1.3)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_E: response = a09_action()
			KEY_N: a09_day(not night)
			KEY_T: a09_dusk()
			KEY_R: rain.emitting = not rain.emitting
			KEY_L: cell.a09_parts.detail.visible = not cell.a09_parts.detail.visible
			KEY_HOME: player.position = Vector3(0,4.05,19)
			KEY_1: a09_jump(Vector3(-8832,8.05,-4713))
			KEY_2: a09_jump(Vector3(-7040,8.05,-2944))
			KEY_3: a09_jump(Vector3(-3584,8.05,-1536))
			KEY_4: a09_jump(Vector3(384,8.05,128))
			KEY_5: a09_jump(Vector3(2560,8.05,-1280))
			KEY_6: a09_jump(Vector3(-2944,14.05,-4713))
			KEY_7: a09_jump(Vector3(4631,24.05,128))

func _physics_process(dt):
	if testing:
		return
	yaw += Input.get_axis("ui_right","ui_left")*dt*2
	cam.rotation = Vector3(pitch,yaw+PI,0)
	var dir := Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	a09_move(dir.normalized().rotated(Vector3.UP,yaw+PI),dt)
	if a09_action() != response:
		response = ""
	hud.text = "A09    /    %s    ·    WASD   Rechtsziehen   E Ansprechen   N Zeit   T Dämmerung   R Regen   L Details   Pos1 Hof\n%s" % ["18 Uhr" if dusk else ("22 Uhr" if night else "10 Uhr"),response if response else ("[ E ]" if a09_action() else "")]

func a09_move(dir: Vector3, dt: float):
	player.velocity = dir*6 + Vector3.DOWN*maxf(0.8,-player.velocity.y+20*dt)
	player.move_and_slide()
	if player.position.y < -5:
		player.position = Vector3(0,4.05,19)

func a09_check():
	var errors := 0
	for mode in range(4):
		a09_day(mode==1)
		rain.emitting = mode==2
		cell.a09_parts.detail.visible = mode!=3
		player.position = Vector3(0,4.05,19)
		await get_tree().physics_frame
		var route := [Vector3(17,4,19),Vector3(17,4,8),Vector3(17,4,19),Vector3(0,4,19),Vector3(0,1,68),Vector3(-12,1,68),Vector3(0,1,68),Vector3(0,4,19)]
		if night: route.insert(2,Vector3(15,4,9))
		for target in route:
			for i in range(700):
				var v: Vector3 = target-player.position
				v.y = 0
				if v.length()<0.14: break
				a09_move(v.normalized(),1.0/60)
				await get_tree().physics_frame
			if player.position.distance_to(target)>0.21 or not player.is_on_floor():
				print("Fehler ",target,player.position)
				errors += 1
			if target.z==9 or target.z==8 or (target.x==-12 and not night):
				if a09_action().is_empty(): errors += 1
		print("a09 Modus ",mode," Fehler ",errors)
	for t in [[Vector3(-14,1.05,73),Vector3.LEFT,-17.44],[Vector3(13,4.05,16),Vector3.FORWARD,13.54],[Vector3(24,4.05,23),Vector3.FORWARD,21.36]]:
		player.position = t[0]
		for i in range(60):
			await get_tree().physics_frame
			a09_move(t[1],1.0/60)
		print("Blocker ",player.position)
		if absf((player.position.x if t[1]==Vector3.LEFT else player.position.z)-t[2])>0.15: errors+=1
	print("a09 Fehler gesamt ",errors)
	get_tree().quit(errors)

func a09_action() -> String:
	if player.global_position.distance_to(Vector3(392,8,136))<=2.2:
		return cell.a09_data.hooks[2].text
	for hook in cell.a09_data.hooks:
		if hook.has("y") and player.global_position.distance_to(Vector3(hook.xz[0],hook.y,hook.xz[1]))<=1.65:
			return hook.text
	return cell.a09_interact(player.position)

func a09_jump(p: Vector3):
	player.global_position = p
	player.velocity = Vector3.ZERO
	yaw=0.0



func a09_dusk():
	a09_day(false)
	dusk = true
	cell.a09_hour(18)
	sun.rotation_degrees = Vector3(-11,-66,0)
	sun.light_color = Color("ffbb80")
	sun.light_energy = .48
	cam.environment.background_color = Color("946976")
	cam.environment.ambient_light_energy = .37
