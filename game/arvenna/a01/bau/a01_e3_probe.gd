extends SceneTree
# Isolierte Wiederholungsprobe der A01-Innenwege mit der Vorschaufigur.
var world
var region
var hero
var space
var errors := 0
var ticks := 0
var changes := 0
var previous := Vector2i.ZERO
var csv : FileAccess

func _initialize():
	call_deferred("run")

func verify(ok, what):
	if not ok:
		errors+=1
		if errors<12:printerr("FAIL ",what)

func ray(a,b):
	var q:=PhysicsRayQueryParameters3D.create(a,b)
	q.exclude=[hero.get_rid()]
	return space.intersect_ray(q)

func ground(x,z):
	return ray(Vector3(x,512,z),Vector3(x,-100,z))

func check_edges():
	csv=FileAccess.open("user://a01_strahlen.csv",FileAccess.WRITE)
	csv.store_line("gate;probe;depth_m;lateral_m;local_x;local_z;measured_y;keep")
	for g in [["P01",5221.2386,512,32,1,0],["P10",1792,4405.9383,13,0,1]]:
		for depth in [0.0,0.005,0.01,4.0]:
			var count=0
			for s in range(-16,17,4):
				var x=g[1]-depth*g[4]+s*g[5]
				var z=g[2]-depth*g[5]+s*g[4]
				var h=ground(x,z)
				if not h.is_empty():
					count+=1
					verify(abs(h.position.y-g[3])<.002,"Y")
				csv.store_csv_line(PackedStringArray([g[0],"direkt" if depth==0 else "innen","%.3f"%depth,str(s),"%.4f"%x,"%.4f"%z,"" if h.is_empty() else "%.5f"%h.position.y,"keep"]),";")
			print(g[0]," depth ",depth," hits ",count,"/9")
			if depth==4:verify(count==9,"4 m")
	csv.close()

func check_places():
	var sum_hits=0
	for p in [[-3840,-896],[-5248,3200],[-1664,-2304],[768,768]]:
		for dx in [-8.,-4.,-.25,0.,.25,4.,8.]:
			for dz in [-8.,-4.,-.25,0.,.25,4.,8.]:
				if not ground(p[0]+dx,p[1]+dz).is_empty():sum_hits+=1
	print("Place rays ",sum_hits,"/196")
	verify(sum_hits==196,"places")

func cycle(id,x,z):
	var node=region.get_node(id)
	var pos=node.position
	var n=region.get_child_count()
	var labels=node.find_children("*","Label3D",true,false).size()
	verify(not ground(x,z).is_empty(),id)
	region.remove_child(node)
	await physics_frame
	verify(ground(x,z).is_empty(),id+" still colliding")
	region.add_child(node)
	await physics_frame
	verify(not ground(x,z).is_empty() and region.get_child_count()==n and pos==node.position,id+" return")
	verify(node.find_children("*","Label3D",true,false).size()==labels and labels>0,id+" lettering")
	print("Cell ",id," restored, labels ",labels)

func walk(route):
	var start_ticks=ticks
	var start_changes=changes
	for target in route:
		var goal=Vector2(target[0],target[1])
		var budget=ceili(Vector2(hero.position.x,hero.position.z).distance_to(goal)*16)+60
		var reached=false
		for i in budget:
			var offset=goal-Vector2(hero.position.x,hero.position.z)
			if offset.length()<.045:
				reached=true
				break
			var v=offset.normalized()
			world.move(Vector3(v.x*4,0,v.y*4),1./60)
			ticks+=1
			if not hero.is_on_floor():
				verify(false,["no ground",hero.position,goal])
				return false
			var grid=Vector2i(floori(hero.position.x/256)+1,floori(hero.position.z/256)-34)
			if grid!=previous:changes+=1
			previous=grid
			if ticks%500==0:await physics_frame
		if not reached:
			verify(false,["stuck",hero.position,goal])
			return false
	print("Walk ",hero.position," ticks ",ticks-start_ticks," changes ",changes-start_changes)
	return true

func run():
	var base=get_script().resource_path.get_base_dir()
	world=load(base+"/a01_e2.tscn").instantiate()
	root.add_child(world)
	world.set_physics_process(false)
	world.dusk=true
	world.apply()
	verify(abs(world.sun.light_energy-.38)<.001,"dusk")
	region=world.get_node("a01_region")
	hero=world.hero
	await physics_frame
	await physics_frame
	space=root.world_3d.direct_space_state
	verify(region.position==Vector3.ZERO and region.get_child_count()==1543,"root")
	verify(region.get_node("a01_bucht").global_position==Vector3(-3884,0,-896),"offset")
	await cycle("a01_e2_2_3",749,780)
	await cycle("a01_e2_m7_m10",-1656,-2310)
	await cycle("a01_e2_m15_m4",-3810,-899)
	await cycle("a01_bucht",-3861,-896)
	check_edges()
	check_places()
	var content=JSON.parse_string(FileAccess.get_file_as_string(base+"/inhalt.json"))
	var tested=0
	var boards=0
	for obj in content.blocks:
		if obj.id.ends_with("_tafel"):
			var bx=obj.xz[0]+.5
			var bz=obj.xz[1]+.115
			var at=Vector3(bx,ground(bx,bz+1).position.y+1.65,bz)
			var contact=ray(at-Vector3.BACK,at+Vector3.BACK)
			verify(not contact.is_empty() and contact.collider.name==obj.id,obj.id)
			boards+=1
		if not (obj.id.ends_with("_pfahl") or obj.id.begins_with("a01_marke_")):continue
		var x=obj.xz[0]+obj.xz[2]/2
		var z=obj.xz[1]+obj.xz[3]/2
		var floor_hit=ground(x,z+.55)
		if floor_hit.is_empty():
			verify(false,obj.id)
			continue
		var p=Vector3(x,floor_hit.position.y+.7,z)
		var hit=ray(p-Vector3.RIGHT,p+Vector3.RIGHT)
		verify(not hit.is_empty() and hit.collider.name==obj.id,obj.id)
		tested+=1
	print("Post checks ",tested," board checks ",boards)
	verify(boards==5,"sign count")
	verify(tested==16,"post count")
	verify(not ray(Vector3(749,12.6,780),Vector3(749,12.6,783)).is_empty(),"counter")
	var route=[[749,780],[749,768],[768,768],[-1664,-2304],[-3800,-1100],[-3800,-896],[-3840,-896],[-3860,-896],[-3860,-900]]
	hero.position=Vector3(749,12.92,780)
	previous=Vector2i(3,-31)
	for i in 10:
		await physics_frame
		world.move(Vector3.ZERO,1./60)
	if await walk(route):
		route.reverse()
		await walk(route)
	print("Dusk physics steps ",ticks," grid changes ",changes," failures ",errors)
	print("CSV ",OS.get_user_data_dir())
	quit(1 if errors else 0)

