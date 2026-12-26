extends Node3D
@onready var market = $a10_region/a10_85_26
@onready var player = $a10_spieler
@onready var camera = $a10_spieler/a10_blick
var hour := 10
var low := false
var rain := CPUParticles3D.new()
var message := ""
var left := 0.0
var auto := false
var start := Vector3(2336,26,-3558)

func _ready():
	var collider := CollisionShape3D.new()
	collider.shape = CapsuleShape3D.new()
	collider.shape.radius = 0.32
	collider.shape.height = 1.8
	collider.position.y = 0.9
	player.safe_margin = 0.006
	player.add_child(collider)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color.WHITE
	rain.amount = 1400
	rain.direction = Vector3(0,-1,0)
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(9,0.1,9)
	rain.initial_velocity_min = 7
	rain.initial_velocity_max = 10
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(0.012,0.21,0.012)
	rain.position.y = 6
	rain.emitting = false
	player.add_child(rain)
	set_hour(hour)
	auto = "--a10-test" in OS.get_cmdline_user_args()
	if auto:
		checks()

func set_hour(h):
	hour = h
	var night = hour>=21 or hour<6
	var dusk = h==18
	$a10_sonne.light_energy = 0.14 if night else 1.05
	camera.environment.background_color = Color("192c4c" if night else "9cd4e3")
	camera.environment.ambient_light_energy = 0.19 if night else 0.6
	$a10_sonne.light_color=Color("ffb477") if dusk else Color.WHITE
	if dusk:
		$a10_sonne.light_energy=0.52
		camera.environment.background_color=Color("9d737b")
		camera.environment.ambient_light_energy=0.36
	message = "Lina · "+market.a10_hour(h)
	left = 2

func _unhandled_input(event):
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x*0.003)
		camera.rotation.x = clamp(camera.rotation.x-event.relative.y*0.003,-1.3,1.3)
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_E:
				var info = nearby()
				message = market.a10_use(player.position) if info.get("cell")=="a10_85_26" else info.get("text","")
				left = 4
			KEY_T: set_hour({10:18,18:22,22:6,6:10}[hour])
			KEY_R: rain.emitting = not rain.emitting
			KEY_L:
				low = not low
				for tile in $a10_region.get_children():
					tile.a10_detail(low)
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8:
				jump(event.keycode-KEY_1)
			KEY_9:
				var ray=PhysicsRayQueryParameters3D.create(Vector3(896,55,2298),Vector3(896,0,2298))
				var floor_hit=get_world_3d().direct_space_state.intersect_ray(ray)
				if floor_hit:
					player.position=floor_hit.position+Vector3.UP*0.06
					player.rotation=Vector3(0,PI,0)
					camera.rotation=Vector3.ZERO
					message="Teich · Am Geländer endet der Zugang."
					left=4
			KEY_HOME:
				player.position = start+Vector3(0,0.05,6)
				player.rotation = Vector3.ZERO
				camera.rotation = Vector3.ZERO

func walk(v):
	player.velocity = Vector3(v.x,-3,v.z)
	player.move_and_slide()

func _physics_process(dt):
	if auto:
		return
	player.rotate_y(Input.get_axis("ui_right","ui_left")*dt*2)
	var move = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	walk(player.basis*move.normalized()*(7 if Input.is_key_pressed(KEY_SHIFT) else 3.8))
	if player.position.y<0:
		player.position = start+Vector3(0,0.05,6)
	left -= dt
	var h = nearby()
	$a10_text.text = "A10   ·   %02d Uhr     WASD   ·   Klick + Maus / ← →   ·   T Zeit   R Regen   L Details   Pos1 Start\n"%hour
	$a10_text.text += message if left>0 else ("E   "+h.id.trim_prefix("a10_").capitalize() if h else "1–4 Orte  ·  5–8 Zufahrten  ·  9 Ufer  ·  E am Übergabepunkt")

func require_ok(ok,why):
	if not ok:
		printerr("FEHLER ",why)
		get_tree().quit(1)
		set_physics_process(false)

func checks():
	await get_tree().physics_frame
	# Mittellinie der Straße bis einen Meter vor die Kachelkante
	player.position = start+Vector3(-31.5,0.04,-25)
	for p in [Vector2(-16,6), Vector2(19,49), Vector2(143.94,229)]:
		var goal = start+Vector3(p.x,0,p.y)
		for frame in 1700:
			await get_tree().physics_frame
			var delta = goal-player.position
			delta.y = 0
			if delta.length()<0.11:
				break
			walk(delta.normalized()*10)
		require_ok(player.position.distance_to(goal)<0.14,"Straße "+str(p))
	print("A10 Straße erreicht")
	for mode in [10,22,18,6]:
		set_hour(mode)
		rain.emitting = mode==18
		market.a10_detail(mode==6)
		player.position = start+Vector3(-15,0.04,6)
		for p in [Vector2(0,6),Vector2(0,1.35),Vector2(2,1.35),Vector2(2,-1),Vector2(0,-1),Vector2(-1.6,-1),Vector2(0,-1),Vector2(2,-1),Vector2(2,6),Vector2(17,6),Vector2(21,6)]:
			var target = start+Vector3(p.x,0,p.y)
			for i in 200:
				await get_tree().physics_frame
				var diff = target-player.position
				diff.y = 0
				if diff.length()<0.09:
					break
				walk(diff.normalized()*9)
			require_ok(player.position.distance_to(target)<0.12,str(p))
			if p in [Vector2(0,1.35),Vector2(-1.6,-1),Vector2(17,6)] or (mode==10 and p==Vector2(2,-1)):
				var result = market.a10_use(player.position)
				require_ok(result!="","Interaktion")
				print(mode," ",result)
		for b in market.data.blocks:
			if b.get("cell")!="a10_85_26": continue
			var r = b.rect
			var point = Vector3(r[0]+r[2]/2,26.3,r[1]+r[3]/2)
			var hit = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*10,point))
			require_ok(hit.has("collider") and hit.collider.name==b.id,b.id)
		player.position = start+Vector3(0,0.03,1.5)
		for i in 20:
			await get_tree().physics_frame
			walk(Vector3.FORWARD*6)
		require_ok(abs(player.position.z-start.z-0.87)<0.03,"Tisch")
	for i in 8:
		jump(i)
		for tick in 8:
			await get_tree().physics_frame
			walk(Vector3.ZERO)
		require_ok(player.is_on_floor(),str(i))
	print("8 Testpositionen auf Boden")
	print("A10 Prüfende")
	get_tree().quit()

func nearby():
	for item in market.data.hooks:
		if item.cell!="a10_85_26" and Vector3(item.xz[0],26,item.xz[1]).distance_to(player.position)<1.7:
			return item
	return market.a10_near(player.position)

func jump(index):
	var target
	if index<4:
		var place=market.data.places[index]
		target=Vector3(place.xz[0],26,place.xz[1])
		message=place.name
	else:
		var gate=market.data.gates[index-4]
		target=Vector3(gate.xz[0]-48*gate.outward[0],gate.y,gate.xz[1]-48*gate.outward[1])
		message=gate.id+" · nur A10"
	player.position=target+Vector3.UP*0.06
	player.rotation=Vector3.ZERO
	camera.rotation=Vector3.ZERO
	left=3
