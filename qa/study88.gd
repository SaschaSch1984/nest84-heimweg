extends SceneTree
# Run only with an isolated user directory. The test saves to slot one.
var g
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func a(cmd):g.hud.action("tree88:"+cmd)
func key(code,ctrl=false,unicode=0):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	e.ctrl_pressed=ctrl
	e.unicode=unicode
	g.hud._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		printerr("Run only with XDG_DATA_HOME set to an unused directory below /tmp/")
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	var s=g.study88
	var c=g.classes
	var b=g.codex
	var u=g.hud.tree88
	ck(c.slot(0)==1 and c.assign(2,1),"pair ranger")
	key(KEY_TAB)
	ck(g.menu=="tree88","TAB opens")
	key(KEY_F,true)
	ck(u.typing and u.mode==1,"search")
	for ch in "WoLf":key(ch.to_upper().unicode_at(0),false,ch.unicode_at(0))
	ck(u.query=="WoLf" and 1681 in u.results,"key search")
	key(KEY_ESCAPE)
	ck(g.menu=="tree88" and not u.typing,"escape stops text entry")
	key(KEY_TAB)
	ck(g.menu=="","TAB closes")
	ck(s.list_for("",0).size()==1688,"complete index")
	ck(s.list_for("WoLf",0)==s.list_for("wolf",0),"mixed case")
	ck(539 in s.list_for("graeber TotenfÜrst",0),"name and class with umlauts")
	ck(1681 in s.list_for("nebelwoelfe Kettenblitz",4),"ingredients")
	ck(539 not in s.list_for("",1) and 105 in s.list_for("",2),"available/learned filter")
	ck(not s.plan_fusion(2) and s.missing_parts(1681)==[1081],"missing ingredients")
	a("skill:1680")
	a("parts")
	ck(s.data.goals==[1050,1380] and not s.plan_fusion(1680),"plan both ingredients once")
	ck(s.toggle(1050) and s.toggle(1380),"empty plan")
	a("skill:539")
	a("favorite")
	ck(539 in s.list_for("",3),"favorite")
	a("target")
	ck(s.study_target()==539 and s.data.goals==[539],"track mastery")
	g.gain(3,0)
	ck(c.training(5).xp==0 and s.data.carry[5]==3,"carry")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	ck(s.data.goals==[539] and s.data.carry.get(5)==3 and 539 in b.state.favorite,"reload")
	g.gain(1,0)
	ck(c.training(1).xp==4 and c.training(2).xp==2 and c.training(5).xp==1,"4:2:1")
	g.gain(68,0)
	ck(c.training(5).level==2 and c.training(5).xp==0,"threshold")
	ck(not b.in_book(539) and not c.is_trained(5,0,0),"no auto spending")
	a("skill:527")
	a("element")
	ck(not c.is_trained(5,0,0) and u.confirm,"confirm first")
	a("element")
	ck(c.is_trained(5,0,0) and s.learnable(527),"element")
	a("learn")
	a("equip")
	ck(b.in_book(527) and 527 in b.slot_set.bars and not s.equip(527),"learn then equip")
	g.show_screen("")
	ck(b.cast(527),"use outside both classes")
	ck(c.slot(0)==1 and c.slot(1)==2,"classes preserved")
	c.assign(5,1)
	ck(s.study_target()==-1,"skip active")
	g.gain(4,0)
	ck(c.training(5).xp==2,"no double counting")
	c.assign(2,1)
	for id in [119,224,329,434]:ck(s.toggle(id),"add "+str(id))
	ck(not s.plan_fusion(1680) and s.data.goals.size()==5,"no partial plan")
	ck(not s.toggle(644) and s.data.goals.size()==5,"queue limit")
	ck(s.prioritize(119) and s.data.goals[0]==119 and s.study_target()==539,"active priority skipped")
	ck(s.prioritize(434) and s.study_target()==434,"prioritize")
	s.earn(7)
	ck(c.training(4).xp==1 and s.data.carry[4]==3,"separate carry")
	ck(s.progress(434)>0. and s.progress(434)<0.1 and s.xp_at(16)==900,"path progress")
	ck(s.toggle(434) and s.study_target()==539 and c.training(4).xp==1,"untrack keeps XP")
	ck(not s.plan_fusion(1680) and 1050 not in s.data.goals,"atomic when only one slot is free")
	g.room="aula"
	b.bind()
	s.earn(72)
	ck(c.training(5).xp==2 and not s.toggle(644) and not s.learn(315) and not s.root(1081),"training room isolation")
	g.room=""
	b.bind()
	s.earn(4000)
	ck(s.learnable(539) and s.hint_target()==539 and s.study_target()==329,"next goal")
	a("mode:2")
	a("node:539")
	a("learn")
	ck(s.progress(539)==1. and b.in_book(539) and u.mode==0 and 539 not in s.data.goals and s.equip(539),"learn mastery")
	ck(s.root(1081) and s.learn(1081) and s.learnable(1681),"unlock lightning")
	ck(s.learn(1681) and b.in_book(105) and b.in_book(1081) and s.equip(1681),"thunder wolf keeps ingredients")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	ck(b.in_book(539) and 1681 in b.slot_set.bars and 527 in b.slot_set.bars and 539 in b.slot_set.bars,"persistent loadout")
	ck(c.slot(0)==1 and c.slot(1)==2 and s.data.goals==[119,224,329],"active slots and plan")
	ck(b.cast(539),"summon necromancer mastery")
	g.s.mp=g.maxmp()
	ck(b.cast(1681),"cast cross-class fusion")
	# In a separate end-game simulation, cover every index at the real level thresholds.
	c.award(10000)
	for i in 16:c.study(i,10000)
	for id in b.SIZE:
		ck(s.learnable(id) or b.in_book(id),"unreachable skill "+str(id))
		b.grant(id)
	g.s.box_lv=1
	for id in range(b.SIZE,b.TOTAL):
		ck(b.in_book(id) or s.learn(id),"unreachable fusion "+str(id))
	s.prune()
	ck(s.data.goals.is_empty() and b.state.known.size()==1688,"all on one character")
	g.s.study88={"goals":[-1,1689,3,3,4,"5"],"carry":{0:7,1:-5,18:3}}
	s.init_save(g)
	ck(s.data.goals==[] and s.data.carry=={0:3,1:0},"sanitize stale entries")
	print("Study88 checks ",checks," failures ",failures)
	for bank in g.soundbanks:bank.stop()
	await create_timer(.2).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
