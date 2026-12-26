extends RefCounted
## Pure presentation layer. The common gait driver supplies a single distance phase.
## No authority over actor position, collision, clocks, combat, AI, world or saves.
const MARK=preload("res://figures813/beasts_mark.gdshader")
const OLD=["horse","theo","wolf","spirit","slime","dragon","hatchling","drake","goblin","skeleton","wraith","boss","titan"]
const SOFT=[1,2,3,5,6,13,19,20,24]
const AIR=[4,8,15,16,17,18,21,23,37,40,43,58,68,73,75,84,85,86,87,89,90,91,92,93,96,99]
const HEAVY=[59,64,67,71,72,74,80,81,82,83,95,97,100]
const SMALL=[51,52,54,55,69]
const LIGHT_FRAME=[26,27,28,30,33,36,37,39,40,43]
const TOPS=["torso","trunk","chest","belly","mantle","root","thorax","relic","head","face","skull"]

var _body:Node3D
var _key:=""
var _species:=0
var _stamp:MeshInstance3D
var _rank:=0
var _coverage:=1.
var _sign:=1.
var _injury:=0.
var _escape:=0.
var _weight:=1.
var _residual:=0.
var _elapsed:=0.
var _last_pace:=0.
var _parts:Array[Node3D]=[]
var _clean:Array[Transform3D]=[]
var _applied:Array[Transform3D]=[]

static func handles(actor)->bool:
	return actor.kind in OLD or "food_species" in actor

static func _number(actor)->int:
	return int(actor.food_species.right(3)) if "food_species" in actor else 0

static func stride(actor)->float:
	# Ground distance spanned by one full animator cycle. Stock horse consumes
	# step * .906, so its physical 2.45 m trot corresponds to 2.22 m here.
	var n:=_number(actor)
	if n==0:
		match actor.kind:
			"horse":return 2.22
			"theo":return .94
			"wolf","spirit":return 1.65
			"slime":return 1.06
			"dragon","drake","hatchling":return maxf(.77,2.52*actor.size)
			"goblin":return 1.08
			"skeleton":return 1.51
			"wraith":return 2.14
			"boss","titan":return 1.92*actor.size
		return 1.54
	if n in AIR:return 2.18
	if n in SOFT:return 1.63 if n in [20,24] else 1.08
	if n<=25:return 1.21
	if n<=50:
		if n in [45,46,47,48,50]:return 2.31
		if n in LIGHT_FRAME:return 1.22
		return 1.81
	if n in SMALL:return 1.02
	if n in HEAVY:return 2.07
	if n==88 or n==98:return 1.17
	return 1.51

func _touch(limb:Node3D):
	_parts.append(limb)
	_clean.append(limb.transform)

func _restore():
	# A fresh stock pose wins. If nothing re-posed a part, remove only our last
	# adjustment. This also makes repeated presentation calls non-additive.
	for i in _applied.size():
		var limb:=_parts[i]
		if is_instance_valid(limb) and limb.transform.is_equal_approx(_applied[i]):
			limb.transform=_clean[i]
	_parts.clear()
	_clean.clear()
	_applied.clear()

func detach():
	_restore()
	if is_instance_valid(_stamp):_stamp.free()
	_stamp=null
	_body=null
	_rank=0
	_key=""
	_last_pace=0.
	_injury=0.
	_escape=0.
	_residual=0.
	_elapsed=0.
	_weight=1.

func _mark(actor,rank:int):
	if rank==_rank:return
	if is_instance_valid(_stamp):_stamp.free()
	_stamp=null
	_coverage=1.
	_rank=rank
	if rank==0:return
	var host:MeshInstance3D
	for name in TOPS:
		var candidate=actor.rig.get(name)
		if candidate is MeshInstance3D and candidate.mesh!=null:
			host=candidate
			break
	if host==null:return
	var box:AABB=host.mesh.get_aabb()
	var surface:=ShaderMaterial.new()
	surface.shader=MARK
	surface.set_shader_parameter("anchor",box.get_center())
	surface.set_shader_parameter("bounds",(box.size*.5).max(Vector3.ONE*.012))
	surface.set_shader_parameter("relief",clampf(.004*box.size.length(),.0025,.010))
	surface.set_shader_parameter("sign_x",_sign)
	surface.set_shader_parameter("rank",rank)
	surface.set_shader_parameter("plated",_species in HEAVY or actor.kind in ["skeleton","titan"] or actor.kind.ends_with("/iron"))
	_stamp=MeshInstance3D.new()
	_stamp.name="RivalKerbe813"
	_stamp.mesh=host.mesh
	_stamp.material_override=surface
	_stamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(_stamp)

