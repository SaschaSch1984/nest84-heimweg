extends Node3D
const ORIGIN=Vector3(-4608,20,3328)
var actor=CharacterBody3D.new()
var camera=Camera3D.new()
var sun=DirectionalLight3D.new()
var rain=CPUParticles3D.new()
var ui=Label.new()
var night=false
var dusk=false
var low=false
var successor=false
var checking=false
var events=[]
var a08_proposal=""
@onready var area=$a08_region

func _ready():
	add_child(actor)
	actor.position=ORIGIN+Vector3(0,.1,17)
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.34
	shape.shape.height=1.8
	shape.position.y=.9
	actor.add_child(shape)
	actor.add_child(camera)
	camera.position.y=1.65
	camera.far=350
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color.WHITE
	add_child(sun)
	sun.rotation_degrees=Vector3(-48,-34,0)
	sun.shadow_enabled=true
	actor.add_child(rain)
	rain.position.y=7
	rain.amount=700
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(8,1,8)
	rain.direction=Vector3.DOWN
	rain.spread=4
	rain.initial_velocity_min=10
	rain.initial_velocity_max=12
	rain.mesh=BoxMesh.new()
	rain.mesh.size=Vector3(.012,.22,.012)
	rain.emitting=false
	add_child(ui)
	ui.position=Vector2(20,18)
	ui.add_theme_constant_override("outline_size",6)
	state()
	area.a08_once=once
	checking="--a08_check" in OS.get_cmdline_user_args()
	if checking: call_deferred("check")
	else: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func state():
	area.a08_state(21 if night else 9,low,successor)
	camera.environment.background_color=Color("142339" if night else "9ccada")
	camera.environment.ambient_light_energy=.23 if night else .62
	sun.light_energy=.28 if night else 1.15
	sun.light_color=Color("a7cafe" if night else "ffebca")
	if dusk:
		camera.environment.background_color=Color("745367")
		camera.environment.ambient_light_energy=.37
		sun.light_energy=.56
		sun.light_color=Color("ffb77d")
		area.a08_state(18,low,successor)
	sun.rotation_degrees.x=-9 if dusk else -48

func _input(e):
	if checking: return
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		actor.rotate_y(-e.relative.x*.003)
		camera.rotation.x=clamp(camera.rotation.x-e.relative.y*.003,-1.3,1.3)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_1: actor.position=ORIGIN+Vector3(0,.1,17)
			KEY_2: actor.position=Vector3(-1408,20.1,-640)
			KEY_3: actor.position=Vector3(6144,20.1,2432)
			KEY_4: actor.position=Vector3(-2688,29.1,-4860)
			KEY_ESCAPE: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			KEY_M: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			KEY_E: a08_proposal=area.a08_use(actor.position)
			KEY_N:
				dusk=false
				night=not night
			KEY_T:
				night=false
				dusk=not dusk
			KEY_R: rain.emitting=not rain.emitting
			KEY_L: low=not low
			KEY_H: successor=not successor
		state()

func move(v):
	actor.velocity=v
	actor.velocity.y=-3
	actor.move_and_slide()
	if actor.position.y < -4: actor.position=ORIGIN+Vector3(0,.1,17)

func _physics_process(_dt):
	if checking:return
	var v=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	move(actor.basis*v.normalized()*5)
	ui.text="1 Graustein · 2 Reiterhof · 3 Werft · 4 Nordstraße   |   WASD · Esc/M   |   N Nacht  T Dämmerung  R Regen  L Details"
	if actor.position.distance_to(Vector3(-1392,20,-631))<2:ui.text+="\nBotentasche · Übergabepunkt der Außenstelle (Probe)"
	if actor.position.distance_to(Vector3(6160,20,2444))<2:ui.text+="\nFrachtliste · Lesepult (Probe)"
	if area.a08_near(actor.position):
		ui.text+="\n"+("Probe · "+a08_proposal if a08_proposal!="" else "E · Briefablage (Probe)")

func once(id):
	if events.has(id): return "already"
	events.append(id)
	return "accepted"

