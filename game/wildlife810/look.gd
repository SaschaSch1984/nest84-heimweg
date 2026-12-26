extends RefCounted
## One driver per rendered creature. Never registered in the global mesh store.
## Bind after setup/change_form. Call animate following the normal pose.
const Coat=preload("res://wildlife810/look_coat.gdshader")
const Detail=preload("res://wildlife810/look_details.gd")
const Traits=preload("res://wildlife810/traits.gd")
const Food=preload("res://ecology/features.gd")
const Wild=preload("res://bestiary/wild.gd")
const TWO_HEADS=Traits.TWO_HEADS
const GEL={"hw001":.56,"hw002":.63,"hw003":.72,"hw004":.53,"hw019":.617,"hw024":1.28}
const FRACTURE={"hw026":2,"hw033":1,"hw038":3,"hw039":1,"hw040":1,"hw045":2,"hw048":1,"hw049":3,"hw050":1}
const TYPES={"normal":0,"albino":1,"dark":2,"gold":3}
const FAR_LIMIT=16
# One draw per distant animal. This optional, bounded cache holds immutable
# meshes only. Retiring a cache entry keeps references on visible actors valid.
static var _distant:Dictionary={}

var _actor
var _body:Node3D
var _pivot:Node3D
var _skull:MeshInstance3D
var _neck:Node3D
var _fork:MeshInstance3D
var _mirror:MeshInstance3D
var _mirrored_limbs:Array=[]
var _fused:MeshInstance3D
var _halo:MeshInstance3D
var _plates:Array=[]
var _mask:Dictionary={}
var _saved:Array=[]
var _palette:Dictionary={}
var _last:Dictionary={}
var _uniforms:Dictionary={}
var _key:=""
var _base:=""
var _food:=""
var _k:=.0
var _height:=1.
var _level:=-1
var _stage:=""
var _old_ground:=-INF
var _time:=0.
var _phase:=0.
var _dual:=false
var _mirror_pivot:Node3D
var _skull_pose:Transform3D
var _previous_body_index:=0
var _previous_skull_index:=0
var _visible:=true

func _material(kind:int)->ShaderMaterial:
	if not _palette.has(kind):
		var mat:=ShaderMaterial.new()
		mat.shader=Coat
		mat.set_shader_parameter("mask",kind)
		_palette[kind]=mat
	return _palette[kind]

func _mesh(parent:Node3D,shape:Mesh,label:String,mask:=0)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=label
	part.mesh=shape
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.material_override=_material(mask)
	parent.add_child(part)
	return part

func _wrap(original:Node3D,label:String)->Node3D:
	var wrapper:=Node3D.new()
	wrapper.name=label
	original.get_parent().add_child(wrapper)
	original.reparent(wrapper,false)
	return wrapper

func _anchor()->Vector3:
	if _base=="hw004":return Vector3.UP*.138
	if _base=="hw019":return Vector3.UP*.33
	if _base=="slime":return Vector3.UP*.275
	return Vector3.UP*(.67*_k+(.25 if _base=="hw002" else 0.))

func _pair():
	# Share mesh resources only. Each lower jaw, ear and mane has its own pose.
	var spread:=_k*(1.55 if _base=="hw047" else 1.27)
	var start:=_neck.position
	_neck.position+=Vector3(-spread,.02*_k,-.11*_k)
	_mirror_pivot=Node3D.new()
	_mirror_pivot.name="WildlifeSecondNeck"
	_neck.get_parent().add_child(_mirror_pivot)
	_mirror_pivot.position=start+Vector3(spread,-.12*_k,.18*_k)
	_mirror=_skull.duplicate(0)
	_mirror_pivot.add_child(_mirror)
	for j in _skull.get_child_count():
		var a=_skull.get_child(j)
		var b=_mirror.get_child(j)
		_mirrored_limbs.append([a,b,a==_actor.rig.get("jaw")])
	var tone:=Color(Wild.DYES[_actor.species][0])
	if Food.PALETTE.has(_food):tone=Food.PALETTE[_food][1]
	_fork=_mesh(_neck.get_parent(),Detail.new().necks(_actor.species,start,_k,spread,tone),"WildlifeFork")

