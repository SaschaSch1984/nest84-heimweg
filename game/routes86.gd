extends RefCounted
const Coins=preload("res://coins810.gd")
## The atlas describes the wider world. Only registered valley destinations can be booked.
var g
var d={}
var lore={}
const MAP=preload("res://regions86.png")
const AREAS=[Rect2(.32,.27,.39,.39),Rect2(.03,.03,.40,.22),Rect2(.03,.32,.25,.41),Rect2(.65,.05,.31,.29),Rect2(.72,.44,.25,.43),Rect2(.25,.70,.46,.25)]
const MODES=["Wegstein","Kutschenpass","Rosen-Fahrpass","Bootspost","Eskorte"]
const POST=["Gildenbote","Handelszug","Gefährte"]
const NELA=Vector2(-74.5,4)
var dest="haven"
var atlas_id=0
var seat=0
var section=0
var law=0
var mode=0
var route_page=1
var report=""
var plan=[]
var interval=0.
func init_save():
	if lore.is_empty():lore=JSON.parse_string(FileAccess.get_file_as_string("res://realms86.json"))
	g.s.merge({"routes86":{}})
	d=g.s.routes86
	d.merge({"parcel":{},"sent":0,"report":"Hier erscheint der nächste Reisebericht.","visits":0,"aid":0,"bridge":0,"case":0,"due":0,"choice":0,"salary":0})
	dest="haven"
	route_page=1
	mode=0
	section=0
	report=""
	atlas_id=0
	seat=0
	law=0
func clear():
	plan.clear()
func spawn():
	if g.room=="gilde":g.new_npc("arch86",Vector2(-4,3),"","Gildenarchiv")
	if g.room=="":g.new_npc("nela86",NELA,"woman","Nela  ·  Schreiberin")
func dayhour():return g.s.day*24.+g.s.hour
func stamp(t):
	var m=roundi(t*60)
	return "Tag %d · %02d:%02d"%[m/1440,(m/60)%24,m%60]
func duration(h):return str(h).trim_suffix(".0").replace(".",",")+" Std."
func dawn():
	if d.is_empty():return
	g.realms.tick(0.)
	if d.case==2 and g.s.day>=d.due:
		d.case=3
		g.worldbook.record("Ein Brief am Westkai","Nela hat ihre Belege verglichen. Sie bittet dich, allein zum Kai zu kommen.")
	if d.case==5 and g.s.day>=d.due:
		d.case=6
		g.worldbook.d.supply=mini(12,g.worldbook.d.supply+2)
		g.worldbook.record("Nelas letzter Arbeitstag","Die Liste ist fertig, der Lohn bezahlt. Nela bleibt eine freie Schreiberin am Kai.")
	mail()
func tick(dt):
	interval-=dt
	if interval<0.:
		interval=1.
		mail()
func mail():
	if d.parcel.is_empty() or dayhour()<d.parcel.when:return
	var job=d.parcel
	d.parcel={}
	g.s.coins+=job.pay
	d.report=job.agent+" aus "+town(job.k)+"   ·   "+stamp(job.when)+"   ·   "+("Verzögerung "+duration(job.delay) if job.delay>0 else "Pünktlich")+"   ·   +%s"%Coins.full(job.pay)
	g.worldbook.record("Der Frachtbrief ist da",d.report)
	if job.kind==1:g.worldbook.d.supply=mini(12,g.worldbook.d.supply+1)
	if job.kind==2:g.s.mate_xp[job.ally]+=18
	if g.started and g.menu=="":g.toast(d.report)

func towns():return ["start"]+g.world86.PLACES.keys().slice(0,4)+g.landscape.SITES.keys()+g.world86.PLACES.keys().slice(4)
func town(k):
	if k=="start":return "Südweg"
	if k in g.landscape.SITES:return g.landscape.SITE_NAMES[k]
	return g.world86.PLACES[k][1]
func at(k):
	if k=="start":return g.START
	if k in g.landscape.SITES:return g.landscape.SITES[k]
	return g.world86.PLACES[k][0]
