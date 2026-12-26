extends RefCounted

var g
const HOUSE_PRICE=120
const OUT={"gilde":Vector2(-22,-9),"rosen":Vector2(30,-9),"taverne":Vector2(-16,1),"schmiede":Vector2(-8,-11),"haus":Vector2(5,4),"dungeon":Vector2(0,-156),"tree":Vector2(72,83),"pier":Vector2(76,157),"academy":Vector2(-108,-102),"mill":Vector2(-110,85),"observatory":Vector2(152,-118),"dhoran":Vector2(18,3),"teren":Vector2(39,4)}
const LABELS={"echo":"Kammer der Heimkehr","scentkey":"Der alte Schlüssel","aula":"Abenteurerakademie","garden":"Feld","stable":"Hühnerstall","work":"Werkbank","decor":"Einrichtung","relic":"Erinnerungsaltar","stockpile":"Lagertruhe","lina":"Lina","rift":"Schattenriss","gilde":"Gildenhalle","rosen":"Rosenhaus","taverne":"Zur Laterne","schmiede":"Schmiede","haus":"Stadthaus","depot":"Gildendepot","dungeon":"Sternentief","tree":"Alter Baum","pier":"Seesteg","academy":"Akademie","mill":"Windmühle","observatory":"Sternwarte","dhoran":"Dhoran","teren":"Teren","innkeeper":"Wirt","smith":"Silja","leave":"Ausgang","clerk":"Mira","board":"Auftragsbrett","maptable":"Kartentisch","hearth":"Kamin","bed":"Bett","anvil":"Amboss","rack":"Waffenständer","chest":"Truhe","desk":"Schreibtisch","stove":"Herd","driver":"Fahrersitz","gauge":"Manaanzeige","phone":"Kupfertelefon","bunk":"Liege","stairs":"Treppe","seal":"Sternensiegel","archive":"Hausbuch","library":"Bibliothek","kitchen":"Küche","goblin":"Goblin","dragon":"Sternendrache","asgardfight":"Asgard · Stufe 125","skeleton":"Knochenwache","wraith":"Schatten","crossbow":"Armbrustwächter","wagen":"Manawagen","elian":"Elian","alva":"Alva","mareva":"Mareva","rike":"Rike","elin":"Elin","hasko":"Hasko","elou":"Elou","sabela":"Sabela","kuno":"Kuno","birk":"Birk","mats":"Mats","hannes":"Hannes"}
const FAMILIE=["asgard","yuna","liora","elian","alva","tavia","elou","sabela","mareva","rike","elin","hasko","brannok","kareth","ravna","dhoran","teren"]
const HOUSE={
	"elian":"Yunas Sohn starrt auf die langen Ohren, die eben über dem Rand der Wiege aufgetaucht sind. Dann macht seine Hand die Bewegung eines kleinen Hasen nach.",
	"alva":"Die Kleine öffnet ein Auge. Theo legt sich wortlos vor ihre Wiege. Ein winziger Seufzer. Schon schläft sie wieder.",
	"mareva":"„Als ich die Haustür heute Morgen aufgemacht habe, standen da schon die ersten Besucher. Du bist der erste mit so kurzen Beinen.“ Ihr Blick wandert zu Theo.",
	"rike":"„Sag mal, frisst der Kleine Äpfel?“ Theo schiebt den Napf genau einen Fußbreit auf Rike zu. „Dachte ich mir.“",
	"elin":"„Die Decken kommen direkt aus der Sonne. Fass mal an.“ Einen Augenblick später riecht eine davon nach nassem Hund.",
	"hasko":"„Hier.“ Er hält dir einen Holzrest hin. „Erst die Löcher anzeichnen, dann die Säge ansetzen. Sonst passt hinterher die Klemme nicht.“",
	"elou":"Auf der Kante des alten Tanzbodens stehen fünf Namen. Elou fährt mit dem Finger darüber. „Mach dir die Mühe und lern jeden einzelnen.“",
	"sabela":"„Hast du Tavia schon gesehen? Sie kann sich an einem Problem festbeißen wie dein Kleiner an seinem Spielzeug.“",
	"kuno":"Der Ghul zieht einen Strumpf über seine Hand. Zwei Finger wackeln wie Hasenohren. Elian gluckst.",
	"birk":"Der Ghul hält dir die Tür auf. Dann hakt er für den Bruchteil einer Sekunde seinen kleinen Finger in deinen.",
	"mats":"Unter der blauen Mütze ist kaum ein Gesicht zu sehen. Links ein Dolch. Die rechte Hand hebt sich zum Halt, bis Theo die Stufe geschafft hat.",
	"hannes":"Hannes rafft vorsichtig deinen Mantelsaum. Erst als Theo vorbeigeflitzt ist, lässt er ihn wieder fallen.",
	"dhoran":"„Brannok hat mir schon von dem neuen Wachhund erzählt.“ Der Bärenmensch salutiert vor Theo. „Meinst du, er übernimmt morgen die Frühschicht?“",
	"teren":"„Bis zum Abend hab ich den Hof. Wenn der Wagen raus muss, bleib bitte hinter dem Torbogen. Er schwenkt weit aus.“"}
