extends SceneTree
# Test location checks at the point of mutation, including a quote created before walking away.
var g
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		failures+=1
	return ok
func buttons():
	return g.hud.hot.map(func(row):return row[1])
func draw(label):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless" and OS.get_environment("SHOTS")!="" and label!="":
		await RenderingServer.frame_post_draw
		ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+label+".png")==OK,"capture "+label)
func wallet():
	var s=g.s
	return [s.coins,s.metal,s.forged,s.pots,s.power,s.trade,s.copies,s.bag_items,s.hw_stock,s.hw_runes,s.upgrades,s.enchanted,s.dyed,s.forge810,s.mate_gear,s.harvest,s.eggs,s.mount,s.carriage].duplicate(true)
func exercise():
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	var h=g.hud
	var bag=g.closet
	var a=g.inv
	var work=a.work
	var s=g.s
	s.coins=12000
	s.metal=99
	s.trade.fill(9)
	s.harvest=2
	s.eggs=2
	var key="hw1_sword_0_0"
	var id=a.arsenal.lookup[key]
	var field=g.START
	g.a=field
	var before=wallet()
	for j in 7:
		ck(not work.allowed(j),"no field service "+str(j))
		work.go(j)
		ck(g.track==work.destination(j) and not g.route.is_empty(),"route "+str(j))
		g.route.clear()
		ck(not work.allowed(j),"route grants no rights")
	for j in 6:
		a.practice(j)
		if a.recipes(j).size()>0:a.craft(a.recipes(j)[0])
		g.codex.forge.craft(j)
		h.action("job:open:"+str(j))
		h.action("job:learn")
	g.saga.forge.act("saga:iron:craft:5")
	g.story.act("buy")
	g.story.act("blade")
	for cmd in ["p:exchange:0","p:exchange:2","p:exchange:5","p:horse","p:car","p:cook","p:hire:0","p:train:0"]:
		g.company.act(cmd)
	g.closet.open(4)
	await draw("Werkstaetten814")
	for j in 6:ck("i:job:"+str(j) in buttons(),"browse "+str(j))
	ck("i:craft" not in buttons() and "i:train" not in buttons(),"no remote action on overview")
	h.action("i:job:0")
	await draw("Bauplan814")
	ck("i:route:0" in buttons() and "i:craft" not in buttons(),"route in place of remote crafting")
	h.action("i:craft")
	h.action("i:train")
	bag.open(6)
	bag.item=id
	await draw("")
	ck("i:ars:forge" not in buttons() and "i:ars:craft" not in buttons(),"no remote fine forge")
	h.action("i:ars:forge")
	h.action("i:ars:craft")
	h.action("i:ars:train")
	for i in [2,7,3,13]:
		a.forge(i)
		g.story.act("a:forge"+str(i))
	ck(not g.smith.active() and wallet()==before,"no field debit or crafting via commands")
	g.show_screen("")
	for j in [1,4,5,0,6]:
		var station=work.OUTSIDE[j]
		g.a=g.npcs[station].p
		ck(work.allowed(j),"counter "+station)
		g.a+=Vector2.RIGHT*3.2
		ck(not work.allowed(j),"out of range "+station)
		g.a=g.npcs[station].p
		if j!=6:
			g.dispatch(station)
			ck(g.menu=="dialog","station dialog "+station)
			g.show_screen("")
	g.story.act("buy")
	ck(s.pots==before[3]+1 and s.coins==before[0]-12,"Jorin sells in person")
	g.show_screen("")
	g.a=g.npcs.tailor814.p
	var item=a.recipes(1)[0]
	var cost=a.price(item)
	var copper=s.coins
	a.craft(item)
	ck(a.have(item)==1 and s.coins==copper-cost,"tailor delivers once")
	a.craft(item)
	ck(a.have(item)==1 and s.coins==copper-cost,"no duplicate")
	before=wallet()
	a.craft(id)
	ck(wallet()==before,"tailor cannot forge sword")
	g.a=g.npcs.schmiede.p
	g.dispatch("schmiede")
	if not ck(g.room=="schmiede","enter building"):return
	ck(not work.allowed(0),"door does not grant service")
	work.go(0)
	ck(g.track=="smith" and not g.route.is_empty(),"indoor path to Silja")
	g.route.clear()
	g.a=g.npcs.smith.p
	ck(work.allowed(0) and work.allowed(2) and not work.allowed(1),"Silja's jobs")
	g.closet.act("i:desk:0")
	await draw("Silja814")
	ck("i:craft" in buttons() and "i:train" in buttons(),"local actions visible")
	s.hw_stock["quartz"]=2
	g.smith.refresh()
	var plan=g.smith.forge.plan_craft({"key":key,"parts":{"pommel":"quartz"}})
	if not ck(plan.ok,"real quote "+str(plan.errors)):return
	g.a=g.npcs.leave.p
	before=wallet()
	ck(not g.smith.transact(plan).ok and wallet()==before,"commit rechecks distance")
	g.a=g.npcs.smith.p
	if not ck(g.smith.transact(plan).ok and a.have(id)==1,"local quote commits"):return
	before=wallet()
	for cmd in ["dye","enchant"]:
		a.modify(id,cmd,1)
	a.arsenal.inscribe(id,0)
	ck(wallet()==before,"forge cannot dye or enchant")
	work.go(4)
	ck(g.track=="runes814" and not g.route.is_empty(),"indoor path to runes")
	g.route.clear()
	g.a=g.npcs.runes814.p
	a.arsenal.inscribe(id,0)
	a.modify(id,"enchant",1)
	ck(a.arsenal.runes(id)==[0] and s.enchanted.get(id)==1,"inscription at table")
	before=wallet()
	g.a=g.npcs.leave.p
	a.arsenal.inscribe(id,0)
	ck(wallet()==before and not g.smith.sell(id),"blocked remote rune removal and sale")
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	ck(a.have(id)==1 and a.arsenal.runes(id)==[0] and g.s.enchanted.get(id)==1,"equipment survives reload")
	ck(not work.allowed(0) and not work.allowed(4),"no stale permission")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await exercise()
	g.queue_free()
	await process_frame
	print("WORK814 checks=",checks," failures=",failures)
	quit(1 if failures>0 or checks<55 else 0)
