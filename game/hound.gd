extends RefCounted
## A short walk is separate from Theo's story, inventory, talents and health.
## Deadlines are absolute world hours. Walking routes are ephemeral, goals
## and clues reconstructible from the room and trip in the save.
var g
var d={}
var feet
var away_path=[]
var away_pos=Vector2.ZERO
var place=Vector2.ZERO
var trail_time=0.
var note=""
var mood=""
var idle=0.
var play=0.
var leap=0.
var preview
var portrait
var viewed=0
var recent=-1
const AUTO_RECT=Rect2(-27,-15,49,60)
const MARK="sniffpaws"
const FIND="sniffdog"
# room, title, first sign, second sign, reunion, short diary entry,
# desired first, second and final locations, reputation holder.
const WALKS=[
	["","Schmiere an der Schnauze","Ein schwarzer Tupfer neben einem Pfotenabdruck. Jemand hat in Karls Öllappen gebissen.","Die Spur führt zwischen den Werkbänken hindurch. Bei jedem Klacken vom Schraubenschlüssel wedelt etwas unter einer Bank.","Karl hält dir ein Stück Brot hin. „Erst hat er mir die Mutter geklaut. Dann hat er sie zurückgebracht. Sechs Mal.“ Theo legt eine siebte auf deinen Stiefel.","Bei Karl eine Mutter gegen ein Stück Brot getauscht.",Vector2(-3,6),Vector2(-6,-1),Vector2(-11,-7),""],
	["","Ein Napf zu viel","Die Wache erzählt von einem sehr kleinen Reisenden ohne Papiere. Auf der Straße liegt eine halb ausgewickelte Serviette.","Das Band trägt eine schwarze Rose. Unter dem Torbogen hörst du Yuna lachen.","„Ich habe ihm wirklich nichts gegeben.“ Yuna hebt beide Hände. Theo sitzt vor einem blank geleckten Teller. Yuna seufzt. „Na schön. Aber die zweite Scheibe hat er sich selbst genommen.“","Yuna hat die Leberwurst wieder nicht gut genug versteckt.",Vector2(3,2),Vector2(12,9),Vector2(23,11),"yuna"],
	["","Der vergessene Zoll","An der alten Brücke zieht sich eine winzige Rille durch den Staub. Daneben ein Fleck roter Stoff.","Hier stecken Späne von einem Stock mit der Aufschrift „Zoll“. Im Gras ist ein viel zu langer Schatten.","Vor einer Reihe Stöckchen wartet Theo auf Bezahlung. Ein Kaufmann hat ihm eine Kupfermünze hingelegt. Die verschwindet sofort unter der linken Pfote.","Einen halben Vormittag lang Brückenzoll erhoben.",Vector2(-3,8),Vector2(0,16),Vector2(3,26),""],
	["","Gesucht wird ein Kissen","Der Wirt zeigt auf einen langen Streifen Mehl. Er endet genau auf Dackelhöhe unter der Tür.","Unter der Bank steckt eine Feder. Von drinnen fällt orangefarbenes Licht auf zwei nasse Ohren.","Der Wirt kniet vor einem kleinen Berg Decken. „Würdest du bitte dein Kopfkissen abholen?“ Erst als du „Frühstück“ sagst, regt sich die oberste Decke.","Vor der Laterne unter einer frisch gewaschenen Decke geschlafen.",Vector2(0,10),Vector2(-8,10),Vector2(-14,4),""],
	["taverne","Der beste Platz am Feuer","Dünne Scheiben Wurst waren hier auf einem Brett angerichtet. Die Betonung liegt auf waren.","Vorne am Schanktisch hört man jemanden leise schnarchen. Es riecht nach warmem Fell.","Der Wirt zeigt zum Kamin. „Er hat meinen Platz. Er hat mein Abendbrot. Bleibt die Frage, wer von uns beiden jetzt die Gäste bedient.“","Dem Wirt den Platz am Kamin stibitzt.",Vector2(1,2),Vector2(-4,-3),Vector2(-10,1),""],
	["rosen","Das große Küchengeheimnis","Auf dem Weg zur Speisekammer fällt dir ein leerer Teller auf. Daneben liegt eine Gabel, noch sauber.","Die letzte Scheibe Leberwurst fehlt. Jemand hat einen Küchenstuhl an die Arbeitsplatte geschoben.","„Ich? Niemals!“ Yuna streicht eine Falte aus der Schürze. In ihrer Tasche knistert es. Theo steht stramm wie die Ehrenwache und hebt eine Pfote.","Von Yuna zum obersten Küchenwächter befördert.",Vector2(-2,9),Vector2(-7,-3),Vector2(-14,-10),"yuna"],
	["haus","Was unter dem Bett liegt","Die linke Socke ist weg. Die rechte hast du im Wassernapf gefunden.","Direkt neben dem Ofen liegt eine feuchte Wäscheklammer. Ein leises Schnaufen kommt aus dem Schlafzimmer.","Unter dem Bett liegen sieben Socken. Genau eine davon gehört dir. Theo wedelt so kräftig, dass die Matratze hüpft.","Seine Sockensammlung um eine linke Socke erweitert.",Vector2(2,3),Vector2(-4,1),Vector2(4,-6),""],
	["","Ein Brief an die Gilde","Ein Tropfen der blauen Tinte aus der Gildenhalle klebt unter einem Pfotenabdruck.","Auf einem Zettel stehen vier schiefe Abdrücke und ein dicker Klecks. Mira hat sie sorgfältig abgestempelt.","„Ein gültiger Antrag“, sagt Mira todernst. „Er beantragt einen eigenen Feiertag. Die drei Unterschriften rechts unten sind auch von ihm.“","Bei Mira den Tag des Dackels beantragt.",Vector2(3,10),Vector2(-7,-3),Vector2(-19,-5),"mira"]
]
func now():return float(g.s.day-1)*24.+g.s.hour
func init_save():
	var src=g.s.get("hund",{})
	if not src is Dictionary:src={}
	d={"auto":true,"cart":true,"joined":false,"until":0.,"due":0.,"trip":-1,"clue":0,"last":-1,"trips":0,"found":0,"seen":[],"mem":[],"food":0,"pets":0,"love":0,"started":0,"given":0,"known":[],"prev":"","ask":""}
	for k in d:
		if typeof(src.get(k))==typeof(d[k]):d[k]=src[k]
	d.trip=clampi(d.trip,-1,WALKS.size()-1)
	d.clue=clampi(d.clue,0,2)
	d.love=clampi(d.love,0,100)
	if not g.s.theo_found:d.trip=-1
	g.s.hund=d
	note=""
	viewed=0
	recent=-1
