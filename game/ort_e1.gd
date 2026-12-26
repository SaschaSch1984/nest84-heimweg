extends RefCounted
## E1 visits. Every location runs in an isolated 3D world, in district coordinates.
## Only the reviewed region root may create cells. Campaign state is never passed in.
const HOST="res://stand_e1/"
# Visitor feet, yaw. The site names can differ from the district name.
const STOPS={
	"a01":["Hellerbucht",Vector3(-3860,.59,-899),1.57],
	"a02":["Kesselbrück",Vector3(-162,48.08,56),-1.32],
	"a03":["Grauwehr",Vector3(0,56.08,-239),.13],
	"a04":["Dornwacht",Vector3(-1366,36.06,648),-2.52],
	"a05":["Stadtstrand",Vector3(-1950,.26,-1414),2.86],
	"a06":["Kleehagen",Vector3(-640,24.13,-1498),0.],
	"a07":["Steinfurt",Vector3(2176,30.08,-2163),0.],
	"a08":["Graustein",Vector3(-4608,20.10,3345),0.],
	"a09":["Caldris",Vector3(-896,4.08,2067),3.],
	"a10":["Serevia",Vector3(2336,26.06,-3552),0.],
	"a11":["Leuchtfeuer",Vector3(1646,9.1,5760),-.58],
	"a12":["Ostkap",Vector3(1792,1.10,1664),-.62]}
const EXTRA={
	"a04":[["Dornwacht · Tor",Vector3(-1280,36.1,750),PI]],
	"a05":[["Feuertiegel",Vector3(-1032,.2,-220),-1.57]],
	"a11":[["Südkai",Vector3(-768,1.1,7680),1.57],["Strand",Vector3(-2944,6.1,5626),PI]]}
var id=""
var info={}
var scene:Node3D
var viewport:SubViewport
var light:DirectionalLight3D
var cam:Camera3D
var feet:CharacterBody3D
var hour=9
var day=1
var low=false
var pitch=-.07
var yaw=0.
var looking=false
var elevated=false
var zoom=1.
var stop=0
var message=""
var timeout=0.
var origin=Vector2.ZERO
var visible_before=true
var waits=0
var y_floor=0.
var label=""
var last_safe=Vector3.ZERO
func start(g,area,record):
	id=area.id
	if not STOPS.has(id):return false
	info=record
	if info.get("schema")!="arvenna.entwurf/1" or info.get("id")!=id or info.get("plan_id")!="HW-ARV-01" or info.get("origin_m")!=area.origin_m:return false
	if not info.get("cells") is Array or info.cells.is_empty():return false
	origin=Vector2(area.origin_m[0],area.origin_m[1])
	var path=HOST+id+"/bau/region.tscn"
	if not ResourceLoader.exists(path,"PackedScene"):return false
	var source=load(path)
	if not source is PackedScene:return false
	var candidate=source.instantiate()
	if not candidate is Node3D or candidate.transform!=Transform3D.IDENTITY:
		if is_instance_valid(candidate):candidate.free()
		return false
	var loaded={}
	for tile in candidate.get_children():
		var file=tile.scene_file_path
		if not file.begins_with(HOST+id+"/bau/cells/") or loaded.has(file):
			candidate.free()
			return false
		loaded[file]=true
	if loaded.size()!=info.cells.size() or not candidate.find_children("*","Camera3D",true,false).is_empty():
		candidate.free()
		return false
	scene=candidate
	hour=int(g.s.hour)
	day=int(g.s.day)
	low=not g.s.outdoor_detail
	viewport=SubViewport.new()
	viewport.name="E1_"+id
	viewport.own_world_3d=true
	viewport.size=Vector2i(g.hud.size)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.handle_input_locally=false
	viewport.gui_disable_input=true
	viewport.msaa_3d=Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X
	g.add_child(viewport)
	viewport.add_child(scene)
	cam=Camera3D.new()
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_SKY
	cam.environment.sky=Sky.new()
	cam.environment.sky.sky_material=ProceduralSkyMaterial.new()
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.fog_enabled=true
	cam.environment.fog_density=.004
	cam.environment.fog_sky_affect=.07
	cam.fov=65
	cam.near=.045
	cam.far=640
	viewport.add_child(cam)
	cam.current=true
	light=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-43,-32,0)
	light.shadow_enabled=g.s.shadow and not low
	light.directional_shadow_max_distance=72.
	viewport.add_child(light)
	feet=CharacterBody3D.new()
	feet.floor_snap_length=.45
	feet.floor_max_angle=deg_to_rad(50.)
	var hit=CollisionShape3D.new()
	hit.shape=CapsuleShape3D.new()
	hit.shape.radius=.32
	hit.shape.height=1.8
	hit.position.y=.9
	feet.add_child(hit)
	viewport.add_child(feet)
	visible_before=g.world.visible
	g.world.visible=false
	switch_time(hour)
	reset(0)
	return true

