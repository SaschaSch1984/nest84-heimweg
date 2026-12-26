extends RefCounted

# Every floor reads the same guild clock, even if it wasn't visited today.
# The stamp is the morning when the bell last rang, not a second play timer.
var g
var d={}
const CAVES={"karst":Vector2(-51,-66),"quell":Vector2(78,-65)}
const TITLES={"karst":"Windkluft","quell":"Tropfsteinhöhle","dungeon":"Sternentief"}
const LORE=[
	"Auf der Ader steht in Kohle ein Datum von morgen. Zwischen zwei Strichen steckt ein verbogener Uhrzeiger.",
	"Unter Wasser liegt eine Messingkapsel. Wenn du sie ans Ohr hältst, tickt darin die Uhr der Gilde.",
	"Zwischen zwei Steinen pocht es. Du löst eine Zahnscheibe aus dem Fels. Jemand hat neun Kerben hineingefeilt."]
const FIND=["Sternenerz","Quellglas","Uhrwerk"]
const HOME="waycamp"
const CACHE="starseam"
const GLOW=Color("82ffe1")
const INK=Color("081925")
var active=-1
var warning=-1
var flash=0.
var motes
var clouds=[]
var marker
var doors={}
var stamp=-1

func init_save():
	g.s.merge({"changing":{"seen":[],"visit":{},"taken":{},"delivery":0,"stamped":-1,"reported":-1,"found":0}})
	d=g.s.changing
	d.merge({"seen":[],"visit":{},"taken":{},"delivery":0,"stamped":-1,"reported":-1,"found":0})
	warning=-1
	rollover()

func cycle():
	return maxi(0,g.s.day-(2 if g.s.hour<6. else 1))

func until_bell():
	return (6. if g.s.hour<6. else 30.)-g.s.hour

func countdown():
	var m=maxi(1,ceili(60.*until_bell()-.000001))
	return "%02d h %02d min"%[m/60,m%60]

func below():
	return g.room in CAVES or g.dungeon()

func rollover():
	if d.stamped==cycle():return
	d.stamped=cycle()
	# Cave animals return each dawn. Dungeon bosses, seals and first chests
	# belong to the story and always retain their own completion flags.
	for i in range(g.s.defeated.size()-1,-1,-1):
		if str(g.s.defeated[i]).begins_with("cavern/"):g.s.defeated.remove_at(i)

func clear():
	active=-1
	marker=null
	motes=null
	clouds.clear()
	doors.clear()
	stamp=-1
	flash=0.

func after_build():
	if g.room!="" or g.landscape.has_meta(&"cave_mouths"):return
	g.landscape.set_meta(&"cave_mouths",true)
	for id in CAVES:
		var p=CAVES[id]
		g.landscape.obstacles.append(Rect2(p-Vector2(7.7,8.4),Vector2(15.4,6.6)))
		for side in [-1,1]:
			g.landscape.obstacles.append(Rect2(p+Vector2(1.69 if side==1 else -7.71,-2.6),Vector2(6.02,3.)))

func spawn():
	active=cycle()
	rollover()
	if g.room=="":
		for id in CAVES:
			g.new_npc(id,CAVES[id],"",TITLES[id])
			entrance(id,g.npcs[id].p)
		return
	if not below():return
	var cave=g.room in CAVES
	if not d.visit.has(g.room):
		g.worldbook.record(TITLES.get(g.room,g.atlas.title()),"Zum ersten Mal hier. Die Morgenglocke verändert den Weg.")
	d.visit[g.room]=active
	if cave:
		for i in 3:
			var p=Vector2([-14,13,0][i]*(-1 if active%2 else 1),[5,-6,-17][i])
			g.wild86.cave(g.freepoint(p),"cavern/"+g.room+"/"+str(i),posmod(active+i,3))
	var hall=g.indoor
	var old=hall.eddy==Vector2.ZERO
	var rest=best_place(hall.entry+Vector2(-5,-1) if old else hall.eddy)
	g.new_npc(HOME,rest,"","Wachplatz")
	rest_site(rest)
	if not collected():
		var prize=best_place(Vector2(-9 if hall.tier%2 else 9,-7) if old else hall.mineral)
		g.new_npc(CACHE,prize,"",FIND[kind()])
		prize_site(prize)
	dust(hall.accent)

func best_place(p):
	for j in 35:
		var n=g.freepoint((p+Vector2.RIGHT.rotated(2.4*j)*floorf(j*.51)).round())
		var good=true
		for k in g.npcs:
			if n.distance_to(g.npcs[k].p)<5.:good=false
		if good:return n
	return g.freepoint(p)

