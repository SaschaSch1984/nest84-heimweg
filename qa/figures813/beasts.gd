extends SceneTree
# Standard Godot 4.8. Real actors, then an isolated central save round trip.
const B=preload("res://figures813/beasts.gd")
const C=preload("res://bestiary/catalog.gd")
const A=preload("res://actors.gd")
const Base=preload("res://bestiary/base.gd")
var checks:=0
var failures:=0
var forms:=0
var g
func _initialize():call_deferred("_run")

func ck(valid,label:String):
	checks+=1
	if not valid:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
	return valid

func snapshot(a):
	var s=[]
	for k in a.rig.keys():s.append(a.rig[k].transform)
	return s

func compare(a,s):
	var i:=0
	for k in a.rig.keys():
		var tr:Transform3D=a.rig[k].transform
		if not tr.is_finite() or not tr.is_equal_approx(s[i]):return false
		i+=1
	return true

func probe(a,id:String,driver):
	var ctx={"entity_id":"trial."+id,"rival":true,"rival_rank":3,"scar":true,"broken":true,
		"wound":.67,"mode":"flee","pace":.97,"phase":1.1,"clock":2.4,"attack":0.}
	ck(B.handles(a) and B.stride(a)>.5 and B.stride(a)<4.,"stride "+id)
	var base:Transform3D=a.transform
	a.pose(.21,true,0.)
	var stock=snapshot(a)
	var old_phase:float=a.step
	driver.update(a,.03,ctx)
	ck(a.transform==base and is_equal_approx(a.step,old_phase),"actor root and phase "+id)
	ck(not compare(a,stock),"visible motion "+id)
	ck(is_instance_valid(driver._stamp),"shoulder surface "+id)
	if is_instance_valid(driver._stamp):
		ck(driver._stamp.mesh==driver._stamp.get_parent().mesh,"shared geometry "+id)
		ck(driver._stamp.material_override.get_shader_parameter("rank")==3,"rank "+id)
	var posed=snapshot(a)
	for i in 4:driver.update(a,0.,ctx)
	ck(compare(a,posed),"no accumulation "+id)
	driver.detach()
	ck(compare(a,stock),"restored "+id)
	ctx.attack=.5
	a.pose(.026,true,.5)
	stock=snapshot(a)
	driver.update(a,.026,ctx)
	ck(compare(a,stock),"strike priority "+id)
	ctx.lod=2
	ctx.attack=0.
	ctx.reduced=true
	a.pose(.2,true,0.)
	driver.update(a,.2,ctx)
	ck(not is_instance_valid(driver._stamp) or not driver._stamp.visible,"distant "+id)
	ctx.rival=false
	driver.update(a,.1,ctx)
	ck(not is_instance_valid(driver._stamp),"cleanup "+id)
	driver.detach()

func matrix():
	var driver=B.new()
	for i in range(1,101):
		var id="hw%03d"%i
		var a=C.actor(id)
		a.setup(id)
		probe(a,id,driver)
		for p in C.Eco.profiles(id):
			var form=C.Eco.full(id,p)
			a.change_form(form)
			probe(a,form,driver)
			forms+=1
		a.free()
		Base.stored.clear()
	for k in B.OLD:
		var a=A.new()
		a.setup(k)
		probe(a,k,driver)
		a.free()
	ck(forms==448,"every form")

func body():
	var d=B.new()
	var a=C.actor("hw001")
	var b=C.actor("hw001")
	a.setup("hw001")
	b.setup("hw001")
	var old=snapshot(b)
	var original=b.rig.belly.mesh.surface_get_material(0)
	var ctx={"pace":1.,"phase":0.,"clock":0.,"entity_id":"mark","rival":true,"rival_rank":3}
	var hi:=0.
	var lo:=1.
	for i in 120:
		ctx.phase=float(i)/120.*TAU
		a.pose(.016,true,0.)
		d.update(a,.016,ctx)
		ck(is_equal_approx(a.body.scale.x*a.body.scale.y*a.body.scale.z,1.),"preserved volume")
		hi=maxf(hi,a.body.position.y)
		lo=minf(lo,a.body.scale.y)
	ck(hi>.15 and lo<.91,"jump and compression")
	ctx.pace=0.
	a.pose(.06,false,0.)
	d.update(a,.06,ctx)
	ck(d._residual>.01 and a.body.scale.y<1.,"landing recoil")
	ck(compare(b,old) and b.rig.belly.get_child_count()==0 and b.rig.belly.mesh.surface_get_material(0)==original,"other slime unaffected")
	var stamp=d._stamp
	ctx.lod=2
	d.update(a,.025,ctx)
	ck(d._coverage>0. and d._coverage<1.,"gradual fade")
	d.update(a,.2,ctx)
	ck(not stamp.visible,"distant marker off")
	ctx.lod=0
	ctx.teleport=true
	d.update(a,.016,ctx)
	ck(d._stamp==stamp and stamp.visible and d._residual==0.,"reused marker and reset after teleport")
	d.detach()
	a.free()
	b.free()
	var quick=C.actor("hw051")
	var heavy=C.actor("hw059")
	quick.setup("hw051")
	heavy.setup("hw059")
	ck(B.stride(quick)<B.stride(heavy)*.65,"goblin and orc")
	quick.free()
	heavy.free()

