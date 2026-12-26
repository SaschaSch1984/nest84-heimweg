extends SceneTree

func _initialize():
	call_deferred("a04_lauf")

func a04_lauf():
	var ort = preload("region.tscn").instantiate()
	root.add_child(ort)
	await physics_frame
	await physics_frame
	var space = ort.get_world_3d().direct_space_state
	var a = Vector3(-1240,37,778)
	var b = Vector3(-1157,37,723)
	var quer = (b-a).normalized().cross(Vector3.UP)
	var fehler = 0
	for richtung in [1,-1]:
		var hits = 0
		for i in range(-30,31):
			var offset = quer*i*.1
			var result = space.intersect_ray(PhysicsRayQueryParameters3D.create(a+offset,b+offset))
			if result:
				hits+=1
			if i==0:
				print("Mitte ",richtung," ",result.get("position","frei"))
		var probe = PhysicsShapeQueryParameters3D.new()
		probe.shape = BoxShape3D.new()
		probe.shape.size = Vector3(6,3.8,a.distance_to(b))
		probe.transform = Transform3D(Basis.looking_at(b-a), (a+b)*.5+Vector3.UP)
		var count = space.intersect_shape(probe,200).size()
		print("Richtung ",richtung," Treffer ",hits,"/61, Box ",count)
		fehler+=hits+count
		var temp=a
		a=b
		b=temp
	quit(int(fehler>0))
