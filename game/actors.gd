extends Node3D
## Small faceted rigs. Geometry is merged per animated limb, then shared by
## every subsequent instance of the same creature. Model looks along -Z.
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
const Identity=preload("res://identity.gd")
const ForgeView=preload("res://forge810/appearance.gd")
const ForgeWeapon=preload("res://forge810/visual_weapon.gd")
const ArsenalModels=preload("res://arsenal/models.gd")
const HAIR=Identity.HAIR
const SKINS=Identity.SKINS
const CLOAKS=Identity.CLOAKS
const SCARVES=Identity.SCARVES
const PLATE=[BROWN,Color("a55027"),Color("8da5bc"),Color("231c35"),Color("2897b9")]
const METAL=[GOLD,Color("ffbb6c"),SILVER,Color("f45f67"),Color("89f9fc")]
const BONE=Color("eee3cb")
const JADE=Color("45ffcc")
const GHOULS=["kuno","birk","mats","hannes"]
const HOUSE=["brannok","kareth","dhoran","teren","ravna","asgard","asgardfight","yuna","liora","sabela","tavia","hasko","mareva","rike","elin","elou","oskar","armor","crossbow"]
const LINA=["lina1","lina2","lina3","lina4"]
const DIMENSIONS={"mira":.94,"yuna":.94,"liora":.962,"tavia":.937,"theo":1.166,"spirit":1.081,"goblin":.704,"skeleton":1.01,"wraith":1.101,"lina1":.665,"lina2":.86,"lina3":.953,"lina4":.968,"elou":.822,"elin":.912,"sabela":.956,"hasko":1.012,"innkeeper":1.047,"smith":1.012,"birk":1.02,"mats":.941,"hannes":1.031}
static var stored:Dictionary={}
static var sentries:Dictionary={}
static var mat:StandardMaterial3D
static var moonlight:StandardMaterial3D
static var silk:ShaderMaterial
static var portrait812:ShaderMaterial
static var tailoring812:ShaderMaterial
var tailored_rig:=false
var portrait_uv:=PackedVector2Array()
static var jelly:ShaderMaterial
var kind:String
var mounted:=false
var outfit_data:Dictionary={}
var has_runes:=false
var has_finish:=false
var heritage:=0
static var runes:ShaderMaterial
const VILLAGERS=["boy","youth","man","father","grandpa","girl","maid","woman","mother","grandma"]
const CLOTHING=["head","necklace","shoulder","shirt","gloves","belt","legs","boots","cloak","pack","offhand","quiver","pouch"]
const DYE=[Color("453744"),Color("93563a"),Color("276749"),Color("6983ae"),Color("633796"),Color("ad3632"),Color("211d35"),Color("148296")]
const TRIM=[INK,Color("eed39a"),Color("dfbe69"),SILVER,Color("f7c469"),Color("ffbf64"),Color("ee4560"),Color("8affff")]
const LIFE_PALETTE=["993446","13756d","753ab1","a66426","407537","28599a","59456a","9d3759","146674","676145","7d3c33","3c7f5a","7b5950","483a88","34648c","a14c35"]
var costume:=[0,0,0,0,0,0]
var mesh_key:String
var ghoul:=false
var shadow:=false
var baby:=false
var size:=1.
var rig:Dictionary={}
var clock:=0.0
var step:=0.0
var pace:=0.0
const Motion=preload("res://motion810.gd")
var stride_speed:=0.
var steering:=0.
var push:=0.
var stride_distance:=-1.
var tumble_time:=-1.
var tumble_dir:=Vector2.UP
var look_yaw:=0.
var eye_contact:=0.
var salutation:=0.
var noticed:=false
var a:=PackedVector3Array()
var ns:=PackedVector3Array()
var cs:=PackedColorArray()
var origin:=O
var active:MeshInstance3D
var body:Node3D
var canine:=false
var bulky:=false
var seated:=false

const E1=preload("res://figures813/e1_model.gd")
var e1_role:=""
var e1_model

func setup(id:String,sample:String="")->void:
	e1_role=E1.role_for(self,id,sample)
	kind=id
	canine=id in ["theo","wolf","spirit"]
	bulky=id in ["brannok","kareth","dhoran"]
	ghoul=id in GHOULS
	shadow=id=="wraith"
	baby=id=="elian" or id=="alva"
	seated=id=="tavia"
	clock=randf_range(0,6.28)
	size=1.145 if bulky else DIMENSIONS.get(id,1.0)
	if id in VILLAGERS:
		size=[.698,.875,1.0,1.009,.945,.673,.864,.963,.964,.921][VILLAGERS.find(id)]
	if id=="drake":size=.82
	if id=="hatchling":size=.236
	if id=="titan":size=1.247
	_build()
	if id in ["armor","crossbow"]:_sentry_lod()

# All 33 autonomous sentries can be in sight from the hill. Share one merged
# mesh for each far silhouette and keep individual limbs only in combat range.
func _sentry_lod()->void:
	if not sentries.has(kind):
		var tool:=SurfaceTool.new()
		var base:=body.global_transform.affine_inverse()
		for part in rig.values():
			if part is MeshInstance3D:tool.append_from(part.mesh,0,base*part.global_transform)
		tool.set_material(mat)
		sentries[kind]=tool.commit()
	var far:=MeshInstance3D.new()
	far.mesh=sentries[kind]
	far.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.visibility_range_begin=22.
	far.visibility_range_begin_margin=.75
	body.add_child(far)
	for part in rig.values():
		if part is MeshInstance3D:part.visibility_parent=part.get_path_to(far)

# Rebuilding the visual rig leaves the actor's transform, AI and shadow children intact.
# Only the latest wardrobe is retained for reuse. Every other instance owns its meshes.
func dress(hair:int,skin:int,cloak:int,style:int,weapon:int,armor:int)->void:
	if kind!="hero":return
	var next:=[clampi(hair,0,7),clampi(skin,0,7),clampi(cloak,0,7),clampi(style,0,2),clampi(weapon,0,5),clampi(armor,0,4)]
	if costume==next and outfit_data.is_empty():return
	costume=next
	outfit_data={}
	_refresh()

func saddle(riding:bool)->void:
	mounted=riding
	if kind=="hero":pose(0.,false,0.)

func life_style(index:int)->void:
	if kind not in VILLAGERS:return
	var style:=posmod(index,16)
	if heritage==style:return
	heritage=style
	_refresh()

func outfit(config:Dictionary)->void:
	if kind!="hero":return
	var next:=[clampi(config.get("hair",0),0,7),clampi(config.get("skin",0),0,7),clampi(config.get("cape_color",0),0,7),clampi(config.get("style",0),0,2),clampi(config.get("weapon",0),0,5),clampi(config.get("armor",0),0,4)]
	var data={"portrait":Identity.clean_profile(config.get("portrait",{}),next[3]),"greeting":config.get("greeting",false),"dyes":config.get("dyes",{}).duplicate(true),"glow":config.get("glow",{}).duplicate(true)}
	if config.has("arsenal"):data.arsenal=config.arsenal.duplicate(true)
	if config.has("ring_models") and config.ring_models.size()==10:
		data.ring_models=config.ring_models.duplicate(true)
	for key:String in CLOTHING:data[key]=clampi(config.get(key,0),0,6 if key=="pouch" else 7)
	if next==costume and data==outfit_data:return
	costume=next
	outfit_data=data
	_refresh()

func _refresh()->void:
	if figures813!=null:figures813.release()
	e1_model=null
	body.visible=false
	body.queue_free()
	rig.clear()
	_build()

func _build()->void:
	has_finish=false
	if kind=="hero":
		for rings in outfit_data.get("ring_models",[]):
			if not rings.is_empty():
				has_finish=true
				break
		for item in outfit_data.get("arsenal",{}).values():
			if item.get("surface","")!="" or item.has("forge810"):
				has_finish=true
				break
	var id:=kind
	mesh_key=id
	if id in VILLAGERS:mesh_key=id+str(heritage)
	if id=="hero" and (costume!=[0,0,0,0,0,0] or not outfit_data.is_empty()):
		mesh_key="outfit"+str(costume)+str(outfit_data)+(":e2:hero" if e1_role=="hero" else "")
		for slot:String in stored.keys():
			if slot.begins_with("outfit") and slot!=mesh_key:stored.erase(slot)
	if e1_role!="" and not mesh_key.begins_with("outfit"):mesh_key+=":e2:"+e1_role
	body=Node3D.new()
	add_child(body)
	rig["base"]=body
	if mat==null:
		tailoring812=ShaderMaterial.new()
		tailoring812.shader=preload("res://tailoring812.gdshader")
		portrait812=ShaderMaterial.new()
		portrait812.shader=preload("res://portrait812.gdshader")
		mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.roughness=.71
		mat.rim_enabled=true
		mat.rim=.24
		mat.rim_tint=.81
		moonlight=mat.duplicate()
		moonlight.emission_enabled=true
		moonlight.emission=Color("155bbc")
		moonlight.emission_energy_multiplier=.58
		moonlight.rim_enabled=true
		moonlight.rim=.86
		moonlight.rim_tint=.48
		jelly=ShaderMaterial.new()
		jelly.shader=Shader.new()
		# Faux translucency keeps the opaque depth pass. No screen read, no
		# alpha-sorting artifacts against water, grass or another slime.
		jelly.shader.code="""
shader_type spatial;
varying vec3 surface;
void vertex() { surface = VERTEX; }
void fragment() {
	vec3 base = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
	float edge = pow(1.0-max(0.0,dot(NORMAL,VIEW)),2.4);
	float lit = smoothstep(0.02,0.5,surface.y);
	float caustic = 0.5 + 0.5*sin(57.0*surface.y + sin(surface.x*23.0+TIME*2.4) + surface.z*15.0);
	float gel = step(0.22,base.g);
	ALBEDO=base*mix(1.0,0.54+0.38*lit,gel);
	ROUGHNESS=.21;
	SPECULAR=.64;
	EMISSION=gel*(base*(.10+.11*caustic) + vec3(.34,1.,.86)*edge*.78);
}"""
		silk=ShaderMaterial.new()
		silk.shader=Shader.new()
		silk.shader.code="""
shader_type spatial;
render_mode vertex_lighting;
varying vec2 weave;
void vertex(){
	weave=VERTEX.xy;
	float drop = clamp(-VERTEX.y, 0.0, 1.0);
	float scarf = max(0.0, -VERTEX.x-0.28);
	float v = TIME*3.35 + VERTEX.x*6.0 - drop*5.0;
	VERTEX.z += drop*drop*0.058*sin(v) + scarf*0.055*cos(v);
	VERTEX.x += drop*drop*0.048*cos(v*0.7);
	VERTEX.y += scarf*0.071*sin(v*1.1);
}
void fragment(){
	ALBEDO=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
	float thread = 1.0-smoothstep(0.0015,0.008,max(fwidth(weave.x),fwidth(weave.y)));
	ALBEDO *= 1.0+thread*0.052*sin(weave.x*1170.0)*sin(weave.y*1046.0);
	ROUGHNESS=0.93;
	EMISSION=ALBEDO*(1.-COLOR.a)*(1.12+.31*sin(TIME*3.1));
}"""
		runes=ShaderMaterial.new()
		runes.shader=Shader.new()
		runes.shader.code="""
shader_type spatial;
render_mode vertex_lighting;
void fragment(){
	ALBEDO=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
	ROUGHNESS=.72;
	EMISSION=ALBEDO*(1.-COLOR.a)*(1.4+.37*sin(TIME*3.7+VERTEX.y*6.));
}"""
	if e1_role!="" and not stored.has(mesh_key):E1.fetch(self)
	if stored.has(mesh_key):
		for t in stored[mesh_key]:
			var n:=MeshInstance3D.new()
			rig[t[1]].add_child(n)
			n.position=t[2]
			n.mesh=t[3]
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rig[t[0]]=n
		_adjust_portrait()
		pose(0.,false,0.)
		return
	stored[mesh_key]=[]
	if canine:
		_hound()
	elif baby:
		_cradle()
	elif id=="slime":
		_slime()
	elif id in ["boss","titan"]:
		_golem()
	elif id=="hero":
		_avatar()
	elif id=="horse":
		_horse()
	elif id=="skeleton":
		_skeleton()
	elif id in ["dragon","hatchling","drake"]:
		_dragon()
	elif shadow:
		_wraith()
	else:
		_person()
	_finish()
	active=null
	_adjust_portrait()
	pose(0.,false,0.)

func _adjust_portrait()->void:
	if e1_role!="" and not baby:
		e1_model=E1.new()
		e1_model.fit(self)
		return
	# Propagate to cached duplicates as well. The helmet and ornaments
	# remain in the head's local space. Children's silhouettes stay distinct.
	if kind in ["hero","lina1","boy","girl"] or not rig.has("head"):return
	var head=rig.head
	if head is MeshInstance3D and head.mesh and head.mesh.surface_get_material(0)==portrait812:
		head.scale=Vector3(.899,.913,.907)
		head.position.y=.647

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
	# Tailor the torso, belt and layered outerwear together around the waist.
	if kind=="hero" and rig.get("trunk")==active and outfit_data.get("portrait",{}).get("sex",0)==1:
		for i in a.size():
			var p:=a[i]
			var waist:=exp(-pow((p.y-.164)/.169,2))
			var hip:=exp(-pow((p.y+.053)/.095,2))
			p.x*=1.-.094*waist+.061*hip
			a[i]=p
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=a
	arrays[Mesh.ARRAY_NORMAL]=ns
	arrays[Mesh.ARRAY_COLOR]=cs
	var detailed:=not portrait_uv.is_empty() and not has_runes and not (kind=="hero" and has_finish and _kit("head"))
	if detailed:
		portrait_uv.resize(a.size())
		arrays[Mesh.ARRAY_TEX_UV]=portrait_uv
	portrait_uv=PackedVector2Array()
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	m.surface_set_material(0,moonlight if kind=="spirit" else mat)
	if tailored_rig:m.surface_set_material(0,tailoring812)
	if has_runes:m.surface_set_material(0,runes)
	if kind=="slime" and rig.get("trunk")==active:m.surface_set_material(0,jelly)
	if rig.get("cape")==active:m.surface_set_material(0,silk)
	if has_finish:m.surface_set_material(0,ArsenalModels.material_for(rig.get("cape")==active))
	if detailed:m.surface_set_material(0,portrait812)
	has_runes=false
	active.mesh=m
	stored[mesh_key][-1][3]=m
	a=PackedVector3Array()
	ns=PackedVector3Array()
	cs=PackedColorArray()

func _tri(p:Vector3,q:Vector3,r:Vector3,c:Color)->void:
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
	# Curved panels share normals along a seam. Straight blades, gems,
	# cliff faces and the lips of armour keep their cut edges.
	if n>=7 and rings[0][1]>.0001 and rings[-1][1]>.0001:
		var pts:=PackedVector3Array()
		var tint:=PackedColorArray()
		for i in rings.size():
			var section:Array=rings[i]
			var at:=base+basis*Vector3(section[4] if section.size()>=5 else 0,section[0],section[3] if section.size()>=4 else 0)
			var shade:float=lerpf(.169,0.,minf(1.,i*1.6/(rings.size()-1)))
			for j in n+1:
				var u:float=(float(j)+.5)*TAU/n
				var pos:=at+basis*Vector3(section[1]*cos(u),0,section[2]*sin(u))
				pts.append(pos)
				tint.append(c.darkened(shade))
				if j==0:continue
				if i==0:_tri(at,pts[-2],pos,c.darkened(.24))
				elif i==rings.size()-1:_tri(at,pos,pts[-2],c)
		_sew(pts,tint,n+1,Color.TRANSPARENT,true)
		return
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

func _face(p:Vector3,eyes:Color,skin:Color,hair:Color,fem:bool)->void:
	if kind!="hero":p+=Y*.039
	if e1_role!="":E1.portrait(self,p,eyes,skin,hair,fem)
	else:preload("res://portrait.gd").new().make(self,p,eyes,skin,hair,fem)
	if kind=="liora":
		for i in [-1,1]:
			_rod(p+X*i*.12-Y*.04,p+X*i*.25+Y*.05+Z*.05,.039,.001,skin,8)
			_gem(p+X*i*.16-Y*.077,.01,.021,.014,GOLD)
	if kind=="liora" or kind=="yuna":
		var jewel:=p-Y*.004+X*.142-Z*.082
		var fastening:=GOLD if kind=="liora" else SILVER
		_rod(jewel,jewel+Y*.129-Z*.011,.016,.014,fastening)
		_rod(jewel+Y*.045+Z*.022,jewel+Y*.118+Z*.061,.012,.014,fastening)
		_gem(jewel+Y*.031,.035,.053,.026,eyes)
	if kind in ["asgard","asgardfight"]:
		_form(p,[[.031,.15,.174],[.062,.153,.18]],LINEN,24)
	if kind=="rike":
		_egg(p+Y*.156,.248,.096,.212,LINEN,9)
		_form(p,[[.094,.208,.208],[.154,.218,.221]],Color("efe2ca"),10)
	if kind=="smith":
		_form(p,[[.026,.174,.192],[.051,.18,.2],[.087,.176,.193]],Color("a53a27"),18)
		_form(p,[[.028,.177,.195],[.036,.179,.198]],Color("ec934d"),18)
	if kind in ["lina2","lina3","lina4"]:
		var rim:=.363 if kind=="lina2" else .446
		var cap:=Color("453569") if kind!="lina4" else Color("243960")
		_form(p,[[.116,rim,rim*.92],[.145,rim,rim*.93],[.192,.21,.21],[.294,.158,.158,.04,-.043],[.412,.097,.097,.057,-.132],[.478,.055,.055,.061,-.225],[.437,.001,.001,.053,-.373]],cap,12)
		_form(p,[[.115,rim+.006,rim*.935],[.131,rim+.007,rim*.942]],GOLD,12)
		_form(p,[[.179,.241,.237],[.231,.196,.201,.017,-.015]],Color("94528b"),12)
		_gem(p+Y*.199-Z*.212,.042,.065,.038,GOLD)
		_gem(p+Vector3(-.368,.406,.054),.027,.058,.031,SUN)
		if kind=="lina4":
			_rod(p+Vector3(.175,.207,-.047),p+Vector3(.313,.478,.02),.043,.011,LINEN)
			_rod(p+Vector3(.204,.202,-.027),p+Vector3(.362,.385,.026),.043,.009,JADE)
	if kind=="mira":
		for side:int in [-1,1]:
			var center:=p+X*side*.057-Y*.014-Z*.182
			_rod(center-X*side*.042+Y*.006,p-Y*.005-Z*.185,.003,.003,GOLD,6)
			_rod(center+X*side*.044+Y*.004,p+X*side*.144+Y*.007,.003,.002,LEATHER,5)
			for k in 22:
				var u:=float(k)*TAU/22
				var v:=float(k+1)*TAU/22
				_rod(center+Vector3(sin(u),cos(u),0)*.044,center+Vector3(sin(v),cos(v),0)*.044,.003,.003,LEATHER,6)

# Trade counter and guild clerk. Their possessions follow the hands, while
# the belts and loaded pouches are attached to the breathing torso.
func _counter_outfit(chest:Color,linen:Color,hair:Color,eyes:Color,sk:Color)->void:
	var clerk:=kind=="mira"
	var trim:=Color("d4ad67")
	var brass:=Color("9e7042")
	var hide:=Color("623b2c")
	var dark:=Color("382525")
	var armcloth:=Color("f8e6c1") if clerk else Color("dbc399")
	var vest:=Color("76344a") if clerk else chest
	var scarf:=linen if clerk else Color("8c934f")
	_part("trunk",Y*.81)
	_rod(Y*1.35,Y*1.595,.092,.069,sk,15)
	_cloth_shell(O,[[.903,.207,.158,0,.005,.16],[.944,.193,.151,0,.004,.103],[1.021,.18,.142,0,.007,.054],[1.086,.199,.151,0,.007,.116],[1.176,.224,.182,-.006,.005,.071],[1.237,.24,.188,-.004,.003,.031],[1.302,.237,.166,0,.003,.051],[1.374,.248,.136,0,.003,.171],[1.431,.078,.073,0,.001,.171]],vest.lightened(.076))
	if clerk:
		# Pleats open below the waistband. The matching brocade bands follow
		# the pleat profile, rather than forming a rigid cylinder at the hem.
		_cloth_shell(O,[[.064,.368,.288,0,.021,.104],[.16,.353,.277,0,.022,.03],[.37,.316,.25,0,.019,.016],[.59,.281,.217,0,.017,.041],[.779,.245,.178,0,.013,.067],[.899,.205,.152,0,.006,.173]],vest.lightened(.066),13,64)
		for y:float in [.083,.137,.157]:
			var w:=.378-y*.153
			var z:=.298-y*.119
			_cloth_shell(O,[[y,w+.007,z+.007,0,.023,.01],[y+(.032 if y<.1 else .006),w+.004,z+.005,0,.023,.046]],trim if y<.15 else linen,13,64)
		for d:int in [-1,1]:
			_shoe(Vector3(d*.119,.094,-.028),X*d,hide,trim)
			_rod(Vector3(d*.119,.095,-.028),Vector3(d*.119,.36,-.013),.081,.075,dark)
		# Pale hanging stole with a brass point and a double border.
		var pts:=PackedVector3Array()
		var tint:=PackedColorArray()
		for j in 17:
			var v:=j/16.
			for i in 13:
				var u:=(i-6.)/6.
				var z:float=-.179-.131*v+.017*u*u+.006*sin(7.*u+v)
				pts.append(Vector3(u*(.073+.058*v),.871-.617*v-.062*pow(v,5.)*(1.-absf(u)),z))
				tint.append((trim if i in [0,12] or j in [15,16] else linen).darkened(.095+.073*cos(u*7.+v)))
		_sew(pts,tint,13,linen.darkened(.23))
		for j in 3:
			var p:=Vector3(0,.348+j*.069,-.306+.013*j)
			_gem(p,.021-.004*j,.037,.019,brass)
		_rod(Vector3(0,.127,-.325),Vector3(0,.216,-.301),.021,.01,trim,8)
	else:
		_cloth_shell(O,[[.67,.253,.194,0,.012,.08],[.768,.252,.189,0,.007,.021],[.898,.218,.173,0,.003,.136]],vest,9,36)
		_cloth_shell(O,[[.674,.257,.197,0,.012,.05],[.686,.257,.197,0,.012,.12]],trim,9,36)
	# Fitted laced waistcoat over a linen shirt, kept clear of the collar.
	_form(O,[[1.015,.035,.025,-.127],[1.234,.098,.043,-.163],[1.329,.134,.042,-.13],[1.398,.135,.064,-.096]],armcloth,16)
	for d:int in [-1,1]:
		var binding:=PackedVector3Array([Vector3(.158*d,1.359,-.137),Vector3(.115*d,1.296,-.168),Vector3(.073*d,1.224,-.199),Vector3(.032*d,1.127,-.184),Vector3(.024*d,1.024,-.158),Vector3(.027*d,.94,-.164)])
		_strop(binding,.012,vest.darkened(.49))
		for j in 3:
			var q:=Vector3(d*(.061+.027*j),1.122+.045*j,-.178-.013*j)
			_rod(q,q-Z*.008,.009,.009,trim)
	if clerk:
		for j in 4:
			var p:=Vector3(0,.969+.062*j,-.166-.007*j)
			_rod(p,p-Z*.018,.014,.013,trim)
		_form(O,[[1.349,.163,.148],[1.402,.139,.128],[1.463,.104,.11],[1.475,.092,.098]],armcloth,18)
		for d:int in [-1,1]:
			var drop:=Vector3(.026*d,1.268,-.216)
			var corner:=Vector3(.185*d,1.366,-.127)
			var edge:=Vector3(.081*d,1.452,-.087)
			var fold:=Vector3(.06*d,1.367,-.157)
			_quad(drop,fold,edge,corner,linen)
			_quad(corner,edge,fold,drop,linen)
			_rod(corner,drop,.006,.006,trim)
			_rod(drop,fold,.006,.006,armcloth)
		var pin:=Vector3(0,1.263,-.205)
		_rod(pin,pin-Z*.02,.034,.033,trim,10)
		_rod(pin-Z*.02,pin-Z*.026,.025,.023,Color("28493e"),10)
		_gem(pin-Z*.029,.013,.022,.008,Color("6bbdab"))
	else:
		_gorget(scarf,trim)
		_strop([Vector3(.156,1.4,-.157),Vector3(.113,1.316,-.221),Vector3(.055,1.226,-.229),Vector3(-.056,1.107,-.201),Vector3(-.173,.974,-.142),Vector3(-.199,.927,-.099)],.042,hide)
		_buckle(Vector3(.073,1.247,-.237),trim,.041,.03,-Z)
		var pos:=Vector3(-.214,.824,-.07)
		_form(pos,[[-.128,.066,.081],[-.103,.09,.112],[.022,.093,.117],[.095,.071,.089]],hide,12)
		_form(pos,[[-.015,.098,.126],[.074,.095,.117],[.091,.079,.094]],dark,12)
		_rod(pos-Z*.114,pos-Z*.136,.02,.018,trim,9)
	_form(O,[[.847,.232,.183],[.947,.219,.172]],dark,20)
	for y:float in [.855,.934]:
		_form(O,[[y,.238,.186],[y+.008,.239,.186]],hide.lightened(.245),20)
	_buckle(Vector3(0,.897,-.188),trim,.046,.039,-Z)
	if clerk:
		var p:=Vector3(.182,.839,-.137)
		_form(p,[[-.088,.05,.05],[-.066,.064,.06],[-.019,.06,.062],[0,.049,.048]],Color("2a3644"),12)
		_rod(p-Y*.014,p+Y*.023,.057,.05,brass,12)
		_rod(p-Y*.053,p-Y*.029,.066,.066,hide,12)
	else:
		for j in 3:
			var p:=Vector3(.079+.047*j,.853,-.202+.019*j)
			_tincture(p,Color(["b3482e","287268","384a97"][j]),.5)
			_rod(p-Y*.011,p+Y*.019,.035,.037,hide,10)
	_part("head",Y*1.51,"trunk")
	_face(Y*(1.657 if clerk else 1.641),eyes,sk,hair,clerk)
	if not clerk:_cloak(false,chest,scarf,trim)
	for d:int in [-1,1]:
		var s:=X*d
		var right:=d==1
		var a0:=Y*1.317+s*(.242 if clerk else .261)
		var elbow:=Y*1.017+s*(.295 if clerk else .314)
		var handling:=clerk or right
		var hand:=elbow+Vector3(-.094*d,.029,-.266) if handling else elbow-Y*.245-Z*.141
		_part("rarm" if right else "larm",a0,"trunk")
		_sleeve(a0,elbow,[[-.277,.026,.13],[-.208,.073,.02],[-.059,.097,.038],[.105,.111,.03],[.193,.113,.044],[.333,.092,.102],[.413,.083,.167],[.524,.083,.102],[.891,.079,.013],[1.045,.078,.046],[1.163,.044,.224]],armcloth,18)
		_rod(a0.lerp(elbow,.379),a0.lerp(elbow,.443),.095,.093,vest,14)
		_rod(a0.lerp(elbow,.39),a0.lerp(elbow,.409),.097,.097,trim,14)
		_sleeve(elbow,hand,[[-.137,.038,.173],[.055,.084,.013],[.189,.085,.014],[.337,.076,.133],[.55,.069,.021],[.663,.066,.128],[.735,.059,.067],[.849,.052,.223]],armcloth)
		_rod(elbow.lerp(hand,.573),elbow.lerp(hand,.818),.076,.064,vest if clerk else hide,14)
		_rod(elbow.lerp(hand,.74),elbow.lerp(hand,.777),.072,.069,trim,14)
		_rod(elbow.lerp(hand,.783),hand,.046,.042,sk,12)
		_fingers(hand,s,sk,handling)
		if clerk and right:
			var tip:=hand+Vector3(-.097,-.099,-.064)
			var plume:=hand+Vector3(.116,.237,.025)
			_rod(tip,plume,.003,.006,brass,7)
			_rod(tip,tip.lerp(plume,.17),.002,.01,trim,6)
			var start:=tip.lerp(plume,.594)
			var end:=plume+Vector3(.053,.081,-.019)
			for i in 9:
				var at:=start.lerp(end,i/10.)
				var w:=Vector3(.036,-.018,-.003)*sin((i+1)*PI/11.)
				for k:int in [-1,1]:
					_rod(at,at+w*k+Y*.024,.011,.002,Color("207374") if k>0 else Color("368e84"),6)
			_rod(start,end,.004,.001,linen,5)
		elif clerk:
			_ledger(hand+Vector3(.033,.039,-.049))
		elif right:
			_tincture(hand+Vector3(-.037,.048,-.037),Color("ad4133"),1.15)
		if not clerk:
			var hip:=s*.114+Y*.783
			var knee:=s*.138+Y*.429-Z*.045
			var ankle:=s*.14+Y*.094
			_part("rleg" if right else "lleg",hip)
			_sleeve(hip,knee,[[-.15,.091,.171],[.191,.12,.021],[.6,.107,.013],[.81,.093,.17],[.883,.102,.049],[1.029,.087,.063],[1.133,.06,.124]],Color("36373a"))
			_part("rshin" if right else "lshin",knee,"rleg" if right else "lleg")
			_sleeve(knee,ankle,[[-.146,.074,.114],[.069,.093,.072],[.281,.104,.118],[.458,.089,.009],[.81,.079,.153],[1.,.073,.008]],hide)
			_rod(knee,knee.lerp(ankle,.219),.109,.116,dark,14)
			_rod(knee.lerp(ankle,.18),knee.lerp(ankle,.205),.118,.117,brass,14)
			_shoe(ankle,s,hide,trim)

func _ledger(p:Vector3)->void:
	var cover:=Color('653329')
	var brass:=Color('d9af6b')
	_square(p,.249,.273,.058,Color('ead1a0'))
	_rod(p+Vector3(-.127,-.146,0),p+Vector3(-.127,.146,0),.035,.035,cover,10)
	for d:int in [-1,1]:
		_square(p+Z*d*.035,.266,.29,.012,cover)
		for k:int in [-1,1]:
			var corner:=p+Vector3(.126*d,.133*k,-.045)
			_rod(corner,corner-Y*.041*k,.007,.007,brass,4)
			_rod(corner,corner-X*.041*d,.007,.007,brass,4)
			_rod(corner-X*.01*d-Y*.013*k,corner-X*.012*d-Y*.013*k-Z*.006,.006,.006,brass,6)
	for i in 4:
		var band:=p+Vector3(-.127,.107-i*.067,0)
		_rod(band,band+Y*.011,.038,.038,brass,9)
	var center:=p-Z*.05
	_rod(center,center-Z*.007,.061,.061,brass,12)
	_rod(center-Z*.007,center-Z*.011,.051,.05,Color("244840"),12)
	_gem(center-Z*.017,.019,.041,.007,brass)
	_square(p+X*.063-Y*.161,.023,.086,.011,Color("b12a2a"))
	_square(p+X*.098-Y*.147,.021,.065,.01,Color("28756a"))

