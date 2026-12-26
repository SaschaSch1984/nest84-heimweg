extends RefCounted
## Home governments, roads and institutions stay put. Only public officials,
## diplomatic ties and merchant prices change. Indices follow realms86.json.
const Coins=preload("res://coins810.gd")
const Chart=preload("res://embassy811.gd")
const TRADERS=["Hedda","Emil","Kara","Halvar","Ilva","Milan","Tala","Yaro","Naila","Timo","Eira","Sorin"]
const NAMES=["Veyrath","Kranichmark","Orsheim","Jarltümer","Avelin","Neun Pfade","Serakh","Rote Ebenen","Sahran","Hafenliga","Velis","Morgenbucht","Aurecanto"]
const DATIVE=["Veyrath","der Kranichmark","Orsheim","den Jarltümern","Avelin","den Neun Pfaden","Serakh","den Roten Ebenen","Sahran","der Hafenliga","Velis","der Morgenbucht","Aurecanto"]
const RULE=["Erbkönigtum","Fürstentum","Bergmonarchie","Wahljarltum","Hainmonarchie","Pfadebund","Glasmonarchie","Reiterbund","Erbkönigtum","Hafenliga","Nachtmonarchie","Städterat","Stadtrat"]
const TITLES=["König","Fürstin","Königin","Hochjarl","Königin","Sprecherin","Königin","Erster Reiter","Königin","Erste Kapitänin","König","Ratsvorsitzende"]
const SUCCESSORS=[
	["Jarom","Lion","Valtan","Nero"],["Sofia","Dalia","Serena","Renata"],
	["Vigdis","Thora","Edda","Gunnhild"],["Leif","Magnar","Bjarne","Tore"],
	["Laerin","Junia","Amaris","Lyra"],["Minka","Avani","Talaia","Linne"],
	["Kira","Thesia","Anka","Varis"],["Dagor","Ruk","Zen","Varn"],
	["Naima","Yara","Selma","Aziza"],["Maira","Nura","Liv","Irene"],
	["Emer","Velkan","Envar","Iven"],["Taline","Verena","Melina","Ylva"]]
# The last row is the local council. Its four district guilds and Mira's
# adventurers are included in totals but do not belong to another kingdom.
const TRADE=[4,6,3,3,2,4,4,5,7,9,3,5,4]
const QUEST=[7,3,6,5,5,6,5,4,4,3,7,5,1]
const GUILDS=["Ährensiegel","Goldener Kranich","Ambossbund","Eiskiel","Blütenkelch","Neun Federn","Glasflamme","Salzreiter","Kupferstern","Freie Kiele","Nachtsiegel","Lichtbote","Westkai"]
const RIDERS=["Grauwölfe","Hofreiter","Tiefenwacht","Fjordläufer","Grünwacht","Nebelpfad","Aschenwehr","Rote Sporen","Dünenwacht","Sturmvögel","Sternwacht","Erstes Licht","Miras Gilde"]
const NEWS_CAP=32
const DELAY=[1,2,2,3,3,4]
const FOOD=[2,7,9,3,0,4,1,10,5,8,11,6]
var g
var d={}
var page="map"
var seat=0
var letter=0
var message=""
var ui=Chart.new()
var merchants=TRADE.reduce(func(a,b):return a+b)
var adventurers=QUEST.reduce(func(a,b):return a+b)

func _blank():
	var state={"crown":[],"war":[],"ally":[],"since":[],"petition":[]}
	for i in 12:
		state.crown.append(0)
		state.since.append(0)
		state.war.append(-1)
		state.ally.append(-1)
	return state

func _valid_court(c):
	if not c is Dictionary:return false
	for k in ["crown","war","ally","since"]:
		if not c.get(k) is Array or c[k].size()!=12:return false
		for i in 12:
			var j=c[k][i]
			if not j is int:return false
			if k in ["war","ally"]:
				if j< -1 or j>=12 or i==j or j>=0 and (not c[k][j] is int or c[k][j]!=i):return false
			elif j<0 or j>g.s.day:return false
	for i in 12:
		if c.war[i]>=0 and c.war[i]==c.ally[i]:return false
	if not c.get("petition") is Array or c.petition.size() not in [0,2]:return false
	if c.petition.size()==2:
		var i=c.petition[0]
		var j=c.petition[1]
		if not i is int or not j is int or i not in range(12) or j not in range(12):return false
		if i==j or c.war[i]<0 or c.war[j]>=0 or c.ally[j]>=0 or c.ally[i]>=0:return false
	return true