func _bind(actor,state:Dictionary):
	_actor=actor
	_base=actor.kind.get_slice("/",0)
	_food=Traits.Eco.profile(actor.kind)
	_body=actor.body
	_previous_body_index=_body.get_index()
	_visible=_body.visible
	_dual=_base in TWO_HEADS and state.get("two_heads",false)
	_height=actor.tag_height if "tag_height" in actor else {"slime":.72,"dragon":3.35,"wolf":1.31,"goblin":1.31}.get(_base,1.9)
	_k=GEL.get(_base,.46)
	_pivot=_wrap(_body,"WildlifeShape")
	var rig:Dictionary=actor.rig
	var frame:Vector4
	var primary=rig.get("face",rig.get("head",null))
	if rig.has("skull"):
		_skull=rig.skull
		_k=Wild.FRAME[actor.species][4]
		frame=Vector4(0.,0.,-.29*_k,_k)
		_previous_skull_index=_skull.get_index()
		_skull_pose=_skull.transform
		_neck=_wrap(_skull,"WildlifeNeck")
		_neck.position=_skull.position
		_skull.position=Vector3.ZERO
	elif _base in GEL or _base=="slime":
		var point:=_anchor()
		frame=Vector4(point.x,point.y,point.z,_k)
	else:
		if primary==null:
			for id in ["neck0","mantle","hat","thorax","trunk","torso","orb","root","relic"]:
				if rig.has(id):
					primary=rig[id]
					break
		if primary!=null and primary.mesh:
			var size:AABB=primary.mesh.get_aabb()
			var point:=size.get_center()
			frame=Vector4(point.x,point.y,point.z,maxf(size.size.x*.41,.05))
	for id:String in rig:
		var part=rig[id]
		if not part is MeshInstance3D or not part.mesh:continue
		var m:=0
		if part==_skull:m=1
		elif _base in GEL or _base=="slime":
			if id.begins_with("growth") and _food=="iron":m=3
			elif id in ["trunk","belly","mantle","head-1","head1"]:m=2
		elif part==primary:m=4
		_saved.append([part,part.material_override,part.visible])
		part.material_override=_material(m)
		if m>0:
			_mask[m]=frame if m!=3 else Vector4(0.,0.,0.,_k)
	if _dual:_pair()
	_material(0)
	if state.get("legendary",false):
		_halo=_mesh(_pivot,Detail.new().halo(clampf(_height*.217,.24,.89)),"WildlifeCrest")

func _bud(state:Dictionary):
	var profile:String=state.get("diet","")
	var growth:float=state.get("growth",0.)
	if _base not in GEL or not Food.PALETTE.has(profile):profile=""
	# The fifth iron meal is represented by the real helmet from change_form.
	if _food!="" and _food!="iron":profile=""
	var step:=clampi(roundi(growth*5.),0,4)
	if _food=="iron" and _base in GEL:
		step=3
		profile="iron"
	var broken:bool=state.get("broken",false)
	var stage:="" if profile=="" or step==0 else "%s-%d-%d"%[profile,step,int(broken)]
	if _stage==stage:return
	_stage=stage
	for mesh in _plates:
		if is_instance_valid(mesh):mesh.free()
	_plates.clear()
	if stage=="":return
	for side in ([-1,1] if _base=="hw019" else [0]):
		var parent:String="head"+str(side) if side else ("mantle" if _base=="hw004" else "belly")
		var item:=_mesh(_actor.rig[parent],Detail.new().budding(profile,_k,step,broken,side),"WildlifeGrowth")
		item.position=_anchor()
		_plates.append(item)

