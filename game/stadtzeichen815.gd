extends "res://siegel815.gd"
## Derived from live local state; never stores a quest, an NPC, or an enemy.
const PREF="user://zeichen815.txt"
const MODES=["Alle Zeichen","In der Nähe","Nur Ziel"]
const COLORS=Color("805e42")
const ROLES={
	"schmiede":CRAFT,"smith":CRAFT,"smith814":CRAFT,"anvil":CRAFT,"rack":CRAFT,
	"tailor814":CRAFT,"alchemy814":CRAFT,"runes814":MAGIC,
	"gilde":HOME,"jorin":TRADE,"travelling811":TRADE,"taverne":ALE,"haus":HOME,
	"rosen":ROSE,"wagon":ROSE,"trailer":ROSE,"brannok":ROSE,"ravna":ROSE,"asgard":ROSE,
	"north":MAGIC,"east":MAGIC,"portal":MAGIC,"dungeon":MAGIC,"rift":MAGIC,"seal":MAGIC,
	"observatory":MAGIC,"academy":MAGIC,"academy_gate":MAGIC,"domstar":MAGIC,"lina":MAGIC,
	"stairs":ROAD,"leave":ROAD,"pier":ROAD,"start":ROAD,"simquest":NAV,"poststeg":ROAD,
	"bag":FIND,"box":FIND,"tree":LEAF,"garten":LEAF,
	"pawprint":PAW,"threadbare":PAW,"lostfriend":PAW,
	"city4":CRAFT,"city3":MAGIC,"city5":TRADE,"city2":LEAF,"ostmarkt":TRADE
}
var mode=0
var resume=""
var types={}
var last=-1.
var last_room="?"
var last_track="?"
var last_photo=false
var ready=false
var mail=false
var courier=""
var fair=false
var closed=false
var guests=false
func setup():
	if FileAccess.file_exists(PREF):
		var f=FileAccess.open(PREF,FileAccess.READ)
		if f and f.get_length()<=3:mode=clampi(f.get_as_text().to_int(),0,2)
	for i in HUES.size():icon(i)
func change(g,i):
	mode=clampi(i,0,2)
	var file=FileAccess.open(PREF,FileAccess.WRITE)
	if file:file.store_string(str(mode))
	refresh(g,true)
func role(id):
	if id.begins_with("find86_"):return FIND
	if id.begins_with("plant"):return LEAF
	if id.begins_with("life"):return MAGIC
	return ROLES.get(id,HOME)
func kind(id):
	if id in types:return types[id]
	return role(id)
func applies(g,id):
	return g.track==id or (g.track=="plant" and id.begins_with("plant")) or (id=="gilde" and g.track=="mira" and mail)
func permitted(g,id,meters):
	return applies(g,id) or mode==0 or (mode==1 and meters<=11.)
func news(g):
	ready=false
	if g.s.talked:
		for i in g.story.JOBS.size():
			if i not in g.s.done and g.story.ready(i):
				ready=true
				break
	mail=g.realms.d.get("unread",0)>0
	courier=g.guild813._job()[2] if g.guild813.d.get("taken",false) else ""
	var state=g.city.d.get("council812",{})
	fair=g.s.day<state.get("fair",0)
	closed=g.s.day<state.get("blocked",0)
	guests=state.get("guests",0)>0
	types.clear()
	if ready:types.mira=DONE
	elif not g.s.talked:types.mira=NAV
	elif mail and g.room=="gilde":types.mira=MAIL
	if mail:types.gilde=MAIL
	if courier!="":types[courier]=MAIL
	if fair:types.city5=FEAST
	if closed:types.city1=ALERT
	if guests:types.city2=HEART
	if g.track!="" and not types.has(g.track) and role(g.track)==HOME and not g.track in ROLES:types[g.track]=NAV
func badge(g,id,n):
	if n.item:return -1
	if id=="travelling811" and not visiting(g):return -1
	if types.has(id) or ROLES.has(id):return kind(id)
	if g.track==id:return NAV
	return -1
func visiting(g):
	return g.room=="" and g.s.hour>=7. and g.s.hour<19. and g.roadfolk.trading_day==g.s.day and g.npcs.has("travelling811")
func refresh(g,force=false):
	if not g.started or g.loading:return
	var photo=g.hud.photo or g.menu=="dialog"
	if not force and last_room==g.room and last_track==g.track and photo==last_photo and g.age>=last and g.age-last<.18:return
	last_room=g.room
	last=g.age
	last_track=g.track
	last_photo=photo
	news(g)
	for id in g.npcs:
		var n=g.npcs[id]
		if not n.item or not n.ob.has_meta(&"seal815"):continue
		var seal=n.ob.get_child(0)
		# Chests keep ownership of their opened flag. The filter only changes layers.
		seal.layers=1 if not photo and permitted(g,id,g.a.distance_to(n.p)) else 0
		var want=mesh(kind(id))
		if seal.mesh!=want:seal.mesh=want
