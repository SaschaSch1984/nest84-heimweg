extends SceneTree
## Private test profile only. This fixture simulates the hand-off to 01.
## Save/load, possession, runes and enchantments use the original 0.8.9 code.
const Forge=preload("res://forge810/forge.gd")
const Adapter=preload("res://forge810/adapter.gd")
const SWORD="hw1_sword_0_0"
const WINTER="mondhain.winterzahn"
const NECK="hw1_necklace_0_0"
var f=Forge.new()
var g
var ar
var rev=1
var checks=0
var failed=0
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

func snapshot():
	return Adapter.snapshot(g,{"revision":rev,"features":{"phoenix":true},"facts":{NECK:{"relic":"phoenix"}}})

func refresh():
	var result=f.init_state(g.s.get("forge810",{}),snapshot())
	return ck(result.ok,"state "+str(result.errors))

func stage(plan):
	return f.stage_transaction(plan,g.s.get("forge810",{}),snapshot())

func accept(plan,id):
	# Minimal simulation on an isolated slot. No real player profile or production hook.
	var result=stage(plan)
	if not ck(result.ok,"prepare "+str(result.errors)):return false
	var p=result.plan
	if p.action=="craft" and not ck(g.inv.award(id),"new item"):return false
	if p.action in ["craft","reforge"]:
		g.s.coins-=p.costs.coins
		g.inv.use_ore(p.costs.ore)
		for key in p.costs.stock:g.s.hw_stock[key]-=p.costs.stock[key]
		if not p.record.name.is_empty():g.s.aliases[id]=p.record.name
	g.s.forge810=result.next_state
	rev+=1
	g.save_game()
	ck(g.latest_save=="Gespeichert","central save")
	ck(not stage(plan).ok,"replay")
	return refresh()

func exercise():
	await start(0)
	var mond=ar.lookup["user/"+WINTER]
	var blade=ar.lookup[SWORD]
	var neck=ar.lookup[NECK]
	g.s.coins=2500
	g.s.trade.fill(10)
	g.s.metal=99
	g.s.hw_stock={"mithril":2,"dragonleather":1,"ruby":1,"gold":1}
	ck(g.inv.award(mond),"pack ownership")
	ck(g.inv.award(neck),"amulet ownership")
	g.inv.equip(neck)
	ar.inscribe(mond,2)
	var order=g.s.gear87.duplicate(true)
	var front=g.s.hw_front
	var packs=ar.custom.definitions.duplicate(true)
	g.to_title()
	await process_frame
	await start(-1)
	ck(not g.s.has("forge810") and g.inv.have(mond)==1 and ar.runes(mond)==[2],"old slot + pack")
	if not refresh():return
	ck(f.export_state().instances.is_empty() and not g.s.has("forge810"),"read only bootstrap")
	var rename=f.current_request(WINTER)
	rename.name="Eisblüte"
	if not accept(f.plan_craft(rename),mond):return
	var mid=f.instance_for(WINTER)
	var c=g.s.coins
	var stock=g.s.hw_stock.duplicate()
	var request={"key":SWORD,"parts":{"blade":"mithril","grip":"dragonleather","pommel":"ruby"},"name":"Nachtzorn","mark":"N84"}
	var make=f.plan_craft(request)
	if not ck(make.ok,"stock "+str(stock)+" "+str(make.errors)):return
	ck(c==g.s.coins and stock==g.s.hw_stock and not g.inv.have(blade),"no preview side effects")
	if not accept(make,blade):return
	var iid=f.instance_for(SWORD)
	ck(g.inv.have(blade)==1 and g.s.coins==c-make.costs.coins and g.s.hw_stock.mithril==0 and g.s.hw_stock.ruby==0,"single debit")
	g.inv.equip(blade)
	ar.inscribe(blade,1)
	g.inv.modify(blade,"enchant",1)
	g.s.saga.weapons[blade]={"xp":184,"path":0,"visits":4,"bond":2,"dream":1}
	ar.spoil(blade,26)
	var hp=g.s.tough.get(blade,100)
	var history=g.s.saga.weapons[blade].duplicate()
	if not refresh():return
	var view=f.visual_state(iid)
	ck(view.stage==3 and view.hp==hp and hp<100 and view.rune_color=="98ceff" and view.enchant==1,"wear, rune, magic and bond")
	ck(not f.plan_salvage({"instance_id":iid}).ok,"protection")
	var req=f.current_request(SWORD)
	req.parts["guard"]="gold"
	var change=f.plan_craft(req)
	if not ck(change.ok and change.costs.used=={"gold":1},"new gold guard "+str(change.errors)):return
	if not accept(change,blade):return
	ck(g.inv.have(blade)==1 and g.s.worn.weapon==blade and f.instance_for(SWORD)==iid,"same worn sword")
	ck(g.s.saga.weapons[blade]==history and f.visual_state(iid).name=="Nachtzorn","reforge retention")
	var rescue={"target":"hero","confirmed":true,"fatal":true,"day":g.s.day,"hit_id":"qa.fatal.1"}
	var ticket=f.plan_phoenix(rescue)
	if not ck(ticket.ok,"phoenix "+str(ticket.errors)):return
	if not accept(ticket,neck):return
	var saved=f.export_state()
	var size=var_to_bytes(g.s).size()+4
	print("Save 0.8.9 bytes=",size," forge bytes=",var_to_bytes(saved).size()," front=",front," gear87=",order.size())
	ck(size<8388608 and g.inspect_slot(1).forge810==saved,"central disk round trip")
	for enabled in [false,true]:
		g.to_title()
		await process_frame
		ar.custom.definitions=packs.duplicate(true) if enabled else {}
		await start(-1)
		if not refresh():return
		ck(g.s.gear87==order and g.s.hw_front==front,"frozen order")
		ck(ar.lookup[SWORD]==blade and ar.lookup["user/"+WINTER]==mond,"stable numeric ids")
		ck(ar.get_item(mond).archived!=enabled and f.instance_for(WINTER)==mid and f.visual_state(mid).name=="Eisblüte","package continuity")
		ck(g.inv.have(mond)==1 and ar.runes(mond)==[2] and f.export_state()==saved,"pack state")
		var stamp=f.current_request(WINTER)
		stamp.mark="Winter"
		ck(f.plan_craft(stamp).ok==enabled,"dormant until reinstalled")
		ck(g.s.saga.weapons[blade]==history and g.s.enchanted[blade]==1 and ar.runes(blade)==[1] and g.s.tough[blade]==hp,"history and wear")
		ck(f.instance_for(SWORD)==iid and f.visual_state(iid).mark=="N84" and g.inv.have(blade)==1,"one sword after load")
		ck(not f.plan_phoenix(rescue).ok and saved.phoenix_day==g.s.day,"daily limit on disk")
		print("Mondhain installed=",enabled," blade=",blade," pack=",mond," forge rev=",saved.rev," phoenix=",saved.phoenix_day)

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or ProjectSettings.get_setting("application/config/version")!="0.8.9":
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	ar=g.inv.arsenal
	if not g.slots_empty():
		quit(3)
		return
	await exercise()
	for bank in g.soundbanks:bank.stop()
	g.queue_free()
	await process_frame
	ck(checks>=45,"all phases reached")
	print("Forge bridge checks=",checks," failures=",failed)
	quit(1 if failed>0 else 0)
