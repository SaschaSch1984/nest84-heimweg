extends SceneTree
# Integrated regression in an isolated profile, including partial chest and reload.
var g
var failures=0
var checks=0
func ck(flag,label):
	checks+=1
	if not flag:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
	return flag
func _initialize():call_deferred("run")
func enter(id):
	g.show_screen("")
	g.a=g.npcs[id].p
	g._process(.01)
	g.near=id
	g.interact()
func reload_game():
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
func test_chests():
	var total=0
	for k in g.npcs:
		if not k.begins_with("find86_"):continue
		total+=1
		var point=g.npcs[k].p
		var way=g.grid.get_id_path(Vector2i(g.START),Vector2i(point.round()))
		ck(g.passable(point) and way.size()>1,"reachable treasure "+k)
		for j in g.npcs:
			if j!=k and g.npcs[j].p.distance_to(point)<1.9:ck(false,"chest conflict "+k+" and "+j)
	print("chests=",total)
	ck(total==52,"52 travel chests")
	var before=g.s.coins
	enter("find86_0")
	var l=g.loot86
	if not ck(g.menu=="loot86" and l.rewards().size()>=3,"preview"):return
	ck(g.s.coins==before,"no automatic transfer")
	var bonus=l.rewards()[0][1]
	g.hud.action("loot86:take:0")
	var rest=l.rewards().duplicate(true)
	ck(before+bonus==g.s.coins and rest.size()>=2,"one stack")
	await reload_game()
	enter("find86_0")
	ck(l.rewards()==rest and g.s.coins==before+bonus,"partial save")
	g.hud.action("loot86:all")
	var taken=g.s.duplicate(true)
	enter("find86_0")
	g.hud.action("loot86:all")
	ck(l.rewards().is_empty() and taken.coins==g.s.coins and taken.metal==g.s.metal and taken.pots==g.s.pots,"no duplicate")
	enter("box")
	g.hud.action("loot86:take:2")
	ck("box" not in g.s.flags,"leave quest partially looted")
	enter("box")
	g.hud.action("loot86:all")
	ck("box" in g.s.flags and not g.available("box"),"quest and flag")
	g.s.house=true
	g.enter("haus")
	enter("chest")
	g.hud.action("loot86:all")
	g.inv.deposit(2,1)
	var old=g.inv.qty(2)
	g.hud.action("loot86:in:2")
	ck(g.inv.qty(2)==old-1 and g.s.chest_items.get(2,0)==1,"store")
	g.hud.action("loot86:out:2")
	ck(g.inv.qty(2)==old and 2 not in g.s.chest_items,"retrieve")
	g.leave()
	g.enter("d1")
	enter("chest")
	ck(g.menu!="loot86" and "d1" not in g.s.chests,"locked chest")
	for u in g.units:g.battle._damage(u,999999,g.GOLD)
	enter("chest")
	ck(g.menu=="loot86" and l.rewards().size()==5,"dungeon preview")
	g.hud.action("loot86:take:1")
	before=g.s.coins
	await reload_game()
	enter("chest")
	ck(l.rewards().size()==4 and "d1" not in g.s.chests,"dungeon partial")
	g.hud.action("loot86:all")
	ck(g.s.coins==before and "d1" in g.s.chests and g.s.lp>0,"dungeon paid once")
	g.leave()

