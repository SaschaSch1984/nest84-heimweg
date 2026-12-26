extends RefCounted
const Coins=preload("res://coins810.gd")
## Separate local clock. The chapter, the player's inventory and the old
## furniture are left intact when a property is folded up.
var g
var d={}
var tab=0
var index=0
var guest=0
var note=""
var waiter=0.
var previous_crop=-1
const LAND=["Sternenkammer","Apfelhain","Sichelsee","Laternenstadt","Burg Morgenrot"]
const TITLES=["Reich","Bauplätze","Versorgung","Handwerk","Bewohner","Remise"]
const SIZE=[13,22,34,44,52]
const BUDGET=[[0,0],[8,0],[30,2],[75,4],[140,8]]
const SPEED=[1,2,4,8,12]
const DESC=[
	"Auf deinem Tisch liegt ein Apfelkern. Auf seiner Schale leuchtet ein winziger Stern. Eine kleine Welt wartet darauf, dass du ihr Platz gibst.",
	"Zwischen zwei Bäumen flattert Wäsche. Noch hat niemand gefragt, ob er bleiben darf. Die erste Ernte riecht schon nach Brot.",
	"Der Sichelsee spiegelt einen Mond, der über Aurecanto nie zu sehen ist. Am Steg zieht eine Anglerin silbrige Flossen aus dem Wasser.",
	"Abends hängen die Kinder Laternen vor ihre Fenster. Wer am Markt ein Feuer sucht, findet jetzt auch Gesellschaft.",
	"Zwischen den Zinnen flattert dein Banner. Die Leute nennen die Burg Morgenrot. Von hier oben beginnt jeder Tag mit zwei Sonnen."]
# name, required tier, copper, ore, spot, resident, model, trade
const SITES=[
	["Sternenacker",1,0,0,Vector2(-15,8),"Nela","woman","Saatgut, Korn und Kräuter. In zwei Tagen erntereif."],
	["Glutschmiede",1,18,1,Vector2(15,8),"Tore","smith","Ein glühender Amboss. Repariere alle getragenen Waffen und Rüstungen oder nutze die Werkstatt."],
	["Hühnerhof",1,12,0,Vector2(-15,-5),"Jakob","boy","Vier Hennen liefern jeden Morgen zwei Eier. Einlagerung unterbricht das Legen."],
	["Gästehaus",1,20,1,Vector2(15,-5),"Vala","innkeeper","Betten für Gäste. Hier kannst du acht innere Stunden schlafen und dich erholen."],
	["Alchemielabor",2,30,2,Vector2(16,-18),"Idun","grandma","Verwandle frische Kräuter in Heiltränke. Fördert deine Alchemie."],
	["Waffenkammer",2,25,2,Vector2(-16,-18),"Wido","man","Waffen und Rüstung für deine Reise. Zugang zu deinem Gildendepot und deinen Sets."],
	["Fischersteg",2,16,0,Vector2(-20,17),"Aida","maid","Hier kannst du täglich zwei Mondforellen fangen. Räuchere sie im Gästehaus."],
	["Wanderbasar",2,28,1,Vector2(14,21),"Eron","grandpa","Korn, Eier und Fisch gegen Kupfer tauschen. Erz für den Ausbau kaufen."],
	["Kaserne",3,48,3,Vector2(-29,-4),"Enna","ally2","Die Vorhut gewinnt 15 % Schaden. Bei Tageswechsel in Aurecanto bringt der Wachtrupp 10 Seelensplitter."],
	["Sternenremise",3,40,2,Vector2(29,7),"Jarno","youth","Hier bewahrst du dein rotes Moped und eine eigene Reisekutsche auf. Die Gebäude bleiben faltbar."]]
