extends SceneTree
# Original rigs and materials, no user slot. Additional end-to-end entry via main.tscn
# in the common figure tests. Keep all probes executable without a display.
const Actor=preload("res://actors.gd")
const People=preload("res://figures813/people.gd")
const Cart=preload("res://roadcart811.gd")
const Identity=preload("res://identity.gd")
var checks:=0
var failures:=0
var models:=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		if failures<18:printerr("FAIL ",label)
		failures+=1

func actor(kind:String,style:=0):
	var model=Actor.new()
	root.add_child(model)
	model.setup(kind)
	if style>0:model.life_style(style)
	model.clock=2.
	model.pose(0.,false,0.)
	return model

func matrices(a)->Array:
	return [a.rig.head.transform,a.rig.trunk.transform,a.rig.rarm.transform,a.rig.larm.transform]

func cast_check():
	var cast=Actor.VILLAGERS+Actor.LINA+Actor.HOUSE+Actor.GHOULS+["mira","jorin","smith","innkeeper","ally0","ally1","ally2"]
	for id in cast:
		var a=actor(id,models%16)
		var style=People.new()
		var base=matrices(a)
		var mesh=a.rig.head.mesh
		var shader=mesh.surface_get_material(0)
		var before=hash(mesh.surface_get_arrays(0))
		var original=a.transform
		var data={"id":id,"action":"talk","look":Vector3(1.,1.62,-2.)}
		style.update(a,.03,data)
		var protected=id in ["armor","crossbow","asgardfight"]
		if protected:ck(matrices(a)==base,"protected combat rig "+id)
		elif shader==Actor.portrait812:ck(a.rig.head.material_override==style._face and style._face!=null,"personal portrait "+id)
		for j in 3:
			data.lod=j
			data.reduced=(j>0)
			a.pose(.05,false,0.)
			style.update(a,.05,data)
			ck(a.transform==original and a.rig.trunk.transform.is_finite() and a.rig.head.transform.is_finite(),"presentation only "+id)
		ck(mesh==a.rig.head.mesh and shader==mesh.surface_get_material(0) and hash(mesh.surface_get_arrays(0))==before,"mesh identity "+id)
		style.detach()
		ck(a.rig.head.material_override==null and a.rig.trunk.material_override==null,"remove materials "+id)
		a.free()
		models+=1

func hero_check():
	var a=actor("hero")
	var style=People.new()
	for folk in Identity.SHADES.folk.size():
		var profile=Identity.preset(folk%6)
		profile.folk=folk
		profile.aspect=folk%3
		a.outfit({"portrait":profile,"hair":folk,"style":folk%3,"cloak":1,"shirt":1,"legs":1,"boots":1})
		var kit=a.outfit_data.duplicate(true)
		var uv=a.rig.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		for attack in [0.,.26,.68,1.]:
			a.pose(.035,true,attack)
			var before=matrices(a)
			style.update(a,.035,{"id":"hero","action":"craft","attack":attack,"look":Vector3(1,1,-1)})
			ck(before==matrices(a),"hero arms untouched "+str(folk))
		ck(a.rig.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]==uv and kit==a.outfit_data and kit.portrait.folk==folk,"heritage intact "+str(folk))
		ck(a.rig.trunk.material_override==null and style._role==People.WAYFARER,"no equipment override")
		models+=1
	style.detach()
	a.free()

func look_check():
	var a=actor("man",5)
	var b=actor("man",5)
	var p=People.new()
	var q=People.new()
	var c=Cart.new()
	root.add_child(c)
	c.kit(a,true)
	var lance=a.rig.rarm.get_child(0)
	var shield=a.rig.larm.get_child(0)
	var spear_root=lance.transform
	var shield_root=shield.transform
	var view={"id":"bridge811","action":"talk","look":Vector3(3.,1.61,-2.)}
	var first=a.rig.trunk.mesh
	var twin=b.rig.trunk.mesh
	ck(first==twin,"real shared source mesh")
	for i in 45:
		a.pose(.016,false,0.)
		b.pose(.016,false,0.)
		p.update(a,.016,view)
		q.update(b,.016,{"id":"citizen4","action":"talk","look":Vector3(-3.,1.61,-2.)})
	ck(p._face!=q._face and p._iris>0. and q._iris<0.,"two eyes follow separate people")
	ck(a.rig.head.rotation.y<-.3 and b.rig.head.rotation.y>.3,"two independent glances")
	ck(p._role==People.WATCH and q._role==People.CIVIL and p._cloth!=q._cloth,"watch cloth separate")
	var held=matrices(a)
	var expression=p._last_expression
	for i in 60:
		p.update(a,.03,{"id":"bridge811","paused":true})
	ck(held==matrices(a) and p._last_expression==expression,"menu freezes expression and movement")
	for i in 50:
		p.update(a,0.,view)
	ck(held==matrices(a),"zero time redraw without drift")
	var cap_mesh=a.rig.head.mesh
	var idle_mat=p._cloth
	for i in 180:
		a.pose(.015,true,0.)
		p.update(a,.015,{"id":"bridge811","pace":1.,"lod":i/60,"reduced":i>120})
		ck(absf(a.rig.rarm.rotation.x)<.23,"guard carries lance upright")
	ck(p._cloth!=idle_mat and not p._cloth.get_shader_parameter("fine"),"far uses low detail")
	ck(a.rig.head.mesh==cap_mesh and lance.transform==spear_root and shield.transform==shield_root,"equipment retained")
	var own=StandardMaterial3D.new()
	a.rig.trunk.material_override=own
	p.detach()
	ck(a.rig.trunk.material_override==own,"respect other ownership")
	ck(b.rig.head.material_override==q._face and first==b.rig.trunk.mesh,"detach one twin")
	q.detach()
	a.free()
	b.free()
	c.free()

