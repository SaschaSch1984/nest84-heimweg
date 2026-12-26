extends RefCounted
var g
var c
const LIST=[
 ["Feuertornado",1050,1380,1,25,11.,"Eine brennende Windhose zieht fünfmal nahe Gegner zu sich und setzt sie in Brand."],
 ["Donnerwolf",105,1081,3,28,12.,"Ruft einen Donnerwolf. Seine Bisse lassen Blitze überspringen."],
 ["Knochenfeuerkrieger",525,420,1,31,16.,"Ein gerüsteter Untoter entfesselt Drachenfeuer auf die Gegner in seiner Nähe."],
 ["Dimensionsschnitt",1095,15,14,19,7.,"Spring hinter dein Ziel. Drei Raumklingen schneiden durch den Weg und den Landepunkt."],
 ["Heilender Sternenregen",630,210,2,24,12.,"Sechs Lichtpfeile treffen Ziele im Kreis. Jeder Einschlag heilt dich um 4 % Leben."],
 ["Zeitbombe",1065,945,6,25,13.,"Hält Feinde im Zeitfeld fest und detoniert nach 2,5 Sekunden."],
 ["Dimensionsarsenal",-1,210,12,22,10.,"Ein Riss verschießt Kristallspeere. Alle zehn Stufen deiner Itembox kommt ein Speer hinzu."],
 ["Blutrosen",720,1365,7,30,17.,"Dornen ranken durch fünf Blütenkreise. Jede getroffene Kreatur spendet dir Leben."]]
const WORK=[
 ["Glutstahl","Schmieden + Feuerball","Sengendes Schwert","Normale Waffentreffer setzen das Ziel für drei Sekunden in Brand.",0,1050],
 ["Runenfassung","Goldschmieden + Verzaubern","Runenring","Schmiede einen schmalen Ring mit einer Verzauberung deiner Wahl.",2,-1],
 ["Faltensaum","Schneidern + Raummagie","Raumhemd","Das angelegte Hemd schafft 24 zusätzliche Plätze im Gepäck.",1,-1],
 ["Seelenextrakt","Alchemie + Knochenrotte","Seelenessenz","Die nächsten zwölf Grimoire-Künste geben je 5 Mana und 6 Leben zurück.",5,525],
 ["Kräuterküche","Koch + Heilung","Sonnenbrühe","Regeneriere für fünf Spielminuten alle 2 s Leben und Mana. Jede Kücheneinheit erhöht die Heilung.",6,630],
 ["Rudelleder","Lederverarbeitung + Jagd","Bestienharnisch","Deine gerufenen Gefährten aus dem Grimoire verursachen dauerhaft 25 % mehr Schaden.",7,1470]]
const EXTRA=["Koch","Lederverarbeitung"]
const RINGS=["Klinge   +4 Angriff","Funke   +5 % Magie","Quelle   +12 Leben"]
var field=[]
var regentime=0.
var ring=0
func rows():
	var out=[]
	for a in LIST:
		out.append({"name":a[0],"tag":"Fusion","element":a[3],"mp":a[4],"cd":a[5],"desc":a[6]})
	return out
func clear():
	field.clear()
	regentime=0.
func beast_scale():
	return 1.25 if c.state.get("crafted",{}).get("beast",false) else 1.
func on_cast(_id):
	var d=c.state.crafted
	if not c.trial() and d.get("soul",0)>0:
		d.soul-=1
		g.battle._heal(6.)
		g.s.mp=minf(g.maxmp(),g.s.mp+5.)
func ingredient(i,n):
	var id=LIST[i][n]
	return "Itembox" if id==-1 else c.name_of(id)
func has_part(i,n):
	var id=LIST[i][n]
	return g.s.box_lv>0 if id==-1 else c.in_book(id)
func ready(i):return has_part(i,1) and has_part(i,2)
func discover(i):
	if c.trial():return "Im Übungssaal sind alle Fusionen testweise frei."
	if c.in_book(1680+i):return "Schon im Grimoire."
	if not ready(i):return "Du brauchst beide Zutaten. Beim Verbinden bleiben sie erhalten."
	c.grant(1680+i)
	g.snd("level")
	g.save_game()
	return LIST[i][0]+" ist jetzt im Grimoire."
func knowledge(i):
	var r=WORK[i]
	if r[4]<6 and g.beruf.level(r[4])<1:return "Lerne "+g.inv.JOBS[r[4]]+" unter Z."
	if i==1 and g.beruf.level(4)<1:return "Lerne Verzaubern unter Z."
	if i==2 and g.beruf.level(3)<1:return "Lerne Raummagie unter Z."
	if r[5]>=0 and not c.in_book(r[5]):return "Lerne "+c.name_of(r[5])+" als "+c.lineage(r[5])+"."
	return ""
func fee(i):
	var d=c.state.crafted
	if i>=4 and d.get(i,0)==0:return [0,0]
	return [[3,24],[2,15],[3,30],[1,12],[0,10],[2,25]][i]
func done(i):
	if i==0:return g.inv.have(g.inv.ritter+1)>0
	if i==2:return g.inv.have(g.inv.ritter+2)>0
	return i==5 and c.state.crafted.get("beast",false)
