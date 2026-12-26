extends RefCounted
## One controller per dressed actor. No autonomous animation, timers or RNG.
## Rebind after an outfit change. Call set_draw after the central pose update.
const Weapon=preload("res://forge810/visual_weapon.gd")
const Proxy=preload("res://forge810/visual_proxy.gd")
const Weather=preload("res://forge810/visual_weather.gdshader")

var _avatar:WeakRef
var _body:Node3D
var _grip:MeshInstance3D
var _socket:Node3D
var _hook:MeshInstance3D
var _layers:Dictionary={}
var _previous:Array=[]
var _source:Mesh
var _far:Mesh
var _row:Dictionary={}
var _last_lod:=-1
var _last_weather:=Vector3(-1.,-1.,-1.)
var _correction:=Basis.IDENTITY
var _sheath:=Basis.IDENTITY
var _arrow:MeshInstance3D
var _draw:=1.

func bind(actor,context:Dictionary={})->bool:
	if actor==null or not is_instance_valid(actor) or actor.kind!="hero":return false
	if is_instance_valid(_body) and actor.body==_body:
		apply_environment(context)
		return true
	unbind()
	_avatar=weakref(actor)
	_body=actor.body
	_row=actor._kit("weapon")
	var key:=Weapon.socket(_row.get("kind",""))
	if actor.rig.has("forge_hook") and actor.rig.has(key) and _row.has("forge810"):
		_grip=actor.rig[key]
		_source=_grip.mesh
		_hook=actor.rig.forge_hook
		_arrow=actor.rig.get("loaded")
		_sheath=Weapon.holster_frame(_row.kind)
		_correction=_sheath*Weapon.grip_frame(_row.kind).inverse()
		_socket=Node3D.new()
		_socket.name="ForgeGrip"
		_grip.get_parent().add_child(_socket)
		_grip.reparent(_socket,false)
	for label in actor.rig:
		var node=actor.rig[label]
		if not node is MeshInstance3D or node.mesh==null:continue
		var layer:="clothes"
		if label in [key,"forge_hook","bowstring","loaded"]:layer="weapon"
		elif label=="cape":layer="cape"
		elif label in ["lshin","rshin","lfoot","rfoot"]:layer="feet"
		elif label in ["lleg","rleg"]:layer="legs"
		if not layer in _layers:
			var mat:=ShaderMaterial.new()
			mat.shader=Weather
			mat.set_shader_parameter("drape",layer=="cape")
			mat.set_shader_parameter("gear_only",layer in ["weapon","cape"])
			mat.set_shader_parameter("mud_height",{"feet":1.,"legs":.75,"cape":.65,"weapon":.56}.get(layer,.35))
			if layer=="weapon":
				mat.set_shader_parameter("patina",float(_row.get("wear",0))/3.)
				mat.set_shader_parameter("spirit",float(_row.get("forge810",{}).get("stage",0))/5.)
				if _row.get("rune_color","")!="":
					var ink:=Color(_row.rune_color)
					mat.set_shader_parameter("inscription",Vector3(ink.r,ink.g,ink.b))
			_layers[layer]=mat
		_previous.append([weakref(node),node.material_override,layer])
		node.material_override=_layers[layer]
	apply_environment(context)
	set_draw(_draw)
	return true

func unbind()->void:
	if is_instance_valid(_grip):
		if _grip.mesh==_far:_grip.mesh=_source
		if is_instance_valid(_socket) and _grip.get_parent()==_socket:
			_grip.reparent(_socket.get_parent(),false)
	if is_instance_valid(_socket):_socket.free()
	for pair in _previous:
		var mesh=pair[0].get_ref()
		if mesh!=null and mesh.material_override==_layers[pair[2]]:
			mesh.material_override=pair[1]
	_previous.clear()
	_layers.clear()
	_avatar=null
	_body=null
	_grip=null
	_socket=null
	_hook=null
	_arrow=null
	_row={}
	_source=null
	_far=null
	_last_lod=-1
	_last_weather=Vector3(-1.,-1.,-1.)

func apply_environment(context:Dictionary)->void:
	var weather:=Vector3(float(context.get("wetness",0.)),float(context.get("snow",0.)),float(context.get("mud",0.))).clamp(Vector3.ZERO,Vector3.ONE)
	if context.get("indoor",false) or not weather.is_finite():weather=Vector3.ZERO
	var lod:=clampi(int(context.get("lod",0)),0,2)
	if weather==_last_weather and lod==_last_lod:return
	for mat in _layers.values():
		if lod!=_last_lod:mat.set_shader_parameter("lod",lod)
		if weather!=_last_weather:mat.set_shader_parameter("weather",weather)
	if lod!=_last_lod and is_instance_valid(_grip):
		if lod==2 and _far==null:_far=Proxy.new().build(_row)
		_grip.mesh=_far if lod==2 else _source
	_last_lod=lod
	_last_weather=weather

func set_draw(progress:float)->void:
	_draw=clampf(progress,0.,1.) if is_finite(progress) else 1.
	if not is_instance_valid(_socket) or not is_instance_valid(_grip):return
	var actor=_avatar.get_ref()
	if actor==null or actor.body!=_body:return
	# Keep the original bowstring, projectile and aim transforms intact.
	if is_instance_valid(_arrow) and _draw<.5:_arrow.visible=false
	if _draw>=1.:
		_socket.transform=Transform3D.IDENTITY
		return
	var arm:Transform3D=actor.rig.rarm.transform
	var rest:=Transform3D(_correction,_hook.position)
	var drawn:Transform3D=arm*_grip.transform
	var t:=smoothstep(.0,1.,_draw)
	var stroke:=.22
	if not _row.forge810.sheath.is_empty() and _row.kind in Weapon.SLEEVES:
		stroke=.84*Weapon.SLEEVES[_row.kind]
		t=smoothstep(.33,1.,_draw)
	var lift:=smoothstep(.0,.4,_draw)
	rest.origin-=_sheath.y*stroke*lift
	var transfer:=rest.interpolate_with(drawn,t)
	# Avoid dragging the grip through the chest on the way round the right side.
	var arc:=Vector3(.68,.27,0.) if _hook.position.z>.25 else Vector3(-.12,.15,-.4)
	transfer.origin+=arc*sin(PI*t)
	_socket.transform=arm.affine_inverse()*transfer*_grip.transform.affine_inverse()
