extends SceneTree
var region
var space
var player=CharacterBody3D.new()
var err=0
var samples=0
var steps=0
var switches=0
var base=""
var prev=Vector2i.ZERO
func _initialize():
	call_deferred("run")
func hit(x,z):
	var q=PhysicsRayQueryParameters3D.create(Vector3(x,125,z),Vector3(x,-10,z))
	q.exclude=[player.get_rid()]
	return space.intersect_ray(q)
func issue(msg):
	if err<15: print("FAIL ",msg)
	err+=1
func walk(a,b):
	var length=a.distance_to(b)
	var dir=(b-a).normalized()
	var n=ceili(length/0.6)
	for i in range(n+1):
		var p=a.lerp(b,float(i)/n)
		var h=hit(p.x,p.y)
		if h.is_empty():
			issue(["ground",p])
			return
		var g=h.position
		var c=Vector2i(floor(g.x/256),floor(g.z/256))
		if c!=prev:switches+=1
		prev=c
		if i%3==0:
			for offset in [-2.98,2.98]:
				var shoulder=hit(p.x-dir.y*offset,p.y+dir.x*offset)
				samples+=1
				if shoulder.is_empty() or abs(shoulder.position.y-g.y)>.35:issue(["width",p,offset,g,shoulder.get("position")])
		var target=g+Vector3.UP*1.0
		if i==0:
			player.position=target
		else:
			if player.position.distance_to(target)>1:issue(["step",g])
			var contact=player.move_and_collide(target-player.position)
			if contact!=null:
				issue(["collision",g,contact.get_collider().get_path()])
				return
		steps+=1
func run():
	base=get_script().resource_path.get_base_dir()
	region=load(base+"/region.tscn").instantiate()
	root.add_child(region)
	root.add_child(player)
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.height=1.8
	col.shape.radius=.34
	player.add_child(col)
	await physics_frame
	await physics_frame
	space=root.world_3d.direct_space_state
	var data=JSON.parse_string(FileAccess.get_file_as_string(base+"/inhalt.json"))
	print("Cells ",region.get_child_count())
	var grids={}
	for c in data.cells:
		var node=region.get_node(c.id)
		var o=Vector3(c.grid[0]*256-256,0,c.grid[1]*256+8704)
		if grids.has(o):issue("duplicate")
		grids[o]=true
		for child in node.find_children("*","CollisionShape3D",true,false):
			if child.shape is ConcavePolygonShape3D:
				for p in child.shape.get_faces():
					var v=child.global_transform*p-o
					if min(v.x,v.z)<-.001 or max(v.x,v.z)>256.001:issue(v)
			elif child.shape is BoxShape3D:
				var v=child.global_position-o
				var s=child.shape.size*.5
				if min(v.x-s.x,v.z-s.z)<-.001 or max(v.x+s.x,v.z+s.z)>256.001:issue(v)
	for road in data.paths:
		if not road.has("heights"):continue
		var pts=[]
		for p in road.points:pts.append(Vector2(p[0],p[1]))
		if road.id!="a01_dorfanschluss":pts[-1]=pts[-1].move_toward(pts[-2],2)
		for direction in 2:
			for i in range(1,pts.size()):walk(pts[i-1],pts[i])
			pts.reverse()
		print(road.id," cumulative errors ",err)
	walk(Vector2(768,768),Vector2(749,768))
	walk(Vector2(749,768),Vector2(749,780))
	walk(Vector2(749,780),Vector2(749,768))
	walk(Vector2(749,768),Vector2(768,768))
	print("Steps ",steps," shoulders ",samples," grid transitions ",switches," errors ",err)
	var test=region.get_node("a01_e2_20_2")
	var count=region.get_child_count()
	for g in [[5221.2386,512,32,1,0],[1792,4405.9383,13,0,1]]:
		for m in range(2,33):
			for s in range(-6,7):
				var q=hit(g[0]-g[3]*m+s*g[4],g[1]-g[4]*m+s*g[3])
				if q.is_empty() or abs(q.position.y-g[2])>.002:issue(["gate",m,s])
	var wall=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(749,12.6,780),Vector3(749,12.6,785)))
	if wall.is_empty():issue("missing counter")
	for att in [Vector2(5221.2386,512),Vector2(1792,4405.9383)]:
		print("Gate center ",att," ",hit(att.x,att.y).get("position"))
	for g in [[5221.2386,512,32,1,0],[1792,4405.9383,13,0,1]]:
		for dep in [.01,.1,.5,1.0]:
			var result=hit(g[0]-g[3]*dep,g[1]-g[4]*dep)
			print("Inner ",g[2]," ",dep," ",result.get("position"))
			if result.is_empty() or abs(result.position.y-g[2])>.002:issue("inner")
	for i in 2:
		region.remove_child(test)
		await physics_frame
		if not hit(5200,514).is_empty() or hit(5200,510).is_empty():issue("unload")
		region.add_child(test)
		await physics_frame
		if hit(5200,514).is_empty() or region.get_child_count()!=count:issue("reload")
	test=region.get_node("a01_e2_7_17")
	for i in 2:
		region.remove_child(test)
		await physics_frame
		if not hit(1793,4380).is_empty() or hit(1791,4380).is_empty():issue("P10 unload")
		region.add_child(test)
		await physics_frame
		if hit(1793,4380).is_empty() or region.get_child_count()!=count:issue("P10 reload")
	print("Unload/reload errors cumulative ",err)
	if "--profiles" in OS.get_cmdline_user_args():
		for name in ["Profile.csv","A01-Rand.csv"]:
			var file=FileAccess.open(base+"/messung/"+name,FileAccess.READ)
			var num=0
			var misses=0
			file.get_csv_line(";")
			while not file.eof_reached():
				var row=file.get_csv_line(";")
				if row.size()<11:break
				num+=1
				var q=hit(float(row[6]),float(row[7]))
				if q.is_empty():misses+=1
				if q.is_empty()!=row[10].is_empty():issue(["profile difference",name,num])
				elif not q.is_empty() and abs(q.position.y-float(row[10]))>.002:issue(["height",name,num])
			print(name," total ",num," misses ",misses)
			if num!=(162 if name=="Profile.csv" else 89775):issue("row count")
	quit(1 if err else 0)

