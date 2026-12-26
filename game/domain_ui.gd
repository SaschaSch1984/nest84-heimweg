extends RefCounted
const Coins=preload("res://coins810.gd")
const INK=Color("0c1b2b")
const CARD=Color("112935")
const ICE=Color("89def7")
const LOW=Color("45616b")
const STAR=Color("bc97f9")
const COPPER=Color("f6bc6c")
static func paint(m,h):
	var d=m.d
	var realm=m.in_realm()
	var s=m.g.s
	var label=m.LAND[maxi(0,d.stage)]
	var when="Stimme den Sternenkern auf deine Itembox ein" if d.stage<0 else "%s    ·    Tag %d    ·    %02d:%02d    ·    Zeit ×%d"%[label,m.day(),int(d.clock)%24,floori(d.clock*60)%60,d.speed]
	var p=h.pane("Sternenhort",when+"    /    %s   ·   %d Erz"%[Coins.full(s.coins),m.g.inv.ore_total()])
	var x=p.x
	var y=p.y
	h.btn(x+828,y-95,156,47,"Abenteuer","saga",3,16)
	for i in m.TITLES.size():
		h.btn(x+i*178,y,170,41,m.TITLES[i],"domain:tab:"+str(i),1 if m.tab==i else 0,17)
	y+=56
	match m.tab:
		0:_home(m,h,x,y)
		1,4:_catalog(m,h,x,y)
		2:_food(m,h,x,y)
		3:_work(m,h,x,y)
		5:_garage(m,h,x,y)
	h.line(x,y+385,1060,h.edge)
	var summary="Aurecanto %02d:%02d Uhr   ·   %d Gebäude   ·   %d eingelagert   ·   %d Wünsche erfüllt"%[int(s.hour),int(s.hour*60)%60,d.built.size(),d.folded.size(),d.thanks.size()]
	var cue="Betritt den Sternenhort im Bereich Reich, um hier zu arbeiten." if not realm else summary
	h.text(x+1,y+402,m.note if m.note!="" else cue,16,h.gold if m.note!="" else h.sub,h.bold,false,1057)

