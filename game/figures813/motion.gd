extends RefCounted
## Runtime state per attached actor. No saves, movement orders or global random draws.
const Feet=preload("res://figures813/feet.gd")
const People=preload("res://figures813/people.gd")
const Beasts=preload("res://figures813/beasts.gd")
var _scene
var _feet
var _style
var _beast:=false
var _hero:=false
var _first:=true
var _pos:=Vector2.ZERO
var _previous_body:=0
var _debt:=0.
var _interval:=0.
var _due:=0.
var _cadence:=0.
var _phase:=0.
var _travel:=0.
var _offset:=0.
var _stride:=1.
var _moving:=false
var _closing:=0.
var _id:=""
var _role:=""
var _activity:=""
var _data:Dictionary={}
var driving:=false
var lod:=0
var resets:=0
var poses:=0

func attach(world,actor):
	_scene=world
	_beast=Beasts.handles(actor)
	_hero=actor.kind=="hero"
	_style=Beasts.new() if _beast else People.new()
	var p=actor.position
	tag(actor.kind,"%s.%d.%d"%[actor.kind,roundi(p.x*100.),roundi(p.z*100.)])

func tag(id:String,role:String):
	_id=id
	_role=role
	_activity="craft" if id in ["smith","hasko","rike"] else ""
	if id.begins_with("citizen") and ("Weber" in role or "Schneider" in role or "Töpfer" in role):_activity="craft"
	_offset=TAU*posmod(hash("figure813/"+id+"/"+role),1021)/1021.
	_data.id=id
	_data.role=role

func fauna(row:Dictionary):
	for key in ["entity_id","rival","rival_rank","wound","broken","scar","mode","scale"]:
		if row.has(key):_data[key]=row[key]

func release(clear_fauna:=false):
	if clear_fauna:_data={"id":_id,"role":_role}
	if _style!=null:_style.detach()
	if _feet!=null:_feet.reset()
	_first=true
	_previous_body=0
	_debt=0.
	_due=0.
	_cadence=0.
	_travel=0.

func _bind(a):
	_previous_body=a.body.get_instance_id()
	var length_m:float=Beasts.stride(a) if _beast else 1.16*float(a.size)
	_stride=maxf(.17,length_m*absf(a.scale.y)*clampf(_data.get("scale",1.),.45,1.8))
	if not _hero and not _beast and a.rig.has("rfoot") and a.rig.has("lfoot"):_feet=Feet.new()
	else:_feet=null
	if _first:_phase=_offset

func _band(distance:float,reduced:bool)->int:
	# Two Schmitt bands. Pose frequency changes, phase and the body stay continuous.
	var near:=13. if reduced else 22.
	var mid:=23. if reduced else 30.
	if distance>mid+(.65 if lod<2 else -.65):return 2
	if distance>near+(.65 if lod==0 else -.65):return 1
	return 0

func _context(a,dt:float,attack:float,reduced:bool,talk:bool):
	_data.lod=lod
	_data.reduced=reduced
	_data.clock=a.clock
	_data.pace=a.pace
	_data.phase=a.step
	_data.attack=attack
	_data.look=Vector3.INF
	_data.action=""
	if not _beast:
		if talk:
			_data.action="talk"
			_data.look=_scene.hero.global_position+Vector3.UP*1.52
		elif _id=="travelling811":
			if _scene.s.hour>=8. and _scene.s.hour<18.:_data.action="unload"
		elif _activity!="" and not _moving:_data.action=_activity
	_style.update(a,dt,_data)

func present(a,dt:float,moving:bool,attack:float):
	if _previous_body!=a.body.get_instance_id():_bind(a)
	var reduced:bool=not _scene.s.get("outdoor_detail",true)
	if _hero:
		# The hero's original locomotion already receives collision-resolved distance.
		a._native_pose813(dt,moving,attack)
		_context(a,dt,attack,reduced,false)
		return
	var p:=Vector2(a.position.x,a.position.z)
	var dist:float=p.distance_to(_scene.a)
	if _id=="postkahn":dist=_scene.flat(a.global_position).distance_to(_scene.a)
	var talk:bool=_scene.menu=="dialog" and _scene.near==_id
	lod=0 if talk or a.kind=="theo" or attack>.001 else _band(dist,reduced)
	var length_m:=_pos.distance_to(p)
	_pos=p
	var cutoff:=maxf(.58,dt*(20. if _beast else 6.))
	var skip:=_first or not is_finite(length_m) or length_m>cutoff or dt>.29
	_data.teleport=skip
	if skip:
		if not _first:resets+=1
		length_m=0.
		_debt=0.
		_travel=0.
		_closing=0.
		if _feet!=null:_feet.reset()
		a.pace=0.
	_moving=length_m>.00001
	if _moving:_closing=.31
	else:_closing=maxf(0.,_closing-dt)
	_travel+=length_m
	_debt+=dt
	_phase+=TAU*length_m/_stride
	# Do not decimate windups, contact, abrupt relocations, or a talking character.
	_interval=0. if lod==0 else (1./30. if lod==1 else 1./16.)
	if not _moving and _closing==0. and not talk and a.kind!="theo" and attack<=0.:
		if lod>0:_interval=1./(12. if lod==1 else 7.)
		elif dist>10. or reduced:_interval=1./(18. if dist>16. else 30.)
	# Stagger distant updates by stable actor phase, while accounting for all travel.
	if skip or _interval!=_cadence:
		_cadence=_interval
		_due=_interval*(.2+.8*_offset/TAU)
	else:
		_due-=dt
		if _due>.000001:return
		_due=maxf(0.,_due+_interval)
	_first=false
	poses+=1
	var elapsed:=_debt
	_debt=0.
	var travelled:=_travel
	_travel=0.
	var walking:=travelled>.00001
	var speed:=travelled/maxf(elapsed,.00001)
	var weight:=smoothstep(.0,.85,speed) if not _beast else smoothstep(.0,.54,speed)
	a.pace=lerpf(a.pace,weight,1.-exp(-elapsed*(14. if walking else 19.)))
	if a.pace<.0005:a.pace=0.
	a.step=_phase
	driving=true
	a._native_pose813(elapsed,walking,attack)
	driving=false
	if _feet!=null:
		var high:=13. if reduced else 22.
		var blend:=1.-smoothstep(high-4.,high,dist)
		if blend>0.:
			_feet.update(a,elapsed,_phase,travelled,_stride,a.pace,blend)
		else:
			if _feet._ready:
				_feet.reset()
				a.body.rotation.y=0.
				a.rig.lfoot.rotation=Vector3.ZERO
				a.rig.rfoot.rotation=Vector3.ZERO
	_context(a,elapsed,attack,reduced,talk)

func support()->int:
	return _feet.support() if _feet!=null else -1

func phase()->float:return _phase
