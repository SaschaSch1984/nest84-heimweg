extends RefCounted
## Temporary field models, used only where no finished district is installed.
## All meshes share a small library. Only the two road sides at the player can exist.
const Grove=preload("res://land_grove.gd")
const PAL=["467b76","685d79","7c3847","2a5941","236185","44683e","943f2b","304b73","9a442c","ad6631","275972","5c4167"]
const SHORE=["a01","a05","a08","a09","a11","a12"]
var meshes={}
var materials={}
var rng=RandomNumberGenerator.new()
var detail=true
func prepare(high):
	detail=high
	rng.seed=160816
	var f=Grove.new()
	f.rng.seed=7816
	f.wood_mat.shader=f.BARK
	f.leaf_mat.shader=f.LEAVES
	f.leaf_mat.set_shader_parameter("bough",f._branch_texture())
	f.plant_mat.shader=preload("res://grove_grass.gdshader")
	f.dry_mat.vertex_color_use_as_albedo=true
	f.dry_mat.vertex_color_is_srgb=true
	f.dry_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	for i in 2:
		meshes["tree"+str(i)]=f._tree(i)
		meshes["grass"+str(i)]=f._grass(i)
		meshes["flower"+str(i)]=f._bloom(i)
	f.root.free()
	var rock=SphereMesh.new()
	rock.radial_segments=7
	rock.rings=4
	rock.material=surface("776b58")
	meshes.rock=rock
func surface(code,paved=false):
	if not detail:return mat(code)
	var k="grain"+code
	if not k in materials:
		var m=ShaderMaterial.new()
		m.shader=preload("res://field816.gdshader")
		m.set_shader_parameter("pigment",Color(code))
		m.set_shader_parameter("masonry",paved)
		materials[k]=m
	return materials[k]
func mat(code):
	if not code in materials:
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(code)
		m.roughness=.91
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		materials[code]=m
	return materials[code]
func box(parent,p,sz,code,rot=0.):
	if not code in meshes:
		var b=BoxMesh.new()
		b.material=mat(code)
		meshes[code]=b
	var ob=MeshInstance3D.new()
	ob.mesh=meshes[code]
	ob.scale=sz
	ob.position=p
	ob.rotation.z=rot
	parent.add_child(ob)
	return ob
func pile(parent,key,transforms,shadows=true):
	if transforms.is_empty():return
	var m=MultiMesh.new()
	m.mesh=meshes[key]
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.instance_count=transforms.size()
	for i in transforms.size():m.set_instance_transform(i,transforms[i])
	var field=MultiMeshInstance3D.new()
	field.multimesh=m
	if not shadows:field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(field)
func xf(x,y,z,sz):
	return Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(sz),Vector3(x,y,z))
func label(parent,p,words):
	var l=Label3D.new()
	l.text=words
	l.font=preload("res://Lora_700Bold.ttf")
	l.font_size=42
	l.outline_size=5
	l.pixel_size=.007
	l.modulate=Color("f9e1ab")
	l.position=p
	l.double_sided=false
	if p.z<sign(p.z)*5.2:l.rotation.y=PI
	parent.add_child(l)
func pole(parent,x,z,colorcode):
	box(parent,Vector3(x,.3,z),Vector3(.51,.6,.51),"8d806b")
	box(parent,Vector3(x,2.38,z),Vector3(.18,4.24,.18),"583d2b")
	box(parent,Vector3(x,4.28,z),Vector3(.32,.43,.32),"ce9e51")
	box(parent,Vector3(x,3.98,z),Vector3(1.38,.13,.15),"5a3924")
	box(parent,Vector3(x,3.02,z),Vector3(.98,1.87,.08),colorcode)
	for side in [-1,1]:
		box(parent,Vector3(x+.44*side,3.02,z),Vector3(.049,1.86,.091),"e8be70")
		box(parent,Vector3(x,3.22,z+.044*side),Vector3(.48,.48,.02),"e7c68b",PI*.25)
		box(parent,Vector3(x,3.22,z+.061*side),Vector3(.28,.28,.02),colorcode,PI*.25)
	box(parent,Vector3(x,2.13,z),Vector3(1.,.09,.1),"edcc81")
func station(parent,x,z,c):
	box(parent,Vector3(x,.22,z),Vector3(5.2,.44,3.7),"806953")
	for a in [-1,1]:
		for b in [-1,1]:
			box(parent,Vector3(x+a*2.28,1.9,z+b*1.52),Vector3(.22,3.28,.22),"533d2c")
			box(parent,Vector3(x+a*2.03,3.,z+b*1.52),Vector3(.16,.96,.19),"775639",a*.71)
		box(parent,Vector3(x,3.44,z+a*1.52),Vector3(5.22,.21,.23),"654328")
		box(parent,Vector3(x+1.38*a,4.08,z),Vector3(3.21,.2,4.17),c,-.46*a)
		for j in 6:
			box(parent,Vector3(x+(.3+j*.48)*a,4.76-j*.239,z),Vector3(.084,.11,4.22),"704431",-.46*a)
	box(parent,Vector3(x,4.84,z),Vector3(.18,.22,4.36),"cc955e")
	box(parent,Vector3(x,1.,z),Vector3(3.6,.15,1.03),"96683d")
	for j in 3:box(parent,Vector3(x+j*.6-1.,1.09,z),Vector3(.55,.024,.72),"f6d69d").rotation.y=j*.36
	for v in [-1,1]:box(parent,Vector3(x+v*1.3,.7,z),Vector3(.17,.72,.72),"4c392a")
