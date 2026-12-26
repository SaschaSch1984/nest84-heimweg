extends RefCounted
const Coins=preload("res://coins810.gd")
## Optional schools of knowledge and civic work. All benefits require the
## player's deliberate choice. Assignment is settled on each new game day.
var w
var g
var d={}
var sel=0
var job=0
var slot=0
var row=0
var quill=-1
const LIFE=["Elektriker","Mechaniker","Sanitäter","Soldat","Landwirt","Programmierer","Koch","Ingenieur","Lehrer","Disponent"]
const WORK=[
 ["Notstrom","Stelle Mana wieder her und fülle eine Ladung für den Weltenbruch."],
 ["Werkstatt","Der Zweitakter beschleunigt heute schneller. Die Stadt erhält vier Einheiten Baumaterial."],
 ["Hausbesuch","Versorge dich und alle Kranken in der Stadt mit frischen Verbänden."],
 ["Wachwechsel","Stärke die Ausdauer der Bewohner und schütze dich 15 Sekunden lang."],
 ["Saatgut","Liefere zwölf Tagesrationen an das Brothaus."],
 ["Mustererkennung","Gewinne drei Forschungsnotizen für eigene Zauber."],
 ["Gemeinschaftsessen","Alle werden satter und erholen sich. Du bekommst einen Trank."],
 ["Bauplan","Zeichne einen neuen Grundriss. Sechs Einheiten Baumaterial für die Stadt."],
 ["Abendschule","Gib der Nachbarschaft Unterricht. Die Schüler sammeln je zwei Erfahrung."],
 ["Einsatzplan","Rette sechs Rationen und gewinne drei Einheiten Baumaterial durch bessere Lieferwege."]]
const SIGN=["Sonnenglut","Mondsichel","Tannenzweig","Blaustern","Türkiswelle","Abendrot"]
const COLOR=["f4cb70","cda0ff","9bcc72","8ec1fd","66d9c6","ff967f"]
const TASK=["Tafel","Bauhütte","Forschung","Botenlauf"]
const PAY=["je 3 Rationen","je 2 Material","je 1 Notiz","je 3 Kupfer im Beutel"]
const SEAL=["Heilquelle","Sanduhr","Frosthauch","Rückstrom","Lebenspfand","Schutzkreis"]
const SEAL_DESC=["Beim Zaubern 5 LP heilen.","Abklingzeit um 12 % verkürzen.","Gegner in 6 m für 2 s verlangsamen.","3 Mana zurückgewinnen.","Bis zu 4 eigene LP für 10 Mana tauschen. Mindestens 1 LP bleibt.","1 Sekunde Schild beim Wirken."]
const DUTY=["Feierabend","Schicht am Kai","Erinnerungen","Brunnenwache","Grabgärten"]
const PURPOSE=["Die Untoten bleiben bei der Vorhut.","Sie bergen Material aus den Trümmern am Kai.","Sie entziffern alte Formeln und sammeln Notizen.","Sie schützen die Nachbarschaft. Die Gesundheit steigt.","Sie bringen die Ernte vor dem Frost heim."]
const TALE=["»Wer hat die Lampe angelassen?« Die erste Frage kommt aus einem leeren Brustkorb.","»Ich weiß noch, dass ich Hände hatte. Eine davon hielt einen Apfel.«","Das Skelett hat über Nacht einen Korb vor Annis Tür gestellt. Darin liegen drei Äpfel.","»Morgen gehe ich wieder zum Kai. Da riecht es wie früher.« Die anderen nennen es jetzt beim Namen."]
func init():
	g=w.g
	d=w.d.group
	d.merge({"name":"Südweg","ink":0,"founded":0,"roster":[],"vault":0,"renown":0,"task":0,"ally":false,"paid":0,
	"draft":g.s.build.duplicate(),"sig":0,"pages":[{},{},{},{},{},{}],"active":-1,"notes":3,"tuned":0,"charge":0,
	"life_day":0,"life_points":[0,0,0,0,0,0,0,0,0,0],"duty":0,"days":0,"bones":"Kiesel","learned":-1})
	job=maxi(0,w.d.origin)
	sel=0
	row=0
	slot=0
	quill=-1
func power():return mini(4,d.life_points[job]/4)
func task_force():
	var n=0
	for i in d.roster:
		var r=w.people.folk[i]
		if r.plan in [0,4,6] and r.health>=32 and r.energy>=15:n+=1
	return n
func workers():
	return mini(g.legion.count(),20+g.legion.book.captains.count(1)*20)
func strength():
	var n=workers()
	if n==0:return 0
	return 1+floori(sqrt(n)*.62)+int(d.learned>=0)
