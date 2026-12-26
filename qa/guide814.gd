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
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	seed(814)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	h=g.hud
	var l=g.lang814
	ck(l.code=="de","default")
	await layout("Titel")
	click("languages")
	await layout("Sprachen")
	click("language:en")
	ck(g.menu=="title" and l.code=="en","select")
	await layout("Title")
	l.setup()
	ck(l.code=="en","stored preference")
	l.select("de")
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	for j in 35:g._process(.05)
	await layout("Suedweg",false)
	h.action("guide:0")
	var r=g.realms
	for i in 5:
		h.action("guide:"+str(i))
		await layout(["Wegweiser","Werkstaetten","Figur","Geschichten","Einstellungen"][i])
		ck(g.menu=="pause" and h.guide.page==i,"guide page "+str(i))
	click("languages")
	await layout()
	click("language:en")
	ck(g.menu=="pause" and l.code=="en","language from pause")
	h.action("guide:0")
	await layout("Travel")
	ck(l.line("Weltbuch")=="World book","world book translation")
	l.select("de")
	click("realms:news")
	await layout("Postfach")
	ck(r.page=="news" and r.d.unread==1 and r.d.bag814.is_empty(),"no letters from outside")
	ck(not r.collect(),"distance check")
	click("realms:desk")
	ck(g.menu=="" and g.track=="gilde" and not g.route.is_empty(),"guild navigation")
	g.route.clear()
	g.a=g.npcs.gilde.p
	g.enter("gilde")
	g.a=g.npcs.mira.p+Vector2(0,4)
	ck(not r.collect(),"must approach Mira")
	g.a=g.npcs.mira.p+Vector2(0,1.3)
	g.hero.position=g.v3(g.a)
	g.dispatch("mira")
	await layout("Mira")
	var option=-1
	for i in g.story.options.size():
		if g.story.options[i][1]=="realms:collect":option=i
	ck(option>=0 and r.at_desk(),"Mira dialogue")
	var state=r.d.duplicate(true)
	var journal=g.worldbook.d.log.duplicate(true)
	var paper=g.press813.d.duplicate(true)
	g.saving=true
	ck(not r.collect(),"failed write")
	g.saving=false
	ck(r.d==state and journal==g.worldbook.d.log and paper==g.press813.d,"rollback")
	click("dialog:"+str(option))
	ck(g.menu=="realms" and r.d.bag814.size()==1 and r.d.unread==0,"pickup")
	ck(g.press813.d.news.filter(func(m):return m.section=="Gildenpost").size()==1,"one story")
	ck(not r.collect(),"no duplicate")
	await layout("Brief")
	g.show_screen("")
	g.leave()
	r.civic_post("raid","Versiegelt","Eine zweite Nachricht","Test")
	r.open_news()
	g.press813.open()
	ck(r.d.unread==1 and r.d.bag814.size()==1,"archive on road")
	ck(not g.press813.d.news.any(func(m):return m.title=="Versiegelt"),"no newspaper leak")
	ck(not g.worldbook.d.log.any(func(m):return m[1]=="Versiegelt"),"no world log leak")
	ck(g.save_game(),"save")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	ck(r.d.unread==1 and r.d.bag814.size()==1,"reload separate mail")
	g.show_screen("")
	h.action("guide:1")
	await layout()
	click("guidework:1")
	ck(g.track=="tailor814" and g.menu=="","tailor directions")
	g.route.clear()
	g.a=g.npcs.tailor814.p+Vector2(0,1.5)
	g.hero.position=g.v3(g.a)
	g.landscape.stream(g.a)
	for j in 9:g._process(.05)
	g.dispatch("tailor814")
	await layout("Elske")
	g.show_screen("")
	h.action("guide:1")
	await layout()
	click("guidework:1")
	ck(g.menu=="pack" and g.closet.job==1 and g.inv.work.allowed(1),"local tailoring")
	await layout("Schneiderei",false)
	g.closet.open(4)
	await layout("Werkbuch",false)
	# Legacy letters were already accessible through the newspaper.
	var archived=r.d.archive.duplicate(true)
	r.d.erase("bag814")
	r.init_save()
	ck(r.d.unread==0 and r.d.bag814==archived,"legacy mail available")
	print("GUIDE814 checks=",checks," failures=",failed)
	g.started=false
	g.queue_free()
	await process_frame
	quit(int(failed>0))