# 0.8.9 stores [limb, parent, offset, mesh] in bind order in both rig families.
# Read only bind offsets here. The first animal can be in mid-attack and its
# personal pose, injuries, attachments or materials must not enter this cache.
func _far_mesh()->Mesh:
	var k:String=_actor.mesh_key+("/pair" if _dual else "")+("/young" if _last.get("young",false) else "")
	if _distant.has(k):return _distant[k]
	var table=_actor.get_script().get("stored")
	if not table is Dictionary or not table.has(_actor.mesh_key):return null
	var tool:=SurfaceTool.new()
	var frame={"base":Transform3D.IDENTITY}
	var second={}
	for part in table[_actor.mesh_key]:
		var tag:String=part[0]
		var parent:String=part[1]
		var off:=Transform3D(Basis.IDENTITY,part[2])
		frame[tag]=frame[parent]*off
		if tag=="skull" and _neck!=null:
			var size:=Basis.from_scale(_neck.scale)
			frame[tag]=frame[parent]*Transform3D(size,_neck.position)
			if _dual:
				second[tag]=frame[parent]*Transform3D(size,_mirror_pivot.position)
				tool.append_from(_fork.mesh,0,frame[parent])
		elif second.has(parent):
			second[tag]=second[parent]*off
		if part[3] is Mesh:
			tool.append_from(part[3],0,frame[tag])
			if second.has(tag):tool.append_from(part[3],0,second[tag])
	if _distant.size()>=FAR_LIMIT:_distant.erase(_distant.keys().front())
	_distant[k]=tool.commit()
	return _distant[k]

func _distance(level:int):
	if _level!=level:
		if level==2 and _fused==null:
			var proxy:=_far_mesh()
			if proxy!=null:_fused=_mesh(_pivot,proxy,"WildlifeDistance")
			else:level=1
		_level=level
		_body.visible=level<2 and _visible
		if _fused!=null:_fused.visible=level==2 and _visible
		if _halo!=null:_halo.visible=level<2
	for part in _plates:part.visible=level==0

func _set_materials(s:Dictionary):
	var wet:=Vector3(s.get("wetness",0.),s.get("snow",0.),s.get("mud",0.)).clamp(Vector3.ZERO,Vector3.ONE)
	var dye:Color=s.get("tint",Color.WHITE)
	var food:String=s.get("diet","")
	var tone:Color=Food.PALETTE[food][1] if Food.PALETTE.has(food) else Color.WHITE
	var kind:=2 if _base in ["hw033","hw039","hw048","hw050","dragon"] else (3 if _base in GEL or _base=="slime" else 1)
	if _food=="iron" or _base in ["hw009","hw036","hw080","hw081","hw082","hw083","hw095","hw097","hw100"]:kind=4
	var params={
		"tint":Vector3(dye.r,dye.g,dye.b),"morph":TYPES.get(s.get("morph","normal"),0),
		"weather":wet,"night":float(s.get("night",false)),"height":_height*_pivot.scale.y,
		"markings":_phase,"surface_kind":kind,"lod":_level,
		"growth":s.get("growth",0.) if _food=="" and Food.PALETTE.has(food) else 0.,
		"diet_color":Vector3(tone.r,tone.g,tone.b),"wound":s.get("wound",0.),
		"aged":float(s.get("ancient",false)),"legend":float(s.get("legendary",false)),
		"side":1. if _phase>PI else -1.,"scar":s.get("scar",false) or s.get("broken",false),
		"broken":s.get("broken",false),"fracture":FRACTURE.get(_base,0)}
	if _uniforms.is_empty():
		for m in _mask:_palette[m].set_shader_parameter("head",_mask[m])
	for k in params:
		if _uniforms.get(k)!=params[k]:
			for mat:ShaderMaterial in _palette.values():mat.set_shader_parameter(k,params[k])
	_uniforms=params

func apply(actor,state:Dictionary)->bool:
	if not is_instance_valid(actor) or not ("kind" in actor and "body" in actor and "rig" in actor) or not is_instance_valid(actor.body):
		detach()
		return false
	var base:String=actor.kind.get_slice("/",0)
	if state.is_empty() or not Traits.valid_base(base) or base!=state.get("base",""):
		detach()
		return false
	var key:String=actor.kind+"|"+str(state.get("entity_id",""))+"|"+str(state.get("two_heads",false))+"|"+str(state.get("legendary",false))+"|"+str(state.get("young",false))
	if _actor!=actor or not is_instance_valid(_body) or actor.body!=_body or key!=_key:
		detach()
		_bind(actor,state)
		_key=key
	if _last==state:return true
	_last=state.duplicate()
	_phase=TAU*posmod(int(state.get("seed",0)),317)/317.
	var growth:=1.066 if state.get("strong",false) else 1.
	_pivot.scale=Vector3(growth,1.,1.)*clampf(state.get("scale",1.),.25,2.5)
	if _neck!=null:
		var factor:float=(.843 if _dual else 1.)*(1.13 if state.get("young",false) else 1.)
		_neck.scale=Vector3.ONE*factor
		if _dual:_mirror_pivot.scale=_neck.scale
	_bud(state)
	_distance(clampi(int(state.get("lod",0)),0,2))
	_set_materials(state)
	animate(0.)
	return true

