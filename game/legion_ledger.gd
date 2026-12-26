extends RefCounted
## A creature identity is attached to one permanent spell. A summoned group
## shares a leader, its journal and its equipment, even after it dissipates.
var g
var book={}
var selected=105
var notice=""
var confirm=""
const TEMPS=["Kühn","Wachsam","Verspielt","Fürsorglich","Wissbegierig","Stolz"]
const NATURE=[
 "Springt frischen Gegnern entgegen. +16 % bei mehr als 75 % Gegnerleben.",
 "Unter halbem Leben stärkt jeder dritte Treffer deinen Schild.",
 "Jeder vierte Treffer geht mit einem besonders schnellen Folgeangriff einher.",
 "Heilt dich bei jedem dritten Treffer um 3 % deiner LP.",
 "Lernt bei jedem dritten Treffer doppelt so schnell.",
 "Gegen Bosse steigt die Angriffskraft um 15 %."]
const HELLO=[
 "„Das nächste Mal gehe ich vor. Bleib dicht bei mir.“",
 "„Über deiner linken Schulter ist immer ein Platz für mich.“",
 "„Beim nächsten Regen tanzen wir. Abgemacht?“",
 "„Wenn du innehältst, halte ich mit dir an.“",
 "„Ich habe deinen Namen schon einmal gelesen. Vor deiner Geburt.“",
 "„Heute gehe ich an deiner Seite. Niemand beugt das Knie.“"]
const ROOTS=["Siv","Arko","Vela","Fenn","Yri","Lun","Aska","Taro","Iva","Ask","Var","Skal","Eira","Tass","Fia","Olm","Sora","Kian","Lio","Runa","Zef","Bryn","Arin"]
const EPITHET=["am Tor","vom Eis","im Schnee","vom Tal","der Sterne","der Nacht","am See","von West","von Ost","vom Grat","im Wind","der Küste"]
const ARTS=[
 ["Kampfgeist","Jeder dritte Treffer erhält 55 % mehr Kraft."],
 ["Eisgriff","Verlangsamt Ziele für 1,6 Sekunden."],
 ["Mondtau","Jeder vierte Angriff heilt 5 % deiner LP."],
 ["Zornfunke","Unter 40 % LP steigen die eigenen Angriffe um 30 %."],
 ["Manabrücke","Jeder zweite Treffer gibt dir zwei Mana zurück."],
 ["Flüsterklinge","Deckt Gegner kurz auf. Alle verursachen 25 % mehr Schaden."],
 ["Dornenwall","Jeder vierte Angriff reflektiert Schaden für eine Sekunde."],
 ["Sonnenschritt","Gewährt alle drei Treffer einen kurzen Temposchub."],
 ["Sternenbrand","Setzt das Ziel bei jedem zweiten Angriff in Brand."],
 ["Eisenbann","Fesselt Gegner bei jedem dritten Angriff."],
 ["Jagdinstinkt","Verletzte Gegner unter 30 % LP erleiden 32 % mehr Schaden."],
 ["Zeitriss","Jeder dritte Angriff verkürzt die Abklingzeit von Q um 1,5 s."]]
const KIT=[
 ["Ohne Geschirr","Die ursprüngliche Gestalt.",0,0],
 ["Bernsteinklinge","+18 % Schaden für diesen Pakt.",2,8],
 ["Sternenpanzer","Jeder dritte Treffer schützt dich kurz.",3,12],
 ["Windreif","Angriffe klingen 16 % schneller ab.",3,18],
 ["Seelenbrosche","Verdoppelt die Erfahrung aus Siegen.",4,20]]
const EVO=[
 ["Schattenwolf","Dunkelfell","Schattenzirkel","Nacht +35 % Kraft",4],
 ["Frostwolf","Eismähne","Winterbote","Friert Gegner bei jedem Angriff ein",0],
 ["Blutwolf","Blutjäger","Blutpakt","Heilt dich pro Treffer",7],
 ["Fenriswolf","Urbestie","Weltenbrecher","+55 % Kraft, größerer Körper",15],
 ["Geisterwolf","Ätherwesen","Seelenwächter","Stiehlt Mana und bindet das Ziel",14],
 ["Wolfsgeistkönig","Rudelkönig","Totenfürst","Stärkt alle Paktwesen im Kampf",12],
 ["Göttlicher Wolf","Himmelsbote","Sternenwächter","Schützt, heilt und segnet deine Klinge",9]]
