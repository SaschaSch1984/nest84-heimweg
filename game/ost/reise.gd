extends RefCounted
## One continuous campaign world. This controller never changes scene, room, save slot or actor.
const Road=preload("res://ost/achse.gd")
const Gate=preload("res://ost/osttor.gd")
const CellLoader=preload("res://wege_e2/vorlauf.gd")
const Border=preload("res://ost/saum.gd")
var border
const Village=preload("res://arvenna/a06/bau/a06_local.gd")
const Guide=preload("res://ost/zubringer.gd")
const Dog=preload("res://ost/theo.gd")
const END=Road.LENGTH
const TOWN=Vector2(0,40)
const EAST=Vector2(831,-147)
const ORIGIN=Vector3(14848,0,0)
const SPEED=[1.,4.,8.]
var active=false
var requested=false
var heading_home=false
var home=TOWN
var line
var loader
var host
var village
var hour=-1
var dog=Dog.new()
var d=0.
var side=0.
var direction=1
var auto=false
var pace=0
var lock_time=0.
var note=""
var look=false
var free_time=0.
var tilt=.20
var lens=5.65
var walk_view=0.
var wait_frames=0
var stages=0
var longest_wait=0.
var halted=false
var probe=PhysicsRayQueryParameters3D.new()

func _adjust(key,item):
	return key!="a05_e2_4_m1" or Gate.unlock(item)

func prepare(g):
	if loader!=null:return
	if line==null:line=Road.new()
	host=Node3D.new()
	host.name="Oststrasse"
	g.world.add_child(host)
	loader=CellLoader.new(host,["a05","a06"])
	loader.adjust=_adjust
	border=Border.new()
	host.add_child(border)

func clear(g):
	if active:
		g.landscape.visible=g.room==""
		dog.leave(g)
	if loader!=null:
		loader.shutdown()
		loader=null
		host.free()
		host=null
		village=null
	active=false
	requested=false
	heading_home=false
	note=""
	look=false
	auto=false
	home=TOWN
	pace=0
	hour=-1

func eligible(g):
	if g.room!="" or g.academy.trial():return "Die Oststraße beginnt draußen in Aurecanto."
	if g.company.riding or g.moped.riding():return "Bitte für die Oststraße absteigen."
	if g.hound.away():return "Theo ist auf Streifzug. Ruf ihn vor der Abreise zurück."
	if g.battle.roll>0. or g.battle.swing>0.:return "Beende erst deine Bewegung."
	if g.s.hp<=0:return "Du musst dich erst erholen."
	return ""

func guide(g):
	if requested or heading_home:
		g.route.clear()
		requested=false
		heading_home=false
		g.toast("Wegführung aus")
		return
	var why=eligible(g)
	if why!="":
		g.toast(why)
		return
	home=g.a if g.a.x<750 else TOWN
	if g.a.x>=828 and g.a.x<=1023 and absf(g.a.y+147.)<=2.:
		enter(g,g.a.x-828.,-147.-g.a.y,1,true)
		return
	if Guide.guide(g,EAST):
		requested=true
		g.toast("Zum Osttor   ·   Bewegung unterbricht die Wegführung")
	else:g.toast("Kein freier Weg zum Osttor")

func city(g,old):
	if g.room!="":return
	if g.a.x>712. and absf(g.a.y+147.)<85.:
		prepare(g)
		loader.tick(Vector2(maxf(g.a.x,942.),-147.),Vector2(28.,0.))
	elif loader!=null:
		if loader.drained():clear_window()
		else:loader.tick(g.a,Vector2.ZERO,[],true)
	if heading_home and g.route.is_empty():
		heading_home=false
		if g.a.distance_to(home)<2.:
			g.toast("Wieder daheim   ·   Theo ist bei dir." if g.s.theo_found and not g.hound.away() else "Wieder in Aurecanto")
	var on_road=absf(g.a.y+147.)<=2. and g.a.x>=828. and g.a.x<=1024.
	if on_road and g.a.x>old.x and (old.x<828. or requested or g.a.x>1022.):
		var why=eligible(g)
		if why=="":
			if not requested:home=TOWN
			enter(g,g.a.x-828.,-147.-g.a.y,1,requested)
			return
		g.route.clear()
		if old.x<828. or g.a.x>1022.:g.a=old
		g.toast(why)
	if requested and g.route.is_empty():requested=false

func clear_window():
	loader.shutdown()
	host.free()
	host=null
	village=null
	hour=-1
	loader=null

func write(g):
	if active:
		# Older builds can always resume on the safe city side.
		g.s.pos=Vector2(826,-147)
		g.s.ost816={"v":1,"d":d,"side":side,"direction":direction,"home":home}
	elif g.s.get("ost816") is Dictionary and g.s.ost816.get("v")==1:
		g.s.erase("ost816")