func ray(x,z):
	var q=PhysicsRayQueryParameters3D.create(Vector3(x,120,z),Vector3(x,-5,z))
	q.exclude=[actor.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)

func check():
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("cells ",area.get_child_count()," floor ",ray(-4608,3328))
	var bad=0
	var seen={}
	var checked=0
	for spec in area.data.cells:
		var c=area.get_node(spec.id)
		if seen.has(c):return fail("twice")
		seen[c]=true
		var box=Rect2(spec.bounds[0],spec.bounds[1],256,256).grow(.001)
		for v in c.find_children("*","MeshInstance3D",true,false)+c.find_children("*","CollisionShape3D",true,false):
			var bounds
			if v is MeshInstance3D:bounds=v.mesh.get_aabb()
			elif v.shape is BoxShape3D:bounds=AABB(-v.shape.size*.5,v.shape.size)
			else:
				var pts=v.shape.get_faces()
				bounds=AABB(pts[0],Vector3.ZERO)
				for pt in pts:bounds=bounds.expand(pt)
			var world=v.global_transform*bounds
			checked+=1
			if not box.encloses(Rect2(world.position.x,world.position.z,world.size.x,world.size.z)):
				bad+=1
				if bad<8:print("overhang ",c.name," ",v.name," ",world)
	print("bounds ",checked," bad ",bad)
	if bad>0:return fail("bounds")
	await suite()

func fail(reason):
	printerr("FAIL ",reason," at ",actor.position)
	get_tree().quit(1)

var steps=0
var slope=0.
var previous_tile=Vector2i.ZERO
var switches=0
func traverse(track):
	for p in track:
		var target=Vector2(p[0],p[1])
		while true:
			var current=Vector2(actor.position.x,actor.position.z)
			if current.distance_to(target)<.002:break
			var next=current.move_toward(target,.75)
			var tile=Vector2i(((next+Vector2(35840,256))/256).floor())
			if tile!=previous_tile:
				switches+=1
				previous_tile=tile
			var before=actor.position.y
			# CharacterBody sweep across a short step and back onto the physical surface.
			if actor.move_and_collide(Vector3.UP*.115):return false
			if actor.move_and_collide(Vector3(next.x-current.x,0,next.y-current.y)):return false
			var contact=actor.move_and_collide(Vector3.DOWN*.24)
			if not contact or contact.get_normal().y<.98:
				print("bad contact ",contact, " ",contact.get_normal() if contact else ray(next.x,next.y))
				return false
			if abs(actor.position.y-before)>.095:
				print("jump ",before, " ",actor.position.y, " ",ray(next.x,next.y))
				return false
			slope=max(slope,rad_to_deg(contact.get_normal().angle_to(Vector3.UP)))
			steps+=1
	return true

func reverse(points):
	var v=points.duplicate()
	v.reverse()
	return v

func sample(path,out):
	var f=FileAccess.open(get_script().resource_path.get_base_dir()+"/"+path,FileAccess.READ)
	var writer=FileAccess.open("user://"+out,FileAccess.WRITE)
	writer.store_csv_line(f.get_csv_line(";"),";")
	var misses=0
	var total=0
	var deviations=0
	while f.get_position()<f.get_length():
		var row=f.get_csv_line(";")
		if row.size()!=14:continue
		total+=1
		var x=row[6].to_float()
		var z=row[7].to_float()
		var hit=ray(x,z)
		if hit.is_empty():
			for top in [64,100,80,40]:
				var q=PhysicsRayQueryParameters3D.create(Vector3(x,top,z),Vector3(x,-top,z))
				q.exclude=[actor.get_rid()]
				hit=get_world_3d().direct_space_state.intersect_ray(q)
				if not hit.is_empty():break
		row[10]=""
		row[11]=""
		row[12]=""
		row[13]="Gegenseite offen"
		if hit.is_empty():
			misses+=1
			row[13]="Kein Treffer · offen"
		else:
			var h=hit.position.y
			row[10]="%.4f"%h
			row[11]="Erde"
			row[12]="kein Wasser" if h>.01 else "Küstensaum"
			if row[0].begins_with("P"):
				if abs(h-row[8].to_float())>.002:deviations+=1
				if abs(row[3].to_float())<=3:row[11]="Fahrbahn"
			else:
				if row[0] not in ["a08_edge_21","a08_edge_22","a08_edge_23"]:row[13]="Küste · See bei 01"
				if abs(z-1792)<=3 and x< -5220 or abs(x+2688)<=3 and z< -4780 or abs(x+512)<=3 and z>4080:row[11]="Fahrbahn"
		writer.store_csv_line(row,";")
	writer.close()
	print(path," rays ",total," empty ",misses," off target ",deviations)

