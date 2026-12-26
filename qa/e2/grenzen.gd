extends SceneTree
const Loader=preload("res://wege_e2/vorlauf.gd")
const Rig=preload("res://wege_e2/probewagen.gd")
var stage
var work
var gates={}
var results={}
var errors=[]
var sample=[]
var totals={}
var peak=0
func _initialize():call_deferred("run")
func ck(ok,msg):
	if not ok:
		errors.append(msg)
		printerr("FAIL ",msg)
	return ok
func tick(p,v,drain=false):
	work.tick(p,v,[] if drain else null,drain)
	if not work.failures.is_empty():printerr(work.failures);quit(5);return
	peak=maxi(peak,work.loaded.size())
	sample.append(work.last_us)
func load_here(p):
	for t in 700:
		tick(p,Vector2.ZERO)
		await physics_frame
		if work.coverage(p):
			ck(stage.get_child_count()==work.loaded.size(),"root count")
			return true
	return ck(false,"load timeout "+str(p))
func drain():
	for t in 1000:
		tick(Vector2.ZERO,Vector2.ZERO,true)
		await physics_frame
		if work.drained():break
	ck(work.drained() and stage.get_child_count()==0 and work.total_created==work.total_freed,"drain")
func hit(p,y,mask):
	var ray=PhysicsRayQueryParameters3D.create(Vector3(p.x,y+3,p.y),Vector3(p.x,y-3,p.y),mask)
	return stage.get_world_3d().direct_space_state.intersect_ray(ray)
func profile(row,gate):
	var o=Vector2(gate.world_m[0],gate.world_m[1])
	var v=Vector2(gate.outward[0],gate.outward[1])
	var a=Vector2(absf(v.y),absf(v.x))
	var scans=[]
	for i in 2:
		var record={"direct":0,"inward":0,"floors":0,"height_bad":0,"missing_xz":[],"edge":[]}
		for d in range(0,33,4):
			for t in range(-16,17,4):
				var pos=o+v*d*(-1 if i==0 else 1)+a*t
				var h=hit(pos,gate.y,1<<i)
				if h.is_empty():
					record.missing_xz.append([d,t])
					if d==0 and not hit(pos+v*.01*(-1 if i==0 else 1),gate.y,1<<i).is_empty():record.inward+=1
				else:
					record.direct+=1
					if d==0:record.edge.append([t,h.position.y])
					if t==0 and d<=24 and absf(h.position.y-gate.y)>.01:record.height_bad+=1
		scans.append(record)
	row["isolated"]=scans
	var g={"footprint":0,"missing":[],"road_y":0.,"road_bad":0,"side_bad":0,"edge_hit":0,"edge":[], "clear_blocks":0}
	var box=BoxShape3D.new()
	box.size=Vector3(1.,3.8,1.)
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=box
	q.collision_mask=3
	for d in range(-24,25):
		for t in range(-6,7):
			var p=o+v*d+a*t
			var h=hit(p,gate.y,3)
			g.footprint+=1
			if h.is_empty():
				g.missing.append([d,t])
			else:
				if abs(t)<=3:
					g.road_y=maxf(g.road_y,absf(h.position.y-gate.y))
					if absf(h.position.y-gate.y)>.01:g.road_bad+=1
				elif absf(h.position.y-gate.y)>.10:g.side_bad+=1
			if d==0 and not h.is_empty():g.edge_hit+=1
			if abs(t)<6 and abs(d)<24:
				q.transform=Transform3D(Basis.IDENTITY,Vector3(p.x,gate.y+2.,p.y))
				if not stage.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():g.clear_blocks+=1
	for t in range(-16,17,4):
		var h=hit(o+a*t,gate.y,3)
		g.edge.append(null if h.is_empty() else h.position.y)
	row["common"]=g
func trip(row,gate,cart,back):
	var v=Vector2(gate.outward[0],gate.outward[1])*(-1 if back else 1)
	var o=Vector2(gate.world_m[0],gate.world_m[1])
	var rider=Rig.new()
	root.add_child(rider)
	rider.setup(cart)
	rider.position=Vector3(o.x-20*v.x,gate.y,o.y-20*v.y)
	rider.orient(v)
	await physics_frame
	if cart and back and row.reload:
		var s=JSON.parse_string(FileAccess.get_file_as_string("user://e2_probe.json"))
		rider.position=Vector3(s.xyz[0],s.xyz[1],s.xyz[2])
	var landed=false
	for i in 160:
		tick(Vector2(rider.position.x,rider.position.z),v*(9. if cart else 4.))
		if not rider.drive(v*.25):break
		if i%6==0:await physics_frame
	landed=rider.odo>=39.99
	var result={"cart":cart,"back":back,"m":rider.odo,"ok":landed,"checks":rider.tested,"edge_fallbacks":rider.small_gaps,"edge_example":rider.small_example,"holes":rider.holes,"dy":rider.max_error,"first":rider.first_bad}
	if cart and not back and landed:
		var f="user://e2_probe.json"
		var w=FileAccess.open(f,FileAccess.WRITE)
		w.store_string(JSON.stringify({"version":1,"id":gate.id,"xyz":[rider.position.x,rider.position.y,rider.position.z],"cart":true,"odo":rider.odo}))
		w.close()
		rider.free()
		await drain()
		var save=JSON.parse_string(FileAccess.get_file_as_string(f))
		var pos=Vector2(save.xyz[0],save.xyz[2])
		await load_here(pos)
		var h=hit(pos,gate.y,0xffffffff)
		var valid=save.id==gate.id and save.cart and is_equal_approx(save.odo,40.) and not h.is_empty() and absf(h.position.y-gate.y)<.04 and pos.distance_to(o+v*20.)<.01
		result["reload"]=valid
		row["reload"]=valid
	else:rider.free()
	row.trips.append(result)
