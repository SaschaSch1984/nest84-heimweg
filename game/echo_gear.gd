extends RefCounted
const Coins=preload("res://coins810.gd")
var g
var s={}
var a=[]
var flags=[false,false,false,false,false,false]
var amounts=[0,0,0,0,0,0]
var pick=0
var fire=0.
var howl=0.
var light=0.
var chain=0
var ask=false
const TYPES=["Glut","Rudel","Raum","Gruft","Eis","Blitz","Quelle","Wind","Schatten","Licht","Blut","Fels","Zeit"]
const SYNERGY=["Flammenaura","Rudelruf","Dimensionsspeicher","Seelenernte","Elementarharmonie","Sternenkrone"]
const NEED=[3,5,10,10,10,30]
const EFFECT=["Alle zwei Sekunden werden Gegner in vier Metern getroffen und entzündet.","Bei einer Beschwörung erscheint bis zu alle zwölf Sekunden ein weiterer Geisterwolf.","Deine gelernte Itembox bietet 120 zusätzliche Plätze.","Jeder besiegte Gegner gibt fünf zusätzliche Seelensplitter für dein Heer.","Zehn verschiedene Sternringarten verstärken allen Schaden um 15 %.","Bei weniger als 40 % Leben erhältst du 35 % Leben und sechs Sekunden Schutz. 60 s Pause."]
const RULES=["Glut","Rudel","Raum","Gruft","Ringarten","Legendäre"]
const VOICES=["Wegweiser","Sägesang","Schilf","Mondkind","Kreiszeichen","Nordstern","Glutkern"]
const WORDS=[
 ["„Den ersten Weg gehen wir zu zweit. Zieh mich, wenn der Nebel kommt.“","„Ich habe Angst vor Rost. Und davor, dass du den Weg vergisst.“","„Ich erinnere mich an deine Hände, als du noch keinen Namen hier hattest.“"],
 ["„Ich war einmal ein Beil für Brennholz. Der Rest ist eine lange Geschichte.“","„Der Geruch von Tanne bleibt. Auch auf einem Schlachtfeld.“","„Pflanz später einen Baum für mich.“"],
 ["„Halt Abstand und atme. Ich erreiche sie vor dir.“","„Wenn ich mich biege, vertrau mir.“","„Wir haben so oft gemeinsam geübt. Heute folge ich deiner Hand.“"],
 ["„Ich konnte den Mond auch unter der Erde hören.“","„Eine zweite Silhouette läuft immer neben deiner.“","„Wenn ich einmal zerbreche, behalte das Stück, in dem sich der Mond spiegelt.“"],
 ["„Die Rune am Griff heißt Heimkehr. Sprich sie noch nicht aus.“","„Ich zähle deine Herzschläge. Die Schrift verändert sich.“","„Das letzte Zeichen sieht aus wie die Pfote eines Hundes.“"],
 ["„Oben war es stiller. Dafür hatte ich dort niemanden.“","„Zeig mir noch einmal die Sterne am Stadttor.“","„Ich bleibe bei dir. Wer braucht schon einen Himmel?“"],
 ["„Noch warm. Warst du das am Amboss?“","„Die Esse war mein erstes Zuhause. Deine Hand ist das zweite.“","„Die Hitze macht mir nichts. Aber die Kälte, wenn du mich weglegst.“"]]
const ASPECT=["Funke","Wurzel","Echo"]
const TEXT=["Jeder dritte Waffentreffer löst eine Feuerwelle aus.","Jeder dritte Waffentreffer heilt dich und stärkt deinen Schutz.","Jeder dritte Waffentreffer gibt Mana und verkürzt die Abklingzeiten deiner Grimoire-Künste."]
func reset():
	s={}
	flags.fill(false)
	amounts.fill(0)
func init_save():
	g.s.saga.merge({"weapons":{},"focus_ring":0,"crown":0.})
	s=g.s.saga.weapons
	pick=clampi(g.s.saga.focus_ring,0,12)
	ask=false
	recount()
func spawn():pass
func clear():
	fire=0.
	howl=0.
	chain=0
	ask=false
func ringid(i):return g.inv.ritter+6+i
func has(k):return flags[k]
func recount():
	var seen={}
	amounts.fill(0)
	if g==null or not "rings" in g.s:return
	for finger in g.s.rings:
		for id in finger:
			if id>=ringid(0) and id<=ringid(12):
				var i=id-ringid(0)
				if i<4:amounts[i]+=1
				seen[i]=1
			if g.inv.ITEMS[id][1]==4 and (id<g.inv.arsenal.start or g.s.tough.get(id,100)>0):amounts[5]+=1
			if id==13:amounts[0]+=1
	amounts[4]=seen.size()
	for i in 6:flags[i]=amounts[i]>=NEED[i]
func current():return g.s.worn.get("weapon",0)
func voice():
	var d=g.inv.arsenal.current()
	if d.is_empty():return VOICES[mini(6,current())]
	return d.title.get_slice(" · ",1) if " · " in d.title else d.title