func clear():
	feet=null
	away_path.clear()
	away_pos=Vector2.ZERO
	trail_time=0.
	idle=0.
	play=0.
	leap=0.
	mood=""
	if is_instance_valid(preview):preview.queue_free()
	preview=null
	portrait=null
func away():return not d.is_empty() and d.trip>=0 and g.s.theo_found
func spawn():
	if not g.s.theo_found:return
	_ready_for_walk()
	if not away():return
	if g.room==WALKS[d.trip][0] and now()<d.until:
		_place()
		away_pos=place
		g.theo.position=g.v3(place)
	else:recall(false)
func _ready_for_walk():
	if not d.joined:
		d.joined=true
		d.due=now()+1.25
		_memory("Zum ersten Mal wieder zusammen. Selbst der Regen riecht nach Zuhause.")
func _memory(line):
	d.mem.push_front([g.s.day,line])
	if d.mem.size()>16:d.mem.pop_back()
	viewed=0
func _heart(n):
	d.love=mini(100,d.love+n)
func new_day(_day):
	if not d.is_empty() and away() and now()>=d.until:recall(false)
func _select():
	match g.room:
		"taverne":return 4
		"rosen":return 5
		"haus":return 6 if g.atlas.lease.home_access() else -1
		"":
			if not AUTO_RECT.has_point(g.a):return -1
			var initial=[0,1,2,7]
			if g.s.weather in [1,3]:initial.push_front(3)
			elif g.s.hour<6 or g.s.hour>=20:initial=[3,7,0,2,1]
			else:initial.append(3)
			if g.s.rose<0:initial.erase(1)
			for i in initial:
				if not i in d.seen and i!=d.last:return i
			initial.erase(d.last)
			return initial[(g.s.day+d.trips*7)%initial.size()]
	return -1
