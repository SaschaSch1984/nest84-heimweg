extends RefCounted
## The existing dog follows a point on the road, including its own ground height.
## Only a movement controller. Ownership, walks and daily flags stay in the campaign.
var path
var actor
var distance := 0.
var lateral := 0.
var heading := 1.
var lane := 1.
var handoff := false
const GAP := 1.15
const OFFSET := .84

func _present(g) -> bool:
	return is_instance_valid(actor) and actor == g.theo and not actor.is_queued_for_deletion() and g.s.get("theo_found",false) and not g.hound.away()

func _place(g,dt:float):
	var point:Vector3 = path.pos(distance,lateral)
	if handoff:
		# Entering from the city, the paws can still be behind metre zero.
		# Finish those steps from the actual position instead of teleporting.
		actor.position = actor.position.move_toward(point,dt*10.)
		handoff = not actor.position.is_equal_approx(point)
	else:
		actor.position = point
	g.dog = Vector2(actor.position.x,actor.position.z)
	actor.visible = true

func _width(at:float) -> float:
	return maxf(0.,path.width(at)-.06)

func enter(g,achse) -> bool:
	path = achse
	actor = g.theo
	if not _present(g):
		actor = null
		path = null
		return false
	var p := Vector2(g.hero.position.x,g.hero.position.z)
	var along:float = path.nearest(p)
	var tangent:Vector2 = path.tangent(along)
	var center:Vector3 = path.pos(along)
	var side := (p-Vector2(center.x,center.z)).dot(tangent.orthogonal())
	heading = -1. if Vector2.UP.rotated(-g.hero.rotation.y).dot(tangent)<0. else 1.
	lane = -1. if side>0. else 1.
	distance = clampf(along-heading*GAP,0.,path.length())
	var limit := _width(distance)
	lateral = clampf(side+lane*OFFSET,-limit,limit)
	handoff = along<1. and actor.position.distance_to(g.hero.position)<2.4
	_place(g,0.)
	return true

func tick(g,d:float,side:float,dir:float,dt:float) -> bool:
	if not _present(g):return false
	if absf(dir)>.001:heading = signf(dir)
	var target := clampf(d-heading*GAP,0.,path.length())
	# The figure driver interprets >.29 s as a teleport. Split accelerated
	# movement so gait phase still derives from the distance actually covered.
	var parts := clampi(ceili(dt/.24),1,4)
	var delta := dt/parts
	var from := distance
	var goal := move_toward(distance,target,dt*10.) if absf(distance-target)<3.+dt*10. else target
	for i in parts:
		var old:Vector2 = g.dog
		distance = lerpf(from,goal,float(i+1)/parts)
		var limit := _width(distance)
		# Keep the same side on a U-turn. Let Theo cross beside the traveller.
		if lane*side>limit-.36 and lane*side>.04:lane = -lane
		var aim := clampf(side+lane*OFFSET,-limit,limit)
		lateral = clampf(move_toward(lateral,aim,delta*10.),-limit,limit)
		_place(g,delta)
		var moving := old.distance_squared_to(g.dog)>.000004
		if moving:
			var yaw:float = g.angle(old.direction_to(g.dog))
			actor.rotation.y = lerp_angle(actor.rotation.y,yaw,1.-exp(-13.*delta))
		actor.pose(delta,moving,0.)
	return true

func leave(g) -> bool:
	var follows := _present(g)
	if follows:
		# The city grid is valid again. Never let a distant freepoint fallback
		# put the dog at the original spawn in place of the traveller's gate.
		var p:Vector2 = g.dog
		if p.distance_to(g.a)>2. or not g.passable(p):
			p = g.freepoint(g.a+Vector2(1.,.55))
			if p.distance_to(g.a)>2.:p = g.a
		g.dog = p
		actor.position = g.v3(p)
		actor.visible = true
	path = null
	actor = null
	return follows
