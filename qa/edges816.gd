extends SceneTree
# Sample the existing Aurecanto terrain, leave the 0.8.15 map contract untouched.
func _initialize():call_deferred("run")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(0)
	g.set_process(false)
	var plan=g.arvenna.get_region("a05")
	var edges=[]
	var ok=true
	for gate in plan.legacy_docks:
		var p=Vector2(gate.xz[0],gate.xz[1])
		var across=Vector2.RIGHT if absf(p.y)>1000. else Vector2.DOWN
		var inward=Vector2(-sign(p.x),0) if across.y>0 else Vector2(0,-sign(p.y))
		var e={"name":gate.name,"xz":gate.xz,"y":snappedf(g.height(p),.0001),"samples":[],"open":true}
		for d in range(0,33,4):
			for w in range(-16,17,4):
				var t=p+inward*d+across*w
				var y=g.height(t)
				var free=g.passable(t)
				if not free and abs(w)<=4:e.open=false
				e.samples.append([t.x,t.y,snappedf(y,.0001),free])
				if not is_finite(y) or not g.passable(p) or not g.passable(p+inward*d):ok=false
		edges.append(e)
		print(gate.name," ",p," y=",e.y," free=",e.open)
	var data={"plan_id":"HW-ARV-01","district":"a05","version":"0.8.16","columns":["x","z","y","passable"],"edges":edges}
	print("EDGES ",JSON.stringify(data))
	quit(0 if ok and edges.size()==4 else 1)
