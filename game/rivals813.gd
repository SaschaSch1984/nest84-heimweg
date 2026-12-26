extends RefCounted
## A second chapter for existing wildlife identities. Never draws a creature,
## selects a site, grants XP or creates a second record in the wildlife log.
const R=preload("res://wildlife810/record.gd")
const Traits=R.T
const Book=Traits.Book
const Coins=preload("res://coins810.gd")
const Groups=preload("res://groups811.gd")
const JOBS={
	"orc":["Orkkrieger","Brecher","Hauptmann","Kriegshäuptling","Sturmkönig"],
	"goblin":["Plünderer","Späher","Assassine","Schattenmeister","Clanfürst"],
	"guard":["Skelett","Skelettkrieger","Todesritter","Untoter Feldherr","Knochenfürst"],
	"wolf":["Waldläufer","Rudelführer","Schattenwolf","Mondbestie","Mondwächter"],
	"slime":["Schleim","Metallschleim","Mithrilschleim","Schleimkönig","Urschleim"],
	"clan":["Kundschafter","Waffenträger","Bannerträger","Heerführer","Stammesfürst"],
	"dragon":["Schuppenträger","Feuerzahn","Sturmschwinge","Drachenfürst","Himmelswächter"],
	"lone":["Streuner","Fährtenleser","Revierwächter","Gebieter","Urahne"]
}
const ROUTES=["orc","goblin","guard","wolf","slime","clan","dragon","lone"]
const DAYS=[0,4,16,42,120]
const MAX=48
const OPEN=12
const TEACH=["Frost","Feuer","Heilmagie","Blitz","Schatten","Dornen","Zeit","Blut","Gift","Licht","Stein","Wind","Kristall","Leere","Äther","Funken","Nahkampf","Fernkampf","Stabmagie","Gefährten"]
const STATE={"hunt":"Fehde","pact":"Waffenruhe","ally":"Bündnis","fallen":"Gefallen","lost":"Wildnis","paid":"Abgeschlossen"}
var g
var book={}
var enabled=false
var selected=""
var page=0
var example=0
var manual=false
var pending=""
var cache={}
var allies={}

static func line_of(base):
	if base=="dragon":return "dragon"
	if Book._built_in(base):
		match Book.row(base)[1]:
			"Drachen":return "dragon"
			"Goblins":return "goblin"
			"Orksöldner":return "orc"
			"Wölfe":return "wolf"
			"Schleime":return "slime"
	var family=Groups.kind(base)
	return family if JOBS.has(family) else "lone"

static func _fresh(a,day):
	return {"id":a.entity_id,"name":Traits.rival_name(a),"kind":line_of(a.base),"zone":a.biome,
		"first":day,"last":day,"seen":a.period,"base":a.base,"point":a.home,"visits":1,"rank":a.rival_rank,
		"style":-1,"last_style":-1,"suffix":0,"stage":0,"state":"hunt","clan":"","oath":false,"bounty":0,"truce":0,"history":[]}

func init_save():
	selected=""
	pending=""
	page=0
	example=0
	manual=false
	cache.clear()
	allies.clear()
	var raw=g.s.get("rivals813",{"v":1,"records":{}})
	book={"v":1,"records":{},"escape":-1}
	enabled=g.fauna.enabled and raw is Dictionary and raw.get("v")==1 and raw.get("records") is Dictionary
	if not enabled:return
	book.escape=R.integer(raw.get("escape"),-1,g.wild86.period(),-1)
	var old=g.fauna.animals.rivals()
	for notes in old:
		if book.records.size()>=MAX:break
		var id=notes.entity_id
		var a=g.fauna.animals.describe(id)
		var prev=raw.records.get(id,{})
		if a.is_empty() or (a.outcome!="" and not raw.records.has(id)):continue
		if not prev is Dictionary:prev={}
		var d=_fresh(a,g.s.day)
		d.first=R.integer(prev.get("first"),1,g.s.day,g.s.day)
		d.last=R.integer(prev.get("last"),d.first,g.s.day,d.first)
		d.seen=R.integer(prev.get("seen"),a.birth_period,a.period,a.period)
		d.visits=R.integer(prev.get("visits"),1,9999,1)
		d.stage=R.integer(prev.get("stage"),0,4)
		d.style=R.integer(prev.get("style"),-1,TEACH.size()-1,-1)
		d.last_style=R.integer(prev.get("last_style"),-1,TEACH.size()-1,-1)
		d.suffix=R.integer(prev.get("suffix"),0,MAX)
		if d.suffix>0:d.name=d.name+" "+str(d.suffix)
		d.truce=R.integer(prev.get("truce"),0,g.s.day+7)
		var p=prev.get("point")
		if p is Vector2 and p.is_finite() and p.length()<1500:d.point=p
		var state=R.word(prev,"state")
		if a.outcome!="":
			d.state="lost"
			if a.credited and a.cause in ["player","companion"]:
				d.state="fallen" if state=="fallen" else "paid"
		elif state=="ally" or (state=="pact" and d.truce>g.s.day):d.state=state
		if prev.get("clan") is String:d.clan=prev.clan.left(56)
		d.oath=R.flag(prev,"oath")
		d.bounty=R.integer(prev.get("bounty"),0,180) if d.state in ["hunt","fallen"] else 0
		if prev.get("history") is Array:
			for text in prev.history.slice(0,5):
				if text is String:d.history.append(text.left(108))
		if d.history.is_empty():_note(d,d.first,"Die Gilde hat den Namen ins alte Feldbuch eingetragen.")
		book.records[id]=d
	g.s.rivals813=book
	_rebuild()

