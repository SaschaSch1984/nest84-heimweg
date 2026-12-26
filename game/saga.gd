extends RefCounted
var g
var s={}
var page=0
var note=""
var greeting_id=""
var speaker=""
var egg=""
var cooldown=0.
var city=preload("res://saga_world.gd").new()
var mentor=preload("res://pupil.gd").new()
var nose=preload("res://nose.gd").new()
var forge=preload("res://echo_gear.gd").new()
const MENU=["Wege in Aurecanto","Die Rote","Seelenbund","Sternenhort","Meister & Schüler","Theo","Ringmagie","Lebende Waffen","Verborgene Talente"]
const SIGNS=["Compass","Wheel","Moon","Star","Book","Paw","Ring","Sword","Sun"]
const HUE=["fad086","ff9783","c3a6ff","8ee7f5","ffd687","efbc86","93dcc6","a7c7ff","dfde96"]
const NOTES=["Entdecke die Geschichten im Startgebiet.","Ein rotes Moped, ein fehlendes Teil und drei frühere Leben.","Wesen entwickeln, Erinnerungen sammeln und ein Heer führen.","Errichte eine eigene Welt hinter dem Verschluss deiner Itembox.","Begleite einen jungen Menschen vom Holzschwert bis zur nächsten Generation.","Lerne mit deinem Dackel neue Tricks und folge einer Spur aus der Eifel.","Verteile drei schmale Ringe pro Finger und wecke gemeinsame Kräfte.","Lass eine ausgerüstete Waffe an deinen Entscheidungen wachsen.","Alles, was du immer wieder tust, kann Spuren hinterlassen."]
const TRICKS=["Giftresistenz","Ausdauerläufer","Überlebenskünstler","Fotografisches Gedächtnis","Freund der Tiere","Meisterhandwerker","Der Unterschätzte","Grenzenlos","Dackelgott"]
const TARGET=[100,500,100,1000,100,1000,3,16,1000]
const UNIT=["Vergiftungen","Kilometer zu Fuß","Nächte im Freien","gelesene Bände","gerettete Tiere","Reparaturen","Jahre auf Rang F","gemeisterte Klassen","Streicheleinheiten"]
const BONUS=["Schleimgift trifft dich nicht mehr.","Du läufst 12 % schneller.","Nach der Rast hält dein Schild 30 Sekunden.","Jeder Zauber im Grimoire kostet 20 % weniger Mana.","Theos Funde bringen doppelt so viel Kupfer.","Reparaturen kosten dich kein Kupfer mehr.","Du verursachst 20 % mehr Schaden.","Alle Künste treffen 25 % stärker.","Theos Wächterruf schenkt dir zusätzlich 25 % Leben."]
var focus=0
var last_check=0.
var toxic=0.
func init_save():
	g.s.merge({"saga":{}})
	s=g.s.saga
	s.merge({"visits":{},"steps":0.0,"night":0,"books":0,"animals":0,"repairs":0,"poison":0,"strokes":0,"gifts":[],"years":0,"rank_years":0,"traps":0,"trail":0,"history":[],"study_day":0,"camp_day":0,"rescue":0,"camp_count":0,"nextbook":0})
	for mod in [mentor,nose,forge,city]:
		mod.g=g
		mod.init_save()
	greeting_id=""
	note=""
	focus=0
	page=0
func clear():
	cooldown=0.
	last_check=0.
	toxic=0.
	for mod in [mentor,nose,forge,city]:mod.clear()
func spawn():
	for mod in [mentor,nose,forge,city]:mod.spawn()
	if g.room=="":rescue_marker()
func travel(n):
	if n>0. and n<3. and not g.company.riding and not g.academy.trial():s.steps+=n
func dawn():
	mentor.dawn()
	if not s.is_empty() and g.s.rank==0:s.rank_years=maxi(s.rank_years,(g.s.day-1)/365)
func got(i):return not s.is_empty() and i in s.gifts
func progress(i):
	match i:
		0:return s.poison
		1:return int(s.steps/1000.)
		2:return s.night
		3:return s.books
		4:return s.animals
		5:return s.repairs
		6:return s.rank_years
		7:
			var n=0
			for c in 16:
				for j in 7:
					if g.classes.is_trained(c,j,15):
						n+=1
						break
			return n
		8:return s.strokes
	return 0
func discover():
	for i in 9:
		if not got(i) and progress(i)>=TARGET[i]:
			s.gifts.append(i)
			g.toast("Verborgenes Talent   ·   "+TRICKS[i])
			g.snd("level")
