extends SceneTree
# Uses 01's E2 loader, restricted to A05. No campaign or save calls.
const FLOW = preload("res://wege_e2/vorlauf.gd")
const B = "res://arvenna/a05/bau/"
var flow
var host = Node3D.new()
var actor = CharacterBody3D.new()
var errors = 0
var info
var labels = {}
var space
func _initialize():
	call_deferred("run")
func check(ok,what):
	if not ok:
		errors+=1
		print("FAIL ",what)
func mount(pos,h):
	flow.time_sample(h)
	for i in 800:
		flow.tick(pos,Vector2.ZERO)
		await physics_frame
		if flow.coverage(pos): return true
		if not flow.failures.is_empty(): break
	check(false,str("load ",pos," ",flow.failures))
	return false
func clear_cells():
	for i in 200:
		flow.tick(Vector2.ZERO,Vector2.ZERO,[],true)
		await physics_frame
		if flow.drained(): break
	check(flow.drained() and host.get_child_count()==0,"unload")
	check(host.find_children("a05_nela","Node3D",true,false).is_empty(),"Nela after unload")
func ray(x,z):
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,512,z),Vector3(x,-100,z),1))
func walk(a,b):
	actor.position=Vector3(a.x,ray(a.x,a.z).position.y+.9,a.z)
	var steps=0
	while steps<600:
		steps+=1
		var d=b-actor.position
		d.y=0
		if d.length()<.075: break
		actor.velocity = d.normalized()*4+Vector3.DOWN*2
		actor.move_and_slide()
		if actor.is_on_wall() or (steps>2 and not actor.is_on_floor()):break
	check(actor.position.distance_to(Vector3(b.x,ray(b.x,b.z).position.y+.9,b.z))<.14 and actor.is_on_floor(),str("walk ",a," -> ",b," stopped ",actor.position))
func site_test(pos,route,id,h):
	var count=0
	for dx in [-8.,-4.,-.25,0.,.25,4.,8.]:
		for dz in [-8.,-4.,-.25,0.,.25,4.,8.]:
			var p=ray(pos.x+dx,pos.y+dz)
			if p and p.normal.y>.001: count+=1
	check(count==49,str("anchor ",id))
	var wall=root.find_child(id,true,false)
	check(wall!=null,id)
	if wall:
		var q=wall.global_position
		var box=wall.get_child(0).shape.size
		var footprint=[q.x-box.x/2,q.z-box.z/2,box.x,box.z]
		var matches=info.blocks.filter(func(v):return v.id==id)
		check(matches.size()==1,id+" unique")
		for i in 4:check(abs(matches[0].xz[i]-footprint[i])<.001,id+" bounds")
		for side in [-1,1]:
			var from=q+Vector3(0,0,side*1.5)
			var result=space.intersect_ray(PhysicsRayQueryParameters3D.create(from,q,1))
			check(result and result.collider==wall,id+" collision")
	for i in range(1,route.size()):
		walk(route[i-1],route[i])
		walk(route[i],route[i-1])
	if id=="a05_cindaro_bank":
		for x in [749,753]:
			var a=Vector3(x,8.9,3838)
			var b=Vector3(x,8.9,3825)
			walk(a,b)
			walk(b,a)
		print("Cindaro side lanes x=749,753 walks=4 errors=",errors)
	for label in root.find_children("a05_*","Label3D",true,false):
		check(label.visible and label.shaded==false and label.text==labels.get(str(label.name),""),label.name)
	print(id," hour=",h," anchor=",count,"/49  walks=",(route.size()-1)*2," errors=",errors)
