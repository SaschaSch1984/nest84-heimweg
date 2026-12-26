extends Node3D
@onready var cell = $a07_region/a07_steinfurt
var player = CharacterBody3D.new()
var camera = Camera3D.new()
var light = DirectionalLight3D.new()
var ui = Label.new()
var rain = MultiMeshInstance3D.new()
var night = false
var dusk = false
var message = ""
var pieces = {}
var paper
var auto = "--check" in OS.get_cmdline_user_args()
var errors = 0

func _ready():
	cell.add_child(player)
	var hit = CollisionShape3D.new()
	hit.shape = CapsuleShape3D.new()
	hit.shape.height = 1.8
	hit.shape.radius = 0.34
	hit.position.y = 0.9
	player.add_child(hit)
	player.add_child(camera)
	camera.position.y = 1.61
	camera.fov = 78
	camera.current = true
	player.position = Vector3(0,0.02,13)
	add_child(light)
	light.rotation_degrees = Vector3(-48,-35,0)
	light.shadow_enabled = true
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.fog_enabled = true
	camera.environment.fog_density = 0.005
	add_child(ui)
	paper = load(get_script().resource_path.get_base_dir().path_join("a07_skizze.gd")).new()
	add_child(paper)
	paper.position = Vector2(18,548)
	paper.parts = pieces
	ui.position = Vector2(18,16)
	ui.add_theme_color_override("font_outline_color",Color.BLACK)
	ui.add_theme_constant_override("outline_size",6)
	ui.add_theme_font_size_override("font_size",19)
	player.add_child(rain)
	rain.multimesh = MultiMesh.new()
	rain.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	rain.multimesh.mesh = BoxMesh.new()
	rain.multimesh.mesh.size = Vector3(0.012,0.23,0.012)
	rain.multimesh.instance_count = 600
	rain.visible = false
	weather()
	if auto:
		check()
	elif "--bild" in OS.get_cmdline_user_args():
		await get_tree().process_frame
		load(get_script().resource_path.get_base_dir().path_join("a07_bild.gd")).new().render(cell)
		get_tree().quit()
	elif DisplayServer.get_name()!="headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func weather():
	light.light_energy = (0.13 if night else 1.1)*(0.55 if rain.visible else 1.0)
	var sky = Color("192443" if night else ("82939f" if rain.visible else "a4d5e4"))
	camera.environment.background_color = sky
	camera.environment.fog_light_color = sky
	camera.environment.ambient_light_color = Color("566080" if night else "cdd6df")
	camera.environment.ambient_light_energy = 0.58
	light.rotation_degrees = Vector3(-8 if dusk else -48,-35,0)
	if dusk:
		light.light_energy = 0.38
		light.light_color = Color("ffb880")
		camera.environment.background_color = Color("986c75")
		camera.environment.fog_light_color = Color("986c75")
		camera.environment.ambient_light_color = Color("8684a7")
	else:
		light.light_color = Color.WHITE
	cell.a07_hour(18 if dusk else (22 if night else 12))

func collect(id):
	if id in cell.data.hooks[3].fragments:
		pieces[id] = true
		paper.queue_redraw()
	return cell.data.dialogues[2].text if pieces.size()==2 else ""

func interact():
	if player.global_position.distance_to(Vector3(1800,28,-1277))<2.5:
		message = cell.data.dialogues[3].text
		return
	message = cell.a07_interact(player.position)
	if cell.a07_near(player.position)=="a07_eimer":
		message += " "+collect("a07_baum")

func _input(e):
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-e.relative.x*0.003)
		camera.rotation.x = clamp(camera.rotation.x-e.relative.y*0.003,-1.45,1.45)
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_E: interact()
			KEY_N:
				dusk = false
				night = not night
			KEY_T:
				dusk = not dusk
				night = false
			KEY_R: rain.visible = not rain.visible
			KEY_L: cell.details.visible = not cell.details.visible
			KEY_F: message = "Wallstück (Probe) "+collect("a07_wall")
			KEY_HOME:
				player.position = Vector3(0,0.02,13)
				player.rotation = Vector3.ZERO
				camera.rotation = Vector3.ZERO
		weather()

func step(dir,speed):
	player.velocity = dir*speed
	player.velocity.y = -2
	player.move_and_slide()

