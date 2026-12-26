extends RefCounted
## Kostenlose Testfütterung. Die Gilde trifft ein Tier am tatsächlichen Aufenthaltsort.
const Book=preload("res://bestiary/catalog.gd")
const Eco=preload("res://ecology/diet.gd")
var target:=0
var note:=""

func near(g):
	var list=[]
	for u in g.units:
		if u.has("meals") and u.hp>0 and u.p.distance_to(g.a)<=32.:list.append(u)
	list.sort_custom(func(a,b):return a.p.distance_squared_to(g.a)<b.p.distance_squared_to(g.a))
	return list

func open(h):
	target=0
	note=""
	h.g.show_screen("feeding")

func act(h,id):
	var list=near(h.g)
	if list.is_empty():return
	var mode=id.get_slice(":",1)
	var u=list[target%list.size()]
	if mode=="next" or mode=="prev":
		target=posmod(target+(1 if mode=="next" else -1),list.size())
		note=""
	elif mode=="book":
		h.fauna.zone=0
		h.fauna.section=0
		h.fauna.selected=u.form
		h.fauna.open(h)
	else:
		var portion=id.get_slice(":",2)
		if portion!="" and not portion in Eco.profiles(u.id):return
		var previous=u.species[0]
		for j in (5 if mode=="five" else 1):h.g.wild86.feed(u,portion)
		note=previous+"   →   "+u.species[0] if previous!=u.species[0] else "Form bleibt erhalten."
		if portion!="" and u.biome not in Eco.regions(portion):
			note="Für "+Eco.title(u.id,portion)+" fehlt der passende Lebensraum."
		h.g.save_game()
	h.queue_redraw()

func draw(h):
	var p=h.pane("Feldfütterung","Testmodus   ·   Kostenlose Portionen   ·   Der Geburtsort bleibt fest   ·   Umschalt + F12")
	var x=p.x
	var y=p.y
	var list=near(h.g)
	if list.is_empty():
		h.text(x+530,y+85,"Keine fütterbare Kreatur im Umkreis von 32 m",29,h.white,h.serif,true)
		h.text(x+530,y+150,"Verlasse die Stadt und locke mit F12 eine Art an. Alternativ findest du in der Windkluft zwei Schleime.",19,h.sub,h.body,true,1010)
		h.text(x+530,y+190,"Im Kampf pausiert das Spiel, während du fütterst. Angriffe werden beim Formwechsel abgebrochen.",18,h.sub,h.body,true,1000)
		h.btn(x+340,y+290,380,54,"Bestiarium öffnen","fauna",1,19)
		return
	var u=list[target%list.size()]
	var local=Eco.local(u.id,u.biome)
	h.btn(x,y,45,43,"‹","feed:prev",3,24)
	h.btn(x+400,y,45,43,"›","feed:next",3,24)
	h.text(x+222,y+2,u.species[0],26,h.white,h.serif,true,342)
	h.text(x+462,y+7,"%d / %d    ·    %.1f m    ·    %s    ·    %s"%[1+target%list.size(),list.size(),u.p.distance_to(h.g.a),Eco.REGION.get(u.biome,u.biome),Book.row(u.id)[0]],19,h.cyan,h.bold,false,591)
	var stats=Book.stats(u.form)
	h.text(x,y+53,"%d / %d LP    ·    %d Schaden    ·    %.2f m/s    ·    %s"%[u.hp,u.maxhp,stats[4],stats[1],u.species[5]],18,h.gold,h.bold,false,600)
	h.btn(x+798,y+46,261,40,"Aktuelle Form in 3D","feed:book",3,16)
	h.text(x,y+92,"DIE LETZTEN FÜNF MAHLZEITEN     /     ÄLTESTE LINKS",13,h.muted,h.bold)
	for j in 5:
		var q=u.meals[j]
		h.box(x+j*213,y+115,207,40,h.panel,h.edge,7)
		h.text(x+j*213+103,y+124,Eco.food(u.id,q),16,h.white if q!="" else h.muted,h.bold,true,191)
	h.text(x,y+168,"Hier wirksam   ·   Wähle eine Portion oder eine volle Futterfolge. Die Zahl links zeigt den Fortschritt.",17,h.sub,h.body,false,1058)
	var order=local.duplicate()
	for q in Eco.profiles(u.id):
		if not q in local:order.append(q)
	for j in order.size():
		var q=order[j]
		var xp=x+j%3*356
		var yp=y+201+floori(j/3.)*52
		var label=("%d/%d  "%[u.meals.count(q),Eco.required(q)] if q in local else "Fremd  ·  ")+Eco.food(u.id,q)
		h.btn(xp,yp,282,45,label,"feed:one:"+q,1 if q in local else 0,17)
		h.btn(xp+286,yp,61,45,"×5","feed:five:"+q,3,17)
	h.text(x,y+415,note if note!="" else "Gold markierte Kost passt zum Ort. Fremde Kost verdrängt frühere Mahlzeiten.",17,h.green if note!="" else h.sub,h.bold,false,1057)
	h.btn(x,y+451,261,43,"Mischkost   ×5","feed:five:",0,17)
	h.text(x+277,y+460,"Eisen braucht 5 von 5, sonst reichen 3 von 5.",17,h.sub,h.body,false,524)
	h.btn(x+812,y+451,247,43,"Zurück ins Spiel","back",1,17)
