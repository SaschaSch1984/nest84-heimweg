extends SceneTree
# Walkable paths, guild clock, in-place changes, rewards and save boundaries.
var g
var c
var checks=0
var failures=0

func _initialize():call_deferred("run")

func ck(ok,desc):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",desc," in ",g.room," day ",g.s.day)

func can_walk(p):
	var z=Vector2i(p.round())
	return g.passable(p) and g.grid.is_in_boundsv(z) and not g.grid.get_id_path(Vector2i(g.a.round()),z).is_empty()

func approach(id):
	g.show_screen("")
	g.a=g.npcs[id].p
	g.near=id
	g.interact()

func choose(id):
	var hit=false
	for row in g.story.options:
		if row[1]=="change:"+id:hit=true
	ck(hit,"option "+id)
	if hit:g.story.act("change:"+id)

func paths():
	ck(g.passable(g.a),"free entrance")
	for k in g.npcs:ck(can_walk(g.npcs[k].p),"path to "+k)
	for u in g.units:ck(can_walk(u.p),"path to "+u.code)
	if g.dungeon():
		for k in ["stairs","chest","seal","leave"]:ck(k in g.npcs,k)
	if not c.collected():ck("starseam" in g.npcs,"find present")
	ck("waycamp" in g.npcs,"fire")

func harvest(action):
	for u in g.units.duplicate():g.battle._damage(u,99999,g.GOLD)
	ck(g.atlas.enemies_left()==0,"no enemies")
	approach("starseam")
	var n=c.d.found
	choose(action)
	ck(c.d.found==n+1 and c.collected(),"reward")
	c.act(action)
	ck(c.d.found==n+1 and not "starseam" in g.npcs,"no duplicate")
	g.show_screen("")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.optsound=false
	c=g.change
	g.show_screen("")
	ck(c.cycle()==0 and c.d.found==0,"fresh save")
	# The detailed valley sheet is hidden until the player searches the mill.
	var departure=g.a
	g.a=g.npcs.mill.p
	g.charts.find_mill()
	g.a=departure
	ck(g.charts.has_sheet(0),"valley sheet found")
	g.hud.action("map")
	g.hud.action("cart:sheet:0")
	for k in c.CAVES:
		ck(k in g.hud.cart.places,"map entrance "+k)
		g.hud.action("cart:pick:"+k)
		ck(g.hud.cart.distance>0,"entrance "+k)
		var p=g.npcs[k].p
		ck(can_walk(p) and not g.passable(p+Vector2.UP*4),"passable approach, blocked rock")
	g.show_screen("")
	for k in ["karst","quell"]:
		approach(k)
		choose("in:"+k)
		ck(g.room==k and g.atlas.enemies_left()==3,"entry "+k)
		paths()
		approach("starseam")
		c.act("keep")
		ck(not c.collected(),"guarded")
		choose("map")
		ck(g.menu=="map" and "waycamp" in g.hud.cart.places,"indoor map")
		g.show_screen("")
		var old_metal=g.s.metal
		var loc=g.npcs.starseam.p
		harvest("keep" if k=="karst" else "send")
		ck(g.s.metal>=old_metal+4 if k=="karst" else c.d.delivery==1,"reward type")
		g.leave()
		g.enter(k)
		if k=="karst":
			g.save_game()
			g.to_title()
			await g.begin(-1)
			g.optsound=false
			ck(g.room=="karst" and c.collected(),"cave reload")
		ck(g.atlas.enemies_left()==0 and not "starseam" in g.npcs,"same day persistence")
		var pos=g.npcs.waycamp.p
		g.hud.action("change:go:waycamp")
		for _step in 380:
			if g.route.is_empty():break
			g._process(.05)
		ck(c.close_to("waycamp"),"watch path")
		approach("waycamp")
		var day=c.cycle()
		choose("wait")
		ck(c.cycle()==day+1 and c.active==c.cycle() and absf(g.s.hour-6.)<.001,"wake")
		paths()
		ck(g.atlas.enemies_left()==3 and loc!=g.npcs.starseam.p and pos!=g.npcs.waycamp.p,"dawn changes")
		if k=="quell":
			g.a=g.npcs.waycamp.p
			g.s.day+=1
			g.s.hour=5.75
			var turn=c.active
			g.show_screen("time")
			g.hud.action("t:wait:1")
			g._process(.01)
			ck(c.active==turn+1 and c.active==c.cycle() and g.passable(g.a),"time menu")
		g.leave()
		await process_frame
	g.enter("d1")
	paths()
	harvest("keep")
	ck(c.d.seen.size()==3,"clock repaired")
	g.s.chests.append("d1")
	g.s.events.append("d1")
	g.s.hour=5.7
	g.s.day+=1
	c.tick(.05)
	ck(c.warning==c.active and c.collected(),"warning")
	var before=g.npcs.stairs.p
	g.clockwork.advance(.31)
	c.tick(.05)
	ck(g.npcs.stairs.p!=before and c.flash>0. and g.passable(g.a),"automatic change")
	ck(g.atlas.enemies_left()==0 and not c.collected() and "d1" in g.s.chests and "d1" in g.s.events,"preserve dungeon")
	var money=g.s.coins
	harvest("keep")
	ck(g.s.coins>=money+8,"clock bonus")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	ck(g.room=="d1" and c.collected() and c.d.seen.size()==3 and c.d.found==4 and not "starseam" in g.npcs,"saved")
	for turn in [4,5,6]:
		g.s.day=turn+1
		for i in range(1,11):
			g.enter("d"+str(i))
			paths()
			if i in [5,10]:
				var boss=g.units.back()
				ck(boss.id==("dragon" if i==5 else "titan"),"boss")
				boss.hp=75
				boss.turn=1
				g.s.day+=1
				c.tick(.05)
				ck(g.units.back().hp==75 and g.units.back().turn==1,"boss persistence")
				g.s.day-=1
			await process_frame
	print("Change checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