func restore(g):
	var record=g.s.get("ost816")
	if not record is Dictionary or record.get("v")!=1 or eligible(g)!="":return false
	for k in ["d","side"]:
		if typeof(record.get(k)) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(record[k])):return false
	if record.d<0. or record.d>END or record.get("direction") not in [-1,1]:return false
	var p=record.get("home")
	home=p if p is Vector2 and p.is_finite() and g.passable(p) else TOWN
	enter(g,record.d,record.side,record.direction,false)
	return true

func enter(g,at,lane,way,follow):
	prepare(g)
	d=clampf(at,0.,END)
	side=clampf(lane,-line.width(d),line.width(d))
	direction=way
	active=true
	requested=false
	heading_home=false
	pace=0
	auto=follow
	tilt=.20
	free_time=0.
	lens=5.65
	look=false
	halted=false
	lock_time=0.
	note=""
	g.route.clear()
	g.near=""
	g.hud.reset_input()
	g.hero.position=line.pos(d,side)
	g.a=g.flat(g.hero.position)
	g.face=line.tangent(d)*direction
	g.hero.rotation.y=g.angle(g.face)
	dog.enter(g,line)
	_followers(g,0.)
	g.landscape.visible=d<520.
	g.landscape.stream(g.a)
	loader.tick(g.a,g.face*8.)
	_camera(g,.01,true)
	if d<5.:g.toast("Oststraße   ·   Kleehagen")
	elif d>=END-1.6:g.toast("E   ·   Kostenlose Besichtigung")
	else:g.toast("G   ·   Reise fortsetzen")

func finish(g,follow):
	g.landscape.visible=true
	g.landscape.stream(g.a)
	active=false
	auto=false
	look=false
	g.s.erase("ost816")
	g.hero.position=g.v3(g.a)
	g.face=Vector2.LEFT
	dog.leave(g)
	if g.s.theo_found:g.hound.idle=0.
	g.hud.reset_input()
	g.last_stream=0.
	g.update_cam(.016)
	if follow and g.a.distance_to(home)>2.:
		heading_home=Guide.guide(g,home)
	g.toast("Durchs Osttor   ·   Zurück zum Ausgangspunkt" if heading_home else "Aurecanto   ·   Windpass")
	g.save_game()

func _followers(g,dt):
	var n=0
	for f in g.company.followers:
		if not is_instance_valid(f.ob):continue
		n+=1
		var p=line.pos(clampf(d-direction*(1.9+.94*n),0.,END),(.62 if n%2 else -.62))
		f.p=g.flat(p)
		f.ob.position=p+Vector3.UP*(.56+.18*sin(g.age*3) if f.id==3 else 0.)
		f.ob.rotation.y=g.hero.rotation.y
		f.ob.pose(dt,g.running,0.)

func _destination(g):
	if d<END-188.:
		if village!=null:
			village.free()
			village=null
		hour=-1
		return
	if village==null:
		village=Village.new()
		village.position=ORIGIN
		host.add_child(village)
	if hour!=int(g.s.hour):
		hour=int(g.s.hour)
		village.a06_hour(hour)
	var indoors=d>END-5.
	if indoors:g.clockwork.rain.visible=false

func inspect_here(g):
	if village!=null:
		var id=village.a06_near(g.hero.position-ORIGIN)
		if id!="":
			note=village.a06_read(id)
			auto=false
			return
	g.toast("Zum Zimmer führt die Außentreppe in Kleehagen.")

func _camera(g,dt,snap=false):
	free_time=maxf(0.,free_time-dt)
	var aim=line.tangent(d)*direction
	var ahead=line.pos(clampf(d+direction*2.,0.,END))
	var ray=g.flat(ahead)-line.xz(d)
	if ray.length()>.1:aim=ray.normalized()
	if snap or (not look and free_time<=0. and (g.running or auto)):
		g.yaw=lerp_angle(g.yaw,g.angle(aim),1. if snap else 1.-exp(-7.*dt))
	var back=Vector3(sin(g.yaw)*cos(tilt),sin(tilt),cos(g.yaw)*cos(tilt))
	var goal=g.hero.position+Vector3.UP*1.08
	var span=lens
	if d>END-38.:
		span=minf(span,3.8)
		probe.from=goal
		probe.to=goal+back*span
		var hit=g.world.get_world_3d().direct_space_state.intersect_ray(probe)
		if not hit.is_empty():span=minf(span,maxf(.16,goal.distance_to(hit.position)-.22))
	walk_view=span if snap or span<walk_view else lerpf(walk_view,span,1.-exp(-7.*dt))
	g.cam.position=goal+back*walk_view
	g.cam.look_at(goal)
	g.hero.visible=walk_view>1.