func dawn():
	if d.ally and g.s.rose!=1:
		d.ally=false
		w.record("Ein Bündnis endet","Die Rosen ziehen ihre Unterstützung zurück.")
	if d.founded:
		d.paid=mini(d.vault,task_force())
		d.vault-=d.paid
		if d.paid>0:
			var n=d.paid+int(d.ally)
			d.renown+=d.paid
			match d.task:
				0:w.d.bread=mini(58,w.d.bread+n*3)
				1:g.city.gift(n*2,d.name)
				2:d.notes=mini(999,d.notes+n)
				3:g.s.coins+=n*3
			if g.s.day%7==0:w.record(d.name,"Die Gilde hat %d Dienste bezahlt. Heute steht %s an."%[d.renown,TASK[d.task]])
		elif d.vault==0 and g.s.day%7==0:w.record("Die Kasse ist leer","In der Gilde "+d.name+" ruhen die Aufträge.")
	if d.duty and workers():
		var n=strength()
		match d.duty:
			1:g.city.gift(n,d.bones)
			2:d.notes=mini(999,d.notes+n)
			3:
				for r in w.people.folk:r.health=mini(100,r.health+n)
			4:w.d.bread=mini(58,w.d.bread+n*2)
		d.days+=1
		if d.days in [1,4,12,30]:
			w.remember("Die Stimme von "+d.bones,TALE[chapter()])
func chapter():return 3 if d.days>=30 else 2 if d.days>=12 else 1 if d.days>=4 else 0
func current():
	if d.is_empty() or d.active<0:return {}
	var f=d.pages[d.active]
	return f if not f.is_empty() and f.b==g.s.build else {}
func skill_title(base):
	var f=current()
	return base if f.is_empty() else f.title
func sigil(b):
	var f=current()
	if f.is_empty() or f.b!=b:return
	var battle=g.battle
	f.uses+=1
	var level=mini(5,f.uses/25)
	match f.seal:
		0:battle._heal(5+level)
		1:battle.cd*=.88-.014*level
		2:
			for u in g.units:
				if battle._hostile(u) and u.p.distance_to(g.a)<6.:u.slow=maxf(u.slow,2.+.25*level)
		3:g.s.mp=minf(g.maxmp(),g.s.mp+3+level)
		4:
			var cost=minf(4,maxf(0,g.s.hp-1.))
			g.s.hp-=cost
			g.s.mp=minf(g.maxmp(),g.s.mp+cost*(2.5+.25*level))
		5:battle.shield=maxf(1.+level*.15,battle.shield)
func use_life():
	if w.d.origin!=job:
		w.note="Wähle die Erinnerung zuerst aus."
		return
	if d.life_day==g.s.day:
		w.note="Die Erinnerung kehrt morgen zurück."
		return
	var boost=power()
	match job:
		0:
			g.s.mp=g.maxmp()
			d.charge=mini(6,d.charge+1+boost)
		1:
			d.tuned=g.s.day
			g.city.gift(4+boost,"Werkstatt")
			g.s.mp=minf(g.maxmp(),g.s.mp+14+boost*2)
		2:
			for r in w.people.folk:r.health=mini(100,r.health+16+boost*3)
			g.battle._heal(30+boost*5)
		3:
			for r in w.people.folk:r.energy=mini(100,r.energy+9+boost*2)
			g.battle.shield=maxf(15.+boost,g.battle.shield)
		4:w.d.bread=mini(58,w.d.bread+12+boost*3)
		5:d.notes=mini(999,d.notes+3+boost)
		6:
			for r in w.people.folk:
				r.food=mini(100,r.food+12+boost)
				r.energy=mini(100,r.energy+6+boost)
			g.s.pots+=1
		7:g.city.gift(6+boost,"Bauplan")
		8:
			for r in w.people.folk:r.work+=2+boost
		9:
			w.d.bread=mini(58,w.d.bread+6+boost)
			g.city.gift(3+boost,"Einsatzplan")
	d.life_points[job]+=1
	d.life_day=g.s.day
	w.note=WORK[job][0]+" erledigt. Deine Erfahrung wächst."
	w.record(LIFE[job]+"   ·   "+WORK[job][0],WORK[job][1])
func rename(kind,t):
	if kind=="guild":d.name=t
	if kind=="bones":d.bones=t
	if kind=="spell" and not d.pages[slot].is_empty():d.pages[slot].title=t
