extends RefCounted
## Six independent civic sites. Only their permanent foundations affect navigation.
## Their fabric changes in even very long time skips without rebuilding meshes per day.
const Build=preload("res://city_build.gd")
const UI=preload("res://city_ui.gd")
const TYPES=["food","safety","health","study","craft","trade"]
const NAMES=["Brothaus","Südwache","Kräuterhaus","Sternenschule","Zimmerei","Handelshof"]
const DISTRICTS=["Brückenmarkt","Südweg","Auenweg","Ostufer","Gildenstieg","Westtor"]
const COLORS=[Color("d36b38"),Color("4485a8"),Color("409575"),Color("9160ac"),Color("bd4b43"),Color("239894")]
const CENTERS=[Vector2(-8.8,7.4),Vector2(9.4,40.5),Vector2(-16.7,30.9),Vector2(20.2,31.3),Vector2(-36.4,-17.5),Vector2(-54.5,6.6)]
const ENTRIES=[Vector2(-8.8,10.8),Vector2(5.1,40.5),Vector2(-16.7,35.2),Vector2(20.2,35.6),Vector2(-36.4,-12.9),Vector2(-49.9,6.6)]
const DIMS=[Vector2(4.5,4.2),Vector2(5.3,5.6),Vector2(6.7,5.4),Vector2(7.5,5.4),Vector2(7.6,6.),Vector2(7.4,6.1)]
const SPIN=[0.,-PI*.5,0.,0.,0.,PI*.5]
const LIMIT=[0,8,20,40,70,100]
const PHASE=["Ruine","Baustelle","Werkhaus","Zunfthaus","Wahrzeichen"]
const INITIAL=[33,15,42,6,26,21]
const FIT=[ "Brot stärkt die Bautrupps. Zu Besuch bekommst du Lebenspunkte.",
"Die Wache mildert Sturmschäden. Für einen Rundgang bezahlt sie Kupfer.",
"Die Heilkundigen bringen Kranke auf die Beine. Hol dir vor Ort einen Trank.",
"Die Schule verbessert die Baupläne. Lies hier und gewinne Erfahrung.",
"Die Sägemühle liefert Balken für den Ausbau. Hier bekommst du Erz.",
"Die Händler kaufen Nachschub ein. Sie zahlen vor Ort eine Beteiligung." ]
const TALES=[
 ["Eine Lieferung Mehl blieb aus.","Der Backofen zieht wieder.","Das erste warme Brot geht an den Fährmann.","Zwei Lehrlinge kneten vor Sonnenaufgang.","Beim Erntedank läutet die Bäckerglocke."],
 ["Efeu rankt um den alten Wehrgang.","Ein Wachtrupp richtet die Pfosten auf.","Am Weg brennt die erste Laterne.","Der Wehrgang ist wieder besetzt.","Die Fahne weist Wanderern den Heimweg."],
 ["Nur die wilde Minze kehrt jedes Jahr zurück.","Jemand hat neue Beete abgesteckt.","Die erste Salbe riecht nach Fichtennadeln.","Oben trocknen Bündel von Lavendel.","Menschen von beiden Ufern kommen zur Kur."],
 ["Ein zerbrochenes Fernrohr liegt im Gras.","Die Kinder zählen schon die Dachbalken.","Zum ersten Mal findet Unterricht statt.","Der Kartenraum hat ein eigenes Stockwerk.","Über den Dächern dreht sich die Sternenkugel."],
 ["Der letzte Balken knackt im Wind.","Die Zimmerleute haben ein Gerüst errichtet.","Ein erster Auftrag für die Stadtbrücke.","Lehrlinge sägen Holz für das Westtor.","Ein neuer Kran hebt Stämme bis aufs Dach."],
 ["Ein Wanderhändler hat seine Kisten zurückgelassen.","Die Gilde steckt neue Stände ab.","Der erste Wagen trifft aus dem Norden ein.","Die Stoffhändler eröffnen eine Galerie.","Wimpel kündigen den großen Markt an."]]
