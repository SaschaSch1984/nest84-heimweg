extends RefCounted
const Coins=preload("res://coins810.gd")
## A small illustrated elevation doubles as a five-stage progress indicator.
func _poly(h,x,y,points,color):
	var pts=PackedVector2Array()
	for p in points:pts.append(Vector2(x+p[0],y+p[1]))
	h.draw_colored_polygon(pts,color)
func _view(h,x,y,t,tone):
	var oak=Color("2a2531")
	var glow=Color("ffd986")
	h.box(x,y,625,138,Color("263c57"))
	h.draw_circle(Vector2(x+549,y+56),32,Color("ffcc80"))
	for p in [[462,20],[590,18],[353,32],[585,51],[397,14],[513,13]]:
		h.gem(x+p[0],y+p[1],2,Color("eed9d7"))
	_poly(h,x,y,[[211,138],[376,65],[394,74],[453,35],[544,92],[582,60],[625,86],[625,129],[616,138]],Color("42536b"))
	_poly(h,x,y,[[225,138],[381,84],[432,73],[549,108],[591,89],[625,101],[625,129],[616,138]],Color("243349"))
	for p in [[337,29],[382,59],[404,49],[398,33],[568,62],[578,35],[601,70]]:
		var u=x+p[0]
		var v=y+134-p[1]
		for k in 3:
			var s=p[1]*(.15+k*.045)
			_poly(h,u,v+p[1]*k*.18,[[0,0],[s,p[1]*.6],[-s,p[1]*.6]],Color("16293b"))
	h.box(x,y+128,625,10,Color("152330"),Color.TRANSPARENT,5)
	x+=487
	y+=130
	if t<=1:
		for i in 12:
			for j in 1+((i*5)%7 if (i<4 or i>8) else i%2):
				h.box(x-54+i*9,y-6*(j+1),8,5,Color("ac8880"),Color.TRANSPARENT,1)
		if t==0:
			_poly(h,x,y,[[-57,-64],[-52,-69],[2,-9],[-4,-6]],oak)
			h.box(x-48,y-61,9,44,oak)
			return
	var floors=maxi(t-1,1)
	var top=-22*floors-4
	for floor in floors:
		var off=-22*floor-22
		var size=43+floor*3
		if t>1:
			h.box(x-size,y+off,size*2,22,Color("e9ab78"),oak,1,2)
			for s in [-1,1]:
				for d in [11,33]:
					_poly(h,x+d*s,y+off,[[-7*s,1],[-4*s,1],[7*s,21],[4*s,21]],oak)
				h.box(x+22*s-7,y+off+2,14,18,oak,Color.TRANSPARENT,1)
				for k in [0,5]:h.box(x+22*s+k-4,y+off+5,3,11,glow,Color.TRANSPARENT,1)
		else:
			h.box(x-55,y+off,110,5,Color("c49158"))
		for k in [-1,0,1]:h.box(x+size*k-2,y+off,4,22,oak)
	if t>1:
		h.box(x-8,y-20,16,20,oak,Color.TRANSPARENT,5)
		h.box(x-33,y+top-16,9,20,oak)
		h.box(x+1,y+top-49,2,31,oak)
		_poly(h,x,y+top,[[3,-49],[29,-44],[19,-40],[26,-34],[3,-37]],tone.lightened(.3))
		_poly(h,x,y+top,[[-61,5],[-42,-26],[42,-26],[61,5]],oak)
		_poly(h,x,y+top,[[-54,1],[-39,-22],[39,-22],[54,1]],tone)
		_poly(h,x,y+top,[[-25,3],[0,-27],[25,3]],oak)
		h.draw_circle(Vector2(x,y+top-7),5,glow)
	else:
		for s in [-1,1]:
			h.box(x+53*s-2,y-65,4,65,Color("c49158"))
			_poly(h,x,y,[[0,-59],[56*s,-23],[56*s,-18],[0,-53]],oak)
		h.box(x-60,y-48,120,4,Color("c49158"))

