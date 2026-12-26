extends SceneTree
# Eigenständiger A02-Nachtest im Weltkoordinatensystem der Ortsprüfung von 01.
const ORIGIN := Vector3(10752,0,-9216)
const CELLS := "res://arvenna/a02/bau/cells/"
var bad := 0
var rows := 0
var report: FileAccess
var stage: Node3D
var hour := 10

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, msg: String) -> void:
	if not ok:
		bad+=1
		printerr(msg)

func ray(p: Vector3, q: Vector3) -> Dictionary:
	return root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ORIGIN+p,ORIGIN+q))

func probe(label: String, start: Vector3, direction: Vector3, crossing := false) -> void:
	var pawn := CharacterBody3D.new()
	pawn.collision_layer=0
	var hit := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.height=1.8
	shape.radius=.33
	hit.shape=shape
	hit.position.y=.9
	pawn.add_child(hit)
	pawn.position=ORIGIN+start
	root.add_child(pawn)
	var grounded := false
	var lost := false
	var wall := false
	var min_y := start.y
	var vy := 0.
	for k in (135 if crossing else 160):
		await physics_frame
		pawn.velocity=direction.normalized()*4
		pawn.velocity.y=0. if pawn.is_on_floor() else vy-22./60.
		pawn.move_and_slide()
		vy=pawn.velocity.y
		min_y=minf(min_y,pawn.position.y)
		if grounded and not pawn.is_on_floor():lost=true
		grounded=grounded or pawn.is_on_floor()
		wall=wall or pawn.is_on_wall()
	var end := pawn.position-ORIGIN
	var safe := grounded and not lost and pawn.is_on_floor() and min_y>(floorf(start.y) if crossing else 48.)-.2
	if crossing:
		safe=safe and not wall and (end-start).dot(direction)>8.8 and absf(end.y-floorf(start.y))<(.2 if label=="Zellwechsel" else .04)
	else:
		safe=safe and wall
		if direction.z>0:safe=safe and end.z<0
		elif direction.z<0:safe=safe and end.z>256
		else:safe=safe and absf(end.x+128)>30
	verify(safe,label+" "+str(end)+" lost="+str(lost)+" wall="+str(wall))
	report.store_csv_line(PackedStringArray([str(hour),label,str(start),str(direction.normalized()),str(min_y),str(end),str(lost),str(wall),str(safe)]),";")
	rows+=1
	pawn.free()

func run() -> void:
	report=FileAccess.open("user://a02_randtest.csv",FileAccess.WRITE)
	report.store_line("hour;case;start_xyz;dir;min_y;end_xyz;lost_ground;wall;pass")
	for h in [10,19]:
		hour=h
		stage=Node3D.new()
		stage.position=ORIGIN
		root.add_child(stage)
		for file in ["a02_41_m37","a02_kessel","a02_41_m35","a02_40_m36","a02_42_m36"]:
			stage.add_child(load(CELLS+file+".tscn").instantiate())
		var basin=stage.get_child(1)
		basin.name="a02_child"
		var visit=load("res://ort_e1.gd").new()
		visit.id="a02"
		visit.scene=stage
		visit.low=h==19
		visit.cam=Camera3D.new()
		visit.cam.environment=Environment.new()
		visit.cam.environment.sky=Sky.new()
		visit.cam.environment.sky.sky_material=ProceduralSkyMaterial.new()
		visit.light=DirectionalLight3D.new()
		stage.add_child(visit.cam)
		stage.add_child(visit.light)
		visit.switch_time(h)
		verify(is_equal_approx(visit.light.light_energy,.17 if h==19 else .395),"Lichtwechsel")
		verify(basin.transform==Transform3D.IDENTITY and basin.get_node("a02_hof").position==Vector3(-128,0,0),"Versatz")
		await physics_frame
		await physics_frame
		for z in range(1,11):
			verify(ray(Vector3(-128,120,z),Vector3(-128,-5,z)).is_empty(),"Wasserfall verdeckt")
		for side in [-1,1]:
			var edge := 0. if side==1 else 256.
			var z: float = edge-side*5
			for x in [-30,-29,-8,0,8,29,30]:
				var y := 48.65 if side==1 and x==0 else float(ray(Vector3(-128+x,80,z),Vector3(-128+x,0,z)).position.y)+.09
				await probe("frontal",Vector3(-128+x,y,z),Vector3(0,0,side))
			for s in [-1,1]:
				for x in [5,34]:
					var y: float=ray(Vector3(-128+x*s,80,z),Vector3(-128+x*s,0,z)).position.y
					await probe("diagonal",Vector3(-128+x*s,y+.09,z),Vector3(-s,0,side))
				await probe("seitlich",Vector3(-128+35*s,48.09,edge+side*4),Vector3(-s,0,0))
		for s in [-1,1]:
			for seam in [-256.,0.]:
				var x: float=seam-4.5*s
				var y: float=ray(Vector3(x,80,56),Vector3(x,0,56)).position.y
				await probe("Zellwechsel",Vector3(x,y+.05,56),Vector3(s,0,0),true)
			await probe("Deck",Vector3(-128-4.5*s,48.05,56),Vector3(s,0,0),true)
			await probe("Steg",Vector3(-128,40.05,56-4.5*s),Vector3(0,0,s),true)
		basin.free()
		await physics_frame
		await probe("Nord allein",Vector3(-128,48.65,-5),Vector3.BACK)
		await probe("Süd allein",Vector3(-128,48.09,261),Vector3.FORWARD)
		stage.free()
		await physics_frame
		for z in [-.3,56.,256.3]:
			verify(ray(Vector3(-128,100,z),Vector3(-128,0,z)).is_empty(),"Restkörper")
	report.close()
	print("A02 P0 Läufe ",rows," Fehler ",bad)
	quit(1 if bad else 0)
