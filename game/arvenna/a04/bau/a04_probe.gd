extends SceneTree

var ort
var space
var fehler = 0
var pfad
var figur = CharacterBody3D.new()
var basis = "res://arvenna/a04/bau/"
var query = PhysicsRayQueryParameters3D.new()
var pack
var katalog = {}

func _initialize():
	call_deferred("a04_test")

func a04_boden(x,z):
	query.from = Vector3(x,230,z)
	query.to = Vector3(x,-20,z)
	return space.intersect_ray(query)

func a04_ablauf(punkte, titel):
	var p = punkte[0]
	var hit = a04_boden(p[0],p[1])
	if not hit:
		hit=a04_nachmessung(Vector2(p[0],p[1]))
	if not hit:
		print("Start fehlt ",titel)
		fehler+=1
		return
	figur.position = hit.position + Vector3.UP*.01
	var meter = 0.0
	var alt = Vector2i.ZERO
	var wechsel = 0
	for ziel in punkte:
		var ende = Vector3(ziel[0],0,ziel[1])
		var delta = ende-figur.position
		delta.y = 0
		var len = delta.length()
		meter+=len
		for j in range(ceili(len/.32*1.06)+24):
			delta = ende-figur.position
			delta.y = 0
			if delta.length()<.05: break
			var next = delta.limit_length(.32)
			figur.velocity = next*60.0+Vector3.DOWN*3
			figur.move_and_slide()
			var k = Vector2i(floori(figur.position.x/256),floori(figur.position.z/256))
			if alt!=k:
				wechsel+=1
				alt=k
			if not figur.is_on_floor():
				print("Bodenkontakt fehlt ",titel," ",figur.position)
				fehler+=1
				return
		if delta.length()>.05:
			print("Hindernis ",titel," ",figur.position)
			fehler+=1
			return
	print(titel," ",snapped(meter,.1)," m, Zellen ",wechsel)

func a04_nachmessung(p):
	# Schnitt mit den tatsächlich geladenen Kollisionsflächen an offenen Strahlkanten.
	var grid = Vector2i(floori(p.x/256)+131,floori(p.y/256)-32)
	for dx in [-1,0,1]:
		for dz in [-1,0,1]:
			var id = ("a04_%d_%d"%[grid.x+dx,grid.y+dz]).replace("-","m")
			if not ort.has_node(id):continue
			var grund=ort.get_node(id).get_node("a04_grund")
			var surface=grund.get_child(grund.get_child_count()-1).shape
			if surface is BoxShape3D:continue
			var faces=surface.get_faces()
			for f in faces.size():faces[f]+=grund.position
			for q in range(0,faces.size(),3):
				var a=faces[q]
				var b=faces[q+1]
				var c=faces[q+2]
				var n=(b-a).cross(c-a)
				if abs(n.y)<.000001:continue
				var h=a.y-(n.x*(p.x-a.x)+n.z*(p.y-a.z))/n.y
				var v=Vector3(p.x,h,p.y)
				var passt=true
				for edge in [[a,b],[b,c],[c,a]]:
					var diff=edge[1]-edge[0]
					if diff.cross(v-edge[0]).y*sign(n.y)<-.002*Vector2(diff.x,diff.z).length():
						passt=false
						break
				if passt:
					return {"position":v}
	return {}

func a04_rand():
	var quelle = FileAccess.open(basis+"a04_soll.txt",FileAccess.READ)
	var out = FileAccess.open("user://Profile.csv",FileAccess.WRITE)
	out.store_line(quelle.get_line().strip_edges())
	var n=0
	var leer=0
	while not quelle.eof_reached():
		var l = quelle.get_line().strip_edges()
		if l=="":continue
		var f = l.split(";")
		var hit = a04_boden(float(f[6]),float(f[7]))
		var extra=not hit
		if extra:hit=a04_nachmessung(Vector2(float(f[6]),float(f[7])))
		if hit:
			f[10]="%.4f"%hit.position.y
			if abs(hit.position.y-float(f[8]))>.005:fehler+=1
		else:
			leer+=1
		f[11]="Erde" if abs(float(f[3]))<=3 else "Gras"
		f[12]="nein"
		f[13]="Gegenseite offen"+(" / Kollisionsdreieck" if extra else "")
		out.store_line(";".join(f))
		n+=1
	print("Tormessungen ",n," leer ",leer)
	fehler+=leer
	out.close()
	var plan = JSON.parse_string(FileAccess.get_file_as_string(basis+"../region.json"))
	out=FileAccess.open("user://a04_rand.csv",FileAccess.WRITE)
	out.store_line("edge;distance_m;depth_m;world_x;world_z;measured_y;surface;water;remarks")
	n=0
	leer=0
	var poly = PackedVector2Array()
	for p in plan.boundary:poly.append(Vector2(p[0],p[1]))
	for i in poly.size():
		var a=poly[i]
		var b=poly[(i+1)%poly.size()]
		var innen=(b-a).normalized().orthogonal()
		if not Geometry2D.is_point_in_polygon((a+b)*.5+innen,poly):innen=-innen
		if a>b:
			var tmp=a
			a=b
			b=tmp
		var len=a.distance_to(b)
		for j in range(ceili(len/4)+1):
			var d=minf(len,4*j)
			var p=a.lerp(b,d/len)
			if d==len:p=b
			for tiefe in range(0,33,4):
				var punkt=p+innen*tiefe
				var hit=a04_boden(punkt.x,punkt.y)
				var belag="Gras"
				for tor in plan.gates:
					var diff=punkt-Vector2(tor.xz[0],tor.xz[1])
					if abs(diff.cross(Vector2(tor.outward[0],tor.outward[1])))<=3 and diff.length()<40:belag="Erde"
				if i not in [37,38]:belag="Ufer"
				var wert=""
				var status="Nachbar offen" if i in [37,38] else "Küste"
				if not hit:
					hit=a04_nachmessung(punkt)
					if hit:status+=" / Kollisionsdreieck"
				if hit:
					wert="%.4f"%hit.position.y
				else:
					leer+=1
					status="Randstrahl leer" if tiefe==0 else "kein Treffer"
					belag=""
				out.store_line("%d;%.4f;%d;%.4f;%.4f;%s;%s;%s;%s"%[i,d,tiefe,33536.0+punkt.x,-8192.0+punkt.y,wert,belag,"Meer 01" if tiefe==0 and i not in [37,38] else "nein",status])
				n+=1
	print("Rand ",n," leer ",leer)
	out.close()

