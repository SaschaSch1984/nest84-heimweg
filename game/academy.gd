extends RefCounted
## The school owns only its persistent story records. Practice loadouts and
## their cooldowns stay with the codex and never enter a save.
var g
var book={}
var page=0
var legend=0
var teacher=0
var note=""
var chapter=-1
var chapter_step=-1
var lesson=-1
var passed=-1
var branch=0
var last_speaker=""
var cooldown=0.
var familiar
var familiar_time=0.
var familiar_delay=0.
var familiar_kind=-1
var clock=0.
var elapsed=0.
var hits=0
var total=0
var biggest=0
var silent=0.
var challenge=false
var frozen=false
var timer=0.
var pressure=false
var pressure_time=0.
var targets=[0,0,0]
var pose=0
const D=preload("res://class_book.gd")
const LEX=["Schattenmonarch","Drachenfürst","Rosenritter"]
const LORE=["Die dritte Glocke","Ein Flügel aus Kupfer","Die Wache am Regenbogen"]
const GLYPH=[Color("c4a4fd"),Color("ffba7d"),Color("ee97ae")]
const GIFT=["Nachtgeleit","Flug der Morgenröte","Unter meinem Schild"]
const PASSIVE=["+20 % Schaden gegen Ziele unter 35 % Leben.","+16 % Schaden gegen Ziele über 70 % Leben.","+12 % Schaden, solange du selbst über 50 % Leben hast."]
const MAGICS=["Rufe für 15 s einen Schatten herbei. Seine Ketten binden Gegner und heilen dich pro Treffer.","Fia kämpft 18 s an deiner Seite und versengt alle Gegner in 4 m um ihr Ziel.","Heile dich um 35 % deiner LP, schütze dich 7 s und wirf 5 s lang Schaden zurück."]
const LANDMARKS={
 "academy_gate":"Akademie · Ostportal","emberwing":"Verletzter Drache","rektor":"Rektorin Sorel",
 "meister":"Davin · Waffenlehre","pakt":"Aven · Paktkunde","archivarin":"Iria · Bibliothek",
 "lehrbuch":"Atlas der Künste","protokoll":"Keil · Arena","falknerin":"Mara · Drachenkunde",
 "lehrpult":"Versiegeltes Pult","nachtschrift":"Hohles Buch","schleier":"Nerin · Grabkunde",
 "stille":"Edda · Übergänge","grabhand":"Namenloses Grab","sternengast":"Fia · Drachenkind",
 "tavia":"Tavia","ravna":"Ravna","asgard":"Asgard"}
const MODELS={"rektor":"woman","meister":"ally0","pakt":"ally1","archivarin":"grandma","protokoll":"man","falknerin":"ally2"}
const MENTORS=["meister","pakt","falknerin","archivarin","rektor","protokoll","schleier","stille"]
const AREAS=["Hörsaal · Westflügel","Paktkammer · Nordost","Studienzimmer · Ostflügel","Bibliothek · Nordwest","Sternenhalle · Mitte","Übungsring · Norden","Geheimloge · Bibliothek","Geheimloge · Hörsaal"]
# Each teacher has one free authentic introductory technique from each subject.
const SUBJECTS=[[0,8,11],[1,5],[4,14],[10,13],[6,12],[2,3],[7,15],[9]]
const LESSONS=[
 ["Was bestimmt bei zwei aufeinanderfolgenden Klassenkünsten deinen Kombobonus?","Die erste Klasse","Die teurere Kunst",0,"Dreh die Reihenfolge um. Aus zusätzlichem Schaden kann so ein günstigerer Zauber werden."],
 ["Kann ein Beschwörer gleichzeitig die Künste eines Nekromanten führen?","Erst ab Rang D","Ja, mit gelernten Künsten",1,"Prüfe in der Arena, welche Wesen sich am Ziel in die Quere kommen. Gib dem Rudel Platz."],
 ["Ein Drache landet vor dir und klappt einen blutenden Flügel ein. Was machst du zuerst?","Den Flügel strecken","Abstand halten",1,"Leg ein Tuch und ein paar Früchte ab. Wenn du dich setzt, kann er selbst entscheiden, ob er näherkommt."],
 ["Welche beiden Dinge bleiben beim Verlassen der Akademie erhalten?","Gelerntes und echte Sets","Jede Testbelegung",0,"Im Übungsring hast du ein eigenes Testset. Draußen findest du deine vorherige Leiste wieder."],
 ["Ein Gildenprüfer bietet dir einen höheren Rang an. Was geschieht, wenn du ablehnst?","Dein Rang bleibt erhalten","Die Talente verfallen",0,"Die Akademie verlangt keine Rangprüfung. Hier ist ein F genauso willkommen wie ein S."],
 ["Womit vergleichst du zwei ganz unterschiedliche Kampfstile am besten?","Mit dem höchsten Treffer","Mit gleich langen Läufen",1,"Eine große Zahl ist schnell gemalt. Bei mir zählen alle Treffer in denselben fünfzehn Sekunden."],
 ["Warum fehlt auf dem letzten Grabstein der Name?","Er wurde verkauft","Jemand hat ihn bewahrt",1,"Geschichten wandern. Wer einem Schatten seinen Namen zurückgibt, bekommt einen Weggefährten."],
 ["Welche Zutat einer Tinktur darf fehlen, wenn der Gefährte schon vor dem ersten Schluck gesund wird?","Keine. Ich schreibe es auf.","Die halbe Mischung",0,"Ein unerwarteter Effekt ist ein Hinweis. Schlage den Atlas auf und prüfe eine zweite Kombination."]]
# Separate cases for each of the eight additional subjects.
const CASES={
 8:["Mit Himmelsstoß durchbohrst du eine Reihe Gegner und triffst noch einmal im Kreis. Um wen erscheint dieser Kreis?","Um das Ziel","Um mich",0,"Wähle ein Ziel in der zweiten Reihe. So erwischst du mit der Spitze auch die erste."],
 11:["Nach Hundert Fäusten greift der Gegner mit einem schweren Hammer an. Was steht dir sofort wieder zur Verfügung?","Ein zweiter Faustwirbel","Die Ausweichrolle",1,"Rolle seitlich aus dem roten Kreis, sobald die vier Treffer gefallen sind."],
 5:["Vor dir stehen vier Knochenwachen. Wie viele kannst du mit einem Grabesgriff gleichzeitig fesseln?","Drei","Alle vier",0,"Der Grabesgriff entzieht bis zu drei Gegnern Leben. Zum vierten hältst du Abstand."],
 14:["Dein Jagdwolf hat eine Beute gefunden. Was fliegt ihm bei Gemeinsamer Jagd hinterher?","Ein Wurfnetz","Ein Bumerang",1,"Der Wolf lenkt die Beute ab. Gib dem Bumerang genug Platz für den Rückweg."],
 13:["Eine Druidin bindet drei Schatten im Wurzelhain. Wann wirkt ihre Heilung auf sie selbst?","Schrittweise","Nur beim letzten Treffer",0,"Die Wurzeln bleiben stehen. Du kannst dich bewegen, während sie dich heilen."],
 12:["Manchmal geht uns mitten im Gefecht das Mana aus. Welche Kunst hilft einem Barden dabei, es zu erneuern?","Nachtklingen","Sternenlied",1,"Sternenlied schickt sechs Töne auf die Reise. Vier Sekunden lang gewinnst du Mana zurück."],
 3:["Mit Lichtbastion erreichst du alle Gegner in fünf Metern. Was schützt dich, wenn der erste zurückschlägt?","Fünf Sekunden Schutz","Ein einzelner Konter",0,"In der Bastion wirst du geheilt. Nutze die fünf Sekunden, um wieder Platz zu gewinnen."],
 15:["Du legst Schattensiegel an einem Tor. Wann brechen die drei Siegel?","Gleichzeitig","Zeitversetzt",1,"Kombiniere die Siegel mit einem Wurzelhain, damit die Wache vor der Tür bleibt."]}
func lecture(c,index):return CASES.get(c,LESSONS[index])
const TRACK=[
 ["nachtschrift","grabhand","schleier","grabhand","schleier"],
 ["falknerin","emberwing","emberwing","sternengast","sternengast"],
 ["rektor","tavia","protokoll","ravna","asgard"]]
