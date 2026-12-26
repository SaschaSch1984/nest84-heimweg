extends SceneTree
var g
var dir=OS.get_environment("SHOTS")
var failures=0
func ck(value,label):
	if not value:
		failures+=1
		print("FAIL ",label)
func _initialize():call_deferred("run")
func shot(n):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if dir!="":root.get_texture().get_image().save_png(dir+"/"+n+".png")
	print(n," mode=",g.polish.active," camera=",g.cam.global_transform," time=",g.s.hour," weather=",g.s.weather)
func frame(at,focus,hr,weather=0,zoom=4.35,elev=.17):
	g.show_screen("")
	g.hud.photo=true
	g.s.hour=hr
	g.s.weather=weather
	g.a=at
	g.yaw=g.angle(at.direction_to(focus))
	g.elev=elev
	g.face=at.direction_to(focus)
	g.hero.rotation.y=g.yaw
	g.zoom=zoom
	g.msgtime=0.
	g.last_stream=-1.
	g.update_cam(.1,true)
	g._process(.05)
	g.s.hour=hr
	g.clockwork.apply()
func switch():
	var e=InputEventKey.new()
	e.keycode=KEY_F8
	e.pressed=true
	g.hud._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(2)
		return
	g.creating=[1,0,0,1]
	await g.begin(0)
	g.set_process(false)
	switch()
	var msaa=root.msaa_3d
	frame(Vector2(-.82,33.2),Vector2(.6,0),16.7)
	ck(not g.theo.visible and not g.polish.active and g.inv.variant("cloak")==1,"initial")
	var cam=g.cam.global_transform
	await shot("Klassisch")
	switch()
	ck(g.polish.active and g.polish.built and not g.theo.visible,"graphics on")
	await shot("Details")
	ck(g.s.hour==16.7 and g.cam.global_transform==cam,"same shot")
	frame(Vector2(0,39),Vector2(-1,0),10.5,0,4.4,.175)
	await shot("Weg")
	switch()
	await shot("Alt")
	ck(not g.polish.active and root.msaa_3d==msaa,"profile restored")
	switch()
	g.inv.equip(g.inv.find("head",2))
	frame(Vector2(0,30),Vector2(2,0),22.,3)
	ck(g.clockwork.rain.visible,"storm")
	await shot("Nacht")
	g.enter("gilde")
	ck(not g.polish.active and root.msaa_3d==msaa,"indoors")
	await shot("Gilde")
	g.leave()
	g.inv.remove(g.s.worn.head)
	g.s.shadow=false
	frame(Vector2(0,30),Vector2(0,-5),11.,2)
	ck(g.polish.active and not g.light.shadow_enabled,"no shadows")
	await shot("Nebel")
	g.hud.photo=false
	g.show_screen("pause")
	await shot("Pause")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.polish.active and not g.s.theo_found and not g.theo.visible,"saved on")
	g.to_title()
	g.choose_slot(2)
	await g.begin(0)
	ck(g.polish.active and not g.theo.visible,"slot reset")
	print("Licht failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)

