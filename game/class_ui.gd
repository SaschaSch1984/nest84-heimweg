extends RefCounted
const D=preload("res://class_book.gd")
const BOOK=D.BOOK
const PALETTE=[Color("ffac7e"),Color("94e6be"),Color("c4afff"),Color("85dbff")]
# Vector emblems of the sixteen disciplines. Coordinates relative to the seal.
const SIGILS=[
 [[-10,11, -5,6, -7,2, 5,-10, 12,-12, 10,-5, -2,7, -5,6],[-10,0,0,10]],
 [[-12,-12,-4,-7,4,-7,12,-12,9,2,0,12,-9,2,-12,-12],[-7,-1,-3,1],[7,-1,3,1],[-2,5,2,5,0,7,-2,5]],
 [[-10,-9,0,-12,8,-9,12,-1,9,10,-10,-9],[-11,10,9,-10],[2,-10,9,-10,9,-3]],
 [[-11,-9,0,-12,11,-9,10,2,7,7,0,13,-7,7,-10,2,-11,-9],[0,-7,0,7],[-5,-2,5,-2]],
 [[-12,9,-9,-3,-1,-11,11,-12,5,-7,12,2,4,4,1,1,-3,3,-4,11,-12,9],[3,-4,6,-3]],
 [[-9,3,-12,-2,-10,-8,-6,-12,6,-12,10,-8,12,-2,9,3,6,4,6,10,-6,10,-6,4,-9,3],[-7,-4,-3,-2],[7,-4,3,-2],[-2,6,-2,10],[2,6,2,10]],
 [[-4,-12,4,-12,4,-4,12,-4,12,4,4,4,4,12,-4,12,-4,4,-12,4,-12,-4,-4,-4,-4,-12]],
 [[-11,-11,-5,-9,6,3,3,6,-9,-5,-11,-11],[1,8,8,1],[5,5,11,11],[11,-11,9,-5,5,-1,1,-5,5,-9,11,-11],[-3,3,-11,11],[-8,2,-2,8]],
 [[-11,11,6,-6],[2,-1,1,-7,12,-12,7,-1,2,-1],[-10,4,-4,10]],
 [[-5,-12,5,-12],[3,-12,3,-5,11,8,9,11,-9,11,-11,8,-3,-5,-3,-12],[-6,1,0,0,6,1]],
 [[0,-13,4,-4,12,0,4,4,0,13,-4,4,-12,0,-4,-4,0,-13],[-9,-9,-7,-7],[9,9,7,7],[-9,9,-7,7],[9,-9,7,-7]],
 [[0,11,-10,5,-12,-5,-5,-2,0,-12,5,-2,12,-5,10,5,0,11],[-5,-2,0,9,5,-2]],
 [[-5,7,-5,-8,9,-12,9,5,6,8,2,7,2,4,5,2,9,2],[-5,7,-8,11,-12,10,-12,7,-9,5,-5,5],[-5,-4,9,-8]],
 [[-10,9,-10,-2,-6,-8,10,-12,9,1,4,7,-10,9],[-12,12,5,-6],[-3,3,-3,-3]],
 [[-10,7,-4,0,0,-1,4,0,10,7,8,11,0,9,-8,11,-10,7],[-10,-2,-12,-6],[-4,-6,-5,-11],[4,-6,5,-11],[10,-2,12,-6]],
 [[0,-13,4,-4,13,0,4,4,0,13,-4,4,-13,0,-4,-4,0,-13],[-3,0,0,3,3,0,0,-3,-3,0]]
]
var h
var g
var r
var pick=0
var j=0
var n=0
var deep=false
var confirm=false
var newgame=false
func setup(hud):
	h=hud
	g=h.g
	r=g.classes
func enter(hud,starting=false):
	setup(hud)
	newgame=starting
	pick=0 if newgame else r.slot(0)
	j=0 if newgame else r.selected(pick)
	n=0
	deep=false
	confirm=false
	if not starting:g.show_screen("classes")
func back():
	if confirm:confirm=false
	elif deep:deep=false
	else:g.show_screen("")
