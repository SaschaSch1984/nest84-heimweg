extends RefCounted
## Optional outdoor material and lighting pass for Aurecanto. The map and
## collisions are untouched. Build the foliage and shaders only once.
var g
var enabled=false
var active=false
var built=false
var surfaces=[]
var detail=[]
var classic=[]
var town=preload("res://land_town.gd").new()
var herb
var details=[]
var mats=[]
var skydome=ShaderMaterial.new()
var settings=[]
var last_body
var last_count=-1

func setup(game):
	g=game

func _build():
	skydome.shader=preload("res://skyline.gdshader")

	for i in 6:
		var mat=ShaderMaterial.new()
		mat.shader=load("res://study.gdshader")
		mat.set_shader_parameter("kind",i)
		mats.append(mat)
		if i in [0,1,2]:details.append(mat)
	for m in g.landscape.get_children():
		if not m is MeshInstance3D or not m.mesh or not m.mesh.get_surface_count():continue
		if m.has_meta(&"legacy_herbs") or m.has_meta(&"legacy_market"):classic.append(m)
		var index=-1
		if m.name=="Fluss":
			var water=m.material_override.duplicate()
			water.set_shader_parameter("detail",1.)
			surfaces.append([m,m.material_override,water])
		if m.name=="Wege":index=1
		elif m.name=="Steinbruecke":index=2
		elif m.name=="Saumpfad":index=3
		elif m.name.begins_with("Land_"):index=4
		elif m.name=="Fernsicht":index=5
		elif m.material_override==null and m.mesh.surface_get_material(0)==g.landscape.material:index=0
		if index>=0:surfaces.append([m,m.material_override,mats[index]])
	var flora=preload("res://land_grove.gd").new()
	var grove=flora.create(g.landscape)
	herb=flora.herb_mesh()
	grove.visible=false
	g.landscape.add_child(grove)
	detail.append(grove)
	var market=town.create(mats[0],mats[1])
	market.visible=false
	g.landscape.add_child(market)
	detail.append(market)
	built=true

func _change(obj,key,v):
	settings.append([obj,key,obj.get(key)])
	obj.set(key,v)

func _profile(on):
	if on==active:return
	active=on
	if on and not built:_build()
	for pair in surfaces:
		if is_instance_valid(pair[0]):pair[0].material_override=pair[2] if active else pair[1]
	for item in detail:item.visible=active
	for item in classic:item.visible=not active
	if active:
		_change(g.light,"directional_shadow_mode",DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS)
		_change(g.light,"directional_shadow_max_distance",53.)
		_change(g.light,"directional_shadow_blend_splits",true)
		_change(g.light,"shadow_blur",1.5)
		_change(g.light,"shadow_bias",.018)
		_change(g.light,"shadow_normal_bias",.91)
		_change(g.get_viewport(),"msaa_3d",Viewport.MSAA_4X)
		_change(g.skyenv,"fog_light_energy",.91)
		_change(g.skyenv,"fog_sky_affect",.07)
		_change(g.skyenv,"fog_height",-2.4)
		_change(g.skyenv,"fog_height_density",.018)
		_change(g.skyenv,"adjustment_enabled",true)
		_change(g.skyenv,"adjustment_saturation",.88)
		_change(g.skyenv,"adjustment_contrast",1.09)
		_change(g.skyenv,"adjustment_brightness",1.01)
		_change(g.skyenv.sky,"sky_material",skydome)
	else:
		for v in settings:v[0].set(v[1],v[2])
		settings.clear()
	actors()

func set_enabled(on:bool):
	enabled=on
	if g==null or not is_instance_valid(g.world):return
	_profile(enabled and g.room=="")

