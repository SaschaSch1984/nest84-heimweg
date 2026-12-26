extends SceneTree
# Time is simulated by stepping the gameplay clock at threshold boundaries.
# A real _process call checks its wiring. Never touch the player's profiles.
var g
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(value,label):
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL ",label)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(0)
	g.optsound=false
	g.show_screen("")
	var c=g.clockwork
	ck(c.wait_length(1)==90 and c.wait_length(2)==180 and c.wait_length(21)==300,"bounded chapter interval")
	g.s.theo_found=true
	g.s.lina=1
	g.a=g.quest.TREE
	g.playtime=3600.
	g.quest.act("ring")
	ck(g.s.lina==2 and g.quest.waiting() and c.seconds_left("lina")==300,"no banking earlier play")
	var coins=g.s.coins
	var xp=g.s.xp
	for i in 4:
		g.hud.action("thread")
		g.quest.act("jump")
		g.quest.act("end")
		g.quest.act("frost")
		g._process(.5)
	ck(g.playtime==3600. and g.s.lina==2 and g.s.coins==coins and g.s.xp==xp,"menu and stale story actions have no effect")
	c.rest(8.)
	c.advance(24.*7.)
	ck(c.seconds_left("lina")==300,"rest and world advance excluded")
	g.show_screen("")
	g._process(.5)
	ck(is_equal_approx(g.playtime,3600.5),"active world advances")
	g.playtime+=120.
	ck(g.save_game(),"mid-interval save")
	g.to_title()
	g.choose_slot(2)
	await g.begin(1)
	ck(g.clockwork.seconds_left("lina")==0 and g.s.lina==0,"slot isolation")
	g.to_title()
	g.choose_slot(1)
	await g.begin(-1)
	ck(c.seconds_left("lina")==180 and g.quest.waiting(),"time saved with the right chapter")
	g.playtime+=179.49
	g.quest.act("jump")
	ck(g.s.lina==2 and c.seconds_left("lina")==1,"fractional second stays locked")
	g.playtime+=.02
	g.quest.act("jump")
	ck(g.s.lina==3 and not g.quest.waiting() and "lina" not in g.s.chapter814.until,"first permitted letter")
	g.quest.act("jump")
	ck(g.s.lina==3,"cannot replay")
	# Simulate a 0.8.16 slot with pending chapters and an existing apprenticeship.
	g.s.lina=6
	g.s.lives.paths[0].waiting=true
	g.s.lives.paths[0].chapter=1
	g.guild813.d.paid=g.s.day
	g.guild813.d.years=5
	g.s.lives.years=15
	g.s.erase("chapter814")
	ck(g.save_game(),"legacy save fixture")
	g.to_title()
	await g.begin(-1)
	print("Migrated ",c.seconds_left("lina")," / ",c.seconds_left("solenne")," seconds left at clock ",g.playtime)
	ck(c.seconds_left("lina")==300 and g.lives.delayed(0),"incoming letters migrate")
	ck(g.guild813.d.years==5 and c.seconds_left("solenne")==900,"legacy graduation credit")
	g.guild813._study(g.s.day+365*20)
	ck(g.guild813.d.years==5,"neither calendar nor other life skips school")
	g.playtime+=90.
	g.guild813._study(g.s.day)
	ck(g.guild813.d.years==6 and c.seconds_left("lina")==210,"parallel progress")
	c.load_chapters()
	ck(c.seconds_left("lina")==210 and c.seconds_left("solenne")==810,"repeat migration keeps elapsed time")
	g.s.chapter814.until.lina="bad"
	c.load_chapters()
	ck(c.seconds_left("lina")==300,"invalid timer does not force letter")
	print("TIME814 checks=",checks," failures=",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
