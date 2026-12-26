extends SceneTree
# Controlled E2 gameplay probe. Loads either private tree via the same external script.
const ID=preload("res://identity.gd")
const STEP=1./24.
const KEY="hw1_sword_0_0"
var g
var failed=0
var checks=0
var altered=false
var output=""
var active=""
var stage_mode=""
var full=OS.get_environment("E2_FULL")=="1"
var live=false
var frames=0
var audit:FileAccess

func _initialize():call_deferred("run")
func ck(ok,msg):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL E2 ",msg)
	return ok

func start_album(key,width,height):
	active=key

func snap(tag:String,stage=null):
	var editor=stage!=null
	var cam=stage.get_node("Lens") if editor else g.cam
	var actor=stage.get_node("Model") if editor else g.hero
	var lights=[stage.get_node("Key"),stage.get_node("Edge"),stage.get_node("Fill")] if editor else [g.light]
	var meta={"tag":tag,"editor":editor,"time":frames*STEP,"rain":0. if editor else g.polish.environment.wetness,
		"hero":actor.visible,"skin":actor.costume,"profile":actor.outfit_data.get("portrait",{}),
		"wear":{} if editor else g.s.worn,"hour":0. if editor else g.s.hour,"weather":0 if editor else g.s.weather,
		"position":[actor.position.x,actor.position.y,actor.position.z],"step":actor.step,"facing":actor.rotation.y}
	if live:
		var vp=stage if editor else root
		if not editor:
			g.s.shadow=false
			g.light.shadow_enabled=false
			root.msaa_3d=Viewport.MSAA_DISABLED
			g.cam.far=44.
		meta.far=cam.far
		meta.msaa=vp.msaa_3d
		meta.camera=[cam.global_basis.x,cam.global_basis.y,cam.global_basis.z,cam.global_position]
		meta.fov=cam.fov
		meta.light=lights.map(func(src):return [src.global_basis.z,src.light_color,src.light_energy])
		audit.store_line(JSON.stringify(meta,"",true,true))
		audit.flush()
		if editor:stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		await process_frame
		await RenderingServer.frame_post_draw
		var img=vp.get_texture().get_image()
		if ck(img!=null,"live image "+tag):
			var path=output.path_join(active)
			DirAccess.make_dir_recursive_absolute(path)
			if full and active=="motion":ck(img.save_jpg(path.path_join(tag+".jpg"),.969)==OK,"save "+tag)
			else:ck(img.save_png(path.path_join(tag+".png"))==OK,"save "+tag)
			var calls=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			ck(calls>0 and img.get_size()==vp.size,"live surface "+tag)
			print("VIEW ",tag," size=",img.get_size()," calls=",calls)
	frames+=1

func style(index):
	g.creating=[0,0,0,0] if index==0 else [1,7,7,1]
	g.designing=ID.preset(index)
	g.designing.folk=0
	g.designing.linen=0 if index==0 else 7
	g.designing.aspect=0
	g.designing.height=2

func mirrors():
	start_album("mirror",850,850)
	var m=g.hud.mirror
	m.start(g.hud)
	for i in 2:
		style(i)
		m.refresh()
		ck(m.actor.outfit_data.portrait==g.designing,"mirror identity")
		for view in [0,1,2,3]:
			m.lights(m.vp,1 if view!=3 else 2)
			m.select_view(mini(2,view))
			# Lock the head-following portrait lens to its original world height.
			if view==0:m.vp.get_node("Lens").position.y=[1.6227502823,1.5928553343][i]
			if view==3:m.camera(m.vp,PI-.53,2,.82)
			await snap(("man" if i==0 else "woman")+str(view),m.vp)
		var before=m.actor.rig.head
		m.actor.outfit(ID.starter(g.creating,g.designing).merged({"head":1},true))
		ck(m.actor.rig.head!=before and m.actor._item("head")==1,"helmet on")
		m.refresh()
		ck(m.actor._item("head")==0,"helmet off")
	m.free_stages()
	g.show_screen("")
	await process_frame

