extends SceneTree

func _initialize():
	call_deferred("exercise")

func exercise():
	var dir = get_script().resource_path.get_base_dir()
	var data = JSON.parse_string(FileAccess.get_file_as_string(dir+"/inhalt.json"))
	var world = Node3D.new()
	root.add_child(world)
	world.position = Vector3(data.origin_m[0],0,data.origin_m[1])
	var space=world.get_world_3d().direct_space_state
	var fail := 0
	for gate in data.gates:
		var box=Rect2(Vector2(gate.world_m[0],gate.world_m[1])-Vector2(184,184),Vector2(368,368))
		var total := 0
		for pass_id in 2:
			for cell in data.cells:
				if box.intersects(Rect2(Vector2(cell.grid[0],cell.grid[1])*256,Vector2(256,256))):
					world.add_child(load(dir+"/cells/"+cell.file).instantiate())
			await physics_frame
			var loaded=world.get_child_count()
			for depth in range(33):
				for lateral in range(-6,7):
					var x=gate.world_m[0]-gate.outward[0]*depth+abs(gate.outward[1])*lateral
					var z=gate.world_m[1]-gate.outward[1]*depth+abs(gate.outward[0])*lateral
					var at=Vector3(x,gate.y,z)
					var ray=PhysicsRayQueryParameters3D.create(at+Vector3.UP*10,at-Vector3.UP*2)
					var hit=space.intersect_ray(ray)
					if not hit or abs(hit.position.y-gate.y)>0.003:
						fail+=1
						print(gate.id," Tiefe ",depth," ",at," ",hit)
					else: total+=1
			for c in world.get_children(): c.free()
			await physics_frame
			var p=Vector3(gate.world_m[0],gate.y,gate.world_m[1])
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*10,p-Vector3.UP*2)):fail+=1
			print(gate.id," Lauf ",pass_id+1," Zellen ",loaded," Treffer kumuliert ",total)
	print("Fehler ",fail)
	quit(1 if fail else 0)
