extends SceneTree
# Loaded by manifest_e1.py from a fresh workspace copy only.
func _initialize():
	call_deferred("run")
func run():
	for i in range(1,13):
		var id="a%02d"%i
		var folder="res://arvenna/"+id+"/bau/"
		var root_scene=load(folder+"region.tscn").instantiate()
		root.add_child(root_scene)
		var present=[]
		for child in root_scene.get_children():
			if child.scene_file_path.is_empty():continue
			var key=child.scene_file_path.trim_prefix(folder)
			present.append(key)
			var pos=child.position
			print("CELL\t",id,"\t",key,"\t",JSON.stringify([pos.x,pos.y,pos.z]))
			for node in child.find_children("*","",true,false):
				var bb
				var kind
				if node is MeshInstance3D and node.mesh!=null:
					bb=node.mesh.get_aabb()
					kind="mesh"
				elif node is MultiMeshInstance3D and node.multimesh!=null:
					bb=node.multimesh.get_aabb()
					kind="batch"
				elif node is CollisionShape3D and not node.disabled and node.shape!=null:
					if node.shape is BoxShape3D:bb=AABB(-node.shape.size*.5,node.shape.size)
					else:bb=node.shape.get_debug_mesh().get_aabb()
					kind="shape"
				else:continue
				bb=node.global_transform*bb
				var p=bb.position
				var q=bb.end
				print("BOX\t",id,"\t",key,"\t",kind,"\t",child.get_path_to(node),"\t",JSON.stringify([p.x,p.y,p.z,q.x,q.y,q.z]))
		print("ROOT\t",id,"\t",root_scene.transform.is_equal_approx(Transform3D.IDENTITY),"\t",JSON.stringify(present))
		if id in ["a04","a05","a06","a09","a11"]:
			await physics_frame
			await physics_frame
			print("RAYS\t",id,"\t",JSON.stringify(probes(id,root_scene,folder)))
		root_scene.free()
	quit()
func probes(id,root_scene,folder):
	var hits=[]
	var space=root_scene.get_world_3d().direct_space_state
	var doc=JSON.parse_string(FileAccess.get_file_as_string(folder+"inhalt.json"))
	if id=="a04":
		for path in doc.paths:
			var p=path.points
			for j in range(p.size()-1):
				var a=Vector3(p[j][0],37.,p[j][1])
				var b=Vector3(p[j+1][0],37.,p[j+1][1])
				for s in [0,1]:
					var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(b if s else a,a if s else b))
					if not hit.is_empty():
						hits.append([path.id,j+1,s,hit.position.x,hit.position.y,hit.position.z])
		return hits
	var samples={"a05":Vector2(-1024.6,-220),"a06":Vector2(-640,-1518),"a09":Vector2(-879,2060),"a11":Vector2(1639.76,5760)}
	var pt=samples[id]
	var y=31.0
	while y>-5 and hits.size()<24:
		var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(pt.x,y,pt.y),Vector3(pt.x,-5.,pt.y)))
		if hit.is_empty():break
		hits.append([hit.position.x,hit.position.y,hit.position.z])
		y=hit.position.y-.015
	return hits