func safe_step(space,p):
	if p.x<1024.:return true
	var q=Vector2(p.x,p.z)
	if not loader.ready_here(q):return false
	# At shared triangle edges a ray may hit neither neighbour. Check within 2 cm.
	for off in [Vector3.ZERO,Vector3(.018,0,.013),Vector3(-.018,0,-.013),Vector3(-.013,0,.018),Vector3(.013,0,-.018)]:
		probe.from=p+off+Vector3.UP*.25
		probe.to=p+off-Vector3.UP*.25
		var hit=space.intersect_ray(probe)
		if not hit.is_empty() and absf(hit.position.y-p.y)<.06:return true
	return false

func tick(g,dt):
	var keys=g.hud.motion_vector()
	if keys.length()>.12:
		auto=false
		note=""
	var along=direction if auto else -keys.y*direction
	var speed=7.1 if g.codex.held(21) else 5.15
	var amount=dt*speed*SPEED[pace]
	if d>END-42.:amount=minf(amount,dt*4.2)
	for i in range(3,8):
		var gap=absf(d-Road.TRACK[i][0])
		if gap<18.:amount=minf(amount,dt*(5.+2.*maxf(gap-4.,0.)))
	var old=g.a
	var prev=d
	loader.tick(g.a,line.tangent(d)*(direction if absf(along)<.1 else sign(along))*speed*SPEED[pace])
	var n=maxi(1,ceili(amount/.36))
	var space=g.world.get_world_3d().direct_space_state
	var blocked=false
	for i in n:
		var at=clampf(d+amount*along/n,0.,END)
		var lat=move_toward(side,0.,dt*2./n) if auto else side-dt*3.*keys.x*direction/n
		lat=clampf(lat,-line.width(at),line.width(at))
		var p=line.pos(at,lat)
		if not safe_step(space,p):
			blocked=true
			break
		d=at
		side=lat
		g.hero.position=p
		g.a=Vector2(p.x,p.z)
		stages+=1
	if blocked:
		wait_frames+=1
		lock_time+=dt
		longest_wait=maxf(longest_wait,lock_time)
		if lock_time>1.5 and not halted:
			g.toast("Straße blockiert   ·   R für den Rückweg")
			halted=true
	else:
		lock_time=0.
		halted=false
	g.running=old.distance_squared_to(g.a)>.000004
	if g.running:
		g.face=old.direction_to(g.a)
		g.footsteps-=dt
		if g.footsteps<=0.:
			g.footsteps=.30
			g.snd("step")
	g.hero.rotation.y=lerp_angle(g.hero.rotation.y,g.angle(g.face),1.-exp(-16.*dt))
	if g.hero.has_method("locomotion"):g.hero.locomotion(dt,g.a-old,0.,Vector2.ZERO)
	g.hero.pose(dt,g.running,0.)
	dog.tick(g,d,side,signf(d-prev),maxf(dt,absf(d-prev)/speed))
	_followers(g,dt)
	if d<380.:g.landscape.stream(g.a)
	g.landscape.visible=d<520.
	border.tick(g,line,loader,d)
	_destination(g)
	_camera(g,dt)
	if d<=0. and along<0.:
		finish(g,auto)
	elif d>=END and along>0.:
		auto=false
		if prev<END:
			g.toast("Kleehagen   ·   E zum Besichtigen")
			g.save_game()
	elif (prev<Road.ORTE.p04)!=(d<Road.ORTE.p04):
		g.toast("Kleehagener Land" if d>prev else "Aurecanto   ·   Oststraße")

# Only during an explicit "continue game". No scene switch or loading menu on the road.
func warm_resume(g):
	for i in 360:
		if (g.a.x<1024. or loader.coverage(g.a)) and safe_step(g.world.get_world_3d().direct_space_state,g.hero.position):
			for row in 9:border.tick(g,line,loader,d)
			_destination(g)
			_camera(g,.01,true)
			return true
		if not loader.failures.is_empty():break
		await g.get_tree().physics_frame
		loader.tick(g.a,g.face*6.)
	return false

func key(g,k):
	if k==KEY_F11:g.hud.window_mode()
	elif k==KEY_ESCAPE:
		if note!="":note=""
		else:
			look=false
			g.show_screen("" if g.menu=="pause" else "pause")
	elif g.menu=="pause":
		if k==KEY_ENTER:g.show_screen("")
		if k==KEY_H and g.save_game():g.to_title()
	elif k==KEY_G or k==KEY_SPACE:
		note=""
		if d>=END and direction==1:direction=-1
		auto=not auto
	elif k==KEY_R:
		direction=-direction
		auto=true
		note=""
		free_time=0.
	elif k==KEY_T:pace=(pace+1)%SPEED.size()
	elif k==KEY_E:
		if note!="":note=""
		else:inspect_here(g)
	elif k==KEY_F2:g.hud.photo=not g.hud.photo
	elif k==KEY_F3:g.hud.rose.cycle()

