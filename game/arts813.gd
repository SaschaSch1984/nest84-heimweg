extends RefCounted
## Field research uses real encounters. No synthetic combat, kill or loot events.
const R=preload("res://wildlife810/record.gd")
const Book=preload("res://bestiary/catalog.gd")
const KEYS=["mend","shell","blood","pack","fire","shade","soul","storm"]
const NAMES=["Regeneration","Panzerhaut","Blutdurst","Rudelbewusstsein","Drachenatem","Schattenreise","Seelenraub","Donnerhall"]
const SOURCE=["Schleime und Pilzgeister","Orks, Golems und Knochenwachen","Fledertiere und beißende Jäger","Wölfe, Goblins und Schwärme","Drachen und Salamander","Irrlichter und Sprungangreifer","Irrseelen und Seelenzehrer","Schützen und Ringangreifer"]
const PAIRS={
	"mend.shell":["Lebender Stahl","Die Haut verdoppelt deine Regeneration, solange du unter halbem Leben bist."],
	"blood.pack":["Roter Mond","Wenn dich zwei Feinde bedrängen, verdoppelt sich dein Lebensraub."],
	"fire.shade":["Rauchtritt","Dein Feuer blendet das Ziel zusätzlich für 3 Sekunden."],
	"soul.storm":["Sturmseele","Jeder Donnerhall gibt dir zusätzlich 5 Mana zurück."]}
const GOALS=[1,3,6,10,15]
const COLORS=["83dca3","f2cd88","ff8d8d","9fe9d7","fcaa6b","d0a6ff","8ad7ff","f2d896"]
const BLOCK=["test","test_feeding","sandbox","preview","free_feed","practice","training","simulation","test_feed","free_feeding","lured","protected","peace813"]
var g
var d={}
var selected=0
var enabled=false

func init_save():
	selected=0
	var old=g.s.get("arts813",{"v":1})
	enabled=old is Dictionary and old.get("v")==1
	d={"v":1,"day":g.s.day,"studied":[],"total":0,"notes":{},"worn":["",""],"until":{}}
	if not enabled:return
	d.total=R.integer(old.get("total"),0,1000000)
	if old.get("day")==g.s.day and old.get("studied") is Array:
		for id in old.studied.slice(0,256):
			if id is int and id not in d.studied:d.studied.append(id)
	for k in KEYS:
		d.notes[k]=R.integer(old.notes.get(k),0,15) if old.get("notes") is Dictionary else 0
	if old.get("worn") is Array:
		for i in mini(2,old.worn.size()):
			var k=old.worn[i]
			if k in KEYS and k not in d.worn and d.notes[k]>0:d.worn[i]=k
	if old.get("until",{}) is Dictionary:
		for k in KEYS+["look"]:
			d.until[k]=R.number(old.get("until",{}).get(k),0.,g.s.clock+30.)
	g.s.arts813=d

func dawn(day):
	if enabled and day>d.day:
		d.day=day
		d.studied.clear()

func clear():
	selected=0

func stage(k):
	var p=d.notes.get(k,0)
	var n=0
	for step in GOALS:
		if p>=step:n+=1
	return n

func analysis():
	return mini(10,1+(d.total-1)/4) if d.total else 0

func reach():return 9+analysis()
func current(k):return stage(k) if k in d.worn else 0
func tuned(k):return current(k)>0 and current(KEYS[KEYS.find(k)^1])>0

func _ready(k):
	return g.playtime>=d.until.get(k,0.)
func _use(k,sec):
	d.until[k]=g.playtime+sec

func affinity(u):
	var family=u.species[1] if u.has("species") else ""
	if u.id=="dragon" or family in ["Drachen","Salamander"]:return "fire"
	match u.get("gift812",""):
		"Blutdurst":return "blood"
		"Panzerhaut":return "shell"
		"Windschritt":return "shade"
		"Donnerhall":return "storm"
	if u.id=="slime" or family in ["Schleime","Pilzgeister","Wurzelgeister"]:return "mend"
	if u.id=="skeleton" or family in ["Orksöldner","Golems","Knochenwachen","Mimiken"]:return "shell"
	if u.id in ["goblin","wolf"] or family in ["Goblins","Wölfe"] or g.rivals813.Groups.kind(u.id)=="swarm":return "pack"
	if family=="Fledertiere":return "blood"
	if family=="Irrlichter":return "shade"
	if u.id=="wraith" or family in ["Irrseelen","Totenhof"]:return "soul"
	match u.species[4] if u.has("species") else "":
		"drain":return "soul"
		"leap":return "shade"
		"bolt","ring","fan","rain":return "storm"
		"slam","charge":return "shell"
	return "blood"

