extends Node3D

@onready var cell = $a01_region/a01_bucht
@onready var fenn = cell.get_node("a01_fenn")
var body := CharacterBody3D.new()
var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var sky := Environment.new()
var hud := Label.new()
var rain := MultiMeshInstance3D.new()
var hour := 8
var repaired := false
var message := ""
var reduced := false
var auto := false
var failed := 0

func _ready():
	auto = "--a01-check" in OS.get_cmdline_user_args()
	cell.add_child(body)
	var hit := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.8
	hit.shape = shape
	body.add_child(hit)
	var avatar := MeshInstance3D.new()
	avatar.mesh = CapsuleMesh.new()
	avatar.mesh.radius = 0.35
	avatar.mesh.height = 1.8
	var dye := StandardMaterial3D.new()
	dye.albedo_color = Color("943747")
	avatar.material_override = dye
	body.add_child(avatar)
	body.position = Vector3(24,1.42,-3)
	body.floor_snap_length = 0.25
	cell.add_child(camera)
	camera.current = true
	camera.fov = 58
	camera.environment = sky
	sky.background_mode = Environment.BG_COLOR
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("ffe6cc")
	add_child(sun)
	sun.rotation_degrees = Vector3(-38,-48,0)
	sun.shadow_enabled = true
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = BoxMesh.new()
	drops.mesh.size = Vector3(.016,.32,.016)
	drops.instance_count = 440
	for i in 440:
		drops.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(randf_range(-15,15),randf_range(0,14),randf_range(-16,16))))
	rain.multimesh = drops
	rain.visible = false
	cell.add_child(rain)
	hud.position = Vector2(24,18)
	hud.add_theme_constant_override("outline_size",6)
	hud.add_theme_color_override("font_outline_color",Color("152f3a"))
	hud.add_theme_font_size_override("font_size",19)
	add_child(hud)
	refresh()
	follow()
	if auto:
		checks()

func follow():
	camera.position = body.position + Vector3(9,6,0)
	camera.look_at(body.global_position + Vector3(-3,0,0))
	rain.position.x = body.position.x
	rain.position.z = body.position.z

func refresh():
	fenn.position = Vector3(-51,.5,2) if hour == 8 else (Vector3(5,.5,10) if hour == 14 else Vector3(24,.5,-4))
	sun.light_energy = .12 if hour == 22 else (.55 if rain.visible else 1.15)
	sky.background_color = Color("162642") if hour == 22 else (Color("84949e") if rain.visible else Color("acd9e4"))
	sky.ambient_light_energy = .28 if hour == 22 else .75
	cell.get_node("a01_detail").visible = not reduced
	message = ""

func near_fenn():
	return body.position.distance_to(fenn.position)<2.7

func near_net():
	return body.position.distance_to(Vector3(5,.5,11))<2.4

func use():
	if near_fenn() and not near_net():
		message = "Fenn · Bei niedrigem Wasser sieht man noch die Pfähle vom alten Steg.\nKüstenskizze am Steg · Vorschau ohne Kauf" if hour == 8 else "Fenn · Über Karten sprechen wir morgens am Steg."
	elif near_net():
		message = "Die Masche hält." if repaired else "Du schließt die gerissene Masche mit einem Kreuzknoten."
		repaired = true

func _unhandled_key_input(e):
	if not e.pressed or e.echo or auto: return
	match e.keycode:
		KEY_T: hour = 14 if hour == 8 else (22 if hour == 14 else 8)
		KEY_R: rain.visible = not rain.visible
		KEY_L: reduced = not reduced
		KEY_E:
			use()
			return
		KEY_HOME: body.position = Vector3(24,1.42,-3)
	refresh()

func walk(dir: Vector2,dt: float):
	body.velocity = Vector3(dir.x*6,body.velocity.y-22*dt,dir.y*6)
	body.move_and_slide()
	body.position.x = minf(body.position.x,43.5)
	body.position.z = clampf(body.position.z,-127.5,127.5)
	follow()

func _physics_process(dt):
	if auto: return
	var dir := Vector2(int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)),int(Input.is_key_pressed(KEY_A))-int(Input.is_key_pressed(KEY_D))).normalized()
	walk(dir,dt)
	rain.position.y = wrapf(rain.position.y-dt*9,-6,0)
	if not near_net() and not near_fenn(): message = ""
	hud.text = "HELLERBUCHT    %02d Uhr     WASD · Gehen    T · Zeit    R · Regen    L · Details    Pos1 · Rückkehr\n%s" % [hour,message if message!="" else ("E · Fenn ansprechen" if near_fenn() and not near_net() else ("E · Netz flicken" if near_net() else "Gasthaus   /   Trockenplatz   /   Strand   /   Anleger"))]

func expect(ok: bool, label: String):
	if not ok:
		failed += 1
		printerr("FEHLER ",label," ",body.position)

func go(x,z,limit=900):
	for i in limit:
		await get_tree().physics_frame
		var offset := Vector2(x-body.position.x,z-body.position.z)
		if offset.length()<.13: return true
		walk(offset.normalized(),1.0/60)
		if not body.is_on_floor(): return false
	return false

func checks():
	expect(cell.get_node("a01_wege").position.is_zero_approx(),"Wegursprung")
	for mode in 4:
		hour = [8,22,14,8][mode]
		rain.visible = mode==2
		reduced = mode==3
		refresh()
		body.position = Vector3(24,1.41,-3)
		for j in 5:
			await get_tree().physics_frame
			walk(Vector2.ZERO,1.0/60)
		expect(not await go(24,-8,60) and body.position.z > -6,"Haus")
		expect(await go(24,0),"Tür")
		expect(await go(5,0) and await go(5,10.6),"Werkstatt")
		expect(near_net(),"Netz")
		repaired = false
		use()
		expect(message.contains("Kreuzknoten") ,"E")
		expect(not await go(5,14,40) and body.position.z<11.5,"Tisch")
		expect(await go(5,0) and await go(-4,0),"Rückweg")
		expect(not await go(-4,-9,80) and body.position.z > -6,"Pfahl")
		expect(await go(-4,0) and await go(-26,0) and await go(-26,5),"Strand")
		expect(not await go(-31,5,50) and body.position.x > -28,"Wasser")
		expect(await go(-27,0) and await go(-51,0),"Steg")
		expect(near_fenn()==(hour==8),"Fenn")
		message = ""
		use()
		expect(message.contains("Küstenskizze")== (hour==8),"Gespräch")
		expect(await go(24,0),"Rückweg Gasthaus")
		print("A01 ",mode," Fehler kumuliert ",failed)
	get_tree().quit(1 if failed else 0)