func _rebuild():
	allies.clear()
	for d in book.records.values():
		if d.state=="ally":allies[d.kind]=true

func _note(d,day,body):
	d.history.push_front(("Tag %d   ·   "%day+body).left(108))
	if d.history.size()>5:d.history.resize(5)

func _news(d,day,title,body):
	_note(d,day,body)
	g.press813.report(day,"Rivalen",title,d.name+"   ·   "+body)

func _slot(a,day):
	if book.records.has(a.entity_id):return book.records[a.entity_id]
	if book.records.size()>=MAX:
		var oldest=null
		for d in book.records.values():
			if d.state in ["paid","lost"] and (oldest==null or d.last<oldest.last):oldest=d
		if oldest==null:return {}
		book.records.erase(oldest.id)
	var rec=_fresh(a,day)
	var used={}
	for d in book.records.values():used[d.name]=true
	while used.has(rec.name):
		rec.suffix+=1
		rec.name=Traits.rival_name(a)+" "+str(rec.suffix)
	book.records[rec.id]=rec
	return rec

func _candidate(u):
	if not enabled or u.get("peace813",false) or not u.has("fauna_id") or not u.has("pack86") or u.hp<=0 or g.room!="" or u.code!="":return false
	for k in ["test","test_feeding","sandbox","preview","free_feed","practice","training","simulation","test_feed","free_feeding","lured","protected"]:
		if u.get(k,false):return false
	return g.fauna.live.has(u.fauna_id) and not g.wild86.safe(u.p)

func _style(element):
	if element>=0 and element<TEACH.size():return element
	var id=g.s.worn.weapon
	if id<g.inv.arsenal.start:return 16
	var kind=g.inv.arsenal.get_item(id).get("kind","")
	if kind in ["bow","longbow","crossbow","repeater"]:return 17
	return 18 if kind in ["tome","staff","wand"] else 16

func incoming(u,element):
	if not _candidate(u):return 1.
	var chosen=_style(element)
	if not u.has("styles813"):u.styles813={}
	u.styles813[chosen]=mini(999,u.styles813.get(chosen,0)+1)
	var multiplier=1.08 if allies.has(line_of(u.id)) else 1.
	if u.get("counter813",-1)==chosen and u.fragile<=0:
		if u.get("hint813",-1)!=chosen:
			u.hint813=chosen
			g.battle._label(u.p,TEACH[chosen]+" abgewehrt",g.GOLD)
		return multiplier*.76
	return multiplier

func _remember(u,d):
	var count=0
	for k in u.get("styles813",{}):
		if u.styles813[k]>count:
			d.last_style=k
			count=u.styles813[k]
	if count:d.seen=u.period

func _equip(u,d):
	u.career813=1.+d.stage*.05
	u.job813=JOBS[d.kind][d.stage]
	u.label=d.name.get_slice(" · ",0)+(" "+str(d.suffix) if d.suffix else "")+" · "+u.job813
	u.peace813=d.state in ["pact","ally"]
	if u.peace813:
		g.battle._cancel(u)
		u.anger=false
		u.fire=0
		u.venom=0
		u.label+=(" · Bund" if d.state=="ally" else " · Frieden")

