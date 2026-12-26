extends SceneTree
# Confirm that form selection is shared by the tree, the spellbook and reload.
var g
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func a(id):g.hud.action("tree88:"+id)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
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
	var c=g.codex
	var u=g.hud.tree88
	for id in [105,1050,525]:c.grant(id)
	a("skill:105")
	a("mode:4")
	ck(u.mode==4 and u.sid==105 and u.preview==1,"tree to evolution")
	a("switch:1")
	ck(c.evo.active(105)==0,"locked")
	a("partner:1050")
	ck(u.mode==0 and u.sid==1050,"ingredient")
	a("return")
	ck(u.mode==4 and u.sid==105 and u.preview==1,"back")
	a("dev")
	ck(g.menu=="codex" and c.ui.sid==105 and c.ui.tab==1,"grimoire")
	a("forms:105")
	ck(g.menu=="tree88" and u.mode==4,"return to tree")
	g.show_screen("")
	for pair in 8:
		if pair==3:
			a("forms:105")
			a("peek:1")
			a("switch:1")
			ck(c.evo.active(105)==1 and c.evo.title(105)=="Glutwolf","reached form")
			g.show_screen("")
		for id in [105,1050 if pair<3 else 525]:
			g.s.mp=g.maxmp()
			c.cooldowns.erase(id)
			ck(c.cast(id),"cast "+str(id)+" in "+str(pair))
	a("forms:105")
	a("peek:4")
	a("switch:4")
	ck(c.evo.active(105)==4 and c.evo.title(105)=="Untoter Höllenwolf","final form")
	var slots=c.slot_set.bars.duplicate()
	g.save_game()
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	a("forms:105")
	ck(u.preview==4 and c.evo.active(105)==4 and c.slot_set.bars==slots,"reload")
	a("switch:0")
	ck(c.evo.active(105)==0 and c.evo.count_ready(105)>=2,"restore default")
	a("switch:4")
	ck(c.evo.active(105)==4,"reselect unlocked")
	print("Evolution UI checks ",checks," failures ",failures)
	for bank in g.soundbanks:bank.stop()
	await create_timer(.2).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
