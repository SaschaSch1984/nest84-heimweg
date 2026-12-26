extends SceneTree
# Isolated terrain and one A05 scene. No HUD, save, campaign driver, GPU or loader benchmark.
const Gate=preload("res://ost/osttor.gd")
const Rig=preload("res://wege_e2/probewagen.gd")
var failures=0
var land:Node3D
var place:Node3D
func _initialize():call_deferred("run")
func check(condition:bool,note:String):
	if not condition:
		if failures<8:printerr("FAIL ",note)
		failures+=1
func ray(a,b):
	return place.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b))
func load_cell():
	var scene=load(Gate.EAST_SCENE)
	var probe=scene.instantiate()
	var original=probe.parts.duplicate(true)
	var count=probe.parts.size()
	var outside=load("res://arvenna/a05/bau/cells/a05_e2_0_m5.tscn").instantiate()
	check(not Gate.unlock(outside),"North remains sealed")
	outside.free()
	var changed=scene.instantiate()
	changed.parts=changed.parts.duplicate(true)
	changed.parts[0][2]+=1
	check(not Gate.unlock(changed),"Do not touch shifted blockade")
	changed.free()
	check(Gate.unlock(probe),"Recognise intact east gate")
	check(probe.parts.size()==count-1 and probe.parts==original.slice(1),"Only stop removed")
	check(not Gate.unlock(probe),"Fail closed on duplicate request")
	place.add_child(probe)
	check(not Gate.unlock(probe),"Deny live scene mutation")
	var fresh=scene.instantiate()
	check(fresh.parts==original,"PackedScene is unchanged")
	fresh.free()

func sample():
	var file=FileAccess.open(get_script().resource_path.get_base_dir()+"/../../e2/ausgang/Ostprofil.csv",FileAccess.READ)
	file.get_csv_line(";")
	var max_terrain:=0.
	var max_shape:=0.
	var max_formula:=0.
	var samples:=0
	var missing:=0
	while file.get_position()<file.get_length():
		var row=file.get_csv_line(";")
		if row.size()!=7:continue
		var x=row[0].to_float()
		for i in 3:
			var z:float=[-147.,-150.,-144.][i]
			var y=row[3+i].to_float()
			max_terrain=maxf(max_terrain,absf(land.height_at(Vector2(x,z))-y))
			max_formula=maxf(max_formula,absf(Gate.height(x,z)-y))
			var hit=ray(Vector3(x,y+.4,z),Vector3(x,y-.4,z))
			if hit.is_empty():
				missing+=1
			else:
				max_shape=maxf(max_shape,absf(hit.position.y-y))
			samples+=1
	file.close()
	print("PROFILE n=",samples," expected_formula_err_m=",max_formula," terrain_err_m=",max_terrain," shape_err_m=",max_shape," no_exact_ray=",missing)
	check(samples==591 and missing==0 and max_formula<.000006 and max_terrain<.00065 and max_shape<.0001,"Road profile")
	var ob=0
	for r in land.obstacles:
		if r.grow(.35).intersects(Rect2(828,-150,196,6)):ob+=1
	var trees=0
	for cell in land._tree_cells.values():
		for entry in cell:
			var pt:Vector3=entry[1].origin
			if pt.x>=828. and pt.x<=1024. and absf(pt.z+147.)<6.:trees+=1
	print("CLEAR road_blockers=",ob," trees_in_12m=",trees)
	check(ob==0 and trees==0,"Passable width and verge")
	var hits=0
	for k in range(-10,11):
		var z=-147.+.25*k
		for i in range(-4,5):
			var x=1024.+i*.25
			var y=Gate.height(x,z)
			var r=ray(Vector3(x,y+.5,z),Vector3(x,y-.5,z))
			if not r.is_empty():hits+=1
		var stop=ray(Vector3(1050,8.86,z),Vector3(1061,8.86,z))
		check(stop.is_empty(),"No blockade "+str(z))
	print("SEAM contact_rays=",hits,"/189")
	check(hits==189,"Shared floor")

# The box has 7 cm clearance when the four wheel contacts set the height.
# Dragging its flat underside as if it were the tires catches a 1 cm paving lip at X1045.
func wheel_step(rig,dir):
	var target=rig.position+Vector3.RIGHT*dir*.1
	var highest=-INF
	for x in [-.758,.758]:
		for z in [-.824,.824]:
			var p=target+Vector3(x,0,z)
			var hit=ray(p+Vector3.UP*.3,p-Vector3.UP*.3)
			if hit.is_empty() or hit.normal.y<.85:return false
			highest=maxf(highest,hit.position.y)
	target.y=highest
	var contact=rig.move_and_collide(target-rig.position)
	if contact:return false
	return true

func drive(back:bool,cart:bool):
	var z=-147.
	var dir=-1. if back else 1.
	var x=1063. if back else 832.
	var y=8. if back else Gate.height(x,z)
	var rig=Rig.new()
	place.add_child(rig)
	rig.setup(cart)
	rig.floor_snap_length=.21
	rig.orient(Vector2(dir,0))
	rig.position=Vector3(x,y+.035,z)
	await physics_frame
	var freefall=0
	var steps=0
	var after_wall=false
	var peak=0.
	var last=rig.position.x
	for i in 3600:
		await physics_frame
		if cart:
			if not wheel_step(rig,dir):break
		else:
			rig.velocity=Vector3(6.*dir,-3.,0)
			rig.move_and_slide()
			if not rig.is_on_floor():freefall+=1
		if (rig.position.x-last)*dir<.006:break
		if (rig.position.x-1056.)*dir>1.:after_wall=true
		peak=maxf(peak,absf(rig.position.y-y))
		last=rig.position.x
		y=rig.position.y
		steps+=1
		if absf(x-last)>=231.:break
	print("TRIP back=",back," wagon=",cart," steps=",steps," freefall=",freefall," max_frame_dy=",peak," end=",rig.position)
	check(after_wall and absf(x-last)>=231. and peak<.15 and freefall<=1,"Physical traversal")
	rig.free()
func run():
	if Engine.physics_ticks_per_second!=60:quit(3);return
	place=Node3D.new()
	root.add_child(place)
	land=load("res://land.gd").new()
	place.add_child(land)
	land.set_process(false)
	Gate.install(land)
	Gate.install(land)
	load_cell()
	await physics_frame
	await physics_frame
	sample()
	for cart in [false,true]:
		for back in [false,true]:await drive(back,cart)
	print("WINDPASS failures=",failures)
	quit(0 if failures==0 else 1)