func _why(auto):
	if not g.s.theo_found:return "Theo wartet noch auf eure erste Begegnung."
	if g.moped.riding() or g.company.riding:return "Steig für eine Gassirunde erst ab."
	if g.room=="rosen" and g.s.rose<0:return "In diesem Haus muss Theo heute bei dir bleiben."
	if g.room=="haus" and not g.atlas.lease.home_access():return "Bei der Besichtigung bleibt Theo an deiner Seite."
	if _select()<0:return "Freilauf gibt es in Aurecanto, der Taverne, dem Stadthaus und bei den Rosen."
	if g.saga.nose.sleeping>0.:return "Lauf ein paar Schritte, damit Theo wach wird."
	if d.started==g.s.day:return "Ein Ausflug reicht für heute. Morgen geht es weiter."
	if (g.battle.calm<4. and (auto or g.units.any(func(u):return u.hp>0 and u.p.distance_to(g.a)<12.))) or g.s.hp<=0:return "Lass die Gefahr erst vorüberziehen."
	if g.room=="" and (g.s.rose<0 and g.a.x>12.):return "Der Rosenhof ist gerade kein guter Ort für einen Ausflug."
	return ""
func _begin(auto):
	if away():return
	note=_why(auto)
	if note!="":return
	_ready_for_walk()
	d.trip=_select()
	d.started=g.s.day
	d.trips+=1
	d.until=now()+1.5
	d.due=now()+46.+float((d.trip*7+d.trips*3)%48)
	d.clue=0
	d.prev=g.track
	d.ask=""
	_place()
	away_pos=g.freepoint(g.dog)
	away_path.clear()
	var route=g.grid.get_id_path(Vector2i(away_pos.round()),Vector2i(place.round()))
	for j in range(1,route.size()):away_path.append(Vector2(route[j]))
	if away_path.is_empty():away_pos=place
	if not auto:g.show_screen("")
	g.toast("Theo ist auf Streifzug   ·   N für Spuren oder Rückruf")
	g.snd("bark")
	g.save_game()
func _place():
	var w=WALKS[d.trip]
	place=g.freepoint(w[8])
	_place_hint()
func _place_hint():
	_remove_hint()
	if not away():return
	var w=WALKS[d.trip]
	if d.clue<2:
		g.new_npc(MARK,w[6+d.clue],"","Kleine Pfoten" if d.clue==0 else "Theos Spur")
		feet=g.trail.paws(g.npcs[MARK].p,g.npcs[MARK].p.direction_to(w[7+d.clue]),Color("ffba63"))
	else:
		g.new_npc(FIND,place,"","Theo abholen")
		g.npcs[FIND].ob.scale=Vector3.ONE*.65
func _remove_hint():
	for k in [MARK,FIND]:
		if k in g.npcs:g.saga.nose.remove(k)
	if is_instance_valid(feet):
		g.actor_pool.erase(feet)
		feet.visible=false
		feet.queue_free()
	feet=null
func _leave():
	var tracking=g.track in [MARK,FIND] or (d.ask!="" and g.track==d.ask)
	if tracking:g.route.clear()
	_remove_hint()
	if tracking:g.track=d.prev if d.prev in g.npcs else g.story.next_goal()
	d.prev=""
	d.ask=""
	away_path.clear()
	d.last=d.trip
	d.trip=-1
	d.clue=0
	d.until=0.
	if is_instance_valid(g.theo):
		g.theo.visible=g.s.theo_found and g.menu!="dialog"
		g.theo.rotation=Vector3(0,g.hero.rotation.y,0)
		g.dog=g.freepoint(g.a+Vector2(1,.5))
		g.theo.position=g.v3(g.dog)
	leap=1.
func recall(sound=true):
	if not away():return
	_leave()
	note="Zwei kurze Pfiffe. Theo flitzt zurück." if sound else "Theo ist von seinem Streifzug zurück."
	_memory(note)
	if sound:
		g.snd("bark")
		g.pulse(g.dog,g.GOLD,.88)
	if not g.is_switching:g.toast(note)
func _target():
	return MARK if d.clue<2 else FIND
func _follow():
	if not away():return
	var key=_target()
	if not key in g.npcs:_place_hint()
	d.ask=""
	g.route.clear()
	g.walk_to(key)
	if g.a.distance_to(g.npcs[key].p)<2.4:interact(key)