func patch(parent,id,side,gate,n):
	var tint=PAL[int(id.substr(1))-1]
	rng.seed=hash(id+"-"+gate)
	var coast=id in SHORE
	var shore=-1 if (int(gate.substr(1))%2==0) else 1
	var field="889955" if coast else "72904e"
	# Stage local forward points toward the next region. Width of every seam = 6 m.
	box(parent,Vector3(0,-.6,side*52),Vector3(164.,1.12,104.),field).material_override=surface(field)
	box(parent,Vector3(0,-.13,side*52),Vector3(6.,.25,104.),"b8996b" if coast else "a28563")
	for post in [-1,1]:
		pole(parent,post*6.38,side*5.2,tint)
		for j in 4:
			box(parent,Vector3(6.22*post,.28,(15.+j*6)*side),Vector3(.3,.71,.3),"998562")
			box(parent,Vector3(6.22*post,.6,(15.+j*6)*side),Vector3(.33,.16,.33),tint)
	box(parent,Vector3(0,4.59,side*5.2),Vector3(13.45,.34,.36),"5c402c")
	box(parent,Vector3(0,4.31,side*5.2),Vector3(4.96,.79,.43),tint)
	label(parent,Vector3(0,4.32,side*5.2+.24),n)
	label(parent,Vector3(0,4.32,side*5.2-.24),n)
	station(parent,9.15*-shore,side*16.,tint)
	if coast:
		box(parent,Vector3(shore*45.,-.035,side*52),Vector3(72.,.06,104.),"cdb685")
		var sea=box(parent,Vector3(shore*49.,.026,side*52),Vector3(72.,.022,104.),"448c9a")
		if detail:
			var water=ShaderMaterial.new()
			water.shader=preload("res://land_water.gdshader")
			water.set_shader_parameter("running",0.)
			water.set_shader_parameter("lake",Vector2(shore*90.,0))
			water.set_shader_parameter("shore",Vector2(78.,600.))
			water.set_shader_parameter("detail",1.)
			sea.material_override=water
	var groups={}
	for s in meshes:groups[s]=[]
	for j in (2300 if detail else 870):
		var x=rng.randf_range(3.,30.)
		var z=rng.randf_range(0.,75.)
		var q=-1. if rng.randf()>.5 else 1.
		if q==shore and coast and x>9:continue
		if q!=shore and x<12. and x>6. and absf(z-16.)<2.5:continue
		var size=rng.randf_range(.68,1.8)
		var k=rng.randi_range(0,1)
		var pick=rng.randf()
		var key="grass"+str(k)
		if pick<.04 and x>7. and z>4:
			key="tree"+str(k)
			size*=.73
		elif pick<.09 and x>6.6:key="rock"
		elif pick<.26:key="flower"+str(k)
		var scale=Vector3.ONE*size
		if key=="rock":scale*=Vector3(.82,.43,.91)
		groups[key].append(xf(x*q,-.041,z*side,scale))
	for j in (1040 if detail else 310):
		var x=(3.07+pow(rng.randf(),1.7)*3.25)*(-1 if j%2==0 else 1)
		var z=rng.randf_range(.1,86.)
		var key=("flower" if j%6==0 else "grass")+str(rng.randi_range(0,1))
		groups[key].append(xf(x,-.047,z*side,Vector3.ONE*rng.randf_range(.54,1.35)))
	for j in 24:
		var x=rng.randf_range(-74.,74.)
		var z=rng.randf_range(64.,98.)
		if absf(x)<7:x*=3.
		groups.rock.append(xf(x,-1.,z*side,Vector3(rng.randf_range(12.,42.),rng.randf_range(8.,34.),21.)))
	for group in groups:
		if groups[group].size():pile(parent,group,groups[group],group.begins_with("tree") or group=="rock")
	# Low-cost stone paving with deterministic offsets. Avoid thousands of nodes.
	for j in 3:
		var block=BoxMesh.new()
		block.material=surface(["968b79","b9a891","a59683"][j],true)
		var key="paver"+str(j)
		meshes[key]=block
		groups[key]=[]
	for row in 240:
		for ix in 9:
			var x=(ix-4)*.64+.16*(1 if row%2 else -1)
			var pos=Vector3(x,-.018,(row*.39+.195)*side)
			var t=Transform3D(Basis().scaled(Vector3(.625,rng.randf_range(.04,.054),.377)),pos)
			groups["paver"+str(rng.randi_range(0,2))].append(t)
	for j in 3:pile(parent,"paver"+str(j),groups["paver"+str(j)],false)
