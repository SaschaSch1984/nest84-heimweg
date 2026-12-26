extends SceneTree
# 1280 × 720, live Godot viewport, no substitute renderer or relighting.
# XDG_DATA_HOME must be a fresh /tmp/heim-test.XXXXXXXX and SHOTS a writable directory.
# Optional BLICK_MOVIE=1 also captures 24 successive pictures at 12 fps in SHOTS/Markt.
# BLICK_MOVIE=2 captures 120 frames with Falk, the trader and the smith.
# BLICK_DETAIL=1 alone restricts captures to close-ups of guild, smith and rival.
# The scene runs at fixed 24 Hz, not at the rate of readback. No speed measurement.
# This probe selects the starting time, applies the normal rain setting and controls
# the camera. HUD and hero are hidden. The rival starts as
# a normal regional encounter with a fixed seed and a deliberately timed injury.
const DT=1./24.
const STOP=44
const GO=83
var g
var output=""
var long_film=false
var movie=false
var detail=false
var fails=0
var checks=0
var shots=0
var marker=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		fails+=1
		printerr("FAIL ",label)
	return ok
func camera(eye,point,angle):
	g.hero.visible=false
	g.hud.visible=false
	g.cam.fov=angle
	g.cam.global_position=eye
	g.cam.look_at(point)
func photo(label,ix=-1):
	if detail and label not in ["Fenja813-Gilde","Schmied813-Hammer","Rivale813-Flucht","Rivale813-Rueckkehr"]:return
	# Separate warm-up draw for each still and its renderer counters.
	if label!="":
		await process_frame
		await RenderingServer.frame_post_draw
	await process_frame
	await RenderingServer.frame_post_draw
	var calls=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var primitives=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var pic=root.get_texture().get_image()
	if not ck(pic!=null and pic.get_size()==Vector2i(1280,720),"1280 x 720"):return
	if label!="":
		ck(pic.save_png(output.path_join(label+".png"))==OK,label)
		shots+=1
		print("BLICK ",label," view=",g.worldbook.d.view," weather=",g.s.weather," calls=",calls," primitives=",primitives)
		ck(calls>0 and primitives>0,"renderer counters")
	if ix>=0:
		ck(pic.save_png(output.path_join("Markt/%03d.png"%ix))==OK,"frame")
		marker+=1
func scene():
	await g.begin(1)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.hud.photo=true
	g.hud.visible=false
	g.s.weather=0
	g.s.day=1
	g.s.tempo=120
	g.route.clear()
	g.track=""
func market():
	await scene()
	var w=g.roadfolk
	g.a=Vector2(-3.21,11.38)
	g.hero.position=g.v3(g.a)
	var row=w.ROSTER["bridge811"]
	var route=w._routes.bridge811
	var arrive=(2.*route.length+row[6]*row[4]-(12.4+7.)-row[5])/row[4]
	g.s.hour=9.+(arrive-(STOP+36)*DT)/(g.s.tempo*2.5)
	g.clockwork.apply()
	for i in 36:g._process(DT)
	var falk=g.npcs.bridge811.ob
	var first=falk.position.z
	var foot=""
	var planted=Vector3.ZERO
	var drift=0.
	var before=0.
	var gaze=0.
	for i in 126:
		if i==STOP:
			if not ck(g.near=="bridge811","bridge guard"):return
			foot="rfoot" if falk.figures813.support()==0 else "lfoot"
			planted=falk.rig[foot].global_position
			before=falk.rig.head.rotation.y
			g.interact()
			ck(g.menu=="dialog","open dialogue")
		if i==GO:g.show_screen("")
		g._process(DT)
		if i>=STOP and i<GO:
			drift=maxf(drift,planted.distance_to(falk.rig[foot].global_position))
			gaze=maxf(gaze,absf(before-falk.rig.head.rotation.y))
		var frame=(i-16)/2 if movie and i>=16 and i<=62 and i%2==0 else -1
		if long_film:
			frame=(i-10)/2 if i>=10 and i<118 and i%2==0 else -1
		var title={20:"Falk813-Wache",58:"Falk813-Gespraech",102:"Falk813-Runde"}.get(i,"")
		if frame<0 and title=="":continue
		var p=g.npcs.bridge811.p
		var t=smoothstep(.0,1.,float(i)/126.)
		camera(g.v3(Vector2(-5.3+.38*t,p.y-2.6+.82*t),1.31),g.v3(Vector2(-1.96,p.y+.12),.92),40.)
		await photo(title,frame)
	ck(drift<.003 and gaze>.08,"grounded foot and look")
	ck(falk.position.z<first-3.8,"resume patrol")
	print("Falk: drift mm=",drift*1000.," gaze=",gaze)
	var person=g.npcs[w.TRADER].ob
	for i in range(126,192):
		if i==142:
			g.s.weather=1
			g.clockwork.apply()
		g._process(DT)
		if i in [138,158,179]:
			var box=person.find_child("Fracht813",true,false)
			ck(is_instance_valid(box) and box.is_visible_in_tree(),"visible parcel")
			ck(g.clockwork.rain.visible==(i>=142),"weather")
			if i==138:camera(g.v3(Vector2(.10,14.54),1.24),g.v3(Vector2(3.96,12.41),1.00),35.)
			elif i==158:camera(g.v3(Vector2(.43,15.52),1.46),g.v3(Vector2(3.96,12.44),1.00),34.)
			else:camera(g.v3(Vector2(.52,13.58),1.54),g.v3(Vector2(3.10,12.42),1.24),29.)
			await photo({138:"Kara813-Wagen",158:"Kara813-Regen",179:"Kara813-Fracht"}[i])
		if long_film and i%2==0:
			var arc=smoothstep(.0,1.,float(i-126)/64.)
			camera(g.v3(Vector2(.10+.42*arc,14.54-.96*arc),1.24+.30*arc),g.v3(Vector2(3.96-.86*arc,12.41+.01*arc),1.0+.24*arc),35.-6.*arc)
			await photo("",54+(i-126)/2)
	# Identical position, direction and field of view. Simulate two ticks
	# per setting so the renderer sees the new weather and actor detail.
	for variant in 3:
		g.s.weather=0 if variant==0 else 1
		g.worldbook.set_view(0 if variant==2 else 2)
		for step in 2:g._process(DT)
		camera(g.v3(Vector2(-.65,16.75),1.46),g.v3(Vector2(3.79,12.35),1.10),36.)
		await photo(["Markt813-Sonne","Markt813-Regen","Markt813-Sparsam"][variant])
	g.worldbook.set_view(2)
