extends RefCounted
## One view of the existing grimoire. Lines show levels, not new prerequisites.
const Glyph=preload("res://tree_glyphs.gd")
const D=preload("res://class_book.gd")
const CANVAS=Color("091827")
const CARD=Color("102638")
const BORDER=Color("304d5e")
const DUST=Color("9fb9ca")
const AQUA=Color("76e3cd")
const SUN=Color("ffcf80")
const PEARL=Color("fff3dc")
const IRIS=Color("c5b2ff")
const MUTED=Color("7896ae")
const MODES=["Skillbaum","Suche","Lernplan","Fusionen","Evolution"]
const Shift=preload("res://evolution_ui.gd")
var preview=1
var last_art=-1
var last_form=1
const FILTER=["Alle","Lernbar","Gelernt","Favoriten","Fusionen"]
const ICONS=[Color("79dcff"),Color("94e6b2"),Color("ffa374"),Color("c8afff"),SUN,SUN]
const BANDS=[[14],[9,13],[5,12],[4,8,11],[2,3,7,10],[1,0,6]]
const LINES=[[0,1],[0,6],[1,2],[1,3],[6,7],[6,10],[2,4],[3,8],[7,8],[10,11],[4,5],[8,5],[8,12],[11,12],[5,9],[12,13],[9,14],[13,14]]
var g
var h
var b
var s
var cls
var mode=0
var pick=0
var branch=0
var sid=0
var typing=false
var query=""
var results=[]
var filter=0
var page=0
var confirm=false
var note=""
var points={}
var per_branch=[]
var last_count=-1

func reset(game):
	g=game
	h=g.hud
	b=g.codex
	s=g.study88
	cls=g.classes
	h.school.setup(h)
	mode=0
	preview=1
	last_art=-1
	sid=b.index(cls.slot(0),cls.selected(cls.slot(0)),0)
	select(sid)
	query=""
	filter=0
	typing=false
	results=[]
	page=0
	confirm=false
	last_count=-1
	note=""
func select(id):
	if not b.valid(id):return
	sid=id
	if id<b.SIZE:
		pick=b.base(id)
		branch=b.path(id)
	confirm=false
	note=""
func branch_at(a,j):
	if a not in range(16) or j not in range(7):return
	mode=0
	select(b.index(a,j,0))
func open_at(id):
	mode=0 if id<b.SIZE else 3
	select(id)
func refresh():
	results=s.list_for(query,filter)
	page=0
	if not results.is_empty():select(results[0])
func pages():return maxi(1,ceili(results.size()/7.))
func change_page(dir):
	page=posmod(page+dir,pages())
	if not results.is_empty():select(results[page*7])
func view_forms(id):
	if not b.valid(id):return
	select(id)
	mode=4
	preview=maxi(1,b.evo.active(sid))
func set_mode(m):
	mode=m
	if mode==0 and sid>=b.SIZE:branch_at(pick,branch)
	elif mode==1:
		refresh()
		typing=true
	elif mode==2 and not s.data.goals.is_empty():select(s.hint_target())
	elif mode==3 and sid<b.SIZE:select(s.by_skill.get(sid,[b.SIZE])[0])
	elif mode==4:view_forms(sid)
func back():
	if confirm:confirm=false;return
	if typing:typing=false;return
	if last_art!=-1:
		view_forms(last_art)
		preview=last_form
		last_art=-1
		return
	if mode==4:open_at(sid);return
	g.show_screen("")
func key(e):
	if e is InputEventMouseButton and e.pressed and mode==1 and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		change_page(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		return true
	if not e is InputEventKey or not e.pressed:return false
	if typing:
		if e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_TAB]:typing=false
		elif e.keycode==KEY_BACKSPACE:
			query=query.left(-1)
			refresh()
		elif e.unicode>=32 and e.unicode<0x250 and query.length()<36:
			query+=String.chr(e.unicode)
			refresh()
		return true
	if e.echo:return true
	if e.keycode==KEY_TAB:g.show_screen("")
	elif e.keycode==KEY_X:go_talents()
	elif e.keycode==b.state.keys[13]:go_book()
	elif e.keycode==KEY_K:h.action("skills")
	elif e.keycode==KEY_Z:h.action("profession")
	elif e.keycode==KEY_F and e.ctrl_pressed:set_mode(1)
	elif e.keycode in [KEY_UP,KEY_DOWN] and mode==4:preview=1+posmod(preview-1+(1 if e.keycode==KEY_DOWN else -1),4)
	elif e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN] and mode==1:change_page(1 if e.keycode==KEY_PAGEDOWN else -1)
	elif e.keycode in [KEY_LEFT,KEY_RIGHT] and mode==0:branch_at(pick,posmod(branch+(1 if e.keycode==KEY_RIGHT else -1),7))
	else:return false
	return true

