extends "a06_pruefung.gd"
# Tests the original visitor with isolated fixture data. No campaign or save file.
var visits := 0
var host_e3 := A06Host.new()
var hits := 0
var snapshot := ""
var dusk := 18

func begin():
	dusk = 19 if OS.get_cmdline_user_args().has("after") else 18
	host_e3.s.merge({"coins":12345,"keys":["test"],"estate":[],"quests":[]})
	host_e3.s.hour = dusk
	host_e3.s.outdoor_detail = dusk==18
	root.add_child(host_e3)
	info = JSON.parse_string(FileAccess.get_file_as_string(BASE+"inhalt.json"))
	snapshot = JSON.stringify([host_e3.s,info])
	var plan = JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/a06/region.json"))
	# Like qa/e2/p04, use the original visitor against the local scene.
	# Visitor.start is reserved for stand_e1 in the integrated project.
	site.id = plan.id
	site.info = info
	site.low = not host_e3.s.outdoor_detail
	site.viewport = SubViewport.new()
	site.viewport.own_world_3d = true
	site.viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	host_e3.add_child(site.viewport)
	site.scene = load(BASE+"region.tscn").instantiate()
	site.viewport.add_child(site.scene)
	site.cam = Camera3D.new()
	site.cam.environment = Environment.new()
	site.cam.environment.sky = Sky.new()
	site.cam.environment.sky.sky_material = ProceduralSkyMaterial.new()
	site.viewport.add_child(site.cam)
	site.light = DirectionalLight3D.new()
	site.viewport.add_child(site.light)
	site.feet = CharacterBody3D.new()
	site.feet.floor_snap_length = .45
	site.feet.floor_max_angle = deg_to_rad(50.)
	var capsule := CollisionShape3D.new()
	capsule.shape = CapsuleShape3D.new()
	capsule.shape.radius = .32
	capsule.shape.height = 1.8
	capsule.position.y = .9
	site.feet.add_child(capsule)
	site.viewport.add_child(site.feet)
	site.switch_time(dusk)
	await physics_frame
	await physics_frame
	space = site.feet.get_world_3d().direct_space_state
	print("ORT ",dusk," h | low ",site.low," | sun ",site.light.light_energy," | ",info.cells.size()," cells")
	for cycle in 2:
		if cycle==1:
			# Remove only interior test fixtures. No project streaming code is changed.
			var files := []
			for key in ["a06_55_m6","a06_47_1","a06_47_2","a06_64_5"]:
				var old = site.scene.get_node(key)
				files.append(old.scene_file_path)
				old.free()
			await physics_frame
			await physics_frame
			if ground(-649,-1518,28.,26.)!=-999.:
				fail("stale floor")
				return
			for file in files:
				site.scene.add_child(load(file).instantiate())
			site.switch_time(dusk)
			await physics_frame
			await physics_frame
		hits=0
		for place in plan.places:
			for u in [-8.,-4.,-.25,0.,.25,4.,8.]:
				for v in [-8.,-4.,-.25,0.,.25,4.,8.]:
					if ground(place.xz[0]+u,place.xz[1]+v,512.,-100.)>-100.:hits+=1
		var lower = ground(-649,-1518,24.69,23.29)
		var upper = ground(-649,-1518,27.7,26.3)
		var hall = ground(-2688,512,24.69,23.29)
		print("Cycle ",cycle," anchors ",hits," floors ",lower," / ",upper," market ",hall)
		if hits!=147 or absf(lower-23.99)>.003 or absf(upper-27.)>.003 or absf(hall-23.99)>.003:
			fail("ground")
			return
		for key in ["a06_podest","a06_halle","a06_anzeige_frei","a06_Mühlenrain"]:
			var signs = site.scene.find_children(key,"Label3D",true,false)
			if signs.size()!=1 or not signs[0].is_visible_in_tree():
				fail("sign "+key)
				return
		if site.scene.a06_near(Vector3(-650,23.99,-1519))!="a06_laden":
			fail("lower hook")
			return
		var q := PhysicsShapeQueryParameters3D.new()
		q.exclude = [site.feet.get_rid()]
		q.shape = BoxShape3D.new()
		for check in [[-2688,26.10,512,32.,4.,6.,false],[-650,25.,-1514,1.9,1.86,.4,false],[-645,28.,-1518,.4,1.86,1.8,false],[-650,25.,-1520.4,.4,.4,.4,true],[-645,25.,-1518,.4,.4,.4,true]]:
			q.shape.size = Vector3(check[3],check[4],check[5])
			q.transform = Transform3D(Basis.IDENTITY,Vector3(check[0],check[1],check[2]))
			if (not space.intersect_shape(q,1).is_empty())!=check[6]:
				fail("clearance "+str(check))
				return
		site.reset(0)
		step=0
		route=[[-640,-1499],[-650,-1499],[-650,-1519,"a06_laden"],[-650,-1499],[-640,-1499],[-640,-1518],[-649,-1518,"a06_zimmer"],[-640,-1518],[-640,-1499]]
		await follow()
		if fatal:return
		for trip in [
			[[-2716,514],[-2716,491,"a06_drehbank"],[-2716,512],[-2688,512],[-2688,505,"a06_aushang"],[-2688,512],[-2678,512],[-2678,520,"a06_anzeigen"],[-2678,512],[-2662,512],[-2662,486,"a06_sattel"],[-2662,514]],
			[[1664,1408],[1664,1385,"a06_muehle"],[1664,1408],[1698,1408],[1698,1381,"a06_speicher"],[1698,1408]]]:
			site.feet.position=Vector3(trip[0][0],24.09,trip[0][1])
			site.feet.velocity=Vector3.ZERO
			site.last_safe=site.feet.position
			route=trip
			step=0
			await follow()
			if fatal:return
		print("clearance 5/5 | signs 4/4 | walking OK")
	if visits!=2 or snapshot!=JSON.stringify([host_e3.s,info]):
		fail("read-only")
		return
	print("A06 E3 PASS visits ",visits," fixture and module unchanged | calls ",checks)
	quit()

func follow():
	while not fatal and step<route.size():
		await physics_frame
		for n in 60:
			if fatal or step>=route.size():break
			var was = step
			walk()
			if step!=was and route[was].size()==3 and route[was][2]=="a06_zimmer":
				var e = InputEventKey.new()
				e.pressed=true
				e.keycode=KEY_E
				site.key(e)
				if not site.message.contains("kostenlos") or site.message!=site.scene.a06_read("a06_zimmer"):
					fail("free inspection")
					return
				visits+=1
				print("E ",visits," ",site.message)
				site.message=""
