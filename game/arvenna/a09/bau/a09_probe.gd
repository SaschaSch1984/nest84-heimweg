extends Node

var cell_root: Node3D
var player: CharacterBody3D
var direct: PhysicsDirectSpaceState3D
var errors := 0
var base := "res://arvenna/a09/bau/"
var route: Dictionary
var steps := 0
var changes := 0
var query := PhysicsRayQueryParameters3D.new()

func a09_floor(p: Vector2, start := 100.0) -> float:
	query.from = Vector3(p.x,start,p.y)
	query.to = Vector3(p.x,-20,p.y)
	var hit := direct.intersect_ray(query)
	return INF if hit.is_empty() else hit.position.y

func a09_require(ok: bool, label: String):
	if not ok:
		errors+=1
		if errors<24: print("FAIL ",label)

func a09_grid(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/256)+41,floori(p.z/256)+36)

func a09_start(owner_node):
	cell_root = owner_node.get_node("a09_region")
	player = owner_node.player
	owner_node.set_physics_process(false)
	query.exclude = [player.get_rid()]
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base+"inhalt.json"))
	route = data.routes_e2
	await get_tree().physics_frame
	await get_tree().physics_frame
	direct = player.get_world_3d().direct_space_state
	a09_require(cell_root.get_child_count()==data.cells.size(),"cell count")
	var used := {}
	for spec in data.cells:
		var node := cell_root.get_node(spec.file.get_basename())
		a09_require(not used.has(spec.grid) and node!=null,"grid "+str(spec.grid))
		used[spec.grid] = true
	var door := Vector2(-879,2060)
	var floor_y := a09_floor(door,6.0)
	var roof_y := a09_floor(door)
	print("Caldris Boden / Dach ",floor_y," / ",roof_y)
	a09_require(absf(floor_y-4)<.02 and absf(roof_y-11.57)<.03,"Caldris")
	a09_profiles()
	for gate in plan_gates():
		var v := Vector2(gate.xz[0],gate.xz[1])
		var n := Vector2(gate.outward[0],gate.outward[1])
		for depth in range(33):
			for side in range(-12,13):
				var p := v-n*depth+Vector2(-n.y,n.x)*side*.5
				a09_require(absf(a09_floor(p)-float(gate.y))<.01,"Freiraum "+str(p))
	var post_y := a09_floor(Vector2(392,136))
	a09_require(absf(post_y-8)<.02 and absf(a09_floor(Vector2(392,137))-9)<.02,"Posttisch")
	a09_walk([[384,128],[392,136]])
	a09_require(not owner_node.a09_action().is_empty(),"Postinteraktion")
	if "a09_short" in OS.get_cmdline_user_args():
		print("Kurzprobe Fehler ",errors)
		get_tree().quit(errors)
		return
	for id in route:
		var path: Array = route[id].duplicate(true)
		if id=="a09_road_01":path.reverse()
		for back in [false,true]:
			var before := steps
			var previous := changes
			a09_walk(path)
			print(id," reverse=",back," Schritte ",steps-before," Wechsel ",changes-previous," Ende ",player.global_position)
			path.reverse()
	for key in ["a09_6_17","a09_6_18","a09_6_17"]:
		var piece := cell_root.get_node(key)
		var scene := load(piece.scene_file_path)
		var p := Vector2(-8832,-4700 if key.ends_with("17") else -4590)
		if key.ends_with("18"): p.x = -8806.18
		piece.free()
		await get_tree().physics_frame
		a09_require(is_inf(a09_floor(p)),"unload "+key)
		cell_root.add_child(scene.instantiate())
		await get_tree().physics_frame
		await get_tree().physics_frame
		a09_require(absf(a09_floor(p)-8)<.02 and cell_root.get_child_count()==data.cells.size(),"reload "+key)
	print("a09 E2 ",steps," Schritte, ",changes," Wechsel, ",errors," Fehler")
	get_tree().quit(mini(errors,255))

func plan_gates() -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string(base+"../region.json")).gates

