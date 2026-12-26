extends SceneTree
# Run this same external script on both versions. No frame export during timing.
const N=180
const WARM=72
const DT=1./60.
var g

func _initialize():call_deferred("run")
func stats(rows:Array):
	var data=rows.duplicate()
	data.sort()
	return {"mean":float(data.reduce(func(a,b):return a+b))/N/1000.,
		"p95":data[ceili(.95*N)-1]/1000.,"max":data[-1]/1000.}

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	Engine.max_fps=0
	root.size=Vector2i(1280,720)
	seed(81303)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.hud.photo=true
	g.a=Vector2(-3.21,11.38)
	g.hero.position=g.v3(g.a)
	g.s.day=1
	g.s.tempo=120
	g.route.clear()
	g.track=""
	print("Renderer ",DisplayServer.get_name()," adapter ",RenderingServer.get_video_adapter_name()," driver ",RenderingServer.get_current_rendering_driver_name()," requested ",root.size)
	for scenario in ["day","rain","reduced"]:
		g.s.outdoor_detail=scenario!="reduced"
		g.polish.set_enabled(g.s.outdoor_detail)
		g.s.weather=0 if scenario=="day" else 1
		g.s.weather_epoch=0.
		g.s.hour=9.14
		g.clockwork.apply()
		var script_us=[]
		var total_us=[]
		var draws=[]
		var peak=0
		for i in N+WARM:
			var start=Time.get_ticks_usec()
			g._process(DT)
			var stop=Time.get_ticks_usec()
			var n=g.npcs.bridge811
			g.hero.visible=false
			g.cam.fov=39.
			g.cam.position=g.v3(Vector2(-5.3,n.p.y-2.6),1.31)
			g.cam.look_at(g.v3(Vector2(-1.96,n.p.y+.12),.92))
			await process_frame
			var end=Time.get_ticks_usec()
			if i<WARM:continue
			script_us.append(stop-start)
			total_us.append(end-start)
			if DisplayServer.get_name()!="headless":
				draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)*1000.)
			peak=maxi(peak,OS.get_static_memory_usage())
		var result={"scenario":scenario,"warm":WARM,"n":N,"script_ms":stats(script_us),"loop_ms":stats(total_us),
			"static_peak_MiB":peak/1048576.,"draws":stats(draws) if not draws.is_empty() else null,"final_z":g.npcs.bridge811.p.y}
		result["raw_script_us"]=script_us
		result["raw_loop_us"]=total_us
		print("METRIC ",JSON.stringify(result))
	g.started=false
	g.queue_free()
	await process_frame
	quit(0)
