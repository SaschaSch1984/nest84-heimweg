extends RefCounted
## Road travellers are citizens, never combat or loot proxies. Each route is a
## function of the game clock, so a save cannot duplicate a caravan or patrol.
const Cart=preload("res://roadcart811.gd")
const TRADER="travelling811"
const STOP=Vector2(3.2,12.5)
const CART_STOP=Vector2(5.,10.5)
const HORSE=2.48
# Name, role, model, base colour, speed, starting stride, wait at each end, route.
const ROSTER={
	"bridge811":["Falk","Brückenwache","man",5,1.31,38.,6.,
		[Vector2(-2.16,-7.),Vector2(-2.16,40.),Vector2(-2.16,42.),Vector2(3.45,42.)]],
	"patrol811":["Borik","Südwache","father",8,1.46,7.,4.,
		[Vector2(2.35,39.2),Vector2(2.35,85.4)]],
	"ranger811":["Tessa","Fährtenleserin","ally2",-1,1.75,70.,8.,
		[Vector2(-1.04,13.),Vector2(-1.04,89.)]],
	"wanderer811":["Merik","Wandermagier","ally1",-1,1.42,42.,11.,
		[Vector2(-16.,.2),Vector2(-16.,-5.),Vector2(.07,-5.),Vector2(.07,34.4)]]}
const WATCH=["bridge811","patrol811"]
var g
var wagon
var horse
var trading_day=-1
var next_tick=0.
var _active=false
var _routes={}
var _entry
var _exit
var _company={}
var _last_day=-1
var _last_hour=-1.

func clear():
	# Main clears the actor pool once for all modules after this hook.
	_active=false
	trading_day=-1
	next_tick=0.
	wagon=null
	horse=null
	_company={}
	_last_day=-1
	_last_hour=-1.

func _road(points):
	var lengths=[0.]
	for j in range(1,points.size()):
		lengths.append(lengths.back()+points[j].distance_to(points[j-1]))
	return {"path":points,"s":lengths,"length":lengths.back()}

func _point(route,meters):
	var p=route.path
	if meters<=0.:return p[0]
	for k in range(1,p.size()):
		if meters<=route.s[k]:
			return p[k-1].lerp(p[k],inverse_lerp(route.s[k-1],route.s[k],meters))
	return p.back()

func _build_roads():
	if not _routes.is_empty():return
	for id in ROSTER:_routes[id]=_road(ROSTER[id][7])
	# The horse turns on the dry north bank, keeping the whole wagon out of
	# the river. Both paths meet in the same position, facing south.
	var inbound=[Vector2(1.4,88.),Vector2(1.4,CART_STOP.y)]
	for i in range(1,21):
		inbound.append(Vector2(3.2,CART_STOP.y)+Vector2.LEFT.rotated(i*PI/20.)*1.8)
	_entry=_road(inbound)
	var outbound=[CART_STOP]
	for i in range(1,21):
		var u=i/20.
		outbound.append(Vector2(lerpf(5.,1.4,smoothstep(0.,1.,u)),CART_STOP.y+4.6*u))
	outbound.append(Vector2(1.4,88.))
	_exit=_road(outbound)

func spawn():
	if g.room!="" or _active:return
	_active=true
	_build_roads()
	wagon=Cart.new()
	g.world.add_child(wagon)
	g.actor_pool.append(wagon)
	wagon.build()
	horse=g.make_actor("horse",CART_STOP)
	horse.visible=false
	wagon.visible=false
	tick(0.)

func _add(id,model,title,p,style):
	g.new_npc(id,p,model,title)
	var n=g.npcs[id]
	# Own rotation and posing so walkers don't moonwalk when approached.
	n.fixed=true
	n.road811=true
	n.moving=false
	n.fresh=true
	if style>=0:n.ob.life_style(style)
	if id!=TRADER:wagon.kit(n.ob,id in WATCH)
	else:wagon.guild_chain(n.ob)
	return n

func _remove(id):
	if not g.npcs.has(id):return
	var n=g.npcs[id]
	g.npcs.erase(id)
	g.actor_pool.erase(n.ob)
	n.ob.visible=false
	n.ob.queue_free()
	if g.near==id:g.near=""
	if g.track==id:
		g.route.clear()
		g.track=g.story.next_goal()

