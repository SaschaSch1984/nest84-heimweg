extends SceneTree
# Run only against fresh, isolated data. Optional SHOTS captures actual UI panels.
var g
var c
var h
var checks=0
var failed=0
var shots=OS.get_environment("SHOTS")
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL "+label)
func layout(title):
	h.mouse=Vector2(-1,-1)
	h.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()=="headless":return
	ck(h.hot.size()>1,"hot spots "+title)
	for j in h.hot.size():
		var pair=h.hot[j]
		ck(Rect2(Vector2.ZERO,h.size).encloses(pair[0]),"bounds "+title+" "+pair[1])
		for i in j:
			if pair[0].intersects(h.hot[i][0]):ck(false,"overlap "+title+" "+pair[1]+" "+h.hot[i][1])
	if shots!="":
		await RenderingServer.frame_post_draw
		get_root().get_texture().get_image().save_png(shots+"/"+title+".png")
func press(k):
	g.show_screen("")
	g.a=g.npcs[k].p
	g.near=k
	g.dispatch(k)
func key(code:int,u=0):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	e.unicode=u
	h._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		printerr("Use a fresh XDG_DATA_HOME under /tmp")
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(4)
		return
	g.set_process(false)
	h=g.hud
	c=g.charts
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	ck(c.book.owned.is_empty() and not c.world_access(),"new game")
	h.action("map")
	ck(h.cart.sheet==6 and "mira" in h.cart.places and "brannok" in h.cart.places,"basic sketch")
	await layout("Wegskizze")
	h.action("cart:sheet:1")
	ck(g.menu=="charts816" and c.page=="city","city locked")
	await layout("StadtplanFehlt")
	var money=g.s.coins
	h.action("charts816:get:city")
	ck(not c.has_sheet(1) and g.s.coins==money,"no remote sale")
	g.a=g.npcs.nela86.p
	g.s.coins=4
	h.action("charts816:get:city")
	ck(not c.has_sheet(1) and g.s.coins==4,"insufficient funds")
	g.s.coins=money
	press("nela86")
	var trade=-1
	for j in g.story.options.size():
		if g.story.options[j][1]=="charts816:book:city":trade=j
	ck(trade>=0,"city shop option")
	h.action("dialog:"+str(maxi(0,trade)))
	ck(g.menu=="charts816","Nela opens map shop")
	g.saving=true
	h.action("charts816:get:city")
	ck(not c.has_sheet(1) and g.s.coins==money,"busy file cannot swallow payment")
	g.saving=false
	h.action("charts816:get:city")
	h.action("charts816:get:city")
	ck(c.has_sheet(1) and g.s.coins==money-12,"one purchase")
	h.action("charts816:edit")
	key(KEY_M,77)
	key(KEY_U,252)
	key(KEY_H,104)
	key(KEY_L,108)
	key(KEY_E,101)
	g.saving=true
	key(KEY_ENTER)
	ck(c.editing and not c.book.notes.has("city"),"draft retained on failure")
	g.saving=false
	key(KEY_ENTER)
	ck(c.book.notes.get("city",{}).get("text")=="Mühle","custom note")
	await layout("Stadtplan")
	h.action("charts816:view")
	ck(g.menu=="map" and h.cart.sheet==1,"owned city opens")
	await layout("Wegeplan")
	h.action("realms:map")
	ck(g.menu=="charts816" and c.page=="world","atlas button requires access")
	g.enter("gilde")
	g.a=g.npcs.leave.p
	c.browse("world")
	h.action("charts816:get:world")
	ck(not c.world_access(),"no distant indoor stamp")
	press("maptable")
	ck(c.world_access() and g.menu=="charts816","desk")
	await layout("Tisch")
	h.action("charts816:view")
	ck(g.menu=="realms" and not c.book.owned.has("world"),"consult for free")
	c.desk()
	h.action("charts816:get:world")
	await layout("Weltkarte")
	c.browse("land")
	h.action("charts816:get:land")
	h.action("charts816:get:land")
	ck(c.book.accepted and not c.has_sheet(4),"survey locked")
	await layout("Auftrag")
	g.leave()
	g.show_screen("")
	ck(c.world_access(),"copy available outside")
	c.visit("tree")
	ck(c.book.survey.is_empty(),"no remote survey")
	press("mill")
	ck(c.has_sheet(0) and c.book.survey.size()==1,"mill find and first survey")
	press("mill")
	ck(c.book.survey.size()==1,"unique survey")
	press("tree")
	ck(c.book.survey.size()==2,"tree")
	g.save_game()
	await g.begin(-1)
	g.set_process(false)
	g.optsound=false
	ck(c.book.survey.size()==2 and c.book.owned.size()==3 and c.book.notes.get("city",{}).get("text")=="Mühle","partial survey and note reload")
	press("observatory")
	c.browse("land")
	h.action("charts816:get:land")
	ck(not c.has_sheet(4),"return to desk required")
	g.enter("gilde")
	press("maptable")
	h.action("charts816:get:land")
	ck(c.has_sheet(4) and c.has_sheet(5),"world region and life layer")
	await layout("Vermessen")
	g.leave()
	g.a=g.npcs.brannok.p
	c.browse("rose")
	h.action("charts816:get:rose")
	ck(not c.has_sheet(2),"roses protected")
	g.s.rose=1
	h.action("charts816:get:rose")
	ck(c.has_sheet(2) and c.level()==5,"roses trust and level")
	await layout("Rosenhof")
	c.browse("valley")
	await layout("Muehle")
	h.action("charts816:edit")
	key(KEY_A,65)
	key(KEY_ESCAPE)
	ck(not c.editing and not c.book.notes.has("valley"),"escape cancels")
	g.s.erase("charts816")
	c.setup(g,true)
	ck(c.book.owned.size()==5 and c.world_access(),"legacy retains access")
	c.browse("land")
	for k in c.LANDMARKS:
		g.a=g.npcs[k].p
		h.action("charts816:site:"+k)
	ck(c.level()==5,"legacy can still level up")
	g.s.charts816={"owned":{"bad":1},"notes":{"city":{"text":[]}},"survey":[null,"bad","mill","mill"],"accepted":true}
	c.setup(g,true)
	ck(c.book.owned.is_empty() and c.book.notes.is_empty() and c.book.survey==["mill"],"malformed save filtered")
	print("charts816 · ",checks," checks · ",failed," failures")
	g.free()
	quit(0 if failed==0 else 1)