func _reunion():
	var i=d.trip
	var w=WALKS[i]
	var first=not i in d.seen
	if first:d.seen.append(i)
	d.found+=1
	var old=d.love
	_heart(5)
	var gift=2 if d.love>=25 else 1
	d.given+=gift
	var money=4 if i==2 else 0
	if money:g.s.coins+=money
	var name=w[9]
	if name!="":g.atlas.rep(name,1)
	_leave()
	_memory(w[5])
	if d.found==1:g.worldbook.record("Vier kurze Beine",w[5])
	if first and d.seen.size()==WALKS.size():g.worldbook.record("Der Tag des Dackels","Theo hat alle acht Streifzüge gemeistert. Mira darf jetzt den Feiertag verkünden.")
	note="Ab 25 Vertrauen bringt Theo zwei Scheiben mit."
	g.snd("bark")
	g.pulse(g.dog,g.GOLD,1.3)
	g.story.dialog(w[1],w[4],[["Kraulen","trail:pet"],["Pfotenbuch","worldbook:hound"],["Weiter","close"]],"Theo   ·   +%d Vertrauen   ·   +%d Leberwurst"%[d.love-old,gift]+("   ·   +4 Kupfer" if money else ""))
	_closeup()
func _closeup():
	if not g.s.theo_found or g.moped.riding() or not is_instance_valid(g.theo):return
	var center=g.dog
	var front=g.a.direction_to(center)
	if front.length()<.1:front=Vector2.RIGHT
	for r in [0.,1.3,-1.3,PI]:
		var dir=front.rotated(r)
		if not g.passable(center+dir*1.72):continue
		g.cam.position=g.v3(center+dir*1.72,1.02)
		g.cam.look_at(g.v3(center,.095))
		g.hero.visible=false
		g.theo.visible=true
		g.theo.rotation.y=g.angle(dir)+.52
		g.theo.pose(.2,false,0.)
		g.theo.rig.head.rotation.y=-.37
		g.theo.rig.head.rotation.z=.22
		return
# An optional local witness can reveal the last stop early. Ordinary E
# conversations keep priority until the player explicitly asks for this.
const WITNESSES=[
	["karl","Karl fragen","„Mein Öllappen läuft neuerdings von allein. Schau mal, was da unter meiner Werkbank hervorguckt.“"],
	["brannok","Brannok fragen","„Die Küche hat einen Boten geschickt. Er sollte Yuna den Teller bringen. Der Bote ist noch da. Auf dem Teller ist nichts mehr.“"],
	["jorin","Jorin fragen","„Auf der Südbrücke nimmt jetzt jemand Wegezoll. Angeblich reicht auch ein Stöckchen.“"],
	["mira","Mira fragen","„Der Wirt hat eben eine zweite Decke bestellt. Kleine Größe, aber bitte in Überlänge. Frag mal vor der Laterne.“"],
	["innkeeper","Wirt fragen","„Vor dem Kamin. Sag ihm bitte, dass ich meinen Platz nachher zurückhaben will.“"],
	["kitchen","Küche prüfen","Von der Speisekammer her hörst du Yuna flüstern. „Die letzte Scheibe teilen wir, ja?“"],
	["stove","Ofen prüfen","Das Muster auf dem Staub am Ofen kommt dir bekannt vor. Nackte Sockenfüße und vier Pfoten, alle acht Schritte bis zum Bett."],
	["misao","Misao fragen","„Ich habe ihm eine Feder geliehen. Was kann schon passieren, habe ich gedacht. Dann ist er zu Mira gerannt.“"]
]
func _ask():
	if not away() or d.clue>=2:return
	var k=WITNESSES[d.trip][0]
	if not k in g.npcs:return
	d.ask=k
	g.route.clear()
	g.walk_to(k)
	if g.a.distance_to(g.npcs[k].p)<2.4:interact(k)
func interact(k):
	if not away() or not k in g.npcs or g.a.distance_to(g.npcs[k].p)>3.15:return false
	if k==d.ask and d.clue<2 and k==WITNESSES[d.trip][0]:
		d.clue=2
		d.ask=""
		g.track=FIND
		g.near=k
		_place_hint()
		g.story.dialog(g.title_for(k),WITNESSES[d.trip][2],[["Theo holen","hound:follow"],["Pfeifen","hound:recall"],["Später","close"]],"Theos Streifzüge   /   Jemand hat ihn gesehen")
		return true
	if k!=_target():return false
	if d.clue==2:_reunion()
	else:
		var w=WALKS[d.trip]
		var line=w[2+d.clue]
		d.clue+=1
		_place_hint()
		g.story.dialog(w[1],line,[["Weiter zur Spur" if d.clue==1 else "Theo holen","hound:follow"],["Pfeifen","hound:recall"],["Später","close"]],"Theo   /   Spur %d von 2"%d.clue)
	return true
