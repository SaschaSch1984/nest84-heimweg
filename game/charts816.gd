extends RefCounted
## An owned chart is a dated licence, not an inventory stack. The player's
## notes and survey remain local to the save. No real-time/offline rewards.
const Coins=preload("res://coins810.gd")
const HAND=preload("res://Caveat_400Regular.ttf")
const WORLD=preload("res://regions86.png")
const IDS=["city","valley","land","rose","world"]
const SHEETS={"city":1,"valley":0,"land":4,"rose":2}
const NAMES={"city":"Stadt","valley":"Tal","land":"Umland","rose":"Rosenhof","world":"Welt"}
const TITLES={"city":"Nelas Stadtplan","valley":"Die Skizze der Müllerin","land":"Die drei Peilungen","rose":"Am Tor der Rosen","world":"Der Gildenatlas"}
const NOTES={
	"city":"Von der Brücke links. Hinter der Schmiede leuchtet das Zeichen der Gilde.",
	"valley":"Bei der Mühle über den Fluss. Am Ende des Weges steht die Akademie.",
	"land":"Die Flügel, der Baum, die Sterne. Drei Punkte für ein ganzes Tal.",
	"rose":"Das Tor liegt im Süden. Frag Brannok, bevor du über die Schwelle trittst.",
	"world":"Der Stern an der Westküste ist Aurecanto. Dort beginnt deine Reise."}
const LANDMARKS=["mill","tree","observatory"]
const SITES={"mill":"Windmühle","tree":"Alter Baum","observatory":"Sternwarte"}
const COST=12
const PAPER=Color("f4e3bf")
const SEA=Color("234f65")
const SEAL=Color("923829")
var g
var book:Dictionary
var page="city"
var editing=false
var draft=""
var report=""

func setup(game,legacy:bool):
	g=game
	page="city"
	report=""
	draft=""
	editing=false
	var old=g.s.get("charts816")
	book={"v":1,"owned":{},"notes":{},"survey":[],"accepted":false}
	if legacy and not g.s.has("charts816"):
		for k in IDS:book.owned[k]=0
		book.accepted=true # Retain all maps but allow the three skill milestones.
	elif old is Dictionary:
		for k in IDS:
			if old.get("owned") is Dictionary and old.owned.get(k) is int:
				book.owned[k]=clampi(old.owned[k],0,2147483647)
			if old.get("notes") is Dictionary and old.notes.get(k) is Dictionary and k in book.owned:
				var entry=old.notes[k]
				if entry.get("text") is String and entry.get("day") is int:
					book.notes[k]={"text":clean(entry.text),"day":clampi(entry.day,1,2147483647)}
		if old.get("accepted") is bool and old.accepted:book.accepted=true
		if old.get("survey") is Array and book.accepted:
			for k in LANDMARKS:
				if k in old.survey:book.survey.append(k)
	g.s.charts816=book

func clean(s:String)->String:
	var result:=""
	for letter in s.left(54):
		var c=letter.unicode_at(0)
		if (c>=32 and c<=0x24f) or (c>=0x2010 and c<=0x2026):result+=letter
	return result.strip_edges()

func sheet_key(i:int)->String:
	if i==5:return "land"
	return SHEETS.find_key(i) if i in SHEETS.values() else ""

func has_sheet(i:int)->bool:
	return i==3 or i==6 or sheet_key(i) in book.get("owned",{})

func nearby(id:String)->bool:
	return g.started and g.room==("gilde" if id=="maptable" else "") and id in g.npcs and g.available(id) and g.a.distance_to(g.npcs[id].p)<3.15

func world_access()->bool:
	return "world" in book.get("owned",{}) or nearby("maptable")

func desk():
	if nearby("maptable"):browse("land" if "world" in book.owned and not "land" in book.owned else "world")

func browse(k=""):
	if not g.started:return
	if k in IDS:page=k
	editing=false
	report=""
	if g.menu!="charts816":g.show_screen("charts816")
	else:g.hud.queue_redraw()

func _saved()->bool:
	if g.save_game():return true
	report="Speichern fehlgeschlagen. Bitte erneut versuchen."
	if g.menu!="charts816":g.toast(report)
	return false

func award(k:String):
	if k not in IDS or k in book.owned:return
	book.owned[k]=g.s.day
	if not _saved():
		book.owned.erase(k)
		if k=="city":g.s.coins+=COST
		return
	report="Aufgenommen  ·  "+TITLES[k]
	if g.menu!="charts816":g.toast(report)

func find_mill():
	if nearby("mill") and not "valley" in book.owned:
		award("valley")