func _tincture(p:Vector3,colour:Color,k:float)->void:
	_form(p,[[-.076*k,.042*k,.042*k],[-.059*k,.056*k,.056*k],[-.025*k,.066*k,.066*k],[.017*k,.064*k,.064*k],[.055*k,.027*k,.027*k],[.087*k,.028*k,.028*k]],colour,14)
	_rod(p+Y*.068*k,p+Y*.087*k,.034*k,.034*k,Color("c89c54"),12)
	_rod(p+Y*.087*k,p+Y*.113*k,.022*k,.024*k,Color("a57241"),10)
	_rod(p-Y*.027*k,p+Y*.008*k,.068*k,.067*k,Color("f3dfa9"),14)
	_rod(p-Z*.066*k-Y*.007*k,p-Z*.071*k-Y*.007*k,.017*k,.015*k,Color("7c2d30"),8)
	_rod(p+Vector3(.022,.019,-.059)*k,p+Vector3(.017,.041,-.041)*k,.007*k,.003*k,Color("ffc594"),6)

# A neckerchief with a diagonal overlap. Designed for the normal town
# silhouettes as well as merchants. The lower edge follows the collarbones.
func _folded_mantle(h:Vector3,cloth:Color,chest:Color,metal:Color)->void:
	var pts:=PackedVector3Array()
	var colors:=PackedColorArray()
	var count:=16 if kind in VILLAGERS else 24
	var dark:=cloth.darkened(.238)
	for row:Array in [[1.301,.268,.195,.014,dark],[1.318,.291,.211,.009,metal],[1.333,.297,.211,.009,cloth],[1.373,.298,.188,.021,cloth],[1.404,.227,.177,.019,dark],[1.433,.181,.174,.017,cloth],[1.462,.144,.139,.007,cloth],[1.477,.084,.085,.003,dark]]:
		for i in count+1:
			var u:=float(i)*TAU/count
			var wave:=.009*sin(3.*u+.67)+.016*cos(u)
			var fold:float=maxf(0.,-sin(u))*row[3]
			var y:float=row[0]+wave+sin(u)*fold
			pts.append(h+Vector3(row[1]*cos(u),y,row[2]*sin(u)))
			colors.append(row[4].darkened(.047+.046*sin(5.*u)))
	_sew(pts,colors,count+1,Color.TRANSPARENT,true)
	var pin:=h+Vector3(-.078,1.326,-.209)
	_rod(pin+Z*.013,pin-Z*.012,.042,.037,metal,8)
	_rod(pin-Z*.012,pin-Z*.016,.029,.028,chest.darkened(.44),8)
	_gem(pin-Z*.022,.019,.027,.014,Color(LIFE_PALETTE[heritage]) if kind in VILLAGERS else metal)

func _daily_sleeve(arm:Vector3,elbow:Vector3,hand:Vector3,side:Vector3,jacket:Color,cloth:Color,metal:Color,glove:Color,robe:bool,work:bool)->void:
	var sample:=8 if kind in VILLAGERS else 10
	var hem:=cloth.darkened(.131) if robe else LEATHER
	# Rounded shoulder and overlapping cuff, with shadows baked at the seams.
	_sleeve(arm,elbow,[[-.31,.034,.242],[-.19,.084,.101],[.073,.115,.021],[.389,.112,.057],[.549,.094,.231],[.731,.096,.019],[.91,.083,.163],[1.08,.067,.137]],jacket,sample)
	_sleeve(elbow,hand,[[-.089,.061,.2],[.077,.083,.108],[.238,.087,.01],[.659,.069,.063],[.859,.073,.116],[1.,.049,.23]],hem,sample)
	_rod(elbow.lerp(hand,.703),elbow.lerp(hand,.877),.078,.072,jacket.darkened(.253),sample)
	_rod(elbow.lerp(hand,.814),elbow.lerp(hand,.862),.081,.081,metal,sample)
	if (robe or work) and kind!="grandma":
		_rod(arm.lerp(elbow,.248),arm.lerp(elbow,.339),.125,.126,cloth,sample)
	if e1_role!="":
		E1.hand(self,hand,side,glove,e1_role in ["falk","borik"])
		return
	_egg(hand,.052,.066,.059,glove,7)
	if kind not in VILLAGERS:
		for i in 4:
			var mid:=hand+side*.022-Y*(.047-.004*i)+Z*(.035-.024*i)
			_rod(mid+Y*.037,mid-side*.012-Y*.014,.016,.013,glove,6)
			_rod(mid-side*.012-Y*.014,mid-side*.054,.013,.01,glove,6)

func _daily_boot(knee:Vector3,ankle:Vector3,metal:Color,side:String)->void:
	var suede:=Color("663c30")
	var welt:=Color("37222a")
	_sleeve(knee,ankle,[[-.024,.084,.263],[.154,.093,.069],[.46,.089,.057],[.687,.071,.203],[.738,.08,.063],[.84,.069,.119],[1.,.071,.038]],suede,8)
	_rod(knee,knee.lerp(ankle,.161),.108,.104,welt,9)
	_rod(knee.lerp(ankle,.124),knee.lerp(ankle,.156),.109,.109,metal,9)
	_part(side+"foot",ankle,side+"shin")
	_form(ankle,[[-.081,.092,.157,-.057],[-.037,.092,.155,-.057],[-.01,.087,.149,-.052],[.036,.084,.121,-.029],[.067,.073,.078]],suede,9)
	_form(ankle,[[-.094,.093,.157,-.057],[-.066,.097,.161,-.057]],welt,9)
	_rod(ankle+Y*.044,ankle+Y*.078,.099,.094,welt,8)
	_square(ankle+Y*.054-Z*.094,.054,.032,.011,metal)

func _wayfarer_seams(h:Vector3,chest:Color,cloth:Color,trim:Color,robe:bool)->void:
	var lapel:=chest.lerp(cloth,.34).darkened(.24)
	for d:int in [-1,1]:
		var seam:=PackedVector3Array([h+Vector3(.158*d,1.318,-.137),h+Vector3(.124*d,1.253,-.175),h+Vector3(.084*d,1.132,-.164),h+Vector3(.071*d,1.04,-.158),h+Vector3(.074*d,.941,-.162)])
		_strop(seam,.021,lapel)
		for j in 4:
			var pin:=seam[j].lerp(seam[j+1],.46)-Z*.006
			_rod(pin,pin-Z*.008,.009,.009,trim,7)
		var buckle:=h+Vector3(.074*d,.897,-.188)
		_rod(buckle+Z*.015,buckle-Z*.012,.009,.009,trim,7)
		if robe:
			for i in 4:
				var p:=h+Vector3(.007*d,1.002+i*.064,-.174-i*.01)
				var q:=p+Vector3(.043*d,.031,-.001)
				_rod(p,q,.005,.005,trim,5)
				_gem(q,.009,.011,.007,trim)
	_form(h,[[.841,.249,.19],[.853,.249,.19]],trim,14)
	_form(h,[[.935,.242,.185],[.946,.242,.185]],trim,14)
	_gem(h+Vector3(0,.889,-.212),.025,.024,.016,trim)

func _person()->void:
	var magic:=kind=="oskar"
	var steel:=kind in ["armor","crossbow"]
	var lina:=kind in LINA
	var enemy:=kind=="goblin"
	tailored_rig=not (enemy or ghoul or bulky)
	var fem:=kind in ["liora","yuna","tavia","mira","ravna","elou","sabela","mareva","rike","elin","ally2"] or lina or kind in ["girl","maid","woman","mother","grandma"]
	var robe:=fem and kind not in ["ravna","ally2"] or magic or kind in ["asgard","asgardfight","ally1"]
	var tailored:=kind in ["smith","hasko","innkeeper","rike","elin"]
	var y:float=-.316 if seated else 0
	var chest:=Color('29334c')
	var cloth:=Color("29589f")
	var trim:=GOLD
	var hair:=Color("271d26")
	var eyes:=Color("449aaf")
	var sk:=SKIN
	match kind:
		"ally0":
			chest=Color("314763")
			cloth=Color("b66528")
			trim=SILVER
			hair=Color("452419")
			sk=Color("c28254")
		"ally1":
			chest=Color("dbd7bc")
			cloth=Color("2e9285")
			hair=Color("957353")
			eyes=Color("388e99")
		"ally2":
			chest=Color("315746")
			cloth=Color("799045")
			hair=Color("a94b29")
			eyes=Color("566b4c")
		"asgard","asgardfight":
			chest=Color("202033")
			cloth=Color("772842")
			eyes=INK
			trim=SILVER
			hair=Color("171626")
		"liora":
			eyes=Color("299751")
			hair=Color("edf1ff")
			chest=LINEN
			cloth=Color("298860")
		"yuna":
			eyes=Color("df214a")
			hair=Color("6b8dbc")
			cloth=Color("4261ab")
			chest=Color("292954")
			trim=SILVER
		"tavia":
			chest=Color("337062")
			cloth=Color("184445")
			hair=Color("713a2a")
		"mira":
			chest=Color('782947')
			cloth=LINEN
			hair=Color("943e28")
		"ravna":
			chest=Color("1b2933")
			cloth=Color("1d5147")
			hair=LEATHER
			sk=Color("c28254")
		"jorin":
			chest=Color("425d3e")
			cloth=Color("97b148")
			hair=Color("c17b38")
		"oskar":
			chest=Color("29213e")
			cloth=Color("593872")
		"armor","crossbow","brannok","kareth","dhoran","teren":
			chest=Color("1d2334")
			cloth=Color("78828f")
			trim=SILVER
			if kind=="dhoran":cloth=Color("63788e")
			if kind=="teren":hair=Color("86634d")
		"elou":
			chest=Color("4c6688")
			cloth=Color("8ad8d0")
			hair=Color("935331")
		"sabela":
			chest=Color("263654")
			cloth=Color("436a87")
			hair=Color("763a25")
		"mareva":
			chest=Color("56233e")
			cloth=Color("9b3554")
			hair=Color("292231")
			eyes=Color("56b99d")
		"rike":
			chest=Color("6d4236")
			cloth=Color("f2cb8a")
			hair=Color("776155")
		"elin":
			chest=Color("618257")
			cloth=Color("acd096")
			hair=Color("d18a44")
		"hasko":
			chest=Color("37545e")
			cloth=Color("946146")
			hair=Color("7d5037")
		"innkeeper":
			chest=Color("88364a")
			cloth=Color("ecd6ad")
			hair=Color("ad6443")
		"smith":
			chest=Color("394156")
			cloth=Color("b56231")
			hair=Color("362d30")
			sk=Color("cc8e61")
		"mats","birk","kuno","hannes":
			chest=Color("211d2b")
			cloth=Color("43516e") if kind=="mats" else Color("3c3037")
			trim=SILVER
			sk=INK
		"goblin":
			sk=Color("83a64a")
			chest=Color("54463d")
			cloth=Color("ba3429")
		"lina1","lina2","lina3","lina4":
			hair=Color("cf592a")
			eyes=Color("0ca77d")
			chest=Color("35537c") if kind=="lina4" else Color("674783") if kind!="lina1" else Color("e4b54a")
			cloth=Color("ffdaa2") if kind=="lina4" else Color("b76289") if kind!="lina1" else Color("c63835")
	if kind in VILLAGERS:
		var old:=kind in ["grandpa","grandma"]
		var adult:=kind in ["father","mother"]
		eyes=Color(["246263","265279","703c2a","434b91"][heritage%4])
		var town:=Color(LIFE_PALETTE[heritage])
		hair=Color(["5c352e","2b2028","8e451d","dd9a30","9f4f3d","2d2b37","703633","251b24"][heritage%8])
		if old:hair=Color("dfdce3")
		elif adult:hair=hair.lerp(Color("ada7a6"),.25)
		sk=SKINS[[0,1,2,0,3,1,2,0,0,2,3,1,2,1,0,1][heritage]]
		chest=town.lightened(.10) if size<.8 else town.darkened(.24 if adult or old else .05)
		cloth=Color("f7d2a2") if old or heritage%2==0 else town.lightened(.46)
		trim=Color("f9d689") if not old else SILVER
	# Mark exposed skin in the unused top interval above magic colours.
	# Opaque shaders skip woven fabric on necks and hands.
	if tailored_rig:sk.a=.99
	if kind in ["mira","jorin"]:
		_counter_outfit(chest,cloth,hair,eyes,sk)
		return
	var h:=Vector3(0,y,0)
	_part("trunk",h+Y*.81)
	if tailored_rig:
		_cloth_shell(h,[[.709,.255,.19,0.,.012,.094],[.736,.249,.188,0.,.013,.044],[.841,.224,.172,0.,.006,.209],[.921,.221,.162,0.,.005,.228],[1.019,.202,.149,0.,.009,.05],[1.093,.204,.154,0.,.007,.071],[1.248,.257,.182,0.,.006,.011],[1.341,.281,.164,0.,.004,.172],[1.425,.106,.114,0.,.003,.264]],chest,6,14 if kind in VILLAGERS else 20)
	else:
		_form(h,[[.711,.258,.191],[.855,.223,.171],[1.047,.195,.15],[1.27,.266,.185],[1.368,.297,.155],[1.44,.101,.122]],chest)
	if robe and not seated:
		var leny:=.104 if magic or fem else .4
		_form(h,[[leny,.353,.287],[.51,.303,.235],[.94,.213,.16]],chest,12)
		_form(h,[[leny,.359,.291],[leny+.035,.357,.29]],trim,12)
		_form(h,[[leny+.04,.189,.156,-.149],[.51,.137,.129,-.128],[.88,.084,.093,-.101]],cloth,10)
		for side:int in [-1,1]:
			var top:=h+Vector3(side*.082,.869,-.162)
			var mid:=h+Vector3(side*.122,.51,-.22)
			var bottom:=h+Vector3(side*.149,leny+.037,-.256)
			_rod(top,mid,.007,.007,trim,5)
			_rod(mid,bottom,.007,.007,trim,5)
			_gem(h+Vector3(side*.035,leny+.129,-.298),.014,.042,.011,trim)
		_gem(h+Vector3(0,leny+.169,-.301),.024,.071,.021,trim)
	_rod(h+Y*1.35,h+Y*1.576,.088,.071,sk.darkened(.115),9)
	_form(h,[[.848,.242,.182],[.939,.233,.177]],LEATHER,10)
	_square(h+Vector3(0,.889,-.18),.138,.082,.025,trim)
	_square(h+Vector3(0,.889,-.197),.089,.046,.017,BROWN)
	if tailored_rig:
		_folded_mantle(h,cloth,chest,trim)
	else:
		_form(h,[[1.31,.297,.193],[1.41,.281,.191],[1.472,.134,.15]],cloth,10)
		_gem(h+Vector3(0,1.323,-.186),.049,.059,.03,trim)
	if kind in ["ravna","teren","goblin","hasko","ally2"] or ghoul:
		_rod(h+Vector3(-.2,.909,-.079),h+Vector3(.188,1.359,-.121),.044,.045,BROWN,4)
		_rod(h+Vector3(.14,1.298,-.165),h+Vector3(-.17,.958,-.152),.041,.039,BROWN,4)
		_square(h+Vector3(-.256,.804,.036),.149,.201,.187,BROWN)
		_square(h+Vector3(-.262,.84,.042),.153,.103,.207,LEATHER)
		_square(h+Vector3(-.262,.814,.146),.041,.044,.022,GOLD)
	if kind in HOUSE or ghoul:
		var rose:=h+Vector3(-.117,1.263,-.182)
		if steel or kind in ["asgard","asgardfight"]:rose+=Vector3(-.006,-.007,-.048)
		_gem(rose,.071,.097,.027,SILVER)
		_egg(rose+Vector3(0,.026,-.03),.039,.035,.019,INK,6)
		_rod(rose+Vector3(0,.027,-.03),rose+Vector3(-.003,-.06,-.024),.006,.005,INK,5)
		for d:int in [-1,1]:
			_rod(rose+Vector3(0,-.041,-.028),rose+Vector3(.033*d,-.013,-.024),.012,.003,INK,4)
			_rod(rose+Vector3(.019*d,.044,-.039),rose+Vector3(.022*d,.023,-.045),.005,.004,cloth,4)
	if steel or bulky:
		for i in 3:
			_form(h,[[.94+i*.1,.237+i*.016,.203],[1.037+i*.1,.22+i*.021,.19]],chest.lightened(.06*i),8)
	if tailored:
		var apron:=LINEN if fem or kind=="innkeeper" else BROWN
		_form(O,[[.341,.251,.122,-.18],[.84,.195,.112,-.124]],apron,8)
		_square(Vector3(0,1.119,-.161),.307,.347,.072,apron)
		for d:int in [-1,1]:
			_rod(Vector3(.121*d,1.247,-.178),Vector3(.16*d,1.39,-.147),.026,.028,apron,4)
			_gem(Vector3(.121*d,1.246,-.202),.021,.021,.017,GOLD)
		if kind in ["hasko","smith"]:
			for j in 3:
				var at:=Vector3(.162-.077*j,.702,-.265)
				_rod(at-Y*.129,at+Y*.082,.015,.029,SILVER)
				_rod(at+Y*.036,at+Y*.111,.028,.023,LEATHER)
			_square(Vector3(.07,.634,-.279),.266,.101,.027,Color("925130"))
	if steel or enemy or kind in ["asgard","asgardfight"]:
		_battle_coat(steel,enemy,cloth,trim)
	if ghoul:_ghoul_gear()
	if kind in VILLAGERS:_villager_costume(chest,cloth,trim)
	elif kind in ["ally1","ally2","ally0","liora","yuna","ravna","teren","mareva","sabela","elou","tavia","lina2","lina3","lina4"]:
		_wayfarer_seams(h,chest,cloth,trim,robe)
	_part("head",h+Y*1.428,"trunk")
	var p:=h+Y*1.618
	if bulky:
		_egg(p,.254,.253,.227,Color("503132"),9)
		_egg(p-Y*.06-Z*.205,.156,.118,.145,Color("9d6342"))
		_egg(p-Y*.022-Z*.331,.076,.048,.045,INK)
		for d:int in [-1,1]:
			_egg(p+X*d*.171+Y*.178,.081,.082,.051,LEATHER)
			_egg(p+X*d*.104+Y*.031-Z*.199,.032,.027,.02,GOLD,6)
			_rod(p+X*d*.041+Y*.051-Z*.214,p+X*d*.179+Y*.089-Z*.17,.025,.023,INK)
	elif ghoul:
		_hood(p)
	elif enemy:
		_goblin(p,sk)
	elif steel or magic:
		_form(p,[[-.193,.17,.159],[-.066,.209,.204],[.125,.205,.208],[.225,.097,.097,.046]],chest,8)
		if magic:
			_egg(p-Z*.129,.141,.155,.13,LINEN,8)
			_square(p-Z*.182-Y*.123,.16,.073,.135,LINEN)
			_gem(p-Z*.264-Y*.059,.021,.034,.013,INK)
		else:
			_form(p,[[-.078,.216,.259],[.026,.218,.268]],INK)
			_form(p,[[.023,.238,.255],[.126,.209,.229]],Color("38445c"))
			_gem(p-Z*.255+Y*.009,.053,.17,.029,cloth)
		for d:int in [-1,1]:
			if magic:
				_egg(p+X*d*.063-Z*.245,.051,.056,.023,INK,6)
			else:
				_rod(p+X*d*.151+Y*.07,p+X*d*.265+Y*.277+Z*.055,.074,.002,cloth)
			_rod(p+X*d*.04-Z*.266-Y*.035,p+X*d*.111-Z*.242-Y*.008,.017,.024,Color("78f8ff") if magic else Color("ff3845",.24))
		if steel:_visor(p)
	else:
		_face(p,eyes,sk,hair,fem or kind=="smith")
	if kind in VILLAGERS:_villager_face(p+Y*.039,hair,trim,cloth)
	if kind in ["asgard","asgardfight","oskar","lina4","ally1"]:
		_cloak(false,chest,cloth,trim)
	for d:int in [-1,1]:
		var right:bool=d==1
		var s:=X*d
		var a0:=h+s*.277+Y*1.305
		var elbow:=a0-Y*.307+s*.056
		var hand:=elbow-Y*.244-Z*.16
		if seated:hand=elbow-Y*.04-Z*.24
		_part("rarm" if right else "larm",a0,"trunk")
		var glove:=sk if robe and not magic or enemy or tailored else LEATHER
		if tailored_rig:
			_daily_sleeve(a0,elbow,hand,s,chest,cloth,trim,glove,robe,tailored)
		else:
			_rod(a0,elbow,.1,.078,chest)
			_rod(elbow,hand,.083,.059,cloth if robe else LEATHER)
			_rod(elbow.lerp(hand,.76),elbow.lerp(hand,.88),.083,.076,trim)
			_egg(hand,.069,.081,.079,glove)
		if not robe:
			var plate:=Color("546074") if steel or bulky else BROWN
			if ghoul:plate=Color("40353b")
			elif kind in ["ravna","teren"]:plate=Color("252e39")
			elif kind=="ally0":plate=Color("7085a2")
			_form(a0,[[-.146,.146,.147],[-.079,.148,.154],[.048,.125,.129],[.095,.071,.073]],plate.darkened(.24))
			_form(a0,[[-.157,.151,.152],[-.133,.154,.157]],trim)
			_rod(a0+s*.129-Y*.084,a0+s*.129-Y*.065,.023,.023,trim)
		if e1_role=="" or not tailored_rig:_egg(hand-s*.037+Y*.015-Z*.041,.023,.039,.024,glove,6)
		if steel or enemy or kind in ["asgard","asgardfight"]:
			_battle_arm(a0,elbow,hand,s,steel,enemy,right)
		if kind in ["hasko","smith","innkeeper","rike","elou","elin","sabela","lina2","lina3","lina4","mareva","goblin"] or ghoul:
			_prop(hand,right)
		if right:
			if kind=="asgardfight":
				_weapon(hand,-1)
			elif kind in ["armor","brannok","teren","ally0"]:
				var blade:=Vector3(.148,-.674,-.708).normalized()
				var perp:=Vector3(.035,-blade.z,blade.y)
				var guard:=hand+blade*.129
				_rod(hand-blade*.165,guard,.027,.029,BROWN)
				_gem(hand-blade*.158,.049,.058,.052,trim)
				_rod(guard-perp*.154,guard+perp*.154,.023,.023,trim)
				_egg(guard,.047,.048,.055,trim)
				_rod(guard,guard+blade*.721,.071,.042,Color("c1e1f3"),4)
				_rod(guard+blade*.721,guard+blade*.839,.042,.001,SILVER,4)
				_rod(guard+X*.055,guard+blade*.709+X*.032,.011,.006,Color("3b6090"),5)
			if kind in ["grandma","grandpa"]:
				_rod(hand-Y*.745-Z*.142,hand+Y*.116,.034,.029,BROWN)
				_egg(hand+Y*.11,.056,.055,.053,trim)
			if kind=="asgard":
				_rod(elbow.lerp(hand,.157),elbow.lerp(hand,.654),.081,.074,LINEN)
				_gem(elbow.lerp(hand,.799)+Z*.072,.036,.042,.035,Color("50d7fe"))
				_gem(elbow.lerp(hand,.799)-Z*.072,.036,.042,.035,Color("50d7fe"))
			if kind in ["ravna","liora","oskar","dhoran","ally1"]:
				var top:=hand+Y*1.063-Z*.25
				_rod(hand-Y*.692+Z*.15,top,.025,.031,BROWN)
				_rod(top-Y*.122,top,.049,.05,trim)
				if kind=="ally1":
					_gem(top+Y*.094,.071,.139,.054,Color("75e6b5"))
					for side:int in [-1,1]:
						_rod(top-Y*.08,top+X*.089*side+Y*.105,.019,.011,trim)
				elif kind!="oskar":
					_gem(top+Y*.094,.071,.191,.054,SILVER)
				else:
					_gem(top+Y*.093,.091,.149,.082,Color('9377fa'))
					for k:int in [-1,1]:_rod(top,top+X*.11*k+Y*.139,.028,.002,trim)
			if kind=="ally2":
				for k:int in [-1,1]:
					var bend:=hand+Vector3(.056,.319*k,.061)
					var tip:=hand+Vector3(.184,.691*k,.291)
					_rod(hand,bend,.026,.027,BROWN)
					_rod(bend,tip,.023,.009,GOLD)
					_rod(hand+Vector3(.184,0,.291),tip,.004,.004,LINEN)
			if kind in ["kareth","crossbow"]:
				var stock:=LEATHER if steel else BROWN
				var prod:=hand+Y*.049-Z*.412
				_rod(hand+Y*.098+Z*.262,hand,.061,.054,stock)
				_rod(hand-Z*.521,hand,.046,.054,stock)
				_rod(hand-Z*.522,hand-Z*.462,.051,.056,SILVER)
				_rod(hand+Y*.06-Z*.015,hand+Y*.06-Z*.563,.014,.014,LINEN)
				_rod(hand+Y*.06-Z*.545,hand+Y*.06-Z*.641,.036,.001,RED if steel else SILVER,4)
				for k:int in [-1,1]:
					var bend:=prod+X*k*.263+Z*.019
					var end:=bend+X*k*.129+Z*.119
					_rod(prod,bend,.046,.031,SILVER)
					_rod(bend,end,.031,.021,stock)
					_rod(end,hand+Y*.058-Z*.027,.006,.006,LINEN,4)
					_egg(end,.024,.024,.025,RED if steel else GOLD,6)
		elif kind in ["brannok","dhoran"]:
			_egg(hand+Y*.106-Z*.081,.317,.447,.087,LEATHER)
			_egg(hand+Y*.106-Z*.123,.291,.418,.061,cloth)
			_gem(hand+Y*.106-Z*.18,.148,.238,.043,INK)
		elif kind=="teren":
			_rod(hand-Z*.067,hand-Z*.139,.358,.358,INK,12)
			_rod(hand-Z*.132,hand-Z*.162,.328,.318,cloth,12)
			_rod(hand-Z*.159,hand-Z*.23,.111,.056,SILVER,10)
		if not seated and not (robe and fem or magic):
			var hip:=s*.114+Y*.783
			var knee:=s*.138+Y*.429-Z*.045
			var ankle:=s*.14+Y*.094
			_part("rleg" if right else "lleg",hip)
			if tailored_rig:
				_sleeve(hip,knee,[[0.,.117,.19],[.32,.118,.023],[.63,.105,.099],[.79,.101,.017],[.9,.088,.162],[1.,.092,.107]],INK.lightened(.041),8)
			else:_rod(hip,knee,.121,.092,INK)
			_rod(hip.lerp(knee,.539),hip.lerp(knee,.637),.123,.12,BROWN,8)
			_part("rshin" if right else "lshin",knee,"rleg" if right else "lleg")
			if steel or kind in ["asgard","asgardfight"]:
				var iron:=Color("39455b") if steel else Color("26263e")
				_rod(knee-Y*.032,ankle,.111,.084,iron,8)
				_gem(knee-Z*.091,.104,.128,.045,iron.lightened(.19))
				_gem(knee-Z*.121,.064,.091,.024,iron)
				_rod(knee-Z*.12-Y*.04,ankle-Z*.078+Y*.036,.013,.008,SILVER,4)
			if tailored_rig:
				_daily_boot(knee,ankle,trim,"r" if right else "l")
			else:
				_rod(knee,ankle,.095,.067,LEATHER)
				_rod(knee,knee.lerp(ankle,.158),.109,.112,LEATHER)
				_egg(knee-Z*.067,.085,.09,.024,LEATHER)
				_rod(ankle+Y*.055,ankle+Y*.087,.087,.09,trim)
				_egg(ankle-Z*.058,.092,.086,.16,LEATHER)
				_square(ankle-Y*.068-Z*.052,.16,.054,.252,INK)
			if steel or kind in ["asgard","asgardfight"]:
				var iron:=Color("39455b") if steel else Color("26263e")
				_egg(ankle-Z*.117,.096,.073,.121,iron,10)
	if seated:_chair()

# Cloth and leather are part of the existing limb mesh. Each smooth panel is
# sampled once per grid point, keeping the draw count independent of its detail.
func _sew(points:PackedVector3Array,tones:PackedColorArray,cols:int,lining:Color=Color.TRANSPARENT,loop:bool=false,two_sided:bool=false)->void:
	var rows:=int(points.size()/cols)
	var normals:=PackedVector3Array()
	for i in points.size():
		var u:=i%cols
		var prev:=i-1 if u>0 else i+cols-2 if loop else i
		var next:=i+1 if u<cols-1 else i-cols+2 if loop else i
		var side:=points[next]-points[prev]
		var along:=points[mini(i+cols,(rows-1)*cols+u)]-points[maxi(i-cols,u)]
		normals.append(along.cross(side).normalized())
	for j in rows-1:
		for i in cols-1:
			var k:=j*cols+i
			for t:int in [k,k+cols+1,k+cols,k,k+1,k+cols+1]:
				a.append(points[t]-origin)
				ns.append(normals[t])
				cs.append(tones[t])
			if lining.a>0 or two_sided:
				for t:int in [k,k+cols,k+cols+1,k,k+cols+1,k+1]:
					a.append(points[t]-origin)
					ns.append(-normals[t])
					cs.append(tones[t].darkened(.09) if two_sided else lining)

# Soft fluting on gathered linen. A ring holds y, radius x/z, centre z,
# fold depth and local self-shadowing. The seam closes around the wearer.
func _cloth_shell(center:Vector3,rings:Array,tone:Color,pleats:int=8,samples:int=40)->void:
	var pts:=PackedVector3Array()
	var colors:=PackedColorArray()
	for ring:Array in rings:
		for i in samples+1:
			var t:=TAU*i/samples
			var w:float=t*pleats+.51*cos(t*3.)+ring[0]*2.7
			var fold:=.74*sin(w)+.26*sin(w*2.-t+cos(t*3.))
			var d:float=fold*ring[4]
			pts.append(center+Vector3((ring[1]+d)*cos(t),ring[0],(ring[2]+d)*sin(t)+ring[3]))
			var shade:float=ring[5]+ring[4]*(3.9-4.*fold)+.019*sin(t*4.0)
			colors.append(tone.darkened(clampf(shade,0.,.72)))
	_sew(pts,colors,samples+1,Color.TRANSPARENT,true)

# A leather strip has two burnished edges and an inner seam.
func _strop(path:PackedVector3Array,half:float,leather:Color,axis:Vector3=X)->void:
	var last:=path[0]
	var edge:=leather.lightened(.145)
	for k in range(1,path.size()):
		var end:=path[k]
		var w:=axis*half
		_quad(last-w,last+w,end+w,end-w,leather)
		_quad(last-w,end-w,end+w,last+w,leather)
		_rod(last-w,end-w,half*.113,half*.113,edge,4)
		_rod(last+w,end+w,half*.113,half*.113,edge,4)
		last=end

func _buckle(center:Vector3,tone:Color,w:float,h:float,normal:Vector3=Z)->void:
	var x:=X*w
	var y:=Y*h
	for d:int in [-1,1]:
		_rod(center+y*d-x,center+y*d+x,w*.174,w*.174,tone,6)
		_rod(center+x*d-y,center+x*d+y,w*.205,w*.205,tone,6)
	_rod(center+y,center-y*.45+normal*.005,w*.174,w*.081,tone,5)
	_rod(center-y*.45,center-y*.45+normal*.005,w*.176,w*.126,INK,5)

