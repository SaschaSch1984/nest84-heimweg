extends RefCounted
## The time on Lina's atlas sheet runs independently of the book's present.
var g
const STEPS=[
	["Ein roter Faden","Rette Lina am Goblinlager südöstlich von Aurecanto. Besiege die drei Goblins und sprich mit ihr.","lina"],
	["Der erste Knoten","Unter dem alten Baum hat Lina etwas für Theo. Triff sie dort und verabschiede dich.","lina"],
	["Ein Brief aus der Zukunft","Lina übt sechs Jahre am alten Baum. Ihr Brief setzt nur diese Geschichte fort.","tree"],
	["Die erste Schülerin","Lina hat auf dich gewartet. Besuche sie unter dem alten Baum und wähle, was du sie lehrst.","lina"],
	["Stille auf dem Wasser","Gehe zum Steg am See. Wirke dort mit Q die Frost- oder Feuermagie, die du mit Lina gewählt hast.","pier"],
	["Vier nasse Pfoten","Sprich am See mit Lina über ihre erste eigene Zauberformel.","lina"],
	["Die Einladung","Sieben Jahre vergehen auf dem Blatt. Lina hat Neuigkeiten aus der Schule.","academy"],
	["Die erste Klasse","Triff Lina an ihrer Schule und entscheide, wem sie ihre Türen öffnet.","lina"],
	["Ein Platz am Fenster","Mache dich auf den Weg zur Windmühle. Dort liegt Linas erstes Klassenbuch.","mill"],
	["Der erste Schultag","Bring das Klassenbuch zur Akademie. Wer wird die erste Zeile schreiben?","lina"],
	["Die letzte Einladung","Sieben Jahre später klopft es mitten in der Nacht an die Scheibe. Öffne den letzten Brief.","academy"],
	["Was wir zurücklassen","Die Leiterin der Akademie braucht deine Hilfe. Sprich mit ihr vor der Schule.","lina"],
	["Ein Riss am Himmel","An der alten Sternwarte ist ein Tor aufgebrochen. Vertreibe drei Schatten und sprich mit Lina.","lina"],
	["Zwei Enden eines Fadens","Geh mit Theo zum alten Baum. Dort begegnen dir die Folgen deiner Entscheidungen.","lina"],
	["Ein Zuhause","Linas Geschichte ist abgeschlossen. Sie freut sich, wenn ihr sie wieder unter dem Baum besucht.","lina"]
]
const YEARS=[0,0,0,6,6,6,6,13,13,13,13,20,20,20,20]
const TREE=Vector2(72,83)
const CAMP=Vector2(63,71)
const LAKE=Vector2(76,157)
const SCHOOL=Vector2(-108,-102)
const TOWER=Vector2(152,-118)
func year():return YEARS[g.s.lina]
func goal():return STEPS[g.s.lina][2]
func line():return STEPS[g.s.lina][0]
func waiting():
	return g.s.lina in [2,6,10] and g.clockwork.seconds_left("lina")>0
func instruction():
	var l=g.s.lina
	if waiting():return "Lina schreibt dir. "+g.clockwork.chapter_hint("lina")
	var label=STEPS[l][1]
	if l==4:label="Rüste unter K die Magie „%s“ aus. Am Steg beim See drückst du Q und sprichst danach mit Lina."%["Frost","Feuer"][g.s.lesson]
	if l in [0,12]:label+="   %d / 3"%progress()
	return label
func progress():
	var c=0
	for k in g.s.defeated:
		if k.begins_with("rift" if g.s.lina==12 else "camp"):c+=1
	return c
func locate():
	match g.s.lina:
		0:return CAMP
		4,5,6:return LAKE+Vector2(-2,0)
		7,8,9,10,11:return SCHOOL
		12:return TOWER
	return TREE