func tick(dt):
	last_check-=dt
	if last_check<=0.:
		last_check=1.5
		discover()
	if toxic>0.:
		var old=ceili(toxic)
		toxic=maxf(0.,toxic-dt)
		if ceili(toxic)<old and not got(0):g.s.hp=maxf(1.,g.s.hp-1.)
	for mod in [mentor,nose,forge,city]:mod.tick(dt)
func poison():
	if g.academy.trial() or got(0):return
	s.poison+=1
	toxic=3.
func hit():
	if not g.academy.trial():forge.hit()
func factor(_u):
	if s.is_empty():return 1.
	return (1.+(.2 if got(6) else 0.)+(.25 if got(7) else 0.))*forge.factor()*mentor.factor()
func kill(u):
	mentor.kill(u)
	forge.kill(u)
func on_call(id):
	forge.on_call(id)
func rescue_marker():
	var p=[Vector2(12,33),Vector2(-35,17),Vector2(54,44),Vector2(-72,-19),Vector2(-45,64),Vector2(22,61),Vector2(-51,-56),Vector2(65,-25)][s.animals%8]
	var key="lostpet"
	g.new_npc(key,p,"spirit" if s.animals%2==0 else "wolf","Verletzter Welpe")
	g.npcs[key].ob.scale=Vector3.ONE*.63
func rose(k):return k in g.atlas.FAMILIE or k in g.atlas.HOUSE or k in ["oskar","rosenritt","rosenpatrouille","tavia","asgard"]
func greeting(k):
	var name=g.s.name.strip_edges().to_lower()
	if name not in ["theo","asgard"]:return false
	if k not in g.npcs or (g.npcs[k].item and not rose(k) and k not in ["karl","misao","evariste","pupil"]):return false
	if k in ["lostpet","lessonchild","paw2","dog","theo","aria"] or k.begins_with("paw") or k in g.trail.KEYS:return false
	if k.begins_with("scent") or k.begins_with("sagaitem"):return false
	var kind="Theo" if name=="theo" else "Asgard"
	var who=g.title_for(k)
	var line=""
	var root=name+"/"+k
	var n=s.visits.get(root,0)
	var asg=name=="asgard"
	if rose(k):
		line="„"+kind+"? Betrüger! "+("Asgard steht auf unserer Gästeliste als Hausherr. Du stehst hier als Gast." if asg else "Unser Theo ist ein Dackel. Ein ausgesprochen hübscher übrigens. Dir fehlen zwei Pfoten.")+"“"
		match k:
			"asgard":line="„Betrüger! Wenn du Asgard bist, wer schuldet dann seit Dienstag dem Schmied sechs Kupfer? Weißt du was? Die Rechnung kannst du gern haben.“" if asg else "„Betrüger! Ich kenne Theo. Der hätte sich längst auf meinen Stiefel gesetzt und würde mir das halbe Frühstück abhandeln.“"
			"tavia":line="„Betrüger! Soll ich jetzt zwei Umhänge mit Asgard besticken? Der zweite kriegt unten ganz klein eine Zwei.“" if asg else "„Betrüger! Theo bekommt von mir ein Halstuch. Halt mal still, vielleicht passt es dir ja auch.“"
			"brannok","kareth":line="„Halt! Betrüger! Im Wachbuch steht schon ein Asgard. Und der hat sich heute früh eigenhändig über das Wachbuch beschwert.“" if asg else "„Halt, Betrüger! Theo kommt hier ohne Papiere rein. Der erkennt mich am Geruch und ich ihn an den kurzen Beinen.“"
			"yuna":line="„Betrüger! Meinen Mann erkenne ich auch ohne Gildenkarte. Dein Glück, dass ich das hier gerade sehr lustig finde.“" if asg else "„Betrüger! Wenn ich Theo rufe, höre ich vier kleine Pfoten. Du klingst nach zwei schweren Stiefeln.“"
			"liora":line="„Betrüger! Ich frage lieber den echten Asgard, ob er heute schon jemandem seinen Namen geliehen hat.“" if asg else "„Betrüger! Ich habe Theo dieses Stofftier geschenkt. Und du hast es offensichtlich nicht dabei.“"
			"oskar":line="Herr Oskar schreibt sorgfältig „Betrüger“ auf die Garderobenmarke. Darunter ergänzt er in winziger Schrift „angeblich "+kind+"“. Dann reicht er sie dir mit einer tiefen Verbeugung."
			"elian","alva":line="Ein winziger Finger zeigt auf dich. „B…“ Aus dem Flur ruft jemand „Betrüger! Das ist nicht "+kind+"!“ Das Baby strahlt über seinen ersten gelungenen Wachdienst."
			"kuno","birk","mats","hannes":line="Der Ghul zieht eine Schiefertafel aus der Tasche. „Betrüger! Der echte "+kind+" ist schon hier.“ Auf der Rückseite steht „Willkommen“. Er dreht sie mehrmals ratlos um."
		if n%3==1:line="„Schon wieder der Betrüger! Auf deiner Karte steht wirklich "+kind+". Ich muss dringend mit Mira über die Vergabe von Namen sprechen.“"
		if n%3==2:line="„"+kind+"! … Beide bleiben stehen. Genau deshalb sollten wir dich im Dienstbuch weiter als Betrüger führen.“"
	else:
		line="„Moment. "+kind+"? "+("Ich dachte, du wärst bei den Schwarzen Rosen. Oder ist das ein anderer Asgard?" if asg else "Soll ich dir die Hand geben oder dich hinter den Ohren kraulen? Entschuldige, ich bin gerade etwas durcheinander.")+"“"
		match k:
			"mira":line="„Asgard? Den habe ich doch schon eingetragen. Moment … Wiedergeboren? Schon wieder? Ich brauche ein zweites Formular.“" if asg else "„Theo? Ich hatte schon den Napf rausgestellt … Verzeihung. Einen Augenblick, ich hole einen zweiten Stuhl.“"
			"jorin","smith":line="„Asgard? Du hast bei mir noch eine Rechnung offen. Oder … Moment. Du hast ja ein ganz anderes Gesicht!“" if asg else "„Theo? Dann war das Halsband wohl doch ein bisschen eng. Ich … ich hole mal das Maßband.“"
			"karl":line="„Asgard? Dann weißt du bestimmt, wie man einen Vergaser beschwört. Ach, falscher Asgard?“" if asg else "„Theo? Ich dachte, du sitzt im Beiwagen. Seit wann kannst du denn selber schalten?“"
			"innkeeper":line="„Asgard? Euer Tisch ist hinten. Aber wer sitzt dann da gerade?“" if asg else "„Theo, runter vom … Ach, du bist ein Gast! Das tut mir leid. Wie viele Teller brauchst du?“"
		if n%2==1:line="„"+kind+"! Ja, diesmal meine ich dich. Ich muss mich noch an diesen Namen gewöhnen.“"
	s.visits[root]=n+1
	greeting_id=k
	speaker=who
	egg=line
	g.story.dialog(who,line,[["Gespräch fortsetzen","saga:continue"],["Lieber gehen","close"]],"Schwarze Rosen   /   Verdächtiger Name" if rose(k) else "Einen Augenblick …")
	return true
