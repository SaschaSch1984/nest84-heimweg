extends RefCounted
## Per-actor overlay. Call after the original pose, never from combat or AI.
const Face=preload("res://figures813/people_face.gdshader")
const Weave=preload("res://figures813/people_weave.gdshader")
const Parcel=preload("res://figures813/people_parcel.gd")
const Portrait812=preload("res://portrait812.gdshader")
const Tailoring812=preload("res://tailoring812.gdshader")
const CIVIL=0
const WATCH=1
const TRADER=2
const CRAFT=3
const WAYFARER=4
const HOUSE=5
const COUNTER=6
const TINT=[Vector3(1.,.992,.978),Vector3(.948,1.,1.072),Vector3(1.05,1.005,.963),
	Vector3(1.043,.97,.935),Vector3(.959,1.024,.982),Vector3(1.034,.962,1.013),Vector3(1.025,.994,.945)]
const NAP=[.76,.36,.25,.88,.86,.27,.39]
const RIGHT_HAND=Vector3(.056,-.551,-.16)
const LEFT_HAND=Vector3(-.056,-.551,-.16)
static var _cloth_cache:Dictionary={}
var _owner:Node3D
var _body:Node3D
var _id:=""
var _role:=CIVIL
var _variant:=0
var _phase:=0.
var _age:=0.
var _talk:=0.
var _follow:=0.
var _yaw:=0.
var _pitch:=0.
var _iris:=0.
var _carry:=0.
var _work:=0.
var _unload_time:=0.
var _fine:=-1
var _face:ShaderMaterial
var _cloth:ShaderMaterial
var _coat_parts:Array[MeshInstance3D]=[]
var _parcel:MeshInstance3D
var _head:MeshInstance3D
var _chest:MeshInstance3D
var _left:MeshInstance3D
var _right:MeshInstance3D
var _player:=false
var _base:Array[Vector3]=[]
var _posed:Array[Vector3]=[]
var _bones:Array[MeshInstance3D]=[]
var _last_expression:=Vector4.INF

static func _category(actor,id:String,role:String)->int:
	# The four named guild members reuse everyday models but keep their own role.
	if id in ["bridge811","patrol811","sigel8132"]:return WATCH
	if id in ["sigel8133","sigel8134","sigel8135"]:return WAYFARER
	if id=="travelling811":return TRADER
	if actor.kind in ["smith","hasko","rike","elin"]:return CRAFT
	if actor.kind in actor.HOUSE or actor.ghoul:return HOUSE
	if actor.kind in ["mira","jorin","innkeeper"]:return COUNTER
	if actor.kind in ["ally0","ally1","ally2","hero"]:return WAYFARER
	if role.contains("wache"):return WATCH
	return CIVIL

static func _weave(role:int,tone:int,fine:bool)->ShaderMaterial:
	var key:=role*8+tone*2+int(fine)
	if not _cloth_cache.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=Weave
		var variation:=float(tone)-1.5
		mat.set_shader_parameter("dye",TINT[role]+Vector3(.012,-.004,-.012)*variation)
		mat.set_shader_parameter("nap",NAP[role])
		mat.set_shader_parameter("bias",float(tone)*.239)
		mat.set_shader_parameter("fine",fine)
		_cloth_cache[key]=mat
	return _cloth_cache[key]