func update():
	if g.landscape.has_method("chapter"):g.landscape.chapter(g.s.lina,g.s.ending)
	if g.room!="":return
	var id=["lina1","lina2","lina3","lina4"][[0,6,13,20].find(year())]
	g.new_npc("lina",locate(),id,"Lina  ·  "+str(9+year()))
	if g.s.lina in [0,12]:
		var final=g.s.lina==12
		for i in 3:
			var code=("rift" if final else "camp")+str(i)
			if code in g.s.defeated:continue
			var exists=false
			for u in g.units:
				if u.code==code:exists=true
			if exists:continue
			var p=locate()+[Vector2(0,4),Vector2(-4,1),Vector2(4,0)][i]
			g.battle.spawn("wraith" if final else "goblin",g.freepoint(p),code)
	if g.s.lina==12:
		g.new_npc("rift",TOWER+Vector2(0,-2))
	elif "rift" in g.npcs:
		g.npcs.rift.ob.queue_free()
		g.npcs.erase("rift")
func knots():
	if not is_instance_valid(g.theo):return
	var n=int(g.s.lina>=2)+int(g.s.lina>=6)+int(g.s.lina>=10)+int(g.s.lina>=14)
	var body=g.theo.rig.trunk
	for i in 4:
		var id="Knoten"+str(i)
		if i>=n or body.has_node(id):continue
		var m=MeshInstance3D.new()
		m.name=id
		var knot=SphereMesh.new()
		knot.radius=.027
		knot.height=.055
		knot.radial_segments=7
		knot.rings=4
		knot.material=g.solid(Color("ffbe58") if i!=3 else Color("fff5bf"))
		m.mesh=knot
		m.position=Vector3(-.043+i*.026,.184-i*.003,-.173+i*.038)
		body.add_child(m)
func advance(k,xp=0):
	if k!=g.s.lina+1 or waiting():return
	g.s.lina=k
	if k in [2,6,10]:g.clockwork.start_chapter("lina",YEARS[k+1]-YEARS[k])
	else:g.clockwork.close_chapter("lina")
	knots()
	if xp:g.gain(xp,20+6*k,1)
	g.track=goal()
	g.snd("level")
	g.show_screen("")
	g.near=""
	update()
	g.save_game()
func tell(title,words,choices):
	g.story.dialog(title,words,choices,"Der rote Faden   /   Jahr %d   /   %s"%[1+year(),line()])
