extends SceneTree
# Stop at first failure. Never write into a player's slot.
var g
var checks=0
var bad=0
func _initialize():call_deferred("run")
func ck(value,msg):
	checks+=1
	if not value:
		printerr("FAIL ",msg)
		bad+=1
func press(k,ctrl=false):
	var e=InputEventKey.new()
	e.keycode=k
	e.ctrl_pressed=ctrl
	e.pressed=true
	g.hud._input(e)
func fingerprint():
	return var_to_bytes([g.s.theo_found,g.s.paw_step,g.s.dog,g.s.hund,g.s.saga.dog])
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if temp.is_empty() or not OS.get_user_data_dir().begins_with(temp+"/") or not "/theo/tmp." in temp:
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.choose_slot(1)
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	await g.begin(0)
	g.show_screen("")
	g.optsound=false
	# Gate-local fixture: normal town spawn at X826, 2 m before the handoff.
	for unlocked in [false,true]:
		g.s.theo_found=unlocked
		g.s.paw_step=3 if unlocked else 0
		g.transition("",Vector2(826,-147),"",g.angle(Vector2.RIGHT))
		if unlocked:
			g.saga.nose.d.pack=2
			g.saga.nose.d.collar=3
			g.saga.nose.d.stage=4
			g.saga.nose.d.day=g.s.day
			g.saga.nose.dress()
			g.hound.d.trip=2
			g.hound.d.clue=1
			var pending=fingerprint()
			press(KEY_K,true)
			ck(g.hound.away() and not g.ost.requested and not g.ost.active,"voluntary walk protected")
			ck(pending==fingerprint(),"no recall")
			g.hound.d.trip=-1
			g.hound.d.clue=0
			g.hound.d.due=0.
			g.hound.d.started=0
			g.hound.d.pets=g.s.day
			g.hound.d.love=23
		var snapshot=fingerprint()
		var id=g.theo.get_instance_id()
		press(KEY_K,true)
		var prev=g.theo.position
		var largest=0.
		for i in 45:
			g._process(.05)
			if unlocked:largest=maxf(largest,prev.distance_to(g.theo.position))
			prev=g.theo.position
			if i%10==0:await physics_frame
		ck(g.ost.active and g.ost.d>2.,"travel start")
		ck(g.theo.visible==unlocked and g.theo.get_instance_id()==id and largest<.6,"no duplicate or jump")
		ck(snapshot==fingerprint(),"entry flags")
		press(KEY_G)
		var at=g.ost.d
		for i in 90:g._process(.05)
		ck(g.ost.d==at and not g.hound.away(),"pause by the gate")
		ck(snapshot==fingerprint(),"stop flags")
		press(KEY_ESCAPE)
		press(KEY_H)
		ck(g.menu=="title" and g.read_slot().has("ost816"),"save and title")
		await g.begin(-1)
		ck(g.ost.active and not g.ost.auto and absf(g.ost.d-at)<.001,"resume")
		ck(snapshot==fingerprint() and g.theo.visible==unlocked,"flags and companion restored")
		id=g.theo.get_instance_id()
		press(KEY_R)
		for i in 80:
			g._process(.05)
			if not g.ost.active:break
		ck(not g.ost.active and not g.s.has("ost816"),"back in city")
		ck(g.theo.get_instance_id()==id and g.theo.visible==unlocked,"same actor")
		ck(not unlocked or (g.dog.distance_to(g.a)<2. and g.saga.nose.decor.get_parent()==g.theo.rig.trunk),"pack still present")
		ck(snapshot==fingerprint(),"return flags")
		print("GATE unlocked=",unlocked," checkpoint=",at," max active dog step=",largest," city=",g.a," failures=",bad)
	print("SCHUTZ ",checks," failures ",bad)
	g.queue_free()
	await process_frame
	quit(1 if bad>0 else 0)
