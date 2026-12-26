extends RefCounted

## Persistent pressures, not spawn tables. Locations are landmarks. No monsters
## are created, moved by teleportation, or placed on either map by this module.
const Pack=preload("res://packs87.gd")
const Groups=preload("res://groups811.gd")
const Camp=preload("res://frontier813/camp.gd")
const P=[Vector2(17,127),Vector2(-150,-58),Vector2(62,-130),Vector2(181,69),Vector2(367,-217),Vector2(-43,331)]
const TITLES=["Aschenrain","Fuchstann","Nordsaum","Eichenfurt","Königswarte","Apfelgrund"]
const DIR=["Südweg","Westpfad","Nordhang","Ostweg","Nordosten","Süden"]
const OWN=["Goblins","Banditen","Schleime","Banditen","Goblins","Goblins"]
const FORCE=[1,2,0,3,0,2]
const IDS=["front813_0","front813_1","front813_2","front813_3","front813_4","front813_5"]
const ROAD=[0,1,3]
var g
var d={}
var selected=0
var unsupported=false
var nodes={}
var clock=0.

func init_save():
	var day=int(g.s.day)
	var raw=g.s.get("frontier813",{})
	unsupported=raw is Dictionary and raw.get("v",1)!=1
	if unsupported or not raw is Dictionary:raw={}
	d={"v":1,"last":day,"wolves":2,"food":3,"sites":[],"note":"Ein Händler meldet rote Wimpel an der Eichenfurt."}
	for field in ["last","wolves","food"]:
		if raw.get(field) is int:d[field]=clampi(raw[field],0,{"last":day,"wolves":P.size()-1,"food":4}[field])
	if raw.get("note") is String:d.note=raw.note.left(165)
	for i in P.size():
		var s={"power":FORCE[i],"owner":OWN[i],"peace":0,"work":-1,"leader":"","flight":-1}
		if raw.get("sites") is Array and raw.sites.size()>i and raw.sites[i] is Dictionary:
			var r=raw.sites[i]
			for key in ["power","peace","work","flight"]:
				if r.get(key) is int:s[key]=clampi(r[key],0 if key=="power" else -1,4 if key=="power" else day+7)
			if r.get("owner") in ["Goblins","Banditen","Schleime","Sippe"]:s.owner=r.owner
			if s.power>0 and r.get("leader") is String:s.leader=r.leader.left(120)
		d.sites.append(s)
	if not unsupported:g.s.frontier813=d
	selected=0

func _roll(day,i):
	return posmod(hash([g.s.wild_seed,"frontier",day,i]),100)

func _news(day,title,body):
	d.note="Tag %d   ·   "%day+body
	g.press813.report(day,"Wildnis",title,body)

func blockade(i):
	var s=d.sites[i]
	return i in ROAD and s.power>=3

func _clear_site(i,day):
	var s=d.sites[i]
	s.power=0
	s.leader=""
	s.peace=day+3

func _nearest(pos):
	var best=0
	for i in P.size():
		if pos.distance_squared_to(P[i])<pos.distance_squared_to(P[best]):best=i
	return best

func clan(day, location:Vector2, title:String, friendly:bool)->String:
	if unsupported or d.is_empty() or title.is_empty():return ""
	for i in P.size():
		if d.sites[i].leader!=title:continue
		if friendly:
			_clear_site(i,day)
			_news(day,"Die Sippe zieht ab","%s ist wieder frei. Die Gefolgschaft von %s zieht weiter."%[TITLES[i],title])
		return TITLES[i]
	if friendly:return ""
	var idx=-1
	for i in P.size():
		var s=d.sites[i]
		if s.peace>=day or s.leader!="":continue
		if idx==-1 or location.distance_squared_to(P[i])<location.distance_squared_to(P[idx]):idx=i
	if idx<0:return ""
	var site=d.sites[idx]
	site.leader=title
	site.owner="Sippe"
	site.power=mini(4,maxi(2,site.power+1))
	_news(day,"Neue Banner","%s hat das Lager am Ort %s übernommen."%[title,TITLES[idx]])
	return TITLES[idx]

func _migrate(day):
	var old=d.wolves
	d.wolves=(old+1+_roll(day,18)%(P.size()-1))%P.size()
	d.food=3+_roll(day,16)%2
	_news(day,"Frische Fährten","Das Rudel zieht von %s nach %s. Dort gibt es noch Wild."%[TITLES[old],TITLES[d.wolves]])