func meet():
	var s=g.s
	var name=s.name
	match s.lina:
		0:
			if progress()<3:
				tell("Lina","„Hinter dir!“ Das Mädchen duckt sich unter den Karren. Theo knurrt. Noch %d Goblins halten das Lager besetzt."%(3-progress()),[["Zum Kampf","close"]])
			else:
				tell("Lina","„Du blutest.“ Lina reißt ein Stück von ihrem roten Schal ab. Ihre Hände zittern. „Hattest du denn gar keine Angst?“",[["Doch. Ich hatte Angst.","l:truth"],["Ich dachte nur an dich.","l:courage"]])
		1:
			tell("Der erste Knoten","Lina knotet einen roten Faden um Theos Halstuch. „Falls du mich vergisst, erinnert er dich.“ Auf der Karte wächst ein dünner Ast aus Tinte. Darunter erscheinen sechs Jahresringe.",[["Einen Knoten dazubinden","l:ring"],["Noch bleiben","close"]])
		2,6,10:g.show_screen("chronicle")
		3:
			var line1="„Ich hatte auch Angst. Seit du das gesagt hast, traue ich mich wieder in den Wald.“" if s.heart==1 else "„Du hast damals zuerst an mich gedacht. Heute versuche ich das für andere.“"
			tell("Lina, 15 Jahre",line1+" Sie öffnet das zerlesene Zauberbuch. „Nicht lachen. Ich habe schon drei Teekessel verloren. Würdest du mich unterrichten?“",[["Frost lehren","l:frost"],["Feuer lehren","l:fire"],["Bedenkzeit","close"]])
		4:
			tell("Eine Lektion am Steg","„Zeig es mir, "+name+". Ich will es einmal richtig sehen.“ Rüste unter K die Magie "+["Frost","Feuer"][s.lesson]+" aus und wirke deine Kunst mit Q direkt hier am Steg.",[["Skill-Schmiede","skills"],["Versuchen","close"]])
		5:
			var action="eine Brücke aus Eis. Sie trägt genau einen Dackel" if s.lesson==0 else "eine warme Flamme, die sogar im Regen brennt"
			tell("Vier nasse Pfoten","Lina formt "+action+". Theo springt trotzdem ins Wasser. Als ihr beide ihn trockenrubbelt, sagt sie ganz leise „Das war mein erster Zauber, der jemandem geholfen hat.“",[["Die erste Seite signieren","l:sign"]])
		7:
			tell("Lina, 22 Jahre","Die Fenster der Schule sind blind. Auf dem Pult liegen zwei Bewerbungen. „Für eine Klasse reicht das Geld. %s, welche soll ich zuerst aufnehmen?“"%name,[["Kinder aus dem Tal","l:valley"],["Reisende ohne Gilde","l:roads"],["Später","close"]])
		8:
			tell("Das Klassenbuch","„Der Müller hat alte Segel für den Einband gespendet. Das Buch liegt unten bei der Mühle. Holst du es ab? Ich kriege diese verdammte Tür gleich ganz alleine auf.“",[["Zur Windmühle","walk:mill"],["Hierbleiben","close"]])
		9:
			var pupil="Ein Mädchen mit Mehl an der Schürze" if s.opening==1 else "Ein alter Wanderer mit einem Holzbein"
			tell("Die erste Zeile",pupil+" drückt Theos Pfote ins Tintenfass. Theos Abdruck ziert nun Seite eins. Lina schreibt darunter „Unser erster Gastdozent.“ Die Klasse bricht in Gelächter aus.",[["Die Schulglocke läuten","l:bell"]])
		11:
			var note="Die Kinder bringen bereits die Jüngsten in Sicherheit." if s.opening==1 else "Die Wanderer kennen geheime Wege aus dem Tal."
			tell("Lina, 29 Jahre","„Beim Versuch, zwei Orte zu verbinden, haben wir etwas hereingelassen. "+note+" Aber ich kann das Tor nicht allein halten. Komm zur Sternwarte.“",[["Ich komme mit","l:rift"],["Vorbereiten","close"]])
		12:
			if progress()<3:
				tell("Lina hält das Tor","„Die Schatten! Ich halte sie am Rand fest. Die Mitte gehört dir!“ Noch %d Schatten."%(3-progress()),[["Weiterkämpfen","close"]])
			else:
				tell("Die letzte Lektion","Zwischen den Sternen hängt ein roter Faden. „Zerschneiden, dann ist es sicher“, flüstert Lina. „Oder wir knüpfen ihn zusammen. Dann bleibt es ein Weg. In beide Richtungen.“",[["Den Faden trennen","l:cut"],["Lina vertrauen","l:knot"]])
		13:
			var end="Das Tor ist still. Auf dem Schulhof steht jetzt ein Denkmal für die, die den Weg beschützt haben." if s.ending==1 else "Hinter dem Tor brennen Laternen. Heute kamen die ersten Schüler aus einer anderen Welt."
			tell("Der vierte Knoten",end+" Lina bindet den vierten Knoten. „Du warst meine erste Lehrkraft, "+name+". Aber nur einer von euch war an jedem ersten Schultag da.“ Sie zwinkert Theo zu.",[["Theo den Vortritt lassen","l:end"]])
		14:
			tell("Ein Platz im Schatten","„Die Bank wackelt immer noch.“ Neben ihr liegen zwei Tassen und ein ordentlich gefaltetes rotes Halstuch. „Setz dich doch, "+name+". Erzähl mir, wo ihr inzwischen gewesen seid.“",[["Eine Weile bleiben","l:tea"],["Weiterziehen","close"]])