const TALES=[
	["„Meine Großmutter pflanzte die Samen immer bei Mondlicht. Wer am Morgen heimkam, fand einen ganz neuen Garten.“","„Behalte den letzten Apfel nie für dich. Aus seinen Kernen wächst vielleicht die nächste Welt.“"],
	["„Wenn ich hier einen Hammer fallen lasse, höre ich das Echo erst morgen. Eine gerissene Klinge stört mich mehr.“","„Nela will eine eiserne Vogelscheuche. Ich habe ihr einen Drachen geschmiedet. Die Spatzen sitzen drauf.“"],
	["„Eigentlich wollte ich einen Drachen. Aber Lotte legt Eier und erschreckt den Postboten. Das reicht erst mal.“","„Hörst du das? Die Hühner gackern deinen Namen. Oder vielleicht doch nur Futter.“"],
	["„Stell deine Stiefel vor die Tür. Ein Zimmer ist immer frei für jemanden, der zurückkommt.“","„Heute habe ich ein Kissen für einen Hund genäht. Dackelgröße. Für alle Fälle.“"],
	["„Ich kann die Zeit nicht anhalten. Aber in einem einzigen Regentropfen kann der Sommer wohnen.“","„Etwas Grün, etwas Geduld und jemand, der wartet. Das war die ganze Rezeptur.“"],
	["„Ein Schild erzählt mir mehr als sein Träger. Die tiefste Kerbe kommt meistens von einem Schlag für jemand anderen.“","„Hier hängt noch ein Platz frei. Für das erste Schwert, das du nicht verkaufen konntest.“"],
	["„Was bei euch ein Tag ist, kann bei uns zwölf dauern. Manchmal schreibe ich die Briefe einfach auf Vorrat.“","„Eine Forelle trug den Ring meiner Schwester. Der See ist kleiner als gedacht.“"],
	["„So viele Türen und nur ein Markt. Wenn ich eine Karawane in eine Tasche falten könnte, wäre ich längst reich.“","„Ich habe deinen Namen über die Tür geschrieben. Gäste handeln besser, wenn sie sich willkommen fühlen.“"],
	["„Die Stillen brauchen keinen Schlaf. Aber wenn es Nacht wird, stellen sie sich ans Feuer wie wir.“","„Die ersten zehn salutieren schon von sich aus. Morgen bringe ich ihnen das Winken bei.“"],
	["„Beim ersten Tritt hustet sie, beim zweiten wacht sie auf. Beim dritten beschwert sich der halbe Ort.“","„Für den Weg zwischen den Welten habe ich einen extra Satz Kerzen besorgt.“"]]
const REQUEST=[["metal",1],["harvest",3],["harvest",2],["eggs",2],["fish",1],["herbs",4],["eggs",3],["fish",2],["metal",3],["herbs",6]]
const MAT={"metal":"Erz","harvest":"Korn","eggs":"Eier","fish":"Forellen","herbs":"Kräuter"}
func _hours():return (g.s.day-1)*24.+g.s.hour
func init_save():
	var old=g.s.get("domain",{})
	if not old is Dictionary:old={}
	d={"stage":-1,"built":[],"folded":[],"thanks":[],"speed":1,"last":_hours(),"clock":9.,"seed":-1,"herbs":0,"fish":0,"fished":-1,"eggs":0,"harvests":0,"bike":false,"cart":false,"last_help":-1}
	for k in ["stage","speed","herbs","fish","fished","eggs","harvests","last_help"]:
		if old.get(k) is int:d[k]=old[k]
	for k in ["bike","cart"]:
		if old.get(k) is bool:d[k]=old[k]
	for k in ["clock","last","seed"]:
		if (old.get(k) is float or old.get(k) is int) and is_finite(float(old[k])):d[k]=float(old[k])
	d.stage=clampi(d.stage,-1,4)
	d.clock=maxf(0.,d.clock)
	d.last=clampf(d.last,0.,_hours())
	d.speed=clampi(d.speed,1,SPEED[maxi(0,d.stage)])
	for k in ["built","folded","thanks"]:
		if old.get(k) is Array:
			for n in old[k]:
				if n is int and n in range(SITES.size()) and n not in d[k] and (k=="built" or n in d.built):d[k].append(n)
	if d.stage<1:d.built.clear()
	for k in ["herbs","fish","eggs","harvests"]:d[k]=maxi(0,d[k])
	g.s.domain=d
	tab=0
	index=0
	guest=0
	clear()
	sync()
func clear():
	waiter=0.
	previous_crop=-1
func present(i):return i in d.get("built",[]) and i not in d.get("folded",[])
func barracks():return present(8)
func in_realm():return g.room=="pocket" and d.stage>=0
func estate():return in_realm() and d.stage>0
func crop():
	if d.seed<0.:return 0
	return 3 if d.clock-d.seed>=48.-.00001 else 2 if d.clock-d.seed>=24.-.00001 else 1
