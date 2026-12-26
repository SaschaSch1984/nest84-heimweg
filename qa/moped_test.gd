extends SceneTree
# Story inputs, vehicle physics, save handling, world events and patrols.
var g
var s
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(cond,desc):
	checks+=1
	if not cond:
		failures+=1
		printerr("FAIL ",desc)
func walk(k):
	g.walk_to(k)
	for _i in 850:
		g._process(.05)
		if g.route.is_empty():break
	ck(g.near==k and g.a.distance_to(g.npcs[k].p)<2.9,"Reached "+k+" near "+g.near)
	g.interact()
func pick(id):
	var found=false
	for row in g.story.options:
		if row[1]==id:found=true
	ck(found,"button "+id)
	if found:g.story.act(id)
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
	s=g.moped
	g.show_screen("")
	ck(not s.owned() and not s.riding(),"fresh")
	s.handle()
	ck(g.menu=="moped" and not s.riding(),"garage before ownership")
	g.show_screen("")
	walk("karl")
	ck("Vergaser" in g.story.words,"Vergaser")
	pick("moped:history")
	pick("moped:talk")
	pick("moped:accept")
	g.show_screen("")
	walk("misao")
	pick("moped:spring")
	g.show_screen("")
	walk("evariste")
	pick("moped:jet")
	g.show_screen("")
	walk("karl")
	pick("moped:repair")
	ck(g.menu=="moped" and s.state.stage==3,"workshop")
	g.hud.action("moped:part:3")
	ck(s.state.tips==0,"bad order")
	for i in 4:g.hud.action("moped:part:"+str(i))
	ck(s.state.stage==4,"finished puzzle")
	pick("moped:kick")
	ck(s.owned() and s.riding() and g.menu=="","mounted")
	ck(s.vehicle.wheels.size()==2 and s._sputter().data.size()==48000,"mesh and sound")
	g.optsound=false
	# Run the first trip using the normal route-based steering.
	g.track=""
	for i in s.TRAIL.size():
		var target=s.TRAIL[i]
		var path=g.grid.get_id_path(Vector2i(g.a.round()),Vector2i(target.round()))
		g.route.clear()
		g.dest=target
		for j in range(1,path.size()):g.route.append(Vector2(path[j]))
		for t in 220:
			g._process(.042)
			if g.route.is_empty():break
		ck(s.state.ride==i+1,"lap checkpoint "+str(i)+" at "+str(g.a))
	ck(s.state.stage==6 and s.state.km>.075 and s.speed()<=16.667,"done")
	ck(g.hero.outfit_data.greeting,"hands free")
	s.handle()
	ck(not s.riding() and not g.hero.outfit_data.greeting,"off")
	g.s.mount=true
	g.company.mount()
	s.handle()
	ck(s.riding() and not g.company.riding,"vehicle excludes horse")
	g.s.domain.bike=true
	s.stow(true)
	s.handle()
	ck(not s.riding(),"garage storage")
	g.s.domain.bike=false
	s.stow(false)
	g.show_screen("")
	s.handle()
	ck(s.riding(),"garage recall")
	g.enter("gilde")
	ck(not s.riding(),"indoor")
	g.leave()
	g.show_screen("")
	g.s.hour=9.
	g.a=g.npcs.rosenritt.p+Vector2.RIGHT
	g.near="rosenritt"
	g.interact()
	pick("moped:duty:2")
	ck(s.state.runs==1,"duty")
	s.act("moped:duty:2")
	ck(s.state.runs==1,"daily lock")
	g.show_screen("")
	g.s.hour=12.4
	g.a=g.START
	for i in 350:s.tick(.05)
	ck(g.npcs.rosenritt.p.distance_to(s.DUTY[3][1])<1.6,"patrol moves")
	g.s.rose=1
	var u=g.units.filter(func(enemy):return enemy.id=="slime" and enemy.code=="")[0]
	g.a=u.p+Vector2.LEFT*2.
	g.s.hp=22
	g.battle.calm=.3
	s.tick(.05)
	ck(s.state.rescue==g.s.day and g.s.hp>22 and g.battle.shield>0,"friendly rescue")
	for i in 90:s.tick(.05)
	ck(u.hp<u.maxhp,"aid in battle")
	g.s.rose=-1
	g.npcs.rosenritt.p=g.freepoint(Vector2(179,-83))
	g.a=g.npcs.rosenritt.p
	s.patrol_route.clear()
	for i in 150:s.tick(.05)
	ck(s.riders.size()==6 and s.pursuit>0. and g.s.hp>=1.,"hostile patrol")
	g.s.rose=0
	var old=s.state.duplicate(true)
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(s.owned() and old==s.state and not s.riding(),"save reload")
	ck(not g.s.theo_found and g.s.rank==0,"original choices preserved")
	print("Moped checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