func input(g,e):
	if not active:
		if g.menu=="" and e is InputEventKey and e.pressed and not e.echo and e.ctrl_pressed and e.keycode==KEY_K:
			g.hud.pending_ctrl=false
			guide(g)
			return true
		return false
	if e is InputEventKey and e.pressed and not e.echo:key(g,e.keycode)
	elif e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT:look=e.pressed
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			for hit in g.hud.hot:
				if hit[0].has_point(e.position) and hit[1] is int:
					key(g,hit[1])
					return true
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			lens=clampf(lens+(-.45 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .45),2.,6.)
	elif e is InputEventMouseMotion:
		g.hud.mouse=e.position
		if look and g.menu=="":
			g.yaw-=e.relative.x*.006
			tilt=clampf(tilt+e.relative.y*.004,.07,.94)
			free_time=1.6
	return true

func distance(m):
	return ("%d m"%ceili(m)) if m<1000. else ("%.1f km"%(m*.001)).replace(".",",")

func overlay(h):
	var g=h.g
	var x=h.cx
	var y=h.H-67.
	if g.menu=="pause":
		h.draw_rect(Rect2(0,0,h.W,h.H),Color("0d0e17a5"))
		h.box(x-278,h.cy-96,556,192,h.dark,h.gold,12)
		h.text(x,h.cy-73,"Rast an der Oststraße",29,h.gold,h.serif,true)
		h.text(x,h.cy-24,"Die Reisezeit steht still.",18,h.sub,h.body,true)
		h.btn(x-254,h.cy+22,199,46,"Weiter   Esc",KEY_ESCAPE,1,18)
		h.btn(x-43,h.cy+22,297,46,"Speichern & Hauptmenü   H",KEY_H,0,17)
		return
	if h.photo:return
	h.rose.monitor(h)
	var stops=[[0.,"Osttor"],[4812.255774,"Wegehaus"],[8911.033574,"Landesgrenze"],[11724.255774,"Markthalle"],[15783.255774,"Kleehagen"],[END,"Zimmer am Fenster"]]
	if direction<0:stops.reverse()
	var dest=stops.back()
	for pin in stops:
		if (pin[0]-d)*direction>.15:
			dest=pin
			break
	var title="Kleehagen" if direction>0 else "Aurecanto"
	var next=dest[1]+"   ·   "+distance(absf(dest[0]-d))
	if d>=END and direction>0:next="E   ·   Zimmer besichtigen"
	h.box(x-321,16,642,85,Color("101621ee"),Color("aa874e"),10)
	h.text(x-293,29,title,24,h.gold,h.serif,false,210)
	h.text(x+139,31,next,20,h.white,h.bold,true,291)
	var start=x-292.
	h.line(start,77,584,h.edge)
	h.line(start,77,584*d/END,Color("9fdfc5"))
	for pin in stops:
		if pin[1]!="Kleehagen":h.gem(start+584*pin[0]/END,77,4,h.gold)
	h.draw_circle(Vector2(start+584*d/END,77),6,Color("bcfce2"),true,-1,true)
	h.box(23,21,229,66,h.dark,h.edge,8)
	h.text(37,31,g.clockwork.time_label(),16,h.white,h.bold,false,201)
	h.text(37,57,("Theo   ·   %.1f m"%g.dog.distance_to(g.a)).replace(".",",") if g.s.theo_found else "Zu Fuß   ·   Oststraße",15,Color("b8e3d3"),h.body)
	h.btn(h.W-138,23,113,38,"Rast   Esc",KEY_ESCAPE,0,16)
	if note!="":
		h.box(x-347,y-135,694,119,h.dark,h.gold,9)
		h.text(x-320,y-117,"Am Fenster   ·   Kleehagen",22,h.gold,h.serif)
		h.para(x-320,y-78,note,640,18,h.white,23)
	var opts=[["Halt   G" if auto else "Gehen   G",KEY_G],["Umkehren   R",KEY_R],["Tempo ×%d   T"%int(SPEED[pace]),KEY_T]]
	if d>END-1.6:opts.append(["Schließen   E" if note!="" else "Umsehen   E",KEY_E])
	var dx=x-opts.size()*82.
	h.box(dx-10,y-9,opts.size()*164.+20.,62,Color("0e131dea"),h.edge,9)
	for b in opts:
		h.btn(dx+4,y,156,43,b[0],b[1],1 if b[1]==KEY_G and auto else 0,17)
		dx+=164.
	if g.msgtime>0. and note=="":
		h.box(x-239,116,478,42,h.dark,h.edge,12)
		h.text(x,126,g.msg,18,h.gold,h.bold,true,460)
