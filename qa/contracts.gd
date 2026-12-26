extends SceneTree
var g
var c
var failed=0
func _initialize():call_deferred("run")
func ck(cond,n):
	if not cond:
		failed+=1
		print("FAIL ",n," ",g.s.ticket,"/",g.s.step," ",g.menu," ",g.near)
func act(id):
	var ok=false
	for row in g.story.options:
		if row[1]==id:ok=true
	ck(ok,id)
	g.story.act(id)
func visit():
	g.show_screen("")
	g.a=g.npcs.expedition.p
	g._process(.05)
	ck(g.near=="expedition","reach")
	g.interact()
func run():
	if OS.get_environment("XDG_DATA_HOME")=="" or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(12)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	c=g.contracts
	var coll={}
	for i in c.COUNT:
		var code=str(i%4)+"#"+str(c.decode(i))
		ck(not code in coll,"permutation")
		coll[code]=true
	for i in 4:
		g.hud.action("expeditions")
		g.hud.action("contract:kind:"+str(i))
		g.hud.action("contract:start")
		ck(c.active() and c.kind()==i,"start")
		visit()
		act("c:next")
		act("c:go")
		g.save_game()
		g.to_title()
		await g.begin(-1)
		ck(c.active() and c.kind()==i and g.s.step==1,"save")
		visit()
		if i==1:
			g.show_screen("")
			g.battle.cast()
		else:
			if i==2:
				ck(c.sentries()==3,"enemies")
				g.show_screen("")
				for j in 145:
					g._process(.065)
					if g.battle.cd==0:g.battle.cast()
					g.battle.attack()
					if g.s.hp<40:g.battle.potion()
				ck(c.sentries()==0,"victory")
				visit()
			if i==3:
				act("c:wrong")
				visit()
			act("c:next")
		ck(g.s.step==2,"advanced")
		visit()
		act("c:end")
		ck(g.s.journeys.size()==i+1 and not c.active(),"reward")
		await process_frame
	g.hud.action("contract:start")
	g.enter("gilde")
	g.hud.action("contract:cancel")
	act("c:stop")
	g.leave()
	ck(not c.active() and not "expedition" in g.npcs,"cancel")
	print("VARIANTS ",coll.size()," failures ",failed)
	for p in g.soundbanks:p.stop()
	for i in 7:await process_frame
	quit(failed)