func eligible(u):
	if not g.battle._hostile(u) or g.battle._defender(u):return false
	for k in BLOCK:
		if u.get(k,false):return false
	if not is_instance_valid(u.ob) or not u.ob.is_visible_in_tree() or u.ob.is_queued_for_deletion():return false
	if g.room=="":
		if not u.has("fauna_id") or not g.fauna.live.has(u.fauna_id) or not is_same(u,g.fauna.live[u.fauna_id]):return false
	elif not g.dungeon():return false
	var steps=ceili(g.a.distance_to(u.p)*2.)
	for i in range(1,steps):
		if not g.passable(g.a.lerp(u.p,i/float(steps))):return false
	return true

func mark(u):
	if u.has("fauna_id"):return hash(u.fauna_id)
	return hash([g.room,u.code,u.home,u.id])

func observe():
	if not enabled or not g.started or g.menu!="" or g.s.hp<=0 or g.academy.trial():return false
	if not _ready("look"):
		g.toast("Analyse   ·   Noch %.1f s"%[d.until.look-g.playtime])
		return false
	if d.day!=g.s.day:
		d.studied.clear()
		d.day=g.s.day
	if d.studied.size()>=256:
		g.toast("Das Feldbuch ist voll. Morgen ist wieder Platz.")
		return false
	var nearest=null
	var dist=reach()
	var repeat=false
	for u in g.units:
		var r=g.a.distance_to(u.p)
		if r>dist or not eligible(u):continue
		if mark(u) in d.studied:
			repeat=true
			continue
		nearest=u
		dist=r
	if nearest==null:
		g.toast("Diese Wesen hast du heute schon studiert." if repeat else "Suche ein wildes Wesen in Sichtweite   ·   bis %d m"%reach())
		return false
	var target=nearest
	var k=affinity(target)
	var old=stage(k)
	var old_notes=d.notes[k]
	selected=KEYS.find(k)
	d.studied.append(mark(target))
	d.total=mini(1000000,d.total+1)
	var count=3 if target.get("gift812","")!="" or target.threat812.tag=="Boss" else 1
	d.notes[k]=mini(15,d.notes[k]+count)
	_use("look",4.-analysis()*.25)
	var name=NAMES[selected]
	var title=target.get("label",target.id.capitalize())
	var info=target.threat812
	var extra="   ·   "+target.gift812 if target.get("gift812","")!="" else ""
	var line="%s   ·   St. %d / %s%s   ·   %s %d"%[title,info.level,info.rank,extra,name,stage(k)]
	if stage(k)>old:
		var slot=d.worn.find("")
		if old==0 and slot!=-1:d.worn[slot]=k
		g.press813.report(g.s.day,"Studien",name+"   ·   Stufe %d"%stage(k),"Eine Feldstudie an „%s“ brachte den Durchbruch. %s"%[title,description(k)])
		line+="   ·   "+("Aktiv" if k in d.worn else "F zum Anlegen")
	g.pulse(target.p,Color(COLORS[selected]),1.25,.48)
	g.battle._label(target.p,"Analyse +%d"%(d.notes[k]-old_notes) if old_notes<15 else "Gemeistert",g.GOLD)
	g.toast(line)
	g.save_game()
	return true

func _crowd():
	var n=0
	for u in g.units:
		if g.a.distance_squared_to(u.p)<=64. and g.battle._hostile(u):
			n+=1
			if n>=2:return true
	return false

func tick(_dt):
	if not enabled or g.s.hp<=0 or g.academy.trial() or not current("mend") or not _ready("mend"):return
	if g.s.hp>=g.maxhp():return
	_use("mend",5.)
	var gain=1+stage("mend")
	if tuned("mend") and g.s.hp<.5*g.maxhp():gain*=2
	g.battle._heal(gain)

