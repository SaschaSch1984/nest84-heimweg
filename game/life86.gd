extends RefCounted
const Coins=preload("res://coins810.gd")
## Lokale Simulation. Die Post ist ein gemeinsames Gewerbe der Familien Auen und Lenz.
## Jede abgeschlossene Schicht bewegt genau eine reservierte Sendung, nie die Zeit im Menü.
const QUAY=Vector2(-7,27.5)
const GOAL=3
const COST=6
const SHIFTS=[6,11,14,18,22]
var g
var w
var p
var d={}
var quay
var before=0.
var calendar=0
var weather=0
var offset=0.
var person=false
func init_save():
	w=g.worldbook
	p=w.people
	w.d.merge({"post":{}})
	d=w.d.post
	d.merge({"date":g.s.day,"hour":-1,"capital":0,"trips":0,"boats":0,"roads":0,"sky":g.s.weather,"favor":false,"secured":0,"flour":0,"choice":"","why":"","scores":[],"cancelled":0,"founded":0,"revenue":0,"rides":0,"escorts":0,"guard":0,"service":{},"allocation":{},"order":{},"own":0,"log":[],"due":0,"failed":0})
	person=false
	depart(0.)
	if d.hour<0:
		_offer()
		# Bei alten Spielständen zählt nur die laufende Schicht.
		var at=0
		for h in SHIFTS:
			if g.s.hour>=h:at=h
		_plan(at,g.s.weather)
func clear():
	quay=null
func spawn():
	if g.room!="":return
	g.new_npc("poststeg",QUAY,"",_name())
	quay=preload("res://life86_quay.gd").new()
	quay.spawn(g)
	_view()
func _view():
	if quay==null or g.room!="" or not g.npcs.has("poststeg"):return
	g.npcs.poststeg.title=_name()
	quay.show_post(running(),d.service.get("route",-1)==0,g.s.hour)
func _name():return "Auen & Lenz" if running() else "Poststeg"
func tick(dt):
	if quay==null or g.room!="" or g.a.distance_squared_to(QUAY)>190.*190.:return
	quay.motion(g.age,g.s.hour,g.s.weather!=3,dt)
func depart(_hours):
	# Der Zeitsprung kann Wetterwechsel, eine Schichtgrenze oder mehrere Tage umfassen.
	calendar=g.s.day
	before=g.s.hour
	weather=g.s.weather
	offset=g.s.weather_epoch
func _forecast(h):
	var elapsed=(d.date-calendar)*24.+float(h)-before
	return posmod(weather+floori((offset+elapsed+.00000001)/4.),5)
func _passable():
	return d.date<=maxi(d.secured,g.s.get("routes86",{}).get("bridge",0))
func _rain(sky,stamp=-1):
	if sky==d.sky:return
	d.sky=sky
	if sky!=3 or d.service.is_empty() or d.service.route>1:return
	d.service.route=1 if _passable() else 2
	d.scores=[0,84 if d.service.route==1 else 18,73,17]
	_change_route()
	p.visitors(d.hour)
	p.log_turn(int(g.s.hour) if stamp<0 else int(stamp),[4,8])
func _pass_weather(limit):
	# Ein kompletter Sturm kann in einem Sprung auftreten und vor dem
	# Ende derselben Schicht wieder abziehen. Auch dann bleibt der Kahn am Steg.
	if d.service.is_empty():return
	var start=before-(d.date-calendar)*24.
	var turn=maxf(d.hour,start)
	var epoch=fposmod(offset+turn-start,4.)
	var at=turn+4.-epoch
	while at<limit-.0000001:
		_rain(_forecast(at),at)
		at+=4.
func _until(limit):
	for h in SHIFTS:
		if h<=d.hour or h>limit:continue
		if d.hour>=6 and d.hour<22:
			_pass_weather(h)
			p.settle(d.hour)
			_settle()
		_plan(h,_forecast(h))
