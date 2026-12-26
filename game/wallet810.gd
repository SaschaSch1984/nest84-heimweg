extends RefCounted
## Price preview at the Guild of Aurecanto. Only the player's existing purse is read.
const Coins=preload("res://coins810.gd")
const FACE=[Color("ffd585"),Color("c2e0fa"),Color("f7ad79")]
const RIM=[Color("82511e"),Color("455f7c"),Color("8b4028")]
const INK=[Color("76400d"),Color("325578"),Color("723016")]
const TONE=[Color("312d25"),Color("1a3043"),Color("33282a")]
const STEPS=[Coins.GOLD,Coins.SILVER,1]
const CAP=999999999
var cost:=0

func samples(g) -> Array:
	return [["Heiltrank bei Jorin",Coins.POTION],["Reitpferd",Coins.HORSE],["Stadthaus",g.atlas.HOUSE_PRICE],["Landgut",Coins.ESTATE]]

func act(h, id:String):
	var g=h.g
	if id=="purse":
		if g.menu!="pack" or g.closet.editing:return
		cost=g.atlas.HOUSE_PRICE
		g.show_screen("purse")
		return
	if g.menu!="purse":return
	var n:=id.get_slice(":",2).to_int()
	match id.get_slice(":",1):
		"example":
			var rows=samples(g)
			if n>=0 and n<rows.size():cost=rows[n][1]
		"clear":cost=0
		"plus","minus":
			if n>=0 and n<3:
				var next:int=cost+STEPS[n]*(1 if id.get_slice(":",1)=="plus" else -1)
				if next>=0 and next<=CAP:cost=next
	h.queue_redraw()

# Minted crests: Aurecanto's sun, crescent and fir. Keep the three metals distinguishable
# by silhouette and label even at low saturation.
static func _star(h,center:Vector2,r:float,count:int,col:Color):
	var pts:=PackedVector2Array()
	for j in count*2:
		pts.append(center+Vector2.UP.rotated(float(j)*PI/count)*r*(.46 if j%2 else 1.))
	h.draw_colored_polygon(pts,col)

static func emblem(h,p:Vector2,r:float,k:int):
	var dark:Color=RIM[k]
	var light:Color=FACE[k]
	var line:Color=INK[k]
	h.draw_circle(p+Vector2(1,r*.14),r,Color("061422"),true,-1.,true)
	h.draw_circle(p+Vector2(0,r*.075),r,dark.darkened(.24),true,-1.,true)
	h.draw_circle(p,r,dark,true,-1.,true)
	h.draw_circle(p,r*.965,light,true,-1.,true)
	h.draw_circle(p,r*.89,dark,true,-1.,true)
	h.draw_circle(p,r*.846,light.darkened(.10),true,-1.,true)
	h.draw_circle(p,r*.735,dark,true,-1.,true)
	var core:=light.darkened(.14)
	h.draw_circle(p,r*.693,core,true,-1.,true)
	h.draw_arc(p,r*.958,PI*.95,PI*1.65,32,light.lightened(.46),r*.041,true)
	h.draw_arc(p,r*.71,.14,PI*.92,26,light.lightened(.26),r*.03,true)
	if r>17:
		for i in 32:
			h.draw_circle(p+Vector2.from_angle(i*PI/16.)*r*.793,r*.024,line,true,-1.,true)
	match k:
		0:
			_star(h,p,r*.622,10,line)
			h.draw_circle(p,r*.273,light,true,-1.,true)
			h.draw_circle(p,r*.211,line,true,-1.,true)
		1:
			h.draw_circle(p+Vector2(-.04,.02)*r,r*.503,line,true,-1.,true)
			h.draw_circle(p+Vector2(.16,-.145)*r,r*.421,core,true,-1.,true)
			_star(h,p+Vector2(.22,-.15)*r,r*.236,4,line)
		2:
			for i in 3:
				var tip:=p+Vector2(0.,-.585+i*.233)*r
				var wing:=Vector2(.31+i*.082,.441)*r
				h.draw_colored_polygon(PackedVector2Array([tip,tip+wing,tip+Vector2(-wing.x,wing.y)]),line)
			h.draw_line(p,p+Vector2(0,r*.515),line,r*.114,true)