const FOES={"slime":"Schleim","wolf":"Wolf","boss":"Risswächter","skeleton":"Skelett","wraith":"Geist","titan":"Titan","dragon":"Sternendrache","goblin":"Goblin","armor":"Wächterrüstung","asgardfight":"Asgard","crossbow":"Armbrustwächter"}
const SAGA=[
 ["Der erste Ton","Euer Bund muss 40 Vertrauen erreichen. Teile ein Mahl mit mir, wenn der Tag anbricht. Wir brauchen drei gemeinsame Siege."],
 ["Das Lied im Dunkeln","Bezwinge mit mir bei Nacht einen Gegner. Ich muss bei dir sein, wenn er fällt. Dann hören wir den zweiten Ton."],
 ["Eine leere Wiege","Bekämpfe mit mir einen Geist oder ein Skelett in Sternentief. Danach können wir dem letzten Stern antworten."],
 ["Ein zweiter Himmel","Der Ruf aus dem Jenseits verstummt. Mit dem letzten Ton haben wir beide einen Stern an unserer Seite. Die himmlische Gestalt ist frei."]]
const LETTERS=[
 "Eine Feder treibt aus der Pfütze empor. Als sie trocken ist, trägt sie zum ersten Mal meine Handschrift. Auf ihr steht dein Name.",
 "Bis zum nächsten Winter hütete ich das Geräusch deines Herzens. Dann fällt ein zweiter Stern in den Schnee. Er trägt den Duft der Gruft.",
 "Heute endet unser dritter Winter. Als du durch das Tor trittst, ist das Sternbild über uns vollständig. Ein Funke bleibt in meinem Fell zurück."]
func _int(d,k,lim=100000000,fallback=0):
	var n=d.get(k,fallback)
	return clampi(n,0,lim) if n is int else fallback
func _valid(id):return id is int and (id>=105 and id<210 or id>=525 and id<630 or id in [-1,-2])
func _real(id):return g.codex.in_book(id if id>0 else 1680-id)
func _restore(d,key,n,lim):
	var from=d.get(key,[])
	var ret=[]
	for i in n:ret.append(clampi(from[i],0,lim) if from is Array and i<from.size() and from[i] is int else 0)
	return ret
func _nickname(id):
	var key=id-105 if id>=105 and id<210 else id-525+105 if id>=525 else 209-id
	return ROOTS[(key*13)%ROOTS.size()]+" "+EPITHET[key/ROOTS.size()]
func _row(id,d={}):
	var nickname=d.get("name","")
	if not nickname is String:nickname=""
	nickname=nickname.strip_edges().left(20)
	if nickname=="":nickname=_nickname(id)
	var r={"name":nickname,"id":id,"xp":_int(d,"xp",9900),"calls":_int(d,"calls"),"wins":_int(d,"wins"),
		"trust":_int(d,"trust",100,18),"faith":_int(d,"faith",100,10),"mood":_int(d,"mood",5,posmod(id*5+4,6)),
		"born":_int(d,"born",999999999,g.s.day),"fed":_int(d,"fed"),"praise":_int(d,"praise"),
		"form":_int(d,"form",7),"forms":_int(d,"forms",127),"nights":_int(d,"nights"),"chill":_int(d,"chill"),
		"allies":_int(d,"allies",12),"spirit":_int(d,"spirit"),"choice":_int(d,"choice",4),
		"kit":_int(d,"kit",4),"chest":_int(d,"chest",15),"notes":[],"word":_int(d,"word",1),
		"saga":_int(d,"saga",3),"done":_int(d,"done",1),"anniversary":_int(d,"anniversary"),"letter":_int(d,"letter",3),"talk":_int(d,"talk")}
	var notes=d.get("notes",[])
	if notes is Array:
		for txt in notes.slice(0,5):
			if txt is String:r.notes.append(txt.left(108))
	if r.form>0 and not _bit(r.forms,r.form-1):r.form=0
	if r.kit>0 and not _bit(r.chest,r.kit-1):r.kit=0
	return r