func kind():
	return 0 if g.room=="karst" else 1 if g.room=="quell" else 2

func collected():
	return d.taken.get(g.room,-999)==cycle()

func site(at):
	var hall=load("res://interiors.gd").new()
	hall._begin_room("stein")
	hall.rng.seed=417+roundi(at.x*10.)+roundi(at.y*13.)
	g.world.add_child(hall)
	g.actor_pool.append(hall)
	hall.position=g.v3(at)
	return hall

func entrance(id,at):
	# A dark cleft, a lamp and a painted sign face the track to town.
	var q=site(at)
	doors[id]=q
	q.accent=Color("8be7fa") if id=="quell" else Color("ffc471")
	var base=Color("555963")
	q._space()
	var ink=Color("10101b")
	q._b(0.,2.,-3.54,4.1,4.,1.4,ink)
	q._tube(Vector3(0,3,-3.82),Vector3(0,3,-2.84),2.,2.,ink,12)
	for i in 12:
		var phi=i*PI/11.
		var dir=Vector3(cos(phi),sin(phi),0.)
		var mid=Vector3(0.,2.52,-3.2)+dir*3.1
		q._blob(mid,Vector3(1.59,1.81,2.4),q._tone(base,.21))
		q._blob(mid+dir*1.41-Vector3.BACK*2.,Vector3(2.,2.22,3.8),q._tone(base.darkened(.21)))
	for side in [-1,1]:
		q._blob(Vector3(side*3.94,.26,-3.33),Vector3(3.44,4.,3.18),base)
		q._blob(Vector3(side*5.81,.06,-2.6),Vector3(2.91,2.36,2.11),base.lightened(.13))
		q._tube(Vector3(1.69*side,0.,-1.6),Vector3(1.57*side,3.32,-1.62),.19,.17,q.OAK,6)
		q._lamp(Vector3(1.51*side,2.39,-1.27))
		for j in range(7):
			var b=Vector3(side*q._r(2.34,4.1),-.14,q._r(-1.,.53))
			var tip=b+Vector3(.34*side,q._r(.37,1.84),.21)
			q._tube(b,tip,.23,.015,q.accent.darkened(.23),5)
			q._tube_lit(b.lerp(tip,.77),tip,.065,.016,q.accent,5)
	q._b(0,3.32,-1.61,4.14,.36,.33,q.OAK)
	q._light(Vector3(0.,2.,.42),q.accent,2.2,9.)
	q._runes(0.,0.,1.76,32)
	q._finish_room()

func rest_site(p):
	var q=site(p)
	q.accent=GLOW
	q._runes(0,0,2.66,44,1)
	q._space()
	q._light(Vector3(0.,2.1,0.),Color("ffbb7a"),2.82,10.,true)
	q._disc(Vector3(0,.01,0),1.04,1.02,Color("3e3a40"))
	for i in 12:
		var b=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)
		q._blob(b*.85,Vector3(.27,.2,.26),q._tone(Color("766768")))
		if i%2==0:
			q._tube(b*.63,b*-.16+Vector3.UP*.38,.10,.043,q.OAK,6)
			q._torch(b*.28+Vector3.UP*.11,.23)
	q._finish_room()

func prize_site(p):
	var q=site(p)
	marker=q
	q.accent=Color("ffd078")
	q._runes(0.,0.,1.69,30)
	q._space()
	for i in 11:
		var v=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/11)
		var b=v*.64
		var tip=b+v*.49+Vector3.UP*q._r(.38,1.05)
		q._tube(b,tip,.29,.02,Color("b18355"),6)
		q._tube_lit(b.lerp(tip,.66),tip,.076,.01,q.accent,5)
	q._aura(Vector3.UP*1.36,2.95,q.accent,.67)
	q._light(Vector3.UP*1.92,q.accent,2.46,7.)
	q._finish_room()

func dust(col):
	motes=MultiMeshInstance3D.new()
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	var mesh=BoxMesh.new()
	mesh.size=Vector3(.034,.079,.023)
	mesh.material=g.solid(col.lightened(.51))
	batch.mesh=mesh
	batch.instance_count=152
	var rng=RandomNumberGenerator.new()
	rng.seed=active*721+42
	for i in batch.instance_count:
		var p=Vector3(rng.randf_range(-15.,15.),rng.randf_range(0.,8.),rng.randf_range(-15.,15.))
		clouds.append(p)
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,.7),p))
	motes.multimesh=batch
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.indoor.add_child(motes)

