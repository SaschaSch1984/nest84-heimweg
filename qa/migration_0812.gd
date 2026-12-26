extends SceneTree
# Test two genuine 0.8.12 saves with their own backups, including a runed Mondhain item.
var g
var checks=0
var failures=0
const SAME=["name","lv","coins","wild_seed","metal","day","hour","room","rank","build","worn","bag_items","chest_items","forge810","tough","gearsets","hw_runes","hw_front","gear87","city_life","theo_found","wildlife810"]
const NEW=["guild813","rivals813","arts813","press813","frontier813"]
func ck(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		failures+=1
func _initialize():call_deferred("run")
func start(which):
	await g.begin(which)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
func old(i):
	g.new_name=["Nelia","Silas"][i]
	await start([3,2][i])
	g.s.coins=27021+i
	g.clockwork.advance(24.)
	g.s.metal=99
	if i==0:
		var ar=g.inv.arsenal
		var weapon=ar.lookup["user/mondhain.winterzahn"]
		ck(g.inv.award(weapon),"award package weapon")
		g.inv.equip(weapon)
		ar.inscribe(weapon,1)
		ck(ar.runes(weapon)==[1],"rune")
	else:
		g.a=Vector2(-300,0)
		g.wild86.scout()
		ck(g.fauna.live.size()>0,"animal ledger")
	g.wild86.scout()
	g.s.coins=27021+i
	ck(g.save_game(),"write old primary")
	g.to_title()
	# Settle the old watch in the original game. Any ordinary, expired
	# sightings still loaded on screen are discarded by the old loader.
	await start(-1)
	ck(g.started and g.s.day==2 and g.s.coins==27021+i,"settled original watch")
	g.to_title()
	var stored=g.read_slot()
	ck(stored.has("wildlife810") and not stored.has("press813") and stored.has("realms811"),"source format")
	ck(g.FILE.ends_with("0812_%d.sav"%(i+1)) and FileAccess.file_exists(g.FILE+".bak"),"source backup")
func transfer(i):
	var old_data=g.read_slot()
	ck(g.FILE.ends_with("0816_%d.sav"%(i+1)) and not FileAccess.file_exists(g.FILE),"fresh target")
	ck(old_data.name==["Nelia","Silas"][i] and old_data.coins==27021+i,"real source")
	await start(-1)
	ck(g.started and g.passable(g.a),"playable")
	for wk in old_data.wildlife810:
		if old_data.wildlife810[wk]!=g.s.wildlife810.get(wk):
			print("delta wildlife ",wk," ",str(old_data.wildlife810[wk]).left(110)," to ",str(g.s.wildlife810.get(wk)).left(110))
	# Pre-814 letters were already accessible remotely. Preserve every old entry
	# while acknowledging that archive once and keeping the world state identical.
	var expected=old_data.realms811.duplicate(true)
	expected.bag814=expected.archive.duplicate(true)
	expected.unread=0
	ck(g.s.realms811==expected,"slot %d preserved world and transferred old mail"%[i+1])
	for k in SAME:
		ck(old_data.has(k) and g.s.get(k)==old_data[k],"slot %d preserved %s"%[i+1,k])
	for k in NEW:ck(g.s.get(k,{}).get("v")==1,"initialize "+k)
	ck(g.arts813.analysis()==0 and g.guild813.d.heroes.size()==6 and g.frontier813.d.sites.size()==6,"new defaults")
	if i==0:
		var weapon=g.inv.arsenal.lookup["user/mondhain.winterzahn"]
		ck(g.s.worn.weapon==weapon and g.inv.have(weapon)==1 and g.inv.arsenal.runes(weapon)==[1],"package preserved once")
	g.clockwork.advance(24.)
	g.s.coins+=7
	ck(g.save_game(),"save independent slot")
	g.to_title()
	var after=g.read_slot()
	var bak=FileAccess.get_file_as_bytes(g.FILE+".bak")
	var f=FileAccess.open(g.FILE,FileAccess.WRITE)
	f.store_32(0)
	f.close()
	ck(g.read_slot().coins==old_data.coins+7,"new backup beats old primary")
	await start(-1)
	ck(FileAccess.get_file_as_bytes(g.FILE+".bak")==bak and FileAccess.get_file_as_bytes(g.FILE+".bad").size()==4,"backup retained, bad file quarantined")
	for k in NEW+["realms811"]:ck(g.s[k]==after[k],"reload "+k)
	ck(g.s.coins==old_data.coins+7 and g.s.day==old_data.day+1,"calendar and balance")
	g.to_title()
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var version=ProjectSettings.get_setting("application/config/version","")
	var code="812" if version=="0.8.12" else "816"
	var project=ProjectSettings.globalize_path("res://").simplify_path().trim_suffix("/")
	if not temp.begins_with("/tmp/heim-test.") or version not in ["0.8.12","0.8.16"] or project!=temp+"/h"+code+"/game" or OS.get_user_data_dir().simplify_path()!=temp+"/NEST84/Heimweg":
		printerr("Run only via qa/migrate812.sh.")
		quit(3)
		return
	if code=="812" and not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	for i in 2:
		g.choose_slot(i+1)
		if code=="812":await old(i)
		else:await transfer(i)
	print("MIGRATION_",code," checks=",checks," failures=",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
