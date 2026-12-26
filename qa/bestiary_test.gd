extends SceneTree
# Headless integration check. Never touch a normal profile or an existing save.
const Catalog=preload("res://bestiary/catalog.gd")
const Hits=preload("res://bestiary/hits.gd")
const FIELD=Vector2(420,-444)
var g
var failures=0
var checks=0
var signatures={}

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=24:printerr("FAIL ",label)
	return ok

func inspect_model(key):
	var a=Catalog.actor(key)
	var b=Catalog.actor(key)
	a.setup(key)
	b.setup(key)
	ck(a!=b and a.rig.keys()==b.rig.keys() and a.rig.size()>1,key+" second instance")
	ck(is_finite(a.tag_height) and a.tag_height>0. and b.tag_height>0.,key+" height")
	var geometry=[]
	var pose={}
	for name in a.rig:
		var part=a.rig[name]
		var copy=b.rig[name]
		ck(part!=copy and part.transform.is_finite() and copy.transform.is_finite(),key+" "+name)
		pose[name]=copy.transform
		if not part is MeshInstance3D:continue
		if not ck(part.mesh!=null and copy.mesh==part.mesh and part.mesh.get_surface_count()>0,key+" mesh "+name):continue
		var vertices=part.mesh.get_faces()
		ck(vertices.size()>=3 and vertices.size()%3==0 and part.mesh.get_aabb().has_surface(),key+" triangles "+name)
		geometry.append(hash(vertices))
	var signature=hash(geometry)
	ck(not geometry.is_empty() and not signatures.has(signature),key+" geometry shared with "+signatures.get(signature,""))
	signatures[signature]=key
	a.pose(.10,true,.5)
	for name in b.rig:ck(b.rig[name].transform==pose[name],key+" pose isolation")
	for step in 12:
		a.pose(.053,step<8,float(step)/12.)
		b.pose(.041,step>=6,1.-float(step)/12.)
	for name in a.rig:
		ck(a.rig[name].transform.is_finite() and b.rig[name].transform.is_finite(),key+" animated "+name)
	a.free()
	b.free()

func catalog_test():
	var names={}
	var drops={}
	var ranks={"Normal":0,"Elite":0,"Boss":0}
	var kinds={}
	for group in Catalog.GROUPS:ck(group.LIST.size()==25,"25 entries per group")
	for i in 100:
		var key=Catalog.id(i)
		var data=Catalog.row(key)
		ck(key=="hw%03d"%(i+1) and Catalog.matches(key) and Catalog.index_of(key)==i,key+" ID")
		if not ck(data.size()==9,key+" data"):continue
		ck(not data[0].is_empty() and not names.has(data[0]) and g.Names[key]==data[0],key+" name "+data[0])
		ck(not data[6].is_empty() and not drops.has(data[6]),key+" drop "+data[6])
		ck(data[2] in Catalog.ZONE and data[3] in range(1,11) and data[4] in Catalog.HINT and data[4] in Hits.WINDOWS,key+" habitat and attack")
		ck(Catalog.stats(key)==g.battle.combat_stats[key] and Catalog.stats(key).all(func(x):return x>0),key+" combat registration")
		ck((key in g.battle.MAJOR)==(Catalog.rank(key)=="Boss"),key+" boss flag")
		names[data[0]]=true
		drops[data[6]]=true
		kinds[data[4]]=true
		ranks[Catalog.rank(key)]+=1
		inspect_model(key)
	ck(names.size()==100 and drops.size()==100 and signatures.size()==100 and kinds.size()==10,"catalog totals")
	ck(ranks=={"Normal":72,"Elite":20,"Boss":8},"rank totals")
	for bad in ["","wolf","hw000","hw101","hw-01","hw1","hw1000"]:ck(not Catalog.matches(bad),"invalid "+bad)
	var old={"slime":"Quellschleim","wolf":"Waldwolf","boss":"Risswächter","skeleton":"Knochenwache","titan":"Ewiger Titan","dragon":"Sternendrache","goblin":"Goblin"}
	for key in old:ck(g.Names.get(key)==old[key] and g.battle.combat_stats.has(key),"original "+key)

func biome_test():
	var rng=RandomNumberGenerator.new()
	rng.seed=860100
	var seen={}
	# Sample the far end of each compass sector where the tier cap has lifted.
	for i in 8:
		var point=Vector2.from_angle(PI*i/4.)*718.
		var zone=Catalog.SECTORS[i]
		ck(Catalog.habitat(point)==zone,"sector "+zone)
		for j in 384:
			var key=Catalog.pick(point,j%2==0,rng)
			if not Catalog.matches(key):continue
			ck(Catalog.row(key)[2]==zone,key+" outside "+zone)
			seen[key]=true
	for i in 100:ck(seen.has(Catalog.id(i)),Catalog.id(i)+" missing from rolls")
	for p in [Vector2(0,125),Vector2(0,-125)]:
		for j in 64:
			var key=Catalog.pick(p,j%2==0,rng)
			if Catalog.matches(key):ck(Catalog.row(key)[3]<=2 and Catalog.rank(key)=="Normal","starter difficulty")
	print("Bestiary rolls=",seen.size()," distinct models=",signatures.size())