func mark(u):
	var a=u.ob
	var f=g.fauna
	var pos=g.a
	g.a=u.p+Vector2(3,0)
	f._weather()
	a.pose(.075,false,0.)
	f.views.pose(u,.075)
	var d=a.figures813._style
	var shape=[]
	if ck(is_instance_valid(d._stamp),"persistent marker"):
		ck(d._stamp.visible and a.find_child("RivalKerbe813",true,false)==d._stamp,"integrated presentation")
		var mat=d._stamp.material_override
		for k in ["sign_x","rank","anchor","bounds","plated"]:shape.append(mat.get_shader_parameter(k))
	g.a=pos
	return shape

# Optional portrait of the existing animal, before and after the central save.
# This changes only the QA camera and the temporary scene's visibility flags.
var record
func photograph(u):
	var out=OS.get_environment("RIVAL_CAPTURE")
	if out.is_empty():return
	if record==null:
		record=load(OS.get_environment("CAPTURE_SCRIPT")).new()
		record.begin(out,640,420)
	var a=u.ob
	var old=[g.cam.global_transform,g.cam.fov,a.visible,g.hero.visible]
	a.visible=true
	g.hero.visible=false
	var part=a.rig.belly
	var box=part.mesh.get_aabb()
	var center:Vector3=part.global_transform*box.get_center()
	var axes=part.global_basis.orthonormalized()
	var radius=maxf(.15,part.global_basis.x.length()*box.size.x*.5)
	g.cam.fov=31.
	g.cam.global_position=center+axes*Vector3(.32,1.35,-5.7)*radius
	g.cam.look_at(center+Vector3.UP*.13*radius,Vector3.UP)
	record.frame(g.cam,{"range":21.,"time":0.})
	g.cam.global_transform=old[0]
	g.cam.fov=old[1]
	a.visible=old[2]
	g.hero.visible=old[3]

func reload_rival():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var f=g.fauna
	var found=g.units.filter(func(u):return u.has("fauna_id") and u.id=="hw001" and u.form=="hw001" and u.biome=="schlund")
	if not ck(found.size()>=2,"natural pair in Feuertiegel"):return
	var u=found[0]
	var uid=u.fauna_id
	ck(f.player_down(u,true).is_empty() and not f.animals.describe(uid).rival,"rescued player")
	ck(g.battle.wild_hurt(u,ceili(u.maxhp*.70)) and u.hp>0,"injury through combat")
	var hp=u.hp
	ck(f.player_down(u,false).rank==1,"existing rival transition")
	var roster=f.animals.export_state()
	var state=mark(u)
	photograph(u)
	ck(f.animals.export_state()==roster and u.hp==hp,"presentation leaves gameplay untouched")
	ck(g.save_game(),"central save")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.wild86.scout()
	if ck(uid in f.live,"same individual"):
		u=f.live[uid]
		ck(u.hp==hp and f.animals.describe(uid).broken,"persistent wound")
		ck(f.animals.describe(uid).rival_rank==1 and mark(u)==state,"same scar and rank")
		photograph(u)
	if record:record.finish()
	g.started=false
	g.queue_free()
	await process_frame

func _run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	matrix()
	body()
	await reload_rival()
	print("Beasts813 checks=",checks," forms=",forms," legacy=",B.OLD.size()," failures=",failures)
	quit(1 if failures>0 else 0)
