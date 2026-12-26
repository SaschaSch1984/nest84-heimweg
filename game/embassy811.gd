extends RefCounted
const Coins=preload("res://coins810.gd")
# Centroids of the twelve seals and of Aurecanto's star on regions86.png,
# expressed in logical 800 × 536 cartographic units.
const SEALS=[Vector2(485,257),Vector2(371,284),Vector2(100,75),Vector2(242,72),Vector2(98,239),Vector2(164,314),Vector2(610,88),Vector2(709,151),Vector2(649,289),Vector2(700,382),Vector2(302,429),Vector2(447,446),Vector2(289,234)]
const LABELS=[Rect2(131,68,88,21),Rect2(615,107,91,23),Rect2(354,196,108,25),Rect2(302,229,86,20),Rect2(106,267,55,24),Rect2(627,317,110,28),Rect2(332,424,96,26)]
const WAR=Color("ff836b")
const PACT=Color("67e7c4")
const MUTED=Color("b49f83")
const ENVELOPE=Color("241a19")
const NIGHT=Color("140f12")
const RULE=Color("866c48")

func draw(r,h):
	var subtitle="6 Kontinente    ·    12 Regierungen und Aurecantos Stadtrat    ·    %d Handelsgilden    ·    %d Abenteurergilden"%[r.merchants,r.adventurers]
	var p=h.pane("Der Atlas der Gilde",subtitle)
	var x=p.x
	var y=p.y
	var post="Gildenbriefe"+("   ·   "+str(r.d.unread) if r.d.unread>0 else "")
	for i in 3:
		var tab=["map","news","trade"][i]
		h.btn(x+i*210,y,202,39,["Herrschaftsgebiete",post,"Handelskarawane"][i],"realms:"+tab,1 if tab==r.page else 0,16)
	h.btn(x+681,y,166,39,"Karte vor Ort","map",3,16)
	h.btn(x+855,y,206,39,"Zum Weltbuch","realms:lore",3,16)
	match r.page:
		"news":_letters(r,h,x,y+55)
		"trade":_trade(r,h,x,y+55)
		_:_map(r,h,x,y+55)

func _route(h,a,b,col):
	var mid=(a+b)*.5
	var ctrl=mid+Vector2(0,-minf(43.,a.distance_to(b)*.19))
	var last=a
	for step in range(1,21):
		var t=step/20.
		var p=a.lerp(ctrl,t).lerp(ctrl.lerp(b,t),t)
		h.draw_line(last,p,Color(.02,.012,.02,.72),4.,true)
		h.draw_line(last,p,col,2.,true)
		last=p

