extends SceneTree
var basis:String
var szene
var ort
var gast: CharacterBody3D
var space:PhysicsDirectSpaceState3D
var info
var plan
var index := {}
var live := {}
var counts := {}
var fail := 0
var reloads := 0
var loaded := 0
var weg := 0.0
var last := Vector2i.ZERO
var misses := 0
var delta_max := 0.0

func _initialize(): call_deferred("start")

func pruefe(ok,info_text):
	if not ok:
		fail+=1
		if fail<15: print("FEHLER ",info_text)

func boden(p:Vector2) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(Vector3(p.x,350,p.y),Vector3(p.x,-10,p.y))
	query.exclude=[gast.get_rid()]
	return space.intersect_ray(query)

func sichtbar(von:Vector3):
	var query:=PhysicsRayQueryParameters3D.create(von,Vector3(2699,209,-2694))
	query.exclude=[gast.get_rid()]
	var hit:=space.intersect_ray(query)
	pruefe(hit.is_empty(),["Sicht",von,hit.get("position")])

func profile():
	var src:=FileAccess.open(basis.path_join("Profile.csv"),FileAccess.READ)
	var out:=FileAccess.open("user://Profile.csv",FileAccess.WRITE)
	out.store_csv_line(src.get_csv_line(";"),";")
	var num:=0
	while not src.eof_reached():
		var row:=src.get_csv_line(";")
		if row.size()<14: continue
		num+=1
		var p:=Vector2(row[6].to_float(),row[7].to_float())
		var h:=boden(p)
		var gate_y:=row[8].to_float()
		row[9]=row[8] if absf(row[3].to_float())<=3 else ""
		row[10]=""
		if not h.is_empty():
			row[10]="%.4f"%h.position.y
			delta_max=maxf(delta_max,absf(h.position.y-gate_y))
		else: misses+=1
		row[11]="Saumweg" if absf(row[3].to_float())<=3 else "Gras"
		row[12]="nein"
		row[13]="Nachbar offen"
		out.store_csv_line(row,";")
	out.close()
	print("Torprofil ",num," leer ",misses," max delta ",delta_max)
	pruefe(num==243 and delta_max<.002,"Messwerte")
	var f:=FileAccess.open("user://a03_rand.csv",FileAccess.WRITE)
	f.store_line("edge;s_m;depth_m;world_x;world_z;measured_y;surface;water;remarks;probe_x;probe_z;probe_y")
	var total:=0
	var leer:=0
	var poly:=PackedVector2Array()
	for p in plan.boundary: poly.append(Vector2(p[0],p[1]))
	var winding:=1.0 if Geometry2D.is_polygon_clockwise(poly) else -1.0
	for i in poly.size():
		var a:=poly[i]
		var b:=poly[(i+1)%poly.size()]
		var normal:Vector2=(b-a).normalized().orthogonal()*winding
		if a>b:
			var tmp:=a
			a=b
			b=tmp
		var length:=a.distance_to(b)
		for j in range(ceili(length/4)+1):
			var s:=minf(j*4,length)
			for depth in range(0,33,4):
				var p:=a.lerp(b,s/length)+normal*depth
				var inside:=depth==0 or Geometry2D.is_point_in_polygon(p,poly)
				var result:=boden(p) if inside else {}
				var surface:="Gras"
				for g in plan.gates:
					var o:=Vector2(g.outward[0],g.outward[1])
					var r:=p-Vector2(g.xz[0],g.xz[1])
					if absf(r.dot(o.orthogonal()))<=3 and absf(r.dot(o))<40:surface="Saumweg"
				var extra:=";;"
				if result.is_empty() and inside:
					leer+=1
					var test:=p+normal*.02
					if not Geometry2D.is_point_in_polygon(test,poly):
						test+=a.direction_to(b)*(.04 if s<length*.5 else -.04)
					var probe:=boden(test)
					if not probe.is_empty():extra="%.4f;%.4f;%.4f"%[21760.0+test.x,-8960.0+test.y,probe.position.y]
				f.store_line("%d;%.4f;%d;%.4f;%.4f;%s;%s;nein;%s"%[i,s,depth,21760.0+p.x,-8960.0+p.y,"%.4f"%result.position.y if not result.is_empty() else "",surface,"offen" if inside else "ausserhalb"]+";"+extra)
				total+=1
	f.close()
	print("Rand ",total," leer innen inkl. Kante ",leer," winding ",winding)

func check_cells():
	var max_over:=0.0
	var shapes:=0
	for k in index:
		var cell=ort.get_node(index[k].get_basename())
		var a:=Vector2((k.x-85)*256,(k.y+35)*256)
		var nodes=cell.find_children("*","CollisionShape3D",true,false)
		counts[k]=nodes.size()
		for n in nodes:
			shapes+=1
			var points:PackedVector3Array
			if n.shape is BoxShape3D:
				var box:=AABB(-n.shape.size*.5,n.shape.size)
				for j in 8:points.append(box.get_endpoint(j))
			elif n.shape is ConvexPolygonShape3D:points=n.shape.points
			else:points=n.shape.get_faces()
			for v in points:
				var p:Vector3=n.global_transform*v
				max_over=maxf(max_over,maxf(maxf(a.x-p.x,a.y-p.z),maxf(p.x-a.x-256,p.z-a.y-256)))
		live[k]=cell
	print("Zellen ",live.size()," Formen ",shapes," Überstand ",max_over)
	pruefe(max_over<.001 and live.size()==info.cells.size(),"Raster")

