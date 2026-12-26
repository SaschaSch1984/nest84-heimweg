extends RefCounted
## Only active on the old-town waterfront. The dry courtyard, the water,
## the ferry and the guided ship visit never replace the campaign scene.
const WATER=Rect2(-146,4,46,40)
const SHIP=Vector2(-125.,2.)
const NORTH=Vector2(-104.,2.55)
const SOUTH=Vector2(-104.,45.45)
const CRAB="kai816_korb"
const BACK="kai816_reuse"
const PAID="kai816_lohn"
const PEOPLE={
	"kai816_form":["Hafenmeisterin","woman",3,Vector2(-126.52,1.35)],
	"kai816_ring":["Fuhrmeisterin","mother",11,Vector2(-115.88,-.73)],
	"kai816_appr":["Werftlehrling","youth",6,Vector2(-109.42,1.6)],
	"kai816_n":["Fährfrau am Westkai","maid",9,Vector2(-102.5,2.1)],
	"kai816_s":["Fährmann der Werft","grandpa",8,Vector2(-102.5,45.68)],
	"kai816_master":["Werftmeister","father",1,Vector2(-126.,46.2)],
	"kai816_wood":["Holzfäller","man",4,Vector2(-140.,47.3)],
	"kai816_herbs":["Kräutersammlerin","grandma",7,Vector2(-139.,.38)]}
const TOUR=[
	[Vector2(-125.,6.94),"Steuerbord","Elou hat den Namen von Hand geschrieben. Willkommen auf der Heimkehr."],
	[Vector2(-125.,9.50),"Mittschiffs","Zwei getrennte Mana-Antriebe bringen die Rosen nach Hause."],
	[Vector2(-131.80,9.50),"Vorschiff","Zum Bug hin liegt das Zeichen der beiden schwarzen Rosen."],
	[Vector2(-121.67,11.02),"Tavias Kartenplatz","Zwei Leisten halten die Karte fest. Vom niedrigen Sims aus reicht der Blick aufs Wasser."],
	[Vector2(-114.14,9.50),"Achtern","Dreißig Menschen sollen hier mitfahren können. Auch für die Kleinen ist Platz."]]
var ferry
var vessel
var side=0
var mode=""
var dock=Vector2.ZERO
var stage=0
var progress=0.
var trail=[]
var leg=[]
var stop=0
var look=false
var swivel=0.
var pitch=0.
var on_lead=false
var walkers={}
func install(land):
	preload("res://hafen/kai.gd").build(land)
	preload("res://hafen/fuhrhof.gd").build(land)
	preload("res://hafen/werft.gd").build(land)
	ferry=preload("res://hafen/faehre.gd").build(land)
	ferry.position=Vector3(-104.,-.8,7.05)
	vessel=preload("res://hafen/heimkehr.gd").build(land)
func clear():
	mode=""
	side=0
	look=false
	walkers.clear()
	leg.clear()
	if is_instance_valid(ferry):ferry.position.z=7.05
func write(g):
	if mode!="":g.s.pos=dock
func rescue(p):
	if not WATER.has_point(p):return p
	# Legacy riverbank saves on land now occupied by the basin.
	return Vector2(clampf(p.x,-144.,-101.),2. if p.y<22. else 46.5)
func dry_dog(p):
	# A short corner cut in the normal follow behaviour must stop at the edge of the quay.
	if not WATER.grow(.16).has_point(p):return p
	var x=-146.24 if p.x< -123. else -99.76
	var z=3.76 if p.y<24. else 44.24
	if absf(x-p.x)<absf(z-p.y) and absf(p.y-22.)>4.5:return Vector2(x,p.y)
	return Vector2(p.x,z)
func spawn(g):
	for key in PEOPLE:
		var r=PEOPLE[key]
		g.new_npc(key,r[3],r[1],r[0])
		var n=g.npcs[key]
		n.ob.life_style(r[2])
		if key in ["kai816_master","kai816_wood","kai816_herbs"]:preload("res://hafen/kai.gd").costume(g.landscape,n.ob,key)
		n.ob.rotation.y=PI if n.p.y<4 else 0.
		# No world anchors or duplicate training dummies for the new residents.
		n.ob.visible=n.p.distance_to(g.a)<68.
	walkers={"kai816_wood":[-143.,-112.,1.16,0.,1.],"kai816_herbs":[-142.,-128.,.94,1.,1.]}
	# The boat is waiting at the nearer landing after loading.
	side=1 if g.a.distance_to(SOUTH)<25. else 0
	ferry.position.z=7.05+side*33.9
