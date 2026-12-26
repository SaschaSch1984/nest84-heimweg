extends RefCounted
## Physical commissions. A saved slip is a pending promise, never a second purse.
const Coins=preload("res://coins810.gd")
const Wallet=preload("res://wallet810.gd")
const WAIT=25
const ORDERS=[
	["Achsen für den Westkai","Am Westkai wackeln die Räder der Lastkarren. Richte bei Silja die Achsstifte für die nächste Fahrt.","Achsstifte richten"],
	["Segeltuch für die Fähre","An der Flussfähre reißt die Naht. Verstärke mit Elske die Kanten der neuen Segel.","Segeltuch säumen"],
	["Siegel für die Post","Die Kuriere brauchen haltbare Siegel. Präge bei Silja die Sonne von Aurecanto in die Plättchen.","Siegel prägen"],
	["Leichteres Gepäck","Die Heiler reisen über den Pass. Falte am Runentisch die Innenfächer ihrer Arzneitaschen.","Taschen falten"],
	["Lichter im Nebel","Bei schlechtem Wetter ist das Ufer kaum zu erkennen. Lade am Runentisch die Steine der Laternen auf.","Leuchtsteine laden"],
	["Salbe für die Wache","Ein langer Marsch steht bevor. Verrühre bei Mirael Ringelblumen und Wachs für die Wachen.","Salbe anrühren"]]
const PLACES=["Silja in der Schmiede","Elske am Seidenmarkt","Silja in der Schmiede","Lev oder Runentisch in der Schmiede","Lev oder Runentisch in der Schmiede","Mirael am Gärtnerhof"]
const WARM=Color("f4d396")
const BLUE=Color("152f3d")
var g
var book:Dictionary
var selected:=0
var budget:=false
var note:=""
var confirm:=false

func setup(game):
	g=game
	budget=false
	confirm=false
	note=""
	book={"v":1,"paid":[0,0,0,0,0,0],"wins":0,"total":0,"slip":{}}
	var old=g.s.get("economy816",{})
	if old is Dictionary and old.get("v")==1:
		var list=old.get("paid",[])
		if list is Array and list.size()==6:
			for j in 6:
				if list[j] is int:book.paid[j]=clampi(list[j],0,g.s.day)
		for k in ["wins","total"]:
			if old.get(k) is int:book[k]=maxi(0,old[k])
		var slip=old.get("slip",{})
		if slip is Dictionary and _sound(slip):
			book.slip={"job":slip.job,"level":slip.level,"day":slip.day,"start":float(slip.start),"sealed":slip.sealed}
	g.s.economy816=book
	selected=book.slip.get("job",demand())

func _sound(t:Dictionary)->bool:
	for k in ["job","level","day"]:
		if not t.get(k) is int:return false
	if t.job not in range(6) or t.level not in range(11) or t.day<1 or t.day>g.s.day or t.day<=book.paid[t.job]:return false
	if not t.get("sealed") is bool or typeof(t.get("start")) not in [TYPE_FLOAT,TYPE_INT]:return false
	return is_finite(t.start) and t.start>=0.0 and t.start<=g.playtime

func demand()->int:return posmod(g.s.day-1,6)
func job()->int:return book.slip.get("job",-1)
func desk()->bool:
	return (g.room=="" or g.room=="gilde") and g.inv.work.near("mira")
func bench(j:int)->bool:
	if j<0 or j>=6 or not g.inv.work.allowed(j):return false
	# These public orders belong to the city. Portable and private benches do not sign for it.
	if g.room=="schmiede":return true
	return g.room=="" and j in [1,3,4,5]
func destination(j:int)->String:
	if j in [0,2]:return "smith" if g.room=="schmiede" else "schmiede"
	return g.inv.work.OUTSIDE[j]
func busy()->bool:return not g.started or g.loading or g.is_switching or g.saving or g.reward_depth>0 or g.academy.trial() or g.dungeon()
func wage(j:int,lv:int,day:int)->int:
	# Books keep increasing after rank F. Only proven commissions unlock the larger batches.
	var base=300+35*lv*lv+mini(book.wins,30)*100
	return base+base/4 if posmod(day-1,6)==j else base
func quote(j:int)->int:
	if job()==j:return wage(j,book.slip.level,book.slip.day)
	return wage(j,g.beruf.level(j),g.s.day)
func left()->int:
	if job()<0:return 0
	return maxi(0,ceili(book.slip.start+WAIT-g.playtime))

func _commit(previous:Dictionary)->bool:
	if g.save_game():return true
	book=previous
	g.s.economy816=book
	note="Speichern fehlgeschlagen. Der alte Stand bleibt erhalten."
	return false

func accept_order(j:int):
	if j not in range(6) or job()!=-1 or not desk() or not g.s.talked or book.paid[j]>=g.s.day:return
	var old=book.duplicate(true)
	book.slip={"job":j,"start":g.playtime,"sealed":false,"level":g.beruf.level(j),"day":g.s.day}
	if _commit(old):note="Auftrag angenommen. Material und Werkzeug liegen bereit."