func dawn():
	if d.is_empty() or d.date>=g.s.day:return
	_until(24)
	d.date=g.s.day
	d.hour=0
	var bread=2 if d.flour else -2
	if d.flour==0:
		var miller=p.folk[1]
		if miller.production>0 and miller.bond>=35:
			miller.production-=1
			bread=0
			p.memory(0,miller.name+" hat uns Mehl aus der Reserve gegeben.")
		else:
			p.memory(0,"Mir fehlt das Mehl aus Seenwacht.")
			p.relay(0,"Morgen wird das Brot knapp. Die Mehlbestellung fehlt.")
	w.d.bread=clampi(w.d.bread+bread,0,58)
	d.flour=0
	if not d.order.is_empty() and d.due<d.date:
		var r=p.folk[d.order.dest]
		_return_goods(d.order)
		r.trust=maxi(-20,r.trust-3)
		p.memory(d.order.dest,"Ich habe vergeblich auf die Post gewartet.")
		p.relay(d.order.dest,g.s.name+" hat mein Paket vergessen.",-1)
		w.record("Post zurück am Steg","Die Sendung an "+r.name+" ist überfällig. Die Ware geht zurück.")
		d.failed+=1
		d.order={}
	if not d.allocation.is_empty():
		_return_goods(d.allocation)
		d.allocation={}
	_offer()
func arrive():
	if d.is_empty():return
	var old=d.hour
	var was=d.sky
	_until(g.s.hour)
	if was!=g.s.weather or old!=d.hour or calendar!=g.s.day:
		_pass_weather(g.s.hour)
		_rain(g.s.weather)
		_view()
		depart(0.)
func _plan(h,sky):
	d.hour=h
	d.sky=sky
	p.arrange(h,sky)
	if h in [6,14]:
		_dispatch(h,sky)
	if h in [6,11,14,18]:
		p.visitors(h)
		p.log_turn(h)
func _pick(seed):
	# Die Ware verlässt den Haushalt schon beim Verpacken. Bis zum Abschluss
	# bleibt sie in genau einem Auftrag, auch beim Speichern oder Schlafen.
	var seller=-1
	var client=-1
	var best=-100
	for i in p.folk.size():
		var r=p.folk[i]
		var rank=r.production*5+int(r.cash<7)*11+w.dice(seed+i,17)
		if r.production>0 and rank>best:
			seller=i
			best=rank
	if seller<0:return {}
	best=-100
	for i in p.folk.size():
		if i in [seller,4,8]:continue
		var r=p.folk[i]
		var rank=w.dice(2*seed+i,35)+int(r.friend==seller)*7+int(r.food<40 and seller in [0,1,8,13])*15+int(r.health<50 and seller in [3,10])*15
		if rank>best:
			client=i
			best=rank
	if client<0:return {}
	p.folk[seller].production-=1
	var sealed=seller in [3,7,10] or w.dice(seed*7,4)==0
	return {"from":seller,"dest":client,"goods":p.WARE86[seller],"sealed":sealed,"letter":p.remark(seller).left(110)}
func _return_goods(job):
	var source=p.folk[job.from]
	source.production=mini(6,source.production+1)
func _offer():
	if d.order.is_empty():d.allocation=_pick(5471)
func _dispatch(h,sky):
	var y=p.folk[4]
	var j=p.folk[8]
	var rested=y.energy>=23 and y.health>=36 and y.food>=22 and y.task!="Pflege"
	var partner=j.energy>=25 and j.health>=35 and j.food>=21 and j.task!="Pflege"
	var goodwill=d.favor or j.bond>=53 or running()
	var willing=partner and goodwill and sky!=3
	d.scores=[78 if willing else 0,84 if sky==3 and _passable() else (18 if sky==3 else (74 if goodwill else 66)),73 if sky==3 else 30,97 if not rested else 17]
	d.service={"route":d.scores.find(d.scores.max()),"can_boat":partner}
	if d.service.route==3:
		d.choice="Erholung"
		d.why=y.name+" braucht eine Vertretung. Am Poststeg liegt Arbeit bereit."
		y.task="Ruhe"
		y.aim86=6
		y.customer=-1
		y.motive="Ich bin erschöpft. Kannst du ein Paket übernehmen?"
	else:_change_route()