func stream(k:Vector2i):
	for grid in live.keys():
		if absi(grid.x-k.x)>1 or absi(grid.y-k.y)>1:
			live[grid].free()
			live.erase(grid)
	for x in range(k.x-1,k.x+2):
		for y in range(k.y-1,k.y+2):
			var grid:=Vector2i(x,y)
			if not index.has(grid) or live.has(grid):continue
			var node=load(basis.path_join("cells/"+index[grid])).instantiate()
			ort.add_child(node)
			live[grid]=node
			pruefe(node.name==index[grid].get_basename() and node.find_children("*","CollisionShape3D",true,false).size()==counts[grid],"Zellinhalt")
			loaded+=1
	last=k
	reloads+=1
	pruefe(ort.get_child_count()==live.size()+1,"Doppelinstanz")

func gehen(route):
	var first:Vector2=route[0]
	stream(Vector2i((first/256).floor())+Vector2i(85,-35))
	await physics_frame
	var hit:=boden(first)
	if hit.is_empty():
		pruefe(false,["Start fehlt",first])
		return
	gast.position=hit.position+Vector3.UP*.02
	var steps:=0
	var stuck:=0
	for target in route.slice(1):
		while true:
			var p:=Vector2(gast.position.x,gast.position.z)
			var d:Vector2=target-p
			if d.length()<.09:break
			var key:=Vector2i((p/256).floor())+Vector2i(85,-35)
			if key!=last:
				stream(key)
				await physics_frame
			var v:=d.limit_length(.25)*60
			gast.velocity=Vector3(v.x,-2,v.y)
			gast.move_and_slide()
			var travel:=Vector2(gast.position.x,gast.position.z).distance_to(p)
			weg+=travel
			stuck=stuck+1 if travel<.02 or not gast.is_on_floor() else 0
			steps+=1
			if stuck>12 or steps>100000:
				pruefe(false,["Stillstand",gast.position,target,gast.is_on_floor()])
				return
			if steps%200==0:await physics_frame
		if target==Vector2(-2944,1920):sichtbar(gast.position+Vector3.UP*1.65)
	print("Lauf ",first," -> ",route.back()," Schritte ",steps," Ende ",gast.position)

func breite():
	var num:=0
	for obj in info.a03_strassen:
		for i in range(1,obj.points.size()):
			var a:=Vector2(obj.points[i-1][0],obj.points[i-1][1])
			var b:=Vector2(obj.points[i][0],obj.points[i][1])
			var dir:=a.direction_to(b)
			for s in range(1,int(a.distance_to(b)),4):
				for dx in [-2.98,0.0,2.98]:
					var p:Vector2=a+dir*s+dir.orthogonal()*dx
					var hit:=boden(p)
					if hit.is_empty() or not (hit.collider.name=="a03_Land" or hit.collider.get_parent().name=="a03_Boden"):
						# The ray sees the deck above the lower portal. Probe below the lintel too.
						var q:=PhysicsRayQueryParameters3D.create(Vector3(p.x,58.2,p.y),Vector3(p.x,55.8,p.y))
						q.exclude=[gast.get_rid()]
						var under:=space.intersect_ray(q)
						pruefe(not under.is_empty() and under.collider.get_parent().name=="a03_Boden",["Breite",p,hit.get("position")])
					num+=1
	print("Fahrbahnproben ",num)

func start():
	basis=get_script().resource_path.get_base_dir()
	info=JSON.parse_string(FileAccess.get_file_as_string(basis.path_join("inhalt.json")))
	plan=JSON.parse_string(FileAccess.get_file_as_string(basis.path_join("../region.json")))
	for row in info.cells:index[Vector2i(row.grid[0],row.grid[1])]=row.file
	szene=load(basis.path_join("test.tscn")).instantiate()
	root.add_child(szene)
	szene.set_physics_process(false)
	ort=szene.ort
	gast=szene.gast
	await physics_frame
	await physics_frame
	space=gast.get_world_3d().direct_space_state
	check_cells()
	breite()
	profile()
	for key in [Vector2i(84,-37),Vector2i(85,-37),Vector2i(84,-36),Vector2i(85,-36)]:
		var p:=Vector2((key.x-85)*256+128,(key.y+35)*256+128)
		p+=Vector2(5.0,6.0)
		var node=live[key]
		var original:=boden(p)
		node.free()
		live.erase(key)
		await physics_frame
		pruefe(not original.is_empty() and boden(p).is_empty(),["Restkörper",key])
		var piece=load(basis.path_join("cells/"+index[key])).instantiate()
		ort.add_child(piece)
		live[key]=piece
		await physics_frame
		var hit:=boden(p)
		pruefe(not hit.is_empty() and hit.position.distance_to(original.position)<.001,["Rückkehr",key])
	print("Vier Kernzellen einzeln entfernt und zurückgeladen")
	sichtbar(Vector3(9,61.65,-268))
	for obj in info.a03_strassen:
		var route:=[]
		for p in obj.points:route.append(Vector2(p[0],p[1]))
		# Keep capsule centre one metre inside the unpaired boundary.
		if obj.id=="a03_road_01":route[0].x+=1
		elif obj.id=="a03_road_02":route[-1].x-=1
		else:route[-1].y-=1
		await gehen(route)
		route.reverse()
		await gehen(route)
	print("Meter ",weg," Zellfenster ",reloads," Neuladungen ",loaded," Fehler ",fail," Profil ",OS.get_user_data_dir())
	quit(1 if fail else 0)
