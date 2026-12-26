extends Node3D
## Small faceted rigs. Geometry is merged per animated limb, then shared by
## every subsequent instance of the same creature. Model looks along -Z.
const Growth=preload("res://ecology/features.gd")
const Gel=preload("res://ecology/slime_features.gd")
const Diet=preload("res://ecology/diet.gd")
var food_kind:=""
var food_species:=""
var painting:=false
func change_form(id:String):
	if figures813!=null:figures813.release()
	body.free()
	rig.clear()
	setup(id)

const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const O=Vector3.ZERO
const INK=Color("19192b")
const GOLD=Color("ffbf43")
const SUN=Color("ffe994")
const BROWN=Color("774129")
const LEATHER=Color("442936")
const SILVER=Color("acccdc")
const LINEN=Color("fbecce")
const SKIN=Color("f9ba85")
const BLUE=Color("1a5097")
const RED=Color("e92f39")
const SEA=Color("218290")
const BONE=Color("eee3cb")
const JADE=Color("45ffcc")
## Adapted from the shape helpers in Heimweg 0.8.5, MIT, SaschaSch1984 / NEST84.
## The cache holds only meshes and part transforms. Each instance animates independently.
static var stored:Dictionary={}
static var mat:StandardMaterial3D
static var runes:ShaderMaterial
static var dye_shader:Shader
var template_id:=""
var tint_color:=Color.TRANSPARENT
var mesh_key:String
var rig:Dictionary={}
var clock:=0.0
var step:=0.0
var pace:=0.0
var a:=PackedVector3Array()
var ns:=PackedVector3Array()
var cs:=PackedColorArray()
var origin:=O
var active:MeshInstance3D
var body:Node3D
var has_runes:=false
var kind:String
var species:int
var tag_height:=1.6

# Eine Materialinstanz pro gefärbtem Wesen. Die Basismeshes im Cache bleiben
# unverändert, auch wenn Vorlage und mehrere Varianten zugleich sichtbar sind.
func _dye()->ShaderMaterial:
	if dye_shader==null:
		dye_shader=Shader.new()
		dye_shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform vec3 dye : source_color;
void fragment(){
	vec3 base=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
	float value=dot(base,vec3(.30,.58,.12));
	float ink=1.0-smoothstep(.72,1.0,value);
	vec3 coat=dye*min(1.35,1.9*value);
	ALBEDO=mix(base,coat,.83*ink);
	ROUGHNESS=.72;
	EMISSION=ALBEDO*(1.-COLOR.a)*(1.12+.27*sin(TIME*3.1+VERTEX.y*6.));
}"""
	var dye:=ShaderMaterial.new()
	dye.shader=dye_shader
	dye.set_shader_parameter("dye",tint_color)
	return dye

func setup(id:String)->void:
	kind=id
	mesh_key=template_id if template_id!="" else id
	food_kind=Diet.profile(mesh_key)
	food_species=Diet.base(mesh_key)
	species=(int(food_species.right(3))-1)%25
	clock=randf_range(0,TAU)
	body=Node3D.new()
	add_child(body)
	rig["base"]=body
	if stored.has(mesh_key):
		for t in stored[mesh_key]:
			var n:=MeshInstance3D.new()
			rig[t[1]].add_child(n)
			n.position=t[2]
			n.mesh=t[3]
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rig[t[0]]=n
	else:
		if mat==null:
			mat=StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo=true
			mat.vertex_color_is_srgb=true
			mat.roughness=.76
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			runes=ShaderMaterial.new()
			runes.shader=Shader.new()
			runes.shader.code="""