func work(g,dt):
	if g.room!="" or absf(g.a.x+125)>83. or absf(g.a.y-24)>92.:return
	for id in walkers:
		var n=g.npcs[id]
		var r=walkers[id]
		var night=g.s.hour<6 or g.s.hour>=19
		var rain=g.s.weather in [1,3]
		var rest=night or rain or (g.s.hour>=12. and g.s.hour<13.)
		var target=(r[0] if rest or r[4]<0 else r[1])
		n.moving=false
		if g.a.distance_to(n.p)<2.7:continue
		if r[3]>0.:
			r[3]-=dt
			continue
		var p=Vector2(move_toward(n.p.x,target,dt*r[2]),n.p.y)
		if p==n.p:
			if not rest:
				r[4]*=-1.
				r[3]=5.7
				var prop=n.ob.rig.trunk.get_node_or_null("Hafen_Tracht")
				if prop!=null:prop.visible=r[4]>0.
			continue
		if not g.passable(p):
			r[4]*=-1.
			continue
		n.ob.rotation.y=g.angle(n.p.direction_to(p))
		n.p=p
		n.ob.position=g.v3(p)
		n.moving=true
func guide(g,id="kai816_form"):
	if g.room!="" or g.ost.active or g.academy.trial() or id not in g.npcs:
		g.toast("Der Weg zum Westkai beginnt draußen in Aurecanto.")
		return
	g.ost.requested=false
	g.ost.heading_home=false
	g.walk_to(id)
func interact(g,k):
	if k not in PEOPLE:return false
	var line=""
	var acts=[]
	var title="Am eisernen Rad"
	match k:
		"kai816_form":
			title="Aurecanto   /   Liegeplatz der Rosen"
			line="Du willst sie dir ansehen? Über die breite Planke, dann an der Reling entlang. Auf der Heimkehr ist sogar an Tavias kleine Hände gedacht."
			acts=[["An Bord","kai:visit"],["Zur Fähre","kai:n"],["Zum Fuhrhof","kai:ring"]]
			if g.s.rose<0:
				line="Die Rosen haben mir deinen Namen genannt. Du darfst dich am Kai umsehen, aber an Bord lasse ich dich nicht."
				acts.remove_at(0)
		"kai816_ring":
			line="Siehst du die krumme Speiche überm Tor? Ein Rad darf eiern, ein Gespann nicht. Das langsamste Pferd gibt uns hier den Takt vor."
			acts=[["Zur Heimkehr","kai:form"],["Zum Lehrling","kai:appr"]]
		"kai816_appr":
			title="Ein Korb mit Beinen"
			if PAID in g.s.flags:line="Der Deckel sitzt. Wenn jetzt noch eine Krabbe ausbüxt, lerne ich schwimmen."
			elif BACK in g.s.flags:
				line="Die geflickte Reuse! Jetzt fehlt nur noch die Krabbe, die sich in meinem Stiefel versteckt hat. Hier ist dein Lohn."
				acts=[["18 Kupfer annehmen","kai:pay"]]
			elif CRAB in g.s.flags:
				line="Der Meister mit dem roten Halstuch hat die Reuse. Du findest ihn drüben an den acht Winden."
				acts=[["Zur Fähre","kai:n"]]
			else:
				line="Erst eine, dann zwei, dann der ganze Korb! Und der Werftmeister hat meine Reuse noch zum Flicken. Holst du sie mir vom anderen Ufer?"
				acts=[["Ich gehe rüber","kai:job"],["Später","close"]]
		"kai816_n","kai816_s":
			title="Werftfähre   /   Schichtverkehr"
			var north=k=="kai816_n"
			line="Die Überfahrt ist frei. Vierbeiner zahlen mit einem Schwanzwedeln. Bleib beim Anlegen zwischen den gelben Markierungen."
			acts=[["Zur Werft" if north else "Zum Westkai","kai:ride"],["Zum Lehrling" if north else "Zum Meister","kai:appr" if north else "kai:master"],["Später","close"]]
		"kai816_master":
			title="Auf der Helling   /   Acht Winden"
			line="Eine Hand an jeder Winde, alle im gleichen Takt. Zieht einer vor, steht der Rumpf schief. Das gilt auch beim kleinsten Kahn."
			if CRAB in g.s.flags and BACK not in g.s.flags:
				line="Der Junge mit den Krabben schickt dich? Die Reuse ist fertig. Sag ihm, diesmal soll er auch den Deckel zumachen."
				acts=[["Reuse mitnehmen","kai:net"]]
			else:acts=[["Zur Fähre","kai:s"]]
		"kai816_wood":
			line="Bei Regen prüfen wir die Stapel. Trockenes Holz ist hier mehr wert als ein voller Karren frischer Stämme." if g.s.weather in [1,3] else "Aus dem Krummholz dort hinten werden Spanten. Ein Baum, der gerade wächst, ist uns dafür wenig nütze."
		"kai816_herbs":
			line="Frühs bringe ich Minze zum Kontor. Für die Mannschaft sammle ich lieber Ingwer. Frag mal, wer draußen auf See noch Appetit hat."
	g.story.dialog(g.title_for(k),line,acts,"Westkai   /   "+title)
	return true