func safe_city():
	var w=g.wild86
	for k in g.world86.DISTRICTS:ck(w.safe(g.npcs[k].p),"protected "+k)
	for i in 121:
		var p=Vector2((i%11-5)*20,(i/11-5)*12)
		ck(w.safe(p) and not w.safe(w.outside(p)),"outdoor fallback "+str(i))
	g.s.rose=-1
	g.atlas.hostility()
	for u in g.units:ck(not w.safe(u.p),"feud is outdoors "+u.id)
	g.s.rose=0
	g.atlas.hostility()
	g.a=Vector2(107,5)
	g.battle.spawn("wolf",Vector2(106.2,5))
	var u=g.units.back()
	g.battle._move(u,Vector2(104,5),2.)
	ck(not w.safe(u.p),"boundary block")
	g.a=Vector2(105,5)
	var hp=g.s.hp
	for i in 50:g.battle.tick(.05)
	ck(g.s.hp==hp and not u.anger and not g.battle._hostile(u),"shelter")
	for k in w.GOALS:ck(not w.safe(g.target(k)) and not k in g.hud.cart.PAGES[1],"no enemy map pins")
	var samples={}
	for i in 17:
		g.a=Vector2(391+i*18,-450)
		w.scout()
		var count=0
		for enemy in g.units:
			if enemy.has("cell86"):
				count+=1
				ck(not w.safe(enemy.p),"wild spawn")
				samples[enemy.id]=true
		ck(count<=24,"encounter budget")
		await process_frame
	ck(samples.size()>=2,"diverse packs")
	var who=g.units.filter(func(foe):return foe.has("pack86"))
	if ck(not who.is_empty(),"packs"):
		var token=who[0].pack86
		var location=g.a
		g.battle._damage(who[0],999999,g.GOLD)
		g.a=g.START
		w.scout()
		g.a=location
		w.scout()
		ck(not g.units.any(func(e):return e.get("pack86")==token),"no instant respawn")
	g.a=g.START
	g.s.day+=1
	w.scout()
	ck(g.s.wild_taken.is_empty(),"new watch")
func test_routes():
	var r=g.routes86
	ck(r.lore.worlds.size()==6 and r.lore.offices.size()==12 and r.towns().size()==21,"atlas and routes")
	for k in r.towns():ck(g.passable(g.freepoint(r.at(k))),"passable "+k)
	r.open("salt")
	g.hud.action("routes86:ride:1")
	ck(g.a==g.START and g.menu=="worldbook","unknown waystone")
	g.s.ways.append("salt")
	g.s.weather=1
	var before=r.dayhour()
	r.ride(1)
	if ck(g.menu=="dialog","travel interruption"):g.story.act("routes86:event:1")
	ck(g.a.distance_to(r.at("salt"))<3 and r.dayhour()>before+1 and r.d.aid==1,"help and arrive")
	r.open("start")
	g.s.rose=1
	g.s.manapass=true
	before=r.dayhour()
	r.ride(3)
	ck(g.a.distance_to(g.START)<3 and abs(r.dayhour()-before-1)<.01,"rose pass")
	r.open("salt")
	var money=g.s.coins
	r.send(0)
	r.send(1)
	ck(g.s.coins==money-4 and not r.d.parcel.is_empty(),"single courier")
	g.clockwork.advance(28)
	r.mail()
	ck(g.s.coins==money+3 and r.d.parcel.is_empty(),"one courier return")
	g.s.friends=[1]
	g.s.team=[]
	r.send(2)
	g.company.act("p:party:1")
	ck(1 not in g.s.team,"travelling companion unavailable")
	g.clockwork.advance(29)
	r.mail()
	ck(not r.occupied(1) and g.s.mate_xp[1]>=18,"companion returns")
	g.life86.d.founded=g.s.day
	g.s.weather=3
	r.open("haven")
	ck(r.ready(4)!="","boat storm")
	g.s.weather=0
	before=r.dayhour()
	r.ride(5)
	ck(g.a.distance_to(r.at("haven"))<3 and r.dayhour()==before+2 and g.life86.d.escorts==1,"real escort")
func test_case():
	var r=g.routes86
	enter("nela86")
	g.story.act("routes86:case:1")
	ck(r.d.case==1,"Nela asks")
	g.enter("gilde")
	enter("arch86")
	ck(r.d.case==2,"copy")
	g.clockwork.advance(24.)
	g.leave()
	enter("nela86")
	ck(r.d.case==3,"cooling off")
	g.story.act("routes86:case:4")
	ck(r.d.case==4,"fund")
	g.story.act("routes86:case:5")
	ck(r.d.case==5 and r.d.salary==12,"separate paid work")
	g.clockwork.advance(49.)
	ck(r.d.case==6,"contract ends")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(2)
		return
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	await test_chests()
	await safe_city()
	test_routes()
	test_case()
	ck(g.s.rank==0 and not g.s.theo_found,"voluntary rank and Theo")
	print("Valley86 checks=",checks," failures=",failures)
	for sound in g.soundbanks:sound.stop()
	for j in 6:await process_frame
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
