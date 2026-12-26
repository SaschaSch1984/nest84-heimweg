extends SceneTree

var scene
var data
var folder: String
var space: PhysicsDirectSpaceState3D
var player := CharacterBody3D.new()
var fails := 0
var steps := 0
var seams := 0
var travelled := 0.0
var max_grade := 0.0
var outline
var cast := PhysicsRayQueryParameters3D.new()

func _initialize():
	call_deferred("run")

func check(ok,why):
	if not ok:
		if fails<12: printerr("FEHLER ",why)
		fails+=1

func ray(x,z):
	cast.from = Vector3(x,55,z)
	cast.to = Vector3(x,-8,z)
	return space.intersect_ray(cast)

func profiles(filename,gate):
	var src = FileAccess.open(folder+"/"+filename,FileAccess.READ)
	var dst = FileAccess.open("user://"+filename,FileAccess.WRITE)
	dst.store_line(src.get_line())
	var hits := 0
	var miss := 0
	var close := 0
	var delta := 0.0
	while src.get_position()<src.get_length():
		var row = src.get_csv_line(";")
		if row.size()<10: continue
		var i = 6 if gate else 5
		var x = float(row[i])
		var z = float(row[i+1])
		var hit = ray(x,z)
		var idx = 10 if gate else 7
		row[idx]=""
		row[idx+3]="Gegenseite offen"
		if hit:
			var h = hit.position.y
			row[idx]="%.4f"%h
			row[idx+1]="Gras"
			for g in data.gates:
				var dx = x-g.xz[0]
				var dz = z-g.xz[1]
				var dist = -dx*g.outward[0]-dz*g.outward[1]
				if abs(dx*g.outward[1]-dz*g.outward[0])<=3 and dist>=-0.001 and dist<=32.001:
					row[idx+1]="Festweg"
			row[idx+2]="nein"
			hits+=1
			if gate:
				delta=maxf(delta,absf(h-float(row[8])))
		else:
			miss+=1
			row[idx+3]="Kein Treffer / Gegenseite offen"
			if not gate:
				var edge=int(row[0].trim_prefix("a10_"))
				var u=outline[edge]
				var v=outline[(edge+1)%outline.size()]
				var inward=Vector2(v[1]-u[1],u[0]-v[0]).normalized()*0.005
				var test=ray(x+inward.x,z+inward.y)
				if test:
					close+=1
					row[idx+3]+=" / Kontrollwert 5 mm einwärts %.4f"%test.position.y
		dst.store_csv_line(row,";")
	dst.close()
	print(filename," Treffer ",hits," leer ",miss," davon 5 mm innen getroffen ",close," maximale Torabweichung ",delta)
	if gate: check(miss==0 and delta<0.003,"Torprofil")

func cell_at(p):
	return Vector2i(floori(p.x/256.0)+76,floori(p.z/256.0)+40)

func travel(path,back):
	var pts = path.points.duplicate(true)
	if back: pts.reverse()
	var before = steps
	var max_slope := 0.0
	for k in range(pts.size()-1):
		var a := Vector2(pts[k][0],pts[k][1])
		var b := Vector2(pts[k+1][0],pts[k+1][1])
		var dir = a.direction_to(b)
		if k==0 and path.id.begins_with("a10_road"): a+=dir*0.8
		if k==pts.size()-2 and path.id.begins_with("a10_road"): b-=dir*0.8
		if k==0:
			var h=ray(a.x,a.y)
			if not h:
				check(false,"Start "+path.id)
				return
			player.position=h.position+Vector3.UP*0.01
		var prior = null
		for sample in range(ceili(a.distance_to(b))+1):
			var at=a.lerp(b,float(sample)/ceili(a.distance_to(b)))
			var centre=ray(at.x,at.y)
			check(not centre.is_empty(),at)
			if not centre: continue
			if prior!=null: max_slope=maxf(max_slope,absf(centre.position.y-prior)*ceili(a.distance_to(b))/a.distance_to(b))
			prior=centre.position.y
			for side in [-2.99,2.99]:
				var hit=ray(at.x+dir.y*side,at.y-dir.x*side)
				check(hit and hit.collider.name in ["a10_grund","a10_boden","a10_rand"],[at,side])
		var count=ceili(a.distance_to(b)/0.115)
		for j in range(1,count+1):
			if j%192==1: await physics_frame
			var point=a.lerp(b,float(j)/count)
			var old=player.position
			var step=point-Vector2(old.x,old.z)
			if step.length()>0.6:
				check(false,[path.id,back,"blockiert",old,point])
				return
			player.velocity=Vector3(step.x*60,-1.8,step.y*60)
			player.move_and_slide()
			var pos=player.position
			var h=ray(point.x,point.y)
			if not h or absf(pos.y-h.position.y)>0.05 or Vector2(pos.x,pos.z).distance_to(point)>0.09:
				check(false,[path.id,back,old,point,pos,h])
				return
			if cell_at(old)!=cell_at(pos):seams+=1
			if j>1:max_grade=maxf(max_grade,absf(pos.y-old.y)/maxf(0.1,step.length()))
			travelled+=step.length()
			steps+=1
	print(path.id," zurück=" ,back," Schritte ",steps-before," Steigung max. ",max_slope)