func _wander(dt):
	var w=WALKS[d.trip]
	if now()>=d.until or w[0]!=g.room or g.moped.riding() or g.company.riding or g.s.hp<=0 or (g.battle.calm<.3 and g.room=="" and g.battle._nearest(g.a,11.)!=null) or (g.room=="" and g.a.length()>83.) or g.track in ["scent","scentkey","scentgold","lina","asgard"] or g.saga.nose.sleeping>0.:
		recall(false)
		return
	var moving=not away_path.is_empty()
	if moving:
		var p=away_path[0]
		away_pos=away_pos.move_toward(p,dt*4.45)
		if away_pos.distance_to(p)<.12:away_path.pop_front()
		g.theo.rotation.y=g.angle(away_pos.direction_to(p))
	else:
		away_pos=place
		g.theo.rotation.y=g.angle(away_pos.direction_to(g.a))
	g.theo.position=g.v3(away_pos)
	g.theo.visible=away_pos.distance_to(g.a)<65.
	g.theo.pose(dt if moving else 0.,moving,0.)
	if not moving:
		g.theo.rig.head.rotation.x=-.42+.14*sin(g.age*4.)
		g.theo.rig.tail.rotation.y=.79*sin(g.age*11.)
	if g.track in [MARK,FIND] and g.track in g.npcs:
		trail_time-=dt
		if trail_time<=0:
			trail_time=.72
			var dir=g.a.direction_to(g.npcs[g.track].p)
			if g.route.size()>4:dir=g.a.direction_to(g.route[3])
			for j in 3:g.pulse(g.a+dir*(j*.86+1.1)+dir.orthogonal()*(.13 if j%2 else -.13),g.GOLD,.137,.74)
func board():
	if not is_instance_valid(g.moped.vehicle):return
	if away():recall(false)
	var on=g.s.theo_found and d.get("cart",true)
	g.moped.vehicle.sidecar(on)
	if on and not "cart" in d.known:
		d.known.append("cart")
		_memory("Die erste Fahrt im Beiwagen. Das linke Ohr ist noch unterwegs.")
func dismount():
	if not g.s.theo_found or not is_instance_valid(g.theo):return
	g.theo.rotation=Vector3(0,g.hero.rotation.y,0.)
	g.dog=g.freepoint(g.a+Vector2(1,.7))
	g.theo.position=g.v3(g.dog)
func passenger():
	if not g.s.theo_found or not d.get("cart",true):return
	var bike=g.moped.vehicle
	if not is_instance_valid(bike):return
	if not is_instance_valid(bike.pod) or not bike.pod.visible:board()
	var v=g.moped.vel/16.67
	g.theo.visible=true
	var offset=bike.PILLOW+Vector3(0,.046+.01*sin(g.age*11.)*v,0)
	g.theo.position=bike.to_global(offset)
	g.theo.basis=bike.basis.orthonormalized()
	g.dog=g.flat(g.theo.position)
	var r=g.theo.rig
	r.head.rotation.y=.27*sin(g.age*1.78)
	r.head.rotation.x=.114+.04*sin(g.age*3.)
	for i in [-1,1]:
		r["ear"+str(i)].rotation.x=-v*(1.17+.16*sin(g.age*13.+i))
		r["ear"+str(i)].rotation.z=i*(.18+v*.19)
func pet():
	if not g.s.theo_found:return
	if away():recall()
	play=5.8
	if d.pets!=g.s.day:
		d.pets=g.s.day
		_heart(2)
		if d.love in [2,10,50,100]:_memory("Die Stelle hinter dem linken Ohr. Genau da.")