static func button(h,p:Vector2,balance:int):
	var x:=p.x+678
	var y:=p.y-95
	var active:bool=not h.g.closet.editing
	var metal:=Coins.metal(balance)
	# Search and filter controls occupy the first line in the armoury.
	if h.g.closet.tab==6:
		y=p.y-55
		var hi=h.keyrect(x,y,308,31,"purse" if active else "")
		h.box(x,y,308,31,h.tint if hi else h.panel,h.edge,8)
		emblem(h,Vector2(x+20,y+15),11,metal)
		h.text(x+39,y+6,"Münzen  ·  M" if not h.touch else "Münzen",15,h.sub,h.bold,false,98)
		h.text(x+208,y+5,Coins.short(balance),16,FACE[metal],h.bold,true,138)
		h.text(x+291,y+1,"›",21,h.gold if active else h.muted,h.bold,true)
		return
	var hover=h.keyrect(x,y,308,52,"purse" if active else "")
	h.box(x,y,308,52,h.tint if hover else h.panel,h.edge,10)
	emblem(h,Vector2(x+29,y+25),16,metal)
	h.text(x+57,y+6,"Münzen  ·  M" if not h.touch else "Münzen",14,h.sub,h.bold,false,205)
	h.text(x+56,y+23,Coins.short(balance),18,FACE[metal],h.bold,false,219)
	h.text(x+285,y+7,"›",26,h.gold if active else h.muted,h.bold,true)

func draw(h):
	var balance:int=h.g.s.coins
	var stock:=Coins.split(balance)
	if stock.is_empty():stock=Coins.split(0)
	var p=h.pane("Geldbörse","100 Kupfer = 1 Silber      ·      100 Silber = 1 Gold      ·      Beim Bezahlen wird automatisch gewechselt.")
	var x:float=p.x
	var y:float=p.y
	var amount:=Coins.digits(balance)+" Kupfer"
	var width:=minf(367,h.bold.get_string_size(h.local814(amount),HORIZONTAL_ALIGNMENT_LEFT,-1,21).x)
	h.text(x+916-width,y-91,"Gesamtwert",17,h.sub,h.body,true)
	h.text(x+974-width*.5,y-95,amount,21,h.gold,h.bold,true,367)
	for i in 3:
		var col:=x+i*359
		h.box(col,y,344,124,TONE[i],RIM[i].lightened(.1),14)
		emblem(h,Vector2(col+68,y+59),45,i)
		h.text(col+136,y+15,Coins.METALS[i],18,FACE[i],h.bold)
		h.text(col+134,y+36,Coins.digits(stock[i]),39,h.white,h.serif,false,192)
		h.text(col+136,y+91,["je 10.000 Kupfer","je 100 Kupfer","kleinste Einheit"][i],15,h.sub,h.body)
	y+=147
	var a:=x+456
	h.text(x,y,"Preise in Aurecanto",24,h.white,h.serif)
	h.text(a,y,"Preis prüfen",24,h.white,h.serif)
	h.btn(a+468,y-5,137,37,"Auf null","purse:clear",3,16)
	var rows=samples(h.g)
	for i in rows.size():
		var b:=y+49+i*58
		var sel:bool=cost==rows[i][1]
		var hi=h.keyrect(x,b,417,49,"purse:example:"+str(i))
		h.box(x,b,417,49,h.tint if hi or sel else h.panel,h.gold if sel else Color("355465"),9)
		h.text(x+18,b+13,rows[i][0],18,h.white,h.bold)
		h.text(x+292,b+13,Coins.full(rows[i][1]),17,h.gold if sel else h.sub,h.bold,true,157)
		h.text(x+391,b+5,"›",26,h.gold if sel else h.sub,h.bold,true)
	var qty:=Coins.split(cost)
	for i in 3:
		var u:=a+i*207
		h.box(u,y+49,191,99,h.panel,Color("365367"),9)
		h.text(u+95,y+59,Coins.METALS[i],16,FACE[i],h.bold,true)
		h.btn(u+10,y+89,44,46,"−","purse:minus:"+str(i) if cost>=STEPS[i] else "",3,22)
		h.text(u+95,y+96,Coins.digits(qty[i]),23,h.white,h.bold,true,74)
		h.btn(u+137,y+89,44,46,"+","purse:plus:"+str(i) if CAP-cost>=STEPS[i] else "",0,22)
	h.text(a+302,y+160,"Preis in Kupfer     "+Coins.digits(cost),17,h.sub,h.bold,true,586)
	var rest:=Coins.remaining(balance,cost)
	var col=h.green if rest>=0 else h.red
	h.box(a,y+197,605,75,Color("143337") if rest>=0 else Color("392532"),Color(col,.45),10)
	h.text(a+20,y+220,"Übrig" if rest>=0 else "Dir fehlen",20,col,h.bold)
	h.text(a+356,y+219,Coins.full(rest if rest>=0 else cost-balance),22,col,h.bold,true,461)
	h.line(x,y+293,1062)
	h.text(x,y+311,"Prüfe Preise kostenlos mit − und +.",17,h.sub,h.body,false,502)
	h.btn(x+508,y+303,321,44,"Werkaufträge und Mietpreise","economy816:open",3,16)
	h.btn(x+845,y+303,217,44,"Zurück zum Inventar","back",3,16)
