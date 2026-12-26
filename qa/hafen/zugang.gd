extends SceneTree
# Exceptional conditions with an isolated, unmodified new character.
var g
var errs=0
func _initialize():call_deferred("run")
func ck(q,t):
	if not q:
		printerr("FAIL ",t)
		errs+=1
func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g.hud._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.choose_slot(1)
	await g.begin(0)
	g.show_screen("")
	g.optsound=false
	ck(FileAccess.file_exists("res://figures813/e2_meshes.bin"),"03 archive")
	var h=g.harbor
	g.track="kai816_form"
	g.hud.action("map")
	ck(g.hud.cart.sheet==6 and not g.charts.has_sheet(1),"without map")
	g.show_screen("")
	g.charts.book.owned["city"]=g.s.day
	g.hud.action("map")
	await process_frame
	ck(g.hud.cart.sheet==1 and g.hud.cart.places.size()==12 and g.hud.cart.selected==g.track and g.hud.cart.region.encloses(h.WATER),"city chart")
	g.show_screen("")
	key(KEY_ESCAPE)
	g.hud.action("westkai816")
	ck(g.track=="kai816_form" and g.route.size()>1,"guide")
	for i in 1200:
		g._process(.0666667)
		if g.route.is_empty():break
		if i%45==0:await physics_frame
	ck(g.near=="kai816_form","arrived")
	g.s.rose=-1
	g.interact()
	ck(g.menu=="dialog" and g.story.options[0][1]!="kai:visit","hostile")
	g.story.act("kai:visit")
	ck(h.mode=="","forged visit")
	g.show_screen("")
	g.s.rose=0
	g.interact()
	g.hud.action("dialog:0")
	ck(h.mode=="ship","visit")
	for i in 100:
		if h.leg.is_empty():break
		g._process(.05)
	ck(not g.s.theo_found and not g.theo.visible and h.stop==0,"no Theo before rescue")
	key(KEY_R)
	for i in 100:
		if h.mode=="":break
		g._process(.05)
	ck(h.mode=="" and g.a==h.SHIP and not g.theo.visible,"early departure")
	# Fixture at the opposite landing, boat still at Westkai.
	g.a=h.SOUTH
	g._process(.04)
	g.interact()
	g.hud.action("dialog:0")
	ck(h.mode=="ferry" and h.stage==-1,"call ferry")
	for i in 540:
		if h.mode=="":break
		g._process(.05)
		if i%40==0:await physics_frame
	ck(h.mode=="" and g.a==h.NORTH and not g.theo.visible,"call returned")
	print("ACCESS ",errs," errors, city map, hostilities, no Theo, R, opposite call")
	g.to_title()
	g.clear_scene()
	g.queue_free()
	await process_frame
	await process_frame
	quit(1 if errs else 0)
