extends CharacterBody3D
## Kinematic test rig. Wheel rays measure actual triangulated ground. No suspension or horse.
const Wagon=preload("res://roadcart811.gd")
var model
var cart=false
var odo=0.
var holes=0
var max_error=0.
var tested=0
var small_gaps=0
var small_example=""
var first_bad={}
var mins=INF
var maxs=-INF
func setup(wagon,road=false):
	cart=wagon
	collision_layer=0
	collision_mask=0xffffffff
	safe_margin=.001
	floor_snap_length=.17
	var col=CollisionShape3D.new()
	if wagon:
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(1.86,2.12,2.38)
		col.position.y=1.13
		var drawbar=CollisionShape3D.new()
		drawbar.shape=BoxShape3D.new()
		drawbar.shape.size=Vector3(1.36,.63,1.8)
		drawbar.position=Vector3(0,.84,-1.98)
		add_child(drawbar)
		model=Wagon.new()
		add_child(model)
		model.build()
	else:
		col.shape=CapsuleShape3D.new()
		col.shape.radius=.32
		col.shape.height=1.8
		col.position.y=.924 if road else .902
	add_child(col)
func orient(v):
	rotation.y=atan2(-v.x,-v.y)
func check_floor(point:Vector3):
	var q=PhysicsRayQueryParameters3D.create(point+Vector3.UP*.45,point-Vector3.UP*.45)
	var hit=get_world_3d().direct_space_state.intersect_ray(q)
	tested+=1
	if hit.is_empty():
		# A ray on a shared triangle edge can miss. Keep the missing hit in the
		# report. Only bridge it when all four immediate support points exist.
		var supported=0
		# Sample all four quadrants, as the road centre can coincide with an
		# entire mesh edge. Axial probes on that same edge are ambiguous.
		for delta in [Vector3(-1,0,-1),Vector3(-1,0,1),Vector3(1,0,-1),Vector3(1,0,1)]:
			var p=point+delta*.025
			var h=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.45,p-Vector3.UP*.45))
			if not h.is_empty() and h.normal.y>=.7 and absf(h.position.y-point.y)<.02:supported+=1
		if supported==4:
			small_gaps+=1
			if small_example=="":small_example=str(point)
			return true
	if hit.is_empty() or hit.normal.y<.7:
		holes+=1
		if first_bad.is_empty():first_bad={"point":str(point),"error":"no floor"}
		return false
	var dy=absf(hit.position.y-point.y)
	max_error=maxf(max_error,dy)
	mins=minf(mins,hit.position.y)
	maxs=maxf(maxs,hit.position.y)
	return dy<=.05
func drive(v:Vector2):
	return advance(position+Vector3(v.x,0,v.y))
func advance(goal:Vector3):
	var length=position.distance_to(goal)
	var valid=true
	if cart:
		for i in [-1,1]:
			for j in [-1,1]:
				if not check_floor(goal+transform.basis*Vector3(i*.824,0,j*.758)):valid=false
	else:valid=check_floor(goal)
	if not valid:return false
	var contact=move_and_collide(goal-position)
	if contact:
		if first_bad.is_empty():first_bad={"point":str(position),"body":str(contact.get_collider().get_path()),"normal":str(contact.get_normal())}
		return false
	odo+=length
	if cart:model.roll(odo)
	return true