func open(k="haven"):
	if not k in towns():k="haven"
	dest=k
	report=""
	route_page=0 if dest=="start" or dest in g.world86.DISTRICTS else 1 if dest in g.landscape.SITES else 2
	mode=0
	g.worldbook.open("routes")
func duration_to(k,i):
	if i>3:return g.life86.duration()
	if i==3:return 1.
	return maxf(1.,ceilf(g.a.distance_to(at(k))/(235. if i==2 else 112.)))
func ready(i):
	if g.room!="":return "Geh zuerst ins Freie."
	if g.moped.riding() and i>0:return "Steig zuerst ab."
	if i==0:return ""
	if g.battle._nearest(g.a,13.)!=null:return "Im Kampf gesperrt."
	if g.a.distance_to(at(dest))<4.:return "Ziel erreicht."
	if i>=4:
		if dest!="haven":return "Nur nach Seenwacht."
		if not g.wild86.safe(g.a):return "Abfahrt in der Stadt."
		if not g.life86.running():return "Linie im Aufbau."
		if not g.life86.fare():return "Gewitter am Kai."
		if i==4 and g.s.coins<g.life86.fare():return "Zu wenig Kupfer."
		if i==5 and not g.life86.can_escort():return "Erst morgen wieder."
		return ""
	if not dest in g.s.ways:return "Erst vor Ort mit E entdecken."
	if i==2 and not g.s.carriage:return "Pass unter P erhältlich."
	if i==3 and not (g.s.manapass and g.s.rose==1):return "Pass und Rosenfreundschaft."
	return ""
func ride(i):
	if i<0 or i>5:return
	report=ready(i)
	if report!="":return
	if i==0:
		g.walk_to(dest)
		return
	var hours=duration_to(dest,i)
	if i<=2 and hours>=3. and d.bridge<g.s.day and (g.s.weather in [1,3] or d.visits%3==0):
		plan=[dest,i,hours]
		g.story.dialog("Der gebrochene Wagen","Am Damm ist ein Getreidewagen quergerutscht. Die Post wartet hinter ihm. Du kannst den Weg räumen, den Umweg nehmen oder dich durch die Lücke zwängen.",[["Helfen  ·  +1 Std. und 30 EP","routes86:event:1"],["Umweg  ·  +2 Std.","routes86:event:2"],["Weiterfahren","routes86:event:3"],["Umkehren","routes86:to:"+dest]],town(dest)+"    /    Auf der Straße")
		return
	arrive(i,hours,0)
func arrive(i,hours,choice):
	if ready(i)!="":return
	if i>=4 and not g.life86.book(i==5):return
	if choice==1:
		d.bridge=g.s.day+3
		d.aid+=1
		g.gain(30,0)
		g.worldbook.d.bread=mini(60,g.worldbook.d.bread+4)
		g.worldbook.record("Freie Fahrt am Damm","Vier Brote für die Stadt. Bis einschließlich Tag %d ist die Strecke frei."%d.bridge)
	elif choice==3:g.worldbook.d.bread=maxi(0,g.worldbook.d.bread-2)
	d.visits+=1
	g.clockwork.advance(hours+choice if choice in [1,2] else hours)
	mail()
	if i>3 and dest not in g.s.ways:g.s.ways.append(dest)
	g.worldbook.record("Ankunft in "+town(dest),MODES[i-1]+"   ·   "+stamp(dayhour()))
	var target=at(dest)
	if dest in g.npcs:target=g.npcs[dest].p
	g.transition("",target+Vector2(0,1.5),dest)
	g.toast(town(dest)+"   ·   "+MODES[i-1]+"   ·   "+stamp(dayhour()))

func standby():
	for id in g.s.friends:
		if id not in g.s.team:return id
	return -1
