extends RefCounted
const Coins=preload("res://coins810.gd")
const TABS=["Künste","Entwicklung","Fusionen","Baupläne","Sets","Tasten"]
const FILTER=["Pfad","Gelernt","Favoriten","Lernbar","Alle"]
const STYLES=[Color("88d9ee"),Color("ade7b4"),Color("ffb28e"),Color("deb7fc"),Color("f4d284"),Color("ffd785")]
const FOOT=["Leiste I","Leiste II","Leiste III","Passiv","Reaktionen"]
const CARD=Color("102734")
const EDGE=Color("375566")
const BG=Color("091a26")
var c
var g
var h
var tab=0
var pick=0
var path=0
var sid=0
var page=0
var foot=0
var filt=0
var detail_kind=0
var query=""
var typing=false
var tops=false
var ids=[]
var hint=""
var pending=-1
var removing=false
var capture=-1
var keypage=0
var preset=0
var confirm=""
var shop=0
var fuse=0
var last_hover=-1
func reset(id):
	sid=id
	pick=c.base(id)
	path=c.path(id)
	tab=0
	filt=0
	page=0
	foot=0
	capture=-1
	pending=-1
	typing=false
	query=""
	tops=false
	ids=[]
	detail_kind=0
	shop=0
	fuse=0
	preset=0
func open(book):
	c=book
	g=c.g
	h=g.hud
	tab=0
	hint=""
	confirm=""
	foot=c.slot_set.bar
	pending=-1
	capture=-1
	typing=false
	tops=false
	removing=false
	refresh()
	g.show_screen("codex")
func back():
	if capture>=0:capture=-1
	elif typing:typing=false
	elif tops:tops=false
	elif tab!=0:tab=0
	elif query!="":
		query=""
		refresh()
	else:g.show_screen("")
	hint=""
	confirm=""
func key(e):
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and not tops:
		if tab==0:scroll(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		return true
	if not e is InputEventKey or not e.pressed:return false
	if capture>=0:
		if e.echo:return true
		if e.keycode==KEY_ESCAPE:hint=""
		elif c.remap(capture,e.keycode):hint=c.KEYS[capture]+"   ·   "+c.key_name(capture)
		else:hint="Esc und F11 bleiben für das Spiel reserviert."
		capture=-1
		return true
	if typing:
		if e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER]:
			typing=false
			return true
		if e.keycode==KEY_BACKSPACE:query=query.left(-1)
		elif e.unicode>=32 and e.unicode<0x250 and query.length()<28:query+=String.chr(e.unicode)
		page=0
		filt=4 if query!="" else 0
		refresh()
		return true
	if e.echo:return true
	if c.state.keys[13]==e.keycode:
		g.show_screen("")
		return true
	if e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
		scroll(-1 if e.keycode==KEY_PAGEUP else 1)
		return true
	return false
func refresh():
	ids.clear()
	var list=range(c.index(pick,path,0),c.index(pick,path,0)+15) if filt==0 and query=="" else range(c.TOTAL)
	var needle=query.strip_edges().to_lower()
	for id in list:
		if id>=c.SIZE and not c.in_book(id) and not c.trial():continue
		if filt==1 and not c.in_book(id):continue
		if filt==2 and not c.state.favorite.has(id):continue
		if filt==3 and not c.can_learn(id):continue
		if detail_kind and c.kind(id)!=detail_kind-1:continue
		if needle!="" and not needle in (c.name_of(id)+" "+c.source(id)+" "+c.rows[id].tag+" "+g.battle.SK[1][c.rows[id].element][0]).to_lower():continue
		ids.append(id)
	page=clampi(page,0,maxi(0,int((ids.size()-1)/16)))
	if ids.size()>0 and (not sid in ids or int(ids.find(sid)/16)!=page):sid=ids[page*16]
func scroll(delta):
	page=clampi(page+delta,0,maxi(0,int((ids.size()-1)/16)))
	if ids.size()>0:sid=ids[page*16]
func choose(id):
	sid=id
	if c.kind(id)==1:foot=3
	elif c.kind(id)==2:foot=4
	elif foot>=3:foot=c.slot_set.bar
func show_skill(id):
	if not c.valid(id):return
	tab=0
	query=""
	page=0
	detail_kind=0
	if id<c.SIZE:
		pick=c.base(id)
		path=c.path(id)
		filt=0
	else:filt=1 if c.in_book(id) else 4
	choose(id)
	refresh()
	if id in ids:
		sid=id
		page=int(ids.find(id)/16)
