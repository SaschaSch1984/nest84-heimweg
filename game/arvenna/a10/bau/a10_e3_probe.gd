extends SceneTree

var scene
var region
var pilot: CharacterBody3D
var space: PhysicsDirectSpaceState3D
var fail := 0
var folder: String
var proof
var raycast := PhysicsRayQueryParameters3D.new()

func _initialize():
	call_deferred("run")

func test(ok,tag):
	if not ok:
		if fail<15: printerr("FEHLER ",tag)
		fail+=1

func ray(a,b):
	raycast.from=a
	raycast.to=b
	return space.intersect_ray(raycast)

func floor_hit(v):
	return ray(Vector3(v.x,65,v.z),Vector3(v.x,0,v.z))

func begin_at(p):
	var hit = floor_hit(p)
	test(not hit.is_empty(),p)
	if hit: pilot.position=hit.position+Vector3.UP*0.025
	pilot.velocity=Vector3.ZERO

func step(dir):
	pilot.velocity=dir*4.0+Vector3.DOWN*(0.45 if pilot.is_on_floor() else -pilot.velocity.y+22.0/60.0)
	pilot.move_and_slide()

func samples():
	var count=0
	for site in proof.places:
		for dx in [-8.,-4.,-.25,0.,.25,4.,8.]:
			for dz in [-8.,-4.,-.25,0.,.25,4.,8.]:
				var pos=Vector3(site.xz[0]+dx,0,site.xz[1]+dz)
				if floor_hit(pos):count+=1
	test(count==196,count)
	print("Ortsraster ",count,"/196")

func perimeter():
	var stopped=0
	var nodes={}
	for line in proof.a10_ufer:
		var a=Vector3(line.points[0][0],20.94,line.points[0][1])
		var b=Vector3(line.points[1][0],20.94,line.points[1][1])
		var m=a.lerp(b,0.5)
		var n=(a-b).normalized().cross(Vector3.UP)
		for p in [a,b]:
			nodes[p]=nodes.get(p,0)+1
		for side in [-1,1]:
			var hit=ray(m+n*side,m-n*side)
			if hit and hit.collider.name=="a10_ufersperre":stopped+=1
			else:test(false,line.id)
	test(nodes.size()==42,"Knoten")
	for n in nodes: test(nodes[n]==2,n)
	print("Ufer ",nodes.size()," Knoten, ",stopped,"/84 Strahlen von beiden Seiten")

func bank_capsules():
	var stopped=0
	for line in proof.a10_ufer:
		var a=Vector3(line.points[0][0],20.94,line.points[0][1])
		var b=Vector3(line.points[1][0],20.94,line.points[1][1])
		var m=a.lerp(b,0.5)
		var n=(a-b).normalized().cross(Vector3.UP)
		if floor_hit(m+n).position.y<floor_hit(m-n).position.y: n=-n
		begin_at(m+n*1.4)
		await physics_frame
		var stop=false
		for i in 30:
			step(-n)
			for k in pilot.get_slide_collision_count():
				if pilot.get_slide_collision(k).get_collider().name=="a10_ufersperre":stop=true
		if stop and (pilot.position-m).dot(n)>0.28: stopped+=1
		else: test(false,line.id)
	print("Kapsel an Abschnittsmitten ",stopped,"/42")

func approach(x,skew):
	begin_at(Vector3(x,0,2298))
	var touched=false
	for i in 700:
		if i%60==0:await physics_frame
		step(Vector3(skew if pilot.position.z>2329 else 0.,0,1).normalized())
		for k in pilot.get_slide_collision_count():
			if pilot.get_slide_collision(k).get_collider().name=="a10_ufersperre":
				touched=true
		if touched:break
	var stop=pilot.position
	test(touched and stop.y>20.3 and stop.z>2330 and stop.z<2352 and pilot.is_on_floor(),stop)
	for i in 870:
		if i%60==0:await physics_frame
		step(Vector3.FORWARD)
		if pilot.position.z<2298:break
	test(pilot.position.z<2298 and pilot.is_on_floor(),pilot.position)
	print("Ufer X ",x," schräg ",skew," Halt ",stop," Rückkehr ",pilot.position)

func doors():
	for line in proof.paths:
		if line.id not in ["a10_hofgasse","a10_gastweg","a10_waagweg"]:continue
		var p=line.points[-1]
		begin_at(Vector3(p[0],26,p[1]+11))
		for sign_dir in [-1,1]:
			for tick in 165:
				if tick%55==0:await physics_frame
				step(Vector3.BACK*sign_dir)
			test(absf(pilot.position.z-p[1]-(0 if sign_dir<0 else 11))<0.12 and pilot.is_on_floor(),line.id)
		print(line.id," Eingang und Ausgang geprüft")

func run():
	folder=get_script().resource_path.get_base_dir()
	scene=load(folder+"/test.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	region=scene.get_node("a10_region")
	pilot=scene.player
	pilot.get_child(1).shape.radius=0.33
	raycast.exclude=[pilot.get_rid()]
	space=scene.get_world_3d().direct_space_state
	proof=scene.market.data
	await physics_frame
	await physics_frame
	for phase in [10,18]:
		scene.set_hour(phase)
		if phase==18:
			var paths=[]
			for id in ["a10_79_48","a10_79_49","a10_78_49","a10_80_49","a10_74_33","a10_75_43","a10_65_39"]:
				var tile=region.get_node(id)
				paths.append(tile.scene_file_path)
				tile.free()
			await physics_frame
			test(floor_hit(Vector3(896,0,2330)).is_empty(),"Entladen")
			for path in paths:region.add_child(load(path).instantiate())
			await physics_frame
			for tile in region.get_children():tile.a10_detail(true)
			test(is_equal_approx(scene.camera.environment.ambient_light_energy,0.36),"Dämmerung")
		var signs=region.find_children("a10_schild_*","Label3D",true,false)
		test(signs.size()==proof.a10_schilder.size(),signs.size())
		for label in signs:test(label.is_visible_in_tree() and proof.a10_schilder.get(str(label.name))==label.text,label.name)
		print("Uhr ",phase," Schilder ",signs.size()," Zellen ",region.get_child_count())
		samples()
		perimeter()
		await bank_capsules()
		await doors()
		await approach(896,0.0)
		await approach(880,0.48)
		await approach(908,-0.48)
	print("Fehler ",fail)
	quit(1 if fail else 0)