const AIMS=[
 ["Lies das hohle Buch in der Bibliothek.","Säubere die erste Etage des Sternentiefs, aktiviere das Siegel und untersuche das namenlose Grab.","Bring Nerin die beschriftete Scherbe in die Bibliothek.","Kehre zum Grab zurück. Rufe dort einen Schwarm herbei und besiege acht Untote aus dem Grab.","Suche Nerin in der Bibliothek auf und bestehe die letzte Prüfung."],
 ["Besuche Mara im Ostflügel und nimm den Verband mit.","Finde das verletzte Drachenkind bei der Windmühle und löse die Schlinge.","Kehre an den Mühlbach zurück. Zeige dem Drachen, dass du sein Vertrauen verdienst.","Begleite Fias erste Flugstunde im Ostflügel.","Kehre zu Fia zurück und biete ihr den Pakt an."],
 ["Befreunde dich mit den Schwarzen Rosen. Sprich danach mit Rektorin Sorel.","Bitte Tavia im Rosenhof um persönlichen Unterricht.","Meistere bei Keil einen 15-Sekunden-Lauf mit 600 Schaden. Melde dich anschließend bei ihm.","Suche Ravna am Südtor auf und übernimm ihre Regenwache.","Entscheide bei Asgard im Rosenhof, ob du den Eid leisten willst."]]
const YEARS=[[0,0,1,1,1],[0,0,1,1,1],[0,0,1,1,1]]
const LETTERS=[
 ["Die Kerbe des Glockengießers","Ein Jahr lang reist Nerin zu den Dörfern, die niemand mehr auf den Karten findet. Im ersten Schnee kommt ein Umschlag. Eine Scherbe aus dem Grab passt genau in das Siegel."],
 ["Die leere Schale","Am Mühlbach liegt ab dem nächsten Frühling jede Woche eine runde Schuppe in der Futterschale. An deinem Jahrestag ist die Schale leer. Ein Schatten gleitet über das Feld."],
 ["Ein leiser Schritt","Jeden Herbst stickt Tavia einen neuen Knoten in die Kordel deiner Übungsjacke. Diesmal hängt daran ein Stück schwarzer Stoff. Auf der Rückseite stehen drei Worte. „Du bist bereit.“"]]
const EPILOGUES=[
 ["Ein Blatt aus Stein","An jedem Jahreswechsel wartet eine Scherbe auf der Fensterbank. Diesmal trägt sie deinen Namen. Nerin wusste, dass der Tote am Tor dein Gesicht vergessen würde."],
 ["Das Maß der Flügel","In einem weiteren Jahr passt der kleine Drache nicht mehr durch das Fenster im Ostflügel. Mara lässt den Flügel der alten Tür ausheben. Für Fia bleibt er offen."],
 ["Tavias Mantel","Im dritten Herbst schickt Tavia einen Brief. „Der erste Mantel, den ich selbst genäht habe, war zu kurz. Diesmal habe ich zweimal gemessen.“"]]
const MIDDLES=[
 ["Der leere Turm","Im nächsten Sommer hebt ein Gewitter den letzten Stein über der Gruft. Unter dem Grab ertönt die Glocke. Sie schlägt zweimal und verstummt."],
 ["Fias Heimkehr","Ein weiteres Jahr vergeht. Im Hof der Akademie fehlt seit gestern eine Schiefertafel. Auf ihrem Rahmen sitzt ein vertrautes kleines Wesen und übt das Landen."],
 ["Das kurze Los","Im nächsten Herbst hat die Wache eine Stelle offen. Während die anderen zuhause am Feuer sitzen, wartet eine junge Tiermenschin vor dem Rosenhof auf ihre Ablösung."]]
const POSTSCRIPT=[
 ["Vor der dritten Glocke hält Nerin dir die Hand hin.","Am Rand des Briefs findest du Nerins Karte. Die Tinte führt bis zum Tor der Schule."],
 ["Auf der Rückseite entdeckst du den Abdruck des Arms, auf dem Fia saß.","Ein winziges Brandloch in der Ecke erinnert dich an Fias ersten Alleinflug."],
 ["Die Wirtin lässt dir ausrichten, der Händler habe seine Stube gerade bezahlt.","Im Umschlag liegt ein Löffel für Honig. Die Gilde bedankt sich für deine Hilfe."]]
const ANTHOLOGY=["Erste Spur","Die Begegnung","Ein neuer Frühling","Die Bewährungsprobe","Der letzte Brief","Vermächtnis"]

func _bounded(old,key,low,high,default_value=0):
	var v=old.get(key,default_value)
	return clampi(v,low,high) if v is int else default_value

func init_save():
	var old=g.s.get("school",{})
	if not old is Dictionary:old={}
	book={"progress":[],"days":[],"decisions":[],"selected":-1,"exam":0,"exam_best":0,
	"taught":[],"scroll":false,"hollow":false,"graves":0,"private":false,"records":{},"wave":0}
	for k in ["scroll","hollow","private"]:
		if old.get(k,false)==true:book[k]=true
	for k in ["exam","exam_best","graves"]:book[k]=_bounded(old,k,0,999999999)
	for k in ["progress","days","decisions"]:
		var data=old.get(k)
		for j in 3:
			var v=data[j] if data is Array and j<data.size() and data[j] is int else 0
			book[k].append(clampi(v,0,5 if k=="progress" else 9 if k=="decisions" else 999999999))
	if book.progress[0]>=3 and old.get("wave",0) in [8,16]:book.wave=old.wave
	if old.get("taught") is Array:
		for id in old.taught:
			if id is int and id in range(16) and id not in book.taught:book.taught.append(id)
	if old.get("records") is Dictionary:
		for c in book.taught:
			var id=old.records.get(c,-1)
			if id is int and id in range(c*105,c*105+105):book.records[c]=id
	var s=_bounded(old,"selected",-1,2,-1)
	if unlocked(s):book.selected=s
	g.s.school=book
	page=0
	teacher=0
	legend=0
	cooldown=0.
	intent=""
	pose=0
	reset_stats()
	for k in LANDMARKS:
		if k not in g.Names:g.Names[k]=LANDMARKS[k]

func trial():return g.room=="aula"
func unlocked(i):return i is int and i>=0 and i<3 and book.get("progress",[]).size()==3 and book.progress[i]==5
func _years(i):
	return clampi(book.progress[i]-1-(1 if waiting(i) else 0),0,3)
func experienced():
	if book.is_empty():return 0
	return maxi(_years(0),maxi(_years(1),_years(2)))
func enabled():
	if book.is_empty():return -1
	var id=book.selected
	if id==2 and g.s.rose!=1:return -1
	return id if unlocked(id) else -1
func factor(u):
	match enabled():
		0:return 1.20 if u.hp<u.maxhp*.35 else 1.
		1:return 1.16 if u.hp>u.maxhp*.70 else 1.
		2:return 1.12 if g.s.hp>g.maxhp()*.50 else 1.
	return 1.

func clear():
	if pressure and trial() and not g.loading:g.s.hp=g.maxhp()
	_remove_familiar()
	pressure=false
	challenge=false
	lesson=-1
	passed=-1
	if page==3:page=0
	last_speaker=""
	chapter=-1
	chapter_step=-1
	timer=0.
	clock=0.
	note=""

func populate_world():
	# Separate entrance so Lina's older storyline keeps its meeting point.
	g.new_npc("academy_gate",Vector2(-104,-100),"",LANDMARKS.academy_gate)
	if book.progress[1] in [1,2]:
		g.new_npc("emberwing",Vector2(-98,76),"hatchling","Fia am Bach" if book.progress[1]==2 else LANDMARKS.emberwing)
		g.npcs.emberwing.ob.scale=Vector3.ONE*.92

func rites():
	if book.progress[0]>0:g.new_npc("grabhand",Vector2(7,-8),"",LANDMARKS.grabhand)
	if book.wave>0:_summon_wave(book.wave,false)

func _secrets():
	if book.hollow and "schleier" not in g.npcs:g.new_npc("schleier",Vector2(-14,-18),"youth",LANDMARKS.schleier)
	if book.scroll and "stille" not in g.npcs:g.new_npc("stille",Vector2(-21,7),"mother",LANDMARKS.stille)
	if book.progress[1]>=3 and "sternengast" not in g.npcs:
		g.new_npc("sternengast",Vector2(19,12),"hatchling",LANDMARKS.sternengast)
		g.npcs.sternengast.ob.scale=Vector3.ONE*1.25

func populate():
	for key in g.indoor.points:g.new_npc(key,g.indoor.points[key],MODELS.get(key,""),LANDMARKS[key])
	_secrets()
	reset_stats()
	for k in 3:
		var at=g.indoor.SCHOOL_DUMMIES[k]
		g.battle.spawn("goblin",at)
		var u=g.units.back()
		u.maxhp=1000000
		u.hp=u.maxhp
		u.dummy=true
		u.school=k
		u.label=["Übungspuppe I","Übungspuppe II","Übungspuppe III"][k]
		# The static arena mesh carries the target, the body supplies a normal
		# attackable combat record without adding a separate enemy type.
		u.ob.scale=Vector3.ONE*.0001
		u.ob.visible=false
	g.track="rektor"

