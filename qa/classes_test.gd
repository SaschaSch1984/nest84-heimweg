extends SceneTree
# End-to-end test of the two active combat classes, independent of Q.
var g
var b
var c
var titan
var checks=0
var failures=0
var arts=0
var trees=0
var fields=0
func _initialize():call_deferred("run")
func ck(ok,name):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",name)

func setup_cast():
	b._restore(titan)
	titan.recover=100.
	g.a=titan.home+Vector2.DOWN*2.
	g.s.hp=roundi(g.maxhp()*.33)
	g.s.mp=g.maxmp()
	b.art_cd=[0.,0.]
	b.haste=0.
	b.blessings=0
	b.shield=0.
	b.mirror=0.
	b.hidden=0.
	b.restore_mp=0.
	b.dashcd=1.
	c.reset_chain()
func resolve_cast():
	for tick in 136:b.tick(.10)
	ck(b.jobs.is_empty() and b.spirits.is_empty(),"temporary effects expire")

func base_arts():
	ck(c.slot(0)==0 and c.slot(1)==-1 and not c.cast(1),"empty second slot")
	ck(not c.assign(0,1) and not c.assign(16,0) and not c.cast(-1),"invalid slot changes")
	setup_cast()
	g.s.mp=0
	ck(not c.cast(0) and b.art_cd[0]==0.,"out of mana")
	g.s.mp=g.maxmp()
	g.show_screen("classes")
	ck(not c.cast(0),"paused")
	g.show_screen("")
	var names={}
	for id in 16:
		c.assign(id,0)
		setup_cast()
		var art=c.BOOK[id][1]
		var hp=g.s.hp
		names[art]=true
		ck(c.cast(0),art+" available")
		ck(b.art_cd[0]==c.Book.CD[id] and g.s.mp==g.maxmp()-c.Book.MANA[id],art+" cost")
		ck(not c.cast(0) and g.s.mp==g.maxmp()-c.Book.MANA[id],art+" cannot repeat")
		ck(b.link_time==0. and not c.chain_for(id),art+" solo")
		match id:
			0:ck(b.jobs.size()==1 and titan.hp<titan.maxhp,"two-part strike")
			1:
				ck(b.spirits.size()==2,"pack")
				for k in 6:b.tick(.08)
				ck(b.spirits[0].p.distance_to(b.spirits[1].p)>1.3,"flank the target on both sides")
			2:ck(titan.hp<titan.maxhp,"arrows")
			3:ck(b.shield>=5. and g.s.hp>hp,"light shield")
			4:ck(b.haste>=3.,"breath")
			5:ck(titan.rooted>0. and g.s.hp>hp,"drain")
			6:ck(g.s.hp>hp,"healing")
			7:ck(b.hidden>=1.4,"stealth")
			8:ck(titan.hp<titan.maxhp,"lance")
			9:ck(titan.fragile>0. and b.jobs.size()==1,"vial")
			10:ck(titan.hp==titan.maxhp and b.jobs.size()==1,"delayed meteor")
			11:ck(b.dashcd==0. and b.jobs.size()==4,"flurry")
			12:ck(b.restore_mp>0. and b.jobs.size()==6,"song")
			13:ck(titan.rooted>0. and b.jobs.size()==6,"grove")
			14:ck(titan.fragile>0. and b.spirits.size()==1,"hunt")
			15:ck(b.hidden>0. and b.jobs.size()==3,"seals")
		resolve_cast()
		ck(titan.hp>0 and titan.hp<titan.maxhp,art+" hits boss")
		arts+=1
		await process_frame
	ck(names.size()==16,"distinct class arts")

func combos():
	c.assign(4,0)
	setup_cast()
	c.cast(0)
	var solo=titan.maxhp-titan.hp
	resolve_cast()
	for first in 4:
		c.assign(first,0)
		c.assign(4,1)
		setup_cast()
		ck(c.cast(0) and c.chain_for(4) and not c.chain_for(first) and is_equal_approx(b.link_time,5.),"start chain "+str(first))
		var enemy=titan.hp
		var hp=g.s.hp
		var mp=g.s.mp
		ck(c.cast(1) and c.chain_for(first),"complete chain "+str(first))
		match c.BOOK[first][3]:
			0:ck(enemy-titan.hp>solo*1.25,"melee bonus damage")
			1:ck(is_equal_approx(b.art_cd[1],c.Book.CD[4]*.65),"hunt cooldown reduction")
			2:ck(mp-g.s.mp==c.Book.MANA[4]-8,"arcane discount")
			3:ck(g.s.hp>hp,"protection heal")
		c.recharge_arts(5.1,b)
		ck(not c.chain_for(first),"chain expires")
		resolve_cast()
	setup_cast()
	ck(c.cast(0) and c.assign(4,0) and c.slot(1)==3 and c.slot(0)==4,"swap slots")
	ck(b.link_time==0. and not c.chain_for(4) and not c.cast(0),"swap breaks chain but preserves cooldown")
	ck(c.assign(4,1) and c.slot(0)==3 and c.slot(1)==4,"swap from secondary")
	c.unpair()
	ck(c.slot(1)==-1 and not c.active(4),"remove secondary")
	resolve_cast()

