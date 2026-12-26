extends SceneTree
# Limited to throwaway profiles. Includes all 210 vows, real attacks against a
# titan and a save/load round trip with separate growth for all 4 generals.
var g
var l
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(cond,label):
	checks+=1
	if not cond:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
func _pack():
	ck(l.bonds()==0 and l.count()==0 and l.capacity()==5,"new character")
	g.transition("aula")
	ck(g.codex.cast(105) and l.bonds()==0,"trial isolation")
	g.transition("")
	ck(g.codex.cast(105),"wolves")
	var r=l.book.spirits[105]
	ck(l.bonds()==1 and r.calls==1 and g.pacts.pack.size()==2,"group captain")
	g.s.coins=1200
	g.s.metal=99
	l.open()
	l.act("legion:name")
	for a in "Falk":
		var e=InputEventKey.new()
		e.pressed=true
		e.unicode=a.unicode_at(0)
		l.key(e)
	l.act("legion:save")
	ck(r.name=="Falk","typed")
	l.act("legion:food")
	l.act("legion:talk")
	ck(r.trust==28 and r.faith==17,"trust")
	l.act("legion:food")
	l.act("legion:talk")
	ck(r.trust==28 and r.faith==17,"daily limit")
	l.act("legion:gear:2")
	ck(g.pacts.pack[0].ob.harness==2 and r.kit==2 and g.s.metal==96 and g.s.coins==1186,"gear")
	l.act("legion:gear:0")
	l.act("legion:gear:2")
	ck(g.s.metal==96 and g.s.coins==1186,"re-equip")
	l.act("legion:talent:1")
	ck(r.choice==0,"locked talent")
	l.act("legion:talent:0")
	ck(r.choice==1,"innate talent")
	g.show_screen("")
	l._drop()
	g.transition("d10")
	var t=g.units.back()
	g.a=t.home+Vector2.DOWN*2.
	t.recover=500.
	g.s.mp=g.maxmp()
	g.s.hour=21.
	ck(g.codex.cast(105),"same wolf")
	var hp=t.hp
	for k in 100:
		g.pacts.tick(.06)
		g.battle.tick(.06)
	ck(t.hp<hp and r.chill>=6 and r.xp>4,"battle exercise")
	for i in 7:l.kill(t)
	ck(r.wins==7 and r.nights==7 and r.trust>40 and r.word==1,"speech")
	ck(l.evolve_ready(r,0) and l.evolve_ready(r,1),"ice and shadow")
	var day=g.s.day
	l.act("legion:chapter")
	ck(r.anniversary==day+365,"mail")
	g.s.day+=365
	l.act("legion:chapter")
	ck(r.saga==0,"calendar alone cannot force the first letter")
	g.playtime+=g.clockwork.STORY_SECOND
	l.act("legion:chapter")
	ck(r.saga==1 and r.letter==1,"natural year")
	l.kill(t)
	l.act("legion:chapter")
	l.act("legion:chapter")
	ck(r.saga==1,"no confirm skip")
	g.playtime+=g.clockwork.STORY_SECOND
	l.act("legion:chapter")
	ck(r.saga==2 and r.letter==2 and g.s.day==day+365,"letter")
	for i in 3:l.kill({"id":"wraith","p":g.a})
	for i in 3:l.act("legion:chapter")
	ck(r.saga==2 and not l.evolve_ready(r,6),"repeated clicks cannot unlock evolution")
	g.playtime+=g.clockwork.STORY_SECOND
	l.act("legion:chapter")
	ck(r.saga==3 and l.evolve_ready(r,6),"celestial")
	g.codex.grant(720)
	g.codex.grant(525)
	g.s.mp=g.maxmp()
	ck(g.codex.cast(525),"mixed group")
	for i in 990:l.kill(t)
	for i in 7:
		ck(l.evolve_ready(r,i),"available "+str(i))
		l._evolve(r,i+1)
		g.pacts.redress(105)
		ck(g.pacts.pack[0].ob.phase==i+1 and g.pacts.pack[0].ob.rig.has("talisman"),"shape "+str(i))
	ck(l._level(r)==100 and r.forms==127 and r.faith==100,"all growth")
	l.act("legion:talent:3")
	ck(r.choice==4,"learned")
	g.transition("aula")
	var copy=r.duplicate(true)
	g.codex.cast(105)
	for i in 50:g.pacts.tick(.06)
	ck(copy==r,"trial after success")
	g.transition("")
	for c in [1,5]:
		for j in 7:
			for k in 15:
				var id=c*105+j*15+k
				g.codex.grant(id)
				l.summoned(id)
				var pet=l.book.spirits[id]
				ck(pet.id==id and pet.name!="" and l._skill(pet,3) in range(l.ARTS.size()),"identity")
	for i in [-1,-2]:
		g.codex.grant(1680-i)
		l.summoned(i)
	ck(l.bonds()==212,"all bonds")