shader_type spatial;
render_mode cull_disabled;
void fragment(){
	ALBEDO=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
	ROUGHNESS=.72;
	EMISSION=ALBEDO*(1.-COLOR.a)*(1.12+.27*sin(TIME*3.1+VERTEX.y*6.));
}"""
		stored[mesh_key]=[]
		painting=food_kind!=""
		sculpt(species)
		_finish()
		painting=false
		if food_kind!="":
			if food_species in Diet.SLIME:Gel.grow(self,food_species,food_kind)
			else:Growth.grow(self,food_species,food_kind)
			_finish()
		active=null
	pose(0.,false,0.)
	var dye:=_dye() if tint_color.a>0. else null
	tag_height=0.0
	for limb in rig.values():
		if limb is MeshInstance3D and limb.mesh:
			if dye!=null:limb.material_override=dye
			var at:Transform3D=limb.transform
			var parent=limb.get_parent()
			while parent!=self:
				at=parent.transform*at
				parent=parent.get_parent()
			var bounds:AABB=at*limb.mesh.get_aabb()
			tag_height=maxf(tag_height,bounds.end.y+.16)

var figures813
func pose(delta:float,moving:bool,attack:float)->void:
	if figures813!=null and delta>0.:
		figures813.present(self,delta,moving,attack)
	else:
		_native_pose813(delta,moving,attack)

func _native_pose813(delta:float,moving:bool,attack:float)->void:
	clock+=delta
	if figures813==null or not figures813.driving:
		pace=move_toward(pace,1. if moving else 0.,delta*7.)
		step+=delta*(2.+pace*9.)
	animate(species,clock,step,pace,sin(clampf(attack,0,1)*PI))

	if food_kind!="" and not food_species in Diet.SLIME:
		Growth.animate(self,food_species,food_kind,clock,step,pace,sin(clampf(attack,0,1)*PI))

func sculpt(_i:int)->void:pass

func animate(_i:int,_t:float,_phase:float,_pace:float,_hit:float)->void:pass

func _part(label:String,at:Vector3=O,parent:String="base")->void:
	_finish()
	active=MeshInstance3D.new()
	active.position=at
	var obj:Node3D=rig[parent]
	while obj!=body:
		active.position-=obj.position
		obj=obj.get_parent()
	rig[parent].add_child(active)
	rig[label]=active
	origin=at
	active.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stored[mesh_key].append([label,parent,active.position,null])

func _finish()->void:
	if a.is_empty():return
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=a
	arrays[Mesh.ARRAY_NORMAL]=ns
	arrays[Mesh.ARRAY_COLOR]=cs
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	m.surface_set_material(0,mat)
	if has_runes:m.surface_set_material(0,runes)
	has_runes=false
	active.mesh=m
	stored[mesh_key][-1][3]=m
	a=PackedVector3Array()
	ns=PackedVector3Array()
	cs=PackedColorArray()

func _tri(p:Vector3,q:Vector3,r:Vector3,c:Color)->void:
	if painting:
		if not (food_species in Diet.SLIME and c in [Color("181532"),Color("fff9df"),Color("fd92ac"),Color("ff887f"),GOLD,SUN]):
			if food_species in Diet.SLIME and c in [Color("118ee7"),Color("ff5f24"),Color("7940b9"),Color("1555ca"),Color("1678c7"),Color("28d4ca"),Color("ee64a8")]:
				var palette=Growth.PALETTE[food_kind]
				c=palette[1].lerp(palette[2],.54 if food_kind in ["tide","honey","ember","soul","moss"] else .36)
			else:c=Growth.tone(c,food_species,food_kind)
	if c.a<.975:has_runes=true
	var normal:=(q-p).cross(r-p)
	if normal.length_squared()<1e-14:return
	normal=normal.normalized()
	a.append(p-origin)
	a.append(r-origin)
	a.append(q-origin)
	for j in 3:
		ns.append(normal)
		cs.append(c)

func _quad(p:Vector3,q:Vector3,r:Vector3,s:Vector3,c:Color)->void:
	_tri(p,q,r,c)
	_tri(r,s,p,c)

# Elliptical cross-sections [height, x radius, z radius, optional z and x offsets].
func _form(base:Vector3,rings:Array,c:Color,n:int=8,basis:Basis=Basis.IDENTITY)->void:
	var prev:=[]
	for i in rings.size():
		var section:Array=rings[i]
		var at:=base+basis*Vector3(section[4] if section.size()>=5 else 0,section[0],section[3] if section.size()>=4 else 0)
		var row:=[]
		for j in n:
			var u:float=(float(j)+.5)*TAU/n
			row.append(at+basis*Vector3(section[1]*cos(u),0,section[2]*sin(u)))
		for j in n:
			if i==0:_tri(at,row[j-1],row[j],c)
			else:_quad(prev[j-1],row[j-1],row[j],prev[j],c)
			if i==rings.size()-1:_tri(at,row[j],row[j-1],c)
		prev=row

func _rod(p:Vector3,q:Vector3,r:float,end:float,c:Color,n:int=6)->void:
	var v:=(q-p).normalized()
	var axis:=v.cross(X if absf(v.x)<.93 else Z).normalized()
	_form(p,[[0,r,r],[p.distance_to(q),end,end]],c,n,Basis(axis,v,axis.cross(v)))

func _egg(p:Vector3,x:float,y:float,z:float,c:Color,n:int=8)->void:
	_form(p,[[-y,.33*x,.33*z],[-y*.48,x*.92,z*.92],[y*.23,x,z],[y*.78,.69*x,.69*z],[y,.15*x,.15*z]],c,n)

func _square(p:Vector3,x:float,y:float,z:float,c:Color)->void:
	_form(p,[[-y*.5,x*.707,z*.707],[y*.5,x*.707,z*.707]],c,4)

func _gem(p:Vector3,x:float,y:float,z:float,c:Color)->void:
	_form(p,[[-y,0,0],[0,x,z],[y,0,0]],c,5)