func _place(n,p,forward,moving,dt):
	if not g.passable(p):p=g.freepoint(p)
	var dist=g.a.distance_squared_to(p)
	n.p=p
	n.moving=moving
	n.ob.visible=dist<4900.
	n.ob.body.visible=dist<1444.
	n.ob.position=g.v3(p)
	var yaw=g.angle(p.direction_to(g.a)) if not moving and dist<16. and dist>.03 else g.angle(forward)
	n.ob.rotation.y=yaw if n.fresh or dist>=1444. else lerp_angle(n.ob.rotation.y,yaw,1.-exp(-dt*9.))
	n.fresh=false
	if dist<1444.:
		if dist<36. or n.ob.noticed:n.ob.notice(dt,g.a-p)
		n.ob.pose(dt,moving,0.)

func _walker(id,t,dt):
	var row=ROSTER[id]
	if id not in WATCH and (g.s.hour<6. or g.s.hour>=21.):
		_remove(id)
		return
	var route=_routes[id]
	var half_cycle=route.length+row[6]*row[4]
	var phase=fposmod(t*row[4]+row[5],half_cycle*2.)
	var returning=phase>=half_cycle
	var stride=phase-half_cycle if returning else phase
	var offset=route.length-stride if returning else stride
	var p=_point(route,offset)
	var n=g.npcs[id] if g.npcs.has(id) else _add(id,row[2],row[0]+" · "+row[1],p,row[3])
	var index=clampf(offset,0.,route.length)
	var direction=_point(route,index+.45)-_point(route,index-.45)
	if returning:direction=-direction
	if stride>=route.length:direction=direction.rotated(.5*PI)
	_place(n,p,direction,stride<route.length,dt)

func _trade(dt):
	if g.s.hour<7. or g.s.hour>=19.:
		if trading_day!=-1:
			_remove(TRADER)
			trading_day=-1
			_company={}
			horse.visible=false
			wagon.visible=false
		return
	if trading_day!=g.s.day:
		_company=g.realms.caravan()
		_add(TRADER,_company.model,_company.trader+" · Karawane",STOP,_company.id+2)
		trading_day=g.s.day
	var n=g.npcs[TRADER]
	var inbound=g.s.hour<8.
	var parked=not inbound and g.s.hour<18.
	var center=CART_STOP
	var forward=Vector2.DOWN
	var dist=0.
	var moving=false
	if not parked:
		var route=_entry if inbound else _exit
		# Keep the time of arrival fixed for every pace setting.
		var factor=(g.s.hour-8. if inbound else g.s.hour-18.)*2.5*g.s.tempo*1.28
		var m=(route.length if inbound else 0.)+factor
		moving=m>0. and m<route.length
		m=clampf(m,0.,route.length)
		center=_point(route,m)
		forward=(_point(route,m+.42)-_point(route,m-.42)).normalized()
		var left=route.length-m if inbound else m
		forward=Vector2.DOWN.slerp(forward,smoothstep(0.,.33,left))
		dist=m-route.length if inbound else m
	var along=1.-smoothstep(.15,4.,absf(dist))
	var rider=center+forward.rotated(.5*PI)*(1.12+.68*along)+forward*(2.*along)
	var mare=center+forward*HORSE
	_place(n,rider,forward if moving else Vector2.LEFT,moving,dt)
	var visible=center.distance_squared_to(g.a)<2500.
	horse.visible=visible
	wagon.visible=visible
	if not visible:return
	wagon.position=g.v3(center)
	wagon.rotation.y=g.angle(forward)
	wagon.roll(dist)
	horse.position=g.v3(mare)
	horse.rotation.y=wagon.rotation.y
	if visible:horse.pose(dt,moving,0.)