const FLOORS=["Vergessene Hallen","Flutgewölbe","Schlackenschlund","Wurzelgrab","Sternenaltar","Halle des Pendels","Spiegelgrotte","Archiv der Asche","Garten der Nacht","Herz der Ewigkeit"]
const ROUTES={"mira":[Vector2(-20,-6),Vector2(-24,-5)],"jorin":[Vector2(7,-4),Vector2(2,-2)],"tavia":[Vector2(34,-4),Vector2(32,-7)],"yuna":[Vector2(30,-5),Vector2(32,-5)],"liora":[Vector2(24,0),Vector2(28,-6)],"dhoran":[Vector2(19,-4),Vector2(21,4)],"teren":[Vector2(42,4),Vector2(36,4)],"oskar":[Vector2(25,4),Vector2(28,-8)],"asgard":[Vector2(29,3),Vector2(30,-6)]}
func title():
	if g.dungeon():return "E%d  ·  "%floor_no()+FLOORS[floor_no()-1]
	if g.room=="":return "Aurecanto"
	if g.room=="haus" and g.s.house:return "Dein Stadthaus"
	if g.room=="hof" and g.s.estate:return "Dein Landgut"
	if g.room=="pocket":return "Taschendimension"
	return LABELS.get(g.room,"Aurecanto")
func floor_no():return int(g.room.substr(1))
func enemies_left():
	var count=0
	for u in g.units:
		if u.hp>0:count+=1
	return count
func schedule():
	var hour=g.s.hour
	var shift=1 if hour<6 or hour>=20 else (0 if hour>=12 and hour<17 else -1)
	for k in ROUTES:
		var n=g.npcs[k]
		n.moving=false
		if g.a.distance_squared_to(n.p)<12. or g.track==k and not g.route.is_empty():continue
		var point=g.freepoint(ROUTES[k][shift]) if shift!=-1 else g.anchors.get(k,OUT.get(k))
		var to=point-n.p
		if to.length()>.05:
			var p=g.shift(n.p,to.limit_length(.29))
			if p.distance_to(n.p)>.001:
				n.ob.rotation.y=g.angle(to)
				n.moving=true
				n.p=p
				n.ob.position=g.v3(p)

func populate_world():
	g.npcs.haus.title="Dein Stadthaus" if g.s.house else "Stadthaus"
	var used=[]
	for k in g.npcs:used.append(g.npcs[k].p)
	var guards=[Vector2(28,5),Vector2(32,5),Vector2(35,-10),Vector2(23,-7)]
	for x in [17,20,23,26,34,37,40,43,46]:guards.append(Vector2(x,6))
	for z in [-2,-5,-8,-11,-14,-17,-20]:
		for x in [16,47]:guards.append(Vector2(x,z))
	for x in [19,22,25,28,31,34]:guards.append(Vector2(x,-21))
	var rng=RandomNumberGenerator.new()
	rng.seed=46
	for i in guards.size():
		var p=g.freepoint(guards[i])
		for tries in 200:
			var ok=g.POP.has_point(p) and p.y<6.56
			for r in used:
				if p.distance_squared_to(r)<2.3:
					ok=false
					break
			if ok:break
			p=Vector2(rng.randi_range(16,47),rng.randi_range(-21,6))
			p=g.freepoint(p)
		used.append(p)
		g.battle.spawn("crossbow" if i>=28 else "armor",p)
	for row in [["goblin",-66,114],["wolf",150,61],["slime",92,114],["wolf",-178,-53],["skeleton",27,-113],["skeleton",1,-137],["wolf",132,-52],["slime",-85,60],["goblin",-159,180],["wraith",183,-205],["wolf",154,197],["skeleton",-177,-156]]:
		for i in 2:g.battle.spawn(row[0],g.freepoint(Vector2(row[1]+4*i,row[2]+3*i)))
	hostility()
	g.quest.update()
	g.academy.populate_world()