static func _home(m,h,x,y):
	var d=m.d
	var c=Vector2(x+196,y+184)
	var stage=maxi(0,d.stage)
	# Orbit diagram of the five growth stages.
	h.box(x,y,393,371,INK,LOW,14)
	for i in 106:
		var dot=Vector2(x+14+posmod(i*173+i*i*41,359),y+9+posmod(i*233+i*i*37,349))
		h.draw_circle(dot,.6+i%4*.19,Color(ICE,.35))
	for i in 5:
		var rr=42+26*i
		var col=ICE if i<=d.stage else LOW
		h.draw_arc(c,rr,-1.7,TAU-1.7,100,Color(col,.45 if i<=d.stage else .19),1.2,true)
		var pin=c+Vector2.RIGHT.rotated(-1.2+i*2.39)*rr
		h.draw_circle(pin,7.,Color(col,.24))
		h.draw_circle(pin,3.8,col)
		if d.stage==i:h.draw_arc(pin,11.,0,TAU,32,h.gold,1.5,true)
	if stage:
		var k=3.18 if stage<=2 else 3.
		for i in 10:
			if m.SITES[i][1]>stage:continue
			var a=m.SITES[i][4]*k+c
			var hue=h.gold if m.present(i) else STAR if i in d.folded else h.sub
			var over=h.keyrect(a.x-15,a.y-15,30,30,"domain:pin:"+str(i))
			h.draw_line(c,a,Color(hue,.3),1.3,true)
			h.draw_circle(a,12,INK)
			h.draw_arc(a,12,0,TAU,18,hue,2.7 if over else 1.2,true)
			h.text(a.x,a.y-8,str(i+1),13,hue,h.bold,true)
	if d.stage==4:
		h.gem(c.x,c.y-122,13,h.gold)
		h.gem(c.x,c.y-122,6,INK)
	for i in 8:
		var dir=Vector2.UP.rotated(i*TAU/8.)
		h.draw_colored_polygon(PackedVector2Array([c+dir*6+dir.orthogonal()*4,c+dir*22,c+dir*6-dir.orthogonal()*4]),h.gold if i%2==0 else STAR)
	h.gem(c.x,c.y,10,h.white)
	h.text(c.x,y+11,"D E I N   S T E R N E N H O R T",13,h.sub,h.bold,true)
	h.text(c.x,y+342,"Zahl wählen für einen Bauplatz" if stage else "Ein kleines Stück Unendlichkeit",15,h.gold,h.bold,true)
	x+=418
	h.text(x,y+2,m.LAND[stage],29,h.white,h.serif)
	h.text(x+584,y+11,"AUSBAU   %d / 5"%(d.stage+1),15,h.gold,h.bold,true)
	for j in 5:
		h.box(x+127*j,y+48,120,5,h.gold if j<=d.stage else LOW,Color.TRANSPARENT,2)
	h.para(x,y+69,m.DESC[stage],627,17,h.sub,23)
	var in_hort=m.in_realm()
	if not in_hort:
		h.box(x,y+162,642,122,CARD,h.edge)
		h.text(x+16,y+177,"Dein eigener Raum" if d.stage<0 else "Der Sternenkern ruft",21,h.gold,h.serif)
		var q="Du lernst die erste Itembox-Stufe kostenlos. Ein Haus brauchst du dafür nicht. Die Tür führt zurück an deinen Ausgangsort." if d.stage<0 else "Deine Bewohner leben weiter, auch wenn du draußen unterwegs bist. Suche zum Betreten einen friedlichen Ort."
		h.para(x+16,y+217,q,609,16,h.white,22)
		h.btn(x,y+307,640,58,"Sternenkern einstimmen und eintreten" if d.stage<0 else "Sternenhort betreten","domain:enter",1,19)
		return
	h.text(x,y+149,"Eine Stunde im Tal entspricht",16,h.white,h.bold)
	for i in 5:
		var n=m.SPEED[i]
		h.btn(x+283+i*72,y+137,65,41,str(n)+" h","domain:rate:"+str(n) if n<=m.SPEED[stage] else "",1 if d.speed==n else 0,16)
	if d.stage<4:
		var target=d.stage+1
		var req=m._gate()
		h.text(x,y+198,req if req!="" else "Dein nächstes Ziel   ·   "+m.LAND[target],17,h.gold if req!="" else h.green,h.bold,false,637)
		h.btn(x,y+232,639,59,"%s erschließen    ·    %s + %d Erz"%[m.LAND[target],Coins.full(m.BUDGET[target][0]),m.BUDGET[target][1]],"domain:expand" if req=="" else "",1 if req=="" else 0,18)
	else:
		h.text(x,y+198,"Im Thronsaal von Morgenrot ist dein Name verewigt.",17,h.green,h.bold)
		h.btn(x,y+232,639,59,"Zum Thronsaal","domain:walk:-1",1,18)
	h.btn(x,y+307,204,58,"Lager","domain:stock",0,17)
	h.btn(x+216,y+307,204,58,"Einrichten","domain:furniture",0,17)
	h.btn(x+432,y+307,207,58,"Zurück ins Tal","domain:exit",3,17)

