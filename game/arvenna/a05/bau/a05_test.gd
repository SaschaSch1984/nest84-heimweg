extends Node3D
var actor := CharacterBody3D.new()
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var hud := Label.new()
var rain := CPUParticles3D.new()
var night := false
var low := false
var dusk := false
var auto := "--a05-check" in OS.get_cmdline_user_args()
var route := [Vector3(-1032,1,-220),Vector3(-1046,1,-220),Vector3(-1920,1,-1408),Vector3(-1980,1,-1422),Vector3(-1994,1,-1425)]
var targets = []
var phase := 0
var ticks := 0
var world
func _ready():
	world = $a05_region
	print("ready ",auto)
	actor.position = route[0]
	add_child(actor)
	var capsule = CollisionShape3D.new()
	capsule.shape = CapsuleShape3D.new()
	capsule.shape.radius = .34
	capsule.shape.height = 1.7
	actor.add_child(capsule)
	actor.add_child(cam)
	cam.position.y = .65
	cam.rotation.y = PI/2
	cam.far = 400
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.shadow_enabled = true
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color = Color.WHITE
	cam.environment.fog_enabled = true
	cam.environment.fog_density = .004
	actor.add_child(rain)
	rain.position.y = 7
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(9,1,9)
	rain.amount = 1400
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(.018,.28,.018)
	rain.direction = Vector3(0,-1,0)
	rain.initial_velocity_min = 10
	rain.initial_velocity_max = 14
	rain.emitting = false
	hud.position = Vector2(18,16)
	hud.add_theme_constant_override("outline_size",6)
	add_child(hud)
	mode()
	if auto:
		targets = route.slice(1)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func mode():
	sun.light_energy = .12 if night else 1.0
	cam.environment.ambient_light_energy = .22 if night else .62
	cam.environment.background_color = Color("172541" if night else "90d4eb")
	cam.environment.fog_light_color = cam.environment.background_color
	for cell in world.get_children():
		if cell.has_method("a05_detail"): cell.a05_detail(low)
	if dusk:
		sun.rotation_degrees = Vector3(-9,-65,0)
		sun.light_color = Color("ffb57c")
		sun.light_energy = .38
		cam.environment.ambient_light_energy = .34
		cam.environment.background_color = Color("805970")
		cam.environment.fog_light_color = Color("ae7c72")
	else:
		sun.rotation_degrees = Vector3(-48,-35,0)
		sun.light_color = Color.WHITE
	world.a05_hour(18 if dusk else (21 if night else 9))
func _input(e):
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		cam.rotation.y -= e.relative.x*.003
		cam.rotation.x = clamp(cam.rotation.x-e.relative.y*.003,-1.4,1.4)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_TAB: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			KEY_N: night = not night; dusk = false
			KEY_T: dusk = not dusk
			KEY_R: rain.emitting = not rain.emitting
			KEY_L: low = not low
			KEY_E: world.a05_talk(actor.position)
			KEY_1: actor.position = Vector3(240,9,1060); cam.rotation.y = PI
			KEY_2: actor.position = Vector3(399,9,2173); cam.rotation.y = 0
			KEY_3: actor.position = Vector3(751,8.58,3838); cam.rotation.y = 0
			KEY_4: actor.position = Vector3(5648,9,131); cam.rotation.y = PI
			KEY_5: actor.position = Vector3(1664,9,4425); cam.rotation.y = PI
			KEY_6: actor.position = Vector3(9694,17,128); cam.rotation.y = -PI/2
			KEY_7: actor.position = Vector3(7552,15,4425); cam.rotation.y = PI
			KEY_8: actor.position = Vector3(2048,14,-4260); cam.rotation.y = 0
			KEY_HOME: actor.position = route[0]
			KEY_END: actor.position = Vector3(-1950,1,-1416); cam.rotation.y = PI
		mode()
func _physics_process(dt):
	for i in range(120 if auto else 1):
		step_walk()
		if phase==4: return
func step_walk():
	var pos = actor.position
	var dir = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).rotated(Vector3.UP,cam.rotation.y)
	var speed = 11 if Input.is_key_pressed(KEY_SHIFT) else 4
	if not auto and pos.y < -5: actor.position = route[0]
	if auto:
		ticks += 1
		if ticks%2000==1: print(ticks,pos)
		if ticks>45000 or pos.y < -1:
			phase = 4
			print("FAIL ",phase,pos,targets)
			get_tree().quit(1)
			return
		if targets.size() and pos.distance_to(targets[0])<.24: targets.pop_front()
		if targets.is_empty():
			print("Station ",phase," ",pos)
			match phase:
				0: targets = [route[3],Vector3(-1954,1,-1417),Vector3(-1954,1,-1407)]
				1:
					if not world.a05_talk(pos): get_tree().quit(1)
					night = true
					rain.emitting = true
					low = true
					mode()
					targets = [Vector3(-1954,1,-1417),Vector3(-1978,1,-1415)]
				2:
					if not world.a05_talk(pos): get_tree().quit(1)
					targets = [route[3],route[2],route[1],route[0]]
				3:
					for probe in [[Vector3(-1032,1,-220),Vector3(10,0,0)],[Vector3(-1994,1,-1416),Vector3(-5,0,0)],[Vector3(-1950,1,-1407),Vector3(0,0,4)]]:
						if not actor.test_move(Transform3D(Basis(),probe[0]),probe[1]):
							print("FAIL blocker ",probe)
							get_tree().quit(1)
							return
					print("PASS A05 ",ticks)
					phase = 4
					get_tree().quit()
					return
			phase += 1
		dir = targets[0]-pos
		dir.y = 0
		speed = 6
	actor.velocity = dir.normalized()*speed
	actor.velocity.y = -4
	actor.move_and_slide()
	hud.text = "1 Süd   2 Porto   3 Cindaro   4 Wegehaus   5 P14   6 P04   7 P20   8 P10\nAURECANTO    ·    WASD  Shift    |    T Dämmerung   N Nacht    R Regen    L Details    |    Pos1 West    Ende Strand    |    E Gespräch\n"+world.a05_hint(pos)