func go_talents():
	h.school.enter(h)
	h.school.act("cl:pick:"+str(pick))
	h.school.act("cl:tree:"+str(branch))
func go_book():
	b.open()
	if sid>=b.SIZE and not b.usable(sid):
		b.ui.tab=2
		b.ui.fuse=sid-b.SIZE
	else:b.ui.show_skill(sid)
func act(id):
	var cmd=id.get_slice(":",1)
	var n=int(id.get_slice(":",2))
	var confirmed=confirm
	typing=false
	confirm=false
	note=""
	s.prune()
	if g.menu!="tree88":
		last_art=-1
		if cmd=="" and g.menu=="codex":open_at(b.ui.sid)
		elif cmd=="" and g.menu=="classes":branch_at(h.school.pick,h.school.j)
		g.show_screen("tree88")
	if cmd in ["branch","class","sub","node","mode","skill","forms","close"]:last_art=-1
	match cmd:
		"forms":view_forms(n)
		"peek":preview=clampi(n,1,4)
		"switch":
			if mode==4 and b.evo.supports(sid) and n in [0,preview] and b.evo.choose(sid,n):
				note="Beim nächsten Einsatz   ·   "+(b.evo.title(sid) if n else b.name_of(sid))
				g.snd("loot")
		"partner":
			if mode==4 and b.valid(n):
				last_art=sid
				last_form=preview
				open_at(n)
		"return":back()
		"branch":branch_at(n,int(id.get_slice(":",3)))
		"class":branch_at(n,cls.selected(n))
		"sub":branch_at(pick,n)
		"node":select(n)
		"skill":open_at(n)
		"mode":set_mode(n)
		"search":typing=true
		"clear":query="";typing=true;refresh()
		"filter":filter=n;refresh()
		"page":change_page(n)
		"favorite":
			if sid in b.state.favorite:b.state.favorite.erase(sid)
			else:b.state.favorite[sid]=true
			g.save_game()
			if mode==1 and filter==3:refresh()
		"target":
			var removing=sid in s.data.goals
			if s.toggle(sid):note="Vom Lernplan entfernt." if removing else "Lernziel vorgemerkt."
			else:note="Der Lernplan hat fünf Plätze."
		"parts":
			if s.plan_fusion(sid):note="Fehlende Künste im Lernplan vorgemerkt."
			else:note="Nicht genug Platz im Lernplan."
		"top":
			if s.prioritize(n):select(n)
		"element":
			if not confirmed:confirm=true
			elif s.root(sid):note="Klassenelement gelernt."
			else:note="Du brauchst einen freien Talentpunkt."
		"learn":
			if s.learn(sid):
				if mode==1 and filter==1:open_at(sid)
				elif mode==2:open_at(sid)
				note="Dauerhaft gelernt."
		"equip":
			if s.equip(sid):note="Eingesetzt   ·   "+s.equipped(sid)
			else:
				go_book()
				b.ui.hint="Wähle unten einen Platz, den du ersetzen möchtest."
		"talents":go_talents()
		"book":go_book()
		"dev":
			go_book()
			b.ui.tab=1
		"box":g.closet.open(3)
		"close":g.show_screen("")
	h.queue_redraw()

func button(x,y,w,ht,t,cmd,style=0,fs=16):
	h.btn(x,y,w,ht,t,("tree88:"+cmd if cmd!="" else ""),style,fs)
func txt(x,y,t,size=16,col=PEARL,w=0,bold=false):
	h.text(x,y,t,size,col,h.bold if bold else h.body,false,w)
func label(x,y,t,col=SUN,w=0):
	txt(x,y,t,13,col,w,true)
func mid(p,t,size,col,w=0):
	h.text(p.x,p.y,t,size,col,h.bold,true,w)
