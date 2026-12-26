extends RefCounted
# Optional atlas view. No progression, travel, money or campaign clock changes.
const Loader=preload("res://wege_e2/vorlauf.gd")
const Rig=preload("res://wege_e2/probewagen.gd")
var v:SubViewport
var stage
var work
var cam
var rig
var light
var front:Vector2
var centre:Vector2
var key_id
var origin_name
var destination
var y:float
var saved_world
var cart=false
var distance=-20.
var lateral=0.
var looking=false
var yaw=0.
var pitch=-.08
var armed=false
var note=""
var life=0.
var shadow
var dusk=false
var slot_path
var current_side
var radius=20.
var axis=PackedVector3Array()
static var routes=null
var blocked=0
var waits=0
var travelled=0.
var stats=false
var tick_ms=0.
var high_ms=0.
var preview_rain=false
var rain_layers=[]
var rain_age=0.
var preflight
var pre_frames=0
var curtain=false
var field_unit=10.
var lite=false
var offer_shadows=false
var intervals=PackedFloat64Array()
var full_size=Vector2.ZERO
var p95=0.
var frame_peak=0.
var frame_us=0
var frame_avg=0.
var slot=0
var count=0
func clear_frames():
	intervals.clear()
	slot=0
	p95=0.
	frame_peak=0.
	frame_us=0
	frame_avg=0.
	count=0
func rendered():
	if not armed or not stats or curtain:
		frame_us=0
		return
	var now=Time.get_ticks_usec()
	if frame_us>0:
		var dt_ms=(now-frame_us)*.001
		if intervals.size()<120:intervals.append(dt_ms)
		else:intervals[slot]=dt_ms
		slot=(slot+1)%120
		frame_peak=maxf(frame_peak,dt_ms)
		count+=1
		if count%15==0:
			var ordered=intervals.duplicate()
			ordered.sort()
			p95=ordered[ceili(.95*ordered.size())-1]
			var total=0.
			for ms in ordered:total+=ms
			frame_avg=total/ordered.size()
	frame_us=now
func change_viewport(size):
	full_size=size
	var target=Vector2i(size*(.75 if lite else 1.))
	if v.size!=target:
		v.size=target
		clear_frames()
	if light.shadow_enabled!=(offer_shadows and not lite):light.shadow_enabled=offer_shadows and not lite
func prepare_visuals(g):
	if DisplayServer.get_name()=="headless":return
	# Keep the weather material and simulation separate from the paused game.
	var mesh=g.clockwork.fine_drop.duplicate()
	mesh.material=g.clockwork.mist.duplicate()
	mesh.material.set_shader_parameter("winter",false)
	mesh.material.set_shader_parameter("wind",.245)
	mesh.material.set_shader_parameter("sunlight",1.)
	var rng=RandomNumberGenerator.new()
	rng.seed=81613
	var drops=MultiMesh.new()
	drops.transform_format=MultiMesh.TRANSFORM_3D
	drops.mesh=mesh
	drops.instance_count=320 if g.s.outdoor_detail else 145
	for i in drops.instance_count:
		var offset=Vector3(rng.randf_range(-11,11),rng.randf_range(0,field_unit),rng.randf_range(-11,11))
		drops.set_instance_transform(i,Transform3D(Basis.IDENTITY,offset))
	# Three vertical tiles share one immutable buffer, including on weather toggles.
	for i in 3:
		var layer=MultiMeshInstance3D.new()
		layer.multimesh=drops
		layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		layer.visible=false
		v.add_child(layer)
		rain_layers.append(layer)
	preflight=preload("res://wege_e2/warmup_e2.gd").mount(cam,mesh)
	curtain=preflight!=null
	if curtain:RenderingServer.frame_post_draw.connect(prepare_frame)
	RenderingServer.frame_post_draw.connect(rendered)
func prepare_frame():
	pre_frames+=1
	if pre_frames==2:preflight.hide()
	if pre_frames>=3:
		RenderingServer.frame_post_draw.disconnect(prepare_frame)
		curtain=false
func local_weather(dt):
	if not preview_rain:return
	rain_age=fposmod(rain_age+dt*11.,field_unit)
	for i in rain_layers.size():
		var offset=(i-1)*field_unit-rain_age
		rain_layers[i].position=cam.position+Vector3(-.245*offset,offset,0.)
