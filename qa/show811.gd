extends SceneTree
# Isolated full-resolution render & click test. SHOTS is an optional directory.
var g
var h
var failed=0
func _initialize():call_deferred("run")
func ck(ok,label):
	if not ok:
		printerr("FAIL ",label)
		failed+=1
	return ok
func shot(label):
	g.msgtime=0.
	h.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var dir=OS.get_environment("SHOTS")
	if dir!="":ck(root.get_texture().get_image().save_png(dir.path_join(label+".png"))==OK,label)
func click(action):
	for target in h.hot:
		if target[1]==action:
			h.down(-1,target[0].get_center())
			h.up(-1)
			return
	ck(false,"missing "+action)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or DisplayServer.get_name()=="headless" or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	seed(72)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	h=g.hud
	g.optsound=false
	g.show_screen("")
	g.s.name="Sascha"
	g.s.weather=0
	g.s.hour=9.0
	g.clockwork.apply()
	g.track="mira"
	g.s.hp=g.maxhp()*.81
	g.s.mp=g.maxmp()*.65
	g.s.xp=32
	g.playtime=70.
	for i in 5:
		g._process(.02)
		await process_frame
	g.update_cam(.01,true)
	await shot("Suedweg")
	var b=g.codex.slot_set.bar
	click("cx:next")
	ck(g.codex.slot_set.bar==(b+1)%3,"bar selection")
	click("frames")
	ck(h.rose.mode==2 and g.menu=="","counter")
	await shot("Bildzeit")
	click("frames")
	ck(h.rose.mode==0,"counter off")
	click("realms")
	ck(g.menu=="realms","atlas")
	g.show_screen("")
	g.inv.award(1)
	g.inv.award(7)
	for i in range(0,20,3):g.inv.award(g.inv.arsenal.start+i)
	g.closet.open()
	await process_frame
	await shot("Gewand")
	click("i:tab:1")
	ck(g.closet.tab==1,"inventory")
	await shot("Gepaeck")
	click("i:item:1")
	ck(g.closet.item==1,"select grid")
	await shot("Vergleich")
	g.show_screen("")
	g.loot86.interact("find86_0")
	await shot("Truhe")
	click("loot86:take:0")
	click("loot86:all")
	ck(g.loot86.rewards().is_empty(),"loot")
	g.show_screen("")
	g.s.compact=false
	await shot("Gross")
	g.show_screen("card")
	await shot("Gilde")
	click("realms:news")
	ck(g.menu=="realms","post")
	print("SHOW811 failures=",failed)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
