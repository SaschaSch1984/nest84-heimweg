extends SceneTree
## Only the production bridge writes inventory, coin, metadata and the save.
const SWORD="hw1_sword_0_0"
const WINTER="mondhain.winterzahn"
const NECK="hw1_necklace_0_0"
var g
var ar
var smith
var checks=0
var failed=0
var completed=false

func ck(value,message):
	checks+=1
	if not value:
		printerr("FAIL ",message)
		failed+=1
	return value

func _initialize():call_deferred("run")
func start(mode):
	await g.begin(mode)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")

func apply_quote(plan,confirm=false):
	if not ck(plan.ok,"quote "+str(plan.errors)):return false
	var result=smith.transact(plan,confirm)
	if not ck(result.ok,"commit "+str(result.errors)):return false
	ck(g.inspect_slot(1).forge810==g.s.forge810,"one central durable save")
	ck(not smith.transact(plan,confirm).ok,"replay refused")
	return true

func exercise():
	await start(0)
	var mond=ar.lookup["user/"+WINTER]
	var blade=ar.lookup[SWORD]
	var neck=ar.lookup[NECK]
	g.s.coins=10000
	g.s.trade.fill(10)
	g.s.metal=99
	g.s.box_lv=60
	g.s.hw_stock={"mithril":6,"dragonleather":1,"ruby":2,"gold":1}
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	ck(not smith.can_open(mond),"pack requires first acquisition on standard bench")
	ck(g.inv.award(mond),"pack ownership")
	ck(smith.can_open(mond),"owned active pack may be modified")
	ck(g.inv.award(neck),"amulet ownership")
	g.inv.equip(neck)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(mond,2)
	var order=g.s.gear87.duplicate(true)
	var front=g.s.hw_front
	var packs=ar.custom.definitions.duplicate(true)
	ck(smith.refresh().ok and g.s.forge810.v==1 and g.s.forge810.instances.is_empty(),"optional metadata")
	var f=smith.forge
	var rename=f.current_request(WINTER)
	rename.name="Eisblüte"
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not apply_quote(f.plan_craft(rename)):return
	var mid=f.instance_for(WINTER)
	var c=g.s.coins
	var stock=g.s.hw_stock.duplicate()
	var request={"key":SWORD,"parts":{"blade":"mithril","grip":"dragonleather","pommel":"ruby"},"name":"Nachtzorn","mark":"N84"}
	var make=f.plan_craft(request)
	if not ck(make.ok,"stock "+str(stock)+" "+str(make.errors)):return
	ck(c==g.s.coins and stock==g.s.hw_stock and not g.inv.have(blade),"no preview side effects")
	var forged=make.duplicate(true)
	forged.costs.coins=0
	ck(not smith.transact(forged).ok,"modified invoice refused")
	g.s.coins-=1
	ck(not smith.transact(make).ok,"stale revision refused")
	g.s.coins=c
	smith.refresh()
	var spill=PackedByteArray()
	spill.resize(8388608)
	g.s._qa_overflow=spill
	var rev=g.s.forge810.rev
	var box_before=[g.s.box_lv,g.s.box_xp]
	ck(not smith.transact(f.plan_craft(request)).ok,"8 MiB save rejected")
	g.s.erase("_qa_overflow")
	ck(c==g.s.coins and stock==g.s.hw_stock and not g.inv.have(blade) and g.s.forge810.rev==rev and g.s.metal==99,"rollback")
	ck(box_before==[g.s.box_lv,g.s.box_xp],"box training rolled back")
	var ore=g.inv.ore_total()
	var with_tool=18 in g.s.bag_items
	if not with_tool:
		ck(g.inv.award(18),"hammer acquired")
		smith.refresh()
		ck(make.costs.ore>f.plan_craft(request).costs.ore,"hammer discount")
	make=f.plan_craft(request)
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not apply_quote(make):return
	var iid=f.instance_for(SWORD)
	ck(g.inv.have(blade)==1 and g.s.coins==c-make.costs.coins and g.inv.ore_total()==ore-make.costs.ore and g.s.hw_stock.mithril==4 and g.s.hw_stock.ruby==1,"single debit")
	print("Sword price ",make.costs.coins," copper, ore ",make.costs.ore," stock ",make.costs.stock)
	g.inv.equip(blade)
	ck(ar.current().power==make.stats.power and ar.current().delay==make.stats.delay and g.inv.value(blade)==make.stats.value,"effective combat profile")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(blade,1)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	g.inv.modify(blade,"enchant",1)
	g.s.saga.weapons[blade]={"xp":53,"path":-1,"visits":0,"bond":0,"dream":0}
	g.battle._weapon_contact()
	ck(g.s.saga.weapons[blade].xp==54 and f.visual_state(iid).level==10,"one production contact, one weapon XP and level")
	g.s.saga.weapons[blade]={"xp":184,"path":0,"visits":4,"bond":2,"dream":1}
	ar.spoil(blade,26)
	var hp=g.s.tough.get(blade,100)
	var history=g.s.saga.weapons[blade].duplicate()
	if not ck(smith.refresh().ok,"binding refresh"):return
	var view=f.visual_state(iid)
	ck(view.stage==3 and view.hp==hp and hp<100 and view.rune_color=="98ceff" and view.enchant==1,"wear, rune, magic and bond")
	ck(not f.plan_salvage({"instance_id":iid}).ok,"protection")
	var req=f.current_request(SWORD)
	req.parts["guard"]="gold"
	var change=f.plan_craft(req)
	if not ck(change.ok and change.costs.used=={"gold":1},"new gold guard "+str(change.errors)):return
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not apply_quote(change):return
	ck(g.inv.have(blade)==1 and g.s.worn.weapon==blade and f.instance_for(SWORD)==iid,"same worn sword")
	ck(g.s.saga.weapons[blade]==history and f.visual_state(iid).name=="Nachtzorn","reforge retention")
	g.inv.remove(blade)
	g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
	ck(not smith.sell(blade) and blade not in g.company.tradable(),"sale respects binding")
	g.inv.transfer(blade,"box",true)
	ck(g.s.box.get(blade,0)==1 and not f.plan_craft({"key":SWORD,"instance_id":iid,"mark":"Caja"}).ok,"stored item protected")
	g.inv.transfer(blade,"box",false)
	g.inv.equip(blade)
	ck(g.inv.have(blade)==1 and f.instance_for(SWORD)==iid,"box roundtrip")
	var other=""
	for key in ar.lookup:
		if key!=SWORD and key.begins_with("hw1_sword_") and "@" not in key:
			var test=f.plan_craft({"key":key,"parts":{"blade":"mithril"}})
			if test.ok and test.costs.stock.get("mithril")==2:
				other=key
				break
	if not ck(other!="","another sword exists"):return
	var other_id=ar.lookup[other]
	var spare={"key":other,"parts":{"blade":"mithril"},"mark":"H"}
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not apply_quote(f.plan_craft(spare)):return
	var melt=f.plan_salvage({"instance_id":f.instance_for(other)})
	ck(not smith.transact(melt).ok and g.inv.have(other_id)==1,"confirmation required")
	var n=g.s.hw_stock.mithril
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not apply_quote(melt,true):return
	ck(g.s.hw_stock.mithril==n+1 and g.inv.have(other_id)==0 and not g.s.forge810.instances.has(other),"salvage credits once")
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not apply_quote(f.plan_craft(spare)):return
	c=g.s.coins
	g.company.act("p:sell:"+str(other_id))
	ck(g.inv.have(other_id)==1 and g.s.coins==c,"sale refused while still at the forge")
	g.a=g.npcs.jorin.p
	g.company.act("p:sell:"+str(other_id))
	ck(g.inv.have(other_id)==0 and g.s.coins==c+int(g.inv.price(other_id)*.5) and not g.s.forge810.instances.has(other),"vendor transaction")
	g.s.hp=0
	ck(not smith.rescue("normal"),"ordinary necklace does not rescue")
	g.s.hp=1
	g.closet.open(6)
	g.closet.item=neck
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	g.closet.act("i:ars:forge")
	if not ck(smith.active(),"workshop entry opens actual modal"):return
	var bench=smith.bench
	for part in bench._parts.size():
		if bench._parts[part].id=="gem":
			bench._select_part(part)
			bench._choose("ruby")
			break
	if not ck(bench._quote.ok and bench._quote.costs.stock.get("ruby")==1,"ruby selected on workbench"):return
	c=g.s.coins
	var cost=bench._quote.costs.coins
	bench._send()
	ck(not smith.active() and g.s.hw_stock.ruby==0 and g.s.coins==c-cost and g.s.forge810.instances[NECK].paid.gem==1,"modal confirms and charges once")
	g.show_screen("")
	g.s.hp=0
	if not ck(smith.rescue("ruby1") and g.s.hp>0,"ruby amulet saved the hero"):return
	g.s.hp=0
	ck(not smith.rescue("ruby2"),"daily limit")
	g.s.hp=1
	var saved=f.export_state()
	ck(g.inspect_slot(1).forge810==saved and g.inspect_slot(1).hp>0,"rescue durably committed")
	for enabled in [false,true]:
		g.to_title()
		await process_frame
		ar.custom.definitions=packs.duplicate(true) if enabled else {}
		await start(-1)
		f=smith.forge
		if not ck(smith.refresh().ok,"reloaded"):return
		g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
		ck(smith.can_open(mond)==enabled,"UI package gate")
		ck(g.s.gear87==order and g.s.hw_front==front,"frozen order")
		ck(ar.lookup[SWORD]==blade and ar.lookup["user/"+WINTER]==mond,"stable numeric ids")
		ck(ar.get_item(mond).archived!=enabled and f.instance_for(WINTER)==mid and f.visual_state(mid).name=="Eisblüte","package continuity")
		ck(g.inv.have(mond)==1 and ar.runes(mond)==[2] and f.export_state()==saved,"pack state")
		var stamp=f.current_request(WINTER)
		stamp.mark="Winter"
		ck(f.plan_craft(stamp).ok==enabled,"dormant until reinstalled")
		ck(g.s.saga.weapons[blade]==history and g.s.enchanted[blade]==1 and ar.runes(blade)==[1] and g.s.tough[blade]==hp,"history and wear")
		ck(f.instance_for(SWORD)==iid and f.visual_state(iid).mark=="N84" and g.inv.have(blade)==1,"one sword after load")
		g.s.hp=0
		ck(not smith.rescue("reloaded") and saved.phoenix_day==g.s.day,"daily limit on disk")
		g.s.hp=1
		print("Mondhain installed=",enabled," blade=",blade," pack=",mond," forge rev=",saved.rev," phoenix=",saved.phoenix_day)
	g.s.day+=1
	g.s.hp=0
	ck(smith.rescue("newday"),"rescue on next day")
	completed=true

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or ProjectSettings.get_setting("application/config/version")!="0.8.14":
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	ar=g.inv.arsenal
	smith=g.smith
	if not g.slots_empty():
		quit(3)
		return
	await exercise()
	for bank in g.soundbanks:bank.stop()
	g.queue_free()
	await process_frame
	ck(completed,"all phases reached")
	print("Smith integration checks=",checks," failures=",failed)
	quit(1 if failed>0 else 0)