func bind(u,a):
	if not enabled or a.is_empty():return
	u.job813=JOBS[line_of(a.base)][0]
	if not a.rival:return
	var d=_slot(a,g.s.day)
	if d.is_empty():return
	if d.seen!=a.period:
		d.style=d.last_style
		d.visits=mini(9999,d.visits+1)
		d.last=g.s.day
		d.seen=a.period
		_note(d,g.s.day,"Wieder gesehen in "+Book.ZONE.get(a.biome,"der Wildnis")+".")
	d.point=u.home
	u.counter813=d.style
	_equip(u,d)

func victory(u):
	if not _candidate(u):return
	var a=g.fauna.animals.describe(u.fauna_id)
	if a.is_empty() or not a.rival:return
	var d=_slot(a,g.s.day)
	if d.is_empty():return
	d.last=g.s.day
	d.rank=a.rival_rank
	_remember(u,d)
	cache.erase(d.id)
	_equip(u,d)
	_news(d,d.last,"Eine Niederlage bleibt","Hat dich besiegt und studiert deinen Kampfstil.")
	_promote(d,d.last)
	selected=d.id

func wounded(u):
	if not _candidate(u) or u.hp>u.maxhp*.35 or not u.has("styles813") or u.get("ran813",false):return
	if u.fauna_id in cache:return
	var d=book.records.get(u.fauna_id)
	if d==null:
		if book.escape==u.period or book.records.size()>=MAX:return
		var n=0
		for v in book.records.values():
			if v.state=="hunt" or v.state=="pact":n+=1
		if n>=OPEN:return
	var a=g.fauna.animals.describe(u.fauna_id)
	if a.is_empty() or a.tamed or a.trust>0 or a.story!="" or a.outcome!="":return
	cache[u.fauna_id]=0.
	if d!=null and d.state=="hunt" and not u.get("hint_pact813",false):
		u.hint_pact813=true
		selected=d.id
		g.toast("Der Gegner wankt. Öffne die Rivalenakte, um ihn zu verschonen.")

func _escaped(u):
	var id=u.fauna_id
	cache.erase(id)
	if not _candidate(u) or u.hp>.35*u.maxhp:return
	var day=g.s.day
	u.ran813=true
	if book.records.has(id):
		var old=book.records[id]
		_remember(u,old)
		old.last=day
		_note(old,day,"Ist verwundet entkommen und erinnert sich an deine Angriffe.")
		return
	if book.escape==u.period or book.records.size()>=MAX:return
	var event=g.fauna._event("escape",g.fauna.views.identity(u))
	var a=g.fauna.animals.remember_escape813(event)
	if a.is_empty():return
	# The confirmed escape already has its permanent wildlife identity.
	u.ob.figures813.fauna(a)
	book.escape=u.period
	var d=_slot(a,day)
	if d.is_empty():return
	_remember(u,d)
	u.fauna_power=a.power_multiplier
	_equip(u,d)
	selected=id
	_news(d,day,"Ein Name für die Narbe","Hat sich schwer verwundet zurückgezogen. Die Gilde sucht Zeugen.")
	g.toast(d.name+" ist dir entkommen. Schau ins Rivalenbuch.")

func tick(dt):
	if not enabled:return
	for id in cache.keys():
		var u=g.fauna.live.get(id)
		if u==null or not _candidate(u) or u.hp>u.maxhp*.35 or u.get("peace813",false):
			cache.erase(id)
			continue
		if u.ice>0. or u.rooted>0. or u.wind>0.:continue
		cache[id]+=dt
		var away=g.a.direction_to(u.p)
		if away.is_zero_approx():away=Vector2.RIGHT
		if not g.wild86.safe(g.a):
			# The normal fauna movement checks terrain, city and range.
			g.fauna.moves[id]={"action":"move","mode":"flee","target":"player","to":u.p+away*6.,"speed":1.1,"ttl":.35}
		if u.p.distance_to(g.a)>=5. and cache[id]>=.8:_escaped(u)
		elif cache[id]>5.:cache.erase(id)

func depart(u):
	var id=u.get("fauna_id","")
	if id in cache and u.p.distance_to(g.a)>=5.:_escaped(u)
	cache.erase(id)