func _ledger(a,h,x,y):
	var rows=a.d.history
	h.box(x,y,970,460,h.panel)
	h.text(x+18,y+12,"Bautagebuch",24,h.white,h.serif)
	h.text(x+203,y+17,"Die ältesten Einträge weichen nach 40 Meldungen.",15,h.sub)
	h.btn(x+667,y+9,96,34,"Neuer","city:newer" if a.journal>0 else "",0,15)
	h.text(x+809,y+16,"%d / %d"%[a.journal+1,(rows.size()-1)/10+1],16,h.gold,h.bold,true)
	h.btn(x+855,y+9,96,34,"Älter","city:older" if rows.size()>(a.journal+1)*10 else "",0,15)
	for i in 10:
		var l=a.journal*10+i
		if l>=rows.size():break
		var v=y+55+i*33
		if i%2==0:h.box(x+14,v,942,32,h.ink)
		h.text(x+25,v+5,rows[l],17,h.red if "Verfall" in rows[l] else h.white,h.body,false,917)
	h.line(x+17,y+390,935)
	h.text(x+19,y+398,"Täglich bauen Trupps mit Stadtmaterial. Große Häuser kosten mehr Unterhalt. Bei Mangel verfallen sie.",16,h.sub,h.body,false,930)
	h.text(x+19,y+424,"Der Rat wechselt alle drei Tage den Schwerpunkt. Mit Vorrang lenkst du den ersten Trupp zu einem Haus.",16,h.gold,h.body,false,930)

func draw(a,h,x,y):
	var d=a.d
	h.box(x,y,970,58,h.panel)
	h.text(x+16,y+7,"Wohlstand   %d %%"%a.prosperity(),18,h.gold,h.bold,false,181)
	h.bar(x+16,y+37,173,7,a.prosperity()/100.,h.gold)
	for j in 4:
		var u=x+204+j*103
		h.text(u,y+5,["Arbeitskräfte","Überschuss","Material","Münzen"][j],14,h.sub)
		h.text(u,y+23,[str(d.workers)+" / 17",str(d.supplies)+" Essen",d.stock,Coins.short(a.g.s.coins)][j],21,[h.white,h.green,h.cyan,h.gold][j],h.bold,false,148 if j==3 else 97)
	h.btn(x+661,y+8,116,42,"Ausbau" if a.meeting else "Stadtrat","city:council",1 if a.meeting else 0,17)
	h.btn(x+786,y+8,174,42,"Zum Ausbau" if a.journal>=0 else "Bautagebuch","city:journal",3,18)
	y+=68
	if a.meeting:
		_council(a,h,x,y)
		return
	if a.journal>=0:
		_ledger(a,h,x,y)
		return
	var i=a.selected
	for j in 6:
		var v=y+78*j
		var hi=h.keyrect(x,v,293,70,"city:select:"+str(j))
		var bg=h.tint if i==j else h.panel
		var stage=a.tier(d.sites[j])
		h.box(x,v,293,70,bg.lightened(.08) if hi else bg,h.gold if i==j else Color.TRANSPARENT,9)
		var c=a.COLORS[j].lightened(.28)
		h.gem(x+19,v+22,9,c)
		h.text(x+38,v+8,a.NAMES[j],20,h.white,h.bold,false,170)
		if d.focus==j:h.text(x+212,v+11,"Vorrang",15,h.gold,h.bold)
		h.text(x+38,v+33,a.PHASE[stage],15,h.muted if stage<2 else h.sub)
		h.text(x+216,v+32,"%d / 100"%d.sites[j],15,c,h.bold,true)
		h.bar(x+38,v+56,237,5,d.sites[j]/100.,c)
	x+=305
	h.box(x,y,665,460,h.panel)
	x+=20
	var score=d.sites[i]
	var stage=a.tier(score)
	var color=a.COLORS[i].lightened(.35)
	_view(h,x,y+16,stage,a.COLORS[i])
	h.text(x+18,y+30,a.DISTRICTS[i].to_upper(),15,h.gold,h.bold)
	h.text(x+16,y+53,a.NAMES[i],33,h.white,h.serif,false,299)
	h.text(x+18,y+105,"%s   ·   %d Baupunkte"%[a.PHASE[stage],score],18,color,h.bold,false,314)
	var target=["zur Baustelle","zum Werkhaus","zum Zunfthaus","zum Wahrzeichen","zur Vollendung"][stage]
	var left=a.LIMIT[stage+1]-score
	h.text(x,y+166,"Noch %d bis %s"%[left,target] if left else "Voll ausgebaut",18,h.white,h.bold)
	if d.change[i]!=0:
		h.text(x+553,y+166,"Zuletzt   %+d"%d.change[i],17,h.red if d.change[i]<0 else h.green,h.bold,true,137)
	h.bar(x,y+195,625,7,(score-a.LIMIT[stage])/float(a.LIMIT[stage+1]-a.LIMIT[stage]),color)
	h.text(x,y+214,a.TALES[i][stage],19,h.gold,h.serif,false,624)
	h.para(x,y+245,a.FIT[i],625,17,h.sub,21)
	var near=a.close_enough()
	var used=d.paid[i]==a.g.s.day
	var free=d.help!=a.g.s.day
	var payment=a.payout(i) if not used else "Morgen wieder"
	h.btn(x,y+297,199,44,"4 Material   +12","city:build" if d.stock>=4 and left else "",1 if d.stock>=4 and left else 0,17)
	h.btn(x+207,y+297,197,44,"8 Kupfer   +10","city:pay" if a.g.s.coins>=8 and left else "",0,17)
	h.btn(x+412,y+297,213,44,"Helfen   +16" if free else "Heute geholfen","city:help" if near and free and left else "",0,17)
	h.btn(x,y+349,253,43,"Vorrang aufheben" if d.focus==i else "Vorrang geben","city:focus",3,17)
	h.btn(x+261,y+349,364,43,payment if near else "Zum Haus gehen   ·   "+payment,"city:visit" if not near or (not used and stage>=2) else "",0,17)
	h.text(x,y+399,"Vor Ort kannst du täglich einmal mithelfen und jedes offene Haus besuchen.",15,h.muted,h.body,false,625)
	h.text(x,y+425,a.note if a.note else d.event,16,h.green if a.note else h.cyan,h.bold,false,625)

