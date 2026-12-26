extends SceneTree
# Joint headless diagnostics, current loader and original map coordinates. No profile writes.
var land=Node3D.new()
var loader
var body=CharacterBody3D.new()
var failures=0
func _initialize():call_deferred("run")
func ck(ok,msg):
	if not ok:
		printerr("CHECK ",msg)
		failures+=1
func open(p):
	for t in 1000:
		loader.tick(Vector2(p.x,p.z),Vector2.ZERO)
		await physics_frame
		if loader.coverage(Vector2(p.x,p.z)):return true
	ck(false,"load "+str(p))
	return false
func clear_cells():
	for t in 1000:
		loader.tick(Vector2.ZERO,Vector2.ZERO,[],true)
		await physics_frame
		if loader.drained():break
	ck(loader.drained() and loader.failures.is_empty(),"drain")
func hit(p):
	return root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p-Vector3.UP*2))
func walk(a,b,regulated,height=.045):
	body.position=a+Vector3.UP*height
	body.velocity=Vector3.ZERO
	var n=roundi(a.distance_to(b)*15.)
	var lost=0
	var walls=0
	for i in n:
		await physics_frame
		var v=(b-a).normalized()*4.
		if regulated:v=((a.lerp(b,(i+1.)/n)-body.position)*Vector3(60,0,60)).limit_length(4.25)
		body.velocity=v+Vector3.DOWN*maxf(0.,-body.velocity.y+22./60.)
		body.move_and_slide()
		if i>4 and not body.is_on_floor():lost+=1
		if body.is_on_wall():walls+=1
	var err=body.position.distance_to(b)
	print("walk ",a," -> ",b," regulated=",regulated," lost=",lost," walls=",walls," error_m=",err)
	ck(lost==0 and walls==0 and (not regulated or err<.05),"walk "+str(a))
func bridge():
	var p=Vector3(10752,0,-9216)+Vector3(-165,48,56)
	for n in 2:
		if not await open(p):return
		var pass_count=0
		for i in range(-4,5):
			for j in range(-4,5):
				var h=hit(p+Vector3(i*.5,0,j*.5))
				if h and absf(h.position.y-48.)<.02 and h.normal.y>.99:pass_count+=1
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=BoxShape3D.new()
		q.shape.size=Vector3(4,2.4,4)
		q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.25)
		var contacts=root.world_3d.direct_space_state.intersect_shape(q)
		print("A02 bridge ",p," floor ",pass_count,"/81 contacts ",contacts.size())
		ck(pass_count==81 and contacts.is_empty(),"spawn")
		var exact=p+Vector3(3,0,0)
		var upper=hit(exact)
		ck(upper and absf(upper.position.y-48.)<.02,"existing spawn")
		await walk(exact,exact+Vector3.RIGHT*68,true,.08)
		await walk(p,p+Vector3.RIGHT*74,true)
		await walk(p+Vector3.RIGHT*74,p,true)
		await clear_cells()
func quay():
	var p=Vector3(34816,0,9984)+Vector3(1807,1,1664)
	if not await open(p):return
	for sign_dir in [-1,1]:
		var a=p if sign_dir<0 else p+Vector3.FORWARD*10.
		var b=a+Vector3.BACK*sign_dir*10.
		body.position=a+Vector3.UP*.045
		var count=0
		var normal=Vector3.ZERO
		for i in 100:
			var c=body.move_and_collide(Vector3.BACK*sign_dir*.1)
			if c and c.get_normal().y<.81:
				normal=c.get_normal()
				break
			body.move_and_collide(Vector3.DOWN*.06)
			count+=1
		print("A12 direct 10cm ",a," steps=",count," at=",body.position," normal=",normal," error_m=",body.position.distance_to(b))
		await walk(a,b,false)
	await clear_cells()
func surface():
	var p=Vector3(30648.2969,26,11008)
	if not await open(p):return
	for area in ["a11","a12"]:
		for z in [42,43]:
			var cell=loader.loaded[area+"_119_"+str(z)].node.get_child(0)
			var road=cell.get_node("a11_terrain/a11_0") if area=="a11" else cell.get_node("a12_weg").get_child(0)
			var color=road.get_active_material(0).albedo_color.to_html(false)
			var bank=cell.get_node("a11_terrain/a11_1") if area=="a11" else cell.get_node("a12_boden").get_children().filter(func(node):return node is MeshInstance3D and node.get_active_material(0).albedo_color.to_html(false)=="82915b").front()
			ck(bank!=null and bank.get_active_material(0).albedo_color.to_html(false)=="82915b","bank")
			print("P09 ",area," row ",z," gravel ",color)
			ck(color=="d6b780","gravel")
	await clear_cells()
func run():
	root.add_child(land)
	loader=load("res://wege_e2/vorlauf.gd").new(land)
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=.33
	col.shape.height=1.8
	col.position.y=.9
	body.collision_layer=0
	body.add_child(col)
	root.add_child(body)
	await bridge()
	await surface()
	var a=Vector3(25344,0,0)+Vector3(-2048,23,2048)
	var b=a+Vector3(-44,0,88.56)
	if await open(a):
		await walk(a,b,false)
		await walk(a,b,true)
		await clear_cells()
	await quay()
	print("cells ",loader.total_created,"/",loader.total_freed," failures ",failures)
	loader.shutdown()
	quit(1 if failures>0 else 0)
