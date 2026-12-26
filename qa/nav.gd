extends SceneTree
# Automated path regression. Run with a fresh XDG_DATA_HOME, headless.
# Only the battle tick is replaced so navigation cannot be interrupted by damage.
# --fps=15,30,60 repeats the full story route. --stress adds all pairs of anchors.
# The actual hero, map, obstacles, walk_to, _process, story and dialogs are used.
class Peace:
	extends "res://fight.gd"
	func tick(_dt): pass
	func spawn(_i,_p,_c=""):pass
	func attack(): pass
	func _nearest(_p,_range,_skip=[]):return null

var g
var passed:=0
var failed:=0
var dt:=1./30.
var quiet:=false

func _initialize():
	call_deferred("tests")

func check(ok:bool,case_name:String):
	if ok:passed+=1
	else:
		failed+=1
		print("FAIL ",case_name)

func hop(id:String,expected:String="")->bool:
	var start=g.a
	if expected=="":expected=id
	var plant=expected=="plant"
	var npc=plant or expected in g.npcs
	g.walk_to(id)
	var destination=g.dest
	var n=0
	var last=g.a
	var still=0
	var blocked=false
	while n==0 or not g.route.is_empty():
		n+=1
		g._process(dt)
		if not g.passable(g.a):
			blocked=true
			break
		if g.a.distance_to(last)<.00001:still+=1
		else:still=0
		last=g.a
		if still>60 or n>int(460./dt):break
	var arrived=not blocked and g.route.is_empty() and g.a.distance_to(destination)<2.41
	var correct=not npc or g.near==expected or (plant and g.near.begins_with("plant"))
	if expected=="brannok" and id=="gate": correct=g.near=="brannok"
	var desc="%s -> %s[%s] %s from %s in %d ticks, distance %.2f, near '%s' (%s)"%[id,expected,destination,g.a,start,n,g.a.distance_to(destination),g.near,g.msg]
	if not arrived or not correct:
		var list=[]
		for r in g.obstacles:
			if r.grow(1.).has_point(g.a):list.append(r)
		desc+=" following "+str(g.route.slice(0,3))+" obstacles "+str(list)
	elif not quiet:print("OK ",desc)
	check(arrived and correct,desc)
	return arrived and correct

func visit(id:String,expected:String=""):
	if hop(id,expected):g.interact()
	if id=="box" and g.menu=="loot86":g.hud.action("loot86:all")

func journey():
	visit("mira")
	check(g.s.talked,"Mira introduction")
	visit("jorin")
	check(g.s.mail,"Letter delivered")
	visit("mira")
	g.story.turn_in(0)
	check(not g.s.theo_found and not g.theo.visible,"Theo is missing")
	visit("pawprint")
	g.story.act("trail:one")
	visit("threadbare")
	g.story.act("trail:two")
	visit("lostfriend")
	g.story.act("trail:whistle")
	check(g.s.theo_found and g.theo.visible,"Theo returns")
	check(not g.gate_open and not g.passable(Vector2(30,8)),"Estate gate closed by default")
	visit("asgard","brannok")
	g.story.act("ask")
	check(g.gate_open and g.passable(Vector2(30,8)),"Gate granted")
	visit("asgard")
	g.story.act("pet")
	visit("tavia")
	check(g.s.favor,"Tavia offered task")
	visit("wagon")
	g.story.act("sniff")
	visit("trailer")
	visit("wagon")
	visit("tavia")
	g.story.act("fix")
	visit("asgard")
	g.story.act("friends")
	check(g.s.rose==1 and g.inv.have(15)==1,"Alliance and cloak")
	for id in ["liora","oskar","yuna","kareth","ravna","brannok"]:
		visit(id)
	g.story.act("warn")
	g.story.act("enemy")
	check(g.s.rose==-1 and not g.gate_open,"Feud closes courtyard and moves fighters outside")
	hop("asgard","ravna")
	visit("ravna")
	g.story.act("peace")
	check(g.s.rose==0 and not g.gate_open,"Peace closes gate")
	visit("gate","brannok")
	visit("mira")
	for i in range(1,8):
		var id=g.story.goal(i)
		match i:
			2:
				for j in 3:visit("plant")
			3,4,7:
				hop(id)
				# This suite tests navigation; wins are simulated after arrival.
				g.s[id]=g.story.total(i)
			5:
				visit("north")
				visit("east")
			_:visit(id)
		visit("mira")
		g.story.turn_in(i)
		check(i in g.s.done,"Job %d turned in"%i)
	check(g.s.rank==0 and g.s.done.size()==8,"All jobs at rank F")
	g.story.act("exam")
	g.story.act("test")
	g.story.act("pass")
	g.story.act("close")
	check(g.s.rank==0,"Passed exam with voluntary decline")
	visit("portal")
	check("portal" in g.s.flags,"Portal interaction")
	var remaining=[]
	for id in g.npcs:
		if id.begins_with("plant") and g.available(id): remaining.append(id)
	for id in remaining:visit(id)
	hop("mira")