func new_game(i):
	style(i)
	root.disable_3d=true
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.hud.photo=true
	g.hud.visible=false
	g.cam.fov=55.
	g.s.shadow=false
	g.s.day=1
	g.s.tempo=120
	g.track=""
	g.route.clear()
	g.s.weather=0
	g.s.hour=9.14
	g.clockwork.apply()
	g.hero.clock=1.1
	print("GRID ",g.grid.region)
	# Only QA. Manual routes need no navigation grid. Drop geometry beyond
	# the camera corridor before rendering on the software adapter.
	g.grid.clear()
	var dropped:=0
	var zone:=AABB(Vector3(-65,-100,-75),Vector3(130,300,194))
	for m in g.landscape.find_children("*","MeshInstance3D",true,false):
		if not zone.intersects(m.global_transform*m.get_aabb()):
			m.visible=false
			m.mesh=null
			dropped+=1
	print("QA distant landscape ",dropped)
	root.disable_3d=false
	ck(g.hero.outfit_data.portrait==g.designing,"runtime identity")
	ck(not g.s.theo_found and not g.theo.visible and g.s.worn.weapon==0 and g.s.worn.has("offhand"),"starting inventory")
	print("START ",i," ",g.s.worn," ",g.hero.outfit_data.portrait," head ",g.hero.rig.head.mesh.get_faces().size()/3)
	if altered:
		ck(g.hero.e1_role=="hero" and g.npcs.tailor814.ob.e1_role=="elske" and g.npcs.bridge811.ob.e1_role=="falk","selected roles")
		ck(g.npcs.patrol811.ob.e1_role=="borik","south guard")
		for k in g.npcs:
			var n=g.npcs[k]
			if k in ["bridge811","tailor814"] or n.item or not "e1_role" in n.ob:continue
			if n.ob.kind in n.ob.VILLAGERS or n.ob.kind in n.ob.LINA or n.ob.kind in n.ob.GHOULS or n.ob.kind in ["hero","mira","jorin","smith","innkeeper","ally0","ally1","ally2"] or (n.ob.kind in n.ob.HOUSE and n.ob.kind not in ["armor","crossbow"]):
				ck(n.ob.e1_model!=null,"missing "+str(k))
			elif n.ob.kind not in ["elian","alva"]:
				ck(n.ob.e1_role=="","excluded "+str(k))
		ck(g.life86.quay.pilot.e1_role=="person","ferry pilot")
		print("ROSTER ",g.npcs.size())

func place(p,angle=0.):
	g.a=p
	g.face=Vector2.UP.rotated(-angle)
	g.hero.position=g.v3(g.a)
	g.hero.rotation.y=angle
	g.yaw=angle
	g.route.clear()
	g.track=""
	g.landscape.stream(g.a)
	g.update_cam(STEP,true)

func road(i):
	var prefix="road_m" if i==0 else "road_f"
	place(Vector2(0,40.))
	for k in 18:g._process(STEP)
	g.yaw=0.
	g.elev=.205
	g.zoom=6.4
	g.update_cam(STEP,true)
	ck(g.hero.visible and g.hero.is_visible_in_tree(),"normal rear visible")
	await snap(prefix+"_game")
	g.elev=.109
	g.zoom=2.95
	g.update_cam(STEP,true)
	ck(g.hero.visible,"near rear visible")
	await snap(prefix+"_near")
	g.s.weather=1
	g.clockwork.apply()
	for k in 8:g._process(STEP)
	g.yaw=2.69
	g.elev=.125
	g.zoom=2.76
	g.update_cam(STEP,true)
	await snap(prefix+"_rain")
	g.s.weather=0
	g.clockwork.apply()

func dialog(id):
	var falk=id=="bridge811"
	var label="falk" if falk else "elske"
	g.s.hour=9.146
	g.clockwork.apply()
	g.roadfolk.tick(STEP)
	var n=g.npcs[id]
	var p=n.p+Vector2(-1.35,-1.27) if falk else n.p+Vector2(0.,1.5)
	place(p)
	n.ob.clock=.78
	for k in 14:g._process(STEP)
	ck(g.near==id,"interaction "+label+" found "+g.near)
	g.dispatch(id)
	if not ck(g.menu=="dialog","dialog "+label):return
	var freeze=g.s.hour
	for k in 19:g._process(STEP)
	ck(g.s.hour==freeze and n.ob.is_visible_in_tree(),"dialog clock "+label)
	await snap(label+"_dialog")
	# Tight lens at the same viewpoint as the normal dialogue camera.
	var before=g.cam.fov
	var root_point=g.v3(n.p,1.52 if falk else 1.46)
	g.cam.look_at(root_point)
	g.cam.fov=20.
	await snap(label+"_close")
	g.cam.fov=before
	g.show_screen("")