func path_to(a,j):
	tops=false
	show_skill(c.index(a,j,0))
func equip(auto=false):
	if not c.usable(sid):
		hint="Lerne diese Kunst zuerst."
		return
	var kind=c.kind(sid)
	var group="passives" if kind==1 else ("react" if kind==2 else "bars")
	foot=3 if kind==1 else 4 if kind==2 else c.slot_set.bar
	var at=foot*12 if foot<3 else 0
	var num=[12,12,12,6,3][foot]
	if auto:
		for i in range(at,at+num):
			if c.slot_set[group][i]==sid:
				hint="Bereits auf Platz "+str(i-at+1)+"."
				return
		var place=-1
		if pending>=0 and group=="bars" and pending in range(at,at+num):place=pending
		else:
			for i in range(at,at+num):
				if c.slot_set[group][i]==-1:
					place=i
					break
		if place<0:
			removing=false
			hint="Alle Plätze belegt. Klicke unten auf den Platz, den du ersetzen willst."
			return
		if c.assign(sid,group,place):hint=c.name_of(sid)+"   ·   "+FOOT[foot]+"   ·   Platz "+str(place-at+1)
		pending=-1
func act(id):
	var cmd=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	var val=int(id.get_slice(":",3))
	var previous=confirm
	confirm=""
	hint=""
	typing=false
	if cmd!="bind":capture=-1
	match cmd:
		"tab":
			tab=i
			tops=false
			if tab==0:refresh()
		"grid":tops=not tops
		"class":path_to(i,g.classes.selected(i))
		"path":path_to(pick,i)
		"cycle":path_to(posmod(pick+i,16),0)
		"search":typing=true
		"clear":
			query=""
			filt=0
			detail_kind=0
			page=0
			refresh()
		"filter":
			filt=i
			page=0
			if i==0:query=""
			refresh()
		"kind":
			detail_kind=posmod(detail_kind+1,7)
			if detail_kind==6 and filt==0:filt=4
			page=0
			refresh()
		"page":scroll(i)
		"select":choose(i)
		"goto":show_skill(i)
		"favorite":
			if c.state.favorite.has(sid):c.state.favorite.erase(sid)
			else:c.state.favorite[sid]=true
			g.save_game()
			if filt==2:refresh()
		"learn":
			if c.can_learn(sid) and not c.trial():
				c.grant(sid)
				g.snd("loot")
				g.save_game()
				hint=c.name_of(sid)+" dauerhaft gelernt."
			elif not c.usable(sid):
				hint=c.requirement(sid)
				return
			removing=false
			equip(true)
		"focus":
			if sid<c.SIZE:
				h.school.enter(h)
				h.school.act("cl:pick:"+str(c.base(sid)))
				h.school.act("cl:tree:"+str(c.path(sid)))
		"slot":
			var group="bars" if foot<3 else ("passives" if foot==3 else "react")
			var k=foot*12+i if foot<3 else i
			var before=c.slot_set[group][k]
			if removing:
				c.slot_set[group][k]=-1
				c.bind()
				removing=false
				g.save_game()
				hint="Platz geleert."
			elif tab==0 and not ids.is_empty() and c.usable(sid) and c.assign(sid,group,k):
				hint=c.name_of(sid)+"   ·   Platz "+str(i+1)
				pending=-1
			elif before>=0:show_skill(before)
			else:
				tab=0
				hint="Wähle oben eine passende Kunst."
		"foot":
			removing=false
			foot=i
			if i<3:
				c.slot_set.bar=i
				pending=-1
		"remove":
			removing=not removing
			if removing:hint="Klicke zum Entfernen auf einen Platz."
		"when":
			c.slot_set.triggers[i]=posmod(c.slot_set.triggers[i]+val,c.TRIGGERS.size())
			g.save_game()
		"dev":
			if c.choose(sid,i,val):hint="Entwicklung gewählt. Du kannst sie kostenlos wechseln."
		"fuse":fuse=i
		"mix":
			if c.usable(1680+fuse):show_skill(1680+fuse)
			else:hint=c.forge.discover(fuse)
		"piece":show_skill(c.forge.LIST[fuse][i])
		"work":shop=i
		"craft":hint=c.forge.craft(shop)
		"ring":c.forge.ring=i
		"preset":preset=i
		"save","load":
			if previous==cmd or (cmd=="save" and c.state.sets[preset].is_empty()):
				hint=c.snapshot(preset) if cmd=="save" else c.restore(preset)
				foot=c.slot_set.bar
			else:
				confirm=cmd
				hint="Zum Bestätigen erneut klicken."
		"bind":capture=i
		"keypage":keypage=i
		"default":
			if previous=="default":
				c.state.keys=c.PRESET.duplicate()
				g.save_game()
				hint="Standardtasten wiederhergestellt."
			else:
				confirm="default"
				hint="Erneut klicken, um alle Tasten zurückzusetzen."
		"next":c.next_bar()
		"cast":
			if i==-1:
				open(c)
				pending=val+12*c.slot_set.bar
				hint="Fähigkeit wählen und diesem Platz zuweisen."
			else:c.cast(i)
		"close":g.show_screen("")
