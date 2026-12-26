extends RefCounted
# Local impressions only. No nodes, inventory changes or save fields per step.
const LIMIT=80
var batch:MultiMesh
var layer:MultiMeshInstance3D
var paint=ShaderMaterial.new()
var clock=0.
var index=0
var mode=0
var travel=[0.,0.]
var side=[1.,-1.]
var planted=[0,0]
var last=Vector2.INF
var g

func setup(game):
	g=game
	paint.shader=preload("res://traces810.gdshader")
	paint.render_priority=-84
	var plane=PlaneMesh.new()
	plane.size=Vector2(1.,1.)
	plane.material=paint
	batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=plane
	batch.instance_count=LIMIT
	batch.visible_instance_count=0
	layer=MultiMeshInstance3D.new()
	layer.name="Faehrten"
	layer.multimesh=batch
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(layer)

func reset():
	if batch:batch.visible_instance_count=0
	index=0
	planted=[0,0]
	travel=[0.,0.]
	last=Vector2.INF
	clock=0.

func update_surface(snow,wet):
	var kind=2 if snow>.0 else 1 if wet>.0 else 0
	if kind==mode:return
	reset()
	mode=kind
	paint.set_shader_parameter("ink",Color("3c566d") if mode==2 else Color("2c1e19"))

func _plant(who,p,dir):
	var lateral=Vector2(-dir.y,dir.x)
	var q=p+lateral*side[who]*(.072 if who else .116)
	var size=.143 if who else .345
	var along=g.height(q+dir*.1)-g.height(q-dir*.1)
	var cross=g.height(q+lateral*.1)-g.height(q-lateral*.1)
	var right=Vector3(lateral.x,5.*cross,lateral.y)
	var back=Vector3(-dir.x,-5.*along,-dir.y)
	var xform=Transform3D(Basis(right*size,Vector3.UP,back*size),g.v3(q,.029))
	batch.set_instance_transform(index,xform)
	batch.set_instance_custom_data(index,Color(clock,float(who),side[who],14. if mode==2 else 4.7))
	planted[who]+=1
	side[who]*=-1.
	index=(index+1)%LIMIT
	batch.visible_instance_count=mini(batch.visible_instance_count+1,LIMIT)

func _step(who,origin,point,stride):
	var dist=origin.distance_to(point)
	if dist>1.55:
		travel[who]=0.
		return
	if dist<.0001:return
	var dir=origin.direction_to(point)
	travel[who]+=dist
	while travel[who]>=stride:
		travel[who]-=stride
		_plant(who,point-dir*travel[who],dir)

func tick(dt,old,past_dog):
	if mode==0:return
	if last!=Vector2.INF and old.distance_to(last)>2.0:reset()
	last=g.a
	clock+=dt
	paint.set_shader_parameter("time_played",clock)
	if not (g.moped.riding() or g.company.riding or g.battle.roll>0.):
		_step(0,old,g.a,.755)
	if g.s.theo_found and g.theo.visible and not g.hound.away():
		_step(1,past_dog,g.dog,.4)
