extends RefCounted
var g
var d={}
var decor
var timer=0.
var caution=0.
var sleeping=0.
var cursor=0
var pick=0
const SPOTS=[Vector2(7,25),Vector2(-28,15),Vector2(-46,31),Vector2(-50,59),Vector2(-71,74)]
const TITLES=["Die Münze im Schilf","Ein Hauch von Benzin","Der zweite Baum","Das Knacken der Leine","Eine Tür ohne Klinke","Der Schlüssel zur Eifel","Wächter des Heimwegs"]
const LESSON=["Schatzsuche","Apportieren","Magische Fährte","Illusionen durchschauen","Versteckte Eingänge","Gefahr wittern","Wächterruf"]
const TALE=[
 "Theo buddelt mit beiden Pfoten im Schlamm. Ein silberner Groschen rollt dir vor die Füße. Keine Krone, keine Sonne. Auf der Rückseite steht „Bundesrepublik Deutschland“.",
 "Es riecht nach warmem Metall und Zweitaktöl. Theo legt dir einen roten Lackspan vor die Füße. Er ist so stolz, als hätte er das ganze Moped gebracht.",
 "Von zwei identischen Bäumen wirft nur einer einen Schatten. Theo läuft geradewegs durch den anderen hindurch. Dahinter leuchten blaue Pfotenabdrücke.",
 "Es klickt. Nur einmal. Genau so klang früher der Karabiner seiner Leine. Theo dreht sich nach dir um und wartet auf die Worte, die du jeden Morgen gesagt hast.",
 "Die Wurzeln enden an einer Steinwand. Theo kratzt zweimal, dann noch einmal. Unter seiner Pfote dreht sich ein Messingrad. Eine schmale Treppe führt hinunter.",
 "Auf dem Kissen liegt ein Schlüssel mit einem zerkratzten Anhänger. „Nettersheim“. Theo legt den Kopf in deine Hand. Einen Augenblick riecht der ganze Raum nach eurem Flur.",
 "Du hörst das leise Kratzen seiner Krallen an der Haustür. Auf der anderen Seite der Tür bist du selbst und rufst ihn zum Spaziergang. Theo bleibt bei dir."]
const HINT=[
 "Am südlichen Flussufer hat er eine Fährte aufgenommen.","Etwas Rotes steckt unter den Wurzeln westlich der Brücke.","Theo bellt einen Baum an, der keinen Schatten hat.","Ein vertrautes Klicken lockt ihn nach Südwesten.","Er kratzt an einer Wand nahe der Windmühle.","Durchsuche mit ihm die Kammer hinter der Steinwand.","Erinnert euch zusammen an den letzten Spaziergang in der Eifel."]
const LOOT=[Vector2(36,48),Vector2(-24,55),Vector2(15,-40),Vector2(54,81),Vector2(-59,40),Vector2(86,65),Vector2(51,-61),Vector2(-85,-18)]
func reset():d={}
func init_save():
	g.s.saga.merge({"dog":{"stage":0,"collar":0,"pack":0,"day":0,"loot":0,"key":0,"recall":0.,"steal":0}})
	d=g.s.saga.dog
	cursor=0
	pick=0
func capacity():return 4*d.get("pack",0) if not d.is_empty() and g.s.theo_found else 0
func clear():
	decor=null
	sleeping=0.
	timer=0.
	caution=0.
func piece(pos,sz,col,rot=0.):
	var a=MeshInstance3D.new()
	var m=BoxMesh.new()
	m.size=sz
	m.material=g.solid(Color(col))
	a.mesh=m
	decor.add_child(a)
	a.position=pos
	a.rotation.x=rot
