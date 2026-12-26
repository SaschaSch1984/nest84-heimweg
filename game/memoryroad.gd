extends RefCounted
## A fragment of Earth within the initial valley. Every week a new
## cargo is stranded. The player's promise outlives each individual delivery.
const POST=Vector2(18,57)
const TARGET=["linie84","tank84","karl","bank84","linie84","linie84"]
const PLACES=["Haltestelle","Zapfsäule","Karl in der Werkstatt","Bank am Südweg","Fahrertür","Linie 84"]
const TITLE=["Der letzte Bus","Drei Prozent","Der alte Schlüsselbund","Ein Anruf","Wo ist zu Hause?","Ein Platz zwischen den Welten"]
const HINT=[
 "Am Südweg steht ein Bus auf einem Stück Asphalt. Auf der Zielanzeige steht der Name eines Ortes, den es hier gar nicht gibt.",
 "Ein altes Handy klingelt unter dem Sitz. Karl könnte es laden. Vielleicht findest du an der Tankstelle noch eine Sicherung.",
 "Die Sicherung passt in keine Fassung dieser Welt. Zeig sie Karl am Markt. Seine Werkstatt liegt westlich vom Brunnen.",
 "Auf der Rückseite des Fahrplans steht deine Handschrift. Nimm das Telefon mit zur Bank und höre die Nachricht ab.",
 "Die Tür steht offen. Ein Teil der Straße wird bleiben, doch nur ein Versprechen kann die Schwelle überdauern. Entscheide an der Haltestelle.",
 "Alle sieben Tage fährt ein neues Fundstück mit. Du kannst es am Bus behalten oder für die Nachbarschaft spenden."]
const END=["","Eine Stimme von der Erde","Wurzeln in Aurecanto","Post zwischen den Welten"]
const MSG=["","Bei jeder Bergung hörst du wieder etwas von zu Hause. Du erhältst zwei Notizen.","Die Nachbarn nutzen den Bus als Treffpunkt. Jede Bergung bringt sechs Rationen und vier Einheiten Material.","Der Briefkasten verbindet beide Seiten. Jede Bergung bringt eine Notiz und zwei Einheiten Material."]
const CARGO=["Verbandskasten","Kiste mit Saatgut","Messingkompass","Werkzeugtasche","Zeitungsstapel","Feldflasche","Spieluhr","Päckchen Hundekekse"]
const ECHO=["Im Hintergrund klappert Geschirr. »Wir haben den Teller mit dem Sprung noch.«","»Hörst du den Regen? Der erste seit sechs Wochen.«","Ein Zug bremst. »Wie weiß man eigentlich, dass man da ist?«","»Am Zaun blühen deine Rosen. Alle auf einmal.«","»Ich habe deine Handschrift erkannt. Die Post glaubt mir kein Wort.«","»Hier ist immer ein Platz frei. Auch wenn du nur anrufst.«"]
var w
var g
var d
var body=preload("res://lastbus.gd").new()
var root
var disc
var signboard
var sparks=[]
var time=0.
var pending=0
var day=-1
func init():
	g=w.g
	d=w.d["break"]
	d.merge({"step":0,"pick":0,"next":0,"cargo":0,"visits":0,"letter":"","heard":0,"post":0})
	pending=0
func boundaries():
	for r in [Rect2(-4.3,-2.16,8.7,3.38),Rect2(-5.3,-4.32,3.57,1.31),Rect2(-.99,2.77,2.78,1.18),Rect2(3.21,2.71,.78,.83)]:
		r.position+=POST
		g.obstacles.append(r)
func dawn():
	if d.pick and d.next==g.s.day:
		d.cargo=w.dice(6463,8)
		w.record("Post auf Linie 84","Ein neuer Fund wartet an der Haltestelle. "+CARGO[d.cargo]+".")
func clear():
	root=null
	disc=null
	signboard=null
	sparks.clear()
	day=-1
