extends RefCounted
## E2 person presentation. E1 filenames retained for UID continuity. Retained by the owner only. No movement or save authority.
const Portrait=preload("res://figures813/e1_portrait.gd")
const Face=preload("res://figures813/e1_face.gdshader")
const Wardrobe=preload("res://figures813/e1_attire.gd")
const Weapon=preload("res://forge810/visual_weapon.gd")
const Weather=preload("res://forge810/visual_weather.gdshader")
const Models=preload("res://arsenal/models.gd")
const Y=Vector3.UP
const Z=Vector3.BACK
var clothes
var face:ShaderMaterial
var _offset:=0.
var _time:=0.
var _chest:Vector3
var _arms:Array[Vector3]=[]
var _presented:=-1
var _last:=Vector4.INF
var _fine:=true
var _meeting:=Vector3.ZERO

const Cache=preload("res://figures813/e2_mesh.gd")
var _scale:=Vector3.ONE
var _height:=.655
var _variants:Array=[]
var _lod:=0

static func prepare():
	Cache.prepare()
	Portrait.prepare()
	Wardrobe.prepare()

static func fetch(a):
	Cache.fetch(a)

static func role_for(a,kind:String,sample:String)->String:
	# The existing ferry pilot is the only person constructed outside make_actor.
	if sample.is_empty():
		if kind=="father" and a.get_parent()!=null and a.get_parent().name==&"Postkahn":return "person"
		return ""
	if kind=="hero":return "hero"
	if sample=="elske" and kind=="woman":return sample
	if sample=="falk" and kind=="man":return sample
	if sample=="borik" and kind=="father":return sample
	if kind in ["elian","alva"]:return "infant"
	if kind in a.VILLAGERS or kind in a.GHOULS or kind in a.LINA or (kind in a.HOUSE and kind not in ["armor","crossbow"]):return "person"
	if kind in ["mira","jorin","smith","innkeeper","ally0","ally1","ally2"]:return "person"
	return ""

static func cradle(a,p:Vector3,c:Color):
	# Swaddling and a soft fringe move on the existing blanket bone.
	for side in [-1,1]:
		var cheek:=p+Vector3(.058*side,.045,-.076)
		a._egg(cheek,.023,.013,.014,Color("f2a17a"),6)
		var ear:=p+Vector3(.106*side,.009,-.008)
		a._egg(ear,.017,.024,.021,Color("edaa7c"),6)
	var hair:=Color("ab673f") if a.kind=="elian" else Color("be9156")
	for i in 4:
		var root:=p+Vector3(.018*i-.038,.090,.042)
		a._rod(root,root+Vector3(.026,.025,-.054),.013,.002,hair,6)
	for i in 3:
		var fold:=Vector3(.0,.6-.01*i,-.064-.036*i)
		a._rod(fold+Vector3(-.12,-.031,.066),fold,.012,.014,c.lightened(.42),6)
		a._rod(fold,fold+Vector3(.141,-.043,-.043),.014,.009,c.lightened(.24),6)

static func portrait(actor,p,eyes,skin,hair,fem):
	Portrait.new().make(actor,p,eyes,skin,hair,fem)

