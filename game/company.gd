extends RefCounted
const Coins=preload("res://coins810.gd")
var g
var page=0
var riding=false
var horse
var followers=[]
var message=""
var place=0
var selected=0
var recruit=0
var active_name=false
var clan=""
var cooldown=0.
const TABS=["Gruppe","Wohnen","Markt","Reisen","Legion"]
const PEOPLE=["Mika","Fen","Tilda"]
const JOBS=["Schwertwache","Feldheiler","Waldläuferin"]
const FURN=["Leer","Tisch","Bücherregal","Truhe","Waffenständer","Blumentopf","Sitzbank"]
func init_save():
	clan=""
	g.s.merge({"ways":["start"],"mount":false,"friends":[],"team":[],"mate_gear":[0,0,0],"mate_xp":[0,0,0],"clan":"","banner":0,"fund":0,"estate":false,"crop":0,"harvest":0,"animals":false,"eggs":0,"furniture":{"hof":{},"pocket":{}},"furn_stock":[0,1,1,1,1,1,1],"saddlebag":false,"blink":true,"house":false,"farm_day":0,"carriage":false,"dragon_follow":true,"route_gifts":[],"shares":0,"manapass":false})
	page=0
	message=""
	recruit=0
	place=0
	active_name=false
	selected=0
func clear_scene():
	riding=false
	horse=null
	followers=[]
	cooldown=0.
func buddy_access():return g.s.team.size()>0 or g.s.hatchling and g.s.dragon_follow
func spawn():
	followers=[]
	if g.room!="" and not g.dungeon():return
	for id in g.s.team:ally(id)
	if g.s.hatchling and g.s.dragon_follow:ally(3)
func ally(id):
	var p=g.freepoint(g.a+Vector2(-1.-followers.size(),1.7))
	var ob=g.make_actor(["ally0","ally1","ally2","hatchling"][id],p)
	if id<3 and ob.has_method("life_style"):ob.life_style(id+2)
	followers.append({"ob":ob,"p":p,"id":id,"cd":1.})
func refresh():
	for f in followers:
		if is_instance_valid(f.ob):
			g.actor_pool.erase(f.ob)
			f.ob.visible=false
			f.ob.queue_free()
	spawn()
func tick(dt):
	var s=g.s
	if riding and is_instance_valid(horse):
		horse.position=g.v3(g.a)
		horse.rotation.y=g.hero.rotation.y
		horse.pose(dt,g.running,0.)
		horse.visible=g.hero.visible
		g.hero.position+=Vector3.UP*.53
	cooldown=maxf(0.,cooldown-dt)
	if s.hatchling and s.dragon_follow and (g.room=="" or g.dungeon()) and followers.size()==s.team.size():ally(3)
	var j=0
	for f in followers:
		j+=1
		var i=f.id
		var enemy=g.battle._nearest(g.a,11.) if g.battle.calm<4. or g.battle.swing>0. else null
		var target=g.a+Vector2(-1.6*j,1.4+j*.45).rotated(-g.hero.rotation.y)
		if enemy!=null and i==0:target=enemy.p
		var diff=target-f.p
		var moving=diff.length()>1.1
		f.cd-=dt
		if moving:f.p=f.p.move_toward(target,dt*(16. if riding else 7.7))
		if f.p.distance_to(g.a)>15.:f.p=g.a+Vector2(-1.,1.)
		if enemy!=null:
			diff=enemy.p-f.p
			if f.cd<=0 and (i!=0 or diff.length()<3.):
				var lv=1+int(s.mate_xp[i]/6.) if i<3 else 2
				var damage=6+mini(15,lv)+g.s.lv+(s.mate_gear[i]*4 if i<3 else 0)
				if i==1 and s.hp<g.maxhp():
					g.battle._heal(damage)
					g.pulse(g.a,g.GREEN,1.5)
				else:
					g.beam(f.p,enemy.p,[g.GOLD,g.GREEN,g.ICE,g.RED][i])
					g.battle._damage(enemy,damage,g.ICE)
				f.cd=3. if i==1 else 1.65
		f.ob.rotation.y=lerp_angle(f.ob.rotation.y,g.angle(diff),1.-exp(-10*dt))
		f.ob.position=g.v3(f.p,.56+.18*sin(g.age*3) if i==3 else 0.)
		f.ob.pose(dt,moving,1. if f.cd>1.46 and f.cd<1.65 else 0.)