func group():
	var w=g.roadfolk
	var row=w.ROSTER["bridge811"]
	var route=w._routes.bridge811
	var arrive=(2.*route.length+row[6]*row[4]-(12.4+7.)-row[5])/row[4]
	g.s.hour=9.+arrive/(g.s.tempo*2.5)
	g.clockwork.apply()
	place(Vector2(-.65,11.67),-.83)
	for k in 6:g._process(STEP)
	g.hero.visible=true
	g.cam.global_position=g.v3(Vector2(-4.83,6.52),1.45)
	g.cam.look_at(g.v3(Vector2(.42,12.41),1.))
	g.cam.fov=32.
	ck(g.hero.visible and w.horse.visible and g.npcs.bridge811.ob.visible,"guard horse and player")
	await snap("market")
	g.s.outdoor_detail=false
	g.polish.set_enabled(false)
	for k in 8:g._process(STEP)
	g.cam.global_position=g.v3(Vector2(-4.83,6.52),1.45)
	g.cam.look_at(g.v3(Vector2(.42,12.41),1.))
	g.cam.fov=32.
	await snap("market_reduced")
	g.s.outdoor_detail=true
	g.polish.set_enabled(true)
	g.cam.fov=55.

func motion():
	var h=g.hero
	start_album("motion",960,600)
	place(Vector2(0.,44.))
	g.s.hour=9.
	g.clockwork.apply()
	g.cam.fov=36.
	for i in 72:
		# A short accessible walk and sprint on the road via the native displacement and pose API.
		if i<61:
			var speed=1.62 if i<32 else 5.1
			var to=g.shift(g.a,Vector2.UP*speed*STEP)
			var delta=to-g.a
			g.a=to
			h.position=g.v3(to)
			h.locomotion(STEP,delta,0.,Vector2.ZERO)
			h.pose(STEP,true,0.)
		else:
			h.locomotion(STEP,Vector2.ZERO,0.,Vector2.ZERO)
			h.pose(STEP,false,0.)
		var t=smoothstep(.0,1.,i/69.)
		var angle=lerpf(.18,2.1,t)
		g.cam.position=h.position+Vector3(sin(angle)*3.95,1.56,cos(angle)*3.95)
		g.cam.look_at(h.position+Vector3.UP*.94)
		if full or i in [3,14,24,32,39,45,56,62,69]:await snap("stride_%03d"%i)
	ck(h.position.z<37. and h.visible,"walk and run")
	# Controlled QA workshop recipe from qa/forge_style.gd, local profile only.
	var saved=g.a
	place(g.npcs[g.inv.work.OUTSIDE[0]].p)
	for j in 3:g._process(STEP)
	g.s.coins=2500
	g.s.trade.fill(10)
	g.s.metal=99
	g.s.hw_stock={"steel":5,"dragonleather":5,"ruby":5,"gold":5,"rosewood":5}
	ck(g.smith.refresh().ok,"workshop")
	var req=g.smith.forge.current_request(KEY)
	req.parts={"blade":"steel","grip":"dragonleather","guard":"gold","pommel":"ruby","scabbard":"rosewood"}
	var plan=g.smith.forge.plan_craft(req)
	if not ck(plan.ok,"test recipe"):return
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	var result=g.smith.transact(plan)
	if not ck(result.ok,"test sword "+str(result.get("errors",[]))):return
	g.inv.equip(g.inv.arsenal.lookup[KEY])
	g.inv.dress()
	if not ck(h.rig.has("forge_hand"),"forge socket"):return
	# A single test dummy is spawned only in this isolated QA scene.
	place(Vector2(35.,67.))
	ck(not g.wild86.safe(g.a) and not g.wild86.safe(g.a+Vector2.RIGHT*1.35),"outside the protected area")
	h.visible=true
	var b=g.battle
	g.face=Vector2.RIGHT
	h.rotation.y=-PI/2.
	b.spawn("wolf",g.a+Vector2.RIGHT*1.35)
	var wolf=g.units.back()
	wolf.recover=7.
	var initial=wolf.hp
	var hits=b.hits
	var contact=-1
	g.forge_style.tick(STEP)
	for i in 48:
		if i==6:g.forge_style.start_draw()
		if i==24:b.attack()
		h.locomotion(STEP,Vector2.ZERO,0.,Vector2.ZERO)
		h.pose(STEP,false,clampf(b.swing/.30,0.,1.))
		b.tick(STEP)
		g.forge_style.tick(STEP)
		if wolf.hp<initial and contact<0:contact=i
		if i in [13,26]:
			ck(h.rig.forge_hand.get_parent().transform.is_equal_approx(Transform3D.IDENTITY),"weapon socket "+str(i))
		var t=smoothstep(0.,1.,float(i)/39.)
		g.cam.position=h.position+Vector3(.58+1.23*(1.-t),1.37,3.52)
		g.cam.look_at(h.position+Vector3(.58,.87,0.))
		ck(h.is_visible_in_tree() and wolf.ob.is_visible_in_tree() and g.cam.is_position_in_frustum(h.global_position+Vector3.UP) and g.cam.is_position_in_frustum(wolf.ob.global_position+Vector3.UP*.45),"draw framing "+str(i))
		if full or i in [0,8,13,16,21,24,26,28,30,34,41,47]:await snap("draw_%03d"%i)
	ck(contact>24 and b.hits==hits+1,"single confirmed hit")
	print("CONTACT ",contact," HP ",initial," -> ",wolf.hp," hits ",b.hits-hits)
	g.a=saved

