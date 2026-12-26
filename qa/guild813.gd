extends SceneTree
# Isolated full game check. SHOTS is an optional directory for the two real UI images.
var g
var book
var failed=0
var count=0
func _initialize():call_deferred("run")
func ck(ok,label):
	count+=1
	if not ok:
		printerr("FAIL ",label)
		failed+=1
func shot(label):
	var dir=OS.get_environment("SHOTS")
	if dir=="":return
	g.msgtime=0.
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(dir.path_join(label+".png"))==OK,label)
func tab():
	g.hud.action("press813")
	g.hud.action("press813:tab:2")
	ck(g.menu=="press813" and g.press813.tab==2,"paper tab")
func click(cmd):
	g.hud.action("guild813:"+cmd)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	seed(35)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(0)
	g.optsound=false
	g.show_screen("")
	book=g.guild813
	g.s.hour=9.
	g.s.coins=100
	ck(book.d.heroes.size()==6 and book.d.heroes[0].rank==0,"F at start")
	tab()
	await shot("Gilde813")
	click("take:0")
	ck(not book.d.taken and book.courier_action()=="realms:desk","no remote pickup")
	g.hud.action(book.courier_action())
	ck(g.menu=="" and g.track=="gilde" and not g.route.is_empty(),"route to guild hall")
	g.enter("gilde")
	g.a=g.npcs.mira.p+Vector2(4,0)
	tab()
	click("take:0")
	ck(not book.d.taken and book.courier_action()=="realms:desk","inside but away from Mira")
	g.hud.action(book.courier_action())
	ck(g.menu=="" and g.track=="mira","route to Mira")
	g.a=g.npcs.mira.p
	tab()
	click("take:1")
	ck(not book.d.taken and book.courier_action()=="guild813:take:0","stale offer refused at desk")
	g.hud.action(book.courier_action())
	click("take:0")
	ck(book.d.taken and book.courier_action()=="guild813:job","single pickup at Mira")
	g.show_screen("")
	g.leave()
	for day in range(2,7):
		g.s.day=day
		book.dawn(day)
	ck(book.d.taken and book.d.lost==0,"no stealing reserved jobs")
	tab()
	click("job")
	ck(g.menu=="" and g.track=="ranger811" and not g.route.is_empty(),"route active")
	g.s.hour=10.
	g.roadfolk.tick(.5)
	book.tick(.4)
	ck(g.dest.distance_to(g.npcs.ranger811.p)<1.,"updated moving courier")
	g.route.clear()
	book.tick(.4)
	ck(g.route.is_empty() and book.road_target=="","manual route cancellation")
	g.a=g.npcs.ranger811.p
	var xp=g.s.xp
	book.tick(.4)
	book.tick(.4)
	ck(book.d.wins==1 and not book.d.taken and g.s.coins==116 and g.s.xp==xp+18,"single delivery")
	tab()
	click("take:0")
	ck(not book.d.taken,"stale request")
	click("take:1")
	ck(not book.d.taken,"one paid delivery a day")
	click("meal")
	click("contest")
	ck(book.d.heroes[0].bond==3 and g.s.coins==112,"one personal visit")
	g.show_screen("")
	g.a=g.npcs.wanderer811.p
	g.dispatch("wanderer811")
	for i in g.story.options.size():
		if g.story.options[i][1]=="press813:guild":g.hud.action("dialog:"+str(i))
	ck(book.selected==1 and g.menu=="press813" and g.press813.tab==2,"Merik dialogue")
	g.show_screen("")
	for day in range(7,23):
		g.s.day=day
		book.dawn(day)
		book.dawn(day)
	ck(book.d.lost==5,"ignored jobs once in three days")
	var hunter=book.patrol813(22)
	ck(hunter!="","hunting party available")
	if hunter!="":
		book.success813(22,hunter)
		book.success813(22,hunter)
		ck(book.d.heroes[book.NAMES.find(hunter)].hunt==1 and book.patrol813(22)=="","single hunt")
	g.enter("gilde")
	for i in range(2,6):
		var member=g.npcs[book.CONTACTS[i]].ob
		member.pose(.05,false,0.)
		var style=member.figures813._style
		ck(style._id==book.CONTACTS[i] and style._role==(style.WATCH if i==2 else style.WAYFARER),"guild role "+str(i))
	g.a=g.npcs.sigel8132.p
	g.dispatch("sigel8132")
	click("contest")
	ck(book.d.heroes[2].bond<0,"rivalry")
	g.show_screen("")
	var n=g.npcs[book.CHILD]
	ck(n.ob.visible and not n.item,"physical child")
	g.a=n.p
	g.dispatch(book.CHILD)
	ck(g.menu=="press813" and g.press813.tab==2,"physical contact opens members")
	ck(book.selected==6,"contact opens the blue ribbon")
	await shot("Solenne813")
	if OS.get_environment("SHOTS")!="":
		print("GUILD813 visual ",count," checks, ",failed," failed")
		g.queue_free()
		await process_frame
		quit(1 if failed else 0)
		return
	var old=g.s.pots
	click("band")
	click("band")
	ck(g.s.pots==old-1,"one potion")
	g.s.coins=39
	click("teach")
	ck(g.s.coins==39 and not book.d.paid,"insufficient funds")
	g.s.coins=50
	click("teach")
	click("teach")
	ck(g.s.coins==10 and book.d.paid==22,"tuition once")
	g.show_screen("")
	var child_body=g.npcs[book.CHILD].ob
	g.s.lives.years=5
	book.tick(.4)
	ck(book.d.years==0,"other story cannot skip Solenne's training")
	g.playtime+=g.clockwork.STORY_SECOND*5
	book.tick(.4)
	var apprentice_body=g.npcs[book.CHILD].ob
	apprentice_body.pose(.05,false,0.)
	ck(child_body.is_queued_for_deletion() and apprentice_body.figures813._id==book.CHILD and g.npcs[book.CHILD].model813=="maid","new apprentice rig replaces the old actor")
	g.s.lives.years=14
	g.playtime+=g.clockwork.STORY_SECOND*9
	book.tick(.4)
	ck(apprentice_body.is_queued_for_deletion(),"apprentice left scene")
	var adult_body=g.npcs[book.CHILD].ob
	adult_body.pose(.05,false,0.)
	var title_before=g.npcs[book.CHILD].title
	book.d.years=15
	book._student()
	ck(g.npcs[book.CHILD].ob==adult_body and "Heilerin" in g.npcs[book.CHILD].title and "Lehrling" in title_before,"graduate keeps pose")
	book.d.years=14
	book._student()
	ck(book.d.years==14 and g.npcs[book.CHILD].model813=="woman","time and model")
	g.enter("d1")
	g.s.hp=0
	ck(not book.rescue(),"too young")
	g.s.lives.years=15
	g.playtime+=g.clockwork.STORY_SECOND
	g.s.hp=1
	g.battle._deliver(g.units[0])
	ck(book.d.rescue==g.s.day and g.s.hp==ceilf(g.maxhp()*.6),"actual fatal strike in tower")
	ck(g.battle.shield>=4. and g.s.mp>=g.maxmp()*.5,"protective ward")
	g.s.hp=0
	ck(not book.rescue(),"one rescue")
	g.s.hp=20
	g.enter("gilde")
	g.a=g.npcs[book.CHILD].p
	g.dispatch(book.CHILD)
	ck(g.menu=="press813" and g.press813.tab==2,"physical contact opens members")
	var lp=g.s.lp
	click("apprentice")
	click("remember")
	ck(book.d.end==1 and g.s.lp==lp+1 and g.s.pots==old-1,"exclusive ending")
	g.show_screen("")
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	ck(book.d.end==1 and book.d.rescue==22 and book.d.wins==1 and g.s.coins==10,"saved and restored")
	var rank=g.s.rank
	for day in range(23,80*365):
		g.s.day=day
		book.dawn(day)
	ck(book.d.pairs[0].charter>0 and book.d.pairs[0].wedding>0 and book.d.pairs[0].child>0,"guild and family")
	ck(book.d.heroes[0].rank==6 and book.d.heroes[0].weapon==6 and not book.d.heroes[0].fallen and not book.d.heroes[1].fallen and g.s.rank==rank,"S without altering the player")
	ck(book.d.heroes[2].fallen>0 and book.d.heroes[3].fallen>0,"long term mortality")
	ck(var_to_bytes(book.d).size()<15000,"bounded save size")
	print("GUILD813 ",count," checks, ",failed," failed / save ",var_to_bytes(book.d).size()," bytes")
	g.queue_free()
	await process_frame
	quit(1 if failed else 0)