func _valid_letter(m):
	if not m is Dictionary:return false
	for k in ["title","text","via","kind"]:
		if not m.get(k) is String or m[k].length()>440:return false
	for k in ["id","day","arrival"]:
		if not m.get(k) is int:return false
	return m.id in range(13) and m.day>=1 and m.day<=m.arrival and m.arrival<=g.s.day+4

func _valid(s):
	if not s is Dictionary or not s.get("v") is int or s.v!=1:return false
	if not s.get("last") is int or s.last<1 or s.last>g.s.day:return false
	if not s.get("next") is int or s.next<=s.last or s.next>s.last+20:return false
	if not s.get("seed") is int or not s.get("unread") is int:return false
	if not _valid_court(s.get("live")) or not _valid_court(s.get("known")):return false
	if not s.get("pending") is Dictionary or not s.pending.is_empty() and not _valid_letter(s.pending):return false
	if not s.get("archive") is Array or s.archive.is_empty() or s.archive.size()>NEWS_CAP:return false
	for m in s.archive:
		if not _valid_letter(m):return false
	if not s.get("sold") is Array or s.sold.size()!=5:return false
	for n in s.sold:
		if not n is int or n<0 or n>5:return false
	return true

func init_save():
	var raw=g.s.get("realms811")
	if _valid(raw):
		d=raw
		d.unread=clampi(d.unread,0,d.archive.size())
		# Letters in pre-814 saves had already been published in the newspaper.
		if not d.has("bag814"):
			d.bag814=d.archive.duplicate(true)
			d.unread=0
		else:
			var papers=[]
			if d.bag814 is Array:
				for m in d.bag814.slice(0,NEWS_CAP):
					if _valid_letter(m) and m.arrival<=g.s.day:papers.append(m)
			d.bag814=papers
	else:
		var day=g.s.day
		var m={"day":day,"arrival":day,"title":"Die ersten Wagen sind da","id":12,"kind":"start","via":"Handelsgilde am Westkai","text":"Jeden Morgen bringt eine andere Karawane Waren zum Brückenmarkt in Aurecanto. Neue Briefe holst du bei Mira im Gildenhaus ab. Für Nachrichten aus Übersee brauchen die Boten bis zu vier Tage."}
		d={"v":1,"last":day,"next":day+2,"seed":g.worldbook.d.seed,"live":_blank(),"known":_blank(),"pending":{},"archive":[m],"bag814":[],"unread":1,"sold":[0,0,0,0,0]}
	g.s.realms811=d
	page="map"
	seat=0
	letter=0
	message=""
	tick(0.)

func _roll(day,salt,n):
	# A private stream per date and purpose, independent of encounter rolls.
	return posmod(hash([d.seed,day,salt]),n)

func region(i):
	return g.routes86.lore.worlds[i/2] if i<12 else g.routes86.lore.worlds[0]

func realm(i):
	return region(i)[5][i%2][0] if i<12 else "Aurecanto"

func capital(i):
	return g.routes86.lore.offices[i][0] if i<12 else "Rathaus am Markt"

func ruler(i,c=null):
	if i==12:return "Stadtrat von Aurecanto"
	if c==null:c=d.known
	var level=c.crown[i]
	if level==0:return "König Edric" if i==0 else region(i)[5][i%2][1]
	var n=SUCCESSORS[i].size()
	var name=SUCCESSORS[i][(level-1)%n]
	return TITLES[i]+" "+name+(" "+str(1+(level-1)/n)+"." if level>n else "")

func _letter(day,i,kind,title,body):
	var official=kind in ["war","murder","removed"]
	var via=("Abenteurergilde · "+RIDERS[i]) if official else ("Handelsgilde · "+GUILDS[i])
	d.pending={"day":day,"arrival":day+DELAY[i/2],"id":i,"kind":kind,"title":title,"text":body,"via":via}