func suite():
	if "--a08_e3" in OS.get_cmdline_user_args():
		await a08_e3()
		return
	if "--a08_profile" in OS.get_cmdline_user_args():
		sample("Profile.csv","Profile.csv")
		sample("Rand.csv","Rand.csv")
	if "--a08_short" in OS.get_cmdline_user_args():
		area.a08_use(Vector3(-4594,20,3337.5))
		if not await inspect_reload():return fail("reload")
		print("short OK")
		get_tree().quit()
		return
	var paths={}
	for p in area.data.paths: paths[p.id]=p.points.duplicate(true)
	paths.a08_dornwacht[-1][1]+=.6
	paths.a08_west[-1][0]+=.6
	paths.a08_sued[-1][1]-=.6
	var route=reverse(paths.a08_dornwacht)
	var farm=route.find([-1408.,-640.])
	if farm<0:return fail("farm")
	var counter=route+paths.a08_kanzlei.slice(1)
	var back=reverse(counter)
	var harbor=paths.a08_handel+paths.a08_kai.slice(1)
	var shore=harbor[-1]
	shore[0]-=.6
	shore[1]+=.94
	actor.position=Vector3(-2688,29.003,-4923.6059)
	if not traverse(counter):return fail("P13 to counter")
	if area.a08_use(actor.position)=="" or area.a08_use(actor.position)=="" or events!=["a08_brief"]:return fail("once")
	print("P13 > Reiterhof > Schalter ",steps)
	if not traverse(back.slice(0,back.size()-farm)):return fail("counter to farm")
	if not traverse(paths.a08_remise+reverse(paths.a08_remise)):return fail("stables")
	if not traverse(harbor):return fail("harbor")
	print("Schalter > Reiterhof > Frachtkai ",actor.position)
	if not traverse(reverse(harbor)+reverse(route.slice(0,farm+1))):return fail("return P13")
	if not traverse(route.slice(0,farm+1)+paths.a08_sued+reverse(paths.a08_sued)):return fail("P17")
	if not traverse(route.slice(farm)+paths.a08_west+reverse(paths.a08_west)+paths.a08_sitz+reverse(paths.a08_sitz)):return fail("P06 + seat")
	if not traverse(reverse(route.slice(farm))+paths.a08_handel+paths.a08_lager+reverse(paths.a08_lager)):return fail("lager")
	print("passed all tracks ",steps," steps ",switches," grid changes max slope deg ",slope)
	if not await inspect_reload(): return fail("reload/walk/blocks")
	print("PASS reload + normal walk + ",area.data.blocks.size()," collision probes")
	get_tree().quit()

