extends SceneTree
# Cold scene sweep. Instantiate, attach and remove each cell. Initial local
# translations are authored relative to area origin and must be preserved.
const Loader=preload("res://wege_e2/vorlauf.gd")
func _initialize():call_deferred("run")
func run():
	var errors=0
	var count=0
	var stage=Node3D.new()
	root.add_child(stage)
	var work=Loader.new(stage)
	for id in work.scope:
		var n=0
		var offsets=0
		for c in work.all:
			if id!=c.area:continue
			var path=Loader.BASE+c.parts[0]
			var sc=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE)
			var m=sc.instantiate() if sc is PackedScene else null
			if not m is Node3D:
				errors+=1
				printerr("FAIL root ",path)
				if m!=null:m.free()
				continue
			var local=m.transform
			if not local.origin.is_zero_approx():offsets+=1
			var frame=Node3D.new()
			stage.add_child(frame)
			frame.position=Vector3(c.center.x,0,c.center.y)
			frame.add_child(work.wake(c,m))
			if not local.basis.is_equal_approx(Basis.IDENTITY) or not m.global_transform.is_finite() or not (m.global_position-(frame.position+local.origin)).length()<.01:
				errors+=1
				if errors<=8:printerr("FAIL transform ",path)
			frame.free()
			n+=1
			if n%32==0:await process_frame
		count+=n
		print(id," ",n," local offsets ",offsets," total errors ",errors)
	stage.free()
	print("CELL E2 ",count," errors=",errors)
	quit(0 if count==18433 and errors==0 else 1)