func dawn(day:int):
	if unsupported or d.is_empty() or day<=d.last:return
	d.last=day
	d.food-=1
	if d.food<=0:_migrate(day)
	var strongest=-1
	var blocked=0
	for i in P.size():
		var s=d.sites[i]
		if s.peace>=day:continue
		var luck=_roll(day,i)
		if s.power==0:
			if luck<32:
				s.owner=OWN[i] if luck<21 else "Goblins"
				s.power=1
				_news(day,"Spuren im Gemäuer","%s besetzen die Ruine bei %s."%[s.owner,TITLES[i]])
		elif s.power<4 and luck<(16 if d.wolves==i else 44):
			s.power+=1
			if s.power==3 and blockade(i):
				_news(day,"Handelsweg bedroht","Bei %s sperren die Leute von %s die Straße für Händler."%[TITLES[i],s.leader] if s.leader!="" else "Bei %s sperren %s die Straße für Händler."%[TITLES[i],s.owner])
			elif s.power==4:_news(day,"Hinter Palisaden","Bei %s steht jetzt ein befestigter Außenposten."%TITLES[i])
		if s.power==0:continue
		if blockade(i):blocked+=1
		if strongest==-1 or s.power>d.sites[strongest].power:strongest=i
	if strongest>=0 and day%7==0:
		var team=g.guild813.patrol813(day)
		if team!="":
			_clear_site(strongest,day)
			g.guild813.success813(day,team)
			_news(day,"Erfolgreiche Patrouille","%s räumt das Lager bei %s. Drei Tage lang bleibt der Platz unbesetzt."%[team,TITLES[strongest]])
	if day%7==0 and blocked>0:
		var loss=0
		for i in ROAD:
			if blockade(i):loss+=1
		loss=mini(loss,g.city.d.stock)
		if loss>0:
			g.city.d.stock-=loss
			_news(day,"Ausgebliebene Lieferung","Die Sperren kosten Aurecanto %d Baumaterial. Wer vor der nächsten Lieferung eingreift, schützt die Vorräte."%loss)

func defeat(u):
	if unsupported or d.is_empty() or not u.has("pack86") or u.get("lured",false) or g.room!="":return
	var i=_nearest(u.p)
	var s=d.sites[i]
	if s.power<=0 or u.p.distance_to(P[i])>50.:return
	var kin=Groups.kind(u.id)
	var belongs={"Goblins":["goblin"],"Banditen":["clan","orc"],"Schleime":["slime"],"Sippe":["guard","orc","goblin"]}
	if kin not in belongs[s.owner]:return
	s.power-=1
	if s.power==0:
		_clear_site(i,g.s.day)
		_news(g.s.day,"Lager aufgegeben","Nach deinem Sieg fällt das Lager bei %s."%TITLES[i])

func clear():
	nodes.clear()
	clock=0.

func spawn():
	if unsupported or g.room!="" or d.is_empty():return
	for i in P.size():
		g.new_npc(IDS[i],P[i]+Vector2(0,2.7),"",TITLES[i]+" · Lagerplatz")
		g.npcs[IDS[i]].road811=true # neutral markers must not reduce eligible wild sites
	_refresh()

func _refresh():
	for i in P.size():
		if g.a.distance_squared_to(P[i])>10000.:continue
		var s=d.sites[i]
		var sig="%s.%d.%d.%d"%[s.owner,s.power,int(blockade(i)),int(i==d.wolves)]
		if nodes.has(i):
			var old=nodes[i]
			if old.get_meta("look")==sig:continue
			g.actor_pool.erase(old)
			old.visible=false
			old.queue_free()
		var camp=Camp.new()
		camp.set_meta("look",sig)
		camp.position=g.v3(P[i])
		camp.build(sig,s.owner,s.power,blockade(i),i==d.wolves)
		g.world.add_child(camp)
		g.actor_pool.append(camp)
		nodes[i]=camp

func tick(dt):
	if unsupported or g.room!="" or d.is_empty():return
	clock-=dt
	if clock>0.:return
	clock=.45
	for u in g.fauna.live.values():
		if u.hp<=0 or not u.has("pack86") or u.get("lured",false):continue
		if Pack.family(u.id)=="dragon":
			var i=_nearest(u.p)
			var s=d.sites[i]
			if u.p.distance_squared_to(P[i])>3600. or s.flight==g.s.day:continue
			s.flight=g.s.day
			if d.wolves==i:_migrate(g.s.day)
			if s.power>0:
				_clear_site(i,g.s.day)
				_news(g.s.day,"Ein Schatten am Himmel","Die Besatzer von %s fliehen vor einem Drachen."%TITLES[i])
		elif Groups.kind(u.id)=="wolf" and not u.anger and u.p.distance_to(P[d.wolves])<42.:
			# Only coax idle packs. Fauna retains collision, leash, combat, prey and fear.
			var key=u.fauna_id
			if not g.fauna.moves.has(key) and not g.fauna.blows.has(key) and u.p.distance_to(P[d.wolves])>6.:
				g.fauna.moves[key]={"action":"move","target":"","to":P[d.wolves],"speed":.66,"ttl":.42,"mode":"roam"}
	_refresh()

func interact(k):
	if unsupported or not k in IDS:return false
	selected=IDS.find(k)
	g.press813.open(3)
	return true

func _reason(i):
	if g.room!="" or not IDS[i] in g.npcs or g.a.distance_to(g.npcs[IDS[i]].p)>4.:return "Am Wegzeichen ausführen"
	if d.sites[i].work>=g.s.day:return "Heute schon eingegriffen"
	for u in g.units:
		if u.hp>0 and u.anger and g.a.distance_to(u.p)<12.:return "Erst den Kampf beenden"
	return ""