func whisper(tier):
	var d=g.inv.arsenal.current()
	if d.is_empty():return WORDS[mini(6,current())][tier]
	return ["„Als du mich in die Hand nahmst, roch der Wind nach "+d.house+".“","„Erkennst du mein Zeichen auch auf anderen Stücken? Sie erzählen dieselbe Geschichte.“","„An jede Kerbe erinnere ich mich. Auch an die, die du längst repariert hast.“"][tier]
func data():
	var id=current()
	if not id in s:s[id]={"xp":0,"path":-1,"bond":0,"visits":0,"dream":-1}
	return s[id]
func level(d):return mini(50,1+int(d.xp/6))
func factor():
	if g==null:return 1.
	var bonus=.15 if has(4) else 0.
	var d=s.get(current())
	if d!=null and d.path>=0 and g.s.tough.get(current(),100)>0:bonus+=.025+.006*level(d)+.03*d.bond
	return 1.+bonus
func kill(_u):
	if has(3):g.legion.offer(5)
func on_call(_id):
	if has(1) and howl<=0. and g.battle.spirits.size()<8:
		g.battle._summon([1,0,0,1],11.)
		howl=12.
func hit():
	if g.s.tough.get(current(),100)<=0:return
	var d=data()
	d.xp+=1
	if d.xp==10:g.toast("Deine Waffe flüstert   ·   F9   /   Lebende Waffen")
	if d.path<0:return
	chain+=1
	if chain<3:return
	chain=0
	var b=g.battle
	match d.path:
		0:
			g.pulse(g.a,Color("ff7e42"),4.5,.51)
			b._zone(g.a,4.5,[0,1,0,1],13.+level(d)*1.5)
		1:
			b._heal(5.+level(d)*.5)
			b.shield=maxf(1.6,b.shield)
			g.pulse(g.a,g.GREEN,1.9,.45)
		2:
			g.s.mp=minf(g.maxmp(),g.s.mp+7.+level(d)*.2)
			for id in g.codex.cooldowns:g.codex.cooldowns[id]=maxf(0.,g.codex.cooldowns[id]-1.)
			g.pulse(g.a,g.ICE,1.9,.45)
func tick(dt):
	if howl>0.:howl-=dt
	if has(0):
		fire-=dt
		if fire<=0.:
			fire=2.
			var burning=false
			for u in g.units:
				if not g.battle._hostile(u) or u.p.distance_squared_to(g.a)>16.:continue
				u.fire=maxi(u.fire,3)
				u.burn_cd=.6
				g.battle._damage(u,10.+g.s.lv*1.6,Color("ff7e42"))
				burning=true
			if burning:g.pulse(g.a,Color("ff8249"),4.,.55)
	if g.academy.trial():return
	if g.s.saga.crown>0.:g.s.saga.crown=maxf(0.,g.s.saga.crown-dt)
	if has(5) and g.s.saga.crown<=0. and g.s.hp<.4*g.maxhp() and g.s.hp>0:
		g.s.saga.crown=60.
		g.battle._heal(g.maxhp()*.35)
		g.battle.shield=maxf(g.battle.shield,6.)
		for i in 10:g.pulse(g.a+Vector2.UP.rotated(TAU*i/10.)*1.8,g.GOLD,.6,.77,1.33)
		g.toast("Sternenkrone   ·   Das Licht der dreißig Ringe")
func act(id):
	var cmd=id.get_slice(":",2)
	var i=int(id.get_slice(":",3))
	var d=data()
	var a=g.inv
	var z=g.saga
	var old=ask
	ask=false
	match cmd:
		"pick":
			pick=posmod(pick+i,TYPES.size())
			g.s.saga.focus_ring=pick
		"craft":
			if i not in [1,5]:return
			if not a.work.allowed(2):z.note=a.work.hint(2)
			elif g.academy.trial():z.note="Verlasse erst die Akademie."
			elif g.s.coins<12*i or a.ore_total()<i:z.note="Pro Ring brauchst du ein Erz und zwölf Kupfer."
			else:
				g.s.coins-=12*i
				a.use_ore(i)
				a.award(ringid(pick),i)
				a.trade_point(2)
				z.note="%d × "%i+a.notice
		"wear":
			var put=0
			for f in 10:
				while a.width(f)<3 and a.freeqty(ringid(pick))>0 and put<i:
					g.s.rings[f].append(ringid(pick))
					put+=1
			a.recount()
			z.note=str(put)+" angelegt. Unter U kannst du jeden Finger einzeln bestücken." if put else "Kein freier Ring im Gepäck oder alle Finger voll. Mit U prüfst du beide Hände."
		"aspect":
			if g.academy.trial():z.note="Verlasse zuerst den Übungsraum."
			elif d.xp<10:z.note="Erziele zehn normale Waffentreffer im Freien oder im Dungeon."
			else:
				d.path=i
				chain=0
				a.dress()
				z.note=voice()+"   ·   "+TEXT[i]
		"talk":
			if d.path<0:z.note="Wähle zuerst eine Bindung für die Waffe."
			else:
				var tier=mini(2,int(d.xp/60))
				g.story.dialog(voice(),whisper(tier),[["Ich höre dich.","saga:iron:listen:"+str(tier)],["Später","saga:page:7"]],"Stimme aus dem Stahl   /   "+a.label(current()))
		"listen":
			if i>d.dream:
				d.bond+=i-d.dream
				d.dream=i
			z.open(7)
			z.note="Euer Bund   ·   "+str(d.bond)+" / 3. Neue Erinnerungen bei 60 und 120 Treffern."