func act(g,id):
	var k=g.near
	if g.menu!="dialog" or g.room!="" or k not in PEOPLE or k not in g.npcs or g.npcs[k].p.distance_to(g.a)>3.2:return
	# Keep conversations range-checked and single-use, even on repeated hotkeys.
	if not g.story.options.any(func(a):return a[1]==id):return
	g.show_screen("")
	match id:
		"kai:visit","kai:ride":
			var why=g.ost.eligible(g)
			if why!="":
				g.toast(why.replace("Oststraße","Überfahrt"))
				return
			if id=="kai:visit":
				if k!="kai816_form" or g.s.rose<0:return
				start(g,"ship",SHIP)
			elif k in ["kai816_n","kai816_s"]:
				start(g,"ferry",NORTH if k=="kai816_n" else SOUTH)
			return
		"kai:job":
			if CRAB not in g.s.flags:g.s.flags.append(CRAB)
			guide(g,"kai816_n")
		"kai:net":
			if CRAB in g.s.flags and BACK not in g.s.flags:g.s.flags.append(BACK)
			guide(g,"kai816_s")
		"kai:pay":
			if BACK in g.s.flags and PAID not in g.s.flags:
				g.s.flags.append(PAID)
				g.s.coins+=18
				g.worldbook.record("Ein Korb mit Beinen","Ich brachte die geflickte Reuse von der Werft zurück. Die Krabben dürfen heute im Korb schlafen.")
				g.toast("Ein Korb mit Beinen   ·   +18 Kupfer")
		_:guide(g,"kai816_"+id.get_slice(":",1))
	g.save_game()

func start(g,kind,at):
	g.route.clear()
	g.ost.requested=false
	g.ost.heading_home=false
	g.hud.reset_input()
	g.hud.photo=false
	g.near=""
	g.msgtime=0.
	dock=at
	trail=[g.a]
	look=false
	swivel=0.
	pitch=0.
	mode=kind
	stop=0
	stage=0
	progress=0.
	on_lead=g.s.theo_found and not g.hound.away()
	g.theo.visible=on_lead
	g.hero.visible=true
	for n in g.bridge:n.visible=false
	leg=[dock]
	if kind=="ship":
		leg.append(TOUR[0][0])
	elif (dock==NORTH)!=(side==0):
		stage=-1
	g.save_game()