func act(id):
	if unsupported:return
	var args=id.split(":")
	if args.size()!=3 or args[0]!="front813" or not args[2].is_valid_int():return
	var i=int(args[2])
	if i<0 or i>=P.size():return
	if args[1]=="pick":
		selected=i
		return
	if selected!=i:return
	if args[1]=="walk":
		g.walk_to(IDS[i])
		return
	if args[1]!="work" or _reason(i)!="":return
	var s=d.sites[i]
	var old=s.duplicate()
	var stock=g.city.d.stock
	var log=g.city.d.history.duplicate()
	var title=""
	var info=""
	s.work=g.s.day
	if s.power>0:
		s.power=maxi(0,s.power-2)
		if s.power==0:
			_clear_site(i,g.s.day)
			g.city.gift(2,"Geborgene Balken aus "+TITLES[i])
			title="Lager geräumt"
			info="Du hast %s befreit. Drei Tage lang siedelt sich dort niemand an."%TITLES[i]
		else:
			title="Seile durchtrennt"
			info="Du schwächst das Lager bei %s um zwei Stufen."%TITLES[i]
	else:
		s.peace=g.s.day+3
		title="Wache gehalten"
		info="Deine Patrouille schützt die Ruine bei %s für drei weitere Tage."%TITLES[i]
	var note=d.note
	var old_press=g.press813.d.duplicate(true)
	_news(g.s.day,title,info)
	if not g.save_game():
		s.merge(old,true)
		g.city.d.stock=stock
		g.city.d.history=log
		d.note=note
		g.press813.d.clear()
		g.press813.d.merge(old_press)
		return
	_refresh()
	g.toast(d.note)

func draw(h,x,y,w,height):
	if unsupported:
		h.text(x+18,y+28,"Die Wildnisdaten stammen aus einer anderen Version und bleiben unangetastet.",20,h.gold)
		return
	var i=selected
	var s=d.sites[i]
	h.text(x+18,y+12,"WEGZEICHEN",18,h.gold,h.bold)
	for j in P.size():
		var sy=y+48+66*j
		h.btn(x+12,sy,304,58,TITLES[j]+"   ·   "+DIR[j],"front813:pick:"+str(j),1 if j==i else 3,18)
	h.text(x+18,y+456,"Lagebericht   ·   Tag %d"%g.s.day,16,h.sub)
	var xx=x+334
	var ww=w-xx+x-14
	h.box(xx,y+6,ww,height-16,Color("111d26"),h.edge,10)
	xx+=22
	ww-=44
	h.text(xx,y+20,TITLES[i],31,h.gold,h.serif)
	var miles=roundi(g.a.distance_to(P[i]))
	h.text(xx+ww-230,y+27,DIR[i]+("   ·   %d m"%miles if g.room=="" else ""),18,h.sub,h.bold,false,229)
	var title=["Verlassene Ruine","Feuerstelle","Zeltlager","Vorposten","Befestigte Siedlung"][s.power]
	if s.power>0:title+="   ·   "+(s.leader if s.leader!="" else s.owner)
	h.text(xx,y+75,title,23,h.white,h.bold,false,ww-142)
	for j in 4:h.gem(xx+ww-110+30*j,y+90,10,h.red if j<s.power else h.edge)
	var status="Keine Straßensperre. Patrouillen greifen selbständig ein."
	if blockade(i):status="Fuhrweg gesperrt. Alle sieben Tage verliert die Stadt 1 Baumaterial."
	elif s.power==0 and s.peace>=g.s.day:status="Bis einschließlich Tag %d vor neuer Besetzung geschützt."%s.peace
	h.text(xx,y+119,status,19,h.red if blockade(i) else h.green,h.body,false,ww)
	h.line(xx,y+160,ww)
	h.text(xx,y+177,"Wolfsfährte   ·   "+TITLES[d.wolves]+"   ·   Nahrung für %d %s"%[d.food,"Tag" if d.food==1 else "Tage"],19,h.cyan,h.bold)
	h.para(xx,y+213,"Im Jagdgebiet des Rudels wachsen Lager langsamer. Jeder Sieg über einen der Besatzer im Umkreis von 50 m schwächt das Lager.",ww,18,h.sub,25)
	h.line(xx,y+278,ww)
	h.para(xx,y+292,d.note,ww,18,h.white,24)
	var reason=_reason(i)
	var txt="Wache halten" if s.power==0 else "Lager sabotieren"
	h.text(xx,y+380,"Vor Ort einmal täglich   ·   "+("3 Tage Ruhe sichern" if s.power==0 else "Bis zu 2 Stufen abbauen, beim Räumen 2 Baumaterial für die Stadt"),17,h.sub,h.body,false,ww)
	h.btn(xx,y+420,ww*.42,52,"Zum Wegzeichen","front813:walk:"+str(i),0,19)
	h.btn(xx+ww*.42+12,y+420,ww*.58-12,52,txt if reason=="" else reason,"front813:work:"+str(i) if reason=="" else "",1 if reason=="" else 3,18)