func actors():
	if g==null or not built:return
	var enhanced=enabled and g.room=="" and active
	for j in 6:
		var key="plant"+str(j)
		if key not in g.npcs:continue
		var actor=g.npcs[key].ob
		if not is_instance_valid(actor) or not actor.get_child_count():continue
		var node=actor.get_child(0)
		if not node is MeshInstance3D:continue
		if enhanced and not node.has_meta(&"legacy_prism"):
			node.set_meta(&"legacy_prism",node.mesh)
			node.mesh=herb
		elif not enhanced and node.has_meta(&"legacy_prism"):
			node.mesh=node.get_meta(&"legacy_prism")
			node.remove_meta(&"legacy_prism")
	for actor in g.actor_pool:
		if not is_instance_valid(actor) or actor.is_queued_for_deletion():continue
		for mesh in actor.find_children("*","MeshInstance3D",true,false):
			if enhanced:
				if mesh.has_meta(&"outdoor_profile"):continue
				mesh.set_meta(&"outdoor_profile",[mesh.scale,mesh.cast_shadow])
				if mesh.mesh==g.soft_shadow:mesh.scale=Vector3(.79,1.,.53)
				else:mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			elif mesh.has_meta(&"outdoor_profile"):
				var state=mesh.get_meta(&"outdoor_profile")
				if mesh.mesh==g.soft_shadow:mesh.scale=state[0]
				mesh.cast_shadow=state[1]
				mesh.remove_meta(&"outdoor_profile")
	last_body=g.hero.body if is_instance_valid(g.hero) else null
	last_count=g.actor_pool.size()

## Called immediately after the ordinary weather, time and sunlight update.
## Rain, fog, lightning and the user's shadow toggle stay with the base game.
func apply():
	if g==null:return
	_profile(enabled and g.room=="")
	if not active:return
	var ultra=g.worldbook.d.get("view",2)==3
	g.light.directional_shadow_max_distance=78. if ultra else 53.
	g.get_viewport().msaa_3d=Viewport.MSAA_8X if ultra else Viewport.MSAA_4X
	var snow=1. if g.worldbook.winter() else 0.
	for m in mats:m.set_shader_parameter("winter",snow)
	if g.actor_pool.size()!=last_count or not is_instance_valid(last_body) or last_body!=g.hero.body:actors()
	var l=g.light
	var e=g.skyenv
	var sky=g.clockwork.sky
	var h=g.s.hour
	var day=smoothstep(.03,.31,sin((h-6.)*PI/12.))
	for m in details:
		m.set_shader_parameter("dusk",1.-day)
		m.set_shader_parameter("rain",1. if g.s.weather in [1,3] else 0.)
	town.light(1.-day,g.s.weather)
	var k=day*[1.,.24,.12,.08,1.][g.s.weather]
	var angle=lerpf(22.,33.,day)
	var heading=-35.+(h-10.)*12.6
	if h>18.:heading+=(h-18.)*4.8
	if h<6.:heading+=(h-6.)*4.8
	l.rotation_degrees=Vector3(-angle,heading,0)
	l.light_energy-=.031*k
	l.light_color=l.light_color.lerp(Color("ffe3bc"),k)
	e.ambient_light_color=e.ambient_light_color.lerp(Color("bcd7ff"),k)
	e.ambient_light_energy+=.026*k
	e.fog_density+=.00145*k
	e.fog_light_color=e.fog_light_color.lerp(Color("b4ced9"),k)
	sky.sky_top_color=sky.sky_top_color.lerp(Color("2d72a9"),k)
	sky.sky_horizon_color=sky.sky_horizon_color.lerp(Color("fff6db"),k)
	sky.ground_horizon_color=sky.sky_horizon_color
	var sunset=clampf(1.-absf(sin((h-6.)*PI/12.)-.14)*4.,0.,1.)
	skydome.set_shader_parameter("zenith",sky.sky_top_color.lerp(Color("16567e"),k*.76))
	skydome.set_shader_parameter("haze",sky.sky_horizon_color.lerp(Color("e5f3f6"),k*.55))
	skydome.set_shader_parameter("sun_vector",l.global_basis.z.normalized())
	skydome.set_shader_parameter("daylight",day)
	skydome.set_shader_parameter("ember",sunset)
	skydome.set_shader_parameter("coverage",[.06,.87,.96,1.,0.][g.s.weather])

