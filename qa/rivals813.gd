extends SceneTree
var checks=0
var failures=0
var g
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
	return ok
func _initialize():call_deferred("run")

func shot(label):
	if DisplayServer.get_name()=="headless" or OS.get_environment("SHOTS")=="":return
	g.msgtime=0.
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+label+".png")==OK,"screenshot")

func restart():
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.wild86.scout()

func observe():
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.rivals813.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var m=g.rivals813
	var f=g.fauna
	var b=g.battle
	g.press813.open(1)
	await shot("rivals813-laufbahnen")
	g.show_screen("")
	var ids=[]
	for u in f.live.values():
		if u.id=="hw001":ids.append(u.fauna_id)
	if not ck(ids.size()>=2,"real slimes"):return
	var id=ids.front()
	var u=f.live[id]
	var coins=g.s.coins
	var ep=g.s.xp
	g.a=u.p+Vector2.RIGHT*1.35
	b._damage(u,roundi(u.maxhp*.74),g.GOLD,1)
	if not ck(id in m.cache and u.hp>0,"hurt survivor"):return
	m.tick(.25)
	ck(f.evade(u),"flight overrides aggro")
	ck(m.book.records.is_empty(),"no instant mark")
	g.a=u.p+Vector2.RIGHT*6
	m.tick(1.)
	if not ck(id in m.book.records,"remember injured individual"):return
	ck(f.animals.describe(id).rival and m.book.records[id].last_style==1,"one memory")
	ck(is_equal_approx(m.incoming(u,1),1.),"learns after escape")
	ck(g.s.coins==coins and g.s.xp==ep,"escape has no reward")
	ck(g.save_game(),"save escape")
	await restart()
	if not ck(id in m.book.records and id in f.live,"same individual after load"):return
	u=f.live[id]
	ck(is_equal_approx(m.incoming(u,1),1.),"no immediate counter by reload")
	for day in 8:
		g.a=Vector2(470,0)
		g.wild86.scout()
		g.s.day+=1
		m.dawn(g.s.day)
		g.a=Vector2(-300,0)
		g.wild86.scout()
		if f.live.has(id):break
	if not ck(f.live.has(id),"same species returned naturally"):return
	u=f.live[id]
	ck(is_equal_approx(m.incoming(u,1),.76),"adaptive deflection")
	ck(is_equal_approx(m.incoming(u,0),1.),"switch element")
	u.fragile=2.
	ck(is_equal_approx(m.incoming(u,1),1.),"fragility dispels counter")
	u.fragile=0.
	m.selected=id
	g.press813.open(1)
	m.act("riv813:hunt")
	await shot("rivals813-spuren")
	var reward=m.book.records[id].bounty
	ck(reward>0,"bounty accepted")
	g.show_screen("")
	g.a=u.p+Vector2.RIGHT*1.35
	b._damage(u,9999,g.GOLD)
	if not ck(m.book.records[id].state=="fallen","kill registered"):return
	coins=g.s.coins
	ck(g.save_game(),"unclaimed reward")
	await restart()
	m.selected=id
	g.press813.open(1)
	m.act("riv813:claim")
	ck(g.s.coins==coins and m.book.records[id].state=="fallen","no remote payout")
	g.show_screen("")
	g.enter("gilde")
	g.a=g.npcs.mira.p
	g.press813.open(1)
	m.selected=id
	g.saving=true
	m.act("riv813:claim")
	g.saving=false
	ck(g.s.coins==coins and m.book.records[id].state=="fallen","rollback failed payout")
	m.act("riv813:claim")
	m.act("riv813:claim")
	ck(g.s.coins==coins+reward and m.book.records[id].state=="paid","exactly one bounty")
	await restart()
	ck(g.s.coins==coins+reward and m.book.records[id].state=="paid","saved once")
	g.leave()
	g.wild86.scout()
	if not ck(not f.live.is_empty(),"further animals"):return
	u=f.live.values().front()
	id=u.fauna_id
	g.a=u.p+Vector2.DOWN*1.35
	ck(f.player_down(u,true).is_empty() and not m.book.records.has(id),"rescued")
	f.player_down(u,false)
	if not ck(m.book.records.has(id),"player down"):return
	g.s.day+=42
	m.dawn(g.s.day)
	ck(m.book.records[id].stage>=3 and f.power(u)>=1.2,"career strength")
	u.hp=maxi(1,roundi(u.maxhp*.25))
	f.hurt(u)
	g.press813.open(1)
	m.act("riv813:hunt")
	await shot("rivals813-entscheidung")
	m.act("riv813:pact")
	ck(m.book.records[id].state=="hunt","no accidental truce")
	m.act("riv813:pact")
	ck(m.book.records[id].state=="pact" and m.book.records[id].bounty==0 and not b._hostile(u),"mercy overrides bounty")
	g.s.coins=100
	m.act("riv813:ally")
	m.act("riv813:ally")
	m.act("riv813:ally")
	m.act("riv813:ally")
	ck(g.s.coins==76 and m.book.records[id].state=="ally" and not b._hostile(u),"single ally purchase")
	await restart()
	ck(m.book.records[id].state=="ally" and g.s.coins==76,"permanent alliance")
	ck(f.live.size()<=24,"budget")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	await observe()
	await camp()
	print("RIVALS813 ",checks," checks, ",failures," failures")
	quit(int(failures>0))