func dress():
	if is_instance_valid(decor):decor.visible=false;decor.queue_free()
	decor=Node3D.new()
	g.theo.rig.trunk.add_child(decor)
	if d.pack>0:
		var col=["","7f4b2d","1f6982","333d5b"][d.pack]
		for side in [-1,1]:
			piece(Vector3(.127*side,.043,.095),Vector3(.079,.154,.217),col)
			piece(Vector3(.13*side,.115,.095),Vector3(.091,.047,.224),"583820")
			piece(Vector3(.173*side,.08,.096),Vector3(.016,.038,.045),"f2be63")
			piece(Vector3(0,.122,.091+side*.061),Vector3(.268,.024,.024),"573727")
	if d.collar:
		piece(Vector3(0,.129,-.293),Vector3(.271,.048,.161),["","4ca9ce","db892c","ba3945"][d.collar],.38)
		piece(Vector3(0,.091,-.379),Vector3(.063,.078,.026),"efd06b")
func spawn():
	if not g.s.theo_found:return
	dress()
	markers()
func remove(k):
	if not k in g.npcs:return
	var o=g.npcs[k].ob
	g.actor_pool.erase(o)
	o.queue_free()
	g.npcs.erase(k)
	if g.near==k:g.near=""
	if g.track==k:g.track=""
func markers():
	if g.room=="":
		remove("scent")
		if d.stage<=4:g.new_npc("scent",SPOTS[d.stage],"",TITLES[d.stage])
		else:g.new_npc("scent",SPOTS[4],"","Versteckte Kammer")
		if d.stage>=1 and d.day!=g.s.day:g.new_npc("scentgold",LOOT[d.loot%LOOT.size()],"","Theos vergrabener Schatz")
func pet():
	if not g.s.theo_found:return
	g.hound.pet()
	g.s.saga.strokes+=1
	g.saga.note="Theo lehnt sich an dein Bein.   ·   "+str(g.s.saga.strokes)+" Streicheleinheiten"
	g.saga.discover()
	g.save_game()
func sleepover():
	if g.hound.away():g.hound.recall(false)
	if not g.s.theo_found:return
	if g.room in ["haus","taverne","wagen"]:sleeping=30.
	if g.s.day%3==0 and d.steal!=g.s.day:
		for id in range(g.inv.provisions,g.inv.ritter,2):
			if g.inv.freeqty(id)>0:
				d.steal=g.s.day
				g.inv.subtract(id,1)
				d.recall=0.
				g.toast("Theo hat "+g.inv.label(id)+" gemopst. Seine Nase ist wieder einsatzbereit.")
				break
func tick(dt):
	if not g.s.theo_found:return
	if not is_instance_valid(decor):spawn()
	if d.recall>0.:d.recall=maxf(0.,d.recall-dt)
	if sleeping>0.:
		sleeping=maxf(0.,sleeping-dt)
		if g.running:sleeping=0.
		var bed={"taverne":Vector2(9,-12),"haus":Vector2(5.5,-8.),"wagen":Vector2(2.61,5.51)}.get(g.room)
		if bed!=null and sleeping>0.:
			g.theo.position=g.v3(bed,1.)
			g.theo.rotation.y=1.6
			g.theo.rig.head.rotation.x=.39
	if d.stage<=0 or g.hound.away():return
	timer-=dt
	caution=maxf(0.,caution-dt)
	if timer>0.:return
	timer=1.
	if g.room=="" and d.day!=g.s.day and not "scentgold" in g.npcs:markers()
	if d.stage>=6 and not g.academy.trial():
		var foe=g.battle._nearest(g.a,11.+(6. if d.collar==1 else 0.))
		if foe!=null and caution<=0. and g.battle.calm>=4.:
			caution=4.
			g.snd("bark")
			g.pulse(foe.p,Color("ffbf64"),1.4,.7)
	if g.track in ["scent","scentgold","scentkey"] and g.track in g.npcs:
		var target=g.npcs[g.track].p
		var distance=g.a.distance_to(target)
		if distance<25. and d.stage>=2:
			var dir=g.a.direction_to(target)
			for i in 4:
				g.pulse(g.a+dir*minf(distance,i*.81+.84)+dir.orthogonal()*(.13 if i%2 else -.13),g.ICE,.18,.81)
		if distance<3. and g.track=="scentgold" and d.stage>=2:find_gold()
