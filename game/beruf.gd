extends RefCounted
const Coins=preload("res://coins810.gd")
## Independent craft tracks. A speciality is just a reference to an unlocked
## technique. Calculate effects from equipment each time to avoid stacking.
var g
var selected=0
var note=""
var notice_until=0
var mode=0
const LEVELS=[1,3,6]
const NAMES=[
	["Klingenschliff","Plattenschmied","Erzleser"],
	["Wanderstiefel","Polsterung","Farbmagie"],
	["Mondfassung","Klingenring","Zehn Siegel"],
	["Raumstudium","Leichter Schritt","Raumquelle"],
	["Zauberfokus","Runenbindung","Kampfrunen"],
	["Kräuterkunde","Feldapotheke","Doppelansatz"]]
const EFFECT=[
	["+3 Angriff für Waffenhiebe.","+5 % Schutz. Reparaturen kosten halb so viel.","+1 Erz pro Gegner, der Erz hinterlässt."],
	["+6 % Tempo mit angelegten Stiefeln.","+18 Leben mit angelegtem Hemd.","+2 % Magie je gefärbtem Ausrüstungsteil, bis +10 %."],
	["+3 Mana pro Ring, höchstens +18.","+1 Angriff je geschmücktem Finger, bis +6.","+4 Leben je voll belegtem Finger, bis +40."],
	["Die Itembox erhält 50 % mehr Erfahrung.","Halbiert das Gewicht, das dich beim Laufen bremst.","+10 Mana und +1 Mana je 5 Itemboxstufen."],
	["+5 % Magie für deine Zauber.","+5 Mana je verzaubertem Ausrüstungsteil, bis +30.","+2 Angriff je verzaubertem Ausrüstungsteil, bis +8."],
	["Proviant aus dem Gepäck gibt 50 % mehr Leben oder Mana.","Jeder vierte Sieg bringt einen weiteren Heiltrank.","In der Werkstatt entstehen zwei Portionen zum Preis einer."]]
const MASTER=[
	"Jede Verstärkung deiner Waffe bringt zusätzlich +1 Angriff.",
	"Im Atelier färbst du deine Ausrüstung kostenlos.",
	"Mit zehn oder mehr Ringen erhältst du +5 % Magie.",
	"Ab Itemboxstufe 30 erhältst du +7 % Magie.",
	"Im Atelier kostet Verzaubern nur 15 statt 25 Kupfer.",
	"+10 Leben und +5 Mana für deine Reise."]
const HINT=[
	"Schmiede Waffen oder verstärke Ausrüstung im Atelier.",
	"Nähe Kleidung oder färbe ein Stück im Atelier.",
	"Fertige Ringe und Ketten. Mit U öffnest du das Ringmenü.",
	"Fertige Raumbeutel. Mit O erlernst du kostenlos die Itembox.",
	"Webe Mäntel oder verzaubere Ausrüstung im Atelier.",
	"Bereite Proviant zu oder backe Honigbrot auf deinem Hof."]
const PAIRS=[[0,4],[1,3],[2,5]]
const PAIR_NAME=["Runenstahl","Raumfutter","Lebenskreis"]
const PAIR_RULE=["Verzauberte Waffe","Rucksack und Raumbeutel","Drei oder mehr Ringe"]
const PAIR_EFFECT=["+4 Angriff","+12 Mana","+25 % Wirkung von Proviant"]
const TONES=[Color("f7b478"),Color("94d9ad"),Color("ffd573"),Color("8cd6fa"),Color("ccb0f9"),Color("7edbcc")]
const DIM=Color("93aab6")
const LINE=Color("3a5666")
const WELL=Color("102432")
const ACTIVE=Color("213937")
const NONE=Color("0c1b27")

func init_save():
	var s=g.s
	selected=0
	note=""
	mode=0
	var old=s.get("trade",[])
	var pref=s.get("specialty",[])
	s.trade=[]
	s.specialty=[]
	for i in 6:
		var xp=old[i] if old is Array and i<old.size() else 0
		var sel=pref[i] if pref is Array and i<pref.size() else -1
		s.trade.append(maxi(0,xp) if xp is int else 0)
		s.specialty.append(sel if sel is int and sel>=0 and sel<3 and s.trade[i]>=LEVELS[sel] else -1)

func level(job):
	return mini(10,g.s.trade[job])

func active(job):
	var which=g.s.specialty[job]
	return which if which>=0 and which<3 and level(job)>=LEVELS[which] else -1

func is_on(job,which):
	return active(job)==which