func research():
	for k in 4:
		if k==2 and d.draft[k]==2 and not g.s.theo_found:
			w.note="Diese Verbindung entsteht erst, wenn du Theo gefunden hast."
			return
		if not d.draft[k] in g.s.known[k]:
			w.note="Lerne zuerst „"+g.battle.SK[k][d.draft[k]][0]+"“ unter K."
			return
	if d.notes<3:
		w.note="Drei Notizen nötig. Nutze das Vorleben, die Gilde oder den Weltenbruch."
		return
	if not d.pages[slot].is_empty() and quill!=slot:
		quill=slot
		w.note="Bisherige Formel und Übung durch den neuen Entwurf ersetzen? Erneut klicken."
		return
	quill=-1
	d.notes-=3
	d.pages[slot]={"title":SEAL[d.sig]+" "+str(slot+1),"b":d.draft.duplicate(),"seal":d.sig,"uses":0}
	equip()
	w.remember("Deine eigene Formel",SEAL[d.sig]+" bindet sich an "+g.battle.SK[0][d.draft[0]][0]+".")
func equip():
	var f=d.pages[slot]
	if f.is_empty():return
	g.s.build=f.b.duplicate()
	d.active=slot
	w.note=f.title+" liegt jetzt auf Q."
func act(id):
	var k=id.get_slice(":",0)
	var j=int(id.get_slice(":",1))
	if k!="write":quill=-1
	match k:
		"life":job=posmod(j,10)
		"pick":
			w.d.origin=job
			w.note=LIFE[job]+"   ·   Die Erinnerung ist wach."
		"work":use_life()
		"ink":d.ink=posmod(d.ink+1,6)
		"found":
			if d.founded:return
			if g.s.coins<12:
				w.note="Zwölf Kupfer für das Gildenbuch fehlen."
				return
			g.s.coins-=12
			d.founded=g.s.day
			d.vault=6
			w.remember(d.name,"Du hast eine Gilde gegründet. Sechs Kupfer liegen in der Kasse.")
		"person":sel=posmod(sel+j,17)
		"visit":w.people.act("show:"+str(sel))
		"hire":
			var r=w.people.folk[sel]
			if not d.founded:w.note="Gründe zuerst die Gilde."
			elif sel in d.roster:
				d.roster.erase(sel)
				w.note=r.name+" hat die Gilde verlassen."
			elif d.roster.size()>=6:w.note="Alle sechs Plätze sind belegt."
			elif r.trust<4:w.note="Du brauchst 4 Vertrauen. Besuche "+r.name+" und hilf im Alltag."
			else:
				d.roster.append(sel)
				w.people.memory(sel,"In die Gilde "+d.name+" aufgenommen.")
				w.note=r.name+" hat unterschrieben."
		"fund":
			if g.s.coins>=6 and d.founded:
				g.s.coins-=6
				d.vault+=6
			else:w.note="Gründe deine Gilde und halte sechs Kupfer bereit."
		"task":d.task=posmod(j,4)
		"ally":
			if d.founded and d.renown>=12 and g.s.rose==1:
				d.ally=not d.ally
				w.record("Schwarze Rosen","Die Gilden helfen einander." if d.ally else "Der Vertrag ist ausgelaufen.")
			else:w.note="Du brauchst eine eigene Gilde, 12 Dienste und die Freundschaft der Rosen."
		"slot":
			slot=posmod(j,6)
			var f=d.pages[slot]
			if not f.is_empty():
				d.draft=f.b.duplicate()
				d.sig=f.seal
		"draft":
			row=posmod(j,4)
			d.draft[row]=posmod(d.draft[row]+int(id.get_slice(":",2)),g.battle.SK[row].size())
		"copy":d.draft=g.s.build.duplicate()
		"seal":d.sig=posmod(d.sig+j,6)
		"write":research()
		"equip":equip()
		"off":d.active=-1
		"notes":
			if g.s.lp<=0:w.note="Keine Lernpunkte übrig."
			else:
				g.s.lp-=1
				d.notes=mini(999,d.notes+3)
		"teach":
			if d.roster.is_empty() or d.pages[slot].is_empty():w.note="Eine fertige Formel und mindestens ein Gildenmitglied werden benötigt."
			elif not d.pages[slot].get("taught",false):
				d.pages[slot].taught=true
				d.renown+=3
				for i in d.roster:w.people.folk[i].work+=8
				w.note="Unterricht gelungen. Drei Dienste und acht Erfahrung je Mitglied."
			else:w.note="Diese Formel hast du schon gelehrt."
		"duty":
			if not workers() and j>0:w.note="Erwecke zuerst unter Totenheer mindestens eine Einheit."
			else:d.duty=posmod(j,5)
		"link":
			if d.days<4 or d.pages[slot].is_empty():w.note="Du brauchst vier Schichten und eine Formel im ausgewählten Laborplatz."
			else:
				d.learned=slot
				w.note=d.bones+" beherrscht die Formel. Arbeitskraft +1."
		"legion":g.legion.open(3)