func overlay(h):
	if caution>2.7 and g.s.theo_found:
		h.box(h.cx-132,202,264,36,h.dark,h.edge,8)
		h.text(h.cx,211,"Theo wittert Gefahr",16,h.gold,h.bold,true)
func find_gold():
	if d.day==g.s.day or g.room!="" or not "scentgold" in g.npcs:return
	if g.a.distance_to(g.npcs.scentgold.p)>3.15:return
	d.day=g.s.day
	d.loot+=1
	var coins=(12+d.loot%9+(6 if d.collar==2 else 0))*(2 if g.saga.got(4) else 1)
	g.s.coins+=coins
	g.s.metal+=2
	g.snd("bark")
	g.pulse(g.dog,g.GOLD,1.3)
	remove("scentgold")
	g.toast("Theo bringt dir %d Kupfer und zwei Erz."%coins)
	g.save_game()
func interact(k):
	if not g.s.theo_found or k not in ["scent","scentkey","scentgold"]:return false
	if g.hound.away():g.hound.recall(false)
	if k=="scentgold":
		find_gold()
		return true
	if k=="scent" and d.stage>=5:
		g.enter("echo")
		return true
	if k=="scentkey" and d.stage>=7:
		g.story.dialog("Der alte Schlüssel",TALE[5],[["Theo kraulen","trail:pet"],["Zur Tür","walk:leave"]],"Die Kammer   /   Nettersheim")
		return true
	var i=d.stage
	var label=["Die Münze einstecken","Gut gemacht!","Durch das Trugbild","Gassi?","Die Treppe nehmen","Den Schlüssel drehen","Wir gehen zusammen."][i]
	g.story.dialog(TITLES[i],TALE[i],[[label,"saga:theo:next:"+str(i)],["Noch warten","close"]],"Theos Weg   /   "+str(i+1)+" von 7")
	return true
func act(id):
	var cmd=id.get_slice(":",2)
	var i=int(id.get_slice(":",3))
	var z=g.saga
	if not g.s.theo_found:
		g.trail.hint()
		return
	if g.hound.away() and cmd in ["walk","treasure","call"]:g.hound.recall(false)
	match cmd:
		"next":
			var key="scentkey" if i>=5 else "scent"
			if i!=d.stage or not key in g.npcs or g.a.distance_to(g.npcs[key].p)>3.15:return
			d.stage+=1
			g.snd("bark")
			if i==4:g.enter("echo")
			elif i==5:interact("scentkey")
			elif i==6:
				g.story.dialog("Theo, Wächter des Heimwegs","Du hörst zum ersten Mal seine Stimme. „Ich weiß noch, wo wir wohnen.“ Dann ist er wieder ganz Dackel und legt den Schlüssel in deinen Schuh.",[["Zur Tür","walk:leave"],["Theo streicheln","trail:pet"]],"Ein Band für zwei Welten")
			else:
				markers()
				g.show_screen("")
				g.track="scent"
				g.toast("Theo lernt   ·   "+LESSON[i])
		"walk":
			if d.stage>=5 and g.room=="echo":g.walk_to("scentkey")
			else:g.walk_to("scent")
		"treasure":
			if d.day==g.s.day:z.note="Der nächste Schatz wartet morgen."
			elif d.stage>0:g.walk_to("scentgold")
		"pet":
			pet()
			g.snd("bark")
		"pack":
			var price=10*(d.pack+1)
			if d.pack>=3:z.note="Beide Taschen sind vollständig ausgebaut."
			elif g.s.coins<price:z.note="Es fehlen "+str(price-g.s.coins)+" Kupfer."
			else:
				g.s.coins-=price
				d.pack+=1
				dress()
				z.note="Theo trägt jetzt "+str(capacity())+" zusätzliche Plätze."
		"collar":
			d.collar=i
			dress()
			z.note=["Theos rotes Halstuch","Eisblau   ·   sechs Meter mehr Warnweite","Bernstein   ·   sechs Kupfer mehr pro Schatz","Karmin   ·   20 Sekunden kürzere Pause für den Wächterruf"][i]
		"call":
			if d.stage<7 or d.recall>0.:return
			g.show_screen("")
			g.snd("bark")
			d.recall=40. if d.collar==3 else 60.
			g.battle.shield=maxf(8.,g.battle.shield)
			g.battle.hidden=maxf(g.battle.hidden,4.)
			if z.got(8):g.battle._heal(g.maxhp()*.25)
			g.pulse(g.a,g.GOLD,4.,1.)
			g.toast("Wächterruf   ·   8 Sekunden Schutz und 4 Sekunden verborgen")