func act(id):
	var cmd=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	if cmd=="pick":
		pick=i
		j=0 if newgame else r.selected(pick)
		n=0
	elif not newgame:
		match cmd:
			"equip":r.assign(pick,i)
			"off":r.unpair()
			"tree":
				j=i
				deep=true
				n=0
			"node":n=i
			"activate":r.activate(pick,j)
			"learn":
				if r.learn(pick,j,n):g.snd("loot")
			"refund":
				if confirm:
					r.refund(pick,j)
					n=0
				else:
					confirm=true
					return
	confirm=false
func color(c):return PALETTE[BOOK[c][3]]
func emblem(p,c,scale=1.):
	var col=color(c)
	h.draw_circle(p,22*scale,h.ink,true,-1,true)
	h.draw_arc(p,21*scale,0,TAU,48,Color(col,.68),1.3,true)
	for stroke in SIGILS[c]:
		var points=PackedVector2Array()
		for a in range(0,stroke.size(),2):points.append(p+Vector2(stroke[a],stroke[a+1])*scale)
		h.draw_polyline(points,col,1.8*scale,true)
func draw(hud,starting=false):
	setup(hud)
	newgame=starting
	var x=h.cx-606.
	var y=h.cy-334.
	h.box(x,y,1212,668,Color("091922fc"),h.edge,18,2)
	h.box(x+6,y+6,1200,656,Color.TRANSPARENT,Color(h.edge,.36),14)
	var title="Deine erste Klasse" if newgame else (BOOK[pick][0]+"   /   Talente" if deep else "Klassen kombinieren")
	h.text(x+29,y+16,title,32,h.white,h.serif,false,595)
	var tip="Die Wahl bestimmt deinen Start. Du kannst später alle Klassen lernen."
	if deep:tip="2 Punkte pro Stufe. In jeder ausgerüsteten Klasse wirkt eine Unterklasse."
	elif not newgame:tip="1   "+r.label(r.slot(0))+"    ·    100 % EP            2   "+r.label(r.slot(1))+"    ·    50 % EP zusätzlich"
	h.text(x+31,y+60,tip,16,h.gold,h.bold,false,815)
	if not newgame:
		h.btn(x+694,y+18,143,41,"Grimoire","codex",1,16)
		h.btn(x+845,y+26,148,45,"Schmiede  K","skills",3,16)
		h.btn(x+1000,y+26,118,45,"Berufe  Z","profession",3,16)
		h.btn(x+1126,y+26,55,45,"‹" if deep else "×","back",0,26)
	else:
		h.text(x+1168,y+37,"2   /   2",15,h.gold,h.bold,true)
		h.text(x+982,y+32,g.new_name,24,h.white,h.serif,true,264)
	h.line(x+28,y+94,1156)
	if deep:constellation(x+28,y+106)
	else:overview(x+28,y+106)