# The starting sack is rough linen with a folded mouth, a reinforced bottom,
# visible linen stitches and two leather draw straps. No heraldry on this bag.
func _linen_pack(mid:Vector3,canvas:Color,trim:Color)->void:
	var p:=mid+Vector3(0,-.013,.018)
	var seam:=canvas.lightened(.52)
	var hide:=Color('643a27')
	var shadow:=Color('3a231c')
	_cloth_shell(p,[[-.208,.105,.061,.011,.003,.4],[-.187,.132,.096,.008,.006,.23],[-.127,.155,.132,.006,.009,.075],[-.055,.173,.147,.002,.006,.02],[.038,.169,.138,0,.009,.05],[.096,.146,.1,.002,.012,.19],[.16,.104,.09,.005,.009,.4],[.188,.049,.043,.005,.004,.3]],canvas.lightened(.154),8)
	_form(p,[[-.211,.107,.079,.014],[-.196,.139,.111,.011],[-.168,.165,.131,.011],[-.15,.161,.132,.009]],hide,16)
	_form(p,[[-.161,.166,.134,.011],[-.15,.163,.133,.011]],hide.lightened(.141),16)
	var flap:=p+Vector3(0,.151,.053)
	_rod(flap-X*.177,flap+X*.177,.078,.078,canvas.lightened(.224),16)
	for d:int in [-1,1]:
		var tip:=flap+X*.176*d
		_rod(tip,tip+X*.005*d,.066,.065,canvas.darkened(.48),13)
		_rod(tip+X*.003*d,tip+X*.008*d,.051,.041,canvas.lightened(.11),12)
		_rod(tip+X*.008*d,tip+X*.012*d,.025,.025,canvas.darkened(.6),9)
		var lower:=p+X*.088*d+Z*.141
		_rod(flap+X*.074*d,flap+X*.106*d,.083,.083,hide,14)
		_strop([lower+Vector3(0,.146,-.02),lower+Vector3(0,.061,-.003),lower+Vector3(0,-.038,.006),lower+Vector3(0,-.136,-.005),lower+Vector3(0,-.191,-.042),lower+Vector3(0,-.21,-.087)],.019,hide)
		_strop([lower+Vector3(0,.051,.004),lower+Vector3(0,-.038,.012),lower+Vector3(0,-.088,.015)],.015,shadow)
		_buckle(lower+Y*.019+Z*.013,trim.lightened(.15),.026,.028)
		for i in 3:
			var hole:=lower+Y*(-.014-i*.024)+Z*.013
			_rod(hole,hole+Z*.006,.0044,.0043,INK,6)
		_rod(lower+Vector3(0,-.147,0),lower+Vector3(0,-.147,.007),.009,.008,trim,7)
	# Roll of twine threaded through two eyelets across the tied opening.
	var q:=p+Vector3(0,.069,.14)
	for d:int in [-1,1]:
		var knot:=q+Vector3(.095*d,0,-.015)
		var thread_end:=knot+Vector3(.064*d,0,-.066)
		for tie:Vector3 in [Y*.006,-Y*.004]:
			var twine:=shadow if tie.y<0 else seam
			_rod(q+tie,knot+tie,.005,.005,twine)
			_rod(knot+tie,thread_end+tie,.005,.005,twine)
		_rod(knot-Z*.01,knot+Z*.01,.014,.012,trim,8)
	_egg(q,.018,.016,.013,seam)
	for d:int in [-1,1]:
		var end:=q+Vector3(.034*d,-.067+.012*d,.017)
		_rod(q,end,.006,.003,seam)
		_egg(end,.007,.008,.007,hide,6)
		for j in 8:
			var t:=j*.021
			var at:=p+Vector3(.066*d,-.136+t,.15-.017*cos(17.*t))
			_rod(at,at+Y*.012,.002,.002,seam,4)
	_flare("pack",q+Z*.019,.06)

# Coordinates on the cloth, v=0 at the neck and 1 at the hem.
func _drape(u:float,v:float,outer:float=0)->Vector3:
	var x:float=u*(.263+.184*v)-.209*v*v
	var y:float=1.414-v*(.922-.071*u*u)-.062*absf(u)+.04*sin(8*u+.7)*v*v
	var z:float=.206+.247*v+.114*v*v-.074*u*u+sin(11*u+v)*(.012+.036*v)
	if kind=="hero":
		if _item("pack")>0 or _item("quiver")>0:
			x=u*(.269+.198*v)-.066*v*v
			z=.187+.070*v+.097*pow(v,4)-.052*u*u+sin(11*u+v)*(.009+.018*v)
		match _item("cloak"):
			2:y+=v*(.163+.083*absf(u))
			3:y+=v*(.094+.097*absf(u))
			4:y+=v*(.05+.173*absf(u))
			5:y+=v*(.049+.099*absf(sin(u*9)))
			6:y-=v*.085
			7:y+=v*(.145+.094*absf(sin(u*6)))
		if v>.74 and _kit("cloak"):
			var fray:=maxf(0.,sin(u*24.8+.41)*cos(u*5.7))
			y+=.038*float(_kit("cloak").wear)*smoothstep(.74,1.,v)*fray
	# The broad grooves radiate from the neck and widen under the pack.
	var amplitude:=.012+.027*v
	var slot:=u*16.8+.51*cos(5.1*u+v*3.9)+1.4*v
	z+=amplitude*(.55*sin(slot)-.22*sin(1.95*slot))
	z=lerpf(.134-.052*u*u,z,smoothstep(.01,.108,v))
	y+=v*v*(.013*cos(slot)+.023*u*u)
	if kind=="hero" and _item("cloak")==1:
		y+=v*(.038-.035*cos(u*3.37))
	return Vector3(x,y,z+outer)

func _embroider(p:Vector2,q:Vector2,r:float,c:Color)->void:
	_rod(_drape(p.x,p.y,.018),_drape(q.x,q.y,.018),r,r,c,5)

# A traveller's wind rose. Short flat segments follow every pleat and
# the existing wind shader without adding a separate mesh or render pass.
func _stitch(p:Vector2,q:Vector2,width:float,tone:Color)->void:
	var v:=(q-p)*Vector2(.44,.9)
	var side:=Vector2(v.y,-v.x).normalized()*width/Vector2(.44,.9)
	var pa:=_drape(p.x+side.x,p.y+side.y,.013)
	var pb:=_drape(p.x-side.x,p.y-side.y,.013)
	var qa:=_drape(q.x+side.x,q.y+side.y,.013)
	var qb:=_drape(q.x-side.x,q.y-side.y,.013)
	_quad(pa,qa,qb,pb,tone)
	_quad(pa,pb,qb,qa,tone)

func _compass_thread(edge:Color,cloth:Color)->void:
	var glint:=edge.lightened(.233)
	var thread:=edge.lerp(cloth,.34)
	var center:=Vector2(0.,.741 if _item("pack")>0 or _item("quiver")>0 else .569)
	var radius:=.155 if center.y>.7 else .227
	var scale_uv:=Vector2(1.86,1.)
	for i in 32:
		var u:=i*TAU/32.
		var v:=(i+1)*TAU/32.
		var start:=Vector2(sin(u),cos(u))*scale_uv
		var to:=Vector2(sin(v),cos(v))*scale_uv
		if i%8 not in [0,7]:
			_stitch(center+start*radius*.746,center+to*radius*.746,.0028,thread)
		if i%4!=0:continue
		var side:=Vector2(cos(u),-sin(u))*scale_uv
		var tip:=1. if i%8==0 else .586
		for d:int in [-1,1]:
			var elbow:=center+(start*.224+side*.173*d)*radius
			_stitch(center+start*.098*radius,elbow,.0041,glint)
			var end:=center+start*tip*radius
			for j in 5:
				_stitch(elbow.lerp(end,j*.2),elbow.lerp(end,(j+1)*.2),.003,edge if d==1 else thread)
	for d:int in [-1,1]:
		for i in 12:
			var p:=Vector2(.863*d,.232+i*.056)
			var q:=p+Vector2(.063*d,.028)
			_stitch(p,q,.0034,thread)
			_stitch(q,p+Vector2(0.,.056),.0034,thread)

func _cloak(hero:bool,chest:Color,cloth:Color,trim:Color)->void:
	_part("cape",Vector3(0,1.395,.134),"trunk")
	var cols:=48
	var points:=PackedVector3Array()
	var tones:=PackedColorArray()
	var lining:=chest.lerp(cloth,.35).darkened(.38)
	for v in [0.,.056,.118,.181,.254,.337,.421,.512,.627,.734,.819,.906,.947,.96,.976,.99,1.]:
		for i in cols+1:
			var u:float=-1.+i*2./cols
			var p:=_drape(u,v)
			points.append(p)
			var groove:=sin(u*16.8+.51*cos(5.1*u+v*3.9)+1.4*v)
			var shade:float=(1.-v)*.155+(1.-groove)*.112
			if hero and _item("pack")>0:
				shade+=.315*(1.-smoothstep(.31,.77,absf(u)))*(1.-smoothstep(.42,.645,v))
			var exterior:=chest.lightened(.049).darkened(shade)
			if absf(u)>.958 or v>=.976:exterior=chest.darkened(.29)
			tones.append(exterior)
			if i>0 and v==1. and (not hero or not _kit("cloak") or _kit("cloak").wear<2 or sin(u*24.8+.41)*cos(u*5.7)<.56):
				var du:=2./cols
				_rod(_drape(u-du,1.),p,.007,.007,trim,5)
				_rod(_drape(u-du,.965,.004),_drape(u,.965,.004),.0032,.0032,trim,4)
	for d:int in [-1,1]:
		for j in 14:
			_rod(_drape(d,float(j)/14.),_drape(d,(j+1.)/14.),.005,.005,trim,5)
	_sew(points,tones,cols+1,lining)
	if (hero and _item("cloak")==1) or (not hero and kind not in HOUSE):_compass_thread(trim,chest)
	# A traveller's navigation motif is distinct from the House insignia.
	# Only the house mantle and members of the house carry the embroidered rose.
	if (hero and _item("cloak")==1) or (not hero and kind not in HOUSE):return
	var stroke:=_magic("cloak",trim) if hero else SILVER
	var center:=Vector2(.032,.314)
	if hero and _item("cloak")!=6:
		var sym:=_item("cloak")
		# Forest leaf, kite, runic eye, flame and a northern star.
		var count:int=[0,0,3,4,8,5,5,7][sym]
		center=Vector2(0,.728 if _item("pack")>0 else .474)
		for j in count:
			var phi:=j*TAU/count
			var turn:=Vector2(sin(phi),.503*cos(phi))
			var alt:=Vector2(cos(phi),-.503*sin(phi))
			var inside:=center+turn*.056
			for i:int in [-1,1]:
				var shoulder:=center+turn*.212+alt*.091*i
				_embroider(inside,shoulder,.008,stroke)
				_embroider(shoulder,center+turn*.401,.011,stroke)
		if sym==7:_gem(_drape(center.x,center.y,.023),.036,.06,.021,Color(JADE,.19))
		return
	# Staggered layers of curled, pointed petals around a spiral centre.
	for k in 3:
		var count:=4+k
		for petal in count:
			var col:=SUN if (petal+k)%3==0 else stroke
			var prev:=Vector2.ZERO
			for i in 7:
				var s:=float(i)/6.0
				var angle:float=k*.81+(petal+s*1.17-.065)*TAU/count
				var rad:float=.069+.093*k+.068*sin(s*PI)
				var endpoint:=center+Vector2(cos(angle),.352*sin(angle))*rad
				if i>0:_embroider(prev,endpoint,.0075,col)
				prev=endpoint
	_gem(_drape(center.x,center.y,.022),.019,.02,.019,stroke)
	for i in 14:
		var v:=.42+i*.028
		_embroider(Vector2(.053*sin(i*.36),v),Vector2(.053*sin((i+1)*.36),v+.028),.008,stroke)
	for side:int in [-1,1]:
		var start:=Vector2(.03,.61+.046*side)
		for edge:int in [-1,1]:
			var prev:=start
			for i in range(1,8):
				var t:=float(i)/7
				var tip:=start+Vector2(side*.319*t,-.127*t+sin(t*PI)*.035*edge)
				_embroider(prev,tip,.008,SUN)
				prev=tip
		_embroider(start,start+Vector2(side*.246,-.103),.006,stroke)
		for i in 9:
			var u:=float(i)/9
			_embroider(Vector2(side*(.99-u*.54),.846+.079*sin(u*4)), Vector2(side*(.99-(u+.111)*.54),.846+.079*sin((u+.111)*4)),.006,stroke)
	if hero and _item("pack")==0:
		for i in 2:
			var prev:=Vector3(0,1.428,.167)
			for j in 10:
				var t:=float(j+1)*.1
				var tip:=Vector3(-t*(.827-i*.264),1.437+.057*sin(t*9)-t*.146*i,.173+t*.28+sin(t*9)*.036)
				var edge:=Vector3(0,.067+.023*i,-.041)
				_quad(prev,tip,tip-edge,prev-edge,cloth if i==0 else cloth.lightened(.15))
				_quad(prev-edge,tip-edge,tip,prev,cloth)
				_rod(prev,tip,.005,.005,trim)
				prev=tip

func _chair()->void:
	_part("seat")
	_square(Vector3(0,.448,0),.61,.135,.52,LEATHER)
	_square(Vector3(0,.684,.225),.62,.534,.097,BROWN)
	_square(Vector3(0,.639,.342),.404,.247,.131,LEATHER)
	_gem(Vector3(0,.662,.418),.106,.102,.049,Color("65dff4"))
	_square(Vector3(0,.164,-.465),.519,.053,.204,BROWN)
	_rod(Vector3(.346,.62,-.231),Vector3(.346,.734,-.249),.018,.018,GOLD)
	_egg(Vector3(.346,.736,-.255),.042,.042,.042,SEA)
	_form(O,[[.207,.24,.12,-.43],[.545,.24,.25,-.327],[.635,.245,.189,-.106]],Color("2b5851"))
	for d:int in [-1,1]:
		_egg(Vector3(.129*d,.226,-.535),.093,.071,.122,LEATHER)
		_rod(Vector3(.302*d,.177,-.401),Vector3(.302*d,.638,.209),.026,.028,GOLD)
		_square(Vector3(.336*d,.628,-.039),.064,.067,.494,BROWN)
		var center:=Vector3(.353*d,.379,.071)
		_rod(center-X*.062,center+X*.062,.088,.088,SEA,8)
		for i in 16:
			var u:=float(i)*TAU/16
			var v:=float(i+1)*TAU/16
			var p:=center+Vector3(0,sin(u),cos(u))*.354
			var q:=center+Vector3(0,sin(v),cos(v))*.354
			_rod(p,q,.031,.031,INK)
			_rod(p+X*d*.03,q+X*d*.03,.013,.013,GOLD)
			if i%2==0:_rod(center,p,.015,.013,SILVER)
		_rod(Vector3(.291*d,.123,-.387),Vector3(.35*d,.123,-.387),.115,.115,INK,10)

# A swept lock with a curved ridge, used on the nape, the tail and the
# fetlocks. Its wide axis follows the skin, never the camera.
func _ruff(root:Vector3,tip:Vector3,normal:Vector3,w:float,tone:Color)->void:
	var v:=(tip-root).normalized()
	var across:=v.cross(normal).normalized()
	if across.length_squared()<.9:return
	var outward:=across.cross(v)
	var mid:=root.lerp(tip,.42)+outward*w*.42
	var l:=mid-across*w
	var r:=mid+across*w
	var peak:=mid+outward*w*.61
	var bottom:=mid-outward*w*.49
	for pair:Array in [[l,peak],[peak,r],[r,bottom],[bottom,l]]:
		var light:=tone.lightened(.044) if pair[0]==l else tone.darkened(.054 if pair[0]==peak else .27)
		_tri(root,pair[1],pair[0],light.darkened(.1))
		_tri(tip,pair[0],pair[1],light)

func _graven_ring(p:Vector3,rad:float,width:float,tone:Color,u:Vector3=X,v:Vector3=Y,n:int=12)->void:
	var last:=p+u*rad
	for j in range(1,n+1):
		var angle:=j*TAU/n
		var point:=p+rad*(u*cos(angle)+v*sin(angle))
		_rod(last,point,width,width,tone,5)
		last=point

func _hound()->void:
	var dog:=kind=="theo"
	var spirit:=kind=="spirit"
	var fur:=Color("29212a") if dog else Color("467feb") if spirit else Color("555364")
	var dark:=Color("16131d") if dog else Color("2c4ac9") if spirit else Color("282337")
	var tan:=Color("bf6022") if dog else Color("87edff") if spirit else Color("c3b4a2")
	var mark:=Color("eea047") if dog else Color("ecfdff") if spirit else Color("ff9f35",.32)
	var h:float=.236 if dog else .613
	var y:=Y*h
	var reach:=.287 if dog else .374
	_part("trunk",y)
	if dog:
		_egg(y,.127,.123,.387,fur,10)
		_egg(y+Z*.238,.132,.136,.164,fur)
		_egg(y-Y*.045-Z*.222,.107,.099,.149,tan)
		_rod(y-Z*.208,y-Z*.322+Y*.161,.135,.089,fur,9)
		_rod(y-Z*.256+Y*.049,y-Z*.294+Y*.102,.148,.143,RED,14)
		_rod(y-Z*.256+Y*.049,y-Z*.262+Y*.058,.151,.149,Color("99243a"),14)
		_rod(y-Z*.286+Y*.093,y-Z*.294+Y*.102,.146,.146,Color("ff6d46"),14)
		# Brass name tag at the tip of the kerchief.
		_rod(y-Z*.381-Y*.016,y-Z*.405-Y*.016,.032,.031,GOLD,14)
		_rod(y-Z*.405-Y*.016,y-Z*.407-Y*.016,.024,.024,BROWN,14)
		_rod(y-Z*.409+X*.014,y-Z*.409-X*.014,.004,.004,SUN)
		_rod(y-Z*.409,y-Z*.409-Y*.032,.004,.004,SUN)
		_gem(y+Y*.165-Z*.167,.082,.022,.09,RED)
		_rod(y+Y*.142-Z*.191,y+Y*.156-Z*.036-X*.086,.047,.005,RED,5)
		_rod(y+Y*.142-Z*.191,y+Y*.185-Z*.089+X*.111,.044,.005,RED,5)
	else:
		_egg(y,.214,.261,.605,fur,9)
		_egg(y-Z*.298+Y*.053,.263,.303,.323,fur)
		_rod(y-Z*.254,y-Z*.486+Y*.311,.288,.165,fur,8)
		_rod(y-Z*.537+Y*.211,y-Z*.492-Y*.257,.166,0,tan)
		for i in 5:
			var at:=y+Z*(.141*i-.394)+Y*(.403-.067*i)
			_rod(at-Y*.095-Z*.086,at+Y*.062+Z*.205,.122,.001,tan if spirit else dark)
		for d:int in [-1,1]:
			for i in 3:
				var at:=y+Z*(.067*i-.415)+X*.181*d+Y*(.253-.114*i)
				_rod(at,at+Z*.185+X*.14*d-Y*.149,.114,.002,fur.lightened(.038*i))
	if not dog:
		for d:int in [-1,1]:
			var side:=X*d
			for i in 12:
				var p:=y-Z*(.499-.021*i)+side*(.138+.085*sin(i*.225))+Y*(.293-.038*i)
				var tuft:=p+side*(.113+.058*sin(i*3.4))+Z*(.174+.074*sin(i*1.1))-Y*(.13+.044*sin(i*1.76))
				_ruff(p,tuft,side,.063,fur.lerp(tan,.12+.59*i/12.))
			for i in 8:
				var p:=y+Z*(.028+.058*i)+side*(.192-.009*i)+Y*.082
				_ruff(p,p+side*.037+Z*.157-Y*(.221+.058*cos(i)),side,.036,fur.lightened(.047+.04*sin(i*2.7)))
			for i in 8:
				var p:=y-Z*.515+side*(.022*i)+Y*(.25-.008*i)
				_ruff(p,p+side*.063-Z*.063-Y*(.39-.023*i+.052*cos(i*4.9)),-Z,.055,tan.darkened(.04+.027*i))
		for i in 13:
			var p:=y+Z*(.069*i-.469)+Y*(.408-.016*i)
			_ruff(p-Y*.08,p+Z*.14+Y*(.083+.058*cos(i*1.4)),Y,.067,dark.lightened(.05+.03*cos(i)))
	var skull:=y+Vector3(0,.224,-.382) if dog else y+Vector3(0,.315,-.551)
	var k:float=.585 if dog else 1.0
	_part("head",skull+Z*.073,"trunk")
	if dog:
		_egg(skull,.112,.107,.118,fur,16)
		_egg(skull-Y*.033-Z*.127,.072,.054,.112,tan,12)
		_egg(skull-Y*.061-Z*.156,.063,.029,.083,dark,12)
		_egg(skull-Y*.077-Z*.138,.061,.023,.082,tan,12)
		_egg(skull-Y*.087-Z*.211,.028,.021,.033,Color("eb6671"),10)
		_egg(skull-Y*.017-Z*.138,.054,.043,.095,fur,12)
		_egg(skull-Y*.009-Z*.228,.048,.033,.036,dark,14)
		_egg(skull+Y*.016-Z*.247,.022,.005,.009,Color("847581"),8)
	else:
		_egg(skull,.199,.193,.219,fur,13)
		_egg(skull+Y*.006-Z*.173,.111,.068,.142,fur.lightened(.05),10)
		_egg(skull+Vector3(0,-.071,-.182)*k,.131*k,.059,.168*k,tan,8)
		_egg(skull+Vector3(0,-.021,-.305)*k,.079*k,.056*k,.061*k,dark)
		_egg(skull-Y*.094-Z*.207,.132,.029,.149,dark,10)
		_egg(skull+Y*.005-Z*.346,.046,.013,.018,dark.lightened(.18))
		for i in 3:
			var center:=skull+Y*(.041+.029*i)-Z*(.195-.022*i)
			_ruff(center,center+Y*.119+Z*.027,-Z,.043,fur.lightened(.18-.045*i))
	for d:int in [-1,1]:
		var side:=X*d
		var eye:=skull+Vector3(.093*d,.022,-.159)*k
		if dog:
			_egg(eye,.029,.026,.022,dark,12)
			_egg(eye+side*.005-Z*.013,.023,.022,.016,Color("985127"),12)
			_egg(eye+side*.005-Z*.019+Y*.002,.019,.019,.014,Color("0d0a11"),10)
			_egg(eye+side*.005-Z*.031+Y*.011,.006,.006,.004,Color.WHITE)
			_egg(eye+Y*.034+Z*.009,.019,.012,.014,mark)
			_egg(skull+side*.021-Y*.013-Z*.255,.012,.008,.009,Color("08080c"))
			_egg(skull+side*.067-Y*.033-Z*.076,.027,.026,.033,tan,10)
			for i in 4:
				var point:=skull+side*(.049+.004*i)-Y*(.04+.005*sin(i*2.3))-Z*(.19-.015*i)
				_egg(point,.004,.004,.005,dark,5)
				_rod(point,point+side*.061-Y*(.009+.004*i)-Z*.026,.0015,.0003,tan.lightened(.22),4)
		else:
			eye+=Y*.011+side*.009-Z*.011
			_egg(eye,.054,.041,.039,dark,9)
			_egg(eye-Z*.026,.035,.025,.02,mark,10)
			_egg(eye-Z*.044,.011,.021,.006,INK,7)
			_egg(eye-Z*.047+Y*.011-side*.008,.006,.007,.004,LINEN,7)
			_rod(eye-Y*.002-side*.046-Z*.021,eye+Y*.061+side*.062+Z*.036,.013,.034,dark,7)
			_rod(eye+Y*.021-side*.024-Z*.023,eye+Y*.078+side*.057+Z*.036,.011,.017,tan,7)
			_egg(skull+side*.041-Y*.027-Z*.349,.018,.015,.013,Color("14101d"),7)
			for i in 5:
				var at:=skull+side*(.086+.01*i)-Y*.098-Z*(.291-.034*i)
				_rod(at,at-Y*(.045 if i else .108)+Z*.009,.019 if i else .026,.001,BONE)
			for i in 7:
				var root:=eye+side*.017+Z*.067-Y*.021*i
				_ruff(root,root+side*(.126+.019*cos(i*2.3))-Y*(.078+.011*i)+Z*.137,side-Z,.059,tan.darkened(.16*sin(i*.46)+.05))
			for i in 3:
				var point:=skull+side*.116-Y*(.068-.004*i)-Z*(.236-.026*i)
				_egg(point,.008,.006,.008,dark,5)
		var ear:=skull+side*.151*k+Y*.084*k
		if not dog:
			_rod(ear-X*.034*d,ear+Vector3(d*.043,.246,.08),.105,.001,fur,6)
			_rod(ear-Z*.077,ear+Vector3(d*.042,.194,.042),.044,.001,tan)
			_rod(ear-Y*.099,ear+X*.141*d+Z*.109-Y*.231,.089,.001,tan)
			for i in 4:
				var point:=ear-Z*.064+X*d*(.018*i-.044)
				_ruff(point,point+side*.033+Y*(.146-.016*i)+Z*.044,-Z,.029,dark.lightened(.109))
	if dog:
		for d:int in [-1,1]:
			var ear:=skull+X*d*.151*k+Y*.084*k
			_part("ear"+str(d),ear,"head")
			_form(ear,[[-.209,.011,.021,.054,d*.038],[-.194,.036,.059,.048,d*.036],[-.149,.049,.081,.041,d*.043],[-.074,.039,.079,.024,d*.043],[-.007,.048,.067,.017,d*.022],[.024,.016,.034,.017,0.]],dark,12)
			_rod(ear+Vector3(d*.032,.003,-.032),ear+Vector3(d*.056,-.144,-.027),.021,.006,fur,8)
			for i in 7:
				var ridge:=ear+X*d*.068-Y*.04+Z*(-.035+i*.018)
				_ruff(ridge,ridge-Y*(.119+.028*cos(i*2.62))+Z*.039,X*d,.015,fur.lightened(.022+.021*sin(i*1.25)))
	if not dog:
		_part("jaw",skull-Y*.061-Z*.083,"head")
		_egg(skull-Y*.142-Z*.187,.109,.049,.153,tan)
		_egg(skull-Y*.106-Z*.206,.083,.024,.126,RED)
	_part("tail",y+Z*reach)
	if dog:
		_rod(y+Z*reach,y+Z*.524+Y*.129,.034,.021,fur)
		_rod(y+Z*.524+Y*.129,y+Z*.559+Y*.244,.021,.005,dark)
	else:
		_rod(y+Z*.409,y+Z*.784-Y*.124,.114,.123,fur)
		_rod(y+Z*.784-Y*.124,y+Z*1.015-Y*.343,.132,.001,tan)
		for j in 17:
			var lateral:=Vector3(cos(j*2.4),sin(j*2.4),0)
			var curl:=y+Z*(.452+j*.021)-Y*(.06+j*.004)+lateral*.069
			_ruff(curl,curl+Z*(.284+.04*sin(j))+lateral*.056-Y*.191,lateral,.073,fur.lerp(tan,.15+.66*j/17.))
	for i in 4:
		var d:=X*(1 if i%2==0 else -1)
		var leg:=y+d*(.083 if dog else .151)+Z*reach*(1 if i>1 else -1)
		var paw:=Vector3(leg.x,.046 if dog else .071,leg.z)
		_part("paw%d"%i,leg)
		var joint:=leg-Y*(h*.518)+Z*(.016 if dog else .084 if i>=2 else .038)
		_rod(leg,joint,.061 if dog else .137,.042 if dog else .075,fur)
		_rod(joint,paw,.044 if dog else .068,.037 if dog else .055,tan)
		_egg(paw-Z*.022,.05 if dog else .074,paw.y,.074 if dog else .108,tan,6)
		if not dog:
			_egg(leg-Y*.065,.139,.188,.166,fur,8)
			_egg(joint,.083,.086,.084,fur,7)
			for j in [-1,0,1]:
				var toe:=paw+Vector3(.048*j,-.021,-.077+.013*absf(j))
				_egg(toe,.031,.042,.054,tan,7)
				_rod(toe-Z*.024,toe-Z*.086-Y*.03,.016,.001,dark,5)
		if dog:
			for j in [-1,0,1]:
				var toe:=paw+Vector3(.027*j,-.015,-.072+.01*absf(j))
				_egg(toe,.019,.025,.023,tan.lightened(.058),8)
				_egg(toe-Z*.02-Y*.007,.007,.006,.011,dark,6)

func _slime()->void:
	_part("trunk")
	_form(O,[[.008,.302,.288],[.04,.421,.38],[.13,.462,.428],[.256,.43,.392],[.389,.37,.331],[.482,.289,.246],[.556,.191,.159],[.578,.099,.085]],Color("109e94"),28)
	var pale:=Color("abfff0")
	for i in 8:
		var t:=TAU*i/8
		var spot:=Vector3(.385*cos(t),.077,.349*sin(t))
		_egg(spot,.101,.075,.096,Color("139c90"),9)
	for i in 17:
		var h:=.093+fmod(i*.262,.351)
		var angle:=i*2.399
		var r:=.013+.011*cos(i*.519)
		var at:=Vector3(cos(angle),0,sin(angle)*.912)*(.449-.55*(h-.109)*(h-.109)-.59*maxf(0,h-.245))
		if at.z<0. and absf(at.x)<.24:continue
		at+=Y*h
		_egg(at,r,r,r,Color("78e5c4"),7)
		_egg(at+Y*r*.61-Z*r*.45,r*.42,r*.42,r*.45,pale,6)
	_egg(Vector3(.128,.477,-.217),.08,.038,.036,pale,12)
	_egg(Vector3(.214,.427,-.209),.026,.018,.023,LINEN)
	for d:int in [-1,1]:
		var eye:=Vector3(.142*d,.275,-.357)
		_egg(eye,.049,.079,.045,Color("0c2041"),12)
		_egg(eye+Y*.027-Z*.036,.018,.019,.016,Color.WHITE,9)
		_egg(eye-Y*.028-Z*.039,.011,.01,.009,Color("60c5ff"),8)
		_rod(eye+X*d*.036+Y*.104+Z*.041,eye-X*d*.055+Y*.061-Z*.029,.015,.016,Color("13465a"),7)
		_rod(Vector3(0,.164,-.418),Vector3(.061*d,.184,-.409),.012,.013,INK,7)
		_egg(Vector3(.06*d,.182,-.407),.015,.014,.017,INK,8)
	_part("crest",Y*.562,"trunk")
	_gem(Vector3(0,.661,0),.098,.159,.094,Color("aeff73",.63))
	for d:int in [-1,1]:
		var top:=Vector3(d*.17,.715,.046)
		_rod(Y*.558,top,.061,.002,Color("54d782"),5)
		_rod(Y*.561-Z*.033,top-Z*.004,.009,.003,pale,5)

# Ridged, overlaid scales. Each shield has two long plates, a pointed
# leading bevel and a dark lip. They are part of the parent limb.
func _scute(center:Vector3,normal:Vector3,along:Vector3,w:float,length:float,tone:Color,edge:Color)->void:
	var n:=normal.normalized()
	var across:=along.cross(n).normalized()
	var v:=n.cross(across)
	var spine:=center+n*w*.47
	var outline:=[center-v*length*.63,center+across*w-v*length*.36,center+across*w*.87+v*length*.323,center+v*length,center-across*w*.87+v*length*.323,center-across*w-v*length*.36]
	for i in 6:
		var u:Vector3=outline[i]
		var q:Vector3=outline[(i+1)%6]
		_tri(spine,u,q,tone.lightened(.043) if i<3 else tone.darkened(.074))
		var low_u:=u.lerp(center,.032)-n*w*.211
		var low_q:=q.lerp(center,.032)-n*w*.211
		_quad(u,low_u,low_q,q,edge if i in [2,3] else tone.darkened(.24))