func _army():
	g.classes.training(5).level=1
	l.book.souls=99999
	l._raise(0,20)
	ck(l.count()==5,"initial command ceiling")
	l._raise(3,10)
	ck(l.count()==5,"full")
	l._dismiss(0,4)
	l._raise(11,2)
	ck(l.count()==1,"dragon lock")
	l._captain(0)
	l._duty(0,1)
	var before=g.s.coins
	l.dawn()
	ck(g.s.coins>before and l._total_here()==0,"escort")
	for i in 6:
		g.classes.training(5).level=l.CLIMB[i]
		ck(l.capacity()==l.CAP[i],"rank "+str(i))
	g.academy.book.progress[0]=5
	g.classes.training(5).level=50
	ck(l.capacity()==5000,"shadow monarch")
	for i in 12:
		l._raise(i,3)
		ck(l.book.ranks[i]>=3,"recruit "+str(i))
	for j in 4:
		l._captain(j)
		l._duty(j,j+1)
		ck(l.book.captains[j] and l._on_duty(j),"general "+str(j))
	before=g.s.metal
	var n=l.count()
	l.dawn()
	ck(g.s.metal>before and l.count()>n and l.book.report!="","logistics")
	l.book.enabled=1
	l._deploy()
	ck(l.army.size()==0,"away")
	for i in 4:l._duty(i,0)
	l._raise(0,5000)
	ck(l.count()==5000,"large army")
	g.transition("d10")
	var t=g.units.back()
	g.a=t.home+Vector2.DOWN*2.
	l._deploy()
	ck(l.army.size()==8 and l.lead>=0,"visible troop budget")
	for i in 4:
		g.battle._restore(t)
		t.recover=500
		l.act("legion:command:"+str(i))
		g.battle.calm=0.
		for k in 82:
			l.tick(.06)
		ck(t.hp<t.maxhp,"order "+str(i))
	for i in 151:l.kill(t)
	ck(l.capacity()>5000,"lord")
	l._raise(10,40)
	ck(l.count()==5040,"lord command")
	for k in 12:
		l.book.ranks.fill(0)
		l.book.ranks[k]=1
		l._deploy()
		ck(l.army.size()==1 and l.army[0].i==k,"deployment "+str(k))
		g.battle._restore(t)
		t.recover=200.
		l.book.order=1
		for i in 85:l.tick(.05)
		ck(t.hp<t.maxhp,"attack "+str(k))
		await process_frame
	g.transition("aula")
	ck(l.army.is_empty(),"no army in school")
	g.transition("")
	ck(l.army.size()==1,"return from school")
	l._raise(0,5039)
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
	g.show_screen("")
	g.saving=true
	g.optsound=false
	l=g.legion
	_pack()
	await process_frame
	await _army()
	g.saving=false
	g.save_game()
	var old=l.book.duplicate(true)
	g.to_title()
	await g.begin(-1)
	ck(l.book==old,"round trip")
	ck(l.bonds()==212 and l.count()==5040 and l.book.spirits[105].form==7,"all restored")
	print("Legion checks ",checks," failures ",failures," bonds ",l.bonds()," army ",l.count())
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