func occupied(id):return not d.is_empty() and not d.parcel.is_empty() and d.parcel.ally==id
func send(i):
	if i not in range(3) or not d.parcel.is_empty():return
	var ally=standby() if i==2 else -1
	var cost=[4,12,2][i]
	if dest not in g.s.ways or dest=="start":report="Wähle einen entdeckten Wegstein außerhalb des Südwegs."
	elif g.s.coins<cost:report="Dafür fehlt dir Kupfer."
	elif i==2 and ally==-1:report="Ein angeworbener Freund muss in der Stadt bleiben."
	else:
		var delay=0. if d.bridge>=g.s.day else [0.,1.,2.,4.,0.][g.s.weather]
		var hours=maxf(2.,ceilf(g.START.distance_to(at(dest))/[100.,70.,130.][i]))
		var who=POST[i] if ally<0 else g.company.PEOPLE[ally]
		d.parcel={"agent":who,"k":dest,"ally":ally,"kind":i,"when":dayhour()+hours+delay,"delay":delay,"pay":cost+[3,8,2][i]}
		g.s.coins-=cost
		d.sent+=1
		g.worldbook.record("Am Südweg aufgebrochen",who+" bringt einen Frachtbrief nach "+town(dest)+".")
		report="Auftrag angenommen."
		g.save_game()
func interact(k):
	if k=="arch86" and g.room=="gilde":
		if not archive():g.story.dialog("Gildenarchiv","Zwischen den Frachtbriefen liegt das Verzeichnis der Freilassungen. Abschriften werden nur mit Einverständnis ausgegeben.",[["Siegelrecht","worldbook:laws"],["Gildenbriefe","realms:news"],["Zurück","close"]],"Archiv")
		return true
	if k!="nela86":return false
	meet()
	return true
func by_nela():return g.room=="" and "nela86" in g.npcs and g.a.distance_to(g.npcs.nela86.p)<3.15
func meet():
	var line=""
	var actions=[["Bis später","close"]]
	match d.case:
		0:
			line="„Meine Papiere sagen, ich sei frei. Wenn der alte Händler mir etwas befiehlt, brennt die Hand trotzdem. Du kannst mir zuhören. Aber bitte ruf ihn nicht her.“"
			actions.push_front(["Privat zuhören","routes86:case:1"])
		1:
			line="„Ich möchte das Siegel lösen lassen. Im Gildenarchiv liegt die Verzichtserklärung. Holst du mir eine Abschrift? Ich entscheide dann weiter.“"
			actions.push_front(["Zum Gildenarchiv","walk:gilde"])
		2:line="„Danke für die Abschrift. Heute brauche ich Ruhe. Komm morgen wieder.“"
		3:
			line="„Ich bin sicher. Die Heilerin hat Zeit, das Siegel zu lösen. Für die Kosten kann ich auf den Fonds warten oder du hilfst mir heute.“"
			actions=[["Behandlung stiften  ·  15 Kupfer","routes86:case:3"],["Beim Fonds vorsprechen  ·  3 Std.","routes86:case:4"],["Mehr Zeit lassen","close"]]
		4:
			line="„Die Hand ist still. Ich möchte wieder arbeiten. Für 12 Kupfer schreibe ich euch zwei Tage lang Listen. Ich kann jederzeit aufhören.“"
			actions=[["12 Kupfer vorab zahlen","routes86:case:5"],["Glück wünschen","routes86:case:6"],["Später","close"]]
		5:line="„Die zweite Liste ist fast fertig. Morgen liefere ich sie selbst ab.“"
		_:line="„Ich schreibe heute für eine Kapitänin. Wenn du noch einen Brief hast, leg ihn da drüben auf den Stapel.“"
	if actions.size()<3 and not g.charts.has_sheet(1):actions.insert(actions.size()-1,["Zum Schreibstand  ·  Stadtplan","charts816:book:city"])
	g.story.dialog("Nela am Westkai",line,actions,"Die Hand aus Tinte    /    Siegelrecht")
func archive():
	if d.case!=1 or g.room!="gilde":return false
	d.case=2
	d.due=g.s.day+1
	g.worldbook.record("Die Hand aus Tinte","Die Abschrift erreicht Nela mit der Abendpost. Morgen ist sie wieder am Westkai.")
	g.save_game()
	g.story.dialog("Gildenarchiv","Du gibst die Abschrift in einem versiegelten Umschlag für Nela auf. Am nächsten Tag erwartet sie dich am Westkai.",[["Zum Ausgang","walk:leave"],["Weiter","close"]],"Die Hand aus Tinte")
	return true
