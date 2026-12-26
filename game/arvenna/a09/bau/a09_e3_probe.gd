extends Node

var host
var pawn: CharacterBody3D
var failed := 0
var report: FileAccess
var query := PhysicsRayQueryParameters3D.new()

func check(label: String, ok: bool, measurement: String):
	report.store_csv_line(PackedStringArray([label,measurement,"ok" if ok else "FEHLER"]),";")
	if not ok:
		failed += 1
		print("FAIL ",label," ",measurement)

func y_at(x: float,z: float,from_y := 512.0) -> float:
	query.from = Vector3(x,from_y,z)
	query.to = Vector3(x,-100,z)
	var hit := pawn.get_world_3d().direct_space_state.intersect_ray(query)
	return INF if hit.is_empty() else hit.position.y

func walk(id: String, a: Vector3, b: Vector3, blocked := false):
	pawn.global_position = a+Vector3.UP*.035
	pawn.velocity = Vector3.ZERO
	var dir := (b-a).normalized()
	var grounded := true
	for k in range(roundi(a.distance_to(b)*15)):
		host.a09_move(dir*(2.0/3.0),1.0/60.0)
		if k>3 and not pawn.is_on_floor(): grounded = false
	var dest := pawn.global_position
	var success := dest.distance_to(b)<.16
	if blocked: success = absf(dest.z+1567.04)<.1
	check(id,success and grounded,str(dest))

func market(tag: String):
	var point := Vector2(-3583.75,-1536)
	for delta in [Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		var p: Vector2 = point + delta*.01
		var y := y_at(p.x,p.y)
		check(tag+"_Boden_"+str(delta),absf(y-8)<.002,"%.5f"%y)
	for side in [-1,1]:
		walk(tag+"_Naht_"+str(side),Vector3(point.x,8,point.y+side*4.5),Vector3(point.x,8,point.y-side*4.5))
	var start := Vector3(-3554,8,-1535)
	var end := Vector3(-3554,8,-1566)
	for dx in [-1.5,0.0,1.5]:
		var off: Vector3 = Vector3.RIGHT*dx
		walk(tag+"_ein_"+str(dx),start+off,end+off)
		if dx==0:check(tag+"_Text",host.a09_action()==host.cell.a09_data.hooks[3].text,host.a09_action())
		walk(tag+"_aus_"+str(dx),end+off,start+off)
	walk(tag+"_Tresen",end,Vector3(-3554,8,-1569),true)
	for x in [-3557,-3551]:
		var h := y_at(x,-1560.2)
		check(tag+"_Wand_"+str(x),absf(h-14)<.002,str(h))
	check(tag+"_Durchgang",absf(y_at(-3554,-1560.2,11)-8)<.002 and absf(y_at(-3554,-1560.2)-14)<.002,"8 / 14")

func a09_start(scene):
	host = scene
	pawn = host.player
	query.exclude = [pawn.get_rid()]
	report = FileAccess.open("user://a09_e3.csv",FileAccess.WRITE)
	report.store_line("Probe;Messwert;Ergebnis")
	await get_tree().physics_frame
	await get_tree().physics_frame
	market("Tag")
	var region: Node = host.get_node("a09_region")
	var n := region.get_child_count()
	for id in ["a09_27_29","a09_27_30"]:
		var current := region.get_node(id)
		var packed := load(current.scene_file_path)
		var z := -1566.0 if id=="a09_27_29" else -1530.0
		current.free()
		await get_tree().physics_frame
		check("ab_"+id,is_inf(y_at(-3554,z)),str(region.get_child_count()))
		region.add_child(packed.instantiate())
		await get_tree().physics_frame
		await get_tree().physics_frame
		check("an_"+id,region.get_child_count()==n and absf(y_at(-3554,z)-8)<.002,str(region.get_child_count()))
	host.a09_dusk()
	check("Dämmerung",host.dusk and absf(host.sun.light_energy-.48)<.001,str(host.sun.light_energy))
	market("Abend")
	for h in host.cell.a09_data.hooks:
		if not h.has("y"): continue
		var p := Vector3(h.xz[0],h.y,h.xz[1])
		var v := Vector3.FORWARD if h.id=="a09_spanten" else Vector3.BACK
		walk(h.id,p+v*2,p)
		check(h.id+"_Kontakt",host.a09_action()==h.text,host.a09_action())
	for x in [-8832,-2944]:
		var y := 8 if x==-8832 else 14
		var id := "P14" if y==8 else "P20"
		var a := Vector3(x,y,-4713.0083)
		var b := Vector3(x,y,-4752.4083)
		walk(id+"_hin",a,b)
		walk(id+"_rueck",b,a)
	report.close()
	print("a09 E3 Fehler ",failed)
	get_tree().quit(failed)

