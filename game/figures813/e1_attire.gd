extends RefCounted
## E2. Each resident uses the existing limb batches and dyes. Only the player,
## Elske and Falk have an additional, shared mesh for their distinctive trim.
const Surface=preload("res://figures813/e1_attire.gdshader")
const Cut=preload("res://figures813/e1_attire_cut.gd")
const SLEEVES=["trunk","larm","rarm","lleg","rleg","lshin","rshin","lfoot","rfoot"]
const ROLES={"hero":0,"elske":1,"falk":2,"person":3,"borik":3,"watch":3}
const ELSKE_CUT=[1,1,0,Color("f1cca1"),Color("e1a352"),false]
const FALK_CUT=[2,1,0,Color("3c6290"),Color("cf9347"),false]
const TOWN=3
const WORK=4
const HOUSE=5
const WAYFARER=6
const CHILD=7
const ELDER=8
const GUARD=9
const CAPE=10
const SKIRT=11
const LONG=["girl","maid","woman","mother","grandma","liora","yuna","mira","elou","sabela","mareva","rike","elin","lina1","lina2","lina3","lina4","oskar","asgard","asgardfight","ally1"]
static var _patterns:Dictionary={}
static var _library:Dictionary={}
static var _prepared:=false
var _cloth:ShaderMaterial
var _seams:ShaderMaterial
var _wet:=-1.
var _reduced:=false
var _tail:=false
var _wind:=0.
var _joint:MeshInstance3D
var _collar:MeshInstance3D
var _parts:Array[MeshInstance3D]=[]
var _cape:ShaderMaterial
var _hem:ShaderMaterial
var _swing:=0.
var _style:=-1
var _pooled:=false
var _tagged:=-1
var _level:=-1

static func _material(role:int,detail:bool,fine:=true,wet:=0.)->ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=Surface
	mat.set_shader_parameter("role",role)
	mat.set_shader_parameter("seam",detail)
	mat.set_shader_parameter("wind",0.)
	mat.set_shader_parameter("fine",fine)
	mat.set_shader_parameter("wet",wet)
	return mat

# These materials are immutable once allocated. The full range comprises
# seven fibres, two detail bands and nine wetness levels, independent of NPC count.
static func _stock(style:int,fine:bool,level:int)->ShaderMaterial:
	var key:=style*32+int(fine)*16+level
	if not _library.has(key):_library[key]=_material(style,false,fine,level*.125)
	return _library[key]

static func prepare()->void:
	if _prepared:return
	_prepared=true
	for style in range(TOWN,GUARD+1):
		_stock(style,true,0)
		_stock(style,false,0)
	_template(ELSKE_CUT)
	_template(FALK_CUT)

static func _family(a)->int:
	if a.kind in ["boy","girl","lina1","lina2","elou"]:return CHILD
	if a.kind in ["grandpa","grandma"]:return ELDER
	if a.kind in ["smith","hasko","rike","elin","innkeeper","jorin"]:return WORK
	if a.e1_role in ["borik","watch"] or a.bulky or a.kind in ["teren","armor","crossbow"]:return GUARD
	if a.kind in a.HOUSE or a.kind in a.LINA or a.ghoul:return HOUSE
	if a.kind in ["ally0","ally1","ally2"]:return WAYFARER
	return TOWN

static func _template(key:Array)->ArrayMesh:
	if not _patterns.has(key):
		if _patterns.size()>=16:
			for previous in _patterns.keys():
				if previous[0]==0:
					_patterns.erase(previous)
					break
		_patterns[key]=Cut.new().make(key)
	return _patterns[key]

func _pattern(a,role:int)->Array:
	if role==1:return ELSKE_CUT
	if role==2:return FALK_CUT
	var dye:Color
	var mode:int=a._item("cloak")
	var pack:int=a._item("pack")
	if mode==0:
		dye=a._dye("shirt",Color("273650") if a._item("shirt")==1 else a.DYE[a._item("shirt")])
	elif mode==1:
		dye=a._dye("cloak",a.SCARVES[a.costume[2]])
	else:
		dye=a._dye("cloak",a.DYE[mode]).lightened(.15)
	var trim:Color=a._trim("cloak") if mode>0 else a._trim("shirt")
	_tail=mode==1
	return [role,mode,pack,Color(dye,1.),Color(trim,1.),a.costume[5]>0]

