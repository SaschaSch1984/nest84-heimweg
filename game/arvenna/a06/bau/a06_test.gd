extends Node3D

@onready var player := $a06_Figur
@onready var area := $a06_Ort
@onready var cam := $a06_Figur/a06_Blick
var hour := 9
var wet := false
var low := false
var response := ""
var last := ""
var env := Environment.new()
var rain := CPUParticles3D.new()
var auto := OS.get_cmdline_user_args().has("a06_check")
var route := [[0,18],[9,18,"stube"],[0,18],[-9,18,"zimmer"],[0,18],[0,36],[-6,34,"tafel"],[-10,30],[-10,19],[-8,18],[-10,17,"laden"],[-10,14,"wall"],[-10,37],[10,37],[10,17,"web"],[10,37],[24,37],[24,4],[0,4],[0,-4]]
var step := 0
var ticks := 0
var mode := 0
const BASE = Vector3(-640,24,-1536)

func _ready():
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff3dc")
	cam.environment = env
	rain.amount = 900
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(8,.1,8)
	rain.gravity = Vector3(-1,-18,0)
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(.012,.24,.012)
	add_child(rain)
	set_mode()
	if not auto and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func set_mode():
	area.a06_hour(hour)
	area.a06_low(low)
	var night := hour == 21
	env.background_color = Color("172846") if night else Color("92bed1")
	env.ambient_light_energy = .23 if night else .71
	$a06_Sonne.light_energy = .12 if night else (.5 if wet else 1.05)
	$a06_Figur/a06_Licht.light_energy = 1.3 if night else .26
	rain.emitting = wet

func _input(e):
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-e.relative.x*.003)
		cam.rotation.x = clampf(cam.rotation.x-e.relative.y*.003,-1.35,1.35)
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_T: hour = {9:12,12:21,21:9}[hour]
			KEY_R: wet = not wet
			KEY_L: low = not low
			KEY_E: respond()
			KEY_HOME: player.position = BASE + Vector3(0,.15,38)
		set_mode()

func respond():
	response = area.a06_read(area.a06_near(player.position))
	if response.begins_with("Eichenholz"):
		response = "Du hobelst die Kante glatt. Ein langer Span rollt sich zusammen."

func _physics_process(delta):
	for i in (30 if auto else 1):
		a06_motion(delta)
		if mode>=4:return

func a06_motion(delta):
	var d := Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	d = player.basis * d.normalized()
	if auto:
		d = check_walk()
	player.velocity = d*5 + Vector3.UP*(player.velocity.y-22*delta)
	player.move_and_slide()
	var p: Vector3 = player.position-BASE
	player.position.x = clampf(player.position.x,-5116.7,5284.9)
	player.position.z = clampf(player.position.z,-4667.7,4462.49)
	rain.position = player.position+Vector3.UP*7
	rain.visible = not (absf(p.x)>5 and absf(p.x)<15 and p.z>14 and p.z<22)
	var near: String = area.a06_near(player.position)
	if near != last:
		response = ""
	last = near
	$a06_UI.text = "KLEEHAGEN   ·   %02d Uhr     WASD · Maus     T Zeit    R Regen    L Details    Pos1 Start    Esc Maus frei"%hour
	if near != "":
		$a06_UI.text += "\n[E]  "+(response if response else "Untersuchen / sprechen")

func check_walk() -> Vector3:
	var t: Array = route[step]
	var p: Vector3 = player.position-BASE
	var diff := Vector3(t[0]-p.x,0,t[1]-p.z)
	ticks += 1
	if t[0]==-8 and diff.length()<.11 and hour==9 and area.a06_near(player.position)!="a06_lene":
		printerr("LENE FAIL")
		get_tree().quit(1)
	var wall: bool = t.size()>2 and t[2]=="wall"
	if ticks>540 or p.y < -.2 or (wall and p.z<16.45):
		printerr("FAIL ",mode," ",step," ",p)
		get_tree().quit(1)
	if diff.length()<.11 or (wall and ticks>60 and p.z<16.65):
		if t.size()>2 and not wall:
			respond()
			if area.a06_near(player.position)!="a06_"+t[2] or response.is_empty():
				printerr("HOOK FAIL ",t,p)
				get_tree().quit(1)
		print(mode," ",step," ",p," ",area.a06_near(player.position))
		ticks = 0
		step += 1
		if step == route.size():
			step = 0
			mode += 1
			if mode==4:
				print("A06 PASS")
				get_tree().quit()
				return Vector3.ZERO
			player.position = BASE+Vector3(0,.1,38)
			player.velocity = Vector3.ZERO
			hour = [9,21,12,9][mode]
			wet = mode==2
			low = mode==3
			set_mode()
		return Vector3.ZERO
	return diff.normalized()