func _golem()->void:
	var king:=kind=="titan"
	var rock:=Color("18304f") if king else Color("39324d")
	var dusk:=Color("231e33")
	var stone:=Color("465a7e") if king else Color("665473")
	var glow:=Color("79f6fc",.096) if king else Color("e92a51",.379)
	var seam:=Color("f9d690") if king else Color("ff8357",.5)
	var rim:=GOLD if king else Color("9b7089")
	_part("trunk",Y*1.055)
	_form(O,[[.81,.393,.301],[1.35,.483,.374],[1.98,.85,.474],[2.241,.804,.421],[2.335,.451,.354]],rock,9)
	for i in 3:
		_form(O,[[.941+.169*i,.476+i*.061,.413],[1.053+.166*i,.421+i*.082,.394]],stone if i==0 else dusk)
	_gem(Vector3(0,1.83,-.429),.324,.497,.176,dusk)
	_gem(Vector3(0,1.859,-.517),.207,.329,.152,glow)
	_gem(Vector3(0,1.887,-.628),.096,.197,.09,Color("ffb87a"))
	# The hot seam continues from the sternum onto both flanks and the back.
	for d:int in [-1,1]:
		var side:=X*d
		for j in 3:
			var front:=Vector3(d*(.277+j*.048),1.582+j*.214,-.366)
			var direction:=-Z+side*.37
			_scute(front,direction,side*.26-Y,.205,.226,stone.darkened(.12*j),rim)
			var joint:=front-Z*.082+side*.079
			_rod(joint,joint+side*.151+Y*.114+Z*.083,.018,.024,glow,4)
			_rod(joint+side*.151+Y*.114+Z*.083,joint+side*.182+Y*.198+Z*.09,.024,.009,glow,4)
			_scute(Vector3(d*(.318+.074*j),1.65+j*.211,.302),Z+side*.42,side*.19-Y,.236,.251,stone.darkened(.18*j),rim)
		for j in 4:
			var root:=Vector3(.167*d,1.77+j*.119,-.405+.024*j)
			var tip:=root+side*(.095+.071*j)+Y*.282+Z*.163
			_rod(root,tip,.084,.004,rock,5)
		_rod(Vector3(.143*d,1.724,-.509),Vector3(.026*d,1.287,-.449),.043,.012,rim,5)
		_rod(Vector3(.098*d,2.117,-.48),Vector3(.184*d,2.261,-.412),.039,.007,rim,5)
		_gem(Vector3(.198*d,1.082,-.414),.102,.157,.088,rim)
		_gem(Vector3(.198*d,1.082,-.472),.063,.118,.053,glow)
	for j in 5:
		var joint:=Vector3(0,1.217+j*.219,.367)
		_scute(joint,Z,-Y,.129,.229,dusk,seam)
		_gem(joint+Z*.068,.036,.086,.041,glow)
	if king:_titan_garb()
	_part("head",Y*2.166,"trunk")
	_form(O,[[2.099,.238,.289,-.258],[2.379,.348,.383,-.221],[2.641,.344,.289,-.128],[2.801,.163,.161,-.1]],dusk,7)
	_gem(Vector3(0,2.569,-.472),.105,.24,.094,glow)
	if king:_titan_crown()
	for d:int in [-1,1]:
		var side:=X*d
		_rod(side*.149+Y*2.59,side*.541+Y*3.073+Z*.157,.166,.003,stone)
		_rod(side*.212+Y*2.668+Z*.034,side*.258+Y*2.724+Z*.051,.148,.135,rim,7)
		_scute(Vector3(.235*d,2.276,-.456),side*.72-Z,side*.1-Y,.105,.214,stone,rim)
		_rod(Vector3(.133*d,2.27,-.531),Vector3(.181*d,2.086,-.422),.031,.014,glow,5)
		_rod(Vector3(.192*d,2.356,-.512),Vector3(.267*d,2.23,-.484),.021,.009,rim,5)
		if not king:
			for j in 3:
				var tooth:=Vector3((.022+.052*j)*d,2.289,-.552+j*.031)
				_rod(tooth,tooth-Y*(.128-.027*j)+Z*.018,.022,.003,stone.lightened(.25),4)
		_rod(side*.041+Vector3(0,2.356,-.576),side*.303+Vector3(0,2.457,-.446),.03,.057,glow)
		_rod(side*.044+Vector3(0,2.409,-.582),side*.323+Vector3(0,2.561,-.37),.066,.091,rock)
	for d:int in [-1,1]:
		var side:=X*d
		var arm:=Y*2.065+side*.795
		var joint:=arm-Y*.539+side*.217
		var fist:=joint-Y*.607-Z*.35
		_part("rarm" if d==1 else "larm",arm,"trunk")
		_egg(arm,.465,.434,.521,stone,6)
		for j in 4:
			var n:=Vector3(d*sin(j*.91),0,-cos(j*.91))
			var at:=arm+n*.414
			_scute(at,n,-Y,.226,.388,rock,rim)
			_scute(at+n*.09+Y*.066,n,-Y,.166,.214,stone,seam)
			var notch:=at+n*.176+Y*.122
			_rod(notch,notch-Y*.188-n*.024,.033,.011,glow,4)
		_scute(arm-Z*.578+Y*.047,-Z,-Y,.126,.238,rim,rock)
		_gem(arm-Z*.637+Y*.024,.069,.157,.052,glow)
		for i in 3:
			var p:=arm+side*(.21*i-.178)+Y*.24
			_rod(p,p+side*(.19+i*.04)+Y*(.57-.124*i)+Z*.249,.166,.002,glow if i==1 else rock,5)
		_rod(arm,joint,.32,.201,rock,6)
		_rod(joint+Y*.118,joint-Y*.089,.236,.241,glow,6)
		_rod(joint,fist,.347,.377,stone,7)
		_rod(joint.lerp(fist,.551),joint.lerp(fist,.827),.374,.409,dusk,7)
		_egg(fist,.404,.367,.396,rock,7)
		var forearm:=(fist-joint).normalized()
		for j in 5:
			var n:=Vector3(cos(j*TAU/5.),-.4*sin(j*TAU/5.),sin(j*TAU/5.)).normalized()
			var at:=joint.lerp(fist,.35)+n*.348
			_scute(at,n,forearm,.206,.318,stone.darkened(.167),rim)
		_rod(joint.lerp(fist,.577),joint.lerp(fist,.618),.423,.421,rim,8)
		if not king:
			_rod(joint.lerp(fist,.683),joint.lerp(fist,.713),.42,.421,glow,8)
			_gem(fist-Z*.39,.196,.181,.112,dusk)
			_gem(fist-Z*.47,.11,.129,.08,glow)
		for i in 3:
			var finger:=fist+X*(i-1)*.211-Y*.105-Z*.26
			_egg(finger,.149,.206,.191,dusk,6)
			_scute(finger-Z*.14-Y*.097,-Z-Y*.29,-Y,.103,.108,stone,rim)
		if king:
			for j in 3:
				var at:=joint.lerp(fist,.222+j*.231)
				var edge:=.397+.025*j
				_rod(at,at-Y*.059-Z*.031,edge,edge-.005,GOLD,9)
			for j in 3:
				var point:=arm+side*(.114+.127*j)+Y*.132
				_rod(point,point+side*(.342+.165*j)+Y*(.527-.071*j)+Z*.113,.225-.017*j,.012,glow if j==1 else GOLD,6)
			_gem(fist-Z*.434,.153,.197,.082,GOLD)
			_gem(fist-Z*.511,.108,.15,.046,glow)
		var hip:=side*.321+Y*1.036
		var knee:=side*.393+Y*.53-Z*.105
		_part("rleg" if d==1 else "lleg",hip)
		_rod(hip,knee,.257,.231,dusk)
		_rod(knee+Y*.163,knee-Y*.023,.241,.266,glow)
		_rod(knee+Y*.096,side*.426+Y*.123,.293,.255,stone,7)
		_egg(side*.428+Y*.187-Z*.124,.321,.187,.432,rock,7)
		_scute(knee-Z*.254,-Z,-Y,.215,.281,rock,rim)
		_gem(knee-Z*.347,.111,.154,.064,glow)
		for j in 3:
			var toe:=Vector3(d*.428+(j-1)*.189,.142,-.406+.044*absf(j-1))
			_scute(toe,Y*.46-Z,-Y,.106,.157,stone,rim)
		if king:
			_gem(knee-Z*.192,.226,.261,.137,GOLD)
			_gem(knee-Z*.276,.148,.166,.094,glow)

# Movement comes from the distance actually covered after collision resolution.
# The editor, mirrors and the wardrobe can still pose the rig without a world.
func locomotion(dt:float,displacement:Vector2,roll:float,direction:Vector2)->void:
	var dist:=displacement.length()
	var speed:=minf(dist/maxf(.001,dt),9.)
	stride_distance=minf(dist,dt*9.) if not mounted else -1.
	var old:=stride_speed
	var response:=1.-exp(-dt*12.)
	stride_speed=lerpf(old,speed,response)
	push=lerpf(push,clampf((speed-old)*.24,-1.,1.),response)
	var lateral:=displacement.normalized().rotated(rotation.y).x
	steering=lerpf(steering,lateral,response)
	tumble_time=-1.
	if roll>0. and not mounted and not direction.is_zero_approx():
		tumble_time=clampf(1.-(roll-dt)/.255,0.,1.)
		tumble_dir=direction.rotated(rotation.y)
		stride_distance=0.

func notice(dt:float,offset:Vector2)->void:
	var d2:=offset.length_squared()
	# Hysteresis prevents a second greeting at every step near a threshold.
	if d2>5.5*5.5:noticed=false
	elif d2<3.6*3.6 and not noticed:
		noticed=true
		salutation=1.
	var response:=1.-exp(-dt*8.)
	var local:=offset.rotated(rotation.y)
	var angle:=atan2(-local.x,-local.y) if d2>.035 else 0.
	look_yaw=lerpf(look_yaw,clampf(angle,-.53,.53),response)
	eye_contact=lerpf(eye_contact,1.-smoothstep(2.1,5.1,sqrt(d2)),response)

var figures813
func pose(delta:float,moving:bool,attack:float)->void:
	if figures813!=null and delta>0.:
		figures813.present(self,delta,moving,attack)
	else:
		_native_pose813(delta,moving,attack)
	if e1_model!=null:e1_model.present(self,delta,attack)

func _native_pose813(delta:float,moving:bool,attack:float)->void:
	clock+=delta
	if figures813==null or not figures813.driving:pace=move_toward(pace,1.0 if moving else 0.0,delta*8)
	body.position.z=0.
	var hero:=kind=="hero"
	var boss:=kind in ["boss","titan"]
	var tdog:=kind=="theo"
	var rate:=21.4 if tdog else 16.2 if canine else 6.35 if boss or kind in ["dragon","hatchling","drake"] else 12.6
	if hero:
		body.rotation=O
		body.position.x=0.
	if hero and stride_distance>=0.:
		# One stride spans 2.45 m at jogging speed. Faster gaits open up.
		step+=stride_distance*TAU/lerpf(1.58,2.95,smoothstep(.35,7.25,stride_speed))
		stride_distance=-1.
	elif figures813==null or not figures813.driving:
		step+=delta*pace*rate
	var walk:=pace*sin(step)
	var breath:=sin(clock*2.7)
	var hit:=sin(attack*PI)
	if baby:
		rig.cradle.rotation.z=breath*.039
		rig.blanket.scale.y=1+.031*sin(clock*3.722)
		return
	if kind=="slime":
		var squash:=.04*breath+pace*.165*cos(step)+.22*hit
		body.scale=Vector3(1-squash*.52,1+squash,1-squash*.52)
		body.position=Vector3(0,pace*.176*maxf(0,sin(step)),-.162*hit)
		rig.crest.rotation.z=.149*sin(clock*3.441)+walk*.32
		rig.crest.rotation.x=.39*hit+pace*.191*cos(step)
		rig.trunk.rotation.y=(1.-pace)*.289*sin(clock*1.87)
		return
	body.scale=Vector3.ONE*size
	if hero and outfit_data.has("portrait"):
		var profile:Dictionary=outfit_data.portrait
		body.scale=Identity.body_scale(costume[3],profile)
		if rig.has("plume"):
			rig.plume.rotation.y=.165*sin(clock*1.94)+.108*walk
			rig.plume.rotation.x=.06*breath+.112*walk
			rig.plume.visible=not mounted
		# Protect head proportions and headgear when changing the body.
		rig.head.scale=Vector3(.854,.87,.87)/body.scale*(.97 if profile.sex==1 else 1.)*(.951 if profile.folk==2 else 1.)
		rig.head.position.y=.685
	if kind=="horse":
		_horse_pose(breath,hit)
		return
	if kind in ["dragon","hatchling","drake"]:
		var beat:=sin(clock*2.218+step*.5)
		if kind=="hatchling":
			rig.head.scale=Vector3.ONE*1.29
			beat=sin(clock*6.28+step*.5)*1.4
		body.position.y=(-.079*walk*walk+.053*breath)*size
		rig.trunk.rotation.x=-.19*hit*hit+.037*breath
		rig.head.rotation.x=.067*breath+.203*sin(TAU*attack)
		rig.head.rotation.y=sin(clock*1.41)*.148*(1-pace)
		rig.jaw.rotation.x=-.072-absf(breath)*.109-.687*hit
		rig.tail.rotation.y=sin(clock*1.91)*.376
		rig.tail.rotation.x=.113*breath
		rig.trunk.scale.x=1.+.021*breath
		var flare:=smoothstep(.72,.993,sin(clock*.675))*(1.-pace)*(1.-hit)
		rig.head.rotation.x+=.216*flare
		rig.head.rotation.z=.119*flare*sin(clock*3.2)
		rig.jaw.rotation.x-=.244*flare
		beat+=.831*flare
		for d:int in [-1,1]:
			var wing:Node3D=rig["wing"+str(d)]
			wing.rotation.z=d*(.196*beat+.363*hit)
			wing.rotation.y=d*(.056*cos(clock*2.218)+.191*pace)
			rig["fore"+str(d)].rotation.x=walk*d*.43+hit*.391
			rig["hind"+str(d)].rotation.x=-walk*d*.396
		return
	if canine:
		var leap:=maxf(0,sin(step*2.0-.62))*pace
		body.position.y=(.012 if tdog else .028)*leap-.049*absf(walk)+hit*.082
		body.position.z=-.131*hit
		rig.trunk.rotation.x=-hit*.24+.062*pace*cos(step*2)
		rig.head.rotation.x=breath*.053-hit*.246+pace*.068*cos(step*2)
		rig.head.rotation.y=sin(clock*1.572)*.19*(1-pace)
		var listen:=smoothstep(.59,.993,sin(clock*.836))*(1.-pace)*(1.-hit)
		rig.head.rotation.z=(sin(clock*2.22)*.092+.18*listen)*(1-pace)
		rig.head.rotation.x+=listen*(.168 if tdog else -.4)
		rig.head.rotation.y+=listen*.21*sin(clock*4.23)
		rig.trunk.scale.x=1.+breath*.017
		rig.trunk.scale.y=1.+breath*.011
		rig.tail.rotation.y=sin(clock*(12 if tdog else 5))*(.71 if tdog else .32)
		rig.tail.rotation.x=.16*cos(clock*6)-pace*.301
		if tdog:
			# A short dog's spine flexes when he accelerates. The ears lag by
			# half a beat, flop forward on landing and hang loose when sniffing.
			var sniff:=(1.-pace)*smoothstep(.45,.94,sin(clock*.924-1.43))
			var bounce:=maxf(0.,sin(step-.42))*pace
			var nose:=sniff*(.59+.049*cos(clock*16.))
			body.position.y=-.018*pace+.063*bounce-.016*sniff
			rig.trunk.rotation.z=.049*walk
			rig.trunk.rotation.x=.114*cos(step-.23)*pace-.15*sniff
			rig.head.rotation.y+=sniff*.26*sin(clock*4.52)
			rig.head.rotation.x+=.066*bounce-nose
			rig.tail.rotation.y=sin(clock*11.78+step*.13)*(.53+.29*listen+.19*sniff)
			rig.tail.rotation.x=.115*cos(clock*5.93)-pace*.32+.35*sniff
			for d:int in [-1,1]:
				var flap:float=step-1.24+d*.21
				var ear:Node3D=rig["ear"+str(d)]
				ear.rotation.x=-pace*(.39+.42*sin(flap))-.06*breath+.55*nose
				ear.rotation.z=d*(.012+pace*(.18+.16*sin(flap-.3))+.11*listen)
				ear.rotation.y=d*(.16*bounce+.059*sin(clock*2.7))
		else:
			rig.jaw.rotation.x=-.038-.091*pace-hit*.652-.037*breath
		for i in 4:
			var cycle:=step+(0. if i in [0,3] else PI)
			if tdog:cycle=step+(0. if i<2 else PI*.86)+(.58 if i%2 else 0.)
			var kick:=pace*maxf(0.,cos(cycle))
			rig["paw%d"%i].rotation.x=sin(cycle)*pace*(.74 if tdog else .592)+(.18 if i<2 else -.16)*kick
			rig["paw%d"%i].position.y=(.236 if tdog else .613)+kick*(.059 if tdog else .131)
		return
	var angle:float=.62 if hero else .315 if boss else .46
	var swing:=walk*angle
	var bounce:=absf(walk)*.037
	var trunk:Node3D=rig.trunk
	if not seated:
		body.position.y=-bounce+.007*breath
		trunk.rotation.x=-pace*.13+.021*breath-.17*hit
		trunk.rotation.z=.027*walk
		trunk.rotation.y=.27*walk if hero else .18*walk+sin(attack*TAU)*.831
		rig.head.rotation.y=-trunk.rotation.y*.583+sin(clock*1.468)*.096*(1-pace)
	else:
		trunk.rotation.x=.023*breath
		rig.head.rotation.y=sin(clock*1.6)*.19
	rig.head.rotation.x=breath*.037
	if rig.has("cape"):
		rig.cape.rotation.x=-.113-breath*.048-pace*.36+.093*swing
		rig.cape.rotation.z=.093*breath-swing*.116
		rig.cape.rotation.y=.064*sin(clock*1.91)+walk*.19
	if hero:
		body.position.y=pace*(-.012-.134*pow(sin(step),2))-.023*hit
		if not mounted:
			var sprint:=smoothstep(4.35,7.15,stride_speed)
			trunk.rotation.x-=.108*push+.091*sprint*pace
			trunk.rotation.z-=.17*steering
			body.position.x=-.043*pace*cos(step)+.056*steering
			rig.head.rotation.x+=.074*push+.054*sprint*pace
			rig.head.rotation.z=.045*steering-.015*walk
			if rig.has("cape"):
				rig.cape.rotation.x-=.14*push+.06*sprint*pace
				rig.cape.rotation.z+=.18*steering
		else:rig.head.rotation.z=0.
		_stride("r",step)
		_stride("l",step+PI)
	elif rig.has("rleg"):
		rig.rleg.rotation.x=swing
		rig.lleg.rotation.x=-swing
		if rig.has("rshin"):
			rig.rshin.rotation.x=-.69*pace*maxf(0,cos(step))
			rig.lshin.rotation.x=-.69*pace*maxf(0,-cos(step))
	rig.larm.rotation.x=swing*.81+.047*breath
	rig.rarm.rotation.x=-swing*.61-.047*breath
	rig.larm.rotation.z=-.046-.037*breath
	rig.rarm.rotation.z=.046+.036*breath
	rig.rarm.rotation.y=0
	if hero:rig.larm.rotation.y=0.
	if kind in ["asgard","ravna","liora","oskar","dhoran","lina2","lina3","lina4","elou","elin","rike","innkeeper","jorin","ally1","ally2"]:
		rig.rarm.rotation.x=.032*breath
	if kind in ["mira","jorin"]:
		# Lift the ledger or offer a vial between two glances along the street.
		var quiet:=1.-pace
		var show:=smoothstep(.42,.967,sin(clock*.858))*quiet
		var glance:=smoothstep(.44,.943,sin(clock*.858-2.27))*quiet
		trunk.rotation.z+=.029*sin(clock*1.11)*quiet
		trunk.rotation.y+=.057*sin(clock*.624)*quiet
		rig.head.rotation.y+=.321*glance+(-.169 if kind=="jorin" else .19)*show
		rig.head.rotation.x-=.207*show
		if kind=="mira":
			rig.larm.rotation.x=.021+.062*breath+.361*show
			rig.larm.rotation.z=.064+.085*show
			rig.rarm.rotation.x=.074+.059*breath+.19*show
			rig.rarm.rotation.z=-.036+.041*glance
			rig.rarm.rotation.y=.097+.12*show
		else:
			rig.rarm.rotation.x=.073+.033*breath+.35*show
			rig.rarm.rotation.z=.045+.088*show
			rig.rarm.rotation.y=.082-.17*show
	if kind=="goblin":
		trunk.rotation.x-=.206+.08*absf(walk)
		rig.head.rotation.x+=.151+.062*sin(clock*5.87)
		rig.head.rotation.z=.123*sin(clock*2.83)
		rig.rarm.rotation.z+=.203
		rig.larm.rotation.z-=.124
		rig.larm.rotation.x+=.321
	elif kind=="armor":
		rig.larm.rotation.x=.542+.076*breath
		rig.larm.rotation.z=.134
		rig.rarm.rotation.z=.18
		rig.head.rotation.y+=.14*(1.-pace)*sin(clock*.9)
	elif kind=="skeleton":
		rig.larm.rotation.x=.463+.058*breath
		rig.rarm.rotation.x+=.15+.062*sin(clock*4.2)
		rig.head.rotation.z=.178+.107*sin(clock*.947)
	if kind in ["crossbow","kareth"]:
		trunk.rotation.y=.041*breath+.044*walk
		rig.rarm.rotation.x=.066+.031*breath+.104*hit
		if kind=="crossbow":
			rig.rarm.rotation.x+=.273-.269*hit
			rig.head.rotation.x-=.104*hit
			rig.trunk.rotation.z=-.109*hit-.053
			rig.rarm.rotation.y=.266
		rig.rarm.rotation.z=.078+.039*hit
		rig.larm.rotation.x=.291+.26*hit
		rig.larm.rotation.z=.154+.042*breath
		return
	if kind=="birk":
		rig.rarm.rotation.x=.42+.123*breath
	elif kind=="kuno":
		rig.rarm.rotation.x=.329+.081*breath
	elif kind in ["smith","hasko"]:
		rig.rarm.rotation.x=.235+.342*maxf(0,sin(clock*2.232))
	elif kind=="lina1":
		rig.larm.rotation.x=.289+.113*breath
		rig.head.rotation.x=.146+.06*breath
	elif kind=="lina4":
		rig.larm.rotation.x=.484+.044*breath
	elif kind=="hannes":
		trunk.rotation.z+=.027*breath
		rig.larm.rotation.x=.345+.074*breath
	elif shadow:
		body.position.y=.145+.109*sin(clock*3.144)
		rig.veil.rotation=Vector3(-.074*breath-.169*pace,.274*sin(clock*1.75),.114*cos(clock*2.12))
		rig.head.rotation.z=.137*cos(clock*1.73)
		rig.rarm.rotation.x+=.227*sin(clock*2.44)
		rig.larm.rotation.x+=.174*cos(clock*2.18)
		rig.rarm.rotation.z=.221+.193*breath
		rig.larm.rotation.z=-.221-.193*breath
	elif seated:
		rig.rarm.rotation.x=.004*breath
		rig.rarm.rotation.z=.003*breath
	if hero:
		rig.rarm.rotation.x=-swing*.39+.063+.027*breath
		rig.rarm.rotation.z=.161+.042*breath
		if rig.has("lance"):
			rig.lance.rotation.x=0.
			rig.rarm.rotation.x=.018-.066*walk
			rig.rarm.rotation.z=.032+.029*breath
	if hero:
		if not mounted:
			var quiet:=(1.-pace)*(1.-hit)
			rig.rleg.rotation.z=.049*quiet
			rig.lleg.rotation.z=-.072*quiet
			rig.lleg.rotation.x-=.113*quiet
			rig.rleg.rotation.x+=.051*quiet
			trunk.rotation.z+=.027*quiet
			trunk.rotation.y+=.078*quiet
			var glance:=quiet*smoothstep(.70,.98,sin(clock*.71))
			var tilt:=quiet*smoothstep(.60,.99,cos(clock*.59))
			rig.head.rotation.y+=.32*glance-.19*tilt
			rig.head.rotation.x+=.094*tilt-.068*glance
			trunk.rotation.y+=.042*glance
			rig.larm.rotation.x+=.044*tilt
			rig.rarm.rotation.z+=.059*glance
			if rig.has("cape"):
				rig.cape.rotation.z+=.034*sin(clock*1.64)*quiet
			if costume[4]==0:rig.rarm.rotation.x-=.14*quiet
		if _item("offhand")>0:
			rig.larm.rotation.x= .17+.082*breath+.16*swing
			rig.larm.rotation.z=-.233
		if rig.has("cape"):
			rig.cape.scale.y=1.
		if (_item("pack")>0 or _item("quiver")>0) and rig.has("cape"):
			rig.cape.rotation=Vector3(-.049-.023*breath-.064*pace,.052*walk,.03*breath)
		if mounted:_ride(hit,breath)
		ArsenalModels.prepare(rig)
	if boss:
		var idle:=(1.-pace)*(1.-hit)
		var heave:=.077*idle*sin(clock*1.52)
		rig.rarm.rotation.z+=.089+heave
		rig.larm.rotation.z-=.089+heave
		trunk.scale.y=1.+.014*breath
		rig.head.rotation.x-=.113*smoothstep(.57,.98,cos(clock*.791))*idle
		rig.head.rotation.y+=.21*smoothstep(.44,.94,sin(clock*.896))*idle
	if kind=="titan":
		rig.halo.rotation.z=clock*.35
		rig.halo.rotation.y=sin(clock)*.167
	if kind in VILLAGERS:
		var rest:=(1.-pace)*(1.-hit)
		var listen:=smoothstep(.31,.928,sin(clock*.721+heritage))*rest
		var speak:=smoothstep(.56,.981,sin(clock*.792+2.4))*rest
		var lift:=smoothstep(.67,.96,sin(clock*.598-1.42))*rest
		var lean:=-1. if heritage%2==1 else 1.
		trunk.rotation.z+=.055*lean*listen
		trunk.rotation.y+=.125*lean*listen
		rig.head.rotation.y+=lean*(.41*listen-.31*speak)
		rig.head.rotation.x+=.057*listen+speak*(.089*sin(clock*7.61)-.113)
		rig.head.rotation.z=.085*lean*listen
		rig.larm.rotation.x+=speak*.46+lift*.83
		rig.larm.rotation.z-=.19*speak+.34*lift
		rig.rarm.rotation.x+=.31*listen
	if kind in ["grandpa","grandma"]:
		trunk.rotation.x=-.076+.037*breath
		rig.rarm.rotation.x=.021-.026*breath
	if hero and not mounted and tumble_time>=0.:
		Motion.tumble(self,tumble_time,tumble_dir)
		return
	if eye_contact>.001 and not hero and not shadow:
		salutation=maxf(0.,salutation-delta*1.32)
		var nod:=sin(PI*smoothstep(.15,.83,1.-salutation))
		var focus:=eye_contact*(1.-hit)
		# Follow the visitor with the eyes before turning the shoulders.
		rig.head.rotation.y=lerpf(rig.head.rotation.y,look_yaw-trunk.rotation.y,focus*.9)
		rig.head.rotation.x+=(clampf((1.-size)*.74,-.23,.29)-.22*nod)*focus
		if kind in VILLAGERS and heritage%3==0:
			var greet:=focus*nod*(1.-pace)
			rig.rarm.rotation.x+=.92*greet
			rig.rarm.rotation.z+=.79*greet
	if attack<=0:return
	var time:=1-attack
	var slash:=smoothstep(.2,.72,time)
	var weight:=smoothstep(0,.15,time)*(1-smoothstep(.71,1.,time))
	if boss:
		trunk.rotation.x=-.321*hit+.144*sin(TAU*time)
		trunk.rotation.y=walk*.127
		rig.rarm.rotation.x=(2.618-2.311*slash)*weight
		rig.larm.rotation.x=rig.rarm.rotation.x
		rig.rarm.rotation.z=-.136*hit
		rig.larm.rotation.z=.136*hit
	elif hero and ArsenalModels.shoot(rig,weight,time,_item("offhand")==0):
		return
	elif hero and Motion.hand_weapon(self) in Motion.RHYTHM:
		Motion.apply_strike(self,time)
	elif hero and rig.has("lance"):
		var thrust:=sin(PI*smoothstep(.218,.981,time))
		trunk.rotation.y=(-.419+.927*thrust)*weight
		rig.rarm.rotation.z=.227*weight
		# The weapon points up at rest. Rotate it down to the thrust line.
		rig.rarm.rotation.x=.91*weight+.159*thrust
		rig.lance.rotation.x=-1.674*weight-.116*thrust
		rig.larm.rotation.x=-.728*hit
		body.position.z=-.327*thrust
	else:
		trunk.rotation.y+=.248*hit
		rig.rarm.rotation.x=lerpf(rig.rarm.rotation.x,1.684-1.397*slash,weight)
		rig.rarm.rotation.z+=.391*hit
		rig.rarm.rotation.y=weight*(-.863+1.944*slash)
		rig.larm.rotation.x-=.503*hit
		if hero and costume[4]==1:
			rig.rarm.rotation.x+=(1-slash)*.474*weight

# Blend toward the hip grip or over the shoulder during transfer only.
# pose() has just established the shoulder's independent walk/attack pose.
func reach_for_weapon(t:float)->void:
	if t<=0. or t>=1. or mounted or tumble_time>=0. or not rig.has("forge_hook"):return
	var arm:MeshInstance3D=rig.rarm
	var target:Vector3=rig.forge_hook.position-arm.position
	var back:=target.z>.25
	if back:
		target=target.lerp(Vector3(.252,.511,-.119),smoothstep(.0,.68,t))
	else:
		target.z-=.253*sin(PI*t)
	var palm:=Vector3(.056,-.551,-.16).normalized()
	var goal:=Basis(Quaternion(palm,target.normalized()))
	var weight:=smoothstep(.0,.18,t)*(1.-smoothstep(.32,.93,t))
	arm.basis=arm.basis.slerp(goal,weight)

# Two-link leg solve, keeping the planted foot flat while the opposite foot lifts.
func _stride(key:String,phase:float)->void:
	var sx:=sin(phase)
	var foot_up:=maxf(0.,cos(phase))
	var down:=.677-.134*sx*sx-.241*foot_up*foot_up
	var reach:=.407*sx
	var d2:=down*down+reach*reach
	var thigh:=.357
	var calf:=.338
	var angle:=acos(clampf((d2-thigh*thigh-calf*calf)/(2.*thigh*calf),-1.,1.))
	var lean:=atan2(reach,down)+atan2(calf*sin(angle),thigh+calf*cos(angle))
	var top:=pace*(lean-.126)
	var shin:=pace*(.259-angle)
	rig[key+"leg"].rotation.x=top
	rig[key+"shin"].rotation.x=shin
	rig[key+"foot"].rotation.x=-top-shin-.56*pace*foot_up

