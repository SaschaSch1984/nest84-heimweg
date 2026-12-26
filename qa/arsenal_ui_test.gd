extends SceneTree
# Isolated test of the actual inventory actions. Keep profile files in /tmp.
# XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/arsenal_ui_test.gd"
var g
var w
var h
var a
var ar
var ws
var passed=0
var failed=0

func _initialize():call_deferred("run")
func ck(cond,label):
	if cond:passed+=1
	else:
		failed+=1
		printerr("FAIL ",label)
func draw(label):
	h.queue_redraw()
	await process_frame
	await process_frame
	for j in h.hot.size():
		var pair=h.hot[j]
		if not Rect2(Vector2.ZERO,h.size).encloses(pair[0]):
			ck(false,"outside area "+label+" "+str(pair))
		for k in j:
			if pair[0].intersects(h.hot[k][0]):ck(false,"overlap "+label+" "+str(pair)+" "+str(h.hot[k]))
	ck(h.hot.size()>=3 if label=="loot" else h.hot.size()>7,"interactive "+label)
func tap(id):
	for pair in h.hot:
		if pair[1]==id:
			h.down(-1,pair[0].get_center())
			passed+=1
			return
	ck(false,"click area missing "+id)
func type_word(query):
	for c in query:
		var e=InputEventKey.new()
		e.pressed=true
		e.unicode=c.unicode_at(0)
		e.keycode=e.unicode
		h._input(e)
	var done=InputEventKey.new()
	done.pressed=true
	done.keycode=KEY_ENTER
	h._input(done)

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	# Built-in catalog only in this suite. Pack IDs and variants are checked together in materials89.gd.
	g.inv.arsenal.custom.definitions.clear()
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.s.welcome=true
	a=g.inv
	ar=a.arsenal
	h=g.hud
	w=g.closet
	ws=w.workshop
	h.action("pack")
	await draw("pack")
	tap("i:tab:6")
	await draw("all")
	ck(w.tab==6 and w.item==ar.start and ws.rows.size()==ar.base_end-ar.start,"armory")
	var uniq={}
	for id in ws.rows:uniq[id]=true
	ck(uniq.size()==ws.rows.size(),"no duplicates")
	var looks=g.s.worn.duplicate()
	var wear=g.s.tough.duplicate()
	tap("i:ars:mode:4")
	await draw("preview")
	tap("i:ars:spin:1")
	await draw("turn")
	for n in 4:
		tap("i:ars:stage:"+str(n))
		await draw("stage"+str(n))
		ck(h.doll.outfit_data.arsenal.weapon.wear==n,"preview stage")
	tap("i:ars:cycle:1")
	await draw("next")
	ck(h.doll.outfit_data.arsenal.weapon.kind=="bow","bow preview")
	tap("i:ars:cycle:-1")
	await draw("previous")
	ck(g.s.worn==looks and g.s.tough==wear and g.hero.outfit_data.get("arsenal",{}).is_empty(),"preview side effects")
	tap("i:ars:mode:0")
	await draw("browse")
	tap("i:ars:page:-1")
	await draw("last")
	ck(w.page==ceili(float(ws.rows.size())/18)-1,"wrap")
	tap("i:ars:page:1")
	await draw("return")
	ck(w.page==0,"forward")
	tap("i:ars:group:1")
	await draw("weapons")
	ck(ws.rows.size()==1007,"1000 + 7 weapons")
	tap("i:ars:menu:0")
	await draw("types")
	tap("i:ars:filter:1")
	await draw("swords")
	ck(ws.rows.size()==50,"50 swords")
	tap("i:ars:menu:2")
	await draw("rarity")
	tap("i:ars:filter:1")
	await draw("common")
	ck(ws.rows.size()==10,"10 common")
	tap("i:ars:menu:1")
	await draw("sets")
	tap("i:ars:filter:1")
	await draw("one")
	ck(ws.rows.size()==1,"single")
	var sword=w.item
	g.s.coins=2500
	g.s.metal=99
	g.s.trade.fill(10)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(w.item)]].p
	await draw("station")
	tap("i:ars:craft")
	await draw("owned")
	ck(a.qty(sword)==1,"craft")
	tap("i:ars:wear")
	await draw("equipped")
	ck(a.worn(sword)==1,"equip")
	tap("i:ars:mode:1")
	await draw("runes")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	await draw("station")
	tap("i:ars:rune:0")
	await draw("installed")
	ck(0 in ar.runes(sword),"rune")
	tap("i:ars:mode:2")
	await draw("magic")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	await draw("station")
	tap("i:ars:enchant:1")
	await draw("charmed")
	ck(g.s.enchanted.get(sword,-1)==1 and 0 in ar.runes(sword),"enchant + rune")
	tap("i:ars:mode:3")
	await draw("set")
	tap("i:ars:related")
	await draw("related")
	ck(ws.rows.size()>100,"set rows")
	for row in ws.rows:ck(ar.get_item(row).house==ar.get_item(sword).house,"set family")
	a.wear("weapon",100)
	await draw("broken")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(w.item)]].p
	await draw("station")
	tap("i:ars:repair")
	await draw("repaired")
	ck(g.s.tough[sword]==100,"repair")
	tap("i:ars:fit")
	await draw("atelier")
	ck(w.tab==5 and w.item==sword,"actual equipped weapon")
	tap("i:inspect")
	await draw("single")
	ck(w.tab==6 and w.item==sword,"direct armory")
	tap("i:ars:reset")
	await draw("reset")
	tap("i:ars:search")
	type_word("Armbrust")
	await draw("search")
	ck(ws.rows.size()>=50 and ws.rows.size()<150,"search")
	tap("i:ars:search")
	type_word("xyzzz")
	await draw("empty")
	ck(ws.rows.is_empty() and w.item==-1,"empty")
	tap("i:ars:reset")
	await draw("reset")
	tap("i:ars:search")
	type_word("W".repeat(32))
	await draw("long_query")
	tap("i:ars:reset")
	await draw("reset")
	tap("i:ars:group:2")
	await draw("armor")
	ck(ws.rows.size()==210,"armor")
	tap("i:ars:menu:3")
	await draw("weight")
	tap("i:ars:filter:3")
	await draw("heavy")
	ck(ws.rows.size()==70,"weight")
	tap("i:ars:group:4")
	await draw("other")
	ck(ws.rows.size()==70,"extras")
	tap("i:ars:group:3")
	await draw("rings")
	ck(ws.rows.size()==100,"rings")
	var ring=w.item
	tap("i:ars:mode:4")
	await draw("ring_preview")
	tap("i:ars:stage:2")
	await draw("ring_wear")
	tap("i:ars:mode:0")
	await draw("ring_again")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(w.item)]].p
	await draw("station")
	tap("i:ars:craft")
	await draw("ring")
	ck(a.have(ring)==1,"craft ring")
	tap("i:ars:wear")
	await draw("fingers")
	ck(w.item==ring and w.tab==2,"finger selection")
	tap("i:ring")
	await draw("finger")
	ck(a.worn(ring)==1,"ring worn")
	tap("i:inspect")
	await draw("owned_ring")
	ck(w.item==ring and w.tab==6 and ws.owned,"inspect owned")
	tap("i:tab:0")
	await draw("look")
	ck(w.item==sword,"outfit selection")
	tap("i:slot:weapon")
	await draw("bag")
	tap("i:item:"+str(sword))
	await draw("selected")
	tap("i:inspect")
	await draw("back")
	ck(w.item==sword and w.tab==6 and ws.owned,"inspect from bag")
	h.action("i:tab:6")
	h.action("i:ars:reset")
	# 0.8.6 reuses the inventory icon path in its two-column chest panel.
	var loot_id=ar.start+5
	g.loot86.open("arsenal_ui","Probe",[[loot_id,1]])
	await draw("loot")
	tap("loot86:take:0")
	ck(a.have(loot_id)==1 and g.loot86.rewards().is_empty(),"loot transfer")
	h.action("pack")
	h.action("i:tab:6")
	await draw("after_loot")
	ck(ws.rows.size()==1387 and w.tab==6,"return from chest")
	# The selected item can be tried on, never awarded or modified by preview.
	var before=g.s.worn.duplicate()
	var previewed={}
	var inventory=g.s.bag_items.duplicate()
	var tough=g.s.tough.duplicate()
	for id in ws.rows:
		var d=ar.get_item(id)
		if d.kind in previewed or d.slot=="ring":continue
		previewed[d.kind]=true
		h.action("i:ars:select:"+str(id))
		h.action("i:ars:mode:4")
		h.action("i:ars:stage:2")
		var sample=h.doll.outfit_data.get("arsenal",{}).get(d.slot,{})
		ck(sample.get("kind")==d.kind and sample.get("wear")==2,"try on "+d.kind)
		h.action("i:ars:mode:0")
		await process_frame
	ck(previewed.size()==34,"all 3D kinds")
	ck(g.s.worn==before and g.s.bag_items==inventory and g.s.tough==tough,"no items changed in preview")
	await materials(sword)
	print("Arsenal UI ",passed," passed, ",failed," failed")
	for p in g.soundbanks:p.stop()
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)