func _remove_familiar():
	if is_instance_valid(familiar):
		g.actor_pool.erase(familiar)
		familiar.queue_free()
	familiar=null
	familiar_kind=-1
	familiar_time=0.

func cast():
	if g.menu!="" or not g.started:return false
	var index=enabled()
	if index<0:
		g.toast(g.codex.key_name(28)+"   ·   Entdecke die drei Legenden in der Akademie")
		return false
	if cooldown>0.:
		g.toast("%s   ·   %.1f s"%[GIFT[index],cooldown])
		return false
	if not trial() and g.s.mp<24:
		g.toast("Für diese Kunst brauchst du 24 Mana.")
		return false
	if not trial():g.s.mp-=24
	cooldown=3. if trial() else 35.
	_remove_familiar()
	g.battle._label(g.a,GIFT[index],GLYPH[index])
	g.snd("spell")
	g.pulse(g.a,GLYPH[index],4.,.6)
	if index==2:
		g.battle._heal(g.maxhp()*.35)
		g.battle.shield=maxf(7.,g.battle.shield)
		g.battle.mirror=maxf(5.,g.battle.mirror)
		for i in 6:
			var dir=Vector2.UP.rotated(TAU*i/6.)
			g.pulse(g.a+dir*1.18,GLYPH[2],.9,.7)
	else:
		familiar_kind=index
		familiar_time=15. if index==0 else 18.
		familiar_delay=.1
		familiar=g.make_actor("wraith" if index==0 else "drake",g.a,.93 if index==0 else .7)
	return true

func _familiar_tick(dt):
	if not is_instance_valid(familiar):return
	familiar_time-=dt
	familiar_delay-=dt
	var i=familiar_kind
	if familiar_time<=0. or enabled()!=i:
		_remove_familiar()
		return
	var petpos=g.a+g.face.rotated(PI*.57)*(1.96 if i==0 else -2.57)
	var old=g.flat(familiar.position)
	var p=old.move_toward(petpos,dt*11.)
	if p.distance_to(g.a)>13.:p=petpos
	familiar.position=g.v3(p,(.13 if i==0 else 1.13)+.18*sin(clock*2.7))
	var u=g.battle._nearest(g.a,15.)
	var dir=g.face if u==null else p.direction_to(u.p)
	familiar.rotation.y=lerp_angle(familiar.rotation.y,g.angle(dir),1.-exp(-dt*12.))
	familiar.pose(dt,old.distance_squared_to(p)>.003,clampf((familiar_delay-1.11)*4.,0.,1.))
	if familiar_delay>0 or u==null:return
	familiar_delay=1.5
	g.beam(p,u.p,GLYPH[i])
	var power=22.+g.s.lv*3.1
	if i==0:
		u.rooted=maxf(u.rooted,.88)
		g.battle._magic(u,[5,13,0,1],power*1.21)
		g.battle._heal(4.+g.s.lv*.55)
	else:g.battle._zone(u.p,4.,[4,1,0,1],power)

func reset_stats():
	elapsed=0.
	total=0
	hits=0
	biggest=0
	silent=0.
	targets=[0,0,0]
	timer=0.
	challenge=false
	frozen=false
func rate():
	return int(total/maxf(1.,elapsed))

func damage(u,n):
	if not u.get("dummy",false):return false
	if not trial():return true
	if not frozen:
		total+=n
		hits+=1
		biggest=maxi(biggest,n)
		targets[u.school]+=n
		silent=0.
		if challenge and timer<=0.:timer=15.
	g.battle._label(u.home,str(n),g.GOLD if n>100 else Color.WHITE)
	g.pulse(u.home,GLYPH[u.school],.43,.2,1.26)
	u.p=u.home
	return true

func kill(u):
	if u.get("rising",false):
		book.graves+=1
		if g.atlas.enemies_left()==0:book.wave=0
func tick(dt):
	cooldown=maxf(0.,cooldown-dt)
	clock+=dt
	_familiar_tick(dt)
	if not trial():return
	# A drill never takes the last point of life. Pressure is opt-in and
	# stops when stepping outside the ring or pausing the game.
	if pressure:
		pressure_time-=dt
		if pressure_time<=0. and g.a.distance_to(Vector2(0,-13))<=8.:
			pressure_time=2.1
			var before=g.s.hp
			g.s.hp=maxf(1.,g.s.hp-ceilf(g.maxhp()*.14))
			if before>1.:
				g.battle._label(g.a,"−"+str(int(before-g.s.hp)),g.RED)
				g.pulse(g.a,g.RED,.85,.29)
				g.codex.event(3)
	for u in g.units:
		if not u.get("dummy",false):continue
		u.ob.visible=false
		u.p=u.home
		u.anger=false
		u.hp=roundi(u.maxhp*[1.,.50,.24][pose])
	if hits>0 and not frozen:
		if challenge and timer>0.:
			timer=maxf(0.,timer-dt)
			elapsed=15.-timer
			if timer<=0.:
				challenge=false
				frozen=true
				book.exam=total
				book.exam_best=maxi(book.exam_best,total)
				g.snd("level")
				g.save_game()
				g.toast("15 s   ·   %d Schaden   ·   %s für den Bericht"%[total,g.codex.key_name(28)])
		elif silent<4.:
			silent+=dt
			elapsed+=dt

func overlay(h):
	var line="Akademie   ·   Freies Üben   ·   "+g.codex.key_name(28)+" für Lehrkräfte und Arena"
	if frozen:line="Ergebnis   ·   %d Schaden in 15 s   ·   %s öffnet den Bericht"%[total,g.codex.key_name(28)]
	elif challenge and timer<=0.:line="15-Sekunden-Lauf   ·   Der erste Treffer startet die Uhr."
	elif hits>0:
		line=("Noch %.1f s"%timer if challenge else "Arena")+"     ·     %d Treffer     ·     %d Schaden     ·     %d / s     ·     %s"%[hits,total,rate(),g.codex.key_name(28)]
	if pressure:line+="   ·   Druck"
	var x=h.cx-289
	var y=143
	var hover=h.keyrect(x,y,578,37,"academy")
	h.box(x,y,578,37,h.tint if hover else h.dark,h.edge,9)
	h.text(h.cx,y+9,line,15,h.gold if challenge else h.cyan,h.bold,true,550)

# Walking a route never skips a meeting with Lina at the original door.
var intent=""
func _near(key):
	return key in g.npcs and g.a.distance_to(g.npcs[key].p)<3.15 and g.available(key)
func _go(key):
	if key=="":return
	g.route.clear()
	intent=""
	if key in g.npcs:
		if _near(key) and key not in ["leave","brannok","dungeon"]:
			g.show_screen("")
			g.near=key
			g.interact()
			return
		g.walk_to(key)
		return
	if key=="grabhand":
		g.walk_to("dungeon")
		g.toast("Sternentief   ·   Erste Etage wählen, dann mit "+g.codex.key_name(28)+" zum Grab")
	elif key in ["tavia","asgard","ravna","brannok","emberwing","academy_gate","dungeon"]:
		g.walk_to(key)
	else:
		intent=key
		if _near("academy_gate"):_enter()
		else:g.walk_to("academy_gate")

func _enter():
	var after=intent
	intent=""
	g.enter("aula")
	if after!="" and after in g.npcs:g.walk_to(after)
	else:g.toast("Abenteurerakademie   ·   "+g.codex.key_name(28)+" öffnet den Wegweiser")

func _say(who,words,choices=[],label="Sternenschule"):
	g.story.dialog(who,words,choices,label)
func _reveal(key):
	if not _near(key):return
	var hidden=key=="nachtschrift"
	if hidden:
		book.hollow=true
		teacher=6
	else:
		book.scroll=true
		teacher=7
	_secrets()
	g.save_game()
	g.snd("level")
	g.pulse(g.npcs[key].p,GLYPH[0] if hidden else g.ICE,2.4)
	if hidden:
		_say("Das hohle Buch","Im Einband fehlen hundert Seiten. Du findest eine kleine Bronzeglocke. Beim ersten Schlag erscheint hinter dir ein Junge mit grauem Haar. „Nerin. Wollen wir einen Namen suchen?“",[["Die Spur aufnehmen","acad:arc:0"],["Zu Nerin","acad:to:schleier"],["Später","close"]],"Ein Lehrer ohne Eintrag")
	else:
		_say("Das versiegelte Pult","Eine Hand kommt aus der leeren Schublade und reicht dir einen Stift. „Gute Beobachtung. Zweite Reihe, ganz links.“ Edda zieht sich die Kapuze aus dem Gesicht.",[["Edda suchen","acad:to:stille"],["Umsehen","close"]],"Die Lehrerin hinter der Wand")