func choose(i):
	if not by_nela():return
	if i==1 and d.case==0:d.case=1
	elif i in [3,4] and d.case==3:
		if i==3:
			if g.s.coins<15:
				g.toast("Dir fehlen Kupfer. Der Fonds hilft ebenfalls.")
				return
			g.s.coins-=15
		else:g.clockwork.advance(3.)
		d.case=4
		g.worldbook.record("Nela bestimmt selbst","Auf Nelas Bitte wurde das Siegel gelöst. Über ihre Arbeit entscheidet sie getrennt davon.")
		g.gain(55,0,1)
	elif i in [5,6] and d.case==4:
		if i==5:
			if g.s.coins<12:
				g.toast("Dafür fehlen dir Kupfer.")
				return
			g.s.coins-=12
			d.salary=12
			d.due=g.s.day+2
		d.case=i
	else:return
	g.save_game()
	meet()

func act(id):
	var op=id.get_slice(":",0)
	var k=id.get_slice(":",1)
	var j=int(k)
	match op:
		"to":open(k)
		"ride":ride(j)
		"event":
			if plan.is_empty() or g.menu!="dialog" or plan[0]!=dest or j not in [1,2,3]:return
			var ticket=plan
			plan=[]
			arrive(ticket[1],ticket[2],j)
		"pick":
			if k in towns():
				dest=k
				report=""
		"page":
			route_page=posmod(route_page+j,3)
			dest=towns()[[0,5,13][route_page]]
		"tab":
			mode=j
			report=""
		"send":send(j)
		"map":atlas_id=clampi(j,0,5)
		"seat":seat=clampi(j,0,1)
		"section":section=clampi(j,0,1)
		"law":law=clampi(j,0,3)
		"case":choose(j)
		"seek":
			if g.room=="gilde" and d.case==1:g.walk_to("arch86")
			else:g.walk_to("gilde" if d.case==1 else "nela86")
		"quay":g.walk_to("poststeg")

func draw(h,x,y,page):
	match page:
		"atlas":atlas(h,x,y)
		"laws":laws(h,x,y)
		_:travel(h,x,y)
