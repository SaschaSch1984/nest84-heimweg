extends SceneTree
# End-to-end gameplay checks. Use only a temporary Linux data root.
var passed:=0
var failed:=0
func check(b,name):
	if b:passed+=1
	else:
		if failed<30:printerr("FAIL ",name)
		failed+=1
func _initialize():call_deferred("run")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(3)
		return
	var g=load("res://main.tscn").instantiate()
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
	check(a.ITEMS.size()==107790 and ar.lookup.size()==107594,"inventory size")
	check(ar.materials_list.size()==81,"materials")
	check(FileAccess.file_exists("res://arsenal/layers.bin"),"mask export")
	var seen={}
	var counts={}
	var replica=0
	var all_legacy=[]
	for i in ar.start:
		if a.ITEMS[i][4]=="weapon":all_legacy.append(i)
	for base in range(ar.start,ar.base_end):
		var main=ar.get_item(base)
		if main.has("legacy"):
			check(main.legacy in all_legacy and a.ITEMS[main.legacy][0]==main.title.get_slice(" · ",1),"quest name")
			all_legacy.erase(main.legacy)
		var choices=ar.choices(base)
		check(choices[0]==base and choices.size()>=2,"base")
		for i in choices:
			if i==base:continue
			var d=ar.get_item(i)
			check(d.base_id==base and ar.lookup[d.key]==i and ar.variant_for(i,d.mat)==i and not i in seen and d.title==a.ITEMS[i][0],d.key)
			check(d.part!="" and d.surface in ["wrap","inlay","primary"] and d.hardness>0 and d.units in [1,2,3] and d.source!="",d.key)
			check(d.value>=1 and d.rank>=main.rank and d.sockets in [1,2,3] and a.price(i)>0 and a.materials(i)>=0 and a.needed(i)<=9,d.key)
			if d.slot=="weapon":check(d.power>0 and d.delay>0 and d.reach>0,d.key)
			if d.has("legacy"):replica+=1
			var k="armor" if d.weight>0 else d.slot if d.slot in ["weapon","ring"] else "extras"
			counts[k]=counts.get(k,0)+1
			seen[i]=true
	check(all_legacy.is_empty() and replica==547,"legacy coverage")
	check(counts=={"weapon":78697,"armor":16050,"ring":6100,"extras":5360} and seen.size()==106207,"coverage "+str(counts))
	for bucket in ar.buckets:
		for i in bucket:check(not ar.get_item(i).has("legacy"),"quest gates in random chest rewards")
	var available={}
	for key in ar.sources:available[ar.sources[key]]=true
	var total=0
	for k in g.npcs:
		if not k.begins_with("find86_"):continue
		g.loot86.interact(k)
		var row=g.loot86.rewards()[-2]
		var key=row[0].trim_prefix("mat_")
		available[key]=true
		var stock=s.hw_stock.get(key,0)
		g.loot86.act("take:"+str(g.loot86.rewards().size()-2))
		check(s.hw_stock[key]==stock+2 and row not in g.loot86.rewards(),"chest "+k)
		g.show_screen("")
		g.loot86.interact(k)
		check(row not in g.loot86.rewards(),"permanent chest "+k)
		g.show_screen("")
		total+=1
	check(total==52 and available.size()==81,"findable materials")
	var sword=ar.lookup.hw1_sword_0_0
	var wood=ar.variant_for(sword,"wood")
	var metal=ar.variant_for(sword,"mithril")
	var leather=ar.variant_for(sword,"pig")
	var dragon=ar.variant_for(ar.lookup.hw1_armor_0_1,"dragonhide")
	var ring=ar.variant_for(ar.lookup.hw1_ring_0_1,"ruby")
	var other=ar.variant_for(ring,"emerald")
	check(ar.get_item(wood).mode=="practice" and ar.get_item(wood).hardness==58 and a.materials(wood)==0,"training")
	check(ar.get_item(metal).hardness==224 and ar.get_item(leather).part=="Griffwicklung","sword")
	check(ar.get_item(dragon).part=="Schuppen" and ar.get_item(dragon).hardness==218,"dragon scale")
	check(ar.variant_for(ar.lookup.hw1_bow_0_0,"basalt")==-1 and ar.variant_for(ring,"linen")==-1,"exclude")
	s.coins=50000
	s.metal=99
	s.box_lv=60
	var prev=s.coins
	var stock=s.hw_stock.duplicate()
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(metal)]].p
	a.craft(metal)
	check(a.have(metal)==0 and s.coins==prev and s.hw_stock==stock,"level gate")
	s.trade.fill(10)
	var final_id=a.ITEMS.size()-1
	check(ar.get_item(final_id).legacy==a.ritter+1,"legacy slot")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(final_id)]].p
	a.craft(final_id)
	check(a.have(final_id)==0 and s.coins==prev,"original required")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(wood)]].p
	a.craft(wood)
	check(a.qty(wood)==1 and ar.stock(wood)==4 and s.coins==prev-8,"stock")
	var full=ar.surcharge(metal)
	ar.salvage("hw100")
	check(full==116 and ar.surcharge(metal)==58,"automatic shortage")
	prev=s.coins
	var price=a.price(metal)
	s.coins=price-1
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(metal)]].p
	a.craft(metal)
	check(a.have(metal)==0 and ar.stock(metal)==1 and s.coins==price-1,"failed trade atomic")
	s.coins=prev
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(metal)]].p
	a.craft(metal)
	check(a.qty(metal)==1 and s.coins==prev-price and ar.stock(metal)==0 and a.qty(wood)==1,"half sourced")
	for id in [leather,dragon,ring,other]:
		g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(id)]].p
		a.craft(id)
		check(a.qty(id)==1,"craft "+str(id))
	a.equip(metal)
	a.equip(dragon)
	a.ring(ring,3)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(metal,0)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(ring,2)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(metal,"enchant",1)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(ring,"enchant",2)
	check(g.hero.outfit_data.ring_models[3][0].mat=="ruby","ring model")
	check(ar.runes(metal)==[0] and ar.runes(wood)==[] and ar.runes(other)==[] and ar.runes(ring)==[2] and s.enchanted[metal]==1 and s.enchanted[ring]==2,"instance effects")
	var stats={"attack":0,"guard":0,"life":0,"mana":0,"magic":0,"speed":0}
	ar.recount([ring,other],stats)
	check(ar.count_set(other)==1,"distinct designs")
	a.recount()
	for step in 57:
		ar.spoil(wood,1)
		ar.spoil(metal,1)
	check(s.tough[wood]==2 and s.tough[metal]==75,"wear accumulation")
	ar.spoil(wood,1)
	check(s.tough[wood]==0 and a.value(wood)==0,"broken")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(wood)]].p
	a.modify(wood,"repair")
	check(s.tough[wood]==100 and not s.hw_abrasion.has(wood),"repair")
	a.award(a.ritter+1)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(final_id)]].p
	a.craft(final_id)
	check(a.have(final_id)==1 and a.have(a.ritter+1)==1,"last id and precursor")
	a.preset(0,true)
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	s=g.s
	check(s.hw_stock.wood==4 and a.have(final_id)==1 and a.have(wood)==1 and a.worn(metal)==1 and a.worn(ring)==1,"round trip")
	check(s.tough[metal]==75 and s.hw_abrasion[metal]==100 and s.enchanted[metal]==1 and ar.runes(metal)==[0],"residual wear and enchant")
	ar.spoil(metal,167)
	check(s.tough[metal]==0 and ar.current().is_empty(),"mithril lasts 224")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(metal)]].p
	a.modify(metal,"repair")
	check(ar.current().mat=="mithril" and ar.runes(metal)==[0],"magic restored")
	if a.carried()>=a.capacity():
		a.unring(3,0)
		check(a.worn(ring)==1,"full bag does not lose ring")
		a.transfer(wood,"box",true)
	a.unring(3,0)
	check(not g.hero.outfit_data.has("ring_models"),"ring removed")
	print("MATERIALS ",counts," legacy ",replica," tests ",passed," failures ",failed)
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