# Weapon axes are local to the striking hand. The spear uses a separate
# thrust pose, the axe a large overhead arc, and blades follow a sweeping cut.
func _weapon(hand:Vector3,w:int)->void:
	if kind=="hero" and _kit("weapon").has("forge810"):
		ForgeWeapon.new().build(self,hand,_kit("weapon"))
		return
	if kind=="hero" and _kit("weapon"):
		ArsenalModels.new().build(self,hand,_kit("weapon"))
		return
	var direction:=Vector3(.32,-.55,-.77).normalized()
	var back:=direction.cross(X).normalized()
	var normal:=back.cross(direction)
	var trim:Color=_magic("weapon",GOLD if w!=4 else Color("58faff"))
	var ward:Color=Color("f9fcff") if w==5 else Color("1d6888")
	if w==2:
		_part("lance",hand,"rarm")
		var spear:=Vector3(.103,.825,-.563).normalized()
		var p:=hand+spear*1.163
		_rod(hand-spear*.761,p,.026,.023,_dye("weapon",BROWN),8)
		for ry in [.866,1.025,1.09,-.655,-.757]:
			_rod(hand+spear*ry,hand+spear*(ry+.063),.034,.034,GOLD,8)
		_rod(p,p+spear*.085,.027,.093,_magic("weapon",SILVER))
		_rod(p+spear*.085,p+spear*.346,.093,0,_magic("weapon",SILVER))
		_rod(p-spear*.065,p-spear*.249+Vector3(.048,-.047,.118),.057,.042,Color("bf1841"),4)
		_rod(p-spear*.22+Vector3(.048,-.047,.118),p-spear*.38+Vector3(.09,.03,.287),.048,.002,RED,4)
		return
	if w==1:
		direction=Vector3(.405,-.49,-.756).normalized()
		var pick:=hand+direction*.712
		_rod(hand-direction*.259,pick+direction*.154,.044,.038,_dye("weapon",BROWN),7)
		_rod(hand-direction*.241,hand-direction*.21,.054,.054,GOLD)
		var chord:=Vector3(.189,-.76,.592).normalized()
		for si:int in [-1,1]:
			var edge:=chord*si
			_rod(pick,pick+edge*.171,.118,.098,INK,7)
			var n:=edge.cross(direction).normalized()
			var grip:=pick+edge*.108
			for i in 8:
				var p1:=float(i)/8*2-1
				var p2:=float(i+1)/8*2-1
				var l:=grip+direction*p1*.081
				var r:=grip+direction*p2*.081
				var tip:=pick+edge*(.317-.065*p1*p1)+direction*(.237*p1)
				var nxt:=pick+edge*(.317-.065*p2*p2)+direction*(.237*p2)
				for s:int in [-1,1]:
					var face:=n*.043*s
					if s<0:_quad(l+face,r+face,nxt,tip,SILVER)
					else:_quad(tip,nxt,r+face,l+face,SILVER)
				_rod(tip,nxt,.013,.012,_magic("weapon",LINEN),4)
		_rod(pick-direction*.05,pick+direction*.046,.119,.119,GOLD)
		return
	var hold:=hand+direction*.138
	_rod(hand-direction*.191,hold,.029,.03,LEATHER,7)
	_rod(hand-direction*.173,hand-direction*.125,.039,.037,trim)
	_gem(hand-direction*.189,.052,.061,.055,trim)
	for d:int in [-1,1]:
		var tip:=hold+back*d*(.172 if w!=5 else .224)
		_rod(hold,tip,.037,.019,trim,6)
		_rod(tip,tip+direction*.082+back*d*.035,.02,0,trim)
		_egg(hold+normal*d*.043,.042,.044,.038,ward)
		if w==5:
			_rod(hold+back*d*.082,tip-direction*.134,.036,0,LINEN)
			_rod(hold+back*d*.051,tip+direction*.126,.032,0,SUN)
			_rod(hold+back*d*.027,hold+direction*.27+back*d*.112,.04,0,trim)
	if w==3:
		_rod(hold+back*.164,hand-direction*.109+back*.147,.021,.022,GOLD)
		_rod(hand-direction*.109+back*.147,hand-direction*.149,.022,.021,GOLD)
	var metal:Color=Color("343256") if w==-1 or w==4 else SUN if w==5 else Color("c4e5f6")
	metal=_dye("weapon",metal)
	var reach:float=.812 if w==0 else .914 if w==3 else 1.032
	var width:float=.061 if w==0 else .049 if w==3 else .097
	var edge:Color=Color("afa0e1") if w==-1 else Color("40f1ff") if w==4 else Color.WHITE
	edge=_magic("weapon",edge)
	var last:=[]
	for i in 11:
		var t:=float(i)/10
		var point:=hold+direction*t*reach
		if w==3:point+=back*.262*t*t*t
		var taper:=1-t*.27 if i<9 else (.58 if i==9 else .008)
		var row:=[point+back*width*taper,point+normal*.028*taper,point-back*width*taper,point-normal*.028*taper]
		if i>0:
			for j in 4:
				_quad(last[j-1],row[j-1],row[j],last[j],metal if j%2==0 else metal.darkened(.11))
			_rod(last[0],row[0],.007,.006,edge,4)
			if w!=3:_rod(last[2],row[2],.007,.006,edge,4)
			if i<8 and w in [4,5,-1]:
				for d:int in [-1,1]:
					var p:=point+normal*d*.034*taper
					_rod(p-back*.026,p+direction*.055,.008,.009,edge,4)
					_rod(p+direction*.055,p+back*.026,.008,.009,edge,4)
		last=row

func _pauldron(p:Vector3,side:Vector3,style:int)->void:
	var plate:=_tone("shoulder")
	var trim:=_trim("shoulder")
	if style==1:
		for i in 3:
			_form(p,[[-.191+.052*i,.157,.18],[-.129+.052*i,.144,.158]],plate.darkened(i*.152))
		_form(p,[[-.031,.163,.172],[.104,.094,.133]],plate)
		for i in 3:_egg(p+side*.155+Z*(i-1)*.063,.014,.017,.014,GOLD,5)
	if style>=2:
		for i in 2:
			var at:=p+side*.043+Y*(.063*i)
			_form(at,[[-.147,.172,.181],[-.092,.178,.208],[.021,.151,.172],[.056,.109,.131]],plate.darkened(.23*i),8)
			_form(at,[[-.148,.178,.187],[-.126,.181,.196]],trim)
		for d:int in [-1,1]:
			var badge:=p+Vector3(0,.026,.181*d)
			_gem(badge,.046,.069,.023,trim)
			_gem(badge+Z*.009*d,.038,.058,.025,INK)
		if style==3:
			for j in 3:
				var spike:=p+side*(.041+.042*j)+Y*.065+Z*(j-1)*.061
				_rod(spike,spike+side*.15+Y*(.066+.039*j),.045,.001,trim if _item("shoulder")==6 or _kit("shoulder") else Color("f57923"))
		elif style==4:
			for j in 4:
				var crystal:=p+side*.111+Y*.031+Z*(j-1.6)*.068
				_rod(crystal,crystal+side*.111+Y*(.152+.075*sin(j*1.732)),.061,.001,Color("40c5fa") if j%2 else Color("85faf6"),5)

func _hammer(hand:Vector3,big:bool)->void:
	var k:=1.25 if big else .88
	var tip:=hand+Vector3(.097,-.274,-.32)*k
	_rod(hand+Y*.112+Z*.157,tip,.033,.036,BROWN)
	_square(tip,.218*k,.101*k,.092*k,INK)
	_square(tip+X*.106*k,.034*k,.132*k,.128*k,SILVER)
	_square(tip-X*.105*k,.035*k,.135*k,.132*k,SILVER)
	_square(tip,.046*k,.124*k,.109*k,GOLD)

func _prop(p:Vector3,right:bool)->void:
	var crook:=p+Vector3(.013,.161,-.066)
	if not right:
		if kind in ["lina2","lina3","lina4","mareva"]:
			_square(p-Z*.067,.236,.297,.095,Color("713545"))
			_square(p-Z*.069,.242,.274,.068,LINEN)
			_square(p-Z*.115-X*.086,.02,.297,.016,GOLD)
			_gem(p-Z*.123,.053,.077,.022,GOLD)
			_gem(p-Z*.134,.031,.053,.018,Color("8c2342"))
		elif kind=="sabela":
			_square(p-Y*.141,.283,.178,.169,BROWN)
			_square(p-Y*.116,.292,.077,.186,LEATHER)
			for s:int in [-1,1]:_rod(p+Y*.018,p+Vector3(.098*s,-.071,0),.011,.011,GOLD)
			_square(p-Y*.14-Z*.101,.045,.086,.013,SILVER)
			_square(p-Y*.14-Z*.101,.083,.045,.013,SILVER)
		elif kind=="mats":
			_rod(p+Y*.092,p-Y*.128,.024,.021,LEATHER)
			_rod(p-X*.071-Y*.111,p+X*.071-Y*.111,.015,.015,INK)
			_rod(p-Y*.109,p-Y*.372-Z*.031,.036,.001,SILVER)
		elif kind=="hannes":
			_form(p,[[-.273,.114,.077,-.066],[-.046,.113,.1,-.027],[.032,.053,.04]],Color("83584f"))
			_form(p,[[-.26,.121,.078,-.069],[-.24,.119,.079,-.067]],SILVER)
		return
	match kind:
		"hasko","smith":_hammer(p,kind=="smith")
		"goblin":
			var tip:=p+Vector3(.192,-.372,-.421)
			_rod(p+Y*.147+Z*.137,tip,.029,.08,BROWN)
			_rod(p.lerp(tip,.533),tip,.102,.136,LEATHER,7)
			_rod(p.lerp(tip,.787),tip+(tip-p)*.023,.136,.146,SILVER,7)
			_rod(p.lerp(tip,.49),p.lerp(tip,.608),.109,.118,Color("89726e"),8)
			_rod(tip,tip+(tip-p)*.136,.116,.071,Color("51404b"),8)
			for j in 4:
				var stud:=p.lerp(tip,.67+j*.067)+X*.132
				_egg(stud,.017,.017,.019,Color("c99e56"),5)
			for i in 4:
				var at:=p.lerp(tip,.783)
				_rod(at,at+Vector3(.209*sin(i*PI*.5),.162*cos(i*PI*.5),-.176*cos(i*PI*.5)),.051,.004,SILVER)
		"innkeeper":
			_form(p,[[0,.106,.106,-.092],[.21,.102,.102,-.092]],BROWN,10)
			_egg(p+Y*.223-Z*.092,.122,.046,.121,LINEN)
			_form(p,[[.139,.11,.11,-.092],[.167,.11,.11,-.092]],GOLD,10)
		"rike":
			_rod(p-Y*.109,crook,.017,.021,BROWN)
			_egg(crook+Y*.044,.043,.088,.022,Color("c58341"))
		"elin":
			_egg(p+Vector3(.017,.041,-.131),.105,.085,.192,Color("d9893e"))
			for i in 3:_rod(p+Vector3(-.054,.104,-.059-i*.071),p+Vector3(.083,.104,-.083-i*.071),.017,.021,Color("ffd08c"))
		"elou":
			_form(p,[[.016,.181,.046,-.06],[.093,.261,.079,-.063]],BROWN,9)
			_rod(p+Y*.079-Z*.067,p+Y*.32-Z*.067,.008,.008,LEATHER)
			for d:int in [-1,1]:_tri(p+Y*.113-Z*.063,p+Y*(.269-.047*d)-Z*.063,p+Vector3(.139*d,.116,-.081),LINEN)
		"lina2","lina3","lina4":
			var top:=p+Vector3(.047,1.052,-.15)
			var col:=Color("82ffdd") if kind=="lina4" else Color("be83f1")
			_rod(p-Y*.737+Z*.102,top,.028,.021,BROWN,8)
			_rod(top-Y*.21,top,.031,.046,GOLD)
			_gem(top+Y*.082,.075,.143,.082,col)
			for d:int in [-1,1]:
				_rod(top,top+Y*.093+X*.109*d,.028,.015,GOLD)
				if kind!="lina2":_rod(top+Y*.093+X*.109*d,top+Y*.248+X*.091*d,.024,0,SUN)
				if kind=="lina4":_rod(top+X*.063*d,top+Y*.111+X*.223*d,.034,.002,SILVER)
		"kuno":
			# Hand shadow from Rike's hare song.
			for d:int in [-1,1]:_rod(p+Y*.042+X*.026*d,p+Y*.159+X*d*.054,.019,.013,LEATHER)
		"birk":
			_rod(p+X*.046,p+X*.114+Y*.043,.017,.014,BROWN)
			_rod(p+X*.114+Y*.043,p+X*.127+Y*.084,.016,.009,LEATHER)

func _hood(p:Vector3)->void:
	var hood:=Color("262332")
	_form(p,[[-.202,.202,.178,.025],[-.048,.233,.208,.039],[.137,.212,.21],[.217,.129,.136,.023],[.247,.033,.026,.067]],hood,10)
	_form(p,[[-.161,.114,.053,-.119],[-.017,.168,.069,-.143],[.083,.137,.063,-.151],[.119,.061,.053,-.133]],Color("0f111e"),8)
	_form(p,[[-.183,.149,.153,-.044],[-.066,.19,.175,-.051],[-.026,.155,.145,-.079]],Color("463740"))
	for d:int in [-1,1]:
		_rod(p+Vector3(.039*d,.014,-.209),p+Vector3(.101*d,.021,-.204),.011,.013,Color("b8ccdc"),5)
		_rod(p+Vector3(.031*d,.133,-.185),p+Vector3(.141*d,.061,-.192),.033,.017,hood)
	if kind=="mats":
		_form(p,[[.039,.24,.254,.003],[.141,.249,.257,.012],[.237,.187,.191,.047],[.303,.082,.107,.099]],Color("2b67ac"),10)
		_form(p,[[.041,.247,.26],[.099,.257,.26]],Color("417bc4"),10)
		_egg(p+Vector3(0,.29,.094),.069,.058,.063,BLUE)
	elif kind=="birk":
		_rod(p+Vector3(.115,-.06,-.177),p+Vector3(.029,-.124,-.18),.006,.007,BROWN,4)

func _ghoul_gear()->void:
	if kind=="mats":return
	# Two worn daggers and a light crossbow with a carrying strap.
	for d:int in [-1,1]:
		var base:=Vector3(.225*d,.864,-.065)
		_rod(base+Y*.119,base,.021,.024,BROWN)
		_rod(base-X*.054,base+X*.054,.012,.014,SILVER)
		_rod(base,base-Y*.221+Z*.128,.031,.024,LEATHER)
	_rod(Vector3(-.18,1.351,-.127),Vector3(.153,.94,-.181),.032,.029,INK,4)
	var top:=Vector3(-.143,1.322,.245)
	var rear:=Vector3(.174,.766,.224)
	_rod(top+Y*.102,rear,.046,.045,BROWN,5)
	for d:int in [-1,1]:
		var end:=top+Vector3(.272*d,.128*d,.026)
		_rod(top,end,.023,.015,SILVER)
		_rod(end,top.lerp(rear,.374),.006,.006,LINEN,4)

func _cradle()->void:
	# Two swaddled infants resting in separate wooden cradles.
	var c:=Color("72bc82") if kind=="elian" else Color("8abfe9")
	_part("cradle")
	for d:int in [-1,1]:
		var a0:=Z*.238*d
		_rod(a0-X*.394+Y*.057,a0+Y*.033,.028,.031,LEATHER)
		_rod(a0+X*.394+Y*.057,a0+Y*.033,.028,.031,LEATHER)
		for s:int in [-1,1]:
			var p:=a0+X*.29*s
			_rod(p+Y*.028,p+Y*.496,.037,.036,BROWN)
	_square(Y*.292,.772,.103,.737,BROWN)
	_square(Y*.371,.766,.123,.697,LINEN)
	for d:int in [-1,1]:
		_square(X*.383*d+Y*.434,.043,.248,.775,BROWN)
		_square(X*.383*d+Y*.562,.05,.024,.777,Color("b57c42"))
		_square(Z*.369*d+Y*.363,.783,.087,.043,BROWN)
		_square(Z*.369*d+Y*.415,.783,.015,.049,GOLD)
	_square(Z*.328+Y*.512,.735,.246,.046,BROWN)
	_square(Z*.304+Y*.517,.143,.143,.029,SILVER)
	_egg(Z*.283+Y*.53,.042,.044,.022,INK,6)
	_egg(Z*.125+Y*.477,.284,.103,.184,c)
	_part("blanket",Y*.46,"cradle")
	_egg(Y*.508-Z*.081,.189,.126,.234,c)
	_rod(Vector3(-.132,.551,.078),Vector3(.135,.569,-.183),.045,.056,c.lightened(.35))
	_egg(Y*.568+Z*.079,.148,.119,.121,LINEN,9)
	var p:=Y*.598+Z*.053
	_egg(p,.115,.109,.106,SKIN,10)
	for d:int in [-1,1]:
		var eye:=p+Vector3(.042*d,.074,-.068)
		_rod(eye-X*.019,eye+X*.019,.005,.005,LEATHER,5)
	_egg(p+Vector3(0,.047,-.089),.015,.009,.012,Color("c56f55"))
	_gem(Y*.619-Z*.127,.032,.029,.039,LINEN)
	if e1_role!="":E1.cradle(self,p,c)

# Forged edges catch the light; a bevel and a dark recess define each
# overlapping plate. House emblems sit above the armour, never underneath.
func _battle_coat(steel:bool,enemy:bool,cloth:Color,trim:Color)->void:
	var iron:=Color("39455b")
	if enemy:
		_form(O,[[1.31,.302,.219],[1.365,.298,.224],[1.455,.182,.194]],cloth.darkened(.24),13)
		_rod(Vector3(-.196,1.386,-.128),Vector3(-.131,1.167,-.184),.074,.089,cloth)
		_rod(Vector3(-.131,1.167,-.184),Vector3(-.033,1.072,-.172),.082,.002,cloth)
		_gem(Vector3(-.14,1.315,-.2),.034,.058,.027,trim)
		for j in 6:
			var spot:=Vector3(-.132+j*.05,.982+j*.056,-.188-j*.006)
			_rod(spot,spot+Vector3(-.021,.021,-.013),.008,.007,LINEN,4)
		for j in 5:
			var at:=Vector3(.1*j-.2,.852,-.187+.021*absf(j-2))
			_ruff(at,at-Y*(.288-.073*absf(j-2))-Z*.042,-Z,.067,BROWN.darkened(.12*(j%3)))
		return
	var edge:=Color("a8b7c9") if steel else SILVER
	var inner:=iron if steel else Color("392542")
	for d:int in [-1,1]:
		var side:=X*d
		var point:=Vector3(.19*d,1.259,-.156)
		_rod(point,Vector3(d*.068,1.078,-.203),.019,.011,edge,4)
		_rod(point+Z*.012,Vector3(d*.085,1.035,-.193),.026,.018,inner,5)
		for j in 3:
			var at:=Vector3(d*(.184-j*.036),1.237-j*.051,-.169-j*.016)
			_egg(at,.012,.012,.016,trim,5)
		for j in 3:
			var a0:=Vector3(d*.183,.883-.073*j,-.124-.014*j)
			_form(a0,[[-.128,.128,.083],[.012,.11,.056]],inner.lightened(.056*(2-j)),7)
			_form(a0,[[-.132,.128,.088],[-.116,.13,.087]],edge,7)
		var upper:=Vector3(d*.229,1.407,-.118)
		_rod(upper,Vector3(0,1.287,-.216),.024,.027,cloth.darkened(.21))
		_rod(upper-Z*.021,Vector3(0,1.291,-.244),.008,.01,edge,5)
	if steel:
		for j in 3:
			_form(O,[[.942+j*.092,.241+.018*j,.211],[.959+j*.092,.243+.018*j,.208]],edge.darkened(.31),9)
		if kind=="crossbow":
			var base:=Vector3(-.129,.884,.193)
			var tip:=Vector3(-.289,1.503,.242)
			_rod(base,tip,.091,.114,LEATHER,9)
			_rod(base.lerp(tip,.92),tip,.121,.121,edge,9)
			for i in 4:
				var at:=tip+Vector3((i%2-.5)*.084,0.,(i/2-.5)*.083)
				var feather:=at+Vector3(-.065-.029*i,.241+.036*sin(i*1.72),.05)
				_rod(at,feather,.012,.012,BROWN,5)
				_rod(at.lerp(feather,.59),feather,.034,.019,Color("923046"),4)
	else:
		_form(O,[[1.385,.293,.201],[1.433,.27,.198],[1.509,.196,.181]],cloth,13)
		_form(O,[[1.492,.217,.19],[1.513,.203,.183]],edge,13)
		# Silver chains and a garnet clasp.
		for j in 13:
			var x:=(j-6)*.024
			var at:=Vector3(x,1.207+3.82*x*x,-.218+.83*x*x)
			_egg(at,.015,.013,.015,edge,5)
		_gem(Vector3(0,1.19,-.224),.049,.081,.019,edge)
		_gem(Vector3(0,1.19,-.235),.037,.066,.016,Color("ab183f",.59))
		for j in 4:
			_rod(Vector3(-.043,1.133-j*.054,-.187),Vector3(.043,1.133-j*.054,-.187),.007,.007,edge,5)

func _visor(p:Vector3)->void:
	var metal:=Color("3c465d")
	var edge:=Color("96afc7")
	var archer:=kind=="crossbow"
	_form(p,[[-.174,.179,.213],[-.137,.219,.235],[-.073,.226,.237]],metal,10)
	_form(p,[[-.084,.229,.249],[-.069,.23,.248]],edge,10)
	_form(p,[[.023,.231,.266],[.038,.232,.262]],edge,10)
	for d:int in [-1,1]:
		var side:=X*d
		_rod(p-Z*.257+Y*.016,p+side*.183-Z*.167+Y*.061,.018,.036,metal)
		_rod(p-Z*.276+Y*.017,p+side*.169-Z*.188+Y*.061,.008,.013,edge,5)
		_rod(p+side*.17-Z*.143+Y*.045,p+side*.186-Z*.146-Y*.18,.05,.024,metal)
		_gem(p+side*.186-Z*.178+Y*.052,.023,.025,.02,edge)
		for j in 3:
			var slit:=p+side*(.037+.034*j)-Z*(.234-j*.009)-Y*.095
			_rod(slit,slit-Y*.058+Z*.009,.011,.007,INK,4)
	if archer:
		_form(p,[[.077,.261,.289,-.023],[.128,.217,.243,.013],[.245,.106,.133,.066]],metal,11)
		_form(p,[[.068,.259,.297,-.025],[.086,.263,.299,-.023]],edge,11)
		_gem(p-Z*.292+Y*.079,.033,.053,.024,Color("ab3749"))
	else:
		for j in 8:
			var at:=p+Vector3(0,.176,.05*j-.113)
			_ruff(at,at+Y*(.314-.028*j)+Z*(.124+.022*j),X,.064,Color("a62f49").lightened(.041*(j%3)))
		_rod(p-Z*.232+Y*.064,p+Y*.259+Z*.003,.024,.044,edge,6)

func _battle_arm(top:Vector3,elbow:Vector3,hand:Vector3,side:Vector3,steel:bool,enemy:bool,right:bool)->void:
	var iron:=Color("48586e") if steel else Color("7d5539") if enemy else Color("393049")
	var edge:=Color("caba88") if enemy else SILVER
	if not enemy or not right:
		var at:=top+side*.044
		_form(at,[[-.096,.163,.189],[.018,.179,.199],[.112,.106,.141],[.124,.045,.072]],iron,10)
		_form(at,[[-.105,.171,.193],[-.085,.173,.196]],edge,10)
		for i in 3:
			_gem(at+Vector3((i-1)*.063,-.033,-.194+absf(i-1)*.022),.013,.018,.013,edge)
		if enemy or kind=="armor":
			for i in 3:
				var spike:=at+Z*(i-1)*.085+side*.077+Y*.059
				_rod(spike,spike+side*.101+Y*(.17-.037*absf(i-1)),.042,.002,BONE if enemy else iron.lightened(.25),5)
	_rod(elbow,elbow.lerp(hand,.684),.096,.079,iron,8)
	for j in 2:
		var t:=.08+j*.45
		_rod(elbow.lerp(hand,t),elbow.lerp(hand,t+.057),.099-.012*j,.099-.012*j,edge,8)
	if steel and not right and kind=="armor":
		var center:=hand+Y*.116-Z*.127
		_form(center,[[-.361,.014,.025],[-.167,.183,.076],[.219,.204,.07],[.327,.063,.052]],iron,7)
		for d:int in [-1,1]:
			var corner:=center+X*d*.172-Z*.042+Y*.19
			_rod(center-Y*.333-Z*.02,corner,.014,.018,edge,5)
			_rod(corner,center+Y*.296-Z*.051,.019,.016,edge,5)
			_rod(corner,center-Z*.088,.018,.008,edge,5)
		_gem(center-Z*.079,.073,.171,.031,edge)
		_gem(center-Z*.104,.047,.113,.016,Color("9d2444"))

func _goblin(p:Vector3,sk:Color)->void:
	_egg(p,.257,.251,.241,sk,16)
	_egg(p-Y*.154-Z*.157,.168,.093,.13,sk.darkened(.13),12)
	_egg(p-Y*.114-Z*.161,.195,.107,.12,sk)
	_rod(p-Z*.186,p-Z*.363-Y*.108,.063,.029,sk.darkened(.21))
	_egg(p-Y*.146-Z*.27,.133,.033,.024,LEATHER,10)
	_graven_ring(p-Y*.114-Z*.352,.037,.008,GOLD)
	for i in 6:
		var tooth:=p-Y*.127-Z*.295+X*(i-2.5)*.027
		_rod(tooth,tooth-Y*(.025+.007*sin(i*1.2)),.013,.002,BONE,5)
	for d:int in [-1,1]:
		var ear:=p+Vector3(.542*d,.153,.083)
		_rod(p+X*d*.202,ear,.134,.001,sk)
		_rod(p+X*d*.233-Z*.056,ear-Z*.003,.056,.001,Color("61743f"))
		_egg(p+X*d*.101+Y*.007-Z*.199,.077,.064,.041,sk.darkened(.54),10)
		_egg(p+X*d*.101+Y*.004-Z*.208,.062,.047,.038,SUN)
		_egg(p+X*d*.101+Y*.001-Z*.236,.036,.034,.019,Color("ed8226"),9)
		_egg(p+X*d*.101+Y*.001-Z*.25,.014,.031,.009,INK,8)
		_egg(p+X*d*.092+Y*.012-Z*.257,.009,.009,.008,LINEN,7)
		_rod(p+X*d*.03-Y*.118-Z*.318,p+X*d*.064-Y*.08-Z*.285,.014,.018,sk.darkened(.43))
		_rod(p+X*d*.124-Y*.018-Z*.224,p+X*d*.206-Y*.072-Z*.164,.022,.03,sk.darkened(.19))
		_graven_ring(p+X*d*.336-Y*.023-Z*.012,.042,.009,GOLD)
		for j in 3:
			var stud:=p+X*d*(.329+.041*j)-Z*(.043-.022*j)+Y*(.061+.018*j)
			_egg(stud,.013,.017,.013,GOLD,6)
		_egg(p+X*d*.101+Y*.004-Z*.224,.021,.036,.019,INK)
		_rod(p+X*d*.049+Y*.028-Z*.241,p+X*d*.201+Y*.102-Z*.114,.033,.043,sk.darkened(.38))
		_rod(p+X*d*.099-Y*.162-Z*.261,p+X*d*.124-Y*.067-Z*.281,.026,.002,BONE,5)
	_form(p,[[.112,.254,.238],[.167,.23,.213],[.249,.106,.11]],LEATHER,9)
	_form(p,[[.099,.266,.253],[.149,.254,.236]],RED,13)
	_form(p,[[.096,.269,.257],[.108,.269,.254]],Color("ffad47"),13)
	for j in 7:
		var crest:=p+Y*.204+Z*(.047*j-.101)
		_ruff(crest,crest+Y*(.19+.062*cos(j*1.42))+Z*.106,X,.064,Color("452532").lightened(.039*(j%3)))
	var knot:=p-X*.219+Y*.128+Z*.08
	_egg(knot,.067,.07,.063,RED)
	_rod(knot,knot-X*.221+Y*.171+Z*.158,.042,.007,Color("c31932"),5)
	_rod(knot,knot-X*.308-Y*.248+Z*.274,.056,.004,RED,5)

