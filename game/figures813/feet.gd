extends RefCounted
## Analytic two-link leg. Stance contacts stay in world space, including during dialogue.
## The soles have a dedicated pivot on the standard civilian rig.
const DUTY=.535
var _feet:Array=[]
var _body_id:=0
var _halt:=0.
var _walking:=false
var _stopping:=false
var _support:=-1
var _strength:=0.
var _turn:=0.
var _yaw:=0.
var _ready:=false

func reset():
	_feet.clear()
	_support=-1
	_stopping=false
	_walking=false
	_strength=0.
	_halt=0.
	_body_id=0
	_ready=false

func _bind(a):
	reset()
	_body_id=a.body.get_instance_id()
	_yaw=a.rotation.y
	for k in ["r","l"]:
		var leg=a.rig[k+"leg"]
		var shin=a.rig[k+"shin"]
		var sole=a.rig[k+"foot"]
		var p:Vector3=leg.position+shin.position+sole.position
		_feet.append({"leg":leg,"shin":shin,"foot":sole,"neutral":p,
			"upper":shin.position.length(),"lower":sole.position.length(),
			"planted":false,"point":Vector3.ZERO,"yaw":0.,"last":Vector3.INF,
			"stop":Vector3.ZERO,"from_yaw":0.,"swing":Vector3.INF,"takeoff":.0,"last_yaw":0.})
	_ready=true

func _cycle(phase:float,index:int)->float:
	return fposmod(phase/TAU-.25+.5*index,1.)

func _solve(f:Dictionary,local:Vector3,yaw:float):
	var top:Node3D=f.leg
	var shin:Node3D=f.shin
	var foot:Node3D=f.foot
	var u:float=f.upper
	var l:float=f.lower
	var v:Vector3=local-top.position
	var d:=clampf(v.length(),absf(u-l)+.0001,u+l-.00001)
	var axis:=v.normalized()
	var forward:=Vector3.FORWARD.slide(axis).normalized()
	var along:float=(u*u-l*l+d*d)/(2.*d)
	var knee:=axis*along+forward*sqrt(maxf(0.,u*u-along*along))
	var upper:=Basis(Quaternion(shin.position.normalized(),knee.normalized()))
	var lower:=Basis(Quaternion(foot.position.normalized(),(axis*d-knee).normalized()))
	top.basis=upper
	shin.basis=upper.transposed()*lower
	foot.basis=lower.transposed()*Basis(Vector3.UP,yaw)

func _land(a,phase:float):
	_support=0 if _cycle(phase,0)<DUTY else 1
	_stopping=true
	_halt=0.
	for foot in _feet:
		foot.stop=foot.last if foot.last.is_finite() else foot.foot.global_position
		foot.from_yaw=foot.last_yaw
		foot.planted=false

func update(a,dt:float,phase:float,travel:float,stride:float,pace:float,weight:float):
	if _body_id!=a.body.get_instance_id():_bind(a)
	if not _ready:return
	var moving:=travel>.00001
	var step_scale:float=maxf(.01,a.body.global_basis.y.length())
	var yaw:float=a.global_rotation.y
	_yaw=lerp_angle(_yaw,yaw,1.-exp(-dt*(13. if moving else 7.3)))
	_turn=angle_difference(yaw,_yaw)
	a.body.rotation.y=_turn
	var facing:float=a.body.global_rotation.y
	var rot:=Basis(Vector3.UP,facing)
	var ground:Vector3=a.global_position
	if not moving and _walking:_land(a,phase)
	var rising:=moving and not _walking
	if moving:_stopping=false
	_walking=moving
	_strength=move_toward(_strength,1. if moving else 0.,dt*6.5)
	if not moving and not _stopping:
		a.body.position.y=0.
		for f in _feet:
			f.foot.rotation=Vector3.ZERO
			f.shin.rotation=Vector3.ZERO
			f.leg.rotation=Vector3.ZERO
			f.last=f.foot.global_position
			f.last_yaw=f.foot.global_rotation.y
		return
	if _stopping:_halt+=dt
	var targets:Array[Vector3]=[]
	var yaw_targets:Array[float]=[]
	var y_shift:float=-.017-.018*absf(sin(phase))*pace
	if _stopping:y_shift*=1.-.52*smoothstep(0.,.235,_halt)
	for i in 2:
		var f:Dictionary=_feet[i]
		var cycle:=_cycle(phase,i)
		var sole:Vector3=f.neutral
		var point:=ground+rot*(sole*step_scale)
		var toe_yaw:=facing
		if _stopping:
			var t:=smoothstep(.0,.235,_halt)
			if i==_support:
				point=f.stop
				toe_yaw=f.from_yaw
			else:
				point=f.stop.lerp(point,t)
				point.y+=sin(t*PI)*.048*step_scale
				toe_yaw=lerp_angle(f.from_yaw,facing,t)
		else:
			var half_len:=.5*DUTY*stride
			var reach:=clampf(.55+_strength*.45,0.,1.)
			if cycle<DUTY:
				point+=rot.z*(cycle*stride-half_len)*reach
				if not f.planted:
					f.point=f.last if rising and f.last.is_finite() else point
					f.yaw=f.foot.global_rotation.y if rising and f.last.is_finite() else facing
				f.planted=true
				if f.point.distance_squared_to(point)>.20*step_scale*step_scale:
					f.point=point
					f.yaw=facing
				point=f.point
				toe_yaw=f.yaw
			else:
				var lift_off:bool=f.planted or rising
				f.planted=false
				var t:float=(cycle-DUTY)/(1.-DUTY)
				# At liftoff and landing the sole has zero velocity in the world.
				var z:float=half_len+stride*((1.-DUTY)*t-t*t*(3.-2.*t))
				point+=rot.z*z*reach
				point.y+=.105*step_scale*sin(PI*t)*sin(PI*t)*reach
				if lift_off:
					f.takeoff=t
					f.swing=f.last-point if f.last.is_finite() else Vector3.ZERO
				if f.swing.is_finite():
					var carry:=1.-smoothstep(f.takeoff,minf(1.,f.takeoff+.61),t)
					point+=f.swing*carry
		var target:Vector3=(rot.transposed()*(point-ground))/step_scale
		var hip:Vector3=f.leg.position
		var horizontal:=Vector2(target.x-hip.x,target.z-hip.z).length_squared()
		y_shift=minf(y_shift,target.y-hip.y+sqrt(maxf(.12,pow(f.upper+f.lower-.002,2)-horizontal)))
		f.last=point
		targets.append(target)
		yaw_targets.append(angle_difference(facing,toe_yaw))
	a.body.position.y=clampf(y_shift,-.219,.004)*a.body.scale.y
	# Lower detail blends towards the same phase on the original articulated rig.
	for i in 2:
		var f:Dictionary=_feet[i]
		var original_hip:Basis=f.leg.basis
		var original_knee:Basis=f.shin.basis
		_solve(f,targets[i]-Vector3.UP*(a.body.position.y/a.body.scale.y),yaw_targets[i])
		if weight<.999:
			f.leg.basis=original_hip.slerp(f.leg.basis,weight)
			f.shin.basis=original_knee.slerp(f.shin.basis,weight)
			f.foot.basis=Basis.IDENTITY.slerp(f.foot.basis,weight)
		f.last=f.foot.global_position
		f.last_yaw=f.foot.global_rotation.y

func support()->int:
	return _support if _stopping else (0 if _feet.size()==2 and _feet[0].planted else 1)