func _change_ruler(day,i,kind):
	var c=d.live
	var old=ruler(i,c)
	c.crown[i]+=1
	var title={"natural":"Trauer in ","murder":"Anschlag in ","removed":"Machtwechsel in "}[kind]
	var cause={"natural":"ist nach langer Krankheit gestorben.","murder":"wurde auf der Heimreise ermordet. Die Gilde sucht Zeugen.","removed":"wurde vom Rat abgesetzt."}[kind]
	var transfer=" übernimmt heute die Krone." if i in [0,2,4,6,8,10] else " übernimmt heute das Amt."
	_letter(day,i,kind,title+capital(i),old+" "+cause+" "+ruler(i,c)+transfer+" Die bestehenden Verträge bleiben gültig.")

func _start_war(day,i,j):
	var c=d.live
	c.war[i]=j
	c.war[j]=i
	c.since[i]=day
	c.since[j]=day
	var appeal=(" "+capital(i)+" sucht Verbündete.") if c.ally[i]<0 else (" "+capital(i)+" ruft "+capital(c.ally[i])+" um Hilfe.")
	var partners=_options(i,"ally")
	if c.ally[i]<0 and not partners.is_empty():
		var ally=partners[_roll(day,13,partners.size())]
		c.petition=[i,ally]
		appeal=" Ein Gesandter bittet in "+capital(ally)+" um Beistand."
	var incident=["Ein Konvoi kehrte ohne Ladung zurück.","Die Gegenseite hat zwei Gildenschiffe beschlagnahmt.","Beide Seiten erheben Zoll am selben Hafen."][_roll(day,19,3)]
	_letter(day,i,"war",capital(i)+" ruft zu den Waffen",incident+" "+ruler(i,c)+" erklärt der Regierung in "+capital(j)+" den Krieg. Frachten aus "+DATIVE[i]+" und "+DATIVE[j]+" werden teurer."+appeal)

func _alliance(day,i,j):
	var c=d.live
	c.ally[i]=j
	c.ally[j]=i
	var msg="Nach dem Hilferuf aus "+capital(i)+" schickt "+capital(j)+" Begleitschutz." if c.war[i]>=0 else "Die beiden Regierungen lassen ihre Handelszüge gemeinsam bewachen."
	_letter(day,i,"ally","Bündnis mit "+DATIVE[j],ruler(i,c)+" und "+ruler(j,c)+" schließen in "+capital(i)+" einen Beistandspakt. "+msg+" Auf friedlichen Routen sinken die Frachtpreise.")

func _peace(day,i):
	var c=d.live
	var j=c.war[i]
	var days=day-c.since[i]
	c.war[i]=-1
	c.war[j]=-1
	c.since[i]=0
	c.since[j]=0
	_letter(day,i,"peace","Frieden in "+capital(i),"Nach %d Tagen enden die Kämpfe zwischen %s und %s. Die beiden Höfe öffnen ihre Häfen. Die Karawanen streichen den Kriegszuschlag."%[days,DATIVE[i],DATIVE[j]])

func _options(i,key):
	var c=d.live
	var ids=[]
	for j in 12:
		if i==j or j==c.war[i] or j==c.ally[i] or c[key][j]>=0:continue
		if key=="ally" and c.war[j]>=0:continue
		ids.append(j)
	return ids