func day():return floori(d.clock/24.)+1
func sync():
	if d.is_empty():return
	var passed=maxf(0.,_hours()-d.last)
	d.last=_hours()
	if d.stage<0:return
	var yesterday=day()
	d.clock+=passed*d.speed
	if present(2) and day()>yesterday:d.eggs=mini(80,d.eggs+2*(day()-yesterday))
func dawn():
	# Multi-day jumps are reconciled exactly once from absolute world hours.
	pass
func spawn():
	if not in_realm():return
	sync()
	g.new_npc("domstar",Vector2(0,-3),"","Sternenkern · Ausbau")
	if not estate():return
	# Let the camera pass through the floating marker on the route north.
	g.npcs.domstar.ob.get_child(0).visibility_range_begin=1.1
	g.elev=.17
	g.zoom=5.5
	for i in SITES.size():
		if present(i):
			var a=SITES[i]
			g.new_npc("dom"+str(i),a[4],a[6],a[5]+" · "+a[0])
			g.npcs["dom"+str(i)].ob.life_style(i+2)
	if d.stage==4:g.new_npc("domthrone",Vector2(0,-41),"","Thron von Morgenrot")
	if present(9) and d.bike and g.moped.owned():g.moped.park(Vector2(27,3))
	previous_crop=crop()
	lights()
func lights():
	if not estate():return
	var h=fposmod(d.clock,24.)
	var light=clampf(sin((h-6.)*PI/12.)*2.,0.,1.)
	g.indoor.domain_sun(light,h)
	g.skyenv.ambient_light_color=Color("c9d6ff").lerp(Color("fff1da"),light)
	g.skyenv.ambient_light_energy=.42+light*.16
	g.light.light_color=Color("96a8ff").lerp(Color("ffe4b2"),light)
	g.light.light_energy=.17+light*.31
	g.light.rotation_degrees=Vector3(-32.-light*21.,-26.+(h-10)*5,0)
	g.light.shadow_enabled=g.s.shadow and light>.16
func tick(dt):
	if d.is_empty() or d.stage<0:return
	waiter-=dt
	if waiter<=0.:
		waiter=.4
		sync()
		if estate() and previous_crop!=crop() and present(0):
			previous_crop=crop()
			if is_instance_valid(g.indoor):g.indoor.update_sprouts(previous_crop)
	if estate():lights()
func open():
	sync()
	note=""
	tab=0
	g.show_screen("domain")
func back():g.show_screen("")
func interact(k):
	if not in_realm() or not k.begins_with("dom"):return false
	sync()
	if k=="domstar":
		open()
	elif k=="domthrone":
		var text="Stell dir vor, du könntest einen Ort mitnehmen, den du Heimat nennst. Dann öffne die Hand. Unter der Krone steht in winziger Schrift der Name des ersten Menschen, der hier wohnte. "+g.s.name+"."
		g.story.dialog("Der leere Thron",text,[["Mein Reich","domain:tab:0"],["Die Bewohner","domain:tab:4"],["Bleiben","close"]],"Burg Morgenrot")
	else:
		var i=int(k.substr(3))
		if i not in range(SITES.size()) or not present(i):return false
		guest=i
		index=i
		var text=TALES[i][1 if i in d.thanks else 0]
		var choices=[[SITES[i][0],"domain:visit:"+str(i)],["Einen Wunsch erfüllen","domain:tab:4"],["Bis später","close"]]
		g.story.dialog(SITES[i][5],text,choices,SITES[i][0]+"   /   "+LAND[d.stage])
	return true
func _save():g.save_game()
func _enough(cu,ore):
	if g.s.coins<cu or g.inv.ore_total()<ore:
		note="Du brauchst %s und %d Erz."%[Coins.full(cu),ore]
		return false
	g.s.coins-=cu
	if ore>0:g.inv.use_ore(ore)
	return true
func _safe():
	if g.dungeon() or g.room=="aula" or g.battle._nearest(g.a,11.)!=null:
		note="Verlasse den Übungsraum oder suche einen sicheren Ort außerhalb des Dungeons."
		return false
	return true
func _fresh(recenter=false):
	if not in_realm():return
	var return_tab=tab
	g.transition("pocket",null if recenter else g.a,"leave",0. if recenter else g.yaw)
	tab=return_tab
	g.show_screen("domain")
func _require(i):
	if not in_realm():
		note="Betritt zuerst den Sternenhort."
		return false
	if not present(i):
		note="Dafür brauchst du den Bauplatz „"+SITES[i][0]+"“."
		return false
	return true
