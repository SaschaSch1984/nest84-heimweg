extends SceneTree
# Test just the real Windpass road collision and the two live district surfaces.
const Gate=preload("res://ost/osttor.gd")
class Loader extends "res://wege_e2/vorlauf.gd":
	func wake(c,item):
		Gate.unlock(item)
		return super.wake(c,item)
const Axis=preload("res://ost/achse.gd")
var stage
var work
var route=Axis.new()
var failures=0
var rows=[]
func _initialize():call_deferred("run")
func loaded(p,v,start):
	for t in range(500):
		work.tick(p,v)
		await physics_frame
		if not work.failures.is_empty():return false
		if p.x<1024. or (work.coverage(p) if start else work.ready_here(p)):return true
	return false
func ray(p):
	return stage.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.15,p-Vector3.UP*.15))
func trip(sign_dir:float,lane:float,begin:float,end:float):
	work=Loader.new(stage,["a05","a06"])
	var foot=CharacterBody3D.new()
	foot.collision_layer=0
	foot.safe_margin=.001
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.32
	shape.shape.height=1.8
	shape.position.y=.942
	foot.add_child(shape)
	root.add_child(foot)
	var d=begin if sign_dir>0. else end
	var stop=end if sign_dir>0. else begin
	var last_d=d
	var steps=0
	var actual=0.
	var max_dy=0.
	var max_at=0.
	var miss=0
	var reason=""
	var upper=false
	var lower=false
	
	while true:
		var s=route.width(d)*lane
		var goal=route.pos(d,s)
		var xz=Vector2(goal.x,goal.z)
		if steps==0 or absf(d-last_d)>6. or (xz.x>=1024. and not work.ready_here(xz)):
			if not await loaded(xz,route.tangent(d)*12.*sign_dir,steps==0):
				reason="load "+str(work.failures)
				break
			last_d=d
		if steps==0:foot.position=goal
		var h=ray(goal)
		if h.is_empty() or h.normal.y<.85:
			reason="no ground "+str(goal)
			miss+=1
			break
		var dy=absf(h.position.y-goal.y)
		if dy>max_dy:max_dy=dy;max_at=d
		if dy>.031:
			reason="height at "+str(goal)+" got "+str(h.position)
			break
		var step=goal-foot.position
		var hit=foot.move_and_collide(step)
		if hit:
			reason="blocked "+str(hit.get_collider().get_path())+" pos "+str(hit.get_position())+" normal "+str(hit.get_normal())
			break
		if absf(foot.position.y-goal.y)>.002:
			reason="deviation"
			break
		if not upper and d>Axis.LENGTH-.001:
			var u=ray(Vector3(14199.,27.,-1518.))
			var l=ray(Vector3(14199.,23.99,-1518.))
			upper=not u.is_empty() and absf(u.position.y-27.)<.003
			lower=not l.is_empty() and absf(l.position.y-23.99)<.003
			if not upper or not lower:reason="floors";break
		actual+=step.length()
		steps+=1
		if absf(stop-d)<.00001:break
		var tight=d<250. or d>15770.
		d=move_toward(d,stop,.0625 if tight else .375)
	var record={"dir":sign_dir,"lane":lane,"station":d,"steps":steps,"meters_3D":actual,"max_dY":max_dy,"at":max_at,"peak":work.peak,"created":work.total_created,"miss":miss,"upper":upper,"lower":lower,"failure":reason}
	rows.append(record)
	print(JSON.stringify(record))
	work.shutdown()
	if reason!="" or not work.drained() or stage.get_child_count()!=0:failures+=1
	foot.free()
func run():
	stage=Node3D.new()
	root.add_child(stage)
	var road=preload("res://land.gd").new()
	root.add_child(road)
	Gate._road(road)
	await physics_frame
	for dir in [1.,-1.]:
		for side in [0.,1.,-1.]:
			await trip(dir,side,0.,Axis.LENGTH)
	print("E2 RUNS ",rows.size()," failures=",failures)
	quit(1 if failures>0 else 0)