func _soft(phase:float,pace:float,hit:float,breath:float,weight:float):
	# A single ballistic arc per interval. Take-off and landing have dedicated
	# compression windows. A damped recoil decays even if the actor stops.
	var p:=fposmod(phase/TAU,1.)
	var u:=clampf((p-.14)/.70,0.,1.)
	var flight:=4.*u*(1.-u)
	var contact:=1.-smoothstep(.0,.145,absf(p-.895))
	var prep:=1.-smoothstep(.0,.092,absf(p-.078))
	var spring:=_residual*exp(-8.*_elapsed)*cos(21.*_elapsed)
	var stretch:=1.+.031*breath+pace*(.129*flight-.173*contact-.094*prep)-spring
	var squish:=clampf(stretch-.18*hit,.65,1.31)
	var size:=1.
	if _species==5:size=.94
	elif _species==20:size=1.35
	var radial:=size/sqrt(squish)
	_touch(_body)
	var peak:=.19*pace*(1.-.36*_injury)
	var target_y:=size*(peak*flight+(.181*hit if _species!=0 else 0.))
	_body.position.y=lerpf(_body.position.y,target_y,weight)
	_body.scale=_body.scale.lerp(Vector3(radial,squish*size,radial),weight)

func _wild(rig:Dictionary,w:float,p:float,t:float,m:float):
	# Transfer weight between shoulders before changing diagonal support.
	# Shorten one swing on an injured side without altering world velocity.
	var shift:=sin(p-.32)*m
	var recoil:=sin(p*2.-.72)*m
	var torso:Node3D=rig.torso
	var skull:Node3D=rig.skull
	_touch(torso)
	_touch(skull)
	torso.rotation.z+=w*(shift*.048+_injury*_sign*.043)
	torso.rotation.x+=w*(recoil*.027-.116*_escape-.035*_injury+.016*sin(t*2.35))
	skull.rotation.z-=.046*w*shift
	skull.rotation.x+=w*(.051*recoil+.083*_escape-.118*_injury)
	skull.rotation.y+=_sign*w*.274*_escape*pow(maxf(0.,sin(t*3.1)),4.)
	if _injury>.01 and rig.has("leg0"):
		var leg:Node3D=rig.leg0 if _sign<0. else rig.leg1
		_touch(leg)
		leg.rotation.x*=1.-w*_injury*.26

func _clan(rig:Dictionary,w:float,p:float,t:float,m:float):
	var giant:=_species in HEAVY
	var quick:=_species in SMALL
	var torso:Node3D=rig.chest
	var head:Node3D=rig.face
	_touch(torso)
	_touch(head)
	var turn:=sin(p-.19)*m
	var roll:=.062 if giant else (.107 if quick else .034)
	var pitch:float=(.075 if quick else .016)*m+.092*_escape+.047*_injury
	torso.rotation.z+=w*(roll*turn+.073*_injury*_sign)
	torso.rotation.x-=pitch*w
	torso.rotation.y+=w*.097*turn if giant else w*.037*turn
	head.rotation.z-=w*turn*roll*.78
	head.rotation.x+=w*(pitch*.53-.135*_injury)
	head.rotation.y+=w*_sign*_escape*.45*pow(maxf(sin(t*2.84),0.),4.)
	if giant or quick:
		_touch(_body)
		_body.position.y+=w*m*(.049 if quick else -.024)*absf(sin(p))
		for key in ["leg1","leg-1"]:
			var leg:Node3D=rig[key]
			_touch(leg)
			leg.rotation.x*=1.+w*(-.12 if giant else .105)

func _legacy(actor,w:float,p:float,t:float,m:float):
	var rig:Dictionary=actor.rig
	if not rig.has("head") or not rig.has("trunk"):return
	var trunk:Node3D=rig.trunk
	var head:Node3D=rig.head
	_touch(trunk)
	_touch(head)
	var phase:=p*.906 if actor.kind=="horse" else p
	var swing:=sin(phase-.33)*m
	var stride_pitch:=sin(2.*phase-.76)*m
	match actor.kind:
		"horse":
			trunk.rotation.x+=w*.034*stride_pitch
			head.rotation.x-=w*.048*stride_pitch
		"theo":
			head.rotation.x+=w*(.043*stride_pitch+.022*sin(4.2*t))
			trunk.rotation.z+=w*.021*swing
			# The ears keep listening while the paws stay planted. Complementary
			# axes prevent a flat interval at either turning point.
			for side in [-1,1]:
				var ear:Node3D=rig["ear"+str(side)]
				_touch(ear)
				var flutter:float=t*8.15+float(side)*.43
				var amount:=w*.07*(1.-m)
				ear.rotation.y+=amount*sin(flutter)
				ear.rotation.z+=float(side)*amount*cos(flutter)
		"wolf","spirit":
			trunk.rotation.x+=w*(.057*stride_pitch-.139*_escape)
			head.rotation.z-=w*.071*swing
		"goblin":
			trunk.rotation.z+=w*.115*swing
			head.rotation.z-=w*.079*swing
		"dragon","drake","hatchling":
			trunk.rotation.x+=w*.039*stride_pitch
			head.rotation.x-=w*.024*stride_pitch
		_:
			trunk.rotation.z+=w*.039*swing
			head.rotation.x+=w*.034*stride_pitch
	trunk.rotation.x-=w*.081*_injury
	head.rotation.x-=w*.166*_injury
	head.rotation.y+=w*.214*_escape*_sign*pow(maxf(0.,sin(2.62*t)),4.)