func visit(id:String):
	if not book.accepted or id not in LANDMARKS or id in book.survey or not nearby(id):return
	book.survey.append(id)
	if not _saved():
		book.survey.pop_back()
		return
	report="Peilung %d/3  ·  "%book.survey.size()+SITES[id]
	if book.survey.size()==3:report+="  ·  Vermessung abgeschlossen" if "land" in book.owned else "  ·  Zurück zum Kartentisch"
	if g.menu!="charts816":g.toast(report)

func _request():
	match page:
		"city":
			if not nearby("nela86"):return
			if not Coins.debit(g.s,COST):report="Noch zu wenig Kupfer.";return
		"valley":
			if not nearby("mill"):return
		"world":
			if not nearby("maptable"):return
		"land":
			if not nearby("maptable"):return
			if not book.accepted:
				book.accepted=true
				if not _saved():
					book.accepted=false
					return
				report="Auftrag angenommen  ·  Drei Peilungen"
				return
			if book.survey.size()!=3:return
		"rose":
			if g.s.rose!=1 or not nearby("brannok"):return
		_:return
	award(page)

func store_note():
	if not editing or not page in book.owned:return
	var value=clean(draft)
	var old=book.notes.duplicate(true)
	if value=="":book.notes.erase(page)
	else:book.notes[page]={"text":value,"day":g.s.day}
	if not _saved():
		book.notes=old
		return
	editing=false
	report="Randnotiz gespeichert" if not value.is_empty() else "Randnotiz entfernt"

func key(e:InputEvent)->bool:
	if not e is InputEventKey or not e.pressed:return false
	if not editing:
		if e.keycode==KEY_M:g.show_screen("");return true
		return false
	if e.keycode==KEY_ESCAPE:editing=false
	elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:store_note()
	elif e.keycode==KEY_BACKSPACE:draft=draft.left(-1)
	elif e.unicode>=32 and e.unicode<=0x24f and draft.length()<54:draft+=String.chr(e.unicode)
	g.hud.queue_redraw()
	return true

func act(h,id):
	if not g.started:return
	var op=id.get_slice(":",1)
	var arg=id.get_slice(":",2)
	if op=="book":browse(arg);return
	if g.menu!="charts816":return
	if editing and not op in ["cancel","save"]:return
	match op:
		"get":
			if arg==page and not page in book.owned:_request()
		"site":
			if page=="land":visit(arg)
		"edit":
			if page in book.owned:
				draft=book.notes.get(page,{}).get("text","")
				editing=true
				report=""
		"cancel":editing=false
		"save":store_note()
		"region":
			if world_access():h.action("arvenna816:open")
		"view":
			if page=="world" and world_access():h.action("realms:map")
			elif page in book.owned and g.room=="" and page in SHEETS:
				h.cart.h=h
				h.cart.g=g
				h.cart._switch(SHEETS[page])
				g.show_screen("map")
		"go":
			if g.room=="" and arg in ["nela86","brannok","mill","gilde","tree","observatory"]:g.walk_to(arg)
			elif g.room=="gilde" and arg=="maptable":g.walk_to(arg)
		"back":h.action("map")
	h.queue_redraw()

func level()->int:
	# Fixed milestones only; repeatedly visiting the same point gives no XP.
	return 1+(book.survey.size()+book.owned.size())/2

func _directions(h,x,y,k:String):
	if g.room!="" and not (g.room=="gilde" and k=="maptable"):
		h.btn(x,y,512,48,"Weg zum Ausgang","charts816:back",3,18)
	elif k in g.npcs:
		var name={"gilde":"Gildenhalle","brannok":"Brannok","maptable":"Kartentisch","nela86":"Nela am Westkai"}.get(k,SITES.get(k,""))
		h.btn(x,y,512,48,"Weg  ·  "+name,"charts816:go:"+k,1,18)

