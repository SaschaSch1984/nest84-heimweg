extends RefCounted
## Daily dispatch desk. Sources are delivered letters and events that actually happened.
const TABS=["Titelseite","Rivalen","Abenteurer","Wildnis","Monsterkünste"]
const DEST={"Rivalen":1,"Gilde":2,"Wildnis":3,"Studien":4}
const KEEP=96
const INK=Color("2e201b")
const WINE=Color("802d22")
var g
var d={}
var tab=0
var item=0

func init_save():
	var old=g.s.get("press813")
	d={"v":1,"day":g.s.day,"news":[],"unread":0,"seen":[]}
	if old is Dictionary and old.get("v")==1:
		if old.get("news") is Array:
			for m in old.news.slice(0,KEEP):
				if not m is Dictionary or not m.get("day") is int or m.day<1 or m.day>g.s.day:continue
				if m.get("section") is String and m.get("title") is String and m.get("body") is String:
					d.news.append(_row(m.day,m.section,m.title,m.body))
		if old.get("unread") is int:d.unread=clampi(old.unread,0,d.news.size())
		if old.get("seen") is Array:
			for id in old.seen.slice(0,64):
				if id is int:d.seen.append(id)
	if not old is Dictionary or old.get("v",1)==1:g.s.press813=d
	tab=0
	item=0
	_letters()
	if d.news.is_empty() or old==null:
		report(g.s.day,"Rivalen","Was eine Narbe verrät","In der Gilde liegt ein leeres Buch. Wer einen Gegner entkommen lässt, könnte schon bald seinen Namen darin lesen. Die Schreiber bitten besonders um Berichte von Wesen, die sich beim zweiten Treffen gegen einen vertrauten Angriff zu wehren wissen.")
		report(g.s.day,"Studien","Ein Schleim als Lehrmeister","Wer genau hinschaut, kann sich von einem Schleim etwas abschauen. Lass die Waffe stecken und gehe bis auf neun Meter heran. Halte die Umschalttaste und drücke F, um deine erste Beobachtung ins Feldbuch einzutragen.")
		report(g.s.day,"Gilde","Das Mädchen am Fenster","In der Abenteurergilde sitzt ein Mädchen mit einer verbundenen Hand. Es heißt Solenne. Sie zählt seit dem Morgen die Heiler, die durch das Tor gehen. Einen Trank für sich selbst kann sie sich nicht leisten.")
		if not g.s.has("frontier813"):
			report(g.s.day,"Wildnis","Rote Wimpel an der Eichenfurt","„Wir haben die Wagen noch vor der Furt gewendet“, berichtet ein Fuhrmann am Brückenmarkt. Banditen halten den Ostweg. Die nächste Lieferung von Baumaterial ist in Gefahr. Wer den Weg sichern will, findet den Lagerplatz im Wildnisbuch.")

func _row(day,section,title,body):
	return {"day":day,"section":section.left(30),"title":title.left(80),"body":body.left(310)}

func report(day,section,title,body):
	if d.is_empty() or day>g.s.day or day<1:return
	var m=_row(day,section,title,body)
	if m in d.news:return
	d.news.push_front(m)
	if d.news.size()>KEEP:d.news.pop_back()
	d.unread=mini(d.news.size(),d.unread+1)

func _letters():
	var mail=g.realms.d.get("bag814",[])
	for j in range(mail.size()-1,-1,-1):
		var m=mail[j]
		if m.arrival>g.s.day:continue
		var id=hash([m.day,m.arrival,m.id,m.title,m.text])
		if id in d.seen:continue
		d.seen.push_front(id)
		if d.seen.size()>64:d.seen.pop_back()
		report(m.arrival,"Gildenpost",m.title,m.text+"    ·    "+m.via)

func dawn(day):
	if d.is_empty() or day<=d.day:return
	d.day=day
	g.arts813.dawn(day)
	g.realms.tick(0.)
	g.guild813.dawn(day)
	g.rivals813.dawn(day)
	g.frontier813.dawn(day)
	_letters()
	if g.s.theo_found and not g.hound.away() and g.room=="" and g.wild86.safe(g.a) and is_instance_valid(g.theo) and g.theo.visible and hash([g.s.wild_seed,day,"wurst"])%17==0:
		report(day,"Marktklatsch","Wurst weg, Dackel unschuldig","Der Metzger sucht eine geräucherte Wurst. Theo hat angeboten, die Fährte aufzunehmen. Sie führte unter den eigenen Tisch. Die Ermittlungen ruhen bis zum Mittagessen.")

func open(index=0):
	if index not in range(5) or not g.started:return
	tab=index
	item=0
	g.rivals813.pending=""
	_letters()
	if tab==0:d.unread=0
	g.show_screen("press813")

func act(id):
	var n=id.get_slice(":",2)
	if not n.is_valid_int():return
	match id.get_slice(":",1):
		"tab":open(int(n))
		"item":
			if tab==0 and int(n) in range(d.news.size()):item=int(n)

func hud(h):
	h.btn(22,142,133,35,"F   Bote"+("  ·  %d"%d.unread if d.unread else ""),"press813",3,15)
	h.btn(161,142,136,35,"Shift F   Analyse","focus813",3,15)