func _change_route():
	var route=d.service.route
	var y=p.folk[4]
	var j=p.folk[8]
	y.customer=-1
	d.choice=["Bootspost","Poststraße","Hafenhilfe","Erholung"][route]
	y.task=d.choice
	if route==0:
		y.aim86=10
		y.motive="Ich bringe die Mehlbestellung an Bord."
		j.aim86=10
		j.customer=-1
		j.task="Bootspost"
		j.motive="Ich belade den Kahn für die erste Strecke."
		d.why=j.name+" macht den Kahn klar. "+y.name+" bringt die Bestellung zum Anleger."
	elif route==1:
		y.aim86=11
		y.motive="Ich bringe die Mehlbestellung zum Westkai."
		d.why="Der Damm hält. Die Bestellung geht über Land." if d.sky==3 else j.name+" braucht den Tageslohn. "+y.name+" nimmt die Poststraße."
		if d.sky!=3 and not d.service.can_boat:
			d.why=j.name+" kann nicht fahren. "+y.name+" nimmt die Poststraße."
		if d.sky!=3 and d.service.can_boat and j.production>0:
			j.task="Verkauf"
			j.customer=-1
			j.aim86=10
			j.motive="Ich biete am Steg meinen Fang an."
		elif j.task in ["Hafenhilfe","Bootspost"]:
			j.task="Hafenhilfe"
			j.motive="Ich vertäue den Kahn."
	else:
		y.aim86=10
		y.motive="Ich helfe beim Bergen der Netze."
		j.aim86=10
		j.customer=-1
		j.task=d.choice
		j.motive="Bei Gewitter bleibt mein Kahn hier."
		d.why="Gewitter. Beide bergen die Netze. Der Damm wäre ein Ausweg."
	p.stage=-1
func _intervene(repair):
	if not _near():
		g.walk_to("poststeg")
		return
	_page()
	if d.service.is_empty() or d.service.route==3:
		w.note="Gerade fährt keine Post."
		return
	if repair:
		if d.service.route!=2 or g.s.weather!=3:
			w.note="Jetzt muss niemand den Damm sichern."
			return
		if g.s.metal<1:
			w.note="Für die Verankerung brauchst du ein Erz im Gepäck."
			return
		g.s.metal-=1
		d.secured=d.date
		if "routes86" in g.s:g.s.routes86.bridge=maxi(d.date,g.s.routes86.bridge)
		d.service.route=1
		d.scores[1]=84
		w.note="Der Damm hält bis morgen. Die Post geht über Land."
	else:
		if g.s.weather==3:
			w.note="Bei Gewitter bleibt das Boot im Hafen. Du behältst dein Geld."
			return
		if d.service.route!=1 or not d.service.can_boat:
			w.note="Eine zusätzliche Bootsfahrt ist gerade nicht möglich."
			return
		if g.s.coins<3:
			w.note="Dafür brauchst du drei Kupfer."
			return
		g.s.coins-=3
		p.folk[8].cash+=3
		p.relay(8,g.s.name+" hat mir den Verdienstausfall ersetzt.",1)
		d.service.route=0
		d.scores[0]=91
		w.note="Der Tageslohn ist bezahlt. Die beiden nehmen das Boot."
	_change_route()
	p.visitors(d.hour)
	p.log_turn(int(g.s.hour),[4,8])
	_view()