func tick(dt):
	if not _active or g.room!="":return
	next_tick-=dt
	var changed=g.s.day!=_last_day or absf(g.s.hour-_last_hour)>.02
	if not changed and next_tick>0.:return
	_last_day=g.s.day
	_last_hour=g.s.hour
	# Distant villages pay only for one timetable update per half second.
	var distant=absf(g.a.x)>91. or g.a.y< -84. or g.a.y>165.
	next_tick=.5 if distant else 0.
	var t=((g.s.day-1)*24.+g.s.hour-9.)*g.s.tempo*2.5
	for id in ROSTER:_walker(id,t,dt)
	_trade(dt)

func near_caravan():
	return _active and g.room=="" and g.s.hour>=7. and g.s.hour<19. and trading_day==g.s.day and g.npcs.has(TRADER) and g.a.distance_squared_to(g.npcs[TRADER].p)<3.15*3.15

func _line(id):
	if id=="bridge811":
		if g.s.hour>=8. and g.s.hour<18.:
			return "„Siehst du den grünen Wagen am Brückenmarkt? %s bringt Ware aus %s. Um sechs am Abend geht es wieder nach Süden.“"%[_company.trader,_company.realm]
		if g.s.hour<7. or g.s.hour>=19.:
			return "„Nachts zählen wir Laternen. Fehlt am Ufer ein Licht, gehe ich nachsehen. Die Händler kommen erst morgen früh.“"
		return "„Immer den Hufspuren nach. Die Karawane ist auf dem Südweg. Wenn du sie einholst, kannst du unterwegs handeln.“"
	if id=="patrol811":
		var city=g.city.d.get("council812",{})
		if g.s.day<city.get("blocked",0):
			return "„Die Räuber haben draußen einen Wagen abgefangen. Seitdem lassen wir keinen Fuhrmann mehr allein auf den Südweg.“"
		if city.get("guests",0)>0:
			return "„Am Kräuterhaus stehen Zelte. Die Familien dort haben eine lange Reise hinter sich. Heute bringen wir ihnen Brot.“"
		if g.s.day<city.get("escort",0):
			return "„Der Rat zahlt die Reiter. Zwei vorne, einer beim letzten Wagen. Ich wünschte, wir hätten das Geleit jeden Tag.“"
		if g.s.weather in [1,2,3]:
			return "„Bei dem Wetter hörst du ein Rudel lange bevor du es siehst. Bleib bis zum Morgen auf der Stadtseite, wenn du unsicher bist.“"
		return "„Bis zur Südwache bleibt die Straße sicher. Draußen gehen wir die Meilensteine ab. Gerade im Wald lohnt sich ein Blick zurück.“"
	if id=="ranger811":
		if g.s.theo_found and g.theo.visible:return "„Dein Dackel prüft jede Spur zweimal. Der sucht bestimmt etwas Wertvolles. Oder das Stück Schinken in meiner Tasche.“"
		return "„Eine breite Spur kann von drei Schleimen stammen. Oder von einem einzigen, der sehr gut gegessen hat. Ich zähle lieber die Abdrücke am Wegrand.“"
	return "„Ich habe in der Laterne zwei verschiedene Geschichten über dieselbe Grenze gehört. Die Gilde schreibt wenigstens dazu, wann der Bote ankam.“"

func interact(id):
	if id==TRADER:
		if near_caravan():g.realms.open_trade()
		return true
	if not id in ROSTER:return false
	if not _active or not id in g.npcs or g.a.distance_to(g.npcs[id].p)>=3.15:return true
	g.npcs[id].ob.rotation.y=g.angle(g.a-g.npcs[id].p)
	var options=[["Gildenpost","realms:news"]]
	if id=="bridge811" and g.s.hour>=8. and g.s.hour<18.:options.append(["Zur Karawane","walk:"+TRADER])
	elif id=="ranger811":options.append(["Zur Abenteurergilde","walk:gilde"])
	elif id=="wanderer811":options.append(["Weltkarte","realms:map"])
	else:options.append(["Zur Laterne","walk:taverne"])
	if id in ["ranger811","wanderer811"] and "guild813" in g:options.append(["Mitgliederbuch","press813:guild"])
	options.append(["Gute Reise","close"])
	g.story.dialog(ROSTER[id][0],_line(id),options,ROSTER[id][1]+"   /   "+("Aurecanto" if id in WATCH else "Auf Wanderschaft"))
	return true