func hostility():
	g.npcs.asgard.ob.visible=g.s.rose>=0
	if g.s.rose<0:
		g.battle.spawn("asgardfight",g.npcs.asgard.p,"shadeA")
		for i in 4:g.battle.spawn("skeleton",g.freepoint(Vector2(24+i*4,-2)),"shade"+str(i))
		g.pulse(g.npcs.asgard.p,g.RED,7.)
	else:
		for u in g.units.duplicate():
			if u.code.begins_with("shade"):
				u.ob.visible=false
				g.actor_pool.erase(u.ob)
				u.ob.queue_free()
				g.units.erase(u)
func populate_room():
	var r=g.room
	g.new_npc("leave",g.indoor.entry,"","Zurück" if g.dungeon() else "Ausgang")
	if r=="aula":
		g.academy.populate()
		return
	if r=="gilde":g.indoor.points["depot"]=Vector2(-8,-4)
	for key in g.indoor.points:
		var k="mira" if key=="clerk" else key
		var model=k if k in ["mira","innkeeper","smith"] or k in HOUSE else ""
		g.new_npc(k,g.indoor.points[key],model)
	if not g.dungeon():return
	var n=floor_no()
	var types=[["goblin","skeleton"],["wolf","skeleton"],["skeleton","wraith"],["wraith","skeleton"],["wraith","wraith"],["skeleton","wolf"],["wraith","wolf"],["skeleton","wraith"],["wraith","wraith"],["wraith","skeleton"]][n-1]
	var pts=g.indoor.foes
	for i in pts.size():
		var k=r+"-"+str(i)
		if k in g.s.defeated:continue
		var enemy="titan" if n==10 and i==pts.size()-1 else "dragon" if n==5 and i==pts.size()-1 else types[i%2]
		g.battle.spawn(enemy,g.freepoint(pts[i]),k)
	if r=="d1":g.academy.rites()
	if r in g.s.events:g.npcs.seal.title="Aktives Siegel"
	if r in g.s.chests:g.npcs.chest.title="Leere Truhe"

func rep(k,change=0):
	var v=clampi(g.s.reputation.get(k,0)+change,-100,100)
	if change!=0:g.s.reputation[k]=v
	return v
func adjust(group,amount):
	for k in group:rep(k,amount)
func say(who,words,choices=[]):
	g.story.dialog(who,words,choices,title())
func at_house():
	return g.room=="" and "haus" in g.npcs and g.a.distance_to(g.npcs.haus.p)<=3.15

func house_door():
	var s=g.s
	if not at_house():return
	if s.house:
		g.enter("haus")
		return
	if s.done.is_empty():
		say("Ein Schlüssel am roten Band","Am Türgriff hängt ein Schild. „Stadthaus mit Bett und Truhe für %d Kupfer. Die Gilde bürgt für alle, die bei Mira einen Auftrag abgerechnet haben. Rang F genügt.“"%HOUSE_PRICE,[["Zu Mira","walk:mira"],["Zur Taverne","walk:taverne"],["Später","close"]])
	elif s.coins<HOUSE_PRICE:
		say("Noch ein paar Münzen","Miras Siegel öffnet dir den Weg zum Kauf. Für das Stadthaus fehlen dir noch %d Kupfer. Der Wirt der Taverne bietet ein Bett für sechs Kupfer an."%(HOUSE_PRICE-s.coins),[["Aufträge","jobs"],["Zur Taverne","walk:taverne"],["Später","close"]])
	else:
		say("Der Schlüssel zum Stadthaus","Die Gilde hat für dich gebürgt. Für %d Kupfer bekommst du den Schlüssel. Danach kannst du hier jederzeit schlafen und über die Truhe auf dein Gildendepot zugreifen. Du hast %d Kupfer."%[HOUSE_PRICE,s.coins],[["Für %d Kupfer kaufen"%HOUSE_PRICE,"a:buy_house"],["Später","close"]])