func mount():
	if g.room!="":
		g.toast("Reiten ist nur unter freiem Himmel möglich.")
		return
	if not g.s.mount:
		open(3)
		return
	riding=not riding
	g.hero.saddle(riding)
	if riding:
		if not is_instance_valid(horse):horse=g.make_actor("horse",g.a)
		horse.visible=true
		horse.rotation.y=g.hero.rotation.y
		horse.position=g.v3(g.a)
	else:horse.visible=false
	g.toast("Aufgesessen   ·   V zum Absteigen" if riding else "Abgestiegen")
func dawn():
	var s=g.s
	if s.crop>0 and s.crop<3:
		s.crop+=1
		if g.room=="hof":g.call_deferred("update_crop",s.day)
	if s.animals:s.eggs=mini(50,s.eggs+2)
	if s.clan!="":s.fund+=2*s.friends.size()
func travel(k):
	g.routes86.open(k)
func interact(k):
	var s=g.s
	if k in g.landscape.SITES:
		if k not in s.ways:
			s.ways.append(k)
			s.metal+=4
			g.inv.train(18)
			g.gain(95,65,1)
			g.snd("level")
			g.story.dialog(g.title_for(k),"Auf der Karte leuchtet ein neuer Wegstein. Du erhältst 4 Erz, 65 Kupfer und einen Lernpunkt. Ab jetzt erreichst du diesen Ort über die Reiseübersicht.",[["Reiseziele","p:tab:3"],["Umsehen","close"]],"Entdeckung   /   Weite Lande")
		else:open(3)
		return true
	match k:
		"stockpile":g.closet.open(3,"box" if g.room=="pocket" else "chest_items")
		"garden","stable":open(1)
		"work":g.closet.open(4)
		"decor":open(5)
		"relic":
			g.story.dialog("Was du bewahrt hast","Goldene Lettern erzählen von deiner Reise. %d erlebte Jahre, %d Expeditionen und %d gebrochene Siegel."%[g.clockwork.experienced(),s.journeys.size(),s.events.filter(func(v):return v.begins_with("d") and v.substr(1).is_valid_int()).size()],[["Lebenswege","lives"],["Zurück","close"]],"Taschendimension")
		_:return false
	return true
func open(i=0):
	page=i
	message=""
	active_name=false
	g.show_screen("company")
func spend(coins,metal=0):
	if g.s.coins<coins or g.s.metal<metal:
		message="Du brauchst %s und %d Erz."%[Coins.full(coins),metal] if metal else "Dir fehlen %s."%Coins.full(coins-g.s.coins)
		return false
	g.s.coins-=coins
	g.s.metal-=metal
	g.snd("loot")
	return true
func type_key(e):
	if e.keycode==KEY_ESCAPE:active_name=false
	elif e.keycode==KEY_ENTER or e.keycode==KEY_KP_ENTER:act("p:found")
	elif e.keycode==KEY_BACKSPACE:clan=clan.left(maxi(0,clan.length()-1))
	elif e.unicode>=32 and e.unicode!=127 and clan.length()<22:clan+=String.chr(e.unicode)
func reload_room():
	var last=message
	g.transition(g.room,g.a,"decor",g.yaw)
	open(page)
	message=last
func rates():
	var d=g.s.day
	# Council road closures and fairs affect retail. Keep the ore bid below even
	# the lowest allied caravan rate (ceil(5 * 0.70) = 4) and the local ask.
	var freight=g.city.council.freight(g.city)
	return [ceili((7+(d*3)%5)*(100+freight)/100.),2+d%2,7+(d*2)%5,3+(d*3)%4,3+(d*5)%4,Coins.POTION]