func _settlement(d,day,friendly):
	if d.kind not in ["goblin","orc","guard","clan"] or d.stage<3:return
	if d.oath!=friendly or (not friendly and g.wild86.safe(d.point)):return
	d.clan=g.frontier813.clan(day,d.point,d.name,friendly)
	d.oath=not friendly and d.clan!=""
	if d.clan!="":_note(d,day,("Das Lager legt die Waffen nieder. " if friendly else "Ein Lager folgt diesem Banner. ")+d.clan)

func defeat(report,credited):
	if not enabled or report.is_empty():return
	var id=report.entity_id
	cache.erase(id)
	var d=book.records.get(id)
	if d==null or d.state in ["paid","lost","fallen"]:return
	d.last=g.s.day
	if credited and report.cause in ["player","companion"]:
		d.state="fallen" if d.bounty>0 else "paid"
		_news(d,d.last,"Die Fehde endet","Die Gilde hat den Sieg bestätigt.")
	else:
		d.state="lost"
		d.bounty=0
		_news(d,d.last,"Eine Fährte endet","Kam in der Wildnis um. Die Gilde zahlt kein Kopfgeld.")
	_settlement(d,d.last,true)
	_rebuild()

func _promote(d,day):
	var age=day-d.first+maxi(0,d.rank-1)*6+mini(d.visits-1,10)*2
	var level=0
	for j in DAYS.size():
		if age>=DAYS[j]:level=j
	if level<=d.stage:return
	d.stage=level
	var u=g.fauna.live.get(d.id)
	if u!=null:_equip(u,d)
	_news(d,day,"Aufstieg in der Wildnis","Erreicht den Titel "+JOBS[d.kind][level]+".")
	if d.stage>=3 and d.state=="hunt" and d.clan=="":
		_settlement(d,day,false)

func dawn(day:int):
	if not enabled:return
	for d in book.records.values():
		if d.state not in ["hunt","pact","ally"]:continue
		if d.state=="pact" and d.truce<=day:
			d.state="hunt"
			_news(d,day,"Die Frist endet","Die sieben Tage der Waffenruhe sind verstrichen.")
			_settlement(d,day,false)
			if d.id in g.fauna.live:_equip(g.fauna.live[d.id],d)
		_promote(d,day)

func _near(d):
	var u=g.fauna.live.get(d.id)
	return u!=null and _candidate(u) and not g.wild86.safe(g.a) and u.p.distance_to(g.a)<=12.

func _amount(d):return 20+18*d.stage+10*d.rank

func _ordered():
	var list=book.records.values()
	list.sort_custom(func(a,b):
		var pa=int(a.state in ["paid","lost"])
		var pb=int(b.state in ["paid","lost"])
		if pa!=pb:return pa<pb
		if a.last!=b.last:return a.last>b.last
		return a.id<b.id)
	return list