func interact(k):
	if g.academy.interact(k):return true
	var s=g.s
	if not s.theo_found and (k in HOUSE or k in ["rosen","lina","rift","phone"]):
		g.trail.hint()
		return true
	if k in FAMILIE or k in HOUSE or k=="oskar":
		if s.rose!=-1 and not "meet"+k in s.events:
			s.events.append("meet"+k)
			rep(k,10)
		if k in HOUSE:
			if s.rose<0:say(g.Names[k],"„Der Weg nach draußen ist frei. Sprich mit Ravna.“",[["Zu Ravna","walk:ravna"],["Zurück","close"]])
			else:
				var acts=[["Ruf im Haus","people"],["Weiter","close"]]
				if k in FAMILIE and not k in ["elian","alva"] and rep(k)<50:acts.push_front(["Auf Tee einladen · 5 Cu","a:tea:"+k])
				say(g.Names[k],HOUSE[k],acts)
			return true
	if k in ["lina","rift"] or k=="tree" and s.lina in [1,2,3,13,14] or k=="pier" and s.lina in [4,5,6] or k=="academy" and s.lina in [7,8,9,10,11] or k=="observatory" and s.lina==12:
		if not s.theo_found:g.trail.hint()
		else:g.quest.meet()
		return true
	match k:
		"haus":house_door()
		"depot":
			if g.room=="gilde":g.closet.open(3,"chest_items")
		"gilde","taverne","schmiede","rosen":
			if k=="rosen" and (s.rose<0 or not s.welcome):say("Geschlossen","Einlass gibt es bei der Torwache.",[["Zur Wache","walk:brannok"]])
			else:g.enter(k)
		"dungeon":
			var choices=[["Erste Etage","a:d1"]]
			if s.unlocked>1:choices.append(["Etage %d"%s.unlocked,"a:d"+str(s.unlocked)])
			choices.append(["Hierbleiben","close"])
			say("Sternentief","Unter den Bergen liegen zehn Hallen. Die Siegel öffnen den Weg zur nächsten Etage. Nimm Heiltränke mit. Dein Gildenrang spielt hier keine Rolle.",choices)
		"leave":
			if g.dungeon() and floor_no()>1:say("Treppe nach oben","Der Weg zur Oberfläche bleibt jederzeit offen.",[["Zur Oberfläche","a:leave"],["Eine Etage hoch","a:d"+str(floor_no()-1)],["Bleiben","close"]])
			else:g.leave()
		"mill":
			if s.lina==8 and not s.theo_found:g.trail.hint()
			elif s.lina==8:
				g.quest.advance(9,45)
				say("Eine Seite für jeden","Die Mühle riecht nach warmem Mehl. Auf dem Sims liegt ein Buch, in Segeltuch gebunden. Auf den Rücken hat jemand einen winzigen Hund gestickt.",[["Zur Akademie","walk:lina"],["Später","close"]])
			else:say("Unter den Flügeln","Am Rad klebt ein Streifen rotes Tuch. Auf dem Wegweiser steht „Zum alten Baum“.",[["Linas Chronik","chronicle"],["Weiter","close"]])
		"academy":g.enter("aula")
		"tree","pier","observatory":
			say(g.title_for(k),{"tree":"An einem Ast baumelt ein Stück ausgeblichenes Garn."+(" Theo setzt sich darunter und wartet." if s.theo_found else ""),"pier":"Das Wasser unter den Planken ist so klar, dass du die Steine zählen kannst.","observatory":"Auf der Sternenkarte fehlt ein einziges Feld. Es hat die Form einer geöffneten Tür."}[k],[["Linas Chronik","chronicle"],["Weiter","close"]])
		"innkeeper","bed","bunk":
			var price=6 if g.room=="taverne" else 0
			say("Eine ruhige Nacht","Schlaf füllt Leben und Mana auf. Die Welt wacht in acht Stunden wieder auf. "+("Ein Zimmer kostet sechs Kupfer." if price else ("Theo hat es sich schon bequem gemacht." if s.theo_found else "Du kannst hier kostenlos übernachten.")),[["Übernachten","a:sleep"],["Weiter","close"]])
		"smith","rack","anvil":
			var acts=[]
			if 2 not in s.bag_items:acts.append(["Spieß · 3 Erz","a:forge2"])
			if 7 not in s.bag_items:acts.append(["Wams · 2 Erz","a:forge7"])
			acts.append_array([["Werkstatt","i:tab:4"],["Zurück","close"]])
			say("Meisterin Silja","„Ich schlag dir was aus dem Erz, das du mitbringst. Gute Arbeit braucht ihre Zeit.“ Im Beutel sind %d Erzstücke."%s.metal,acts)
		"board":g.show_screen("jobs")
		"maptable":g.hud.action("map")
		"hearth","kitchen","stove":
			if s.spent!=s.day:
				s.spent=s.day
				s.pots+=1
				say("Ein heißer Sud","Einmal am Tag kannst du hier einen Heiltrank abfüllen. Heute hat es für eine weitere Flasche gereicht.")
			else:say("Glühende Kohlen","Morgen kannst du wieder einen Heiltrank abfüllen.")
		"desk","library":
			if s.theo_found:g.show_screen("chronicle")
			else:g.trail.hint()
		"archive":g.show_screen("people")
		"phone":
			var choices=[["Auflegen","close"]]
			if s.favor and not s.wire:choices.push_front(["Theo suchen lassen","sniff"])
			say("Kupfertelefon","Es knackt zweimal. Aus dem Anhänger tönt eine Stimme. „Hier wackelt etwas. Schick mal den kleinen Spürhund los!“",choices)
		"driver","gauge":say(g.title_for(k),"Kupferleitungen verlaufen unter dem Armaturenbrett. Die Manaanzeige ist voll. Der Wagen steht gesichert im Hof.",[["Zum Telefon","walk:phone"],["Weiter","close"]])
		"stairs","chest","seal":vault(k)
		_:return false
	return true