func _physics_process(dt):
	if auto: return
	var dir = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	player.rotate_y(dt*1.9*(int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT))))
	step(player.basis*dir.normalized(),5)
	if player.global_position.y < -20:
		player.position = Vector3(0,0.02,13)
	if rain.visible:
		for i in 600:
			rain.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(sin(i*57.1)*9,fposmod(i*0.71-Time.get_ticks_msec()*0.009,8),cos(i*33.1)*9)))
	ui.text = "STEINFURT   /   WASD · Maus   E Ansprechen / Prüfen   N Nacht · T Dämmerung   R Regen   L Details   F Wallstück (Probe)   Pos1 Start\n"
	ui.text += ("Dämmerung" if dusk else ("Tag" if not night else "Nacht"))+"   ·   "+("Regen" if rain.visible else "Trocken")+"   ·   "+("Voll" if cell.details.visible else "Reduziert")
	if cell.a07_near(player.position)!="" or player.global_position.distance_to(Vector3(1800,28,-1277))<2.5: ui.text+="    [E]"
	ui.text+="\n"+message

func verify(ok,label):
	if not ok:
		errors+=1
		printerr("FEHLER ",label," ",player.position)

func walk(x,z,tx,tz,blocked=false):
	player.position = Vector3(x,0.01,z)
	var target = Vector3(tx,0,tz)
	var dir = (target-player.position)*Vector3(1,0,1)
	for i in ceili(dir.length()*4):
		await get_tree().physics_frame
		step(dir.normalized(),15)
	verify(abs(player.position.y)<0.06 and ((player.position.distance_to(target)>0.6)==blocked),[x,z,tx,tz])

func check():
	Engine.max_fps = 0
	Engine.time_scale = 1
	await get_tree().physics_frame
	for i in 5:
		dusk = i==4
		night = i%2==1
		rain.visible = i in [2,3]
		cell.details.visible = i!=3
		weather()
		await walk(0,12,0,-12)
		await walk(-10,-8,-10,9)
		await walk(-10,9,-10,-8)
		await walk(0,-12,0,12)
		await walk(5,8,5,2,true)
		await walk(-10,0,-6,0,true)
		await walk(9,-7,9,-12,true)
		await walk(-8,-8,-8,-11,true)
		interact()
		verify(message.contains("Eimer"),"Brunnen")
		await walk(0,-8,12,-8)
		await walk(12,-8,12,-14)
		if dusk:
			await walk(12,-13,10,-13)
		elif night:
			await walk(12,-13,15,-13)
			await walk(15,-13,15,-15)
		interact()
		verify(message.contains("Jette"),"Jette")
		print("Dämmerung ",dusk," Nacht ",night," Regen ",rain.visible," Details ",cell.details.visible," Fehler ",errors)
	await walk(0,126,0,-26)
	await walk(0,-26,47,-126)
	await walk(0,-26,-126,-115.58)
	await walk(-10,-8,0,-8)
	await walk(0,9,-10,9)
	for leg in [[1796,-1277,1802,-1277,28], [1802,-1277,1796,-1277,28], [-648,1266,-648,1245,26], [-648,1245,-648,1266,26], [-2048,2048,-2048,2022,23], [-2048,2022,-2048,2048,23]]:
		player.global_position = Vector3(leg[0],leg[4]+0.01,leg[1])
		var end = Vector3(leg[2],leg[4],leg[3])
		var direction = (end-player.global_position)*Vector3(1,0,1)
		for i in ceili(direction.length()*4):
			await get_tree().physics_frame
			step(direction.normalized(),15)
		verify(player.global_position.distance_to(end)<0.2,leg)
		if leg[2]==1802:
			interact()
			verify(message.contains("Maren Holt"),"Meldestelle")
	print("Zusatzwege und Meldestelle Fehler ", errors)
	for seq in [["a07_wall","a07_baum"],["a07_baum","a07_wall"]]:
		pieces.clear()
		verify(collect(seq[0])=="" and collect(seq[0])=="" and collect(seq[1]).contains("Brunnen") and pieces.size()==2,"Skizze")
	print("Gesamtfehler ",errors)
	get_tree().quit(1 if errors else 0)