func _enter():
	if not _safe():return
	if g.s.box_lv<1:g.inv.study()
	if d.stage<0:
		d.stage=0
		d.last=_hours()
		g.inv.train(4)
	if g.room=="pocket":
		g.transition("pocket",null,"leave")
	else:g.enter("pocket")
	g.toast("Sternenhort   ·   P öffnet die Verwaltung")
func _gate():
	match d.stage:
		1:if d.harvests<1:return "Ernte zum ersten Mal Korn auf dem Sternenacker."
		2:if d.thanks.size()<2:return "Erfülle zwei Wünsche deiner Bewohner."
		3:if d.thanks.size()<4:return "Erfülle vier Wünsche deiner Bewohner."
	return ""
func _expand():
	if not in_realm() or d.stage>=4:return
	var r=d.stage+1
	note=_gate()
	if not note.is_empty():return
	if not _enough(BUDGET[r][0],BUDGET[r][1]):return
	d.stage=r
	d.speed=SPEED[r]
	if r==1:
		d.built.append(0)
		d.seed=d.clock
	g.inv.train(8*r)
	g.snd("level")
	_fresh(true)
	note=LAND[r]+" ist entstanden. "+("Die erste Saat ist bereits in der Erde." if r==1 else "Im Baumenü warten neue Möglichkeiten auf dich.")
func _build(i):
	if i not in range(SITES.size()) or not in_realm():return
	var b=SITES[i]
	if d.stage<b[1]:
		note="Ab "+LAND[b[1]]+" baubar."
		return
	if i not in d.built:
		if not _enough(b[2],b[3]):return
		d.built.append(i)
		g.inv.train(5)
		note=b[0]+" errichtet. "+b[5]+" ist eingezogen."
	elif i in d.folded:
		d.folded.erase(i)
		note=b[0]+" steht wieder am alten Platz."
	else:
		if i==9 and (d.cart or d.bike):
			note="Hole zuerst alle Fahrzeuge aus der Remise."
			return
		d.folded.append(i)
		note=b[0]+" eingelagert. Der Wiederaufbau kostet nichts."
	g.snd("loot")
	_fresh()
func _want(i):
	var r=REQUEST[i]
	return str(r[1])+" "+MAT[r[0]]
func _give(i):
	if i not in range(SITES.size()) or not _require(i) or i in d.thanks:return
	var k=REQUEST[i][0]
	var n=REQUEST[i][1]
	var bag=d if k in ["fish","herbs"] else g.s
	if (g.inv.ore_total() if k=="metal" else bag[k])<n:
		note="Es fehlen Vorräte. "+SITES[i][5]+" bittet um "+_want(i)+"."
		return
	if k=="metal":g.inv.use_ore(n)
	else:bag[k]-=n
	d.thanks.append(i)
	g.s.coins+=14
	g.inv.train(9)
	note=SITES[i][5]+" vertraut dir.   +14 Kupfer   ·   +9 Raum-EP"
	g.snd("level")
func _seed():
	if not _require(0):return
	if crop()==3:
		d.harvests+=1
		d.herbs+=4
		g.s.harvest+=8
		d.seed=-1
		note="Die Ernte bringt acht Korn und vier Kräuter."
		g.inv.train(3)
	elif not crop():
		d.seed=d.clock
		note="Ein neuer Sternenacker wächst heran."
	else:
		note="Noch %d Stunden im Sternenhort."%ceili(48.-(d.clock-d.seed))
	if is_instance_valid(g.indoor):
		previous_crop=crop()
		g.indoor.update_sprouts(previous_crop)
func _wait(hours,rest=false):
	if not in_realm():return
	g.clockwork.advance(float(hours)/float(d.speed))
	sync()
	if rest:
		g.s.hp=g.maxhp()
		g.s.mp=g.maxmp()
	lights()
	if estate() and present(0):
		previous_crop=crop()
		g.indoor.update_sprouts(previous_crop)
	note="Im Tal vergingen %.1f Stunden. "%(float(hours)/float(d.speed))+("Du bist ausgeruht." if rest else "Im Hort vergingen %d Stunden."%hours)
func at_counter(i):
	return in_realm() and present(i) and g.inv.work.near("dom"+str(i))