func _bind(actor,id:String,role:String):
	_owner=actor
	_body=actor.body
	_id=id
	_player=actor.kind=="hero"
	_role=_category(actor,id,role.to_lower())
	var seed_id:int=(id+"."+str(actor.kind)+"."+str(actor.heritage)).hash()
	_variant=posmod(seed_id,4)
	_phase=TAU*posmod(seed_id,991)/991.
	_head=actor.rig.head
	_chest=actor.rig.trunk
	_right=actor.rig.rarm
	_left=actor.rig.larm
	_bones=[_chest,_head,_right,_left]
	for part in _bones:
		_base.append(part.rotation)
		_posed.append(part.rotation)
	for k in actor.rig:
		var part=actor.rig[k]
		if not part is MeshInstance3D or not part.mesh or part.material_override:continue
		if part.mesh.get_surface_count()!=1:continue
		var mat=part.mesh.surface_get_material(0)
		if not mat is ShaderMaterial:continue
		if part==_head and mat.shader==Portrait812:
			_face=ShaderMaterial.new()
			_face.shader=Face
			var height:float={"mira":.186,"jorin":.170,"hero":.190}.get(actor.kind,.229)
			_face.set_shader_parameter("origin_y",height)
			_face.set_shader_parameter("fiber_phase",_phase)
			part.material_override=_face
		elif not _player and mat.shader==Tailoring812:
			_coat_parts.append(part)
	# Preserve existing gear children and their materials. Only the trader gets cargo.
	if _role==TRADER and actor.kind in ["man","woman"]:
		_parcel=MeshInstance3D.new()
		_parcel.name="Fracht813"
		_parcel.mesh=Parcel.mesh()
		_parcel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_parcel.visible=false
		_chest.add_child(_parcel)

func _detail(fine:bool):
	if _fine==int(fine):return
	_fine=int(fine)
	if _face!=null:_face.set_shader_parameter("fine",fine)
	if _coat_parts.is_empty():return
	var next=_weave(_role,_variant,fine)
	for part in _coat_parts:
		if part.material_override==_cloth:part.material_override=next
	_cloth=next

func _eyes(dt:float,target:Variant,strength:float,elapsed:float,pose_allowed:=true):
	# A quick eye movement precedes the smooth turn of the head and shoulders.
	var yaw:=0.
	var pitch:=0.
	var focus:=0.
	var towards:=0.
	if target is Vector3 and target.is_finite() and _owner.is_inside_tree():
		var diff:Vector3=target-_head.global_position
		var dist:=diff.length()
		if dist>.1 and dist<9.:
			var local:=_owner.global_basis.orthonormalized().transposed()*diff
			var angle:=atan2(-local.x,-local.z)
			focus=strength*(1.-smoothstep(3.,7.,dist))*(1.-smoothstep(1.47,2.38,absf(angle)))
			yaw=clampf(angle,-.77,.77)
			pitch=clampf(atan2(local.y,Vector2(local.x,local.z).length()),-.28,.24)
			towards=clampf(-angle*1.1,-1.,1.)*focus
	var f:=1.-exp(-dt*7.7)
	_follow=lerpf(_follow,focus,f)
	_yaw=lerpf(_yaw,yaw,f)
	_pitch=lerpf(_pitch,pitch,f)
	_iris=lerpf(_iris,towards,1.-exp(-dt*18.6))
	if absf(_iris)<.0001 and towards==0.:_iris=0.
	if _follow<.0001 and focus==0.:_follow=0.
	if pose_allowed and not _player and _follow>.001:
		_chest.rotation.y=lerpf(_chest.rotation.y,_yaw*.22,_follow)
		_head.rotation.y=lerpf(_head.rotation.y,_yaw-_chest.rotation.y,_follow)
		_head.rotation.x=lerpf(_head.rotation.x,_pitch,_follow*.66)
	if _face==null:return
	var cycle:=4.14+.27*_variant
	var beat:=fposmod(elapsed+_phase,cycle)
	var blink:=smoothstep(.0,.065,beat)*(1.-smoothstep(.084,.195,beat))
	var spoken:=smoothstep(.04,.77,sin(elapsed*3.2+_phase)+.46)
	var jaw:=_talk*spoken*(.52+.34*sin(elapsed*18.)+.13*cos(elapsed*29.))
	var expression:=Vector4(blink,.0036*_iris,jaw,_talk)
	if expression!=_last_expression:
		_face.set_shader_parameter("expression",expression)
		_last_expression=expression

func _watch(pace:float,t:float):
	# The pennant, shield, helmet and polearm belong to roadcart811.
	# Here the guard carries their weight, suppressing the town wave.
	var gait:=sin(_owner.step)*pace
	var lift:=.017*sin(t*2.15)
	_chest.rotation.z+=.017+.011*gait
	_right.rotation=Vector3(.084+lift-.061*gait,.032,.069)
	_left.rotation=Vector3(.273+.089*gait-lift,-.031,-.112)
	_head.rotation.x+=.018*_talk
	_head.rotation.y+=.054*(1.-_follow)*(1.-pace)*sin(t*1.17)