func seal():
	var j=job()
	if j<0 or book.slip.sealed or not bench(j):return
	var old=book.duplicate(true)
	book.slip.sealed=true
	if _commit(old):note="Dein Arbeitszettel ist gestempelt. Mira zahlt dich aus."

func settle():
	var j=job()
	if j<0 or not desk() or not book.slip.sealed or left()>0 or not _sound(book.slip):return
	var amount=quote(j)
	var s=g.s
	if not s.coins is int or s.coins<0 or s.coins>Coins.LIMIT-amount:
		note="Die Geldbörse ist voll. Dein Zettel bleibt gültig."
		return
	var old=book.duplicate(true)
	var earlier=s.trade[j]
	var focus=s.specialty[j]
	book.paid[j]=s.day
	book.wins=mini(10000000,book.wins+1)
	book.total=mini(Coins.LIMIT-amount,book.total)+amount
	book.slip={}
	s.coins+=amount
	if earlier<10:g.inv.trade_point(j)
	if not _commit(old):
		s.coins-=amount
		s.trade[j]=earlier
		s.specialty[j]=focus
		g.inv.recount()
		return
	g.snd("loot")
	note="+%s   ·   %s"%[Coins.full(amount),g.inv.JOBS[j]]
	if earlier<10:note+="   ·   Stufe %d"%s.trade[j]

func act(h,id:String):
	var cmd=id.get_slice(":",1)
	if cmd=="open":
		if busy():
			g.toast("Nach deiner Rückkehr kannst du die Gildenarbeit einsehen.")
			return
		selected=job() if job()>=0 else demand()
		budget=false
		confirm=false
		note=""
		g.show_screen("economy816")
		return
	if busy() or g.menu!="economy816":return
	note=""
	var k=id.get_slice(":",2)
	var j=k.to_int() if k.is_valid_int() else -1
	if cmd=="drop" and confirm and job()==selected and selected==j and desk():
		var old=book.duplicate(true)
		book.slip={}
		if _commit(old):note="Der Auftrag ging ohne Lohn zurück an die Gilde."
	confirm=false
	match cmd:
		"budget":budget=not budget
		"select":
			if j in range(6):selected=j
		"sign":
			if not budget and selected==j:accept_order(j)
		"seal":
			if not budget and selected==j and job()==j:seal()
		"settle":
			if not budget and selected==j and job()==j:settle()
		"cancel":confirm=job()==selected and selected==j and desk()
		"desk":g.walk_to("mira")
		"bench":
			if job()==selected and selected==j and not book.slip.sealed:
				var where=destination(j)
				g.walk_to(where)
				if where=="schmiede":g.toast("Betritt die Schmiede und sprich mit Silja.")
		"market":g.company.open(2)
		"home":g.company.open(1)
	h.queue_redraw()

