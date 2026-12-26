extends SceneTree
func _initialize():call_deferred("run")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var old=ProjectSettings.get_setting("application/config/version")=="0.6.5"
	for i in 3:
		g.choose_slot(i+1)
		var path="user://heimweg_06_%d.sav"%(i+1)
		if old:
			g.creating=[i,3-i,i+1,i%2]
			g.new_name=["Alrik","Lumi","Falk"][i]
			await g.begin(i)
			g.show_screen("")
			if i>0:
				g.s.done=[0]
				g.classes.assign(10,1)
				g.classes.award(200)
				g.codex.grant(525)
				g.codex.assign(525,"bars",3)
				g.codex.state.favorite[525]=true
				g.s.paw_step=1 if i==1 else 3
				g.s.theo_found=i==2
				g.s.house=i==2
				g.s.outdoor_detail=true
				g.s.tempo=60
				g.s.coins=12+40*i
				g.inv.equip(g.inv.find("head",2))
				g.enter("gilde" if i==1 else "haus")
			g.save_game()
		else:
			var before=g.read_slot()
			var digest=FileAccess.get_sha256(path)
			await g.begin(-1)
			for k in ["name","skin","day","hour","done","lv","coins","room","outdoor_detail","theo_found","paw_step","house","tempo","worn","known","rank","build","disciplines","specialty","trade","portrait","rings"]:
				if g.s[k]!=before[k]:
					print("FAIL ",k," before ",before[k]," now ",g.s[k])
					quit(1)
					return
			if i>0:assert(g.codex.state.favorite.has(525) and g.codex.slot_set.bars[3]==525)
			assert(g.s.has("portrait") and digest==FileAccess.get_sha256(path))
			assert(FileAccess.file_exists("user://heimweg_086_%d.sav"%(i+1)))
			g.to_title()
			await g.begin(-1)
		print("Slot ",i+1," ",g.s.name," zone ",g.room," quest ", g.s.paw_step," hero ",g.s.skin," head ",g.hero.outfit_data.head)
		g.to_title()
	g.queue_free()
	await process_frame
	quit(0)