func switch_time(h):
	hour=h
	var dark=hour<6 or hour>=19
	var env=cam.environment
	var sky=env.sky.sky_material
	sky.sky_top_color=Color("111e39" if dark else "396ba2")
	sky.sky_horizon_color=Color("4d6481" if dark else "c3dee8")
	sky.ground_horizon_color=Color("3c5066" if dark else "abc7cf")
	sky.ground_bottom_color=Color("172336" if dark else "4e8391")
	env.ambient_light_color=Color("9fbcea" if dark else "d6e0ed")
	env.ambient_light_energy=.29 if dark else .34
	env.fog_light_color=sky.sky_horizon_color
	light.light_energy=.17 if dark else .395
	light.light_color=Color("97bcec" if dark else "ffebc9")
	match id:
		"a01":
			var row=info.hooks[0].schedule[0 if hour>=6 and hour<12 else 1 if hour>=12 and hour<18 else 2]
			scene.get_node("a01_bucht/a01_fenn").global_position=scene.to_global(Vector3(row[2],.5,row[3]))
		"a02":scene.get_node("a02_child").a02_set_state(hour,low,false)
		"a03":
			scene.a03_schicht(hour)
			scene.a03_details(not low)
		"a04":
			scene.a04_stunde(hour)
			for tile in scene.get_children():
				if tile.has_method("a04_details"):tile.a04_details(low)
		"a05":
			scene.a05_hour(hour)
			for tile in scene.get_children():
				if tile.has_method("a05_detail"):tile.a05_detail(low)
		"a06":
			scene.a06_hour(hour)
			scene.a06_low(low)
		"a07":scene.get_node("a07_steinfurt").a07_hour(hour)
		"a08":scene.a08_state(hour,low,false)
		"a09":scene.get_node("a09_caldris").a09_hour(hour)
		"a10":
			var t=scene.get_node("a10_85_26")
			t.a10_hour(hour)
			t.a10_detail(low)
		"a11":
			scene.a11_hour(hour)
			for m in scene.find_children("*","MeshInstance3D",true,false):
				if m.has_meta("a11_detail"):m.visible=not low
		"a12":
			scene.a12_hour(hour)
			scene.a12_details(low)
	message=""
	timeout=0.

func read_at(pos:Vector3)->String:
	# Never call actions that emit a quest event, deliver an item, flag a receipt
	# or trigger a production interaction. Resolve only the local text.
	var p=scene.to_local(pos)
	match id:
		"a01":
			if pos.distance_to(scene.get_node("a01_bucht/a01_fenn").global_position)<2.7:return info.dialogues[0].text
		"a02":return scene.get_node("a02_child").a02_talk(pos)
		"a03":return scene.a03_abholen(pos,day)
		"a04":
			var idx=scene.a04_nahe(pos)
			if idx>=0:return info.dialogues[idx].text
		"a05":
			if p.distance_to(scene.nela.position)<3.:return info.dialogues[0].text
		"a06":return scene.a06_read(scene.a06_near(p))
		"a07":
			var cell=scene.get_node("a07_steinfurt")
			return cell.a07_interact(cell.to_local(pos))
		"a08":
			if scene.a08_near(p):return info.dialogues[0].text
		"a09":
			var cell=scene.get_node("a09_caldris")
			return cell.a09_interact(cell.to_local(pos))
		"a10":
			var hook=scene.get_node("a10_85_26").a10_near(pos)
			return hook.get("text","")
		"a11":
			if p.distance_to(scene.a11_mira.position)<1.9:return info.dialogues[0].text
			if p.distance_to(Vector3(1654,9,5754))<1.8:return info.dialogues[1].text
		"a12":return scene.a12_check(p,false)
	return ""

func reset(slot):
	stop=slot
	var row=STOPS[id] if slot==0 else EXTRA[id][slot-1]
	label=row[0]
	feet.position=row[1]
	last_safe=feet.position
	y_floor=feet.position.y
	feet.velocity=Vector3.ZERO
	yaw=row[2]
	pitch=-.07
	zoom=1.
	message=""
	timeout=0.
	waits=2
	view()

