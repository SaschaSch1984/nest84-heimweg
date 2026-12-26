extends SceneTree

class A02Host extends Node:
	var s := {"hour":10,"day":1,"outdoor_detail":true,"shadow":false}
	var hud := {"size":Vector2i(1280,720)}
	var world := Node3D.new()

var base: String = get_script().resource_path.get_base_dir()+"/"
var info: Dictionary
var plan: Dictionary
var site
var space: PhysicsDirectSpaceState3D
var errors := 0
var seen := 0
var sample_count := 0
var no_hit := 0
var over_mesh := 0
var over_shape := 0
var streamed := {}
var window_root: Node3D
var area_cells := {}
var operations := Vector2i.ZERO
var last_grid := Vector2i(-999,-999)

func shift(pos: Vector3) -> void:
	var key := Vector2i(floori((10752+pos.x)/256),floori((-9216+pos.z)/256))
	if last_grid==key:return
	last_grid=key
	for k in streamed.keys():
		if abs(k.x-key.x)>1 or abs(k.y-key.y)>1:
			streamed[k].free()
			streamed.erase(k)
			operations.y+=1
	for x in range(key.x-1,key.x+2):
		for z in range(key.y-1,key.y+2):
			var k := Vector2i(x,z)
			if not area_cells.has(k) or streamed.has(k):continue
			var tile=load(base+"cells/"+area_cells[k]).instantiate()
			window_root.add_child(tile)
			streamed[k]=tile
			operations.x+=1
	await physics_frame
	require(window_root.get_child_count()==streamed.size(),"doppelte Zelle")
	require(ray(pos.x,pos.z)>-998,"Zellwechsel "+str(pos))


func _initialize() -> void:
	call_deferred("run")

func require(ok: bool,msg: String) -> void:
	if not ok:
		errors+=1
		if errors<20: print("FEHLER ",msg)

func ray(x: float,z: float,top:=400.0) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x,top,z),Vector3(x,-100,z))
	q.exclude=[site.feet.get_rid()]
	var found := space.intersect_ray(q)
	if found.is_empty():return -999
	return found.position.y

func inspect(tile: Node3D, spec: Dictionary) -> void:
	var lower := Vector2(spec.grid[0]*256-10752,spec.grid[1]*256+9216)
	var upper := lower+Vector2(256,256)
	require(tile.transform==Transform3D.IDENTITY and tile.scene_file_path==base+"cells/"+spec.file,spec.file)
	for node in tile.find_children("*","Node3D",true,false):
		var bounds: AABB
		if node is MeshInstance3D:
			bounds=node.global_transform*node.get_aabb()
		elif node is CollisionShape3D:
			if node.shape is BoxShape3D:
				bounds=node.global_transform*AABB(-node.shape.size*.5,node.shape.size)
			else:
				var faces: PackedVector3Array=node.shape.get_faces()
				bounds=AABB(faces[0],Vector3.ZERO)
				for pt in faces:bounds=bounds.expand(pt)
				bounds=node.global_transform*bounds
		else:continue
		if min(bounds.position.x-lower.x,bounds.position.z-lower.y,upper.x-bounds.end.x,upper.y-bounds.end.z)<-.001:
			if node is MeshInstance3D:over_mesh+=1
			else:over_shape+=1
			require(false,spec.file+" "+str(bounds))
		seen+=1

func walk(name: String,points: Array) -> void:
	var p: Array=points[0]
	site.feet.position=Vector3(p[0],p[1]+.05,p[2])
	site.feet.velocity=Vector3.ZERO
	site.last_safe=site.feet.position
	site.y_floor=p[1]
	site.yaw=0.
	site.waits=0
	var ticks := 0
	var stalled := 0
	var distance := 0.0
	for to in points.slice(1):
		while true:
			var old: Vector3=site.feet.position
			if window_root:await shift(old)
			var dir := Vector2(to[0]-old.x,to[2]-old.z)
			if dir.length()<.15:
				if absf(old.y-to[1])>1.0:require(false,name+" Höhe "+str(old)+" erwartet "+str(to))
				break
			site.move(1./60.,dir.normalized(),minf(9 if name.begins_with("Steg") or name.begins_with("Wartung") else 36,dir.length()*60))
			var now: Vector3=site.feet.position
			distance+=now.distance_to(old)
			stalled=stalled+1 if now.distance_to(old)<.01 else 0
			ticks+=1
			if stalled>8 or ticks>140000 or site.message=="Rand der Ortsprobe":
				require(false,name+" blockiert "+str(now)+" Ziel "+str(to))
				site.message=""
				return
			if ticks%500==0:await physics_frame
	print(name," m=",snappedf(distance,.1)," Schritte=",ticks," Ziel=",site.feet.position)