func vault(k):
	var s=g.s
	var r=g.room
	if not g.dungeon():
		if r!="haus" or not s.house:return
		if not r in s.chests:
			s.chests.append(r)
			s.metal+=2
			s.pots+=2
			say("Willkommen zu Hause","In der Truhe liegen zwei Erzstücke und zwei Heiltränke. Sie sind jetzt in deinem Beutel.",[["Gildendepot öffnen","a:depot"],["Weiter","close"]])
		else:g.closet.open(3,"chest_items")
		return
	var n=floor_no()
	var left=enemies_left()
	if left>0:
		say("Eine kalte Hand","Das Siegel hält die Halle verschlossen. Besiege noch %d Gegner. Über die Eingangstreppe kommst du jederzeit zurück."%left)
		return
	if k=="chest":
		if r in s.chests:
			say("Leere Truhe","Du hast deinen Schatz schon geborgen.",[["Inventar öffnen","pack"],["Zurück","close"]])
			return
		s.chests.append(r)
		s.pots+=1
		g.gain(25*n,20*n,1)
		var index=[8,3,9,4,10,g.inv.find("pack",5),g.inv.find("cloak",7),g.inv.find("offhand",7),g.inv.find("head",7),g.inv.find("pack",6)][n-1]
		var item=g.inv.award(index)
		g.track="seal" if not r in s.events else "stairs"
		say("Schatz der Tiefe",("Du erhältst "+g.inv.ITEMS[index][0]+". " if item else "Dieses Stück hast du schon. ")+"Dazu ein Heiltrank, ein Lernpunkt und %d Kupfer."%(20*n),[["Inventar","pack"],["Zum Siegel","walk:seal"],["Weiter","close"]])
	elif k=="seal":
		if not r in s.events:
			s.events.append(r)
			s.unlocked=mini(10,maxi(s.unlocked,n+1))
			g.snd("level")
			g.pulse(g.a,g.ICE,4.)
			g.npcs.seal.title="Aktives Siegel"
		g.track="stairs"
		say("Das letzte Siegel" if n==10 else "Ein Pfad öffnet sich","Über dir ist zum ersten Mal wieder der Himmel zu sehen." if n==10 else "Das Siegel leuchtet. Die Treppe führt tiefer. Vom Eingang aus kannst du jetzt direkt zur nächsten Etage.",[["Zur Truhe","walk:chest"],["Zur Treppe","walk:stairs"],["Bleiben","close"]])
	elif not r in s.events:say("Treppe versiegelt","Aktiviere das Sternensiegel in dieser Halle.",[["Zum Siegel","walk:seal"],["Hierbleiben","close"]])
	elif n<10:say(FLOORS[n],"Die nächste Halle wartet. Hast du den Schatz dieser Etage schon geholt?",[["Tiefer gehen","a:d"+str(n+1)],["Zur Truhe","walk:chest"],["Hierbleiben","close"]])
	else:say("Licht im Sternentief","Zehn Siegel leuchten über der Treppe. Der Weg zum Tageslicht ist frei.",[["Zur Oberfläche","a:leave"],["Zur Truhe","walk:chest"],["Bleiben","close"]])