func _to(g,p,dt):
	var old=g.a
	g.a=g.a.move_toward(p,dt*2.35)
	var walking=old!=g.a
	if walking:
		g.face=old.direction_to(g.a)
		g.hero.rotation.y=lerp_angle(g.hero.rotation.y,g.angle(g.face),1.-exp(-12.*dt))
		if trail.back().distance_to(g.a)>.075:trail.append(g.a)
		if trail.size()>17:trail.pop_front()
	g.hero.position=surface(g.a)
	g.hero.pose(dt,walking,0.)
	if on_lead:
		var past=g.dog
		g.dog=g.dog.move_toward(trail[maxi(trail.size()-10,0)],dt*4.3)
		if past!=g.dog:g.theo.rotation.y=lerp_angle(g.theo.rotation.y,g.angle(past.direction_to(g.dog)),1.-exp(-12.*dt))
		g.theo.position=surface(g.dog)
		g.theo.pose(dt,past!=g.dog,0.)
	return g.a==p

func surface(p):
	return Vector3(p.x,clampf((p.y-3.)*.75/3.35,0.,.75) if mode=="ship" else 0.,p.y)

func tour_next(g,back):
	if not leg.is_empty():return
	var p=g.a
	var goal=dock if back or stop==TOUR.size()-1 else TOUR[stop+1][0]
	if not back and stop<TOUR.size()-1:stop+=1
	else:stop=-1
	if p.x!=goal.x:
		if p.y!=9.5:leg.append(Vector2(p.x,9.5))
		if goal.y!=9.5:leg.append(Vector2(goal.x,9.5))
	leg.append(goal)
	swivel=0.
	pitch=0.

func _end(g):
	mode=""
	look=false
	g.track="kai816_master" if dock==SOUTH else "kai816_appr" if BACK in g.s.flags and PAID not in g.s.flags else "kai816_form"
	g.yaw=PI if dock==SOUTH else 0.
	g.face=Vector2.UP.rotated(-g.yaw)
	g.elev=.24
	g.hud.reset_input()
	g.hud.photo=false
	if on_lead:
		g.dog=g.a+Vector2(.74,0.)
		g.theo.position=g.v3(g.dog)
	for i in g.company.followers.size():
		var f=g.company.followers[i]
		f.p=g.freepoint(g.a+Vector2(i*.75-1.,1. if dock==SOUTH else -1.))
		f.ob.position=g.v3(f.p)
	for n in g.bridge:n.visible=true
	g.update_cam(.1,true)
	g.save_game()
	g.toast("Helling   ·   Der Meister wartet bei den Winden." if dock==SOUTH else "Westkai   ·   Aurecanto")

func _cross(g,dt):
	# A caller on the far side is picked up by the same ferry. No second instance.
	var from_z=7.05+side*33.9
	var to_z=48.-from_z
	var landing=SOUTH if side==0 else NORTH
	var dir=1.-side*2.
	if stage==-1 or stage==2:
		progress=minf(1.,progress+dt/(6. if stage==-1 else 10.))
		ferry.position.z=lerpf(from_z,to_z,smoothstep(0.,1.,progress))
		if stage==2:
			g.a=Vector2(-104.,ferry.position.z)
			g.hero.position=surface(g.a)
			g.hero.pose(dt,false,0.)
			if on_lead:
				g.dog=g.a+Vector2(.44,-dir*.86)
				g.theo.position=surface(g.dog)
				g.theo.pose(dt,false,0.)
		else:_to(g,dock,dt)
		if progress>=1.:
			progress=0.
			side=1-side
			if stage==-1:stage=0
			else:
				stage=3
				trail=[g.a]
				leg=[landing]
	elif stage==0:
		if _to(g,dock,dt):stage=1
	elif stage==1:
		if _to(g,Vector2(-104.,from_z),dt):
			stage=2
			progress=0.
	else:
		if _to(g,leg[0],dt):
			dock=leg[0]
			_end(g)
			return
	var focus=g.hero.position+Vector3.UP*1.12
	var offset=Vector3(7.7,3.8,clampf((24.-focus.z)*.34,-5.7,5.7)).rotated(Vector3.UP,swivel)
	offset.y=clampf(offset.y+pitch*5.,1.8,8.)
	g.cam.position=focus+offset
	g.cam.look_at(focus+Vector3(-1.32,.19,0.))