func construct(node,id):
	node.mesh=mesh(role(id))
	node.name="Stadtzeichen"
	node.visibility_range_end=32.
	node.extra_cull_margin=.8
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta(&"seal815",true)
	node.get_parent().set_meta(&"seal815",true)
	if id in ["gilde","taverne","schmiede","haus","rosen","wagon","trailer"]:node.position.y=1.04
	elif not id.begins_with("find86_"):node.position.y=.38
func dot(h,g,id,n,p):
	if not permitted(g,id,g.a.distance_to(n.p)):return
	var i=kind(id) if n.item else badge(g,id,n)
	if i<0:
		h.draw_circle(p,3.,h.sub)
	else:
		h.draw_circle(p,5.,h.ink)
		if n.item:h.gem(p.x,p.y,5.,color(i))
		else:h.draw_circle(p,3.8,color(i))
func entries(g):
	var list=[]
	if g.academy.trial() or g.dungeon():return list
	if ready:list.append([DONE,"Auftrag abgeben","mira"])
	if mail and not (ready and g.room=="gilde"):list.append([MAIL,"Post bei Mira   ·   "+str(g.realms.d.unread),"mira" if g.room=="gilde" else "gilde"])
	if courier!="" and courier in g.npcs:list.append([MAIL,"Kurierdienst",courier])
	if g.room=="":
		if closed:list.append([ALERT,"Wagensperre am Südweg","city1"])
		if guests:list.append([HEART,"Gäste im Kräuterhaus","city2"])
		if fair:list.append([FEAST,"Fest am Handelshof","city5"])
		if visiting(g):list.append([TRADE,"Karawane am Fluss","travelling811"])
		if g.trail.current()!="":list.append([PAW,"Theos Fährte",g.trail.current()])
		if not g.s.talked:list.append([NAV,"Bei der Gilde melden","mira"])
		if list.size()<2:list.append([CRAFT,"Am Amboss","schmiede"])
		if list.size()<3:list.append([ALE,"Einkehr","taverne"])
	elif g.room=="gilde" and not mail and not g.s.talked:list.append([NAV,"Bei der Gilde melden","mira"])
	return list.filter(func(a):return a[2] in g.npcs and g.available(a[2]))
func act(h,cmd):
	var g=h.g
	if not g.started:return
	if cmd=="signs" and g.menu in ["","pause"]:
		resume=g.menu
		refresh(g,true)
		g.show_screen("signs")
	elif g.menu=="signs":
		if cmd=="signs" or cmd=="signs:back":g.show_screen(resume)
		elif cmd.begins_with("signs:mode:"):change(g,int(cmd.get_slice(":",2)))
		elif cmd.begins_with("signs:go:"):
			refresh(g,true)
			var target=cmd.get_slice(":",2)
			for item in entries(g):
				if item[2]==target:
					g.walk_to(target)
					return
func draw(h):
	var g=h.g
	var p=h.pane("Stadtzeichen","Aurecanto   /   "+g.clockwork.time_label()+"   /   Spiel pausiert")
	var x=p.x
	var y=p.y
	h.text(x,y,"Heute in der Stadt",24,h.white,h.serif)
	h.text(x+490,y,"Zeichenschlüssel",24,h.white,h.serif)
	var items=entries(g)
	if not items.is_empty() and items.size()<=6:
		h.text(x+2,y+349,"Ziel auswählen, um den Weg zu starten.",16,h.sub,h.body,false,444)
	if items.is_empty():
		h.para(x,y+72,"Besuche die Stadt, um aktuelle Ziele zu sehen.",416,18,h.sub,24)
	for i in items.size():
		var a=items[i]
		var at=y+46+i*44
		var hi=h.keyrect(x,at,445,41,"signs:go:"+a[2])
		h.box(x,at,445,41,h.tint if hi else Color("211f29"),color(a[0]) if hi else COLORS,6)
		put(h,a[0],Vector2(x+25,at+19),31)
		h.text(x+52,at+9,a[1],17,h.white,h.bold,false,290)
		h.text(x+389,at+9,str(roundi(g.a.distance_to(g.target(a[2]))))+" m  ›",16,h.gold,h.bold,true,95)
	for i in TITLES.size():
		var right=x+490+i%2*287
		var top=y+44+i/2*44
		put(h,i,Vector2(right+20,top+18),36)
		h.text(right+49,top+7,TITLES[i],17,color(i),h.bold,false,222)
	h.line(x,y+405,1054)
	for i in MODES.size():
		h.btn(x+i*225,y+426,213,50,MODES[i],"signs:mode:"+str(i),1 if mode==i else 3,17)
	h.btn(x+845,y+426,208,50,"Zurück","signs:back",3,18)