func _event(day):
	var c=d.live
	var first=_roll(day,2,12)
	var odds=_roll(day,3,100)
	# A request is always answered by the next dispatch. Neither party can
	# sign an unrelated agreement while the decision is still pending.
	if not c.petition.is_empty():
		var i=c.petition[0]
		var j=c.petition[1]
		c.petition=[]
		if _roll(day,41,100)<65:_alliance(day,i,j)
		else:_letter(day,j,"decline",capital(j)+" bleibt neutral",ruler(j,c)+" lehnt die Bitte aus "+capital(i)+" ab. Die Wachen werden für den Schutz der eigenen Wege gebraucht. Die Gesandtschaft kehrt ohne Verbündete zurück.")
		return
	var wars=[]
	var pacts=[]
	for k in 12:
		var i=(first+k)%12
		if c.war[i]>=0:wars.append(i)
		if c.ally[i]>=0:pacts.append(i)
	# If both courts have been fighting for two months, start talks before
	# creating new conflicts. No side can declare multiple simultaneous wars.
	for i in wars:
		if day-c.since[i]>=60:
			_peace(day,i)
			return
	if odds<9:
		_change_ruler(day,first,"natural" if odds<5 else "removed" if odds<8 else "murder")
		return
	if not wars.is_empty() and odds<49:
		var i=wars[0]
		var partners=_options(i,"ally")
		if c.ally[i]<0 and not partners.is_empty():
			_alliance(day,i,partners[_roll(day,13,partners.size())])
		else:_peace(day,i)
		return
	if not pacts.is_empty() and odds>83:
		var i=pacts[0]
		var j=c.ally[i]
		c.ally[i]=-1
		c.ally[j]=-1
		_letter(day,i,"split","Das Siegel ist gebrochen",ruler(i,c)+" lässt den Pakt zwischen "+DATIVE[i]+" und "+DATIVE[j]+" auslaufen. Ab morgen bezahlt jede Karawane wieder ihre eigene Eskorte.")
		return
	for k in 12:
		var i=(first+k)%12
		var key="war" if odds<67 else "ally"
		if c[key][i]>=0:continue
		var ids=_options(i,key)
		if ids.is_empty():continue
		var j=ids[_roll(day,7,ids.size())]
		if key=="war":_start_war(day,i,j)
		else:_alliance(day,i,j)
		return
	if not wars.is_empty():_peace(day,wars[0])
	else:_change_ruler(day,first,"removed")

func _deliver(day):
	if d.pending.is_empty() or d.pending.arrival>day:return
	var m=d.pending
	d.known=d.live.duplicate(true)
	d.pending={}
	_publish(m)

func civic_post(kind,title,body,via):
	# A local letter reaches the market immediately, independent of the courier.
	_publish({"day":g.s.day,"arrival":g.s.day,"id":12,"kind":kind,"title":title,"text":body,"via":via})

func _publish(m):
	d.archive.push_front(m)
	if d.archive.size()>NEWS_CAP:d.archive.pop_back()
	d.unread=mini(NEWS_CAP,d.unread+1)
	if g.started and g.menu=="" and m.arrival==g.s.day:g.toast("Neue Post bei Mira im Gildenhaus")

func at_desk():
	return g.started and g.room=="gilde" and g.npcs.has("mira") and g.a.distance_to(g.npcs.mira.p)<=3.2

func post_action():
	if d.unread==0:return "realms:news"
	if g.dungeon() or g.academy.trial():return ""
	if at_desk():return "realms:collect"
	return "realms:desk"

func post_label():
	if d.unread==0:return "Briefarchiv"
	if g.dungeon() or g.academy.trial():return "Post wartet in der Gilde"
	if at_desk():return "Post abholen   ·   "+str(d.unread)
	return ("Zu Mira" if g.room=="gilde" else "Zum Gildenhaus")+"   ·   "+str(d.unread)

func collect():
	# Arrival, possession and reading are separate. Changing a tab can never collect.
	if not at_desk() or d.unread<1 or g.loading or g.is_switching:return false
	var count=int(d.unread)
	var incoming=d.archive.slice(0,count)
	for row in incoming:
		if row.arrival>g.s.day:return false
	var previous=d.bag814
	var press=g.press813.d.duplicate(true)
	var book=g.worldbook.d.log.duplicate(true)
	d.bag814=(incoming+previous).slice(0,NEWS_CAP)
	d.unread=0
	for i in range(count-1,-1,-1):
		var row=incoming[i]
		g.worldbook.record(row.title,row.text)
	g.press813._letters()
	if not g.save_game():
		d.bag814=previous
		d.unread=count
		g.worldbook.d.log=book
		g.press813.d=press
		g.s.press813=press
		g.toast("Post verbleibt bei Mira. Speichern fehlgeschlagen.")
		return false
	g.snd("loot")
	open_news()
	return true

func tick(_dt):
	if d.is_empty() or d.last>=g.s.day:return
	var day=g.s.day
	# Normal rests advance one dawn at a time. Bound catch-up for imported
	# saves with a manually advanced calendar. Mail always beats the next event.
	if day-d.last>730:d.next=day-730
	while d.next<=day:
		_deliver(d.next)
		_event(d.next)
		d.next+=9+_roll(d.next,29,9)
	_deliver(day)
	d.last=day
	d.sold=[0,0,0,0,0]

