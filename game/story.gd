extends RefCounted
const Coins=preload("res://coins810.gd")

var g
var who=""
var words=""
var options=[]
var tag=""
const JOBS=[
	["Post für den Markt","Bring Miras Nachricht zu Jorin am Markt.","jorin",96,35],
	["Die nasse Tasche","Berge die verlorene Ledertasche am Südufer im Westen.","bag",100,45],
	["Quellkraut","Pflücke drei leuchtende Kräuter an den Flussufern.","plant",200,50],
	["Schleim am Weg","Vertreibe drei Quellschleime im Südwald.","slime",300,55],
	["Die Jagd im Norden","Besiege drei Waldwölfe nordwestlich der Stadt.","wolf",400,70],
	["Die Zwillingsrunen","Berühre die beiden alten Runen im Norden.","north",300,65],
	["Verlassener Posten","Berge die Fundkiste aus dem Lager im Nordosten.","box",300,60],
	["Der Risswächter","Folge dem Weg hinter dem Nordtor zur Ruine und besiege den Wächter.","boss",800,145]
]
func count(i):
	var s=g.s
	match i:
		0:return int(s.mail)
		2:return s.plant
		3:return s.slime
		4:return s.wolf
		5:return int("north" in s.flags)+int("east" in s.flags)
		7:return s.boss
	return int(JOBS[i][2] in s.flags)
func total(i):return [1,1,3,3,3,2,1,1][i]
func ready(i):return count(i)>=total(i)
func progress(i):return "%d / %d"%[mini(count(i),total(i)),total(i)]
func goal(i):
	if ready(i):return "mira"
	if i==5 and "north" in g.s.flags:return "east"
	return JOBS[i][2]
func next_goal():
	if g.trail.current()!="":return g.trail.current()
	if g.s.boss>0 and not "portal" in g.s.flags:return "portal"
	if not g.s.talked:return "mira"
	for i in JOBS.size():
		if not i in g.s.done and ready(i):return "mira"
	for i in JOBS.size():
		if not i in g.s.done:return goal(i)
	if g.s.rose==0:return "brannok"
	return ""
func rel():return ["Neutral","Befreundet","Verfeindet"][0 if g.s.rose==0 else (1 if g.s.rose==1 else 2)]
func dialog(person,line,acts=[],small="Aurecanto"):
	who=person
	words=line
	options=acts.duplicate()
	if person=="Mira West" and g.realms.at_desk() and g.realms.d.unread>0 and small.begins_with("Abenteurergilde"):
		options.insert(maxi(0,options.size()-1),[g.realms.post_label(),"realms:collect"])
	if small.begins_with("Handwerk   /") and g.economy.job()>=0 and not g.economy.book.slip.sealed and g.economy.bench(g.economy.job()):
		options.push_front(["Werkauftrag","economy816:open"])
	if options.size()==0:options.append(["Weiter","close"])
	tag=small
	g.show_screen("dialog")
func update():
	g.track=next_goal()
	g.save_game()
func collect(k):
	var s=g.s
	if not g.available(k):return
	s.flags.append(k)
	g.npcs[k].ob.visible=false
	g.near=""
	g.snd("loot")
	g.pulse(g.a,g.GOLD,1.4)
	if k.begins_with("plant"):
		s.plant+=1
		g.toast("Quellkraut  ·  %d gesammelt"%s.plant)
		if s.plant>=3 and not 2 in s.done:g.track="mira"
		g.save_game()
		return
	update()
	match k:
		"north","east":
			g.track=goal(5)
			dialog("Stimmen im Stein","Beide Runen singen."+(" Theo legt den Kopf schief." if s.theo_found else "")+" Zwischen den Linien deiner Karte erscheint ein Weg zur Ruine." if ready(5) else "Die Rune leuchtet in einem warmen Gold. Am anderen Ende des Tals antwortet ein einzelner heller Ton.",[["Zur nächsten Spur","walk:"+g.track],["Hierbleiben","close"]],"Zwillingsrunen")
		"portal":
			g.gain(160,100,2)
			dialog("Ein Weg nach Hause","Das Wasser verstummt. Für einen Augenblick riecht es nach Tannennadeln und nassem Asphalt. Du erkennst die Eifel."+(" Theo stupst deine Hand an." if s.theo_found else "")+" Auf der Rückseite des Atlas steht ein Satz. „Ein Zuhause kann man zweimal finden.“",[["In Aurecanto bleiben","close"],["Zur Gilde","walk:mira"]],"Ende des Prologs   /   Freies Spiel")
		_:
			g.toast(("Tasche" if k=="bag" else "Fundkiste")+" geborgen · Bei Mira abgeben")