func _settle():
	if d.service.is_empty():return
	if d.service.route==2 and _passable():d.service.route=1
	var route=d.service.route
	d.service={}
	var y=p.folk[4]
	var j=p.folk[8]
	if route>=2:
		if route==2:
			d.favor=true
			j.bond=mini(100,j.bond+5)
			p.memory(8,y.name+" hat mir beim Bergen der Netze geholfen.")
		d.cancelled+=1
		_note("Sturmpause. Die Netze sind gerettet." if route==2 else y.name+" ruht sich aus.",false)
		return
	y.energy=maxi(0,y.energy-4)
	y.work+=1
	y.cash+=1
	d.flour+=1
	if route==0:
		d.boats+=1
		j.energy=maxi(0,j.energy-3)
		j.cash+=1
		d.favor=false
		if not running():d.capital+=2
		else:d.revenue+=2
		_note("Bootspost. Zwei Säcke Mehl reserviert.",true)
	else:
		d.roads+=1
		d.favor=true
		p.memory(8,y.name+" hat meinen Dienst am Kai übernommen.")
		_note("Poststraße. Der Müller hat zugesagt.",true)
	for i in [4,8]:p.folk[i].bond=mini(100,p.folk[i].bond+2)
	p.relay(0,"Der Müller in Seenwacht hat uns zwei Säcke Mehl reserviert.")
	d.trips+=1
	if d.trips%6==0:g.city.gift(1,"Postlinie")
	if not running() and d.boats>=GOAL and d.capital>=COST:
		d.founded=d.date
		d.revenue=d.capital-COST
		var announcement=p.nm(4)+" und "+p.nm(8)+" eröffnen den Poststeg. Die Linie zur Seenwacht nimmt Fahrgäste mit."
		w.remember("Auen & Lenz",announcement)
		w.d.projects+=1
		for i in [4,8]:
			var r=p.folk[i]
			if r.wish==0:r.wish+=1
			p.memory(i,"Endlich ist unsere Postlinie eröffnet!")
			p.relay(i,"Am Steg gibt es jetzt Fahrten zur Seenwacht.")
		_view()
func _note(line,ok):
	d.log.push_front([d.date,d.hour,line,ok])
	if d.log.size()>7:d.log.pop_back()
func running():return d.get("founded",0)>0
func fare():
	if not running() or g.s.weather==3:return 0
	var goodwill=mini(3,d.own+d.escorts)
	return 10+[0,3,2,0,0][g.s.weather]-goodwill
func duration():
	return [2.,3.,3.5,0.,2.][g.s.weather]
func status():
	if not running():return "Aufbau   ·   %d / %d Bootsfahrten"%[d.get("boats",0),GOAL]
	if g.s.weather==3:return "Gewitter   ·   Linie ruht"
	return "%d Kupfer   ·   %s Std."%[fare(),str(duration()).replace(".",",").trim_suffix(",0")]
func can_escort():return fare()>0 and d.guard!=g.s.day
func book(escort=false):
	if fare()==0:return false
	if escort:
		if not can_escort():return false
		d.guard=g.s.day
		d.escorts+=1
		g.gain(20,6)
		p.relay(4,g.s.name+" begleitet heute die Post zur Seenwacht.",1)
	else:
		var price=fare()
		if g.s.coins<price:return false
		g.s.coins-=price
		d.revenue+=price
		d.rides+=1
	w.record("Auen & Lenz",("Begleitschutz" if escort else "Mitfahrt")+" nach Seenwacht bei "+g.clockwork.weather_name()+".")
	return true
func addressed(i):return not d.get("order",{}).is_empty() and d.order.dest==i
func interact(k):
	if k!="poststeg":return false
	act("post")
	return true
func _near():return g.room=="" and "poststeg" in g.npcs and g.a.distance_to(g.npcs.poststeg.p)<3.15
func _page(detail=false):
	w.open("post")
	person=detail