func _map(r,h,x,y):
	var box=Rect2(x,y,600,402)
	var origin=box.position
	var i=r.seat
	var c=r.d.known
	var name=r.region(i)[0]
	var border=[h.gold,h.green,h.cyan,h.red,h.gold,Color("cda8ff")][0 if i==12 else i/2]
	h.draw_texture_rect(r.g.routes86.MAP,box,false)
	h.draw_rect(box,h.edge,false,2.)
	for j in 12:
		if c.war[j]>j:_route(h,origin+SEALS[j]*.75,origin+SEALS[c.war[j]]*.75,WAR)
		if c.ally[j]>j:_route(h,origin+SEALS[j]*.75,origin+SEALS[c.ally[j]]*.75,PACT)
	# Keep the atlas labels legible above long diplomatic connections.
	var texture=r.g.routes86.MAP
	var ratio=texture.get_size()/Vector2(800,536)
	for rect in LABELS:
		h.draw_texture_rect_region(texture,Rect2(origin+rect.position*.75,rect.size*.75),Rect2(rect.position*ratio,rect.size*ratio))
	var tip=-1
	for j in 13:
		var p=origin+SEALS[j]*.75
		var hot=h.keyrect(p.x-18,p.y-18,36,36,"realms:seat:"+str(j))
		if hot:tip=j
		var col=h.white if hot else h.gold if j==i else WAR if j!=12 and c.war[j]>=0 else PACT if j!=12 and c.ally[j]>=0 else MUTED
		h.draw_circle(p,11,NIGHT)
		h.draw_arc(p,11,0,TAU,32,col,1.8,true)
		if j==12:h.gem(p.x,p.y,8,h.gold)
		else:h.text(p.x,p.y-8,str(1+j%2),13,col,h.bold,true)
		if hot or i==j:
			h.draw_arc(p,15,0,TAU,36,NIGHT,4.,true)
			h.draw_arc(p,15,0,TAU,36,col,2.,true)
			for k in 4:
				var t=p+Vector2.from_angle(k*PI/2.)*20.
				h.gem(t.x,t.y,3.8,col)
	if tip>=0:
		var pos=origin+SEALS[tip]*.75
		var cx=clampf(pos.x,x+132,x+468)
		h.box(cx-125,pos.y-48,250,27,NIGHT,h.gold,4)
		h.text(cx,pos.y-44,r.realm(tip),15,h.white,h.bold,true,239)
	for key in [[0,h.gold,"Aurecanto"],[139,WAR,"Krieg"],[239,PACT,"Bündnis"]]:
		h.gem(x+9+key[0],y+423,6,key[1])
		h.text(x+22+key[0],y+413,key[2],16,key[1],h.bold)
	h.text(x+400,y+413,"Siegel auswählen",16,h.sub)
	var a=x+619
	h.text(a,y+1,name.to_upper()+"    /    "+r.region(i)[1].to_upper(),14,border,h.bold,false,426)
	h.text(a,y+26,r.realm(i),28,h.white,h.serif,false,434)
	h.text(a,y+69,r.ruler(i),19,h.gold,h.bold,false,435)
	h.text(a,y+98,r.RULE[i]+"   ·   "+r.capital(i),16,h.sub,h.body,false,430)
	h.line(a,y+133,438)
	for j in 2:
		var b=y+150+j*53
		h.box(a,b,42,41,ENVELOPE,RULE,4)
		h.text(a+21,b+7,str([r.TRADE[i],r.QUEST[i]][j]),21,h.gold,h.serif,true)
		h.text(a+56,b,["Handelsgilden","Abenteurergilden"][j],16,h.white,h.bold)
		h.text(a+56,b+21,"Gildenpost über "+[r.GUILDS[i],r.RIDERS[i]][j],15,h.sub,h.body,false,367)
	h.line(a,y+264,438)
	if i<12:
		h.text(a,y+281,"LETZTER BERICHT DER GILDE",14,MUTED,h.bold)
		for j in 2:
			var other=[c.war[i],c.ally[i]][j]
			var desc=["Im Krieg mit ","Verbündet mit "][j]+r.DATIVE[other] if other>=0 else ["Kein offener Krieg","Kein Beistandspakt"][j]
			h.text(a+1,y+308+j*28,desc,17,[WAR,PACT][j] if other>=0 else h.sub,h.bold,false,352)
			if other>=0:h.btn(a+356,y+303+j*30,82,27,"Zeigen","realms:seat:"+str(other),3,13)
		if i in c.petition:
			var petition="Hilfegesuch in "+r.capital(c.petition[1]) if i==c.petition[0] else "Hilfegesuch aus "+r.capital(c.petition[0])
			h.text(a+1,y+365,petition,15,h.gold,h.bold,false,420)
	else:
		h.para(a,y+282,"Vier Handelsgilden und Miras Abenteurer. Der Rat verwaltet den Hafen. Seine staatliche Zugehörigkeit bleibt offen.",432,16,h.sub,21)
		h.btn(a,y+351,438,34,"Zum Stadtrat","city:council",3,16)
	h.btn(a,y+393,208,42,"Gildenbriefe","realms:news",0,16)
	h.btn(a+217,y+393,221,42,"Zur Karawane","realms:trade",3,16)

func _letters(r,h,x,y):
	var papers=r.d.bag814
	if papers.is_empty():
		h.box(x,y,1061,431,ENVELOPE,RULE,8)
		var a=x+530
		h.draw_circle(Vector2(a,y+90),42,Color("782f35"))
		h.draw_arc(Vector2(a,y+90),36,0,TAU,48,h.gold,2,true)
		h.text(a,y+67,"A",34,h.gold,h.serif,true)
		h.text(a,y+157,"Post bei der Abenteurergilde" if r.d.unread else "Deine Brieftasche ist leer",30,h.white,h.serif,true,970)
		h.text(a,y+221,"Hol deine Briefe bei Mira im Gildenhaus ab. Danach kannst du sie überall lesen.",20,h.sub,h.body,true,983)
		if r.d.unread:h.btn(a-185,y+306,370,60,r.post_label(),r.post_action(),1,20)
		else:h.btn(a-185,y+306,370,60,"Zum Weltatlas","realms:map",1,20)
		return
	r.letter=clampi(r.letter,0,papers.size()-1)
	var current=papers[r.letter]
	var page=r.letter/6
	var start=page*6
	h.text(x,y,"Briefarchiv",24,h.white,h.serif)
	h.text(x+288,y+7,"Tag "+str(r.g.s.day),15,h.gold,h.bold,false,93)
	for n in range(start,mini(start+6,papers.size())):
		var item=papers[n]
		var b=y+48+56*(n-start)
		var sel=n==r.letter
		var hot=h.keyrect(x,b,389,51,"realms:letter:"+str(n))
		var color=WAR if item.kind in ["war","murder","removed","raid"] else PACT if item.kind in ["peace","ally"] else h.gold
		h.box(x,b,389,51,h.tint if sel or hot else NIGHT,h.gold if sel else h.edge,5)
		h.gem(x+16,b+25,6,color)
		h.text(x+32,b+4,item.title,16,h.white,h.bold,false,346)
		h.text(x+32,b+26,"Tag %d   ·   %s"%[item.arrival,r.NAMES[item.id]],14,color,h.body,false,346)
	h.btn(x,y+395,112,39,"Neuer","realms:letter:"+str(start-6) if page else "",3,15)
	h.text(x+194,y+405,"%d  /  %d"%[page+1,ceili(papers.size()/6.)],15,h.sub,h.bold,true)
	h.btn(x+277,y+395,112,39,"Älter","realms:letter:"+str(start+6) if start+6<papers.size() else "",3,15)
	var a=x+412
	h.box(a,y,649,435,ENVELOPE,RULE,8)
	h.text(a+26,y+23,current.via.to_upper(),15,h.gold,h.bold,false,561)
	h.line(a+26,y+58,592,RULE)
	h.text(a+26,y+77,current.title,28,h.white,h.serif,false,592)
	var delay="Tag %d in %s    ·    Tag %d in Aurecanto"%[current.day,r.capital(current.id),current.arrival]
	if current.id==12:delay="Tag %d   ·   Ortsbrief aus Aurecanto"%current.arrival
	h.text(a+26,y+125,delay,16,h.sub,h.body,false,592)
	h.para(a+26,y+174,current.text,584,19,h.white,26)
	h.line(a+26,y+344,592,RULE)
	if r.d.unread>0:h.btn(a+24,y+364,281,47,r.post_label(),r.post_action(),1,16)
	else:h.text(a+26,y+375,"Weitere Post unterwegs" if not r.d.pending.is_empty() else "Alle Briefe abgeholt",15,h.sub,h.bold,false,264)
	if current.kind in ["raid","shelter"]:h.btn(a+320,y+364,301,47,"Bericht des Stadtrats","city:council",1,16)
	else:h.btn(a+320,y+364,301,47,r.NAMES[current.id]+" auf der Karte","realms:seat:"+str(current.id),1,16)