# The weapon builder and this hand use the same local grip axis. Rings stay
# on the proximal phalanx. All geometry is batched into the existing arm.
static func hand(a,p:Vector3,side:Vector3,tone:Color,closed:bool):
	if a.e1_role not in ["hero","falk","borik"]:
		if side.x>0. and a.kind in ["grandpa","grandma","hasko","smith","teren","ally0","ally1","ally2","ravna","liora","oskar","lina2","lina3","lina4","rike","asgardfight"]:
			_grasp(a,p,tone)
			return
		a._egg(p,.035,.057,.048,tone,7)
		for i in 4:
			var start:=p+Z*(.032-.021*i)-Y*.029+side*.014
			var joint:=start-Y*(.048-.003*i)
			a._rod(start,joint,.013,.011,tone,5)
			a._rod(joint,joint-Y*(.033-.003*i)-side*.021,.011,.008,tone.darkened(.04),5)
		a._rod(p+Y*.018-side*.022,p-Z*.05-Y*.023-side*.04,.019,.012,tone,6)
		return
	var rings:Array=a.outfit_data.get("ring_models",[])
	var start:=5 if side.x>0 else 0
	var right:=side.x>0
	var shaft:=Vector3(0,1,-.106).normalized()
	if a.e1_role=="hero" and right:
		var kit:Dictionary=a._kit("weapon")
		if not kit.is_empty():shaft=Weapon.grip_frame(kit.kind).y
		elif a.costume[4]==1:shaft=Vector3(.405,-.49,-.756).normalized()
		elif a.costume[4]==2:shaft=Vector3(.103,.825,-.563).normalized()
		else:shaft=Vector3(.32,-.55,-.77).normalized()
	elif not right:
		shaft=Vector3(0.,.905,-.425).normalized()
		if a.e1_role=="hero":
			shaft=Vector3(-.54,-.411,-.76).normalized() if a._item("offhand") in [2,5] else Y
	if a.e1_role in ["falk","borik"] and not right:
		# The inside of the watch shield is 49 mm outboard of the glove.
		a._rod(p-shaft*.079,p+shaft*.083,.018,.018,Color("57382c"),9)
		for height in [-.079,.083]:
			var anchor:Vector3=p+shaft*height
			a._rod(anchor,anchor+side*.078,.014,.021,Color("ba864a"),8)
	var out:=side.slide(shaft).normalized()
	var curl:=shaft.cross(out).normalized()*side.x
	var palm:=p+out*.027+Y*.006 if closed else p
	a._egg(palm,.035 if closed else .032,.056,.049,tone,9)
	var soft:=tone.darkened(.051)
	for i in 4:
		var w:=.0134-.00075*i
		var root:=p+shaft*(.036-.024*i)+out*.033+curl*.016
		var joint:=root+curl*.023-out*.025
		var mid:=joint-out*.03-curl*.007
		var tip:=mid-curl*.025-out*.006
		if not closed:
			var size:float=[.079,.089,.084,.066][i]
			root=p+Z*(.032-.021*i)-Y*.029+side*.014
			joint=root-Y*size*.48-Z*(.006-.003*i)
			mid=joint-Y*size*.33-side*(.012+.002*i)
			tip=mid-Y*size*.19-side*.013
		a._rod(root,joint,w,w,tone,7)
		a._egg(joint,w,w,w,tone.lightened(.058),6)
		a._rod(joint,mid,w,w*.89,soft,7)
		a._egg(mid,w*.91,w*.94,w*.94,tone,5)
		a._rod(mid,tip,w*.86,w*.69,tone,6)
		a._egg(tip,w*.69,w*.7,w*.69,tone,5)
		if rings.size()==10:Models.finger(a,rings[start+1+i],root,joint,side,w)
	var base:=p+Y*.026-side*.021
	var knuckle:=base-Z*.041-Y*.021-side*.015 if not closed else p+shaft*.034-curl*.033-out*.009
	var tip:=knuckle-Z*.015-Y*.033 if not closed else p+shaft*.016-curl*.012-out*.032
	a._rod(base,knuckle,.019,.016,tone,8)
	a._rod(knuckle,tip,.016,.013,tone,7)
	a._egg(tip,.013,.013,.013,tone,6)
	if rings.size()==10:Models.finger(a,rings[start],base,knuckle,-side+Y*.23,.019)

# Follow the shafts authored in actors.gd, including the offset of the hammer.
static func _grasp(a,p:Vector3,tone:Color):
	var axis:=Vector3(0.,1.,-.218)
	if a.kind in ["smith","hasko"]:
		var end:=Vector3(.097,-.274,-.32)*(1.25 if a.kind=="smith" else .88)
		var base:=Vector3(0.,.112,.157)
		axis=base-end
		p+=Geometry3D.get_closest_point_to_segment(Vector3.ZERO,base,end)
	elif a.kind in ["grandpa","grandma"]:
		axis=Vector3(0.,.861,.142)
		p.z-=.019
	elif a.kind in ["teren","ally0"]:axis=Vector3(-.148,.674,.708)
	elif a.kind=="ally2":axis=Y
	elif a.kind in ["lina2","lina3","lina4"]:axis=Vector3(.047,1.789,-.252)
	axis=axis.normalized()
	var out:=Vector3.RIGHT.slide(axis).normalized()
	var wrap:=axis.cross(out)
	a._egg(p+.036*out,.031,.053,.051,tone,7)
	for i in 4:
		var c:=p+axis*(.033-.022*i)
		var knuckle:=c+out*.042+wrap*.018
		var joint:=c+out*.008+wrap*.044
		var tip:=c-out*.033+wrap*.027
		a._rod(knuckle,joint,.014,.013,tone,6)
		a._rod(joint,tip,.013,.011,tone.darkened(.04),6)
		a._rod(tip,c-out*.04,.011,.008,tone,5)
	a._rod(p+axis*.041+out*.024-wrap*.022,p+axis*.021-out*.024-wrap*.034,.017,.014,tone,6)