func tick(dt):
	if not g.s.theo_found:return
	_ready_for_walk()
	if away():
		_wander(dt)
		return
	if g.moped.riding() and d.cart:
		mood="Fahrtwind im Fell"
		return
	if g.saga.nose.sleeping>0.:
		mood="Auf dem Kopfkissen"
		return
	if g.running:idle=0.
	else:idle+=dt
	if d.auto and now()>=d.due and idle>1.8 and g.route.is_empty() and g.track not in ["scent","scentkey","scentgold","lina","asgard"] and g.s.hour>6 and g.s.hour<22 and int(g.age*3)!=recent:
		recent=int(g.age*3)
		if _why(true)=="":
			_begin(true)
			return
	var head=g.theo.rig.head
	var tail=g.theo.rig.tail
	if play>0. or leap>0.:
		play=maxf(0.,play-dt)
		leap=maxf(0.,leap-dt)
		g.theo.rotation.y=g.angle(g.dog.direction_to(g.a))
		g.theo.position.y=g.height(g.dog)+absf(sin(leap*TAU))*.11*leap
		tail.rotation.y=sin(g.age*21.)*1.1
		head.rotation.z=.20*sin(g.age*4.)
		head.rotation.x=.29
		mood="Zufrieden"
	elif g.running:mood="Bei Fuß"
	elif g.room=="" and g.s.weather in [1,3]:
		mood="Bloß ins Trockene"
		head.rotation.x=-.3
		tail.rotation.x=.97
		if fmod(g.age,6.)<.6:g.theo.rig.trunk.rotation.z=.29*sin(g.age*34.)
	elif g.room in ["taverne","haus","rosen","wagen"] and idle>5.:
		mood="Döst am Feuer" if "hearth" in g.npcs and g.dog.distance_to(g.npcs.hearth.p)<5. else "Döst vor sich hin"
		g.theo.body.position.y=-.103+.006*sin(g.age*2.)
		head.rotation.x=-.69
		tail.rotation.x=.91
		for i in 4:g.theo.rig["paw"+str(i)].rotation.x=1.28 if i<2 else -1.26
	elif idle>8. and fmod(idle,14.)<5.:
		mood="Die Nase im Gras"
		head.rotation.x=-.83+.059*sin(g.age*13.)
		head.rotation.y=.37*sin(g.age*3.)
	else:
		mood="Aufmerksam"
		var visitor=g.near
		if visitor in g.npcs and not g.npcs[visitor].item:
			var dir=g.dog.direction_to(g.npcs[visitor].p)
			g.theo.rotation.y=lerp_angle(g.theo.rotation.y,g.angle(dir),1.-exp(-dt*5.))
			var known=visitor in d.known
			mood="Freudiges Wiedersehen" if known else "Vorsichtig neugierig"
			if known:tail.rotation.y=sin(g.age*19.)*.91
			else:
				head.rotation.z=.39
				if idle>4. and not visitor.begins_with("life") and visitor not in d.known and d.known.size()<80:
					d.known.append(visitor)
					if visitor in ["yuna","mira","karl","liora"]:_memory("Heute durfte "+g.title_for(visitor)+" hinter die Ohren fassen.")
func act(id):
	if not g.s.theo_found:
		if id=="start":g.trail.hint()
		return
	if away() and now()>=d.until:recall(false)
	match id:
		"follow":
			if away():_follow()
			else:g.show_screen("")
		"release":_begin(false)
		"ask":_ask()
		"recall":
			if away():recall()
			g.show_screen("")
		"auto":
			d.auto=not d.auto
			if not d.auto:recall()
			note="Theo sucht sich wieder selbst seine Runden aus." if d.auto else "Er bleibt bei dir. Du kannst ihn weiter selbst losschicken."
		"cart":
			d.cart=not d.cart
			if g.moped.riding():
				board()
				if d.cart:passenger()
				else:dismount()
			note="Der Beiwagen fährt mit, sobald du die Rote rufst." if d.cart else "Theo läuft wieder neben der Roten her."
		"pet":
			g.saga.nose.pet()
			g.snd("bark")
			note="Für einen Moment zählen nur ihr beide."
		"treat":
			if d.food==g.s.day:
				note="Das war für heute genug. Morgen gibt es wieder eine Scheibe."
			elif d.given<1 and g.s.coins<2:
				note="Eine Scheibe kostet zwei Kupfer."
			else:
				if d.given>0:d.given-=1
				else:g.s.coins-=2
				d.food=g.s.day
				var called=away()
				if called:recall()
				play=9.
				leap=1.
				g.snd("bark")
				note="Ein Rascheln im Papier. Schon ist er wieder da!" if called else "Der letzte Krümel hängt an seiner Nase."
				_heart(4)
				_memory("Auf Leberwurst höre ich sogar mit beiden Ohren." if called else "Die Scheibe war eindeutig zu dünn.")
				g.saga.nose.d.recall=0.
		"nose":g.saga.open(5)
		"prev","next":
			if d.mem.size()>0:viewed=posmod(viewed+(1 if id=="next" else -1),d.mem.size())
	g.save_game()