func audit():
	var mesh_count=0
	var body_count=0
	var excess=0.0
	for cell in scene.get_children():
		for m in cell.find_children("*","MeshInstance3D",true,false):
			mesh_count+=1
			var box:AABB = (cell.global_transform.affine_inverse()*m.global_transform)*m.get_aabb()
			excess=max(excess,-box.position.x,-box.position.z,box.end.x-256,box.end.z-256)
		for c in cell.find_children("*","CollisionShape3D",true,false):
			body_count+=1
			if c.shape is BoxShape3D:
				var v=c.shape.size
				var box:AABB=(cell.global_transform.affine_inverse()*c.global_transform)*AABB(-v/2,v)
				excess=max(excess,-box.position.x,-box.position.z,box.end.x-256,box.end.z-256)
			else:
				for pt in c.shape.get_faces():
					var v=pt+c.get_parent().position
					excess=max(excess,-v.x,-v.z,v.x-256,v.z-256)
	for b in data.blocks:
		var r=b.rect
		var result=ray(r[0]+r[2]/2,r[1]+r[3]/2)
		check(result and result.collider.name==b.id,b.id)
	check(excess<0.003,excess)
	print("Zellen ",scene.get_child_count()," Meshes ",mesh_count," Formen ",body_count," Blockmitten ",data.blocks.size()," Überstand m ",excess)

func run():
	folder=get_script().resource_path.get_base_dir()
	data=JSON.parse_string(FileAccess.get_file_as_string(folder+"/inhalt.json"))
	outline=JSON.parse_string(FileAccess.get_file_as_string(folder+"/../region.json")).boundary
	scene=load(folder+"/region.tscn").instantiate()
	root.add_child(scene)
	var capsule := CollisionShape3D.new()
	capsule.shape=CapsuleShape3D.new()
	capsule.shape.radius=0.32
	capsule.shape.height=1.8
	capsule.position.y=0.9
	player.add_child(capsule)
	player.safe_margin=0.006
	player.floor_snap_length=0.15
	root.add_child(player)
	await physics_frame
	await physics_frame
	space=scene.get_world_3d().direct_space_state
	cast.exclude=[player.get_rid()]
	check(scene.get_child_count()==data.cells.size(),"Zellen")
	audit()
	profiles("Profile.csv",true)
	profiles("border.csv",false)
	for p in data.paths:
		if not p.has("cell"):
			await travel(p,false)
			await travel(p,true)
	print("Kapselstrecke m ",travelled," Schritte ",steps," Zellwechsel ",seams," max. vertikaler Schrittquotient ",max_grade)
	for cell_id in ["a10_85_26","a10_85_27","a10_74_33","a10_75_43"]:
		var cell=scene.get_node(cell_id)
		var p=cell.position+Vector3(128,0,128)
		if cell_id=="a10_85_26":
			for i in 2:check(cell.a10_use(Vector3(2336,26,-3556.65))!="","Druck")
		var near=p+Vector3(128.6,0,0)
		var far=p+Vector3(127.4,0,0)
		check(ray(near.x,near.z) and ray(far.x,far.z),"vor Ausbau")
		var file=cell.scene_file_path
		cell.free()
		await physics_frame
		check(ray(near.x,near.z) and not ray(far.x,far.z),"Nachbar")
		check(not ray(p.x,p.z),"Restkörper "+cell_id)
		var copy=load(file).instantiate()
		scene.add_child(copy)
		await physics_frame
		check(ray(p.x,p.z) and scene.get_child_count()==data.cells.size(),cell_id)
		if cell_id=="a10_85_26":check(copy.a10_use(Vector3(2336,26,-3556.65))!="","Druck erneut")
		for sense in [-1,1]:
			player.position=ray(near.x if sense<0 else far.x,near.z).position+Vector3.UP*0.01
			for sub in 12:
				player.velocity=Vector3(sense*6,-1.8,0)
				player.move_and_slide()
			check(absf(player.position.x-(far.x if sense<0 else near.x))<0.05 and player.is_on_floor(),"Rückweg "+cell_id)
		print(cell_id," entladen und neu geladen")
	print("Fehler ",fails)
	quit(1 if fails else 0)
