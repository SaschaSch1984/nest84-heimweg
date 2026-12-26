extends SceneTree
# End-to-end new game, movement, conversation, save files, both reunions and migration.
var g
var passed=0
var failed=0
var dir=OS.get_environment("SHOTS")
func _initialize():call_deferred("run")
func ck(cond,label):
	if not cond:
		failed+=1
		print("FAIL ",label," ",g.a," ",g.menu," ",g.near," ",g.track)
	else:passed+=1
func shot(id):
	if dir=="":return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir+"/"+id+".png")
func visit(id):
	g.walk_to(id)
	for i in 1200:
		g._process(.05)
		if g.route.is_empty():break
	ck(g.near==id,"arrival "+id)
	g.interact()
func answer(id):
	for opt in g.story.options:
		if opt[1]==id:
			g.story.act(id)
			return
	ck(false,"option "+id+" in "+str(g.story.options))
func reload_slot():
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	ck(g.started,"slot loaded")
func old_version():
	# Simulate a 0.3.0 profile. This version had no separate Theo flag.
	var copy=g.s.duplicate(true)
	for key in ["theo_found","paw_way","paw_step"]:copy.erase(key)
	copy.house=false
	copy.estate=false
	copy.dog=false
	copy.rose=0
	copy.room="haus"
	copy.pos=Vector2(0,0)
	var path="user://heimweg_03_3.sav"
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_var(copy)
	file.close()
	var previous=FileAccess.get_sha256(path)
	g.to_title()
	g.choose_slot(3)
	await g.begin(-1)
	ck(g.s.house and g.room=="haus","old indoor save")
	ck(g.s.theo_found and g.theo.visible and not g.s.dog,"legacy player retains Theo before meeting Asgard")
	ck(FileAccess.file_exists("user://heimweg_e2_0816_3.sav") and FileAccess.get_sha256(path)==previous,"independent saves")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if not g.slots_empty():
		quit(1)
		return
	for path in 2:
		g.choose_slot(path+1)
		await g.begin(0)
		g.optsound=false
		ck(g.menu=="dialog" and not g.theo.visible and not g.s.theo_found,"solo prologue")
		await shot("prolog")
		answer("close")
		ck(not g.s.house and not g.s.estate and not g.theo.visible,"no house and no following dog")
		ck(g.inv.variant("cloak")==1 and g.inv.have(15)==0 and g.inv.locked(15),"plain cloak")
		g._process(.05)
		await shot("anfang")
		g.hud.action("skills")
		g.hud.action("tt:2")
		g.hud.action("sk:2")
		g.hud.action("equip")
		ck(g.s.lp==3 and g.s.build[2]==0 and g.menu=="dialog","no barking")
		g.show_screen("")
		g.battle._revive()
		ck(not g.theo.visible and not g.msg.contains("Theo"),"solo respawn")
		visit("brannok")
		g.story.act("ask")
		ck(not g.gate_open and not g.s.welcome,"no early rose")
		visit("mira")
		visit("jorin")
		if path==0:visit("mira")
		else:
			visit("gilde")
			visit("mira")
		g.story.turn_in(0)
		ck(g.s.done==[0] and g.s.paw_step==0,"unlocked")
		await shot("mira")
		answer("walk:pawprint")
		for i in 3:
			var id=g.trail.KEYS[i]
			await reload_slot()
			ck(g.s.paw_step==i and not g.s.theo_found and not g.theo.visible,"trail restored "+id)
			ck(id in g.npcs and not g.room,"correct clue")
			g.hud.action("trail")
			answer("walk:"+id)
			for j in 1200:
				g._process(.05)
				if g.route.is_empty():break
			ck(g.near==id,"arrived at "+id)
			await shot("fund"+str(i))
			g.interact()
			ck(g.menu=="dialog","read clue")
			await shot("spur"+str(i))
			answer(["trail:one","trail:two","trail:whistle" if path==0 else "trail:kneel"][i])
		ck(g.s.theo_found and g.theo.visible and g.s.paw_way==1-path,"reunion")
		await shot("hallo")
		answer("close")
		g._process(.05)
		await shot("zweit")
		ck(g.s.paw_step==3 and not "lostfriend" in g.npcs and not g.s.dog,"no duplicated dog, no Asgard shortcut")
		await reload_slot()
		ck(g.s.theo_found and g.theo.visible and not "lostfriend" in g.npcs,"Theo persisted")
		for key in ["chronicle","lives"]:
			g.hud.action(key)
			ck(g.menu==key,key+" available")
		g.hud.action("skills")
		g.hud.action("tt:2")
		g.hud.action("sk:2")
		g.hud.action("equip")
		ck(g.s.build[2]==2,"bark learned")
		g.show_screen("")
		g.battle._revive()
		ck(g.theo.visible and g.msg.contains("Theo"),"Theo helps")
		visit("brannok")
		answer("ask")
		visit("asgard")
		answer("pet")
		visit("tavia")
		visit("wagon")
		answer("sniff")
		visit("tavia")
		answer("fix")
		visit("asgard")
		ck(g.inv.have(15)==0 and g.inv.locked(15),"until formal friendship")
		answer("friends")
		ck(g.s.rose==1 and g.inv.have(15)==1 and not g.inv.locked(15),"earned rose")
		g.inv.equip(15)
		ck(g.inv.variant("cloak")==6,"worn")
		g.story.act("enemy")
		ck(g.inv.have(15)==1 and g.inv.variant("cloak")==1 and g.inv.locked(15),"disavowed")
		g.story.act("peace")
		ck(g.inv.locked(15) and g.s.rank==0,"neutral and F")
		if path==1:await old_version()
		g.to_title()
		await process_frame
	print("Spur checks ",passed+failed," failures ",failed)
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)

