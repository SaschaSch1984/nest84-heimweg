extends SceneTree
# Exercise the real map, auto-route, E, dialogue, save, return and bike code.
var g
var h
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(cond,desc):
	checks+=1
	if not cond:
		failures+=1
		printerr("FAIL ",desc)
func find(i):
	if not h.away():return false
	var k=h._target()
	var pos=g.npcs[k].p
	if i==0:g.hud.action("hound:follow")
	else:g.story.act("hound:follow")
	for step in 720:
		g._process(.05)
		if g.route.is_empty():break
	if g.menu=="":
		ck(g.near==k and g.a.distance_to(pos)<2.9,"Search %s, clue %s, expected %s at %s from %s, got %s"%[h.d.trip,i,k,pos,g.a,g.near])
		if g.near!=k:return false
		g.interact()
	ck(g.menu=="dialog","E opens clue")
	return g.menu=="dialog"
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
	h=g.hound
	g.show_screen("")
	g.optsound=false
	h.act("release")
	ck(not h.away() and not h.d.joined and not g.theo.visible,"No early unlocking")
	g.moped.state.stage=6
	g.moped.handle()
	ck(not is_instance_valid(g.moped.vehicle.pod),"Solo before meeting")
	g.moped.handle()
	g.s.theo_found=true
	g.s.paw_step=3
	g.theo.visible=true
	g.saga.nose.spawn()
	h.spawn()
	ck(h.d.joined and h.d.due>h.now(),"Initial grace period")
	g.battle.calm=8.
	g.s.weather=0
	for room in ["","","","","","taverne","rosen","haus"]:
		if room=="haus":g.s.house=true
		if g.room!=room:g.transition(room)
		g.s.day+=1
		g.s.hour=9.
		g.a=g.START if room=="" else g.indoor.entry
		g.dog=g.a+Vector2.RIGHT
		g.show_screen("")
		g.hud.action("hound:release")
		ck(h.away() and h.MARK in g.npcs and not h.d.trip in h.d.seen,"New walk "+room+" "+h.note)
		if not h.away():continue
		var trip=h.d.trip
		for i in 3:
			if not find(i):break
			if i==0 and room=="taverne":
				g.show_screen("")
				g.save_game()
				g.to_title()
				await g.begin(-1)
				g.show_screen("")
				ck(h.away() and h.d.trip==trip and h.d.clue==1 and h.MARK in g.npcs,"Resume after one clue")
		ck(not h.away() and trip in h.d.seen and g.theo.visible,"Reunion "+str(trip))
		g.show_screen("")
		if h.away():h.recall()
		h.act("release")
		ck(not h.away(),"Daily lock")
	ck(h.d.seen.size()==8 and h.d.found==8 and h.d.given==12,"All stories")
	var start=h.d.love
	var cost=g.s.coins
	h.act("pet")
	h.act("pet")
	h.act("treat")
	h.act("treat")
	ck(h.d.love==start+6 and g.s.coins==cost and h.d.given==11,"Treat and pet limits")
	g.transition("")
	g.s.day+=1
	g.s.hour=10.
	g.s.weather=0
	h.d.seen.clear()
	h.act("release")
	ck(h.d.trip==0,"First outing to Karl")
	h.act("ask")
	for i in 720:
		g._process(.05)
		if g.route.is_empty():break
	if g.menu=="":g.interact()
	ck(g.menu=="dialog" and h.d.clue==2 and h.FIND in g.npcs,"Karl gives a shortcut")
	if h.d.clue==2:find(2)
	g.show_screen("")
	ck(not h.away(),"Reunion after testimony")
	g.transition("")
	g.s.day+=5
	g.s.hour=10.
	g.track=""
	g.battle.calm=9.
	for i in 45:g._process(.05)
	ck(h.away(),"Starts of own accord")
	h.act("auto")
	ck(not h.d.auto and not h.away(),"Disable and recall")
	g.s.day+=5
	for i in 45:g._process(.05)
	ck(not h.away(),"Freilauf disabled")
	h.act("release")
	ck(h.away(),"Manual despite disabled")
	h.act("follow")
	g.s.hour+=1.51
	h.tick(.05)
	ck(not h.away() and h.MARK not in g.npcs and g.route.is_empty(),"Clock return stops search")
	g.s.day+=1
	h.act("release")
	ck(h.away(),"Before travel")
	g.transition("taverne")
	ck(not h.away() and g.theo.visible,"Returns on room change")
	g.transition("")
	g.s.day+=1
	h.act("release")
	h.act("recall")
	ck(not h.away() and g.theo.visible and h.MARK not in g.npcs,"Whistle")
	g.s.day+=1
	h.act("release")
	g.moped.handle()
	g._process(.05)
	var bike=g.moped.vehicle
	ck(not h.away() and g.moped.riding() and is_instance_valid(bike.pod) and bike.pod.visible,"Boarding recalls Theo")
	ck(g.theo.position.distance_to(bike.to_global(bike.PILLOW))<.09,"Pillow")
	h.act("cart")
	ck(not bike.pod.visible and g.theo.visible,"Walk instead")
	h.act("cart")
	g.moped.handle()
	ck(not g.moped.riding() and g.dog.distance_to(g.a)<2. and g.theo.visible,"Safe dismount")
	ck(g.s.theo_found and h.d.mem.size()<=16 and not h.d.mem.is_empty(),"Permanent companion and memories")
	print("Hound checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