func _load():
	var d=g.s.get("oaths",{})
	if not d is Dictionary:d={}
	book={"spirits":{},"list":[],"souls":_int(d,"souls",999999999,14),"ranks":_restore(d,"ranks",12,999999),
		"captains":_restore(d,"captains",4,1),"xp":_restore(d,"xp",4,999999),"tasks":_restore(d,"tasks",4,4),
		"head":_int(d,"head",3),"order":_int(d,"order",3),"enabled":_int(d,"enabled",1),
		"report":"","battles":_int(d,"battles"),"freed":_int(d,"freed"),"focus":d.get("focus",105)}
	if d.get("report") is String:book.report=d.report.left(140)
	if d.get("list") is Array and d.get("spirits") is Dictionary:
		for id in d.list:
			if not _valid(id) or not _real(id) or book.spirits.has(id) or not d.spirits.get(id) is Dictionary:continue
			book.spirits[id]=_row(id,d.spirits[id])
			book.list.append(id)
	selected=book.focus if _valid(book.focus) and book.focus in book.list else (book.list[0] if not book.list.is_empty() else 105)
	g.s.oaths=book
	notice=""
	confirm=""
func _bit(bits,k):return bits&(1<<k)!=0
func bonds():return book.get("list",[]).size()
func offer(n):
	if n>0 and book.has("souls"):book.souls=mini(999999999,book.souls+n)
func _level(r):return mini(100,1+r.xp/10)
func _note(r,text):
	r.notes.push_front("Tag %d   ·   "%g.s.day+text)
	if r.notes.size()>5:r.notes.pop_back()
func _earn(r,xp,happy,loyal):
	var old=_level(r)
	r.xp=mini(990,r.xp+xp)
	r.trust=mini(100,r.trust+happy)
	r.faith=mini(100,r.faith+loyal)
	if r.trust>=40 and not r.word:
		r.word=1
		_note(r,HELLO[r.mood])
		g.toast(r.name+" spricht zum ersten Mal.   "+HELLO[r.mood])
	elif old<_level(r) and _level(r) in [3,6,12,30,50,100]:
		_note(r,"Stufe %d erreicht. Unsere Bindung wächst."%_level(r))
func summoned(id):
	if not _valid(id) or not book.has("spirits") or not _real(id) or g.codex.trial():return
	if not book.spirits.has(id):
		var r=_row(id)
		book.spirits[id]=r
		book.list.push_front(id)
		_note(r,"Hier begann unser Weg. Du hast mich bei meinem Namen gerufen.")
		if bonds()==1:
			selected=id
			book.focus=id
		g.toast("Neuer Seelenbund   ·   "+r.name+"   ·   F9")
	var r=book.spirits[id]
	r.calls+=1
	if r.calls in [10,100,1000]:_note(r,"Schon %d Mal habe ich deinen Ruf gehört."%r.calls)
func skin(id):
	if not book.has("spirits") or not book.spirits.has(id):return [0,0]
	var r=book.spirits[id]
	return [r.form,r.kit]
func _skill(r,i):return posmod((r.id*5)+r.mood*2+i*5,12)
func _night():return g.s.hour<6. or g.s.hour>=19.
func _blood():
	if g.s.build[1]==7 or g.s.known[1].has(7):return true
	for id in g.codex.state.known:
		if g.codex.rows[id].element==7:return true
	return false
func evolve_ready(r,i):
	if _bit(r.forms,i):return true
	match i:
		0:return r.nights>=5
		1:return r.chill>=6
		2:return _blood() and r.wins>=3
		3:return r.wins>=1000
		4:return r.spirit>=3
		5:return r.allies>=5 and r.faith>=45
		6:return r.saga>=3
	return false
