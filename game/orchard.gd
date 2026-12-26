extends RefCounted
## Families leave persistent dedications, not references to today's NPC bodies.
## A successor can continue the same project even centuries later.
const TITLE=["Der erste Laib","Ein Rad für den Bach","Drei Schläge","Weiße Laken","Ein Brief ohne Ziel","Sieben Balken","Ein Fenster zum Sommer","Die leeren Seiten","Post über Wasser","Die letzte Lampe","Der Duft von Minze","Unter freiem Himmel","Das kleinste Kontor","Acht Löffel","Ein unbehauener Stein","Zwei Ufer","Der blaue Faden"]
const FIRST=["Wenn ich mal meinen eigenen Ofen habe, bekommt jeder Lehrling einen Schlüssel.","Der Bach nimmt sich jeden Winter eine Schaufel vom Rad. Eine soll er mir lassen.","Zwei Schläge bedeuten Feuer. Drei heißen, dass jemand nach Hause gekommen ist.","Ein freies Bett reicht manchmal, um eine ganze Familie zu retten.","Ich trage einen Brief mit mir herum, auf dem als Adresse nur »später« steht.","Der kleinste Stand am Markt soll Regen aushalten. Vom ersten Balken hebe ich einen Span auf.","Draußen wird es Winter. Im Klassenzimmer möchte ich den Sommer ins Fenster setzen.","Ich lasse vier Seiten frei. Wer heute noch nicht lesen kann, soll sie irgendwann füllen.","Der Kahn braucht einen Namen. Vielleicht den des ersten Kindes, das einen Brief bekommt.","Auch wer die Nachtwache verpasst, soll das Tor von Weitem finden.","Wenn hier einmal Minze wächst, soll jeder, der vorbeikommt, eine Handvoll pflücken.","Unter einem Baum kann man lesen lernen. Im Moment fehlt uns nur noch der Baum.","Auch die Kinder mit einem einzigen Kupfer sollen am Markt einen Platz bekommen.","Manchmal kommt jemand erst, wenn ich schon abräume. Dafür lege ich einen Löffel zurück.","Ich will einen Stein setzen, der die Namen der Menschen trägt, die hier wirklich gelebt haben.","Ein einziger verlorener Stiefel ist ein guter Grund, die Furt zu sichern.","Die erste Bahn am neuen Webstuhl soll blau sein. Wie das Wasser unter unserer Brücke."]
const FINISH=["Vor der ersten Schicht brennt schon Licht. Sechs Lehrlinge haben inzwischen einen Schlüssel.","Ein Junge hat die letzte alte Schaufel in einen Spielzeugkahn verwandelt.","Über dem Tal klingen drei langsame Schläge. An diesem Abend bleibt keine Tür zu.","Am Fenster hängt das erste Laken. Es ist längst ein Segel für die Spiele der Kinder geworden.","Auf der Rückseite des Briefes steht heute in Kinderschrift »jetzt«.","Der alte Span steckt als Glücksbringer über dem breitesten Stand des Marktes.","Im Januar fällt ein goldener Lichtfleck auf das Pult. Die Klasse nennt ihn August.","Die vier Seiten sind voll. Die letzte trägt die Schrift einer alten Frau, die hier lesen gelernt hat.","Die erstgeborene Tochter der Fährfrau tauft den zweiten Kahn.","Vom letzten Hügel aus sieht man den kleinen Punkt. Du findest das Tor sogar im Nebel.","Der Tee ist so stark, dass drei Nachbarn nach dem Rezept fragen.","Auf der freien Bank hat jemand mit Kreide das ganze Alphabet hinterlassen.","Heute hat ein Kind seinen ersten selbst gezogenen Apfel für genau ein Kupfer verkauft.","Auf der Bank liegt ein frisch geschnitzter neunter Löffel.","Der Stein ist fast voll. Eine einzige Zeile bleibt für dich frei.","Heute überquert ein Kind die Furt, ohne auch nur die Strümpfe nass zu machen.","Inzwischen ist der Stoff fast weiß. Im Saum leuchtet noch ein einziger blauer Faden."]
const YEARS=[0,1,3,7,12]
const STEPS=["Ein Versprechen","Der erste Winter","Die nächste Hand","Ein Platz für alle","Unter dem Apfelbaum"]
const PLACE=Vector2(5.78,51.9)
var w
var g
var rows=[]
var scene
var state=[]
var leaves=ShaderMaterial.new()
var open=false
func init():
	g=w.g
	w.d.merge({"grove":[]})
	rows=w.d.grove
	while rows.size()<17:rows.append({"start":0,"phase":0,"name":"","branch":0,"cycle":0,"last":""})
	open=false
func clear():
	if is_instance_valid(scene):
		scene.visible=false
		scene.queue_free()
	scene=null
	state=[]
func age_of(r):return maxi(0,(g.s.day-r.start)/365) if r.phase else 0
func next(r):return r.start+YEARS[r.phase]*365 if r.phase>0 and r.phase<5 else 0
func dawn():
	for i in 17:
		var r=rows[i]
		if g.s.day==next(r):w.record(TITLE[i]+"   ·   "+STEPS[r.phase],"Ein Jahrestag für "+w.people.nm(i)+". Es verfällt nicht.")