func overview(x,y):
	for c in 16:
		var col=color(c)
		var xx=x+186*(c%4)
		var yy=y+117*int(c/4)
		var focused=h.keyrect(xx,yy,177,108,"cl:pick:"+str(c))
		var equipped=not newgame and r.active(c)
		h.box(xx,yy,177,108,h.tint if focused else (Color("2d3d47") if c==pick else Color("132833")),h.gold if c==pick else (col if equipped else Color("284351")),10,2 if c==pick else 1)
		emblem(Vector2(xx+32,yy+33),c,.98)
		h.text(xx+62,yy+16,D.SCHOOL[BOOK[c][3]],13,col,h.bold,false,109)
		h.text(xx+62,yy+35,BOOK[c][1] if newgame else "Stufe "+str(r.training(c).level),14,h.sub,h.body,false,106)
		h.text(xx+14,yy+63,BOOK[c][0],20,h.white,h.serif,false,122 if equipped else 152)
		if equipped:
			h.draw_circle(Vector2(xx+155,yy+76),12,h.gold,true,-1,true)
			h.text(xx+155,yy+67,1 if c==r.slot(0) else 2,14,h.ink,h.bold,true)
		if not newgame:
			var t=r.training(c)
			h.bar(xx+14,yy+95,149,4,1. if t.level==r.MAX else float(t.xp)/r.need(t.level),col)
	var q=x+748
	var row=BOOK[pick]
	var col=color(pick)
	h.box(q,y,408,459,h.panel,Color(col,.55),12)
	emblem(Vector2(q+43,y+43),pick,1.15)
	h.text(q+84,y+13,row[0],26,h.white,h.serif)
	var start=g.battle.SK[0][pick][0]+"   +   "+g.battle.SK[1][row[4]][0]
	var t="Q    "+start if newgame else (r.label(pick)+"   ·   "+str(r.left(pick))+" Talentpunkte frei")
	h.text(q+85,y+50,t,15,col,h.bold,false,307)
	h.line(q+20,y+85,368,Color(col,.32))
	h.text(q+21,y+99,row[1],20,h.white,h.bold,false,206)
	var mp=D.MANA[pick] if newgame or not r.active(pick) else r.mana(pick)
	var cd=D.CD[pick] if newgame or not r.active(pick) else r.cooldown(pick)
	h.text(q+304,y+102,"%d Mana  ·  %s s"%[mp,str(snappedf(cd,.1)).trim_suffix(".0")],15,h.cyan,h.bold,true,157)
	h.para(q+21,y+132,row[2],373,16,h.sub,21)
	h.text(q+21,y+197,"KOMBO    /    ZUERST "+row[0].to_upper(),13,h.gold,h.bold)
	h.para(q+21,y+222,D.CHAIN[row[3]],373,16,h.white,21)
	h.line(q+21,y+275,365)
	h.text(q+21,y+289,"UNTERKLASSEN",13,h.gold,h.bold)
	for a in 7:
		var xx=q+20+(a%2)*188
		var yy=y+314+int(a/2)*34
		var chosen=not newgame and r.selected(pick)==a and r.is_trained(pick,a,0)
		var over=h.keyrect(xx,yy,181,31,"" if newgame else "cl:tree:"+str(a))
		if over or chosen:h.box(xx,yy,181,31,h.tint)
		h.gem(xx+9,yy+15,6,g.battle.COLORS[row[5][a][1]])
		h.text(xx+22,yy+5,row[5][a][0],16,h.gold if chosen else h.white,h.bold if chosen else h.body,false,157)
	h.line(x,y+473,1156)
	if newgame:
		h.btn(x,y+488,189,49,"Zum Spiegel","back",3,17)
		h.text(x+215,y+489,"Nach der Ankunft",16,h.gold,h.bold)
		h.text(x+215,y+513,"Mit X eine zweite Klasse wählen. F6 öffnet dein Grimoire.",16,h.sub,h.body,false,560)
		h.btn(q,y+488,408,49,"Als "+row[0]+" beginnen","begin:"+str(pick),1,19)
	else:
		var main=r.slot(0)==pick
		var sec=r.slot(1)==pick
		var available=r.slot(1)>=0 or not main
		h.btn(x,y+487,226,49,"1   Hauptklasse" if main else ("1   Plätze tauschen" if sec else "1   Als Hauptklasse"),"" if main else "cl:equip:0",3 if main else 0,17)
		h.btn(x+235,y+487,240,49,"2   Ablegen" if sec else ("2   Plätze tauschen" if main and available else "2   Als Nebenklasse"),("cl:off" if sec else "cl:equip:1") if available else "",3 if sec else 0,17)
		h.text(x+491,y+490,"Kombofenster   ·   %d s"%(5+2*r.amount("chain")),15,h.gold,h.bold)
		h.text(x+491,y+513,"Beide Künste nacheinander",15,h.sub)
		h.btn(q,y+487,408,49,"Talente   ·   "+row[0],"cl:tree:"+str(j),1,18)

func node_label(i):
	var branch=BOOK[pick][5][j]
	if i==0:return g.battle.SK[1][branch[1]][0]
	if i==15:return D.CYCLE[branch[2]]
	return D.EFFECT[r.tree(pick,j)[i]][0]