func talk(k):
	var s=g.s
	var act=[]
	if k.begins_with("plant") or k in ["box","north","east","bag","portal"]:
		collect(k)
		return
	if k in g.npcs and not k in s.seen:s.seen.append(k)
	if not s.theo_found and k in ["brannok","kareth","asgard","liora","yuna","tavia","oskar","wagon","trailer"]:
		var tip="Die Gilde hat Meldungen vom Südufer. Frag nach deiner ersten Arbeit bei Mira." if s.done.is_empty() else "Der kleine Kerl wurde jenseits der Brücke gesehen. Folge der Spur am Südufer."
		dialog("Brannok","„Du suchst jemanden, was? "+tip+" Komm wieder, wenn ihr euch gefunden habt. Ich halt euch den Platz am Tor frei.“",[["Zur Suche","trail:hint"],["Weitergehen","close"]],"Schwarze Rosen   /   Südtor")
		return
	if k in ["asgard","liora","yuna","tavia","oskar","wagon","trailer"]:
		if s.rose<0:
			dialog("Du bist hier nicht willkommen.","Die Rüstungen drehen sich in deine Richtung. Vom Weg her ruft Ravna, du sollst die Waffe senken und zu ihr kommen.",[["Zu Ravna","walk:ravna"],["Hierbleiben","close"]],"Schwarze Rosen")
			return
		if not s.welcome:
			dialog("Ein Privathaus","Melde dich zuerst bei Brannok am Südtor.",[["Zum Tor","walk:brannok"],["Später","close"]])
			return
	match k:
		"intro":
			dialog("Auf der anderen Seite","Eben noch der Wald in der Eifel. Jetzt eine fremde Stadt. Du greifst nach der Leine, doch deine Hand schließt sich um eine Karte aus Messing. Du rufst einmal. Nur das Wasser unter der Brücke antwortet.",[["Selbst erkunden","close"],["Zu Mira laufen","walk:mira"]],"Prolog   /   Vor den Toren von Aurecanto")
		"mira":
			if not s.talked:
				s.talked=true
				g.track="jorin"
				dialog("Mira West","„Ein kleiner Hund mit rotem Halstuch? Ich frage die Reisenden. Bringst du derweil Jorin die Post zum Markt? Nach deinem ersten Auftrag weiß ich hoffentlich mehr. Ein Bett gibt es in der Taverne.“",[["Auftragsbuch","jobs"],["Zu Jorin laufen","walk:jorin"],["Bis später","close"]],"Abenteurergilde   /   Anmeldung")
			else:
				var count_done=0
				for i in JOBS.size():
					if ready(i) and not i in s.done:count_done+=1
				act.append(["Aufträge abgeben (%d)"%count_done if count_done>0 else "Auftragsbuch","jobs"])
				act.append(["Rangprüfung","exam"])
				if not s.theo_found and not s.done.is_empty():act.append(["Spur am Fluss","trail:hint"])
				elif s.done.size()==8:act.append(["Jagdprämie","bounty"])
				act.append(["Werkaufträge","economy816:open"])
				act.append(["Auf Wiedersehen","close"])
				dialog("Mira West","„Du hast %d Aufträge abgeschlossen. Dein Rang bleibt %s, bis du selbst um eine Prüfung bittest. Es gibt hier Leute, die seit Jahren auf F bleiben.“"%[s.done.size(),g.RANKS[s.rank]],act,"Abenteurergilde   /   Aurecanto")
		"jorin":
			if s.talked and not s.mail:
				s.mail=true
				g.snd("loot")
				update()
				dialog("Jorin Falk","„Die Brücke ist also wieder offen! Ich dachte schon, ich kann die Kräuter wegwerfen. Hier, für den Weg.“ Jorin schenkt dir zwei Heiltränke. Melde dich bei Mira für den Lohn.",[["Handeln","shop"],["Zu Mira","walk:mira"],["Danke","close"]],"Post für den Markt   /   Zustellung")
				s.pots+=2
				g.save_game()
			else:shop()
		"brannok","kareth":
			if s.rose<0:
				dialog(g.Names[k],"„Keinen Schritt weiter. Der Hof bleibt zu. Die Rüstungen warten im Feldlager östlich der Stadt. Wenn du das hier beenden willst, rede draußen mit Ravna.“",[["Zu Ravna","walk:ravna"],["Ich gehe","close"]],"Rosenwache   /   Feind")
			elif not s.welcome:
				dialog(g.Names[k],"„Halt. Das ist das Haus der Schwarzen Rosen. Wen willst du besuchen?“ Der Bärenmensch blickt hinunter zu Theo. „Und der Kleine bleibt bei dir. Rikes Küche ist heute schon turbulent genug.“",[["Um Einlass bitten","ask"],["Angriff androhen","warn"],["Weitergehen","close"]],"Rosenwache   /   Südtor")
			else:
				dialog(g.Names[k],"„Den Manawagen findest du rechts unter dem Dach. Tavia ist im Hof. Wenn du eine grüne Leuchtrakete siehst, braucht eine Rose Hilfe.“",[["Zu Asgard","walk:asgard"],["Zu Tavia","walk:tavia"],["Fehde beginnen","warn"],["Gehen","close"]],"Rosenwache   /   "+rel())
		"ravna":
			if s.rose<0:
				dialog("Ravna","„Leg die Waffe weg und entschuldige dich. Ich rede mit den anderen. Wer eine zweite Chance verlangt, muss sie auch nutzen.“",[["Frieden schließen","peace"],["Nein","close"]],"Rosenwache   /   Waffenruhe")
			else:
				dialog("Ravna","„Brannok, Dhoran und Kareth erkennst du schon von Weitem. Teren und ich sehen daneben fast winzig aus. Wenn du reinwillst, frag am Tor.“",[["Zum Tor","walk:brannok"],["Danke","close"]],"Rosenwache")
		"asgard":
			if not s.dog:
				dialog("Asgard","Mitten im Satz verstummt Asgard. Er zieht einen winzigen Stoffhund mit hellen Pfoten und einem umgeklappten Ohr hervor. „Ich kannte früher auch so einen.“ Er geht in die Hocke. „Darf ich ihn kurz streicheln?“",[["Theo entscheiden lassen","pet"],["Heute lieber nicht","close"],["Ihn bedrohen","warn"]],"Schwarze Rosen   /   Beschwörer   /   Rang S")
			elif s.rose==1:
				dialog("Asgard","„Theo kennt den Weg zu uns jetzt wohl besser als du.“ Asgard lacht. „Wenn die Rüstung am Tor dir eines Tages einen Ball vor die Füße legt, weißt du, wer damit angefangen hat.“",[["Zum Manawagen","walk:wagon"],["Beschwörung","a:summon"],["Fehde","warn"],["Bis bald","close"]],"Schwarze Rosen   /   Befreundet")
			elif s.fix:
				dialog("Asgard","„Tavia hat mir erzählt, was du für sie getan hast. Ihr seid hier jederzeit willkommen, du und der Kleine. Was meinst du?“",[["Freundschaft annehmen","friends"],["Neutral bleiben","close"],["Fehde beginnen","warn"]],"Schwarze Rosen   /   Eine offene Tür")
			else:
				dialog("Asgard","„Wenn du ein paar Minuten übrig hast, schau doch bei Tavia vorbei. Sie sucht etwas. Theo darf mir so lange beim Nichtstun helfen.“",[["Zu Tavia","walk:tavia"],["Später","close"],["Fehde beginnen","warn"]],"Schwarze Rosen   /   Nachtsang")
		"tavia":
			if s.fix:
				dialog("Tavia","„Hasko hat die Klemme schon wieder montiert. Hörst du? Kein Klappern mehr!“ Sie setzt ihren Manastuhl in Bewegung und dreht eine kleine Runde.",[["Zu Asgard","walk:asgard"],["Gute Fahrt","close"]],"Schwarze Rosen   /   Beschwörerin")
			elif s.wire:
				dialog("Tavia","„Du hast sie! Die Kupferklemme vom Telefon. Hasko hat überall gesucht. Hast du unter den Sitzen nachgesehen oder hat dein Hund die Spur gefunden?“",[["Klemme abgeben","fix"],["Später","close"]],"Schwarze Rosen   /   Ein leises Klappern")
			else:
				s.favor=true
				g.track="wagon"
				dialog("Tavia","„Gestern klapperte es, als ich mit dem Manastuhl am Wagen vorbei bin. Heute fehlt Hasko eine Kupferklemme vom Telefon. Würdest du am Wagen nachsehen? Unter dem Dach, gleich rechts.“",[["Am Wagen suchen","walk:wagon"],["Ich kümmere mich","close"]],"Schwarze Rosen   /   Ein leises Klappern")
		"wagon":
			if s.favor and not s.wire:act.append(["Theo suchen lassen","sniff"])
			act.append(["Einsteigen","a:wagen"])
			act.append(["Zum Anhänger","walk:trailer"])
			act.append(["Schließen","close"])
			dialog("Der große Manawagen","Tiefschwarzer Panzer, vier Achsen, acht breite Räder. Der Wagen hat 23 Sitzplätze einschließlich Fahrer und sechs gesonderte Liegen. Kupfertelefone verbinden Fahrer, Innenraum und Anhänger.",act,"Wirtschaftshof   /   Drei Dachstände")
		"trailer":
			dialog("Die alte Rosenkutsche","Der gepanzerte Anhänger war früher die Kutsche der Rosen. Im Kupfer des Telefons siehst du die Spiegelung von Theos Nase.",[["Zum Manawagen","walk:wagon"],["Zurück","close"]],"Wirtschaftshof   /   Unterstand")
		"yuna":
			dialog("Yuna","„Das Stofftier? Das haben Liora und ich ihm geschenkt.“ Sie schmunzelt. „Und wenn Theo jetzt auch noch den Kopf so schief legt, bekommt Asgard heute gar nichts mehr erledigt.“",[["Zu Asgard","walk:asgard"],["Lächeln","close"]],"Schwarze Rosen   /   Familie")
		"liora":
			dialog("Liora","„Den Namen Schwarze Rosen habe ich für unsere Legion vorgeschlagen. Das Haus hier ist unser Zuhause. Wer Aufträge sucht, geht zur Gilde.“ Sie hebt die Hand. „Leise. Alva schläft gerade.“",[["Zum Tor","walk:brannok"],["Leise weiter","close"]],"Schwarze Rosen   /   Familie")
		"oskar":
			dialog("Herr Oskar","Der Lich streckt eine Hand nach deinem Mantel aus. Dann hält er dir eine hölzerne Garderobenmarke hin. Theo setzt sich schweigend neben ihn. Einen Augenblick lang scheinen die beiden sich ausgezeichnet zu verstehen.",[["Mich verbeugen","bow"],["Weiter","close"]],"Schwarze Rosen   /   Garderobe")