func _offer(n):
	if not at_counter(7):return
	if n not in range(5) or not _require(7):return
	var k=["harvest","eggs","fish","herbs","metal"][n]
	if n==4:
		if _enough(6,0):
			g.s.metal+=1
			note="Eron übergibt dir ein Stück Erz."
		return
	var bag=d if n in [2,3] else g.s
	if not bag[k]:
		note="Keine Ware im Vorrat."
		return
	var num=mini(4,bag[k])
	var price=num*[3,3,6,2][n]
	bag[k]-=num
	g.s.coins+=price
	note="%d %s verkauft.   +%s"%[num,MAT[k],Coins.full(price)]
func _forge(n):
	if n not in range(7) or not at_counter([1,4,3,1,5,5,8][n]):return
	match n:
		0:
			if not _require(1):return
			var fixed=0
			for i in g.s.worn.values():
				if g.s.tough.get(i,100)<100:
					if fixed==0 and not _enough(0,1):return
					g.s.tough[i]=100
					g.s.hw_abrasion.erase(i)
					fixed+=1
			if fixed:
				g.inv.trade_point(0)
				g.inv.dress()
				note=str(fixed)+" Stücke repariert."
			else:
				note="Alles in Ordnung. Das Erz bleibt bei dir."
		1:
			if not _require(4):return
			if d.herbs<2:note="Du brauchst zwei Kräuter."
			else:
				d.herbs-=2
				g.s.pots+=1
				g.inv.trade_point(5)
				note="Ein Heiltrank ist fertig."
		2:
			if not _require(3):return
			if d.fish<1:note="Fange eine Forelle am Steg."
			else:
				d.fish-=1
				g.s.hp=g.maxhp()
				g.s.mp=g.maxmp()
				note="Geräucherte Forelle. Leben und Mana sind vollständig erholt."
		3:
			if _require(1):g.closet.open(4)
		4:
			if _require(5):g.closet.open(3,"chest_items")
		5:
			if _require(5):g.closet.open(0)
		6:
			if _require(8):g.legion.roll_call()
func _park(i):
	if not _require(9):return
	if i==0:
		if not g.moped.owned():
			note="Triff zuerst den Zweitakterfreund in Aurecanto."
			return
		d.bike=not d.bike
		g.moped.stow(d.bike)
		note="Dein Moped steht in der Remise." if d.bike else "Dein Moped steht draußen bereit."
	else:
		if not d.cart and not g.s.carriage:
			note="Kaufe zuerst unter P im Bereich Reisen den Kutschenpass."
			return
		d.cart=not d.cart
		g.s.carriage=not d.cart
		note="Kutsche eingelagert. Der Pass ruht." if d.cart else "Die Kutsche ist wieder reisebereit."
	_fresh()
func _walk(i):
	if not estate() or (i!=-1 and not present(i)):return
	g.route.clear()
	g.walk_to("domthrone" if i==-1 else "dom"+str(i))
func act(id):
	sync()
	note=""
	var v=id.get_slice(":",1)
	var n=int(id.get_slice(":",2))
	match v:
		"tab":
			tab=clampi(n,0,5)
			g.show_screen("domain")
		"visit":
			tab=[2,3,2,2,3,3,2,2,3,5][n]
			g.show_screen("domain")
		"enter":_enter()
		"exit":
			if g.room=="pocket":
				g.show_screen("")
				g.leave()
		"expand":_expand()
		"pin":
			index=clampi(n,0,9)
			tab=1
		"select":index=clampi(n,0,9)
		"guest":guest=clampi(n,0,9)
		"give":_give(n)
		"build":_build(n)
		"walk":_walk(n)
		"stock":
			if in_realm():g.closet.open(3,"box")
		"furniture":
			if in_realm():g.company.open(5)
		"rate":
			if in_realm() and n in SPEED and n<=SPEED[d.stage]:d.speed=n
		"wait":
			if n in [12,24,48]:_wait(n)
		"bed":
			if _require(3):_wait(8,true)
		"crop":_seed()
		"eggs":
			if _require(2):
				note=str(d.eggs)+" Eier eingesammelt."
				g.s.eggs+=d.eggs
				d.eggs=0
		"fish":
			if _require(6):
				if d.fished==day():note="Die Fische haben für heute genug."
				else:
					d.fished=day()
					d.fish+=2
					note="Du hast zwei Mondforellen gefangen."
		"sell":_offer(n)
		"smith":_forge(n)
		"park":_park(n)
		"market":g.company.open(2)
	_save()
func draw(h):
	Reader.paint(self,h)
const Reader=preload("res://domain_ui.gd")