func constellation(x,y):
	var row=BOOK[pick]
	var branch=row[5][j]
	var t=r.training(pick)
	var bound=t.selected==j
	var equipped=r.active(pick)
	var accent=g.battle.COLORS[branch[1]].lerp(h.white,.24)
	var count=r.count_bits(t.masks[j])
	h.text(x+4,y+1,"UNTERKLASSEN",13,h.gold,h.bold)
	for a in 7:
		var yy=y+28+a*62
		var b=row[5][a]
		var over=h.keyrect(x,yy,235,56,"cl:tree:"+str(a))
		var active=t.selected==a and r.is_trained(pick,a,0)
		h.box(x,yy,235,56,h.tint if over or j==a else h.panel,h.gold if j==a else Color("284351"),8)
		h.gem(x+17,yy+28,8,g.battle.COLORS[b[1]])
		h.text(x+34,yy+6,b[0],17,h.white,h.bold,false,190)
		var status="  ·  "+("aktiv" if equipped else "gewählt") if active else ""
		h.text(x+34,yy+31,str(r.count_bits(t.masks[a]))+" / 16"+status,14,h.green if active else h.sub)
	var mid=x+544
	h.box(x+247,y,594,457,Color("0c202c"),Color("314954"),10)
	for ring in [66,132,195]:
		h.draw_arc(Vector2(mid,y+230),ring,0,TAU,82,Color(accent,.08),1.2,true)
	for dot in 80:
		var v=Vector2(x+261+(dot*113)%567,y+12+(dot*dot*73)%433)
		h.draw_circle(v,1 if dot%3 else 1.65,Color(accent,.16))
	var pts=[]
	var counts=[1,3,4,4,3,1]
	for tier in 6:
		var w=144 if counts[tier]==4 else 160
		for a in counts[tier]:
			pts.append(Vector2(mid+(a-(counts[tier]-1)*.5)*w,y+38+tier*74))
	for i in 16:
		for prev in D.PARENTS[i]:
			var p=pts[prev]
			var to=pts[i]
			var have=r.is_trained(pick,j,prev)
			var col=h.gold if have and r.is_trained(pick,j,i) else (Color(accent,.75) if have else Color("395669"))
			h.draw_line(p,to,col,2.1 if have else 1.45,true)
	for i in 16:
		var p=pts[i]
		var have=r.is_trained(pick,j,i)
		var ready=r.available(pick,j,i)
		var hover=h.keyrect(p.x-68,p.y-21,136,62,"cl:node:"+str(i))
		var col=h.gold if have else (accent if ready else h.muted)
		if hover or n==i:
			h.draw_circle(p,24,Color(col,.15),true,-1,true)
			h.draw_arc(p,22,0,TAU,44,h.white if hover else h.gold,1.3,true)
		h.draw_circle(p,17,h.ink,true,-1,true)
		h.draw_arc(p,16,0,TAU,44,col,2.1 if have else 1.4,true)
		if i==15 or i==0:
			h.gem(p.x,p.y,11,col)
			h.gem(p.x,p.y,6,h.ink)
			if i==15:h.gem(p.x,p.y,3,h.white)
		else:
			var sym=r.tree(pick,j)[i]
			var symbol="spell"
			if sym in ["blade","art","critical","giant","thirst","finish","near","tempo"]:symbol="sword"
			elif sym in ["potion","leech","heal","last","ward","castheal","armor","focus"]:symbol="potion"
			elif sym in ["dash","echo","pace","rollmana","counter","haste","duo"]:symbol="roll"
			elif sym in ["far","mark","bite","fresh","chain"]:symbol="arrow"
			h.icon(symbol,p,col,.41)
		var label=node_label(i)
		var width=clampf(h.bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14,60,142)
		h.box(p.x-width*.5,p.y+18,width,21,Color("0c202c"),Color.TRANSPARENT,4)
		h.text(p.x,p.y+19,label,14,h.white if n==i or hover else col,h.bold,true,width-6)
	var right=x+853
	var known=r.is_trained(pick,j,n)
	var ready=r.available(pick,j,n)
	var val=r.left(pick)
	h.box(right,y,303,457,h.panel,Color("314954"),10)
	h.text(right+16,y+14,branch[0],24,h.white,h.serif,false,270)
	h.text(right+16,y+51,"Stufe %d    ·    "%t.level+("%d / %d EP"%[t.xp,r.need(t.level)] if t.level<r.MAX else "Maximum"),15,h.sub,h.bold)
	h.bar(right+16,y+80,271,6,float(t.xp)/r.need(t.level) if t.level<r.MAX else 1.,accent)
	h.text(right+16,y+98,"%d Talentpunkt%s frei"%[val,"" if val==1 else "e"],16,h.gold,h.bold)
	h.line(right+16,y+136,271)
	h.text(right+16,y+152,"MEISTERGABE" if n==15 else ("KLASSENELEMENT" if n==0 else "PASSIVES TALENT"),13,accent,h.bold)
	h.text(right+16,y+178,node_label(n),23,h.white,h.serif,false,269)
	var effect=""
	if n==15:effect="Nach "+row[1]+"   ·   "+D.ENDING[branch[2]]
	elif n==0:
		effect=row[1]+" erhält das Element "+node_label(0)+". "+g.battle.SK[1][branch[1]][2]
	else:effect=D.EFFECT[r.tree(pick,j)[n]][1]
	h.para(right+16,y+220,effect,270,16,h.white,22)
	var info=""
	if known:info="Wirkt im Kampf." if equipped and bound else "Gelernt. Nur auf aktivem Pfad wirksam."
	elif not ready:
		var labels=[]
		for p in D.PARENTS[n]:labels.append(node_label(p))
		info="Zuerst "+" oder ".join(labels)+"."
	elif val==0:info="Bei jedem Klassenaufstieg erhältst du zwei Punkte."
	else:info="Ein verbundener Vorgänger genügt." if n!=0 else "Hier beginnt deine Spezialisierung."
	h.para(right+16,y+323,info,271,15,h.green if known else h.sub,19)
	var learn=ready and val>0
	h.btn(right+15,y+393,273,48,"Gelernt" if known else ("Lernen  ·  1 Punkt" if learn else ("Punkte fehlen" if ready else "Gesperrt")),"cl:learn" if learn else "",1 if learn else 0,17)
	h.line(x,y+473,1156)
	h.btn(x,y+487,235,49,"‹   Alle Klassen","back",3,17)
	var enabled=count>0 and not bound
	var mode="Unterklasse wählen" if enabled else ("Unterklasse gewählt" if count else "Zuerst Element lernen")
	h.btn(x+247,y+487,265,49,mode,"cl:activate" if enabled else "",1 if enabled else 0,17)
	var status="Klasse ist abgelegt"
	if equipped:status=("Hauptklasse" if r.slot(0)==pick else "Nebenklasse")+"   ·   "+r.label(pick)
	h.text(x+531,y+491,status,16,h.green if equipped else h.gold,h.bold,false,310)
	h.text(x+531,y+513,"Nur der gewählte Pfad zählt.",15,h.sub)
	h.btn(right,y+487,303,49,("%d Punkte zurückgeben?"%count if count!=1 else "1 Punkt zurückgeben?") if confirm else "Diesen Pfad zurücksetzen","cl:refund" if count else "",2 if confirm else 3,16)