func act(id):
	var s=g.s
	if id.begins_with("tea:"):
		var k=id.get_slice(":",1)
		if s.coins<5:
			say("Teestunde","Für zwei Tassen fehlt dir das Kupfer.")
			return
		s.coins-=5
		rep(k,15)
		g.clockwork.rest(1)
		say("Zwei Tassen Tee","Eine Stunde lang tauscht ihr Geschichten aus. Ruf bei "+g.Names[k]+" jetzt %+d."%rep(k),[["Hausbuch","people"],["Weiter","close"]])
		return
	match id:
		"buy_house":
			if s.house or not at_house():return
			if s.done.is_empty() or s.coins<HOUSE_PRICE:
				house_door()
				return
			s.coins-=HOUSE_PRICE
			s.house=true
			g.npcs.haus.title="Dein Stadthaus"
			g.snd("loot")
			g.enter("haus")
			say("Der erste eigene Schlüssel","Der Schlüssel dreht sich ein wenig schwer. Die Dielen knarzen unter deinen Stiefeln. Dieser Ort gehört jetzt dir.",[["Zur Truhe","walk:chest"],["Umsehen","close"]])
		"depot":
			if g.inv.home_access():g.closet.open(3,"chest_items")
		"sleep":
			if g.room not in ["taverne","haus","wagen"] or g.room=="haus" and not s.house:return
			var cost=6 if g.room=="taverne" else 0
			if s.coins<cost:
				if s.house:say("Zu wenig Kupfer","In deinem Stadthaus kannst du kostenlos übernachten.",[["Nach Hause","walk:haus"],["Zurück","close"]])
				else:say("Zu wenig Kupfer","„Sechs Kupfer kostet das Zimmer. Wenn du noch einen Auftrag suchst, frag Mira in der Gilde.“",[["Zu Mira","walk:mira"],["Zurück","close"]])
				return
			s.coins-=cost
			g.clockwork.rest(8)
			g.saga.nose.sleepover()
			g.show_screen("")
			g.toast("Ausgeruht   ·   "+g.clockwork.time_label())
		"forge2","forge7":g.inv.forge(int(id.right(1)))
		"leave":g.leave()
		"wagen","d1","d2","d3","d4","d5","d6","d7","d8","d9","d10":g.enter(id)
		"summon":
			for i in 3:
				var p=g.freepoint(Vector2(27+3*i,2))
				g.pulse(p,g.ICE,1.3)
				var ghost=g.make_actor("skeleton",p)
				ghost.rotation.y=PI
				var tw=ghost.create_tween()
				tw.tween_interval(8.)
				tw.tween_property(ghost,"scale",Vector3.ONE*.01,.6)
				tw.tween_callback(dismiss.bind(ghost))
			g.show_screen("")
			g.snd("spell")
			g.toast("Asgard ruft drei Wächter für eine Übung.")


func dismiss(ghost):
	g.actor_pool.erase(ghost)
	if is_instance_valid(ghost):ghost.queue_free()