func craft(i):
	if c.trial():return "Verlasse zuerst den Übungssaal."
	if i not in range(WORK.size()):return "Bauplan fehlt."
	var job=g.inv.work.FUSION[i]
	if not g.inv.work.allowed(job):return g.inv.work.hint(job)
	if done(i):return "Schon hergestellt."
	var d=c.state.crafted
	if i>=4 and d.get(i,0)==0:
		d[i]=1
		g.save_game()
		return EXTRA[i-4]+" gelernt. Kombiniere jetzt beide Kenntnisse."
	var reason=knowledge(i)
	if reason!="":return reason
	var cost=fee(i)
	if g.s.coins<cost[1] or g.inv.ore_total()<cost[0]:return "Erz oder Kupfer fehlt."
	g.s.coins-=cost[1]
	if cost[0]:g.inv.use_ore(cost[0])
	var a=g.inv
	var msg=WORK[i][2]+"   ·   "
	match i:
		0,2:
			a.award(a.ritter+1 if i==0 else a.ritter+2)
			msg+=a.notice
		1:
			var id=a.ritter+3+ring
			g.s.enchanted[id]=ring
			a.award(id)
			msg+=a.notice
			a.trade_point(4)
		3:
			d.soul=d.get("soul",0)+12
			msg+="noch %d Anwendungen"%d.soul
		4:
			d.meal=300.
			msg+="wirkt 5 Minuten"
		5:
			d.beast=true
			msg+="alle Rufgefährten tragen den Harnisch"
	if i>=4:d[i]=mini(10,d[i]+1)
	else:
		g.inv.trade_point(WORK[i][4])
		if i==2:g.inv.trade_point(3)
	g.inv.dress()
	g.save_game()
	g.snd("loot")
	return msg
func cast(i,m):
	var b=g.battle
	var foe=b._nearest(g.a,16.)
	var dir=g.face if foe==null else g.a.direction_to(foe.p)
	var at=g.a+dir*4. if foe==null else foe.p
	var col=b.COLORS[LIST[i][3]]
	var dmg=(35.+g.s.lv*3.+g.s.power*4)*m.power*g.inv.factor([0,LIST[i][3],0,1])
	var rec=[0,LIST[i][3],0,1]
	match i:
		1,2:
			g.pacts.special(LIST[i][0],m.power)
		3:
			var p=g.a
			var to=g.shift(g.a,at+dir*1.35-g.a)
			g.a=to
			g.hero.position=g.v3(g.a)
			g.route.clear()
			b.hidden=maxf(b.hidden,.9)
			b._lance(p,to,rec,dmg*1.1)
			for a in [-1,1]:
				b._slash(to,-dir.rotated(.85*a),col)
				b._zone(at+dir.orthogonal()*a,2.4*m.range,rec,dmg*.55)
		_:
			g.pulse(at,col,4.7*m.range,.9)
			var n=[5,0,0,0,6,1,5+int(g.s.box_lv/10),5][i]+m.extra
			if i==5:
				for u in g.units:
					if b._hostile(u) and u.p.distance_to(at)<5.*m.range:
						u.ice=maxf(u.ice,1. if u.id in b.MAJOR else 2.5*m.duration)
			for k in n:
				field.append({"i":i,"origin":g.a,"at":at,"wait":2.5+.25*k if i==5 else k*[.43,0.,0.,0.,.26,.2,.13,.24][i],"k":k,"col":col,"n":dmg,"m":m,"rec":rec})
	return true
func tick(dt):
	var d=c.state.crafted
	if d.get("meal",0.)>0. and not c.trial():
		d.meal=maxf(0.,d.meal-dt)
		regentime-=dt
		if regentime<=0.:
			regentime=2.
			g.s.hp=minf(g.maxhp(),g.s.hp+2.+d.get(4,1))
			g.s.mp=minf(g.maxmp(),g.s.mp+2.)
	for q in field.duplicate():
		q.wait-=dt
		if q.wait>0.:continue
		field.erase(q)
		var b=g.battle
		var m=q.m
		var at=q.at
		var k=q.k
		match q.i:
			0:
				for u in g.units:
					if b._hostile(u) and u.id not in b.MAJOR and not u.get("dummy",false) and u.p.distance_to(at)<6.*m.range:
						g.battle._move(u,at,1.1)
				for r in 5:
					var v=Vector2.UP.rotated(k*1.3+r*TAU/5.)
					g.beam(at+v*1.3,at+v.rotated(.85)*3.,q.col)
				b._zone(at,4.7*m.range,q.rec,q.n*.53)
			4:
				var p=at+Vector2.UP.rotated(k*2.39)*(1.2+k*.35)
				g.beam(q.origin,p,q.col)
				b._zone(p,3.8*m.range,q.rec,q.n*.32)
				b._heal(g.maxhp()*.04*m.heal)
			5:
				b._zone(at,5.*m.range,q.rec,q.n*2.45)
				for a in 12:g.beam(at,at+Vector2.UP.rotated(a*TAU/12)*5.,q.col)
			6:
				var dir=Vector2.UP.rotated(k*2.4)
				var p=q.origin+dir*1.8
				g.pulse(p,q.col,.6,.35,.85)
				b._lance(p,at+p.direction_to(at)*5.,q.rec,q.n*.46)
			7:
				var p=at+Vector2.UP.rotated(k*TAU/5)*2.
				for l in 7:g.pulse(p+Vector2.UP.rotated(l*TAU/7)*.81,q.col,.62,.48)
				for u in g.units:
					if b._hostile(u) and u.p.distance_to(p)<3.45*m.range:
						u.rooted=maxf(u.rooted,.6 if u.id in b.MAJOR else 2.)
						b._magic(u,q.rec,q.n*.44)
						b._heal(3.*m.heal)