func indoors():
	g.s.weather=0
	g.transition("schmiede")
	g.show_screen("")
	var p=g.npcs.smith.p
	g.a=p+Vector2(.6,2.35)
	g.hero.position=g.v3(g.a)
	var smith=g.npcs.smith.ob
	var up=false
	var down=false
	for i in 88:
		g._process(DT)
		if i<14:continue
		if long_film and i<80 and i%2==0:
			var arc=smoothstep(.0,1.,float(i-14)/64.)
			camera(g.v3(p+Vector2(1.05-.57*arc,3.32),1.35),g.v3(p,1.30),44.)
			await photo("",87+(i-14)/2)
		var hand=smith.rig.rarm.rotation.x
		if not up and hand>1.55:
			camera(g.v3(p+Vector2(1.05,3.32),1.35),g.v3(p,1.30),44.)
			await photo("Schmied813-Hammer")
			up=true
		elif up and not down and hand<.68:
			camera(g.v3(p+Vector2(.74,2.81),1.24),g.v3(p,1.00),41.)
			await photo("Schmied813-Amboss")
			down=true
			if not long_film:break
	ck(up and down,"hammer cycle")
	g.transition("gilde")
	g.show_screen("")
	for id in ["solenne813","sigel8132"]:
		if not ck(id in g.npcs,"guild member "+id):continue
		p=g.npcs[id].p
		g.a=p+Vector2(-2.2,1.2)
		g.hero.position=g.v3(g.a)
		for i in 32:g._process(DT)
		var is_child=id=="solenne813"
		if is_child:camera(g.v3(p+Vector2(-2.13,.97),1.22),g.v3(p,.88),36.)
		else:camera(g.v3(p+Vector2(-1.85,-.44),1.66),g.v3(p,1.41),35.)
		await photo("Solenne813-Fenster" if is_child else "Fenja813-Gilde")
func scar(u,label):
	var body=u.ob
	g.a=u.p+Vector2(3,0)
	g.hero.position=g.v3(g.a)
	g.landscape.stream(g.a)
	g.fauna._weather()
	# Same nearby presentation refresh as during live play.
	for step in 3:
		body.pose(.049,false,0.)
		g.fauna.views.pose(u,.049)
	var stamp=body.find_child("RivalKerbe813",true,false)
	if not ck(is_instance_valid(stamp) and stamp.is_visible_in_tree(),"rival mark "+label):return
	var belly=body.rig.belly
	var box=belly.mesh.get_aabb()
	var center:Vector3=belly.global_transform*box.get_center()
	var axes=belly.global_basis.orthonormalized()
	var radius=maxf(.15,belly.global_basis.x.length()*box.size.x*.5)
	var side=float(stamp.material_override.get_shader_parameter("sign_x"))
	camera(center+axes*Vector3(1.7*side,2.38,-3.76)*radius,center+Vector3.UP*.17*radius,31.)
	await photo(label)
func rival():
	g.to_title()
	await process_frame
	await scene()
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.rivals813.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var found=g.fauna.live.values().filter(func(u):return u.id=="hw001" and u.form=="hw001" and u.biome=="schlund")
	if not ck(found.size()>=2,"real slime encounter"):return
	var u=found[0]
	var uid=u.fauna_id
	g.a=u.p+Vector2.RIGHT*1.35
	g.battle._damage(u,roundi(u.maxhp*.74),g.GOLD,1)
	g.rivals813.tick(.25)
	g.a=u.p+Vector2.RIGHT*6
	g.rivals813.tick(1.)
	if not ck(uid in g.rivals813.book.records and g.fauna.animals.describe(uid).rival,"registered escape"):return
	var hp=u.hp
	await scar(u,"Rivale813-Flucht")
	ck(g.save_game(),"save escape")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.wild86.scout()
	if not ck(uid in g.fauna.live,"same individual"):return
	u=g.fauna.live[uid]
	ck(uid in g.rivals813.book.records and u.hp==hp,"persistent hit points and record")
	await scar(u,"Rivale813-Rueckkehr")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	output=OS.get_environment("SHOTS")
	long_film=OS.get_environment("BLICK_MOVIE")=="2"
	movie=long_film or OS.get_environment("BLICK_MOVIE")=="1"
	detail=not movie and OS.get_environment("BLICK_DETAIL")=="1"
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty() or DisplayServer.get_name()=="headless" or output.is_empty() or not DirAccess.dir_exists_absolute(output):
		quit(3)
		return
	if movie and DirAccess.make_dir_recursive_absolute(output.path_join("Markt"))!=OK:
		quit(3)
		return
	seed(81303)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await market()
	await indoors()
	await rival()
	ck(shots==(4 if detail else 15) and (not movie or marker==(120 if long_film else 24)),"capture count")
	g.started=false
	g.queue_free()
	await process_frame
	print("BLICK813 checks=",checks," shots=",shots," movie=",marker," failures=",fails)
	quit(int(fails>0))