func shelter_test():
	var wild=g.wild86
	for point in [g.START,Vector2(-72,72),Vector2(105,20)]:
		g.a=point
		ck(wild.safe(point),"city shelter")
		wild.scout()
		var count=g.units.size()
		wild.lure(Catalog.id(99))
		ck(g.units.size()==count and not g.units.any(func(u):return u.has("lured")),"cannot lure in city")
		for enemy in g.units:
			# Neutral household sentries may patrol inside the settlement.
			ck((g.battle._defender(enemy) or not wild.safe(enemy.p)) and not g.battle._hostile(enemy),"safe city "+enemy.id)
	g.battle.spawn(Catalog.id(0),g.START)
	ck(not wild.safe(g.units.back().p),"spawn relocation")

func combat_test():
	g.a=FIELD
	g.yaw=0.
	if not ck(g.passable(FIELD) and not g.wild86.safe(FIELD),"outdoor fixture"):return
	var battle=g.battle
	var old_kills=g.s.kill
	var slime_count=g.s.slime
	var wolf_count=g.s.wolf
	for i in Catalog.count():
		var key=Catalog.id(i)
		g.a=FIELD
		g.wild86.lure(key)
		var foes=g.units.filter(func(u):return u.has("lured"))
		if not ck(foes.size()==1 and foes[0].id==key,key+" single lure"):return
		var u=foes[0]
		var is_slime=Catalog.row(key)[1]=="Schleime"
		if Catalog.extras.has(key):is_slime=Catalog.extras[key].get("family","other")=="slime"
		if is_slime:slime_count+=1
		elif Catalog.row(key)[1]=="Wölfe":wolf_count+=1
		ck(battle._hostile(u) and not g.wild86.safe(u.p) and u.anger and u.hp==battle.Threat.health(Catalog.stats(key)[0],battle.Threat.profile(key)),key+" hostile")
		ck(u.species==Catalog.row(key) and u.tag_y>0. and u.ob in g.actor_pool,key+" actor")
		var before=g.s.hp
		# Stand in reach at the start, then dodge perpendicular to the recorded aim.
		var dir=u.p.direction_to(FIELD)
		g.a=u.p+dir*(2.5 if u.species[4]=="ring" else 1.25)
		battle._warn(u)
		if not ck(u.warning!=null and u.warning.visible and u.wind>0. and u.move_name==u.species[4],key+" warning"):return
		ck(Hits.contains(u,g.a),key+" aimed area")
		if u.move_name=="rain":ck(u.stars.size()==2 and Hits.contains(u,u.stars[0]) and Hits.contains(u,u.stars[1]),key+" satellites")
		if u.move_name=="ring":ck(not Hits.contains(u,u.aim),key+" safe center")
		if u.move_name=="fan":ck(not Hits.contains(u,u.p-dir),key+" safe rear")
		g.a=FIELD+dir.orthogonal()*9.
		ck(not Hits.contains(u,g.a),key+" dodge")
		battle._strike(u)
		if u.move_name=="twin":
			ck(u.repeat_move and u.wind>0.,key+" second warning")
			battle._strike(u)
		ck(g.s.hp==before and u.wind==0. and not u.warning.visible and u.strike>0.,key+" missed attack")
		ck(not g.wild86.safe(u.p) and g.passable(u.p),key+" legal landing")
		g.a=FIELD
		battle._damage(u,999999,g.GOLD)
		ck(u.hp==0 and not battle._hostile(u) and not u.ob.visible and g.s.trophies.get(key)==1,key+" defeat")
		battle._damage(u,999999,g.GOLD)
		ck(g.s.trophies.get(key)==1 and g.s.kill==old_kills+i+1,key+" no double reward")
		if i%10==9:await process_frame
	ck(g.s.trophies.size()==Catalog.count() and g.s.kill==old_kills+Catalog.count(),"all trophies")
	ck(g.s.slime==slime_count and g.s.wolf==wolf_count and g.s.boss==0,"Mira credits slimes and wolves only")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		printerr("Needs an isolated temporary XDG_DATA_HOME")
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		printerr("Refusing to overwrite an existing profile")
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	catalog_test()
	biome_test()
	shelter_test()
	await combat_test()
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	for i in Catalog.count():ck(g.s.trophies.get(Catalog.id(i))==1,"persisted "+Catalog.id(i))
	ck(not g.units.any(func(u):return u.has("lured")),"no stale lure")
	print("Bestiary checks=",checks," failures=",failures)
	for sound in g.soundbanks:sound.stop()
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