func badge(p,id,k=1.):
	var r=c.rows[id]
	var col=g.battle.COLORS[r.element].lerp(h.white,.12)
	var z=15.*k
	h.draw_circle(p,z,g.hud.ink,true,-1,true)
	h.draw_arc(p,z-.6,0,TAU,32,Color(col,.78),1.2,true)
	var count=3+int(r.element)%6
	if c.kind(id)==1:
		h.draw_arc(p,z*.61,0,TAU,24,col,1.3,true)
		h.gem(p.x,p.y,z*.42,col)
	else:
		var rot=(id%11)*.23
		for i in count:
			var a=Vector2.UP.rotated(i*TAU/count+rot)
			var b=Vector2.UP.rotated((i+.5)*TAU/count+rot)
			h.draw_line(p+a*z*.73,p+b*z*.34,col,1.45,true)
			h.draw_line(p+b*z*.34,p+a.rotated(TAU/count)*z*.73,col,1.45,true)
		h.draw_circle(p,1.8*k,col)
func draw(hud):
	h=hud
	var x=h.cx-590
	var y=h.cy-323
	h.box(x-23,y-17,1226,680,Color("071722fd"),h.edge,18,2)
	h.text(x,y+3,"Grimoire",33,h.white,h.serif)
	h.text(x+1,y+46,("ÜBUNG  ·  ALLES FREI" if c.trial() else "%d / 1.688 GELERNT"%c.state.known.size()),13,h.green if c.trial() else h.gold,h.bold)
	for i in TABS.size():
		var w=[107,145,116,132,88,103][i]
		var at=x+[219,332,483,605,743,837][i]
		h.btn(at,y+10,w,44,TABS[i],"cx:tab:"+str(i),1 if tab==i else 0,16)
	h.btn(x+949,y+10,82,44,"Baum","tree88:skill:"+str(sid),1,15)
	h.btn(x+1037,y+10,80,44,"Akad. "+c.key_name(28),"academy",3,14)
	h.btn(x+1122,y+10,58,44,"×","cx:close",3,25)
	h.line(x,y+71,1180)
	if tops:classgrid(x,y+85)
	else:
		match tab:
			0:library(x,y+85)
			1:develop(x,y+85)
			2:fusions(x,y+85)
			3:atelier(x,y+85)
			4:sets(x,y+85)
			5:bindings(x,y+85)
	footer(x,y+522)
func classgrid(x,y):
	for i in 16:
		var xx=x+i%4*297
		var yy=y+int(i/4)*101
		var r=c.BOOK[i]
		var hi=h.keyrect(xx,yy,287,92,"cx:class:"+str(i))
		h.box(xx,yy,287,92,h.tint if hi else CARD,h.gold if i==pick else EDGE,10)
		h.school.setup(h)
		h.school.emblem(Vector2(xx+38,yy+44),i,1.13)
		h.text(xx+80,yy+16,r[0],22,h.white,h.serif)
		var count=0
		for k in range(i*105,i*105+105):
			if c.in_book(k):count+=1
		h.text(xx+80,yy+54,"Stufe %d    ·    %d / 105"%( [g.classes.training(i).level,count] ),16,h.gold,h.bold)