var g
var d={}
var selected=0
var journal=-1
var note=""
var ui=UI.new()
var builder=Build.new()
var council=preload("res://municipal812.gd").new()
var meeting=false
var scene
var elapsed=0.
var roots={}
var rendered={}
var dirty=false
func init_save():
	var raw=g.s.get("city_life",{})
	d={"last":g.s.day,"stock":9,"sites":INITIAL.duplicate(),"ever":INITIAL.duplicate(),"paid":[0,0,0,0,0,0],
	"focus":-1,"help":0,"workers":11,"supplies":5,"history":[],"change":[0,0,0,0,0,0],
	"event":"Die Zünfte teilen das Holz der letzten Flößerei.","roll":int(g.s.name.hash()%2147483647),"next":g.s.day+2}
	if raw is Dictionary:
		for k in d:
			if typeof(raw.get(k))==typeof(d[k]):
				if k in ["sites","ever","paid","change"]:
					if raw[k].size()!=6 or not raw[k].all(func(v):return v is int):continue
				d[k]=raw[k]
	for i in 6:
		d.sites[i]=clampi(d.sites[i],0,100)
		d.ever[i]=clampi(d.ever[i],d.sites[i],100)
	d.focus=clampi(d.focus,-1,5)
	d.stock=clampi(d.stock,0,99)
	d.history=d.history.filter(func(v):return v is String).slice(0,40)
	d.council812=council.read(raw.get("council812") if raw is Dictionary else null,g.s.day)
	meeting=false
	g.s.city_life=d
	selected=0
	note=""
	journal=-1
	if d.history.is_empty():_log(d.event)
func tier(v):
	return 4 if v>=70 else (3 if v>=40 else (2 if v>=20 else (1 if v>=8 else 0)))
func bonus(id):
	var i=TYPES.find(id)
	return maxi(0,tier(d.sites[i])-1) if i>=0 and not d.is_empty() else 0
func prosperity():
	if d.is_empty():return 40
	var n=0.
	for value in d.sites:n+=minf(1.,value/72.)
	return clampi(roundi(n*100./6.),0,100)
func _log(reason):
	d.history.push_front("Tag %d   ·   "%d.last+reason)
	if d.history.size()>40:d.history.resize(40)
func gift(n,reason):
	if d.is_empty() or n<=0:return
	var value=mini(99-d.stock,n)
	if value>0:
		d.stock+=value
		_log(str(reason)+"   +%d Material"%value)
func _settle(old):
	for i in 6:
		var step=tier(d.sites[i])
		var prev=tier(old[i])
		d.change[i]=d.sites[i]-old[i]
		var first=d.sites[i]>d.ever[i] and step>tier(d.ever[i])
		d.ever[i]=maxi(d.ever[i],d.sites[i])
		if prev!=step:
			dirty=true
			var verb="Wiederaufbau" if step>prev else "Verfall"
			if first:verb="Ausbau"
			var row="%s   ·   %s   ·   %s"%[NAMES[i],verb,PHASE[step]]
			_log(row)
			if (step==4 and first) or (step==0 and prev>0):
				g.worldbook.record(NAMES[i]+"   ·   "+PHASE[step],TALES[i][step])
func _rand(n):
	d.roll=(d.roll*48271+17)%2147483647
	return d.roll%n