func button(h,x,y,size,txt,id,on=false):
	h.btn(x,y,size,42,txt,"worldbook:craft:"+id,1 if on else 3,16)
func draw(h,x,y,page):
	match page:
		"origin":
			w.title(h,x,y,"Ein Leben vor diesem","Zehn Erinnerungen. Du kannst frei wechseln und pro Spieltag eine davon anwenden. Alle Klassen bleiben offen.")
			for i in 10:
				var a=x+i%2*220
				var b=y+103+i/2*76
				h.box(a,b,210,65,h.tint if job==i else h.panel,h.gold if job==i else w.EDGE,10)
				h.keyrect(a,b,210,65,"worldbook:craft:life:"+str(i))
				h.text(a+12,b+10,LIFE[i],17,h.white,h.bold)
				h.text(a+12,b+34,("Aktiv   ·   " if i==w.d.origin else "")+"Stufe "+str(1+mini(4,d.life_points[i]/4)),14,h.gold if i==w.d.origin else h.sub)
			h.box(x+458,y+103,506,369,h.panel,w.EDGE,12)
			g.saga.emblem(h,Vector2(x+505,y+154),job%9,23.)
			h.text(x+550,y+134,WORK[job][0],23,h.gold,h.serif,false,400)
			h.para(x+485,y+204,WORK[job][1],431,19,h.white,28)
			h.para(x+485,y+300,"Anwendungen   %d    /    %s"%[d.life_points[job],"Gemeistert" if power()==4 else "Aufstieg nach %d weiteren Einsätzen"%(4-d.life_points[job]%4)],395,16,h.sub,23)
			if w.d.origin==job:
				button(h,x+480,y+394,462,"Erinnerung anwenden" if d.life_day!=g.s.day else "Morgen wieder bereit","work",d.life_day!=g.s.day)
			else:button(h,x+480,y+394,462,"Als Vorleben wählen","pick",true)
		"guild":
			w.title(h,x,y,"Unter eigenem Banner","Ein Auftrag pro Tag und arbeitsfähigem Mitglied kostet ein Kupfer. Alle behalten ihre Berufe und Ruhezeiten.")
			h.box(x,y+88,962,108,h.panel,Color(COLOR[d.ink]),11)
			var p=Vector2(x+54,y+140)
			h.draw_circle(p,36,Color(COLOR[d.ink],.2))
			h.draw_arc(p,36,0.,TAU,32,Color(COLOR[d.ink]),2.,true)
			g.saga.emblem(h,p,d.ink,20.)
			h.text(x+115,y+105,d.name,24,h.white,h.serif,false,350)
			h.text(x+115,y+151,"%d / 6 Mitglieder   ·   %d Dienste   ·   %s"%[d.roster.size(),d.renown,Coins.short(d.vault)],15,h.sub,h.bold)
			h.btn(x+465,y+119,131,42,"Name","worldbook:name:guild",3,16)
			button(h,x+605,y+119,157,SIGN[d.ink],"ink")
			button(h,x+770,y+119,177,"Kasse +6" if d.founded else "Gründen   ·   12","fund" if d.founded else "found",true)
			for i in 4:button(h,x+i*241,y+213,233,TASK[i],"task:"+str(i),d.task==i)
			h.text(x+6,y+273,"Ertrag   ·   "+PAY[d.task]+"   /   Letzte Schicht   ·   "+str(d.paid)+" bezahlt",16,h.green,h.bold)
			h.box(x,y+311,962,100,h.panel,w.EDGE,10)
			var r=w.people.folk[sel]
			button(h,x+12,y+339,45,"‹","person:-1")
			button(h,x+408,y+339,45,"›","person:1")
			h.text(x+78,y+327,w.people.nm(sel),20,h.white,h.bold,false,320)
			h.text(x+78,y+364,r.job+"    /    Vertrauen "+str(r.trust),16,h.sub)
			button(h,x+481,y+339,199,"Lebensweg","visit")
			button(h,x+691,y+339,253,"Entlassen" if sel in d.roster else "Einladen   ·   4 Vertrauen","hire",not sel in d.roster)
			var names=[]
			for i in d.roster:names.append(w.people.folk[i].name)
			h.text(x+4,y+429,"Mitglieder   ·   "+(", ".join(names) if names.size() else "Noch keine"),16,h.white,h.bold,false,614)
			h.text(x+4,y+463,"Bündnis ab 12 Diensten und Rosenfreundschaft   ·   +1 Arbeitskraft",15,h.sub)
			button(h,x+670,y+437,292,"Bündnis lösen" if d.ally else "Bündnis mit den Rosen","ally")
		"research":lab(h,x,y)
		"army":
			w.title(h,x,y,"Wenn Knochen sich erinnern","Untote helfen in der Stadt, sobald dein Totenheer Einheiten hat. Am Morgen endet die Schicht.")
			var n=workers()
			for i in 5:button(h,x,y+92+i*56,284,DUTY[i],"duty:"+str(i),i==d.duty)
			button(h,x,y+397,284,"Zum Totenheer","legion",true)
			h.box(x+305,y+92,657,384,h.panel,w.EDGE,13)
			h.text(x+330,y+113,d.bones,24,h.gold,h.serif,false,372)
			h.btn(x+752,y+107,190,42,"Name ändern","worldbook:name:bones",3,16)
			h.text(x+333,y+170,"Bereit   %d von %d    /    Kraft   %d    /    Schichten   %d"%[n,g.legion.count(),strength(),d.days],17,h.white,h.bold)
			h.para(x+333,y+217,PURPOSE[d.duty],590,17,h.sub,22)
			h.para(x+333,y+276,TALE[chapter()] if d.days else "Im alten Speicher klappert es. Nach der ersten Schicht lernst du die Stimme kennen.",584,18,h.gold,26)
			h.text(x+333,y+364,"Zusätzliche Kraft durch eine im Labor entwickelte Formel",16,h.sub)
			button(h,x+333,y+403,594,"Formel übertragen   ·   Laborplatz "+str(slot+1) if d.learned<0 else "Formel gelernt   ·   +1 Kraft","link")
