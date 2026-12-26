extends SceneTree
const Actor=preload("res://actors.gd")
const People=preload("res://figures813/people.gd")
const Weather=preload("res://sky.gd")
const Loader=preload("res://wege_e2/vorlauf.gd")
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
		cast.append({"model":model,"style":People.new()})
const START=300
const SPEED=3
const DIST=START*4
const P14=Vector2(1664.,4462.9917)
var ways=[]
func way(id,name,flip):
	var area=JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/"+id+"/bau/inhalt.json"))
	for r in area.paths:
		if r.id!=name:continue
		var path=[]
		for p in r.points:path.append(Vector2(area.origin_m[0]+p[0],area.origin_m[1]+p[1]))
		if flip:path.reverse()
		ck(path[0].distance_to(P14)<.001,"start")
		ways.append(path)
func point(distance):
	var path=ways[0 if distance<0 else 1]
	var left=absf(distance)
	for i in range(1,path.size()):
		var len1=path[i-1].distance_to(path[i])
		if left<=len1:return path[i-1].lerp(path[i],left/len1)
		left-=len1
	return path[-1]
func height(spot):
	var rel=spot-P14
	var v=Vector3(rel.x,0,rel.y)
	var hit=world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(v+Vector3.UP*64.,v-Vector3.UP*64.))
	if hit.is_empty():return null
	return hit.position.y
func visual(spot,heading,h,wet):
	a=spot-P14
	axis=Vector3(heading.x,0,heading.y)
	right=axis.cross(Vector3.UP)
	hero.position=Vector3(a.x,h,a.y)
	cam.position=hero.position+Vector3.UP*3.1
	cam.look_at(hero.position+axis*11.+Vector3.UP*.8,Vector3.UP)
	if wet!=bool(s.weather):
		s.weather=1 if wet else 0
		weather.apply()
		toggles+=1
	weather.tick(1./30.)
	ck(weather.rain.visible==wet,"rain")
	for i in cast.size():
		var pair=cast[i]
		var m=pair.model
		m.position=hero.position+axis*7.5+right*(-.9 if i==0 else .9)+Vector3.UP*.015
		m.rotation.y=atan2(axis.x,axis.z)
		m.pose(1./30.,true,0.)
		pair.style.update(m,1./30.,{"id":"man","action":"walk","lod":0})
func run():
	var n=int(OS.get_cmdline_user_args()[0])
	way("a05","a05_road_03",true)
	way("a09","a09_e2_weg_0",false)
	ck(ways.size()==2,"points")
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
	base.position=Vector3(-P14.x,-8.,-P14.y)
	world.add_child(base)
	var work=Loader.new(base,["a05","a09"])
	var constructed=Time.get_ticks_usec()
	set_actors(n)
	print("INDEX ms=",(constructed-at)*.001," ACTORS ms=",(Time.get_ticks_usec()-constructed)*.001)
	var spot=point(-START)
	var yr=0.
	var seen={}
	var peaks=0
	var mode=OS.get_cmdline_user_args()[1]
	var warm_us=0
	var holder:Node3D
	var layer=CanvasLayer.new()
	root.add_child(layer)
	var cover=ColorRect.new()
	cover.color=Color.BLACK
	layer.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if mode in ["on","label","rain"]:
		var begin=Time.get_ticks_usec()
		holder=preload("res://wege_e2/warmup_e2.gd").mount(cam,null if mode=="label" else weather.fine_drop)
		if mode=="rain":holder.get_child(0).free()
		warm_us=Time.get_ticks_usec()-begin
	print("WARM_US ",warm_us)
	for k in 2:
		var step=0
		var count=0
		var hold=0
		var initial=0
		var missed=0
		var started=work.total_created
		var freed=work.total_freed
		var times=[]
		var heading=spot.direction_to(point(-START+SPEED))
		var last=Time.get_ticks_usec()
		while step<=DIST:
			if count>1200 or not work.failures.is_empty():
				printerr("FAIL stalled ",work.failures," ",step)
				quit(6)
				return
			var d=START-absf(2*START-step)
			var next=point(d)
			var vel=next.direction_to(point(d+(4 if step<2*START else -4)))
			var b=work.total_created
			var f=work.total_freed
			work.tick(next,vel*90.)
			var blocked=not work.coverage(next)
			if blocked:
				if step==0:initial+=1
				else:hold+=1
			else:
				spot=next
				heading=vel
				var sample=height(spot)
				if sample==null:
					missed+=1
					if missed<=3:print("MISS ",step," ",spot)
				else:yr=sample
			visual(spot,heading,yr,step>=400 and step<800)
			var peak=work.loaded.size()
			peaks=maxi(peaks,peak)
			for id in work.loaded:seen[id]=true
			await RenderingServer.frame_post_draw
			if k==0 and count==1 and is_instance_valid(holder):
				holder.hide()
			if k==0 and step==0 and not blocked:
				ck(not is_instance_valid(holder) or not holder.visible, "sample exposed")
				layer.free()
			var now=Time.get_ticks_usec()
			var delta=(now-last)/1000.
			last=now
			count+=1
			times.append(delta)
			delta_rows.append([n,k+1,count,step,d,spot.x,spot.y,int(blocked),delta,work.last_us*.001,work.total_created-b,work.total_freed-f,peak,work.pending.size(),s.weather])
			if not blocked:step+=SPEED
		var rss1=rss("VmRSS")
		var rss2=rss("VmHWM")
		var t=times.duplicate()
		t.sort()
		var result=[n,k+1,count,initial,hold,missed,work.total_created-started,work.total_freed-freed,times[0],t.reduce(func(x,y):return x+y)/count,t[ceili(.95*count)-1],t[-1],rss1,rss2]
		print("RESULT ",result)
		rows.append(result)
		ck(work.total_created>started and work.total_freed>freed,"no load/unload")
		ck(work.failures.is_empty(),"loader errors")
		ck(base.get_child_count()==work.loaded.size(),"drift")
		await RenderingServer.frame_post_draw
	var out=FileAccess.open(results.path_join("P14_"+str(n)+".json"),FileAccess.WRITE)
	out.store_string(JSON.stringify({"mode":mode,"warm_us":warm_us,"summary":rows,"frames":delta_rows,"keys":seen.keys(),"peak_cells":peaks,"pending_max":work.max_jobs,"changes":toggles}))
	out.close()
	print("PEAK ",peaks," KEYS ",seen.size()," WEATHER ",toggles)
	work.shutdown()
	set_actors(0)
	world.free()
	weather.g=null
	quit(1 if err>0 else 0)