func library(x,y):
	var col=c.BOOK[pick]
	h.btn(x,y,33,45,"‹","cx:cycle:-1",3,21)
	h.btn(x+38,y,170,45,col[0]+"  …","cx:grid",1,16)
	h.btn(x+213,y,33,45,"›","cx:cycle:1",3,21)
	h.text(x+2,y+58,"STUFE %d   /   UNTERKLASSEN"%g.classes.training(pick).level,13,h.gold,h.bold)
	for j in 7:
		var yy=y+87+48*j
		var over=h.keyrect(x,yy,246,42,"cx:path:"+str(j))
		var current=j==path and filt==0
		h.box(x,yy,246,42,h.tint if current or over else CARD,h.gold if current else EDGE,8)
		h.gem(x+15,yy+21,7,g.battle.COLORS[col[5][j][1]])
		h.text(x+29,yy+10,col[5][j][0],16,h.white,h.bold,false,160)
		var count=0
		for k in 15:
			if c.in_book(c.index(pick,j,k)):count+=1
		h.text(x+217,yy+11,str(count)+"/15",14,h.green if count>0 else h.muted,h.bold,true)
	var m=x+259
	var over=h.keyrect(m,y,324,37,"cx:search")
	h.box(m,y,324,37,h.tint if typing or over else h.ink,h.gold if typing else EDGE,7)
	h.text(m+13,y+8,(query+("│" if typing else "")) if query!="" or typing else "Alle Künste durchsuchen …",16,h.white if typing else h.sub,h.body,false,294)
	h.btn(m+329,y,41,37,"×","cx:clear",0,17)
	h.btn(m+376,y,154,37,("Typ   ·   "+(c.KINDS[detail_kind-1] if detail_kind else "Alle")),"cx:kind",3,14)
	for f in 5:
		h.btn(m+f*107,y+43,102,34,FILTER[f],"cx:filter:"+str(f),1 if filt==f else 0,14)
	for i in mini(16,ids.size()-page*16):
		var id=ids[i+page*16]
		var xx=m+268*(i%2)
		var yy=y+86+int(i/2)*37
		var focused=sid==id
		var hi=h.keyrect(xx,yy,262,34,"cx:select:"+str(id))
		var learned=c.usable(id)
		var available=c.can_learn(id)
		var star=c.state.favorite.has(id)
		h.box(xx,yy,262,34,h.tint if focused or hi else CARD,h.gold if focused else Color.TRANSPARENT,6)
		var tone=STYLES[c.kind(id)]
		h.box(xx+4,yy+4,24,26,Color(tone,.14),Color.TRANSPARENT,5)
		h.text(xx+16,yy+7,["A","P","R","U","M","F"][c.kind(id)],15,tone,h.bold,true)
		h.text(xx+35,yy+7,c.name_of(id),15,h.gold if star else (h.white if learned or available else h.muted),h.bold if learned else h.body,false,183)
		h.text(xx+241,yy+8,str(c.level(id)) if learned else "+" if available else "·",14,h.green if learned else (h.gold if available else h.muted),h.bold,true)
	if ids.is_empty():
		h.text(m+264,y+161,"Keine passenden Künste",22,h.white,h.serif,true)
		h.btn(m+138,y+218,252,42,"Filter zurücksetzen","cx:clear",3,16)
	h.btn(m,y+386,55,33,"‹","cx:page:-1" if page>0 else "",0,19)
	h.btn(m+475,y+386,55,33,"›","cx:page:1" if (page+1)*16<ids.size() else "",0,19)
	h.text(m+265,y+393,"%d Treffer   ·   Seite %d / %d"%[ids.size(),page+1,maxi(1,ceili(ids.size()/16.))],15,h.sub,h.bold,true)
	if not ids.is_empty():inspect_skill(x+802,y)