func tick(dt):
	if g.s.is_empty():return
	if active!=cycle():
		rollover()
		if below():
			change_floor()
			return
		active=cycle()
	if g.room=="":
		for id in doors:
			doors[id].visible=g.a.distance_squared_to(g.npcs[id].p)<22500.
	if not below() or not is_instance_valid(motes):return
	flash=maxf(0.,flash-dt)
	motes.position=g.v3(g.a,0.)
	var t=int(g.age*20.)
	if t!=stamp:
		stamp=t
		for i in clouds.size():
			var b=clouds[i]
			b.y=fposmod(b.y+g.age*.21,8.)
			b.x+=sin(g.age*.4+i)*.39
			motes.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,g.age*.7+i),b))
	if warning!=active and until_bell()<=.5:
		warning=active
		g.toast("Morgenglocke in "+countdown()+"   ·   Wege prüfen")
		g.snd("tap")

func change_floor():
	var room=g.room
	var pos=g.a
	var old_face=g.yaw
	var home="waycamp" in g.npcs and g.a.distance_to(g.npcs.waycamp.p)<3.
	var old_hp={}
	if g.dungeon():
		for u in g.units:
			if u.hp>0:old_hp[u.code]=[u.hp,u.turn]
	g.transition(room,null if home else pos,"leave",old_face)
	for u in g.units:
		if old_hp.has(u.code):
			u.hp=old_hp[u.code][0]
			u.turn=old_hp[u.code][1]
	# Always grant time to read the new chamber. The current waypoint and
	# all routes are discarded, and the map is recomputed from its walls.
	g.battle.shield=maxf(6.,g.battle.shield)
	g.snd("loot")
	g.pulse(g.a,GLOW,4.2,1.2)
	flash=1.5
	if d.reported!=active:
		d.reported=active
		g.worldbook.record("Die Morgenglocke",g.atlas.title()+" hat sich gewandelt. Treppen und Wachplatz wurden neu vermessen.")
	g.toast("Die Tiefe wandelt sich   ·   Karte neu gezeichnet")
	g.save_game()

func close_to(id):
	return id in g.npcs and g.a.distance_to(g.npcs[id].p)<=3.2

func say(title,body,options=[]):
	g.story.dialog(title,body,options,"Tiefenwacht    /    "+g.atlas.title()+"    /    "+countdown()+" bis zum Wechsel")

func interact(k):
	if k in CAVES and g.room=="":
		var text="Hier wächst Sternenerz. Daneben fressen die Schleime Eisen aus dem Fels. Nach fünf reinen Eisenmahlzeiten tragen sie einen Panzer." if k=="karst" else "Aus dem Fels tropft Wasser in eine Schale aus Glas. Gezeitenquallen schweben zwischen den Leuchtpilzen."
		say(TITLES[k],text+" Die Wege ändern sich jeden Morgen um sechs. Ein Feuer markiert den Wachplatz.",[["Eintreten","change:in:"+k],["Gildenuhr","change:book"],["Gehen","close"]])
		return true
	if not below():return false
	if k==HOME:
		watch()
		return true
	if k==CACHE:
		if collected():say("Leere Ader","Morgen liegt der Fund an einem neuen Ort.")
		elif g.atlas.enemies_left()>0:
			say("Schritte hinter dir","Sichere die Halle vor der Bergung. Noch %d Gegner."%g.atlas.enemies_left(),[["Zurück","close"],["Karte","change:map"]])
		else:
			var msg=LORE[kind()]+" Die Gilde sucht Material für Aurecanto."
			say(FIND[kind()],msg,[[loot_label(),"change:keep"],["Der Stadt stiften","change:send"],["Später","close"]])
		return true
	return false

func loot_label():
	return ["4 Erz","2 Heiltränke","1 Erz, 1 Heiltrank"][kind()]+("  +  8 Cu" if d.seen.size()>=3 else "")