func warm_overlay(h):
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("101c28"))
	h.text(h.cx,h.cy-73,origin_name+"    /    "+destination,30,h.gold,h.serif,true,840)
	h.text(h.cx,h.cy-16,"Weg und Sicht werden vorbereitet …" if work.failures.is_empty() else "Zellen fehlen. Mit Esc zurück zum Atlas.",18,h.white,h.body,true,770)
	var f=0. if work.wanted.is_empty() else clampf(float(work.ready_at.size())/work.wanted.size(),0.,1.)
	h.draw_rect(Rect2(h.cx-154,h.cy+38,308,3),Color("293e4d"))
	h.draw_rect(Rect2(h.cx-154,h.cy+38,308.*f,3),h.gold)
	h.btn(h.W-212,23,190,49,"Atlas   ·   Esc","back",3,17)
func prepare_route():
	if key_id not in ["P04","P14","P20"]:return
	if routes==null:routes=JSON.parse_string(FileAccess.get_file_as_string("res://wege_e2/achsen.json"))
	if not routes is Dictionary:return
	var rows=routes.get(key_id,[])
	if rows.size()!=601:return
	var pts=PackedVector3Array()
	for i in rows.size():
		var a=rows[i if current_side=="a05" else 600-i]
		var point=Vector3(a[0],a[1],a[2])
		if not point.is_finite() or (i>0 and pts[i-1].distance_to(point)>1.01):return
		pts.append(point)
	if pts[300].distance_to(Vector3(centre.x,y,centre.y))>.01:return
	if (pts[301]-pts[300]).dot(Vector3(front.x,0,front.y))<.99:return
	axis=pts
	radius=300.
func mid(d):
	if axis.is_empty():return Vector3(centre.x+front.x*d,y,centre.y+front.y*d)
	var f=clampf(d+300.,0.,600.)
	var i=mini(floori(f),599)
	return axis[i].lerp(axis[i+1],f-i)
func tangent(d):
	if axis.is_empty():return front
	var v=mid(d+3.)-mid(d-3.)
	return Vector2(v.x,v.z).normalized()
func target_point(d,side):
	var dx=tangent(d).orthogonal()*side
	return mid(d)+Vector3(dx.x,0.,dx.y)
func start(g,pair):
	var link=pair[0].gate
	key_id=link.id
	origin_name=pair[0].area.name
	destination=pair[1].area.name
	current_side=pair[0].area.id
	front=Vector2(link.outward[0],link.outward[1])
	centre=Vector2(link.world_m[0],link.world_m[1])
	y=link.y
	prepare_route()
	slot_path=g.FILE+".probe_"+key_id+"_"+current_side+".json"
	v=SubViewport.new()
	v.name="Naht_"+key_id
	v.own_world_3d=true
	full_size=g.hud.size
	v.size=Vector2i(full_size)
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	v.handle_input_locally=false
	v.gui_disable_input=true
	g.add_child(v)
	stage=Node3D.new()
	v.add_child(stage)
	work=Loader.new(stage,[pair[0].area.id,pair[1].area.id])
	cam=Camera3D.new()
	v.add_child(cam)
	cam.fov=65
	cam.far=350
	cam.near=.04
	cam.environment=Environment.new()
	var env=cam.environment
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.sky_material=ProceduralSkyMaterial.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled=true
	env.fog_density=.009
	light=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-39,-30,0)
	offer_shadows=g.s.shadow and g.s.outdoor_detail
	light.shadow_enabled=offer_shadows
	light.directional_shadow_max_distance=65
	v.add_child(light)
	cam.current=true
	saved_world=g.world.visible
	g.world.visible=false
	prepare_visuals(g)
	sky()
	reset()
	return true
func sky():
	var env=cam.environment
	var bg=env.sky.sky_material
	bg.sky_top_color=Color("2d3159" if dusk else "5487b9")
	bg.sky_horizon_color=Color("a57476" if dusk else "f4e3bf")
	env.ambient_light_energy=.42 if dusk else .52
	env.ambient_light_color=Color("9bafda" if dusk else "d3e2f4")
	env.fog_light_color=Color("635579" if dusk else "c3d6e0")
	light.light_energy=(.17 if dusk else .44)*(.63 if preview_rain else 1.)
	env.fog_density=.014 if preview_rain else .009
	for layer in rain_layers:layer.visible=preview_rain
	light.light_color=Color("ffb28e" if dusk else "ffebc9")
