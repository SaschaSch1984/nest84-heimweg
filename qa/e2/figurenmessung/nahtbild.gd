extends SceneTree
const Actor=preload("res://actors.gd")
const People=preload("res://figures813/people.gd")
const Weather=preload("res://sky.gd")
const FRAMES=120
var world=Node3D.new()
var light=DirectionalLight3D.new()
var skyenv=Environment.new()
var hero=Node3D.new()
var cam=Camera3D.new()
var room=""
var a=Vector2.ZERO
var s={"tempo":60,"weather_epoch":0.0,"hour":9.0,"day":1,"weather":0,"shadow":false}
var weather=Weather.new()
var worldbook
var life86
var polish
var base=Node3D.new()
var cast=[]
var axis
var right
var gate
var results=OS.get_environment("RESULTS")
var err=0
var rows=[]
var delta_rows=[]
var toggles=0
func _initialize():call_deferred("run")
func depart(_hours):pass
func arrive():pass
func winter():return false
class Switch:
	var enabled=true
	func apply():pass
func v3(p,y):return Vector3(p.x,y,p.y)
func flat(p):return Vector2(p.x,p.z)
func solid(c):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=c
	if c.a<1.:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat
func rss(key):
	var f=FileAccess.open("/proc/self/status",FileAccess.READ)
	if not f:return -1.
	for i in 55:
		var ln=f.get_line()
		if ln.begins_with(key+":"):return float(ln.split(":")[1].strip_edges().split(" ")[0])/1024.
	return -1.
func ck(value,msg):
	if not value:
		printerr("FAIL ",msg)
		err+=1
func set_actors(n):
	for who in cast:
		who.style.detach()
		who.model.free()
	cast.clear()
	for i in n:
		var model=Actor.new()
		world.add_child(model)
		model.setup("man")
		model.clock=float(i%4)*.123
		model.look_at(model.position-axis,Vector3.UP)
		cast.append({"model":model,"style":People.new()})
func show_frame(step):
	var t=step/float(FRAMES-1)
	var line=lerpf(-12.,12.,1.-absf(2.*t-1.))
	a=Vector2(axis.x,axis.z)*line
	cam.position=axis*line+Vector3.UP*2.35
	cam.look_at(axis*(line+9.)+Vector3.UP*1.1,Vector3.UP)
	hero.position=axis*line
	var wet=step>=FRAMES/3 and step<2*FRAMES/3
	if wet!=bool(s.weather):
		s.weather=1 if wet else 0
		weather.apply()
		toggles+=1
	weather.tick(1./30.)
	ck(weather.rain.visible==wet,"rain")
	for i in cast.size():
		var pair=cast[i]
		var m=pair.model
		var col=[-.72,.72,-1.96,1.96][i%4]
		var row=floori(i/4.)
		m.position=axis*(line+6.+2.45*row+absf(col)*.48)+right*col+Vector3.UP*.015
		m.rotation.y=atan2(axis.x,axis.z)
		m.pose(1./30.,true,0.)
		pair.style.update(m,1./30.,{"id":"man","action":"walk","lod":0})
func run():
	gate=OS.get_cmdline_user_args()[0]
	seed(26012026)
	var row=JSON.parse_string(FileAccess.get_file_as_string("res://gates.json"))[gate]
	axis=Vector3(row.normal[0],0.,row.normal[1])
	right=axis.cross(Vector3.UP)
	worldbook=self
	life86=self
	polish=Switch.new()
	root.add_child(world)
	world.add_child(hero)
	world.add_child(cam)
	world.add_child(light)
	skyenv.background_mode=Environment.BG_SKY
	skyenv.sky=Sky.new()
	skyenv.sky.sky_material=ProceduralSkyMaterial.new()
	skyenv.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment=skyenv
	cam.current=true
	cam.far=320.
	weather.g=self
	weather.setup()
	weather.apply()
	Engine.max_fps=0
	print("RENDER ",RenderingServer.get_video_adapter_name()," driver ",RenderingServer.get_current_rendering_driver_name()," viewport ",root.size," CPU ",OS.get_processor_name()," rss ",rss("VmRSS"))
	await RenderingServer.frame_post_draw
	var at=Time.get_ticks_usec()
	world.add_child(base)
	for record in row.cells:
		var node=load(record[3]).instantiate()
		node.position+=Vector3(record[0],record[1],record[2])
		base.add_child(node)
	var load_us=Time.get_ticks_usec()-at
	print("SETUP ",gate," cells ",base.get_child_count()," ms ",load_us/1000.," RSS ",rss("VmRSS"))
	var planes=[]
	for n in [int(OS.get_cmdline_user_args()[1])]:
		var start=Time.get_ticks_usec()
		set_actors(n)
		var init=Time.get_ticks_usec()-start
		for pass_id in 2:
			var elapsed=[]
			var last=Time.get_ticks_usec()
			for i in FRAMES:
				show_frame(i)
				await RenderingServer.frame_post_draw
				var now=Time.get_ticks_usec()
				var delta=(now-last)/1000.
				last=now
				elapsed.append(delta)
				delta_rows.append([gate,n,pass_id+1,i+1,s.weather,delta])
			var ordered=elapsed.duplicate()
			ordered.sort()
			var stats=[gate,n,pass_id+1,FRAMES,elapsed[0],elapsed.reduce(func(x,y):return x+y)/FRAMES,ordered[ceili(.95*FRAMES)-1],ordered[-1],rss("VmRSS"),rss("VmHWM"),load_us/1000. if pass_id==0 else 0.,init/1000. if pass_id==0 else 0.]
			print("RESULT ",stats)
			rows.append(stats)
			await RenderingServer.frame_post_draw
		if n>0:
			for sample in [30,60]:
				show_frame(sample)
				await RenderingServer.frame_post_draw
				var shot=root.get_texture().get_image()
				ck(shot.save_png(results.path_join("%s_%s_%s.png"%[gate,n,s.weather]))==OK,"save")
			show_frame(0)
			await RenderingServer.frame_post_draw
	for j in range(-120,121):
		var pos=axis*(j*.12)
		var hit=world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP,pos-Vector3.UP))
		if not hit.is_empty() and absf(hit.position.y)<.2:planes.append(j)
	print("FLOOR ",planes.size()," /241, weather switches ",toggles)
	var out=FileAccess.open(results.path_join(gate+"_"+OS.get_cmdline_user_args()[1]+".json"),FileAccess.WRITE)
	out.store_string(JSON.stringify({"summary":rows,"frames":delta_rows,"ray_hits":planes.size(),"changes":toggles}))
	out.close()
	set_actors(0)
	world.free()
	weather.g=null
	quit(1 if err>0 else 0)