func _skeleton()->void:
	var rust:=Color("59404a")
	var iron:=Color("897472")
	var band:=Color("864537")
	var ember:=Color("fc4d26",.17)
	_part("trunk",Y*.814)
	_rod(Y*.728,Y*1.541,.039,.037,BONE.darkened(.21),7)
	for i in 12:
		var joint:=Y*(.932+i*.047)
		_rod(joint,joint+Y*.031,.054,.047,BONE,8)
	_egg(Y*.793,.211,.107,.126,BONE)
	_rod(Vector3(-.25,1.327,0),Vector3(.25,1.327,0),.053,.052,BONE)
	for i in 5:
		var y:=1.058+.057*i
		var r:=.147+.014*i
		for d:int in [-1,1]:
			var clavicle:=Y*(y+.047)+Z*.048
			var edge:=X*d*r+Y*y
			var tip:=Y*(y-.016)-Z*.117+X*d*.018
			_rod(clavicle,edge+Z*.018,.017,.021,BONE,7)
			_rod(edge+Z*.018,edge*.76+Y*y*.24-Z*.083,.021,.017,BONE,7)
			_rod(edge*.76+Y*y*.24-Z*.083,tip,.017,.012,BONE.darkened(.05),7)
	_rod(Y*1.314-Z*.118,Y*1.094-Z*.119,.035,.021,BONE)
	_form(O,[[.806,.211,.132],[.909,.214,.141]],LEATHER)
	_gem(Vector3(0,.866,-.149),.049,.066,.032,iron)
	_gem(Vector3(0,.866,-.165),.036,.051,.021,ember)
	for j in 9:
		var u:=j*TAU/9
		var dir:=Vector3(sin(u),0,cos(u)*.734)
		var flap:=Y*.856+dir*.203
		_ruff(flap,flap+dir*.101-Y*(.231+.114*sin(j*2.841)),dir,.096,band.darkened(.036*j))
	_form(O,[[1.277,.21,.172],[1.332,.251,.175],[1.392,.139,.141]],band,12)
	_form(O,[[1.305,.247,.179],[1.327,.252,.185]],band.lightened(.154),13)
	for j in 3:
		var end:=Vector3(.191+j*.082,1.083+j*.093,.373+j*.042)
		_ruff(Vector3(.089,1.37,.092),end,Z+X,.12,band.darkened(.14*j))
	_rod(Vector3(.17,1.329,-.116),Vector3(-.17,.9,-.141),.024,.033,LEATHER,5)
	_gem(Vector3(.175,1.306,-.138),.049,.064,.033,iron)
	_part("head",Y*1.431,"trunk")
	var p:=Y*1.584
	_egg(p,.187,.201,.177,BONE,9)
	_square(p-Z*.093-Y*.113,.211,.127,.148,BONE)
	for d:int in [-1,1]:
		_egg(p+X*d*.078-Z*.147,.062,.064,.043,INK)
		_egg(p+X*d*.073-Z*.183,.023,.022,.021,ember)
		_egg(p+X*d*.076-Z*.203,.008,.01,.006,Color("ffe981",.12),6)
		_rod(p+X*d*.062-Y*.057-Z*.158,p+X*d*.142-Y*.053-Z*.091,.025,.033,BONE,7)
		_rod(p+X*d*.142-Y*.053-Z*.091,p+X*d*.081-Y*.151-Z*.109,.029,.023,BONE.darkened(.08),7)
		_rod(p+X*d*.028+Y*.039-Z*.179,p+X*d*.145+Y*.06-Z*.145,.03,.021,BONE)
	_gem(p-Z*.181-Y*.072,.03,.036,.012,INK)
	for k in 5:_square(p+X*(k-2)*.036-Z*.168-Y*.128,.012,.051,.011,INK)
	_form(p,[[.074,.211,.201],[.138,.206,.195],[.203,.151,.137],[.22,.066,.072]],rust,12)
	_form(p,[[.056,.221,.214],[.077,.222,.218],[.104,.219,.209]],iron,12)
	_rod(p+Vector3(0,.07,-.224),p+Vector3(0,.177,-.16),.026,.028,iron,5)
	_rod(p+Vector3(0,.177,-.16),p+Vector3(0,.239,0),.026,.024,iron,5)
	for j in 7:
		var u:float=(j-3)*.417
		_egg(p+Vector3(.217*sin(u),.082,-.212*cos(u)),.011,.012,.014,GOLD,5)
	for d:int in [-1,1]:
		var brim:=p+X*d*.148+Y*.112
		var end:=brim+X*d*.128+Y*.048
		_rod(brim,end,.069,.052,BONE.darkened(.13),7)
		_rod(end,end+Y*(.177 if d==1 else .083)+X*d*.048,.053,.001 if d==1 else .036,BONE,7)
	for d:int in [-1,1]:
		var s:=X*d
		var top:=Y*1.308+s*.229
		var elbow:=Y*1.034+s*.286
		var hand:=Y*.834+s*.287-Z*.169
		_part("rarm" if d==1 else "larm",top,"trunk")
		_rod(top,elbow,.039,.037,BONE)
		if d==1:
			_egg(top,.147,.121,.149,rust,9)
			_form(top,[[-.052,.154,.157],[-.021,.151,.158]],iron,9)
			_rod(top+X*.059+Y*.038,top+X*.183+Y*.173,.051,.003,BONE,6)
		for j in 3:
			_rod(elbow.lerp(hand,.309+j*.119),elbow.lerp(hand,.4+j*.119),.061,.06,band.darkened(.1*j),7)
		_egg(elbow,.055,.051,.052,BONE,6)
		_egg(hand,.061,.063,.067,BONE,6)
		for sk in [-.034,.034]:_rod(elbow,hand+X*sk,.022,.023,BONE)
		if d==1:_weapon(hand,0)
		else:
			_rod(hand-Z*.036,hand-Z*.109,.284,.284,BROWN,10)
			_rod(hand-Z*.108,hand-Z*.161,.232,.235,LEATHER,10)
			_gem(hand-Z*.164,.076,.187,.069,iron)
			_gem(hand-Z*.198,.052,.138,.047,ember)
			_graven_ring(hand-Z*.12,.257,.027,iron,X,Y,14)
			for j in 10:
				var u:=j*TAU/10
				var stud:=hand+Vector3(.241*sin(u),.241*cos(u),-.146)
				_egg(stud,.017,.017,.02,Color("d4b28e"),5)
			for i in 2:
				var start:=hand+Vector3(.106-.214*i,.127,-.172)
				_rod(start,start-Y*.192+X*(.05-.1*i),.012,.003,iron,4)
		var hip:=Y*.766+s*.094
		var knee:=Y*.413+s*.139-Z*.037
		var ankle:=Y*.073+s*.144
		_part("rleg" if d==1 else "lleg",hip)
		_rod(hip,knee,.046,.044,BONE)
		_egg(knee,.067,.067,.062,BONE,6)
		_part("rshin" if d==1 else "lshin",knee,"rleg" if d==1 else "lleg")
		for sk in [-.024,.024]:_rod(knee,ankle+X*sk,.024,.022,BONE)
		_egg(ankle-Z*.05,.081,.069,.156,BONE,7)
		_rod(knee-Y*.026,knee-Y*.122,.069,.056,rust,8)
		_rod(knee-Y*.061,knee-Y*.077,.072,.07,iron,8)
		for j in 4:
			var toe:=ankle+X*(j-1.5)*.032-Y*.023-Z*.151
			_rod(toe,toe-Z*(.065+.017*cos(j*.7))-Y*.024,.018,.014,BONE,6)

func _wraith()->void:
	var mid:=Color("3c245c")
	var arc:=Color("a675f5",.65)
	var ectoplasm:=Color("64ffe3",.39)
	var edge:=Color("7163ad")
	var void_tone:=Color("110e2a")
	_part("trunk",Y*1.128)
	_form(O,[[.36,.129,.102,.221],[.944,.215,.149,.089],[1.359,.346,.225],[1.469,.205,.166]],INK)
	for i in 11:
		var u:=float(i)*TAU/11
		var dir:=Vector3(sin(u),0,cos(u))
		var at:=Y*.989+dir*.14+Z*.107
		_rod(at,dir*.314+Z*.317+Y*(.112+.129*sin(i*1.318)),.103,.003,INK if i%2 else mid)
		_rod(at,dir*.281+Z*.292+Y*(.291+.157*sin(i*1.23)),.104,.034,mid)
	_gem(Y*1.254-Z*.21,.086,.179,.063,arc)
	_gem(Y*1.261-Z*.262,.038,.099,.042,ectoplasm)
	for side:int in [-1,1]:
		var point:=Vector3(.213*side,1.456,-.181)
		_rod(point,Y*.963-Z*.159,.041,.016,mid,6)
		_rod(point-Z*.032,Y*1.037-Z*.186,.015,.006,edge,5)
		for j in 5:
			var gem:=point.lerp(Y*1.099-Z*.218,j*.18)-Z*.044
			_gem(gem,.022,.028,.021,arc if j%2==0 else edge)
			var collar:=X*side*(.141+.031*j)+Y*1.41+Z*(.069*j-.116)
			_ruff(collar-Y*.131,collar+X*.109*side+Z*.103+Y*(.163+.043*cos(j)),X*side-Z,.079,mid.lightened(j*.031))
	# Only the frayed edge rotates. The breastplate remains attached to the chest.
	_part("veil",Y*.97+Z*.091,"trunk")
	for j in 13:
		var u:=j*TAU/13
		var n:=Vector3(sin(u),0,cos(u))
		var tangent:=Vector3(cos(u),0,-sin(u))
		var cloth0:=Y*1.061+Z*.07+n*.154
		var cloth1:=cloth0-Y*.398+n*.134+Z*.044+tangent*.057
		var cloth2:=cloth1-Y*(.308+.206*sin(j*1.46))+n*.143+Z*.177+tangent*.237
		var path:=PackedVector3Array()
		var tint:=PackedColorArray()
		for i in 8:
			var t:=i/7.
			var at:=cloth0.bezier_interpolate(cloth0-Y*.316,cloth1,cloth2,t)
			var width:=.066*(1.-t*t*t)+.079*sin(t*PI)
			for k in 6:
				var s:=k*.4-1.
				path.append(at+tangent*s*width+n*.038*sin(t*8.+s*2.4+j))
				var c:=edge if k==1 else (mid if j%2==0 else void_tone)
				tint.append(c.lerp(ectoplasm,pow(t,4.)))
		_sew(path,tint,6,mid)
		_gem(cloth2+Y*.093,.019,.049,.024,ectoplasm)
		if j%2==0:_gem(cloth2+n*.031-Y*.023,.011,.029,.011,arc)
	_part("head",Y*1.445,"trunk")
	_hood(Y*1.652)
	_form(Y*1.652,[[-.167,.121,.063,-.183],[-.051,.174,.059,-.181],[.077,.171,.071,-.147],[.116,.107,.027,-.17]],void_tone,10)
	_gem(Y*1.782-Z*.196,.048,.083,.045,edge)
	_gem(Y*1.78-Z*.225,.028,.052,.029,ectoplasm)
	for j in 5:
		var at:=Vector3((j-2)*.034,1.59,-.241)
		_rod(at,at-Y*(.109-.022*absf(j-2))+Z*.016,.006,.003,edge,4)
	for d:int in [-1,1]:
		_rod(Y*1.756+X*d*.153,Y*2.104+X*d*.337+Z*.104,.074,0,arc)
		_rod(Y*1.664+X*d*.031-Z*.244,Y*1.713+X*d*.133-Z*.226,.017,.024,ectoplasm)
		var brow:=Y*1.747+X*d*.149-Z*.164
		_rod(brow,Y*1.812-Z*.21,.031,.013,edge,6)
		_rod(brow,Y*1.434+X*d*.11-Z*.201,.029,.009,edge,7)
		_rod(Y*1.76+X*d*.134,Y*1.985+X*d*.278+Z*.066,.097,.046,mid,7)
		_rod(Y*1.908+X*d*.229+Z*.045,Y*1.942+X*d*.249+Z*.056,.071,.064,edge,7)
	for d:int in [-1,1]:
		var top:=Y*1.316+X*d*.291
		var hand:=Y*1.059+X*d*.463-Z*.347
		_part("rarm" if d==1 else "larm",top,"trunk")
		_rod(top,hand,.131,.17,mid)
		_rod(top.lerp(hand,.677),hand+Vector3(0,-.013,-.016),.158,.187,INK,9)
		_rod(top.lerp(hand,.773),top.lerp(hand,.838),.172,.179,edge,9)
		_rod(top.lerp(hand,.927),hand,.189,.196,mid,9)
		for j in 3:
			var start:=hand+X*d*.129+Y*(j-1)*.059
			_ruff(start,start+X*d*.103+Z*.196-Y*(.348-.075*j),X*d,.06,mid.lightened(.091*j))
		_rod(top,top+X*d*.207+Y*.228+Z*.139,.137,.012,mid)
		_egg(hand-Z*.092,.092,.057,.127,arc)
		for i in 4:
			var nail:=hand-Z*.194+X*(i-1.5)*.043
			var knuckle:=nail-Z*.083+Y*.029
			_rod(nail,knuckle,.024,.021,ectoplasm)
			_rod(knuckle,nail-Z*.151-Y*(.106+.036*sin(i)),.021,.001,ectoplasm)

# The membrane is slightly concave between the fingers. The trailing edge
# scallops, with warm veins shaded directly into the underside.
func _wing_sail(wrist:Vector3,tip:Vector3,edge:Vector3,tone:Color,frame:Color,signum:int)->void:
	var path:=PackedVector3Array()
	var tint:=PackedColorArray()
	var previous:=tip
	for row in 9:
		var span:=.018+.982*row/8.
		for col in 13:
			var across:=col/12. if signum==1 else 1.-col/12.
			var arc:=sin(PI*across)
			var far:=tip.lerp(edge,across)+(Y*.176-Z*.076)*arc
			var wave:=.045*arc*sin(span*PI)+.008*sin(across*19.+span*6.)*span*arc
			var point:=wrist.lerp(far,span)+(Z-Y*.364)*wave
			var vein:=maxf(0.,cos(across*28.-span*5.))*.103*arc
			var shade:float=.15+.22*(1.-arc)+.071*sin(span*12.)-vein
			var color:=tone.darkened(shade).lightened(.174*arc*span)
			if col in [1,11]:color=color.lightened(.081*span)
			if row==8 and col:
				_rod(previous,point,.021,.019,frame,5)
			path.append(point)
			tint.append(color)
			if row==8:previous=point
	# Both sides are visible in flight.
	_sew(path,tint,13,Color.TRANSPARENT,false,true)

# Wing ribs and membranes are merged into one mesh per shoulder.
func _dragon()->void:
	var little:=kind=="hatchling"
	var friend:=kind in ["hatchling","drake"]
	var hide:=Color("24617b") if friend else Color("512542")
	var brow:=Color("238686") if friend else Color("8f2f47")
	var dark:=Color("281b37")
	var red:=Color("2583a3") if friend else Color("ce3848")
	var fire:=Color("58ffdf",.27) if friend else Color("f77033",.49)
	var horn:=Color("eed4ad")
	_part("trunk",Y*1.218)
	_egg(Vector3(0,1.296,.219),.689,.674,1.274,hide,11)
	_egg(Vector3(0,1.37,-.29),.728,.771,.791,brow,9)
	_egg(Vector3(0,1.233,-.528),.58,.596,.609,hide,9)
	var neck:=Vector3(0,1.43,-.615)
	var chin:=Vector3(0,2.218,-1.163)
	_rod(neck,chin,.546,.309,brow,9)
	for i in 6:
		var s:=float(i)*.163
		var place:=neck.lerp(chin,s)-Z*(.362-.133*s)
		_rod(place,place+Y*.133-Z*.049,.352-.176*s,.343-.173*s,Color("c76736") if i%2==0 else Color("a6533d"),8)
	for i in 7:
		var k:=float(i)/7
		var at:=Vector3(0,1.966-.431*k,-.684+2.01*k)
		_rod(at-Y*.127,at+Y*(.423-k*.118)+Z*.273,.191-.082*k,.004,dark if i%2 else red,6)
	var scale_tone:=Color("167693") if friend else Color("963044")
	for d:int in [-1,1]:
		var side:=X*d
		for j in 6:
			var n:=-Z*.87+side
			var at:=neck.lerp(chin,j*.151)+side*(.399-.026*j)-Z*(.248-.022*j)
			_scute(at,n,side*.25-Y,.134-.007*j,.179-.008*j,scale_tone.lightened(.023*j),dark)
		for j in 7:
			var n:=side+Y*.41
			var at:=side*(.65-.014*j)+Y*(1.498+.065*cos(j*.592))+Z*(.268*j-.748)
			_scute(at,n,Z-Y*.21,.184,.236,scale_tone.darkened(.037*j),dark)
			_scute(at-Y*.267+Z*.073,side,Z-Y*.37,.137,.2,hide.lightened(.05),dark)
	for j in 5:
		var at:=neck.lerp(chin,.175*j)-Z*(.563-.043*j)+Y*.066
		_scute(at,-Z-Y*.31,-Y,.274-.026*j,.157,Color("d69453") if not friend else Color("73b8bd"),dark)
	_part("head",chin,"trunk")
	var skull:=chin+Vector3(0,.122,-.262)
	_egg(skull,.461,.423,.556,brow,10)
	_form(skull,[[-.139,.282,.431,-.376],[-.016,.342,.557,-.418],[.104,.272,.421,-.406],[.197,.228,.151,-.293]],hide,9)
	_gem(skull+Y*.246-Z*.357,.134,.231,.093,Color("e55637"))
	_gem(skull+Y*.24-Z*.419,.073,.152,.073,GOLD)
	for d:int in [-1,1]:
		var side:=X*d
		var angle:=skull+side*.231+Y*.194+Z*.087
		var kink:=angle+side*.237+Y*.232+Z*.226
		_rod(angle,kink,.16,.099,horn)
		_rod(kink,kink+side*.131+Y*.221+Z*.349,.107,.002,LINEN)
		for j in 4:
			var section:=angle.lerp(kink,.18+.184*j)
			_rod(section,section+(kink-angle)*.069,.165-.013*j,.158-.013*j,Color("80554a"),8)
		for j in 4:
			var n:=side-Z*.33
			var at:=skull+side*(.4-.036*j)-Z*.134-Y*(.096*j-.051)
			_scute(at,n,side*.41+Z-Y*.34,.132,.269,scale_tone.darkened(j*.115),dark)
		for j in 3:
			var spot:=skull+side*.29+Y*(.139-j*.123)+Z*.044
			var out:=spot+side*(.401-j*.093)+Z*(.451+.031*j)+Y*(.124-.111*j)
			_rod(spot,out,.173,.005,dark,5)
		_rod(skull+side*.113+Y*.132-Z*.492,skull+side*.415+Y*.257-Z*.195,.079,.139,dark,5)
		_rod(skull+side*.198+Y*.067-Z*.494,skull+side*.411+Y*.172-Z*.211,.059,.067,GOLD,6)
		var gaze:=skull+side*.313+Y*.111-Z*.409
		if not little:
			_egg(gaze,.095,.073,.068,Color("ffc63b",.48),11)
			_egg(gaze+side*.028-Z*.04,.025,.071,.032,INK,9)
			_egg(gaze+side*.031-Z*.063+Y*.019,.017,.016,.018,LINEN,7)
			_rod(gaze-side*.093+Y*.021-Z*.075,gaze+side*.128+Y*.092+Z*.117,.026,.059,dark,7)
		_rod(skull+side*.071+Y*.079-Z*.802,skull+side*.21+Y*.033-Z*.665,.022,.031,scale_tone,7)
		for j in 5:
			var snout:=skull+side*(.306-.037*j)-Z*(.498+j*.088)
			_scute(snout,side-Z*.337,Z-Y*.258,.061,.084,scale_tone,hide)
		if little:
			var eye:=skull+side*.361+Vector3(0,.081,-.428)
			_egg(eye,.136,.147,.106,LINEN,9)
			_egg(eye-Z*.042+side*.057,.113,.132,.095,Color("20394c"),10)
			_egg(eye-Z*.129+side*.031+Y*.046,.036,.036,.028,LINEN,7)
		_egg(skull+side*.138+Y*.031-Z*.846,.056,.046,.069,dark,6)
		for i in 4:
			var fang:=skull+side*(.223+.019*sin(i))+Vector3(0,-.076,-.37-.124*i)
			_rod(fang,fang-Y*(.127+.097*(i%2)),.053,.002,horn,5)
	_part("jaw",skull-Y*.061-Z*.132,"head")
	_egg(skull-Y*.219-Z*.449,.312,.13,.433,hide)
	_egg(skull-Y*.157-Z*.431,.266,.078,.421,red)
	_egg(skull-Y*.12-Z*.411,.189,.071,.383,fire)
	for j in 7:
		var d:=(j-3)*.07
		var at:=skull+Vector3(d,-.287,-.77+d*d*2.52)
		_rod(at,at-Y*(.257-.526*absf(d))+Z*.118,.054,.001,scale_tone if j%2 else dark,5)
	for d:int in [-1,1]:
		for i in 3:
			var tooth:=skull+Vector3(.229*d,-.203,-.451-i*.13)
			_rod(tooth,tooth+Y*.113,.046,.004,BONE,5)
	for d:int in [-1,1]:
		var side:=X*d
		var shoulder:=Vector3(.461*d,1.655,-.155)
		var elbow:=Vector3(1.233*d,2.214,.146)
		var wrist:=Vector3(1.989*d,2.654,-.19)
		_part("wing"+str(d),shoulder,"trunk")
		_rod(shoulder,elbow,.152,.126,dark)
		_rod(elbow,wrist,.131,.086,brow)
		_rod(wrist,wrist+side*.146+Y*.241-Z*.221,.092,.005,horn)
		var ribs:=[Vector3(2.886*d,1.816,.343),Vector3(2.638*d,1.073,.966),Vector3(2.066*d,.857,1.215),Vector3(1.371*d,.924,1.404),Vector3(.546*d,1.348,.983),shoulder,elbow]
		for i in ribs.size():
			var tip:Vector3=ribs[i]
			if i<5:_rod(wrist,tip,.073,.012,hide,6)
			if i==0:continue
			var edge:Vector3=ribs[i-1]
			var membrane:Color=(Color("266094") if i%2 else Color("2faebe")) if friend else (Color("ab294c") if i%2 else Color("cd384f"))
			_wing_sail(wrist,tip,edge,membrane,dark,d)
			if i<4:
				_rod(tip,tip-Y*.146+side*.072+Z*.024,.036,.001,horn,5)
		for i in 5:
			var spur:=elbow.lerp(wrist,i*.188)
			_scute(spur+Y*.083,Y-Z*.41,side,.122,.149,scale_tone,dark)
			_rod(spur,spur+Y*(.251-.026*i)+side*.184,.082,.003,horn,5)
		for j in 2:
			var hip:=Vector3((.496+j*.021)*d,1.228,-.536+1.317*j)
			var elbow2:=hip+Vector3(.159*d,-.586,.249-.549*j)
			var leg:=Vector3(.681*d,.176,hip.z-.133+.176*j)
			var key:=("fore" if j==0 else "hind")+str(d)
			_part(key,hip)
			_rod(hip,elbow2,.278,.234,hide,8)
			_egg(hip,.319,.385,.39,brow)
			_rod(elbow2,leg,.195,.181,hide,7)
			_egg(elbow2,.221,.243,.243,dark)
			for k in 4:
				var spot:=hip.lerp(elbow2,.237*k)+side*.264
				_scute(spot,side-Z*.23,-Y+Z*.34,.184,.173,scale_tone.darkened(.058*k),dark)
			for k in 3:
				var spot:=elbow2.lerp(leg,.196+.274*k)-Z*.166
				_scute(spot,-Z,-Y,.157,.14,scale_tone,dark)
			_egg(leg-Z*.112,.262,.174,.342,brow)
			for k in 3:
				var toe:=leg+X*(k-1)*.142-Z*.24
				_rod(toe,toe-Z*(.259+.037*sin(k))-Y*.146,.078,.003,horn,5)
	_part("tail",Vector3(0,1.282,.934))
	var tail0:=Vector3(0,1.278,1.004)
	var tail1:=Vector3(.226,.788,1.871)
	var tail2:=Vector3(.628,.629,2.559)
	var tip:=Vector3(.764,.955,3.126)
	_rod(tail0,tail1,.436,.244,hide,9)
	_rod(tail1,tail2,.243,.15,brow,8)
	_rod(tail2,tip,.165,.073,hide)
	for i in 5:
		var p:=tail1.lerp(tail2,i*.25)
		_rod(p,p+Y*.396+Z*.159,.128-i*.013,0,dark,5)
	_rod(tip-Z*.141,tip+Z*.277+Y*.086,.218,.001,red,5)
	for d:int in [-1,1]:
		for i in 7:
			var at:=tail0.lerp(tail1,i*.149)+Y*.141+X*d*(.346-.03*i)
			_scute(at,X*d+Y*.26,Z-Y*.42,.116,.16,scale_tone,dark)
		_rod(tail2.lerp(tip,.687),tip+X*d*.302+Z*.189+Y*.151,.138,.005,red,5)

# Equipment silhouettes are attached to the limb that carries them. One mesh
# is generated per limb. Changing clothes does not allocate per-slot materials.
func _item(key:String)->int:
	if outfit_data.is_empty():return int(key in ["shoulder","shirt","gloves","belt","legs","boots","cloak"])
	return outfit_data.get(key,0)

func _kit(key:String)->Dictionary:
	return outfit_data.get("arsenal",{}).get(key,{})

func _dye(key:String,base:Color)->Color:
	var row:=_kit(key)
	if row:
		var dye=outfit_data.get("dyes",{}).get(key)
		# Identity.appearance supplies a fallback for the everyday shirt.
		# Only an explicit wardrobe dye overrides the chosen fabric.
		if key=="shirt" and row.get("surface","")=="primary" and dye in Identity.LINEN:dye=null
		if row.has("forge810"):return ForgeView.fabric(row,dye,key)
		return ArsenalModels.tone(row,dye,key)
	return outfit_data.get("dyes",{}).get(key,base)

func _tone(key:String)->Color:
	return _dye(key,DYE[_item(key)])

func _magic(key:String,default_tone:Color)->Color:
	var row:=_kit(key)
	if row.has("forge810"):return ForgeView.edging(row,outfit_data.get("glow",{}).get(key))
	if row:return ArsenalModels.trim(row,outfit_data.get("glow",{}).get(key))
	var col:Color=outfit_data.get("glow",{}).get(key,default_tone)
	if key in outfit_data.get("glow",{}):col.a=.04
	return col

func _trim(key:String)->Color:
	return _magic(key,TRIM[_item(key)])

func _flare(key:String,p:Vector3,w:float)->void:
	if not key in outfit_data.get("glow",{}):return
	var c:=_magic(key,SUN)
	for d:int in [-1,1]:
		var axis:=p+X*w*d
		_gem(axis,.013,.047,.015,c)
		_gem(axis,.031,.011,.014,c)

# Cross-sections are relative to the joint span. The textured cuffs remain on
# the same limb when the two-link leg solver bends a knee or mounts the horse.
func _sleeve(p:Vector3,q:Vector3,rings:Array,tone:Color,samples:int=14)->void:
	var axis:=(q-p).normalized()
	var lateral:=axis.cross(Z).normalized()
	var deep:=lateral.cross(axis)
	var pts:=PackedVector3Array()
	var colors:=PackedColorArray()
	for ring:Array in rings:
		for i in samples+1:
			var t:=TAU*i/samples
			var shape:float=ring[1]*(1.+.037*sin(5.*t+2.*ring[0]))
			var at:=p.lerp(q,ring[0])
			pts.append(at+shape*(cos(t)*lateral+sin(t)*deep))
			colors.append(tone.darkened(clampf(ring[2]+.03*sin(t*5.),0.,.74)))
	_sew(pts,colors,samples+1,Color.TRANSPARENT,true)

func _fingers(p:Vector3,side:Vector3,tone:Color,closed:bool)->void:
	if e1_role=="hero":
		E1.hand(self,p,side,tone,closed)
		return
	var width:=.048 if closed else .041
	var rings:Array=outfit_data.get("ring_models",[])
	var hand_index:=5 if side.x>0 else 0
	_egg(p+Y*.006,width,.068,.063,tone,10)
	for i in 4:
		var joint:=p+side*.018+Z*(.037-.0255*i)+Y*(.013-.018*i)
		var knuckle:=joint-Z*.018-Y*(.044-.002*i)-side*.016
		if not closed:knuckle-=Y*.01
		var tip:=knuckle-side*(.05 if closed else .032)+Y*(.017 if closed else -.014)
		var r:=.018-i*.001
		_rod(joint,knuckle,r,r,tone,7)
		_egg(knuckle,r,r,r,tone.lightened(.041),6)
		_rod(knuckle,tip,r,r*.75,tone.darkened(.082),7)
		_egg(tip,r*.75,r*.75,r*.75,tone,5)
		if rings.size()==10:
			ArsenalModels.finger(self,rings[hand_index+1+i],joint,knuckle,side,r)
	var base:=p+Y*.037-side*.031
	var thumb:=base-side*.021-Z*.044-Y*.019
	_rod(base,thumb,.024,.021,tone,8)
	_rod(thumb,thumb-Z*.02-Y*.041+side*.009,.022,.015,tone,7)
	if rings.size()==10:
		ArsenalModels.finger(self,rings[hand_index],base,thumb,-side+Y*.23,.024)

func _shoe(p:Vector3,side:Vector3,tone:Color,metal:Color)->void:
	var sole:=tone.darkened(.62)
	var edge:=tone.lightened(.22)
	# Heel, welt and last, with the toe rolling up just above the ground.
	_form(p,[[-.093,.079,.075,.016],[-.059,.083,.078,.016]],sole,12)
	_form(p,[[-.093,.094,.1,-.129],[-.071,.102,.116,-.127]],sole,14)
	_form(p,[[-.078,.102,.169,-.076],[-.046,.102,.167,-.076]],sole,16)
	_form(p,[[-.061,.103,.17,-.076],[-.053,.104,.17,-.076]],edge,16)
	_cloth_shell(p,[[-.046,.101,.165,-.077,.002,.22],[-.009,.095,.154,-.073,.002,.032],[.019,.089,.133,-.055,.002,.006],[.046,.083,.103,-.026,.001,.11],[.078,.077,.079,-.008,.001,.02]],tone.lightened(.072),8,20)
	_form(p,[[-.044,.092,.063,.029],[.014,.089,.068,.026],[.041,.083,.065,.022]],tone.darkened(.19),12)
	for i in 3:
		var knot:=p+Vector3(0,.036+i*.016,-.155+i*.026)
		var link:=Vector3(.042,0,0)
		var rise:=Vector3(0,.012,.02)
		for d:int in [-1,1]:
			_rod(knot+link*d,knot-link*d+rise,.004,.004,edge,5)
			_rod(knot+link*d-Y*.007,knot+link*d+Y*.006,.006,.007,metal,6)
	_rod(p+side*.077+Y*.038,p+side*.079+Y*.061,.012,.013,metal,6)

func _tunic(base:Color,skin:Color)->void:
	var edge:=_trim("shirt")
	var shirt:=base.lightened(.072)
	_cloth_shell(O,[[.711,.253,.194,0,.009,.07],[.759,.249,.193,0,.009,.006],[.834,.229,.173,0,.008,.148],[.873,.217,.165,0,.002,.243],[.942,.208,.159,0,.003,.218],[.971,.216,.159,0,.011,.061],[.993,.208,.149,0,.008,.131],[1.018,.216,.154,0,.01,.04],[1.06,.21,.156,0,.011,.08],[1.185,.248,.17,-.008,.007,.048],[1.269,.259,.182,-.006,.002,.026],[1.352,.288,.166,.004,.002,.16],[1.383,.239,.149,0,.002,.18],[1.423,.082,.084,0,.002,.2]],shirt)
	_cloth_shell(O,[[.704,.26,.201,0,.01,.02],[.719,.259,.201,0,.01,.18]],edge)
	_cloth_shell(O,[[.722,.258,.2,0,.01,.18],[.742,.258,.2,0,.009,.03]],base.darkened(.21))
	_cloth_shell(O,[[.744,.258,.2,0,.01,.008],[.748,.258,.2,0,.01,.09]],edge)
	# Narrow folds mark the waist even without an equipped utility belt.
	if _item("belt")==0:
		_form(O,[[.843,.233,.185],[.894,.227,.181],[.94,.221,.173]],base.darkened(.31),16)
		_form(O,[[.867,.234,.186],[.881,.235,.187]],shirt,16)
	var neck:=cs.size()
	_sleeve(Y*1.35,Y*1.605,[[0.,.09,.12],[.44,.072,.16],[.55,.069,.10],[.73,.068,.13],[1.,.07,.2]],skin,32)
	for i in range(neck,cs.size()):
		var h:=a[i].y+origin.y
		var occlusion:=.055+.235*smoothstep(1.47,1.54,h)+.07*smoothstep(1.49,1.455,h)
		cs[i]=cs[i].darkened(occlusion)
	if costume[5]==0:
		var opening:=Color("d8c8a9")
		_form(O,[[1.101,.028,.028,-.149],[1.272,.084,.044,-.15],[1.347,.117,.044,-.15]],opening,14)
		for d:int in [-1,1]:
			var edge_line:=PackedVector3Array([Vector3(.112*d,1.336,-.175),Vector3(.073*d,1.253,-.189),Vector3(.027*d,1.121,-.178),Vector3(.024*d,.963,-.173),Vector3(.024*d,.942,-.171)])
			_strop(edge_line,.016,base.darkened(.27))
			var prev:=edge_line[0]
			for v:Vector3 in edge_line:
				if prev!=v:_rod(prev-Z*.006,v-Z*.006,.003,.003,edge,5)
				prev=v
		for i in 3:
			var p:=Vector3(0,1.14+.047*i,-.192-i*.005)
			var dx:=X*(.037+.014*i)
			for d:int in [-1,1]:
				_rod(p+dx*d,p-dx*d+Y*.036,.0043,.0043,Color('6b402a'),6)
				_rod(p+dx*d+Z*.01,p+dx*d-Z*.005,.008,.009,edge,8)
		for i in 3:
			var stud:=Vector3(0,.977+.055*i,-.17)
			_rod(stud+Z*.03,stud-Z*.015,.014,.011,edge,9)