func _event(day):
	var i=_rand(6)
	var roll=_rand(12)
	var effect=0
	var text=""
	# Some events respond to today's conditions and operating trades.
	if g.s.weather==3 and roll<5:roll=0
	match roll:
		0:
			text="Der Sturm riss Dachlatten los"
			effect=-maxi(4,16-bonus("safety")*4)
		1:
			text="Hochwasser am Mühlbach"
			i=[0,2,3][_rand(3)]
			effect=-11+bonus("craft")*2
		2:
			text="Gerissene Balken beim Umbau"
			effect=-8+bonus("study")
		3:
			text="Ein Funkenflug traf das Gerüst"
			effect=-14+bonus("safety")*3
		4:
			text="Ein Lieferwagen blieb im Schlamm"
			effect=-7
			d.stock=maxi(0,d.stock-3)
		5:
			text="Wandernde Gesellen helfen aus"
			effect=10+bonus("food")
		6:
			text="Die Gilde spendet Baumaterial"
			effect=6
			d.stock=mini(99,d.stock+5)
		7:
			text="Neue Pläne aus der Sternenschule" if bonus("study") else "Eine Baumeisterin kommt ins Tal"
			effect=8+bonus("study")*2
		8:
			text="Ein Handelsschiff bringt Schiefer"
			effect=6+bonus("trade")
		9:
			text="Käferfraß im Gebälk"
			effect=-9+bonus("health")
		10:
			text="Das Viertel sammelt für den Neubau"
			effect=7+bonus("trade")
		_:
			text="Ein Mauerstück ist abgesackt"
			effect=-12+bonus("craft")
	if d.sites[i]<8 and effect<0:
		text="Nachbarn bergen brauchbare Steine"
		effect=6
	if d.sites[i]>80 and effect>0:i=d.sites.find(d.sites.min())
	var old=d.sites[i]
	d.sites[i]=clampi(old+effect,0,100)
	d.event="%s   ·   %s %+d"%[text,NAMES[i],d.sites[i]-old]
	_log(d.event)
	d.next=day+2+_rand(3)
func new_day(day,workers,supplies):
	if d.is_empty() or day<=d.last:return
	var old=d.sites.duplicate()
	d.last=day
	d.workers=clampi(workers,0,17)
	d.supplies=clampi(supplies,0,12)
	var builders=d.workers+mini(2,bonus("health"))
	var feed=d.supplies+mini(2,bonus("food"))
	var production=(builders+2*feed+bonus("craft")+bonus("trade"))/5
	var shortage=feed<4 or builders<7
	d.stock=clampi(d.stock+production-(3 if shortage else 1),0,99)
	# Maintenance grows with height. A high-capacity city also suffers normal wear.

	for i in 6:
		var cost=1+int(tier(old[i])>=3)+int(tier(old[i])>=4)+int(shortage)+int(_rand(3)==0)
		d.sites[i]=maxi(0,old[i]-cost)
	d.event="Wenig Hände oder knappe Vorräte. Die Bauten leiden." if shortage else "Die Zünfte teilen Arbeit und Vorräte unter sich auf."
	if day>=d.next:_event(day)
	var crews=mini((builders+feed+bonus("study"))/6,d.stock)
	# Only three local crews are available most days. With a full workforce
	# or a weekly visit by travelling masons, extra supplies also buy extra labour.
	if d.workers<16 and day%7!=0:crews=mini(crews,3)
	if shortage:crews=mini(crews,1)
	var start=_rand(6)
	var target=d.focus if d.focus>=0 else (day/3)%6
	for j in crews:
		# A rotating build party, one for emergency repairs, one for local trade.
		var i=target if j==0 else (d.sites.find(d.sites.min()) if j==1 else (start+j)%6)
		if d.sites[i]>=83:i=d.sites.find(d.sites.min())
		if d.sites[i]>=92:break
		d.stock-=1
		d.sites[i]=mini(100,d.sites[i]+5+int(d.focus==i and j==0))
	council.dawn(self,day)
	_settle(old)
func after_build():
	if g.room!="" or g.landscape.has_meta(&"civic_sites"):return
	g.landscape.set_meta(&"civic_sites",true)
	for i in 6:
		var size=DIMS[i] if SPIN[i]==0. else Vector2(DIMS[i].y,DIMS[i].x)
		g.landscape.obstacles.append(Rect2(CENTERS[i]-size*.5,size).grow(.13))
func clear():
	if is_instance_valid(scene):
		scene.visible=false
		scene.queue_free()
	scene=null
	roots.clear()
	rendered.clear()
	elapsed=0.
func spawn():
	if g.room!="":return
	scene=Node3D.new()
	scene.name="Viertel"
	g.world.add_child(scene)
	for i in 6:g.new_npc("city"+str(i),ENTRIES[i],"",NAMES[i])
	_refresh()
