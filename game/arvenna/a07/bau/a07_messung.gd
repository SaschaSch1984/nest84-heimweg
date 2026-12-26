extends SceneTree
var space
var prefix = "res://arvenna/a07/bau/"
var fail = 0
var count = 0
var max_grade = 0.
var miss = 0
var body = CharacterBody3D.new()
var q = PhysicsRayQueryParameters3D.new()
var folder = "user://"
func _initialize():
	call_deferred("run")

func hit(x,z):
	q.from = Vector3(x,100,z)
	q.to = Vector3(x,-20,z)
	var obj = space.intersect_ray(q)
	if obj.is_empty():return -999.0
	return obj.position.y

func measure(p):
	var y = hit(p.x,p.y)
	if y == -999.0:
		miss+=1
		if miss<10:print("Boden fehlt ",p)
	return y

func profiles(data):
	for type in ["Profile","Rand"]:
		var template = type=="Profile"
		var file = FileAccess.open(prefix+("a07_Profile.csv.txt" if template else "a07_Rand.csv.txt"),FileAccess.READ)
		var dest = FileAccess.open(folder+"a07_"+type+".csv",FileAccess.WRITE)
		var n=0
		var shifted=0
		var wrong=0
		var header=file.get_line()
		if template:dest.store_line(header)
		else:dest.store_line("edge;distance_m;depth_m;world_x;world_z;local_x;local_z;measured_y;surface;water;remarks")
		while file.get_position()<file.get_length():
			var line = file.get_line()
			if line.is_empty():continue
			var row=line.split(";")
			var x=float(row[6 if template else 5])
			var z=float(row[7 if template else 6])
			var y=hit(x,z)
			var note="Gegenseite offen"
			if y==-999.0:
				var xx=clamp(x,-5210.575,5192.0572)
				var zz=clamp(z,-4668.2009,4462.9867)
				y=hit(xx,zz)
				if y!=-999.0:
					shifted+=1
					note+=" | Ersatzstrahl 5 mm innen"
				else:
					miss+=1
					if miss<10:print("Rand fehlt ",x," ",z)
			var surf="Wiese"
			for g in data.gates:
				if abs(x-g.xz[0])<= (32.01 if g.outward[0]!=0 else 3.001) and abs(z-g.xz[1])<= (32.01 if g.outward[1]!=0 else 3.001):surf="Erdweg"
			var h="" if y==-999.0 else "%.4f"%y
			if template:
				if abs(y-float(row[8]))>0.005:wrong+=1
				row[10]=h
				row[11]=surf
				row[12]="trocken"
				row[13]=note
				dest.store_line(";".join(row))
			else:
				dest.store_line("%s;%s;%s;%.4f;%.4f;%.4f;%.4f;%s;%s;trocken;%s"%[row[0],row[1],row[2],25344+x,z,x,z,h,surf,note])
			n+=1
		print(type," ",n," Ersatz ",shifted," Abweichung ",wrong)
		fail+=wrong

func segment(a,b,width):
	var dir = a.direction_to(b)
	var normal=Vector2(-dir.y,dir.x)
	var length=a.distance_to(b)
	var start=a+dir*0.5
	var y=measure(start)
	body.position=Vector3(start.x,y+0.035,start.y)
	var steps=ceili(length-1)
	for i in range(1,steps+1):
		var p = a+dir*(0.5+(length-1)*i/steps)
		var h=measure(p)
		var grade=abs(h-y)/((length-1)/steps)
		max_grade=max(max_grade,grade)
		var bad=grade>0.15 or h<0
		for offset in [-width,width]:
			var side=measure(p+normal*offset)
			if abs(side-h)>0.45:bad=true
		var target=Vector3(p.x,h+0.035,p.y)
		var contact=body.move_and_collide(target-body.position)
		if contact or bad:
			fail+=1
			if fail<45:print("Block ",p," H ",h," grade ",grade," contact ",contact!=null)
			body.position=target
		y=h
		count+=1

func run():
	var scene=load(prefix+"region.tscn").instantiate()
	root.add_child(scene)
	var data=JSON.parse_string(FileAccess.get_file_as_string(prefix+"inhalt.json"))
	print("Zellen ",scene.get_child_count()," Soll ",data.cells.size())
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=0.35
	col.shape.height=1.8
	col.position.y=0.9
	body.add_child(col)
	root.add_child(body)
	q.exclude=[body.get_rid()]
	await physics_frame
	await physics_frame
	space=root.world_3d.direct_space_state
	profiles(data)
	for path in data.paths.slice(4):
		var pts=[]
		for p in path.points:pts.append(Vector2(p[0],p[1]))
		for k in 2:
			for i in range(1,pts.size()):segment(pts[i-1],pts[i],path.width/2-0.12)
			pts.reverse()
		print(path.id," beide Richtungen ",count," Fehler kumuliert ",fail)
	for p in [[2176,-2176],[2166,-2176],[2176,-2181.1],[2176,-2170.9],[1800,-1277],[-648,1245],[-2048,2022]]:
		print("Punkt ",p," ",hit(p[0],p[1]))
	var shoulders=0
	for g in data.gates:
		var axis=Vector2(g.outward[0],g.outward[1])
		for depth in range(1,33):
			for side in range(-6,7):
				var pt=Vector2(g.xz[0],g.xz[1])-depth*axis+side*axis.orthogonal()
				if abs(measure(pt)-g.y)>0.005:fail+=1
				shoulders+=1
	print("Freiraum Boden ",shoulders)
	var water=scene.get_node("a07_steinfurt/a07_boden")
	for m in water.get_children():
		if m is MeshInstance3D and m.scale.x==256 and m.scale.z==10:
			print("Wasserkante ",m.global_position.y+m.scale.y/2," Z ",m.global_position.z-5," bis ",m.global_position.z+5)
	print("MAX ",max_grade," FEHLER ",fail," fehlende Strahlen ",miss)
	quit(1 if fail+miss else 0)
