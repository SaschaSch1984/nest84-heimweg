extends SceneTree
# Cold inspector. The campaign and E2 run in separate physical worlds.
# No movement, road edit, combined floor or permission transition.
const Loader=preload("res://wege_e2/vorlauf.gd")
const Rig=preload("res://wege_e2/probewagen.gd")
var stage
var work
var game
func _initialize():call_deferred("run")
func ray(p1,p2):
	return stage.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p1,p2))
func up(p,h):
	return Vector3(p.x,h,p.y)
func load_here(p):
	for t in 1000:
		work.tick(p,Vector2.ZERO)
		await physics_frame
		if not work.failures.is_empty():return false
		if work.coverage(p):return true
	return false
func rnd(n):return snappedf(n,.0001)
func dots(p):
	var h=ray(up(p,126),up(p,-18))
	return null if h.is_empty() else rnd(h.position.y)
func approach(p,dir,y,cart):
	var r=Rig.new()
	stage.add_child(r)
	r.setup(cart)
	r.orient(-dir)
	r.position=up(p+dir*6,y)
	await physics_frame
	var why={}
	for i in 80:
		if not r.drive(-dir*.1):
			why=r.first_bad
			break
	var rec={"travel":rnd(r.odo),"stop":str(r.position),"why":why,"holes":r.holes,"edges":r.small_gaps}
	r.free()
	return rec
func check(gate):
	var p=Vector2(gate.xz[0],gate.xz[1])
	var idx=["Bestand Nord","Bestand Ost","Bestand Süd","Bestand West"].find(gate.name)
	var out=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][idx]
	var a=Vector2(abs(out.y),abs(out.x))
	var start=[844,828,804,851][idx]
	var dx=1024-start
	var d2=32 if idx!=3 else 0
	var entry=p+out*d2
	var base_y=8. if idx!=3 else .14
	if not await load_here(entry+out*8):return {}
	var near_y=game.height(p-out*dx)
	var barriers=[]
	var mid=[]
	var misses=0
	var profile=[]
	var row={"gate":gate.name,"old":str(p),"old_y":rnd(game.height(p)),"inside_32":rnd(game.height(p-out*32)),"free_boundary":game.passable(p),"free_outside":game.passable(p+out*.1),"shift":str(game.shift(p,out*.2)),"entry":str(entry),"start_at":str(p-out*dx),"start_y":rnd(near_y),"threshold_nominal_y":base_y,"slope_pct":rnd(100.*(base_y-near_y)/(d2+dx))}
	for d in range(-dx,1):
		var pos=p+out*d
		var b=0
		for k in range(-6,7):
			if not game.passable(pos+a*k):
				b+=1
				if k==0:mid.append(d+1024)
		if b:barriers.append(d+1024)
		if d%16==0 or d==-dx:profile.append([d+1024,rnd(game.height(pos)),b])
	row["old_profile"]=profile
	row["blocked_12m"]=barriers
	row["blocked_mid"]=mid
	var strip=[]
	var dense=[]
	for d in range(d2+17):
		var pos=p+out*d
		var h=dots(pos)
		if h==null:misses+=1
		if d%4==0 or abs(d-d2)<=1:strip.append([d+1024,h,dots(pos+a*3),dots(pos-a*3)])
		dense.append(h)
	row["strip"]=strip
	row["empty_mid"]=misses
	row["center"]=dense
	var blocks=[]
	for k in range(-6,7):
		var hit=ray(up(entry+a*k+out*8,base_y+.86),up(entry+a*k-out*5,base_y+.86))
		if hit.is_empty():continue
		blocks.append([k,str(hit.position),str(hit.collider.name)])
	row["physical_blocks"]=blocks
	row["foot"]=await approach(entry,out,base_y,false)
	row["cart"]=await approach(entry,out,base_y,true)
	return row
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	await game.begin(0)
	game.set_process(false)
	var plan=game.arvenna.get_region("a05")
	var vp=SubViewport.new()
	vp.own_world_3d=true
	root.add_child(vp)
	stage=Node3D.new()
	vp.add_child(stage)
	work=Loader.new(stage,["a05"])
	var ok=plan.legacy_docks.size()==4
	for gate in plan.legacy_docks:
		var r=await check(gate)
		if r.is_empty():
			printerr("LOAD ", gate.name, " ", work.failures)
			ok=false
			break
		print("EXIT ",JSON.stringify(r))
		ok=ok and not r.free_outside and r.physical_blocks.size()>0 and not r.foot.why.is_empty() and not r.cart.why.is_empty()
	work.shutdown()
	vp.free()
	quit(0 if ok else 1)