func _obtain(h,x,y):
	var action:=""
	var goal:=""
	var hints:=""
	match page:
		"city":
			hints="Nela hat am Westkai Stadtpläne mit Gassen und Hauseingängen ausgelegt. Ein Exemplar kostet 12 Kupfer."
			if nearby("nela86"):action="Stadtplan kaufen  ·  12 K"
			else:goal="nela86"
		"valley":
			hints="In der Windmühle liegt ein gefaltetes Blatt auf der Fensterbank. Untersuche die Mühle, um es zu finden."
			if nearby("mill"):action="Skizze einstecken"
			else:goal="mill"
		"land":
			hints="Nimm am Kartentisch der Gilde den Auftrag an. Peile dann vor Ort Mühle, Baum und Sternwarte mit E an."
			goal="maptable" if g.room=="gilde" else "gilde"
			if not book.accepted:
				if nearby("maptable"):action="Vermessungsauftrag annehmen"
			elif book.survey.size()==3:
				hints="Alle drei Peilungen stimmen. Gib sie am Kartentisch neben Mira ab und erhalte die Karte des Umlands."
				if nearby("maptable"):action="Peilungen abgeben"
			else:
				hints="Vermiss jeden Ort mit E. Die Gilde zahlt mit einer Abschrift des Umlands."
				for i in 3:
					var k=LANDMARKS[i]
					var done=k in book.survey
					var here=nearby(k) and not done
					var op="charts816:site:" if here else "charts816:go:"
					h.btn(x+i*173,y+99,166,43,"Hier peilen" if here else ("✓ " if done else "")+SITES[k],op+k if g.room=="" and not done else "",1 if here else 3 if done else 0,17)
				goal=""
				if g.room!="":h.btn(x,y+165,512,48,"Weg zum Ausgang","charts816:back",3,18)
		"rose":
			hints="Nach einem Freundschaftsbund mit den Schwarzen Rosen kannst du Brannok am Tor um eine Skizze bitten."
			if nearby("brannok") and g.s.rose==1:action="Brannoks Skizze annehmen"
			else:goal="brannok" if not nearby("brannok") else ""
		"world":
			hints="Besuche den Kartentisch rechts neben Mira in der Gildenhalle. Dort kannst du den Atlas ansehen oder kostenlos abschreiben."
			if nearby("maptable"):
				action="Weltkarte abschreiben"
				h.btn(x,y+104,512,44,"Am Tisch ansehen","charts816:view",3,18)
			else:goal="maptable" if g.room=="gilde" else "gilde"
	h.para(x,y,hints,507,18,h.sub,24)
	if action!="":h.btn(x,y+165,512,48,action,"charts816:get:"+page,1,18)
	elif goal!="":_directions(h,x,y+165,goal)

func _note(h,x,y,value:String,font,size:int,col:Color):
	# A 54-character note must also fit when written entirely in wide glyphs.
	if font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>472.:
		h.text(x+13,y+6,value.left(27),21,col,font,false,480,true)
		h.text(x+13,y+32,value.substr(27),21,col,font,false,480,true)
	else:h.text(x+13,y+14,value,size,col,font,false,480,true)

func draw(h):
	var p:Vector2=h.pane("Kartenmappe","Kartografie  ·  Stufe %d / 5      |      %d von 5 Blättern      |      "%[level(),book.owned.size()]+Coins.full(g.s.coins))
	var x=p.x+544
	var y=p.y
	for i in IDS.size():
		var k=IDS[i]
		var label=("◆ " if k in book.owned else "")+NAMES[k]
		h.btn(p.x+213*i,y,204,44,label,"charts816:book:"+k if not editing else "",1 if k==page else 0,18)
	var owned=page in book.owned
	_paper(h,p+Vector2(0,60),page,owned or (page=="world" and world_access()))
	h.text(x,y+66,TITLES[page],26,h.white,h.serif,false,510)
	var info="Blatt fehlt"
	if owned:info="Aus deinem alten Reisebuch" if book.owned[page]==0 else "Eingetragen an Tag "+str(book.owned[page])
	if page=="land" and book.accepted:info="Peilungen   %d / 3   ·   Mühle, Baum, Sternwarte"%book.survey.size()
	h.text(x,y+110,info,18,h.green if owned else h.gold,h.bold,false,506)
	h.line(x,y+148,512)
	if not owned:_obtain(h,x,y+161)
	elif editing:
		h.text(x,y+164,"Deine Randnotiz",19,h.gold,h.bold)
		h.box(x,y+201,512,67,h.ink,h.edge,5)
		_note(h,x,y+201,draft+"|",h.body,24,h.white)
		h.text(x,y+285,"Enter speichert  ·  Esc verwirft   ·   %d / 54"%draft.length(),17,h.sub)
		h.btn(x,y+329,244,48,"Verwerfen","charts816:cancel",3,18)
		h.btn(x+257,y+329,255,48,"Speichern","charts816:save",1,18)
	else:
		var note=book.notes.get(page,{})
		h.text(x,y+166,"Eigene Notiz"+("   ·   Tag "+str(note.day) if not note.is_empty() else ""),18,h.gold,h.bold)
		h.box(x,y+200,512,69,PAPER,h.edge,4,2)
		if note.is_empty():h.text(x+13,y+214,"Hier ist noch Platz für deine Worte.",29,SEA,HAND,false,482)
		else:_note(h,x,y+200,note.text,HAND,29,SEA)
		h.btn(x,y+282,512,43,"Randnotiz bearbeiten","charts816:edit",3,18)
		if page=="world":
			h.btn(x,y+342,247,50,"Weltatlas","charts816:view",1,19)
			h.btn(x+257,y+342,255,50,"Arvenna","charts816:region",3,19)
		elif g.room=="":h.btn(x,y+342,512,50,"Karte aufschlagen","charts816:view",1,18)
		else:h.text(x,y+355,"Wegführung im Freien verfügbar",18,h.sub)
	if not editing:
		if report!="":h.text(x,y+398,report,16,h.green,h.bold,false,512)
		h.btn(x,y+431,512,46,"Zur Wegführung","charts816:back",3,18)