func here():
	var pos=target_point(distance,lateral)
	return Vector2(pos.x,pos.z)
func reset():
	if is_instance_valid(rig):rig.free()
	rig=Rig.new()
	v.add_child(rig)
	rig.setup(cart,not axis.is_empty())
	rig.position=target_point(distance,lateral)
	rig.orient(tangent(distance))
	armed=false
	view()
func view():
	var focus=rig.position+Vector3.UP*(1.60 if not cart else 1.15)
	var aim=tangent(distance)
	var a=atan2(-aim.x,-aim.y)+yaw
	cam.rotation=Vector3(pitch-(.26 if cart else 0.),a,0)
	cam.position=focus+cam.transform.basis.z*(7.4 if cart else 0.)
func status(t):
	note=t
	life=3.
func move(dt,axis,_speed):
	life-=dt
	local_weather(dt)
	var action=clampf(-axis.y,-1.,1.)
	var pace=(13. if cart else 7.) if _speed>=7. and Input.is_key_pressed(KEY_SHIFT) else (8. if cart else 4.5)
	work.tick(here(),tangent(distance)*action*pace)
	tick_ms=work.last_us*.001
	high_ms=maxf(tick_ms,high_ms)
	if not armed:
		armed=not curtain and work.coverage(here()) and rig.check_floor(rig.position)
		return
	var dest=clampf(distance+action*pace*dt,-radius,radius)
	if radius-absf(dest)<.00001:dest=signf(dest)*radius
	var side=clampf(lateral+axis.x*dt*3.,-1.6,1.6) if not cart else 0.
	# Use the absolute target on the road. Accumulating float32 increments 35 km
	# from the origin causes visible drift between cart, checkpoint and player.
	var target=target_point(dest,side)
	if target.distance_squared_to(rig.position)>.00000001:
		if not work.ready_here(Vector2(target.x,target.z)):
			waits+=1
			status("Warte auf den nächsten Straßenabschnitt")
			return
		rig.orient(tangent(dest))
		if not rig.advance(target):
			blocked+=1
			status("Boden oder Durchgang prüfen")
			return
		travelled+=absf(dest-distance)
		distance=dest
		lateral=side
	view()
func checkpoint():
	if not armed:return
	var w=FileAccess.open(slot_path,FileAccess.WRITE)
	if not w:status("Schreiben fehlgeschlagen");return
	w.store_string(JSON.stringify({"version":1,"id":key_id,"side":current_side,"distance":distance,"lateral":lateral,"cart":cart,"dusk":dusk}))
	w.close()
	status("Prüfposition separat gespeichert")
func resume():
	if not FileAccess.file_exists(slot_path):status("Hier gibt es noch keine Prüfposition.");return
	var f=FileAccess.open(slot_path,FileAccess.READ)
	if not f or f.get_length()>1024:return
	var d=JSON.parse_string(f.get_as_text())
	if not d is Dictionary or d.get("id")!=key_id or d.get("side")!=current_side or d.get("version")!=1:return
	if typeof(d.get("cart"))!=TYPE_BOOL or typeof(d.get("dusk"))!=TYPE_BOOL:return
	for field in ["distance","lateral"]:
		if typeof(d.get(field)) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(d[field]):return
	if absf(d.distance)>radius or absf(d.lateral)>1.6 or (d.cart and d.lateral!=0):return
	distance=d.distance
	lateral=d.lateral
	cart=d.cart
	dusk=d.dusk
	sky()
	reset()
	status("Prüfposition geladen")
func key(e):
	if e is InputEventKey:
		if e.pressed and not e.echo:
			match e.keycode:
				KEY_ESCAPE,KEY_M:return "leave"
				KEY_C:cart=not cart;lateral=0.;reset()
				KEY_N:dusk=not dusk;sky()
				KEY_R:preview_rain=not preview_rain;sky();local_weather(0.)
				KEY_F3:stats=not stats;clear_frames()
				KEY_F4:
					lite=not lite
					change_viewport(full_size)
					clear_frames()
					status("75 % Auflösung · Schatten aus" if lite else "Volle Auflösung · Schatten laut Einstellungen")
				KEY_HOME:distance=-radius;lateral=0.;yaw=0.;pitch=-.08;reset()
				KEY_F5:checkpoint()
				KEY_F9:resume()
		return "handled"
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		looking=e.pressed
		return "handled"
	if e is InputEventMouseMotion and looking:
		yaw-=e.relative.x*.004
		pitch=clampf(pitch-e.relative.y*.004,-.82,.81)
		view()
		return "handled"
	return ""
