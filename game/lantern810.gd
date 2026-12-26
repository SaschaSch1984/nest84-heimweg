extends RefCounted
# Echo the character's own answer to Ilvi. Nothing is written to the story.
var g
var fixtures=[]
var materials=[]
var clock=0.
var pattern=-1
var final_watch=false
var light=0.
const CHANNEL=Vector2(410.,85.)

func _fixture(kind:int,root:Node3D,p:Vector3):
	var f=MeshInstance3D.new()
	f.mesh=QuadMesh.new()
	f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.extra_cull_margin=99. if kind==0 else 14.
	var m=ShaderMaterial.new()
	m.shader=preload("res://lantern810.gdshader")
	m.set_shader_parameter("lamp",kind)
	m.render_priority=-72
	f.material_override=m
	f.position=p
	f.visible=false
	root.add_child(f)
	fixtures.append(f)
	materials.append(m)

func setup(game):
	g=game
	_fixture(0,g.landscape._lantern_room,Vector3.ZERO)
	_fixture(1,g.landscape._lantern_room,Vector3.ZERO)
	for i in 4:
		_fixture(3 if i==3 else 2,g.landscape,Vector3(452.+i*8.,5.11,100.+sin(i*1.1)*7.))

func off():
	light=0.
	for f in fixtures:f.visible=false

func refresh(dusk):
	if dusk<.04 or g.a.distance_squared_to(CHANNEL)>237.0*237.0:
		off()
		return
	pattern=g.lives.choice(5,0)
	final_watch=g.lives.path(5).done
	light=dusk
	for i in fixtures.size():
		fixtures[i].visible=i<2 or final_watch
	tick(0.)

func pulse(t):
	if pattern==0:
		for mark in [0.,1.,2.]:
			if t>=mark and t<=mark+.77:return smoothstep(mark,mark+.24,t)*(1.-smoothstep(mark+.49,mark+.77,t))
	if pattern==1:return smoothstep(0.,.39,t)*(1.-smoothstep(2.06,2.52,t))
	return 0.

func tick(dt):
	if light<.01:return
	clock=fmod(clock+dt,8.)
	var power=light*(.67 if pattern<0 else .229+.77*pulse(clock))
	for i in 2:materials[i].set_shader_parameter("strength",power)
	if final_watch:
		for i in range(2,6):
			materials[i].set_shader_parameter("strength",light)
			materials[i].set_shader_parameter("answer",.19+.81*pulse(fposmod(clock-3.74-.212*(i-2),8.)))