func draw(h):
	var p=h.pane("Gildenarbeit","Tag %d   /   %s   /   %d Werkaufträge erledigt"%[g.s.day,Coins.full(g.s.coins),book.wins])
	var x:float=p.x
	var y:float=p.y
	h.btn(x+731,y-98,247,48,"Werkaufträge" if budget else "Haushaltsbuch","economy816:budget",3,18)
	if budget:
		_household(h,x,y)
		return
	var j=selected
	for i in 6:
		var top=y+i*74
		var c=g.beruf.TONES[i]
		var hover=h.keyrect(x,top,343,66,"economy816:select:"+str(i))
		h.box(x,top,343,66,h.tint if hover or i==j else BLUE,c if i==j else h.edge,9,2 if i==j else 1)
		g.beruf._icon(h,Vector2(x+35,top+33),i,c)
		h.text(x+72,top+8,g.inv.JOBS[i],19,h.white,h.bold,false,215)
		var status="Angenommen" if i==job() else "Heute erledigt" if book.paid[i]>=g.s.day else "Gefragt   +25 %" if i==demand() else "Verfügbar"
		h.text(x+72,top+35,status,16,h.gold if i==demand() or i==job() else h.sub,h.body,false,151)
		h.text(x+276,top+34,Coins.short(quote(i)),17,c,h.bold,true,118)
	x+=369
	var active=job()==j
	var order=ORDERS[j]
	var lv=book.slip.level if active else g.beruf.level(j)
	var day=book.slip.day if active else g.s.day
	h.text(x,y,order[0],28,h.white,h.serif,false,689)
	h.text(x,y+42,PLACES[j],18,g.beruf.TONES[j],h.bold,false,690)
	h.para(x,y+78,order[1],683,19,h.sub,26)
	h.box(x,y+147,689,93,Color("263133"),Color("83633d"),10)
	Wallet.emblem(h,Vector2(x+43,y+193),26,Coins.metal(quote(j)))
	h.text(x+89,y+159,"Lohn    ·    "+Coins.full(quote(j)),23,WARM,h.bold,false,583)
	var bonus="   +25 % Tagesbedarf" if posmod(day-1,6)==j else ""
	h.text(x+89,y+200,"Fachstufe %d   /   Erfahrung %d von 30%s"%[lv,mini(book.wins,30),bonus],16,h.sub,h.body,false,587)
	var details="Bei Mira gibt es pro Beruf und Tag einen Auftrag. Werkzeug und Material stellt die Werkstatt. Auch auf Rang F kannst du anfangen."
	var primary="Zu Mira"
	var id="desk"
	var secondary=""
	if active:
		if book.slip.sealed:
			details="Der Zettel trägt das Siegel der Werkstatt. Hol deinen vereinbarten Lohn und Berufserfahrung persönlich bei Mira ab."
			if desk():
				id="settle" if left()==0 else ""
				primary="Lohn abholen" if left()==0 else "Noch %d s Spielzeit"%left()
		else:
			details="Geh zum Arbeitsplatz und lass den Auftrag dort abstempeln. Öffne dort die Gildenarbeit über das Gespräch oder mit Strg + P."
			if bench(j):
				primary=order[2]
				id="seal"
			else:
				primary="Zu Lev" if j in [3,4] and g.room!="schmiede" else g.inv.work.ROAD[j]
				id="bench"
		if desk():secondary="Abbrechen"
	elif job()>=0:
		details="Du hast schon einen Auftrag angenommen. Schließe ihn ab oder gib ihn bei Mira zurück."
		id="select"
		primary="Laufender Auftrag"
	elif book.paid[j]>=g.s.day:
		details="Dein Lohn für dieses Gewerbe ist schon abgerechnet. Morgen gibt es neue Arbeit. Die anderen Gewerke bleiben heute offen."
		id=""
		primary="Heute erledigt"
	elif desk() and g.s.talked:
		id="sign"
		primary="Auftrag annehmen"
	elif desk():
		details="Melde dich zuerst bei Mira an. Sprich sie mit E an, dann zeigt sie dir die Aufträge."
		id=""
		primary="Erst mit Mira sprechen"
	if confirm:
		details="Gibst du den Zettel zurück, verfällt dein Anspruch auf den Lohn. Der Abbruch kostet dich nichts."
		id="drop"
		primary="Ohne Lohn zurückgeben"
		secondary="Behalten"
	h.para(x,y+258,details,678,19,h.white,26)
	h.text(x,y+346,"Nur laufende Spielzeit zählt. Schließe das Menü." if active and left()>0 else "Lohn nach dem Werkstattsiegel und mindestens 25 Sekunden Spielzeit.",16,h.sub,h.body,false,685)
	h.bar(x,y+377,689,6,1.-left()/float(WAIT) if active else 0.,h.green)
	h.text(x,y+403,note if note!="" else ("Noch %d s    /    Kalender und Menüs zählen nicht."%left() if active and left()>0 else "Der vereinbarte Lohn bleibt auch nach dem Tageswechsel gültig."),16,h.gold,h.bold,false,686)
	if job()>=0 or id!="desk":
		h.btn(p.x,y+452,343,48,"Zum laufenden Auftrag" if job()>=0 else "Zu Mira","economy816:select:"+str(job()) if job()>=0 else "economy816:desk",3,17)
	h.btn(x,y+452,454 if secondary!="" else 689,48,primary,"economy816:"+id+":"+str(job() if id=="select" else j) if id!="" else "",2 if confirm else 1,18)
	if secondary!="":h.btn(x+468,y+452,221,48,secondary,("economy816:select:" if confirm else "economy816:cancel:")+str(j),3,16)

func _household(h,x,y):
	var s=g.s
	h.text(x,y,"Wohnen in Aurecanto",25,h.white,h.serif)
	h.text(x+559,y,"Wochenmarkt",25,h.white,h.serif)
	var rows=[["Taverne  ·  8 Stunden",6],["Schlafplatz  ·  30 Tage",120],["Stadthaus  ·  7 Tage",700],["Stadthaus  ·  30 Tage",3000],["Stadthaus kaufen",g.atlas.HOUSE_PRICE],["Landgut nach Hauskauf",Coins.ESTATE]]
	var rates=g.company.rates()
	var offers=["Erz kaufen","Erz verkaufen","Korn verkaufen","Eier verkaufen","Tagesproviant kaufen","Heiltrank kaufen"]
	for i in 6:
		var yy=y+49+i*47
		for side in 2:
			var xx=x+559*side
			var amount=rows[i][1] if side==0 else rates[i]
			h.box(xx,yy,500,40,BLUE,h.edge,5)
			h.text(xx+13,yy+9,rows[i][0] if side==0 else offers[i],17,h.white,h.body,false,289)
			h.text(xx+391,yy+9,Coins.full(amount),17,h.gold,h.bold,true,203)
	h.text(x,y+342,"Bei Einzug ins Stadthaus kommen 7 Silber Kaution hinzu.",17,h.sub,h.body,false,524)
	h.text(x+559,y+342,"Jorin handelt am Markt. Die Preise gelten heute.",17,h.sub,h.body,false,507)
	h.text(x,y+390,"Gesamtlohn aus Werkaufträgen   ·   "+Coins.full(book.total),18,h.green,h.bold,false,1057)
	h.btn(x,y+450,500,48,"Wohnen und Landgut","economy816:home",3,17)
	h.btn(x+559,y+450,500,48,"Wochenmarkt","economy816:market",3,17)
