extends SceneTree
# Run with -- preview on the original 0.8.10 Vorab-01, then -- integrated
# against this project, sharing just one disposable profile between processes.
var failed=0
func _initialize():call_deferred("run")
func ck(value,label):
	if not value:
		printerr("FAIL ",label)
		failed+=1
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var mode=OS.get_cmdline_user_args()
	if not temp.begins_with("/tmp/heim-vorab.") or not OS.get_user_data_dir().begins_with(temp+"/") or mode.size()!=1 or mode[0] not in ["preview","integrated"]:
		quit(3)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var old=g.read_slot()
	if (mode[0]=="preview")!=old.is_empty() or old.has("forge810") or old.has("wildlife810"):
		quit(3)
		return
	await g.begin(0 if mode[0]=="preview" else -1)
	g.set_process(false)
	g.show_screen("")
	if mode[0]=="preview":
		g.s.coins=10101
		g.s.name="Abendstern"
		g.save_game()
		ck(g.read_slot().coins==10101 and not g.s.has("forge810"),"create preview profile")
	else:
		var added=g.s.keys().filter(func(k):return k not in old)
		var fields=["forge810","wildlife810","realms811","guild813","arts813","frontier813","rivals813","press813"]
		ck(added.size()==fields.size(),"expected eight new fields "+str(added))
		for k in fields:ck(k in added and g.s[k].v==1,"missing block "+k)
		ck(g.s.name=="Abendstern" and g.s.coins==10101 and g.s.forge810.v==1 and g.s.wildlife810.v==1,"preview import")
		ck(g.save_game() and g.save_game(),"backup rotation")
		var file=FileAccess.open(g.FILE,FileAccess.WRITE)
		file.store_string("partial")
		file.close()
		var restored=g.read_slot()
		ck(restored.get("name")=="Abendstern" and restored.get("coins")==10101,"read valid backup")
		ck(g.save_game() and g.read_slot().get("coins")==10101 and FileAccess.file_exists(g.FILE+".bad"),"quarantine corrupt primary")
	print("PREVIEW LOAD ",mode[0]," failures=",failed)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