func _complete():
	if d.order.is_empty():return
	var i=d.order.dest
	if not p.is_here(i):
		g.walk_to(p.key(i))
		return
	var job=d.order
	d.order={}
	d.own+=1
	var r=p.folk[i]
	r.trust=mini(100,r.trust+6)
	p.memory(i,"Du hast mir "+job.goods+" gebracht.")
	var source=p.folk[job.from]
	source.sales+=1
	source.cash+=2
	if job.from in [0,1,8,13]:r.food=mini(100,r.food+7)
	elif job.from in [3,10]:r.health=mini(100,r.health+5)
	else:r.work+=1
	if job.get("sealed",false):
		# Bei privater Post wird nur die Zustellung öffentlich, nicht der Inhalt.
		r.private_letter=job.letter
		p.relay(i,g.s.name+" hat meinen Brief ungeöffnet abgegeben.",1)
	else:
		p.relay(i,job.get("letter",p.PEOPLE[job.from][8]),1)
		r.source=job.from
	d.favor=true
	_note(g.s.name+" beliefert "+r.name+".",true)
	g.gain(24,7)
	g.snd("loot")
	_page()
	w.note=r.name+" hat das Paket erhalten.   +7 Kupfer   ·   +24 EP   ·   +6 Vertrauen"
func act(id):
	var i=p.focus
	match id:
		"post":_page()
		"pay","repair":_intervene(id=="repair")
		"person":_page(true)
		"deal":
			if not p.is_here(i):
				g.walk_to(p.key(i))
				return
			_page(true)
			w.note=p.negotiate(i)
		"next","previous":
			p.focus=posmod(i+(1 if id=="next" else -1),p.folk.size())
			_page(true)
		"pick":
			if not d.order.is_empty() or d.allocation.is_empty():return
			if not _near():
				g.walk_to("poststeg")
				return
			d.order=d.allocation
			d.allocation={}
			d.due=g.s.day+1
			_page()
			w.note="Paket übernommen. Überreiche es bis Ende von Tag "+str(d.due)+" persönlich."
		"deliver":_complete()
		"visit":g.walk_to("poststeg")
		"talk":g.walk_to(p.key(i))
		"help":
			p.act("errand")
			var feedback=w.note
			_page(true)
			w.note=feedback