func inspect_skill(x,y):
	var r=c.rows[sid]
	h.box(x,y,378,419,CARD,EDGE,10)
	var kind=c.kind(sid)
	var known=c.in_book(sid)
	var learn=c.can_learn(sid)
	var trial=c.trial() and not known
	var color=STYLES[kind]
	badge(Vector2(x+34,y+35),sid,1.4)
	h.text(x+68,y+13,c.KINDS[kind].to_upper()+"   ·   "+r.tag.to_upper(),13,color,h.bold,false,286)
	h.text(x+68,y+35,c.name_of(sid),21,h.white,h.serif,false,295)
	h.text(x+16,y+78,c.source(sid),16,h.sub,h.bold,false,338)
	var costs="Dauerhaft aktiv" if kind==1 else ("%d Mana   /   %.1f s"%[c.cost(sid),c.delay(sid)])
	h.text(x+16,y+105,g.battle.SK[1][r.element][0]+"     ·     "+costs,16,g.battle.COLORS[r.element].lerp(h.white,.32),h.bold,false,346)
	h.line(x+16,y+139,346,EDGE)
	h.para(x+16,y+151,r.desc,346,16,h.white,21)
	if known:
		h.text(x+16,y+257,"Stufe %d / 100"%c.level(sid),17,h.green,h.bold)
		if c.evo.supports(sid):
			h.btn(x+166,y+249,197,35,c.evo.title(sid) if c.evo.active(sid)>0 else "Evolution   ·   "+str(c.evo.count_ready(sid))+" / 4","tree88:forms:"+str(sid),3,15)
		h.bar(x+16,y+290,345,6,c.level(sid)*.01,color)
	else:
		var req="In der Akademie kostenlos testen." if trial else ("Direkt und kostenlos lernbar." if learn else c.requirement(sid))
		h.para(x+16,y+258,req,346,15,h.gold if learn else h.sub,19)
	h.btn(x+14,y+312,170,39,"Favorit entfernen" if c.state.favorite.has(sid) else "+ Favorit","cx:favorite",3,15)
	h.btn(x+191,y+312,172,39,"Entwicklung","cx:tab:1",0,15)
	var title="Einsetzen" if known else ("Testen" if trial else ("Lernen & einsetzen" if learn else "Zum Talentbaum"))
	if known or trial or learn:
		if kind not in [1,2] and pending>=0:title+="   ·   Platz "+str(pending%12+1)
		h.btn(x+14,y+359,349,46,title,"cx:learn",1,17)
	elif sid<c.SIZE:h.btn(x+14,y+359,349,46,title,"cx:focus",3,17)
	else:h.btn(x+14,y+359,349,46,"Zu den Fusionen","cx:tab:2",3,17)
func develop(x,y):
	inspect_skill(x,y)
	x+=397
	h.text(x,y+3,"Entwicklung",28,h.white,h.serif)
	h.text(x+215,y+11,"Jeder Einsatz außerhalb der Akademie zählt.",16,h.sub,h.body)
	h.text(x,y+48,"Stufe 10   +15 % Reichweite    /    20   −15 % Mana    /    100   Meisterschaft, +22 % Kraft",15,h.gold,h.bold,false,770)
	h.line(x,y+83,770,EDGE)
	for t in 3:
		var yy=y+95+t*96
		var title=["Spezialisierung","Vertiefung","Vollendung"][t]
		var enabled=c.in_book(sid) and c.level(sid)>=c.TIERS[t]
		h.text(x+2,yy,"Stufe %d    ·    "%c.TIERS[t]+title,17,h.green if enabled else h.sub,h.bold)
		var options=c.options(sid,t)
		var width=780./options.size()
		for i in options.size():
			var sel=c.choice(sid,t)==i
			h.btn(x+i*width,yy+32,width-8,43,options[i],"cx:dev:%d:%d"%[t,i] if enabled else "",1 if sel else 0,15)
	h.text(x+2,y+389,"Je eine Wahl pro Stufe. Die aktive Wirkung kannst du jederzeit kostenlos wechseln.",15,h.sub,h.body,false,770)
func fusions(x,y):
	var f=c.forge
	for i in 8:
		var yy=y+53*i
		var know=c.in_book(c.SIZE+i)
		var ready=f.ready(i)
		var hidden=i>=6 and not (know or ready or c.trial())
		var hi=h.keyrect(x,yy,339,47,"cx:fuse:"+str(i))
		h.box(x,yy,339,47,h.tint if hi or i==fuse else CARD,h.gold if i==fuse else EDGE,8)
		if not hidden:badge(Vector2(x+26,yy+24),c.SIZE+i)
		else:h.text(x+26,yy+10,"?",19,h.gold,h.serif,true)
		h.text(x+53,yy+12,"Verborgene Fusion" if hidden else f.LIST[i][0],17,h.white,h.bold,false,242)
		if know or ready:h.gem(x+318,yy+23,8,h.green if know else h.gold)
	var id=c.SIZE+fuse
	var known=c.in_book(id)
	var free=known or c.trial()
	var ready=f.ready(fuse)
	var secret=fuse>=6 and not (ready or free)
	var mid=x+768
	h.box(x+355,y,825,418,CARD,EDGE,13)
	h.text(mid,y+22,"Geheime Rezeptur" if secret else c.name_of(id),32,h.white,h.serif,true)
	h.text(mid,y+76,"Beide Zutaten bleiben im Grimoire erhalten.",16,h.gold,h.bold,true)
	for j in 2:
		var part=f.LIST[fuse][j+1]
		var left=x+389+j*409
		var ok=f.has_part(fuse,j+1)
		var name="?" if secret and not ok else f.ingredient(fuse,j+1)
		var desc="Bekannt" if ok else ("Spur in der Welt" if secret else (c.lineage(part) if part>=0 else "Itembox erlernen"))
		h.text(left+173,y+116,desc,15,h.green if ok else h.sub,h.bold,true)
		h.btn(left,y+143,346,56,name,("cx:piece:"+str(j+1) if part>=0 else "codexbox") if not secret or ok else "",3,19)
	h.text(mid,y+150,"+",30,h.gold,h.serif,true)
	var desc=c.rows[id].desc if not secret else ["Verbinde die Kunst der Waldläufer mit einem Lager, das in die Tasche passt.","Welche Pflanze entsteht, wenn das Blut eines Heilers auf die Wurzeln eines Druiden tropft?"][fuse-6]
	h.para(x+390,y+238,desc,741,19,h.white,26)
	h.btn(mid-197,y+338,394,54,"Im Grimoire öffnen" if free else "Fusion lernen" if ready else "Zutaten fehlen","cx:mix" if ready or free else "",1 if free or ready else 0,18)