func _time():
	var mins=int(ceil(60.*maxf(0.,d.until-now())))
	return "%d h %02d min"%[int(mins/60),mins%60]
func _face(h,x,y):
	if DisplayServer.get_name()=="headless":
		g.saga.emblem(h,Vector2(x+169,y+105),5,62.)
		return
	if not is_instance_valid(preview):
		preview=SubViewport.new()
		preview.own_world_3d=true
		preview.transparent_bg=true
		preview.size=Vector2i(668,414)
		preview.msaa_3d=Viewport.MSAA_2X
		h.add_child(preview)
		var eye=Camera3D.new()
		eye.fov=29
		preview.add_child(eye)
		eye.current=true
		eye.position=Vector3(1.48,.81,-1.23)
		eye.look_at(Vector3(0,.348,-.067))
		var env=Environment.new()
		env.background_mode=Environment.BG_COLOR
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("fbeedb")
		env.ambient_light_energy=.71
		eye.environment=env
		for row in [[Vector3(-32,141,0),"ffedc5",1.58],[Vector3(-13,-126,0),"ffb66d",.86],[Vector3(-17,-18,0),"a5eeff",1.47]]:
			var light=DirectionalLight3D.new()
			preview.add_child(light)
			light.rotation_degrees=row[0]
			light.light_color=Color(row[1])
			light.light_energy=row[2]
		portrait=g.actor_script.new()
		preview.add_child(portrait)
		portrait.setup("theo")
	var stamp=Time.get_ticks_msec()/1000.
	portrait.pose(.016,false,0.)
	portrait.rig.head.rotation.y=-.63+.21*sin(stamp*1.6)
	portrait.rig.head.rotation.z=-.064-.24*sin(stamp*1.1)
	portrait.rig.tail.rotation.y=sin(stamp*10.)*.44
	preview.render_target_update_mode=SubViewport.UPDATE_ONCE
	h.draw_texture_rect(preview.get_texture(),Rect2(x,y,334,207),false)
func _paw(h,p,r,c):
	h.draw_circle(p+Vector2(0,r*.18),r*.44,c)
	for j in 4:
		h.draw_circle(p+Vector2((j-1.5)*.417,-.575 if j in [1,2] else -.304)*r,r*.174,c)