func master(job):
	return active(job)>=0 and level(job)>=10

func works(slot):
	var item=g.s.worn.get(slot,-1)
	return item>=0 and not g.inv.locked(item) and g.s.tough.get(item,100)>0

func ring_count():
	var n=0
	for hand in g.s.rings:
		for id in hand:
			if id<g.inv.arsenal.start or g.s.tough.get(id,100)>0:n+=1
	return n

func pair_ready(idx):
	for job in PAIRS[idx]:
		if active(job)<0 or level(job)<3:return false
	return true

func outfitted(idx):
	match idx:
		0:return works("weapon") and g.s.worn.weapon in g.s.enchanted
		1:return works("pack") and works("pouch")
		2:return ring_count()>=3
	return false

func pair_bonus(idx):
	return pair_ready(idx) and outfitted(idx)

func food_potency():
	return 100+(50 if is_on(5,0) else 0)+(25 if pair_bonus(2) else 0)

func bonuses():
	# Do not alter live stats here. This calculation is also used by the UI.
	var s=g.s
	var out={"attack":0,"guard":0,"mana":0,"life":0,"speed":0,"magic":0}
	match active(0):
		0:out.attack+=3
		1:out.guard+=5
	if master(0) and works("weapon"):out.attack+=mini(5,s.upgrades.get(s.worn.weapon,0))
	match active(1):
		0:
			if works("boots"):out.speed+=6
		1:
			if works("shirt"):out.life+=18
		2:
			var dyed=0
			for key in s.worn:
				if works(key) and s.worn[key] in s.dyed:dyed+=1
			out.magic+=2*mini(5,dyed)
	match active(2):
		0:out.mana+=3*mini(6,ring_count())
		1:
			var n=0
			for hand in s.rings:
				if hand.size()>0:n+=1
			out.attack+=mini(6,n)
		2:
			for i in 10:
				if g.inv.width(i)==3:out.life+=4
	if master(2) and ring_count()>=10:out.magic+=5
	if is_on(3,2):out.mana+=10+int(s.box_lv/5)
	if master(3) and s.box_lv>=30:out.magic+=7
	if active(4)>=0:
		var enchanted=0
		for key in s.worn:
			if works(key) and s.worn[key] in s.enchanted:enchanted+=1
		match active(4):
			0:out.magic+=5
			1:out.mana+=5*mini(6,enchanted)
			2:out.attack+=2*mini(4,enchanted)
	if master(5):
		out.life+=10
		out.mana+=5
	if pair_bonus(0):out.attack+=4
	if pair_bonus(1):out.mana+=12
	return out

func select(job,index):
	if job<0 or job>=6 or index< -1 or index>2:return ""
	if index>=0 and level(job)<LEVELS[index]:return "Ab Stufe %d wählbar."%LEVELS[index]
	g.s.specialty[job]=index
	g.inv.recount()
	g.save_game()
	return ("Aktiv   ·   "+NAMES[job][index]) if index>=0 else "Spezialisierung abgelegt. Dein Fortschritt bleibt erhalten."

func act(id):
	var cmd=id.get_slice(":",1)
	notice_until=Time.get_ticks_msec()+3300
	var j=int(id.get_slice(":",2))
	note=""
	match cmd:
		"open":
			if j not in range(6):return
			selected=j
			mode=0
			g.show_screen("profession")
		"choose":
			if j not in range(6):return
			selected=j
			mode=0
		"focus":
			if j in range(3):note=select(selected,-1 if j==active(selected) else j)
		"learn":note=g.inv.practice(selected)
		"craft":
			g.closet.act("i:desk:"+str(selected))
		"pairs":mode=1
		"page":mode=0