func atelier(x,y):
	var f=c.forge
	var d=c.state.crafted
	for i in 6:
		var yy=y+70*i
		var hi=h.keyrect(x,yy,332,63,"cx:work:"+str(i))
		h.box(x,yy,332,63,h.tint if hi or i==shop else CARD,h.gold if i==shop else EDGE,9)
		h.gem(x+22,yy+31,9,h.green if f.done(i) else h.gold)
		h.text(x+44,yy+7,f.WORK[i][0],18,h.white,h.bold)
		h.text(x+44,yy+34,f.WORK[i][1],15,h.sub,h.body,false,279)
	var r=f.WORK[shop]
	var start=shop>=4 and d.get(shop,0)==0
	var cost=f.fee(shop)
	var reason=f.knowledge(shop)
	var label="Fertigen   ·   %d Erz   /   %s"%[cost[0],Coins.full(cost[1])]
	if f.done(shop):label="Bereits gefertigt"
	elif start:label=f.EXTRA[shop-4]+" lernen   ·   gratis"
	var xx=x+351
	h.box(xx,y,829,419,CARD,EDGE,12)
	xx+=26
	h.text(xx,y+21,r[2],28,h.white,h.serif)
	h.text(xx+498,y+30,"%d Erz    /    %s"%[g.inv.ore_total(),Coins.short(g.s.coins)],17,h.gold,h.bold,false,267)
	h.text(xx,y+73,r[1],19,h.cyan,h.bold)
	h.para(xx,y+117,r[3],748,21,h.white,30)
	if shop==1:
		for i in 3:h.btn(xx+i*259,y+205,252,45,f.RINGS[i],"cx:ring:"+str(i),1 if f.ring==i else 0,16)
	elif shop>=4:
		h.text(xx,y+211,f.EXTRA[shop-4]+"   ·   Stufe "+str(d.get(shop,0))+" / 10",17,h.gold,h.bold)
		h.text(xx+351,y+211,"Wirkzeit   ·   %d s"%ceili(d.get("meal",0.)) if shop==4 else ("Angelegt" if d.get("beast",false) else "Noch kein Harnisch"),17,h.sub,h.bold)
	elif shop==3:h.text(xx,y+211,"Vorrat   ·   %d Anwendungen"%d.get("soul",0),17,h.gold,h.bold)
	h.line(xx,y+270,774,EDGE)
	h.text(xx,y+287,"Im Übungssaal ruht die Werkbank." if c.trial() else ("Erste Lektion kostenlos" if start else (reason if reason!="" else "Alle Kenntnisse vorhanden.")),16,h.sub,h.bold,false,765)
	var desk=g.inv.work.FUSION[shop]
	if not f.done(shop) and not g.inv.work.allowed(desk):
		g.inv.work.button(h,xx,y+339,404,54,desk)
	else:
		var afford=g.inv.ore_total()>=cost[0] and g.s.coins>=cost[1]
		h.btn(xx,y+339,404,54,label,"cx:craft" if not c.trial() and not f.done(shop) and (reason=="" or start) and afford else "",1 if afford and not f.done(shop) else 0,17)
	if r[5]>=0:h.btn(xx+415,y+339,218,54,c.name_of(r[5]),"cx:goto:"+str(r[5]),3,16)
	h.btn(xx+644,y+339,130,54,"Berufe","profession",0,16)
