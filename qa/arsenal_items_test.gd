extends SceneTree
# Private fixture. Never point the suite at an actual user profile.
var g
var passed=0
var failed=0
func check(b,name):
	if b:passed+=1
	else:
		printerr("FAIL ",name)
		failed+=1
func _initialize():call_deferred("run")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	# Built-in catalog only in this suite. Pack IDs and variants are checked together in materials89.gd.
	g.inv.arsenal.custom.definitions.clear()
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	var a=g.inv
	var ar=a.arsenal
	var s=g.s
	check(ar.start==196 and ar.base_end==1583 and ar.lookup.size()==a.ITEMS.size()-ar.start,"append-only IDs")
	var titles={}
	var kinds={}
	var armor=[0,0,0,0]
	var keys=[]
	var sheets={}
	for idx in 14:
		var texture=load("res://arsenal/icons/a%02d.png"%idx)
		check(texture!=null and texture.get_width()==1920 and texture.get_height()==1920,"page "+str(idx))
	for id in range(ar.start,ar.base_end):
		var d=ar.get_item(id)
		check(ar.lookup[d.key]==id and not d.title in titles and not a.locked(id),d.key)
		titles[d.title]=1
		check(d.sockets in [1,2,3] and d.job in range(6) and d.stat in a.STAT and d.value>0 and d.rank in range(5),d.key+" attributes")
		if d.slot=="weapon":
			check(d.reach>0.0 and d.delay>0.0 and d.power>0.0 and d.look in range(6) and not ar.pairing(d).is_empty(),d.key+" combat")
			if not d.has("legacy"):kinds[d.kind]=kinds.get(d.kind,0)+1
		elif d.slot=="armor":check(d.look in range(5),d.key+" armor")
		elif d.slot=="ring":check(d.width in [1,2,3],d.key+" width")
		if d.weight:armor[d.weight]+=1
		check(a.price(id)>0 and a.materials(id)>=0 and a.needed(id)<=10,d.key+" recipe")
	check(kinds.size()==20 and armor==[0,70,70,70],"types and armor counts")
	for n in kinds.values():check(n==50,"50 designs per type")
	var chest_count=0
	for k in g.npcs:
		if not k.begins_with("find86_"):continue
		g.loot86.interact(k)
		var goods=g.loot86.rewards()
		var last=goods.back()[0]
		check(typeof(last)==TYPE_INT and last>=ar.start and last<a.ITEMS.size(),"treasure "+k)
		chest_count+=1
		g.show_screen("")
	check(chest_count==52,"all chests")
	var blade=ar.lookup["hw1_sword_0_4"]
	var shield=ar.lookup["hw1_offhand_2_1"]
	var ring=ar.lookup["hw1_ring_0_1"]
	var setids=[blade,ring,ar.lookup["hw1_head_0_1"],ar.lookup["hw1_armor_0_1"],ar.lookup["hw1_legs_0_1"],ar.lookup["hw1_boots_0_1"]]
	var coins=s.coins
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(blade)]].p
	a.craft(blade)
	check(a.qty(blade)==0 and s.coins==coins,"block high tier")
	s.coins=5000
	s.metal=99
	s.trade.fill(10)
	s.box_lv=50
	var extras=[shield]
	for id in setids+extras:
		g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(id)]].p
		a.craft(id)
		check(a.qty(id)==1,a.label(id)+" crafted")
		var price=s.coins
		g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(id)]].p
		a.craft(id)
		check(a.qty(id)==1 and price==s.coins,"unique")
		if id!=ring:a.equip(id)
		else:a.ring(id,1)
		check(a.worn(id)==1,"equipped "+str(id))
	check(ar.count_set(blade)==6 and ar.count_set(shield)==1,"six-piece set")
	var sum0=a.total.duplicate()
	a.recount()
	check(sum0==a.total,"repeat recount")
	var alone={"life":0,"attack":0,"guard":0,"mana":0,"magic":0,"speed":0}
	ar.recount(setids+extras,alone)
	check(alone.life==8 and alone.attack==3 and alone.magic==5 and alone.guard==2,"six parts and cross-set shield combo")
	coins=s.coins
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	for j in 3:ar.inscribe(blade,j)
	check(s.coins==coins-24 and ar.runes(blade).size()==3,"three sockets")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(blade,3)
	check(s.coins==coins-24 and ar.runes(blade).size()==3,"full rune")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(blade,2)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(blade,5)
	check(ar.runes(blade)==[0,1,5] and s.coins==coins-32,"toggle and change")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(blade,"enchant",1)
	check(s.enchanted[blade]==1 and a.total.magic==sum0.magic+7 and a.total.attack==sum0.attack+1 and a.total.guard==sum0.guard+1,"stack spells and runes")
	for hp in [70,69,35,34,1,0]:
		a.wear("weapon",s.tough.get(blade,100)-hp)
		check(g.hero.outfit_data.arsenal.weapon.wear==[0,1,1,2,2,3][[70,69,35,34,1,0].find(hp)],"wear "+str(hp))
	check(ar.current().is_empty() and ar.count_set(blade)==5 and a.value(blade)==0 and a.total.magic==sum0.magic-5,"broken removes all")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(blade)]].p
	a.modify(blade,"repair")
	check(ar.current().key=="hw1_sword_0_4" and s.tough[blade]==100 and a.total.magic==sum0.magic+7,"repair and restore")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(ring,3)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(ring,"enchant",2)
	check(ar.runes(ring)==[3] and s.enchanted[ring]==2,"ring enchantment")
	for j in 3:a.wear("armor",1)
	check(s.tough.get(ring,100)==99,"ring wears")
	ar.spoil(ring,99)
	check(ar.count_set(blade)==5 and a.value(ring)==0,"broken ring")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(ring)]].p
	a.modify(ring,"repair")
	a.wear("weapon",70)
	a.preset(0,true)
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	check(g.s.tough.get(blade,0)==30 and g.s.enchanted.get(blade,-1)==1 and ar.runes(blade)==[0,1,5],"save load durability and sigils")
	check(a.worn(ring)==1 and ar.runes(ring)==[3] and ar.count_set(blade)==6 and g.hero.outfit_data.arsenal.weapon.wear==2,"save load outfit")
	a.remove(shield)
	check(a.worn(shield)==0,"take off shield")
	a.preset(0,false)
	check(a.worn(shield)==1 and ar.count_set(blade)==6,"restore preset")
	print("Arsenal items ",passed," passed, ",failed," failed")
	for p in g.soundbanks:p.stop()
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
