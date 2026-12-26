extends SceneTree
# Original campaign in the main world. A test-only streaming cursor uses a separate physics world.
# No user save ever receives that cursor, and no seam activation or region.tscn is needed.
const Visitor=preload("res://ort_e1.gd")
const CURRENCY=[12345,9999]
const CHK=["name","coins","lv","rank","talked","done","bag_items","worn","chest_items","day","hour","house","estate","room","pos","lease816","charts816","economy816","theo_found","rivals813","wildlife810","quests","flags","seen","goal"]
var g
var site
const Loader=preload("res://wege_e2/vorlauf.gd")
var work
var parent
var data={}
var created_total=0
var waits=0
var peak_jobs=0
var distance=0.
var checks=0
var failures=0
var changes=0
var high=0
var visits=0
var prior=Vector2i(-200,-200)
var passage=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
	return ok
func snapshot():
	var out={}
	for key in CHK:out[key]=g.s.get(key)
	return out.duplicate(true)
func source(a):return "res://arvenna/"+a+"/bau/"
func prepare(pos):
	site=Visitor.new()
	site.id="a06"
	site.viewport=SubViewport.new()
	site.viewport.own_world_3d=true
	site.viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(site.viewport)
	for id in ["a05","a06"]:
		var doc=JSON.parse_string(FileAccess.get_file_as_string(source(id)+"inhalt.json"))
		data[id]=doc
	parent=Node3D.new()
	parent.position=Vector3(-14848,0,0)
	site.viewport.add_child(parent)
	work=Loader.new(parent,["a05","a06"])
	# Dialog controller only. It adds one local NPC, no cells or region reference.
	site.scene=load(source("a06")+"a06_local.gd").new()
	site.viewport.add_child(site.scene)
	site.info=data.a06
	site.cam=Camera3D.new()
	site.viewport.add_child(site.cam)
	site.feet=CharacterBody3D.new()
	site.feet.floor_snap_length=.45
	site.feet.floor_max_angle=deg_to_rad(50.)
	var hit=CollisionShape3D.new()
	hit.shape=CapsuleShape3D.new()
	hit.shape.radius=.32
	hit.shape.height=1.8
	hit.position.y=.9
	site.feet.add_child(hit)
	site.viewport.add_child(site.feet)
	site.feet.position=pos
	site.last_safe=site.feet.position
	site.y_floor=0.
	ck(site.feet.get_world_3d()!=g.world.get_world_3d(),"isolated physics")
	if not await update_cells(Vector2.ZERO,true):return false
	for n in 40:site.move(1./60.,Vector2.ZERO,0.)
	return ck(site.feet.is_on_floor(),"initial floor")
func release():
	ck(work.failures.is_empty(),"no loader failures")
	created_total+=work.total_created
	peak_jobs=maxi(peak_jobs,work.max_jobs)
	high=maxi(high,work.peak)
	work.shutdown()
	ck(work.drained() and parent.get_child_count()==0,"loader fully unloaded")
	site.viewport.free()
	work=null
	parent=null
	site=null
	data.clear()
	prior=Vector2i(-200,-200)
func update_cells(velocity,start=false):
	var p=site.feet.position
	var world=Vector2(p.x+14848.,p.z)
	var gid=Vector2i((world/256.).floor())
	var crossing=gid!=prior
	if crossing:
		prior=gid
		changes+=1
	for n in 500:
		work.tick(world,velocity)
		if not work.failures.is_empty():return ck(false,"load error "+str(work.failures))
		var safe=work.coverage(world) if start else work.ready_here(world) and work.ready_here(world+velocity*.2)
		if safe:
			if crossing or start:
				ck(parent.get_child_count()==work.loaded.size(),"no duplicate roots")
				for k in work.loaded:
					var item=work.loaded[k]
					ck(item.node.get_child_count()==item.next and item.next<=1,"one tile per root")
			return true
		if not start:waits+=1
		await physics_frame
	return ck(false,"timeout "+str(world))
func trace(points):
	for q in points:
		var goal=Vector2(q[0],q[1])
		var count=0
		while true:
			var p=site.feet.position
			var to=goal-Vector2(p.x,p.z)
			if to.length()<.068 and site.feet.is_on_floor():break
			var tight=(absf(p.x+640)<36 and absf(p.z+1518)<40) or (absf(p.x+2688)<60 and absf(p.z-512)<48)
			var limit=5. if tight else 24.
			var grid=Vector2i(floori((p.x+14848.)/256.),floori(p.z/256.))
			if count%10==0 or grid!=prior:
				if not await update_cells(to.normalized()*limit):return false
				await physics_frame
			site.move(1./60.,to.normalized(),minf(to.length()*60.,limit))
			var now=site.feet.position
			distance+=now.distance_to(p)
			if (now.x>=-5117.2222)!=(p.x>=-5117.2222):
				passage+=1
				ck(absf(now.y-16.)<.05 and site.feet.is_on_floor(),"P04 floor")
				print("P04 ",passage," at ",now," live ",work.loaded.size())
			count+=1
			if count>17000 or not site.message.is_empty() or now.y<7.5:
				return ck(false,"route "+str(now)+" to "+str(goal)+" "+site.message)
		if absf(goal.x+2688)<1.:
			visits+=1
			ck(work.ready("a06_47_1") and work.ready("a06_47_2"),"market roof both halves")
			print("Markthalle ",site.feet.position)
	return true