func act(id):
	if not enabled or g.menu!="press813" or g.press813.tab!=1:return
	var cmd=id.get_slice(":",1)
	var idx=int(id.get_slice(":",2))
	var rows=_ordered()
	if cmd=="manual":
		manual=not manual
		pending=""
		return
	if cmd=="cancel":
		pending=""
		return
	if cmd=="path":
		example=posmod(example+idx,ROUTES.size())
		return
	if cmd=="pick" and idx>=0 and idx<rows.size():
		selected=rows[idx].id
		pending=""
		page=idx/6
		return
	if cmd=="page":
		page=clampi(page+idx,0,maxi(0,(rows.size()-1)/6))
		if not rows.is_empty():selected=rows[page*6].id
		pending=""
		return
	var d=book.records.get(selected)
	if d==null:return
	if cmd in ["ally","pact"] and pending!=cmd:
		pending=cmd
		return
	pending=""
	var prev=d.duplicate(true)
	var purse=g.s.coins
	var body=""
	if cmd=="hunt" and d.state=="hunt" and d.bounty==0:
		d.bounty=_amount(d)
		body="Du übernimmst den Auftrag für "+Coins.short(d.bounty)+"."
	elif cmd=="pact" and d.state=="hunt" and _near(d) and g.fauna.live[d.id].hp<=g.fauna.live[d.id].maxhp*.35:
		d.state="pact"
		d.truce=g.s.day+7
		d.bounty=0
		body="Du gewährst sieben Tage Frieden und verzichtest auf das Kopfgeld."
	elif cmd=="ally" and d.state=="pact" and g.s.day<d.truce and Coins.debit(g.s,24):
		d.state="ally"
		body="Ein Bündnis wird besiegelt. Du kennst jetzt die Schwächen dieser Familie."
	elif cmd=="claim" and g.realms.at_desk() and d.state=="fallen" and d.bounty>0 and g.s.coins<=Coins.LIMIT-d.bounty:
		g.s.coins+=d.bounty
		d.state="paid"
		body="Kopfgeld ausgezahlt   ·   "+Coins.short(d.bounty)
		d.bounty=0
	else:
		g.toast("Diese Entscheidung ist gerade nicht möglich.")
		return
	_note(d,g.s.day,body)
	var before={}
	if cmd=="pact" and d.oath:
		before={"frontier":g.frontier813.d.duplicate(true),"press":g.press813.d.duplicate(true)}
		_settlement(d,g.s.day,true)
	if not g.save_game():
		if not before.is_empty():
			g.frontier813.d.clear()
			g.frontier813.d.merge(before.frontier)
			g.press813.d.clear()
			g.press813.d.merge(before.press)
		g.s.coins=purse
		book.records[selected]=prev
		g.toast("Der Vertrag wurde nicht gespeichert.")
		return
	_rebuild()
	if cmd in ["ally","pact"] and g.fauna.live.has(d.id):
		cache.erase(d.id)
		_equip(g.fauna.live[d.id],d)
	g.toast(body)

const FAMILIES={"orc":"Orks","goblin":"Goblins","wolf":"Wölfe","guard":"Knochengarde","slime":"Schleime","clan":"Sippen","dragon":"Drachen","lone":"Einzelgänger"}
const NOTES={
	"orc":"Wer den Kriegshäuptling verschont, kann eine ganze Sippe zum Abzug bewegen.",
	"goblin":"Ein Schattenmeister kann mit seiner Sippe ein freies Lager an der Straße besetzen.",
	"wolf":"Wölfe tragen den Namen ihres ersten Duells über den Wechsel der Wachen hinaus.",
	"guard":"Ein Feldherr kann einem verlassenen Lager ein neues Banner geben.",
	"slime":"Die Titel der Schleime gelten im Kampf. Nur die letzten fünf Mahlzeiten verändern die Form.",
	"clan":"Eine Fehde mit einem Heerführer kann den nächstgelegenen Handelsweg gefährden.",
	"dragon":"Auch ein Himmelswächter kehrt nur zurück, wenn seine Art in seinem Revier erscheint.",
	"lone":"Einzelgänger kehren in ihr Revier zurück. Sie führen keine Truppen ins Feld."
}

func _path(h,x,y,w,kind,stage):
	var step=float(w)/5.
	h.line(x+step*.5,y+18,step*4,h.edge)
	if stage>0:h.line(x+step*.5,y+18,step*stage,h.gold)
	for j in 5:
		var mid=x+(j+.5)*step
		var color=h.gold if stage<0 or j<=stage else h.muted
		h.gem(mid,y+18,17 if j==stage else 12,color)
		h.gem(mid,y+18,12 if j==stage else 9,h.dark)
		h.gem(mid,y+18,7 if j==stage else 4,color)
		h.text(mid,y+40,JOBS[kind][j],17,h.gold if j==stage else h.white,h.bold,true,step-10)
		h.text(mid,y+66,("Anfang" if j==0 else "ab %d Tagen"%DAYS[j]) if stage<0 else ("Ursprung" if j==0 else "+"+str(j*5)+" % Kraft"),15,color,h.body,true,step-8)