func leveling():
	c.assign(0,0)
	c.assign(9,1)
	var q=g.s.build.duplicate()
	var lp=g.s.lp
	ck(c.left(0)==2 and not c.learn(0,0,1),"must start at root")
	ck(c.learn(0,1,0) and c.selected(0)==1 and c.element(0)==c.branch(0)[1],"first branch selection")
	ck(c.learn(0,1,1) and not c.learn(0,1,1) and not c.learn(0,1,2) and c.left(0)==0,"point budget")
	ck(c.refund(0,1)==2 and c.weights.is_empty() and c.left(0)==2,"full refund")
	g.gain(1,0)
	ck(c.training(0).xp==1 and c.training(9).xp==0 and c.training(9).remain==1,"odd secondary XP")
	g.gain(17,0)
	ck(c.training(0).level==2 and c.training(9).xp==9 and c.left(0)==4,"XP split")
	g.gain(18,0)
	ck(c.training(9).level==2 and c.training(9).xp==0 and c.training(0).xp==18,"second level")
	ck(9 in g.s.known[0] and c.BOOK[9][4] in g.s.known[1] and lp==g.s.lp,"Q unlocks freely")
	c.assign(10,0)
	c.unpair()
	c.award(1)
	ck(c.training(0).xp==18 and c.training(9).xp==0 and c.training(10).xp==1,"inactive tracks retain XP")
	ck(g.s.build==q and g.s.rank==0,"Q and guild rank remain independent")

func every_branch():
	var names={}
	var keys={}
	for id in 16:
		c.assign(id,0)
		c.award(999999)
		ck(c.training(id).level==c.MAX and c.left(id)==112 and c.training(id).xp==0,"max class "+str(id))
		ck(c.BOOK[id][5].size()==7,"branches "+str(id))
		for j in 7:
			var data=c.tree(id,j)
			var title=c.BOOK[id][5][j][0]
			names[title]=true
			ck(data.size()==16 and data.front()=="root" and data.back()=="master",title+" endpoints")
			ck(c.activate(id,j) and not c.mastered(id) and c.weights.is_empty(),title+" fresh")
			ck(not c.learn(id,j,15),title+" no shortcut")
			var seen={}
			for n in 16:
				ck(c.available(id,j,n) and c.learn(id,j,n) and c.is_trained(id,j,n) and not c.available(id,j,n),title+" node "+str(n))
				if n>0 and n<15:
					var tag=data[n]
					ck(tag in c.Book.EFFECT and tag not in seen and c.amount(tag)==1,title+" active "+tag)
					seen[tag]=true
					keys[tag]=true
				fields+=1
			ck(c.label(id)==title and c.mastered(id) and c.element(id)==c.branch(id)[1] and c.weights.size()==14,title+" final")
			trees+=1
		ck(c.left(id)==0 and c.spent(id)==112,"full tree budget")
	ck(names.size()==112 and keys.size()==c.Book.EFFECT.size(),"112 distinct branches and all passives")
	ck(not c.learn(16,0,0) and not c.learn(0,7,0) and not c.learn(0,0,16),"invalid field")

func mastery():
	c.assign(10,0)
	c.activate(10,2)
	setup_cast()
	ck(c.cast(0),"Blitzmagier")
	ck(b.jobs.size()==2 and b.jobs[0].kind=="meteor" and b.jobs[1].kind=="circle" and b.jobs[0].wait<b.jobs[1].wait,"aftershock follows delayed meteor")
	resolve_cast()
	await process_frame
	c.assign(0,0)
	for j in 7:
		c.activate(0,j)
		setup_cast()
		var hp=g.s.hp
		var mana=g.maxmp()-c.mana(0)
		ck(c.cast(0),"master cast "+str(j))
		match c.branch(0)[2]:
			0:ck(b.blessings==3,"weapon blessing")
			1:ck(b.haste>=5. and b.dashcd==0.,"wing step")
			2:ck(b.jobs.size()==2,"aftershock")
			3:ck(g.s.mp==minf(g.maxmp(),mana+12.) and b.restore_mp>0.,"aether")
			4:ck(b.shield>=4. and b.mirror>=3.,"fortress")
			5:ck(g.s.hp>hp,"morning dew")
			6:ck(b.spirits.size()==1,"hunter companion")
		resolve_cast()
		await process_frame
	c.assign(1,1)
	c.activate(1,6)
	ck(c.amount("bite")==2 and c.amount("conjure")==2,"stacked talents")
	ck(c.refund(0,6)==16 and c.left(0)==16 and c.amount("bite")==1 and c.is_trained(0,5,15),"refund only one branch")
	c.activate(0,1)
	ck(c.mastered(0) and c.amount("bite")==1,"switch to earlier branch")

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
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.transition("d10")
	g.saving=true # Do not write to disk 1792 times. Save the finished trees below.
	b=g.battle
	c=g.classes
	titan=g.units.back()
	ck(titan.id=="titan","target")
	await base_arts()
	combos()
	leveling()
	every_branch()
	await mastery()
	c.award(1)
	var expected=c.state.duplicate(true)
	var perks=c.weights.duplicate(true)
	var known=g.s.known.duplicate(true)
	g.saving=false
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(c.state==expected and c.weights==perks and g.s.known==known,"all trees, enrolled classes and Q unlocks reload")
	ck(c.left(0)==16 and c.mastered(0) and c.spent(1)==112 and g.s.rank==0,"reload budget")
	print("Class checks ",checks," failures ",failures," arts ",arts," branches ",trees," fields ",fields)
	for player in g.soundbanks:player.stop()
	await create_timer(.24).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
