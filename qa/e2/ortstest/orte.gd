extends SceneTree
# Isolated full-resolution collision spot checks. Only the cells adjacent to each
# contract position are mounted. No region.tscn and no campaign scripts.
var code=0
var result={}
var stage
var offset:Vector3
var label=""
var index={}
var coupled=[]
var actual_loads=0
func _initialize():call_deferred("run")
func ck(ok,msg):
	if not ok:
		code=1
		printerr("CHECK ",msg)
	return ok
func data(path):
	return JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/"+label+"/"+path))
func chunk(p):
	return Vector2i(((Vector2(offset.x,offset.z)+p)/256.).floor())
func mount(pt,span,bind_nela=false):
	stage=Node3D.new()
	stage.position=offset
	var selected={}
	var lo=chunk(pt-Vector2.ONE*span)
	var hi=chunk(pt+Vector2.ONE*span)
	var extra=false
	for i in range(lo.x,hi.x+1):
		for j in range(lo.y,hi.y+1):
			var k=Vector2i(i,j)
			if not k in index:continue
			var file=index[k]
			selected[file]=true
			if file.get_basename() in coupled:extra=true
	if extra:
		for file in coupled:selected[file+".tscn"]=true
	for file in selected:
		var sc=load("res://arvenna/"+label+"/bau/cells/"+file)
		if not ck(sc is PackedScene,file):continue
		var cell=sc.instantiate()
		if file=="a01_bucht.tscn":cell.position=Vector3(-3884,0,-896)
		stage.add_child(cell)
		actual_loads+=1
	ck(selected.size()==stage.get_child_count(),"cell mismatch")
	if bind_nela:
		ck(label=="a05" and extra,"nela group")
		stage.set_script(load("res://arvenna/a05/bau/a05_region.gd"))
	root.add_child(stage)
	await physics_frame
	await physics_frame
func trace(a,b):
	return root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(offset+a,offset+b))
func levels(p):
	var v=Vector3(p.x,0,p.y)
	var ys=[]
	var y=512.
	while y>-100. and ys.size()<10:
		var hit=trace(v+Vector3.UP*y,v-Vector3.UP*100.)
		if hit.is_empty() or hit.normal.y<.001:break
		y=hit.position.y
		ys.append([snappedf(y,.001),snappedf(hit.normal.y,.001)])
		y-=.035
	return ys
func sample(p):
	var direct=levels(p)
	var count=0
	var walk=0
	var nearby=[]
	var misses=[]
	for i in [-8.,-4.,-.25,0.,.25,4.,8.]:
		for j in [-8.,-4.,-.25,0.,.25,4.,8.]:
			var hits=direct if i==0 and j==0 else levels(p+Vector2(i,j))
			if not hits.is_empty():count+=1
			else:
				var pos=p+Vector2(i,j)
				var near_hits=0
				for d in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
					if not levels(pos+d*.01).is_empty():near_hits+=1
				misses.append([pos.x,pos.y,near_hits])
			for hit in hits:
				if hit[1]>.8:
					walk+=1
					if i!=0 or j!=0:nearby.append(hit[0])
					break
	nearby.sort()
	return {"no_hit_x_z_adjacent_1cm":misses,"x":p.x,"z":p.y,"axis_y_ny":direct,"rays_hit":count,"upward":walk,"neighbour_median":null if nearby.is_empty() else nearby[nearby.size()/2],"cells":stage.get_child_count(),"colliders":stage.find_children("*","CollisionShape3D",true,false).size()}
func unmount(p):
	stage.free()
	await physics_frame
	ck(levels(p).is_empty(),"lingering contact "+str(p))
func corridor():
	var p=Vector2(-1198.5,750.5)
	await mount(p,60.)
	var a=Vector3(-1240,37,778)
	var b=Vector3(-1157,37,723)
	var across=(b-a).normalized().cross(Vector3.UP)
	var both=[]
	for direction in [1,-1]:
		var strikes=0
		for i in range(-30,31):
			var side=across*i*.1
			if trace(a+side,b+side):strikes+=1
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=BoxShape3D.new()
		q.shape.size=Vector3(6,3.8,a.distance_to(b))
		q.transform=Transform3D(Basis.looking_at(b-a),offset+(a+b)*.5+Vector3.UP)
		var contacts=root.world_3d.direct_space_state.intersect_shape(q,200).size()
		both.append({"rays_blocked":strikes,"box_hits":contacts})
		ck(strikes==0 and contacts==0,"A04 corridor")
		var t=a
		a=b
		b=t
	result[label]["a04_weg_2"]=both
	await unmount(p)
func barriers():
	var edges={}
	for probe in [["S",Vector3(240,8.86,1060),Vector3(0,0,-6)],["E",Vector3(1060,8.86,-147),Vector3(-6,0,0)],["N",Vector3(18,8.86,-1060),Vector3(0,0,6)],["W",Vector3(-1032,1,-220),Vector3(10,0,0)]]:
		var v=probe[1]
		var p=Vector2(v.x,v.z)
		await mount(p,16.)
		var h=trace(v,v+probe[2])
		if ck(h,"A05 "+probe[0]):
			edges[probe[0]]={"local_hit":str(h.position-offset),"node":str(stage.get_path_to(h.collider)).get_base_dir()}
		await unmount(p)
	result[label]["blockers"]=edges
