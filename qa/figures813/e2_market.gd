extends SceneTree
# Same external script on both E2 trees. Cold starts are per-process actor setup,
# excluding the main scene import. The isolated cast reuses actual world actors.
const Actor=preload("res://actors.gd")
const Identity=preload("res://identity.gd")
const DT=1./60.
const WARM=36
const N=96
const REPEATS=12
const PROFILES=["hero","woman","man","maid","smith","grandma","mother","youth","father","mira","jorin","man","woman","maid","grandma","father","youth"]
var g
var altered:=false
var fails:=0
var cast=[]
var ids=[]
var offsets=[]
var render:=false

func _initialize():call_deferred("run")

func require(ok,where):
	if not ok:
		fails+=1
		printerr("FAIL E2M ",where)
	return ok

func sample(kind:String,values:Dictionary):
	values["scene"]=kind
	values["version"]="work" if altered else "base"
	print("BENCH_E2M ",JSON.stringify(values,"",true,true))

func build(batch:int):
	var models=[]
	var config=Identity.starter([0,0,0,0],Identity.preset(0))
	var mem=OS.get_static_memory_usage()
	var start=Time.get_ticks_usec()
	for i in batch:
		var actor=Actor.new()
		root.add_child(actor)
		if altered:
			actor.call("setup",PROFILES[i],["hero","elske","falk"][i] if i<3 else "person")
		else:actor.setup(PROFILES[i])
		if i==0:actor.outfit(config)
		if i==2:actor.life_style(5)
		models.append(actor)
	var elapsed=Time.get_ticks_usec()-start
	var added=OS.get_static_memory_usage()-mem
	var surfaces={}
	for a in models:
		surfaces[a.rig.head.mesh.get_instance_id()]=true
		a.free()
	return [elapsed,added,surfaces.size()]

func creation():
	for batch in [1,PROFILES.size()]:
		var first=build(batch)
		await process_frame
		var hot=[]
		var delta=[]
		for i in REPEATS:
			var info=build(batch)
			hot.append(info[0])
			delta.append(info[1])
			await process_frame
		sample("build_"+str(batch),{"actors":batch,"heads":first[2],"first_us":first[0],"first_bytes":first[1],"warm_us":hot,"warm_bytes":delta})

func market():
	# First time the actual market with its complete simulation and normal camera.
	g.a=Vector2(-3.21,11.38)
	g.hero.position=g.v3(g.a)
	g.s.hour=9.14
	g.s.weather=0
	g.s.day=1
	g.s.tempo=120
	g.clockwork.apply()
	g.route.clear()
	g.track=""
	var cpu=[]
	var total=[]
	var calls=[]
	var memory=0
	for frame in WARM+N:
		var now=Time.get_ticks_usec()
		g._process(DT)
		var done=Time.get_ticks_usec()
		await process_frame
		var end=Time.get_ticks_usec()
		if frame<WARM:continue
		cpu.append(done-now)
		total.append(end-now)
		if render:calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		memory=maxi(memory,OS.get_static_memory_usage())
	var falk=g.npcs.bridge811.ob
	sample("market",{"camera":str(g.cam.global_transform),"at":str(g.a),"watch":str(falk.position),"phase":snappedf(falk.step,.00001),"warm":WARM,"n":N,"cpu_us":cpu,"interval_us":total,"peak_bytes":memory,"draws":calls if render else null})