func interact(k):
	if k=="lostpet":
		g.story.dialog("Pfote im Draht","Der kleine Wolf hält ganz still. Unter der Pfote hat sich ein Draht festgezogen. Du kannst ihn vorsichtig abwickeln oder einen Heiltrank auf der Wunde verteilen.",[["Draht lösen","saga:rescue"],["Trank geben","saga:potion"],["Gleich zurück","close"]],"Tierhilfe   /   "+str(s.animals)+" gerettet")
		return true
	return mentor.interact(k) or nose.interact(k)
func go(id):
	g.show_screen("")
	g.walk_to(id)
func open(tab=0):
	page=tab
	note=""
	discover()
	g.show_screen("saga")
func back():
	if page>0:open()
	else:g.show_screen("")
func act(id):
	var cmd=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	note=""
	match cmd:
		"continue":
			var k=greeting_id
			greeting_id=""
			g.show_screen("")
			if k in g.npcs and g.available(k) and g.a.distance_to(g.npcs[k].p)<=3.15:g.dispatch(k)
		"page":
			match i:
				1:g.moped.open()
				2:g.legion.open()
				3:g.domain.open()
				_:open(i)
		"habit":focus=i
		"task":
			match focus:
				0:go("slime")
				1:go("mill")
				2:
					if g.room!="" or g.battle.calm<4. or g.moped.riding() or g.company.riding:note="Raste zu Fuß im Freien, sobald der Kampf vorüber ist."
					else:
						var hours=fposmod(6.-g.s.hour,24.)
						if hours<6.:hours+=24.
						g.clockwork.rest(hours)
						s.night+=1
						if got(2):g.battle.shield=maxf(30.,g.battle.shield)
						note="Der Morgen bricht an. Leben und Mana sind wieder voll."
						nose.sleepover()
				3:
					if not (g.room in ["gilde","aula"] or (g.room=="haus" and g.atlas.lease.home_access())):go("gilde")
					else:
						var title=["Die Zinnstädte","Der Eid der Sieben","Im Schatten der Windmühle","Briefe aus der Eifel","Vom richtigen Löten","Die alte Furt","Am Nordtor","Sterne auf dem Mühlbach","Hundert geheime Kräuter","Ein schwarzer Dorn"][int(s.books/100)%10]
						var n=mini(10,1000-s.books)
						if n>0:
							s.books+=n
							g.clockwork.advance(2.)
							note="%s  ·  Bände %d bis %d gelesen. Zwei Stunden sind vergangen."%[title,s.books-n+1,s.books]
						else:note="Du kennst die Bibliothek auswendig."
				4:go("lostpet")
				5:g.hud.action("pack")
				6:g.hud.action("card")
				7:g.hud.action("classes")
				8:
					if g.s.theo_found:nose.pet()
					else:g.trail.hint()
		"rescue","potion":
			if "lostpet" not in g.npcs or g.a.distance_to(g.npcs.lostpet.p)>3.15:return
			if cmd=="potion" and g.s.pots<1:
				g.story.dialog("Leerer Gürtel","Dir fehlt ein Trank. Du kannst die Pfote auch von Hand befreien.",[["Draht lösen","saga:rescue"],["Später","close"]])
				return
			if cmd=="potion":g.s.pots-=1
			s.animals+=1
			g.s.coins+=6 if cmd=="potion" else 2
			g.pulse(g.npcs.lostpet.p,g.GREEN,1.)
			g.show_screen("")
			rescue_marker()
			g.track=""
			g.toast("Der Welpe läuft wieder   ·   "+str(s.animals)+" Tiere gerettet")
		"pupil":mentor.act(id)
		"theo":nose.act(id)
		"iron":forge.act(id)
	g.save_game()
