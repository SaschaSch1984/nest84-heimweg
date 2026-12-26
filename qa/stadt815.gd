extends SceneTree
# Optional SHOTS directory for the bridge, market, navigation and guild in 0.8.15.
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

func toggle():
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_M
	event.shift_pressed=true
	h._input(event)
func view(label,eye,point,angle,photo=true,hour=11.2):
	if shots=="":return
	g.s.hour=hour
	g.a=Vector2(eye.x,eye.z)
	h.photo=photo
	h.visible=not photo
	g.clockwork.apply()
	g.route.clear()
	for i in 3:g._process(.03)
	g.signs.refresh(g,true)
	g.hero.visible=false
	g.cam.fov=angle
	g.cam.global_position=eye
	g.cam.look_at(point)
	await layout(label,false)
	print("SCENE ",label)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	seed(815)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	h=g.hud
	h.rose.mode=0
	var k=g.signs
	for i in k.TITLES.size():
		var icon=k.icon(i)
		ck(icon is Texture2D and icon.get_width()>=128 and icon.get_image().has_mipmaps(),"mark "+str(i))
		ck(k.mesh(i)==k.mesh(i) and k.mesh(i).material.get_shader_parameter("seal")==icon,"cache")
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.s.weather=0
	g.s.hour=9.
	g.clockwork.apply()
	for i in 6:g._process(.05)
	k.refresh(g,true)
	ck(k.mail and k.kind("gilde")==k.MAIL and k.kind("mira")==k.NAV,"post and first meeting")
	ck(k.kind("schmiede")==k.CRAFT and k.kind("jorin")==k.TRADE,"work and market")
	ck(k.kind("pawprint")==k.PAW and not g.npcs.has("pawprint"),"no artificial trail")
	ck(g.npcs.gilde.ob.get_child_count()==1 and g.npcs.gilde.ob.get_child(0).mesh==k.mesh(k.MAIL),"one seal")
	ck(not g.npcs.gilde.ob.get_child(0).cast_shadow,"pins cast no shadow")
	await layout("Start815",false)
	toggle()
	await layout("Legende815")
	ck(g.menu=="signs","shortcut")
	click("signs:mode:2")
	ck(k.mode==2 and g.npcs.schmiede.ob.get_child(0).layers==0 and g.npcs.gilde.ob.get_child(0).layers==1,"only active")
	var restored=load("res://stadtzeichen815.gd").new()
	restored.setup()
	ck(restored.mode==2,"persist")
	click("signs:mode:1")
	ck(not k.permitted(g,"haus",12.) and k.permitted(g,"haus",10.),"approximate range")
	click("signs:mode:0")
	click("signs:go:gilde")
	ck(g.menu=="" and g.track=="gilde" and g.route.size()>0 and g.realms.d.unread>0,"navigate only")
	g.route.clear()
	g.show_screen("pause")
	await layout("Pause815")
	click("signs")
	await layout()
	h.back()
	ck(g.menu=="pause","back to guide")
	g.show_screen("")
	var state=g.city.d.council812
	var before=state.duplicate(true)
	state.blocked=g.s.day+2
	state.guests=2
	state.fair=g.s.day+1
	k.refresh(g,true)
	ck(k.kind("city1")==k.ALERT and k.kind("city2")==k.HEART and k.kind("city5")==k.FEAST,"local events")
	ck(k.entries(g).size()<=7,"bounded destinations")
	toggle()
	await layout("Ereignisse815")
	g.lang814.select("en")
	ck(g.lang814.line("Stadtzeichen")=="City signs" and g.lang814.line("Abgabebereit")=="Ready to turn in","language")
	await layout("English815")
	g.lang814.select("de")
	toggle()
	g.city.d.council812=before
	state=before
	k.refresh(g,true)
	ck(k.kind("city1")!=k.ALERT and k.kind("city5")!=k.FEAST and k.kind("city2")!=k.HEART,"events expire")
	var box=g.npcs.find86_0.ob.get_child(0)
	g.s.treasures86.find86_0=[]
	g.loot86.refresh("find86_0")
	k.change(g,1)
	k.change(g,0)
	ck(not box.visible,"empty chest stays unmarked")
	h.photo=true
	g._process(.02)
	ck(g.npcs.gilde.ob.get_child(0).layers==0,"photo hides pins")
	h.photo=false
	g._process(.02)
	ck(g.npcs.gilde.ob.get_child(0).layers==1,"photo restores pins")
	g.track="mira"
	var first=g.s.talked
	g.s.talked=true
	var taken=g.guild813.d.taken
	g.guild813.d.taken=true
	var item=g.guild813._job()[2]
	k.refresh(g,true)
	ck(k.kind(item)==k.MAIL,"active courier")
	g.guild813.d.taken=taken
	g.s.talked=first
	k.refresh(g,true)
	ck(k.kind(item)!=k.MAIL,"delivery clears")
	if shots!="":
		await view("Bruecke815",Vector3(1.7,3.8,27.8),Vector3(-.2,.3,21.3),52.)
		await view("Suedweg815",Vector3(0,2.9,37.5),Vector3(0,1.32,21),49.)
		await view("Fluss815",Vector3(10,1.7,25),Vector3(4.,-.18,22.),55.)
		await view("Markt815",Vector3(1.3,1.52,-2.14),Vector3(3.9,1.52,-7.2),41.)
		await view("Kraeuter815",Vector3(-2,1.6,3.8),Vector3(-7,1.46,1.5),39.)
		await view("Gilde815",Vector3(-19.,2.8,-2.5),Vector3(-22.,4.,-10.1),68.)
		await view("Schmiede815",Vector3(-5.3,1.81,-6.8),Vector3(-7.8,3.8,-13.3),67.)
		await view("Taverne815",Vector3(-19,1.55,-4.),Vector3(-16.,3.,3.2),59.)
		await view("Abend815",Vector3(1.7,3.55,27.8),Vector3(-.1,1.5,18.3),55.,true,20.2)
		await view("Nacht815",Vector3(0,2.9,37.5),Vector3(0,1.32,21),49.,true,22.)
		await view("Rundgang815",Vector3(-8.5,2.5,-1.),Vector3(-16.,1.4,-5.1),69.,false)
		await view("Laternen815",Vector3(-8.5,2.5,-1.),Vector3(-16.,1.4,-5.1),69.,false,20.5)
		await view("Brueckenmarkt815",Vector3(1.,2.,9.),Vector3(0.,2.,-3.),62.,false)
		await view("Gildennacht815",Vector3(-18.5,1.95,-1.),Vector3(-21.,2.55,-8.5),63.,true,21.)
		await view("Gildenpost815",Vector3(-19.,2.35,-1.),Vector3(-21.,1.91,-8.5),58.,false)
		h.action("map")
		await layout("Karte815",false)
		g.show_screen("")
	h.visible=true
	h.photo=false
	g.a=g.npcs.gilde.p
	g.enter("gilde")
	g.a=g.npcs.mira.p+Vector2(0,1.3)
	g.hero.position=g.v3(g.a)
	g.s.talked=true
	k.refresh(g,true)
	ck(k.kind("mira")==k.MAIL,"desk indoors")
	ck(g.realms.collect(),"real pickup")
	k.refresh(g,true)
	ck(not k.mail and k.kind("mira")!=k.MAIL,"post cleared")
	g.s.mail=true
	k.refresh(g,true)
	ck(k.kind("mira")==k.DONE,"delivery ready")
	g.s.done.append(0)
	k.refresh(g,true)
	ck(k.kind("mira")!=k.DONE,"reward collected")
	print("STADT815 checks=",checks," failures=",failed)
	quit(1 if failed>0 else 0)
