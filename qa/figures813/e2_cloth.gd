extends SceneTree
# Isolated contract checks. Actual actors, stock wardrobe and motion, no save I/O.
const Actor=preload("res://actors.gd")
const Cloth=preload("res://figures813/e1_attire.gd")
const Motion=preload("res://figures813/motion.gd")
var failures:=0
var checks:=0

func _initialize():call_deferred("run")

func ck(value:bool,label:String):
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL "+label)

func make(kind:String,role:="person"):
	var a=Actor.new()
	root.add_child(a)
	a.setup(kind,role)
	return a

func attach(a,id:String,role:String):
	var m=Motion.new()
	a.figures813=m
	m.attach(null,a)
	m.tag(id,role)
	m._style.update(a,0.,{"id":id,"role":role,"paused":true})
	return m

func stock():
	var a=make("man")
	var b=make("man")
	var w=a.e1_model.clothes
	var dry=a.rig.trunk.material_override
	ck(dry!=null and w._cloth==dry and dry==b.rig.trunk.material_override,"stock material shared")
	ck(a.rig.trunk.mesh==b.rig.trunk.mesh and a.rig.trunk!=b.rig.trunk,"separate joints on shared baseline")
	ck(a.rig.trunk.get_node_or_null("E1Kragen")==null,"no additional draw for common duty")
	var foreign=StandardMaterial3D.new()
	a.rig.rarm.material_override=foreign
	w.animate(a,.1,1.,true)
	var coat=a.rig.trunk.material_override
	ck(coat!=dry and coat.get_shader_parameter("wet")==1. and not coat.get_shader_parameter("fine"),"wet reduced")
	ck(b.rig.trunk.material_override==dry and dry.get_shader_parameter("wet")==0. and dry.get_shader_parameter("fine"),"dry sibling")
	w.animate(a,.1,NAN,false)
	ck(a.rig.trunk.material_override==dry,"dry return")
	for i in 200:w.animate(a,.01,float(i)/199.,(i&1)==0)
	ck(a.rig.rarm.material_override==foreign,"foreign layer retains priority")
	ck(Cloth._library.size()<=30,"bounded steady rain across one stock type")
	ck(a.rig.trunk.mesh.surface_get_material(0)==Actor.tailoring812,"source material unmodified")
	a.free()
	b.free()

func hems():
	var a=make("woman")
	var b=make("woman")
	var w=a.e1_model.clothes
	var other=b.e1_model.clothes
	var hem=w._hem
	ck(hem!=null and hem!=other._hem and w._cloth==other._cloth,"local hem, pooled sleeves")
	a.pace=1.
	a.step=PI*.5+.57
	w.animate(a,.125,.5,false)
	ck(hem.get_shader_parameter("wind")>.9 and hem.get_shader_parameter("wet")==.5,"stride motion and rain")
	ck(other._hem.get_shader_parameter("wind")==0. and other._hem.get_shader_parameter("wet")==0.,"independent second skirt")
	a.step+=PI
	w.animate(a,0.,.5,false)
	ck(hem.get_shader_parameter("wind")>.9,"pause holds the stride")
	var m=attach(a,"citizen17","Schneiderin")
	m.lod=2
	w.animate(a,.125,.5,true)
	ck(hem.get_shader_parameter("wind")>.9 and not hem.get_shader_parameter("fine"),"far holds pose with low detail")
	m.lod=0
	w.animate(a,.125,.5,false)
	ck(hem.get_shader_parameter("wind")<-.9 and hem.get_shader_parameter("fine"),"near follows current step")
	a.pace=0.
	w.animate(a,.125,.5,false)
	ck(hem.get_shader_parameter("wind")==0.,"rest pose")
	m.release()
	a.free()
	b.free()