func tradable():
	var items=[]
	for i in g.s.bag_items:
		if i>=g.inv.ringstart and g.inv.freeqty(i)>0:
			if i<g.inv.arsenal.start or g.smith.can_sell(i):items.append(i)
	return items
func act(id):
	var s=g.s
	var verb=id.get_slice(":",1)
	var arg=id.get_slice(":",2)
	var n=int(arg)
	message=""
	var work=g.inv.work
	if verb in ["exchange","sell","hire","car","mana"] or verb=="horse" and not s.mount:
		if not work.allowed(6):
			message=work.hint(6)
			return
	if verb=="train" and not work.allowed(0):
		message=work.hint(0)
		return
	if verb in ["plant","hens","cook"] and (g.room!="hof" or not s.estate):
		message="Besuche dein Landgut."
		return
	if verb=="estate" and g.room!="haus" and not g.atlas.at_house():
		message="Der Kaufvertrag liegt im Stadthaus."
		return
	if verb!="name" and verb!="found":active_name=false
	match verb:
		"tab":open(n)
		"hire":
			if n in range(3) and n not in s.friends and spend(45):
				s.friends.append(n)
				if s.team.size()<2:s.team.append(n)
				refresh()
		"party":
			if g.routes86.occupied(n):
				message="Dein Gefährte ist noch mit einem Frachtbrief unterwegs."
				return
			if n not in s.friends:return
			if n in s.team:s.team.erase(n)
			elif s.team.size()<2:s.team.append(n)
			else:message="Zwei Gefährten sind schon dabei. Schicke zuerst jemanden nach Hause."
			refresh()
		"train":
			if n in range(3) and n in s.friends and s.mate_gear[n]<5 and spend(18+s.mate_gear[n]*8,2):s.mate_gear[n]+=1
		"dragon":
			s.dragon_follow=not s.dragon_follow
			refresh()
		"vault":g.closet.open(3,"vault")
		"estate":
			if not s.house:message="Kaufe zuerst das Stadthaus am Marktplatz."
			elif not s.estate and spend(Coins.ESTATE):
				s.estate=true
				message="Dein Landgut gehört dir. Besuche den Hof zum Einrichten."
		"hof","pocket":
			if verb=="hof" and not (s.house and s.estate) or verb=="pocket" and s.box_lv<90:return
			if g.room==verb:
				g.show_screen("")
				return
			if g.dungeon() or g.battle._nearest(g.a,11.)!=null:
				message="Suche zuerst einen sicheren Ort außerhalb des Dungeons."
				if g.menu=="pack":g.closet.note=message
				elif g.menu!="company":g.toast(message)
				return
			g.enter(verb)
		"plant":
			if not s.estate:return
			if s.crop==3:
				s.harvest+=6
				s.crop=0
				message="Sechs Bündel Korn geerntet."
			elif s.crop==0 and spend(4):s.crop=1
			if g.room=="hof":reload_room()
		"hens":
			if s.estate and not s.animals and spend(36):
				s.animals=true
				if g.room=="hof":reload_room()
		"cook":
			if not s.animals or s.harvest<1 or s.eggs<1:message="Ein Bündel Korn und ein Ei für ein Honigbrot."
			else:
				s.harvest-=1
				s.eggs-=1
				g.inv.award(g.inv.provisions+2)
				g.inv.trade_point(5)
				message=g.inv.notice
		"exchange":
			if n not in range(6):return
			var cost=rates()[n]
			match n:
				0:
					if spend(cost):s.metal+=1
				1,2,3:
					var item=["","metal","harvest","eggs"][n]
					if s[item]>0 and s.coins<=Coins.LIMIT-cost:
						s[item]-=1
						s.coins+=cost
					else:message="Kein Vorrat oder Geldbörse voll."
				4:
					if spend(cost):g.inv.award(g.inv.provisions+(s.day-1)%2,1)
				5:
					if spend(cost):s.pots+=1
		"next":selected+=n
		"sell":
			if n>=g.inv.arsenal.start:
				if n not in tradable() or not g.smith.sell(n):message="Dieses Stück kann nicht verkauft werden."
				else:message="Verkauft   ·   "+g.inv.label(n)
				return
			if n in tradable() and s.coins<=Coins.LIMIT-int(g.inv.price(n)*.5) and g.inv.subtract(n,1):s.coins+=int(g.inv.price(n)*.5)
		"horse":
			if not s.mount and spend(60):s.mount=true
			if s.mount:
				g.show_screen("")
				g.company.mount()
		"car":
			if s.get("domain",{}).get("cart",false):message="Hole zuerst deine Kutsche aus der Sternenremise."
			elif not s.carriage and spend(95):s.carriage=true
		"mana":
			if s.rose!=1:message="Die Fahrer der Schwarzen Rosen nehmen nur Freunde des Hauses mit."
			elif not s.manapass and spend(160):s.manapass=true
		"go":travel(arg)
		"name":active_name=true
		"found":
			if clan.strip_edges().length()<2:message="Gib deiner Legion einen Namen mit mindestens zwei Zeichen."
			elif s.clan=="" and spend(80):
				s.clan=clan.strip_edges()
				active_name=false
		"color":s.banner=n
		"collect":
			s.coins+=s.fund
			s.fund=0
		"place":place=n
		"furn":
			if not g.room in ["hof","pocket"]:return
			var layout=s.furniture[g.room]
			var prev=layout.get(place,0)
			if prev==n:return
			if n>0 and s.furn_stock[n]==0 and not spend(12):return
			if n>0:s.furn_stock[n]=maxi(0,s.furn_stock[n]-1)
			if prev>0:s.furn_stock[prev]+=1
			layout[place]=n
			reload_room()
	g.save_game()