func _guides(h,x,y,w,height):
	var kind=ROUTES[example]
	h.box(x,y,w,211,h.panel,h.edge,5)
	h.btn(x+16,y+16,50,40,"‹","riv813:path:-1")
	h.btn(x+w-66,y+16,50,40,"›","riv813:path:1")
	h.text(x+w*.5,y+13,"Die Laufbahn der "+FAMILIES[kind],28,h.gold,h.serif,true,w-150)
	h.text(x+w*.5,y+57,NOTES[kind],18,h.sub,h.body,true,w-30)
	_path(h,x+16,y+99,w-32,kind,-1)
	h.text(x+4,y+223,"Wie aus einem Gegner ein Rivale wird",23,h.white,h.serif,false,w-256)
	if not book.records.is_empty():h.btn(x+w-234,y+216,234,41,"Zurück zu den Akten","riv813:manual",0,16)
	var titles=["Überleben","Wiedersehen","Entscheiden"]
	var explain=[
		"Ein wildes Wesen kann dir mit höchstens 35 % Leben entkommen. Lass ihm fünf Meter Vorsprung. Auch wer dich besiegt, bekommt einen Namen.",
		"Ab der nächsten Wache ist ein Wiedersehen im selben Revier möglich. Der Rivale wehrt 24 % deines häufigsten Angriffsstils ab. Wechsle die Angriffsart.",
		"Nimm vor dem Sieg das Kopfgeld an oder schließe bei höchstens 35 % Leben in der Nähe des Rivalen Frieden. Sieben Tage lang kannst du ein Bündnis besiegeln."
	]
	for j in 3:
		var width=(w-24)/3.
		var left=x+j*(width+12.)
		h.box(left,y+266,width,height-306,h.dark,h.edge,5)
		h.gem(left+25,y+295,9,h.gold)
		h.text(left+43,y+280,titles[j],21,h.gold,h.bold)
		h.para(left+18,y+320,explain[j],width-34,17,h.sub,22)
	h.text(x+w*.5,y+height-29,"Wiedersehen und Siege verkürzen die Zeit bis zum nächsten Titel.   ·   Laufbahn %d von %d"%[example+1,ROUTES.size()],16,h.muted,h.body,true,w-12)

func _tint(h,d):
	if d.state in ["pact","ally"]:return h.green
	if d.state=="hunt":return h.red
	return h.gold if d.state=="fallen" else h.muted

func _list(h,x,y,w,height,rows):
	h.text(x+4,y+6,"Feldakten",23,h.gold,h.serif)
	h.btn(x+w-155,y+1,155,40,"Laufbahnen","riv813:manual",3,16)
	for j in 6:
		var idx=page*6+j
		if idx>=rows.size():break
		var d=rows[idx]
		var yy=y+52+67*j
		var hi=h.keyrect(x,yy,w,60,"riv813:pick:"+str(idx))
		var active=d.id==selected
		h.box(x,yy,w,60,h.tint if active or hi else h.dark,h.gold if active else h.edge,4)
		h.gem(x+16,yy+29,8,_tint(h,d))
		h.text(x+33,yy+5,d.name,18,h.white,h.bold,false,w-41)
		h.text(x+33,yy+31,STATE[d.state]+"   ·   "+JOBS[d.kind][d.stage],16,_tint(h,d),h.body,false,w-41)
	var count=1+(rows.size()-1)/6
	h.btn(x,y+height-42,54,41,"‹","riv813:page:-1" if page>0 else "",3)
	h.btn(x+w-54,y+height-42,54,41,"›","riv813:page:1" if page+1<count else "",3)
	h.text(x+w*.5,y+height-34,"%d  /  %d"%[page+1,count],19,h.sub,h.bold,true)