func overlay(h):
	if not g.s.compact or h.touch:h.btn(28,202,174,37,"Abenteuer   "+g.codex.key_name(50),"saga",3,15)
	if toxic>0. and not got(0):h.text(33,248,"Gift   ·   "+str(ceili(toxic))+" s",16,h.green,h.bold)
	nose.overlay(h)
func emblem(h,p,i,r=17.):
	var col=Color(HUE[i])
	h.draw_circle(p,r+4,Color(col,.08))
	h.draw_arc(p,r+3,0.,TAU,36,Color(col,.45),1.25,true)
	var a=Vector2.UP*r
	if i==5:
		h.draw_circle(p-a*.30,r*.40,col)
		for j in 4:h.draw_circle(p+a.rotated(j*.63-.95)*.70,r*.17,col)
	elif i in [1,6]:
		h.draw_arc(p,r*.72,0.,TAU,32,col,2.,true)
		if i==1:
			for j in 8:h.draw_line(p,p+a.rotated(j*PI/4)*.69,col,1.,true)
		else:h.draw_circle(p+a*.7,r*.22,col)
	elif i==2:
		h.draw_circle(p,r*.8,col)
		h.draw_circle(p+a.rotated(.90)*.38,r*.72,Color("132b38"))
	elif i==7:
		var z=a.rotated(.74)
		h.draw_line(p-z*.92,p+z*.87,col,3.,true)
		h.draw_line(p-z*.42+z.orthogonal()*.39,p-z*.42-z.orthogonal()*.39,col,2.,true)
	elif i==4:
		for d in [-1,1]:
			var v=Vector2(d*r*.75,-r*.22)
			h.draw_polyline(PackedVector2Array([p+a*.42,p+a*.42+v,p-a*.61+v,p-a*.61,p+a*.42]),col,1.8,true)
	else:
		for j in 4:
			var t=a.rotated(i*.19+j*PI/2)
			h.draw_colored_polygon(PackedVector2Array([p+t,p+t.orthogonal()*.24,p-t.orthogonal()*.24]),col)
