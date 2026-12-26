extends SceneTree
# End-to-end through the real registries. No fabricated spawns or quartz.
const Money=preload("res://coins810.gd")
const SWORD="hw1_sword_0_0"
const NECK="hw1_necklace_0_0"
var g
var checks=0
var failures=0
var done=false
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		failures+=1
	return ok

func shot(label):
	await process_frame
	await process_frame
	if DisplayServer.get_name()=="headless" or OS.get_environment("SHOTS")=="":return
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+label+".png")==OK,"screenshot")

func wallet():
	var result={}
	for key in ["coins","xp","lv","kill","slime","done","events","trophies","bag_items","hw_stock","quests","study88","saga"]:
		result[key]=g.s.get(key)
	result.journal=g.fauna.animals.journal()
	return result.duplicate(true)

func fatal(u):
	g.s.hp=1
	g.battle.hurts=0.
	g.battle._warn(u)
	g.battle._cancel(u)
	g.battle._deliver(u)
	print("Incoming fatal hit, day ",g.s.day," hp ",g.s.hp," / ",g.maxhp()," rescue stamp ",g.s.forge810.get("phoenix_day"))

func exercise():
	# Krieger hat den Nahkampfstart, der Beschwörer startet mit einem Grimoire.
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var pair=g.units.filter(func(u):return u.has("pack86") and u.id=="hw001" and u.form=="hw001" and u.biome=="schlund" and u.meals.back()!="iron")
	if not ck(pair.size()>=2 and g.fauna.live.size()<=24,"two natural slimes in the regular watch"):return
	var u=pair[0]
	var other=pair[1]
	var h=g.hud
	var battle=g.battle
	g.a=u.p
	g.hero.position=g.v3(g.a)
	g.s.hw_stock["iron"]=5
	var old=wallet()
	var wild=g.fauna.animals.export_state().duplicate(true)
	h.feeding.open(h)
	h.action("feed:five:iron")
	ck(h.feeding.preview(u).form=="hw001/iron" and u.form=="hw001" and wallet()==old and wild==g.fauna.animals.export_state(),"preview cannot earn trust, items, quests, EP or coins")
	h.action("back")
	ck(battle.wild_hurt(other,other.hp,"wildlife"),"wildlife kill")
	ck(not battle.wild_hurt(other,5) and old==wallet(),"wild kill never pays even on replay")
	for n in 5:
		if not ck(g.fauna.feed_iron(u),"paid portion"):return
		ck(g.s.hw_stock.get("iron",0)==4-n and u.form==("hw001/iron" if n==4 else "hw001"),"exactly 5 portions")
	h.action("fauna")
	await shot("bestiarium")
	h.action("fieldbook")
	ck(g.menu=="fieldbook","field book entry")
	await shot("wildnis")
	h.action("back")
	var q=g.s.hw_stock.get("quartz",0)
	var c=g.s.coins
	var ep=g.s.xp
	var kills=g.s.kill
	ck(q==0,"no existing quartz")
	u.hp=1
	g.a=u.p+Vector2(.08,0)
	g.face=g.a.direction_to(u.p)
	battle.attack()
	if not ck(not battle.jobs.is_empty(),"queued normal attack"):return
	var swing=battle.jobs.back()
	if not ck(swing.kind=="melee810","melee"):return
	battle.tick(swing.wait-.005)
	ck(u.hp==1 and g.s.kill==kills,"no early hit")
	battle.tick(.006)
	print("Natural ",u.form," at ",u.home," -> ",g.s.hw_stock," advice ",u.get("forge_material")," EP +",g.s.xp-ep," K +",g.s.coins-c)
	if not ck(u.hp<=0 and g.s.kill==kills+1 and g.s.xp>ep and g.s.coins>c and g.s.hw_stock.get("quartz",0)==1,"one credited swing and one quartz"):return
	ck(u.get("forge_material")=="quartz","both registries agree")
	ck(g.fauna.animals.journal().records.get("hw001",{}).get("count")==1,"one shared hunting record")
	var once=wallet()
	battle._damage(u,50,Color.WHITE)
	ck(wallet()==once,"repeated hit cannot pay")
	h.action("fieldbook")
	for j in 5:
		h.action("fieldbook:tab:"+str(j))
		ck(h.fieldbook.tab==j,"journal tab "+str(j))
		await shot("journal"+str(j))
	h.action("back")
	g.s.coins=Money.total(1,0,0)
	ck(Money.split(99)==[0,0,99] and Money.split(100)==[0,1,0] and Money.split(g.s.coins)==[1,0,0],"copper thresholds")
	ck(Money.debit(g.s,1) and Money.split(g.s.coins)==[0,99,99],"one copper from one gold")
	g.s.metal=99
	g.s.trade.fill(10)
	var ar=g.inv.arsenal
	var sword=ar.lookup[SWORD]
	var neck=ar.lookup[NECK]
	var smith=g.smith
	var f=smith.forge
	if not ck(smith.refresh().ok and not g.inv.have(sword),"fresh order"):return
	var plan=f.plan_craft({"key":SWORD,"parts":{"pommel":"quartz"},"name":"Windklang","mark":"N84"})
	if not ck(plan.ok,"quartz recipe "+str(plan.errors)):return
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	if not ck(smith.transact(plan).ok,"commit"):return
	var iid=f.instance_for(SWORD)
	var paid=9999-plan.costs.coins
	print("One ",iid," costs ",plan.costs.coins," K, remaining ",Money.full(g.s.coins))
	ck(not smith.transact(plan).ok and g.inv.have(sword)==1 and g.s.coins==paid and not g.s.hw_stock.get("quartz",0),"exact debit and no replay")
	g.closet.open(6)
	g.closet.workshop.enter(g.closet,sword)
	await shot("detail")
	h.action("i:ars:forge")
	ck(smith.active(),"workshop entry")
	await shot("feinschmiede")
	smith.close()
	g.show_screen("")
	if not ck(g.save_game(),"save"):return
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	f=smith.forge
	ck(g.inv.have(sword)==1 and g.s.coins==paid and f.instance_for(SWORD)==iid and g.s.forge810.instances.size()==1 and not g.s.hw_stock.get("quartz",0),"exactly one sword after reload")
	ck(g.fauna.animals.journal().records.get("hw001",{}).get("count")==1,"record survives")
	g.s.hw_stock["ruby"]=1
	smith.refresh()
	var amulet=f.plan_craft({"key":NECK,"parts":{"gem":"ruby"}})
	if not ck(amulet.ok and smith.transact(amulet).ok,"ruby inlay "+str(amulet.errors)):return
	g.inv.equip(neck)
	g.a=Vector2(-300,0)
	g.wild86.scout()
	if not ck(not g.fauna.live.is_empty(),"natural opponent"):return
	var before=g.a
	fatal(g.fauna.live.values()[0])
	ck(g.a==before and g.s.hp==ceilf(.25*g.maxhp()) and g.s.forge810.phoenix_day==g.s.day,"rescue actually intercepts fatal damage")
	g.inv.remove(neck)
	g.inv.equip(neck)
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.a=Vector2(-300,0)
	g.wild86.scout()
	if not ck(not g.fauna.live.is_empty(),"new contact"):return
	fatal(g.fauna.live.values()[0])
	ck(g.a==g.START and g.s.hp==g.maxhp(),"second hit on same day after re-equip and reload")
	h.action("fieldbook")
	h.action("fieldbook:tab:2")
	await shot("rivalen")
	h.action("back")
	g.s.day+=1
	g.a=before
	g.wild86.scout()
	if not ck(not g.fauna.live.is_empty(),"new day contact"):return
	fatal(g.fauna.live.values()[0])
	ck(g.a==before and g.s.hp==ceilf(.25*g.maxhp()) and g.s.forge810.phoenix_day==g.s.day,"new day rearmed")
	done=true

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
	await exercise()
	g.queue_free()
	await process_frame
	ck(done,"test reached final stage")
	print("JOINT810 checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