func _unload(dt:float):
	if not is_instance_valid(_parcel):return
	_parcel.visible=_carry>.15
	if _carry<.001:return
	_unload_time+=dt
	var t:=fposmod(_unload_time,5.25)
	# Lift with a slow catch at the top, then lower the parcel under control.
	var lift:=smoothstep(.18,1.43,t)*(1.-smoothstep(2.17,3.54,t))
	var lean:=1.-lift
	var turn:=smoothstep(.74,2.05,t)*(1.-smoothstep(3.43,4.92,t))
	var grip:=_carry
	_chest.rotation=_chest.rotation.lerp(Vector3(-.324*lean-.036,-.32+.625*turn,.038*lift),grip)
	_head.rotation.x=lerpf(_head.rotation.x,-.131-.069*lift,grip)
	_head.rotation.y=lerpf(_head.rotation.y,.076-.187*turn,grip)
	var elbow:=1.207-.256*lean
	_right.rotation=_right.rotation.lerp(Vector3(elbow,.104,-.041),grip)
	_left.rotation=_left.rotation.lerp(Vector3(elbow,-.104,.041),grip)
	var r:=_right.transform*RIGHT_HAND
	var l:=_left.transform*LEFT_HAND
	var side:=l.direction_to(r)
	var up:=_chest.basis.inverse()*Vector3.UP
	var depth:=side.cross(up).normalized()
	var scale_factor:=smoothstep(.15,.83,grip)
	if _parcel.visible:
		_parcel.transform=Transform3D(Basis(side*r.distance_to(l)/.508,depth.cross(side),depth)*scale_factor,(r+l)*.5)

func _craft(t:float):
	# A hammer is only present on the two original smith rigs.
	var phase:=fposmod(t,2.64)
	if _owner.kind in ["hasko","smith"]:
		var wind:=smoothstep(.04,.79,phase)*(1.-smoothstep(.83,1.072,phase))
		var rebound:=smoothstep(1.072,1.21,phase)*(1.-smoothstep(1.21,1.51,phase))
		var hit:=smoothstep(.84,1.07,phase)*(1.-smoothstep(1.09,1.66,phase))
		_chest.rotation=_chest.rotation.lerp(Vector3(-.125+.104*wind-.128*hit,-.117+.28*wind-.081*hit,.069*hit),_work)
		_right.rotation=_right.rotation.lerp(Vector3(.568+1.143*wind+.197*rebound,.043+.063*wind,.076+.14*wind),_work)
		_left.rotation=_left.rotation.lerp(Vector3(.536-.123*hit,-.025,-.093),_work)
		_head.rotation.x=lerpf(_head.rotation.x,-.218-.054*wind+.085*hit,_work)
	elif _owner.kind in ["man","woman","father","mother","youth","maid","rike","elin"]:
		# Fold and inspect goods. Other authored occupations keep their own tools.
		var reach:=smoothstep(.13,.96,phase)*(1.-smoothstep(1.47,2.53,phase))
		var pull:=smoothstep(.55,1.54,phase)*(1.-smoothstep(1.57,2.57,phase))
		_chest.rotation.x=lerpf(_chest.rotation.x,-.112-.136*reach,_work)
		_left.rotation=_left.rotation.lerp(Vector3(.67+.39*pull,-.176,.113),_work)
		_right.rotation=_right.rotation.lerp(Vector3(.67+.61*reach,.12+.12*pull,-.116),_work)
		_head.rotation.x=lerpf(_head.rotation.x,-.169-.082*reach,_work)

