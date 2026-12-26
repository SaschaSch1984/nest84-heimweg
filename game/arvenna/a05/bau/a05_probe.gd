extends SceneTree
var area
var space
var dir = get_script().resource_path.get_base_dir()+"/"
var base = OS.get_environment("A05_WORK")+"/"
var body := CharacterBody3D.new()
var info
var fail := 0
func _initialize():
	call_deferred("go")
func hit(x,z):
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,150,z),Vector3(x,-20,z),1))
func profile(border):
	var name = "Rand.csv" if border else "Profile.csv"
	var input = FileAccess.open(dir+name,FileAccess.READ)
	var file = FileAccess.open(base+("Rand.csv" if border else "Profile.csv"),FileAccess.WRITE)
	file.store_csv_line(input.get_csv_line(";"),";")
	var hits = 0
	var total = 0
	while input.get_position()<input.get_length():
		var row = input.get_csv_line(";")
		if row.size()<5: continue
		var x = row[3 if border else 4].to_float()
		var z = row[4 if border else 5].to_float()
		var p = hit(x,z)
		total+=1
		if border: row.resize(9)
		var j = 5 if border else 10
		row[j] = ""
		row[j+1] = ""
		row[j+2] = ""
		if p:
			hits+=1
			row[j] = "%.5f" % p.position.y
			if not border and abs(p.position.y-row[8].to_float())>.015:
				print("HEIGHT ",row)
				fail+=1
			row[j+1] = ("Boden" if border else ("Weg" if abs(row[3].to_float())<=3 else "Bankett"))
			row[j+2] = "nein"
			if p.collider.has_meta("a05_surface") and p.face_index>=0:
				var color = p.collider.get_meta("a05_surface")[p.face_index]
				row[j+1] = {"358c95":"Flachwasser","d8b47d":"Weg","ddc388":"Sand","829961":"Bankett","487454":"Waldsaum","859860":"Wiese"}.get(color,"Platz")
				if color=="358c95":row[j+2]="Y0"
		row[j+3] = "A05 lokal | Gegenseite offen" if p else "kein A05-Treffer"
		file.store_csv_line(row,";")
	print("PROFILE ",hits,"/",total)
	file.close()
func walk(path,reverse):
	var pts = []
	for i in path.points.size():
		var p = path.points[i]
		pts.append(Vector3(p[0],path.y[i]+.86,p[1]))
	if reverse: pts.reverse()
	for k in [0,-1]:
		pts[k]=pts[k].move_toward(pts[1 if k==0 else -2],2.0)
	body.position = pts[0]
	var distance = 0.0
	for i in range(1,pts.size()):
		var target = pts[i]
		var limit = ceil(body.position.distance_to(target)/.4)+40
		for j in int(limit):
			var delta = target-body.position
			delta.y = 0
			if delta.length()<.28: break
			var step = delta.limit_length(.48)
			var old = body.position
			body.velocity = step*60.0+Vector3.DOWN*5
			body.move_and_slide()
			distance+=old.distance_to(body.position)
			if abs(body.position.y-lerp(pts[i-1],target,clamp(1-delta.length()/pts[i-1].distance_to(target),0,1)).y)>.45 or j==int(limit)-1:
				print("FAIL ",path.id," reverse=",reverse," at ",body.position," to ",target)
				fail+=1
				return
	print("WALK ",path.id," reverse=",reverse," metres=",round(distance))
func go():
	if OS.get_environment("A05_WORK").is_empty() or not DirAccess.dir_exists_absolute(base):
		printerr("A05_WORK fehlt")
		quit(2)
		return
	info=JSON.parse_string(FileAccess.get_file_as_string(dir+"inhalt.json"))
	area=load(dir+"region.tscn").instantiate()
	root.add_child(area)
	var shape = CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .34
	shape.shape.height = 1.7
	body.add_child(shape)
	body.collision_layer=2
	root.add_child(body)
	await physics_frame
	await physics_frame
	space=area.get_world_3d().direct_space_state
	print("CELLS ",info.cells.size()," bodies ",area.find_children("*","StaticBody3D",true,false).size())
	for c in info.cells:
		if not area.has_node(c.id):fail+=1
	profile(false)
	if "--border" in OS.get_cmdline_user_args():profile(true)
	for g in info.a05_profiles:
		var samples = 0
		for dep in range(1,25):
			for t in range(-6,7):
				var x = g.xyz[0]-dep*g.normal[0]+t*abs(g.normal[1])
				var z = g.xyz[2]-dep*g.normal[1]+t*abs(g.normal[0])
				if g.gate=="P10" and z< -3712-(x+384)*956.2059/3968:continue
				var p = hit(x,z)
				if not p or abs(p.position.y-g.xyz[1])>.015:
					print("GAP ",g.gate," ",x," ",z)
					fail+=1
				samples+=1
		print("WIDTH ",g.gate," ",samples)
	for probe in [[Vector3(240,8.86,1060),Vector3(0,0,-6)],[Vector3(1060,8.86,-147),Vector3(-6,0,0)],[Vector3(18,8.86,-1060),Vector3(0,0,6)],[Vector3(-1032,1,-220),Vector3(10,0,0)]]:
		if not body.test_move(Transform3D(Basis(),probe[0]),probe[1]):
			print("FAIL BLOCK ",probe)
			fail+=1
	print("BARRIERS failures=",fail)
	for path in info.paths:
		if not path.has("y"):continue
		walk(path,false)
		walk(path,true)
	var cross = {"id":"a05_p04_zellwechsel","points":[[9721,128],[9730.7,128]],"y":[16,16]}
	walk(cross,false)
	for point in [Vector2(9724,128),Vector2(1664,4410),Vector2(9729,128),Vector2(7552,4450),Vector2(2049,-4280),Vector2(-1032,-220)]:
		var p = hit(point.x,point.y)
		if not p:fail+=1;continue
		var cell = p.collider
		while cell.get_parent()!=area:cell=cell.get_parent()
		var file = cell.scene_file_path
		var num = area.find_children("*","StaticBody3D",true,false).size()
		cell.free()
		await physics_frame
		if hit(point.x,point.y):fail+=1
		area.add_child(load(file).instantiate())
		await physics_frame
		if not hit(point.x,point.y) or num!=area.find_children("*","StaticBody3D",true,false).size():fail+=1
		print("RELOAD ",point," failures=",fail)
		if point.x==9724: walk(cross,true)
	print("A05 failures=",fail)
	quit(1 if fail else 0)
