extends SceneTree
func _initialize():call_deferred("run")
func run():
	if not OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var failures=0
	for j in range(1,4):
		var path="user://heimweg_03_%d.sav"%j
		var prev=FileAccess.get_sha256(path)
		g.choose_slot(j)
		var data=g.read_slot()
		if data.get("schema",0)!=3:
			print("FAIL old slot ",j)
			quit(1)
			return
		await g.begin(-1)
		for k in ["name","ending","day","hour","lina","xp","rank","known","room","weapon","armor","build","dog","heart","lv","flags","clock","hp","mp"]:
			if g.s[k]!=data[k]:
				print("FAIL ",k," changed ",data[k]," => ",g.s[k])
				failures+=1
		for i in data.bag_items:
			if not g.inv.have(i):failures+=1
		for key in data.training:
			if data.training[key]!=g.s.training.get(key):failures+=1
		g.to_title()
		await g.begin(-1)
		if not g.s.theo_found or not g.s.house or FileAccess.get_sha256(path)!=prev or g.read_slot().schema!=3 or not FileAccess.file_exists("user://heimweg_e2_0816_%d.sav"%j):failures+=1
		print("Slot ",j," ",g.s.name,"   ",g.s.lina,"   ",g.s.weapon,"/",g.s.armor,"   ",prev==FileAccess.get_sha256(path))
		g.to_title()
	print("Migration failures ",failures)
	g.queue_free()
	await process_frame
	quit(failures)