func _mentor(k):
	var index=MENTORS.find(k)
	if index<0 or not _near(k):return
	teacher=index
	last_speaker=k
	var speech=[
	 "„Ein Schwert ist eine Brücke. Dein Gegner steht meist dort, wo die Spitze ankommt. Soll ich dir zeigen, wie du die Länge dieser Brücke bestimmst?“",
	 "„Wenn du Ruf und Rückruf verwechselst, hast du am Ende zwölf Wölfe unter dem Tisch. Die kommen schon beim Geräusch der Frühstücksglocke.“",
	 "„Früher dachte ich, man könne jedes Tier zähmen. Heute lege ich den Handschuh hin und warte, ob mich eines auswählt.“",
	 "„Die Kataloge stehen links. Die gefährlichen Dinge stehen bei den Kochbüchern. Im Regal dahinter ist ein Band, der keinem von uns gehört.“",
	 "„Die Bleiglasfenster hier oben zahlen wir vom Verkauf missglückter Tränke. Sie sind wunderbare Tinte. Du musst bei uns für den Unterricht nichts bezahlen.“",
	 "„Gegen Holz kämpfen heißt, gegen die eigene Uhr zu kämpfen. Willst du fünfzehn Sekunden lang sehen, was deine Waffen wirklich können?“",
	 "„Einer der Toten hat mir meinen Schatten zurückgegeben. Seitdem führe ich sein Namensbuch. Wenn du eine weiße Seite findest, ruf mich.“",
	 "„Nimm das blaue Fläschchen. Nein, das andere Blau. Setz dich besser hin. Wir fangen mit den Farben an.“"]
	var acts=[]
	if k=="rektor":acts.append(["Weg der Rosen","acad:arc:2"])
	if k=="falknerin":acts.append(["Das Drachenkind","acad:arc:1"])
	if k=="protokoll":
		if book.progress[2]==2:acts.append(["Tavias Prüfung","acad:arc:2"])
		acts.append(["Übungsring","acad:page:1"])
	if k=="schleier":acts.append(["Die dritte Glocke","acad:arc:0"])
	acts.append(["Unterricht","acad:learn:"+str(index)])
	if acts.size()<3:acts.append(["Wegweiser","acad:page:0"])
	acts.append(["Gehen","close"])
	_say(LANDMARKS[k],speech[index],acts,AREAS[index])

func _lesson_table(index):
	if index not in range(8) or not _near(MENTORS[index]):return
	last_speaker=MENTORS[index]
	var list=[]
	for c in SUBJECTS[index]:
		list.append([D.BOOK[c][0]+("   ·   gelernt" if c in book.taught else ""),"acad:lesson:"+str(c)])
	list.append(["Später","close"])
	_say(LANDMARKS[last_speaker],"„Jedes Fach bringt dir eine Technik für dein eigenes Zauberbuch. Dein Klassenrang spielt dabei keine Rolle. Was möchtest du heute üben?“",list,"Kostenlose Unterrichtsstunde")
func _lecture(c):
	var index=MENTORS.find(last_speaker)
	if index<0 or c not in SUBJECTS[index] or not _near(last_speaker):return
	if c in book.taught:
		var earned=" Deine Kunst   ·   "+g.codex.name_of(book.records[c]) if c in book.records else ""
		_say(LANDMARKS[last_speaker],lecture(c,index)[4]+earned,[["Weitere Fächer","acad:learn:"+str(index)],["Danke","close"]],"Notizen   /   "+D.BOOK[c][0])
		return
	lesson=c
	var t=lecture(c,index)
	_say(LANDMARKS[last_speaker],t[0],[[t[1],"acad:answer:0"],[t[2],"acad:answer:1"],["Später","close"]],"Unterricht   /   "+D.BOOK[c][0])
func _answer(n):
	var index=MENTORS.find(last_speaker)
	if index<0 or lesson not in SUBJECTS[index] or not _near(last_speaker):return
	var c=lesson
	lesson=-1
	var t=lecture(c,index)
	if n!=t[3]:
		_say(LANDMARKS[last_speaker],t[4],[["Noch einmal","acad:lesson:"+str(c)],["Später","close"]],"Ein kleiner Hinweis")
		return
	if c in book.taught:return
	passed=c
	branch=0
	for j in 7:
		if not g.codex.in_book(_prize(j)):
			branch=j
			break
	page=3
	g.show_screen("academy")

func _prize(j):
	return passed*105+j*15+1

func _graduate():
	var c=passed
	var index=MENTORS.find(last_speaker)
	if index<0 or c not in SUBJECTS[index] or c in book.taught or not _near(last_speaker):return
	var id=_prize(branch)
	var reward="Alle Einstiegslektionen dieses Fachs kennst du schon."
	if g.codex.grant(id):
		book.records[c]=id
		reward="Dauerhaft gelernt   ·   "+g.codex.name_of(id)+" ("+D.BOOK[c][5][branch][0]+"). Lege die Kunst im Grimoire auf deine Leiste."
	else:
		for j in 7:
			if not g.codex.in_book(_prize(j)):return
	book.taught.append(c)
	passed=-1
	page=0
	g.snd("level")
	g.save_game()
	_say(LANDMARKS[last_speaker],reward,[["Zum Grimoire","acad:codex"],["Weitere Fächer","acad:learn:"+str(index)],["Danke","close"]],"Stunde beendet   /   "+D.BOOK[c][0])

func interact(k):
	if k=="academy_gate":
		_enter()
		return true
	if trial():
		if k in MENTORS:_mentor(k)
		elif k=="lehrbuch":
			_say("Atlas der Künste","Auf den Übungsblättern darfst du in der Akademie alle Künste erproben. Beim Hinausgehen bekommst du deine frühere Belegung zurück. In Unterrichtsstunden gelernte Künste behältst du.",[["Zauberbuch","acad:codex"],["Lehrkräfte","acad:page:0"],["Schließen","close"]],"Bibliothek   /   Westflügel")
		elif k=="nachtschrift":
			if not book.hollow:_reveal(k)
			elif book.progress[0]==0:_arc(0)
			else:_path(0)
		elif k=="lehrpult":
			if not book.scroll:_reveal(k)
			else:_go("stille")
		elif k=="sternengast":
			if unlocked(1):_path(1)
			else:_arc(1)
		else:return false
		return true
	if k=="emberwing":
		_arc(1)
		return true
	if k=="grabhand":
		if book.progress[0]==4 or unlocked(0) or (book.progress[0]==3 and book.graves<8 and not waiting(0)):_challenge_grave()
		else:_arc(0)
		return true
	if k in ["tavia","ravna","asgard"] and g.s.rose==1 and not unlocked(2) and TRACK[2][book.progress[2]]==k:
		_say(LANDMARKS[k],"„Ich habe deinen Brief dabei. Geht es um die Wache oder um etwas anderes?“",[["Die Wache","acad:arc:2"],["Etwas anderes","acad:talk:"+k],["Später","close"]],"Haus der Schwarzen Rosen")
		return true
	return false

func pending(i):
	return g.clockwork.seconds_left("academy"+str(i))>0
func waiting(i):
	var step=book.progress[i]
	if step>=5:return false
	return YEARS[i][step]>0 and (g.s.day<book.days[i] or pending(i))
func _path(id):
	page=2
	legend=id
	note=""
	g.show_screen("academy")
func _mail_text(i,page_id):
	var mail=[LETTERS,MIDDLES,EPILOGUES][page_id][i]
	var choice=book.decisions[i]
	var extra=""
	if page_id==2 and choice in [1,2]:extra=" "+POSTSCRIPT[i][choice-1]
	return [mail[0],mail[1]+extra]

func _read(i,j):
	if i not in range(3) or j not in range(_years(i)):return
	var mail=_mail_text(i,j)
	var buttons=[]
	if j>0:buttons.append(["Voriger Brief","acad:read:%d:%d"%[i,j-1]])
	if j+1<_years(i):buttons.append(["Nächster Brief","acad:read:%d:%d"%[i,j+1]])
	buttons.append(["Zurück zur Legende","acad:path:"+str(i)])
	_say(mail[0],mail[1],buttons,LORE[i]+"   /   Brief aus Jahr "+str(j+2))

