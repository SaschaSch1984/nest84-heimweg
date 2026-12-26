extends SceneTree
# Isolated full-resolution render & click test. SHOTS is an optional directory.
var g
var h
var failed=0
func _initialize():call_deferred("run")
func ck(ok,label):
	if not ok:
		printerr("FAIL ",label)
		failed+=1
	return ok
func shot(label):
	g.msgtime=0.
	h.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var dir=OS.get_environment("SHOTS")
	if dir!="":ck(root.get_texture().get_image().save_png(dir.path_join(label+".png"))==OK,label)
func click(action):
	for target in h.hot:
		if target[1]==action:
			h.down(-1,target[0].get_center())
			h.up(-1)
			return
	ck(false,"missing "+action)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or DisplayServer.get_name()=="headless" or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	seed(72)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	h=g.hud
	g.set_process(false)
	g.show_screen("choose")
	h.school.enter(h,true)
	h.school.act("cl:pick:5")
	await shot("Nekromant812")
	h.school.act("cl:pick:2")
	await shot("Waldlaeufer812")
	g.new_name="Sascha"
	await g.begin(2)
	g.optsound=false
	g.show_screen("")
	g.s.weather=0
	g.s.hour=9.
	g.clockwork.apply()
	g.track="mira"
	g.playtime=70.
	h.rose.mode=0
	for i in 2:
		g._process(.02)
		await process_frame
	g.update_cam(.01,true)
	await shot("Start812")
	# A deliberately staged encounter for reproducible UI checks, not a random spawn.
	g.a=Vector2(0,104)
	g.face=Vector2.UP
	g.elev=.16
	g.yaw=0.
	g.zoom=4.9
	g.hero.position=g.v3(g.a)
	g.hero.rotation.y=g.angle(g.face)
	for test_seed in 200:
		if g.battle.Threat.pick(g.battle.Threat.profile("hw048"),test_seed,str(g.a+Vector2.UP*6.75),"hw048")=="Blutdurst":
			g.s.wild_seed=test_seed
			break
	g._process(.02)
	g.update_cam(.01,true)
	var id="hw048"
	h.fauna.selected=id
	h.fauna.open(h)
	await process_frame
	await shot("Bestiarium812")
	h.back()
	g.wild86.lure(id)
	var u=g.units.back()
	ck(u.get("lured",false),"bait")
	print("Lure ",u.id," ",u.gift812," ",u.p," = ",u.ob.position," cam ",g.cam.position," hero ",g.hero.position," world ",g.a," visible ",u.ob.visible)
	g.update_cam(.01,true)
	g.yaw=-.73
	g.elev=.30
	g.zoom=5.7
	g.update_cam(.01,true)
	await shot("Rang812")
	# Low side camera to see both models without an overlapping silhouette.
	g.cam.position=g.hero.position+Vector3(-5.3,1.4,1.9)
	g.cam.look_at(g.hero.position.lerp(u.ob.position,.47)+Vector3.UP*1.35)
	await shot("Blutdurst812")
	g.battle._warn(u)
	await shot("Schmelzatem812")
	g.started=false
	g.queue_free()
	await process_frame
	print("SHOW812 failures=",failed)
	quit(int(failed>0))
