extends Node3D
## Removable E2 roadside layer, strictly visual. Ground and tree resources remain shared.
const Ferne=preload("res://ost/ferne.gd")
var horizon
const SHADER=preload("res://ost/boden.gdshader")
const SECTION=32.
var pieces={}
var mat=ShaderMaterial.new()
var ray=PhysicsRayQueryParameters3D.new()
var seen=-1
var rng=RandomNumberGenerator.new()
var style=[]
var last_hour=-1
var current=0
func _ready():
	horizon=Ferne.new()
	add_child(horizon)
	horizon.visible=false
func _init():
	mat.shader=SHADER
func _locate(stage,point,offset):
	var p=point+offset
	ray.from=p+Vector3.UP*18.
	ray.to=p-Vector3.UP*18.
	var hit=stage.intersect_ray(ray)
	if hit.is_empty():return Vector3.INF
	var body=hit.collider
	if not (body.has_meta("a05_surface") or body.name=="a06_Bodenphysik"):return Vector3.INF
	var i=int(hit.face_index)
	if i<0:return Vector3.INF
	if body.has_meta("a05_surface"):
		var surface=body.get_meta("a05_surface")
		if i>=surface.size():return Vector3.INF
		var tint=Color(surface[i])
		if tint.g<=tint.r or tint.g<tint.b:return Vector3.INF
	else:
		var parent_body=body.get_parent()
		var tint=parent_body.a06_tints
		if i>=tint.size() or int(tint[i]) not in [0,1,2,5]:return Vector3.INF
	return hit.position
func _bundle(root,kind,placements):
	if placements.is_empty() or kind>=style.size():return
	var batch=MultiMeshInstance3D.new()
	var multi=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.mesh=style[kind]
	multi.instance_count=placements.size()
	for i in placements.size():multi.set_instance_transform(i,placements[i])
	batch.multimesh=multi
	if kind>=4:
		batch.visibility_range_end=66.
		batch.visibility_range_end_margin=6.
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(batch)

func _create(index,line):
	var group=Node3D.new()
	add_child(group)
	pieces[index]=group
	var bank=[[],[],[],[],[],[],[]]
	var stage=get_world_3d().direct_space_state
	rng.seed=160001+index*1021
	for signum in [-1,1]:
		var forest=sin(float(index)*.38+signum*2.)>.1
		for i in 83:
			var tree=i<10
			var bush=i>=10 and i<17
			var station=(index+rng.randf())*SECTION
			var across=rng.randf_range(3.12,6.45)
			var size=rng.randf_range(.62,1.3)
			var heading=rng.randf_range(0.,TAU)
			var variant=rng.randf()
			if station<200. or station>line.length()-44.:continue
			if tree:
				if not forest and i>1:continue
				across=6.9+pow(variant,1.4)*43.
				if absf(station-4812.)<48. or absf(station-11724.)<52.:continue
				if absf(station-8911.)<18.:continue
				if station>line.length()-130.:continue
			if bush:across+=variant*3.1
			var lateral=line.tangent(station).orthogonal()*signum*across
			var p=_locate(stage,line.pos(station),Vector3(lateral.x,0,lateral.y))
			if not p.is_finite():continue
			var k=6 if bush else 4+i%2
			if tree:k=0 if (i+index)%4==0 else (2 if index%15==0 else 1)
			if k<4 and station<920.:k=0 if i%3!=0 else 1
			bank[k].append(Transform3D(Basis(Vector3.UP,heading).scaled(Vector3.ONE*size),p))
	for k in bank.size():_bundle(group,k,bank[k])

func tick(g,line,loader,d):
	horizon.tick(g.hero.position)
	if style.is_empty():style=g.landscape._enhanced if g.polish.active and not g.landscape._enhanced.is_empty() else g.landscape._prototypes
	if seen!=loader.completed:
		seen=loader.completed
		for a in loader.loaded.values():
			if a.next==0 or a.node.has_meta("east_dressed"):continue
			a.node.set_meta("east_dressed",true)
			for id in ["a05_land","a06_Boden"]:
				var land=a.node.find_child(id,true,false)
				if land is MeshInstance3D:land.material_override=mat
	var watch=int(g.s.day*240.+g.s.hour*10.)*10+g.s.weather
	if last_hour!=watch:
		last_hour=watch
		mat.set_shader_parameter("wet",1. if g.s.weather in [1,3] else 0.)
		mat.set_shader_parameter("snow",1. if g.s.weather==1 and g.worldbook.winter() else 0.)
	if d<42.:return
	current=floori(d/SECTION)
	for k in pieces.keys():
		if absi(k-current)>6:
			pieces[k].queue_free()
			pieces.erase(k)
	if loader.last_us>1450:return
	for offset in [0,1,-1,2,-2,3,-3,4,-4]:
		var k=current+offset
		if k<6 or k*SECTION>=line.length() or pieces.has(k):continue
		if not loader.ready_here(line.xz((k+.5)*SECTION)):continue
		_create(k,line)
		break
