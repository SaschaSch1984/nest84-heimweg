extends SceneTree
var g
var h
var failures=0
var checks=0
var shots=OS.get_environment("E2_SHOTS")
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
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
func wait_for_site(t):
	for i in 2000:
		await physics_frame
		if t.armed:return true
	return ck(false,"timeout "+t.key_id)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	h=g.hud
	var a=g.arvenna
	g.choose_slot(1)
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	ck(g.FILE.begins_with("user://heimweg_e2_0816_"),"private save namespace")
	g.transition("gilde",Vector2(9,-4))
	g.dispatch("maptable")
	h.action("charts816:get:world")
	h.action("charts816:get:world")
	ck(g.s.charts816.owned.size()==1,"only one world map")
	a.open()
	var campaign=g.a
	var time=g.playtime
	var world=g.world
	var disk=FileAccess.get_sha256(g.FILE)
	var balance=g.s.coins
	var cases=0
	var total=0.
	var before=g.s.weather
	for area in ["a05","a06","a09"]:
		h.action("arvenna816:pick:"+area)
		for index in a.current.gates.size():
			var id=a.current.gates[index].id
			if not id in ["P04","P14","P20"]:continue
			a.choice=index
			h.action("arvenna816:probe")
			var site=a.site
			if not ck(site!=null and site.radius==300. and site.axis.size()==601,id+" extended"):quit(1);return
			key(KEY_HOME)
			key(KEY_F3)
			key(KEY_R)
			ck(site.preview_rain and site.stats and site.distance==-300.,id+" buttons")
			if not await wait_for_site(site):quit(1);return
			var start=site.rig.position
			for turn in 2:
				if turn==0:key(KEY_C)
				else:
					key(KEY_F5)
					var old=site.rig.position
					key(KEY_ESCAPE)
					await physics_frame
					h.action("arvenna816:probe")
					site=a.site
					key(KEY_F9)
					ck(site.cart and site.distance==300. and site.rig.position.distance_to(old)<.01,id+" load far side")
					key(KEY_C)
				if not await wait_for_site(site):quit(1);return
				if turn==1:key(KEY_R)
				var axis=Vector2.UP if turn==0 else Vector2.DOWN
				var target=300. if turn==0 else -300.
				var crossed=false
				for f in 10000:
					if f%16==0:await physics_frame
					if f==1311:key(KEY_N)
					if f==2933:key(KEY_R)
					if f==3500:key(KEY_F3)
					site.move(1./60.,axis,4.6)
					if absf(site.distance)<.19:crossed=true
					if site.distance==target or site.blocked>0:break
				var info=[id,area,turn,site.radius,site.distance,site.work.total_created,site.work.total_freed,site.work.peak,site.work.max_jobs,site.waits,site.blocked,site.rig.holes]
				print("ROAD ",info)
				ck(crossed and site.distance==target and site.blocked==0 and site.rig.holes==0,id+" path")
				ck(site.stage.get_child_count()==site.work.loaded.size() and site.work.max_jobs<=5 and site.work.peak<=32 and site.work.failures.is_empty(),id+" cap")
				ck(site.work.total_created>site.work.loaded.size(),id+" cells replaced")
				cases+=1
				total+=site.travelled
			ck(site.rig.position.distance_to(start)<.03,id+" start return")
			key(KEY_ESCAPE)
			await physics_frame
			ck(g.menu=="arvenna816" and a.site==null and g.s.weather==before and g.a==campaign and g.playtime==time and g.world==world and g.s.coins==balance and FileAccess.get_sha256(g.FILE)==disk,id+" campaign")
			# Leave immediately with requests active, then reopen another route.
			h.action("arvenna816:probe")
			await physics_frame
			key(KEY_ESCAPE)
			await physics_frame
			ck(g.world.visible and a.site==null,id+" abort")
	ck(cases==12 and absf(total-7200.)<.05,"all routes")
	print("ROADS cases=",cases," distance_m=",total," checks=",checks," failures=",failures)
	g.free()
	quit(1 if failures>0 else 0)