# Layered, wrapped scarf. The clasp is a practical metal pin on every mantle.
func _gorget(cloth:Color,edge:Color)->void:
	var sky:=cloth.lightened(.122)
	_cloth_shell(O,[[1.304,.293,.207,0,.001,.33],[1.325,.311,.221,0,.005,.03],[1.345,.305,.217,0,.003,.15],[1.367,.302,.219,0,.003,.03],[1.389,.283,.192,0,.001,.124],[1.413,.246,.174,0,.004,.051],[1.43,.178,.161,0,.002,.148],[1.461,.14,.132,0,.003,.027],[1.473,.094,.107,0,.001,.21]],sky,9,36)
	_form(O,[[1.309,.309,.218],[1.319,.311,.224]],edge,28)
	for i in 3:
		var prev:=Vector3.ZERO
		for j in 17:
			var t:=float(j)/16.
			var u:=-1.+2.*t
			var x:=u*(.204-.026*i)
			var y:=1.336+.03*i+.013*u+.012*u*u
			var z:=-(.222-i*.014)*sqrt(maxf(.01,1.-u*u*.6))+.052*pow(absf(u),4.)
			var p:=Vector3(x,y,z)
			if j>0:_rod(prev,p,.011,.011,sky.darkened(.08*i),6)
			prev=p
	# A twisted edge and brass fastening sit on top of the scarf.
	for i in 32:
		var u:=-.882+1.764*i/32.
		var v:=-.882+1.764*(i+1)/32.
		var p:=Vector3(.284*u,1.327+.004*sin(i*1.41),-.229*sqrt(1.-u*u*.817))
		var q:=Vector3(.284*v,1.327+.004*sin((i+1)*1.41),-.229*sqrt(1.-v*v*.817))
		_rod(p,q,.0033,.0033,edge.darkened(.11),4)
	var pin:=Vector3(-.092,1.352,-.226)
	_rod(pin,pin-Z*.013,.034,.033,edge,12)
	_rod(pin-Z*.013,pin-Z*.021,.024,.023,cloth.darkened(.4),10)
	_gem(pin-Z*.026,.013,.022,.013,edge)
	for d:int in [-1,1]:
		for j in 3:
			var root:=pin+X*(.023+j*.018)*d-Z*.013
			_rod(root,root+X*.028*d+Y*(.014+.008*j),.006,.001,edge,5)

func _pack_straps(mid:Vector3,half:float,leather:Color,trim:Color)->void:
	for d:int in [-1,1]:
		var shoulder:=Vector3(d*.18,1.427,.024)
		var chest:=Vector3(d*.164,1.293,-.181)
		if _item("cloak")>0:
			shoulder.y+=.004
			chest.z-=.007
		var armpit:=Vector3(d*.19,1.137,-.129)
		var armor_move:=.044 if costume[5]>0 else 0.
		chest.z-=armor_move
		armpit.z-=armor_move
		var back:=mid+X*.096*d+Y*.131
		var blade:=Vector3(d*.157,1.375,.198)
		var path:=PackedVector3Array([back,blade,Vector3(d*.176,1.406,.147),shoulder,Vector3(d*.18,1.408,-.138),Vector3(d*.17,1.361,-.201),chest,Vector3(d*.171,1.223,-.161-armor_move),armpit])
		_strop(path,.026,leather)
		_strop([armpit,Vector3(d*.233,1.086,-.072),Vector3(d*.237,1.042,.018),mid+X*d*half-Y*.135],.023,leather,Y)
		_buckle(chest-Y*.031-Z*.002,trim,.032,.029,-Z)
		for i in 3:
			var pin:=chest+Vector3(.008*d,-.075-.021*i,.018+i*.006)
			_rod(pin,pin-Z*.009,.004,.004,INK,6)
		var tail:=chest+Vector3(.017*d,-.117,.033)
		_strop([chest+Vector3(0,-.061,.006),tail],.018,leather)
		_rod(tail,tail-Z*.007,.008,.009,trim,6)

func _avatar()->void:
	tailored_rig=true
	var head:Vector3=Y*1.618
	var appearance:Dictionary=outfit_data.get("portrait",{})
	var folk:int=appearance.get("folk",0)
	var female:bool=appearance.get("sex",1 if costume[3]==1 else 0)==1
	var skin:Color=Identity.complexion(costume[1],folk)
	skin.a=.99
	var hair:Color=HAIR[costume[0]]
	var base:Color=_tone("shirt") if _item("shirt")!=1 else _dye("shirt",Color("273650"))
	var tabard:Color=_dye("cloak",CLOAKS[costume[2]] if _item("cloak")==1 else DYE[_item("cloak")])
	var cloth:Color=SCARVES[costume[2]] if _item("cloak")==1 else tabard.lightened(.186)
	var trim:Color=_trim("cloak") if _item("cloak")>0 else _trim("shirt")
	var armor:int=costume[5]
	_part("trunk",Y*.81)
	_tunic(base,skin)
	if armor>0:
		var plate:=_dye("armor",PLATE[armor])
		var hem:=_magic("armor",METAL[armor])
		for i in 3:
			var h:=.947+i*.117
			var w:=.236+i*.021
			var paint:=plate.darkened(i*.046)
			_cloth_shell(O,[[h,w,.203,0,.001,.17],[h+.024,w,.201,0,.001,.016],[h+.092,w-.009,.196,0,.001,.094],[h+.134,w-.012,.191,0,.001,.26]],paint,8,24)
			_form(O,[[h-.008,w+.006,.209],[h+.009,w+.009,.211],[h+.013,w+.004,.207]],hem,24)
			for d:int in [-1,1]:
				for offset:float in [.39,.87]:
					var radius:=Vector3(sin(offset)*d,0,-cos(offset))
					var rivet:=Vector3(radius.x*(w-.004),h+.037,radius.z*.202)
					_rod(rivet-radius*.01,rivet+radius*.008,.008,.007,hem,7)
		_cloth_shell(O,[[1.239,.293,.218,0,.001,.173],[1.257,.298,.222,0,.001,.009],[1.334,.285,.203,0,.001,.081],[1.386,.245,.178,0,.001,.1],[1.418,.149,.143,0,.001,.13]],plate,8,24)
		for d:int in [-1,1]:
			var rim:=PackedVector3Array([Vector3(.22*d,1.337,-.144),Vector3(.149*d,1.304,-.193),Vector3(.077*d,1.247,-.223),Vector3(.011*d,1.195,-.205)])
			for j in 3:
				_rod(rim[j],rim[j+1],.011,.012,hem,7)
			if armor==3 or armor==4:
				for j in 3:
					var v:=Vector3(d*(.17-j*.026),1.207-.066*j,-.162-j*.015)
					_gem(v,.025,.053,.024,hem)
		_rod(Vector3(0,1.005,-.201),Vector3(0,1.22,-.206),.006,.012,hem,7)
		_gem(Vector3(0,1.046,-.212),.035,.059,.022,hem)
		if _kit("armor"):ArsenalModels.cuirass(self,_kit("armor"),plate,hem)
	if _item("belt")>0:_hero_belt()
	if _item("pouch")>0:_hero_pouch()
	if _item("cloak")>0:
		_gorget(cloth,trim)
	else:
		_form(O,[[1.4,.161,.14],[1.445,.129,.143]],base.lightened(.17),10)
	if _item("necklace")>0:_hero_necklace()
	if _item("pack")>0:_hero_backpack()
	if _item("quiver")>0:_hero_quiver()
	_part("head",Y*1.428,"trunk")
	_face(head,Color("449aaf"),skin,hair,female)
	if _item("head")>0:
		_hero_head(head)
		if _kit("head"):ArsenalModels.headpiece(self,_kit("head"),head,_item("head"))
	if _item("cloak")>0:_cloak(true,tabard,cloth,trim)
	for d:int in [-1,1]:
		var side:=X*d
		var right:=d==1
		var a0:=side*.277+Y*1.305
		var elbow:=a0-Y*.307+side*.056
		var hand:=elbow-Y*.244-Z*.16
		_part("rarm" if right else "larm",a0,"trunk")

		_sleeve(a0,elbow,[[-.31,.025,.12],[-.255,.067,.08],[-.16,.093,.037],[-.024,.1,.036],[.242,.105,.126],[.32,.096,.209],[.37,.102,.11],[.54,.091,.188],[.68,.083,.181],[.739,.057,.301]],base.lightened(.048))
		_rod(a0.lerp(elbow,.589),a0.lerp(elbow,.719),.103,.104,base.darkened(.236),14)
		for t:float in [.609,.684]:
			_rod(a0.lerp(elbow,t),a0.lerp(elbow,t+.026),.106,.106,_trim("shirt"),14)
		_sleeve(a0,elbow,[[.57,.068,.223],[.729,.082,.176],[.932,.067,.026],[1.019,.065,.156],[1.15,.048,.215]],skin)
		_sleeve(elbow,hand,[[-.16,.036,.041],[-.027,.067,.062],[.151,.074,.033],[.37,.068,.024],[.71,.052,.041],[.929,.042,.034],[1.,.04,.082]],skin)
		if _item("shirt")>=2:
			_rod(elbow,hand.lerp(elbow,.23),.089,.069,base.lightened(.07))
			_rod(elbow,elbow+Y*.047,.096,.092,_trim("shirt"))
		var glove:=_item("gloves")
		var leather:=_tone("gloves") if glove>0 else skin
		if glove>0:
			_sleeve(elbow.lerp(hand,.357 if glove<=2 else .063),hand,[[0.,.094,.17],[.09,.103,.071],[.14,.093,.173],[.64,.077,.038],[.784,.071,.12],[.923,.07,.111],[1.,.049,.106]],leather)
			_rod(elbow.lerp(hand,.632),elbow.lerp(hand,.71),.087,.082,leather.darkened(.293),14)
			for j in (2 if glove>=3 else 1):
				var t:=.793-.606*j
				_rod(elbow.lerp(hand,t),elbow.lerp(hand,t+.053),.085+.023*j,.082+.021*j,_trim("gloves"),14)
			if glove>=4:_gem(elbow.lerp(hand,.411)+side*.087,.028,.064,.043,_trim("gloves"))
			if _kit("gloves"):
				var band:=elbow.lerp(hand,.47)
				var vambrace:=_kit("gloves")
				if vambrace.weight>=2:
					for j in int(vambrace.weight):
						var t:=.32+.118*j
						_rod(elbow.lerp(hand,t),elbow.lerp(hand,t+.112),.1-j*.005,.097-j*.005,leather.lightened(j*.08),10)
				ArsenalModels.crest(self,vambrace,band+side*.096,side,Z*d,.044)
		_fingers(hand,side,leather,(right or _item("offhand")>0) and not outfit_data.get("greeting",false))
		var shield:=_item("shoulder")
		if shield>0:
			var c:=_tone("shoulder")
			_cloth_shell(a0,[[-.146,.146,.147,0,.001,.076],[-.079,.148,.154,0,.001,.117],[.048,.125,.129,0,.001,.047],[.095,.071,.073,0,.001,.023],[.113,.003,.005,0,.001,.017]],c.darkened(.2),8,24)
			_form(a0,[[-.157,.151,.152],[-.137,.154,.157]],_trim("shoulder"),24)
			_rod(a0+side*.129-Y*.084,a0+side*.129-Y*.065,.023,.023,_trim("shoulder"))
			_pauldron(a0,side,[0,0,1,2,2,3,3,4][shield])
			if _kit("shoulder"):
				var pauldron:=_kit("shoulder")
				var radius:=.155 if pauldron.weight==1 else .185
				ArsenalModels.crest(self,pauldron,a0+side*radius-Y*.054,side,Z*d,.053)
		if not outfit_data.get("greeting",false):
			if right:_weapon(hand,costume[4])
			elif _item("offhand")>0:_hero_offhand(hand)
		_hero_legs(side,"r" if right else "l")

	if folk in [4,5]:_plume(folk,hair)

func _plume(folk:int,hair:Color)->void:
	var fox:=folk==4
	var tone:Color=Identity.fur(folk,outfit_data.portrait.aspect,hair)
	var start:=Vector3(0,.747,.129)
	_part("plume",start,"trunk")
	var b:=Vector3(-.129,.509,.554)
	var c:=Vector3(-.497,.258,.682) if fox else Vector3(-.657,.359,.82)
	var d:=Vector3(-.689,.803,.546) if fox else Vector3(-.503,1.05,.677)
	var axis:=Y
	var points:=PackedVector3Array()
	var colors:=PackedColorArray()
	for j:int in 33:
		var t:=j/32.
		var at:=start.bezier_interpolate(b,c,d,t)
		var tangent:=start.bezier_derivative(b,c,d,t).normalized()
		var lateral:=axis.cross(tangent).normalized()
		axis=tangent.cross(lateral)
		var radius:=.035+.092*sin(pow(t,1.15)*PI) if fox else .031-.009*t
		radius*=1.-.98*smoothstep(.84 if fox else .96,1.,t)
		for i:int in 17:
			var u:=i*TAU/16.
			var ridge:=sin(u*7.+t*9.)
			var tint:=tone.lerp(Color("f2dbc5") if outfit_data.portrait.aspect==0 else Color("ffffff"),smoothstep(.72,.76,t+.031*ridge)) if fox else tone.darkened(.29*smoothstep(-.1,.2,sin(t*11.*PI)))
			points.append(at+(axis*cos(u)+lateral*sin(u))*radius*(1.+.037*ridge))
			colors.append(tint.darkened(.12-.092*cos(u)-.027*ridge))
	_sew(points,colors,17,Color.TRANSPARENT,true)

func _hero_legs(side:Vector3,key:String)->void:
	var hip:=side*.114+Y*.783
	var knee:=side*.138+Y*.429-Z*.045
	var ankle:=side*.14+Y*.094
	var legs:=_item("legs")
	var fabric:=_tone("legs") if legs!=1 else _dye("legs",INK)
	var seam:=_trim("legs") if legs!=1 else _magic("legs",BROWN)
	_part(key+"leg",hip)
	_sleeve(hip,knee,[[-.14,.093,.236],[.023,.124,.018],[.269,.119,.052],[.483,.111,.069],[.612,.108,.13],[.749,.106,.086],[.794,.096,.233],[.885,.103,.102],[.965,.098,.076],[1.136,.068,.177]],fabric.lightened(.073))
	_rod(hip.lerp(knee,.527),hip.lerp(knee,.629),.118,.117,seam.darkened(.137),14)
	_rod(hip.lerp(knee,.533),hip.lerp(knee,.547),.12,.119,seam.lightened(.21),14)
	if legs==2:
		var q:=hip.lerp(knee,.39)+side*.105
		_square(q,.087,.148,.156,LEATHER)
		_square(q+Y*.042,.097,.058,.162,BROWN)
		_gem(q+side*.048,.02,.025,.02,seam)
	if legs in [3,5,6,7]:
		for i in 3:
			var at:=hip.lerp(knee,.231+i*.184)
			_rod(at,at-Y*.078,.133-.008*i,.132-.008*i,fabric.lightened(.021+.047*i),8)
			_rod(at-Y*.064,at-Y*.078,.137-.008*i,.136-.008*i,seam,8)
	if legs==4:
		for j in 3:
			_gem(hip.lerp(knee,.282+.19*j)-Z*.115,.033,.044,.017,seam)
	if legs>=2:_rod(hip+side*.122,knee+side*.095,.012,.008,seam,5)
	_part(key+"shin",knee,key+"leg")
	_sleeve(knee,ankle,[[-.157,.056,.183],[.012,.094,.16],[.09,.091,.041],[.174,.089,.11],[.235,.096,.041],[.327,.095,.082],[.521,.084,.116],[.59,.086,.051],[.637,.083,.219],[.777,.068,.067],[1.,.064,.061]],fabric.lightened(.071))
	var boot:=_item("boots")
	var length:=.242 if boot==0 else .474 if boot in [1,2,4] else .736
	var leather:=_tone("boots") if boot!=1 else _dye("boots",Color('603e33'))
	var hem:=_trim("boots")
	var cuff:=ankle.lerp(knee,length)
	_sleeve(ankle,cuff,[[0.,.079,.054],[.172,.081,.043],[.261,.084,.14],[.421,.081,.05],[.673,.094,.027],[.93,.098,.184],[1.,.093,.047]],leather)
	_rod(ankle.lerp(cuff,.72),cuff,.108,.107,leather.darkened(.21),16)
	_rod(ankle.lerp(cuff,.934),cuff,.109,.108,leather.lightened(.21),16)
	_rod(ankle.lerp(cuff,.687),ankle.lerp(cuff,.756),.101,.109,leather.lightened(.156),16)
	_rod(cuff+side*.102-Y*.023,cuff+side*.114-Y*.023,.011,.012,hem,8)
	if boot>=3:
		_gem(ankle.lerp(knee,.345)-Z*.094,.049,.079,.021,hem)
		_rod(ankle+Y*.044,ankle+Y*.072,.089,.092,hem)
	if legs>1:
		_egg(knee-Z*.069,.091,.092,.034,fabric.lightened(.117))
		_gem(knee-Z*.101,.033,.049,.014,seam)
		if _kit("legs"):
			ArsenalModels.crest(self,_kit("legs"),knee-Z*.11,-Z,-X,.049)
	if _kit("boots"):
		ArsenalModels.crest(self,_kit("boots"),cuff+side*.11-Y*.03,side,Z*side.x,.029)
	_part(key+"foot",ankle,key+"shin")
	_shoe(ankle,side,leather,hem)
	if boot in [3,5,6,7]:
		_egg(ankle-Z*.153,.089,.061,.092,leather.lightened(.182),7)
		_rod(ankle+Vector3(-.079,.043,-.114),ankle+Vector3(.079,.043,-.114),.016,.016,hem,6)
	if boot==5 or boot==7:
		_rod(ankle+side*.079,ankle+side*.099+Z*.102+Y*.088,.033,.004,hem)

func _hero_belt()->void:
	var key:="belt"
	var belt:=_item(key)
	var main:=_tone(key)
	var trim:=_trim(key)
	_form(O,[[.849,.248,.197],[.934,.239,.189]],main,10)
	_square(Vector3(0,.889,-.194),.136,.081,.026,trim)
	_square(Vector3(0,.889,-.21),.099,.044,.019,LEATHER)
	if belt>=3:
		_gem(Vector3(0,.889,-.224),.037,.048,.017,trim)
		for j in 6:
			var q:=Vector3(cos(j*TAU/6)*.244,.89,sin(j*TAU/6)*.199)
			_egg(q,.018,.021,.018,trim,6)
	if belt>=2:
		var p:=Vector3(-.232,.814,.073)
		_square(p,.131,.161,.141,main.darkened(.226))
		_square(p+Y*.037,.135,.071,.144,main.lightened(.05))
		_gem(p-X*.07,.014,.026,.026,trim)
		_gem(p+Z*.074,.026,.026,.014,trim)

func _hero_necklace()->void:
	var mode:=_item("necklace")
	var chain:=_trim("necklace")
	var gem:=_tone("necklace")
	var pendant:=Vector3(0,1.184,-.237)
	for d:int in [-1,1]:
		var q:=Vector3(.149*d,1.395,-.187)
		var mid:=Vector3(.087*d,1.252,-.226)
		_rod(q,mid,.011,.009,chain,5)
		_rod(mid,pendant,.009,.009,chain,5)
		if mode>=4:_gem(mid,.014,.021,.015,gem)
	if mode in [2,3]:
		_rod(pendant,pendant-Z*.027,.059,.059,chain,10)
		_rod(pendant-Z*.027,pendant-Z*.038,.047,.047,gem,10)
	else:
		_gem(pendant,.066,.094,.035,chain)
		_gem(pendant-Z*.017,.047,.072,.036,gem)
	if mode>=5:_gem(pendant-Z*.049,.017,.041,.016,chain)
	_flare("necklace",pendant,.069)

func _hero_head(p:Vector3)->void:
	var mode:=_item("head")
	var c:=_tone("head")
	var trim:=_trim("head")
	if mode==7:
		_form(p,[[.015,.224,.239],[.062,.224,.239]],trim,12)
		for j in 7:
			var v:=Vector3(sin((j-3)*.463),0,-cos((j-3)*.463))
			var base:=p+Y*.043+v*.211
			_rod(base,base+v*.072+Y*(.174+.071*cos(j*2.091)),.051,.004,c,5)
			_gem(base+v*.022,.031,.043,.031,trim)
		_gem(p-Z*.247+Y*.075,.051,.101,.026,c)
		_gem(p-Z*.266+Y*.066,.026,.058,.02,trim)
		return
	if mode==4:
		_form(p,[[.074,.391,.378],[.107,.4,.385],[.163,.226,.24],[.277,.162,.178,.043,-.027],[.447,.101,.109,.082,-.113],[.501,.061,.049,.102,-.196],[.429,.001,.004,.119,-.322]],c,12)
		_form(p,[[.081,.406,.391],[.091,.408,.394]],trim,12)
		_form(p,[[.15,.269,.268],[.208,.214,.218,.019,-.017]],c.lightened(.24),12)
		_gem(p+Y*.174-Z*.238,.052,.066,.029,trim)
		_rod(p+Vector3(-.317,.425,.122),p+Vector3(-.317,.348,.122),.006,.006,trim)
		_gem(p+Vector3(-.317,.326,.122),.03,.047,.032,trim)
		return
	if mode==1:
		_cloth_shell(p,[[.024,.173,.189,0,.001,.02],[.061,.177,.193,0,.003,.121],[.094,.181,.177,.008,.003,.049],[.145,.162,.148,.012,.005,.021],[.19,.114,.113,.013,.004,.012],[.209,.067,.071,.015,.003,.021],[.213,.004,.004,.017,.001,.171]],c,8,36)
		_form(p,[[.013,.177,.191],[.021,.18,.194],[.058,.18,.196],[.065,.176,.193]],c.darkened(.37),28)
		_form(p,[[.018,.182,.197],[.024,.182,.197]],c.lightened(.212),28)
		_form(p,[[.052,.182,.198],[.058,.182,.198]],c.lightened(.116),28)
		for j in 28:
			var u:float=TAU*j/28.
			var stud:=p+Vector3(.182*sin(u),.037,.196*cos(u))
			_rod(stud,stud+Vector3(sin(u),0,cos(u))*.004,.004,.005,trim,5)
		_gem(p+Vector3(.134,.049,-.139),.019,.025,.022,trim)
		return
	if mode==2:
		# The irregular opening frames the face. The lining continues down
		# the sides and over the shoulder, instead of a solid cylinder.
		var pts:=PackedVector3Array()
		var tint:=PackedColorArray()
		for j in 17:
			var v:=j/16.
			var opening:=1.-smoothstep(.42,.657,v)
			for i in 41:
				var t:=(20.-i)*PI/20.
				var u:=t*(1.-opening*.271)
				var fold:=.008*sin(u*9.+v*3.1)
				var radius:=sqrt(maxf(.00004,1.-pow(v,5.)))
				var depth:=.212+.021*sin(PI*v)+fold
				var x:=sin(u)*(.199+.014*cos(u*3.))*radius
				var z:float=cos(u)*depth*radius+.024*v*v
				var y:=lerpf(-.27,.236,v)+.016*cos(u*2.)*opening
				z-=.025*opening*smoothstep(1.72,2.52,absf(u))
				pts.append(p+Vector3(x,y,z))
				tint.append(c.lightened(.052).darkened(.13-.058*sin(t*9.+v*3.1)))
		_sew(pts,tint,41,c.darkened(.56))
		for j in 11:
			for i in [0,40]:
				var k:int=j*41+i
				_rod(pts[k],pts[k+41],.006,.006,trim,5)
		for j in 40:
			_rod(pts[j],pts[j+1],.008,.008,c.darkened(.27),5)
		return
	if mode==3:
		_cloth_shell(p,[[.019,.185,.217,0,.001,.12],[.054,.191,.212,0,.001,.11],[.118,.169,.175,.012,.001,.07],[.181,.123,.123,.019,.001,.028],[.217,.062,.072,.013,.001,.024],[.228,.008,.008,.009,.001,.014]],c,8,32)
		_form(p,[[.009,.193,.221],[.014,.197,.224],[.046,.197,.223],[.053,.191,.22]],trim,28)
		_form(p,[[.019,.199,.225],[.038,.199,.225]],c.darkened(.266),28)
		for j in 20:
			var u:float=TAU*j/20.
			var v:=Vector3(sin(u),0,cos(u))
			var stud:=p+Vector3(.198*v.x,.029,.225*v.z)
			_rod(stud,stud+v*.008,.009,.008,trim,6)
		for d:int in [-1,1]:
			var q:=p+X*(.176*d)+Z*.013
			_form(q,[[-.168,.021,.051,-.079,-.04*d],[-.139,.027,.077,-.048,-.022*d],[.031,.02,.114,.005]],c,16)
			_rod(q-Z*.099,q+Vector3(-.045*d,-.16,-.122),.006,.008,trim,6)
			_rod(q-Z*.063,q+X*.028*d-Z*.063,.016,.016,trim,8)
		_form(p,[[-.105,.014,.014,-.212],[.012,.03,.021,-.207],[.051,.039,.028,-.197]],c,10)
		_rod(p+Y*.037-Z*.232,p-Y*.099-Z*.224,.006,.003,trim,5)
		_rod(p+Y*.212,p+Y*.264,.036,.006,trim,12)
		return
	_form(p,[[-.099,.2,.151,.062],[.073,.219,.209,.029],[.158,.187,.178,.017],[.244,.085,.084,.029]],c.darkened(.16),18)
	_form(p,[[.024,.228,.255],[.128,.213,.231],[.211,.154,.181,.027],[.253,.077,.092,.049]],c,18)
	_form(p,[[.015,.235,.259],[.048,.233,.259]],trim,18)
	if mode in [5,6]:
		_form(p,[[-.203,.107,.116,-.059],[-.115,.192,.204,-.061],[-.071,.2,.217,-.058]],c,9)
		_form(p,[[-.073,.209,.21,-.062],[.016,.211,.211,-.049]],INK,10)
		_gem(p-Z*.25+Y*.066,.057,.151,.034,trim)
		for d:int in [-1,1]:
			var eye:=p+Vector3(.016*d,-.048,-.269)
			_rod(eye,p+Vector3(.13*d,-.009,-.224),.014,.016,Color(trim,.23))
			for j in 3:
				var pos:=p+Vector3((.022+j*.026)*d,-.107,-.243+j*.006)
				_rod(pos,pos-Y*.044+Z*.031,.006,.008,INK,4)
	for d:int in [-1,1]:
		var side:=X*d
		_rod(p+side*.162+Y*.036,p+side*.169-Y*.148-Z*.127,.073,.043,c)
		if mode==5:
			var horn:=p+side*.181+Y*.12
			var joint:=horn+side*.142+Y*.166+Z*.085
			_rod(horn,joint,.079,.049,trim,7)
			_rod(joint,joint+side*.048+Y*.188-Z*.021,.051,.001,LINEN,7)
			for j in 3:
				var base:=p+side*.19+Z*.042-Y*j*.038
				_rod(base,base+side*(.157-j*.022)+Z*.144-Y*j*.092,.068,.001,c,5)
		if mode==6:
			for j in 3:
				var base:=p+side*.196+Y*.082-Y*.035*j
				_rod(base,base+side*(.137+.031*j)+Z*(.189+j*.021)+Y*(.189-.067*j),.051,.006,trim if j==1 else c,5)
	if mode==6:
		for i in 5:
			var at:=p+Y*.22+Z*(.054+i*.036)
			_rod(at,at+Y*(.178-.039*i)+Z*.201,.086,.005,trim,7)
		_medallion(p+Y*.101-Z*.214,-Z,X,trim,.044)

# A small enamel rose on the shield, the helmet and the house pack.
func _medallion(p:Vector3,face:Vector3,right:Vector3,tone:Color,r:float)->void:
	var up:=face.cross(right)
	for i in 7:
		var theta:=i*TAU/7.
		var dir:=right*sin(theta)+up*cos(theta)
		_rod(p+dir*r*.12,p+dir*r*.823,r*.27,r*.33,tone if i%2 else tone.lightened(.16),5)
	_rod(p,p+face*r*.61,r*.59,r*.42,tone.darkened(.44),7)
	_rod(p+face*r*.6,p+face*r*.81,r*.22,r*.12,tone,6)

func _hero_offhand(hand:Vector3)->void:
	var c:=_tone("offhand")
	var edge:=_trim("offhand")
	var sel:=_item("offhand")
	if sel in [1,3,6]:
		var radius:=.217 if sel==1 else .284
		var p:=hand+Y*.114-Z*.121-X*.049
		var normal:=Vector3(-.69,0,-.724).normalized()
		var right:=Vector3(-normal.z,0,normal.x)
		_rod(hand-Y*.099,hand+Y*.083,.029,.03,LEATHER)
		if sel==1:
			_rod(p-normal*.031,p+normal*.046,radius,radius,edge,12)
			_rod(p+normal*.036,p+normal*.059,radius*.912,radius*.903,c,12)
			_rod(p+normal*.053,p+normal*.121,.092,.057,edge,8)
			for i in 8:
				var stud:=p+normal*.059+(right*sin(i*PI*.25)+Y*cos(i*PI*.25))*radius*.76
				_egg(stud,.015,.015,.015,edge,5)
		else:
			var shape:=[Vector2(0,1.52),Vector2(.94,1.064),Vector2(.95,.12),Vector2(.79,-.56),Vector2(0,-1.49),Vector2(-.79,-.56),Vector2(-.95,.12),Vector2(-.94,1.064)]
			for j in 8:
				var x1:Vector2=shape[j-1]*radius
				var x2:Vector2=shape[j]*radius
				var a1:=p+right*x1.x+Y*x1.y
				var a2:=p+right*x2.x+Y*x2.y
				var raised:=p+normal*.103
				_tri(raised,a2,a1,c if j<=4 else c.darkened(.16))
				_tri(raised,a1,a2,c if j<=4 else c.darkened(.16))
				_rod(a1,a2,.021,.021,edge,5)
				_egg(a1,.032,.031,.031,edge,6)
				_rod(raised.lerp(a1,.84)+normal*.01,raised.lerp(a2,.84)+normal*.01,.01,.01,edge,5)
			if sel==6:_medallion(p+normal*.11,normal,right,edge,.158)
			elif not _kit("offhand"):
				_rod(p+normal*.087-Y*.141,p+normal*.09+Y*.188,.039,.043,edge,4)
				_rod(p+normal*.105-right*.101+Y*.066,p+normal*.105+right*.105+Y*.066,.037,.037,edge,4)
		if _kit("offhand"):ArsenalModels.shield(self,_kit("offhand"),p,normal,right,sel==1)
		_flare("offhand",p+normal*.128,.098)
	elif sel==2 or sel==5:
		var axis:=Vector3(-.54,-.411,-.76).normalized()
		_rod(hand-axis*.13,hand+axis*.128,.026,.031,c)
		_rod(hand+axis*.103+Y*.104,hand+axis*.109-Y*.111,.024,.021,edge)
		var count:=1 if sel==2 else 3
		for j in count:
			var start:=hand+axis*.105+Y*(j-(count-1)*.5)*.064
			var turn:=start+axis*.303
			_rod(start,turn,.049,.043,SILVER if sel==2 else c,5)
			_rod(turn,turn+axis*.181-Z*.091,.041,.002,edge,5)
	elif sel==4:
		var p:=hand-Z*.111
		_square(p,.225,.286,.076,LINEN)
		for d:int in [-1,1]:
			_square(p+d*Z*.043,.248,.307,.022,c)
			_gem(p+d*Z*.052,.053,.085,.027,edge)
		_rod(p+X*.114-Y*.155,p+X*.114+Y*.155,.054,.054,c,6)
		for i in 3:
			var ledge:=p+X*.114+Y*(.084*(i-1))
			_rod(ledge,ledge+Y*.017,.059,.059,edge,6)
	else:
		var q:=hand+Y*.311-Z*.059
		_rod(hand-Y*.156,hand+Y*.191,.029,.036,c)
		for d:int in [-1,1]:
			_rod(q-Y*.173,q+X*.109*d,.019,.016,edge)
			_rod(q+X*.109*d,q+X*.096*d+Y*.107,.017,.007,edge)
		_gem(q,.079,.161,.081,Color(c,.22))
		_gem(q-Z*.057,.039,.096,.041,edge)