func shop(extra=""):
	if g.room!="" or not g.inv.work.allowed(6):
		g.toast(g.inv.work.hint(6))
		return
	var s=g.s
	var price=45+35*s.power
	var acts=[["Heiltrank · %s"%Coins.short(Coins.POTION),"buy"]]
	if s.power<5:acts.append(["Klinge +1 · %s"%Coins.short(price),"blade"])
	acts.append(["Wochenmarkt","p:tab:2"])
	acts.append(["Schließen","close"])
	dialog("Jorin Falk",extra+"Du hast %s und %d Heiltränke. Deine Klinge ist auf Stufe %d von 5."%[Coins.full(s.coins),s.pots,s.power],acts,"Händler   /   Marktplatz")

func exam():
	var s=g.s
	if s.rank==2:
		dialog("Mira West","„Rang D. Die höheren Prüfungen gibt es hier in der ersten Reise noch nicht. Dein Training kannst du jederzeit fortsetzen.“")
		return
	var required=5 if s.rank==0 else 8
	if s.done.size()<required:
		dialog("Mira West","„Dir fehlen noch %d abgeschlossene Aufträge für die freiwillige Prüfung. Wenn du möchtest, kannst du auch dauerhaft auf Rang %s bleiben.“"%[required-s.done.size(),g.RANKS[s.rank]],[["Zum Auftragsbuch","jobs"],["Verstanden","close"]],"Gilde   /   Prüfung")
		return
	dialog("Mira West","„Du kannst jetzt die Prüfung für Rang %s ablegen. Das ist freiwillig. Dein Rang ändert sich erst, wenn du nach der Prüfung ausdrücklich zustimmst.“"%g.RANKS[s.rank+1],[["Prüfung beginnen","test"],["Auf meinem Rang bleiben","close"]],"Gilde   /   Prüfung")
