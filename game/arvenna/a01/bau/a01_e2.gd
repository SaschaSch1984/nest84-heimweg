extends Node3D
# Isolierte Vorschau, alle Positionen in A01-Metern.
var hero := CharacterBody3D.new()
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var sky := Environment.new()
var rain := MultiMeshInstance3D.new()
var hud := Label.new()
var azimuth := 0.0
var check := false
var night := false
var dusk := false
var low := false
var start := 0
var spots := [
	["Hellerbucht",Vector3(-3848,.5,-896),0.0],
	["Salzsteg",Vector3(-5248,1,3200),2.2],
	["Klippenpfad",Vector3(-1664,38,-2304),-2.0],
	["Netzhaus",Vector3(749,12,768),PI/2],
	["P01",Vector3(5185,32,512),0.0],
	["P10",Vector3(1792,13,4370),PI/2],
	["Strand",Vector3(-4628,.04,-1143.24),-3.09],
	["Steg",Vector3(-5673,.03,3510.14),2.51],
	["Abstieg",Vector3(-2414,.14,-3943.83),-2.0]
]

func place(i):
	start=i
	hero.position=spots[i][1]+Vector3.UP*1.05
	hero.velocity=Vector3.ZERO
	azimuth=spots[i][2]

func apply():
	sun.light_energy=.14 if night else (.65 if rain.visible else 1.1)
	sky.background_color=Color("233458") if night else (Color("8ea7b6") if rain.visible else Color("bcdaeb"))
	sky.ambient_light_energy=.32 if night else .82
	if dusk:
		sun.light_energy=.38
		sky.background_color=Color("945871")
		sky.ambient_light_energy=.48
	$a01_region/a01_bucht/a01_detail.visible=not low
	cam.far=350 if low else 2400

func _ready():
	check="--a01-live" in OS.get_cmdline_user_args()
	add_child(hero)
	var col:=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=.34
	col.shape.height=1.8
	hero.add_child(col)
	hero.floor_snap_length=.28
	var mesh:=MeshInstance3D.new()
	mesh.mesh=CapsuleMesh.new()
	mesh.mesh.height=1.8
	mesh.mesh.radius=.34
	hero.add_child(mesh)
	add_child(cam)
	cam.current=true
	cam.environment=sky
	sky.background_mode=Environment.BG_COLOR
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("fff0dc")
	add_child(sun)
	sun.rotation_degrees=Vector3(-50,-30,0)
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=BoxMesh.new()
	m.mesh.size=Vector3(.02,.26,.02)
	m.instance_count=400
	for i in m.instance_count:
		m.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(randf_range(-9,9),randf_range(0,12),randf_range(-9,9))))
	rain.multimesh=m
	rain.visible=false
	add_child(rain)
	hud.position=Vector2(20,15)
	hud.add_theme_constant_override("outline_size",5)
	hud.add_theme_color_override("font_outline_color",Color.BLACK)
	add_child(hud)
	place(0)
	apply()
	if check: trial()

func _unhandled_key_input(event):
	if check or not event.pressed or event.echo:return
	if event.keycode>=KEY_1 and event.keycode<=KEY_9:place(event.keycode-KEY_1)
	match event.keycode:
		KEY_T:
			dusk=false
			night=not night
		KEY_V:dusk=not dusk
		KEY_R:rain.visible=not rain.visible
		KEY_L:low=not low
		KEY_HOME:place(start)
	apply()

func move(dir,dt):
	hero.velocity=Vector3(dir.x,hero.velocity.y-24*dt,dir.z)
	hero.move_and_slide()

func _physics_process(dt):
	if not check:
		azimuth+=(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)))*dt*1.8
	var forward=Vector3(cos(azimuth),0,sin(azimuth))
	if not check:
		var dir=forward*(int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S)))+Vector3(-forward.z,0,forward.x)*(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)))
		move(dir.normalized()*(32 if Input.is_key_pressed(KEY_SHIFT) else 5),dt)
		if hero.position.y< -3:place(start)
	cam.position=hero.position-forward*6+Vector3.UP*3.3
	cam.look_at(hero.position+forward*4)
	rain.position=hero.position+Vector3.UP*wrapf(rain.position.y-hero.position.y-dt*8,-5,0)
	hud.text="A01  ·  %s   |   X %.1f   Z %.1f   |   WASD   ← →   Umschalt   Pos1\n1–4 Orte   5–6 Tore   7–9 Küste   T Zeit   V Dämmerung   R Regen   L Details" % [spots[start][0],hero.position.x,hero.position.z]

func trial():
	var failures=0
	for mode in 4:
		night=mode==1
		rain.visible=mode==2
		low=mode==3
		apply()
		for i in range(9):
			place(i)
			var dir=Vector3(cos(azimuth),0,sin(azimuth))
			var origin=hero.position
			for frame in 12:
				await get_tree().physics_frame
				move(Vector3.ZERO,1.0/60)
			for s in [1,-1]:
				for frame in 60:
					await get_tree().physics_frame
					move(dir*5*s,1.0/60)
					if not hero.is_on_floor():failures+=1
				var target=origin+dir*(5 if s==1 else 0)
				if Vector2(hero.position.x-target.x,hero.position.z-target.z).length()>.25:
					print("Deviation ",i," ",hero.position," ",target)
					failures+=1
		print("Mode ",mode," cumulative errors ",failures)
	get_tree().quit(1 if failures else 0)

