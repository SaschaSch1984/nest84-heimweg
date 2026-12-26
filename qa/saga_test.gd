extends SceneTree
var g
var s
var n=0
var bad=0
func _initialize():call_deferred("run")
func ck(ok,t):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",t)
func visit(k):
	g.show_screen("")
	g.near=k
	g.a=g.npcs[k].p+Vector2.DOWN*.66
	g.interact()
func eggs():
	for name in ["Theo","aSgArD","Theo "]:
		g.s.name=name
		for k in ["mira","jorin","asgard","oskar","liora","tavia","yuna","brannok","ravna","kareth","teren","dhoran","karl","rosenritt"]:
			if not k in g.npcs:continue
			visit(k)
			ck(g.menu=="dialog" and g.story.options[0][1]=="saga:continue",k+" name "+name)
			ck(s.rose(k)==("Betrüger" in g.story.words),k+" betrüger "+name)
			g.story.act("saga:continue")
			ck(g.s.rose==0 and g.s.rank==0,"unchanged")
		g.show_screen("")
		g.transition("rosen")
		for k in g.atlas.HOUSE:
			if not k in g.npcs:continue
			visit(k)
			ck("Betrüger" in g.story.words,"rose home "+k)
		g.transition("")
	g.s.name="Theodor"
	visit("mira")
	ck(g.story.options[0][1]!="saga:continue","exact matches")
	g.show_screen("")
func theo():
	var dog=s.nose
	ck(not g.s.theo_found and not "scent" in g.npcs,"need Theo")
	g.s.theo_found=true
	g.theo.visible=true
	dog.spawn()
	for j in 7:
		var k="scent" if j<5 else "scentkey"
		visit(k)
		ck(g.menu=="dialog" and g.story.options[0][1]=="saga:theo:next:"+str(j),"tracking "+str(j))
		g.story.act(g.story.options[0][1])
		ck(dog.d.stage==j+1,"scent "+str(j))
		if j==4:ck(g.room=="echo" and g.atlas.title()=="Kammer der Heimkehr","secret room")
	g.show_screen("")
	g.leave()
	visit("scentgold")
	ck(dog.d.loot==1 and not "scentgold" in g.npcs,"treasure")
	g.s.coins=2500
	g.s.metal=99
	var base=g.inv.capacity()
	for i in 3:dog.act("saga:theo:pack")
	ck(g.inv.capacity()==base+12,"pack")
	dog.act("saga:theo:collar:3")
	g.s.saga.strokes=999
	g.trail.act("pet")
	dog.act("saga:theo:call")
	ck(s.got(8) and dog.d.recall==40. and g.battle.shield>=8.,"guard")
	g.transition("haus")
	dog.sleepover()
	g.running=false
	dog.tick(.1)
	ck(g.theo.position.y>.8,"Theo naps")
	g.transition("")
func pupils():
	var a=s.mentor
	for j in range(6):
		if j:a.act("saga:pupil:select:1")
		a.visit()
		g.a=a.loc(j)
		for u in g.units:
			if u.code=="pupil-"+str(j):g.battle._damage(u,9999,g.GOLD)
		var r=a.person(j)
		ck(r.safe,"saved")
		for i in 7:
			if i>0:
				var previous=r.year
				a.act("saga:pupil:later")
				ck(r.year==previous and a.waiting(r),"letter still travelling")
				g.playtime+=g.clockwork.wait_length(a.YEARS[i]-previous)
				a.act("saga:pupil:later")
			visit("pupil")
			var cmd=g.story.options[0][1]
			if i==1:
				g.story.act(cmd)
				cmd="saga:pupil:job:"+str(j)
			if i==4:cmd="saga:pupil:aid:0"
			g.story.act(cmd)
			ck(r.n==i+1,"chapter %d %d"%[j,i])
		ck(a.benefit()==j and a.s.families==j+1 and r.year==25,"career "+str(j))
		await process_frame
	s.discover()
	ck(s.got(6) and g.s.rank==0 and g.clockwork.experienced()>=24,"F")
func rings():
	var f=s.forge
	var a=g.inv
	var c=g.codex
	g.s.coins=4000
	g.s.metal=99
	g.s.box_lv=1
	var old=a.boxsize()
	for i in [0,1,1,2,2,3]:
		f.pick=i
		g.a=g.npcs[g.inv.work.OUTSIDE[2]].p
		f.act("saga:iron:craft:5")
		f.act("saga:iron:wear:30")
	ck(f.has(0) and f.has(1) and f.has(2) and f.has(5),"four active bonuses")
	ck(a.boxsize()==old+120,"fold")
	g.s.hp=5
	f.tick(.1)
	ck(g.s.hp>5 and g.s.saga.crown==60.,"crown")
	for j in 10:g.s.rings[j]=[f.ringid(j),f.ringid(3)]
	a.recount()
	ck(f.has(4) and f.has(3),"necromancy + harmony")
	for i in 120:f.hit()
	f.act("saga:iron:aspect:2")
	f.act("saga:iron:talk")
	g.story.act(g.story.options[0][1])
	ck(f.data().bond==3 and f.factor()>1.2,"living sword")
	g.show_screen("")
	c.cast(105)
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
	g.saving=true
	g.show_screen("")
	s=g.saga
	eggs()
	theo()
	await pupils()
	rings()
	g.s.rings=[[],[],[],[],[],[],[],[],[],[]]
	g.inv.recount()
	g.saving=false
	var before=g.s.saga.duplicate(true)
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.s.saga==before and s.nose.capacity()==12,"reload")
	print("Saga checks ",n," failures ",bad)
	g.queue_free()
	await process_frame
	quit(1 if bad>0 else 0)