func _refresh():
	if not is_instance_valid(scene) or g.room!="":return
	for i in 6:
		var stage=tier(d.sites[i])
		if rendered.get(i,-1)==stage:continue
		if roots.has(i):
			roots[i].visible=false
			roots[i].queue_free()
		var base=builder.house(i,stage,DIMS[i],COLORS[i],NAMES[i])
		base.name="Quartier"+str(i)
		scene.add_child(base)
		base.position=g.v3(CENTERS[i])
		base.rotation.y=SPIN[i]
		roots[i]=base
		rendered[i]=stage
		g.npcs["city"+str(i)].title=NAMES[i]+" · "+PHASE[stage]
	builder.civic(roots,d.council812,d.last)
	dirty=false
	builder.light(g,roots)
func tick(dt):
	if g.room!="" or not is_instance_valid(scene):return
	if dirty:_refresh()
	elapsed-=dt
	if elapsed<=0.:
		elapsed=.42
		builder.light(g,roots)
func interact(k):
	if not k.begins_with("city"):return false
	var i=int(k.substr(4))
	if i not in range(6):return false
	selected=i
	meeting=false
	journal=-1
	note=""
	g.worldbook.open("city")
	return true
func close_enough():
	return g.room=="" and g.a.distance_to(ENTRIES[selected])<=3.35
func payout(i):
	var n=bonus(TYPES[i])
	if n==0:return "Geschlossen"
	return ["Brot   +%d LP"%(22*n),"Patrouille   +%d Kupfer"%(4*n),"1 Heiltrank","Lesesaal   +%d EP"%(24*n),"Erz   +%d"%n,"Anteil   +%d Kupfer"%(5*n)][i]
func _visit():
	if d.paid[selected]==g.s.day or not close_enough():return
	var n=bonus(TYPES[selected])
	if n==0:return
	d.paid[selected]=g.s.day
	note=payout(selected)+"   ·   Komm morgen wieder."
	match selected:
		0:g.s.hp=mini(g.maxhp(),g.s.hp+22*n)
		1:g.s.coins+=4*n
		2:g.s.pots+=1
		3:g.gain(24*n,0)
		4:g.s.metal+=n
		5:g.s.coins+=5*n
func act(id):
	if d.is_empty():return
	var p=id.split(":")
	var key=p[0]
	note=""
	var i=selected
	match key:
		"council":
			meeting=not meeting if g.menu=="worldbook" else true
			journal=-1
			g.worldbook.open("city")
			return
		"journal":
			meeting=false
			journal=0 if journal<0 else -1
			return
		"older","newer":
			journal=clampi(journal+(1 if key=="older" else -1),0,(d.history.size()-1)/10)
			return
		"select":
			meeting=false
			if p.size()>=2 and int(p[1]) in range(6):selected=int(p[1])
			journal=-1
			return
		"visit":
			if not close_enough():
				g.walk_to("city"+str(i))
				return
			_visit()
		"focus":
			d.focus=-1 if d.focus==i else i
			note="Der Rat wechselt die Baustelle alle drei Tage." if d.focus==-1 else "Die erste Bautruppe hat jetzt Vorrang beim Ausbau hier."
		"build","help","pay":
			var old=d.sites.duplicate()
			if old[i]>=100:
				note="Voll ausgebaut. Wähle ein anderes Haus."
				return
			var amount=12
			if key=="build":
				if d.stock<4:
					note="Du brauchst vier Material. Hilf vor Ort oder gib Kupfer."
					return
				d.stock-=4
			elif key=="pay":
				if g.s.coins<8:
					note="Für diesen Auftrag brauchst du acht Kupfer."
					return
				g.s.coins-=8
				amount=10
			else:
				if not close_enough():
					g.walk_to("city"+str(i))
					return
				if d.help==g.s.day:return
				d.help=g.s.day
				amount=16
			d.sites[i]=mini(100,d.sites[i]+amount)
			note="%s   ·   +%d Baupunkte"%[NAMES[i],d.sites[i]-old[i]]
			if tier(d.sites[i])!=tier(old[i]):note+="   ·   "+PHASE[tier(d.sites[i])]
			_log(note)
			_settle(old)
			if dirty:_refresh()
			g.snd("tap")
		_:return
	g.save_game()
func draw(h,x,y):
	ui.draw(self,h,x,y)