func _icon(h,at,j,c,scale=1.):
	h.draw_set_transform(at,0.,Vector2.ONE*scale)
	h.draw_circle(Vector2.ZERO,23,NONE,true,-1,true)
	h.draw_arc(Vector2.ZERO,22,0,TAU,48,Color(c,.45),1.2,true)
	var lines=[]
	match j:
		0:
			# Pattern-welded hammer and handle.
			lines=[[-11,13,3,-4],[0,-12,12,-2],[12,-2,7,3],[7,3,-6,-7],[-6,-7,0,-12]]
			h.gem(-10,-13,4,c)
		1:
			# Needle trailing the end of the thread.
			lines=[[13,-13,9,-7],[9,-7,-12,14],[-12,14,5,-11],[5,-11,13,-13]]
			h.draw_arc(Vector2(-4,-6),7,PI*.21,PI*1.63,23,c,1.8,true)
			h.draw_arc(Vector2(8,4),8,PI*1.14,PI*2.39,23,c,1.8,true)
		2:
			h.draw_arc(Vector2(0,4),10,-PI*.35,PI*1.35,40,c,2.4,true)
			lines=[[-8,-10,-5,-14],[-5,-14,5,-14],[5,-14,8,-10],[8,-10,0,-2],[0,-2,-8,-10],[-8,-10,8,-10]]
		3:
			lines=[[-13,-7,0,-14],[0,-14,13,-7],[13,-7,0,0],[0,0,-13,-7],[-13,-7,-13,7],[-13,7,0,14],[0,14,0,0],[0,14,13,7],[13,7,13,-7]]
		4:
			lines=[[-14,12,2,-4],[-14,9,-10,13]]
			h.gem(7,-7,9,c)
			h.gem(10,8,4,c)
			h.gem(-7,-12,4,c)
		5:
			lines=[[-6,-14,6,-14],[-4,-14,-4,-5],[-4,-5,-12,8],[-12,8,-8,13],[-8,13,8,13],[8,13,12,8],[12,8,4,-5],[4,-5,4,-14],[-8,3,8,3]]
			h.gem(-3,8,2.7,c)
			h.gem(5,6,2.,c)
	for e in lines:h.draw_line(Vector2(e[0],e[1]),Vector2(e[2],e[3]),c,2.1,true)
	h.draw_set_transform(Vector2.ZERO)

func _side(h,x,y):
	for j in 6:
		var top=y+j*74
		var c=TONES[j]
		var current=selected==j and mode==0
		var hover=h.keyrect(x,top,313,68,"job:choose:"+str(j))
		h.box(x,top,313,68,h.tint if hover or current else WELL,c if current else LINE,9,2 if current else 1)
		_icon(h,Vector2(x+34,top+34),j,c)
		h.text(x+69,top+7,g.inv.JOBS[j],18,c if current else h.white,h.bold,false,161)
		h.text(x+272,top+9,"%d / 10"%level(j),15,c,h.bold,true,73)
		var sel=active(j)
		var title=NAMES[j][sel] if sel>=0 else ("Fach wählen" if level(j)>0 else "Kostenlos erlernen")
		h.text(x+69,top+31,title,15,h.sub if sel<0 else c,h.body,false,227)
		for k in 10:h.box(x+69+k*23,top+55,20,5,c if k<level(j) else Color("364d57"),Color.TRANSPARENT,2)
	h.btn(x,y+452,313,47,"Zu den Klassen","classes",3,18)

func _buttons(h,x,y):
	var lv=level(selected)
	var price=g.inv.practice_cost(selected)
	var label="Kostenlos erlernen" if price==0 else "Üben   ·   %d Kupfer"%price
	var done=lv>=10
	if not g.inv.work.allowed(selected):g.inv.work.button(h,x,y,273,47,selected)
	else:h.btn(x,y,273,47,"Meisterstufe erreicht" if done else label,"" if done or g.s.coins<price else "job:learn",1 if not done else 3,18)
	h.btn(x+285,y,213,47,"Rezepte","job:craft",0,17)
	var count=0
	for i in 3:
		if pair_bonus(i):count+=1
	h.btn(x+510,y,221,47,"Kombinationen   %d / 3"%count,"job:pairs",3,16)

func _status(h,x,y):
	var b=bonuses()
	var t="Angriff +%d   ·   Schutz +%d %%   ·   Leben +%d   ·   Mana +%d   ·   Magie +%d %%   ·   Tempo +%d %%"%[b.attack,b.guard,b.life,b.mana,b.magic,b.speed]
	h.box(x,y,731,38,NONE,LINE,8)
	h.text(x+365,y+9,t,16,h.cyan,h.bold,true,712)