func atlas():
	# Regression test for all waypoints on a previously unlocked save.
	g.s.erase("charts816")
	g.charts.setup(g,true)
	check(g.charts.has_sheet(4),"legacy map preserved")
	var cart=g.hud.cart
	var before_rank=g.s.rank
	check(g.bound==Rect2(-1024,-1024,2048,2048),"world size")
	g.hud.action("map")
	cart.act("cart:sheet:4")
	check(cart.places.size()>=9 and cart.region==g.bound,"world map coverage")
	for x in [-880,-660,-365,-155,-80,0,80,155,365,660,880]:
		for z in range(17,29):check(g.passable(Vector2(x,z)),"bridge %s,%s"%[x,z])
	for id in g.landscape.SITES:
		var at=g.landscape.SITES[id]
		check(id in g.npcs and id in cart.places and g.target(id)==at,id+" registered")
		if g.menu!="map":
			g.hud.action("map")
			cart.act("cart:sheet:4")
		cart.act("cart:pick:"+id)
		check(cart.selected==id and not cart.trail.is_empty() and cart.trail[-1]==at,id+" map path")
		if hop(id):
			g.interact()
			check(id in g.s.ways,id+" unlocked")
		g.show_screen("")
	check(g.s.ways.size()==9,"all eight discoveries plus South Road")
	g.hud.action("map")
	cart.act("cart:sheet:5")
	check(cart.places.size()==12 and "lina" in cart.places,"eleven life quests and Lina")
	for j in 11:
		var id=g.lives.target(j)
		var pos=g.target(id)
		if g.menu!="map":
			g.hud.action("map")
			cart.act("cart:sheet:5")
		cart.act("cart:pick:"+id)
		check(id in cart.places and id in g.npcs and g.passable(pos),id+" life point")
		check(cart.trail.size()>1 and cart.trail[-1]==pos,id+" life path")
		# Use the end of the actual route for the interaction check.
		if cart.trail.size()>15:g.a=cart.trail[-15]
		hop(id)
	g.hud.action("map")
	cart.act("cart:sheet:4")
	cart.act("cart:pick:start")
	cart.act("cart:travel")
	ck_route(cart)
	check(g.a.distance_to(g.START)<2. and g.menu=="","South Road quick travel")
	check(g.s.rank==before_rank,"exploration is independent of rank")
	g.battle=Peace.new()

func ck_route(_cart):
	check(g.menu=="worldbook" and g.worldbook.page=="routes","travel options")
	g.hud.action("routes86:ride:1")

func tests():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		print("Refusing to overwrite an existing profile. Set XDG_DATA_HOME to a fresh temporary directory.")
		quit(2)
		return
	g=load("res://main.gd").new()
	root.add_child(g)
	if not is_instance_valid(g.hud):
		print("FAIL Could not initialise HUD")
		g.free()
		quit(2)
		return
	if not g.slots_empty():
		printerr("Refusing to overwrite existing slots.")
		g.free()
		quit(2)
		return
	g.set_process(false)
	var rates=[15,30,60]
	var stress=false
	for arg in OS.get_cmdline_user_args():
		if arg=="--stress":stress=true
		elif arg.begins_with("--fps="):rates=arg.trim_prefix("--fps=").split_floats(",")
	for rate in rates:
		if rate<=0.:
			print("FAIL Invalid simulation speed")
			g.free()
			quit(2)
			return
		dt=1./rate
		print("FPS ",rate)
		await g.begin(0)
		g.set_process(false)
		g.optsound=false
		g.battle=Peace.new()
		g.battle.g=g
		journey()
		atlas()
		if stress:
			g.s.welcome=true
			g.create_grid_gate()
			g.s.flags=[]
			quiet=true
			for from_id in g.npcs:
				for to_id in g.npcs:
					if from_id==to_id:continue
					g.a=g.npcs[from_id].p
					hop(to_id)
			quiet=false
	print("NAVIGATION passed=",passed," failed=",failed)
	g.free()
	quit(1 if failed else 0)
