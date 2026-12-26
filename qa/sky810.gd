extends SceneTree
var g
var failures:=0
func _initialize():call_deferred("run")
func ck(value:bool,tag:String):
	if value:return
	printerr("FAIL ",tag)
	failures+=1
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or DisplayServer.get_name()=="headless":
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(0)
	g.optsound=false
	g.show_screen("")
	var refs:={}
	for preset in [3,0,2,1,3,0,3]:
		g.worldbook.set_view(preset)
		g.clockwork.apply()
		await RenderingServer.frame_post_draw
		var active:bool=preset>1
		var id=g.skyenv.sky.get_instance_id()
		if active not in refs:refs[active]=id
		ck(refs[active]==id,"stable sky")
		ck(g.skyenv.sky.sky_material==(g.polish.skydome if active else g.clockwork.sky),"correct shader")
		ck(g.polish.active==active,"profile")
		print("SKY ",preset," sky=",id," material=",g.skyenv.sky.sky_material.get_class())
	ck(refs[true]!=refs[false],"two sky objects")
	g.enter("d2")
	ck(g.skyenv.sky.sky_material==g.clockwork.sky,"indoor")
	g.leave()
	ck(g.skyenv.sky.sky_material==g.polish.skydome,"outdoor")
	await RenderingServer.frame_post_draw
	g.to_title()
	g.queue_free()
	await process_frame
	await process_frame
	print("SKYCHECK failures=",failures)
	quit(1 if failures>0 else 0)