func travel(h,x,y):
	h.text(x,y,"Wege durch das Tal",27,h.white,h.serif)
	for i in 2:h.btn(x+506+230*i,y,223,40,["Selbst reisen","Fracht verschicken"][i],"routes86:tab:"+str(i),1 if mode==i else 3,16)
	var rows=towns()
	h.box(x,y+55,305,457,h.panel,h.edge,10)
	for i in 3:h.btn(x+11+95*i,y+67,91,36,["Stadt","Tal","Ferne"][i],"routes86:page:"+str(i-route_page),1 if route_page==i else 0,15)
	for i in (5 if route_page==0 else 8):
		var k=rows[[0,5,13][route_page]+i]
		var b=y+113+49*i
		var sel=dest==k
		var over=h.keyrect(x+11,b,282,44,"routes86:pick:"+k)
		h.box(x+11,b,282,44,h.tint if sel or over else h.dark,h.gold if sel else h.edge,7)
		h.gem(x+30,b+22,7,h.gold if k in g.s.ways else h.muted.darkened(.48))
		h.text(x+48,b+11,town(k),17,h.white if sel else h.sub,h.bold,false,222)
	var u=x+328
	h.text(u,y+59,town(dest),26,h.gold,h.serif,false,387)
	h.text(x+850,y+67,"ca. %d m Luftlinie"%roundi(g.a.distance_to(at(dest))) if g.room=="" else "Im Gebäude",15,h.sub,h.bold,true)
	if mode==0:
		for i in (6 if dest=="haven" else 4):
			var b=y+103+i*54
			var why=ready(i)
			var line="Automatisch zum Ziel laufen" if i==0 else duration(duration_to(dest,i))+"   ·   "+stamp(dayhour()+duration_to(dest,i))
			if i==4:line+="   ·   %d K"%g.life86.fare()
			if i==5:line+="   ·   +6 K"
			h.box(u,b,636,49,h.panel,h.edge,7)
			h.text(u+12,b+14,["Wegführung","Wegstein","Kutschenpass","Rosen-Fahrpass","Bootspost","Eskorte"][i],16,h.white,h.bold,false,157)
			h.text(u+175,b+14,why if why!="" else line,15,h.sub if why!="" else h.cyan,h.body,false,317)
			h.btn(u+494,b+6,133,37,"Start" if i==0 else "Buchen" if i>3 else "Reisen","routes86:ride:"+str(i) if why=="" else "",1 if why=="" and i==1 else 0,15)
		if dest!="haven":
			h.para(u,y+341,"Goldene Rauten markieren freigeschaltete Wegsteine. Entdecke die übrigen Ziele mit E vor Ort. Während der Reise vergehen Stunden. Die Post und die Stadt arbeiten weiter.",624,16,h.sub,22)
		h.text(u,y+444,"Auen & Lenz   ·   "+g.life86.status(),16,h.gold,h.bold,false,443)
		h.btn(u+463,y+435,173,39,"Paketdienst","worldbook:post",3,16)
		h.text(u,y+487,report if report!="" else "Bei einem Zwischenfall entscheidest du, wie es weitergeht.",15,h.sub,h.body,false,632)
	else:
		h.para(u,y+109,"Gib in Aurecanto einen Frachtbrief auf. Die Gruppe fährt vom Südweg los, während du dein eigenes Abenteuer fortsetzt. Unwetter verzögern die Ankunft.",620,17,h.sub,24)
		for i in 3:
			var b=y+195+i*60
			var label=POST[i]
			if i==2 and standby()>=0:label=g.company.PEOPLE[standby()]
			var cost=[4,12,2][i]
			h.text(u,b+12,label,18,h.white,h.bold,false,165)
			h.text(u+164,b+13,["3 K Gewinn","8 K und 1 Vorrat für die Stadt","2 K und 18 Gefährten-EP"][i],16,h.sub,h.body,false,280)
			h.btn(u+449,b,183,45,"Senden  ·  %d K"%cost,"routes86:send:"+str(i) if d.parcel.is_empty() else "",0,16)
		var status="Keine Sendung unterwegs."
		if not d.parcel.is_empty():status=d.parcel.agent+" nach "+town(d.parcel.k)+"   ·   Ankunft "+stamp(d.parcel.when)
		h.text(u,y+386,status,17,h.cyan,h.bold,false,630)
		h.para(u,y+423,report if report!="" else d.report,630,16,h.sub,22)
		h.btn(u,y+475,277,39,"Berichte in der Chronik","worldbook:log",3,15)