func collect(send):
	if not below() or not close_to(CACHE) or collected() or g.atlas.enemies_left()>0:return
	var nr=kind()
	var reward=loot_label()
	var new_find=not nr in d.seen
	if not new_find and d.seen.size()>=3 and not send:g.s.coins+=8
	if new_find:d.seen.append(nr)
	d.taken[g.room]=active
	d.found+=1
	if send:
		g.city.gift(2,FIND[nr]+" aus "+g.atlas.title())
		d.delivery+=1
		g.atlas.rep("mira",2)
		g.gain(18,4)
	else:
		g.s.metal+=[4,0,1][nr]
		g.s.pots+=[0,2,1][nr]
		g.gain(9,0)
	var n=g.npcs[CACHE]
	g.npcs.erase(CACHE)
	g.actor_pool.erase(n.ob)
	n.ob.visible=false
	n.ob.queue_free()
	g.near=""
	if is_instance_valid(marker):marker.visible=false
	g.track="leave" if not g.dungeon() else "stairs"
	g.snd("loot")
	var message="Die Gilde nimmt deine Spende an. Aurecanto erhält Material, du erhältst 4 Kupfer, 18 EP und +2 Ruf bei Mira." if send else "Du erhältst "+reward+" und 9 EP."
	if new_find and d.seen.size()==3:
		message+=" Nun läuft deine Uhr wieder! Künftig bringt jeder eigene Fund zusätzlich 8 Kupfer."
		g.worldbook.record("Das neunte Ticken","Zeiger, Kapsel und Zahnscheibe passen zusammen. Bei der Bergung eigener Funde erhältst du jetzt 8 Kupfer extra.")
	elif new_find:
		message+=" Ein Stück der Uhr ist gesichert. %d von 3 gefunden."%d.seen.size()
		g.worldbook.record(FIND[nr],LORE[nr])
	say("Geborgen",message,[["Zum Wachplatz","change:go:"+HOME],["Zur Treppe","change:go:leave"],["Weiter","close"]])
	g.save_game()

func watch():
	if not below() or not close_to(HOME):return
	if g.battle._nearest(g.a,9.)!=null:
		say("Noch zu unruhig","Vertreibe die Gegner im Umkreis von neun Metern, bevor du hier Wache hältst.")
		return
	say("Am Feuer","Die Gildenuhr zeigt noch "+countdown()+" bis zur Morgenglocke. Du packst vor dem Wechsel zusammen und wartest wach. Die Zeit draußen vergeht mit. Siegel und Truhen bleiben erhalten.",[["Bis 06 Uhr wachen","change:wait"],["Zur Karte","change:map"],["Weiter","close"]])

func act(id):
	if id=="book":
		g.worldbook.open("change")
		return
	var k=id.get_slice(":",1)
	match id.get_slice(":",0):
		"in":
			if g.room=="" and k in CAVES and close_to(k):
				g.enter(k)
				g.track=CACHE if not collected() else HOME
				g.save_game()
		"go":
			if k in g.npcs and (k in TITLES or k in [HOME,CACHE,"leave","stairs"]):
				if close_to(k):
					g.show_screen("")
					g.near=k
					g.interact()
				else:g.walk_to(k)
		"wait":
			if not below() or not close_to(HOME) or g.battle._nearest(g.a,9.)!=null:return
			g.show_screen("")
			g.clockwork.advance(until_bell()+.00001)
			rollover()
			change_floor()
		"keep","send":collect(id=="send")
		"map":g.hud.action("map")
		"out":g.walk_to("leave")

func hud(h):
	if not below():return
	var compact=g.s.compact and not h.touch
	var top=70 if compact else 140
	var width=260
	var x=h.cx-width*.5
	var urgent=until_bell()<=.5
	h.box(x,top,width,31,Color("071726eb"),h.red if urgent else h.edge,9)
	h.text(h.cx,top+6,"Wechsel in   "+countdown(),15,h.red if urgent else GLOW,h.bold,true,width-15)
	h.keyrect(x,top,width,31,"change:book")
	if flash>0.:
		var k=flash/1.5
		h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(.46,.93,1.,.31*k*k))
		h.draw_arc(Vector2(h.cx,h.cy),maxf(2.,(1.-k)*h.W),0,TAU,82,Color(.76,1.,.91,.54*k),5.,true)

func _dial(h,c,r):
	h.draw_circle(c,r+5,Color("523b28"))
	h.draw_circle(c,r+3,h.gold)
	h.draw_circle(c,r,INK)
	h.draw_arc(c,r-16,0,TAU,90,h.edge,1.6,true)
	var turn=g.s.hour/24.*TAU
	var start=turn-.5*PI
	h.draw_arc(c,r-8,start,start+TAU*until_bell()/24.,120,GLOW,4.,true)
	for i in 48:
		var n=Vector2.UP.rotated(i*TAU/48.)
		h.draw_line(c+n*(r-20),c+n*(r-26 if i%2 else r-30),h.gold if not i%2 else h.muted,1.4,true)
	for j in 4:
		var at=c+Vector2.UP.rotated(j*PI*.5)*(r-43)
		h.text(at.x,at.y-9,["00","06","12","18"][j],14,h.gold if j==1 else h.sub,h.bold,true)
	var v=Vector2.UP.rotated(turn)
	h.draw_line(c-v*12,c+v*(r-31),h.white,3.,true)
	h.draw_circle(c,6,h.gold)
	h.gem(c.x+r-7,c.y,8,h.gold)
	h.draw_circle(c,2,INK)