func run():
	info=JSON.parse_string(FileAccess.get_file_as_string(B+"inhalt.json"))
	for line in info.a05_e3_schilder: labels[line.id]=line.text
	root.add_child(host)
	flow=FLOW.new(host,["a05"])
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.33
	shape.shape.height=1.8
	actor.add_child(shape)
	actor.collision_layer=2
	root.add_child(actor)
	space=root.world_3d.direct_space_state
	var sites=[
		[Vector2(-1920,-1408),[Vector3(-1954,1.04,-1415),Vector3(-1954,1.04,-1406),Vector3(-1951,1.04,-1406)],"a05_strand_bank"],
		[Vector2(5632,128),[Vector3(5648,8.9,130),Vector3(5648,8.9,142),Vector3(5649,8.9,142)],"a05_postwand"],
		[Vector2(384,2176),[Vector3(399,8.9,2195),Vector3(399,8.9,2160),Vector3(406.4,8.9,2160),Vector3(406.4,8.9,2165.4),Vector3(409,8.9,2165.4)],"a05_trog"],
		[Vector2(768,3840),[Vector3(751,8.9,3838),Vector3(751,8.9,3824)],"a05_cindaro_bank"]]
	for h in [9,21]:
		for s in sites:
			if not await mount(s[0],h):
				flow.shutdown()
				quit(1)
				return
			if s[2]=="a05_strand_bank":
				check(flow.groups.size()==9,"coupling")
				for k in info.a05_coupled_e1:check(flow.ready(k),k)
				flow.time_sample(h)
				var people=host.find_children("a05_nela","Node3D",true,false)
				check(people.size()==1,"Nela count")
				if people.size()==1:
					var dest=Vector3(-1954,0,-1406) if h==9 else Vector3(-1978,0,-1414)
					var controller=flow.loaded["a05_8_6"].node.get_node("Strand")
					check(people[0].global_position==dest and controller.a05_talk(dest) and not controller.a05_talk(Vector3.ZERO),"Nela position and speech")
					print("Nela hour=",h," count=",people.size()," position=",people[0].global_position)
			site_test(s[0],s[1],s[2],h)
			await clear_cells()
	print("01 loader created=",flow.total_created," freed=",flow.total_freed," errors=",flow.failures)
	check(flow.failures.is_empty() and flow.total_created==flow.total_freed,"loader")
	flow.shutdown()
	host.free()
	await physics_frame
	var preview=load(B+"test.tscn").instantiate()
	root.add_child(preview)
	await physics_frame
	await physics_frame
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_T
	preview._input(key)
	check(preview.dusk and preview.sun.light_energy<.4 and preview.world.nela.position.x==-1978,"dusk")
	for s in sites: site_test(s[0],s[1],s[2],18)
	for pair in [[KEY_4,"a05_wegehaus_schild"],[KEY_2,"a05_porto_schild"],[KEY_3,"a05_cindaro_schild"],[KEY_END,"a05_strand_schild"]]:
		key.keycode=pair[0]
		preview._input(key)
		await physics_frame
		await physics_frame
		var label=preview.find_child(pair[1],true,false)
		var eye=preview.cam.global_position
		var delta=eye-label.global_position
		var aim=preview.cam.unproject_position(label.global_position)
		check(label.global_basis.z.dot(delta)>0 and not preview.cam.is_position_behind(label.global_position),pair[1]+" orientation")
		check(root.get_visible_rect().has_point(aim),pair[1]+" screen")
		print(pair[1]," dusk viewport centre=",aim)
	key.keycode=KEY_L
	preview._input(key)
	check(preview.low,"low")
	var trim=preview.find_children("a05_trim","MultiMeshInstance3D",true,false)
	check(trim.size()==4 and trim.all(func(t):return not t.visible),"detail")
	check(preview.find_children("a05_*","Label3D",true,false).size()==labels.size(),"label count")
	for probe in [[Vector3(240,8.9,1060),Vector3(0,0,-6)],[Vector3(1060,8.9,-147),Vector3(-6,0,0)],[Vector3(18,8.9,-1060),Vector3(0,0,6)],[Vector3(-1032,1.04,-220),Vector3(10,0,0)]]:
		check(actor.test_move(Transform3D(Basis(),probe[0]),probe[1]),"barrier")
	print("dusk=",preview.dusk," low=",preview.low," signs=",labels.size()," failures=",errors)
	quit(1 if errors else 0)