func a09_walk(path: Array):
	var first := Vector2(path[0][0],path[0][1])
	var next := Vector2(path[1][0],path[1][1])
	var pos := first.move_toward(next,0.65)
	var y := a09_floor(pos)
	if is_inf(y):
		a09_require(false,"start "+str(pos))
		return
	player.global_position = Vector3(pos.x,y+.025,pos.y)
	player.velocity = Vector3.ZERO
	var grid := a09_grid(player.global_position)
	for n in range(1,path.size()):
		var dest := Vector2(path[n][0],path[n][1])
		if n==path.size()-1:dest = dest.move_toward(pos,.65)
		var limit := ceili(pos.distance_to(dest)*6)+100
		for k in range(limit):
			var delta := dest-pos
			if delta.length()<.20:break
			var v := delta.normalized()*20.0
			player.velocity = Vector3(v.x,-1.0,v.y)
			player.move_and_slide()
			steps+=1
			var actual := player.global_position
			pos = Vector2(actual.x,actual.z)
			if a09_grid(actual)!=grid:
				grid=a09_grid(actual)
				changes+=1
			if actual.y<-.5 or (not player.is_on_floor() and k>3 and is_inf(a09_floor(pos))):
				a09_require(false,"void "+str(actual))
				return
		if pos.distance_to(dest)>.3:
			a09_require(false,"stuck "+str(player.global_position)+" -> "+str(dest))
			return

func a09_profiles():
	var source: Array = JSON.parse_string(FileAccess.get_file_as_string(base+"a09_soll.json"))
	var out := FileAccess.open("user://Profile.csv",FileAccess.WRITE)
	var misses := 0
	out.store_csv_line(PackedStringArray(source[0]),";")
	for row in source.slice(1):
		var p := Vector2(float(row[6]),float(row[7]))
		var h := a09_floor(p)
		if is_inf(h):
			misses+=1
			row[13]="kein Treffer an Außenkante"
		else:
			row[10]="%.5f"%h
			row[11]="Erdweg" if absf(float(row[3]))<=3 else "Gras"
			row[12]="nein"
			row[13]="Nachbar offen"
			a09_require(absf(h-float(row[8]))<.01,"Höhe "+str(row))
		out.store_csv_line(PackedStringArray(row),";")
	out.close()
	print("Profile ",source.size()-1," leer ",misses)
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base+"../region.json"))
	var edges: Array = plan.boundary
	out=FileAccess.open("user://a09_rand.csv",FileAccess.WRITE)
	out.store_line("segment;distance_m;depth_m;world_x;world_z;measured_y;surface;water;remarks")
	var count := 0
	misses=0
	for i in range(edges.size()):
		var a := Vector2(edges[i][0],edges[i][1])
		var b := Vector2(edges[(i+1)%edges.size()][0],edges[(i+1)%edges.size()][1])
		var inward := Vector2(b.y-a.y,a.x-b.x).normalized()
		if a.x>b.x or (a.x==b.x and a.y>b.y):
			var temp := a
			a=b
			b=temp
		var left: Array = edges[i]
		var right: Array = edges[(i+1)%edges.size()]
		var dx := float(right[0])-float(left[0])
		var dz := float(right[1])-float(left[1])
		var length := sqrt(dx*dx+dz*dz)
		var sign_dir := 1.0 if dx>0 or (dx==0 and dz>0) else -1.0
		if sign_dir<0: left=right
		for j in range(ceili(length/4)+1):
			var dist := minf(j*4,length)
			for depth in range(0,33,4):
				var px := float(left[0])+(sign_dir*dx*dist+dz*depth)/length
				var pz := float(left[1])+(sign_dir*dz*dist-dx*depth)/length
				var p := Vector2(px,pz)
				var h := a09_floor(p)
				var surf := "Gras"
				if is_inf(h):
					misses+=1
					surf=""
				elif (p.y < -4719 and minf(absf(p.x+8832),absf(p.x+2944))<=3) or (p.x>4638 and absf(p.y-128)<=3):surf="Erdweg"
				var shared := i==49 or i==50
				if not shared and not is_inf(h):
					for id in ["a09_road_03","a09_road_04","a09_road_05"]:
						var end: Array = route[id][-1]
						var prev: Array = route[id][-2]
						if Geometry2D.get_closest_point_to_segment(p,Vector2(end[0],end[1]),Vector2(prev[0],prev[1])).distance_to(p)<=3:surf="Erdweg"
				out.store_line("%d;%.4f;%d;%.4f;%.4f;%s;%s;%s;%s"%[i,dist,depth,px+10496.0,pz+9216.0,"" if is_inf(h) else "%.5f"%h,surf,"nein" if shared else ("Uferbecken Y0" if i in [8,20,28,29] and depth<=16 and is_inf(h) else "Küste Y0 außen"),"offen" if shared else "Ufer"])
				count+=1
	out.close()
	print("Rand ",count," leer ",misses)