func _letter(i):
	if i not in range(3) or not waiting(i):return
	if pending(i):
		_say("Brief unterwegs",g.clockwork.chapter_hint("academy"+str(i))+" In der Zwischenzeit kannst du andere Aufgaben übernehmen.",[["Weiterziehen","close"]],LORE[i])
		return
	var step=book.progress[i]
	var mail=_mail_text(i,step-2)
	_say(mail[0],mail[1],[["Brief annehmen","acad:year:"+str(i)],["Später","close"]],LORE[i]+"   /   Erzählzeit   /   Die Weltzeit bleibt unverändert")

func _conditions(i):
	match i:
		0:return g.classes.training(5).level>=40 and g.classes.training(7).level>=30 and g.s.wraith+g.s.skeleton>=1000
		1:return g.classes.training(4).level>=50 and g.classes.training(14).level>=40
		2:return g.s.rose==1 and book.private
	return false
func _needs(i):
	match i:
		0:return ["Nekromant    %d / 40"%g.classes.training(5).level,"Schurke    %d / 30"%g.classes.training(7).level,"Untote besiegt    %d / 1.000"%(g.s.wraith+g.s.skeleton)]
		1:return ["Drachenritter    %d / 50"%g.classes.training(4).level,"Tierbändiger    %d / 40"%g.classes.training(14).level,"Fia gerettet    "+("Ja" if book.progress[1]>=2 else "Ausstehend")]
		2:return ["Freundschaft    "+("Ja" if g.s.rose==1 else "Ausstehend"),"Bei Tavia gelernt    "+("Ja" if book.private else "Ausstehend"),"Arena    %d / 600 Schaden"%book.exam_best]
	return []

func _challenge_grave():
	if not _near("grabhand") or g.room!="d1":return
	if g.atlas.enemies_left()>0:
		_say("Die Glocke schweigt","Im Saal sind noch Gegner. Die Glocke antwortet erst, wenn alle zur Ruhe gekommen sind.",[["Weiter","close"]],LORE[0])
		return
	var acts=[["8 Untote rufen","acad:wave:8"],["16 Untote rufen","acad:wave:16"],["Zurück","close"]]
	_say("Die Wächter","„Ein Name für jedes Glied der Kette.“ Lass die Glocke erklingen, um echte Untote zu rufen. Die Stufen bleiben versperrt, bis der letzte fällt. Gefallene zählen für deinen Schattenpfad.",acts,LORE[0])
func _wave(n):
	if n not in [8,16] or g.room!="d1" or not _near("grabhand") or g.atlas.enemies_left()!=0 or book.progress[0]<3 or waiting(0):return
	for u in g.units.duplicate():
		if u.get("rising",false):
			g.actor_pool.erase(u.ob)
			u.ob.queue_free()
			g.units.erase(u)
	for code in g.s.defeated.duplicate():
		if code.begins_with("namerite."):g.s.defeated.erase(code)
	g.show_screen("")
	g.battle._label(g.a,"Die dritte Glocke",GLYPH[0])
	book.wave=n
	_summon_wave(n,true)
	g.snd("spell")
	g.save_game()

func _summon_wave(n,awaken):
	var center=g.npcs.grabhand.p
	for k in n:
		var code="namerite."+str(k)
		if code in g.s.defeated:continue
		var angle=k*TAU/n
		var point=g.freepoint(center+Vector2.UP.rotated(angle)*(4.57 if k%2 else 6.02))
		if awaken:g.pulse(point,GLYPH[0],1.51,.66)
		g.battle.spawn("skeleton" if k%3 else "wraith",point,code)
		var u=g.units.back()
		u.rising=true
		u.anger=awaken

func _arc(i):
	if i not in range(3):return
	if unlocked(i):
		_path(i)
		return
	var n=book.progress[i]
	var station=TRACK[i][n]
	if waiting(i):
		_letter(i)
		return
	if i==2 and g.s.rose!=1:
		_say("Noch kein Bürge","Die Rosen nehmen ihre Freunde auf. Hilf erst Tavia im Rosenhof und sprich mit Asgard. Bei einer Fehde vermittelt Ravna.",[["Zum Südtor","acad:to:"+("ravna" if g.s.rose<0 else "brannok")],["Zurück","close"]],LORE[2])
		return
	if not _near(station):
		_go(station)
		return
	if i==0 and n==0 and not book.hollow:
		_reveal("nachtschrift")
		return
	if i==0 and n==1 and ("d1" not in g.s.events or g.atlas.enemies_left()!=0):
		_say("Tief unter der Stadt","Das Grab antwortet erst, wenn alle Wächter besiegt sind und das Sternensiegel auf dieser Etage leuchtet.",[["Zum Siegel","walk:seal"],["Später","close"]],LORE[0])
		return
	if i==0 and n==3:
		if g.atlas.enemies_left()!=0 or book.graves<8:
			_challenge_grave()
			return
	if i==2 and n==2 and book.exam_best<600:
		_say("Keil","„Sechshundert Schaden in fünfzehn Sekunden. Tavia will sehen, was du kannst. Wähle im Übungsring einen Messlauf. Der erste Treffer startet die Uhr.“",[["Zur Arena","acad:page:1"],["Noch nicht","close"]],LORE[2])
		return
	if n==4 and not _conditions(i):
		var next=[["Voraussetzungen","acad:path:"+str(i)],["Später","close"]]
		if i==0:next.push_front(["Erneut zum Grab","acad:to:grabhand"])
		_say("Die letzte Prüfung","Die Geschichte ist fast zu Ende. Deine Erfahrung in dieser Welt zählt mit. In der Übersicht siehst du, was noch fehlt.",next,LORE[i])
		return
	chapter=i
	chapter_step=n
	var line=""
	var answer=""
	var alt=""
	match i:
		0:
			line=[
			 "„Es gab drei Glocken über dem Nordtor. Zwei schmolzen im Feuer. Die dritte liegt unter einem namenlosen Grab, gleich auf der ersten Etage des Sternentiefs. Hol mir eine Scherbe.“",
			 "Unter der Linde aus weißem Stein tastest du eine Inschrift ab. Der letzte Buchstabe passt genau unter deinen Daumennagel. Du wickelst die Scherbe in das Tuch aus dem Buch.",
			 "„Du hast seinen Namen gefunden. Oren. Ich bin sein Schatten, und vor drei Wintern war ich sein Sohn.“ Nerin streicht den Staub von der Scherbe. „Nimmst du mich mit?“",
			 "Die Glocke schlägt zum dritten Mal. Wo vorher nur Gräber waren, stehen acht müde Gestalten. Die älteste legt dir den Schlüssel zu einem Haus in die Hand, das längst verfallen ist.",
			 "„Bei deiner nächsten Reise gehe ich neben dir.“ Nerin reicht dir eine Krone aus getrocknetem Lorbeer. „Darf ich deinen Namen unter den letzten schreiben?“"][n]
			answer=["Die Scherbe suchen","Die Scherbe bergen","Als meinen Gefährten","Die Namen verlesen","Die Krone annehmen"][n]
			if n==2:alt="Als meinen Wegweiser"
		1:
			line=[
			 "„Ein junges Tier steckt am Mühlbach in einer Drahtschlinge. Wenn ich näherkomme, schlägt es mit dem Flügel. Du riechst noch nicht nach uns. Versuch du es doch.“ Mara gibt dir einen Verband.",
			 "Das Flügelgelenk ist wund. Als du eine Hand neben das Tier ins Gras legst, schiebt es den Kopf darunter. Du löst den Draht und legst den Verband an. Ein Funke landet auf deinem Ärmel.",
			 "Der kleine Drache wartet, bis du dich setzt. Dann legt er eine Schuppe auf dein Knie. Mara winkt von der Brücke. „Frag sie, ob sie den Weg zur Schule mit uns fliegt!“",
			 "Dreimal ist Fia auf dem Lehrerpult gelandet. Beim vierten Mal schließt sie die Flügel zu früh. Du fängst sie gerade noch. Mara hält dir lachend das zerbrochene Tintenfass hin.",
			 "„Das Fenster steht offen“, sagst du. Fia sieht nach draußen. Dann dreht sie sich um und legt den Kopf in deine Hand. Im Leder deines Handschuhs zeichnet sich ein zweiter kleiner Brandfleck ab."][n]
			answer=["Den Verband nehmen","Das Tier befreien","Den Heimweg zeigen","Noch einmal versuchen","Den Pakt anbieten"][n]
			if n==2:alt="Sie vorausfliegen lassen"
		2:
			line=[
			 "„Im Bewerbungsbuch der Schwarzen Rosen ist eine Zeile frei. Ich schreibe hier nur deinen Namen hin. Das letzte Wort hast immer noch du.“ Sorel dreht die Feder zwischen den Fingern.",
			 "Tavia rollt neben dir bis zur Zielscheibe. „Schau, wohin dein Gegner will. Die Klinge ist viel zu spät dran, wenn du erst loslegst, sobald er da ist.“ Sie zeigt dir den Griff dreimal.",
			 "Keil nimmt dein Blatt vom Brett. „%d Schaden. Wenn du später mal jemanden ausbildest, erinnerst du dich hoffentlich daran, wie lang sich diese Sekunden angefühlt haben.“"%book.exam_best,
			 "„Ablösung!“ Ravna reicht dir den Schlüssel und eine inzwischen kalte Tasse Tee. Ein kleiner Händler wartet im Regen. Seinen Passierschein hat das Wasser in einen blauen Fleck verwandelt.",
			 "Asgard legt dir den Mantel über den Arm. „Wer ihn trägt, steht für die anderen ein. Auch dann, wenn niemand zuguckt.“ Theo tapst mit nassen Pfoten darüber. Asgard grinst. „Jetzt ist er deiner.“"][n]
			answer=["Namen eintragen","Mit Tavia üben","Den Bericht mitnehmen","Eine Zeugin rufen","Freiwillig beitreten"][n]
			if n==3:alt="Die Gilde anrufen"
	var options=[[answer,"acad:step:0"]]
	if alt!="":options.append([alt,"acad:step:1"])
	options.append(["Heute noch nicht","close"])
	_say(LANDMARKS[station],line,options,LORE[i]+"   /   "+ANTHOLOGY[n])