func overlay(h):
	change_viewport(h.size)
	if curtain or not armed:
		warm_overlay(h)
		return
	if DisplayServer.get_name()!="headless":h.draw_texture_rect(v.get_texture(),Rect2(Vector2.ZERO,h.size),false)
	h.box(23,22,453,89,Color("102532f0"),h.gold,8)
	h.text(40,34,key_id+"   "+origin_name+" → "+destination,21,h.white,h.serif,false,414)
	h.text(40,71,"E2   ·   "+("Wagen" if cart else "Zu Fuß")+"   ·   Distanz zur Grenze   %.1f m"%absf(distance),16,h.gold,h.bold,false,420)
	h.btn(h.W-212,23,190,49,"Atlas   ·   Esc","back",3,17)
	h.box(h.cx-144,24,347,46,Color("102532f0"),h.gold,6)
	h.text(h.cx+29,36,"%d m Prüfstrecke   ·   Keine Reise"%int(radius*2.),16,h.white,h.bold,true,328)
	var line=note if life>0. else ("Lade Grenzzellen …" if not armed else "%s    ·    %d Zellen    ·    %d FPS"%[origin_name if distance<0 else destination,work.ready_at.size(),Engine.get_frames_per_second()])
	if work.failures.size():line="Fehlende Zelle · Esc für Rückkehr"
	h.box(h.cx-240,h.H-123,480,39,Color("102532f0"),h.gold,6)
	h.text(h.cx,h.H-114,line,16,h.gold,h.bold,true,458)
	if stats:
		h.box(23,124,415,166,Color("102532f0"),h.gold,6)
		h.text(37,136,"Bildzeiten   ·   %d %%   ·   %d × %d"%[75 if lite else 100,v.size.x,v.size.y],16,h.gold,h.bold,false,385)
		var times="Mittel %.1f    p95 %.1f    Max %.1f ms"%[frame_avg,p95,frame_peak] if count>=15 else "Sammle Bildzeiten …"
		h.text(37,166,times,16,h.white,h.body,false,390)
		h.text(37,196,"Lader %.3f ms   ·   Spitze %.2f ms"%[tick_ms,high_ms],15,h.white,h.body,false,385)
		h.text(37,226,"Geladen %d   ·   Entladen %d   ·   Offen %d"%[work.total_created,work.total_freed,work.pending.size()],15,h.white,h.body,false,347)
		h.text(37,256,"Wartezyklen %d   ·   Gefahren / gelaufen %.0f m"%[waits,travelled],15,h.white,h.body,false,347)
	var x=h.cx-370
	h.box(x,h.H-155,740,17,Color("0c1a21ee"),h.gold,6)
	var fill=clampf(.5+.5*distance/radius,0.,1.)
	if fill>0:h.draw_rect(Rect2(x+5,h.H-150,730*fill,7),Color("75c5bb"))
	h.draw_line(Vector2(h.cx,h.H-158),Vector2(h.cx,h.H-135),h.gold,3.)
	h.draw_circle(Vector2(x+5+730*fill,h.H-146.5),6.,h.white)
	h.box(h.cx-593,h.H-70,1186,49,Color("102532f0"),h.gold,6)
	h.text(h.cx,h.H-56,"W S   Fahrt   ·   A D   Seite   ·   Shift   Tempo    ·    C   Wagen    ·    N   Licht    ·    R   Regen    ·    F3   Werte    ·    F4   Grafik    ·    F5 / F9   Position    ·    Pos1   Start",16,h.white,h.bold,true,1162)
func dispose(g):
	if RenderingServer.frame_post_draw.is_connected(rendered):RenderingServer.frame_post_draw.disconnect(rendered)
	if RenderingServer.frame_post_draw.is_connected(prepare_frame):RenderingServer.frame_post_draw.disconnect(prepare_frame)
	g.world.visible=saved_world
	work.shutdown()
	v.free()
	v=null