func camp():
	var m=g.rivals813
	var f=g.fauna
	var b=g.battle
	var u=null
	# Rotate normal watches without placing a single extra actor.
	for day in 8:
		g.a=Vector2(235,36) if day%2==0 else Vector2(102,-192)
		g.s.day+=1
		g.wild86.scout()
		for q in f.live.values():
			if m.line_of(q.id) in ["goblin","orc","guard","clan"] and q.hp>0 and not m.book.records.has(q.fauna_id):
				u=q
				break
		if u!=null:break
	if not ck(u!=null,"real eligible leader"):return
	var id=u.fauna_id
	g.a=u.p+Vector2.RIGHT*1.35
	for arg in ["test_feeding","lured","preview","practice"]:
		u[arg]=true
		ck(is_equal_approx(m.incoming(u,3),1.) and not u.has("styles813"),"excluded "+arg)
		u.erase(arg)
	b._damage(u,1,g.GOLD,3)
	f.player_down(u,false)
	if not ck(m.book.records.has(id),"leader recorded"):return
	g.s.day+=44
	g.press813.dawn(g.s.day)
	var d=m.book.records[id]
	if not ck(d.stage==3 and d.oath and d.clan!="","clan occupied a real site"):return
	var who=d.name
	var owned=func():return g.frontier813.d.sites.any(func(s):return s.leader==who)
	ck(owned.call(),"owns exactly one site")
	g.press813.open(1)
	m.act("riv813:hunt")
	u.hp=maxi(1,roundi(u.maxhp*.27))
	f.hurt(u)
	await shot("rivals813-sippe")
	var news=g.press813.d.news.duplicate(true)
	g.saving=true
	m.act("riv813:pact")
	m.act("riv813:pact")
	g.saving=false
	ck(owned.call() and g.press813.d.news==news and m.book.records[id].state=="hunt" and b._hostile(u),"atomic rollback of three records")
	m.act("riv813:pact")
	m.act("riv813:pact")
	ck(not b._hostile(u) and not owned.call(),"truce breaks siege")
	d=m.book.records[id]
	m.dawn(g.s.day+6)
	ck(d.state=="pact","seven full days")
	g.s.day+=7
	m.dawn(g.s.day)
	ck(d.state=="hunt" and owned.call() and b._hostile(u),"hostility restored after truce")
	m.act("riv813:hunt")
	g.show_screen("")
	var coins=g.s.coins
	var ep=g.s.xp
	ck(b.wild_hurt(u,999999,"wildlife"),"wildlife defeat")
	ck(not owned.call() and d.state=="lost" and d.bounty==0,"no active clan or bounty")
	g.press813.open(1)
	m.act("riv813:claim")
	ck(g.s.coins==coins and g.s.xp==ep,"no credits")
	ck(g.save_game(),"save clan outcome")
	await restart()
	ck(m.book.records[id].state=="lost" and not owned.call(),"outcome persists")
	ck(var_to_bytes(m.book).size()<50000,"small state")
	g.s.rivals813={"v":2,"records":{},"test":"leave alone"}
	m.init_save()
	ck(not m.enabled and g.s.rivals813.test=="leave alone","unknown version")
	g.s.erase("rivals813")
	m.init_save()
	ck(m.enabled and g.s.rivals813.v==1 and not m.book.records.has(id),"migrate without reviving dead")
	for row in m.book.records.values():
		ck(row.bounty==0 and row.state=="hunt","no retroactive bounty")