func draw(h):
	var x=h.cx-596
	var y=h.cy-338
	h.box(x,y,1192,676,Color("091a24fa"),h.edge,18,2)
	h.text(x+26,y+16,"Abenteuer",32,h.white,h.serif)
	h.text(x+228,y+27,"AURECANTO    /    DIE ERWACHENDE WELT",14,h.gold,h.bold)
	h.btn(x+922,y+15,179,41,"Grimoire   "+g.codex.key_name(13),"codex",3,16)
	h.btn(x+1112,y+15,56,41,"×","close",3,25)
	h.line(x+25,y+70,1142,h.edge)
	x+=24
	y+=86
	for i in 9:
		var yy=y+i*60
		var hi=h.keyrect(x,yy,260,53,"saga:page:"+str(i))
		h.box(x,yy,260,53,Color("29414b") if page==i else h.tint if hi else Color("102532"),Color(HUE[i]) if page==i else Color("344955"),8)
		emblem(h,Vector2(x+29,yy+26),i,15.)
		h.text(x+58,yy+15,MENU[i],16,h.gold if i==page else h.white,h.bold,false,195)
	x+=283
	match page:
		0:
			h.text(x,y+3,"Deine Geschichte",31,h.white,h.serif)
			h.text(x,y+49,"Neue Wege für "+g.s.name+"   ·   Gildenrang "+g.RANKS[g.s.rank]+"   ·   "+g.clockwork.date_label(),16,h.sub,h.bold,false,847)
			for i in 8:
				var p=i+1
				var xx=x+i%2*432
				var yy=y+95+int(i/2)*113
				var hi=h.keyrect(xx,yy,419,102,"saga:page:"+str(p))
				h.box(xx,yy,419,102,h.tint if hi else Color("112936"),Color(HUE[p],.48) if hi else Color("344e5b"),12)
				emblem(h,Vector2(xx+44,yy+49),p,24.)
				h.text(xx+86,yy+13,MENU[p],21,Color(HUE[p]),h.serif)
				h.para(xx+86,yy+44,NOTES[p],314,15,h.sub,20)
		4:mentor.draw(h,x,y)
		5:nose.draw(h,x,y)
		6,7:forge.draw(h,x,y,page)
		8:talents(h,x,y)
	h.text(x,y+553,note if note!="" else "F9   ·   Abenteuer     /     Esc   ·   Zurück     /     Fortschritt wird mit deiner Reise gespeichert",15,h.green if note!="" else h.sub,h.bold,false,849)
func talents(h,x,y):
	h.text(x,y+2,"Verborgene Talente",29,h.white,h.serif)
	h.text(x+716,y+9,str(s.gifts.size())+" / 9 gelernt",16,h.gold,h.bold,false,138)
	for i in 9:
		var yy=y+56+i*53
		var hi=h.keyrect(x,yy,415,48,"saga:habit:"+str(i))
		h.box(x,yy,415,48,h.tint if hi or focus==i else h.panel,h.gold if focus==i else Color("344955"),7)
		h.text(x+12,yy+10,TRICKS[i],16,h.green if got(i) else h.white,h.bold,false,251)
		h.text(x+327,yy+10,"%d / %d"%[progress(i),TARGET[i]],15,h.sub,h.bold,true,137)
		h.bar(x+12,yy+35,390,5,float(progress(i))/TARGET[i],h.green if got(i) else h.gold)
	var xx=x+430
	h.box(xx,y+56,420,469,Color("102633"),h.edge,11)
	emblem(h,Vector2(xx+210,y+129),8,42.)
	h.text(xx+210,y+201,TRICKS[focus],25,h.white,h.serif,true,381)
	h.para(xx+22,y+261,("%s   ·   " % ("Gemeistert" if got(focus) else "Ziel"))+str(TARGET[focus])+" "+UNIT[focus],376,17,h.gold,24)
	h.para(xx+22,y+327,BONUS[focus],376,18,h.white,26)
	h.btn(xx+22,y+403,376,43,["Zu den Schleimen","Zur Mühle","Im Freien rasten","Zehn Bände lesen" if (g.room in ["gilde","aula"] or (g.room=="haus" and g.atlas.lease.home_access())) else "Zum Lesesaal der Gilde","Tier aufspüren","Zur Ausrüstung","Zur Gildenkarte","Zu den Klassen","Theo streicheln" if g.s.theo_found else "Theos Spur"][focus],"saga:task",1,16)
	h.text(xx+24,y+466,"Nächte, Bücher und Unterricht kosten Weltzeit." if focus in [2,3] else "Jedes Talent bleibt dauerhaft erhalten.",14,h.sub,h.body,false,372)
func reset():
	s={}
	nose.reset()
	forge.reset()
