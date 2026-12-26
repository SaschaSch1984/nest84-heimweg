extends SceneTree
# Test fixture only. Take photographs from the normally restored game's root viewport.
var g
var start_m:float
func _initialize():call_deferred("run")
func fail(why):
	printerr("FAIL ",why)
	quit(2)

func make_save():
	if not g.inspect_slot(1).is_empty():return fail("Testprofil ist belegt.")
	await g.begin(0)
	g.show_screen("")
	g.s.theo_found=true
	g.s.paw_step=3
	g.theo.visible=true
	g.hound.init_save()
	g.hound.spawn()
	g.ost.enter(g,start_m,0.,1,false)
	if not g.save_game():return fail("Speichern")
	var s=g.inspect_slot(1)
	var r=s.get("ost816",{})
	if r.get("v")!=1 or absf(r.get("d",-1.)-start_m)>.001 or r.get("home")!=Vector2(0,40) or r.get("direction")!=1 or r.get("side")!=0. or s.get("pos")!=Vector2(826,-147) or not s.get("theo_found",false):
		return fail("Prüfdaten")
	print("FIXTURE pid=",OS.get_process_id()," d=",r.d," SHA256=",FileAccess.get_sha256(g.FILE))
	quit()

func take(folder,frame):
	var name="Ost_%.3f_%04d.png"%[start_m,frame]
	var pic=root.get_texture().get_image()
	if pic==null or pic.is_empty() or pic.save_png(folder.path_join(name))!=OK:return false
	print("PNG ",name," px=",pic.get_size()," d=",g.ost.d," Held=",g.hero.position," Theo=",g.theo.position)
	return true

func render(folder):
	if DisplayServer.get_name()=="headless" or not FileAccess.file_exists(g.FILE):return fail("GL-Fenster und Teststand erforderlich.")
	print("RESTORE pid=",OS.get_process_id()," SHA256=",FileAccess.get_sha256(g.FILE)," GPU=",RenderingServer.get_video_adapter_name())
	await g.begin(-1)
	if not g.ost.active or absf(g.ost.d-start_m)>.001 or g.ost.auto or not g.s.theo_found or g.hound.away() or not g.theo.visible:
		return fail("Geladene Station oder Theo")
	g.hud.rose.mode=0
	g.hud.photo=OS.get_environment("OST_PHOTO")=="1"
	g.hud.queue_redraw()
	g.set_process(true)
	var frames=clampi(OS.get_environment("OST_FRAMES").to_int(),0,1800)
	var count=clampi(OS.get_environment("OST_BILDER").to_int(),1,3)
	var at=[frames] if count==1 else ([0,frames] if count==2 else [0,frames>>1,frames])
	# Wait for the real frame, then let Godot drive _process with its own delta.
	await process_frame
	await RenderingServer.frame_post_draw
	if 0 in at and not take(folder,0):return fail("PNG 0")
	if frames>0:g.ost.key(g,KEY_G)
	var moving=0
	for i in range(1,frames+1):
		var prior=g.ost.d
		await process_frame
		await RenderingServer.frame_post_draw
		if g.menu!="" or not g.ost.active or g.hound.away() or not g.theo.visible or not g.ost.loader.failures.is_empty():return fail("Unterbrochene Fahrt")
		if absf(prior-g.ost.d)>.00001:moving+=1
		if i in at and not take(folder,i):return fail("PNG "+str(i))
	if frames>0 and moving==0:return fail("Keine Bewegung")
	print("RENDER frames=",frames," moving=",moving," start=",start_m," end=",g.ost.d," waits=",g.ost.wait_frames)
	quit()

func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	var args=OS.get_cmdline_user_args()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or args.size()!=2:
		return fail("Isoliertes XDG-Testverzeichnis erforderlich.")
	var raw=OS.get_environment("OST_D")
	if not raw.is_valid_float():return fail("Station")
	start_m=raw.to_float()
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.choose_slot(1)
	if not is_finite(start_m) or start_m<0. or start_m>g.ost.END:return fail("Station außerhalb der Oststraße")
	if args[0]=="seed":await make_save()
	elif args[0]=="render":await render(args[1])
	else:fail("Unbekannte Phase")