func use_magic(b):
	if g.s.lina==4 and g.room=="" and g.a.distance_to(LAKE)<8.:
		if b[1]!=g.s.lesson:
			g.toast("Lina wartet auf "+["Frost","Feuer"][g.s.lesson]+". Unter K wechseln.")
			return
		advance(5,45)
		g.toast("Der Funke springt über! Sprich mit Lina am Steg.")
func act(id):
	var s=g.s
	# Stale dialogue IDs must never replay a reward or skip an assignment.
	var expected={"truth":0,"courage":0,"ring":1,"frost":3,"fire":3,"sign":5,
		"roads":7,"valley":7,"bell":9,"rift":11,"cut":12,"knot":12,"end":13,"tea":14}
	if id in expected:
		if s.lina!=expected[id] or not s.theo_found or g.room!="" or g.a.distance_to(locate())>7.:return
		if s.lina in [0,12] and progress()<3:return
	match id:
		"truth","courage":
			s.heart=1 if id=="truth" else 2
			advance(1,60)
			tell("Der rote Schal","„Theo heißt er?“ Lina lächelt zum ersten Mal. „Komm. Ich will euch meinen Baum zeigen.“",[["Zum Baum","walk:lina"],["Später","close"]])
		"ring":
			advance(2,30)
			g.show_screen("chronicle")
		"frost","fire":
			s.lesson=int(id=="fire")
			if not s.lesson in s.known[1]:s.known[1].append(s.lesson)
			s.build[1]=s.lesson
			advance(4,35)
			tell("Unterricht am Wasser","Die Magie ist ausgerüstet. Zeig Lina deine Kunst mit Q direkt neben ihr am See. Die Lektion bleibt dir dauerhaft erhalten.",[["Zum See laufen","walk:pier"],["Später","close"]])
		"sign":
			advance(6,55)
			g.show_screen("chronicle")
		"valley","roads":
			s.opening=1 if id=="valley" else 2
			advance(8,50)
			meet()
		"bell":
			advance(10,65)
			g.show_screen("chronicle")
		"rift":
			advance(12,65)
			g.walk_to("lina")
		"cut","knot":
			s.ending=1 if id=="cut" else 2
			advance(13,115)
			g.walk_to("lina")
		"end":
			advance(14,150)
			var reward=5 if s.ending==1 else 10
			g.inv.award(reward)
			var place="im Gildendepot" if s.chest_items.get(reward,0)>0 else ("in der Itembox" if s.box.get(reward,0)>0 else ("bei deinem Gefährten" if s.vault.get(reward,0)>0 else "im Rucksack"))
			tell("Für den Ehrengast","Theo bekommt eine Scheibe Leberwurst. "+("Das Sternenschwert" if s.ending==1 else "Die Kristallrüstung")+" liegt "+place+". Die Chronik bleibt unter L lesbar.",[["Inventar öffnen","pack"],["Am Baum bleiben","close"]])
		"tea":
			g.clockwork.rest(2)
			g.show_screen("")
		"jump":
			if not s.lina in [2,6,10]:return
			if waiting():
				g.toast(g.clockwork.chapter_hint("lina"))
				return
			if g.room!="":g.leave()
			advance(s.lina+1)
			var letter=[
				"Auf der Karte steht in krakeliger Schrift „Ich bin jetzt fast so groß wie du damals. Der Baum ist immer noch größer. Bring bitte Theo mit.“",
				"Ein Brief mit sieben falsch geschriebenen Anreden. „Liebe Lehrkraft, ich habe eine Schule gekauft. Sie hat kein Dach. Dafür gibt es zwölf Stühle und einen Napf.“",
				"Auf dem Papier ist ein Brandloch, die Tinte noch feucht. „Du hast gesagt, man könne dich immer rufen. Die Sterne gehen aus. Bitte komm.“"
			][[3,7,11].find(s.lina)]
			tell("Ein Brief von Lina",letter,[["Zu Lina laufen","walk:lina"],["Brief aufheben","close"]])
		"travel":
			if s.lina in [2,6,10]:act("jump")
			else:g.walk_to(goal())

