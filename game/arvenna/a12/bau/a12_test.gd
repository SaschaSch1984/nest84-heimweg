extends Node3D

@onready var port = $a12_ostkap
var body := CharacterBody3D.new()
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var rain := CPUParticles3D.new()
var ui := Label.new()
var origin := Vector3(1792,1,1664)
var night := false
var low := false
var copy := false
var message := ""
var sheet := preload("a12_blatt.gd").new()
var dusk := false
var target := Vector3.ZERO
var auto := false
var failed := false

func _ready():
	add_child(body)
	body.position = origin + Vector3(0,.1,0)
	var shape := CollisionShape3D.new()
	shape.position.y = .9
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .34
	shape.shape.height = 1.8
	body.add_child(shape)
	var cell = port.get_child(0)
	cell.part(body,Vector3(0,.7,0),Vector3(.6,1.4,.48),"973621")
	cell.part(body,Vector3(0,1.59,0),Vector3(.46,.45,.46),"352737")
	add_child(cam)
	cam.fov = 53
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color = Color("d9eaff")
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.shadow_enabled = true
	body.add_child(rain)
	rain.emitting = false
	rain.position.y = 8
	rain.amount = 950
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(12,1,12)
	rain.gravity = Vector3(-2,-30,0)
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(.014,.34,.014)
	add_child(sheet)
	sheet.position=Vector2(18,94)
	sheet.hide()
	add_child(ui)
	ui.position = Vector2(18,16)
	ui.add_theme_constant_override("outline_size",6)
	set_day()
	auto = "--a12-test" in OS.get_cmdline_user_args()
	if auto:
		suite()

func set_day():
	if dusk:
		sun.rotation_degrees=Vector3(-12,-35,0)
		sun.light_color=Color("ffc08a")
		sun.light_energy=.55
		cam.environment.ambient_light_energy=.41
		cam.environment.background_color=Color("8d7380")
		port.a12_hour(19)
		return
	sun.rotation_degrees=Vector3(-48,-35,0)
	sun.light_color=Color.WHITE
	sun.light_energy = .16 if night else 1.1
	cam.environment.ambient_light_energy = .32 if night else .62
	cam.environment.background_color = Color("172940") if night else Color("96d4eb")
	port.a12_hour(23 if night else 10)

func _unhandled_key_input(e):
	if e.pressed and not e.echo:
		match e.keycode:
			KEY_T:
				dusk = not dusk
				set_day()
			KEY_N:
				dusk = false
				night = not night
				set_day()
			KEY_R: rain.emitting = not rain.emitting
			KEY_L:
				low = not low
				port.a12_details(low)
			KEY_E:
				message = port.a12_check(body.position,copy)
				if message!="" and body.position.distance_to(Vector3(1807,1,1654))<=2.2:
					sheet.copy=copy
					sheet.title=port.a12_text.a12_pruefung["a12_blatt_abschrift" if copy else "a12_blatt_kai"]
					sheet.show()
					sheet.queue_redraw()
					copy = not copy
			KEY_1: body.position = Vector3(512,15.15,-5510)
			KEY_2: body.position = Vector3(-512,11.15,-2048)
			KEY_3: body.position = Vector3(-128,6.15,3456)
			KEY_4: body.position = Vector3(-1280,9.15,5760)
			KEY_5: body.position = Vector3(-4156,26.15,1024)
			KEY_HOME: body.position = origin + Vector3.UP*.1

func _physics_process(delta):
	var p := body.position-origin
	var v := Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if auto:
		v = target-p
		v.y = 0
		if v.length()<.09:
			v = Vector3.ZERO
	v = v.normalized()* (9 if auto else (25 if Input.is_key_pressed(KEY_SHIFT) else 6))
	body.velocity = Vector3(v.x,body.velocity.y-24*delta,v.z)
	body.move_and_slide()
	if body.position.y < -5:
		body.position = origin + Vector3.UP*.1
	cam.position = body.position+Vector3(0,10,12)
	cam.look_at(body.position+Vector3(0,1,0))
	var inside := p.x>8 and p.x<22 and p.z < -5 and p.z> -28
	port.get_node("a12_143_45/a12_dach").visible = not inside
	port.get_node("a12_143_45/a12_bau").visible = true
	if inside:
		cam.position = body.position+Vector3(0,8,2)
		cam.look_at(body.position)
	if body.position.distance_to(Vector3(1807,1,1654))>2.2:
		sheet.hide()
	if port.a12_check(body.position,false)=="":
		message = ""
	ui.text = "OSTKAP    WASD · Gehen    N · Tag/Nacht    T · Dämmerung    R · Regen    L · Details    Pos1 · Start\n"+("E · Prüfen   "+message if port.a12_check(body.position,false)!="" else "1 P17 · 2 Wellenfels · 3 Zollhaus · 4 Glasruine · 5 P09 · Shift schneller")

func check(ok: bool, what: String):
	if not ok:
		failed = true
		print("FAIL ",what," ",body.position-origin)

func walk(x: float,z: float):
	target = Vector3(x,0,z)
	for i in range(1400):
		await get_tree().physics_frame
		var p := body.position-origin
		if Vector2(p.x-x,p.z-z).length()<.1 and abs(p.y)<.2:
			return
	check(false,str(target))

func suite():
	for mode in range(4):
		night = mode==1
		set_day()
		low = mode==3
		port.a12_details(low)
		rain.emitting = mode==2
		await walk(15,0)
		await walk(15,-10)
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.pressed = true
		_unhandled_key_input(event)
		check(message.contains("Sockel"),"Original")
		_unhandled_key_input(event)
		check(message.contains("Laternen"),"Abschrift")
		port.a12_hour(19)
		check(port.get_child(1).get_node("a12_mara").position.x==26,"Abend")
		set_day()
		check(port.a12_check(body.position,false)!=port.a12_check(body.position,true),"probe")
		target.z = -14
		for i in range(30):
			await get_tree().physics_frame
		check(body.position.z-origin.z > -11,"tisch")
		await walk(15,0)
		await walk(15,8)
		await walk(58,8)
		target.x = 65
		for i in range(40):
			await get_tree().physics_frame
		check(body.position.x-origin.x<60,"kai")
		await walk(15,8)
		await walk(0,0)
		await walk(0,-24)
		await walk(81,-24)
		await walk(81,27)
		await walk(81,-24)
		await walk(0,-24)
		await walk(0,0)
		await walk(-125,117)
		await walk(0,0)
		await walk(-78,-125)
		await walk(0,0)
		check(port.a12_check(body.position,false)=="","reichweite")
		print("mode ",mode," cumulative failure ",failed)
	get_tree().quit(int(failed))
