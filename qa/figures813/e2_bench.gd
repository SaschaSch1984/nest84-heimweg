extends SceneTree
# Test only the people pipeline. The camera, stock motion driver and rendered
# surface are real. No map, simulation, persistent profiles or world loading.
const Actor=preload("res://actors.gd")
const Driver=preload("res://figures813/motion.gd")
const Identity=preload("res://identity.gd")
const Cart=preload("res://roadcart811.gd")
const DT=1./60.
const WARM=10
const SAMPLES=30
const REPEATS=12
# The first 17 repeat the build roster from the private E1 probe.
const CAST=["hero","woman","man","maid","smith","grandma","mother","youth","father","mira","jorin","man","woman","maid","grandma","father","youth",
	"boy","girl","grandpa","innkeeper","tavia","hasko","lina2","lina3","liora","sabela","elou","elin","rike","mareva","oskar"]
const ROLES=["hero","elske","falk"]
const LABELS=["hero","tailor814","bridge811"]
var scene=Node3D.new()
var cam=Camera3D.new()
var cart=Cart.new()
var hero
var room=""
var a=Vector2.ZERO
var menu=""
var near=""
var npcs={}
var s={"outdoor_detail":true,"hour":9.14,"weather":0,"day":1}
var polish={"environment":{"wetness":0.0}}
var members=[]
var altered=false
var fails=0
var report={}
var cfg={}
var anchors=[]
var size_n=0
var prefix=""

func _initialize():call_deferred("run")
func ck(ok,msg):
	if not ok:
		fails+=1
		if fails<10:printerr("FAIL E2 ",msg)

func memory():
	var info={"static_bytes":OS.get_static_memory_usage()}
	var f=FileAccess.open("/proc/self/status",FileAccess.READ)
	if f:
		for i in 60:
			var line=f.get_line()
			if line.begins_with("VmRSS:") or line.begins_with("VmHWM:"):
				info[line.get_slice(":",0)]=line.get_slice(":",1).strip_edges().get_slice(" ",0).to_int()
	return info

func stage():
	root.add_child(scene)
	root.msaa_3d=Viewport.MSAA_DISABLED
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	scene.add_child(cam)
	scene.add_child(cart)
	cam.fov=52.
	cam.far=96.
	cam.current=true
	var light=DirectionalLight3D.new()
	scene.add_child(light)
	light.rotation=Vector3(-.74,-.62,0.)
	light.shadow_enabled=false
	light.light_energy=1.07
	light.light_color=Color("ffebc3")
	var sky=Environment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("304750")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("d4e2eb")
	sky.ambient_light_energy=.42
	cam.environment=sky

func build(n):
	var before=OS.get_static_memory_usage()
	var start=Time.get_ticks_usec()
	for i in n:
		var actor=Actor.new()
		scene.add_child(actor)
		if altered:actor.call("setup",CAST[i],ROLES[i] if i<3 else "person")
		else:actor.setup(CAST[i])
		if i==0:actor.outfit(cfg)
		if i==2:actor.life_style(5)
		members.append(actor)
	var dt=Time.get_ticks_usec()-start
	return {"us":dt,"bytes":OS.get_static_memory_usage()-before}

func attach():
	hero=members[0]
	var begin=Time.get_ticks_usec()
	for i in members.size():
		var model=members[i]
		model.clock=i*.37
		model.rotation.y=PI
		model.figures813=Driver.new()
		model.figures813.attach(self,model)
		model.figures813.tag(LABELS[i] if i<3 else CAST[i],CAST[i])
		if i==2:cart.kit(model,true)
	return Time.get_ticks_usec()-begin

func discard():
	hero=null
	for model in members:
		if model.figures813!=null:model.figures813.release()
		model.free()
	members.clear()

func arrange(depth):
	anchors.clear()
	var cols=mini(size_n,8)
	var rows=ceili(size_n/float(cols))
	# Keep every character in the frustum, with all NPCs in one distance band.
	cam.position=Vector3(0.,6.2,0.)
	cam.look_at(Vector3(0.,.97,-depth-.54*(rows-1)))
	for i in size_n:
		var count=mini(cols,size_n-(i/cols)*cols)
		var offset=Vector3((i%cols-.5*(count-1))*1.18,0.,-depth-(i/cols)*1.1)
		anchors.append(offset)
		members[i].position=offset

func pose(frame):
	var t=frame*DT
	for i in size_n:
		var model=members[i]
		if i==0:model.locomotion(DT,Vector2.ZERO,0.,Vector2.ZERO)
		else:model.position=anchors[i]+Vector3(0.,0.,.22*sin(4.4*t+.64*i))
		model.pose(DT,i!=0,0.)

func counters():
	return [root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
		root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)]