func profiles() -> void:
	var source := FileAccess.open(base+"messung/Profile.csv",FileAccess.READ)
	var output := FileAccess.open("user://Profile.csv",FileAccess.WRITE)
	output.store_csv_line(source.get_csv_line(";"),";")
	var n := 0
	while not source.eof_reached():
		var line := source.get_csv_line(";")
		if line.size()!=14:continue
		var h := ray(float(line[6]),float(line[7]))
		require(absf(h-float(line[8]))<.005,str(line)+" Treffer "+str(h))
		line[10]="%.4f"%h if h>-998 else ""
		line[11]="Schotter" if absf(float(line[3]))<=3 else "Fels"
		line[12]="nein"
		line[13]="A02 lokal, Gegenseite offen"
		output.store_csv_line(line,";")
		n+=1
	output.close()
	require(n==243,"Sollprofil unvollständig")
	print("Tormessungen ",n)
	var extra := FileAccess.open("user://a02_rand.csv",FileAccess.WRITE)
	extra.store_line("edge;distance_m;depth_m;world_x;world_z;measured_y;surface;water;remarks;control_2cm_inward_y")
	var controls := 0
	var border: Array = plan.boundary
	for i in border.size():
		var a: Array=border[i]
		var b: Array=border[(i+1)%border.size()]
		var dx: float=b[0]-a[0]
		var dz: float=b[1]-a[1]
		var length := sqrt(dx*dx+dz*dz)
		var signum := 1.0
		if a[0]>b[0] or (a[0]==b[0] and a[1]>b[1]):
			a=b
			signum=-1.0
		var count := 0
		for k in range(ceili(length/4.)+1):
			var d := minf(k*4.,length)
			for depth in range(0,33,4):
				var x: float=a[0]+(signum*d*dx+depth*dz)/length
				var z: float=a[1]+(signum*d*dz-depth*dx)/length
				var h := ray(x,z)
				var mat := "Fels"
				if (i==24 and absf(z-1024)<=3) or (i==26 and absf(z-640)<=3) or (i==25 and absf(x-2304)<=3):mat="Schotter"
				if i<24 or i==27:mat="Küstenfels"
				var control := ""
				if h< -998:
					var near_y := ray(x+.02*dz/length,z-.02*dx/length)
					if near_y> -998:
						control="%.4f"%near_y
						controls+=1
					no_hit+=1
					count+=1
				extra.store_line("%02d;%.4f;%d;%.4f;%.4f;%s;%s;%s;%s;%s"%[i,d,depth,x+10752,z-9216,"%.4f"%h if h>-998 else "",mat if h>-998 else "","nein" if h>-998 else "","offen" if h>-998 else "kein Treffer",control])
				sample_count+=1
		if count:print("Kante ",i," ohne Treffer ",count)
	extra.close()
	print("Rand ",sample_count," ohne Treffer ",no_hit," Kontrolltreffer ",controls)
	var samples := 0
	for path in info.paths.slice(2):
		var grade := 0.0
		var crossfall := 0.0
		for i in range(1,path.xyz.size()):
			var a: Array=path.xyz[i-1]
			var b: Array=path.xyz[i]
			var start := Vector2(a[0],a[2])
			var end := Vector2(b[0],b[2])
			var across := (end-start).normalized().orthogonal()*(float(path.width)/2-.05)
			var steps := ceili(start.distance_to(end)/2)
			var prev := 0.
			for k in range(steps+1):
				var p := start.lerp(end,float(k)/steps)
				var y := ray(p.x,p.y)
				require(y>0,"Mittellinie "+str(p))
				if k:grade=maxf(grade,absf(y-prev)*steps/start.distance_to(end))
				prev=y
				for q in [p+across,p-across]:
					var side := ray(q.x,q.y)
					require(side>0,"Wegrand "+str(q))
					crossfall=maxf(crossfall,absf(y-side))
				samples+=3
		print(path.id," max. Steigung ",grade," seitliche Höhendifferenz m ",crossfall)
	print("Wegeproben ",samples)