func caravan_id(day):
	return posmod((day-1)*5+2,12)

func caravan():
	var id=caravan_id(g.s.day)
	return {"id":id,"trader":TRADERS[id],"realm":realm(id),"region":region(id)[0],"model":"woman" if id%2==0 else "man","day":g.s.day}

func tariff(i):
	return 25 if d.live.war[i]>=0 else -20 if d.live.ally[i]>=0 else 0

func offers():
	var i=caravan().id
	var list=[]
	for off in [FOOD[i],FOOD[i^1]]:
		var id=g.inv.provisions+off
		var item=g.inv.ITEMS[id]
		list.append({"item":id,"name":item[0],"detail":g.inv.describe(id)+("   ·   Tagesproviant" if off%2==0 else ""),"price":6+off,"stock":3})
	list.append({"item":"metal","name":"Erz","detail":"Für die Schmiede","price":5 if i/2 in [1,3] else 7,"stock":4})
	list.append({"item":"pots","name":"Heiltrank","detail":"Für unterwegs   ·   R","price":Coins.POTION,"stock":3})
	var rate=tariff(i)+g.city.council.freight(g.city)
	for row in list:row.price=ceili(row.price*(100+rate)/100.)
	list.append({"item":"metal","name":"Erz abgeben","detail":"Aus deinem Gepäck","price":3,"stock":5})
	return list

func can_trade():
	return g.room=="" and g.roadfolk.near_caravan()

func can_walk():
	return g.room=="" and g.s.hour>=8. and g.s.hour<18. and g.roadfolk.TRADER in g.npcs

func trade(slot,date):
	if page!="trade" or g.menu!="realms" or slot not in range(5):return
	if date!=g.s.day or not can_trade():
		message="Sprich die Karawane vor Ort an."
		return
	var row=offers()[slot]
	var s=g.s
	if d.sold[slot]>=row.stock:
		message="Heute hat die Karawane ihren Vorrat ausgeschöpft."
		return
	var old=s.coins
	var sell=slot==4
	if sell:
		if s.metal<=0 or s.coins>Coins.LIMIT-row.price:
			message="Kein Erz im Gepäck oder Geldbeutel voll."
			return
		s.metal-=1
		s.coins+=row.price
	else:
		if row.item is int and g.inv.freeqty(row.item)==0 and g.inv.carried()>=g.inv.capacity():
			message="Im Gepäck fehlt ein freier Platz."
			return
		if not Coins.debit(s,row.price):
			message="Dir fehlt Kupfer für diesen Kauf."
			return
		if row.item is int:g.inv.deposit(row.item,1)
		else:s[row.item]+=1
	d.sold[slot]+=1
	if not g.save_game():
		d.sold[slot]-=1
		s.coins=old
		if row.item is int:g.inv.subtract(row.item,1)
		else:s[row.item]+=1 if sell else -1
		message="Der Handel konnte nicht gespeichert werden."
		return
	g.snd("loot")
	message=("Erz verkauft   ·   +" if sell else row.name+" gekauft   ·   −")+Coins.full(row.price)

func _show(tab):
	tick(0.)
	page=tab
	message=""
	if tab=="news":
		letter=0
	# Switching seals and tabs should not reserialize the world.
	if g.menu!="realms":g.show_screen("realms")
	else:g.hud.queue_redraw()

func open():
	if g.started and not g.charts.world_access():
		g.charts.browse("world")
		return
	_show("map")
func open_trade():_show("trade")
func open_news():_show("news")

func draw(h):
	ui.draw(self,h)

func act(_h,id):
	var kind=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	match kind:
		"walk":
			if can_walk():g.walk_to(g.roadfolk.TRADER)
		"news":open_news()
		"collect":collect()
		"desk":
			if g.started and not g.dungeon() and not g.academy.trial():g.walk_to("mira" if g.room=="gilde" else "gilde")
		"trade":open_trade()
		"map","":open()
		"seat":
			seat=clampi(i,0,12)
			open()
		"letter":letter=clampi(i,0,maxi(0,d.bag814.size()-1))
		"buy":trade(i,int(id.get_slice(":",3)))
		"lore":
			g.routes86.atlas_id=mini(5,seat/2) if seat<12 else 0
			g.routes86.seat=seat%2
			g.worldbook.open("atlas")