func a04_test():
	pack=load(basis+"region.tscn")
	ort=pack.instantiate()
	root.add_child(ort)
	space=ort.get_world_3d().direct_space_state
	var form=CollisionShape3D.new()
	form.shape=CapsuleShape3D.new()
	form.shape.radius=.34
	form.shape.height=1.8
	form.position.y=.9
	figur.add_child(form)
	figur.floor_snap_length=.35
	root.add_child(figur)
	query.exclude=[figur.get_rid()]
	await physics_frame
	await physics_frame
	print("Zellen ",ort.daten.cells.size())
	var max_r=0.0
	var max_b=0.0
	for spec in ort.daten.cells:
		var cell=ort.get_node(spec.id)
		katalog[spec.id]=spec.path
		var links=Vector3(spec.grid[0]*256-33536,0,spec.grid[1]*256+8192)
		for mesh in cell.find_children("*","MeshInstance3D",true,false):
			var box=mesh.global_transform*mesh.get_aabb()
			max_r=max([max_r,links.x-box.position.x,links.z-box.position.z,box.end.x-links.x-256,box.end.z-links.z-256].max(),0)
		for col in cell.find_children("*","CollisionShape3D",true,false):
			if col.shape is BoxShape3D:
				var box=AABB(col.global_position-col.shape.size*.5,col.shape.size)
				max_b=[max_b,links.x-box.position.x,links.z-box.position.z,box.end.x-links.x-256,box.end.z-links.z-256].max()
	print("Überstand Mesh ",max_r," Box ",max_b)
	if max_r>.001 or max_b>.001:fehler+=1
	if "--rand" in OS.get_cmdline_user_args():a04_rand()
	var plan=JSON.parse_string(FileAccess.get_file_as_string(basis+"../region.json"))
	for g in plan.gates:
		var fuss=Vector3(g.xz[0],g.y,g.xz[1])
		var normal=Vector3(g.outward[0],0,g.outward[1])
		var test=PhysicsShapeQueryParameters3D.new()
		test.shape=BoxShape3D.new()
		test.shape.size=Vector3(12,4,24)
		test.transform=Transform3D(Basis.looking_at(normal),fuss-normal*12+Vector3.UP*2.05)
		var hindernisse=space.intersect_shape(test).size()
		fehler+=hindernisse
		print(g.id," Hindernisse 12×24 m ",hindernisse)
		for side in [-2.6,0,2.6]:
			var am=fuss-normal*.5+normal.cross(Vector3.UP)*side
			var von=am-normal*32
			var strecke=[[von.x,von.z],[am.x,am.z]]
			a04_ablauf(strecke,g.id+" hin "+str(side))
			strecke.reverse()
			a04_ablauf(strecke,g.id+" zurück "+str(side))
	var paths = ort.daten.paths
	var start = [[-1270,758],[-1270,750],[-1280,750],[-1280,778]]
	for i in [2,1,3,4,0]:
		var route = start+paths[i].points.slice(1)
		if i==0:
			route = paths[0].points.slice(0,-2)
			route.reverse()
			route = start.slice(0,3)+route.slice(1)
		if i==1:route.append_array(paths[9].points.slice(1))
		if i==2:route.append_array(paths[6].points.slice(1))
		if i in [0,3,4]:
			var a=route[-1]
			a=a.duplicate()
			a[0 if i==0 else 1]+=.5 if i==0 else -.5
			route[-1]=a
		a04_ablauf(route,paths[i].id+" hin")
		route.reverse()
		a04_ablauf(route,paths[i].id+" zurück")
	for i in [7,8]:
		var weg = paths[i].points.duplicate(true)
		a04_ablauf(weg,paths[i].id)
		weg.reverse()
		a04_ablauf(weg,paths[i].id+" zurück")
	var signalzahl=[0]
	ort.a04_ereignis.connect(func(_id): signalzahl[0]+=1)
	for i in 2:ort.a04_lesen(Vector3(-1283,36,752))
	print("E3 lokale Signale aus zwei Aufrufen ",signalzahl[0])
	var original=ort.find_children("*","StaticBody3D",true,false).size()
	for id in ["a04_126_m30","a04_125_m30","a04_126_m29","a04_125_m29"]:
		var zelle=ort.get_node(id)
		var p=zelle.get_node("a04_boden").get_aabb().get_center()
		var x=p.x+13
		var z=p.z+11
		zelle.free()
		await physics_frame
		if a04_boden(x,z):fehler+=1
		ort.add_child(load(basis+katalog[id]).instantiate())
		await physics_frame
		if not a04_boden(x,z):fehler+=1
	print("Körper vor/nach ",original,"/",ort.find_children("*","StaticBody3D",true,false).size())
	if original!=ort.find_children("*","StaticBody3D",true,false).size():fehler+=1
	print("E2 Fehler ",fehler)
	quit(int(fehler>0))
