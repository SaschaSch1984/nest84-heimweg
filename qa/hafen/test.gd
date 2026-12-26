extends SceneTree
# Campaign test. Only precondition is a previously found dog. All interactions
# through the campaign's navigation and dialogue handlers, not direct teleports.
var g
var errs=0
var snaps=OS.get_environment("KAI_SHOTS")
var n=0
var largest=0.
var gap=0.
var identity
var phase=OS.get_environment("KAI_MODE")
func _initialize():call_deferred("run")
func ck(x,k):
	if not x:
		printerr("FAIL ",k," ",g.a," ",g.near," ",g.menu," ",g.msg)
		errs+=1
	return x
func key(k,ctrl=false):
	var e=InputEventKey.new()
	e.keycode=k
	e.ctrl_pressed=ctrl
	e.pressed=true
	g.hud._input(e)
func shot(id,at=null,target=null):
	if snaps=="":return
	var prev=g.cam.transform
	var h=g.hud.photo
	g.hud.visible=false
	g.hud.photo=true
	if at!=null:
		g.cam.position=at
		g.cam.look_at(target)
	g.msgtime=0.
	RenderingServer.render_loop_enabled=true
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(snaps.path_join(id+".png"))==OK,id)
	RenderingServer.render_loop_enabled=false
	g.cam.transform=prev
	g.hud.photo=h
	g.hud.visible=true
func ids():return [g.world.get_instance_id(),g.hero.get_instance_id(),g.theo.get_instance_id(),g.harbor.vessel.get_instance_id(),g.harbor.ferry.get_instance_id()]
func step():
	var p=g.a
	g._process(.0666667)
	n+=1
	largest=maxf(largest,p.distance_to(g.a))
	gap=maxf(gap,g.a.distance_to(g.dog))
	if p.distance_to(g.a)>1. or ids()!=identity or g.room!="" or g.menu!="":return ck(false,"continuity")
	if not g.theo.visible or g.hound.away() or g.a.distance_to(g.dog)>4.5:return ck(false,"Theo "+str(g.dog))
	if g.harbor.mode=="" and g.harbor.WATER.has_point(g.a):return ck(false,"swimming")
	return true
func go(k):
	if not g.route.is_empty() and g.track!=k:ck(false,"wrong track "+g.track)
	if g.route.is_empty():g.walk_to(k)
	var i=0
	while i<1620:
		if not step():return false
		i+=1
		if i%30==0:await physics_frame
		if g.route.is_empty():break
	print("WALK ",k," ",i," ",g.a," near ",g.near," status ",g.msg)
	if not ck(g.near==k and g.a.distance_to(g.npcs[k].p)<2.93,"reach "+k):return false
	g.interact()
	print("TALK ",g.story.who," ",g.story.options)
	return ck(g.menu=="dialog","dialog "+k)
func answer(i,id):
	if not ck(i<g.story.options.size() and g.story.options[i][1]==id,"wanted "+id):return false
	g.hud.action("dialog:"+str(i))
	return ck(g.menu=="","answer "+id)
func travel():
	var i=0
	var seen=-1
	var f=g.harbor.mode=="ferry"
	while g.harbor.mode!="" and i<1000:
		if not step():return false
		i+=1
		if i%46==0:await physics_frame
		if i==10:
			key(KEY_ESCAPE)
			ck(g.menu=="pause" and g.save_game() and g.s.pos==g.harbor.dock and g.read_slot().pos==g.harbor.dock,"dry save")
			key(KEY_ESCAPE)
		if f:
			if n%5==0 and g.harbor.stage==2:
				ck(absf(g.a.y-g.harbor.ferry.position.z)<.001 and g.dog.distance_to(g.a)<1.1,"on deck")
				if g.harbor.progress>.46 and seen<0:
					seen=1
					await shot("ferry"+str(g.harbor.side))
		elif g.harbor.mode=="ship" and g.harbor.leg.is_empty():
			seen+=1
			ck(g.harbor.stop==seen,"stop")
			print("DECK ",seen," ",g.a," dog ",g.dog)
			await shot("station"+str(seen))
			key(KEY_E)
	print("LANDED ",g.a," ",i," frames")
	return ck(g.harbor.mode=="" and (f or seen==4) and g.passable(g.a),"left ship")