func sets(x,y):
	for i in 3:
		var v=c.state.sets[i]
		var xx=x+397*i
		var active=i==preset
		var hi=h.keyrect(xx,y,385,240,"cx:preset:"+str(i))
		h.box(xx,y,385,240,h.tint if hi or active else CARD,h.gold if active else EDGE,10)
		h.text(xx+20,y+18,"Set 0"+str(i+1),28,h.gold if active else h.white,h.serif)
		if v.is_empty():
			h.text(xx+20,y+95,"Freier Platz",20,h.sub,h.bold)
			continue
		for j in 2:
			var id=v.classes[j]
			if id<0:continue
			h.school.setup(h)
			h.school.emblem(Vector2(xx+42,y+91+54*j),id,.9)
			h.text(xx+77,y+79+54*j,c.BOOK[id][0]+"   ·   "+c.BOOK[id][5][v.paths[id]][0],17,h.white,h.bold,false,283)
		h.text(xx+20,y+192,"%d Künste   ·   %d passiv   ·   %d Reaktionen"%[36-v.slots.bars.count(-1),6-v.slots.passives.count(-1),3-v.slots.react.count(-1)],15,h.green,h.bold,false,347)
	h.text(x+1,y+263,"Mitgespeichert",18,h.gold,h.bold)
	h.para(x,y+294,"Klassen und gewählte Pfade, Q-Kunst, drei Leisten, Vertraute, Reaktionen, Entwicklungen, Berufsfächer, Kleidung und Ringe. Deine verteilten Talentpunkte, Stufen und gesammelten Gegenstände bleiben beim Wechsel erhalten.",1170,17,h.sub,24)
	h.btn(x,y+362,379,53,"Überschreiben bestätigen" if confirm=="save" else "Aktuelle Auswahl speichern","cx:save",2 if confirm=="save" else 1,17)
	h.btn(x+394,y+362,374,53,"Wechsel bestätigen" if confirm=="load" else "Set anlegen","cx:load" if not c.state.sets[preset].is_empty() else "",1 if confirm=="load" else 0,17)
	h.btn(x+785,y+362,395,53,"Zur Ausrüstung","pack",3,17)
func bindings(x,y):
	for i in 3:
		h.btn(x+i*188,y,179,42,["Leisten & Kampf","Bewegung & Welt","Menüs"][i],"cx:keypage:"+str(i),1 if i==keypage else 0,15)
	h.btn(x+894,y,286,42,"Wirklich zurücksetzen?" if confirm=="default" else "Standard wiederherstellen","cx:default",2 if confirm=="default" else 3,16)
	for i in 18:
		var n=i+18*keypage
		if n>=c.KEYS.size():break
		var xx=x+i%3*396
		var yy=y+60+int(i/3)*51
		h.box(xx,yy,384,46,CARD,EDGE,6)
		h.text(xx+12,yy+12,c.KEYS[n],16,h.white,h.bold,false,211)
		h.btn(xx+222,yy+4,156,38,"Taste drücken …" if capture==n else c.key_name(n),"cx:bind:"+str(n),1 if capture==n else 0,15)
	h.text(x,y+386,"Taste anklicken und neu belegen. Bei Doppelbelegung tauschen die Tasten. Esc und F11 bleiben reserviert.",16,h.sub,h.body,false,1176)
