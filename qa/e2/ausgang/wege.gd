extends SceneTree
# Diagnostic, not a traversal. One sample/metre, vertical ray and discrete clearance box.
const Loader=preload("res://wege_e2/vorlauf.gd")
var stage
var work
var q=PhysicsShapeQueryParameters3D.new()
func _initialize():call_deferred("run")
func ready_window(p):
	for t in 1000:
		work.tick(p,Vector2.ZERO)
		await physics_frame
		if not work.failures.is_empty():return false
		if work.coverage(p):return true
	return false
func ground(p):
	return stage.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.48,p-Vector3.UP*.48))
func supports(p):
	for d in [Vector3(-1,0,-1),Vector3(-1,0,1),Vector3(1,0,-1),Vector3(1,0,1)]:
		var r=ground(p+d*.025)
		if r.is_empty() or absf(r.position.y-p.y)>.02 or r.normal.y<.7:return false
	return true
func scan(path):
	var distance=0.
	var stats={"id":path.id,"height":0.,"samples":0,"missing":0,"obstacles":0,"unsupported":0,"recentered_hits":0,"left_right_unresolved":0,"obstacle_examples":[],"hole_examples":[]}
	var last=null
	for i in range(1,path.points.size()):
		var h=path.get("y",[.14,.14,.14])
		var v1=path.points[i-1]
		var v2=path.points[i]
		var v=Vector3(v1[0],h[i-1],v1[1])
		var w=Vector3(v2[0],h[i],v2[1])
		var length=v.distance_to(w)
		var total=ceili(length)
		var basis=Basis.looking_at((w-v)*Vector3(1,0,1),Vector3.UP)
		for j in total:
			if (i==1 and j<4) or (i==path.points.size()-1 and j>=total-3):continue
			var p=v.lerp(w,float(j)/total)
			var pos=Vector2(p.x,p.z)
			if last==null or last.distance_to(pos)>95.:
				if not await ready_window(pos):return {}
				last=pos
			stats.samples+=1
			var floor=ground(p)
			if floor.is_empty():
				stats.missing+=1
				if not supports(p):stats.unsupported+=1
				if stats.hole_examples.size()<4:stats.hole_examples.append(str(p))
			else:
				stats.height=maxf(stats.height,absf(floor.position.y-p.y))
			for d in [-.824,.824]:
				var s=p+basis.x*d
				if ground(s).is_empty() and not supports(s):stats.left_right_unresolved+=1
			q.transform=Transform3D(basis,p+Vector3.UP*1.35)
			var bodies=stage.get_world_3d().direct_space_state.intersect_shape(q,1)
			if not bodies.is_empty():
				stats.obstacles+=1
				if not floor.is_empty():
					q.transform=Transform3D(basis,floor.position+Vector3.UP*1.35)
					if not stage.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():stats.recentered_hits+=1
				if stats.obstacle_examples.size()<4:stats.obstacle_examples.append([str(p),str(bodies[0].collider.get_parent().name)])
		distance+=length
	stats["length"]=distance
	return stats
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	stage=Node3D.new()
	root.add_child(stage)
	work=Loader.new(stage,["a05"])
	var box=BoxShape3D.new()
	box.size=Vector3(2.,2.3,1.04)
	q.shape=box
	var paths=JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/a05/bau/inhalt.json")).paths
	for path in paths:
		var r=await scan(path)
		if r.is_empty():
			printerr("LOAD ",path.id," ",work.failures)
			work.shutdown()
			quit(4)
			return
		print("PATH ",JSON.stringify(r))
	work.shutdown()
	quit()