func tour():
	key(KEY_H,true)
	if not ck(g.track=="kai816_form" and not g.route.is_empty(),"guide"):return false
	if not await go("kai816_form"):return false
	await shot("hafen",Vector3(-97,17,26),Vector3(-122,1,7))
	await shot("heimkehr",Vector3(-148,6,20),Vector3(-126,2.1,8.5))
	await shot("ufer",Vector3(-125,5.,24.),Vector3(-125,2.6,6))
	await shot("bug",Vector3(-145.,4.7,21.5),Vector3(-126.,2.46,7.5))
	await shot("panorama",Vector3(-139.,8.18,30.),Vector3(-121.,2.65,7.))
	await shot("gesamt",Vector3(-85,36,55),Vector3(-122,0,22))
	if not answer(0,"kai:visit"):return false
	if not await travel():return false
	if not await go("kai816_ring"):return false
	await shot("hof",Vector3(-109.,2.3,4.),Vector3(-116.,2.,-3.))
	if not answer(1,"kai:appr"):return false
	if not await go("kai816_appr"):return false
	if not answer(0,"kai:job"):return false
	if not await go("kai816_n"):return false
	if not answer(0,"kai:ride"):return false
	if not await travel():return false
	if not await go("kai816_master"):return false
	await shot("werft",Vector3(-110,7.,30.),Vector3(-126.,2.,46.))
	if not answer(0,"kai:net"):return false
	if phase=="out":
		ck(g.save_game(),"save after net")
		return true
	return await finish()
func finish():
	if not await go("kai816_s"):return false
	if not answer(0,"kai:ride"):return false
	if not await travel():return false
	if not await go("kai816_appr"):return false
	var paid=g.s.coins
	if not answer(0,"kai:pay"):return false
	g.story.act("kai:pay")
	if not ck(g.s.coins==paid+18 and g.s.flags.count("kai816_lohn")==1,"unique pay"):return false
	if not await go("kai816_n"):return false
	if not answer(0,"kai:ride"):return false
	if not await travel():return false
	if not await go("kai816_s"):return false
	if not answer(0,"kai:ride"):return false
	if not await travel():return false
	if not await go("westkai"):return false
	g.show_screen("")
	return true
func shift_checks():
	# Restore every fixture before heading to the quay.
	var pos=g.a
	var clock=g.s.hour
	var weather=g.s.weather
	var h=g.harbor
	g.a=Vector2(-104.,2.)
	g.s.hour=9.
	g.s.weather=0
	for i in 550:
		h.work(g,.05)
		for key in h.walkers:
			var n=g.npcs[key]
			ck(g.passable(n.p) and not h.WATER.has_point(n.p),"worker "+key)
	for key in h.walkers:
		ck(g.npcs[key].p.x>h.walkers[key][0]+2.,"work "+key)
	g.s.weather=1
	for i in 780:h.work(g,.05)
	for key in h.walkers:
		ck(g.npcs[key].p.x==h.walkers[key][0],"rain "+key)
	g.s.weather=0
	g.s.hour=23.
	for i in 40:h.work(g,.05)
	for key in h.walkers:
		ck(g.npcs[key].p.x==h.walkers[key][0],"sleep "+key)
	print("WORK day rain night ",h.walkers.keys())
	g.s.weather=weather
	g.s.hour=clock
	g.a=pos
	for p in [Vector2(-100.05,4.2),Vector2(-145.7,43.7)]:
		ck(g.passable(g.freepoint(h.dry_dog(p))) and not h.WATER.has_point(h.dry_dog(p)),"dry corner")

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
	if snaps!="":RenderingServer.render_loop_enabled=false
	await g.begin(-1 if phase=="back" else 0)
	g.show_screen("")
	g.optsound=false
	if snaps!="":g.cam.far=124.
	identity=ids()
	print("BEGIN ",phase," ",g.a," NPC ",g.npcs.size())
	for parts in g.landscape._tree_cells.values():
		for rec in parts:
			var p=rec[1].origin
			ck(not g.harbor.WATER.has_point(Vector2(p.x,p.z)),"harbor trees")
	for id in g.harbor.PEOPLE:
		ck(g.npcs[id].p==g.harbor.PEOPLE[id][3],id+" shifted "+str(g.npcs[id].p))
	for id in g.npcs:
		if g.harbor.WATER.has_point(g.npcs[id].p):ck(false,"submerged "+id)
	for p in [Vector2(-125,4),Vector2(-126,35),Vector2(-125,9.5),Vector2(-125,40)]:
		ck(not g.passable(p) and g.wild86.safe(p) and g.passable(g.harbor.rescue(p)),"guard")
	if phase!="back":
		if snaps=="":shift_checks()
		ck(not g.s.theo_found and not g.theo.visible,"Theo is a quest")
		g.s.theo_found=true
		g.s.paw_step=3
		g.theo.visible=true
		g.hound._ready_for_walk()
		ck(await tour(),"whole tour")
	else:
		ck(g.harbor.side==1 and g.harbor.ferry.position.z>40.,"ferry at south")
		ck(g.s.theo_found and g.theo.visible and g.a.distance_to(Vector2(-126.,46.2))<2.8 and "kai816_reuse" in g.s.flags,"south save")
		ck(await finish(),"back")
	print("FINISH ",errs," errors ",n," frames max dog=",gap," max step=",largest)
	RenderingServer.render_loop_enabled=true
	g.to_title()
	g.clear_scene()
	g.queue_free()
	await process_frame
	await process_frame
	quit(1 if errs else 0)