func _advance(choice):
	var i=chapter
	var n=chapter_step
	chapter=-1
	chapter_step=-1
	if i not in range(3) or n not in range(5) or book.progress[i]!=n or waiting(i):return
	if not _near(TRACK[i][n]) or (i==2 and g.s.rose!=1):return
	if n==4 and not _conditions(i):return
	if n in [2,3] and n==(3 if i==2 else 2):book.decisions[i]=1+choice
	book.progress[i]+=1
	if n==1 and i==2:book.private=true
	g.clockwork.close_chapter("academy"+str(i))
	if n in [1,2,3]:
		book.days[i]=g.s.day+365
		g.clockwork.start_chapter("academy"+str(i))
	if i==0 and n==0:_secrets()
	if i==1 and n==1:g.npcs.emberwing.title="Fia am Bach"
	if i==1 and n==2:
		if g.track=="emberwing":g.track="academy_gate"
		var ob=g.npcs.emberwing.ob
		g.npcs.erase("emberwing")
		g.actor_pool.erase(ob)
		ob.queue_free()
		g.near=""
	g.snd("level")
	var title=ANTHOLOGY[n+1]
	var line="Der nächste Abschnitt ist eingetragen. Mit "+g.codex.key_name(28)+" öffnest du den Wegweiser. Du kannst jede Geschichte unterbrechen."
	var buttons=[["Nächstes Ziel","acad:path:"+str(i)],["Hierbleiben","close"]]
	if n==(3 if i==2 else 2):
		line=[["Nerin nennt dich vor den anderen zum ersten Mal Freund.","Nerin nimmt die Karte. Er zeichnet einen verborgenen Pfad zwischen zwei Gräbern ein."],
		 ["Fia folgt deinem erhobenen Arm bis zu den Dächern der Stadt.","Fia findet die Fenster der Akademie vor dir. Ihre erste Nachricht ist eine angebrannte Feder."],
		 ["Die Wirtin erkennt den Händler. Ravna trägt ihren Namen unter deinen ins Wachbuch ein.","Die Gilde bestätigt den Namen per Kupfertelefon. Ravna gibt dir das letzte Stück Honigbrot."]][i][choice]
	if n==4:
		if i==2 and g.inv.have(g.inv.ritter)==0:g.inv.award(g.inv.ritter)
		title=LEX[i]+"   ·   Freigeschaltet"
		line="Du kannst diese Legende zusätzlich zu deinen beiden Klassen führen. Mit "+g.codex.key_name(30)+" wirkst du „"+GIFT[i]+"“."
		if i==2:line+=" "+g.inv.notice
		buttons=[["Legende aktivieren","acad:equip:"+str(i)],["Später","close"]]
	g.save_game()
	_say(title,line,buttons,LORE[i])

func open():
	if not g.started:return
	note=""
	if trial() and frozen:page=1
	g.show_screen("academy")
func back():
	g.show_screen("")

func _begin_run():
	if not trial():
		_go("protokoll")
		return
	g.show_screen("")
	g.route.clear()
	g.a=Vector2(0,-11)
	g.face=Vector2.UP
	g.hero.position=g.v3(g.a)
	g.yaw=0.
	g.hero.rotation.y=0.
	g.update_cam(.1,true)
	reset_stats()
	challenge=true
	g.toast("Der erste Treffer startet die Uhr.")

func act(id):
	var cmd=id.get_slice(":",1)
	var arg=id.get_slice(":",2)
	var i=int(arg)
	note=""
	match cmd:
		"page":
			page=clampi(i,0,2)
			g.show_screen("academy")
		"codex":g.codex.open()
		"to":_go(arg)
		"teacher":teacher=clampi(i,0,7)
		"learn":_lesson_table(i)
		"lesson":_lecture(i)
		"answer":_answer(i)
		"reward":branch=clampi(i,0,6)
		"graduate":_graduate()
		"arc":_arc(i)
		"talk":
			if arg in ["tavia","ravna","asgard"] and _near(arg):g.story.talk(arg)
		"step":_advance(i)
		"path":_path(i)
		"year":
			if i in range(3) and waiting(i) and not pending(i):
				g.clockwork.close_chapter("academy"+str(i))
				book.days[i]=g.s.day
				g.save_game()
				_path(i)
		"wave":_wave(i)
		"read":_read(i,int(id.get_slice(":",3)))
		"ring":_begin_run()
		"pressure":
			if not trial():return
			pressure=not pressure
			pressure_time=1.5
			if not pressure:g.s.hp=g.maxhp()
		"stance":
			if not trial():return
			pose=(pose+1)%3
			for u in g.units:
				if u.get("dummy",false):u.hp=roundi(u.maxhp*[1.,.50,.24][pose])
		"reset":reset_stats()
		"exit":
			if trial():g.leave()
		"equip":
			if unlocked(i) and (i!=2 or g.s.rose==1):
				book.selected=-1 if book.selected==i else i
				if i==2 and g.inv.have(g.inv.ritter)==0:g.inv.award(g.inv.ritter)
				_remove_familiar()
				g.save_game()
				_path(i)
				note=LEX[i]+" ausgerüstet" if i==book.selected else "Legende abgelegt"

# Immediate-mode panels share the game's scale, text and focus handling.
func draw(h):
	var x=h.cx-596.
	var y=h.cy-330.
	h.box(x,y,1192,660,Color("091a22fc"),h.edge,18,2)
	h.box(x+6,y+6,1180,648,Color.TRANSPARENT,Color(h.edge,.42),14)
	h.text(x+29,y+18,"Abenteurerakademie",31,h.white,h.serif,false,447)
	h.text(x+30,y+62,"Übungsmodus   ·   Alle Künste frei" if trial() else "Aurecanto   /   Die Sternenschule",15,h.green if trial() else h.gold,h.bold)
	for i in 3:
		h.btn(x+465+i*150,y+27,142,46,["Lehrkräfte","Übungsring","Legenden"][i],"acad:page:"+str(i),1 if page==i else 0,17)
	h.btn(x+932,y+27,164,46,"Grimoire   "+g.codex.key_name(13),"acad:codex",3,16)
	h.btn(x+1106,y+27,54,46,"×","back",0,25)
	h.line(x+28,y+98,1136)
	match page:
		0:_faculty(h,x+28,y+115)
		1:_arena(h,x+28,y+115)
		2:_legends(h,x+28,y+115)
		3:_rewards(h,x+28,y+115)