func tick(g,dt):
	work(g,dt)
	if mode=="ferry":
		_cross(g,dt)
		return
	if not leg.is_empty():
		if _to(g,leg.front(),dt):
			leg.pop_front()
			if leg.is_empty() and stop<0:
				_end(g)
				return
	else:_to(g,g.a,dt)
	var aboard=g.a.y>=6.5
	if aboard:
		# Eye-level view under the canopy, including the low sill by Tavia's chart.
		g.hero.visible=false
		var forward=Vector3(g.face.x,0,g.face.y)
		if leg.is_empty():
			forward=[Vector3.BACK,Vector3.LEFT,Vector3.LEFT,Vector3.BACK,Vector3.RIGHT][stop]
		var eye=g.hero.position+Vector3.UP*1.48
		g.cam.position=eye
		g.cam.look_at(eye+forward.rotated(Vector3.UP,swivel)+Vector3.UP*clampf(-pitch-(.81 if stop==3 and leg.is_empty() else .09),-1.6,1.3))
	else:
		g.hero.visible=true
		var focus=g.hero.position+Vector3.UP*1.12
		g.cam.position=focus+Vector3(-1.32,1.1,-3.3).rotated(Vector3.UP,swivel)
		g.cam.look_at(focus)

func input(g,e):
	if mode=="":
		if not g.ost.active and g.menu in ["","pause"] and e is InputEventKey and e.pressed and not e.echo and e.ctrl_pressed and e.keycode==KEY_H:
			g.hud.pending_ctrl=false
			g.show_screen("")
			guide(g)
			return true
		return false
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:g.show_screen("" if g.menu=="pause" else "pause")
		elif g.menu=="pause":
			if e.keycode==KEY_H:
				g.hud.photo=false
				g.to_title()
			elif e.keycode==KEY_ENTER:g.show_screen("")
		elif e.keycode==KEY_F2:g.hud.photo=not g.hud.photo
		elif e.keycode==KEY_F11:g.hud.window_mode()
		elif mode=="ship" and e.keycode in [KEY_E,KEY_SPACE,KEY_R]:tour_next(g,e.keycode==KEY_R)
	elif e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT:look=e.pressed
		if e.button_index==MOUSE_BUTTON_LEFT and e.pressed and g.menu=="" and mode=="ship":
			for hit in g.hud.hot:
				if hit[0].has_point(e.position) and hit[1] in ["kai:back","kai:next"]:
					tour_next(g,hit[1]=="kai:back")
					break
	elif e is InputEventMouseMotion and look and g.menu=="":
		swivel-=e.relative.x*.006
		pitch=clampf(pitch+e.relative.y*.004,-1.,1.)
	return true

func overlay(h):
	if h.g.menu=="pause":
		h.box(h.cx-317,h.cy-68,634,136,h.dark,h.gold,12)
		h.text(h.cx,h.cy-49,"Rast am Westkai",27,h.gold,h.serif,true)
		h.text(h.cx,h.cy+8,"Esc   Weiter      H   Speichern am Anleger und zum Titel",19,h.white,h.body,true)
		return
	if h.photo:return
	var x=h.cx
	var y=h.H-91.
	if mode=="ferry" or not leg.is_empty():
		h.box(x-333,y,666,62,h.dark,h.gold,12)
		var heading="Die Fähre legt gleich an" if stage<0 else "Werftfähre   ·   "+("Zur Helling" if dock==NORTH else "Zum Westkai")
		if mode=="ship":heading="Heimkehr   ·   "+("Landgang" if stop<0 else TOUR[stop][1])
		h.text(x,y+17,heading+"      /      Rechte Maus   Umschauen",19,h.white,h.body,true)
		return
	h.box(x-513,y-64,1026,132,h.dark,h.gold,14)
	h.text(x-483,y-49,"HEIMKEHR    /    "+TOUR[stop][1],23,h.gold,h.serif,false,500)
	h.text(x-483,y-9,TOUR[stop][2],18,h.white,h.body,false,959)
	h.text(x-483,y+25,"Rechte Maus   Umschauen      F2   Foto",16,h.sub)
	h.btn(x+75,y+17,191,40,"R   Zurück an Land","kai:back",0,16)
	h.btn(x+278,y+17,209,40,"E   Weiter" if stop<4 else "E   Von Bord","kai:next",1,16)
