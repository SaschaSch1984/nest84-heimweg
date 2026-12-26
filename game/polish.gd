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
var enhanced_sky=Sky.new()
var settings=[]
var last_body
var last_count=-1
var waters=[]
var lens:MeshInstance3D
var beacon=preload("res://lantern810.gd").new()
var tracks=preload("res://traces810.gd").new()
var air=ShaderMaterial.new()
var environment={"wetness":0.0,"snow":0.0,"mud":0.0,"wind":0.0,"indoors":true,"detail":0}
func _lens():
	lens=MeshInstance3D.new()
	lens.name="LichtUndTiefe"
	lens.mesh=QuadMesh.new()
	lens.mesh.size=Vector2(2,2)
	lens.mesh.flip_faces=true
	lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lens.extra_cull_margin=16384.
	air.shader=preload("res://air810.gdshader")
	air.render_priority=-120
	lens.material_override=air
	lens.visible=false
	g.cam.add_child(lens)
	detail.append(lens)

# Actors and attachments receive a copy. Nothing here is saved with the player.
func surface_state(under_roof:bool=false)->Dictionary:
	var state=environment.duplicate()
	if under_roof or g.room!="":
		state.merge({"wetness":0.,"snow":0.,"mud":0.,"wind":0.,"indoors":true},true)
	return state

func setup(game):
	g=game

func _build():
	tracks.setup(g)
	beacon.setup(g)
	_lens()
	skydome.shader=preload("res://skyline.gdshader")
	enhanced_sky.sky_material=skydome

	for i in 6:
		var mat=ShaderMaterial.new()
		mat.shader=load("res://study.gdshader")
		mat.set_shader_parameter("kind",i)
		mats.append(mat)
		details.append(mat)
	for m in g.landscape.get_children():
		if not m is MeshInstance3D or not m.mesh or not m.mesh.get_surface_count():continue
		if m.has_meta(&"legacy_herbs") or m.has_meta(&"legacy_market"):classic.append(m)
		var index=-1
		if m.material_override is ShaderMaterial and m.material_override.shader==preload("res://land_water.gdshader"):
			var water=ShaderMaterial.new()
			water.shader=preload("res://river810.gdshader")
			for param in ["running","lake","shore"]:water.set_shader_parameter(param,m.material_override.get_shader_parameter(param))
			water.render_priority=-104
			waters.append(water)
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
	mats[2].set_shader_parameter("city_lamps",mats[0].get_shader_parameter("city_lamps"))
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
	tracks.reset()
	if tracks.layer:tracks.layer.visible=active
	if not on:beacon.off()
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
		_change(g.skyenv,"sky",enhanced_sky)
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
			if mesh.has_meta(&"seal815"):continue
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
	var outdoor=g.room==""
	var view=int(g.worldbook.d.get("view",2))
	var raining=g.s.weather in [1,3]
	var snow=1. if outdoor and g.worldbook.winter() else 0.
	var wet=1. if outdoor and raining and (snow<.5 or g.s.weather==3) else 0.
	environment={"wetness":wet,"snow":snow,"mud":wet*(1.-snow),"wind":[.29,.62,.15,1.,.19][g.s.weather] if outdoor else 0.,"indoors":not outdoor,"detail":view}
	if not active:return
	tracks.update_surface(snow,wet)
	if g.landscape.has_method("forest_weather"):g.landscape.forest_weather(snow,wet)
	var ultra=view==3
	g.light.directional_shadow_max_distance=87. if ultra else 56.
	var scale=g.get_viewport().scaling_3d_scale
	var aa=Viewport.MSAA_8X if ultra else Viewport.MSAA_4X
	if scale<.95:aa=Viewport.MSAA_2X if scale>.8 else Viewport.MSAA_DISABLED
	if g.get_viewport().msaa_3d!=aa:g.get_viewport().msaa_3d=aa
	if g.actor_pool.size()!=last_count or not is_instance_valid(last_body) or last_body!=g.hero.body:actors()
	var l=g.light
	var e=g.skyenv
	var h=g.s.hour
	var phase=sin((h-6.)*PI/12.)
	var day=smoothstep(-.116,.255,phase)
	var glow=1.-smoothstep(.025,.48,absf(phase-.03))
	var k=[1.,.15,.06,.02,.98][g.s.weather]
	var flash=g.clockwork.lightning
	var ember=glow*(.18+.82*k)
	var sun_y=clampf(5.5+phase*47.,0.,64.)
	var heading=lerpf(-51.,175.,clampf((h-6.)/12.,0.,1.))
	# Keep the lunar key light above the horizon throughout the night.
	if h>=18. or h<6.:heading=lerpf(175.,309.,fposmod(h-18.,24.)/12.)
	l.rotation_degrees=Vector3(-sun_y if phase>0. else -5.5+phase*32.,heading,0.)
	l.light_energy=.105+day*(.16+.355*k)-.112*ember+flash
	l.light_color=Color("82aaff").lerp(Color("fff1dc"),day).lerp(Color("ff9c52"),ember)
	var sky_ambient=Color("94b6ed").lerp(Color("d2e3ff"),day)
	e.ambient_light_color=sky_ambient.lerp(Color("ebbfbd"),ember*.49)
	e.ambient_light_energy=.231+.162*day-.066*k*day+.019*ember+flash
	e.fog_density=[.00265,.006,.022,.010,.0019][g.s.weather]+.0012*ember
	e.fog_light_color=Color("29385e").lerp(Color("b2cfe7").lerp(Color("97acbc"),1.-k),day).lerp(Color("f3a978"),ember*.80)
	e.fog_height_density=.026+.06*glow
	e.fog_height=-1.24
	e.fog_sky_affect=.035
	e.adjustment_contrast=1.05
	e.adjustment_saturation=.985
	e.adjustment_brightness=1.025
	var zenith=Color("081334").lerp(Color("2769a4").lerp(Color("526779"),1.-k),day).lerp(Color("505080"),.52*ember)
	var haze=Color("464975").lerp(Color("d4ecf7").lerp(Color("acbecd"),1.-k),day).lerp(Color("ffaf68"),ember)
	var sun_dir=l.global_basis.z.normalized()
	if phase<0.:sun_dir=Vector3(sun_dir.x,clampf(phase*.84+.096,-1.,.096),sun_dir.z).normalized()
	skydome.set_shader_parameter("zenith",zenith)
	skydome.set_shader_parameter("haze",haze)
	skydome.set_shader_parameter("sun_vector",sun_dir)
	skydome.set_shader_parameter("moon_vector",l.global_basis.z.normalized())
	skydome.set_shader_parameter("daylight",day)
	skydome.set_shader_parameter("ember",ember)
	skydome.set_shader_parameter("coverage",[.115,.87,.96,1.,0.][g.s.weather])
	air.set_shader_parameter("quality",ultra)
	air.set_shader_parameter("daylight",day)
	air.set_shader_parameter("sun_dir",sun_dir)
	air.set_shader_parameter("amber",ember)
	air.set_shader_parameter("clear_sky",k)
	for m in waters:
		m.set_shader_parameter("sky_tint",haze)
		m.set_shader_parameter("sun_dir",sun_dir)
		m.set_shader_parameter("rain",wet)
		m.set_shader_parameter("daylight",day)
		m.set_shader_parameter("sun_glow",k*day)
		m.set_shader_parameter("quality",ultra)
	var evening=maxf(1.-day,.78*glow)
	for m in mats:
		m.set_shader_parameter("winter",snow)
		m.set_shader_parameter("dusk",evening)
		m.set_shader_parameter("rain",wet)
	town.light(evening,g.s.weather)
	beacon.refresh(evening)