func fit(actor)->void:
	if not ROLES.has(actor.e1_role) or not actor.rig.has("trunk"):return
	var joint:MeshInstance3D=actor.rig.trunk
	if joint==_joint and is_instance_valid(_joint):return
	_joint=joint
	_tail=false
	_wet=-1.
	_level=-1
	_reduced=false
	_wind=0.
	_swing=0.
	_tagged=-1
	_cape=null
	_hem=null
	_collar=null
	_seams=null
	_parts.clear()
	var role:int=ROLES[actor.e1_role]
	_pooled=role==TOWN
	_style=_family(actor) if _pooled else role
	_cloth=_stock(_style,true,0) if _pooled else _material(role,false)
	for k in SLEEVES:
		var part=actor.rig.get(k)
		if not (part is MeshInstance3D and part.mesh and part.mesh.get_surface_count()==1):continue
		if part.material_override or part.get_surface_override_material(0):continue
		var stock=part.mesh.surface_get_material(0)
		# Preserve forged materials, enchanted surfaces and every head.
		if stock!=actor.tailoring812 and not (_pooled and (actor.bulky or actor.ghoul) and stock==actor.mat):continue
		if role==0:part.set_surface_override_material(0,_cloth)
		elif k=="trunk" and actor.kind in LONG and actor.kind!="mira":
			# The hand, upper torso and hem are separate motion domains.
			# Mira's original counter batch includes both boots and stays rigid.
			_hem=_material(SKIRT+_style,false)
			part.material_override=_hem
		else:
			part.material_override=_cloth
			if _pooled:_parts.append(part)
	var cape=actor.rig.get("cape")
	if cape is MeshInstance3D and cape.mesh and cape.mesh.get_surface_count()==1 and cape.mesh.surface_get_material(0)==actor.silk and not cape.material_override and not cape.get_surface_override_material(0):
		_cape=_material(CAPE,false)
		# Let the original forge weather layer retain priority.
		cape.set_surface_override_material(0,_cape)
		cape.extra_cull_margin=maxf(.17,cape.extra_cull_margin)
	if _pooled:return
	_seams=_material(role,true)
	var key:=_pattern(actor,role)
	_collar=MeshInstance3D.new()
	_collar.name="E1Kragen"
	_collar.mesh=_template(key)
	_collar.material_override=_seams
	_collar.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_collar.extra_cull_margin=.22 if _tail else 0.
	joint.add_child(_collar)

func _exchange(a,film:float,reduced:bool)->void:
	# Several professions share a body. Their authored role is bound after setup.
	var rebind:=false
	if a.figures813!=null and a.figures813._style!=null:
		var style=a.figures813._style
		if _tagged!=style._role and style._owner==a:
			_tagged=style._role
			var before:=_style
			_style=_family(a)
			if style._role==style.WATCH:_style=GUARD
			elif style._role in [style.CRAFT,style.TRADER,style.COUNTER]:_style=WORK
			elif style._role==style.WAYFARER:_style=WAYFARER
			rebind=_style!=before
			if rebind and _hem:_hem.set_shader_parameter("role",SKIRT+_style)
	var level:=roundi(film*8.)
	if not rebind and level==_level and reduced==_reduced:return
	_level=level
	var next:=_stock(_style,not reduced,level)
	if next==_cloth:return
	for part in _parts:
		if part.material_override==_cloth:part.material_override=next
	_cloth=next

func animate(actor,dt:float,wet:float,reduced:bool)->void:
	if not is_instance_valid(_joint):return
	var film:=clampf(wet,0.,1.) if is_finite(wet) else 0.
	if _pooled:
		_exchange(actor,film,reduced)
		if not _hem and not _cape:
			_reduced=reduced
			_wet=film
			return
	var far:bool=reduced and actor.figures813!=null and actor.figures813.lod==2
	if _collar and _style!=0 and _collar.visible==far:_collar.visible=not far
	var rain:=absf(film-_wet)>.006 or (_wet!=film and film in [0.,1.])
	if rain or _reduced!=reduced:
		for layer in [null if _pooled else _cloth,_seams,_hem,_cape]:
			if layer!=null:
				if rain:layer.set_shader_parameter("wet",film)
				if _reduced!=reduced:layer.set_shader_parameter("fine",not reduced)
		if rain:_wet=film
		_reduced=reduced
	if far or dt<=0. or not is_finite(dt):return
	if _cape or _tail:
		_wind=fposmod(_wind+dt*(2.14+2.25*clampf(actor.pace,0.,1.)),TAU*8.)
		if _tail:_seams.set_shader_parameter("wind",_wind)
		if _cape:_cape.set_shader_parameter("wind",_wind)
	if _hem:
		var wave:=sin(actor.step-.57)*clampf(actor.pace,0.,1.)
		if absf(wave-_swing)>.005 or (wave==0. and _swing!=0.):
			_swing=wave
			_hem.set_shader_parameter("wind",wave)
