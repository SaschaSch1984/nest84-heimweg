extends SceneTree
## Run from the repository root with godot --headless --path game --script "$PWD/qa/wildlife810/look.gd".
const Look=preload("res://wildlife810/look.gd")
const Book=preload("res://bestiary/catalog.gd")
const Model=preload("res://bestiary/base.gd")
const Legacy=preload("res://actors.gd")
const T=Look.Traits
var failures:=0
var checks:=0
var forms:=0
var twins:=0

func _initialize():
	call_deferred("_run")

func check(ok:bool,msg:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<=12:push_error(msg)

func _test_all():
	for nr in range(1,101):
		var id="hw%03d"%nr
		var a=Book.actor(id)
		a.setup(id)
		var d=Look.new()
		var branches=Book.Eco.profiles(id).duplicate()
		branches.push_front("")
		for profile in branches:
			var form=Book.Eco.full(id,profile)
			if profile!="":
				a.change_form(form)
				forms+=1
			var state={"base":id,"form":form,"two_heads":true,"legendary":true,"scar":true,
				"wound":.4,"broken":true,"growth":.6,"diet":"iron","mode":"flee","scale":1.2}
			check(d.apply(a,state),"Bind "+form)
			var n=a.get_child_count()
			check(n==1,"Pivot duplication "+form)
			check(not d._mask.is_empty(),"Missing scar surface "+form)
			check(d._dual==(id in T.TWO_HEADS),"Anatomy "+form)
			if d._dual:
				check(d._mirror.mesh==d._skull.mesh and d._mirror!=d._skull,"Second head "+form)
				check(d._mirror_pivot.rotation!=d._neck.rotation,"Independent poses "+form)
				if profile=="":twins+=1
			for lod in [1,2,0]:
				state.lod=lod
				d.apply(a,state)
				a.pose(.031,true,.6)
				d.animate(.031)
				check(a.body.visible==(lod<2) and a.scale==Vector3.ONE,"LOD "+form)
				if lod==2:
					check(d._fused.visible and d._fused.mesh.get_surface_count()==1,"Far "+form)
				check(d._palette[0].get_shader_parameter("lod")==lod,"LOD material "+form)
				check(a.get_child_count()==n,"Hierarchy "+form)
		d.detach()
		check(a.body.get_parent()==a and a.get_child_count()==1,"Detach "+id)
		if a.rig.has("skull"):
			check(not is_instance_valid(d._neck) and a.rig.skull.position!=Vector3.ZERO,"Restore skull "+id)
		a.free()
		Model.stored.clear()
	for id in T.LEGACY:
		var a=Legacy.new()
		a.setup(id)
		var d=Look.new()
		check(d.apply(a,{"base":id,"lod":2}),"Legacy "+id)
		a.pose(.03,false,0.)
		d.animate(.03)
		check(d._fused.visible and d._fused.mesh.get_surface_count()==1,"Legacy far "+id)
		d.detach()
		a.free()
	check(forms==448 and twins==6,"Catalog count")
	check(Look._distant.size()<=Look.FAR_LIMIT,"Cache overflow")

func _slimes():
	var a=Book.actor("hw001")
	var b=Book.actor("hw001")
	for actor in [a,b]:
		actor.setup("hw001")
		root.add_child(actor)
	var x=Look.new()
	var y=Look.new()
	var shared=a.rig.belly.mesh
	var old=shared.surface_get_material(0)
	var material=StandardMaterial3D.new()
	b.rig.belly.material_override=material
	var state={"base":"hw001","form":"hw001","diet":"iron","scale":.62,"two_heads":true}
	check(y.apply(b,{"base":"hw001"}),"Second independent slime")
	for eat in range(1,6):
		if eat==5:
			state.form="hw001/iron"
			a.change_form(state.form)
		state.growth=eat*.2
		state.wetness=.8
		state.mud=.3
		state.snow=.04
		state.morph="gold"
		check(x.apply(a,state),"Iron stage "+str(eat))
		var coat=a.rig.belly.material_override
		var detail=x._plates.front()
		check(coat!=b.rig.belly.material_override and not x._dual,"Isolated material")
		check(coat.get_shader_parameter("weather")==Vector3(.8,.04,.3),"Weather")
		check(coat.get_shader_parameter("morph")==3,"Gold")
		check(b.rig.belly.material_override.get_shader_parameter("weather")==Vector3.ZERO,"Other weather")
		check(x.apply(a,state) and x._plates.front()==detail,"Reused geometry")
		check(not detail.mesh.get_faces().is_empty(),"Visible diet geometry")
		if eat==5:
			check(x._palette.has(3) and b.kind=="hw001","Iron armor")
		else:
			check(a.rig.belly.mesh==shared and shared.surface_get_material(0)==old,"Immutable shared material")
		check(a.transform==Transform3D.IDENTITY and is_equal_approx(x._pivot.scale.y,.62),"Collision scale")
	check(y._plates.is_empty(),"No diet leakage")
	y.detach()
	check(b.rig.belly.material_override==material and b.rig.belly.mesh==shared,"Restored override")
	a.free()
	x.detach()
	b.free()
	y.detach()

func _distances():
	var a=Book.actor("hw048")
	var b=Book.actor("hw048")
	var x=Look.new()
	var y=Look.new()
	for actor in [a,b]:
		actor.setup("hw048")
		root.add_child(actor)
	var state={"base":"hw048","two_heads":true,"mode":"guard","lod":2}
	a.pose(.3,true,.5)
	Look._distant.clear()
	x.apply(a,state)
	var first=x._fused.mesh.get_faces()
	Look._distant.clear()
	b.pose(.01,false,0.)
	y.apply(b,state)
	check(y._fused.mesh.get_faces()==first,"Neutral pose cache")
	state.young=true
	y.apply(b,state)
	check(y._fused.mesh.get_faces()!=first,"Separate juvenile cache")
	state.young=false
	y.apply(b,state)
	check(y._fused.mesh.get_faces()==first,"Growth")
	x.detach()
	b.free()
	check(y.apply(a,state),"Rebind after deletion")
	y.detach()
	a.free()

func _crowd():
	var flock=[]
	for j in 24:
		var id="hw%03d"%(26+j)
		var a=Book.actor(id)
		a.setup(id)
		root.add_child(a)
		flock.append([a,Look.new(),{"base":id,"two_heads":true,"seed":j}])
	for i in 12:
		for pair in flock:
			var a=pair[0]
			var d=pair[1]
			var s=pair[2]
			s.wetness=i/11.
			s.snow=1.-s.wetness
			s.lod=i%3
			s.night=i%2==1
			d.apply(a,s)
			a.pose(.016,true,0.)
			d.animate(.016)
			check(a.get_child_count()==1 and d._palette[0].get_shader_parameter("weather").is_equal_approx(Vector3(s.wetness,s.snow,0.)),"Crowd")
	for pair in flock:
		var a=pair[0]
		var d=pair[1]
		check(not d.apply(a,{}),"Inactive")
		check(a.body.visible and a.body.get_parent()==a,"Unbind")
		a.free()

func _run():
	var uniforms=[]
	for item in Look.Coat.get_shader_uniform_list():uniforms.append(item.name)
	for key in ["weather","night","growth","morph","scar","fracture","lod","head"]:
		check(key in uniforms,"Shader parameter "+key)
	_slimes()
	_test_all()
	_distances()
	_crowd()
	print("Wildlife look | %d checks | %d forms | %d twin rigs | %d failures"%[checks,forms,twins,failures])
	quit(1 if failures>0 else 0)