func ellipsis(text,w,fs):
	text=h.local814(text)
	if h.bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x<=w:return text
	while text.length()>3 and h.bold.get_string_size(text+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w:text=text.left(-1)
	return text+"…"
func learned_count():
	if last_count==b.state.known.size():return
	last_count=b.state.known.size()
	per_branch.clear()
	per_branch.resize(112)
	per_branch.fill(0)
	for id in b.state.known:
		if id<b.SIZE:per_branch[id/15]+=1
func emblem(p,index,col,k=1.):
	h.draw_circle(p,21*k,Color("071423"),true,-1,true)
	h.draw_arc(p,20*k,0,TAU,36,Color(col,.78),1.4,true)
	Glyph.draw(h,p,index,col,k)
func route_color(id):
	if b.in_book(id):return AQUA
	if s.learnable(id):return SUN
	if id in s.data.goals:return IRIS
	return MUTED
func status(id):
	if b.in_book(id):return "Gelernt"
	if s.learnable(id):return "Lernbar"
	if id>=b.SIZE:return "Zutaten fehlen"
	if id in s.data.goals:return "Lernziel"
	if s.need_root(id) and cls.training(b.base(id)).level>=b.PRICE[id%15]:return "Element fehlt"
	return "St. "+str(b.PRICE[id%15])

func draw(hud):
	h=hud
	s.prune()
	learned_count()
	var x=h.cx-590
	var y=h.cy-323
	h.box(x-23,y-17,1226,680,Color("071522fc"),h.edge,18,2)
	h.box(x-17,y-11,1214,668,Color.TRANSPARENT,Color("29414c"),14)
	h.text(x+2,y,"Freies Lernen",31,PEARL,h.serif)
	label(x+4,y+43,("ÜBUNGSSAAL   /   PROBE" if b.trial() else "%d / 1.688 GELERNT"%b.state.known.size()),AQUA if b.trial() else SUN)
	var at=x+226
	for i in 5:
		var w=[113,82,137,109,111][i]
		var over=h.keyrect(at,y+6,w,49,"tree88:mode:"+str(i))
		var lit=i==mode
		if lit or over:h.box(at,y+6,w,49,CARD,BORDER,8)
		mid(Vector2(at+w/2.,y+18),MODES[i]+("  ·  "+str(s.data.goals.size()) if i==2 else ""),16,SUN if lit else PEARL)
		if lit:h.box(at+12,y+53,w-24,3,SUN)
		at+=w+5
	button(x+813,y+8,137,45,"Talente   X","talents",3)
	button(x+958,y+8,154,45,"Grimoire   "+b.key_name(13),"book",3)
	button(x+1122,y+8,57,45,"×","close",0,23)
	h.line(x,y+70,1180,BORDER)
	var top=y+86
	draw_sidebar(x,top)
	var center=x+249
	match mode:
		0:draw_tree(center,top)
		1:draw_search(center,top)
		2:draw_plan(center,top)
		3:draw_fusions(center,top)
	if mode==4:Shift.draw(self,center,top)
	else:draw_details(x+858,top)
	h.line(x,y+600,1180,BORDER)
	var first=cls.slot(0)
	var other=cls.slot(1)
	txt(x+3,y+617,"1   "+cls.label(first),15,PEARL,205,true)
	txt(x+223,y+617,"2   "+cls.label(other),15,DUST,202,true)
	var target=s.study_target()
	var msg="Wähle ein Lernziel für eine weitere Klasse." if target<0 else "Selbststudium    ·    "+b.BOOK[b.base(target)][0]+"    +25 % EP"
	if b.trial():msg="Übungssaal   ·   Dein Lernplan pausiert."
	elif not s.data.goals.is_empty() and target<0:msg="Im Lernplan siehst du deine nächsten Schritte."
	if note!="":msg=note
	if last_art!=-1:button(x+439,y+607,475,39,"‹    Zurück zur Evolution von "+b.name_of(last_art),"return",3,15)
	else:txt(x+439,y+617,msg,15,AQUA if note!="" or target>=0 else DUST,479,true)
	h.btn(x+936,y+607,117,39,"Berufe   Z","profession",3,15)
	h.btn(x+1061,y+607,119,39,"Q-Kunst   K","skills",3,15)

func draw_sidebar(x,y):
	var hover=-1
	for i in 16:
		var xx=x+60*(i%4)
		var yy=y+30+43*(i/4)
		var over=h.keyrect(xx,yy,54,39,"tree88:class:"+str(i))
		if over:hover=i
		var col=h.school.color(i)
		h.box(xx,yy,54,39,Color("393527") if pick==i else (h.tint if over else CARD),SUN if pick==i else BORDER,8,2 if pick==i else 1)
		var p=Vector2(xx+27,yy+19)
		for stroke in h.school.SIGILS[i]:
			var ps=PackedVector2Array()
			for n in range(0,stroke.size(),2):ps.append(p+Vector2(stroke[n],stroke[n+1])*1.06)
			h.draw_polyline(ps,col,1.8,true)
		if cls.active(i):h.gem(xx+46,yy+8,4.2,SUN if cls.slot(0)==i else AQUA)
	txt(x+2,y, D.BOOK[hover if hover>=0 else pick][0],18,PEARL,168,true)
	label(x+179,y+3,"ST. "+str(cls.training(hover if hover>=0 else pick).level),DUST)
	label(x+2,y+214,"UNTERKLASSEN",DUST)
	for j in 7:
		var yy=y+240+38*j
		var row=D.BOOK[pick][5][j]
		var over=h.keyrect(x,yy,234,35,"tree88:sub:"+str(j))
		var chosen=branch==j
		h.box(x,yy,234,35,h.tint if chosen or over else Color("0d2130"),Color(SUN,.7) if chosen else Color.TRANSPARENT,7)
		h.gem(x+13,yy+17,5.6,g.battle.COLORS[row[1]].lerp(PEARL,.16))
		txt(x+27,yy+7,row[0],15,SUN if chosen else PEARL,152,chosen)
		var n=per_branch[pick*7+j]
		mid(Vector2(x+207,yy+9),"%d/15"%n,13,AQUA if n else MUTED)

func backdrop(x,y):
	h.box(x,y,594,500,CANVAS,BORDER,13)
	var center=Vector2(x+297,y+250)
	for j in 26:
		h.draw_circle(center,234.-j*8,Color(.18,.37,.57,.018),true,-1,true)
	for j in 134:
		var p=Vector2(x+16+posmod(j*481,558),y+46+posmod(j*j*67+j*13,407))
		h.draw_circle(p,1.45 if j%7==0 else .78,Color(DUST,.13+(j%5)*.064),true,-1,true)
	for r in [101,176,213]:
		h.draw_arc(center,r,0,TAU,120,Color(DUST,.115),1.,true)
	for i in 64:
		var vec=Vector2.UP.rotated(i*TAU/64.)
		h.draw_line(center+vec*208,center+vec*(200 if i%4==0 else 204),Color(SUN,.18),1.,true)

func draw_tree(x,y):
	backdrop(x,y)
	var start=b.index(pick,branch,0)
	var points_x=[[297],[187,407],[113,481],[105,297,489],[68,218,376,526],[113,297,481]]
	for z in BANDS.size():
		for j in BANDS[z].size():points[BANDS[z][j]]=Vector2(x+points_x[z][j],y+47+77*z)
	label(x+16,y+14,D.BOOK[pick][5][branch][0].to_upper(),SUN,200)
	txt(x+16,y+37,"Stufe "+str(cls.training(pick).level)+"   ·   "+str(cls.left(pick))+" TP frei",14,DUST,191)
	for pair in LINES:
		var a=points[pair[0]]
		var q=points[pair[1]]
		var v=(q-a).normalized()
		var col=Color(AQUA,.84) if b.in_book(start+pair[0]) and b.in_book(start+pair[1]) else Color("39556c")
		if sid-start in pair:col=Color(SUN,.72)
		h.draw_line(a+v*22,q-v*22,Color(col,.09),6.,true)
		h.draw_line(a+v*22,q-v*22,col,1.55,true)
		h.gem((a.x+q.x)/2.,(a.y+q.y)/2.,3,col)
	for i in 15:
		var id=start+i
		var p=points[i]
		var w=144 if i in BANDS[4] else 182
		var hover=h.keyrect(p.x-w/2.,p.y-28,w,71,"tree88:node:"+str(id))
		var active=sid==id
		var col=route_color(id)
		var luminous=col!=MUTED
		if active or hover or luminous:h.draw_circle(p,28,Color(SUN if active else col,.12),true,-1,true)
		if active or hover:
			h.draw_arc(p,25,0,TAU,46,SUN if active else PEARL,2.,true)
			for a in [0,PI]:h.gem(p.x+cos(a)*26,p.y,5,SUN)
		emblem(p,i,col if luminous else Color("9bb2c5"),1.03)
		if id in s.data.goals:h.gem(p.x-18,p.y-17,6,IRIS)
		var dot=p+Vector2(18,-16)
		h.draw_circle(dot,10,Color("122435"))
		h.draw_arc(dot,10,0,TAU,25,col,1.0,true)
		mid(dot-Vector2(0,7),"✓" if b.in_book(id) else str(b.PRICE[i]),12,col)
		var nm=b.name_of(id)
		var tw=minf(w-3,h.bold.get_string_size(h.local814(nm),HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+11)
		h.box(p.x-tw*.5,p.y+23,tw,21,CANVAS,Color.TRANSPARENT,5)
		mid(p+Vector2(0,24),ellipsis(nm,tw-6,13),14,PEARL if active else (col if luminous else DUST),tw-5)
	for i in 3:
		h.gem(x+440,y+19+i*21,5,[AQUA,SUN,IRIS][i])
		txt(x+453,y+10+i*21,["Gelernt","Lernbar","Lernziel"][i],13,[AQUA,SUN,IRIS][i],114,true)
	mid(Vector2(x+297,y+474),"Zahl = Klassenstufe   ·   Keine Pflichtreihenfolge",13,DUST,563)

func draw_search(x,y):
	var color=SUN if typing else BORDER
	h.box(x,y,541,45,CANVAS,color,9)
	h.keyrect(x,y,541,45,"tree88:search")
	txt(x+14,y+11,(query+("│" if typing else "")) if query!="" or typing else "Name, Klasse, Element oder Wirkung suchen …",17,PEARL if query!="" else DUST,512)
	button(x+548,y,46,45,"×","clear",3,22)
	for i in 5:button(x+i*120,y+53,114,34,FILTER[i],"filter:"+str(i),1 if filter==i else 0,14)
	for i in 7:
		var n=page*7+i
		if n>=results.size():break
		skill_row(x,y+98+51*i,results[n],594,46)
	if results.is_empty():
		mid(Vector2(x+297,y+204),"Keine Treffer",22,SUN)
		mid(Vector2(x+297,y+246),"Probiere „Feuer“, „Wolf“ oder eine andere Auswahl.",16,DUST,540)
	button(x,y+461,61,38,"‹","page:-1" if pages()>1 else "",3,22)
	mid(Vector2(x+297,y+471),"%d Treffer    ·    Seite %d von %d"%[results.size(),page+1,pages()],15,DUST)
	button(x+533,y+461,61,38,"›","page:1" if pages()>1 else "",3,22)

func skill_row(x,y,id,w,ht):
	var hover=h.keyrect(x,y,w,ht,"tree88:node:"+str(id))
	h.box(x,y,w,ht,h.tint if hover or id==sid else CARD,SUN if id==sid else BORDER,8)
	var col=route_color(id)
	emblem(Vector2(x+28,y+ht*.5),id%15 if id<b.SIZE else 15,col,.82)
	txt(x+56,y+ht*.5-21,b.name_of(id),16,PEARL,w-188,true)
	txt(x+56,y+ht*.5+1,b.source(id) if id<b.SIZE else fusion_title(id),14,DUST,w-180)
	mid(Vector2(x+w-66,y+ht*.5-9),status(id),14,col,116)
func fusion_title(id):
	var i=id-b.SIZE
	return b.forge.ingredient(i,1)+"  +  "+b.forge.ingredient(i,2)
func draw_fusions(x,y):
	label(x,y+2,"KLASSEN VERBINDEN")
	txt(x,y+27,"Beide Zutaten bleiben nach dem Verbinden erhalten.",16,DUST,580)
	for i in 8:skill_row(x,y+64+i*55,b.SIZE+i,594,50)
func draw_plan(x,y):
	var target=s.study_target()
	label(x,y+3,"DEINE NÄCHSTEN KÜNSTE    /    %d VON 5"%s.data.goals.size())
	txt(x,y+28,"Die erste passende Klasse außerhalb deines Duos erhält 25 % Zusatz-EP.",15,DUST,592)
	for i in 5:
		var yy=y+62+i*71
		if i>=s.data.goals.size():
			var hover=h.keyrect(x,yy,594,63,"tree88:mode:1")
			h.box(x,yy,594,63,h.tint if hover else CANVAS,BORDER,8)
			mid(Vector2(x+297,yy+22),"+   Kunst suchen",15,DUST)
			continue
		var id=s.data.goals[i]
		var a=b.base(id)
		var t=cls.training(a)
		var over=h.keyrect(x,yy,479,63,"tree88:node:"+str(id))
		h.box(x,yy,594,63,h.tint if over or id==sid else CARD,SUN if id==sid else BORDER,8)
		mid(Vector2(x+24,yy+19),str(i+1),18,SUN)
		emblem(Vector2(x+64,yy+31),id%15,route_color(id),.86)
		txt(x+97,yy+8,b.name_of(id),16,PEARL,230,true)
		var msg="Lernbar" if s.learnable(id) else ("+25 % EP" if id==target else ("Aktiv" if cls.active(a) else "Wartet"))
		txt(x+347,yy+10,msg,14,AQUA if id==target or s.learnable(id) else DUST,125,true)
		var status="St. %d"%t.level
		if t.level<b.PRICE[id%15]:status+=" / %d"%b.PRICE[id%15]
		elif s.need_root(id):status+=" / 16 oder TP"
		txt(x+97,yy+34,D.BOOK[a][0]+"   ·   "+status,14,DUST,229)
		h.bar(x+347,yy+41,112,5,s.progress(id),route_color(id))
		button(x+484,yy+11,97,40,"Zuerst" if i else "Priorität","top:"+str(id) if i and not b.trial() else "",3,14)
	h.para(x+2,y+426,"Haupt- und Nebenklasse sammeln weiter ihre eigenen EP. Sobald du eine Kunst lernen kannst, rückt das nächste Ziel nach. Talentpunkte vergibst du selbst.",589,16,DUST,22)

func draw_details(x,y):
	h.box(x,y,322,503,CARD,BORDER,12)
	var id=sid
	if (mode==1 and results.is_empty()) or (mode==2 and s.data.goals.is_empty()):
		emblem(Vector2(x+161,y+130),14,SUN,1.6)
		mid(Vector2(x+161,y+198),"Deine freie Lehre",21,PEARL)
		h.para(x+24,y+245,"Suche eine Kunst und wähle „Als Lernziel“. Du kannst jede Klasse studieren und deine aktuelle Ausrüstung behalten.",270,16,DUST,23)
		button(x+17,y+435,288,49,"Zum Skillbaum","mode:0",1)
		return
	var f=id>=b.SIZE
	var learned=b.in_book(id)
	var k=b.kind(id)
	var r=b.rows[id]
	var tint=ICONS[k]
	var elem=g.battle.SK[1][r.element][0]
	var t=cls.training(pick)
	emblem(Vector2(x+38,y+38),id%15 if not f else 15,tint,1.17)
	label(x+75,y+17,b.KINDS[k].to_upper()+"   /   "+elem.to_upper(),tint,191)
	txt(x+75,y+38,r.tag,15,DUST,171,true)
	var fav=id in b.state.favorite
	button(x+265,y+17,42,40,"★" if fav else "☆","favorite",1 if fav else 3,21)
	h.text(x+17,y+78,b.name_of(id),24,PEARL,h.serif,false,289)
	txt(x+17,y+117,"Passiv · im Passivplatz aktiv" if k==1 else ("%d Mana   ·   %s s Abklingzeit"%[b.cost(id),String.num(b.delay(id),1).trim_suffix(".0").replace(".",",")]),15,AQUA,289,true)
	h.line(x+17,y+149,288,BORDER)
	h.para(x+17,y+162,r.desc,288,15,PEARL,19)
	h.line(x+17,y+273,288,BORDER)
	if b.trial():
		label(x+17,y+292,"ÜBUNGSSAAL",AQUA)
		h.para(x+17,y+321,"Du kannst alle Künste testen. Der Lernplan und die echte Leiste bleiben unverändert.",290,15,DUST,21)
		button(x+16,y+392,290,43,"Im Grimoire ansehen","book",3)
		button(x+16,y+445,290,43,"Zur Probe einsetzen","equip",1)
	elif learned:
		label(x+17,y+290,"KUNSTSTUFE   %d / 100"%b.level(id),AQUA)
		h.bar(x+17,y+317,288,6,b.level(id)*.01,AQUA)
		var where=s.equipped(id)
		txt(x+17,y+336,"Frei kombinierbar" if where=="" else where,16,PEARL,285,true)
		if b.evo.supports(id):
			var form=b.evo.title(id)
			button(x+16,y+386,157,43,form if form!="" else "Evolution  ·  "+str(b.evo.count_ready(id))+"/4","forms:"+str(id),3,14)
			if id in s.by_skill:button(x+181,y+386,125,43,"Fusion","skill:"+str(s.by_skill[id][0]),3,15)
			else:button(x+181,y+386,125,43,"Entwicklung","dev",3,14)
		else:button(x+16,y+386,290,43,"Entwicklung","dev",3)
		button(x+16,y+440,290,46,"Auf freien Platz legen" if where=="" else "Leiste bearbeiten","equip" if where=="" else "book",1)
	elif f:
		label(x+17,y+287,"ZUTATEN WÄHLEN",SUN)
		for j in [1,2]:
			var z=id-b.SIZE
			var ingredient=b.forge.LIST[z][j]
			button(x+16,y+272+42*j,290,37,("✓   " if b.forge.has_part(z,j) else "›   ")+b.forge.ingredient(z,j),"skill:"+str(ingredient) if ingredient>=0 else "box",3,15)
		var ok=s.learnable(id)
		if ok:button(x+16,y+439,290,47,"Verbinden","learn",1)
		else:
			var parts=s.missing_parts(id)
			if not parts.is_empty():
				var fits=parts.size()+s.data.goals.size()<=s.LIMIT
				var caption="Kunst vormerken" if parts.size()==1 else "Beide Künste vormerken"
				button(x+16,y+439,290,47,caption if fits else "Zu wenig freie Lernplätze","parts" if fits else "",1 if fits else 0)
			elif -1 in b.forge.LIST[id-b.SIZE] and g.s.box_lv<1:button(x+16,y+439,290,47,"Zur Itembox","box",3)
			else:button(x+16,y+439,290,47,"Lernplan öffnen","mode:2",3)
	else:
		var root=s.need_root(id) and b.PRICE[id%15]<16
		var required=b.PRICE[id%15]
		var now=s.learnable(id)
		var gap=maxi(0,required-t.level)
		txt(x+17,y+286,D.BOOK[b.base(id)][0]+"   ·   Stufe "+str(t.level),16,PEARL,287,true)
		var msg="Jetzt kostenlos erlernbar." if now else ("Ab Stufe %d."%required if gap else "Stufe erreicht.")
		if root:msg+=" Lerne das Element für 1 TP oder erreiche Klassenstufe 16."
		elif not now:msg+=" Noch %d Klassen-EP bis zum Ziel."%(s.xp_at(required)-s.xp_at(t.level)-t.xp)
		h.para(x+17,y+312,msg,289,15,AQUA if now else DUST,19)
		if not confirm:
			var marked=id in s.data.goals
			if not now or marked:button(x+16,y+386,290,42,"Vom Lernplan nehmen" if marked else "+   Als Lernziel","target",3)
			elif id in s.by_skill:
				var dest=s.by_skill[id][0]
				button(x+16,y+386,290,42,"Fusion   ·   "+b.name_of(dest),"skill:"+str(dest),3,15)
			else:button(x+16,y+386,290,42,"Im Grimoire ansehen","book",3)
		else:button(x+16,y+386,290,42,"Abbrechen","cancel",3)
		if now:button(x+16,y+440,290,46,"Dauerhaft lernen","learn",1)
		elif root and cls.left(pick)>0:
			button(x+16,y+440,290,46,"1 TP jetzt ausgeben?" if confirm else "Element öffnen   ·   1 TP","element",1)
		else:button(x+16,y+440,290,46,"Talente ansehen","talents",3)

func tracker(hud):
	if not g or g.room!="" or g.saga.toxic>0. or g.moped.riding():return
	var id=s.hint_target()
	if id<0:return
	var compact=g.s.compact and not hud.touch
	var x=22 if compact else 28
	var y=209 if compact and g.track.begins_with("citizen") else (185 if compact else 246)
	var ready=s.learnable(id)
	var col=SUN if ready else AQUA
	var hover=hud.keyrect(x,y,275,50,"tree88:skill:"+str(id))
	hud.box(x,y,275,50,hud.tint if hover else Color("08151ee8"),BORDER,9)
	hud.gem(x+17,y+22,6,col)
	hud.text(x+32,y+7,("Lernbar" if ready else "Ziel")+"   ·   "+b.name_of(id),15,col,hud.bold,false,232)
	hud.bar(x+32,y+33,225,5,s.progress(id),col)