func inspect_apartment():
	var p=site.feet.position
	var space=site.feet.get_world_3d().direct_space_state
	for y in [23.99,27.]:
		var origin=Vector3(-649,y,-1518)
		var q=PhysicsRayQueryParameters3D.create(origin+Vector3.UP*.7,origin-Vector3.UP*.7)
		q.exclude=[site.feet.get_rid()]
		var hit=space.intersect_ray(q)
		ck(not hit.is_empty() and absf(hit.position.y-y)<.003,"floor "+str(y))
	ck(site.scene.a06_near(p)=="a06_zimmer" and absf(p.y-27.)<.01,"upper floor")
	ck(site.scene.a06_near(Vector3(-650,23.99,-1519))=="a06_laden","lower floor")
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_E
	for i in 2:
		site.key(e)
		ck(site.message.contains("kostenlos") and site.message==site.scene.a06_read("a06_zimmer"),"free inspection")
	print("Window ",p," ",site.message)
	site.message=""
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var a=g.arvenna
	var mode=OS.get_cmdline_user_args()[0]
	var back=mode=="back"
	if mode not in ["back","out"]:quit(3);return
	print("P04 process ",OS.get_process_id()," ",mode)
	for slot in [1,2]:
		g.choose_slot(slot)
		var test_file="user://p04_probe_%d.bin"%slot
		ck(FileAccess.file_exists(g.FILE)==back,"fresh output slot or reload")
		ck(FileAccess.file_exists(test_file)==back,"test mark per profile")
		var disk_pose=Vector3(5632-14848,8.13,128)
		var proof={}
		if back:
			var reader=FileAccess.open(test_file,FileAccess.READ)
			proof=reader.get_var(false)
			reader.close()
			ck(proof.slot==slot and proof.digest==FileAccess.get_sha256(g.FILE),"matching campaign file and marker")
			disk_pose=proof.pose
			print("read marker ",slot," ",disk_pose)

		await g.begin(-1)
		g.set_process(false)
		g.show_screen("")
		g.optsound=false
		ck(g.s.house==(slot==1) and g.s.coins==CURRENCY[slot-1],"house and coins")
		ck(g.s.charts816.owned.size()==5 and g.charts.world_access(),"maps")
		ck(g.inv.home_access()==(slot==1),"key")
		if slot==1:ck(g.s.chest_items.get(g.inv.provisions,0)==1,"stored item")
		a.open()
		g.hud.action("arvenna816:pick:a05")
		var before=snapshot()
		var campaign=g.a
		var time=g.playtime
		var disk=FileAccess.get_sha256(g.FILE)
		if back:
			ck(campaign==proof.position and time==proof.time and before==proof.before,"campaign after process restart")
			for key in proof.before:
				if before[key]!=proof.before[key]:print("changed ",key)
		if not await prepare(disk_pose):
			release()
			quit(2)
			return
		var route=[]
		for path in data.a05.paths:
			if path.id=="a05_road_02":
				for p in path.points.slice(1):route.append([p[0]-14848.,p[1]])
		for path in data.a06.paths:
			if path.id=="a06_road_01":
				route.append_array(path.points.slice(1,8))
		route.append_array([[-640,-1518],[-649,-1518]])
		if back:
			ck(site.feet.position.distance_to(disk_pose)<.02,"position restored from file")
			inspect_apartment()
			route.reverse()
		if not await trace(route):
			release()
			quit(2)
			return
		if not back:inspect_apartment()
		ck(before==snapshot() and disk==FileAccess.get_sha256(g.FILE),"no effects from viewing or crossing")
		if not back:
			ck(g.save_game(),"save campaign while at test window")
			var writer=FileAccess.open(test_file,FileAccess.WRITE)
			writer.store_var({"slot":slot,"pose":site.feet.position,"position":campaign,"time":time,"before":before,"digest":FileAccess.get_sha256(g.FILE)},false)
			writer.close()
			print("marker written ",slot," ",site.feet.position)
		else:
			ck(absf(site.feet.position.x+9216)<.08 and site.feet.is_on_floor(),"back A05")
		release()
		a.open()
		g.hud.action("arvenna816:pick:a05")
		ck(a.selected=="a05" and before==snapshot() and campaign==g.a,"A05 atlas after reload")
		print("Slot ",slot," house ",g.s.house," copper ",g.s.coins," campaign ",g.room," pos ",g.a)
		# to_title saves once more. Keep the primary digest of that final save.
		g.to_title()
		if not back:
			var r=FileAccess.open(test_file,FileAccess.READ)
			var mark=r.get_var(false)
			r.close()
			mark.digest=FileAccess.get_sha256(g.FILE)
			var f=FileAccess.open(test_file,FileAccess.WRITE)
			f.store_var(mark,false)
			f.close()
	ck(passage==2 and visits==2,"crossings")
	print("P04 ASYNC ",mode," distance3D=",distance," grid_visits=",changes," peak=",high," peak_io=",peak_jobs," created=",created_total," wait_ticks_after_start=",waits," checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
