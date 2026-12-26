extends SceneTree
# Exercise real terrain, clock, E dispatch, city transitions and saved profile.
var g
var checks=0
var failures=0
var done=false

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		if failures<12:printerr("FAIL ",label)
		failures+=1
	return ok

func shot(label,at,look):
	if DisplayServer.get_name()=="headless" or OS.get_environment("SHOTS")=="":return
	g.hud.photo=true
	g.hero.visible=false
	g.cam.position=g.v3(at,1.63)
	g.cam.look_at(g.v3(look,1.14))
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+label+".png")==OK,"screenshot")
	g.hud.photo=false
	g.hero.visible=true

func wallet():
	var result={}
	for key in ["coins","xp","lv","kill","slime","done","events","trophies","bag_items","hw_stock","quests","study88","saga","theo_found","hatchling","rank"]:
		result[key]=g.s.get(key)
	return result.duplicate(true)

func run_test():
	await g.begin(1)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	var w=g.roadfolk
	var bill=wallet()
	var count=g.actor_pool.size()
	var actors=g.npcs.size()
	ck(g.npcs[w.TRADER].p.is_equal_approx(w.STOP),"standing merchant")
	ck(w.wagon.wheels.size()==4 and w.horse.visible and w.wagon.visible,"caravan visible at entrance")
	w.spawn()
	ck(g.actor_pool.size()==count and actors==g.npcs.size(),"idempotent setup")
	var initial=g.npcs.bridge811.p
	g.s.hour+=.001
	w.tick(.05)
	ck(g.npcs.bridge811.moving and initial.distance_to(g.npcs.bridge811.p)>.2,"watch covers road")
	ck(not g.wild86.safe(g.npcs.ranger811.p),"ranger outside the safe zone")
	ck(not w.near_caravan(),"no remote trade")
	g.a=g.npcs.bridge811.p+Vector2(.6,0)
	g.hero.position=g.v3(g.a)
	g._process(.01)
	await shot("Suedwache",Vector2(.32,33.89),g.npcs.bridge811.p)
	ck(g.near=="bridge811","E finds watch")
	g.interact()
	ck(g.menu=="dialog" and g.story.words.contains(w._company.trader),"guard knows current merchant")
	g.hud.action("dialog:0")
	ck(g.menu=="realms","guild news from E dialogue")
	g.show_screen("")
	g.a=w.STOP+Vector2(-1.,0.)
	g.hero.position=g.v3(g.a)
	g._process(.01)
	await shot("Brueckenmarkt",Vector2(.2,15.92),Vector2(4.5,13.07))
	ck(g.near==w.TRADER and w.near_caravan(),"E finds merchant")
	g.interact()
	ck(g.menu=="realms","real E action opens market")
	g.show_screen("")
	g.a=g.npcs.ranger811.p
	g.hero.position=g.v3(g.a)
	g._process(.01)
	ck(g.near=="ranger811","E finds adventurer")
	g.interact()
	ck(g.menu=="dialog" and g.story.who==w.ROSTER.ranger811[0],"adventurer dialogue")
	g.show_screen("")
	for route in w._routes.values()+[w._entry,w._exit]:
		for i in range(ceil(route.length*10.)):
			var point=w._point(route,i/10.)
			ck(g.passable(point),"route point "+str(point))
	g.a=Vector2(0,40)
	for speed in [30,60,120,240]:
		g.s.tempo=speed
		for arrival in [true,false]:
			var last=Vector2.INF
			var moved=false
			for i in range(0,305):
				g.s.hour=(8. if arrival else 18.)+(i-304 if arrival else i)*.23/(speed*2.5)
				w.tick(.03)
				var spot=g.flat(w.wagon.position)
				ck(g.passable(spot) and g.passable(g.flat(w.horse.position)) and g.passable(g.npcs[w.TRADER].p),"wagon on dry road "+str(spot)+" horse "+str(g.flat(w.horse.position))+" at "+str(g.s.hour))
				if i>0:
					ck(spot.distance_to(last)<.37,"continuous route")
					if spot.distance_to(last)>.16:moved=true
				last=spot
			ck(moved,"travel at "+str(speed))
	g.s.tempo=120
	g.a=Vector2(0,22)
	g.s.hour=8.-14.1/300.
	w.tick(.05)
	await shot("Handelsweg",Vector2(-2.44,17.4),Vector2(1.46,21.28))
	for i in range(4):
		g.s.hour=22.
		w.tick(.05)
		ck(not g.npcs.has(w.TRADER) and not g.npcs.has("ranger811") and g.npcs.has("patrol811") and not w.horse.visible and not w.wagon.visible,"night shift")
		g.s.hour=9.
		w.tick(.05)
		ck(g.actor_pool.size()==count and g.npcs.size()==actors,"shift change doesn't leak or duplicate")
		await process_frame
	ck(wallet()==bill,"no rewards or follower changes")
	g.a=w.STOP
	g.hero.position=g.v3(g.a)
	var trader=w._company.duplicate()
	var patrol=g.npcs.patrol811.p
	ck(g.save_game(),"save")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	ck(g.npcs[w.TRADER].p.is_equal_approx(w.STOP) and w._company==trader and g.npcs.patrol811.p.is_equal_approx(patrol),"same schedule after reload")
	g.transition("taverne")
	ck(not w._active and not w.near_caravan() and not g.npcs.has("bridge811") and w.wagon==null,"interior reset")
	g.transition("",w.STOP)
	ck(w.near_caravan() and g.npcs.size()==actors,"single party on return")
	done=true

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await run_test()
	g.queue_free()
	await process_frame
	ck(done,"full run")
	print("ROADFOLK811 checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