func _hero_pouch()->void:
	var tier:=_item("pouch")
	var p:=Vector3(.228,.783,-.123)
	var c:=_dye("pouch",[INK,Color("4779bd"),Color("38705b"),Color("6e55b3"),Color("305970"),Color("321c61"),Color("222541")][tier])
	var trim:=_trim("pouch")
	var h:=.066+tier*.005
	_rod(p+Y*.139-X*.037,p+Y*.06,.023,.023,LEATHER)
	_form(p,[[-.072,h*.47,h*.43],[-.031,h,h],[.041,h*.78,h*.78],[.086,h*.47,h*.47],[.118,h*.79,h*.76]],c,9)
	_rod(p+Y*.073,p+Y*.089,h*.64,h*.64,trim,9)
	_gem(p-Z*h,.037,.05,.021,trim)
	_gem(p-Z*(h+.021),.024,.034,.014,Color(LINEN,.3))
	if tier>=3:
		for j in 3:
			var tassel:=p+Vector3((j-1)*.036,-.052,0)
			_rod(tassel,tassel-Y*(.06+j*.017),.009,.014,trim,5)
	_flare("pouch",p-Z*h,.042)

func _hero_quiver()->void:
	var v:=_item("quiver")
	var c:=_tone("quiver")
	var trim:=_trim("quiver")
	var pack:=_item("pack")
	var base:=Vector3(.036,.743,.386)
	var top:=Vector3(.335,1.465,.311)
	if pack>0:
		base=Vector3(.278,.835,.465)
		top=Vector3(.383,1.424,.439)
	var along:=(top-base).normalized()
	_rod(base,top,.078,.107,c,9)
	for t in [.026,.098,.742,.948]:
		var p:=base.lerp(top,t)
		var r:float=.089+t*.028
		_rod(p,p+along*.024,r,r,trim,9)
	_rod(top,top+along*.015,.098,.099,INK,9)
	var count:=3+int(v/2)
	for j in count:
		var u:=float(j)/count*TAU
		var dist:=Vector3(.059*sin(u),0,.064*cos(u))
		var p:=top+dist
		var tip:=p+along*(.256+.037*sin(3.47*j))+dist*.572
		_rod(p,tip,.01,.011,LINEN,5)
		_rod(p.lerp(tip,.586),tip,.019,.025,trim if j%2==0 else c.lightened(.21),4)
		_rod(tip,tip+along*.018,.01,.01,LEATHER,5)

# Rounded leather panels. A superellipse leaves a broad, flat face for the
# straps but keeps soft, light-catching corners on each pouch and cover.
func _satchel(p:Vector3,w:float,h:float,depth:float,tone:Color)->void:
	var pts:=PackedVector3Array()
	var colors:=PackedColorArray()
	for band:Array in [[-1.,.04,.46],[-.985,.76,.35],[-.913,.921,.211],[-.71,.989,.132],[-.37,1.,.06],[.24,.995,.04],[.71,.984,.113],[.92,.91,.09],[.991,.721,.04],[1.,.04,.066]]:
		for i in 25:
			var t:=TAU*i/24.
			var dx:=pow(absf(cos(t)),.496)*signf(cos(t))
			var dz:=pow(absf(sin(t)),.496)*signf(sin(t))
			pts.append(p+Vector3(w*band[1]*dx,h*band[0],depth*band[1]*dz))
			colors.append(tone.darkened(band[2]+.025*sin(t*9.)))
	_sew(pts,colors,25,Color.TRANSPARENT,true)

func _leather_pack(model:int,p:Vector3,w:float,h:float,z:float,skin:Color,leather:Color,trim:Color)->void:
	var outside:=p+Z*z
	var edge:=skin.lightened(.39)
	_satchel(p,w,h,z,skin)
	_satchel(p-Y*h*.862,w*1.034,h*.154,z*1.024,leather)
	_satchel(p+Y*h*.522,w*1.046,h*.537,z*1.116,skin.lightened(.068))
	_satchel(p+Y*h*.132,w*1.055,h*.061,z*1.124,leather)
	_satchel(outside-Y*h*.406,w*.944,h*.347,.066,skin)
	_satchel(outside-Y*h*.211,w*.961,h*.153,.07,skin.lightened(.121))
	for d:int in [-1,1]:
		var x:=X*d*w*.576
		var fasten:=outside+x
		_strop([fasten+Y*h*.943-Z*.022,fasten+Y*h*.735+Z*.019,fasten+Y*h*.113+Z*.02,fasten-Y*h*.134+Z*.069,fasten-Y*h*.509+Z*.069,fasten-Y*h*.742+Z*.021,fasten-Y*h*.917-Z*.013],.02,leather)
		_strop([fasten-Y*h*.279+Z*.074,fasten-Y*h*.56+Z*.079],.016,leather)
		_buckle(fasten-Y*h*.232+Z*.079,trim,.026,.026)
		_rod(fasten-Y*h*.513+Z*.077,fasten-Y*h*.513+Z*.086,.008,.008,trim,8)
		_rod(fasten+Y*h*.662+Z*.017,fasten+Y*h*.662+Z*.025,.009,.009,trim,8)
		for j in 9:
			var stitch:=fasten+X*.028*d+Z*.011+Y*(.246+j*.059)*h
			_rod(stitch,stitch+Y*.007,.0019,.0019,edge,4)
		if model>=3:
			var pouch:=p+X*d*w-Y*.098+Z*.015
			_satchel(pouch,.064,h*.37,.098,skin.lightened(.086))
			_satchel(pouch+Y*(h*.221),.067,h*.167,.101,leather)
			_rod(pouch+Y*.047+Z*.092,pouch+Y*.047+Z*.107,.014,.014,trim,8)
	# Top handle peeks out just above the flap on a plain leather rucksack.
	if model==2:
		var handle:=p+Y*h*.944-Z*.016
		for d:int in [-1,1]:
			_rod(handle+X*.08*d,handle+Y*.05+X*.064*d,.017,.012,leather,8)
		_rod(handle+Y*.05-X*.064,handle+Y*.05+X*.064,.013,.013,leather,8)

func _hero_backpack()->void:
	var model:=_item("pack")
	var skin:=_dye("pack",[INK,Color("aa865e"),Color("914523"),Color("527145"),Color("3f6576"),Color("473451"),Color("8a2e33"),Color("1e2133")][model])
	var leather:=Color("48291d") if model==2 else LEATHER if model<6 else Color("160f23")
	var trim:=_magic("pack",Color("d89b55") if model<4 else SILVER if model==4 else GOLD)
	var jewel:=Color("dd2950") if model==7 else Color("57cfc3") if model==4 else trim
	var half:=.126+minf(model,5.)*.019
	var high:=.17+minf(model,5.)*.026
	var deep:=.098+minf(model,5.)*.013
	var mid:=Vector3(0,1.129,.205+deep)
	var face:=mid+Z*deep
	_pack_straps(mid,half,Color("633929") if model<3 else leather,trim)
	if model==1:
		_linen_pack(mid,skin,trim)
		return
	_leather_pack(model,mid,half,high,deep,skin,leather,trim)
	var buckle:=face+Y*(high*.523)+Z*(deep*.136)
	if model>=3:
		var roll:=mid+Y*high+Z*.066
		var rug:=Color("c9a860") if model<5 else Color("499bbc") if model==5 else Color("332638") if model==6 else Color("871f46")
		_rod(roll-X*half*1.261,roll+X*half*1.261,.07,.07,rug,9)
		for d:int in [-1,1]:
			_rod(roll+X*half*.624*d,roll+X*half*.765*d,.076,.076,leather,10)
			_rod(roll+X*half*1.24*d,roll+X*half*1.262*d,.051,.041,rug.darkened(.257),9)
			_rod(roll+X*half*1.25*d,roll+X*half*1.271*d,.028,.026,rug,8)
	if model in [4,5]:
		var lamp:=face-X*(half+.024)
		_rod(lamp+Y*.09,lamp+Y*.144,.017,.017,trim)
		_rod(lamp,lamp+Y*.083,.039,.037,Color("ffc569",.08),6)
		_rod(lamp+Y*.077,lamp+Y*.107,.055,.022,trim,6)
		_rod(lamp,lamp-Y*.029,.051,.026,trim,6)
	if model==6:
		for j in 5:
			var sc:=buckle+X*(j-2)*.063+Y*(.026*(j%2))
			_gem(sc,.042,.071,.02,skin.lightened(.097 if j%2 else .173))
			_gem(sc-Z*.012,.044,.079,.02,trim)
	if model==7:
		_medallion(buckle,Z,X,jewel,.089)
		for d:int in [-1,1]:
			_rod(buckle+X*.082*d,buckle+X*.148*d+Y*.053,.009,.012,trim,6)
			_rod(buckle+X*.145*d,buckle+X*.176*d-Y*.051,.023,.003,jewel,5)
	else:
		_gem(buckle,.043,.06,.023,trim)
		_gem(buckle+Z*.018,.026,.041,.015,jewel)
	_flare("pack",buckle+Z*.052,.126)

# A saddle at y=1.42. Keep the rider's root 0.53 m above the steed root.
func _ride(hit:float,breath:float)->void:
	var gait:=step*1.812
	body.position.y=.124+.783*(1.-body.scale.y)+pace*.035*sin(gait-.78)-.021*hit
	rig.trunk.rotation.x=-.042-.112*pace+.016*breath
	rig.trunk.rotation.y=.041*breath+.17*hit
	rig.rarm.rotation.x+=.246
	rig.larm.rotation.x=.462+.041*breath
	for d:int in [-1,1]:
		var k:="r" if d==1 else "l"
		var side:=float(d)
		var upper:=Basis(Z,side*.742)*Basis(X,.624)
		var calf:=Basis(Z,side*.238)*Basis(X,-.202)
		rig[k+"leg"].basis=upper
		rig[k+"shin"].basis=upper.inverse()*calf
		rig[k+"foot"].basis=calf.inverse()*Basis(Y,-.143*side)
	if rig.has("cape"):
		if _item("pack")>0 or _item("quiver")>0:
			rig.cape.scale.y=.57
			rig.cape.rotation.x=-.157-.035*pace-.036*breath
		else:
			rig.cape.rotation.x=-.83-.072*pace-.046*breath

func _horse()->void:
	var coat:=Color("82402b")
	var blaze:=Color("f7ead0")
	var mane:=Color("281a24")
	var sock:=Color("d4b992")
	var shade:=Color("56232a")
	var saddlecloth:=Color("1c464c")
	_part("trunk",Y*1.07)
	_egg(Vector3(0,1.067,0),.359,.338,.781,coat,12)
	_egg(Vector3(0,1.073,.509),.364,.363,.399,coat,11)
	_egg(Vector3(0,1.044,-.497),.322,.368,.368,coat,10)
	_form(O,[[.942,.291,.318,-.466],[1.281,.281,.299,-.531],[1.51,.231,.269,-.613],[1.726,.151,.208,-.787],[1.814,.143,.174,-.881]],coat,11)
	for j in 10:
		var t:=j*.103
		var root:=Vector3(0,1.328+t*.527,-.402-t*.395)
		_rod(root,root+Vector3(.028*sin(j),.073,-.015),.084,.055,mane,7)
		_rod(root+Y*.05,root+Vector3(-.25+t*.071,-.182,.079),.094,.008,mane if j%2 else mane.lightened(.047),6)
	for s:int in [-1,1]:
		var side:=X*s
		var pad:=Vector3(.32*s,1.275,0)
		for i in 10:
			var t:=i*.101
			var root:=Vector3(0,1.333+t*.527,-.402-t*.395)
			var tip:=root+Vector3((.278-.087*t)*s,-.195+.064*cos(i*1.9),.121+.042*sin(i))
			_ruff(root+Y*.068,tip,side+Y,.072,mane.lightened(.026+.024*sin(i*1.72)))
		var edge:=pad+side*.052
		for d:int in [-1,1]:
			_rod(edge+Y*.171+Z*d*.288,edge-Y*.149+Z*d*.288,.009,.009,GOLD,5)
			_rod(edge+Y*.17+Z*d*.289,edge+Y*.17,.01,.01,GOLD,5)
			for j in 3:
				var lozenge:=edge+Z*d*.176+Y*(.085-j*.07)
				_gem(lozenge,.007,.032,.049,Color("eac884"))
				_gem(lozenge+side*.006,.006,.023,.032,saddlecloth)
		for j in 11:
			var ruche:=edge-Y*.161+Z*(.26-j*.052)
			_ruff(ruche,ruche-Y*(.074+.014*cos(j))+Z*.018,side,.026,saddlecloth.lightened(.107))
		_square(pad,.089,.352,.608,saddlecloth)
		_square(pad-Y*.15,.097,.022,.616,GOLD)
		_gem(pad+side*.051-Y*.067,.016,.072,.062,GOLD)
		_gem(pad+side*.06-Y*.067,.014,.049,.043,saddlecloth)
		_rod(pad+Y*.075,pad-Y*.363,.043,.039,LEATHER,4)
		_rod(pad-Y*.309,pad-Y*.342,.051,.056,GOLD,4)
		_rod(side*.331+Y*1.292-Z*.157,side*.333+Y*.87-Z*.161,.047,.046,LEATHER,4)
		_rod(side*.333+Y*.87-Z*.161,Y*.741-Z*.157,.041,.039,LEATHER,4)
		var stirrup:=Vector3(.41*s,.892,-.188)
		for j:int in [-1,1]:
			var q:=stirrup+Z*j*.075-Y*.089
			_rod(stirrup,q,.011,.014,GOLD)
			_rod(q,stirrup-Y*.089,.014,.015,GOLD)
	_egg(Y*1.343,.329,.096,.292,LEATHER,9)
	_rod(X*.269+Y*1.399+Z*.221,-X*.269+Y*1.399+Z*.221,.065,.066,BROWN,8)
	_rod(X*.141+Y*1.409-Z*.179,-X*.141+Y*1.409-Z*.179,.061,.061,BROWN,8)
	_rod(Y*1.4-Z*.194,Y*1.505-Z*.217,.038,.053,LEATHER)
	_gem(Y*1.502-Z*.217,.043,.035,.041,GOLD)
	_part("head",Vector3(0,1.729,-.777),"trunk")
	var skull:=Vector3(0,1.755,-.955)
	var snout:=Vector3(0,1.378,-1.333)
	for j in 12:
		var brow:=skull+Y*.17+X*(j-5.5)*.021
		_ruff(brow,brow+X*.063-Z*.205-Y*(.103+.042*sin(j*1.2)),-Z,.029,mane.lightened(.05+.03*cos(j)))
	var bridge:=skull.lerp(snout,.7)
	_egg(skull,.174,.213,.222,coat,10)
	_egg(skull-Y*.086+Z*.008,.164,.203,.224,coat.lightened(.027),9)
	_rod(skull,snout,.19,.097,coat,10)
	_egg(snout,.134,.116,.153,mane,9)
	_egg(snout+Vector3(0,-.071,.048),.12,.069,.132,shade,8)
	_rod(skull-Y*.146,snout-Y*.086+Z*.082,.118,.084,shade,9)
	_rod(skull+Y*.069-Z*.188,bridge+Y*.084-Z*.097,.038,.022,blaze,6)
	_rod(bridge,bridge+Vector3(0,-.04,-.035),.141,.135,LEATHER,9)
	_rod(bridge,bridge+Vector3(0,-.017,-.011),.144,.143,GOLD,9)
	for d:int in [-1,1]:
		var side:=X*d
		var ear:=skull+side*.108+Y*.114+Z*.031
		_rod(ear,ear+side*.057+Y*.211+Z*.018,.082,.011,shade,7)
		_rod(ear-Z*.064,ear+side*.051+Y*.16-Z*.014,.041,.008,Color("d6835a"),6)
		var brow:=skull+side*.152-Z*.126
		_egg(brow,.044,.042,.054,INK,9)
		_egg(brow+side*.017-Z*.022,.035,.037,.043,Color("6c3620"),9)
		_egg(brow+side*.021-Z*.031,.035,.032,.039,Color("141223"),9)
		_egg(brow+Y*.012-Z*.057+side*.042,.011,.011,.012,blaze,7)
		_rod(brow+Y*.024+Z*.025,brow+Y*.031-Z*.052+side*.029,.01,.009,mane,6)
		_gem(brow+Z*.078+side*.021,.014,.036,.035,GOLD)
		_rod(brow+Y*.052+Z*.026,brow+Y*.034-Z*.039,.019,.011,shade)
		_egg(snout+side*.084+Y*.041-Z*.093,.038,.034,.037,INK,7)
		var noseband:=bridge+side*.131
		var jaw:=snout+side*.111-Z*.004
		_rod(ear+side*.021,brow+Y*.08+Z*.005,.024,.021,LEATHER)
		_rod(ear+side*.042,brow+Z*.082,.023,.023,LEATHER)
		_rod(brow+Z*.081,noseband,.022,.021,LEATHER)
		_rod(noseband,jaw,.021,.022,LEATHER)
		_egg(noseband,.029,.03,.029,GOLD)
		for i in 9:
			var u:=i*TAU/9
			var v:=(i+1)*TAU/9
			_rod(jaw+.052*(Y*cos(u)+Z*sin(u)),jaw+.052*(Y*cos(v)+Z*sin(v)),.009,.009,GOLD,5)
		var arc:=Vector3(d*.299,1.253,-.824)
		_rod(jaw,arc,.012,.014,LEATHER)
		_rod(arc,Vector3(d*.232,1.415,-.239),.014,.016,LEATHER)
	for i in 5:
		var fringe:=skull+Y*.182+X*(i-2)*.036
		_rod(fringe,fringe-Y*(.128+.076*sin(i))+X*.061-Z*.196,.049,.001,mane,6)
	_part("tail",Vector3(0,1.249,.778),"trunk")
	for j in 12:
		var root:=Vector3(cos(j*1.43)*.109,1.103,.993+sin(j*1.43)*.069)
		var tip:=root+Z*.205-Y*(.57+.134*cos(j*2.1))+X*.068*cos(j*1.43)
		_ruff(root,tip,Vector3(cos(j*1.43),0,sin(j*1.43)),.044,mane.lightened(.032+.028*cos(j)))
	for i in 8:
		var u:=i*TAU/8
		var root:=Vector3(cos(u)*.046,1.259+.078*sin(u),.805)
		var mid:=root-Y*.277+Z*.217
		var tip:=mid-Y*(.48+.172*sin(i*.671))+X*(.096*cos(u))+Z*.129
		_rod(root,mid,.037,.062,mane,6)
		_rod(mid,tip,.062,.015,mane.lightened(.044*(i%3)),6)
	for i in 4:
		var front:=i<2
		var signum:=-1 if i%2==0 else 1
		var top:=Vector3(.198*signum,1.137,-.514 if front else .492)
		var bend:=top+Y*(-.573)+Z*(.016 if front else .198)
		var base:=top-Y*.981+Z*(.056 if front else .034)
		var toe:=base-Y*.106-Z*.04
		var suffix:=str(i)
		_part("hip"+suffix,top)
		_egg(top-Y*.066,.147,.289,.227,coat,9)
		if front:
			_rod(top,bend,.155,.066,coat,8)
		else:
			var hock:=top-Y*.273-Z*.086
			_rod(top,hock,.182,.123,coat,8)
			_rod(hock,bend,.134,.071,coat,8)
		_part("knee"+suffix,bend,"hip"+suffix)
		_egg(bend,.081,.094,.084,shade,7)
		_rod(bend,base,.063,.043,shade,7)
		if i in [0,3]:_rod(bend.lerp(base,.437),base,.06,.049,sock,8)
		_part("hoof"+suffix,base,"knee"+suffix)
		_egg(base,.064,.067,.067,sock if i in [0,3] else shade,7)
		_rod(base,toe,.048,.061,sock if i in [0,3] else mane,8)
		_form(toe,[[-.05,.08,.102,-.019],[-.037,.077,.102,-.012],[.048,.067,.072,.009]],mane,8)
		_form(toe,[[-.05,.08,.105,-.019],[-.038,.081,.107,-.014]],Color("676573"),8)

func _horse_pose(breath:float,hit:float)->void:
	var stride:=step*.906
	body.position.y=.034*pace*sin(2*stride-.78)
	rig.trunk.rotation.x=pace*.048*cos(stride)-.057*hit
	rig.head.rotation.x=.037*breath+pace*.076*cos(2*stride)-.13*hit
	rig.head.rotation.y=sin(clock*1.721)*.084*(1.-pace)
	rig.tail.rotation.y=sin(clock*2.7)*.297+.105*sin(stride)
	var pause:=(1.-pace)*(1.-hit)
	rig.head.rotation.x-=.37*smoothstep(.621,.98,sin(clock*.719))*pause
	rig.head.rotation.z=.058*pause*cos(clock*2.1)
	rig.trunk.scale.x=1.+.017*breath
	rig.tail.rotation.y+=.301*pause*smoothstep(.5,.94,cos(clock*1.494))*sin(clock*8.15)
	rig.tail.rotation.x=-.62*pace+.088*breath
	for i in 4:
		var phase:=stride+(0. if i in [0,3] else PI)
		var suffix:=str(i)
		var up:=pace*maxf(0.,cos(phase))
		var top:=pace*.412*sin(phase)+(.301 if i<2 else -.161)*up
		var bottom:=(-.889 if i<2 else .736)*up
		var lift:=.124*up-.066*pace*sin(phase)*sin(phase)
		rig["hip"+suffix].rotation.x=top
		rig["hip"+suffix].position.y=1.137+lift
		rig["knee"+suffix].rotation.x=bottom
		rig["hoof"+suffix].rotation.x=-top-bottom-.51*up


# Life stages share a palette, iris colour and the clasp of their family.
func _villager_costume(jacket:Color,lining:Color,thread:Color)->void:
	var grown:=kind in ["man","woman","father","mother","grandpa","grandma"]
	var stage:=VILLAGERS.find(kind)%5
	# Front closure, hem stitching and rolled collar, all sewn to the torso.
	if stage<3:
		for j in 4:
			var clasp:=Vector3(0,1.03+j*.071,-.167-j*.011)
			for side:int in [-1,1]:
				_rod(clasp+X*side*.043,clasp-X*side*.043+Y*.05-Z*.01,.005,.005,lining,4)
	else:
		_rod(Vector3(.015,1.,-.162),Vector3(.015,1.29,-.197),.014,.015,jacket.darkened(.34),5)
	for d:int in [-1,1]:
		var shoulder:=Vector3(.183*d,1.367,-.151)
		var waist:=Vector3(.096*d,.942,-.159)
		if kind!="grandma":
			_rod(shoulder-Z*.014-Y*.042,waist,.018,.018,LEATHER if grown else lining)
		if stage==0:
			_square(waist,.054,.072,.054,thread)
			_square(Vector3(.121*d,.754,-.15),.139,.137,.075,jacket.lightened(.155))
		if stage==1:
			_rod(shoulder,shoulder+Vector3(.029*d,-.143,-.019),.044,.034,BROWN)
			_egg(shoulder-Y*.126-Z*.054,.021,.022,.016,thread,5)
		if stage>=3 and kind!="grandma":
			_rod(shoulder-Z*.024,Vector3(d*.19,1.264,-.172),.034,.029,lining,7)
	if kind in ["girl","maid","woman","mother","grandma"]:
		_cloth_shell(O,[[.143,.36,.285,0.,.019,.03],[.509,.303,.236,0.,.016,.03],[.851,.224,.182,0.,.005,.12]],jacket,9,28)
	var bag:=Vector3(.163,.809,-.127)
	if stage==1 or grown:
		_square(bag,.187,.209,.12,LEATHER)
		_square(bag+Vector3(0,.028,-.044),.193,.136,.072,BROWN)
		_gem(bag-Z*.081,.027,.039,.023,thread)
		for d:int in [-1,1]:
			var edge:=bag+X*.08*d-Z*.083
			_rod(edge-Y*.031,edge+Y*.091,.004,.004,lining,4)
			_rod(edge-Y*.031,bag-Z*.082-Y*.058,.004,.004,lining,4)
	if stage in [0,1]:
		_rod(Vector3(-.228,.95,-.108),Vector3(.196,1.374,-.164),.047,.042,BROWN,4)
		_rod(Vector3(-.116,1.057,-.184),Vector3(.131,1.311,-.191),.047,.041,BROWN,4)
		_square(Vector3(0,1.129,.204),.36,.497,.26,LEATHER)
		_square(Vector3(0,1.179,.257),.378,.304,.21,jacket.lightened(.081))
		_gem(Vector3(0,1.086,.375),.049,.057,.019,thread)
	if stage>=3:
		_form(O,[[.725,.271,.194],[.829,.236,.181]],lining,9)
		for j in 3:
			_egg(Vector3(.016,1.069+j*.066,-.173-j*.009),.021,.022,.019,thread,5)
	if kind in ["mother","grandma"]:
		_form(O,[[.186,.235,.127,-.185],[.593,.145,.096,-.153],[.85,.118,.084,-.127]],lining.lightened(.103),10)
		_form(O,[[.186,.237,.129,-.187],[.214,.239,.131,-.19]],thread,10)
		if kind=="grandma":
			_form(O,[[1.133,.408,.233],[1.337,.391,.216],[1.393,.248,.18],[1.444,.138,.123]],jacket.lightened(.076),11)
			_form(O,[[1.129,.412,.237],[1.16,.411,.237]],thread,11)

func _villager_face(p:Vector3,hair:Color,trim:Color,cloth:Color)->void:
	var tone:=Color(LIFE_PALETTE[heritage])
	var phase:=VILLAGERS.find(kind)%5
	if phase==4:
		for d:int in [-1,1]:
			var lens:=p+Vector3(d*.059,-.023,-.178)
			for i in 14:
				var u:=i*TAU/14
				var v:=(i+1)*TAU/14
				_rod(lens+Vector3(.046*sin(u),.043*cos(u),0),lens+Vector3(.046*sin(v),.043*cos(v),0),.0035,.0035,LEATHER,4)
			_rod(lens+X*d*.046,p+X*d*.152-Y*.01,.006,.007,BROWN,4)
		_rod(p+Vector3(-.017,-.022,-.179),p+Vector3(.017,-.022,-.179),.006,.006,trim,5)
	if kind in ["girl","maid","woman","mother","grandma"]:
		var left:=p+Vector3(.108,.083,-.136)
		for side:int in [-1,1]:
			_gem(left+X*.028*side,.037,.022,.029,tone if side==1 else cloth)
			if phase==0:_egg(p+X*.157*side-Z*.008+Y*.099,.086,.084,.093,hair)
			if phase>0:_gem(p+Vector3(.149*side,-.087,-.032),.019,.039,.019,trim)
		_egg(left-Z*.028,.022,.028,.021,trim,6)
		if phase>=3:
			_egg(p+Vector3(0,.149,.141),.153,.125,.133,hair)
			_form(p,[[.054,.166,.178],[.078,.172,.181],[.096,.163,.173]],tone,12)
			_form(p,[[.054,.169,.181],[.06,.171,.183]],trim,12)
	if kind in ["boy","youth"] and heritage%2==0:
		_form(p,[[.056,.236,.239],[.147,.233,.233],[.248,.15,.166,-.012,.076],[.257,.032,.066,.003,.121]],tone,10)
		_form(p,[[.033,.237,.248],[.077,.238,.253]],cloth,10)
		_gem(p+Vector3(.137,.068,-.193),.026,.042,.023,trim)


# The guardian of the last floor. The dial moves independently of its head.
func _titan_garb()->void:
	var fire:=Color("69ebee",.093)
	var dusk:=Color("4b2f6d")
	for i in 2:
		_form(O,[[.878+i*.274,.504+i*.102,.436],[.941+i*.274,.493+i*.102,.436]],GOLD,12)
	for d:int in [-1,1]:
		var shoulder:=Vector3(.699*d,2.183,-.269)
		var heart:=Vector3(.0,1.403,-.432)
		_rod(shoulder,heart,.063,.071,GOLD,5)
		for j in 6:
			var gem:=shoulder.lerp(heart,(j+.5)/6.)
			_gem(gem-Z*.047,.044,.063,.044,fire)
		var top:=Vector3(.309*d,1.086,-.325)
		var low:=Vector3(.65*d,.322,-.248)
		_rod(top,low,.161,.051,dusk,4)
		_rod(top+X*d*.126,low,.024,.021,GOLD)
		_rod(top-X*d*.126,low,.024,.021,GOLD)
		_gem(low,.061,.118,.069,fire)
	_part("halo",Vector3(0,2.266,.794),"trunk")
	var origin0:=Vector3(0,2.266,.794)
	for j in 48:
		var step1:=TAU*j/48.
		var step2:=TAU*(j+1)/48.
		var u:=X*cos(step1)+Y*sin(step1)
		var v:=X*cos(step2)+Y*sin(step2)
		_rod(origin0+u*1.388,origin0+v*1.388,.035,.035,GOLD,6)
		_rod(origin0+u*1.307,origin0+v*1.307,.016,.016,fire,5)
		if j%4==0:
			_rod(origin0+u*1.181,origin0+u*1.497,.028,.044,GOLD,5)
			_rod(origin0+u*1.493,origin0+u*1.627,.061,.002,fire,5)
		if j%8==0:_rod(origin0+u*1.354,origin0+u*1.847,.086,.004,GOLD,5)

func _titan_crown()->void:
	var q:=Vector3(0,2.679,-.124)
	var shine:=Color("91fffb",.142)
	_form(q,[[-.073,.361,.338],[.061,.362,.344]],GOLD,11)
	_form(q,[[-.027,.371,.347],[.026,.374,.352]],INK,11)
	for j in 9:
		var dir:=X*sin(TAU*j/9)-Z*cos(TAU*j/9)
		var root:=q+dir*.294
		var point:=root+Y*(.392+.098*cos(2.827*j))+dir*.161
		_rod(root,point,.126,.013,GOLD,6)
		_gem(root+dir*.083+Y*.041,.053,.104,.057,shine)
		_gem(point,.047,.09,.047,shine)
	for d:int in [-1,1]:
		for j in 3:
			var p:=Vector3(d*(.047+.066*j),2.33,-.513+.024*j)
			_rod(p,p-Y*(.334-.061*j)+Z*.049,.043,.031,GOLD,4)