func form_name(r,i):
	if g.pacts._data(r.id)[1] in ["wolf","hound"]:return EVO[i][0]
	return EVO[i][1 if r.id<525 and r.id!=-2 else 2]
func gates(r):
	return ["Nachts gesiegt   %d/5"%r.nights,"Eistreffer   %d/6"%r.chill,
		("Blutmagie gelernt" if _blood() else "Blutmagie lernen")+"   ·   %d/3 Siege"%r.wins,
		"Gemeinsam gesiegt   %d/1.000"%r.wins,"Untote besiegt   %d/3"%r.spirit,
		"%d/5 im Rudel   ·   %d/45 Treue"%[r.allies,r.faith],"Sternenlied   ·   %d/3"%r.saga]
func _evolve(r,i):
	if i>0 and not evolve_ready(r,i-1):return "Diese Gestalt ist noch verschlossen."
	if i>0:
		r.forms|=1<<(i-1)
		_note(r,"Wir tragen nun die Gestalt „"+form_name(r,i-1)+"“.")
	r.form=i
	return "Die Gestalt ist gebunden."
func _gear(r,i):
	if i<0 or i>=KIT.size():return "Ungültige Ausrüstung."
	if i>0 and not _bit(r.chest,i-1):
		var row=KIT[i]
		if g.inv.ore_total()<row[2] or g.s.coins<row[3]:return "Für dieses Stück fehlt dir Erz oder Kupfer."
		g.inv.use_ore(row[2])
		g.s.coins-=row[3]
		r.chest|=1<<(i-1)
		_note(r,"Meine erste Anprobe mit dem Stück „"+row[0]+"“.")
	r.kit=i
	return "Angelegt   ·   "+KIT[i][0]
func _food(r):
	if r.fed==g.s.day:return "Für heute bin ich satt."
	if g.s.coins<2:return "Zwei Kupfer für ein kleines Mahl fehlen."
	g.s.coins-=2
	r.fed=g.s.day
	_note(r,["Gemeinsam am Feuer gegessen.","Du hast mir einen Platz am Tisch gelassen.","Die letzte Beere schmeckte nach Sommer."][g.s.day%3])
	_earn(r,3,7,3)
	return "Gemeinsames Mahl   ·   Vertrauen +7   ·   Treue +3"
func _speak(r):
	if r.praise==g.s.day:return "Wir haben uns heute schon Zeit füreinander genommen."
	r.praise=g.s.day
	r.talk+=1
	_earn(r,1,3,4)
	var line=["Ein leises Summen antwortet dir.","Dein Begleiter lehnt sich an dich.","Für einen Moment seht ihr durch dieselben Augen."][r.talk%3]
	if r.word:
		line=[HELLO[r.mood],"„Du hast mir ein Zuhause gegeben. Wie oft ich daran denke!“",
			"„Ich höre deinen Schritt schon auf der anderen Seite der Welt.“","„An meiner Seite bleibst du nie allein.“"][r.talk%4]
	_note(r,line)
	return line
func _steps(r):
	return (r.saga==0 and r.trust>=40 and r.wins>=3) or r.done==1
func _advance(r):
	if r.saga>=3 or not _steps(r):return "Unser nächster Weg liegt noch vor uns."
	var key="oath"+str(r.id)
	if r.anniversary==0:
		r.anniversary=g.s.day+365
		g.clockwork.start_chapter(key)
		return "Dein Brief reist mit dem Boten. "+g.clockwork.chapter_hint(key)
	if g.clockwork.seconds_left(key)>0:return g.clockwork.chapter_hint(key)
	g.clockwork.close_chapter(key)
	r.saga+=1
	r.letter=r.saga
	r.done=0
	r.anniversary=0
	_note(r,"Der Brief aus dem "+str(r.saga)+". Winter ist angekommen.")
	_earn(r,10,5,10)
	confirm=""
	return "Der dritte Winter ist vergangen. Die göttliche Gestalt ist frei." if r.saga==3 else "Lies den Brief und erfülle das nächste Versprechen."
