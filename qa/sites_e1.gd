extends SceneTree
# Campaign integration, in an isolated profile. No test.tscn is ever launched here.
var g
var h
var checks=0
var failed=0
var shots=OS.get_environment("SHOTS")
var e1
const SAMPLES=[Vector3(-3935,.5,-894),Vector3(-166,48,45),Vector3(-6,56,-259.5),Vector3(-1284,36,752),Vector3(-1954,0,-1406),Vector3(-649,27,-1518),Vector3(2168,30,-2187),Vector3(-4594,20,3337.5),Vector3(-879,4,2056),Vector3(2336,26,-3556.65),Vector3(1654,9,5754),Vector3(1807,1,1654)]
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
	return ok
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	h._input(e)
func snap(id):
	if shots=="":return
	h.mouse=Vector2(-30,-30)
	h.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	ck(pic.save_png(shots.path_join(id+".png"))==OK,id+" GL")
	for i in h.hot.size():
		var pair=h.hot[i]
		ck(Rect2(Vector2.ZERO,h.size).encloses(pair[0]),id+" screen "+pair[1])
		for j in i:ck(not pair[0].intersects(h.hot[j][0]),id+" buttons")
func walk(target):
	for n in 450:
		var p=e1.feet.position
		var vec=target-Vector2(p.x,p.z)
		if vec.length()<.099:
			h.joy_vec=Vector2.ZERO
			return true
		h.joy_vec=vec.normalized()
		await physics_frame
	h.joy_vec=Vector2.ZERO
	printerr("stopped ",e1.feet.position," target ",target)
	return false
func snapshot():
	var out=[]
	for k in ["name","coins","lv","rank","talked","done","bag_items","worn","chest_items","day","hour","house","estate","room","pos","lease816","charts816","economy816","theo_found","rivals813","wildlife810"]:
		out.append(g.s.get(k))
	return out.duplicate(true)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	var legacy=OS.get_environment("E1_LEGACY")=="1"
	if not legacy and not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	h=g.hud
	var a=g.arvenna
	for slot in ([1,2] if legacy else [1]):
		g.choose_slot(slot)
		await g.begin(-1 if legacy else 0)
		g.set_process(false)
		g.show_screen("")
		g.optsound=false
		if OS.get_environment("E1_LOW")=="1":g.s.outdoor_detail=false
		ck(g.FILE.begins_with("user://heimweg_e2_0816_"),"private save namespace")
		if legacy:
			ck(g.s.house==(slot==1) and g.s.charts816.owned.size()==5,"legacy ownership")
		else:
			g.transition("gilde",Vector2(9,-4))
			g.dispatch("maptable")
			h.action("charts816:get:world")
			h.action("charts816:get:world")
			ck(g.s.charts816.owned.size()==1,"only one world map")
		a.open()
		var campaign=g.a
		var time=g.playtime
		var world=g.world
		var before=snapshot()
		await snap("Atlas")
		var cells=0
		for i in ([6] if legacy else [6,5,9,4,1,2,3,7,8,10,11,12]):
			var id="a%02d"%i
			h.action("arvenna816:pick:"+id)
			ck(a.selected==id,"select "+id)
			ck(a._pair().size()==2,"contract "+id)
			var disk=FileAccess.get_sha256(g.FILE)
			h.action("arvenna816:site")
			e1=a.site
			if not ck(g.menu=="site_e1" and e1!=null,id+" loaded"):continue
			var rootnode=e1.scene
			ck(e1.viewport.world_3d!=g.world.get_world_3d(),id+" isolated physics")
			ck(e1.low==(not g.s.outdoor_detail),id+" detail mode")
			var seen={}
			for c in rootnode.get_children():
				if c.scene_file_path.contains("/cells/"):
					ck(not seen.has(c.scene_file_path),id+" unique")
					seen[c.scene_file_path]=true
			cells+=seen.size()
			ck(seen.size()==e1.info.cells.size(),id+" count")
			await process_frame
			for tick in (10 if shots=="" else 4):await physics_frame
			ck(e1.feet.is_on_floor(),id+" grounded "+str(e1.feet.position))
			print("SITE ",id," cells ",seen.size()," ground ",e1.feet.position)
			await snap(id+"-walk")
			key(KEY_V)
			await snap(id)
			if i in [4,6,9,11] and shots!="":
				key(KEY_N)
				await snap(id+"-night")
				key(KEY_N)
			key(KEY_V)
			key(KEY_N)
			ck(e1.hour==21,id+" night")
			key(KEY_N)
			ck(e1.hour==9,id+" day")
			ck(e1.read_at(SAMPLES[i-1])!="",id+" interaction")
			ck(e1.read_at(Vector3(0,800,0))=="",id+" no remote access")
			if i==6:
				ck(e1.read_at(SAMPLES[5])!=e1.read_at(Vector3(-650,24,-1519)),"two storeys")
				if shots=="":
					ck(await walk(Vector2(-640,-1518)),"climb")
					ck(await walk(Vector2(-649,-1518)),"enter rental")
					key(KEY_E)
					ck(e1.feet.position.y>26.9 and e1.message==e1.info.dialogues[0].text,"view without purchase")
					print("A06 WALK ",e1.feet.position," ",e1.message)
			if i==8:ck(not e1.scene.letter,"no dispatch")
			if i==11:ck(not e1.scene.a11_given,"no chart")
			if i in [11,5,4]:
				for s in e1.EXTRA[id].size():
					key(KEY_TAB)
					for tick in 9:await physics_frame
					ck(e1.feet.is_on_floor(),id+" stop "+str(s))
					if shots!="":
						key(KEY_V)
						await snap(id+"-extra"+str(s))
						key(KEY_V)
			key(KEY_ESCAPE)
			await process_frame
			ck(g.menu=="arvenna816" and a.site==null and not is_instance_valid(rootnode) and g.world==world and g.world.visible and g.cam.current,id+" retreat")
			ck(before==snapshot() and g.a==campaign and g.playtime==time,id+" preserved campaign")
			ck(FileAccess.get_sha256(g.FILE)==disk,id+" unchanged disk during visit")
		ck(cells==(2 if legacy else 61),"actual cells")
		ck(g.save_game(),"save campaign")
		await g.begin(-1)
		g.set_process(false)
		ck(g.a==campaign and g.playtime==time,"position after reload")
		ck(before==snapshot(),"reload "+str(slot))
		a.open()
		h.action("arvenna816:pick:a05")
		ck(a.selected=="a05" and before==snapshot(),"A05 atlas after reload")
		g.to_title()
	print("SITES E1 | legacy=",legacy," checks ",checks," failures ",failed)
	quit(0 if failed==0 else 1)
