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
	var seen=[]
	for area in ["a05","a01","a02","a03","a04","a06","a07","a08","a09","a10","a11","a12"]:
		h.action("arvenna816:pick:"+area)
		for index in a.current.gates.size():
			var id=a.current.gates[index].id
			if id in seen or (shots!="" and not id in ["P04","P14","P20"]):continue
			seen.append(id)
			a.choice=index
			if id=="P14":await snap("Atlas")
			h.action("arvenna816:probe")
			var site=a.site
			if not ck(site!=null and site.key_id==id and g.menu=="site_e1",id+" enter"):quit(1);return
			if not await wait_for_site(site):quit(1);return
			ck(site.work.loaded.size()==site.stage.get_child_count(),id+" single load")
			await snap(id+"-Fuss")
			key(KEY_C)
			await wait_for_site(site)
			if shots=="":
				h.joy_vec=Vector2.UP
				for i in 322:await physics_frame
				h.joy_vec=Vector2.ZERO
				ck(site.distance>19.5,id+" wagon "+str(site.distance))
			else:
				for i in 8:site.move(.25,Vector2.UP,8.)
			ck(Vector2(site.rig.position.x,site.rig.position.z).distance_to(site.here())<.005,id+" absolute wagon position")
			key(KEY_F3)
			key(KEY_R)
			ck(site.preview_rain and site.stats and not site.curtain,id+" warm and weather")
			if shots!="":ck(site.preflight.visible==false and site.rain_layers.size()==3 and site.rain_layers[0].visible,id+" prepared")
			if shots!="" and id=="P14":
				key(KEY_F4)
				for k in 22:
					h.queue_redraw()
					await RenderingServer.frame_post_draw
				ck(site.frame_avg>0 and site.p95>0 and site.frame_peak>=site.p95,id+" times")
				ck(not site.light.shadow_enabled and site.v.size==Vector2i(h.size*.75),id+" lite")
				print("PROBE ",id," avg=",site.frame_avg," p95=",site.p95," max=",site.frame_peak)
				await snap(id+"-Grafik")
				key(KEY_F4)
				for k in 3:
					h.queue_redraw()
					await RenderingServer.frame_post_draw
				ck(not site.lite and site.v.size==Vector2i(h.size),id+" full")
			await snap(id+"-Wagen")
			key(KEY_R)
			key(KEY_N)
			key(KEY_F5)
			var pos=site.distance
			ck(FileAccess.file_exists(site.slot_path),id+" test mark")
			var old=site.v
			key(KEY_ESCAPE)
			await physics_frame
			ck(g.menu=="arvenna816" and a.site==null and not is_instance_valid(old),id+" close")
			h.action("arvenna816:probe")
			site=a.site
			key(KEY_F9)
			await wait_for_site(site)
			ck(site.dusk and site.cart and absf(site.distance-pos)<.02,id+" mark reload")
			key(KEY_C)
			await wait_for_site(site)
			if shots=="":
				h.joy_vec=Vector2.DOWN
				for i in 590:await physics_frame
				h.joy_vec=Vector2.ZERO
				ck(site.distance<=-19.5,id+" foot "+str([site.distance,site.rig.first_bad,site.rig.position,site.rig.holes,site.rig.max_error,site.rig.small_gaps,site.note,site.rig.odo]))
			else:await snap(id+"-Abend")
			ck(Vector2(site.rig.position.x,site.rig.position.z).distance_to(site.here())<.005,id+" absolute foot position")
			key(KEY_ESCAPE)
			ck(g.a==campaign and g.world==world and g.playtime==time and world.visible and g.s.coins==balance and FileAccess.get_sha256(g.FILE)==disk,id+" campaign unchanged")
			print("ATLAS ",id," ok? failures=",failures)
	ck(seen.size()==(20 if shots=="" else 3),"pairs")
	print("E2 ATLAS checks=",checks," failures=",failures)
	g.free()
	quit(1 if failures>0 else 0)
