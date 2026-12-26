extends Node3D
const ANKER = Vector3(-1280,36,768)
@onready var ort = $a04_region
var figur = CharacterBody3D.new()
var auge = Camera3D.new()
var sonne = DirectionalLight3D.new()
var luft = Environment.new()
var regen = CPUParticles3D.new()
var info = Label.new()
var nacht = false
var abend = false
var notizen = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("a04_texte.json")))

func a04_notiz():
	for n in notizen:
		if n.typ == "Lesen" and figur.position.distance_to(Vector3(n.xz[0],36,n.xz[1]))<1.75:
			return n
	return {}
var klein = false
var antwort = ""
var dauer = 0.0
var pruefen = false

func _ready():
	add_child(figur)
	var form = CollisionShape3D.new()
	form.shape = CapsuleShape3D.new()
	form.shape.radius = .34
	form.shape.height = 1.8
	form.position.y = .9
	figur.add_child(form)
	figur.add_child(auge)
	auge.position.y = 1.65
	auge.fov = 72
	auge.environment = luft
	luft.background_mode = Environment.BG_COLOR
	luft.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	luft.fog_enabled = true
	add_child(sonne)
	for p in [Vector3(-1283.32,38.85,752),Vector3(-1276.68,38.85,738),Vector3(-1283.32,38.85,723)]:
		var lamp = OmniLight3D.new()
		add_child(lamp)
		lamp.position = p
		lamp.omni_range = 8
		lamp.light_color = Color("ffaf49")
		lamp.light_energy = 4
	sonne.rotation_degrees = Vector3(-43,145,0)
	sonne.shadow_enabled = true
	figur.add_child(regen)
	regen.amount = 1400
	regen.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	regen.emission_box_extents = Vector3(9,1,9)
	regen.position.y = 9
	regen.mesh = BoxMesh.new()
	regen.mesh.size = Vector3(.012,.29,.012)
	regen.direction = Vector3(.1,-1,0)
	regen.spread = 3
	regen.initial_velocity_min = 12
	regen.initial_velocity_max = 14
	regen.emitting = false
	add_child(info)
	info.position = Vector2(26,24)
	info.add_theme_constant_override("outline_size",7)
	a04_start()
	a04_wetter()
	pruefen = "--a04-check" in OS.get_cmdline_user_args() or "--a04-abend" in OS.get_cmdline_user_args()
	if "--a04-abend" in OS.get_cmdline_user_args():
		abend = true
		a04_wetter()
		var pruefung = preload("a04_abend.gd").new()
		await pruefung.lauf(self)
		return
	if pruefen:
		a04_check.call_deferred()
	elif "--a04-bild" in OS.get_cmdline_user_args():
		load(get_script().resource_path.get_base_dir().path_join("a04_bild.gd")).new().zeichnen(self)
		get_tree().quit()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func a04_start():
	figur.position = ANKER+Vector3(-86,.02,-120)
	figur.rotation.y = PI+.86
	auge.rotation.x = 0

func a04_wetter():
	ort.a04_stunde(19 if abend else (22 if nacht else 12))
	luft.background_color = Color("172543" if nacht else ("8aa2ac" if regen.emitting else "aecfdf"))
	luft.ambient_light_color = luft.background_color
	luft.ambient_light_energy = .66 if not nacht else .95
	luft.fog_light_color = luft.background_color
	luft.fog_density = .014 if regen.emitting else .005
	sonne.light_energy = .16 if nacht else (.56 if regen.emitting else 1.12)
	sonne.rotation_degrees = Vector3(-43,145,0)
	sonne.light_color = Color.WHITE
	if abend:
		luft.background_color = Color("846a80")
		luft.ambient_light_color = Color("9b91ab")
		luft.ambient_light_energy = .48
		luft.fog_light_color = Color("9a7881")
		sonne.rotation_degrees = Vector3(-9,105,0)
		sonne.light_color = Color("ffae68")
		sonne.light_energy = .58
	sonne.shadow_enabled = not klein
	for c in ort.get_children():
		if c.has_method("a04_details"):
			c.a04_details(klein)