func draw(h,x,y):
	if person:
		_person(h,x,y)
		return
	w.title(h,x,y,"Auen & Lenz","Paketdienst   /   Die Familien tragen ihre Briefe auch ohne deine Hilfe aus.")
	h.btn(x+737,y+5,230,43,"Zum Poststeg","life86:visit",3,16)
	var a=x+18
	var b=x+513
	var sky=d.service.get("route",-1)
	h.box(x,y+81,474,436,h.panel,w.EDGE,12)
	h.box(x+494,y+81,474,237,h.panel,w.EDGE,12)
	h.box(x+494,y+331,474,186,h.panel,w.EDGE,12)
	h.text(a,y+98,"AURECANTO",14,h.gold,h.bold)
	h.text(a+340,y+98,"SEENWACHT",14,h.gold,h.bold,false,110)
	# Die Strecke ist schematisch. Die Fähre bedient nur die erste Etappe.
	var cyan=h.green if running() else h.cyan
	for j in 17:
		h.line(a+15+j*24,y+141,18,Color(cyan,.65))
	for j in [0,1,2]:
		var px=a+11+208*j
		h.draw_arc(Vector2(px,y+141),10,0.,TAU,24,cyan,1.3,true)
		h.gem(px,y+141,6.,cyan)
	h.text(a+218,y+102,"Westkai",14,h.sub,h.body,true)
	h.text(a+218,y+160,status(),23,h.white,h.serif,true,430)
	if running():
		h.text(a+218,y+198,"Seit Tag %d   ·   Mitfahrten %d   ·   Eskorten %d"%[d.founded,d.rides,d.escorts],15,h.sub,h.body,true,432)
	else:
		h.bar(a,y+203,433,7,d.boats/float(GOAL),h.gold)
	h.text(a,y+232,"Nächste Fahrt" if not d.service.is_empty() else "Am Steg",14,h.sub,h.bold)
	h.text(a+273,y+227,d.choice if sky>=0 else "Schichtpause",20,h.gold,h.serif,false,161)
	var line=d.why if sky>=0 else "Um 6 und 14 Uhr entscheiden die beiden, wie sie die Mehlbestellung verschicken."
	h.para(a,y+260,line,435,16,h.white,22)
	if sky>=0:
		for i in 4:
			var px=a+i*110
			h.text(px,y+319,["Boot","Straße","Hilfe","Ruhe"][i]+"  "+str(d.scores[i]),14,h.green if sky==i else h.sub,h.bold,false,102)
			h.bar(px,y+344,99,5,d.scores[i]/100.,h.green if sky==i else h.muted)
	else:
		h.text(a,y+318,("Kasse   ·   %s   /   Ausfälle   ·   %d"%[Coins.short(d.revenue),d.cancelled]) if running() else "Geld für den Kahn   ·   %d / %d Kupfer"%[d.capital,COST],16,h.gold,h.bold)
	h.line(a,y+367,435,w.EDGE)
	h.text(a,y+381,"Aus dem Fahrtenbuch",16,h.white,h.bold)
	for i in 3:
		if i>=d.log.size():
			if i==0:h.para(a,y+414,"Nach drei erfolgreichen Bootsfahrten gründen die beiden ihre eigene Linie. Zwei Kupfer sparen sie pro Tour.",432,15,h.sub,21)
			break
		var row=d.log[i]
		h.text(a,y+414+27*i,"Tag %d   ·   %02d Uhr"%[row[0],row[1]],14,h.muted,h.bold,false,118)
		h.text(a+128,y+414+27*i,row[2],15,h.sub if row[3] else h.red,h.body,false,306)
	h.text(b,y+98,"Botengang",22,h.white,h.serif)
	h.text(b+319,y+104,"7 Kupfer   ·   24 EP",14,h.gold,h.bold,false,117)
	var accepted=not d.order.is_empty()
	var job=d.order if accepted else d.allocation
	if not job.is_empty():
		h.text(b,y+140,job.goods+"   /   "+p.folk[job.from].name+"  →  "+p.nm(job.dest),17,h.cyan,h.bold,false,436)
		var client=p.folk[job.dest]
		h.text(b,y+224,"Versiegelter Brief   ·   vertraulich" if job.get("sealed",false) else "Offener Brief   ·   darf weitererzählt werden",14,h.muted,h.body,false,430)
		h.para(b,y+173,("Bis Ende von Tag "+str(d.due)+" persönlich abgeben. "+client.name+"s Ziel   ·   "+p.title(job.dest)) if accepted else "Hole das Paket am Poststeg. Nach Annahme hast du bis morgen Abend Zeit für die Zustellung.",430,16,h.sub,22)
		var label="Übergeben" if p.is_here(job.dest) else "Zu "+client.name
		h.btn(b,y+253,433,45,label if accepted else ("Paket annehmen" if _near() else "Zur Abholung laufen"),"life86:deliver" if accepted else "life86:pick",1,16)
	else:
		h.para(b,y+152,"Für heute ist die Tasche leer. Morgen treffen neue Sendungen ein.",429,17,h.sub,24)
		h.btn(b,y+253,433,45,"Menschen kennenlernen","worldbook:folk",3,16)
	h.text(b,y+347,"Am Anleger",21,h.white,h.serif)
	h.text(b+274,y+351,"Ersparnis   ·   "+str(mini(3,d.own+d.escorts))+" Kupfer",14,h.green,h.bold,false,162)
	h.btn(b,y+386,212,42,p.folk[4].name+" Auen","worldbook:people:show:4",0,16)
	h.btn(b+221,y+386,212,42,p.folk[8].name+" Lenz","worldbook:people:show:8",0,16)
	if sky==2 and g.s.weather==3:
		h.btn(b,y+447,433,46,"Damm sichern   ·   1 Erz","life86:repair",3,16)
	elif sky==1 and d.service.can_boat and g.s.weather!=3 and not running():
		h.btn(b,y+447,433,46,p.folk[8].name+"s Fahrt finanzieren   ·   3 Kupfer","life86:pay",3,16)
	elif running():
		h.btn(b,y+447,433,46,"Mitfahren oder Eskorte übernehmen","routes86:to:haven",3,16)
	else:
		h.btn(b,y+447,433,46,"Reisewege zur Seenwacht","routes86:to:haven",3,16)