func _details(h,x,y):
	var j=selected
	var c=TONES[j]
	var lv=level(j)
	var current=active(j)
	h.text(x+1,y+1,g.inv.JOBS[j]+"   ·   Stufe %d"%lv,26,h.white,h.serif,false,473)
	h.text(x+613,y+8,Coins.short(g.s.coins),17,h.gold,h.bold,true,210)
	var notify=note!="" and Time.get_ticks_msec()<notice_until
	h.text(x+2,y+41,note if notify else HINT[j],17,h.gold if notify else h.sub,h.body,false,726)
	for i in 3:
		var row=y+80+i*83
		var on=current==i
		var avail=lv>=LEVELS[i]
		var hover=avail and h.keyrect(x,row,731,75,"job:focus:"+str(i))
		var tone=c if on else h.white if avail else DIM
		h.box(x,row,731,75,ACTIVE if on else h.tint if hover else WELL,c if on else LINE,9)
		var line=Vector2(x+36,row+37)
		if i<2:h.draw_line(line+Vector2(0,19),line+Vector2(0,65),c if lv>=LEVELS[i+1] else LINE,1.6,true)
		h.draw_circle(line,19,NONE,true,-1,true)
		h.draw_arc(line,18,0,TAU,36,c if avail else LINE,1.75,true)
		h.text(line.x,row+26,str(LEVELS[i]),17,tone,h.bold,true)
		h.text(x+72,row+10,NAMES[j][i],19,tone,h.bold,false,478)
		h.text(x+72,row+40,EFFECT[j][i],16,h.sub if avail else DIM,h.body,false,493)
		var fill=Color("2e5248") if on else Color("1f4151") if avail else NONE
		h.box(x+576,row+17,140,41,fill,c if on else LINE,8)
		var status=("Ablegen" if hover else "Aktiv") if on else "Wählen" if avail else "Ab Stufe %d"%LEVELS[i]
		h.text(x+646,row+27,status,16,c if on else h.white if avail else h.muted,h.bold,true,129)
	h.box(x,y+331,731,62,Color("282b25") if master(j) else NONE,h.edge if master(j) else LINE,9)
	h.gem(x+36,y+362,14,h.gold if master(j) else DIM)
	h.gem(x+36,y+362,7,NONE)
	h.text(x+72,y+340,"Meisterbonus   ·   "+("Aktiv" if master(j) else "Fach wählen" if lv==10 else "Ab Stufe 10"),16,h.gold if master(j) else h.muted,h.bold)
	h.text(x+72,y+365,MASTER[j],16,h.sub,h.body,false,643)
	_status(h,x,y+402)
	_buttons(h,x,y+452)

func _pairs(h,x,y):
	h.text(x+1,y+1,"Handwerk verbinden",26,h.white,h.serif)
	h.text(x+1,y+41,"Beide Berufe auf Stufe 3 bringen, je ein Fach und die passende Ausrüstung anlegen.",16,h.sub,h.body,false,727)
	for i in 3:
		var row=y+77+108*i
		var ready=pair_bonus(i)
		var tone=h.green if ready else h.gold if pair_ready(i) else h.muted
		h.box(x,row,731,100,ACTIVE if ready else WELL,h.green if ready else LINE,9)
		h.text(x+19,row+10,PAIR_NAME[i],20,h.white,h.bold)
		h.text(x+210,row+12,PAIR_EFFECT[i],17,tone,h.bold)
		h.text(x+19,row+44,PAIR_RULE[i],16,h.sub)
		h.text(x+19,row+70,"Aktiv" if ready else "Ausrüstung fehlt" if pair_ready(i) else "Berufe vorbereiten",15,tone,h.bold)
		for n in 2:
			var j=PAIRS[i][n]
			var px=x+305+210*n
			var hover=h.keyrect(px,row+41,201,49,"job:choose:"+str(j))
			var c=TONES[j]
			h.box(px,row+41,201,49,h.tint if hover else NONE,c if level(j)>=3 and active(j)>=0 else LINE,7)
			_icon(h,Vector2(px+26,row+65),j,c,.79)
			h.text(px+52,row+45,g.inv.JOBS[j],15,c,h.bold,false,142)
			h.text(px+52,row+67,"Stufe %d / 3"%level(j) if level(j)<3 else "Fach wählen" if active(j)<0 else "Bereit",14,h.sub)
	_status(h,x,y+402)
	h.btn(x,y+452,355,47,"Zurück zu den Fächern","job:page",3,17)
	h.btn(x+367,y+452,364,47,"Ausrüstung öffnen","pack",0,17)

func draw(h):
	var p=h.pane("Berufe","Alle sechs Berufe parallel lernen   ·   Ein Fach je Beruf   ·   Freier Wechsel")
	var count=0
	for j in 6:
		var enabled=active(j)>=0
		if enabled:count+=1
		h.gem(p.x+798+j*31,p.y-48,10,TONES[j] if enabled else LINE)
		if not enabled:h.gem(p.x+798+j*31,p.y-48,5,NONE)
	h.text(p.x+876,p.y-86,"Fächer aktiv   %d / 6"%count,17,h.white,h.bold,true)
	_side(h,p.x,p.y)
	if mode==0:_details(h,p.x+331,p.y)
	else:_pairs(h,p.x+331,p.y)