func atlas(h,x,y):
	var w=lore.worlds[atlas_id]
	var realm=w[5][seat]
	var office=lore.offices[atlas_id*2+seat]
	h.text(x,y,"Atlas der Gilde",28,h.gold,h.serif)
	h.text(x+230,y+9,"6 Kontinente   /   12 Reiche und Bünde",16,h.sub,h.bold)
	h.btn(x+617,y,348,39,"Regierungen & Gildenbriefe","realms:seat:"+str(atlas_id*2+seat),3,16)
	for i in 6:h.btn(x+i*161,y+51,155,38,lore.worlds[i][0],"routes86:map:"+str(i),1 if i==atlas_id else 0,16)
	var box=Rect2(x,y+104,484,324)
	h.draw_texture_rect(MAP,box,false)
	for i in 6:
		var a=AREAS[i]
		var pos=box.position+box.size*a.position
		var size=box.size*a.size
		var hover=h.keyrect(pos.x,pos.y,size.x,size.y,"routes86:map:"+str(i))
		if i==atlas_id or hover:h.draw_arc(pos+size*.5,minf(size.x,size.y)*.45,0,TAU,54,Color(1,.82,.5,.75 if hover else .47),2,true)
	h.para(x,y+443,"Der Stern markiert Aurecanto. Bespielbar ist bisher das Tal. Aus allen sechs Kontinenten kommen Karawanen und Nachrichten der Gilden.",479,16,h.sub,22)
	var a=x+506
	h.text(a,y+102,w[0]+"   ·   "+w[1],22,h.white,h.serif,false,466)
	h.para(a,y+138,w[2],458,16,h.cyan,20)
	for i in 2:h.btn(a+229*i,y+186,220,36,str(i+1)+"   "+w[5][i][0],"routes86:seat:"+str(i),1 if seat==i else 3,14)
	h.text(a,y+230,realm[0],20,h.gold,h.bold,false,456)
	h.text(a,y+260,g.realms.ruler(atlas_id*2+seat)+"   ·   "+office[0],16,h.white,h.bold,false,457)
	h.text(a,y+288,realm[2],15,h.sub,h.body,false,465)
	for i in 2:h.btn(a+229*i,y+321,220,35,["Handel & Aufgebot","Recht & Herkunft"][i],"routes86:section:"+str(i),0 if i==section else 3,15)
	if section==0:
		var b=h.para(a,y+368,realm[3]+". "+realm[4],461,15,h.sub,19)
		h.para(a,b+9,office[1],461,15,h.white,19)
	else:
		var law_note=realm[5]
		if atlas_id==0 and seat==0:law_note="Edric und Graustein sind der Spielkanon für den Beginn der Reise. Im Buch bleiben Name und Hauptstadt offen. Die Gilde schlägt eine Siegelregistratur mit Einspruchsrecht vor."
		h.para(a,y+368,law_note,460,16,h.sub,21)
func laws(h,x,y):
	h.text(x,y,"Siegelrecht",28,h.gold,h.serif)
	h.text(x+199,y+9,"Freiheit, Magie und ein Arbeitsvertrag sind drei eigene Entscheidungen.",16,h.sub,h.body)
	for i in 4:h.btn(x+i*241,y+55,234,41,lore.rules[i][0] if i!=3 else "Eine neue Geschichte","routes86:law:"+str(i),1 if i==law else 0,16)
	var entry=lore.rules[law]
	h.box(x,y+115,464,390,h.panel,h.edge,12)
	h.text(x+22,y+135,"AUS DEM BUCH" if law!=3 else "AUSBLICK   /   LICHTKAI",14,h.cyan,h.bold)
	var b=h.para(x+22,y+173,entry[1],423,20,h.white,27)
	b=h.para(x+22,b+16,entry[2],423,17,h.sub,23)
	h.line(x+22,b+13,413)
	h.para(x+22,b+30,entry[3],423,16,h.sub,22)
	var a=x+486
	h.box(a,y+115,478,390,Color("19303b"),h.edge,12)
	h.text(a+23,y+140,"Die Hand aus Tinte",24,h.white,h.serif)
	h.text(a+23,y+180,"NEBENQUEST   /   WESTKAI   /   AURECANTO",14,h.gold,h.bold)
	h.para(a+23,y+217,"Die Schreiberin Nela hat freie Papiere. Ihr magisches Siegel reagiert trotzdem auf Befehle. Wer darf die Akten einsehen und wer trägt die Kosten einer Lösung?",432,17,h.sub,23)
	h.para(a+23,y+342,["Sprich in Ruhe mit Nela am Westkai.","Hol die Abschrift im Gildenarchiv. Drücke in der Gilde noch einmal auf das Ziel unten.","Die Abschrift ist unterwegs. Komm ab Tag %d wieder."%d.due,"Nela erwartet dich. Der Fonds hilft auch ohne eigenes Geld.","Frage Nela nach ihren Plänen.","Nela arbeitet bis Tag %d für die Stadt."%d.due,"Abgeschlossen. Nela schreibt nun auf eigene Rechnung."][d.case],426,17,h.cyan,23)
	h.btn(a+22,y+430,430,51,"Zur Gilde" if d.case==1 and g.room!="gilde" else "Zum Archiv" if d.case==1 else "Zu Nela am Westkai","routes86:seek",1,17)
