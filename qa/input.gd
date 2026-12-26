extends SceneTree
var g
var h
var clicks=0
var failed=0
func _initialize():
	call_deferred("run")
func check(v,n):
	if not v:
		failed+=1
		print("ERROR: ",n)
	else:print("OK ",n)
func frames():
	await process_frame
	await RenderingServer.frame_post_draw
func key(code):
	var k=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	h._input(k)
	await frames()
func click(id,touch=false):
	await frames()
	var pos=null
	for item in h.hot:
		if item[1]==id:pos=item[0].get_center()
	if pos==null:
		check(false,"No button "+id+" in "+g.menu)
		return
	var ev
	if touch:ev=InputEventScreenTouch.new()
	else:
		ev=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT
	ev.position=pos
	ev.pressed=true
	h._input(ev)
	ev.pressed=false
	h._input(ev)
	clicks+=1
	await frames()
func run():
	if OS.get_environment("XDG_DATA_HOME")=="" or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	h=g.hud
	if OS.get_environment("HEIM_TEST_UI_ONLY")=="1":root.disable_3d=true
	await frames()
	await click("choose")
	await click("slot:1")
	await click("m:tab:4")
	await click("m:set:sex:1")
	await click("m:set:folk:6")
	await click("m:past:1")
	await click("m:tab:2")
	await click("m:set:hair:1")
	await click("startclass")
	await click("cl:pick:1")
	await click("begin:1")
	for i in 12:
		if g.started:break
		await frames()
	check(g.menu=="dialog" and g.s.build[0]==1,"Start")
	await click("dialog:0")
	check(not g.s.house and not g.theo.visible and not g.s.theo_found, "Solo")
	check(g.worldbook.d.origin==0,"Vorleben")
	var player_pos=g.a
	g.a=g.npcs.find86_0.p
	g._process(.01)
	await key(KEY_E)
	check(g.menu=="loot86","Truhe")
	var initial=g.s.coins
	var gift=g.loot86.rewards()[0][1]
	await click("loot86:take:0")
	check(g.s.coins==initial+gift,"ein Stapel")
	await click("loot86:all")
	check(g.loot86.rewards().is_empty(),"ganze Truhe")
	await key(KEY_ESCAPE)
	g.a=player_pos
	g._process(.01)
	await key(KEY_F1)
	check(g.menu=="worldbook","F1")
	for p in g.worldbook.TAB:
		await click("worldbook:"+p)
		check(g.worldbook.page==p,"Weltbuch "+p)
	await click("worldbook:atlas")
	await click("routes86:map:5")
	await click("routes86:seat:1")
	await click("routes86:section:1")
	check(g.routes86.atlas_id==5 and g.routes86.seat==1 and g.routes86.section==1,"Nymara")
	await click("worldbook:routes")
	await click("routes86:tab:1")
	await click("routes86:page:1")
	await click("routes86:pick:kiln")
	check(g.routes86.dest=="kiln","Feuertiegel")
	await click("worldbook:guild")
	await click("worldbook:name:guild")
	await key(KEY_ESCAPE)
	check(g.worldbook.typing=="" and g.menu=="worldbook","Namenswahl")
	await click("close")
	check(g.s.portrait.sex==1 and g.s.portrait.folk==6,"Herkunft")
	await click("classes")
	await click("cl:pick:10")
	await click("cl:equip:1")
	check(g.classes.slot(1)==10,"Nebenklasse")
	await click("cl:tree:2")
	await click("cl:learn")
	await click("cl:node:1")
	await click("cl:learn")
	check(g.classes.is_trained(10,2,1) and g.classes.left(10)==0,"Talente")
	await click("cl:refund")
	check(g.classes.left(10)==0,"Vor Rückfrage")
	await click("cl:refund")
	check(g.classes.left(10)==2,"Kostenlos zurück")
	await click("cl:learn")
	check(g.classes.label(10)=="Blitzmagier","Spezialisierung")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	check(g.menu=="","Klassenfenster geschlossen")
	# Arrive in the live world first so normal NPC culling sees the blacksmith.
	var before_work=g.a
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p+Vector2(0,1.3)
	g._process(.01)
	check(g.inv.work.allowed(0),"Schmiedin vor Ort")
	await key(KEY_X)
	await click("profession")
	await click("job:choose:0")
	await click("job:learn")
	await click("job:pairs")
	check(g.beruf.active(0)==0 and g.beruf.mode==1,"Berufsfach")
	await key(KEY_Z)
	g.a=before_work
	g._process(.01)
	await key(KEY_1)
	await key(KEY_2)
	check(g.battle.art_cd[0]>0 and g.battle.art_cd[1]>0 and g.battle.link_source==10,"Klassenkombo")
	for tick in 8:g.battle.tick(.05)
	check(g.battle.spirits.size()==2 and g.battle.spirits[0].p.distance_to(g.battle.spirits[1].p)>2.0,"Getrennte Positionen im Wolfsrudel")
	await key(KEY_F8)
	check(not g.polish.active,"outdoor mode off")
	await key(KEY_F8)
	check(g.polish.active,"outdoor mode")
	await key(KEY_ESCAPE)
	await click("guide:4")
	await click("polish")
	check(not g.s.outdoor_detail and not g.polish.active,"classic")
	await key(KEY_ESCAPE)
	await key(KEY_U)
	await click("i:fill")
	check(g.inv.width(9)==3 and g.inv.worn(g.inv.ringstart)==10,"30 Ringe")
	await key(KEY_U)
	await key(KEY_O)
	await click("i:study")
	check(g.s.box_lv==1,"Itembox")
	await key(KEY_O)
	await key(KEY_T)
	await click("t:pace:60")
	await click("t:wait:3")
	check(g.s.tempo==60 and g.s.hour>11.9 and g.s.hour<12.5,"Warten")
	await key(KEY_P)
	await click("p:tab:3")
	before_work=g.a
	g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
	await click("p:horse")
	g.a=before_work
	check(g.company.riding,"Reiten")
	await key(KEY_V)
	await key(KEY_N)
	await click("dialog:0")
	for station in ["mira","jorin","mira","pawprint","threadbare","lostfriend"]:
		for j in 1600:
			g._process(.05)
			if g.route.is_empty():break
		check(g.near==station,"near "+station)
		await key(KEY_E)
		if OS.get_environment("SHOTS")!="":
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+station+".png")
		match station:
			"mira":
				if not g.s.mail:await click("dialog:1")
				else:
					await click("dialog:0")
					await click("deliver")
					await click("dialog:0")
			"jorin":await click("dialog:1")
			_:await click("dialog:0")
	check(g.s.theo_found,"reunited")
	await click("dialog:0")
	await key(KEY_H)
	check(g.menu=="lives","Lebensbuch")
	await key(KEY_H)
	await key(KEY_K)
	await click("tt:2")
	await click("sk:2")
	await click("equip")
	check(g.s.build[2]==2 and g.s.lp==3,"Theos Bellen")
	await key(KEY_ESCAPE)
	await click("map",true)
	await click("cart:pick:brannok",true)
	await click("cart:walk",true)
	check(not g.route.is_empty(),"Lauf zum Tor")
	for z in 1000:
		if g.route.is_empty():break
		g._process(.05)
	check(g.near=="brannok","Brannok")
	await click("interact",true)
	await click("dialog:0",true)
	await click("dialog:0",true)
	for z in 1000:
		if g.route.is_empty():break
		g._process(.05)
	check(g.near=="asgard","Asgard")
	await key(KEY_E)
	await click("dialog:0")
	check(g.s.dog,"Theo")
	await click("dialog:1")
	await key(KEY_C)
	await click("roses")
	check(g.menu=="roses","Hausakte")
	await click("walkdirect:tavia")
	check(g.track=="tavia","Nächstes Ziel")
	await key(KEY_ESCAPE)
	await click("save")
	await click("home")
	await click("continue")
	await click("slot:1")
	for i in 12:
		if g.started:break
		await frames()
	check(g.s.dog and g.inv.width(9)==3 and g.s.tempo==60 and g.s.box_lv==1 and g.s.welcome and g.s.build[2]==2 and g.s.lp==3 and g.s.rank==0,"Fortsetzen")
	check(g.classes.slot(1)==10 and g.classes.label(10)=="Blitzmagier" and g.beruf.active(0)==0 and g.s.portrait.folk==6,"Klassen, Beruf und Volk nach Laden")
	await key(KEY_F9)
	check(g.menu=="saga","Abenteuer")
	await click("saga:page:6")
	await click("saga:iron:pick:1")
	check(g.saga.forge.pick==1,"Rudelring")
	await click("saga:page:1")
	check(g.menu=="moped","Karl")
	await key(KEY_ESCAPE)
	g.show_screen("")
	await key(KEY_F9)
	await click("saga:page:2")
	check(g.menu=="legion","Seelenbund")
	await click("saga")
	await click("saga:page:3")
	check(g.menu=="domain","Sternenhort")
	await key(KEY_ESCAPE)
	g.show_screen("")
	await key(KEY_F6)
	check(g.menu=="codex","Grimoire")
	await click("cx:grid")
	await click("cx:class:5")
	await click("cx:select:525")
	await click("cx:learn")
	await click("cx:favorite")
	await click("cx:slot:0")
	var co=g.codex
	check(co.in_book(525) and co.slot_set.bars[0]==525 and co.state.favorite.has(525),"Nekromant und Favorit")
	await click("cx:foot:4")
	await click("cx:when:0:1")
	check(co.slot_set.triggers[0]==1,"Reaktion")
	await click("cx:tab:4")
	await click("cx:save")
	check(not co.state.sets[0].is_empty(),"Set")
	await click("cx:tab:5")
	await click("cx:bind:0")
	await key(KEY_F10)
	check(co.state.keys[0]==KEY_F10,"Taste geändert")
	await key(KEY_F6)
	g.s.mp=g.maxmp()
	await key(KEY_F10)
	check(co.level(525)==2,"Umbelegter Ruf")
	await key(KEY_F5)
	check(co.slot_set.bar==1,"Leiste")
	await key(KEY_Y)
	check(g.menu=="academy","Akademie")
	await key(KEY_ESCAPE)
	g.show_screen("")
	g.s.done=[0,1,2,3,4,5,6,7]
	g.story.exam()
	await click("dialog:0")
	await click("dialog:1")
	check(g.s.rank==0,"Bestanden bleibt F")
	await click("dialog:1")
	check(g.s.rank==0,"Abgelehnt bleibt F")
	g.story.exam()
	await click("dialog:0")
	await click("dialog:1")
	await click("dialog:0")
	check(g.s.rank==1,"Freiwillig E")
	g.story.exam()
	await click("dialog:0")
	await click("dialog:2")
	await click("dialog:0")
	check(g.s.rank==2,"Freiwillig D")
	g.show_screen("pause")
	await click("credits")
	await click("licenses")
	check(h.licenses.text.length()>99000,"Lizenzen")
	await key(KEY_ESCAPE)
	print("UI actions ",clicks," failures ",failed)
	quit(1 if failed>0 else 0)