func _council(a,h,x,y):
	var c=a.d.council812
	var day=a.d.last
	var value=a.council.freight(a)
	var flag=h.red if value>0 else h.green if value<0 else h.gold
	var note="Geleitschutz bis Tag %d   ·   +15 %%"%(c.blocked-1) if value>0 else "Marktfest bis Tag %d   ·   −10 %%"%(c.fair-1) if value<0 else "Der Südweg ist frei"
	h.box(x,y,970,92,h.panel)
	h.text(x+20,y+8,"Stadtrat von Aurecanto",27,h.white,h.serif)
	h.text(x+21,y+51,c.plan,17,h.gold,h.bold,false,620)
	h.line(x+653,y+47,290)
	h.text(x+653,y+14,"Stadtkasse",17,h.sub)
	h.text(x+800,y+12,Coins.short(c.cash),20,h.gold,h.bold)
	h.text(x+653,y+54,"Heute",17,h.sub)
	h.text(x+800,y+54,"%+d Kupfer"%c.balance,17,h.red if c.balance<0 else h.green,h.bold)
	y+=102
	h.box(x,y,390,300,h.panel)
	h.text(x+19,y+13,"Die Straße nach Süden",22,h.white,h.serif)
	h.gem(x+26,y+63,7,flag)
	h.text(x+43,y+51,note,17,flag,h.bold,false,332)
	h.text(x+19,y+84,"Überfallrisiko heute   ·   %d %%"%c.risk,16,h.sub)
	h.text(x+19,y+109,"%d Überfälle   ·   %d abgewehrt"%[c.raids,c.saved],16,h.sub,h.body,false,352)
	h.line(x+18,y+147,352)
	h.text(x+19,y+164,"Hilfe am Kräuterhaus",22,h.white,h.serif)
	var caption="Die Herberge ist frei"
	var text="Wenn ein Krieg Familien vertreibt, können sie mit einem Handelszug hier Zuflucht finden."
	if c.guests>0:
		caption="%d Gäste aus %s"%[c.guests,a.g.realms.DATIVE[c.origin]]
		text="Brot und Unterkunft bis Tag %d. Kommt vorher die Friedenspost, können sie früher heim."%(c.leave-1)
	h.text(x+19,y+202,caption,17,h.cyan,h.bold,false,354)
	h.para(x+19,y+232,text,352,15,h.sub,20)
	var u=x+400
	h.box(u,y,570,300,h.panel)
	h.text(u+18,y+13,"Aus dem Ratsbuch",22,h.white,h.serif)
	h.text(u+483,y+19,"Tag %d"%day,16,h.gold,h.bold,true,131)
	if c.news.is_empty():
		h.para(u+19,y+65,"Die Zünfte beraten jeden Morgen. Aus ihren Beiträgen bezahlen sie Bautrupps und Reiter. Ihre Beschlüsse gelten auch, wenn du auf Reisen bist.",518,18,h.sub,25)
	for j in c.news.size():
		var v=y+51+j*34
		if j%2==0:h.box(u+12,v,546,33,h.ink)
		var entry=c.news[j]
		h.text(u+20,v+6,entry,15,h.red if "Banditen" in entry else h.white,h.body,false,529)
	h.btn(x,y+311,190,45,"Zur Südwache","city:select:1",0,16)
	h.btn(x+200,y+311,190,45,"Kräuterhaus","city:select:2",0,16)
	h.btn(u,y+311,280,45,"Gildenbriefe","realms:news",3,16)
	h.btn(u+290,y+311,280,45,"Karawane","realms:trade",3,16)