func mantle():
	var a=make("asgard")
	var b=make("asgard")
	var w=a.e1_model.clothes
	var other=b.e1_model.clothes
	var silk=w._cape
	ck(silk!=null and silk!=other._cape and a.rig.cape.mesh==b.rig.cape.mesh,"independent mantle state")
	ck(a.rig.cape.mesh.surface_get_material(0)==Actor.silk and a.rig.cape.get_surface_override_material(0)==silk,"original mantle and surface slot")
	var foreign=StandardMaterial3D.new()
	a.rig.cape.material_override=foreign
	w.animate(a,.1,1.,false)
	var phase=silk.get_shader_parameter("wind")
	ck(phase>0. and other._cape.get_shader_parameter("wind")==0.,"independent motion")
	w.animate(a,0.,0.,true)
	ck(phase==silk.get_shader_parameter("wind") and a.rig.cape.material_override==foreign,"held motion with foreign finish")
	a.free()
	b.free()

func complete_collar(mesh:ArrayMesh,columns:int)->bool:
	# Two triangles between each pair of adjacent samples, including the wrap.
	# In particular the first row cannot reference a vertex not yet written.
	var indices:PackedInt32Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	if indices.size()<11*columns*6:return false
	for j in 11:
		for i in columns:
			var a:=j*columns+i
			var b:=j*columns+(i+1)%columns
			var face:=a*6
			for k in 6:
				var allowed:=[a,b,a+columns] if k<3 else [b,b+columns,a+columns]
				if indices[face+k] not in allowed:return false
	return true

func named():
	for row in [["man","falk","bridge811",Cloth.FALK_CUT],["woman","elske","tailor814",Cloth.ELSKE_CUT]]:
		var a=make(row[0],row[1])
		var w=a.e1_model.clothes
		var m=attach(a,row[2],"")
		ck(w._collar.mesh==Cloth._patterns[row[3]],row[1]+" prepared cut")
		ck(complete_collar(w._collar.mesh,24 if row[1]=="falk" else 36),row[1]+" closed collar")
		m.lod=2
		w.animate(a,.1,1.,true)
		ck(not w._collar.visible,row[1]+" far trim hidden")
		m.lod=0
		w.animate(a,.1,1.,true)
		ck(w._collar.visible and not w._seams.get_shader_parameter("fine"),row[1]+" reduced trim returns")
		m.release()
		a.free()

func roles():
	for row in [["man","watch","sigel8132",Cloth.GUARD],["father","borik","patrol811",Cloth.GUARD],
			["woman","person","travelling811",Cloth.WORK],["man","person","sigel8133",Cloth.WAYFARER],
			["smith","person","smith",Cloth.WORK],["mira","person","mira",Cloth.WORK],
			["girl","person","citizen1",Cloth.CHILD],["grandpa","person","citizen2",Cloth.ELDER],
			["tavia","person","tavia",Cloth.HOUSE],["brannok","person","brannok",Cloth.GUARD]]:
		var a=make(row[0],row[1])
		var w=a.e1_model.clothes
		var m=attach(a,row[2],"")
		w.animate(a,.1,.7,true)
		ck(w._style==row[3] and w._cloth.get_shader_parameter("role")==row[3],row[2]+" role")
		ck(w._collar==null and not w._parts.is_empty(),row[2]+" no extra batch")
		if w._hem:ck(w._hem.get_shader_parameter("role")==Cloth.SKIRT+row[3],row[2]+" skirt dye and sleeves")
		if row[0] in ["tavia","mira"]:ck(w._hem==null,row[2]+" fixed seat or boots")
		if row[2]=="sigel8133":
			m._style.update(a,0.,{"id":"citizen3","role":"Bürger","paused":true})
			w.animate(a,.1,.7,true)
			ck(w._style==Cloth.TOWN,"role reset on reassignment")
		m.release()
		a.free()

func run():
	Cloth.prepare()
	Cloth.prepare()
	ck(Cloth._library.size()==14,"two dry bands per family")
	ck(Cloth._patterns.has(Cloth.FALK_CUT) and Cloth._patterns.has(Cloth.ELSKE_CUT),"warm cuts")
	stock()
	hems()
	mantle()
	named()
	roles()
	ck(Cloth._library.size()<=126,"weather cache bound")
	print("E2 cloth checks=",checks," failures=",failures," pooled presets=",Cloth._library.size())
	quit(1 if failures>0 or checks<56 else 0)