# Vignettes drawn directly on laid paper, with slight pen deviations. These
# impressions illustrate provenance; map.gd retains the true path geometry.
func _stroke(h,at:Vector2,pts:Array,c=SEA,width=2.0):
	var v:=PackedVector2Array()
	for q in pts:v.append(at+Vector2(q[0],q[1]))
	h.draw_polyline(v,c,width,true)

func _sheet(h,p:Vector2,width,height):
	h.box(p.x,p.y,width,height,PAPER,Color("be9c68"),7,3)
	for j in 17:
		var y=p.y+13+j*(height-26)/17.
		h.draw_line(Vector2(p.x+8,y),Vector2(p.x+width-8,y+1),Color("93532f0b"),3.)
	h.draw_rect(Rect2(p+Vector2(9,9),Vector2(width-18,height-18)),Color("ac8757"),false,1.)
	for corner in [Vector2(10,10),Vector2(width-10,10),Vector2(10,height-10),Vector2(width-10,height-10)]:
		h.gem(p.x+corner.x,p.y+corner.y,6.,SEAL)

func _windrose(h,p):
	h.draw_circle(p,21,PAPER)
	h.draw_arc(p,20,0,TAU,32,SEA,1.3,true)
	for j in 8:
		var d:=Vector2.UP.rotated(j*PI/4.)
		var tip=p+d*(29. if j%2==0 else 17.)
		h.draw_colored_polygon(PackedVector2Array([p+d.orthogonal()*4,p-d.orthogonal()*4,tip]),SEAL if j==0 else SEA)
	h.draw_circle(p,4,PAPER)
	h.text(p.x,p.y-55,"N",18,SEA,h.serif,true)

func _bridge(h,p):
	for j in 3:
		var y=114+j*9
		_stroke(h,p,[[5,y],[52,y+3],[97,y-1],[136,y+2],[172,y-2],[231,y+1],[267,y],[309,y+4],[360,y-1],[403,y+1]],Color("517e84"),2.6)
	for q in [[0,0],[105,-5],[301,0]]:
		var v=p+Vector2(q[0],q[1])
		_stroke(h,v,[[4,89],[25,62],[45,89],[4,89],[5,108],[44,108],[45,89]])
		_stroke(h,v,[[56,87],[72,69],[90,87],[56,87],[56,104],[89,104],[90,87]])
		for j in 6:_stroke(h,v,[[10+4*j,86],[23+3*j,70+j]],SEA,1.25)
	_stroke(h,p,[[213,201],[202,160],[207,96],[200,67],[137,59],[119,53]],SEAL,3.8)
	for i in 6:_stroke(h,p,[[192,98+8*i],[222,98+8*i]],SEA,2.4)
	_stroke(h,p,[[193,93],[192,144],[220,144],[223,94],[193,93]],SEA,2.8)
	_stroke(h,p,[[100,52],[118,31],[135,52],[100,52],[102,66],[132,66],[135,52]])
	_stroke(h,p,[[119,30],[119,8],[143,15],[120,19]],SEAL,2.5)
	h.text(p.x+53,p.y+1,"Gilde",26,SEA,HAND)
	h.text(p.x+241,p.y+161,"Südweg",24,SEA,HAND)
	h.text(p.x+234,p.y+112,"Fluss",21,SEA,HAND)