func footer(x,y):
	h.line(x,y-4,1180)
	var pos=x
	for i in 5:
		var width=[94,94,94,90,120][i]
		h.btn(pos,y+7,width,34,FOOT[i],"cx:foot:"+str(i),1 if i==foot else 0,14)
		pos+=width+6
	var tip="Unten einen Platz wählen, um die markierte Kunst einzusetzen." if tab==0 else "Klicke unten auf eine belegte Kunst, um sie anzusehen."
	h.text(pos+5,y+14,hint if hint!="" else tip,14,h.green if hint!="" else h.sub,h.bold,false,520)
	h.btn(x+1063,y+7,117,34,"Abbrechen" if removing else "Entfernen","cx:remove",2 if removing else 3,14)
	var total=[12,12,12,6,3][foot]
	var group="bars" if foot<3 else "passives" if foot==3 else "react"
	var w=1186./total
	var yy=y+50
	for i in total:
		var k=i+foot*12 if foot<3 else i
		var id=c.slot_set[group][k]
		var xx=x+w*i
		var over=h.keyrect(xx,yy,w-6,77,"cx:slot:"+str(i))
		h.box(xx,yy,w-6,77,h.tint if over else CARD,h.gold if (id==sid or pending==k and foot<3) else EDGE,8)
		var mid=xx+(w-6)*.5
		if foot<3:
			h.text(xx+9,yy+4,c.key_name(i),14,h.gold,h.bold,false,27)
			if id>=0:
				badge(Vector2(mid+4,yy+21),id,.9)
				compact_name(mid,yy+39,c.name_of(id),w-14)
			else:h.text(mid,yy+30,"+",22,h.muted,h.body,true)
		elif foot==3:
			if id>=0:badge(Vector2(mid,yy+23),id)
			h.text(mid,yy+43,c.name_of(id) if id>=0 else "Passiv "+str(i+1),16,h.white if id>=0 else h.muted,h.bold,true,w-18)
		else:
			h.text(mid,yy+7,c.name_of(id) if id>=0 else "Reaktion "+str(i+1),17,h.white if id>=0 else h.muted,h.bold,true,w-21)
			h.btn(xx+9,yy+35,47,35,"‹","cx:when:%d:-1"%i,3,18)
			h.text(mid,yy+42,c.TRIGGERS[c.slot_set.triggers[i]],16,h.gold,h.bold,true,w-131)
			h.btn(xx+w-61,yy+35,47,35,"›","cx:when:%d:1"%i,3,18)
func compact_name(mid,yy,name,width):
	if name.length()<=11:
		h.text(mid,yy+5,name,14,h.white,h.bold,true,width)
		return
	var base=name.length()/2
	var p=base
	var best=name.length()
	for i in range(3,name.length()-2):
		if name[i] in [" ","-"] and absi(i-base)<best:
			p=i+1
			best=absi(i-base)
	h.text(mid,yy,name.left(p).strip_edges(),13,h.white,h.bold,true,width)
	h.text(mid,yy+15,name.substr(p).strip_edges(),13,h.white,h.bold,true,width)
func hotbar(hud,compact):
	h=hud
	var x=h.cx-319 if compact else h.cx-307
	var y=h.H-124 if compact else h.H-179
	var w=40 if compact else 38
	var bar=c.slot_set.bar
	var glass=Color("08151ef2")
	var title=""
	h.box(x,y,636 if compact else 612,45,glass,h.edge,8)
	h.btn(x+4,y+4,107,37,"Grimoire "+c.key_name(13),"codex",3,13)
	for i in 12:
		var id=c.slot_set.bars[bar*12+i]
		var xx=x+113+w*i
		var hi=h.keyrect(xx,y+2,w,41,"cx:cast:"+str(id)+":"+str(i))
		if hi:
			h.box(xx,y+2,w-1,41,h.tint)
			title=(c.evo.title(id) if c.evo.active(id)>0 else c.name_of(id))+"   ·   "+str(c.cost(id))+" Mana" if id>=0 else "Fähigkeit wählen"
		if id>=0:
			var cd=c.cooldowns.get(id,0.)
			if cd>0.:h.text(xx+w*.5,y+2,str(ceili(cd)),15,h.sub,h.bold,true)
			else:badge(Vector2(xx+w*.5,y+15),id,.77)
		else:h.text(xx+w*.5,y+3,"·",17,h.muted,h.bold,true)
		h.text(xx+w*.5,y+27,c.key_name(i),12,h.gold,h.bold,true,w-3)
	h.btn(x+114+12*w,y+4,37,37,["I","II","III"][bar],"cx:next",3,16)
	var count=g.pacts.pack.size()
	if count>0 and not hud.touch:
		var friends=0
		for pet in g.pacts.pack:
			if pet.aura:friends+=1
		h.box(x-213 if not compact else x+644,y if compact else y-9,204,36,glass,h.edge,8)
		h.text(x+(746 if compact else -111),y+(10 if compact else 1),"Rufe  %d/12    ·    Vertraute  %d/6"%[count-friends,friends],14,h.sub,h.bold,true,191)
	if title!="" and g.msgtime<=0:
		h.box(h.cx-180,y-36,360,32,h.dark,h.edge,7)
		h.text(h.cx,y-30,title,15,h.white,h.bold,true,340)