static func _catalog(m,h,x,y):
	var folk=m.tab==4
	var d=m.d
	var selected=m.guest if folk else m.index
	for i in 10:
		var site=m.SITES[i]
		var xx=x+(i%2)*237
		var yy=y+int(i/2)*75
		var over=h.keyrect(xx,yy,229,68,("domain:guest:" if folk else "domain:select:")+str(i))
		var available=m.present(i)
		var hue=h.gold if i==selected else h.green if available else STAR if i in d.folded else h.sub
		h.box(xx,yy,229,68,h.tint if over or i==selected else CARD,hue if i==selected else h.edge,9,2 if i==selected else 1)
		h.text(xx+12,yy+11,("%d  "%(i+1))+(site[5] if folk else site[0]),17,hue,h.bold,false,207)
		var line=site[0] if folk else "Errichtet" if available else "Eingelagert" if i in d.folded else ("%s + %d Erz"%[Coins.short(site[2]),site[3]]) if d.stage>=site[1] else "Ab "+m.LAND[site[1]]
		h.text(xx+13,yy+39,line,15,h.sub,h.body,false,201)
		if folk and i in d.thanks:h.gem(xx+204,yy+22,7,h.gold)
	x+=487
	var b=m.SITES[selected]
	var exists=m.present(selected)
	var active=m.in_realm()
	h.box(x,y,573,369,CARD,h.edge,12)
	x+=22
	h.text(x,y+21,(b[0] if folk else "BAUPLATZ  "+str(selected+1)+"    /    "+m.LAND[b[1]]).to_upper(),14,h.gold,h.bold)
	h.text(x,y+50,b[5] if folk else b[0],28,h.white,h.serif)
	h.line(x,y+95,526,h.edge)
	if folk:
		h.para(x,y+114,m.TALES[selected][1 if selected in d.thanks else 0] if exists else ("Errichte den passenden Bau, um "+b[5]+" hier zu begrüßen."),525,18,h.sub,25)
		var friend=selected in d.thanks
		h.text(x,y+206,"Wunsch erfüllt" if friend else "Gewünscht   ·   "+m._want(selected),19,h.green if friend else h.gold,h.bold)
		h.text(x,y+240,"Vertraut dir." if friend else "Dankeschön   ·   14 Kupfer und 9 Raum-EP",16,h.sub,h.body)
		h.btn(x,y+292,305,54,"Wunsch erfüllen" if exists else "Zum Bauplatz",("domain:give:"+str(selected) if not friend and active else "") if exists else "domain:pin:"+str(selected),1 if not friend and active else 0,16)
	else:
		h.para(x,y+114,b[7],528,18,h.sub,25)
		h.text(x,y+207,"Bewohner   ·   "+b[5],18,h.white,h.bold)
		var text="Zusammenfalten stoppt die Nutzung. Aufbau gratis." if exists else "Der Platz bleibt für diesen Bau reserviert." if selected in d.folded else "Baupreis   ·   %s und %d Erz"%[Coins.full(b[2]),b[3]]
		h.text(x,y+243,text,16,h.sub,h.body,false,524)
		var label="Einlagern" if exists else "Wieder aufbauen" if selected in d.folded else "Errichten" if d.stage>=b[1] else "Ab "+m.LAND[b[1]]
		h.btn(x,y+292,305,54,label,"domain:build:"+str(selected) if active and d.stage>=b[1] else "",3 if exists else 1 if active and d.stage>=b[1] else 0,18)
	h.btn(x+317,y+292,211,54,"Zu "+b[5],"domain:walk:"+str(selected) if active and exists else "",0,16)