func refresh():
	if g.room!="":return
	var count=0
	var age=0
	var blooms=0
	for r in rows:
		if r.phase:
			count+=1
			age=maxi(age,age_of(r))
			if r.phase==5:blooms+=1
	var d=w.d.group
	var phase=mini(age,12)
	var signature=[phase,count,blooms,d.name,d.ink,d.founded,w.winter()]
	if state==signature:return
	clear()
	state=signature
	if not count and not d.founded:return
	if count and not g.npcs.has("apfel"):g.new_npc("apfel",PLACE+Vector2(-1,1.93),"","Südweg  ·  Erinnerungshain")
	scene=Node3D.new()
	g.world.add_child(scene)
	scene.position=g.v3(PLACE)
	var b=preload("res://land.gd").new()
	b.rng.seed=1234
	if count:
		var f=.25+phase*.064
		var flora=preload("res://land_grove.gd").new()
		flora.rng.seed=401238
		if leaves.shader==null:
			leaves.shader=flora.LEAVES
			leaves.set_shader_parameter("bough",flora._branch_texture())
		var brow=Color("69422d")
		b._tube(Vector3.ZERO,Vector3(.1,2.4,.07)*f,.24*f,.12*f,brow,9)
		for j in 17:
			var a=Vector3.RIGHT.rotated(Vector3.UP,j*2.39)
			var p=(a*(1.7-j*.08)+Vector3.UP*(2.92+j*.107))*f
			b._tube(Vector3(.08,1.3+.06*j,.04)*f,p,.09*f,.02*f,brow,7)
			var hue=Color("dfede6") if w.winter() else Color("8baa44").lerp(Color("57873b"),j*.045)
			for k in 6:
				var ray=a.rotated(Vector3.UP,k*1.05)+Vector3.UP*(.33 if k%2 else -.12)
				var twig=p+ray*.68*f
				b._tube(p,twig,.026*f,.007*f,brow,4)
				flora._spray(twig,ray,.74*f,hue,12)
				if not w.winter() and age>=3 and (j*7+k*3)%6==0:
					var v=twig-Vector3.UP*.45*f
					b._beam(twig,v,.014,brow)
					b._blob(v,Vector3.ONE*.109,Color("d03931"),8)
		var crown=MeshInstance3D.new()
		crown.mesh=flora.sprays.mesh(leaves)
		scene.add_child(crown)
		flora.root.free()
		for j in 35:
			var v=Vector3.RIGHT.rotated(Vector3.UP,j*2.39)*(1.23+b._r(-.14,.11))
			var top=v+Vector3.UP*b._r(.14,.37)
			b._beam(v,top,.021,Color("588c47"))
			b._blob(top,Vector3(.068,.056,.068),[Color("fff0b0"),Color("e9618a"),Color("9fb6ee")][j%3],6)
		for i in 17:
			if not rows[i].phase:continue
			var phi=i*TAU/17.
			var p=Vector3.RIGHT.rotated(Vector3.UP,phi)*1.6
			b._box(p+Vector3.UP*.115,Vector3(.31,.245,.47),Color("f6c26c") if rows[i].phase==5 else Color("9b948b"),Basis(Vector3.UP,phi))
	if d.founded:
		b._tube(Vector3(2.1,0,0),Vector3(2.1,3.54,0),.067,.049,b.OAK,8)
		b._blob(Vector3(2.1,3.54,0),Vector3.ONE*.105,b.GOLD)
		b._b(2.97,2.975,0,1.76,.87,.045,Color(w.craft.COLOR[d.ink]))
		b._b(2.97,2.975,0,1.69,.75,.054,b.SLATE)
		var font=minf(.25,2.47/maxi(3,d.name.length()))
		w.arch.body.inscription(scene,d.name,Vector3(2.97,2.97,.062),font)
		w.arch.body.inscription(scene,d.name,Vector3(2.97,2.97,-.062),font,b.GOLD,PI)
	b._done("Erinnerungen")
	var m=MeshInstance3D.new()
	m.mesh=b.get_child(0).mesh
	m.material_override=g.landscape.material
	scene.add_child(m)
	b.free()