func inspect_reload():
	var anchor=Vector3(-4594,20,3337.5)
	var scene=load(get_script().resource_path.get_base_dir()+"/region.tscn")
	var fresh=scene.instantiate()
	fresh.a08_once=once
	# Binding is required before a simulated once-only request.
	fresh.data=area.data
	if fresh.a08_use(anchor)=="" or not fresh.letter or events.size()!=1:return false
	fresh.free()
	var count=area.get_child_count()
	for name_id in ["a08_121_13","a08_122_13","a08_121_14","a08_122_14","a08_129_m19","a08_119_8","a08_138_17"]:
		var cell=area.get_node(name_id)
		var loc=cell.scene_file_path
		var verts=cell.get_node("a08_terrain").get_child(0).shape.get_faces()
		var point=cell.get_node("a08_terrain").global_position+(verts[0]+verts[1]+verts[2])/3
		var before=ray(point.x,point.z)
		if before.is_empty():return false
		area.remove_child(cell)
		cell.free()
		await get_tree().physics_frame
		if not ray(point.x,point.z).is_empty():return false
		area.add_child(load(loc).instantiate())
		await get_tree().physics_frame
		var after=ray(point.x,point.z)
		if after.is_empty() or abs(after.position.y-before.position.y)>.002 or area.get_child_count()!=count:return false
		print("reload ",name_id," y ",after.position.y)
	for mode in 5:
		dusk=mode==4
		night=mode==1
		rain.emitting=mode==2
		low=mode==3
		state()
		actor.position=ORIGIN+Vector3(0,.03,15)
		for p in [Vector3(14,0,15),Vector3(14,0,9.5),Vector3(14,0,15),Vector3(0,0,15)]:
			for i in 260:
				await get_tree().physics_frame
				var delta=ORIGIN+p-actor.position
				delta.y=0
				if delta.length()<.105: break
				move(delta.normalized()*5)
				if i>3 and not actor.is_on_floor():return false
				if i==259:return false
			if p.z<10 and area.a08_use(actor.position)=="":return false
		print("walk 5 m/s mode ",mode," once ",events)
	for block in area.data.blocks:
		var r=block.rect
		var hit=ray(r[0]+r[2]*.5,r[1]+r[3]*.5)
		if hit.is_empty() or hit.collider.name=="a08_terrain":
			print("missed block ",block.id)
			return false
	return events.size()==1

# Isolated half of the 01 diagnostic. The other district is never loaded.
var a08_csv:FileAccess
var a08_failures=0
func a08_probe(p):
	var q=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.45,p-Vector3.UP*.45)
	q.exclude=[actor.get_rid()]
	var hit=get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():return ""
	if hit.normal.y<.7 or absf(hit.position.y-p.y)>=.02:return "!"
	return "%.5f"%hit.position.y

func a08_rays(gate,origin,axis,stride):
	var hit_count=0
	var support_count=0
	var solved=0
	var total=roundi(24./stride)+1
	for i in total:
		var p=origin+axis*(i*stride)
		var centre=a08_probe(p)
		var row=PackedStringArray([gate,"%.2f"%stride,"%.2f"%(stride*i),"%.5f"%p.x,"%.5f"%p.z,centre])
		var supports=0
		for dx in [-.025,.025]:
			for dz in [-.025,.025]:
				var h=a08_probe(p+Vector3(dx,0,dz))
				row.append(h)
				if h!="" and h!="!":supports+=1
		a08_csv.store_csv_line(row,";")
		if supports==4:support_count+=1
		if centre!="" and centre!="!":hit_count+=1
		elif supports==4:solved+=1
		else:
			print("unresolved ",gate," ",i*stride)
			a08_failures+=1
	print("RAY ",gate," step ",stride," total ",total," direct ",hit_count," all4 ",support_count," only4 ",solved)

func a08_cross(key,first,target,speed):
	actor.global_position=first+Vector3.UP*.05
	actor.velocity=Vector3.ZERO
	var grounded=false
	var losses=0
	var ticks=0
	var max_dy=0.
	var run_dir=target-first
	run_dir.y=0
	run_dir=run_dir.normalized()
	for tick in 750:
		await get_tree().physics_frame
		var delta=target-actor.global_position
		delta.y=0
		if delta.length()<.04:break
		var v=run_dir*minf(speed,delta.length()*60.)
		v.y=minf(actor.velocity.y,0.)-22./60.
		actor.velocity=v
		actor.move_and_slide()
		if actor.is_on_floor():grounded=true
		elif grounded:losses+=1
		max_dy=maxf(max_dy,absf(actor.global_position.y-first.y))
		ticks+=1
	print("BODY ",key," frames ",ticks," lost ",losses," dy ",snappedf(max_dy,.0001)," end ",actor.global_position)
	if ticks>=750 or losses>0 or not grounded or max_dy>.09 or actor.global_position.distance_to(target)>.08:a08_failures+=1