func _front(h,x,y):
	var w=695
	var t=x+w*.5
	var ink=Color("765637")
	var m=d.news[item]
	h.box(x,y,w,504,Color("e7d4a9"),Color("c0975a"),4,2)
	h.box(x+7,y+7,w-14,490,Color.TRANSPARENT,ink,1)
	h.line(x+25,y+53,w-50,ink)
	h.line(x+25,y+56,w-50,ink)
	h.text(x+27,y+21,"A U R E C A N T O",15,INK,h.bold)
	h.text(t,y+20,"Tag %d   /   %s"%[m.day,m.section.to_upper()],16,WINE,h.bold,true,286)
	h.text(x+502,y+21,"GILDENDRUCK",15,INK,h.bold)
	for i in [-1,1]:
		h.draw_texture_rect(h.rose.BRIAR,Rect2(t+112*i-48,y+72,96,33),false,Color("805632"))
		h.gem(t+55*i,y+89,5,WINE)
	var center=Vector2(t,y+89)
	for i in 12:
		var ray=Vector2.UP.rotated(TAU*i/12.)
		h.draw_line(center+ray*17,center+ray*(25 if i%2==0 else 21),WINE,1.8,true)
	h.draw_arc(center,14,0,TAU,48,WINE,2,true)
	h.text(t,y+76,"A",19,WINE,h.serif,true)
	var head=m.title
	if head.length()>44:head=head.left(43).strip_edges()+"…"
	h.text(t,y+119,head,31,INK,h.serif,true,w-56)
	h.line(x+211,y+172,273,ink)
	h.para(x+43,y+196,m.body,w-86,19,INK,26)
	h.line(x+36,y+399,w-72,Color(ink,.55))
	h.gem(t,y+399,5,ink)
	var dest=DEST.get(m.section,0)
	if dest:h.btn(x+35,y+425,295,49,"Zum Buch   ·   "+TABS[dest],"press813:tab:%d"%dest,3,17)
	else:h.btn(x+35,y+425,249,49,"Briefe und Weltatlas","realms:news",3,17)
	h.text(x+408,y+440,"Die Redaktion",19,ink,h.serif)
	var seal=Vector2(x+617,y+447)
	h.draw_circle(seal,34,WINE)
	h.draw_arc(seal,28,0,TAU,48,Color("d69058"),2,true)
	h.draw_texture_rect(h.rose.ICONS[4],Rect2(seal-Vector2(19,19),Vector2(38,38)),false)
	var a=x+w+22
	var page=item/5
	h.text(a,y+4,"Im Archiv",24,h.gold,h.serif)
	h.btn(a+265,y,44,35,"‹","press813:item:%d"%(page*5-5) if page else "",3,22)
	h.text(a+349,y+7,"%d / %d"%[page+1,ceili(d.news.size()/5.)],16,h.sub,h.bold,true)
	h.btn(a+391,y,44,35,"›","press813:item:%d"%(page*5+5) if page*5+5<d.news.size() else "",3,22)
	for j in 5:
		var k=j+page*5
		if k>=d.news.size():break
		var r=d.news[k]
		var b=y+48+69*j
		var hot=h.keyrect(a,b,435,63,"press813:item:%d"%k)
		h.box(a,b,435,63,Color("423131") if k==item or hot else h.panel,h.gold if k==item else Color("524042"),4)
		h.text(a+15,b+7,"TAG %d    /    %s"%[r.day,r.section.to_upper()],13,h.gold,h.bold)
		h.text(a+15,b+27,r.title if r.title.length()<=43 else r.title.left(42)+"…",18,h.white,h.serif,false,401)
	h.line(a,y+401,435)
	var trader=g.realms.caravan()
	var offer=g.realms.offers()
	h.text(a,y+412,"HEUTE AM BRÜCKENMARKT",14,h.cyan,h.bold)
	h.text(a,y+435,trader.trader+"   ·   "+trader.realm,20,h.white,h.serif,false,425)
	h.text(a,y+471,"Erz  %d Kupfer     /     %s  %d Kupfer"%[offer[2].price,offer[0].name,offer[0].price],16,h.sub,h.body,false,430)

func draw(h):
	var x=h.cx-576
	var y=h.cy-205
	h.box(x-26,y-130,1204,670,Color("120f17fc"),h.edge,9,2)
	h.line(x-13,y-122,1178,Color(h.gold,.36))
	h.text(x,y-99,g.clockwork.date_label(),16,h.gold,h.bold,false,295)
	h.text(h.cx,y-112,"Der Bote von Aurecanto",34,h.white,h.serif,true)
	h.btn(x+1000,y-109,152,42,"F    Schließen","back",3,16)
	for i in 5:
		h.btn(x+i*232,y-58,224,43,TABS[i],"press813:tab:%d"%i,1 if tab==i else 3,18)
	if tab==0:_front(h,x,y)
	else:[g.rivals813,g.guild813,g.frontier813,g.arts813][tab-1].draw(h,x,y,1152,504)