func turn_in(i):
	var s=g.s
	if i not in range(JOBS.size()) or s.coins>Coins.LIMIT-JOBS[i][3] or "mira" not in g.npcs or not s.talked or i in s.done or not ready(i) or g.a.distance_to(g.npcs.mira.p)>3.2:return
	s.done.append(i)
	g.gain(JOBS[i][4],JOBS[i][3],1)
	if not s.theo_found and s.done.size()==1:
		g.trail.spawn()
		g.track=g.trail.current() if g.room=="" else "leave"
		if g.room!="":g.outside_goal=g.trail.current()
		g.snd("loot")
		dialog("Mira West","„Hier ist dein Lohn. Und hör mal, ein Fuhrmann hat am Südufer einen kleinen Hund gesehen. Rot um den Hals und so kurze Beine, sagt er. Als ich nach seinem Ohr fragte, musste er lachen.“",[["Zum Südufer","walk:pawprint"],["Später suchen","close"]],"Auftrag erledigt   /   +%s   /   +%d EP   /   +1 Lernpunkt"%[Coins.full(JOBS[i][3]),JOBS[i][4]])
		return
	g.snd("loot")
	update()
	var bonus=" Du darfst dich jetzt bei Mira freiwillig prüfen lassen." if s.done.size()>=5 and s.rank==0 or s.done.size()==8 and s.rank==1 else ""
	dialog("Auftrag abgeschlossen","„%s“ bringt dir %s, %d Erfahrung und einen Lernpunkt.%s Aktueller Rang %s."%[JOBS[i][0],Coins.full(JOBS[i][3]),JOBS[i][4],bonus,g.RANKS[s.rank]],[["Weitere Aufträge","jobs"],["Mit Mira sprechen","mira"],["Weiter","close"]],"Gilde   /   %d von 8 Aufträgen"%s.done.size())