func fit(a):
	var hero:bool=a.e1_role=="hero"
	var h:MeshInstance3D=a.rig.head
	if not hero:
		for node in a.rig.values():
			if node is MeshInstance3D and node.mesh and node.mesh.has_meta(&"e2_mid"):
				var mid=node.mesh.get_meta(&"e2_mid")
				_variants.append([node,node.mesh,mid,node.mesh.get_meta(&"e2_far",mid)])
	var young:bool=a.kind in ["boy","girl","lina1"]
	var teen:bool=a.kind in ["maid","youth","lina2","elou"]
	var build:=.9 if young else (.825 if teen else .747)
	if a.bulky or a.ghoul or a.kind=="oskar":build=.915
	_scale=Vector3(build,build*1.029,build*1.01)
	_height=.685 if hero else (.694 if a.kind in ["mira","jorin"] else (.633 if young else .655))
	_offset=posmod(hash([a.kind,a.e1_role,a.heritage,a.outfit_data.get("portrait",{}).get("face",0)]),991)*TAU/991.
	_chest=a.rig.trunk.position
	_arms=[a.rig.rarm.position,a.rig.larm.position]
	if h.mesh!=null and h.mesh.surface_get_material(0)==a.portrait812:
		face=ShaderMaterial.new()
		face.shader=Face
		face.set_shader_parameter("fine",true)
		face.set_shader_parameter("origin_y",{"hero":.190,"mira":.186,"jorin":.170}.get(a.kind,.229))
		face.set_shader_parameter("fiber_phase",_offset)
		h.material_override=face
	clothes=Wardrobe.new()
	clothes.fit(a)

func _head(a,hero:bool,fine:bool):
	var head:MeshInstance3D=a.rig.head
	var frame:Vector3=a.body.scale if hero else Vector3.ONE
	var profile:Dictionary=a.outfit_data.get("portrait",{})
	var sex:float=.972 if profile.get("sex",0)==1 else 1.
	if profile.get("folk",0)==2:sex*=.951
	var scale_factor:=_scale*sex/frame if hero else _scale
	head.scale=scale_factor/a.rig.trunk.scale
	head.position.y=_height
	if face==null:return
	# Forged kit can apply a blanket weather shader on the following tick.
	# Restore only a portrait surface. Special head armour owns its own finish.
	if head.material_override is ShaderMaterial and head.material_override.shader==Weather:
		head.material_override=face
	if fine!=_fine:
		_fine=fine
		face.set_shader_parameter("fine",fine)
	if not fine:
		if _last!=Vector4.ZERO:
			face.set_shader_parameter("expression",Vector4.ZERO)
			_last=Vector4.ZERO
		return
	var look:=0.
	var talk:=0.
	if a.figures813!=null and a.figures813._style!=null:
		var style=a.figures813._style
		look=style._iris
		talk=style._talk
	if hero:look-=clampf(_meeting.y*1.1,-.62,.62)
	var t:=_time+_offset
	var u:=fposmod(t,3.8+.13*_offset)
	var blink:=smoothstep(.0,.063,u)*(1.-smoothstep(.083,.184,u))
	var breath_pause:=smoothstep(-.25,.44,sin(t*3.23)+.31*cos(t*1.72))
	var voice:=talk*breath_pause
	var listen:=talk*(1.-breath_pause)
	var gaze:=.0039*look+.00061*sin(t*2.7)*(1.-talk)
	var expression:=Vector4(blink,gaze,voice*(.51+.31*sin(19.*t)+.17*cos(26.*t)),voice*.29)
	if not hero:head.rotation.z=.018*listen*sin(2.6*t)
	if _last!=expression:
		face.set_shader_parameter("expression",expression)
		_last=expression

func _approach(a,dt:float,quiet:float):
	# A visible greeting before the original dialogue camera hides the player.
	# Follow an identified person within a natural viewing arc.
	var scene=a.figures813._scene
	var goal:=Vector3.ZERO
	if quiet>.01 and scene.near!="" and scene.near in scene.npcs:
		var actor=scene.npcs[scene.near].ob
		if is_instance_valid(actor) and actor.visible and actor.get("e1_model")!=null and actor.rig.has("head"):
			var delta:Vector3=actor.rig.head.global_position-a.rig.head.global_position
			var local:Vector3=a.global_basis.orthonormalized().transposed()*delta
			var yaw:=atan2(-local.x,-local.z)
			var pitch:=atan2(local.y,Vector2(local.x,local.z).length())
			var strength:=quiet*(1.-smoothstep(.75,1.52,absf(yaw)))*(1.-smoothstep(2.4,3.2,delta.length()))
			goal=Vector3(clampf(pitch,-.13,.14),clampf(yaw,-.56,.56),1.)*strength
	_meeting=_meeting.lerp(goal,1.-exp(-dt*9.))
	if _meeting.z<.0001:_meeting=Vector3.ZERO
	if quiet>0. and _meeting.z>0.:
		var head:Node3D=a.rig.head
		var chest:Node3D=a.rig.trunk
		var attention:=quiet*_meeting.z
		head.rotation.y=head.rotation.y*(1.-attention)+quiet*_meeting.y-attention*chest.rotation.y
		head.rotation.x=head.rotation.x*(1.-attention)+quiet*_meeting.x-attention*chest.rotation.x