func _rewards(h,x,y):
	var idx=MENTORS.find(last_speaker)
	if idx<0 or passed not in SUBJECTS[idx] or not _near(last_speaker):
		page=0
		return
	var c=g.codex
	var has_unknown=false
	var left=x+544
	for j in 7:
		var id=_prize(j)
		var known=c.in_book(id)
		if not known:has_unknown=true
		var at=y+j*72
		var hot=h.keyrect(x,at,530,65,"acad:reward:"+str(j))
		h.box(x,at,530,65,h.tint if j==branch or hot else h.panel,h.gold if j==branch else Color("304956"),10)
		h.text(x+20,at+8,c.lineage(id),14,h.sub,h.bold,false,392)
		h.text(x+20,at+28,c.name_of(id),19,h.white,h.bold,false,397)
		h.text(x+468,at+22,"Gelernt" if known else "Frei",15,h.green if known else h.gold,h.bold,true)
	var chosen=_prize(branch)
	var row=c.rows[chosen]
	h.box(left,y,592,498,h.panel,h.edge,10)
	h.text(left+25,y+21,"BESTANDEN   /   "+D.BOOK[passed][0].to_upper()+"   /   "+LANDMARKS[last_speaker].to_upper(),14,h.gold,h.bold,false,543)
	h.para(left+25,y+51,lecture(passed,idx)[4],543,17,h.sub,23)
	h.line(left+25,y+134,541)
	h.text(left+25,y+152,"WÄHLE EINE VON SIEBEN KÜNSTEN",14,h.cyan,h.bold)
	h.text(left+25,y+182,c.name_of(chosen),26,h.white,h.serif,false,540)
	h.text(left+25,y+228,"%s    ·    %d Mana    ·    %.1f s"%[c.lineage(chosen),row.mp,row.cd],16,h.gold,h.bold,false,543)
	h.para(left+25,y+271,row.desc,542,17,h.white,23)
	var tip="Die gelernte Kunst bleibt dir auch außerhalb der Akademie erhalten."
	if not has_unknown:tip="Du kennst bereits alle sieben Einstiegskünste dieses Fachs."
	elif c.in_book(chosen):tip="Diese Kunst kennst du schon. Wähle eine der freien Künste."
	h.para(left+25,y+373,tip,541,15,h.sub,20)
	var ok=not c.in_book(chosen) or not has_unknown
	h.btn(left+25,y+430,541,49,"Stunde abschließen" if not has_unknown else "Diese Kunst dauerhaft lernen" if ok else "Bereits gelernt","acad:graduate" if ok else "",1 if ok else 0,17)

func _blocked(i):
	return (i==6 and not book.hollow) or (i==7 and not book.scroll)
func _faculty(h,x,y):
	var colors=[Color("e79569"),Color("c4a4fd"),Color("8bdfb0"),Color("8cd9ff"),Color("ffcc88"),Color("ffc2a3"),Color("d9b7fb"),Color("97e6c1")]
	for i in 8:
		var top=y+i*63
		var m=MENTORS[i]
		var count=0
		for c in SUBJECTS[i]:
			if c in book.taught:count+=1
		var hover=h.keyrect(x,top,315,57,"acad:teacher:"+str(i))
		h.box(x,top,315,57,h.tint if teacher==i or hover else h.panel,h.gold if i==teacher else Color("304956"),9)
		var col=colors[i]
		h.draw_arc(Vector2(x+20,top+28),12,0,TAU,32,col,1.3,true)
		h.text(x+20,top+18,"?" if _blocked(i) else str(i+1),15,col,h.bold,true)
		h.text(x+39,top+6,"Verborgene Lehrkraft" if _blocked(i) else LANDMARKS[m],17,h.white,h.bold,false,206)
		h.text(x+39,top+30,AREAS[i],14,h.sub,h.body,false,241)
		h.text(x+281,top+15,"%d / %d"%[count,SUBJECTS[i].size()] if not _blocked(i) else "?",15,col,h.bold,true)
	var cidx=teacher
	var locked=_blocked(cidx)
	var col=colors[cidx]
	var key=MENTORS[cidx] if not locked else ("nachtschrift" if cidx==6 else "lehrpult")
	var left=x+328
	h.box(left,y,434,498,h.panel,Color(col,.48),12)
	h.text(left+20,y+18,AREAS[cidx].to_upper(),13,col,h.bold,false,395)
	h.text(left+20,y+48,LANDMARKS[key],26,h.white,h.serif,false,398)
	h.line(left+20,y+98,394,Color(col,.36))
	var msg="Sprich vor Ort mit deiner Lehrkraft. Löse eine Frage pro Fach und lerne eine Kunst dauerhaft. Alle Klassen sind willkommen."
	if locked:msg="Im hinteren Regal steht ein Buch ohne Seiten. Im Einband zeichnet sich die Form einer kleinen Glocke ab." if cidx==6 else "Im Hörsaal ist nach Unterrichtsschluss ein leises Klopfen zu hören. Es kommt aus der Schublade des versiegelten Pults."
	h.para(left+20,y+118,msg,393,17,h.sub,24)
	h.text(left+20,y+228,"FÄCHER   /   KOSTENLOS",13,col,h.bold)
	for i in SUBJECTS[cidx].size():
		var c=SUBJECTS[cidx][i]
		var done=c in book.taught
		var at=y+260+i*49
		h.box(left+18,at,398,41,Color("0c1e28"),Color.TRANSPARENT,7)
		h.text(left+33,at+10,D.BOOK[c][0] if not locked else "Unbekannt",16,h.white,h.bold)
		h.text(left+347,at+10,"Gelernt" if done else "Offen" if not locked else "?",15,h.green if done else h.sub,h.body,true)
	var txt="Suchen" if locked else ("Ansprechen" if _near(key) else "Hinlaufen")
	if not trial():txt="Zum Ostportal"
	h.btn(left+18,y+430,398,50,txt,"acad:to:"+key,1,18)
	var right=x+775
	h.box(right,y,361,498,Color("0e222e"),Color("314954"),12)
	h.text(right+18,y+18,"WEGWEISER   /   %d VON 16 FÄCHERN"%book.taught.size(),13,h.gold,h.bold,false,325)
	_plan(h,right+25,y+52,key,colors)
	h.para(right+19,y+378,"Wähle einen Punkt im Plan. Mit "+g.codex.key_name(18)+" sprichst du vor Ort mit den Lehrkräften.",320,15,h.sub,20)
	h.btn(right+19,y+430,323,50,"Akademie verlassen" if trial() else "Zur Akademie","acad:exit" if trial() else "acad:to:academy_gate",3,17)

func _plan(h,x,y,selected,colors):
	h.box(x,y,311,310,Color("10202a"),Color("8b795a"),7)
	for i in 7:
		var r=16+i*10
		h.draw_arc(Vector2(x+155,y+81),r,0,TAU,48,Color("29414a"),1.1,true)
	for side in [-1,1]:
		var px=x+155+55*side
		for d in [[1,53],[97,213],[256,309]]:h.draw_line(Vector2(px,y+d[0]),Vector2(px,y+d[1]),h.edge,2.1,true)
		h.line(px if side>0 else x+1,y+155,99,h.edge)
	h.text(x+155,y+35,"ARENA",12,h.gold,h.bold,true)
	h.text(x+155,y+279,"TOR",12,h.gold,h.bold,true)
	h.gem(x+155,y+307,8,h.gold)
	var pts=[Vector2(49,199),Vector2(260,78),Vector2(260,199),Vector2(51,99),Vector2(143,220),Vector2(187,97),Vector2(82,45),Vector2(50,265)]
	for i in 8:
		var p=pts[i]+Vector2(x,y)
		var hi=h.keyrect(p.x-21,p.y-21,42,42,"acad:teacher:"+str(i))
		h.draw_circle(p,17,h.tint if hi else h.ink,true,-1,true)
		h.draw_arc(p,16,0,TAU,44,colors[i],2.,true)
		if i==teacher:h.draw_arc(p,21,0,TAU,44,h.gold,1.3,true)
		h.text(p.x,p.y-10,"?" if _blocked(i) else str(i+1),15,colors[i],h.bold,true)
	if trial():
		var p=Vector2(x+155,y+155)+g.a*(310./48.)
		h.gem(p.x,p.y,8,h.white)
		h.gem(p.x,p.y,4,h.green)

