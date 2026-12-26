extends SceneTree
var port
var body: CharacterBody3D
var base := "res://arvenna/a12/bau/"
var error_count := 0
var steps := 0
var grid_changes := 0
var max_error := 0.0
var rays := 0
var misses := 0
var retried := 0
var data
func _initialize():
	call_deferred("run")

func fail(text):
	error_count += 1
	if error_count<15:
		print("FAIL ",text)

func ground(x:float,z:float):
	var query := PhysicsRayQueryParameters3D.create(Vector3(x,120,z),Vector3(x,-10,z),1,[body.get_rid()])
	var hit = port.get_world_3d().direct_space_state.intersect_ray(query)
	rays += 1
	if hit.is_empty():
		query.from=Vector3(x,-10,z)
		query.to=Vector3(x,120,z)
		hit=port.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():retried+=1
	if hit.is_empty():
		misses += 1
		return null
	return hit.position.y

func profiles():
	var src := FileAccess.open(base+"a12_soll.csv",FileAccess.READ)
	var out := FileAccess.open(base+"Profile.csv",FileAccess.WRITE)
	out.store_csv_line(src.get_csv_line(";"),";")
	while not src.eof_reached():
		var row := src.get_csv_line(";")
		if row.size()<14:break
		var y = ground(float(row[6]),float(row[7]))
		if y==null or abs(y-float(row[8]))>.002:
			fail(str(row))
		row[10]="" if y==null else "%.4f"%y
		row[11]="Kies" if absf(float(row[3]))<=3 else "Rand"
		row[12]="nein"
		row[13]="Nachbarseite offen"
		out.store_csv_line(row,";")
	out.close()
	print("Gate rays ",rays," misses ",misses," reverse ray hits ",retried)
	out=FileAccess.open(base+"a12_rand.csv",FileAccess.WRITE)
	out.store_line("gate;area;depth_m;distance_m;world_x;world_z;local_x;local_z;measured_y;surface;water;remarks")
	for west in [true,false]:
		var length := 11175.7436 if west else 10592.0942
		for i in range(ceili(length/4)+1):
			var s := minf(length,i*4)
			for depth in range(0,33,4):
				var x = -4167.7031+(depth if west else s)
				var z = -5521.0083+(s if west else depth)
				var y = ground(x,z)
				var road := absf(z-1024 if west else x-512)<=3
				out.store_line("%s;a12;%d;%.4f;%.4f;%.4f;%.4f;%.4f;%s;%s;nein;%s"%["P09" if west else "P17",depth,s,x+34816,z+9984,x,z,"" if y==null else "%.4f"%y,"Kies" if road else "Gelände","Nachbar offen" if y!=null else "außerhalb A12" if x>6424.3911-depth*126.7911/657.0083 else "Strahl ohne Treffer"])
	out.close()
	print("All profile rays ",rays," misses ",misses," reverse ray hits ",retried)

func walk(p:Vector3):
	var v := p-body.position
	v.y=0
	var n := maxi(1,ceili(v.length()/.48))
	var start := body.position
	for i in n:
		var f := (i+1.0)/n
		var expected := start.lerp(p,f)
		var before := body.position
		var delta := expected-before
		delta.y=-.08
		body.velocity = delta*60
		body.move_and_slide()
		steps+=1
		if (before/256).floor()!=(body.position/256).floor():grid_changes+=1
		var err := body.position.distance_to(expected)
		max_error=maxf(max_error,err)
		if err>.25:
			fail(str(body.position," target ",expected))
			body.position=p
			return

func route(id:String,rev:=false):
	for path in data.paths:
		if path.id!="a12_"+id:continue
		var seq := range(path.points.size())
		if rev:seq.reverse()
		for i in seq:
			var pt = path.points[i]
			var dst := Vector3(pt[0],path.y[i]+.002,pt[1])
			if i==0 and id=="p17":dst.z+=.75
			if i==0 and id=="p09":dst.x+=.75
			if i==3 and id=="hafen":dst.x-=1
			walk(dst)
		print(id," reverse=",rev," at ",body.position)
		return
	fail(id)