func lab(h,x,y):
	w.title(h,x,y,"Dein Zauberlabor","Wähle vier gelernte Bausteine und ein Siegel. Jede neue Formel kostet drei Notizen. Auf Q steigt sie durch Übung.")
	for i in 6:
		button(h,x+i*161,y+80,151,"Platz "+str(i+1)+("   •" if not d.pages[i].is_empty() else ""),"slot:"+str(i),i==slot)
	var f=d.pages[slot]
	for i in 4:
		var b=y+146+i*58
		var j=d.draft[i]
		button(h,x,b,46,"‹","draft:"+str(i)+":-1")
		button(h,x+430,b,46,"›","draft:"+str(i)+":1")
		h.text(x+62,b+10,h.titles[i],16,h.sub,h.body,false,134)
		h.text(x+199,b+10,g.battle.SK[i][j][0],16,h.white if j in g.s.known[i] else Color("f49e8c"),h.bold,false,225)
	button(h,x,y+384,46,"‹","seal:-1")
	button(h,x+430,y+384,46,"›","seal:1")
	h.text(x+62,y+394,"Siegel",16,h.sub)
	h.text(x+199,y+394,SEAL[d.sig],16,h.gold,h.bold)
	h.para(x+3,y+446,SEAL_DESC[d.sig],469,16,h.sub,23)
	h.box(x+498,y+142,464,369,h.panel,w.EDGE,12)
	h.text(x+518,y+154,"Leerer Platz" if f.is_empty() else f.title,22,h.white,h.serif,false,395)
	h.text(x+518,y+196,"Notizen   "+str(d.notes)+"    /    Lernpunkte   "+str(g.s.lp),16,h.gold,h.bold)
	button(h,x+517,y+233,202,"Von Q kopieren","copy")
	button(h,x+730,y+233,215,"1 Punkt → 3 Notizen","notes")
	button(h,x+517,y+284,428,"Ersetzen bestätigen" if quill==slot else "Formel schreiben und anlegen","write",true)
	if f.is_empty():
		h.para(x+517,y+351,"Rot markierte Teile kannst du unter K lernen. Notizen bekommst du auch vom Weltenbruch und der Gilde.",409,16,h.sub,24)
	else:
		h.btn(x+517,y+339,202,42,"Benennen","worldbook:name:spell",3,16)
		button(h,x+730,y+339,215,"Q ablegen" if d.active==slot and not current().is_empty() else "Auf Q legen","off" if d.active==slot and not current().is_empty() else "equip")
		button(h,x+517,y+392,428,"Der Gilde beibringen","teach")
		h.text(x+518,y+450,"%s   ·   Stufe %d   ·   %d Einsätze"%[SEAL[f.seal],1+mini(5,f.uses/25),f.uses],16,h.sub,h.bold)