func place_cast():
	# Isolate a staged workload on existing player and residents after the
	# full market run. All other scenery is hidden, the game remains loaded.
	var stage=Node3D.new()
	g.add_child(stage)
	g.cam.reparent(stage)
	g.light.reparent(stage)
	g.cam.fov=52.
	g.cam.global_position=g.v3(g.a+Vector2(0,8.5),4.4)
	g.cam.look_at(g.v3(g.a+Vector2(0,-6),1.25))
	g.hud.visible=false
	g.world.visible=false
	ids=["hero","bridge811","tailor814","runes814","alchemy814"]
	var pool=g.npcs.keys()
	pool.sort()
	for key in pool:
		if ids.size()>=17:break
		if key in ids or g.npcs[key].item:continue
		var m=g.npcs[key].ob
		if m is Actor and m.kind in Actor.VILLAGERS:ids.append(key)
	if not require(ids.size()==17,"roster size"):return
	for i in ids.size():
		var key=ids[i]
		if not require(key=="hero" or key in g.npcs,"actor "+key):return
		var m=g.hero if i==0 else g.npcs[key].ob
		m.reparent(stage)
		m.body.visible=true
		m.visible=true
		cast.append(m)
		var offset:=Vector2.ZERO
		if i>0:
			var row=(i-1)/4
			var col=(i-1)%4
			offset=Vector2((col-1.5)*(1.55+.45*row),-[7.,16.,26.,34.][row])
		offsets.append(offset)
		m.position=g.hero.position+Vector3(offset.x,0.,offset.y)
		m.rotation.y=PI
		m.clock=.37*i
		m.figures813.release()
		require(g.cam.is_position_in_frustum(m.global_position+Vector3.UP),"camera "+key)
		if altered:require(m.get("e1_role")==(["hero","falk","elske"][i] if i<3 else "person"),"role "+key)
	sample("placement",{"cast":ids,"at":str(g.a),"camera":str(g.cam.global_transform),"offsets":str(offsets),"dt":DT,"hour":g.s.hour,"weather":g.s.weather,"display":DisplayServer.get_name(),"adapter":RenderingServer.get_video_adapter_name(),"engine":Engine.get_version_info().string,"size":str(root.size)})

func performance(count:int,reduced:bool):
	g.s.outdoor_detail=not reduced
	var label=("many" if count>1 else "single")+("_reduced" if reduced else "_normal")
	for i in cast.size():
		var model=cast[i]
		model.visible=i<count
		model.clock=.37*i
		model.figures813.release()
	var cpu=[]
	var total=[]
	var calls=[]
	var memory=0
	var ticks=[]
	for i in count:ticks.append(cast[i].figures813.poses)
	for frame in WARM+N:
		var now=Time.get_ticks_usec()
		var t=DT*frame
		for i in count:
			var model=cast[i]
			var fx=sin(2.5*t+.61*i)
			model.position=g.hero.position+Vector3(offsets[i].x,0.,offsets[i].y+.42*fx) if i else model.position
			if i==0:model.locomotion(DT,Vector2.ZERO,0.,Vector2.ZERO)
			model.pose(DT,i!=0,0.)
		var done=Time.get_ticks_usec()
		await process_frame
		var end=Time.get_ticks_usec()
		if frame<WARM:continue
		cpu.append(done-now)
		total.append(end-now)
		if render:calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		memory=maxi(memory,OS.get_static_memory_usage())
	var lod=[0,0,0]
	var visible=0
	var phases=[]
	for i in cast.size():
		if not cast[i].is_visible_in_tree() or not cast[i].body.is_visible_in_tree():continue
		visible+=1
		var drive=cast[i].figures813
		lod[drive.lod]+=1
		ticks[i]=drive.poses-ticks[i] if i>0 else WARM+N
		phases.append(snappedf(drive.phase() if i>0 else cast[i].step,.00001))
		require(g.cam.is_position_in_frustum(cast[i].global_position+Vector3.UP),"final camera "+ids[i])
	require(visible==count,label+" visible count")
	require(lod==([1,0,0] if count==1 else ([5,4,8] if reduced else [9,4,4])),label+" detail bands")
	sample(label,{"visible":visible,"lod":lod,"poses":ticks,"phase":phases,"warm":WARM,"n":N,"cpu_us":cpu,"interval_us":total,"peak_bytes":memory,"draws":calls if render else null})

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	Engine.max_fps=0
	root.size=Vector2i(1280,720)
	altered=FileAccess.file_exists("res://figures813/e1_model.gd")
	render=DisplayServer.get_name()!="headless" and not RenderingServer.get_video_adapter_name().is_empty()
	seed(81603)
	await creation()
	seed(81603)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.hud.photo=true
	await market()
	place_cast()
	if fails==0:
		for reduced in [false,true]:
			for count in [1,17]:await performance(count,reduced)
	g.started=false
	g.queue_free()
	await process_frame
	print("BENCH_DONE ",fails)
	quit(0 if fails==0 else 1)