func act(id):
	var i=w.people.focus
	var r=rows[i]
	var p=w.people.folk[i]
	if id=="show":
		w.open("folk")
		open=true
		return
	if id=="tree":
		if g.room!="":g.leave()
		if not g.npcs.has("apfel"):g.new_npc("apfel",PLACE+Vector2(-1,1.93),"","Südweg  ·  Erinnerungshain")
		g.walk_to("apfel")
		return
	if not w.people.is_here(i):
		g.walk_to(w.people.key(i))
		return
	if r.phase>=5 or g.s.day<next(r):return
	var key="tree"+str(i)
	if g.clockwork.seconds_left(key)>0:
		w.note=g.clockwork.chapter_hint(key)
		return
	if r.phase==0:
		if p.trust<4:
			w.note="Zuerst brauchst du 4 Vertrauen. Sprich mit "+p.name+" und hilf im Alltag."
			return
		r.start=g.s.day
		r.name=w.people.nm(i)
	if r.phase==1 and p.wish==0:
		w.note="Der eigene Wunsch ist noch offen. Gib der Person etwas Zeit."
		return
	if r.phase==2:
		if id not in ["home","town"]:return
		r.branch=1 if id=="home" else 2
	if r.phase==3 and g.city.prosperity()<25:
		w.note="Für die Einweihung braucht die Stadt mindestens 25 Wohlstand."
		return
	r.last=line(i,r)
	w.remember(TITLE[i]+"   ·   "+STEPS[r.phase],r.last)
	r.phase+=1
	if r.phase<5:g.clockwork.start_chapter(key,YEARS[r.phase]-YEARS[r.phase-1])
	else:g.clockwork.close_chapter(key)
	p.trust=mini(100,p.trust+5)
	w.people.memory(i,"Du hast dein Wort gehalten. "+TITLE[i]+".")
	if r.phase==5:
		g.s.lp+=3
		w.d.esteem+=12
		if r.branch==1:
			w.d.group.notes+=9
			w.people.folk[p.friend].trust=mini(100,w.people.folk[p.friend].trust+16)
		else:
			g.city.gift(25,TITLE[i])
			w.d.bread=mini(58,w.d.bread+25)
		w.note="Drei Lernpunkte und zwölf Ansehen. Der Gedenkstein ist jetzt golden."
	else:w.note="Kapitel vermerkt. Deine Zusage bleibt auch nach einem Generationswechsel bestehen."
	refresh()
	g.snd("loot")
func line(i,r):
	match r.phase:
		0:return FIRST[i]
		1:return "Der erste Winter liegt hinter uns. Der Wunsch von "+r.name+" hat sich erfüllt. Jetzt müssen wir herausfinden, wer ihn weiterträgt."
		2:return "Wer übernimmt die Verantwortung? Die Familie gibt ihr Wissen weiter. Die Stadt teilt Material und Brot unter den Nachbarn auf."
		3:return "Für das Fest braucht Aurecanto 25 Wohlstand. "+("Die Familie hat ihre Aufzeichnungen mitgebracht." if r.branch==1 else "Die Nachbarn haben Holz und Brot zusammengetragen.")
		_:return FINISH[i]
func draw(h,x,y):
	var i=w.people.focus
	var r=rows[i]
	var p=w.people.folk[i]
	w.title(h,x,y,TITLE[i],w.people.nm(i)+"     /     "+p.job+"     /     Vertrauen "+str(p.trust)+"     /     Eine Familiengeschichte über zwölf Jahre")
	for j in 5:
		var a=y+91+j*62
		h.box(x,a,314,55,h.tint if j==r.phase else h.panel,h.gold if j==r.phase else w.EDGE,8)
		h.text(x+14,a+17,str(YEARS[j])+" J.",15,h.gold,h.bold)
		h.text(x+82,a+17,STEPS[j],16,h.green if j<r.phase else h.white,h.bold)
	h.box(x+330,y+91,632,303,h.panel,w.EDGE,12)
	h.text(x+350,y+108,("Seit Tag "+str(r.start)+"   ·   "+r.name) if r.phase else "Ab 4 Vertrauen   ·   Kein Zeitlimit",19,h.gold,h.bold,false,585)
	h.para(x+350,y+154,line(i,r),575,19,h.white,28)
	var msg="Der Stein am Südweg trägt einen goldenen Rand." if r.phase==5 else "Nächster Besuch ab Tag "+str(next(r)) if g.s.day<next(r) else "Sprich persönlich mit "+p.name+"."
	var key="tree"+str(i)
	var pending=g.clockwork.seconds_left(key)>0
	if pending:msg=g.clockwork.chapter_hint(key)+(" Besuch ab Tag %d."%next(r) if g.s.day<next(r) else "")
	h.para(x+350,y+272,msg,561,16,h.sub,21)
	if pending or g.s.day<next(r):
		h.btn(x+350,y+327,588,45,"Zurück ins Tal","close",3,16)
	elif r.phase==2 and g.s.day>=next(r) and w.people.is_here(i):
		h.btn(x+350,y+327,286,45,"Familie   ·   Wissen","worldbook:tree:home",1,16)
		h.btn(x+651,y+327,287,45,"Stadt   ·   Vorräte","worldbook:tree:town",3,16)
	elif r.phase<5:
		var here=w.people.is_here(i)
		h.btn(x+350,y+327,588,45,("Versprechen geben" if not r.phase else "Kapitel abschließen") if here else "Zu "+p.name,"worldbook:tree:pledge" if not here or g.s.day>=next(r) else "",1 if not here or g.s.day>=next(r) else 3,17)
	h.btn(x,y+434,314,49,"Zur Person","worldbook:folk",3,16)
	h.btn(x+330,y+434,305,49,"Erinnerungshain","worldbook:tree:tree" if r.phase else "",3,16)
	h.btn(x+650,y+434,312,49,"Stadtzeit","worldbook:home",3,16)
