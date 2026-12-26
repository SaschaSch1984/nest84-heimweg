extends SceneTree
# Optional SHOTS directory for original 1280x720 screenshots of the live build.
var g
var h
var checks=0
var failed=0
var shots=OS.get_environment("SHOTS")
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
	return ok
func layout(label="",check_bounds=true):
	g.msgtime=0.
	h.mouse=Vector2(-20,-20)
	h.queue_redraw()
	await process_frame
	await process_frame
	if check_bounds:
		for i in h.hot.size():
			var pair=h.hot[i]
			ck(Rect2(Vector2.ZERO,h.size).encloses(pair[0]),"outside "+pair[1])
			for j in i:
				ck(not pair[0].intersects(h.hot[j][0]),"overlap "+pair[1]+"/"+str(h.hot[j][1]))
	if not shots.is_empty() and label!="":
		await RenderingServer.frame_post_draw
		ck(root.get_texture().get_image().save_png(shots.path_join(label+".png"))==OK,label)
func click(id):
	for p in h.hot:
		if p[1]!=id:continue
		var e=InputEventMouseButton.new()
		e.pressed=true
		e.position=p[0].get_center()
		e.button_index=MOUSE_BUTTON_LEFT
		h._input(e)
		e.pressed=false
		h._input(e)
		return
	ck(false,"missing "+id+" in "+g.menu)
func shortcut(code,held=true):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=held
	e.ctrl_pressed=held
	h._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	h=g.hud
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	var ar=g.arvenna
	for k in [KEY_M,KEY_P,KEY_G]:
		var before=g.battle.dashcd
		shortcut(KEY_CTRL)
		shortcut(k)
		shortcut(KEY_CTRL,false)
		ck(g.menu==("economy816" if k==KEY_P else "charts816") and g.battle.dashcd==before,"no roll "+str(k))
		if k!=KEY_G:g.show_screen("")
	ck(g.menu=="charts816" and not g.charts.world_access(),"new map gated")
	g.show_screen("pause")
	h.action("guide:5")
	await layout("Wegweiser")
	click("charts816:book")
	await layout("Wegzettel")
	g.show_screen("")
	g.transition("gilde",Vector2(9,-4))
	g.dispatch("maptable")
	await layout("Kartentisch")
	h.action("charts816:get:world")
	ck(g.charts.book.owned.has("world"),"take home")
	h.action("charts816:region")
	ck(g.menu=="arvenna816","map via desk")
	g.show_screen("")
	shortcut(KEY_CTRL)
	shortcut(KEY_G)
	shortcut(KEY_CTRL,false)
	ck(g.menu=="arvenna816","atlas after pickup")
	await layout("Arvenna")
	var previous=g.a
	var original=g.hero.transform
	var time=g.playtime
	var coins=g.s.coins
	var seen={}
	var full=OS.get_environment("FULL")=="1"
	for id in ar.catalog:
		h.action("arvenna816:pick:"+id)
		ck(ar.selected==id,"load "+id)
		for point in ar.current.gates:
			ar.choice=ar.current.gates.find(point)
			ck(ar._pair().size()==2,"pair "+point.id)
			if seen.has(point.id) or not full and (id!="a05" or point.id!="P14"):continue
			seen[point.id]=true
			h.action("arvenna816:test")
			ck(g.menu=="survey816" and ar.loaded.size()==2,"load road")
			ar.tick(.03)
			h.joy_vec=Vector2.UP
			var start=ar.at
			ar.tick(.1)
			ck(ar.at.y<start.y,"forward motion")
			h.joy_vec=Vector2.ZERO
			if point.id=="P14":await layout("Grenzweg")
			ar.at.y=81.
			ar.tick(.02)
			ck(ar.loaded.size()==1 and ar.loaded.has(0),"near side only")
			ar.at.y=46.
			ar.tick(.05)
			ck(ar.loaded.size()==2,"prefetch")
			ar.at.y=-17.
			ar.tick(.05)
			ck(ar.measured and ar.label==ar.catalog[point.to].name and point.id in ar.progress.surveyed,"survey "+point.id)
			if point.id=="P14":await layout("Ankunft")
			ar.at.y=-80.
			ar.tick(.02)
			ck(ar.loaded.size()==1 and ar.loaded.has(1),"far side only")
			ar.at.y=21.
			ar.tick(.03)
			ck(ar.loaded.size()==2 and ar.loaded.has(0),"back")
			h.back()
			ck(ar.stage==null and ar.loaded.is_empty() and g.hero.get_parent()==g.world and g.hero.transform==original and g.cam.current and g.world.visible,"restore")
			ck(g.room=="gilde" and g.a==previous and g.s.coins==coins and g.playtime==time,"no campaign changes")
			await process_frame
	ck(ar.progress.surveyed.size()==(20 if full else 1),"unique")
	ck(g.save_game(),"save survey")
	await g.begin(-1)
	ck(g.room=="gilde" and g.a==previous and g.arvenna.progress.surveyed.size()==seen.size(),"reload")
	g.show_screen("")
	g.transition("",g.START)
	h.action("economy816:open")
	await layout("Auftraege")
	h.action("economy816:budget")
	await layout("Haushalt")
	g.show_screen("")
	g.s.done=[0]
	g.a=g.npcs.haus.p
	g.dispatch("haus")
	await layout("Stadthaus",false)
	print("Arvenna 816 | ",checks," checks, ",failed," failures, ",seen.size()," trails")
	quit(0 if failed==0 else 1)