func reduce(hurt):
	if not enabled or g.academy.trial() or hurt<=0:return hurt
	var armor=current("shell")
	var pack=current("pack")
	if armor:hurt*=1.-.03*armor
	if pack and _crowd():hurt*=1.-.04*pack
	var shadow=current("shade")
	if shadow and g.s.hp<=.45*g.maxhp() and _ready("shade"):
		_use("shade",18.)
		g.battle.hidden=maxf(g.battle.hidden,1.+.25*shadow)
		g.battle._label(g.a,"Schattenreise",Color(COLORS[5]))
		return 0.
	return hurt

func strike(u,dealt,_element):
	# Burning and poison ticks also go through _damage. No retrigger from those ticks.
	if not enabled or g.s.hp<=0 or dealt<=0 or g.academy.trial() or d.worn==["",""]:return
	for k in d.worn:
		if k=="" or not _ready(k):continue
		var lv=stage(k)
		match k:
			"blood":
				if g.s.hp>=g.maxhp():continue
				_use(k,1.5)
				var amount=maxi(1,roundi(dealt*(.03+.02*lv)))
				g.battle._heal(amount*(2 if tuned(k) and _crowd() else 1))
			"soul":
				if g.s.mp>=g.maxmp():continue
				_use(k,2.)
				g.s.mp=minf(g.maxmp(),g.s.mp+1+lv)
				g.battle._label(g.a,"Seelenraub",Color(COLORS[6]))
			"fire":
				if u.hp<=0:continue
				_use(k,10.)
				u.fire=maxi(u.fire,1+lv)
				u.burn_cd=.65
				if tuned(k):u.blinded=maxf(3.,u.blinded)
				g.battle._label(u.p,"Drachenatem",Color(COLORS[4]))
			"storm":
				if u.hp<=0:continue
				_use(k,8.)
				u.fragile=maxf(u.fragile,1.+.4*lv)
				if tuned(k):g.s.mp=minf(g.maxmp(),g.s.mp+5)
				g.battle._label(u.p,"Donnerhall",Color(COLORS[7]))

func description(k):
	var lv=maxi(1,stage(k))
	return {
		"mend":"Alle 5 Sekunden heilst du %d LP. Heilboni zählen mit."%(lv+1),
		"shell":"Treffer richten %d %% weniger Schaden an."%(3*lv),
		"blood":"Mit einem Treffer heilst du dich um %d %% des Schadens. Alle 1,5 s möglich."%(3+2*lv),
		"pack":"Mindestens zwei Gegner im Umkreis von 8 m? Du erleidest %d %% weniger Schaden."%(4*lv),
		"fire":"Dein Treffer entzündet das Ziel für %d Brandstöße. Alle 10 s möglich."%(lv+1),
		"shade":"Bis 45 %% Leben weichst du einem Angriff aus und verschwindest %.2f s. Alle 18 s möglich."%(1.+.25*lv),
		"soul":"Ein Treffer gibt dir %d Mana zurück. Alle 2 s möglich."%(lv+1),
		"storm":"Ein Treffer macht das Ziel %.1f s lang verwundbar (+25 %% Schaden). Alle 8 s möglich."%(1.+.4*lv)
	}[k]

func act(id):
	if not enabled:return
	var value=id.get_slice(":",2)
	if not value.is_valid_int():return
	var n=int(value)
	if id.get_slice(":",1)=="pick" and n in range(8):
		selected=n
		return
	if id.get_slice(":",1)!="slot" or n not in [0,1] or stage(KEYS[selected])==0:return
	var k=KEYS[selected]
	var old=d.worn.duplicate()
	if d.worn[n]==k:d.worn[n]=""
	else:
		if d.worn[1-n]==k:d.worn[1-n]=d.worn[n]
		d.worn[n]=k
	if not g.save_game():
		d.worn=old
		g.toast("Kein Platz im Archiv. Wechsel abgebrochen.")