func draw(h,x=0,y=0):
	var deep=below()
	h.box(x,y,320,530,INK,h.edge,15)
	h.text(x+160,y+17,"Die Gildenuhr",26,h.white,h.serif,true)
	_dial(h,Vector2(x+160,y+151),92.)
	h.text(x+160,y+268,"MORGENGLOCKE    /    06 UHR",15,h.gold,h.bold,true,291)
	h.text(x+160,y+296,"Noch   "+countdown(),22,GLOW,h.bold,true,291)
	h.line(x+19,y+342,282)
	h.text(x+21,y+363,"Das neunte Ticken",22,h.white,h.serif)
	for j in 3:
		var owns=j in d.seen
		h.gem(x+32,y+410+j*28,7,h.gold if owns else h.muted)
		h.text(x+50,y+399+j*28,["Zeiger der Windkluft","Kapsel der Quelle","Zahnscheibe der Tiefe"][j],16,h.gold if owns else h.sub,h.bold,false,245)
	h.text(x+21,y+490,"8 Kupfer pro eigenem Fund" if d.seen.size()==3 else "Finde alle drei Uhrenteile.",15,h.green if d.seen.size()==3 else h.cyan,h.bold)
	var xx=x+336
	h.text(xx,y+2,g.atlas.title() if deep else "Wege unter Aurecanto",29,h.white,h.serif,false,618)
	h.para(xx,y+47,"Die Wege ändern sich täglich um sechs. Wache am Feuer, um den Wechsel zu erleben. Siegel und erste Schätze bleiben erhalten.",619,17,h.sub,24)
	if not deep:
		var rows=[
			["karst","Windkluft","Sternenerz  ·  Leichte Gegner",Color("eeaf6b")],
			["quell","Tropfsteinhöhle","Quellglas  ·  Quallen und Knochenwachen",GLOW],
			["dungeon","Sternentief","Uhrwerk  ·  Zehn Etagen",Color("bbacff")]]
		for i in 3:
			var row=rows[i]
			var yy=y+129+i*110
			h.box(xx,yy,633,101,h.panel,Color("3a5261"),11)
			var last=d.visit.get(row[0] if i<2 else "d1",-1)
			h.gem(xx+27,yy+40,13,row[3])
			h.text(xx+53,yy+12,row[1],23,h.white,h.serif)
			h.text(xx+53,yy+46,row[2],16,row[3],h.bold,false,369)
			h.text(xx+53,yy+71,"Heute erkundet" if last==cycle() else "Unbekannt" if last<0 else "Wege haben sich verändert",14,h.sub,h.body)
			h.btn(xx+437,yy+26,179,49,"Zum Eingang","change:go:"+row[0] if g.room=="" else "",1 if i==0 and g.room=="" else 0,17)
		h.para(xx+1,y+470,"Draußen kannst du die Wegführung starten." if g.room!="" else "Berge den Fund selbst oder stifte ihn der Stadt. Neue Funde erscheinen nach der Morgenglocke.",628,16,h.sub,23)
	else:
		h.box(xx,y+128,633,178,h.panel,h.edge,11)
		h.text(xx+22,y+145,"Fund geborgen" if collected() else FIND[kind()],23,h.gold,h.serif)
		var left=g.atlas.enemies_left()
		var body="Der nächste Fund wartet nach dem Wechsel auf dich." if collected() else "Sichere erst die Halle. Noch %d Gegner."%left if left else "Die Halle ist sicher. Geh zum Fund und drücke E."
		h.para(xx+22,y+182,body,591,17,h.white,23)
		h.btn(xx+20,y+239,279,48,"Zum Fund","change:go:"+CACHE if not collected() else "",1 if not collected() else 0,17)
		h.btn(xx+312,y+239,300,48,"Aktuelle Karte","change:map",3,17)
		h.box(xx,y+317,633,144,h.panel,Color("314955"),10)
		h.text(xx+20,y+331,"Wachplatz",21,h.white,h.serif)
		h.text(xx+20,y+364,"Am Feuer kannst du den nächsten Wechsel abwarten.",17,h.sub)
		h.btn(xx+20,y+397,279,45,"Zum Feuer","change:go:"+HOME,0,17)
		h.btn(xx+312,y+397,300,45,"Zur Eingangstreppe","change:go:leave",0,17)
		h.text(xx,y+483,"Funde   %d     ·     Lieferungen an die Stadt   %d"%( [d.found,d.delivery] ),16,h.cyan,h.bold)