func _trade(r,h,x,y):
	var party=r.caravan()
	var i=party.id
	var rate=r.tariff(i)
	var nearby=r.can_trade()
	h.box(x,y,350,435,ENVELOPE,RULE,8)
	h.text(x+23,y+23,party.region.to_upper()+"    /    "+r.capital(i).to_upper(),14,h.gold,h.bold,false,303)
	h.text(x+23,y+52,party.trader,30,h.white,h.serif)
	h.text(x+23,y+99,party.realm,17,h.sub,h.bold,false,303)
	h.line(x+23,y+138,303)
	h.text(x+23,y+155,"Brückenmarkt    ·    8 bis 18 Uhr",17,h.gold,h.bold,false,305)
	h.para(x+23,y+192,"Am Nordende der Südbrücke. Jeden Morgen kommt ein neuer Handelszug.",302,16,h.white,21)
	var local=r.g.city.council.freight(r.g.city)
	if local:h.text(x+23,y+251,"Geleitschutz   +15 %" if local>0 else "Marktfest   −10 %",16,WAR if local>0 else PACT,h.bold)
	h.text(x+23,y+279,"Kriegszuschlag   +25 %" if rate>0 else "Bündnisrabatt   −20 %" if rate<0 else "Kein Auslandszoll" if local else "Reguläre Frachtpreise",16,WAR if rate>0 else PACT if rate<0 else h.sub,h.bold)
	h.text(x+23,y+318,"Geldbeutel   ·   "+Coins.short(r.g.s.coins),17,h.white,h.bold,false,301)
	if not nearby and r.can_walk():
		h.btn(x+23,y+369,186,43,"Zum Wagen laufen","realms:walk",1,16)
		h.btn(x+217,y+369,110,43,"Herkunft","realms:seat:"+str(i),3,16)
	else:h.btn(x+23,y+369,304,43,"Herkunft auf der Karte","realms:seat:"+str(i),3,16)
	var a=x+370
	var rows=r.offers()
	for j in rows.size():
		var b=y+75*j
		var row=rows[j]
		var n=row.stock-r.d.sold[j]
		h.box(a,b,690,68,h.panel,h.edge,5)
		if row.item is int:r.g.closet.icon(row.item,Vector2(a+34,b+34),h.cyan if row.item%2 else h.gold,.8)
		elif row.item=="pots":h.icon("potion",Vector2(a+34,b+34),WAR,.8)
		else:
			h.gem(a+34,b+34,17,h.sub)
			h.gem(a+34,b+31,9,h.white)
		h.text(a+72,b+9,row.name,18,h.white,h.bold,false,262)
		h.text(a+72,b+36,row.detail,15,h.sub,h.body,false,265)
		h.text(a+350,b+22,"%d / %d"%[n,row.stock],17,h.sub,h.bold,false,60)
		var action="realms:buy:%d:%d"%[j,party.day] if n and nearby else ""
		h.btn(a+432,b+11,245,46,(("Abgeben   + " if j==4 else "Kaufen   ·   ")+Coins.short(row.price)) if n else "Vergriffen",action,1 if action!="" else 3,16)
	h.text(a,y+388,r.message if r.message!="" else "Der Kaufpreis enthält die Fracht." if nearby else "Zur Vorschau   ·   Zum Handeln beim Wagen E drücken.",17,h.gold,h.bold,false,686)
	h.text(a,y+418,"Bestand pro Tag   ·   Der Händler kauft bis zu fünf Stück Erz.",15,h.sub,h.body,false,686)