func _unhandled_input(e):
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		figur.rotate_y(-e.relative.x*.003)
		auge.rotation.x = clamp(auge.rotation.x-e.relative.y*.003,-1.3,1.3)
	if e is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_N:
				abend = false
				nacht = not nacht
			KEY_T:
				nacht = false
				abend = not abend
			KEY_R: regen.emitting = not regen.emitting
			KEY_L: klein = not klein
			KEY_HOME: a04_start()
			KEY_1: figur.position = Vector3(-1270,36.1,758)
			KEY_2: figur.position = Vector3(2816,36.1,-1792)
			KEY_3: figur.position = Vector3(256,36.1,1536)
			KEY_4: figur.position = Vector3(-3456,36.1,-1024)
			KEY_E:
				var n = a04_notiz()
				antwort = n.text if n else ort.a04_lesen(figur.position)
				dauer = 5
		a04_wetter()

func _physics_process(dt):
	if pruefen:
		return
	var dir = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	figur.rotate_y(dt*(int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT)))*2)
	var fall = figur.velocity.y
	figur.velocity = figur.basis*dir.normalized()*(9 if Input.is_key_pressed(KEY_SHIFT) else 4.7)
	figur.velocity.y = -3 if figur.is_on_floor() else maxf(-28,fall-22*dt)
	figur.move_and_slide()
	if figur.position.y<20:
		a04_start()
	regen.visible = not (abs(figur.position.x+1270)<6 and abs(figur.position.z-761)<5)
	dauer -= dt
	var i = ort.a04_nahe(figur.position)
	info.text = "DORNWACHT    ·    WASD  Gehen     E  Lesen / Reden     N  Tag / Nacht    T  Dämmerung     R  Regen     L  Details     Pos1  Start    1–4  Orte"
	if dauer<=0 and a04_notiz():
		info.text+="\nE   "+a04_notiz().schild
		return
	info.text += "\n" + (antwort if dauer>0 else (["E   Gildenlaterne","E   Eda"][i] if i>=0 else ""))

func a04_check():
	await get_tree().physics_frame
	await get_tree().physics_frame
	var fehler = 0
	for k in range(4):
		nacht = k%2==1
		regen.emitting = k>=2
		klein = k>=2
		a04_wetter()
		a04_start()
		var weg = [Vector2(-57,-95),Vector2(-30,-76),Vector2(-8,-64),Vector2(0,-50),Vector2(0,-18),Vector2(-3,-16),Vector2(0,-16),Vector2(0,6),Vector2(0,-18),Vector2(10,-18),Vector2(10,-7)]
		if nacht:
			weg.append(Vector2(7.5,-6.4))
		for p in weg:
			var ziel = ANKER+Vector3(p.x,0,p.y)
			for j in 1600:
				var delta = ziel-figur.position
				delta.y = 0
				if delta.length()<.09:
					break
				figur.velocity = delta.normalized()*6+Vector3.DOWN
				figur.move_and_slide()
			if figur.position.distance_to(ziel)>.15:
				print("Fehlweg ",p," ",figur.position)
				fehler+=1
				break
			if p==weg.back() or p.x==-3:
				var s = ort.a04_lesen(figur.position)
				print(k," ",p," ",s)
				if s.is_empty(): fehler+=1
		for p in [Vector2(6,-8),Vector2(7,-14),Vector2(-4,-18)]:
			var tr = Transform3D(Basis.IDENTITY,ANKER+Vector3(p.x,.02,p.y))
			if not figur.test_move(tr,Vector3(0,0,4)): fehler+=1
	var plan = preload("a04_plan.gd").new()
	if not plan.a04_ansicht().is_empty(): fehler+=1
	plan.a04_erkundet("Testtag 3","offen")
	var alt = plan.a04_ansicht()
	plan.zugang = "verlegt"
	if alt.motiv != plan.a04_ansicht().motiv or alt.zugang == plan.a04_ansicht().zugang: fehler+=1
	if not ort.a04_lesen(ANKER).is_empty(): fehler+=1
	var anzahl = 0
	for body in ort.find_children("*","StaticBody3D",true,false):
		if body.name=="a04_grund": continue
		var size = body.get_child(0).shape.size
		var pos = body.global_position-size/2
		var r = ort.daten.blocks[anzahl]
		if Vector4(pos.x,pos.z,size.x,size.z).distance_to(Vector4(r[0],r[1],r[2],r[3]))>.001:
			fehler+=1
		anzahl+=1
	print("Sperren ",anzahl)
	if anzahl!=ort.daten.blocks.size(): fehler+=1
	print("A04 Fehler ",fehler)
	get_tree().quit(min(fehler,1))
