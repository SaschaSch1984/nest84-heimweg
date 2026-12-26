extends SceneTree
# An isolated outdoor session. Rendering-specific checks also run in the photo reel.
var g
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(0)
	g.optsound=false
	g.show_screen("")
	var p=g.polish
	var tr=p.tracks
	var light=p.beacon
	var sizes=[]
	for v in [3,0,1,2,3,2]:
		g.worldbook.set_view(v)
		ck(p.active==(v>1),"profile "+str(v))
		ck(p.lens.visible==(v>1),"camera quad")
		ck(g.light.shadow_enabled==(v>0),"shadow")
		ck(p.waters.size()==6,"river, harbor and four lakes")
		var streams=0
		var basins=0
		for surface in p.waters:
			if surface.get_shader_parameter("running")>.5:
				streams+=1
				if surface.get_shader_parameter("lake")==Vector2(-123,24):basins+=1
		ck(streams==2 and basins==1,"one harbor shares the river current")
		for pair in p.surfaces:
			ck(pair[0].material_override==pair[2 if v>1 else 1],"restore "+str(pair[0].name))
		if v>1:sizes.append(g.world.get_child_count())
	ck(sizes.min()==sizes.max(),"no duplicate scenes")
	g.s.hour=17.57
	g.worldbook.d.winter=0
	g.s.weather=1
	g.clockwork.apply()
	var state=p.surface_state()
	ck(state.mud==1. and state.snow==0. and state.wetness==1.,"rain")
	state.wetness=7.
	ck(p.surface_state().wetness==1.,"copy")
	ck(p.surface_state(true).indoors and p.surface_state(true).wetness==0.,"roof")
	for m in p.waters:ck(m.get_shader_parameter("rain")==1.,"water response")
	ck(not g.s.theo_found,"fresh profile")
	g.hud.joy_vec=Vector2.UP
	for i in 12:g._process(.05)
	ck(tr.index>0,"steps")
	ck(tr.planted[0]==tr.index and tr.planted[1]==0,"no dog prints")
	g.s.weather=0
	g.clockwork.apply()
	ck(tr.batch.visible_instance_count==0,"dries")
	g.worldbook.d.winter=1
	g.s.weather=1
	g.s.theo_found=true
	g.theo.visible=true
	g.s.paw_step=3
	g.clockwork.apply()
	ck(p.surface_state().snow==1. and p.surface_state().wetness==0.,"snow")
	for i in 28:g._process(.05)
	ck(tr.planted[0]>0 and tr.planted[1]>0 and tr.planted[0]+tr.planted[1]==tr.index,"both tracks")
	# The dummy rendering server returns identity transforms and default colours.
	if DisplayServer.get_name()!="headless":
		var paws=0
		for i in tr.index:
			if tr.batch.get_instance_custom_data(i).g>.5:paws+=1
			ck(tr.batch.get_instance_transform(i).origin.z>20.,"GPU location")
		ck(paws==tr.planted[1],"GPU paw count")
	for i in 120:tr._step(0,g.a+Vector2.UP,g.a,.755)
	ck(tr.batch.visible_instance_count==80 and tr.batch.instance_count==80,"bounded")
	g.worldbook.set_view(0)
	ck(not tr.layer.visible and tr.batch.visible_instance_count==0,"simplified")
	g.worldbook.set_view(3)
	g.s.hour=19.2
	g.a=Vector2(435,150)
	g.clockwork.apply()
	ck(light.pattern==-1 and not light.fixtures[-1].visible,"unmet")
	var memory=g.lives.path(5)
	for decision in [0,1]:
		memory.answers=[decision]
		g.clockwork.apply()
		for t in [.37,1.37,2.37] if decision==0 else [.44,1.1,2.0]:ck(light.pulse(t)>.8,"on")
		ck((light.pulse(.891)>.5)==(decision==1),"distinct answer")
		ck(light.pulse(4.0)==0.,"break")
		ck(not light.fixtures[-1].visible,"no reply")
	memory.done=true
	g.clockwork.apply()
	for f in light.fixtures:ck(f.visible,"last watch")
	g.s.hour=12.
	g.clockwork.apply()
	for f in light.fixtures:ck(not f.visible,"no daylight beam")
	g.s.hour=20.
	g.enter("d2")
	ck(not p.active and not p.lens.visible and p.surface_state().indoors,"underground")
	for f in light.fixtures:ck(not f.visible,"no indoor beam")
	g.leave()
	ck(p.active and tr.index==0,"return")
	print("Licht, Wetter und Spuren ",checks," checks, failures ",failures)
	p=null
	tr=null
	light=null
	# Let SceneTree tear down the world with its viewport, just as on normal exit.
	for i in 3:await process_frame
	quit(1 if failures else 0)
