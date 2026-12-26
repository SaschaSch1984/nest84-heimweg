extends SceneTree
var g
var c
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(cond,label):
	checks+=1
	if not cond:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
func check_rows():
	var tally=[0,0,0,0,0,0]
	var names={}
	ck(c.rows.size()==1688,"count")
	for i in c.TOTAL:
		var r=c.rows[i]
		var name=c.name_of(i).strip_edges().to_lower()
		ck(not names.has(name),"duplicate %s at %s and %s"%[name,names.get(name,-1),i])
		ck(name.length()>=3 and r.desc.length()>=12 and r.element in range(16) and r.mp>=0 and r.cd>=0,"metadata "+str(i))
		names[name]=i
		tally[c.kind(i)]+=1
	ck(tally==[672,448,224,224,112,8],"types")
	print("Names ",names.size()," groups ",tally)
func use_book():
	ck(c.in_book(105) and c.can_learn(525) and not c.can_learn(539),"cross paths")
	ck(not c.choose(105,0,1),"level gate")
	for i in 110:
		c.recent.erase(105)
		c.practice(105)
	ck(c.level(105)==100,"mastery")
	for i in 3:ck(c.choose(105,i,1),"unlock "+str(i))
	ck(c.mods(105).range>1.3 and c.mods(105).extra==1,"upgrades")
	for id in [111,535,525,1050]:c.grant(id)
	c.state.xp[1050]=29
	for v in 5:ck(c.choose(1050,0,v) and c.mods(1050).fireball==v,"fireball")
	ck(not c.assign(111,"bars",3) and not c.assign(535,"passives",3),"socket types")
	ck(c.assign(111,"passives",1) and c.assign(111,"passives",0) and c.slot_set.passives.count(111)==1,"one familiar per slot")
	ck(c.assign(535,"react",0),"reaction")
	c.slot_set.triggers[0]=5
	c.event(5)
	c.tick(.18)
	ck(c.level(535)==2 and not c.ready(535),"reaction activated")
	ck(c.assign(525,"bars",35) and c.assign(1050,"bars",19),"all three bars")
	c.next_bar(-1)
	ck(c.slot_set.bar==2,"wrap")
	ck(not c.remap(0,KEY_F11) and c.remap(0,KEY_W) and c.state.keys[22]==KEY_3 and c.key_for(KEY_3)==KEY_W,"swap")
	c.state.favorite[525]=true
func work():
	var inv=g.inv
	var f=c.forge
	for job in 6:g.s.trade[job]=4
	g.s.metal=99
	g.s.coins=2500
	for i in 6:
		g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.FUSION[i]]].p
		if i>=4:f.craft(i)
		var k=f.WORK[i][5]
		if k>=0:c.grant(k)
		ck(f.knowledge(i)=="","recipe "+str(i))
		f.craft(i)
	var sword=inv.ritter+1
	var shirt=sword+1
	var ring=sword+2
	ck(inv.have(sword)>0 and inv.have(shirt)>0 and inv.have(ring)>0,"crafted gear")
	ck(c.state.crafted.soul==12 and c.state.crafted.meal==300. and f.beast_scale()>1.,"alchemy, cooking, leather")
	var capacity=inv.capacity()
	inv.equip(shirt)
	inv.equip(sword)
	inv.ring(ring,8)
	ck(inv.capacity()==capacity+24 and g.s.worn.weapon==sword and ring in g.s.rings[8],"gear")
	g.classes.assign(5,1)
	c.snapshot(1)
	inv.unring(8,0)
	inv.remove(sword)
	g.classes.assign(10,1)
	c.slot_set.bars[19]=-1
	c.choose(105,0,0)
	c.restore(1)
	ck(ring in g.s.rings[8] and g.s.worn.weapon==sword and c.slot_set.bars[19]==1050 and g.classes.slot(1)==5 and c.choice(105,0)==1,"restore set")
	inv.unring(8,0)
	g.s.bag_items.erase(ring)
	c.slot_set.bars[19]=-1
	c.restore(1)
	ck(not ring in g.s.rings[8] and c.slot_set.bars[19]==-1,"reject missing equipment")
	inv.award(ring)
	c.restore(1)
func fusions():
	var f=c.forge
	ck(not f.ready(6),"box")
	g.s.box_lv=1
	g.transition("d10")
	var t=g.units.back()
	for i in 8:
		for j in [1,2]:c.grant(f.LIST[i][j])
		f.discover(i)
		g.battle._restore(t)
		t.recover=100.
		g.a=t.home+Vector2.DOWN*2.
		g.s.mp=g.maxmp()
		ck(c.in_book(1680+i) and c.cast(1680+i),"fusion "+str(i))
		for q in 55:
			g.battle.tick(.07)
			c.tick(.07)
		ck(t.hp<t.maxhp or t.dead,"damage "+str(i))
		await process_frame
func trial():
	var loadout=c.state.loadout.duplicate(true)
	var xp=c.state.xp.duplicate()
	g.transition("aula")
	ck(c.trial() and c.usable(539) and not c.in_book(539),"trial")
	ck(c.assign(539,"bars",0) and c.assign(531,"passives",1),"test slots")
	var mana=g.s.mp
	ck(c.cast(539) and mana==g.s.mp and c.cast(525) and c.state.xp==xp,"test cast")
	g.transition("")
	ck(not c.trial() and c.slot_set==loadout and not c.usable(539) and c.ready(525),"clean exit")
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
	g.optsound=false
	g.saving=true
	c=g.codex
	check_rows()
	use_book()
	work()
	await fusions()
	trial()
	var backup=c.state.duplicate(true)
	g.saving=false
	g.save_game()
	g.to_title()
	await g.begin(-1)
	for k in backup:ck(c.state[k]==backup[k],"reload "+k)
	print("Grimoire checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