func _choices(h,x,y,w,d):
	var msg=""
	var u=g.fauna.live.get(d.id)
	if d.state=="hunt":
		var near=_near(d) and u.hp<=u.maxhp*.35
		var val=Coins.short(d.bounty if d.bounty else _amount(d))
		if pending=="pact" and near:
			msg="Sieben Tage Waffenruhe. Ein laufendes Kopfgeld verfällt."
			h.btn(x,y+32,w*.48,44,"Abbrechen","riv813:cancel",3,18)
			h.btn(x+w*.5,y+32,w*.5,44,"Frieden bestätigen","riv813:pact",1,18)
		else:
			msg="Du kannst jetzt Frieden anbieten." if near else "Verschonen bei höchstens 35 % Leben und bis zu 12 m Abstand."
			h.btn(x,y+32,w*.48,44,("Auftrag läuft   ·   " if d.bounty else "Kopfgeld annehmen   ·   ")+val,"" if d.bounty else "riv813:hunt",0,18)
			h.btn(x+w*.5,y+32,w*.5,44,"Verschonen","riv813:pact" if near else "",1 if near else 3,18)
	elif d.state=="pact":
		msg="Frieden bis Tag %d. Ein Bund gibt dir gegen diese Gruppe 8 %% mehr Schaden."%d.truce
		if pending=="ally":
			h.btn(x,y+32,w*.48,44,"Abbrechen","riv813:cancel",3,18)
			h.btn(x+w*.5,y+32,w*.5,44,"Bund besiegeln   ·   24 K","riv813:ally",1,18)
		else:
			h.btn(x,y+32,w*.56,44,"Bündnis schließen   ·   24 K","riv813:ally" if g.s.coins>=24 else "",0,18)
			h.text(x+w*.59,y+43,"Börse   ·   "+Coins.short(g.s.coins),17,h.gold,h.bold,false,w*.4)
	elif d.state=="fallen":
		msg="Kopfgeld bei Mira im Gildenhaus   ·   "+Coins.short(d.bounty)
		if g.realms.at_desk():h.btn(x,y+32,w*.58,44,"Kopfgeld abholen   ·   "+Coins.short(d.bounty),"riv813:claim",1,18)
		elif not g.dungeon() and not g.academy.trial():h.btn(x,y+32,w*.58,44,"Zu Mira" if g.room=="gilde" else "Zum Gildenhaus","realms:desk",1,18)
	else:
		msg={"ally":"Dein Bund gewährt dir 8 % mehr Schaden gegen diese Gruppe.","paid":"Die Gilde hat die Akte geschlossen.","lost":"Die Wildnis hat den Rivalen geholt. Ein Kopfgeld wird nicht ausgezahlt."}[d.state]
		h.text(x,y+36,NOTES[d.kind],17,h.muted,h.body,false,w)
	h.text(x,y+1,msg,17,h.white,h.body,false,w)

func _dossier(h,x,y,w,height,d):
	h.box(x,y,w,height,h.panel,h.edge,5)
	h.text(x+20,y+11,d.name,25,h.white,h.serif,false,w-215)
	h.text(x+w-100,y+16,STATE[d.state],19,_tint(h,d),h.bold,true,163)
	var stats=Book.ZONE.get(d.zone,"Wildnis")+"   ·   "+("1 Sichtung" if d.visits==1 else str(d.visits)+" Sichtungen")+"   ·   Rivalenrang "+str(d.rank)+" / 5   ·   +"+str(d.rank*6)+" % Kraft"
	h.text(x+20,y+49,stats,17,h.sub,h.body,false,w-44)
	_path(h,x+8,y+80,w-16,d.kind,d.stage)
	h.box(x+15,y+181,w-30,66,h.dark,Color.TRANSPARENT,3)
	var info="Noch kein Angriffsmuster erkannt"
	if d.style>=0:info="Abwehr   ·   "+TEACH[d.style]+" verursacht 24 % weniger Schaden"
	elif d.last_style>=0:info="Beim nächsten Treffen   ·   24 % Abwehr gegen "+TEACH[d.last_style]
	h.text(x+30,y+188,info,18,h.cyan,h.bold,false,w-58)
	var advice="Wechsle den Stil oder brich die Abwehr mit Kristallmagie."
	if d.style!=d.last_style and d.style>=0 and d.last_style>=0:advice="Beim nächsten Treffen gilt die Abwehr gegen "+TEACH[d.last_style]+"."
	if d.style<0 and d.last_style<0:advice="Ein Überlebender merkt sich deine häufigste Angriffsart."
	h.text(x+30,y+217,advice,16,h.sub,h.body,false,w-58)
	h.text(x+22,y+261,"Fährte",19,h.gold,h.bold)
	h.line(x+100,y+274,w-124)
	for i in mini(4,d.history.size()):
		h.text(x+22,y+292+25*i,d.history[i],16,h.white if i==0 else h.sub,h.body,false,w-40)
	h.line(x+20,y+399,w-40)
	_choices(h,x+20,y+413,w-40,d)

func draw(h,x,y,w,height):
	if not enabled:
		h.text(x+w/2.,y+180,"Die Gilde kann dieses Feldbuch nicht lesen.",22,h.gold,h.serif,true)
		return
	if book.records.is_empty() or manual:
		_guides(h,x,y,w,height)
		return
	var rows=_ordered()
	if not book.records.has(selected):selected=rows[0].id
	for i in rows.size():
		if rows[i].id==selected:
			page=i/6
			break
	_list(h,x,y,330,height,rows)
	_dossier(h,x+346,y,w-346,height,book.records[selected])