func verify(lod):
	var bins=[0,0,0]
	var phases=[]
	var heads={}
	for i in size_n:
		var model=members[i]
		bins[model.figures813.lod]+=1
		phases.append(snappedf(model.figures813.phase(),.00001))
		ck(model.visible and model.body.is_visible_in_tree() and model.rig.head.global_transform.is_finite(),"finite, visible "+str(i))
		for y in [.08,1.82]:
			ck(cam.is_position_in_frustum(model.global_position+Vector3.UP*y),"camera "+str(i))
		if altered:ck(model.e1_role==(ROLES[i] if i<3 else "person"),"selection "+CAST[i])
		heads[model.rig.head.mesh.get_instance_id()]=true
	ck(bins[lod]==(size_n if lod==0 else size_n-1) and bins[0]==(size_n if lod==0 else 1),"distance band "+str(bins))
	return {"bands":bins,"phase":phases,"camera":str(cam.global_transform),"anchors":str(anchors),"head_meshes":heads.size()}

func band(label,depth,lod,reduced):
	s.outdoor_detail=not reduced
	arrange(depth)
	var frames=[]
	var start=Time.get_ticks_usec()
	var prev=start
	for j in WARM+SAMPLES:
		var begin=Time.get_ticks_usec()
		pose(j)
		var done=Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var end=Time.get_ticks_usec()
		var visible=counters()
		frames.append([end-prev,done-begin,visible[0],visible[1]])
		prev=end
	var row=verify(lod)
	for frame in frames.slice(WARM):ck(frame[2]>0 and frame[3]>0,"missing draw counters")
	row["frames"]=frames
	row["memory"]=memory()
	row["reduced"]=reduced
	row["depth"]=depth
	report["bands"][label]=row
	# Screenshots are taken only after all interval samples for this band.
	if label in ["near_normal","far_reduced"]:
		var img=root.get_texture().get_image()
		ck(img!=null and img.get_size()==Vector2i(800,450),"image dimensions")
		if img!=null:ck(img.save_png(prefix+"_"+label+".png")==OK,"png")
	print("E2_BAND ",label," n=",size_n," bins=",row.bands," calls=",frames.back()[2]," primitives=",frames.back()[3])

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or DisplayServer.get_name()=="headless":
		quit(3)
		return
	var args=OS.get_cmdline_user_args()
	if args.size()!=2 or not args[0].to_int() in [2,16,17,32] or FileAccess.file_exists(args[1]):
		quit(3)
		return
	seed(81603)
	size_n=args[0].to_int()
	prefix=args[1].get_basename()
	altered=FileAccess.file_exists("res://figures813/e1_model.gd")
	Engine.max_fps=0
	stage()
	cfg=Identity.starter([0,0,0,0],Identity.preset(0))
	await RenderingServer.frame_post_draw
	report={"variant":"work" if altered else "base","version":ProjectSettings.get_setting("application/config/version"),"engine":Engine.get_version_info().string,
		"adapter":RenderingServer.get_video_adapter_name(),"driver":RenderingServer.get_current_rendering_driver_name(),
		"method":RenderingServer.get_current_rendering_method(),"display":DisplayServer.get_name(),"cpu":OS.get_processor_name(),"threads":OS.get_processor_count(),
		"viewport":str(root.get_visible_rect().size),"count":size_n,"cast":CAST.slice(0,size_n),"hero":cfg.portrait,"initial":memory(),
		"step":DT,"warm":WARM,"samples":SAMPLES,"rebuilds":[],"bands":{}}
	ck(root.get_visible_rect().size==Vector2(800,450),"physical viewport "+str(root.get_visible_rect().size))
	ck(report.adapter!="" and report.method=="gl_compatibility","rendering method")
	var first=build(size_n)
	first.attach_us=attach()
	arrange(7.5)
	var start=Time.get_ticks_usec()
	pose(0)
	first.pose_us=Time.get_ticks_usec()-start
	await RenderingServer.frame_post_draw
	first.draw_us=Time.get_ticks_usec()-start
	first.counters=counters()
	first.memory=memory()
	report.first=first
	verify(0)
	discard()
	await RenderingServer.frame_post_draw
	if OS.get_environment("E2_FIRST_ONLY")!="1":
		for j in REPEATS:
			report.rebuilds.append(build(size_n))
			if j<REPEATS-1:
				discard()
				await RenderingServer.frame_post_draw
		report.reattach_us=attach()
		for reduced in [false,true]:
			var suffix="_reduced" if reduced else "_normal"
			await band("near"+suffix,7.5,0,reduced)
			await band("mid"+suffix,16. if reduced else 24.5,1,reduced)
			await band("far"+suffix,34.,2,reduced)
		discard()
	scene.free()
	report.errors=fails
	var dst=FileAccess.open(args[1],FileAccess.WRITE)
	if dst==null:
		quit(4)
		return
	dst.store_line(JSON.stringify(report,"",true,true))
	dst.close()
	print("BENCH_E2 n=",size_n," errors=",fails)
	quit(1 if fails>0 else 0)
