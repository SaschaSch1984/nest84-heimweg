extends SceneTree
# Input is sent through the real HUD rectangles in a disposable profile.
var g
var h
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(cond,label):
	checks+=1
	if not cond:
		failures+=1
		printerr("FAIL ",label)
func layout():
	g.msgtime=0.
	h.queue_redraw()
	await process_frame
	await process_frame
	for i in h.hot.size():
		var pair=h.hot[i]
		ck(Rect2(Vector2.ZERO,h.size).encloses(pair[0]),"outside "+pair[1])
		for j in i:
			if pair[0].intersects(h.hot[j][0]):ck(false,"overlap "+str(pair)+" "+str(h.hot[j]))
func click(id,right=false):
	for p in h.hot:
		if p[1]!=id:continue
		var e=InputEventMouseButton.new()
		e.pressed=true
		e.position=p[0].get_center()
		e.button_index=MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
		h._input(e)
		e.pressed=false
		h._input(e)
		return
	ck(false,"missing "+id+" in "+g.menu)
func shortcut(key):
	var e=InputEventKey.new()
	e.pressed=true
	e.shift_pressed=true
	e.keycode=key
	h._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	h=g.hud
	g.optsound=false
	g.show_screen("")
	g._process(.02)
	await layout()
	var orig=g.codex.slot_set.bars[0]
	ck(orig>=0,"starter skill")
	click("cx:cast:-1:1",true)
	ck(g.menu=="quick811" and h.look==-2,"right click")
	await layout()
	click("pick811:%d:set"%orig)
	ck(g.menu=="" and g.codex.slot_set.bars[1]==orig,"assign")
	await layout()
	click("cx:cast:%d:1"%orig,true)
	await layout()
	click("pick811:0:clear")
	ck(g.menu=="" and g.codex.slot_set.bars[1]==-1,"clear")
	await layout()
	click("frames")
	ck(h.rose.mode==2,"graph")
	for i in 3:
		h.rose.sample=Time.get_ticks_usec()-510000
		h.rose.last=Time.get_ticks_usec()-35100
		h.rose.frames=29
		h.rose.sample_frame()
	ck(h.rose.history.size()==3 and h.rose.worst>35. and h.rose.fps>58 and h.rose.fps<60,"frame sample")
	shortcut(KEY_F3)
	ck(h.rose.mode==0,"off")
	shortcut(KEY_F3)
	ck(h.rose.mode==1,"compact")
	g.show_screen("pause")
	for scale in [.85,.70,1.]:
		await layout()
		click("resolution")
		ck(is_equal_approx(root.scaling_3d_scale,scale),"render scale")
		ck(root.msaa_3d==(Viewport.MSAA_2X if scale==.85 else Viewport.MSAA_DISABLED if scale==.70 else Viewport.MSAA_4X),"multisampling")
	g.show_screen("")
	shortcut(KEY_F1)
	ck(g.menu=="realms","shift F1")
	await layout()
	shortcut(KEY_F1)
	ck(g.menu=="","back to play")
	g.inv.award(1)
	g.closet.open()
	await layout()
	click("i:tab:1")
	await layout()
	click("i:item:1")
	ck(g.closet.item==1,"bag grid")
	g.show_screen("")
	var coins=g.s.coins
	g.loot86.interact("find86_0")
	var expected=coins+g.loot86.rewards()[0][1]
	await layout()
	click("loot86:take:0")
	ck(g.s.coins==expected,"single coin click")
	await layout()
	click("loot86:all")
	ck(g.loot86.rewards().is_empty() and g.s.coins==expected,"all without duplicate")
	g.s.box_lv=10
	g.loot86.open("","Probe",[],"box")
	var id=g.inv.provisions
	g.inv.deposit(id,3)
	var before=g.inv.qty(id)
	await layout()
	click("loot86:in:%d:1"%id)
	ck(g.inv.qty(id)==0 and g.s.box.get(id,0)==before,"stack in")
	await layout()
	click("loot86:out:"+str(id))
	ck(g.inv.qty(id)==1 and g.s.box.get(id,0)==before-1,"single out")
	await layout()
	click("loot86:out:%d:1"%id)
	ck(g.inv.qty(id)==before and not g.s.box.has(id),"stack out")
	ck(g.save_game() and g.read_slot().coins==expected,"persist")
	print("BELT811 checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