func update(actor,delta:float,ctx:Dictionary):
	if not is_instance_valid(actor) or not is_finite(delta) or delta<0.:return
	if not ("heritage" in actor and "rig" in actor and "ghoul" in actor):return
	if not actor.rig.has_all(["head","trunk","rarm","larm"]):return
	if actor.kind in ["goblin","skeleton","wraith","armor","crossbow","asgardfight","boss","titan"]:return
	var id:String=ctx.get("id",actor.kind)
	if _owner!=actor or _body!=actor.body or _id!=id:
		detach()
		_bind(actor,id,ctx.get("role",""))
	var lod:int=ctx.get("lod",0)
	_detail(lod==0 and not ctx.get("reduced",false))
	var dt:=minf(delta,.5)
	if ctx.get("paused",false):return
	_age+=dt
	# Combat keys and the player's wardrobe own all arm, jaw and hand transforms.
	if _player:
		_eyes(dt,Vector3.INF,0.,_age)
		return
	var pace:=clampf(ctx.get("pace",actor.pace),0.,1.)
	var rest:=1.-pace
	var action:String=ctx.get("action","")
	var attention:=action=="talk"
	var craft:bool=action=="craft" or (action=="" and actor.kind in ["hasko","smith","rike","elin"])
	var lifting:=action=="unload" and _role==TRADER
	var f:=1.-exp(-dt*8.4)
	_talk=lerpf(_talk,1. if attention else 0.,f)
	_work=lerpf(_work,rest if craft else 0.,f)
	_carry=lerpf(_carry,rest if lifting else 0.,f)
	if not attention and _talk<.0001:_talk=0.
	if not lifting and _carry<.0001:_carry=0.
	if not craft and _work<.0001:_work=0.
	# A zero-duration redraw may follow the same stock pose twice.
	# Stock NPC poses only reset the left shoulder's X and Z channels,
	# and a seated chest only has an authored X. Keep unkeyed axes clean.
	if _left.rotation.y==_posed[3].y:_left.rotation.y=_base[3].y
	if actor.seated:
		if _chest.rotation.y==_posed[0].y:_chest.rotation.y=_base[0].y
		if _chest.rotation.z==_posed[0].z:_chest.rotation.z=_base[0].z
	for i in 4:
		if _bones[i].rotation==_posed[i]:_bones[i].rotation=_base[i]
		_base[i]=_bones[i].rotation
	var t:=_age+_phase
	var pose_allowed:bool=ctx.get("attack",0.)<=0.
	_eyes(dt,ctx.get("look",Vector3.INF),1. if attention else .64*rest,_age,pose_allowed)
	if pose_allowed:
		if _role==WATCH:_watch(pace,t)
		if _work>.001:_craft(t)
		if _role==TRADER:_unload(dt)
		if not actor.seated and _work<.1 and _carry<.1:
			var idle:=rest*(1.-_talk)
			_chest.rotation.z+=idle*.013*sin(t*1.39)
			_head.rotation.x+=idle*.022*sin(t*2.34)
			if _role in [HOUSE,WAYFARER]:
				_chest.rotation.x+=.027*idle
				_head.rotation.y+=.087*idle*(1.-_follow)*smoothstep(.52,.98,cos(t*.87))
		if _talk>.001:
			var nod:=smoothstep(.51,.97,cos(_age*3.41+_phase))
			_head.rotation.x-=_talk*.072*nod
			if _role==CIVIL and actor.kind in ["man","woman","father","mother","youth","maid"]:
				_left.rotation.x+=.303*nod*_talk*rest
	elif is_instance_valid(_parcel):_parcel.visible=false
	for i in 4:_posed[i]=_bones[i].rotation

func detach():
	for i in _bones.size():
		if is_instance_valid(_bones[i]) and _bones[i].rotation==_posed[i]:_bones[i].rotation=_base[i]
	if is_instance_valid(_parcel):_parcel.free()
	if is_instance_valid(_head) and _head.material_override==_face:_head.material_override=null
	for part in _coat_parts:
		if is_instance_valid(part) and part.material_override==_cloth:part.material_override=null
	_coat_parts.clear()
	_bones.clear()
	_base.clear()
	_posed.clear()
	_owner=null
	_body=null
	_head=null
	_chest=null
	_left=null
	_right=null
	_parcel=null
	_face=null
	_cloth=null
	_last_expression=Vector4.INF
	_fine=-1
	_age=0.
	_yaw=0.
	_pitch=0.
	_iris=0.
	_follow=0.
	_work=0.
	_talk=0.
	_carry=0.
	_unload_time=0.
