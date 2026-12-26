extends RefCounted
# Nur aus test.tscn mit --a04-abend. Die vier neuen Lesepunkte lösen kein Ereignis aus.
var fehler = 0
func check(ok,label):
	if not ok:
		print("FEHLER ", label)
		fehler += 1

func gehen(figur, ziel):
	for j in 300:
		var delta = ziel-figur.position
		delta.y = 0
		if delta.length()<.035:
			return true
		figur.velocity = delta.limit_length(4.0/60)*60 + Vector3.DOWN*2
		figur.move_and_slide()
		if not figur.is_on_floor():return false
	return false

func lauf(test):
	var tree=test.get_tree()
	await tree.physics_frame
	await tree.physics_frame
	var ort=test.ort
	var figur=test.figur
	var space=ort.get_world_3d().direct_space_state
	check(test.abend and is_equal_approx(test.sonne.light_energy,.58) and ort.eda.position.z==764,"19 Uhr")
	var total=0
	for xz in [[-1280,768],[2816,-1792],[-3456,-1024],[256,1536]]:
		var count=0
		for x in [-8,-4,-.25,0,.25,4,8]:
			for z in [-8,-4,-.25,0,.25,4,8]:
				var start=Vector3(xz[0]+x,512,xz[1]+z)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(start,start-Vector3.UP*612)):count+=1
		total+=count
		print(xz," ",count,"/49")
	check(total==196,"Orte")
	for n in test.notizen:
		if n.typ!="Lesen":continue
		var p=Vector3(n.xz[0],36.01,n.xz[1])
		var richtung=Vector3.BACK if n.id=="a04_muehle_hinweis" else Vector3.FORWARD
		var vor=p+richtung*9
		var id="a04_%d_m%d"%[floori((p.x+33536)/256),-floori((p.z-8192)/256)]
		for runde in 2:
			var cell=ort.get_node(id)
			if runde==1:
				var path=cell.scene_file_path
				cell.free()
				await tree.physics_frame
				check(not space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p-Vector3.UP)), n.id+" entladen")
				cell=load(path).instantiate()
				ort.add_child(cell)
				await tree.physics_frame
			test.klein=runde==1
			test.a04_wetter()
			var schilder=0
			for schild in cell.find_children("*","Label3D",true,false):
				if schild.text==n.schild:schilder+=1
			check(schilder==1,n.id+" Schild")
			check(cell.layers.Leuchte.is_visible_in_tree(),n.id+" Leuchte")
			check(cell.layers.Details.visible!=test.klein,n.id+" Details")
			figur.position=vor
			check(test.a04_notiz().is_empty(),n.id+" Distanz")
			check(gehen(figur,p),n.id+" Zugang")
			check(test.a04_notiz().get("id","")==n.id,n.id+" Text")
			check(figur.test_move(figur.global_transform,-richtung*2),n.id+" Tresen")
			check(gehen(figur,vor),n.id+" Rückweg")
			print(n.id," Durchlauf ",runde+1," Fehler kumuliert ",fehler)
	var max_ueberstand=0.0
	for spec in ort.daten.cells:
		var cell=ort.get_node(spec.id)
		var low=Vector3(spec.grid[0]*256-33536,0,spec.grid[1]*256+8192)
		for mesh in cell.find_children("*","MeshInstance3D",true,false):
			var box=mesh.global_transform*mesh.get_aabb()
			max_ueberstand=[max_ueberstand,low.x-box.position.x,low.z-box.position.z,box.end.x-low.x-256,box.end.z-low.z-256].max()
	print("Meshüberstand ",max_ueberstand)
	check(max_ueberstand<.001,"Überstand")
	print("Abend Fehler ",fehler)
	tree.quit(int(fehler>0))