func animate(delta:float):
	if not is_instance_valid(_body):return
	_time+=delta
	var h:float=_actor.global_position.y if _actor.is_inside_tree() else _actor.position.y
	if absf(_old_ground-h)>.012:
		_old_ground=h
		for mat in _palette.values():mat.set_shader_parameter("ground",h)
	if _level==2:
		_fused.transform=_body.transform
		_pivot.rotation=Vector3.ZERO
		return
	var t:=_time+_phase
	var mode:String=_last.get("mode","rest")
	var pain:float=_last.get("wound",0.)
	var breathe:=sin(t*3.1)
	var moving:float=_actor.pace
	var sway:float=sin(_actor.step)*moving
	var scar_limp:=pain*(.045+.045*sway)
	_pivot.rotation.z=scar_limp*(1. if _phase<PI else -1.)
	if _halo!=null:
		_halo.position=_body.position+Vector3.UP*(_height+.056*breathe)
		_halo.rotation=Vector3(.06*sin(t),t*.52,.085*cos(t))
	if _neck!=null:
		var yaw:=0.
		var pitch:=0.
		match mode:
			"flee":
				yaw=.63*pow(maxf(0.,sin(t*3.6)),4.)
				pitch=.16+.073*sway
			"guard","defend","challenge":
				yaw=.24*sin(t*2.7)
				pitch=.157+.058*breathe
			"forage":
				pitch=-.44+.091*sin(t*4.85)
				yaw=.15*sin(t*2.34)
			"hunt":
				pitch=-.17-.066*sway
			"rest","camp":
				pitch=-.085+.059*breathe
			_:
				yaw=.047*sin(t)
		_neck.rotation=Vector3(pitch-pain*.14,yaw+(.176 if _dual else 0.),.056*pain)
		if _dual:
			_mirror_pivot.rotation=Vector3(pitch+.079*sin(t*2.63),-.196-yaw+.061*sin(t*3.75),-.046)
			_mirror.rotation=_skull.rotation
			for pair in _mirrored_limbs:
				pair[1].transform=pair[0].transform
				if pair[2]:pair[1].rotation.x-=.081*(1.+sin(t*5.25))
	elif _base in GEL or _base=="slime":
		_pivot.rotation.x=-.117+sin(t*4.)*.041 if mode=="forage" else (.087*sway if mode=="flee" else 0.)
	if _level==0:
		for part in _plates:part.rotation.z=.021*sin(t*3.3)

func detach():
	if is_instance_valid(_body):
		_body.visible=_visible
		if is_instance_valid(_skull):
			_skull.reparent(_neck.get_parent(),false)
			_skull.get_parent().move_child(_skull,_previous_skull_index)
			_skull.position=_skull_pose.origin
			_neck.free()
			if is_instance_valid(_mirror_pivot):
				if is_instance_valid(_fork):_fork.free()
				_mirror_pivot.free()
		for row in _saved:
			if is_instance_valid(row[0]):
				row[0].material_override=row[1]
				row[0].visible=row[2]
		for part in _plates:
			if is_instance_valid(part):part.free()
		_body.reparent(_actor,false)
		_actor.move_child(_body,_previous_body_index)
	if is_instance_valid(_pivot):_pivot.free()
	_mirrored_limbs.clear()
	_saved.clear()
	_palette.clear()
	_mask.clear()
	_plates.clear()
	_last.clear()
	_uniforms.clear()
	_level=-1
	_stage=""
	_old_ground=-INF
	_time=0.
	_fused=null
	_halo=null
	_fork=null
	_mirror=null
	_skull=null
	_actor=null
	_body=null
	_neck=null
	_mirror_pivot=null
	_pivot=null
	_key=""
	_dual=false