func capsule(x,z,y,direction):
	var pawn=CharacterBody3D.new()
	pawn.collision_layer=0
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.height=1.8
	col.shape.radius=.33
	col.position.y=.9
	pawn.add_child(col)
	pawn.position=offset+Vector3(x,y+.045,z)
	root.add_child(pawn)
	await physics_frame
	var origin=pawn.position
	var min_drop=0.
	var max_up=0.
	var steps=0
	var blocker=""
	for step in 90:
		var col_hit=pawn.move_and_collide(direction*.1)
		if col_hit and col_hit.get_normal().y<.81:
			blocker=str(col_hit.get_normal())
			break
		pawn.move_and_collide(Vector3.DOWN*.06)
		min_drop=minf(min_drop,pawn.position.y-origin.y)
		max_up=maxf(max_up,pawn.position.y-origin.y)
		steps+=1
		await physics_frame
		if min_drop< -1.5:break
	var end=pawn.position-offset
	pawn.free()
	return {"x":x,"z":z,"start_y":y,"dir":str(direction),"steps":steps,"end":str(end),"drop":min_drop,"rise":max_up,"wall":blocker}
func gravity():
	var pawn=CharacterBody3D.new()
	pawn.collision_layer=0
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.height=1.8
	col.shape.radius=.33
	col.position.y=.9
	pawn.add_child(col)
	pawn.position=offset+Vector3(-128,48.65,-5)
	root.add_child(pawn)
	var grounded=false
	var edge=null
	for step in 160:
		await physics_frame
		pawn.velocity=Vector3(0,0. if pawn.is_on_floor() else pawn.velocity.y-22./60.,4.)
		pawn.move_and_slide()
		if pawn.is_on_floor():grounded=true
		if not pawn.is_on_floor() and grounded and edge==null:edge=str(pawn.position-offset)
		if pawn.position.y<35:break
	var end=pawn.position-offset
	pawn.free()
	return {"x":-128,"z":-5,"y":48.65,"speed":4,"gravity":22,"grounded":grounded,"lost_ground":edge,"end":str(end)}
func further():
	if label=="a02":
		var pt=Vector2(-128,56)
		await mount(pt,80.)
		var b=trace(Vector3(-128,44,56),Vector3(-128,37,56))
		result[label]["bridge_upper"]=levels(pt)
		result[label]["bridge_lower"]=null if not b else b.position.y
		var path=[]
		path.append(await capsule(-132.5,56,48,Vector3.RIGHT))
		path.append(await capsule(-128,51.5,40,Vector3.BACK))
		var approach=[]
		for d in range(-10,11):
			var probe=levels(Vector2(-128,d))
			approach.append([d,probe])
		result[label]["approach"]=approach
		result[label]["gravity"]=await gravity()
		result[label]["walks"]=path
		await unmount(pt)
	elif label=="a09":
		var pt=Vector2(-3583.75,-1536)
		await mount(pt,80.)
		result[label]["cross_sample"]=[await capsule(pt.x,pt.y-4.5,8,Vector3.BACK),await capsule(pt.x,pt.y+4.5,8,Vector3.FORWARD)]
		await unmount(pt)
	elif label=="a05":
		var pt=Vector2(-1920,-1408)
		var statuses=[]
		for h in [9,20,9]:
			await mount(pt,16.,true)
			stage.a05_hour(h)
			var actors=stage.find_children("a05_nela","Node3D",true,false)
			if ck(actors.size()==1,"only one Nela"):
				var dest=actors[0].position
				statuses.append([h,str(dest),stage.a05_talk(dest),stage.a05_talk(Vector3.ZERO)])
			await unmount(pt)
		result[label]["Nela"]=statuses
	elif label=="a12":
		var pt=Vector2(-1280,5776)
		await mount(pt,16.)
		result[label]["glasruine"]=await capsule(-1280,5776,9,Vector3.BACK)
		await unmount(pt)
func run():
	for i in range(1,13):
		label="a%02d"%i
		var contract=data("region.json")
		var info=data("bau/inhalt.json")
		ck(info.id==label and contract.origin_m==info.origin_m,"contract")
		offset=Vector3(contract.origin_m[0],0,contract.origin_m[1])
		coupled=info.get("a05_coupled_e1",[])
		index={}
		var files={}
		for c in info.cells:
			var coord=c.get("grid",c.get("index"))
			var k=Vector2i(coord[0],coord[1])
			var f=c.get("file",c.get("scene","").get_file())
			if not ck(not k in index and not f in files and f.is_valid_filename() and f.begins_with(label+"_") and f.ends_with(".tscn") and FileAccess.file_exists("res://arvenna/"+label+"/bau/cells/"+f),"cell "+f):continue
			index[k]=f
			files[f]=true
		var sites={}
		result[label]={"places":sites,"registered":index.size()}
		for place in contract.places:
			if place.id=="a05_aurecanto":
				sites[place.id]="01 reserved"
				continue
			var p=Vector2(place.xz[0],place.xz[1])
			var matching=[]
			for local in info.places:
				if local.id==place.id:matching.append(local.xz)
			await mount(p,16.)
			var bef=sample(p)
			await unmount(p)
			await mount(p,16.)
			var aft=sample(p)
			await unmount(p)
			bef.repeat=ck(aft==bef,label+" reload "+place.id)
			bef.anchor=(matching.size()==1 and matching[0]==place.xz)
			if not bef.anchor:bef.declared=matching
			ck(bef.anchor and not bef.axis_y_ny.is_empty(),"anchor "+place.id)
			sites[place.id]=bef
			print(place.id," ",bef.axis_y_ny," ",bef.rays_hit,"/49 ",bef.upward," median ",bef.neighbour_median," declared=",bef.anchor," repeat=",bef.repeat)
		await further()
		if label=="a04":await corridor()
		if label=="a05":await barriers()
	print("cells mounted ",actual_loads," report ",JSON.stringify(result))
	quit(code)
