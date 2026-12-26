extends RefCounted
## Detail pass. Small, camera-local multimeshes keep the far side of the
## map out of the particle budget, even with a large deployed army.
var g
var leaves
var light
var clock=0.
var delay=0.
var shade=-1
var tint=Color.WHITE
func init_save():pass
func clear():
	leaves=null
	light=null
	delay=0.
	shade=-1
func cloud(color,r,glow):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.86
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if glow:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var mesh=SphereMesh.new()
	mesh.radius=r
	mesh.height=2.*r
	mesh.rings=2
	mesh.radial_segments=5
	mesh.material=mat
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=mesh
	m.instance_count=90
	var node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.multimesh=m
	g.world.add_child(node)
	g.actor_pool.append(node)
	for i in m.instance_count:
		m.set_instance_color(i,[Color("fff0b0"),Color("cbe4be"),Color("ffd79f")][i%3] if glow else [Color("9eaf51"),Color("ebc468"),Color("de8742"),Color("6d913d")][i%4])
	return node
func spawn():
	if g.room=="" and DisplayServer.get_name()!="headless":
		leaves=cloud(Color.WHITE,.065,false)
		light=cloud(Color.WHITE,.022,true)
		update(.01)
func tick(dt):
	if leaves==null:return
	delay-=dt
	clock+=dt
	if delay>0.:return
	delay=.038
	update(dt)
func update(_dt):
	var night=g.s.hour<6.5 or g.s.hour>18.6
	var show=g.s.outdoor_detail and g.s.weather in [0,2,4]
	leaves.visible=show and not night
	light.visible=show
	if not show:return
	var hero=g.a
	for j in 2:
		var obj=leaves if j==0 else light
		if not obj.visible:continue
		var m=obj.multimesh
		m.visible_instance_count=60 if j==0 else 90
		for i in m.visible_instance_count:
			var p=Vector2(i*3.781+61.36*sin(4.6*i),i*1.387+29.04*cos(i*2.7))
			var phi=i*1.73
			var spin=clock*.85+phi
			var b=Basis.IDENTITY
			var scale=0.
			var dy=0.
			if j==0:
				var fall=fposmod(clock*.078+phi,1.)
				p+=Vector2(fall*5.+sin(spin*1.7),.73*cos(spin*2.1))
				dy=(1.-fall)*5.8
				scale=sin(PI*fall)*(.64+.36*sin(phi))
				b=Basis.from_euler(Vector3(spin*1.73,spin*2.3,.25*sin(spin))).scaled_local(Vector3(.48,.069,1.))
			else:
				p+=Vector2(sin(spin),cos(spin*.53))
				dy=1.1+.57*sin(spin)+.4*sin(phi)
				scale=(.46+.38*cos(1.7*spin))*(1.4 if night else .62)
			var span=34. if j==0 else 23.
			var delta=(p-hero+Vector2.ONE*span*.5).posmod(span)-Vector2.ONE*span*.5
			scale*=1.-smoothstep(span*.32,span*.50,delta.length())
			m.set_instance_transform(i,Transform3D(b.scaled_local(Vector3.ONE*maxf(.001,scale)),g.v3(delta+hero,dy)))
