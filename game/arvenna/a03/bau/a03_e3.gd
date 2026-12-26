extends "a03_e2.gd"
# Dieselbe Testszene und dieselben Zellwechsel wie bei der Streckenprobe.
var csv:FileAccess

func taste(k):
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	szene._input(e)

func ortsraster(p:Vector2):
	var anzahl:=0
	for x in [-8.,-4.,-.25,0.,.25,4.,8.]:
		for z in [-8.,-4.,-.25,0.,.25,4.,8.]:
			var v:=p+Vector2(x,z)
			var hit:=boden(v)
			if not hit.is_empty() and hit.normal.y>0:anzahl+=1
			csv.store_line("a03_anker;%.3f;%.3f;%s"%[v.x,v.y,"" if hit.is_empty() else "%.4f"%hit.position.y])
	pruefe(anzahl==49,["Ortsraster",p,anzahl])
	print(p," Treffer ",anzahl,"/49")

func schau(k:Vector2i,mit_schild:bool):
	var zelle=live[k]
	var teile=zelle.get_node("a03_Handwerk").find_children("*","MultiMeshInstance3D",false,false)
	var summe:=0
	var leuchtet:=false
	for teil in teile:
		summe+=teil.multimesh.instance_count
		if teil.multimesh.mesh.material.emission_enabled:leuchtet=true
	pruefe(summe>0,[k,"Materialgruppen"])
	if mit_schild:
		var pfahl=zelle.get_node("a03_Wegweiser")
		var hit:=boden(Vector2(pfahl.position.x,pfahl.position.z))
		pruefe(not hit.is_empty() and hit.collider==pfahl and not pfahl.get_node("a03_Schrift").text.is_empty(),[k,"Wegweiser"])
	print(k," Bauteile ",summe," Emission ",leuchtet," Wegweiser ",mit_schild)

func besuch(wegpunkte:Array,id:String,wort:String):
	var vor:=fail
	await gehen(wegpunkte)
	if id=="a03_signal":
		schau(Vector2i(95,-46),true)
	else:
		for x in [84,85]:
			for z in [-36,-37]:schau(Vector2i(x,z),z==-36)
	pruefe(szene.ort.a03_punkt(gast.position)==id,"Punkt "+id)
	taste(KEY_E)
	pruefe(wort in szene.brief,"Text "+id)
	if id=="a03_signal":
		pruefe(ort.a03_abholen(gast.position,12).is_empty() and not "gesperrt" in szene.brief,"Post am Signal")
	else:
		pruefe(ort.a03_beobachten(gast.position).is_empty(),"Signal am Pult")
	var stop:Vector3=gast.position
	for i in 20:
		gast.velocity=Vector3(0,-1,-4)
		gast.move_and_slide()
	pruefe(gast.position.z>stop.z-.3 if id=="a03_pult" else gast.position.z>stop.z-1.1,"Tischkontakt")
	print(id," Abend ",szene.abend," Zugang und E ",fail==vor," Kontakt ",gast.position)
	wegpunkte.reverse()
	await gehen(wegpunkte)
	taste(KEY_E)
	pruefe(szene.brief.is_empty(),"Fernzugriff")

func start():
	basis=get_script().resource_path.get_base_dir()
	info=JSON.parse_string(FileAccess.get_file_as_string(basis.path_join("inhalt.json")))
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
	schau(Vector2i(73,-28),true)
	csv=FileAccess.open("user://a03_anker.csv",FileAccess.WRITE)
	csv.store_line("typ;local_x;local_z;measured_y")
	for ortspunkt in [Vector2(0,-256),Vector2(2688,-2688),Vector2(-2944,1920)]:ortsraster(ortspunkt)
	csv.close()
	for pass_nr in 2:
		if pass_nr==1:
			taste(KEY_B)
			taste(KEY_L)
			pruefe(szene.abend and is_equal_approx(szene.get_node("a03_Sonne").light_energy,.38),"Dämmerung")
		await besuch([Vector2(0,-239),Vector2(0,-256),Vector2(-6,-260)],"a03_pult","gesperrt")
		pruefe(boden(Vector2(2688,-2697)).is_empty(),"Nordwacht nach Entladen")
		await besuch([Vector2(2651,-2688),Vector2(2688,-2688),Vector2(2688,-2697)],"a03_signal","Messing")
		pruefe(boden(Vector2(-6,-260)).is_empty(),"Pult nach Entladen")
	print("A03 getrennte Ziele Fehler ",fail)
	quit(1 if fail else 0)
