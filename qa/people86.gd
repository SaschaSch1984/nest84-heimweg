extends SceneTree
# Eigene temporäre Spielfigur, niemals einen vorhandenen Spielstand öffnen.
var g
var a
var p
var checks=0
var failures=0
func ck(value,detail):
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL ",detail)
func _initialize():call_deferred("run")
func _start(slot):
	if not g.inspect_slot(slot).is_empty():
		quit(3)
		return
	g.choose_slot(slot)
	await g.begin(1)
	g.set_process(false)
	g.optsound=false
	g.s.fx=false
	g.show_screen("")
	a=g.life86
	p=g.worldbook.people
func _autonomous():
	ck(not a.running() and not a.quay.office.visible,"no free office")
	ck(g.npcs.has("poststeg") and g.passable(g.npcs.poststeg.p),"reachable")
	ck(not a.book() and not a.book(true),"closed")
	var market={}
	for step in 120:
		g.clockwork.advance(1.)
		for r in p.folk:
			if r.aim86>10:market[r.aim86]=true
		if a.running():break
	print("Kontor Tag ",a.d.founded,", Bootsfahrten ",a.d.boats,", Landwege ",a.d.roads,", Ausfälle ",a.d.cancelled)
	ck(a.running() and a.d.boats==3 and a.d.own==0,"autonomous ferry")
	ck(a.quay.office.visible and g.npcs.poststeg.title=="Auen & Lenz","visible office")
	ck(market.size()>1,"citizens trade in new town")
	ck(g.worldbook.d.journal.any(func(entry):return entry[1]=="Auen & Lenz"),"journal")
	g.s.weather=3
	var wallet=g.s.coins
	ck(a.fare()==0 and not a.can_escort() and not a.book() and g.s.coins==wallet,"storm")
	g.s.weather=1
	ck(a.fare()==13 and a.duration()==3.,"rain fare")
	g.s.weather=0
	g.s.coins=3
	ck(not a.book() and g.s.coins==3,"insufficient funds")
	g.s.coins=wallet
	ck(a.book() and g.s.coins==wallet-10,"paid fare")
	ck(a.book(true) and not a.book(true) and a.fare()==9,"one escort per day")
	g.clockwork.advance(24.)
	g.s.weather=0
	ck(a.can_escort(),"new escort day")
	var state=a.d.duplicate(true)
	var folk=p.folk.duplicate(true)
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.life86.d==state and g.worldbook.people.folk==folk,"post and stock persisted")
	ck(g.life86.quay.office.visible,"office persisted")
	g.s.weather=0
	g.routes86.open("haven")
	ck(g.routes86.ready(4)=="","town boarding")
	var time=g.routes86.dayhour()
	g.routes86.ride(4)
	ck(g.a.distance_to(g.landscape.SITES.haven)<10. and g.routes86.dayhour()==time+2.,"ride arrives in Haven")
	ck("haven" in g.s.ways,"unlocked")
func _actions():
	a.act("visit")
	for k in 540:
		g._process(.068)
		if g.route.is_empty():break
	ck(g.near=="poststeg","walk from South Road to quay")
	g.interact()
	ck(g.menu=="worldbook" and g.worldbook.page=="post","desk opens")
	var wallet=g.s.coins
	g.s.weather=3
	a.arrive()
	ck(a.d.service.route==2,"storm forces return")
	a.act("pay")
	ck(g.s.coins==wallet,"no wasted coins")
	g.s.metal=0
	a.act("repair")
	ck(a.d.service.route==2,"has to bring ore")
	g.s.metal=1
	a.act("repair")
	ck(g.s.metal==0 and a.d.service.route==1 and g.routes86.d.bridge==g.s.day,"reinforced road")
	a.d.allocation.sealed=true
	a.d.allocation.letter="Die Urkunde bleibt bei mir."
	g.hud.action("life86:pick")
	var id=a.d.order.dest
	ck(a.addressed(id),"recipient")
	a.act("pick")
	var order=a.d.order.duplicate(true)
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(a.d.order==order,"package persisted")
	g.a=g.npcs[p.key(id)].p
	g.near=p.key(id)
	g.interact()
	ck(g.story.options.any(func(x):return x[1]=="life86:deliver"),"delivery dialog")
	g.story.act("life86:deliver")
	a.act("deliver")
	ck(g.s.coins==wallet+7 and a.d.own==1 and not a.addressed(id),"reward once")
	ck(p.folk[id].private_letter==order.letter and not p.remark(id).contains(order.letter),"sealed contents never become gossip")
	g.clockwork.advance(2.)
	ck(a.d.roads==1 and a.d.flour==1,"road shipment")
	g.clockwork.advance(22.)
	g.a=g.npcs.poststeg.p
	a.act("pick")
	id=a.d.order.dest
	var initial=p.folk[id].trust
	g.clockwork.advance(48.)
	ck(a.d.failed==1 and not a.addressed(id) and p.folk[id].trust==initial-3,"overdue")
func _bargain():
	g.a=g.npcs.citizen0.p
	p.focus=0
	var baker=p.folk[0]
	var purse=g.s.coins
	g.hud.action("life86:person")
	ck(a.person and g.worldbook.page=="post","individual")
	g.hud.action("life86:deal")
	var wage=p.reward(0)
	ck(wage>9 and wage<14,"counter offer")
	g.hud.action("life86:help")
	ck(baker.contract==1,"contract")
	g.hud.action("life86:help")
	ck(g.s.coins==purse+wage and baker.pay==0,"paid once")
	ck(baker.ear.contains(g.s.name),"memory")
	var peer=p.folk[1]
	peer.aim86=9
	baker.aim86=9
	p.settle(6)
	ck(peer.source==0 and peer.ear==baker.ear,"witness relays news")
	p.focus=1
	g.a=g.npcs.citizen1.p
	peer.trust=-7
	g.hud.action("life86:deal")
	ck(p.reward(1)==9,"refusal")
	g.a=g.npcs.poststeg.p
	a.act("pay")
	ck(a.d.service.route==0 and g.s.coins==purse+wage-3,"paid voyage")
	g.clockwork.advance(2.)
	ck(a.d.boats==1 and a.d.capital==2,"first savings")
	p.folk[4].energy=1
	g.clockwork.advance(3.)
	ck(a.d.service.route==3 and p.folk[4].task=="Ruhe","autonomous rest")
	for i in 17:
		ck(p.folk[i].production>=0 and p.folk[i].today.size()<=5,"bounded daily state "+str(i))
	g.clockwork.advance(16.)
	g.s.weather=2
	g.s.weather_epoch=3.5
	a.arrive()
	var skipped=a.d.cancelled
	g.clockwork.advance(5.)
	ck(g.s.weather==4 and a.d.cancelled==skipped+1,"storm completely inside one skip")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await _start(1)
	await _autonomous()
	g.to_title()
	await _start(2)
	await _actions()
	g.to_title()
	await _start(3)
	await _bargain()
	print("People 0.8.6 checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
