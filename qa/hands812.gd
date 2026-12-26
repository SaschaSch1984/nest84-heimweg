extends SceneTree
# Real bag, workshop, doll and character. Only run with a disposable profile.
var g
var a
var ar
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func load_again():
	ck(g.save_game(),"save")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
func redraw():
	g.msgtime=0.
	g.hud.queue_redraw()
	await process_frame
	await process_frame
func has_button(id):
	for pair in g.hud.hot:
		if pair[1]==id:return true
	return false
func full_bag():
	for i in range(12):
		if a.carried()>=a.capacity():break
		if not a.have(a.provisions+i):a.deposit(a.provisions+i,1)
	ck(a.carried()==a.capacity(),"full bag")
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
	g.optsound=false
	g.show_screen("")
	a=g.inv
	ar=a.arsenal
	var shield=a.find("offhand",1)
	var knife=a.find("offhand",2)
	var book=a.find("offhand",4)
	var crafted=ar.lookup["hw1_offhand_2_1"]
	var bow=ar.lookup["hw1_bow_0_0"]
	var pike=ar.lookup["hw1_spear_0_0"]
	var cross=ar.lookup["hw1_crossbow_0_0"]
	var single=["sword","saber","rapier","dagger","axe","mace","wand","tome"]
	var found={}
	var wrong=[]
	for id in range(ar.start,a.ITEMS.size()):
		if a.ITEMS[id][4]!="weapon":continue
		var d=ar.get_item(id)
		found[d.kind]=true
		var one=d.kind in single
		if a.hand_count(id)!=(1 if one else 2) or a.fits_offhand(id,shield)!=one or a.fits_offhand(id,book)!=one:wrong.append(d.key)
	ck(found.size()==20 and wrong.is_empty(),"all weapon designs and material variants "+str(wrong.slice(0,4)))
	ck(a.hand_count(2)==2 and a.hand_count(5)==2 and a.hand_count(0)==1 and a.hand_count(a.ritter+1)==1 and a.hand_count(6)==0,"legacy gear")
	ck(g.codex.name_of(a.SHIELD_ROW)=="Schildreihe" and g.codex.lineage(a.SHIELD_ROW)=="Phalanx","stable codex ID")
	ck(a.qty(shield)==1 and a.worn(0)==1 and a.worn(shield)==1,"warrior starts with sword and shield")
	a.deposit(bow,1)
	a.deposit(crafted,1)
	a.equip(crafted)
	ck(a.worn(0) and a.worn(crafted) and a.have(shield)==1,"one hand + crafted shield")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(crafted,0)
	var key=ar.get_item(crafted).key
	g.s.trade.fill(10)
	g.s.coins=5000
	g.s.metal=99
	g.smith.refresh()
	var req=g.smith.forge.current_request(key)
	req.name="Treue"
	var plan=g.smith.forge.plan_craft(req)
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	ck(plan.ok and g.smith.transact(plan).ok,"real shield forge transaction")
	var instance=g.smith.forge.instance_for(key)
	ck(instance==req.instance_id and g.smith.forge.key_for(instance)==key and g.s.forge810.instances[key].id==instance,"unique shield identity")
	g.s.dyed[crafted]=3
	g.s.enchanted[crafted]=1
	a.dress()
	a.preset(0,true)
	var before=g.s.worn.duplicate()
	g.closet.open(6)
	g.closet.workshop.preview(bow)
	var doll=g.hud.doll.outfit_data
	ck(doll.offhand==0 and not doll.arsenal.has("offhand") and not doll.dyes.has("offhand") and not doll.glow.has("offhand"),"bow preview removes shield layers")
	ck(g.s.worn==before and g.hero.outfit_data.offhand>0,"preview isolated")
	g.show_screen("")
	full_bag()
	var stats=a.total.duplicate()
	ck("Platz" in a.equip(bow) and g.s.worn==before and a.total==stats and a.worn(crafted)==1,"full bag cancels switch")
	a.subtract(a.provisions,1)
	ck("Gepäck" in a.equip(bow) and not g.s.worn.has("offhand") and a.freeqty(crafted)==1,"switch frees shield")
	ck(a.carried()==a.capacity() and ar.runes(crafted)==[0] and g.s.aliases[crafted]=="Treue","shield preserved")
	ck(g.hero.outfit_data.offhand==0 and not g.hero.outfit_data.arsenal.has("offhand"),"real bow outfit")
	var bowkit=g.s.worn.duplicate()
	ck("Beide Hände" in a.equip(shield) and g.s.worn==bowkit,"block secondary")
	g.closet.open(1)
	g.closet.item=crafted
	await redraw()
	ck(has_button("i:slot:weapon") and not has_button("i:wear"),"bag blocks equip")
	g.closet.act("i:inspect")
	await redraw()
	ck(has_button("i:slot:weapon") and not has_button("i:ars:wear"),"workshop blocks equip")
	g.closet.workshop.preview(crafted)
	doll=g.hud.doll.outfit_data
	ck(g.hud.doll.costume[4]==0 and not doll.arsenal.has("weapon") and doll.offhand>0 and g.s.worn==bowkit,"shield preview isolated")
	g.show_screen("")
	a.preset(0,false)
	ck(g.s.worn==before and a.total==stats,"valid saved set restores both")
	var bad=g.s.gearsets[0].duplicate(true)
	bad.worn.weapon=bow
	g.s.gearsets[1]=bad
	ck("Nebenhand" in a.preset(1,false) and g.s.worn==before,"old invalid set declined atomically")
	g.s.gearsets[1].worn.offhand=bow
	ck("Ausrüstungsplatz" in a.preset(1,false) and g.s.worn==before,"invalid weapon slot")
	g.s.gearsets[1].worn.erase("offhand")
	g.s.gearsets[1].rings[0].append(crafted)
	ck("Ringe" in a.preset(1,false) and g.s.worn==before,"cannot hide shield in ring slot")
	g.s.gearsets[1]={}
	# Simulate a pre-0.8.13 save that legally combined a bow and a shield.
	g.s.worn.weapon=bow
	full_bag()
	await load_again()
	ck(g.s.worn==bowkit and a.carried()==a.capacity(),"old outfit repaired")
	ck(a.have(crafted)==1 and g.s.chest_items.get(crafted,0)==1 and ar.runes(crafted)==[0],"old full bag transfers shield once")
	ck("Gildendepot" in a.hand_notice and a.label(crafted)=="Treue","migration feedback and identity")
	await load_again()
	ck(a.hand_notice=="" and a.have(crafted)==1 and g.s.chest_items.get(crafted,0)==1,"repair idempotent")
	for i in 12:a.subtract(a.provisions+i,1)
	g.s.box_lv=75
	a.transfer(crafted,"chest_items",false)
	ck(a.qty(crafted)==1 and a.have(crafted)==1 and ar.runes(crafted)==[0],"retrieve same shield")
	g.s.worn.offhand=crafted
	await load_again()
	ck(a.freeqty(crafted)==1 and a.have(crafted)==1 and g.s.worn==bowkit and "Gepäck" in a.hand_notice,"old save with space")
	a.equip(a.find("pouch",1))
	for id in [pike,cross,knife,book,2]:a.deposit(id,1)
	a.equip(pike)
	g.room="aula"
	ck(g.codex.usable(a.SHIELD_ROW) and "Schildreihe" in a.equip(shield) and not a.worn(shield),"trial cannot grant skill")
	g.room=""
	g.closet.open(1)
	g.closet.item=shield
	await redraw()
	ck(has_button("i:phalanx") and not has_button("i:wear"),"shield skill link")
	g.hud.action("i:phalanx")
	ck(g.menu=="codex" and g.codex.ui.sid==a.SHIELD_ROW,"specific codex detail")
	ck(g.classes.learn(8,4,0) and g.codex.can_learn(a.SHIELD_ROW),"cross-class training")
	g.hud.action("cx:learn")
	ck(g.codex.in_book(a.SHIELD_ROW),"learn through codex UI")
	g.show_screen("")
	a.equip(crafted)
	ck(a.worn(pike) and a.worn(crafted) and g.hero.rig.has("lance") and g.hero._kit("offhand").kind=="offhand","spear and shield model")
	var arm=g.hero.rig.larm
	arm.rotation=Vector3.ZERO
	var motion=load("res://motion810.gd")
	motion.apply_strike(g.hero,.25)
	ck(arm.rotation.x>.4 and is_zero_approx(arm.rotation.z) and g.hero.rig.lance.rotation.x<-.7,"shield raised on spear wind-up")
	for id in [knife,book]:
		a.equip(id)
		ck(not a.worn(id) and a.worn(crafted),"no unsupported offhand")
	a.preset(2,true)
	a.equip(2)
	ck(a.worn(crafted) and a.worn(2),"legacy spear accepts trained shield")
	a.equip(cross)
	ck(not a.worn(crafted) and a.worn(cross),"crossbow stows trained shield")
	for kind in a.TWO_HANDS:
		var id=ar.lookup["hw1_"+kind+"_0_0"]
		ck(a.fits_offhand(id,crafted)==(kind=="spear") and not a.fits_offhand(id,knife),"post-training "+kind)
	a.preset(2,false)
	await load_again()
	ck(a.worn(pike)==1 and a.worn(crafted)==1 and ar.runes(crafted)==[0] and a.have(crafted)==1,"trained pair persisted")
	ck(g.smith.forge.instance_for(key)==instance and a.label(crafted)=="Treue","shield identity across transfers and reloads")
	print("Hands812 ",checks," checks, ",failures," failures")
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