func run():
	var test = load(base+"test.tscn").instantiate()
	root.add_child(test)
	test.set_physics_process(false)
	port=test.port
	data=port.data
	body=test.body
	body.position=Vector3(512,15.002,-5520.2583)
	body.floor_snap_length=.25
	await physics_frame
	await physics_frame
	var over:=0
	var outside:=0
	for cell in data.cells:
		var node=port.get_node(cell.id)
		for c in node.find_children("*","CollisionShape3D",true,false):
			var bounds := AABB(Vector3.ZERO,Vector3.ZERO)
			if c.shape is BoxShape3D:
				bounds = AABB(-c.shape.size/2,c.shape.size)
			else:
				var vertices = c.shape.get_faces()
				bounds = AABB(vertices[0],Vector3.ZERO)
				for pt in vertices:bounds=bounds.expand(pt)
			bounds=c.global_transform*bounds
			var corner:=Vector3(cell.grid[0]*256-34816,0,cell.grid[1]*256-9984)
			if bounds.position.x<corner.x-.002 or bounds.position.z<corner.z-.002 or bounds.end.x>corner.x+256.002 or bounds.end.z>corner.z+256.002:
				outside+=1
				fail(cell.id)
		for mesh in node.find_children("*","MeshInstance3D",true,false):
			var box:AABB=mesh.global_transform*mesh.get_aabb()
			var start:=Vector3(cell.grid[0]*256-34816,0,cell.grid[1]*256-9984)
			if box.position.x<start.x-.002 or box.position.z<start.z-.002 or box.end.x>start.x+256.002 or box.end.z>start.z+256.002:
				over+=1
				fail(str(cell.id,box))
	print("Cells ",data.cells.size()," overhangs ",over," collision overhangs ",outside)
	profiles()
	var sampled:=0
	var bad:=0
	for path in data.paths:
		if not path.has("y") or path.id=="a12_schalter":continue
		for j in range(path.points.size()-1):
			var a:=Vector2(path.points[j][0],path.points[j][1])
			var b:=Vector2(path.points[j+1][0],path.points[j+1][1])
			var right:Vector2=(b-a).normalized().orthogonal()
			var n:=ceili(a.distance_to(b))
			for i in range(1,n):
				var t:=float(i)/n
				var y:=lerpf(path.y[j],path.y[j+1],t)
				for offset in [-2.99,0,2.99]:
					var v:Vector2=a.lerp(b,t)+right*offset
					var h=ground(v.x,v.y)
					sampled+=1
					if h==null or abs(h-y)>.18:
						bad+=1
						fail(str(path.id,v," y=",h," expected ",y))
	print("Cross checks ",sampled," failures ",bad)
	for key in ["a12_142_45","a12_143_45"]:
		var node=port.get_node(key)
		var count=node.find_children("*","StaticBody3D",true,false).size()
		node.free()
		await physics_frame
		var x:=1789 if key=="a12_142_45" else 1795
		if ground(x,1664)!=null or ground(3584-x,1664)==null:fail("unload")
		node=load(base+"cells/"+key+".tscn").instantiate()
		port.add_child(node)
		await physics_frame
		if ground(x,1664)==null or node.find_children("*","StaticBody3D",true,false).size()!=count:fail("reload")
		print("reload ",key," bodies ",count)
	print("Day")
	route("p17")
	route("weg_0",true)
	var event:=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_N
	test._unhandled_key_input(event)
	if not test.night:fail("night")
	print("Night")
	route("hafen")
	route("hafen",true)
	test._unhandled_key_input(event)
	event.keycode=KEY_R
	test._unhandled_key_input(event)
	if not test.rain.emitting:fail("rain")
	print("Rain")
	route("weg_1")
	route("schalter")
	test._unhandled_key_input(event)
	event.keycode=KEY_L
	test._unhandled_key_input(event)
	if port.get_node("a12_143_45/a12_detail").visible:fail("LOD")
	print("Reduced detail")
	if port.a12_check(body.position,false)=="":fail("post")
	route("schalter",true)
	route("glasruine")
	walk(Vector3(-1280,9,5776))
	for i in 15:
		body.velocity=Vector3(0,-3,18)
		body.move_and_slide()
	if body.position.z>5778.5 or body.position.z<5778:fail("ruin gate")
	walk(Vector3(-1280,9,5760))
	route("buchtenpfad")
	route("buchtenpfad",true)
	route("glasruine",true)
	route("weg_1",true)
	route("weg_0")
	route("p09",true)
	route("p09")
	route("p17",true)
	print("steps ",steps," crossings ",grid_changes," max error ",max_error," errors ",error_count)
	quit(int(error_count>0))