func freight():
	var first=null
	for kind in ["man","woman"]:
		var a=actor(kind,3)
		var p=People.new()
		var count=a.rig.trunk.get_child_count()
		var bottom=INF
		var top=-INF
		var separation=0.
		var max_drift=0.
		var old=Vector3.ZERO
		for i in 330:
			a.pose(1./60.,false,0.)
			p.update(a,1./60.,{"id":"travelling811","action":"unload"})
			if i<38:continue
			var box=p._parcel
			ck(box.visible and box.mesh.get_surface_count()==1,"opaque cargo batch")
			var position=box.global_position
			bottom=minf(bottom,position.y)
			top=maxf(top,position.y)
			if i>38:max_drift=maxf(max_drift,position.distance_to(old))
			old=position
			var right=a.rig.rarm.global_transform*People.RIGHT_HAND
			var left=a.rig.larm.global_transform*People.LEFT_HAND
			separation=maxf(separation,right.distance_to(box.global_transform*Vector3(.254,0,0)))
			separation=maxf(separation,left.distance_to(box.global_transform*Vector3(-.254,0,0)))
		if first==null:first=p._parcel.mesh
		ck(first==p._parcel.mesh,"immutable parcel shape")
		ck(top-bottom>.205 and bottom>.51,"lift and lower visible")
		ck(max_drift<.04 and separation<.001,"two grips remain fixed")
		for i in 42:
			a.pose(.016,true,0.)
			p.update(a,.016,{"id":"travelling811","pace":1.})
		ck(not p._parcel.visible,"no cargo while walking")
		ck(absf(a.rig.larm.rotation.y)<.001,"left arm released")
		p.detach()
		ck(a.rig.trunk.get_child_count()==count,"no cargo left")
		print("Freight ",kind," vertical_m=",snappedf(top-bottom,.001)," max_grip_error_m=",separation)
		a.free()

func jobs():
	for name in ["smith","hasko","rike","elin","mother","man"]:
		var a=actor(name)
		var p=People.new()
		var lo=INF
		var hi=-INF
		for i in 230:
			a.pose(.02,false,0.)
			p.update(a,.02,{"id":name,"action":"craft"})
			if i>24:
				hi=maxf(hi,a.rig.rarm.rotation.x)
				lo=minf(lo,a.rig.rarm.rotation.x)
		ck(hi-lo>(.94 if name in ["smith","hasko"] else .31),"controlled work arc "+name)
		p.detach()
		a.free()

func attacks():
	var a=actor("ally2")
	var p=People.new()
	for i in 12:
		a.pose(.02,false,0.)
		p.update(a,.02,{"id":"ranger811","action":"talk","look":Vector3(1.,1.4,-1.)})
	for i in 30:
		var t:=float(i+1)/31.
		a.pose(.02,true,t)
		var before=matrices(a)
		p.update(a,.02,{"id":"ranger811","attack":t,"pace":.25})
		ck(before==matrices(a),"archer attack preserved")
	p.detach()
	a.free()

func run():
	ck(People.Face.get_shader_uniform_list().size()==4 and People.Weave.get_shader_uniform_list().size()==4,"shader contracts")
	attacks()
	cast_check()
	hero_check()
	look_check()
	freight()
	jobs()
	ck(People._cloth_cache.size()<=56,"bounded immutable cloth library")
	print("People813 models=",models," tests=",checks," failures=",failures)
	await process_frame
	quit(1 if failures>0 else 0)