func view():
	var focus=feet.global_position+Vector3.UP*1.61
	if elevated:
		var j=clampf(-pitch+.48,.19,1.27)
		var d=(43. if id in ["a10","a11"] else 27.)*zoom
		var forward=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var target=focus+forward*minf(13.,d*.6)
		cam.position=target-forward*(d*cos(j))+Vector3.UP*d*sin(j)
		cam.look_at(target,Vector3.UP)
	else:
		cam.position=focus
		cam.rotation=Vector3(pitch,yaw,0.)

func move(dt:float,motion:Vector2,speed:float):
	if waits>0:
		waits-=1
		return
	if motion.length_squared()>.001:elevated=false
	var v=motion.limit_length().rotated(-yaw)*speed
	feet.velocity=Vector3(v.x,-2. if feet.is_on_floor() else maxf(-18.,feet.velocity.y-22.*dt),v.y)
	feet.move_and_slide()
	if feet.is_on_floor():
		last_safe=feet.position
	elif feet.position.y<last_safe.y-3.8 or feet.position.y<y_floor-32.:
		feet.position=last_safe+Vector3.UP*.1
		feet.velocity=Vector3.ZERO
		message="Rand der Ortsprobe"
		timeout=1.6
	if timeout>0:
		timeout-=dt
		if timeout<=0:message=""
	view()

func key(event):
	if event is InputEventKey:
		if event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE,KEY_M:return "leave"
				KEY_N:switch_time(21 if hour>=6 and hour<19 else 9)
				KEY_V:
					elevated=not elevated
					pitch=-.07
					view()
				KEY_HOME:reset(stop)
				KEY_TAB:
					if EXTRA.has(id):reset((stop+1)%(EXTRA[id].size()+1))
				KEY_E:
					message=read_at(feet.global_position)
					timeout=6.
					if message=="":
						message="Geh zum Gespräch näher heran."
						timeout=2.
		return "handled"
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			looking=event.pressed
			return "handled"
		if elevated and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if event.pressed:
				zoom=clampf(zoom*(1.15 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else .87),.45,3.8)
				view()
			return "handled"
	if event is InputEventMouseMotion and looking:
		yaw=wrapf(yaw-event.relative.x*.005,-PI,PI)
		pitch=clampf(pitch-event.relative.y*.004,-1.23,1.23)
		view()
		return "handled"
	return ""

func overlay(h):
	if not is_instance_valid(viewport):return
	if viewport.size!=Vector2i(h.size):viewport.size=Vector2i(h.size)
	if DisplayServer.get_name()!="headless":h.draw_texture_rect(viewport.get_texture(),Rect2(Vector2.ZERO,h.size),false)
	h.box(23,22,319,87,Color("102532f0"),h.gold,8)
	h.text(41,32,label,26,h.white,h.serif,false,285)
	h.text(41,72,"Ortsprobe E1    /    "+id.to_upper()+"    ·    %02d Uhr"%hour,16,h.gold,h.bold,false,284)
	h.btn(h.W-212,23,190,49,"Atlas   ·   Esc","back",3,17)
	if EXTRA.has(id):h.btn(h.W-212,82,190,42,"Standort   ·   Tab","arvenna816:stop",0,16)
	h.box(h.cx-248,25,496,45,Color("102532ee"),h.gold,5)
	h.text(h.cx,36,"Vorschau   ·   Keine Reise oder Belohnung",17,h.white,h.bold,true,475)
	var line=read_at(feet.global_position)
	if message!="":
		h.box(h.cx-389,h.H-167,778,87,Color("102532f4"),h.gold,6)
		h.para(h.cx-368,h.H-156,message,737,17,h.white,21)
	elif line!="":
		h.btn(h.cx-130,h.H-132,260,46,"Ansehen   ·   E","arvenna816:talk",1,17)
	if not elevated:h.draw_circle(Vector2(h.cx,h.cy),2.5,h.white)
	h.box(h.cx-518,h.H-68,1036,46,Color("102532ef"),h.gold,6)
	h.text(h.cx,h.H-56,"WASD  Gehen     /     Rechts ziehen  Blick     /     E  Ansehen     /     V  Überblick     /     N  Tag oder Nacht     /     Pos1  Start",16,h.white,h.bold,true,1007)

func dispose(g):
	g.world.visible=visible_before
	viewport.free()
	viewport=null
