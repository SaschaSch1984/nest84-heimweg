extends SceneTree
# Constant arc parameter, measured ground. Loader updates and collisions in an isolated World3D.
const Loader=preload("res://wege_e2/vorlauf.gd")
const Rig=preload("res://wege_e2/probewagen.gd")
var stage
var work
var misses=0
var axes
var arr=[]
var results=[]
var means="lift"
func _initialize():call_deferred("run")
func pos(d):
	var n=clampf(d+300.,0.,600.)
	var i=mini(floori(n),599)
	return arr[i].lerp(arr[i+1],n-i)
func tangent(d):
	var v=pos(d+3.)-pos(d-3.)
	return Vector2(v.x,v.z).normalized()
func target(d,side):
	var p=pos(d)
	var w=tangent(d).orthogonal()*side
	return p+Vector3(w.x,0,w.y)
func loaded(xz,v,start=false):
	for t in range(500):
		work.tick(xz,v)
		if work.failures.size():return false
		if work.coverage(xz) if start else work.ready_here(xz):
			return true
		await physics_frame
	return false
func ground(p):
	var h=stage.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.1,p-Vector3.UP*.1))
	if h.is_empty() or absf(h.position.y-p.y)>.05:return Vector3.INF
	return h.position
func attempt(route,dir,cart,side):
	var r=Rig.new()
	root.add_child(r)
	r.setup(cart)
	if not cart:r.get_child(0).position.y=.924 if means=="lift" else .902
	var d=-300.*dir
	r.position=target(d,side)
	r.orient(tangent(d)*dir)
	var xz=Vector2(r.position.x,r.position.z)
	var reason=""
	var speed=8. if cart else 4.5
	if not await loaded(xz,Vector2.ZERO,true):reason="load startup"
	await physics_frame
	if not cart and means=="ray":
		var initial=ground(r.position)
		if initial==Vector3.INF:reason="floor initial"
		else:r.position=initial
	var steps=0
	var max_yaw=0.
	var old_t=tangent(d)
	var max_y=0.
	while reason=="" and d*dir<300.:
		var next=clampf(d+speed*dir/60.,-300.,300.)
		var t=tangent(next)
		var goal=target(next,side)
		var here=Vector2(goal.x,goal.z)
		if steps%10==0 or not work.ready_here(here):
			if not await loaded(here,t*speed*dir):reason="load";break
			await physics_frame
		r.orient(t*dir)
		max_yaw=maxf(max_yaw,absf(rad_to_deg(old_t.angle_to(t))))
		old_t=t
		var valid=true
		if cart:
			for i in [-1,1]:
				for j in [-1,1]:
					if not r.check_floor(goal+r.transform.basis*Vector3(i*.824,0,j*.758)):valid=false
		else:
			if means=="ray":
				goal=ground(goal)
				if goal==Vector3.INF:reason="floor unproven";break
			valid=r.check_floor(goal)
		if not valid:reason="floor "+str(r.first_bad);break
		var v=goal-r.position
		var contact=r.move_and_collide(v)
		if contact:
			reason="blocked "+str(contact.get_collider().get_path())+" pos "+str(contact.get_position())+" normal "+str(contact.get_normal())
			break
		r.odo+=v.length()
		if cart:r.model.roll(r.odo)
		max_y=maxf(max_y,absf(goal.y-r.position.y))
		d=next
		steps+=1
	var row={"id":route,"dir":dir,"cart":cart,"side":side,"steps":steps,"meters":r.odo,"end":d,"hits":r.tested,"holes":r.holes,"fallback":r.small_gaps,"max_dy":r.max_error,"max_yaw":max_yaw,"max_y":max_y,"failure":reason,"peak":work.peak,"peak_io":work.max_jobs}
	print(JSON.stringify(row))
	results.append(row)
	r.free()
	if reason!="":misses+=1
func run():
	var path=OS.get_cmdline_user_args()[0]
	if OS.get_cmdline_user_args().size()>1:means=OS.get_cmdline_user_args()[1]
	axes=JSON.parse_string(FileAccess.get_file_as_string(path+"/achsen.json"))
	stage=Node3D.new()
	root.add_child(stage)
	for route in axes:
		arr.clear()
		for q in axes[route]:arr.append(Vector3(q[0],q[1],q[2]))
		for dir in [1,-1]:
			for side in [0.,1.6,-1.6]:
				for cart in [true,false]:
					if side!=0 and cart:continue
					work=Loader.new(stage,["a05","a06" if route=="P04" else "a09"])
					await attempt(route,dir,cart,side)
					work.shutdown()
					if not work.drained() or stage.get_child_count()!=0:misses+=1
	print("E2 600m tests=",results.size()," failures=",misses)
	quit(1 if misses else 0)