func materials(sword):
	h.action("i:ars:reset")
	await draw("designs")
	ck(w.item==sword and ws.rows.size()==1387,"base designs")
	tap("i:ars:materials")
	await draw("material")
	ck(ws.showing_materials and ws.material_choices==ar.choices(sword),"all legal choices")
	tap("i:ars:matpage:1")
	await draw("second_page")
	ck(ws.material_page==1,"material page")
	tap("i:ars:matpage:-1")
	await draw("first_page")
	tap("i:ars:search")
	type_word("zzzz")
	await draw("bad_material")
	ck(ws.material_choices.is_empty() and w.item==sword,"empty material selection")
	tap("i:ars:matreset")
	await draw("reset_material")
	tap("i:ars:search")
	type_word("Mithril")
	await draw("filtered_material")
	ck(ws.material_choices.size()==1,"mithril available")
	if ws.material_choices.size()!=1:return
	var id=ws.material_choices[0]
	tap("i:ars:matpick:"+str(id))
	await draw("mithril")
	var d=ar.get_item(id)
	ck(w.item==id and d.material=="Mithril" and d.base_id==sword and id>=ar.base_end,"mithril sword")
	ck(id in ws.rows and ws.rows.size()==1387,"one item per design")
	ck(ar.runes(id).is_empty() and 0 in ar.runes(sword),"independent sockets")
	tap("i:ars:mode:4")
	await draw("mithril_preview")
	ck(h.doll.outfit_data.arsenal.weapon.mat==d.mat and a.worn(sword)==1 and a.have(id)==0,"preview before crafting")
	tap("i:ars:mode:0")
	await draw("mithril_list")
	tap("i:ars:materials")
	await draw("reopen")
	ck(ws.material_page==int(ar.choices(sword).find(id)/ws.MATERIALS_PER_PAGE),"selected page")
	g.s.coins=100000
	g.s.metal=99
	g.s.trade.fill(10)
	var price=a.price(id)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(w.item)]].p
	await draw("station")
	tap("i:ars:craft")
	await draw("forged")
	ck(a.qty(id)==1 and g.s.coins==100000-price,"craft including materials")
	tap("i:ars:wear")
	await draw("worn")
	ck(a.worn(id)==1 and a.worn(sword)==0 and a.qty(sword)==1,"switch material")
	tap("i:ars:mode:1")
	await draw("variant_runes")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	await draw("station")
	tap("i:ars:rune:1")
	await draw("variant_inscribed")
	tap("i:ars:mode:2")
	await draw("variant_magic")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	await draw("station")
	tap("i:ars:enchant:2")
	await draw("variant_enchanted")
	ck(ar.runes(id)==[1] and ar.runes(sword)==[0] and g.s.enchanted.get(id)==2 and g.s.enchanted[sword]==1,"independent upgrades")
	tap("i:tab:0")
	await draw("variant_view")
	tap("i:slot:weapon")
	await draw("variant_bag")
	tap("i:item:"+str(id))
	await draw("variant_bag_selection")
	tap("i:inspect")
	await draw("variant_inspect")
	ck(w.item==id and ws.owned and id in ws.rows and sword in ws.rows,"show both owned versions")
	tap("i:ars:search")
	type_word("Mithril")
	await draw("owned_material")
	ck(ws.rows==[id],"owned material filter")
	tap("i:ars:wear")
	g.s.box_lv=10
	a.transfer(id,"box",true)
	h.action("i:ars:own")
	h.action("i:ars:own")
	await draw("stored_material")
	ck(ws.owned and ws.rows==[id] and w.item==id and id in g.s.box,"stored variant")
	tap("i:ars:stored")
	await draw("retrieved_material")
	ck(a.qty(id)==1 and ar.runes(id)==[1] and g.s.enchanted.get(id)==2,"retrieve upgraded variant")
	tap("i:ars:reset")
	await draw("global_reset")
	tap("i:ars:search")
	type_word("Südtor Mithril")
	await draw("global_material")
	ck(id in ws.rows,"combine material and design")
	for name in ["Schweinsleder","Drachenschuppenhaut"]:
		tap("i:ars:reset")
		await draw("reset_leather")
		tap("i:ars:group:2")
		await draw("leather_armor")
		tap("i:ars:search")
		type_word(name)
		await draw("find_leather")
		ck(w.item>=ar.base_end and ar.get_item(w.item).material==name,"armor material "+name)
		if w.item<ar.base_end:continue
		tap("i:ars:materials")
		await draw("leather")
		tap("i:ars:materials")
		await draw("back_from_material")