func draw():
	var s=g.s
	var h=g.hud
	var a=g.inv
	var p=h.pane("Reich und Reise","Tag %d     /     %s     /     %d Erz     /     %d %s"%[s.day,Coins.full(s.coins),s.metal,s.ways.size(),"Wegstein" if s.ways.size()==1 else "Wegsteine"])
	var x=p.x
	var y=p.y
	var decor=g.room in ["hof","pocket"]
	var tabs=(TABS+["Einrichten"] if decor else TABS)+["Sternenhort"]
	var stride=1060./tabs.size()
	for i in tabs.size():h.btn(x+i*stride,y,stride-7,43,tabs[i],"domain" if tabs[i]=="Sternenhort" else "p:tab:"+str(i),3 if tabs[i]=="Sternenhort" else 1 if page==i else 0,17)
	y+=64
	match page:
		0:
			h.text(x,y,"Wen nimmst du mit?    ·    %d / 2"%s.team.size(),23,h.gold,h.serif)
			h.btn(x+790,y-7,264,39,"Gefährtentasche","p:vault",0,17)
			for i in 3:
				var sy=y+47+i*84
				h.box(x,sy,1055,76,h.panel,h.edge)
				var hired=i in s.friends
				var with_you=i in s.team
				var level=s.mate_gear[i]
				h.text(x+20,sy+10,PEOPLE[i]+"    ·    "+JOBS[i],19,h.green if with_you else h.white,h.bold)
				h.text(x+20,sy+41,["Bindet Feinde im Nahkampf","Heilt dich im Gefecht","Schießt aus der Entfernung"][i],16,h.sub)
				h.text(x+340,sy+12,"Stufe %d   ·   Ausrüstung %d / 5"%[1+s.mate_xp[i]/6,level],16,h.cyan,h.bold)
				h.text(x+340,sy+41,"%d / 6 Siege bis zum Aufstieg"%(s.mate_xp[i]%6),15,h.sub)
				if hired and level<5 and not a.work.allowed(0):a.work.button(h,x+615,sy+14,225,47,0)
				elif hired and level<5:h.btn(x+615,sy+14,225,47,"Rüsten · %d K + 2 Erz"%(18+8*level),"p:train:"+str(i),0,16)
				if not hired and not a.work.allowed(6):a.work.button(h,x+850,sy+14,188,47,6)
				else:h.btn(x+850,sy+14,188,47,("Heimschicken" if with_you else "Mitnehmen") if hired else "Anheuern · 45 K",("p:party:" if hired else "p:hire:")+str(i),3 if with_you else 1,16)
			h.text(x,y+311,"Theo bleibt immer bei dir. Er braucht keinen Gruppenplatz." if s.theo_found else "Jedes aktive Gruppenmitglied sammelt Kampferfahrung.",18,h.gold,h.bold)
			if s.hatchling:h.btn(x+680,y+305,374,47,"Drachen heimschicken" if s.dragon_follow else "Drachen mitnehmen","p:dragon",0,16)
			h.text(x,y+354,"Deine Begleiter kämpfen draußen und im Dungeon an deiner Seite.",17,h.sub)
		1:
			h.text(x,y,"Das eigene Landgut" if s.estate else "Ein Stück Heimat",26,h.gold,h.serif)
			if not s.house:
				var terms="Nach einer Abgabe bei Mira kannst du das Stadthaus für 7 Silber pro Woche oder 30 Silber für 30 Tage mieten. Kaution 7 Silber. Kaufpreis %s."%Coins.full(g.atlas.HOUSE_PRICE)
				if g.atlas.lease.renting():terms="Du mietest das Stadthaus noch %d Tage. Deine Kaution von 7 Silber liegt beim Vermieter. Verlängern und kaufen kannst du an der Haustür."%(s.lease816.home_end-s.day)
				h.para(x,y+47,terms,670,18,h.sub,25)
				h.btn(x+714,y+40,340,56,"Zum Stadthaus","walkdirect:haus",1,18)
				h.line(x,y+148,1055)
				h.text(x,y+170,"Schlafplatz   ·   noch %d Tage"%(s.lease816.bed_end-s.day) if g.atlas.lease.bed() else "In der Taverne",21,h.white,h.bold)
				h.para(x,y+210,"Eine Nacht kostet sechs Kupfer. Ein Schlafplatz für 30 Tage kostet 1 Silber 20 Kupfer. Das Gildendepot bleibt kostenlos. Nach dem Hauskauf kostet das Landgut weitere %s."%Coins.full(Coins.ESTATE),1015,18,h.sub,26)
				h.btn(x,y+321,335,48,"Zu Mira","walkdirect:mira",3,16)
				h.btn(x+354,y+321,335,48,"Werkaufträge","economy816:open",3,16)
				h.btn(x+708,y+321,345,48,"Zur Taverne","walkdirect:taverne",3,16)
				return
			h.para(x,y+47,"Das Stadthaus gehört dir. Auf deinem eigenen Hof kannst du Möbel aufstellen, Getreide anbauen und Hühner halten.",670,19,h.sub,27)
			if not s.estate and g.room!="haus" and not g.atlas.at_house():
				h.btn(x+714,y+40,340,56,"Zum Stadthaus","walkdirect:haus",3,17)
			else:h.btn(x+714,y+40,340,56,"Landgut besuchen" if s.estate else "Landgut kaufen   ·   %s"%Coins.short(Coins.ESTATE),"p:hof" if s.estate else "p:estate",1,18)
			h.line(x,y+148,1055)
			h.text(x,y+170,"Feld    /    "+["Brache","Saat","Ähren","Erntereif"][s.crop],21,h.white,h.bold)
			h.text(x+548,y+170,"Hühnerstall    /    %d Eier"%s.eggs,21,h.white,h.bold)
			h.text(x,y+210,"Zwei Tageswechsel bis zur Ernte. Bestand  %d"%s.harvest,17,h.sub)
			h.text(x+548,y+210,"Zwei Eier pro Tag, Platz für 50.",17,h.sub)
			if s.estate and g.room!="hof":
				h.text(x,y+257,"Auf dem Hof kannst du säen, ernten und Honigbrot backen.",17,h.gold,h.bold)
			elif s.estate:
				h.btn(x,y+252,490,48,["Säen   ·   4 K","Morgen sprießen Ähren","Morgen ernten","6 Bündel Korn ernten"][s.crop],"p:plant" if s.crop in [0,3] else "",0,17)
				if not s.animals:h.btn(x+548,y+252,505,48,"Hühner kaufen   ·   36 K","p:hens",0,17)
				else:h.btn(x+548,y+252,505,48,"1 Korn + 1 Ei   ·   Honigbrot backen","p:cook" if s.eggs>0 and s.harvest>0 else "",0,17)
			h.btn(x,y+328,490,43,"Zeit und Kalender    T","time",3,16)
			h.btn(x+548,y+328,505,43,"Zum Wochenmarkt","p:tab:2",3,16)
		2:
			var rates_now=rates()
			for i in 6:
				var dx=x+(i%2)*539
				var dy=y+(i/2)*79
				h.box(dx,dy,515,68,h.panel,h.edge)
				h.text(dx+13,dy+20,["Erz","Erz  ×%d"%s.metal,"Korn  ×%d"%s.harvest,"Eier  ×%d"%s.eggs,a.label(a.provisions+(s.day-1)%2),"Heiltrank  ×%d"%s.pots][i],18,h.white,h.bold)
				if not a.work.allowed(6):
					h.text(dx+380,dy+22,Coins.short(rates_now[i]),18,h.cyan,h.bold,true,205)
					continue
				var payable=s.coins>=rates_now[i] if i in [0,4,5] else s[["","metal","harvest","eggs"][i]]>0
				h.btn(dx+288,dy+10,215,48,("Verkaufen" if i in [1,2,3] else "Kaufen")+"   ·   %d K"%rates_now[i],"p:exchange:"+str(i) if payable else "",0,16)
			if not a.work.allowed(6):
				h.text(x,y+250,"Tagespreise   ·   Kaufe und verkaufe direkt bei Jorin am Markt.",18,h.gold,h.bold)
				a.work.button(h,x,y+294,511,51,6)
				h.btn(x+537,y+294,515,51,"Werkaufträge","economy816:open",3,17)
				return
			h.text(x,y+249,"Schmuck und Proviant",21,h.gold,h.serif)
			h.btn(x+737,y+239,317,42,"Werkaufträge","economy816:open",3,16)
			var list=tradable()
			if list.size()>0:
				selected=posmod(selected,list.size())
				var item=list[selected]
				h.btn(x,y+294,57,51,"‹","p:next:-1",0,25)
				h.text(x+82,y+306,a.label(item)+"   ×%d"%a.freeqty(item),20,h.cyan,h.bold,false,506)
				h.btn(x+603,y+294,57,51,"›","p:next:1",0,25)
				h.btn(x+690,y+294,364,51,"1 verkaufen   ·   %s"%Coins.short(int(a.price(item)*.5)),"p:sell:"+str(item),1,18)
			h.text(x,y+359,"Die Preise ändern sich mit dem Tageswechsel. Angelegte Ringe bleiben bei dir.",16,h.sub)
		3:
			if not s.mount and not a.work.allowed(6):a.work.button(h,x,y,328,52,6)
			else:h.btn(x,y,328,52,("Absteigen" if riding else "Aufsteigen    V") if s.mount else "Pferd kaufen   ·   %s"%Coins.short(Coins.HORSE),"p:horse",1,17)
			if not a.work.allowed(6):
				h.text(x+353,y+17,"Pässe und Reittiere   ·   Jorin am Markt",17,h.gold,h.bold)
				if s.mount:a.work.button(h,x+818,y,235,52,6)
			else:
				h.btn(x+342,y,325,52,"In der Sternenremise" if s.get("domain",{}).get("cart",false) else "Kutsche aktiv" if s.carriage else "Kutschenpass   ·   95 K","p:car" if not s.carriage and not s.get("domain",{}).get("cart",false) else "",0,17)
				h.btn(x+681,y,372,52,("Manawagen aktiv" if s.rose==1 else "Fahrpass gesperrt") if s.manapass else "Rosen-Fahrpass   ·   1 S 60 K","p:mana" if s.rose==1 and not s.manapass else "",0,17)
			h.para(x,y+68,"Wege kosten Zeit. Die Kutsche halbiert deine Reisezeit ungefähr. Mit dem Fahrpass der Schwarzen Rosen erreichst du jeden entdeckten Wegstein in einer Stunde.",1051,18,h.sub,26)
			for i in 9:
				var k=(["start"]+g.landscape.SITES.keys())[i]
				var known=k in s.ways
				var dest=g.START if k=="start" else g.landscape.SITES[k]
				var dur=maxi(1,ceili(g.a.distance_to(dest)/(235. if s.carriage else 112.)))
				var label="Südweg" if k=="start" else g.landscape.SITE_NAMES[k]
				h.btn(x+(i%3)*356,y+152+(i/3)*62,344,53,label+("   ·   %d h"%(1 if s.manapass and s.rose==1 else dur) if known else "   ·   ?"),"p:go:"+k,0 if known else 3,16)
			h.text(x,y+354,"Schalte Wegsteine vor Ort mit E frei.",17,h.sub)
			h.btn(x+619,y+345,433,46,"Alle Reiseziele und Frachtbriefe","routes86:to:haven",3,17)
		4:
			h.text(x,y,"Dein Banner",24,h.gold,h.serif)
			for i in a.DYE.size():
				var dx=x+i*64
				h.box(dx,y+55,52,52,a.DYE[i],h.gold if s.banner==i else h.edge,9,3)
				h.keyrect(dx,y+55,52,52,"p:color:"+str(i))
			var c=a.DYE[s.banner]
			var center=Vector2(x+839,y+166)
			var vertices=[Vector2(-106,-126),Vector2(106,-126),Vector2(106,62),Vector2(0,135),Vector2(-106,62)]
			for j in vertices.size():vertices[j]+=center
			h.draw_colored_polygon(PackedVector2Array(vertices),c)
			h.gem(center.x,center.y,48,h.gold)
			h.gem(center.x,center.y,30,c)
			h.gem(center.x,center.y,13,h.gold)
			if s.clan=="":
				h.btn(x,y+144,550,55,(clan+"▏" if active_name else ("Namen wählen" if clan=="" else clan)),"p:name",0,20)
				h.btn(x,y+219,550,51,"Legion gründen   ·   80 K","p:found",1,18)
			else:
				h.text(x,y+140,s.clan,29,h.white,h.serif)
				h.btn(x,y+215,550,51,"Kasse leeren   ·   %s"%Coins.short(s.fund),"p:collect",1,18)
			h.para(x,y+305,"Jedes angeworbene Mitglied bringt täglich zwei Kupfer in die Legionskasse. Dein Gildenrang bleibt deine Entscheidung.",639,18,h.sub,25)
		5:
			h.text(x,y,"Platz wählen",22,h.gold,h.serif)
			for i in 8:
				var item=s.furniture[g.room].get(i,0)
				h.btn(x+(i%4)*266,y+44+(i/4)*53,257,45,str(i+1)+"   "+FURN[item],"p:place:"+str(i),1 if i==place else 0,16)
			h.text(x,y+163,"Möbel für Platz %d"%[place+1],22,h.gold,h.serif)
			for i in FURN.size():
				var stock="" if i==0 else ("   ×"+str(s.furn_stock[i]) if s.furn_stock[i]>0 else "   ·   12 K")
				h.btn(x+(i%4)*266,y+208+(i/4)*53,257,45,FURN[i]+stock,"p:furn:"+str(i),0,16)
			h.text(x,y+333,"1 bis 4 stehen in der hinteren Reihe. Bisherige Möbel kommen ins Lager zurück.",17,h.sub)
	if message!="":h.text(x,y+397,message,17,h.gold,h.bold,false,1051)