func gallery():
	# Separate casting checks in the game's own portrait room. No world actors moved.
	var m=g.hud.mirror
	m.h=g.hud
	var v=m.stage(Vector2i(640,640))
	var cam=v.get_node("Lens")
	m.lights(v,0)
	var model=v.get_node("Model")
	start_album("folk",640,640)
	for j in 8:
		var preset=[0,3,2,4,1,5,0,3][j]
		var profile=ID.preset(preset)
		profile.folk=j
		profile.aspect=(j+1)%3
		var suit=ID.starter(ID.PRESETS[preset][1],profile)
		model.outfit(suit)
		model.clock=.365
		model.rotation.y=PI+.215
		model.pose(0.,false,0.)
		cam.fov=17. if j<4 else 19.
		var y=1.60*model.body.scale.y
		cam.position=Vector3(0.,y+.04,2.52)
		cam.look_at(Vector3(0.,y,0.))
		ck(model.outfit_data.portrait==profile,"people preset "+str(j))
		await snap("folk_"+str(j),v)
	for j in [1,3,5,6]:
		var kit=ID.starter(ID.PRESETS[2][1],ID.preset(2))
		kit.head=j
		model.outfit(kit)
		model.clock=.376
		model.pose(0.,false,0.)
		cam.fov=21.
		var y=1.635*model.body.scale.y
		cam.position=Vector3(0.,y+.04,2.52)
		cam.look_at(Vector3(0.,y,0.))
		await snap("cover_"+str(j),v)
	model.free()
	start_album("people",640,640)
	var kinds=["boy","youth","man","father","grandpa","girl","maid","woman","mother","grandma","smith","mira","jorin","sabela","tavia","innkeeper","brannok","oskar","liora","elou","lina1","lina4","alva","elian","kuno","birk","mats","hannes"]
	for j in kinds.size():
		var id=kinds[j]
		model=load("res://actors.gd").new()
		model.name="Model"
		v.add_child(model)
		if altered:model.call("setup",id,"person")
		else:model.setup(id)
		if id in model.VILLAGERS:model.life_style((j*7+3)%16)
		if altered:ck(model.e1_role in ["person","infant"],"person "+id)
		model.clock=.365
		model.rotation.y=PI+.286
		model.pose(0.,false,0.)
		var y=(1.552 if not model.seated else 1.22)*model.size
		var z=2.76*model.size
		cam.fov=20. if not model.bulky else 23.
		cam.position=Vector3(0.,y+.054,z)
		cam.look_at(Vector3(0.,y,0.))
		if model.baby:
			model.rotation.y=.27
			cam.position=Vector3(.51,1.58,-1.62)
			cam.look_at(Vector3(0.,.476,0.))
			cam.fov=34.
		await snap(id,v)
		model.free()
	v.free()

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	altered=FileAccess.file_exists("res://figures813/e1_model.gd")
	live=DisplayServer.get_name()!="headless"
	output=OS.get_environment("E2_OUTPUT")
	stage_mode=OS.get_environment("E2_STAGE")
	if live and output.is_empty():
		quit(3)
		return
	if live:
		DirAccess.make_dir_recursive_absolute(output)
		audit=FileAccess.open(output.path_join("live.jsonl"),FileAccess.WRITE)
		print("ADAPTER ",RenderingServer.get_video_adapter_name())
	seed(1681603)
	root.size=Vector2i(960,600)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if not g.slots_empty():
		quit(3)
		return
	var expected=0
	match stage_mode:
		"mirror":
			await mirrors()
			expected=8
		"gallery":
			await gallery()
			expected=40
		"world":
			start_album("game",1280,800)
			await new_game(0)
			await road(0)
			await dialog("tailor814")
			await dialog("bridge811")
			await group()
			expected=9
		"action":
			start_album("game",1280,800)
			await new_game(1)
			await road(1)
			await motion()
			expected=123 if full else 24
		_: ck(false,"unknown stage")
	if live:audit.close()
	ck(frames==expected,"full sequence")
	g.started=false
	g.queue_free()
	await process_frame
	print("E2 VIEWS checks=",checks," errors=",failed," frames=",frames," live=",live)
	quit(1 if failed>0 else 0)