func spawn():
	if g.room!="":return
	root=Node3D.new()
	g.world.add_child(root)
	g.actor_pool.append(root)
	root.position=g.v3(POST)
	signboard=body.build(g,root)
	g.new_npc("linie84",POST+Vector2(3.26,1.83),"","Linie 84  ·  Nettersheim")
	g.new_npc("tank84",POST+Vector2(-2.61,-2.5),"","Fundbüro  ·  Zapfsäule")
	g.new_npc("bank84",POST+Vector2(.47,4.52),"","Telefon  ·  Bank")
	var m=g.solid(Color("a9f3ff"))
	disc=Node3D.new()
	root.add_child(disc)
	disc.position=Vector3(1.,2.34,-2.58)
	for i in 3:
		var obj=MeshInstance3D.new()
		var hoop=TorusMesh.new()
		hoop.outer_radius=3.31+i*.113
		hoop.inner_radius=hoop.outer_radius-(.032 if i!=1 else .09)
		hoop.rings=80
		hoop.ring_segments=5
		hoop.material=g.solid([Color("4484d9"),Color("b8f5ff"),Color("9f78ea")][i])
		obj.mesh=hoop
		obj.rotation.x=PI*.5
		disc.add_child(obj)
	var diamond=PrismMesh.new()
	diamond.material=m
	diamond.size=Vector3(.09,.22,.11)
	for j in 35:
		var piece=MeshInstance3D.new()
		piece.mesh=diamond
		disc.add_child(piece)
		piece.position=Vector3(3.213+j%5*.111,0,0).rotated(Vector3.BACK,j*2.39)
		piece.rotation.z=j*2.39
		sparks.append(piece)
	var light=OmniLight3D.new()
	disc.add_child(light)
	light.position=Vector3(1,1,1.45)
	light.light_color=Color("69caff")
	light.light_energy=2.2
	light.omni_range=7.8
	refresh()
func refresh():
	if root==null:return
	day=g.s.day
	signboard.text=["84    NETTERSHEIM","84    HEIMWEG","84    AURECANTO","84    POSTFAHRT"][d.pick]
	disc.visible=d.step<5 or g.s.day>=d.next
func tick(dt):
	if root==null:return
	if day!=g.s.day:refresh()
	root.visible=g.a.distance_squared_to(POST)<9200.
	if not root.visible or not disc.visible:return
	time+=dt
	disc.rotation.z=time*.158
	for j in 3:disc.get_child(j).rotation.y=sin(time+j*1.7)*.127
	for i in sparks.size():sparks[i].scale=Vector3.ONE*(1.12+sin(2.4*time+i*1.71)*.73)
func target():
	if d.step==1 and w.d.group.charge>0:return "karl"
	return TARGET[d.step]
func near(id):
	return g.room=="" and id in g.npcs and g.a.distance_to(g.npcs[id].p)<3.15
func talk(t,opts):
	g.story.dialog("Linie 84",t,opts,"Weltenbruch    /    "+TITLE[d.step])
func interact(k):
	if not k in ["linie84","tank84","bank84","karl"]:return false
	if k=="karl" and target()!="karl":return false
	if k!=target():
		talk(HINT[d.step],[["Zum Ziel","worldbook:breach:go"],["Weiter","close"]])
		return true
	var opts=[["Weiter","worldbook:breach:advance"],["Später","close"]]
	match d.step:
		0:talk("Der Motor ist kalt, die Tür steht offen. Auf dem Fahrersitz vibriert ein Handy. Drei Prozent Akku. Eine neue Nachricht. Auf dem Display steht dein Name.",[["Handy nehmen","worldbook:breach:advance"],["Liegen lassen","close"]])
		1:talk("In der Zapfsäule steckt ein verschmorter Sicherungshalter. An einer Ecke hat jemand einen winzigen Schlüssel eingeritzt. Karls Werkstattzeichen.",[["Sicherung bergen","worldbook:breach:advance"],["Weiter","close"]])
		2:g.story.dialog("Karl","„Die Sicherung habe ich als Lehrling graviert. Vierzig Jahre ist das her. Nur hieß die Haltestelle damals anders.“ Er drückt dir das geladene Handy in die Hand.",[["Zur Bank","worldbook:breach:advance"],["Zur Werkstatt","worldbook:breach:shop"]],"Linie 84   ·   Eine alte Handschrift")
		3:talk("»Ich weiß, dass du es bist. Am alten Fahrplan steht plötzlich deine Schrift. Wir wollen nur wissen, ob du angekommen bist.« Hinter der Stimme schlägt eine Uhr. Gleichzeitig läuten die Glocken von Aurecanto.",[["Ich bin da.","worldbook:breach:advance"],["Noch mal hören","close"]])
		4:talk("Welche Verbindung soll bleiben? Du spielst in Aurecanto weiter. Über den Bus erreichst du jede Woche die andere Seite. Das Versprechen ist endgültig.",[["Erde anrufen","worldbook:breach:select:1"],["Hierbleiben","worldbook:breach:select:2"],["Postweg","worldbook:breach:select:3"],["Bedenkzeit","close"]])
		5:
			if d.next>g.s.day:talk(d.letter+" Die nächste Sendung kommt an Tag "+str(d.next)+".",[["Weiter","close"]])
			else:talk("Im Gepäckfach liegt ein Fundstück. "+CARGO[d.cargo]+". Die Nachbarn könnten es brauchen. Beim Verkauf am Markt würdest du acht Kupfer dafür bekommen.",[["Stiften","worldbook:breach:give"],["Verkaufen","worldbook:breach:sell"],["Später","close"]])
	return true