func update(actor,delta:float,ctx:Dictionary):
	if not is_finite(delta) or delta<0. or not is_instance_valid(actor) or not handles(actor) or not is_instance_valid(actor.body):
		detach()
		return
	var uid:String=ctx.get("entity_id","")
	if not is_instance_valid(_body) or _body!=actor.body or _key!=uid:
		detach()
		_key=uid
		_species=_number(actor)
		_body=actor.body
		# Use the existing identity only to choose the scarred side. No RNG.
		_sign=-1. if uid.hash()%2==0 else 1.
	else:_restore()
	var level:int=ctx.get("lod",0)
	var reduced:bool=ctx.get("reduced",false)
	var rank:=clampi(int(ctx.get("rival_rank",1)),1,5) if uid!="" and ctx.get("rival",false) else 0
	_mark(actor,rank)
	if is_instance_valid(_stamp):
		var visible_mark:=level<2 and (not reduced or level==0)
		var coverage:=move_toward(_coverage,1. if visible_mark else 0.,delta*7.)
		if ctx.get("teleport",false):coverage=1. if visible_mark else 0.
		if coverage!=_coverage:
			_coverage=coverage
			_stamp.visible=coverage>.001
			_stamp.material_override.set_shader_parameter("coverage",coverage)
	var pace:=clampf(float(ctx.get("pace",actor.pace)),0.,1.)
	var t:float=ctx.get("clock",actor.clock)
	var phase:float=ctx.get("phase",actor.step)
	var hit:=sin(PI*clampf(float(ctx.get("attack",0.)),0.,1.))
	var cutoff:=clampf(delta,0.,.2)
	var gain:=1.-exp(-cutoff*14.)
	var pain:=clampf(float(ctx.get("wound",0.)),0.,1.)
	if ctx.get("broken",false):pain=maxf(pain,.67)
	elif ctx.get("scar",false):pain=maxf(pain,.10)
	_injury=lerpf(_injury,pain,gain)
	_escape=lerpf(_escape,1. if ctx.get("mode")=="flee" else 0.,gain)
	var target:=0. if level>=2 else (.66 if level==1 or reduced else 1.)
	_weight=move_toward(_weight,target,cutoff*6.)
	if _weight<.0001:return
	if ctx.get("teleport",false) or delta>.25:
		_residual=0.
		_last_pace=pace
	if _last_pace>.72 and pace<=.72 and _elapsed>.16:
		_residual=.107
		_elapsed=0.
	else:_elapsed+=cutoff
	_last_pace=pace
	# Let the original anticipation, hit and recovery curves take precedence.
	var w:=_weight*(1.-smoothstep(.0,.72,hit))
	if w<.0001:return
	if _species in SOFT or actor.kind=="slime":
		_soft(phase,pace,hit,sin(t*3.1),w)
	elif _species==0:
		_legacy(actor,w,phase,t,pace)
	elif _species<=25:
		_touch(_body)
		_body.rotation.z+=w*(.058*_sign*_injury+.027*sin(t*2.3)+.052*pace*sin(phase-.4))
		_body.rotation.x-=w*.092*_escape
	elif _species<=50:
		_wild(actor.rig,w,phase,t,pace)
	elif _species<=75:
		_clan(actor.rig,w,phase,t,pace)
	else:
		var torso:Node3D=actor.rig.torso
		_touch(torso)
		var lean:=.031*sin(t*1.94) if _species in AIR else .068*pace*sin(phase-.29)
		torso.rotation.z+=w*(lean+.053*_sign*_injury)
		torso.rotation.x-=w*(.122*_escape+.049*_injury)
	for part in _parts:_applied.append(part.transform)
