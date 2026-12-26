extends SceneTree
var g
var failed=0
var checks=0
var dt=.065
func _initialize():call_deferred("run")
func ck(v,n):
	checks+=1
	if not v:
		failed+=1
		print("FAIL ",n," s=",g.s.lina," a=",g.a," goal=",g.track," nearest=",g.near," menu=",g.menu," msg=",g.msg)
func choose(id):
	ck(g.menu=="dialog","dialog for "+id)
	var ok=false
	for row in g.story.options:
		if row[1]==id:ok=true
	ck(ok,"option "+id)
	if ok and g.menu=="dialog":g.story.act(id)
func goto(id):
	if g.menu!="":g.show_screen("")
	var count=0
	var maxwait=0
	var attempts=0
	while count<5000:
		count+=1
		if g.a.distance_to(g.target(id))>1.82 and g.route.is_empty():
			g.walk_to(id)
			attempts+=1
			if attempts>22:break
		g._process(dt)
		var enemy=g.battle._nearest(g.a,4.)
		if enemy!=null:
			if g.battle.cd<=0 and g.s.mp>=g.battle.cost():g.battle.cast()
			g.battle.attack()
			if g.s.hp<.45*g.maxhp():g.battle.potion()
		if g.a.distance_to(g.target(id))<1.88 and g.route.is_empty():
			if g.s.lina not in [0,12] or g.quest.progress()==3 or id!="lina":break
			maxwait+=1
			if maxwait>300:break
	ck(g.a.distance_to(g.target(id))<2.2,"reached "+id)
	print("RUN ",id," -> ",g.near," ",count," ticks, tries ",attempts," HP=",g.s.hp," ",g.s.lina," pos=",g.a)
func arrive():
	goto(g.quest.goal())
	g.interact()
func pier_lesson():
	# Wild encounters can consume Q shortly before the pier. Wait for the
	# real cooldown and mana regeneration, never edit either clock or save.
	# A combat cast within eight metres may already have taught Lina.
	for frame in 240:
		if g.s.lina!=4 or g.menu!="":return
		if g.battle.cd<=0. and g.s.mp>=g.battle.cost():
			g.hud.action("cast")
			return
		if g.battle._nearest(g.a,4.)!=null:
			g.battle.attack()
			if g.s.hp<.45*g.maxhp():g.battle.potion()
		g._process(dt)

func run():
	if OS.get_environment("XDG_DATA_HOME")=="" or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(12)
		return
	seed(810)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var file=FileAccess.open("user://heimweg_01.sav",FileAccess.WRITE)
	file.store_var({"schema":1,"rank":1,"level":5,"name":"Sascha","pos":Vector2(4,32),"build":[2,0,0,0],"known":[[2],[0],[0],[0]],"dog":true})
	file.close()
	var sha=FileAccess.get_sha256("user://heimweg_01.sav")
	await g.begin(-1)
	ck(g.s.name=="Sascha" and g.s.rank==1 and g.s.build[0]==2 and g.s.dog and g.s.schema==3 and sha==FileAccess.get_sha256("user://heimweg_01.sav"),"migration")
	g.to_title()
	for j in 2:
		seed(810+j)
		g.choose_slot(2+j)
		g.new_name=["Luna","Aren"][j]
		g.creating=[j,1,2,j]
		await g.begin(j*2)
		# Fixture for later content. The new prologue is exercised by spur.gd and nav.gd.
		g.s.theo_found=true
		g.s.paw_step=3
		g.theo.visible=true
		g.show_screen("")
		g.hud.action("chronicle")
		g.hud.action("thread")
		arrive()
		ck(g.s.goblin==3 and 1 in g.s.bag_items,"camp cleared")
		choose(["l:truth","l:courage"][j])
		choose("walk:lina")
		arrive()
		choose("l:ring")
		g.hud.action("thread")
		ck(g.s.lina==2 and g.quest.waiting(),"letter 2 cannot be clicked through")
		g.playtime+=g.clockwork.MAX_CHAPTER_WAIT
		ck(g.menu=="chronicle" and g.s.lina==2,"first jump")
		g.hud.action("thread")
		choose("walk:lina")
		arrive()
		choose(["l:frost","l:fire"][j])
		choose("walk:pier")
		goto("pier")
		pier_lesson()
		ck(g.s.lina==5 and g.s.lesson==j,"lesson")
		g._process(dt)
		g.interact()
		choose("l:sign")
		g.hud.action("thread")
		ck(g.s.lina==6 and g.quest.waiting(),"letter 6 cannot be clicked through")
		g.playtime+=g.clockwork.MAX_CHAPTER_WAIT
		g.hud.action("thread")
		choose("walk:lina")
		arrive()
		choose(["l:valley","l:roads"][j])
		choose("walk:mill")
		arrive()
		choose("walk:lina")
		g.save_game()
		g.to_title()
		await g.begin(-1)
		ck(g.s.lina==9 and g.s.heart==j+1 and g.s.lesson==j and g.s.opening==j+1,"resume book")
		arrive()
		choose("l:bell")
		g.hud.action("thread")
		ck(g.s.lina==10 and g.quest.waiting(),"letter 10 cannot be clicked through")
		g.playtime+=g.clockwork.MAX_CHAPTER_WAIT
		g.hud.action("thread")
		choose("walk:lina")
		arrive()
		choose("l:rift")
		arrive()
		choose(["l:cut","l:knot"][j])
		arrive()
		choose("l:end")
		choose("pack")
		ck(g.s.lina==14 and g.s.ending==j+1 and g.s.rank==0 and g.inv.have([5,10][j])==1 and g.menu=="pack","reward and final")
		g.to_title()
		await process_frame
	ck(g.inspect_slot(1).rank==1 and g.inspect_slot(2).ending==1 and g.inspect_slot(3).ending==2,"independent")
	for p in g.soundbanks:p.stop()
	for j in 8:await process_frame
	print("Chronicle checks ",checks," failures ",failed)
	quit(failed)