func _sigil(h,x,y,i,size):
	h.draw_circle(Vector2(x,y),size*.55,Color("14111b"),true,-1,true)
	h.draw_arc(Vector2(x,y),size*.55,0,TAU,48,Color(COLORS[i],.8),1.5,true)
	var art=[h.rose.TIDE,h.rose.CROWN,h.rose.BLOOD,h.rose.ICONS[2],h.rose.ICONS[3],h.rose.ICONS[1],h.rose.ICONS[4],h.rose.LIGHT][i]
	h.draw_texture_rect(art,Rect2(x-size*.4,y-size*.4,size*.8,size*.8),false,Color(COLORS[i]))

func draw(h,x,y,w,height):
	if not enabled:
		h.text(x,y,"Unbekannter Stand der Feldstudien. Die Daten bleiben erhalten.",17,h.sub)
		return
	h.box(x,y,w,78,h.panel,h.edge,5)
	h.text(x+19,y+11,"Analyse   ·   "+("Stufe %d"%analysis() if analysis() else "Erste Studie"),22,h.gold,h.serif)
	h.text(x+19,y+45,"%d Studien   /   %d m   /   %.2f s Pause"%[d.total,reach(),4.-.25*analysis()],16,h.sub)
	h.text(x+385,y+12,"Shift + F    ·    Beobachte das nächste wilde Wesen in Sichtweite.",18,h.white,h.bold)
	h.text(x+385,y+44,"Einmal je Wesen und Tag. Bosse und Gegner mit Gabe zählen dreifach.",16,h.sub)
	for i in 8:
		var px=x+(i%2)*274
		var py=y+94+(i/2)*94
		var k=KEYS[i]
		var lv=stage(k)
		var c=Color(COLORS[i])
		var hot=h.keyrect(px,py,264,84,"arts813:pick:"+str(i))
		h.box(px,py,264,84,h.tint if hot or i==selected else h.panel,c if i==selected else h.edge,5,2 if i==selected else 1)
		_sigil(h,px+34,py+42,i,41)
		h.text(px+67,py+13,NAMES[i],18,c,h.bold,false,188)
		h.text(px+67,py+42,("Stufe %d"%lv if lv else "Unentdeckt")+("   ·   Aktiv" if current(k) else ""),15,h.white if lv else h.muted)
		h.bar(px+67,py+67,177,4,d.notes[k]/15.,c)
	h.text(x+1,y+474,"Alle Klassen   ·   Die ersten beiden Künste werden sofort aktiv.",16,h.sub)
	var j=selected
	var key=KEYS[j]
	var color=Color(COLORS[j])
	var a=x+558
	var lv=stage(key)
	h.box(a,y+94,594,410,Color("1e1a24"),h.edge,6)
	_sigil(h,a+48,y+145,j,53)
	h.text(a+97,y+111,NAMES[j],25,color,h.serif)
	h.text(a+97,y+150,"Quelle   ·   "+SOURCE[j],16,h.sub)
	h.text(a+22,y+190,"Stufe %d   /   5"%lv,17,h.gold,h.bold)
	h.text(a+248,y+190,("%d / %d Punkte zur nächsten Stufe"%[d.notes[key],GOALS[lv]]) if lv<5 else "Gemeistert",16,h.white)
	h.para(a+22,y+224,description(key),542,18,h.white,24)
	h.line(a+22,y+289,546)
	var pair=PAIRS[KEYS[j&~1]+"."+KEYS[j|1]]
	h.text(a+22,y+307,pair[0]+"   ·   mit "+NAMES[j^1],19,h.green if tuned(key) else h.gold,h.bold,false,545)
	h.para(a+22,y+341,pair[1],542,16,h.sub,23)
	for i in 2:
		var active=d.worn[i]
		var name="Frei" if active=="" else NAMES[KEYS.find(active)]
		var pos=a+21+281*i
		h.text(pos,y+404,"Platz %d    /    %s"%[i+1,name],15,h.white,h.bold)
		h.btn(pos,y+436,270,47,("Ablegen" if key==active else "Hier einsetzen") if lv else "Studie fehlt","arts813:slot:"+str(i) if lv else "",3 if key==active or lv==0 else 1,17)