func act(id):
	if id.begins_with("kai:"):
		g.harbor.act(g,id)
		return
	if id.get_slice(":",0) in ["economy816","charts816","press813","realms","life86","world86","routes86","loot86","saga","moped","legion","domain","worldbook","city","hound","change"]:
		g.hud.action(id)
		return
	if id.begins_with("acad:"):
		g.academy.act(id)
		return
	if id=="trail:hint":
		g.trail.hint()
		return
	if id.begins_with("trail:"):
		g.trail.act(id.get_slice(":",1))
		return
	if not g.s.theo_found and id in ["ask","pet","sniff","fix","friends"]:
		g.trail.hint()
		return
	if id.begins_with("v:"):
		g.lives.act(id)
		return
	if id.begins_with("i:") or id.begins_with("p:") or id.begins_with("t:"):
		g.hud.action(id)
		return
	if id.begins_with("c:"):
		g.contracts.act(id.substr(2))
		return
	if id.begins_with("l:"):
		g.quest.act(id.substr(2))
		return
	if id.begins_with("a:"):
		g.atlas.act(id.substr(2))
		return
	var s=g.s
	if id.begins_with("walk:"):
		g.walk_to(id.get_slice(":",1))
		return
	match id:
		"help","jobs","skills","people","pack","chronicle","lives","codex":g.hud.action(id)
		"mira":talk("mira")
		"shop":shop()
		"buy","blade":
			if g.room!="" or not g.inv.work.allowed(6) or id=="blade" and s.power>=5:return
			var price=Coins.POTION if id=="buy" else 45+35*s.power
			if price>s.coins:shop("Dir fehlen %s. "%Coins.full(price-s.coins))
			else:
				s.coins-=price
				if id=="buy":s.pots+=1
				else:s.power+=1
				g.snd("loot")
				shop("Bezahlt   ·   "+Coins.full(price)+". ")
		"ask":
			s.welcome=true
			g.create_grid_gate()
			g.track="asgard"
			dialog("Brannok","„Ein Gast mit vier Pfoten. Das dürfte Asgard gefallen. In den Hof, geradeaus. Und Finger weg von den Waffen.“",[["Zu Asgard","walk:asgard"],["Selbst umsehen","close"]],"Schwarze Rosen   /   Gast")
		"warn":
			dialog("Wirklich eine Fehde beginnen?","Die Schwarzen Rosen werden dich als Feind behandeln. Asgard (Stufe 125), seine Beschwörungen und 33 Wächterrüstungen erwarten dich im Feldlager östlich der Stadt (186, −75). Du kannst du bei Ravna Frieden schließen.",[["Zurücktreten","close"],["Ja, zum Feind werden","enemy"]],"Entscheidung   /   Schwarze Rosen")
		"enemy":
			s.rose=-1
			g.inv.rose_changed()
			g.atlas.adjust(g.atlas.FAMILIE,-40)
			g.atlas.hostility()
			s.welcome=false
			g.create_grid_gate()
			g.track="ravna"
			g.show_screen("")
			g.toast("Fehde · Die Wächter ziehen ins östliche Feldlager!")
		"peace":
			s.rose=0
			g.inv.rose_changed()
			g.atlas.adjust(g.atlas.FAMILIE,25)
			g.atlas.hostility()
			s.welcome=false
			if g.POP.has_point(g.a):g.a=Vector2(23,12)
			g.create_grid_gate()
			g.track="brannok"
			dialog("Ravna","„Gut. Das war die richtige Entscheidung.“ Sie nickt der Torwache zu. Der Zugang wird wieder geregelt. Brannok lässt dich auf Anfrage hinein.",[["Zum Tor","walk:brannok"],["Gehen","close"]],"Waffenruhe   /   Neutral")
		"pet":
			s.dog=true
			g.atlas.rep("asgard",20)
			g.snd("bark")
			g.track="asgard" if s.fix else "tavia"
			dialog("Ein umgeklapptes Ohr","Theo schnuppert an der ausgestreckten Hand. Dann drückt er den Kopf dagegen. Asgard sagt eine ganze Weile nichts. Schließlich wendet er sich dir wieder zu. „Danke.“",[["Weiter mit Asgard reden","asgard"],["Schweigend bleiben","close"]],"Schwarze Rosen   /   Eine Erinnerung")
		"asgard":talk("asgard")
		"sniff":
			s.wire=true
			g.track="tavia"
			g.snd("bark")
			dialog("Spürnase","Ausgerechnet unter dem hinteren Rad scharrt Theo mit der Pfote. Zwischen den Pflastersteinen blitzt Kupfer. Du hast die Klemme gefunden.",[["Zu Tavia","walk:tavia"],["Weiter","close"]],"Schwarze Rosen   /   Fund")
		"fix":
			if not s.fix:g.gain(65,35,2)
			s.fix=true
			g.atlas.adjust(["tavia","hasko"],35)
			g.track="asgard"
			dialog("Tavia","„Du hast Hasko eine Menge Ärger erspart. Ich würde an deiner Stelle jetzt einmal mit Asgard sprechen.“ Du erhältst 35 Kupfer und zwei Lernpunkte.",[["Zu Asgard","walk:asgard"],["Später","close"]],"Schwarze Rosen   /   Ein leises Klappern")
		"friends":
			if not s.fix or not s.dog:return
			s.rose=1
			g.inv.rose_changed()
			g.atlas.adjust(g.atlas.FAMILIE,25)
			g.inv.award(15)
			g.inv.award(9)
			g.inv.award(g.inv.find("pack",7))
			g.track=next_goal()
			g.snd("level")
			dialog("Freund der Schwarzen Rosen","Asgard streicht die schwarze Rose auf dem Mantel glatt. „Jetzt darfst du sie tragen.“ Dazu erhältst du den Rosenrucksack und den Granatpanzer. Als Freund des Hauses machst du 25 % mehr Schaden.",[["Auf die Freundschaft","close"]],"Schwarze Rosen   /   Befreundet")
		"bow":
			if not "bow" in s.flags:
				s.flags.append("bow")
				g.gain(20,0,1)
				g.toast("Eine stille Geste   ·   +1 Lernpunkt")
			g.show_screen("")
		"exam":exam()
		"test":
			if s.rank==0:
				dialog("Prüfung für Rang E","Auf der Brücke geht ein Schleim auf die letzte Familie im Treck zu. Hinter ihr stehen unbewaffnete Händler. Du hast einen Pfeilregen bereit. Was tust du?",[["Pfeilregen auslösen","fail"],["Engpass sichern","pass"],["Eilig zum Fluss","fail"]],"Einsatzprüfung   /   Die Brücke")
			else:
				dialog("Prüfung für Rang D","Du führst eine erschöpfte Gruppe mit Verletzten. Der Weg zum Tor ist frei, der Gegner weicht in den Wald aus. Die Gilde hat den Schutz der Gruppe beauftragt.",[["Den Feind verfolgen","fail"],["Gruppe aufteilen","fail"],["Rückzug decken","pass"]],"Einsatzprüfung   /   Rückzug")
		"fail":dialog("Mira West","„Denk an die Unbeteiligten. Niemand soll wegen einer Prüfung Schaden nehmen.“ Dein Rang bleibt erhalten.",[["Erneut versuchen","test"],["Schluss für heute","close"]])
		"pass":
			dialog("Bestanden","„So ist es richtig. Deine Karte darf ich nur auf deinen eigenen Wunsch ändern. Willst du jetzt auf Rang %s aufsteigen?“"%g.RANKS[s.rank+1],[["Rang %s annehmen"%g.RANKS[s.rank+1],"promote"],["Rang %s behalten"%g.RANKS[s.rank],"close"]],"Gilde   /   Freiwilliger Aufstieg")
		"promote":
			if s.rank<2 and s.done.size()>=(5 if s.rank==0 else 8):
				s.rank+=1
				g.snd("level")
				dialog("Neuer Gildenrang","Mira prägt ein %s auf deine Karte. Deine erlernten Fähigkeiten und deine Stufe bleiben unverändert."%g.RANKS[s.rank])
		"bounty":
			if s.stage==0:
				s.stage=1
				s.bounty=s.wolf+s.slime
			var n=s.wolf+s.slime-s.bounty
			if n>=5:
				s.bounty=s.wolf+s.slime
				g.gain(80,60,2)
				dialog("Mira West","„Gute Arbeit! Hier sind 60 Kupfer und zwei Lernpunkte. Die nächste Runde zählt ab jetzt.“")
			else:
				dialog("Jagdprämie","Für je fünf weitere besiegte Wölfe oder Schleime bekommst du 60 Kupfer und zwei Lernpunkte. Fortschritt  %d / 5."%n,[["Zur Jagd","walk:slime"],["Später","close"]],"Wiederholbarer Auftrag")
		_:g.show_screen("")