func act(id):
	var k=id.get_slice(":",0)
	var j=int(id.get_slice(":",1))
	if k=="go":
		g.walk_to(target())
		return
	if k=="shop" and near("karl"):
		g.moped.interact("karl")
		return
	if not near(target()):return
	match k:
		"advance":
			if d.step>=4:return
			var skip=d.step==1 and target()=="karl"
			if skip:w.d.group.charge-=1
			d.step=3 if skip else d.step+1
			w.record(TITLE[d.step],HINT[d.step])
			if d.step==3:w.d.group.notes+=1
			refresh()
			g.snd("loot")
			g.walk_to(target())
		"select":
			if d.step!=4 or j not in [1,2,3]:return
			pending=j
			talk(MSG[j]+" Das Versprechen bleibt in diesem Spielstand bestehen.",[["Versprechen","worldbook:breach:promise"],["Zurück","worldbook:breach:again"]])
		"again":interact("linie84")
		"promise":
			if d.step!=4 or pending==0:return
			d.step=5
			d.pick=pending
			pending=0
			d.next=g.s.day
			d.cargo=w.dice(6463,8)
			w.remember(END[d.pick],MSG[d.pick])
			refresh()
			interact("linie84")
		"give","sell":
			if d.step!=5 or d.next>g.s.day:return
			if k=="give":
				g.city.gift(5,"Fundbüro")
				w.d.esteem+=3
			else:g.s.coins+=8
			if d.pick==2:w.d.bread=mini(58,w.d.bread+6)
			if d.pick!=1:g.city.gift(4 if d.pick==2 else 2,"Linie 84")
			if d.pick!=2:w.d.group.notes=mini(999,w.d.group.notes+(2 if d.pick==1 else 1))
			d.letter=ECHO[d.visits%ECHO.size()]
			d.visits+=1
			d.next=g.s.day+7
			w.record(CARGO[d.cargo]+(" gespendet" if k=="give" else " verkauft"),d.letter)
			refresh()
			g.snd("loot")
			interact("linie84")
func draw(h,x,y):
	w.title(h,x,y,"Der letzte Bus","Ein Stück Straße am Südweg. Ein Fahrplan für eine Strecke, die in keiner Gildenkarte steht.")
	var col=Color("cebaff")
	h.box(x,y+88,962,152,Color("152b43"),w.EDGE,12)
	var p=Vector2(x+84,y+163)
	for i in 4:h.draw_arc(p,40+i*6,.3*i,TAU-.36*i,76,Color(col,1.-.2*i),1.6,true)
	h.text(p.x,p.y-22,"84",32,col,h.serif,true)
	h.text(x+165,y+116,"NETTERSHEIM     /     AURECANTO",17,col,h.bold)
	h.text(x+164,y+152,TITLE[d.step] if d.step<5 else END[d.pick],26,h.white,h.serif,false,745)
	for i in 6:
		h.box(x+167+i*126,y+206,116,6,col if d.step>=i else w.EDGE,Color.TRANSPARENT,2)
	h.para(x+4,y+265,HINT[d.step] if d.step<5 else MSG[d.pick]+" "+HINT[5],914,20,h.white,28)
	var extra="Zum Ziel gehen und mit E untersuchen. Du kannst an der Haltestelle jederzeit umkehren."
	if d.step==1 and w.d.group.charge>0:extra="Dein Notstrom überbrückt die defekte Sicherung. Gehe gleich zu Karl."
	if d.step==5:extra=d.letter if d.letter!="" else "Im Gepäckfach wartet schon ein Fundstück."
	h.para(x+3,y+360,extra,921,17,h.sub,23)
	var dest=PLACES[d.step] if target()!="karl" else PLACES[2]
	h.btn(x,y+438,428,55,"Zu "+dest if target()=="karl" else "Weg zeigen   ·   "+dest,"worldbook:breach:go",1,18)
	h.text(x+467,y+454,"Südweg   ·   Fund offen" if d.pick and g.s.day>=d.next else "Post an Tag "+str(d.next) if d.pick else "Schritt %d von 5"%(d.step+1),17,col,h.bold)