func _person(h,x,y):
	var i=p.focus
	var r=p.folk[i]
	w.title(h,x,y,p.nm(i),r.job+"   /   "+p.TEMPERS86[i]+"   /   "+p.GOODS86[i]+"   /   "+Coins.short(r.cash))
	h.btn(x+537,y+4,54,44,"‹","life86:previous",3,24)
	h.btn(x+598,y+4,54,44,"›","life86:next",3,24)
	h.btn(x+668,y+4,145,44,"Lebensweg","worldbook:folk",3,16)
	h.btn(x+822,y+4,145,44,"Paketdienst","life86:post",3,16)
	var a=x+20
	var b=x+517
	h.box(x,y+80,478,435,h.panel,w.EDGE,12)
	h.box(x+496,y+80,471,240,h.panel,w.EDGE,12)
	h.box(x+496,y+334,471,181,h.panel,w.EDGE,12)
	h.text(a,y+99,"Tageslauf",23,h.white,h.serif)
	h.text(a,y+144,"Jetzt   ·   "+p.title(i)+"   /   "+p.headline(i),17,h.gold,h.bold,false,435)
	h.para(a,y+176,"„"+p.plan_text(i)+"“",432,16,h.white,21)
	for k in r.today.size():
		var yy=y+234+k*34
		var active=k==r.today.size()-1
		h.gem(a+5,yy+10,5,h.cyan if active else h.muted)
		h.text(a+26,yy,r.today[k],15,h.white if active else h.sub,h.body,false,401)
	h.line(a,y+399,429,w.EDGE)
	h.text(a,y+411,"Heute   ·   "+r.reason,15,h.sub,h.body,false,430)
	h.btn(a,y+447,431,46,"Zu "+r.name,"life86:talk",1,16)
	h.text(b,y+99,"Vorrat & Handel",23,h.white,h.serif)
	h.text(b,y+141,"%d × %s    /    %d Verkäufe"%[r.production,p.WARE86[i],r.sales],16,h.green,h.bold,false,429)
	var done=r.day==g.s.day
	var needs_medicine=r.contract==1 or (not r.contract and (r.food<40 or p.PEOPLE[i][5]==0))
	var label="Ein Heiltrank" if needs_medicine else "Zwei Erz"
	h.text(b,y+174,("Heute schon beliefert" if done else label+" für "+str(p.reward(i))+" Kupfer"),17,h.white,h.bold)
	var offered=r.deal==g.s.day
	h.text(b,y+204,"Bis Tag "+str(r.due) if r.contract else ("Letztes Angebot für heute" if offered else "Bei Vertrauen ist ein besserer Lohn möglich."),15,h.sub,h.body,false,427)
	if done:
		h.btn(b,y+251,426,46,"Morgen wieder","",3,16)
	elif r.contract:
		h.btn(b,y+251,426,46,"Liefern" if p.is_here(i) else "Zur Übergabe laufen","life86:help" if p.is_here(i) else "life86:talk",1,16)
	elif p.is_here(i):
		h.btn(b,y+251,205,46,"14 Kupfer fordern","" if offered else "life86:deal",3,16)
		h.btn(b+218,y+251,208,46,"Hilfe zusagen","life86:help",1,16)
	else:
		h.btn(b,y+251,426,46,"Vor Ort verhandeln","life86:talk",3,16)
	h.text(b,y+351,"Was sich herumspricht",22,h.white,h.serif)
	h.para(b,y+393,p.remark(i),423,16,h.sub,22)
	h.text(b,y+482,"Vertrauen %+d   ·   Bindung zu %s   ·   %d %%"%[r.trust,p.folk[r.friend].name,r.bond],15,h.cyan,h.bold,false,425)
