extends SceneTree
# Run once with the released 0.8.10 project and then with 0.8.16 in the
# SAME isolated /tmp/heim-test.* profile. No edits to either save file.
const VICTIM="-2/-3/dragon"
const OLD="user://heimweg_0810_1.sav"
const NEXT="user://heimweg_e2_0816_1.sav"
const AT=Vector2(-85.79539,-105.1336)
var g
var failures=0
func _initialize():call_deferred("run")
func ck(ok,label):
	if not ok:
		printerr("FAIL ",label)
		failures+=1
	return ok
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists(NEXT):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.choose_slot(1)
	if g.FILE==OLD and g.slots_empty():
		await g.begin(1)
		g.set_process(false)
		g.show_screen("")
		g.s.wild_seed=76954
		g.s.erase("wildlife810")
		g.fauna.init_save()
		g.a=AT
		g.wild86.scout()
		var victim=g.units.filter(func(u):return u.get("pack86")==VICTIM)
		if ck(victim.size()==1,"natural encounter"):
			g.battle._damage(victim.front(),9999999,g.GOLD)
			ck(g.s.wild_taken.has(VICTIM) and g.save_game(),"actual 0.8.10 kill")
	elif g.FILE==NEXT and FileAccess.file_exists(OLD):
		var raw=FileAccess.get_file_as_bytes(OLD)
		var prev=g.read_slot()
		if ck(prev.wild_taken.has(VICTIM) and not prev.wildlife810.has("camps811"),"source marker"):
			await g.begin(-1)
			g.set_process(false)
			g.show_screen("")
			for spot in [AT,g.START,AT]:
				g.a=spot
				g.wild86.scout()
				ck(not g.units.any(func(u):return u.get("pack86")==VICTIM),"old dragon remains absent")
			ck(g.units.any(func(u):return u.get("cell86")==Vector2i(-2,-3)),"other members present")
			ck(g.s.wild_taken.has(VICTIM),"marker preserved")
			for key in ["coins","xp","lv","trophies","kill","dragon","hw_stock","bag_items","quests"]:
				ck(g.s.get(key)==prev.get(key),"no repeat credit "+key)
			ck(g.save_game() and FileAccess.get_file_as_bytes(OLD)==raw,"old save unchanged")
	else:ck(false,"wrong project or nonempty profile")
	print("Wildnis migration ",g.FILE," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