func run() -> void:
	info=JSON.parse_string(FileAccess.get_file_as_string(base+"inhalt.json"))
	plan=JSON.parse_string(FileAccess.get_file_as_string(base+"../region.json"))
	var host := A02Host.new()
	root.add_child(host)
	host.add_child(host.world)
	site=load("res://ort_e1.gd").new()
	if not site.start(host,plan,info):
		print("Ortsprobe abgewiesen")
		quit(1)
		return
	await physics_frame
	await physics_frame
	space=site.feet.get_world_3d().direct_space_state
	print("Ortsprobe ",site.scene.get_child_count()," Start ",site.feet.position)
	if "@paar" in OS.get_cmdline_user_args():
		var pair_file := FileAccess.open("user://a02_a06.csv",FileAccess.WRITE)
		pair_file.store_line("edge;distance_m;depth_m;world_x;world_z;measured_y;surface;water;remarks;control_2cm_inward_y")
		var span := 15785.6016-9730.7778
		var missing := 0
		var n := 0
		for k in range(ceili(span/4.)+1):
			var d := minf(k*4.,span)
			var x := 9730.7778+d-10752
			for depth in range(0,33,4):
				var z := 4547.7941-depth
				var y := ray(x,z)
				var control := ""
				if y< -998:
					missing+=1
					var nearby := ray(x,z-.02)
					if nearby> -998:control="%.4f"%nearby
				var material := "Schotter" if absf(x-2304)<=3 else "Fels"
				pair_file.store_line("25;%.4f;%d;%.4f;%.4f;%s;%s;%s;%s;%s"%[d,depth,x+10752,z-9216,"%.4f"%y if y> -998 else "",material if y> -998 else "","nein" if y> -998 else "","offen" if y> -998 else "kein Treffer",control])
				n+=1
		pair_file.close()
		print("Paar A02/A06 ",n," ohne Treffer ",missing)
	elif "@wechsel" in OS.get_cmdline_user_args():
		for spec in info.cells:
			area_cells[Vector2i(spec.grid[0],spec.grid[1])]=spec.file
		site.scene.free()
		window_root=load(base+"a02_stream.tscn").instantiate()
		site.viewport.add_child(window_root)
		await physics_frame
		var path: Array=info.paths[2].xyz.slice(2,8)+info.paths[3].xyz
		await walk("Zellfenster",path)
		path.reverse()
		await walk("Zellfenster zurück",path)
		print("Laden / Entladen ",operations," aktiv ",streamed.size())
		require(operations.x-operations.y==streamed.size(),"Zellbilanz")
	elif "@profile" in OS.get_cmdline_user_args():
		profiles()
	else:
		for i in info.cells.size():inspect(site.scene.get_child(i),info.cells[i])
		print("Geometrien ",seen," Überstände Mesh ",over_mesh," Kollision ",over_shape)
		require(absf(ray(-128,56)-48)<.02 and absf(ray(-128,56,43)-40)<.02,"Kreuzung")
		require(site.read_at(Vector3(-128,40,74))!="" and site.read_at(Vector3(-128,48,74))=="","unterer Hinweis")
		require(site.read_at(Vector3(-2814,36,1018))!="" and site.read_at(Vector3(-166,48,46))!="","Übergabe und Maurer")
		var main: Array=info.paths[2].xyz
		var north: Array=info.paths[3].xyz
		var trip := main.slice(2,8)+north
		for pair in [["Steinlager–Kessel–Fallsteg",trip],["Wartung",info.paths[5].xyz],["P01–P02",main],["P11",info.paths[4].xyz],["Steg",info.paths[1].xyz],["Hof",[[-2816,36,1024],[-2814,36,1018]]]]:
			var route: Array=pair[1].duplicate()
			await walk(pair[0],route)
			route.reverse()
			await walk(pair[0]+" zurück",route)
		for g in plan.gates:
			for k in range(25):
				for lateral in range(-6,7):
					var x: float=g.xz[0]-k*g.outward[0]+absf(g.outward[1])*lateral
					var z: float=g.xz[1]-k*g.outward[1]+absf(g.outward[0])*lateral
					require(absf(ray(x,z)-g.y)<.005,"Fahrraum "+g.id+" "+str(Vector2(x,z)))
		print("Fahrraum 975 Proben")
		await unload()
	print("Ende Fehler ",errors)
	host.free()
	quit(1 if errors else 0)

func unload() -> void:
	var scene: Node3D=site.scene
	var stream: Node3D=load(base+"a02_stream.tscn").instantiate()
	site.viewport.add_child(stream)
	scene.free()
	await physics_frame
	for p in [Vector3(-162,48,56),Vector3(-350,49,56),Vector3(-2816,36,1024),Vector3(896,136,-2816),Vector3(-162,48,56)]:
		for child in stream.get_children():child.free()
		await physics_frame
		require(ray(p.x,p.z)< -998,"Restkörper "+str(p))
		var focus := Vector2(p.x+10752,p.z-9216)
		var window := Rect2(focus-Vector2(184,184),Vector2(368,368))
		for spec in info.cells:
			if window.intersects(Rect2(Vector2(spec.grid[0]*256,spec.grid[1]*256),Vector2(256,256))):
				stream.add_child(load(base+"cells/"+spec.file).instantiate())
		await physics_frame
		var y := ray(p.x,p.z)
		require(absf(y-p.y)<2,"Zellrückkehr "+str(p)+" "+str(y))
		print("Rückkehr ",p," Zellen ",stream.get_child_count()," Y ",y)
