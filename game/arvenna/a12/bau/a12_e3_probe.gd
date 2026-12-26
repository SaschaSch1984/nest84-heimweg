extends SceneTree

var test
var port
var foot:CharacterBody3D
var failures:=0
var origin:=Vector3(34816,0,9984)

func _initialize():
	call_deferred("run")

func check(ok:bool, info:String):
	if not ok:
		failures+=1
		print("FAIL ",info)

func ray(p:Vector3):
	var q:=PhysicsRayQueryParameters3D.create(origin+p+Vector3.UP*80,origin+p-Vector3.UP*20,1,[foot.get_rid()])
	var hit=port.get_world_3d().direct_space_state.intersect_ray(q)
	return null if hit.is_empty() else hit.position.y

func reenter(ids:Array):
	var scenes:=[]
	for id in ids:
		var cell=port.get_node(id)
		scenes.append(load(cell.scene_file_path))
		cell.free()
	await physics_frame
	for scene in scenes:
		port.add_child(scene.instantiate())
	await physics_frame
	for id in ids:
		check(port.has_node(id),id)

func key(code:Key):
	var event:=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	test._unhandled_key_input(event)

func move(from:Vector3,dir:Vector3,n:int):
	foot.position=origin+from+Vector3.UP*.045
	var wall:=false
	if from.y!=9:
		for i in n:
			foot.velocity=dir*6+Vector3.DOWN*2
			foot.move_and_slide()
			if foot.is_on_wall() or absf(foot.position.y-from.y)>.1:return true
		var error:float=foot.position.distance_to(origin+from+dir*n*.1)
		if error>.48:print("Drift ",from, " ",error," at ",foot.position-origin)
		return error>.48
	for i in n:
		var hit:=foot.move_and_collide(dir*.1)
		if hit and hit.get_normal().y<.81:
			wall=true
			break
		foot.move_and_collide(Vector3.DOWN*.06)
		check(absf(foot.position.y-from.y)<.1,"height")
	return wall

func run():
	test=load("res://arvenna/a12/bau/test.tscn").instantiate()
	root.add_child(test)
	test.set_physics_process(false)
	port=test.port
	port.position=origin
	foot=test.body
	foot.collision_layer=0
	foot.get_child(0).shape.radius=.33
	await physics_frame
	await physics_frame
	key(KEY_T)
	check(test.dusk and is_equal_approx(test.sun.light_energy,.55),"dusk")
	check(port.get_node("a12_143_45/a12_mara").position.x==26,"Mara")
	print("Dusk 19:00, local test")
	var count:=0
	for place in port.data.places:
		for a in [-8,-4,-.25,0,.25,4,8]:
			for b in [-8,-4,-.25,0,.25,4,8]:
				if ray(Vector3(place.xz[0]+a,0,place.xz[1]+b))!=null:count+=1
	print("Place rays ",count)
	check(count==196,"anchors")
	for gate in ["P09","P17"]:
		var west:bool=gate=="P09"
		var p:=Vector3(-4167.7031,26,1024) if west else Vector3(512,15,-5521.0083)
		var d:=Vector3.RIGHT if west else Vector3.BACK
		var side:=Vector3.BACK if west else Vector3.RIGHT
		await reenter(["a12_119_42","a12_119_43"] if west else ["a12_137_17","a12_138_17"])
		var good:=0
		for depth in range(0,33,4):
			for lateral in range(-16,17,4):
				var y=ray(p+d*depth+side*lateral)
				if y!=null and abs(y-p.y)<.002:good+=1
		print(gate," post reload ",good,"/81")
		check(good==81,gate)
		for offset in [-2.6,0,2.6]:
			check(not move(p+d+side*offset,d,230),gate+" in")
			check(not move(p+d*24+side*offset,-d,230),gate+" out")
	await reenter(["a12_130_61","a12_131_61","a12_135_52","a12_134_30","a12_143_45"])
	port.a12_hour(19)
	check(move(Vector3(-1280,9,5776),Vector3.BACK,90),"blocked")
	var stop:=foot.position-origin
	print("Ruin stop ",stop)
	check(abs(stop.z-5778.17)<.01,"stop")
	check(not port.a12_check(stop,false).is_empty(),"ruin hint")
	for pt in [Vector3(-128,6,3456),Vector3(1807,1,1664),Vector3(-492,11,-2057)]:
		var n:=150 if pt.y==6 else (100 if pt.y==1 else 30)
		check(not move(pt,Vector3.FORWARD,n),"entry "+str(pt))
		var pos:=foot.position-origin
		check(port.a12_check(pos,false)!="","interaction "+str(pos))
		print("Access ",pos)
		if pt.y==1:
			port.position=Vector3.ZERO
			foot.position=pos
			key(KEY_E)
			check(test.sheet.visible and not test.sheet.copy and test.message.contains("Sockel"),"sheet 1")
			key(KEY_E)
			check(test.sheet.copy and test.message.contains("Laternen"),"sheet 2")
			port.position=origin
			await physics_frame
		check(not move(pos,Vector3.BACK,n),"return")
	for sign_dir in [-1,1]:
		foot.position=origin+Vector3(1807,1.045,1664 if sign_dir==-1 else 1654)
		foot.velocity=Vector3.ZERO
		for step in 150:
			foot.velocity=Vector3(0,0.0 if foot.is_on_floor() else foot.velocity.y-22.0/60.0,sign_dir*4)
			foot.move_and_slide()
			check(abs(foot.position.y-1)<.15 and not foot.is_on_wall(),"harbour physics")
		print("4 m/s quay ",foot.position-origin)
		check(abs(foot.position.z-origin.z-(1654 if sign_dir==-1 else 1664))<.25,"quay destination")
	print("E3 failures ",failures)
	quit(int(failures>0))