func a08_e3():
	var off=Vector3(area.data.origin_m[0],0,area.data.origin_m[1])
	area.position=off
	actor.get_child(0).shape.radius=.32
	actor.get_child(0).position.y=.902
	actor.floor_snap_length=.17
	actor.safe_margin=.001
	dusk=true
	state()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var nodes=["a08_121_13","a08_122_13","a08_121_14","a08_122_14","a08_134_m2","a08_163_10","a08_164_10","a08_129_m19","a08_119_7","a08_119_8","a08_137_17","a08_138_17"]
	for cell_id in nodes:
		var cell=area.get_node(cell_id)
		var source=cell.scene_file_path
		area.remove_child(cell)
		cell.free()
		await get_tree().physics_frame
		area.add_child(load(source).instantiate())
	await get_tree().physics_frame
	await get_tree().physics_frame
	state()
	var office=area.get_node("a08_122_14")
	var ink=office.seal.material_override.albedo_color
	var paths_before=JSON.stringify(area.data.paths)
	area.a08_state(18,false,true)
	if office.seal.material_override.albedo_color==ink or office.a08_archive.text.contains("Edric") or JSON.stringify(area.data.paths)!=paths_before:return fail("seal change")
	state()
	if not office.a08_archive.text.contains("Edric") or office.seal.material_override.albedo_color!=ink:return fail("seal reset")
	print("SEAL Edric > preview > Edric · paths unchanged")
	var names=["a08_nordweg","a08_westweg","a08_rueckweg","a08_hof","a08_kanzleiweg","a08_garnison","a08_hofweg","a08_fracht","a08_lagerweg"]
	for tag in names:
		if area.find_children(tag,"MeshInstance3D",true,false).size()!=1:return fail(tag)
	print("RELOAD ",nodes.size()," cells · ",names.size()," boards · ",area.get_child_count()," roots · dusk ",dusk," ambient ",camera.environment.ambient_light_energy)
	for place in area.data.places.slice(0,3):
		var n=0
		for dx in [-8.,-4.,-.25,0.,.25,4.,8.]:
			for dz in [-8.,-4.,-.25,0.,.25,4.,8.]:
				var p=off+Vector3(place.xz[0]+dx,0,place.xz[1]+dz)
				var q=PhysicsRayQueryParameters3D.create(p+Vector3.UP*512,p-Vector3.UP*100)
				q.exclude=[actor.get_rid()]
				if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():n+=1
		print("ANCHOR ",place.id," ",n,"/49")
		if n!=49:a08_failures+=1
	a08_csv=FileAccess.open("user://a08_mittellinien.csv",FileAccess.WRITE)
	a08_csv.store_csv_line(PackedStringArray(["gate","step_m","depth_m","world_x","world_z","direct_y","xm_zm_y","xm_zp_y","xp_zm_y","xp_zp_y"]),";")
	for gate in area.data.a08_gates:
		var origin=off+Vector3(gate.xz[0],gate.y,gate.xz[1])
		var axis=-Vector3(gate.outward[0],0,gate.outward[1])
		for stride in [.25,.05]:a08_rays(gate.id,origin,axis,stride)
		await a08_cross(gate.id+" in",origin+axis*.5,origin+axis*23.5,4.)
		await a08_cross(gate.id+" out",origin+axis*23.5,origin+axis*.5,4.)
	a08_csv.close()
	for pair in [[-4594,3343,3337.5],[-4608,3358,3380],[-1392,-640,-631],[6160,2432,2444]]:
		var a=off+Vector3(pair[0],20,pair[1])
		var b=off+Vector3(pair[0],20,pair[2])
		await a08_cross(str(pair[0])+" in",a,b,4.)
		await a08_cross(str(pair[0])+" out",b,a,4.)
	print("E3 failures ",a08_failures)
	get_tree().quit(1 if a08_failures else 0)