func draw(h,x,y,k):
	if k==6:draw_rings(h,x,y)
	else:draw_blade(h,x,y)
func draw_rings(h,x,y):
	h.text(x,y,"Ringmagie",31,h.white,h.serif)
	h.text(x+225,y+10,"%d Erz    /    %s    /    %d Ringe angelegt"%[g.inv.ore_total(),Coins.short(g.s.coins),g.s.rings.reduce(func(n,f):return n+f.size(),0)],16,h.gold,h.bold,false,612)
	for i in 6:
		var xx=x+i%2*432
		var yy=y+61+int(i/2)*113
		h.box(xx,yy,418,105,h.panel,h.green if flags[i] else Color("374c59"),9)
		h.text(xx+14,yy+11,SYNERGY[i],18,h.green if flags[i] else h.white,h.bold,false,232)
		h.text(xx+325,yy+13,"%s %d/%d"%[RULES[i],amounts[i],NEED[i]],14,h.gold,h.bold,true,163)
		h.para(xx+14,yy+42,EFFECT[i],390,15,h.sub,19)
	var yy=y+411
	h.btn(x,yy,43,43,"‹","saga:iron:pick:-1",3,22)
	h.text(x+173,yy+9,"Sternring  •  "+TYPES[pick],19,h.gold,h.bold,true,232)
	h.btn(x+303,yy,43,43,"›","saga:iron:pick:1",3,22)
	h.text(x+373,yy+12,str(g.inv.freeqty(ringid(pick)))+" frei im Gepäck",15,h.white,h.bold,false,173)
	h.btn(x+542,yy,146,43,"Anlegen","saga:iron:wear:1",0,16)
	h.btn(x+697,yy,153,43,"Alle anlegen","saga:iron:wear:30",3,16)
	if not g.inv.work.allowed(2):g.inv.work.button(h,x,yy+61,537,51,2)
	else:
		h.btn(x,yy+61,263,51,"1 Ring   ·   1 Erz + 12 K","saga:iron:craft:1" if g.inv.ore_total()>=1 and g.s.coins>=12 else "",1,16)
		h.btn(x+274,yy+61,263,51,"5 Ringe   ·   5 Erz + 60 K","saga:iron:craft:5" if g.inv.ore_total()>=5 and g.s.coins>=60 else "",3,16)
	h.btn(x+548,yy+61,302,51,"Finger und Ringe   U","packrings7",0,16)
func draw_blade(h,x,y):
	var d=data()
	var lv=level(d)
	h.text(x,y,"Lebende Waffen",31,h.white,h.serif)
	h.btn(x+645,y,206,43,"Ausrüstung   I","pack",3,16)
	h.box(x,y+64,848,176,h.panel,h.edge,10)
	g.saga.emblem(h,Vector2(x+87,y+151),7,55.)
	h.text(x+178,y+88,g.inv.label(current())+"    /    "+voice(),24,h.white,h.serif,false,640)
	h.text(x+178,y+128,"Stufe %d / 50    ·    %d Treffer    ·    Bund %d / 3"%[lv,d.xp,d.bond],17,h.gold,h.bold)
	h.bar(x+178,y+169,623,8,minf(1.,d.xp/300.),h.gold)
	h.text(x+178,y+191,"Noch %d Treffer bis zum Erwachen."%(10-d.xp) if d.xp<10 else "Bindung wählen oder jederzeit kostenlos wechseln.",16,h.sub,h.body)
	for j in 3:
		var xx=x+j*287
		h.box(xx,y+259,276,179,Color("152f3d"),h.gold if d.path==j else Color("385160"),10)
		h.btn(xx+12,y+272,252,42,ASPECT[j]+("   ✓" if j==d.path else ""),"saga:iron:aspect:"+str(j),1 if j==d.path else 3,18)
		h.para(xx+18,y+330,TEXT[j],240,16,h.white,23)
	h.btn(x,y+462,327,55,"Mit der Waffe sprechen","saga:iron:talk",1,17)
	h.para(x+353,y+466,"Erinnerungen bei 10, 60 und 120 Treffern. Jede Bindungsstufe verstärkt den ausgeteilten Schaden um 3 %.",486,16,h.sub,22)
