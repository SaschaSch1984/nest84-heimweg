extends SceneTree
# Original campaign in the main world. A test-only streaming cursor uses a separate physics world.
# No user save ever receives that cursor, and no seam activation or region.tscn is needed.
const Visitor=preload("res://ort_e1.gd")
const CURRENCY=[12345,9999]
const CHK=["name","coins","lv","rank","talked","done","bag_items","worn","chest_items","day","hour","house","estate","room","pos","lease816","charts816","economy816","theo_found","rivals813","wildlife810","quests","flags","seen","goal"]
var g
var site
var roots={}
var all_cells={}
var data={}
var loaded={}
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
func prepare():
	site=Visitor.new()
	site.id="a06"
	site.viewport=SubViewport.new()
	site.viewport.own_world_3d=true
	site.viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(site.viewport)
	for id in ["a05","a06"]:
		var doc=JSON.parse_string(FileAccess.get_file_as_string(source(id)+"inhalt.json"))
		data[id]=doc
		var region=Node3D.new() if id=="a05" else load(source(id)+"a06_local.gd").new()
		var origin=doc.origin_m
		region.position=Vector3(origin[0]-14848,0,origin[1])
		roots[id]=region
		site.viewport.add_child(region)
		for c in doc.cells:
			var grid=c.get("grid",c.get("index"))
			var k=Vector2i(grid[0],grid[1])
			var path=source(id)+"cells/"+c.scene.get_file()
			if not k in all_cells:all_cells[k]=[]
			all_cells[k].append([id,path])
	site.scene=roots.a06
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
	site.feet.position=Vector3(5632-14848,8.13,128)
	site.last_safe=site.feet.position
	site.y_floor=0.
	ck(site.feet.get_world_3d()!=g.world.get_world_3d(),"isolated physics")
	await update_cells()
	for n in 40:site.move(1./60.,Vector2.ZERO,0.)
	ck(site.feet.is_on_floor(),"Wegehaus floor")
func release():
	site.viewport.free()
	site=null
	roots.clear()
	all_cells.clear()
	loaded.clear()
	prior=Vector2i(-200,-200)
func update_cells():
	var p=site.feet.position
	var gid=Vector2i(floori((p.x+14848.)/256.),floori(p.z/256.))
	if gid==prior:return
	prior=gid
	changes+=1
	var keep={}
	for x in [-1,0,1]:
		for z in [-1,0,1]:
			for row in all_cells.get(gid+Vector2i(x,z),[]):
				var path=row[1]
				ck(not keep.has(path),"duplicate manifest "+path)
				keep[path]=true
				if loaded.has(path):continue
				var tile=load(path).instantiate()
				roots[row[0]].add_child(tile)
				loaded[path]=tile
	for key in loaded.keys():
		if not keep.has(key):
			loaded[key].free()
			loaded.erase(key)
	var attached=roots.a06.get_child_count()-1+roots.a05.get_child_count()
	ck(attached==loaded.size() and attached==keep.size(),"tile count")
	high=maxi(high,attached)
	await physics_frame
	await physics_frame
func trace(points):
	for q in points:
		var goal=Vector2(q[0],q[1])
		var count=0
		while true:
			var p=site.feet.position
			var to=goal-Vector2(p.x,p.z)
			if to.length()<.068 and site.feet.is_on_floor():break
			await update_cells()
			var tight=(absf(p.x+640)<36 and absf(p.z+1518)<40) or (absf(p.x+2688)<60 and absf(p.z-512)<48)
			var limit=5. if tight else 24.
			site.move(1./60.,to.normalized(),minf(to.length()*60.,limit))
			var now=site.feet.position
			distance+=now.distance_to(p)
			if (now.x>=-5117.2222)!=(p.x>=-5117.2222):
				passage+=1
				ck(absf(now.y-16.)<.05 and site.feet.is_on_floor(),"P04 floor")
				print("P04 ",passage," at ",now," live ",loaded.size())
			count+=1
			if count>17000 or not site.message.is_empty() or now.y<7.5:
				return ck(false,"route "+str(now)+" to "+str(goal)+" "+site.message)
			if count%120==0:await physics_frame
		if absf(goal.x+2688)<1.:
			visits+=1
			ck(loaded.keys().any(func(k):return k.ends_with("a06_47_1.tscn")) and loaded.keys().any(func(k):return k.ends_with("a06_47_2.tscn")),"market roof both halves")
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
	for slot in [1,2]:
		g.choose_slot(slot)
		ck(not FileAccess.file_exists(g.FILE),"fresh output slot")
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
		await prepare()
		var route=[]
		for path in data.a05.paths:
			if path.id=="a05_road_02":
				for p in path.points.slice(1):route.append([p[0]-14848.,p[1]])
		for path in data.a06.paths:
			if path.id=="a06_road_01":
				route.append_array(path.points.slice(1,8))
		route.append_array([[-640,-1518],[-649,-1518]])
		if not await trace(route):
			release()
			quit(2)
			return
		inspect_apartment()
		ck(before==snapshot() and disk==FileAccess.get_sha256(g.FILE),"no effects from viewing")
		ck(g.save_game(),"save campaign while at test window")
		var pose=site.feet.position
		await g.begin(-1)
		g.set_process(false)
		ck(g.a==campaign and g.playtime==time and before==snapshot(),"reload preservation")
		for key in before:
			if before[key]!=g.s.get(key):print("changed ",key)
		ck(g.inv.home_access()==(slot==1),"reloaded key")
		ck(site.feet.position==pose,"independent test cursor remained in RAM")
		inspect_apartment()
		route.reverse()
		if not await trace(route):
			release()
			quit(2)
			return
		ck(absf(site.feet.position.x+9216)<.08 and site.feet.is_on_floor(),"back A05")
		release()
		a.open()
		g.hud.action("arvenna816:pick:a05")
		ck(a.selected=="a05" and before==snapshot() and campaign==g.a,"A05 atlas after reload")
		print("Slot ",slot," house ",g.s.house," copper ",g.s.coins," campaign ",g.room," pos ",g.a)
		g.to_title()
	ck(passage==4 and visits==4,"crossings")
	print("P04 E2 distance3D=",distance," windows=",changes," peak=",high," checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