func gravity_test(row,g,sign_dir):
	var origin=Vector2(g.world_m[0],g.world_m[1])
	var v=Vector2(g.outward[0],g.outward[1])*sign_dir
	var r=Rig.new()
	root.add_child(r)
	r.setup(false)
	r.orient(v)
	r.position=Vector3(origin.x-v.x*20,g.y+.035,origin.y-v.y*20)
	var max_y=0.
	var fallen=0
	var dist=0.
	var no_ground=0
	var longest=0
	for frame in 405:
		await physics_frame
		var point=Vector2(r.position.x,r.position.z)
		tick(point,v*6.)
		r.velocity.x=v.x*6.
		r.velocity.z=v.y*6.
		r.velocity.y=-2. if r.is_on_floor() else r.velocity.y-22./60.
		r.move_and_slide()
		dist=(Vector2(r.position.x,r.position.z)-origin).dot(v)
		max_y=maxf(max_y,absf(r.position.y-g.y))
		if frame>3 and not r.is_on_floor():
			fallen+=1
			no_ground+=1
			longest=maxi(no_ground,longest)
		else:no_ground=0
		if dist>=19.95 or max_y>.30:break
	var ok=dist>=19.95 and max_y<.10 and longest<3
	row.gravity.append({"dir":sign_dir,"end_m":dist,"max_dy":max_y,"air_frames":fallen,"max_air":longest,"ok":ok})
	r.free()
func run():
	if not OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/heim-test."):quit(4);return
	stage=Node3D.new()
	root.add_child(stage)
	work=Loader.new(stage)
	ck(work.all.size()==18433,"total")
	for area in work.data:
		for g in work.data[area].gates:
			if not gates.has(g.id):gates[g.id]=[]
			gates[g.id].append([area,g])
	var order=["P14","P04","P20","P01","P10"]
	for gate in gates:
		if gate not in order:order.append(gate)
	for id in order:
		var pair=gates[id]
		var g=pair[0][1]
		var o=Vector2(g.world_m[0],g.world_m[1])
		ck(pair.size()==2 and pair[1][1].world_m==g.world_m and g.y==pair[1][1].y and g.to==pair[1][0],id)
		var row={"a":pair[0][0],"b":pair[1][0],"world":g.world_m,"y":g.y,"trips":[],"gravity":[],"reload":false}
		await load_here(o)
		var cells=[]
		for k in work.loaded:
			var a=work.loaded[k]
			cells.append(k)
			for b in a.node.find_children("*","StaticBody3D",true,false):
				b.collision_layer=1 if a.record.area==row.a else 2 if a.record.area==row.b else 4
		row.cells=cells
		await physics_frame
		profile(row,g)
		ck(row.common.edge.count(null)==0 and row.common.edge.size()==9,id+" shared 9 rays")
		ck(row.common.missing.is_empty() and row.common.road_bad==0 and row.common.side_bad==0 and row.common.clear_blocks==0,id+" seam surface")
		for cart in [false,true]:
			for back in [false,true]:
				await trip(row,g,cart,back)
		await gravity_test(row,g,1)
		await gravity_test(row,g,-1)
		var good=row.trips.all(func(t):return t.ok) and row.gravity.all(func(t):return t.ok)
		ck(good and row.reload,id+" drives, gravity, restart")
		print(id," ",row.a," ",row.b," sides=",row.isolated[0].direct,"/",row.isolated[1].direct," edge=",row.common.edge_hit," missing=",row.common.missing.size()," badY=",row.common.road_bad," obstacle=",row.common.clear_blocks," trips=",good," reload=",row.reload)
		results[id]=row
		await drain()
	for i in 2:
		await load_here(Vector2(-1950,-1414))
		ck(work.groups.size()==9 and work.groups.keys().all(func(k):return work.ready(k)),"Nela coupled")
		var arr=stage.find_children("a05_nela","",true,false)
		ck(arr.size()==1,"Nela unique")
		if arr.size()==1:
			var pos=arr[0].global_position
			work.time_sample(21)
			ck(pos.distance_to(arr[0].global_position)>.2,"Nela hour")
			work.time_sample(9)
		await drain()
		ck(stage.find_children("a05_nela","",true,false).size()==0,"Nela unloaded")
	var rep={"pairs":results,"errors":errors,"peak":peak,"add":work.total_created,"free":work.total_freed}
	var writer=FileAccess.open(OS.get_environment("E2_REPORT"),FileAccess.WRITE)
	writer.store_string(JSON.stringify(rep,"  "))
	writer.close()
	print("E2 pairs ",results.size()," created ",work.total_created," peak ",peak," errors ",errors.size())
	work.shutdown()
	stage.free()
	quit(0 if errors.is_empty() else 1)
