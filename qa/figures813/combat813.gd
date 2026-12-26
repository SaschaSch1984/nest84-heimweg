extends SceneTree
# Original 0.8.12 hero attack jobs and enemy warning clocks in a real world.
var g
var checks:=0
var bad:=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		bad+=1
		if bad<=14:printerr("FAIL ",label)
	return ok

func fight():
	var b=g.battle
	var f=g.fauna
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	f.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var wild=g.units.filter(func(x):return x.has("pack86"))
	ck(wild.size()<=24 and f.live.size()<=wild.size(),"natural cap")
	var duel=[]
	for v in wild:
		if not v.has("fauna_id") or not v.has("species") or v.species[4] not in ["bite","slam","fan"]:continue
		if v.hp<=30 or v.id in b.MAJOR:continue
		var point=g.freepoint(v.p+Vector2.RIGHT*1.30)
		if point.distance_to(v.p)>1.35 or point.distance_to(v.p)<1. or g.wild86.safe(point):continue
		if wild.any(func(x):return x!=v and x.p.distance_to(point)<10.):continue
		duel.append([v,point])
	print("Candidates ",duel.map(func(row):return [row[0].form,row[0].pack86,row[0].hp]))
	if not ck(not duel.is_empty(),"ordinary open melee"):return
	var u=duel[0][0]
	g.a=duel[0][1]
	g.hero.position=g.v3(g.a)
	g.face=g.a.direction_to(u.p)
	g.hero.rotation.y=g.angle(g.face)
	var uid=u.fauna_id
	var initial=g.s.hp
	var starting=u.hp
	var blows=b.blows_taken
	var earned=b.hits
	var gone=g.s.kill
	var worn=g.s.worn.duplicate(true)
	var method=u.species[4]
	var timing=b.BestiaryHits.WINDOWS[method]
	var actor=u.ob
	var driver=actor.figures813
	var placed=u.p
	ck(driver._beast and g.s.worn.has("offhand"),"wild model and starting sword/shield")
	# Let the original AI initiate its own attack. Do not assign health, time,
	# anger, warning state, positions of enemies or encounter slots.
	for _i in 60:
		b.tick(1./60.)
		if u.wind>0.:break
	if not ck(u.wind>0. and u.warning!=null and u.warning.visible,"AI begins warning"):return
	ck(u.move_name==method and is_equal_approx(u.r,timing[0]) and is_equal_approx(u.duration,timing[1]),"existing timing and radius")
	ck(b.BestiaryHits.contains(u,g.a) and not b.BestiaryHits.contains(u,u.p+Vector2.RIGHT*18.),"actual warning area")
	var warning=u.warning
	var mesh=u.warning.mesh
	var marker:Transform3D=u.warning.global_transform
	var aim=u.aim
	var count=driver.poses
	var phase=driver.phase()
	var remaining=u.wind-.001
	while remaining>.000001:
		var dt=minf(1./60.,remaining)
		b.tick(dt)
		f.views.pose(u,dt)
		remaining-=dt
		ck(u.wind>0. and u.warning==warning and warning.visible and warning.mesh==mesh and warning.global_transform==marker and aim==u.aim,"stable warning")
		ck(u.p==placed and actor.position==g.v3(u.p) and actor.body.transform.is_finite(),"presentation in place")
		ck(g.s.hp==initial and b.blows_taken==blows,"no early impact")
	ck(driver.poses>count+2 and driver.phase()==phase,"breathing with planted support")
	b.tick(.002)
	if not ck(g.s.hp<initial and b.blows_taken==blows+1 and u.hp==starting,"one hostile contact"):return
	ck(u.wind<=0. and not warning.visible and is_equal_approx(u.strike,.32),"recovery and original pose clock")
	g.face=g.a.direction_to(u.p)
	b.attack()
	if not ck(b.jobs.size()==1 and b.jobs[0].kind=="melee810","existing melee job"):return
	var wait=b.jobs[0].wait
	var job=b.jobs[0]
	ck(wait>0. and is_equal_approx(wait,.30*job.contact/b.swing_speed),"hero contact clock")
	b.tick(wait-.001)
	ck(u.hp==starting and b.hits==earned and not b.jobs.is_empty(),"no early sword damage")
	b.tick(.002)
	if not ck(u.hp>0 and u.hp<starting and b.hits==earned+1 and b.jobs.is_empty(),"one hero contact"):return
	var injured=u.hp
	var injury=1.-float(u.hp)/u.maxhp
	var visual=f.animals.visual_state(uid)
	ck(is_equal_approx(injury,visual.wound) and is_equal_approx(driver._data.wound,injury),"same displayed wound")
	ck(u.has("recoil810") and u.p==placed,"recoil is visual")
	for _j in 13:b.tick(1./60.)
	ck(not u.has("recoil810") and u.hp==injured and b.hits==earned+1 and b.blows_taken==blows+1,"both recover without extra hits")
	ck(driver._style._injury>0. and f.views.identity(u).entity_id==uid and u.p==placed,"pose and identity")
	ck(worn==g.s.worn and gone==g.s.kill and g.units.filter(func(x):return x.has("pack86"))==wild,"state, gear and roster")
	print("Wild melee ",u.form," at ",u.pack86," ",method," warning=",timing[1]," sword=",wait," HP ",initial," -> ",g.s.hp," foe ",starting," -> ",injured)

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	fight()
	g.started=false
	g.queue_free()
	await process_frame
	print("Combat813 checks=",checks," failures=",bad)
	quit(1 if bad>0 else 0)
