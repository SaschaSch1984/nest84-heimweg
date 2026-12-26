extends SceneTree
var g
var checks=0
var failed=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not ProjectSettings.globalize_path("res://").begins_with(temp.get_base_dir()+"/"):
		quit(3)
		return
	var initial=OS.get_cmdline_user_args()[0]=="old"
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	for slot in [1,2]:
		g.choose_slot(slot)
		if initial:
			ck(g.FILE=="user://heimweg_e1_0816_%d.sav"%slot,"base")
			await g.begin(slot)
			g.set_process(false)
			g.show_screen("")
			g.s.coins=41213+slot
			if slot==1:
				g.transition("gilde",Vector2(9,-4))
				g.dispatch("maptable")
				g.hud.action("charts816:get:world")
				g.hud.action("charts816:get:world")
				g.charts.book.notes.world={"day":g.s.day,"text":"Karte im Archiv"}
				g.arvenna.progress.surveyed=["P14"]
				g.s.lease816.home_end=g.s.day+7
				g.s.lease816.bond=700
			ck(g.save_game(),"primary")
			g.to_title()
			continue
		ck(g.FILE=="user://heimweg_e2_0816_%d.sav"%slot,"private path")
		var base=g.read_slot()
		ck(base.coins==41213+slot,"old balance")
		await g.begin(-1)
		g.set_process(false)
		g.show_screen("")
		g.arvenna.open()
		if slot==2:
			ck(g.menu=="charts816" and g.charts.book.owned.is_empty(),"no new world licence")
		else:
			ck(g.menu=="arvenna816" and g.charts.book.owned.size()==1,"single chart")
			g.hud.action("arvenna816:pick:a06")
			g.hud.action("arvenna816:site")
			ck(g.menu=="site_e1","view")
			await physics_frame
			g.hud.back()
			ck(g.menu=="arvenna816","returned")
		for prop in ["coins","name","day","rank","room","pos","chest_items","worn","charts816","lease816","economy816","house","done"]:
			ck(g.s[prop]==base[prop],prop)
		ck(g.arvenna.progress.surveyed==base.arvenna816.surveyed,"survey")
		g.s.coins+=23
		ck(g.save_game(),"write isolated profile")
		g.to_title()
		await g.begin(-1)
		g.set_process(false)
		ck(g.s.coins==base.coins+23,"E2 priority")
		g.to_title()
	print("CARRY E2 checks=",checks," failures=",failed)
	quit(0 if failed==0 else 1)