func _paper(h,p:Vector2,k:String,show:bool):
	_sheet(h,p,518,416)
	if not show:
		_windrose(h,p+Vector2(259,82))
		h.text(p.x+259,p.y+128,"Unbeschrieben",35,SEA,HAND,true)
		var q=p+Vector2(145,188)
		_stroke(h,q,[[7,62],[33,40],[88,38],[113,49],[163,34],[202,44],[222,67],[183,55],[116,74],[68,57],[7,62]],Color("ae875a"),2)
		for j in 8:_stroke(h,q,[[31+j*6,44],[21+j*6,56]],Color("ae875a"),1.4)
		_stroke(h,q,[[107,47],[120,74],[178,21],[191,-3],[166,7],[120,73]],SEA)
		h.text(p.x+259,p.y+305,"Manche Wege muss man erst gehen.",27,SEAL,HAND,true,472)
		return
	if k=="world":
		h.draw_texture_rect(WORLD,Rect2(p+Vector2(67,21),Vector2(384,258)),false)
	else:
		_windrose(h,p+Vector2(452,80))
		h.text(p.x+32,p.y+22,TITLES[k],29,SEAL,HAND,false,347)
		var v=p+Vector2(57,62)
		if k=="city":_bridge(h,v)
		elif k=="rose":
			_stroke(h,v,[[187,185],[38,185],[38,12],[344,12],[344,185],[215,185]],SEA,5.)
			_stroke(h,v,[[201,205],[201,78],[112,78],[112,33],[276,33],[276,78],[201,78]],SEAL,2.8)
			for j in 7:
				h.draw_arc(v+Vector2(59,34+20*j),6.,0.,TAU,16,SEAL,2.2,true)
				h.gem(v.x+59,v.y+34+20*j,3.,SEAL)
			h.text(v.x+208,v.y+42,"Rosenhaus",22,SEA,HAND,true)
			h.text(v.x+224,v.y+144,"Südtor",25,SEA,HAND)
		else:
			for z in 2:
				_stroke(h,v,[[9,102+z*6],[80,96+z*6],[203,102+z*6],[293,99+z*6],[407,104+z*6]],Color("457478"),2.6)
			for r in [[23,50],[44,46],[227,45],[241,44],[260,45]]:
				_stroke(h,v+Vector2(r[0],r[1]),[[-21,9],[0,-25],[28,9],[12,0],[2,5],[-3,0],[-8,2],[-21,9]])
			_stroke(h,v,[[67,174],[64,150],[77,132],[85,150],[83,174],[67,174]])
			for j in 4:
				var p0=v+Vector2(75,135)
				h.draw_line(p0,p0+Vector2(19,17).rotated(j*PI*.5),SEA,4.,true)
			h.text(v.x+36,v.y+172,"Mühle",23,SEA,HAND)
			_stroke(h,v,[[75,162],[149,137],[195,127],[295,159],[307,126],[302,66]],SEAL,2.2)
			for xy in [Vector2(75,162),Vector2(295,159),Vector2(302,66)]:h.gem(v.x+xy.x,v.y+xy.y,7.,SEAL)
			h.text(v.x+286,v.y+167,"Baum",23,SEA,HAND)
			h.text(v.x+291,v.y+36,"Sternwarte",21,SEA,HAND)
			if k=="land":
				_stroke(h,v,[[75,162],[302,66],[295,159],[75,162]],Color("a95f35"),1.4)
				for xy in [Vector2(75,162),Vector2(295,159),Vector2(302,66)]:h.draw_arc(v+xy,13.,0.,TAU,20,SEAL,2.,true)
	h.draw_line(p+Vector2(23,290),p+Vector2(494,290),Color("ae835f"),1.5,true)
	var y=p.y+298
	var line=""
	for word in h.local814(NOTES[k]).split(" "):
		if HAND.get_string_size(line+" "+word,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x>457.:
			h.text(p.x+28,y,line,26,SEA,HAND,false,462,true)
			line=""
			y+=31
		line+=(" " if line!="" else "")+word
	h.text(p.x+28,y,line,26,SEA,HAND,false,462,true)

func sketch(h,p:Vector2):
	_sheet(h,p,476,476)
	h.text(p.x+32,p.y+28,"Ein Zettel für den Anfang",32,SEAL,HAND,false,367)
	_windrose(h,p+Vector2(420,77))
	_bridge(h,p+Vector2(30,104))
	h.text(p.x+35,p.y+323,"Erst über die Brücke, dann links.",27,SEA,HAND,false,405)
	h.text(p.x+35,p.y+358,"Rechts neben Mira liegt der Atlas.",27,SEA,HAND,false,405)
	h.draw_line(p+Vector2(32,410),p+Vector2(442,410),Color("ae835f"),1.6,true)
	h.text(p.x+35,p.y+422,"Wegskizze  ·  ohne Maßstab",17,SEAL,h.bold,false,410)