func _arena(h,x,y):
	var left=x
	h.box(left,y,695,498,h.panel,Color("334f5c"),12)
	h.text(left+23,y+19,"TRAINING   /   3 ZIELE",13,h.gold,h.bold)
	h.text(left+23,y+45,"Deine Treffer",29,h.white,h.serif)
	var state="Messlauf beendet" if frozen else "Freies Üben" if not challenge else ("Start beim ersten Treffer" if timer<=0. else "%.1f s verbleiben"%timer)
	h.text(left+530,y+55,state,17,h.cyan,h.bold,true,268)
	for i in 3:
		var xx=left+22+i*219
		h.box(xx,y+101,208,93,h.ink,Color("355565"),10)
		h.text(xx+104,y+115,["Gesamtschaden","Schaden / s","Bester Treffer"][i],15,h.sub,h.bold,true)
		h.text(xx+104,y+142,[total,rate(),biggest][i],28,[h.gold,h.cyan,h.white][i],h.bold,true,189)
	h.text(left+24,y+216,"Treffer   ·   %d"%hits,15,h.white,h.bold)
	h.text(left+444,y+216,"Dauer    %.1f s"%elapsed,15,h.sub,h.bold,false,199)
	for i in 3:
		var at=y+260+i*42
		h.text(left+24,at,["Links","Mitte","Rechts"][i],16,h.sub,h.bold)
		h.bar(left+116,at+5,394,10,float(targets[i])/maxi(1,total),GLYPH[i])
		h.text(left+591,at-2,targets[i],18,GLYPH[i],h.bold,true,126)
	h.line(left+24,y+390,648)
	h.text(left+24,y+406,"15-Sekunden-Lauf",17,h.gold,h.bold)
	h.text(left+24,y+440,"Letzter Lauf   ·   %d"%book.exam,17,h.white,h.body)
	h.text(left+353,y+440,"Rekord   ·   %d"%book.exam_best,17,h.green,h.bold)
	var rx=x+709
	h.box(rx,y,427,498,Color("102530"),h.edge,12)
	h.text(rx+21,y+19,"Keils Übungsring",26,h.white,h.serif)
	h.para(rx+21,y+67,"Im Grimoire sind alle Künste frei. Du übst ohne Manakosten für die neuen Künste, ohne Beute und ohne Fortschritt. Die Testleiste gilt nur hier.",382,16,h.sub,22)
	h.para(rx+21,y+181,"Prüfdruck reduziert deine LP im Ring bis auf 1. Damit kannst du Reaktionen auf Treffer und niedrige LP testen.",384,15,h.sub,20)
	h.btn(rx+19,y+264,389,43,"Ziel-Leben   ·   "+["100 %","50 %","24 %"][pose],"acad:stance" if trial() else "",0,17)
	h.btn(rx+19,y+315,389,43,"Prüfdruck   ·   "+("an" if pressure else "aus"),"acad:pressure" if trial() else "",2 if pressure else 0,17)
	h.btn(rx+19,y+366,389,43,"Weiter frei üben" if frozen else "Messung zurücksetzen","acad:reset" if trial() else "",3,17)
	h.btn(rx+19,y+426,389,53,"15-Sekunden-Lauf starten" if trial() else "Zur Akademie","acad:ring",1,18)

func _seal(h,p,i):
	var tone=GLYPH[i]
	h.draw_circle(p,23,h.ink,true,-1,true)
	h.draw_arc(p,22,0,TAU,54,tone,1.3,true)
	match i:
		0:
			h.draw_circle(p,13,tone,true,-1,true)
			h.draw_circle(p+Vector2(5,-4),11,h.ink,true,-1,true)
			h.gem(p.x+6,p.y-5,4,h.white)
		1:
			for side in [-1,1]:
				var pts=PackedVector2Array([p+Vector2(side*2,7),p+Vector2(side*14,-10),p+Vector2(side*11,2),p+Vector2(side*6,1),p+Vector2(side*6,9),p+Vector2(side*2,7)])
				h.draw_polyline(pts,tone,1.65,true)
			h.gem(p.x,p.y-5,5,tone)
		2:
			for j in 6:h.draw_arc(p+Vector2(0,7).rotated(j*TAU/6),6.5,0,TAU,20,tone,1.25,true)
			h.gem(p.x,p.y,5,h.white)
func _legends(h,x,y):
	var i=legend
	var n=book.progress[i]
	var col=GLYPH[i]
	var ready=unlocked(i)
	var can_use=ready and (i!=2 or g.s.rose==1)
	for a in 3:
		var top=y+a*110
		var hi=h.keyrect(x,top,308,100,"acad:path:"+str(a))
		h.box(x,top,308,100,h.tint if a==i or hi else h.panel,h.gold if i==a else Color("375261"),10)
		_seal(h,Vector2(x+40,top+42),a)
		h.text(x+76,top+12,LEX[a],21,h.white,h.serif,false,221)
		var status="Aktiv" if enabled()==a else "Freigeschaltet" if unlocked(a) else "Kapitel   %d / 5"%(book.progress[a]+1)
		h.text(x+76,top+47,status,15,GLYPH[a],h.bold)
		for j in 5:h.box(x+19+j*55,top+80,48,5,GLYPH[a] if j<book.progress[a] else h.ink)
	h.text(x+3,y+340,"NUR EINE LEGENDE ZUR ZEIT",13,h.gold,h.bold)
	h.para(x+3,y+368,"Ein Brief kann ein ganzes Jahr erzählen. Die Uhr im Tal läuft unabhängig davon weiter.",299,15,h.sub,20)
	var count=_years(i)
	h.btn(x,y+445,308,46,"Briefe nachlesen   ·   %d / 3"%count,"acad:read:%d:0"%i if count>0 else "",3,16)
	var xx=x+321
	h.box(xx,y,442,498,h.panel,Color(col,.51),12)
	h.text(xx+20,y+17,"JAHR %d   /   "%(1+count)+ANTHOLOGY[n].to_upper(),13,col,h.bold,false,400)
	h.text(xx+20,y+47,LORE[i],26,h.white,h.serif,false,398)
	var goal=AIMS[i][n] if not ready else "Alle fünf Kapitel abgeschlossen. Du kannst diese Legende unabhängig von deinen Klassen aktivieren."
	if waiting(i):
		goal="Ein Brief ist unterwegs. "+g.clockwork.chapter_hint("academy"+str(i)) if pending(i) else "Der Brief ist da. Das nächste Erzähljahr beginnt mit deiner Antwort."
	if i==2 and g.s.rose!=1 and not waiting(i):goal="Die Freundschaft mit den Schwarzen Rosen ist erforderlich. Wende dich an die Wache am Südtor."
	if i==0 and n==3 and not waiting(i):goal="Am namenlosen Grab besiegte Untote    %d / 8. Kehre auf Etage 1 an das Grab zurück."%book.graves
	h.para(xx+20,y+96,goal,401,17,h.white,23)
	h.line(xx+20,y+216,402)
	h.text(xx+20,y+237,"VORAUSSETZUNGEN FÜR DEN ABSCHLUSS",13,h.gold,h.bold,false,402)
	var reqs=_needs(i)
	for k in 3:
		h.gem(xx+28,y+284+k*34,5,col)
		h.text(xx+47,y+273+k*34,reqs[k],17,h.sub,h.bold,false,375)
	var action="acad:arc:"+str(i)
	var label="Nächstes Ziel"
	if ready:
		action="acad:equip:"+str(i) if can_use else "acad:to:brannok"
		label=("Legende ablegen" if enabled()==i else "Legende aktivieren") if can_use else "Zum Südtor"
	elif waiting(i) and pending(i):
		label="Zurück ins Tal"
		action="close"
	elif waiting(i):label="Brief öffnen"
	elif i==2 and g.s.rose!=1:label="Zum Südtor"
	elif _near(TRACK[i][n]):label="Geschichte fortsetzen"
	h.btn(xx+18,y+427,406,51,label,action,1,17)
	var rx=x+777
	h.box(rx,y,359,498,Color("0e222e"),Color("314954"),12)
	_seal(h,Vector2(rx+46,y+48),i)
	h.text(rx+84,y+17,"LEGENDENKUNST",13,col,h.bold)
	h.text(rx+84,y+40,GIFT[i],21,h.white,h.serif,false,260)
	h.line(rx+21,y+95,315)
	h.text(rx+21,y+116,"Passiv",15,h.gold,h.bold)
	h.para(rx+21,y+144,PASSIVE[i],314,16,h.sub,22)
	h.text(rx+21,y+228,g.codex.key_name(30)+("    ·    Kostenlos    ·    3 s" if trial() else "    ·    24 Mana    ·    35 s"),15,h.cyan,h.bold,false,310)
	h.para(rx+21,y+260,MAGICS[i],311,16,h.sub,23)
	var recap=note if note!="" else ("Bereit" if cooldown<=0 else "%.1f s"%cooldown) if enabled()==i else "Freischaltbar" if not ready else "Abgelegt"
	h.text(rx+24,y+422,recap,17,col,h.bold,false,314)
	h.text(rx+24,y+455,"Unabhängig vom Gildenrang",15,h.sub,h.body)