func _win(u):
	if book.is_empty() or g.codex.trial() or u.get("dummy",false):return
	var undead=u.id in ["skeleton","wraith"]
	var boss=u.id in g.battle.MAJOR
	offer(10 if boss else 3 if undead else 1)
	var seen={}
	var total=g.pacts.pack.size()
	for pet in g.pacts.pack:
		var id=pet.id
		if not book.spirits.has(id) or seen.has(id):continue
		if u.p.distance_squared_to(pet.p)>400.:continue
		seen[id]=true
		var r=book.spirits[id]
		r.wins+=1
		if undead:r.spirit+=1
		if _night():r.nights+=1
		r.allies=maxi(r.allies,mini(12,total))
		if r.anniversary==0 and ((r.saga==1 and _night()) or (r.saga==2 and undead and g.dungeon())):r.done=1
		if boss or r.wins in [1,10,25,100,500,1000]:
			_note(r,("Nachts " if _night() else "")+"an deiner Seite   ·   Sieg %d über %s."%[r.wins,FOES.get(u.id,"einen Feind")])
		_earn(r,(12 if boss else 4)*(2 if r.kit==4 else 1),2,3 if boss else 1)
func boost(m,u):
	if not book.has("spirits") or not book.spirits.has(m.id):return 1.
	var r=book.spirits[m.id]
	var b=g.battle
	var n=1.+(_level(r)-1)*.005+maxi(0,r.faith-10)*.0015
	if not g.codex.trial():
		if u.ice>0. or m.element==0:r.chill+=1
		_earn(r,2 if r.mood==4 and m.hits%3==0 else 1,0,0)
	match r.mood:
		0:
			if u.hp>u.maxhp*.75:n+=.16
		1:
			if g.s.hp<g.maxhp()*.5 and m.hits%3==0:b.shield=maxf(.8,b.shield)
		2:
			if m.hits%4==0:m.delay*=.55
		3:
			if m.hits%3==0:b._heal(.03*g.maxhp())
		5:
			if u.id in b.MAJOR:n+=.15
	match r.form:
		1:
			if _night():n+=.35
		2:u.ice=maxf(u.ice,.4 if u.id in b.MAJOR else 1.)
		3:b._heal(g.maxhp()*.015)
		4:n+=.55
		5:
			g.s.mp=minf(g.maxmp(),g.s.mp+1.)
			u.rooted=maxf(u.rooted,.35 if u.id in b.MAJOR else .95)
		6:g.pacts._march=maxf(g.pacts._march,2.)
		7:
			b._heal(g.maxhp()*.025)
			b.shield=maxf(.51,b.shield)
			b.blessings=maxi(b.blessings,1)
	if r.kit==1:n+=.18
	if r.kit==2 and m.hits%3==0:b.shield=maxf(.9,b.shield)
	if r.kit==3:m.delay*=.84
	if r.choice>0:
		match _skill(r,r.choice-1):
			0:
				if m.hits%3==0:n+=.55
			1:u.slow=maxf(1.6,u.slow)
			2:
				if m.hits%4==0:b._heal(.05*g.maxhp())
			3:
				if g.s.hp<g.maxhp()*.4:n+=.30
			4:
				if m.hits%2==0:g.s.mp=minf(g.maxmp(),g.s.mp+2.)
			5:u.fragile=maxf(u.fragile,.96)
			6:
				if m.hits%4==0:b.mirror=maxf(1.,b.mirror)
			7:
				if m.hits%3==0:b.haste=maxf(1.5,b.haste)
			8:
				if m.hits%2==0:
					u.fire=3
					u.burn_cd=.64
			9:
				if m.hits%3==0:u.rooted=maxf(u.rooted,1.1 if u.id not in b.MAJOR else .37)
			10:
				if u.hp<u.maxhp*.30:n+=.32
			11:
				if m.hits%3==0:b.cd=maxf(0.,b.cd-1.5)
	return n