func draw(h,x,y):
	var sun=Color("ffd491")
	var sea=Color("9ce6cf")
	var ink=Color("0c1e2a")
	var line=Color("375364")
	var picked=g.s.theo_found
	h.box(x,y,348,524,h.panel,line,15)
	h.text(x+20,y+18,"Theo",31,h.white,h.serif)
	h.text(x+138,y+30,"DACKEL   /   UNSTERBLICH",13,sun,h.bold,false,192)
	h.box(x+15,y+69,318,202,ink,line,12)
	var center=Vector2(x+174,y+168)
	h.draw_circle(center,87.,Color("193845"))
	h.draw_arc(center,91.,0.,TAU,82,Color("3d6572"),1.8,true)
	for j in 6:
		var v=j*PI/3
		_paw(h,center+Vector2(134*cos(v),93*sin(v)),7.,Color("4b716a"))
	if picked:_face(h,x+7,y+62)
	else:g.saga.emblem(h,center,5,51.)
	var status="Auf Streifzug" if away() else "Noch nicht gefunden" if not picked else mood if mood!="" else "Bei dir"
	h.text(x+174,y+286,status,21,sea,h.serif,true,312)
	if not picked:
		h.para(x+25,y+341,"Vier Spuren im nassen Sand. Ein roter Faden im Gras. Irgendwo da draußen fehlt ein Dackel.",298,17,h.sub,24)
		h.btn(x+19,y+444,310,55,"Zur ersten Spur    N","hound:start",1,18)
	else:
		h.text(x+19,y+331,"Vertrauen   ·   " + ("2 Scheiben" if d.love>=25 else "ab 25 doppelt"),14,h.white,h.bold,false,220)
		h.text(x+284,y+332,"%d / 100"%d.love,15,sun,h.bold,true)
		h.bar(x+18,y+361,312,8,d.love/100.,sea)
		h.btn(x+16,y+390,316,52,"Zurückpfeifen" if away() else "Streicheln   ·   "+str(g.s.saga.strokes),"hound:pet" if not away() else "hound:recall",3,16)
		h.btn(x+16,y+453,316,52,"Schatzsuche & Ausrüstung","hound:nose",0,16)
	x+=366
	h.box(x,y,598,320,h.panel,line,15)
	_paw(h,Vector2(x+37,y+38),20.,sun)
	h.text(x+69,y+19,"Theos Streifzüge",26,h.white,h.serif)
	h.line(x+20,y+74,558,line)
	if not picked:
		h.para(x+23,y+99,"Nach der Wiedervereinigung darf Theo Aurecanto auf eigenen Pfoten entdecken. Falls er einmal um die Ecke verschwindet, findest du hier seine Spur.",541,18,h.white,26)
		h.para(x+23,y+216,"Ein Pfiff bringt ihn jederzeit zurück. Auf der Roten ist schon ein Platz neben dir für ihn reserviert.",541,17,h.sub,23)
	elif away():
		h.text(x+473,y+31,"Rückkehr in "+_time(),15,sun,h.bold,true,190)
		var w=WALKS[d.trip]
		h.text(x+21,y+93,w[1],20,sea,h.bold,false,553)
		h.para(x+21,y+134,w[1+d.clue] if d.clue else "Vor einer Minute war er noch hier. Folge den goldenen Pfoten oder pfeife zweimal kurz. Mit N kannst du diese Seite jederzeit wieder öffnen.",553,17,h.white,23)
		h.btn(x+20,y+218,352,49,["Erste Spur suchen","Zweite Spur suchen","Theo abholen"][d.clue],"hound:follow",1,16)
		if d.clue<2:h.btn(x+384,y+218,193,49,WITNESSES[d.trip][1],"hound:ask",3,16)
		else:h.btn(x+384,y+218,193,49,"Später","close",3,16)
		h.text(x+22,y+282,"Am Ziel E drücken   ·   Bei Gefahr kommt Theo von selbst.",15,h.sub,h.body,false,552)
	else:
		h.text(x+473,y+31,str(d.seen.size())+" / 8 entdeckt",15,sun,h.bold,true,181)
		h.para(x+21,y+93,"In der Stadt, der Taverne, im eigenen Haus oder bei den Rosen darf er sich umsehen. Er kommt nach 90 Spielminuten zurück. Mit N kannst du ihn jederzeit zurückpfeifen.",551,16,h.white,22)
		h.btn(x+20,y+177,269,51,"Auf Streifzug schicken" if d.started!=g.s.day else "Morgen wieder","hound:release" if d.started!=g.s.day else "",1 if d.started!=g.s.day else 0,16)
		h.btn(x+301,y+177,277,51,"Freilauf   ·   "+("An" if d.auto else "Aus"),"hound:auto",3 if d.auto else 0,16)
		h.btn(x+20,y+240,269,51,"Beiwagen   ·   "+("An" if d.cart else "Aus"),"hound:cart",3 if d.cart else 0,16)
		h.text(x+439,y+245,"Am Moped nach der Reparatur",14,sea,h.bold,true,267)
		h.text(x+439,y+266,g.codex.key_name(51)+"   ·   Auf- und absteigen",14,h.sub,h.body,true,260)
	h.box(x,y+334,598,190,h.panel,line,15)
	if not picked:
		h.text(x+21,y+355,"Pfotenbuch",23,h.white,h.serif)
		h.para(x+24,y+407,"Diesen Platz halten wir für seine ersten Erinnerungen frei.",531,18,h.sub,25)
		return
	h.text(x+21,y+350,"Pfotenbuch",22,h.white,h.serif)
	if d.mem.size()>0:
		viewed=clampi(viewed,0,d.mem.size()-1)
		var entry=d.mem[viewed]
		h.text(x+197,y+357,"Tag %d   /   %d von %d"%[entry[0],viewed+1,d.mem.size()],15,sun,h.bold,false,254)
		h.btn(x+471,y+345,47,38,"‹","hound:prev",0,25)
		h.btn(x+530,y+345,47,38,"›","hound:next",0,25)
		h.para(x+21,y+393,entry[1],556,16,h.white,21)
	h.btn(x+20,y+458,264,49,"Schon gefüttert" if d.food==g.s.day else "Leberwurst   ·   "+(str(d.given)+" im Beutel" if d.given else "2 Kupfer"),"hound:treat" if d.food!=g.s.day else "",0,16)
	h.para(x+297,y+452,note if note!="" else "Ein Happen lockt Theo an und lädt den Wächterruf auf.",281,14,h.sub,19)