static func _food(m,h,x,y):
	var d=m.d
	var s=m.g.s
	var active=m.in_realm()
	var age=m.crop()
	h.box(x,y,515,369,CARD,h.edge)
	var l=x+19
	h.text(l,y+18,"Feld und Stall",24,h.white,h.serif)
	h.text(l,y+60,"Korn  %d    /    Eier  %d    /    Kräuter  %d    /    Fisch  %d"%[s.harvest,s.eggs,d.herbs,d.fish],16,h.gold,h.bold,false,480)
	var crop_label=["Säen","Saat","Blüte","Ernten"][age]
	if age in [1,2]:crop_label+="   ·   %d h"%ceili(48.-(d.clock-d.seed))
	h.btn(l,y+99,232,49,crop_label if m.present(0) else "Acker fehlt","domain:crop" if active and m.present(0) else "",1 if age==3 and active else 0,16)
	h.btn(l+244,y+99,232,49,"%d Eier holen"%d.eggs if m.present(2) else "Hühnerhof fehlt","domain:eggs" if active and m.present(2) else "",0,16)
	h.btn(l,y+158,232,48,"Forellen fangen" if m.present(6) else "Steg fehlt","domain:fish" if active and m.present(6) else "",0,16)
	h.btn(l+244,y+158,232,48,"8 h schlafen" if m.present(3) else "Gästehaus fehlt","domain:bed" if active and m.present(3) else "",0,16)
	h.text(l,y+232,"Warten im Sternenhort",17,h.white,h.bold)
	for i in 3:
		var n=[12,24,48][i]
		h.btn(l+i*162,y+260,153,49,str(n)+" h","domain:wait:"+str(n) if active else "",3,17)
	h.text(l,y+326,"24 h im Hort   =   %.1f h im Tal"%(24./d.speed),15,h.sub,h.body)
	x+=528
	h.box(x,y,532,369,CARD,h.edge)
	h.text(x+19,y+18,"Erons Basar",24,h.white,h.serif)
	h.text(x+19,y+60,"Bis zu vier Stück auf einmal verkaufen." if m.present(7) else "Errichte ab Sichelsee den Wanderbasar.",16,h.sub,h.bold)
	if active and m.present(7) and not m.at_counter(7):
		h.btn(x+19,y+105,485,51,"Zum Wanderbasar","domain:walk:7",3,17)
		return
	for i in 5:
		var z=y+94+i*52
		h.text(x+20,z+12,["Korn","Eier","Forellen","Kräuter","Erz"][i],17,h.white,h.bold)
		h.btn(x+183,z,328,44,("Kaufen" if i==4 else "Verkaufen")+"   ·   %d K pro Stück"%[3,3,6,2,6][i],"domain:sell:"+str(i) if active and m.present(7) else "",0,16)
static func _work(m,h,x,y):
	var labels=["Ausrüstung reparieren   ·   1 Erz","Heiltrank brauen   ·   2 Kräuter","Forelle räuchern und essen","Werkstatt öffnen","Zum Gildendepot","Ausrüstung wechseln","Heerschau"]
	for i in labels.size():
		var b=[1,4,3,1,5,5,8][i]
		var xx=x+i%2*537
		var yy=y+int(i/2)*95
		var show=m.in_realm() and m.present(b)
		h.text(xx+4,yy,m.SITES[b][0]+("   ·   fehlt" if not m.present(b) else ""),15,h.gold if show else h.sub,h.bold)
		if show and not m.at_counter(b):
			h.btn(xx,yy+25,522,53,"Zu "+m.SITES[b][5]+"   ·   "+labels[i],"domain:walk:"+str(b),3,16)
		else:h.btn(xx,yy+25,522,53,labels[i],"domain:smith:"+str(i) if show else "",0,18)
	h.btn(x+537,y+310,522,53,"Bauplätze ansehen","domain:tab:1",3,18)
static func _garage(m,h,x,y):
	var d=m.d
	var active=m.in_realm() and m.present(9)
	for i in 2:
		var xx=x+i*537
		var parked=d.bike if i==0 else d.cart
		var owned=m.g.moped.owned() if i==0 else m.g.s.carriage or d.cart
		h.box(xx,y,523,288,CARD,h.edge,12)
		h.text(xx+21,y+21,"Die Rote" if i==0 else "Reisekutsche",26,h.white,h.serif)
		h.text(xx+21,y+70,"Eingelagert" if parked else "Reisebereit" if owned else "Noch nicht im Besitz",17,h.green if owned else h.gold,h.bold)
		var msg="Beim Einlagern steht dein Moped in Jarnos Remise. Hole es hier wieder ab, bevor du im Tal losfährst." if i==0 else "Die Kutsche gehört zum Kutschenpass unter P. Solange sie im Hort steht, entfallen ihre Zeitvorteile."
		h.para(xx+21,y+109,msg,473,17,h.sub,24)
		h.btn(xx+21,y+210,480,56,"Herausholen" if parked else "In die Remise stellen","domain:park:"+str(i) if active and owned else "",1 if active and owned else 0,18)
	h.btn(x,y+310,523,53,"Zur Sternenremise" if active else "Zum Bauplatz der Sternenremise","domain:walk:9" if active else "domain:pin:9",3,17)
	h.btn(x+537,y+310,523,53,"Gebäude einlagern","domain:tab:1",0,17)