func hotbar(hud,compact):
	setup(hud)
	var x=h.cx-(282 if compact else 222)
	var y=h.H-(72 if compact else 80)
	var step=174 if compact else 158
	var width=106 if compact else 100
	var b=g.battle
	h.btn(x,y,width,54,"Klassen X","classes",3,15)
	x+=width+6
	for i in 2:
		var c=r.slot(i)
		var linked=c>=0 and r.chain_for(c)
		var hover=h.keyrect(x,y,step-6,54,"art:"+str(i) if c>=0 else "classes")
		var col=h.gold if linked else (color(c) if c>=0 else h.muted)
		h.box(x,y,step-6,54,h.tint if hover else h.dark,col if linked else h.edge,9,2 if linked else 1)
		h.text(x+17,y+14,str(i+1),19,col,h.bold,true)
		h.text(x+33,y+7,BOOK[c][1] if c>=0 else "Nebenklasse",15,h.white,h.bold,false,step-46)
		var stat="+ Auswählen"
		if c>=0:
			stat=("%.1f s"%b.art_cd[i]) if b.art_cd[i]>.01 else (("Kombo %.1f s"%b.link_time) if linked else str(r.mana(c))+" Mana")
		h.text(x+33,y+29,stat,13,col,h.bold)
		x+=step
	if compact:
		h.box(x,y,104,54,h.dark,h.edge,9)
		h.keyrect(x,y,104,54,"skills")
		h.text(x+52,y+7,"Q  ·  "+b.skill_name(),14,h.cyan,h.bold,true,95)
		h.text(x+52,y+29,"Stufe "+str(g.s.lv),13,h.sub,h.bold,true)