func draw(h,x,y):
	h.text(x,y,"Theo",32,h.white,h.serif)
	h.text(x+126,y+12,"WÄCHTER DES HEIMWEGS" if d.stage>=7 else "DIE SPUR AUS DER EIFEL",15,h.gold,h.bold)
	if not g.s.theo_found:
		g.saga.emblem(h,Vector2(x+420,y+159),5,63.)
		h.text(x+420,y+258,"Jemand fehlt.",30,h.white,h.serif,true)
		h.text(x+420,y+313,"Erledige erst einen Gildenauftrag für Mira. Dann folge den kleinen Pfoten.",18,h.sub,h.body,true,812)
		h.btn(x+186,y+395,469,55,"Der Spur folgen   N","trail",1,19)
		return
	h.btn(x+368,y,193,43,"Streifzüge   N","worldbook:hound",1 if g.hound.away() else 0,16)
	h.btn(x+574,y,276,43,"Streicheln   ·   "+str(g.s.saga.strokes),"saga:theo:pet",3,16)
	h.box(x,y+64,416,461,h.panel,h.edge,12)
	h.text(x+21,y+87,"Gemeinsame Fährten",22,h.white,h.serif)
	for i in 7:
		var yy=y+139+i*44
		var col=h.green if d.stage>i else h.gold if d.stage==i else h.muted
		h.gem(x+33,yy+11,8,col)
		h.text(x+55,yy,LESSON[i],17,col,h.bold)
		h.text(x+344,yy+2,"Gelernt" if d.stage>i else "Offen" if d.stage==i else "–",14,col,h.body,true)
	h.btn(x+15,y+459,386,47,"Wächterruf   ·   "+str(ceili(d.recall))+" s" if d.recall>0 else "Wächterruf   ·   8 s Schutz","saga:theo:call" if d.stage>=7 and d.recall<=0. else "",1 if d.stage>=7 else 0,17)
	x+=433
	h.text(x,y+69,TITLES[mini(6,d.stage)],21,h.gold,h.serif,false,402)
	h.para(x,y+109,HINT[d.stage] if d.stage<7 else "Die Tür zur Kammer bleibt offen. Der Schlüssel riecht noch immer nach Zuhause.",401,17,h.sub,23)
	h.btn(x,y+188,415,46,"Zur Fährte" if d.stage<7 else "Zur Kammer","saga:theo:walk",1,16)
	h.btn(x,y+244,415,45,"Schatz suchen   ·   "+str(d.loot)+" gefunden","saga:theo:treasure" if d.stage>0 else "",3,16)
	h.text(x,y+317,"Halsband",20,h.white,h.serif)
	for j in 4:h.btn(x+j*105,y+354,100,41,["Ohne","Eisblau","Bernstein","Karmin"][j],"saga:theo:collar:"+str(j),1 if j==d.collar else 0,14)
	h.text(x,y+421,"Packtaschen    ·    +%d Plätze"%capacity(),18,h.white,h.bold)
	h.btn(x,y+463,415,48,"Ausgebaut" if d.pack==3 else "Nähen lassen   ·   %d Kupfer"%(10*(d.pack+1)),"saga:theo:pack" if d.pack<3 else "",3,16)