func _plant(a,hero:bool,quiet:float):
	# Toe and heel pitch are derived from the current gait. Preserve the
	# weight-bearing foot on dialogue entry and the native strike/ride pose.
	for i in 2:
		var key:="r" if i==0 else "l"
		if not a.rig.has(key+"foot"):continue
		var foot:Node3D=a.rig[key+"foot"]
		var phase:float=a.step+i*PI
		if hero:
			var lift:=maxf(0.,cos(phase))
			var toe:=smoothstep(.12,.95,lift)
			var pitch:=lerpf(-.61,.28,smoothstep(-.31,.84,sin(phase)))*toe
			foot.rotation.x+=a.pace*(.56*lift+pitch)
			# Neutralise the extra native hip rotations at rest.
			foot.rotation.x-=(.051 if i==0 else -.113)*quiet
		elif a.figures813!=null and a.figures813._feet!=null:
			var feet=a.figures813._feet
			if not feet._ready or not feet._walking or feet._feet[i].planted:continue
			var swing:=clampf((feet._cycle(a.step,i)-feet.DUTY)/(1.-feet.DUTY),0.,1.)
			var roll:float=sin(PI*swing)*sin(TAU*swing)
			foot.rotation.x-=.33*roll*a.pace

func present(a,dt:float,attack:float):
	var driver=a.figures813
	var reduced:=false
	var wet:=0.
	var fine:=true
	if driver!=null and dt>0.:
		if a.e1_role!="hero" and _presented==driver.poses:return
		_presented=driver.poses
		# Change mesh references only on the stock driver's hysteretic boundaries.
		if _lod!=driver.lod:
			_lod=driver.lod
			for variant in _variants:
				variant[0].mesh=variant[1+_lod]
		var world=driver._scene
		reduced=not world.s.get("outdoor_detail",true)
		fine=not reduced and driver.lod==0
		wet=float(world.polish.environment.get("wetness",0.)) if world.room=="" else 0.
	_time=a.clock
	var hero:bool=a.e1_role=="hero"
	var r:Dictionary=a.rig
	var chest:Node3D=r.trunk
	var busy:bool=a.mounted or a.tumble_time>=0. or attack>0.
	var quiet:float=(1.-clampf(a.pace,0.,1.)) if not busy else 0.
	# Translation is confined to the upper body and shoulder roots. All
	# sockets and held props follow their parent without a second grip offset.
	var loaded:bool=hero and a._item("pack")>0
	var fixed:bool=a.seated or a.kind in ["mira","jorin"] or (driver!=null and driver._style!=null and driver._style._parcel!=null)
	if fixed:
		_head(a,hero,fine)
		clothes.animate(a,dt,wet,not fine)
		return
	var bias:float=-1. if a.e1_role=="elske" or (a.e1_role=="person" and _offset>PI) else 1.
	chest.position=_chest+Vector3(.031*bias*quiet,0.,0.)
	var drop:float=.018 if loaded else .004
	for i in 2:
		var arm:Node3D=r.rarm if i==0 else r.larm
		arm.position=_arms[i]-Y*(drop*(.8+.2*quiet)+.004*quiet*sin(_offset+_time*2.34+i))
		arm.position.x*=.925
	if not busy:
		var t:=_time*2.34+_offset
		chest.rotation.x+=.009*cos(t)*quiet-(.046 if loaded else .0)
		chest.rotation.z-=.029*bias*quiet
		if a.e1_role=="elske":
			chest.rotation.z*=.61
			r.rarm.rotation.x+=.174*quiet
			r.larm.rotation.x+=.203*quiet
		_plant(a,hero,quiet)
	if hero and driver!=null and dt>0.:_approach(a,dt,quiet)
	_head(a,hero,fine)
	clothes.animate(a,dt,wet,not fine)
