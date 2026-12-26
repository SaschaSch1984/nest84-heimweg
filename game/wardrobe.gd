extends RefCounted
const Coins=preload("res://coins810.gd")
var g
var h
var a
var tab=0
var item=0
var page=0
var finger=1
var job=0
var vault="box"
var reading=false
var editing=false
var draft=""
var family=""
var note=""
var model=false
var spin=-.34
var workshop=preload("res://arsenal/workshop.gd").new()
const TABS=["Ausrüstung","Gepäck","Ringe","Itembox","Werkstatt","Atelier","Waffenkammer"]
const FINGER=["Daumen","Zeigefinger","Mittelfinger","Ringfinger","Kleiner Finger"]
func init_save():
	h=g.hud
	a=g.inv
	workshop.setup(g)
	item=g.s.worn.get("weapon",0)
	tab=0
	finger=1
	job=0
	spin=-.34
	editing=false
	note=""
	family=""
	vault="box"
func show_doll():
	if not is_instance_valid(h.preview):h.show_doll()
	if h.doll.has_method("outfit"):h.doll.outfit(a.config())
	h.doll.rotation.y=PI+spin
	h.preview.get_child(0).fov=41.
	h.preview.render_target_update_mode=SubViewport.UPDATE_ONCE
func open(i=0,storage="box"):
	g.show_screen("pack")
	note=""
	tab=i
	page=0
	reading=false
	editing=false
	vault=storage
	family=""
	select_first()
func open_custom():
	open(6)
	workshop.reset()
	workshop.custom_only=true
	workshop.rebuild(self)
func select_first():
	page=0
	if tab==6:
		workshop.enter(self)
	elif tab==0:
		item=g.s.worn.get("weapon",0)
		show_doll()
	elif tab==5:
		if item<0 or item not in g.s.bag_items or a.ITEMS[item][4] not in a.SLOTS:item=g.s.worn.get("weapon",0)
	else:
		var list=choices()
		item=list[0] if not list.is_empty() else -1
func choices():
	var out=[]
	if tab==6:return workshop.rows
	if tab==4:return a.recipes(job)
	if tab==3 and reading:
		if vault=="chest_items" and not a.home_access() or vault=="vault" and not g.company.buddy_access():return []
		out=g.s[vault].keys()
		if vault=="box" and g.s.box_lv>=10:out.sort()
		return out
	for k in g.s.bag_items:
		var slot=a.ITEMS[k][4]
		if tab==2 and slot!="ring" or tab==1 and family!="" and slot!=family:continue
		if tab==3 and a.freeqty(k)==0:continue
		if tab==5 and slot not in a.SLOTS:continue
		out.append(k)
	return out
func act(id):
	var s=g.s
	var verb=id.get_slice(":",1)
	var arg=id.get_slice(":",2)
	var n=int(arg)
	if editing and verb!="finish":editing=false
	if g.menu!="pack" and verb=="tab":
		open(n)
		return
	note=""
	match verb:
		"ars":
			if tab==6:workshop.act(self,id)
			return
		"inspect":
			if item>=a.arsenal.start:
				tab=6
				workshop.enter(self,item)
			return
		"tab":
			open(n)
			return
		"slot":
			tab=1
			family=arg
			page=0
			select_first()
		"all":
			family=""
			page=0
			select_first()
		"item":item=n
		"page":
			page=n
			var list=choices()
			if list.size()>page*per_page():item=list[page*per_page()]
		"wear":
			if item<0:return
			var k=a.ITEMS[item][4]
			if k=="ring":
				var next=item
				open(2)
				item=next
				page=choices().find(item)/per_page()
				return
			if k=="food":note=a.use_food(item)
			elif a.worn(item)>0:note=a.remove(item)
			else:note=a.equip(item)
			if not item in choices():select_first()
		"helm":
			s.shown=not s.shown
			a.dress()
			show_doll()
		"turn":
			spin+=n*PI/3.
			show_doll()
		"set":
			note=a.preset(n,id.get_slice(":",3)=="save")
			if tab==0:show_doll()
		"finger":finger=n
		"ring":
			if item>=0:note=a.ring(item,finger)
		"fill":
			var count=0
			for i in 10:
				for j in 3:
					for k in choices():
						if a.ITEMS[k][7]==1 and a.freeqty(k)>0 and a.width(i)<3:
							s.rings[i].append(k)
							count+=1
							break
			a.dress()
			note="%d schmale Ringe angelegt."%count
		"take":note=a.unring(finger,n)
		"clear":
			var old=s.rings.duplicate(true)
			for j in 10:s.rings[j]=[]
			if a.carried()>a.capacity():
				s.rings=old
				note="Für alle Ringe zusammen reicht der Platz nicht."
			else:
				a.dress()
				note="Alle Ringe abgelegt."
		"vault":
			vault=arg
			reading=false
			page=0
			select_first()
		"dir":
			reading=not reading
			page=0
			select_first()
		"move":
			if item>=0:
				note=a.transfer(item,vault,not reading,n==1)
				if not item in choices():select_first()
		"ore":note=a.send_ore()
		"study":note=a.study()
		"auto":s.box_auto=not s.box_auto
		"job":
			job=n
			page=0
			select_first()
		"craft":
			if item>=0:note=a.craft(item)
		"train":note=a.practice(job)
		"adjust":
			tab=5
			page=0
			if item not in choices():select_first()
			page=maxi(0,choices().find(item)/per_page())
		"repair","improve","dye","enchant":note=a.modify(item,verb,n)
		"name":
			editing=true
			draft=""
		"finish":
			if editing:
				if draft.strip_edges()!="":s.aliases[item]=draft.strip_edges().left(20)
				else:s.aliases.erase(item)
			editing=false
			note="Name gespeichert."
	g.save_game()
func type_key(e):
	if tab==6:
		workshop.type_key(self,e)
		return
	if e.keycode==KEY_ESCAPE:editing=false
	elif e.keycode==KEY_ENTER or e.keycode==KEY_KP_ENTER:act("i:finish")
	elif e.keycode==KEY_BACKSPACE:draft=draft.left(-1)
	elif e.unicode>=32 and e.unicode<0x250 and draft.length()<20 and not e.ctrl_pressed:draft+=String.chr(e.unicode)
func per_page():return workshop.PER_PAGE if tab==6 else 6 if tab==2 else 7
func draw():
	var s=g.s
	var p=h.pane("Waffenkammer" if tab==6 else "Reisegepäck","%d / %d Plätze   ·   %d Erz   ·   %d Tränke   ·   Itembox Stufe %d"%[a.carried(),a.capacity(),s.metal,s.pots,s.box_lv])
	h.purse.button(h,p,s.coins)
	for j in TABS.size():h.btn(p.x+150*j,p.y-4,162 if j==6 else 144,44,TABS[j],"i:tab:"+str(j),1 if tab==j else 0,17)
	p.y+=53
	match tab:
		0:outfit(p)
		1:bag(p)
		2:jewels(p)
		3:storage(p)
		4:crafting(p)
		5:atelier(p)
		6:workshop.draw(self,p)
	if note!="":
		h.box(p.x,p.y+405,1061,34,h.ink,h.edge,8)
		h.text(p.x+530,p.y+411,note,17,h.gold,h.bold,true,1020)
func outfit(p):
	var s=g.s
	var x=p.x
	var y=p.y
	h.box(x+346,y,370,333,h.panel,h.edge,12)
	for i in 3:h.draw_arc(Vector2(x+531,y+167),150-i*12,0,TAU,82,Color(h.gold,.20-i*.05),1.5,true)
	if is_instance_valid(h.preview):h.draw_texture_rect(h.preview.get_texture(),Rect2(x+387,y-8,287,350),false)
	h.btn(x+359,y+272,53,46,"‹","i:turn:-1",3,24)
	h.btn(x+650,y+272,53,46,"›","i:turn:1",3,24)
	for i in 15:
		var xx=x if i<8 else x+731
		var yy=y+42*(i%8)
		var k=a.SLOTS[i]
		var id=s.worn.get(k,-1)
		var hover=h.keyrect(xx,yy,331,38,"i:slot:"+k)
		h.box(xx,yy,331,38,h.tint if hover else h.panel,Color.TRANSPARENT,6)
		var has_icon=id>=a.arsenal.start
		if has_icon:a.arsenal.draw_icon(h,id,Vector2(xx+18,yy+19),34)
		h.text(xx+(38 if has_icon else 11),yy+9,a.SLOTNAMES[i],15,h.muted,h.bold,false,88 if has_icon else 99)
		row_label(id,xx+132,yy,189,a.COLORS[a.ITEMS[id][1]] if id>=0 else h.muted)
	h.btn(x+731,y+294,331,38,"Helm "+("ausblenden" if s.shown else "einblenden"),"i:helm",3,16)
	h.text(x,y+345,"Angriff +%d   ·   Schutz %d %%   ·   Magie +%d %%   ·   Leben %d   ·   Mana %d"%[a.bonus(),mini(a.total.guard,75),a.total.magic,g.maxhp(),g.maxmp()],16,h.cyan,h.bold,false,840)
	h.btn(x+885,y+338,177,30,"Berufe","profession",3,15)
	for j in 3:
		h.btn(x+j*353,y+373,160,32,"Set %d speichern"%(j+1),"i:set:"+str(j)+":save",3,15)
		h.btn(x+j*353+166,y+373,176,32,"Set %d anlegen"%(j+1),"i:set:"+str(j)+":load",0,15)
func row_label(id,x,y,width,color):
	if a.arsenal.is_variant(id):
		var d=a.arsenal.get_item(id)
		var design=g.s.aliases.get(id,d.design)
		h.text(x,y+2,fit_label(design,width),14,color,h.bold,false,width)
		h.text(x,y+20,d.material,13,h.cyan,h.body,false,width)
	else:h.text(x,y+9,short_label(id,width) if id>=0 else "—",17,color,h.bold,false,width)

func short_label(id,width):
	var label=a.label(id)
	if a.arsenal.is_variant(id) and not id in g.s.aliases:
		var d=a.arsenal.get_item(id)
		if " · " in d.design:label=d.design.get_slice(" · ",1)+" · "+d.material
	return fit_label(label,width)

func fit_label(label,width):
	if h.bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<=width:return label
	while label.length()>1 and h.bold.get_string_size(label+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>width:
		label=label.left(-1)
	return label+"…"

func icon(i,p,c,scale=1.):
	if i>=a.arsenal.start:
		a.arsenal.draw_icon(h,i,p,54*scale)
		return
	var k=a.ITEMS[i][4]
	if k in ["weapon","armor"]:
		h.itemicon(i,p,c,scale)
		return
	if k=="food":
		h.icon("potion",p,c,scale)
		return
	h.draw_set_transform(p,0.,Vector2.ONE*scale)
	var shape=[]
	match k:
		"ring","necklace":
			h.draw_arc(Vector2(0,3),15,0,TAU,36,c,2.+a.ITEMS[i][7],true)
			h.gem(0,-12,7,c)
			h.gem(0,-12,4,h.white)
		"head":
			h.draw_arc(Vector2.ZERO,17,PI,TAU,26,c,5,true)
			for l in [-1,1]:
				h.draw_line(Vector2(l*17,-1),Vector2(l*13,15),c,5,true)
				h.draw_line(Vector2(l*4,-1),Vector2(l*12,-2),c,3,true)
			h.draw_line(Vector2(0,-15),Vector2(0,8),c,4,true)
		"legs":shape=[-15,-19,15,-19,18,19,4,19,0,-1,-4,19,-18,19]
		"pack","pouch":
			h.draw_arc(Vector2(0,-11),7,PI,TAU,16,c,4,true)
			h.box(-16,-12,32,31,c.darkened(.5),c,6,2)
			h.draw_line(Vector2(-15,0),Vector2(15,0),c,3)
			h.gem(0,1,6,c)
		"boots":shape=[-16,-21,1,-21,3,3,18,9,18,16,-14,16]
		"offhand":shape=[-17,-14,0,-20,17,-14,16,6,0,21,-16,6]
		"quiver":shape=[-17,14,2,-17,16,-9,-3,21]
		"belt":shape=[-21,-9,21,-9,21,9,-21,9]
		"gloves","shoulder":shape=[-18,-7,0,-20,18,-7,8,17,-8,17]
		"tool":shape=[-3,20,3,20,3,-7,17,-7,17,-20,-17,-20,-17,-7,-3,-7]
		_:shape=[-20,17,-9,-18,9,-18,20,17,0,12]
	if not shape.is_empty():
		var pts=PackedVector2Array()
		for j in range(0,shape.size(),2):pts.append(Vector2(shape[j],shape[j+1]))
		h.draw_colored_polygon(pts,c.darkened(.36))
		pts.append(pts[0])
		h.draw_polyline(pts,c,2.4,true)
		h.gem(0,-4,5,c)
	h.draw_set_transform(Vector2.ZERO)
func list_items(p,w):
	var list=choices()
	var x=p.x
	var y=p.y
	var n=per_page()
	var pages=maxi(1,ceili(float(list.size())/n))
	page=clampi(page,0,pages-1)
	if list.is_empty():
		h.text(x+15,y+50,"Keine Stücke in dieser Auswahl.",18,h.sub)
		return
	for j in range(page*n,mini(list.size(),(page+1)*n)):
		var id=list[j]
		var yy=y+(j%n)*42
		var col=a.COLORS[a.ITEMS[id][1]]
		var over=h.keyrect(x,yy,w,39,"i:item:"+str(id))
		h.box(x,yy,w,39,h.tint if over or id==item else h.panel,h.gold if item==id else Color.TRANSPARENT,7)
		icon(id,Vector2(x+23,yy+20),col,.63)
		row_label(id,x+46,yy,w-138,col)
		var num=a.qty(id)
		var active=a.worn(id)
		var info=("×%d"%num if num>1 else "") if not active else ("An" if num==1 else "%d / %d"%[active,num])
		if tab==1 and a.locked(id):info="Gesperrt"
		if tab==4:info="Besitz %d"%a.have(id)
		if tab==3:info="×%d"%(g.s[vault].get(id,0) if reading else a.freeqty(id))
		h.text(x+w-45,yy+10,info,15,h.green if active else h.sub,h.bold,true,84)
	if pages>1:
		h.btn(x,y+n*42+4,72,35,"‹","i:page:"+str(posmod(page-1,pages)),3,21)
		h.text(x+w/2.,y+n*42+11,"Seite %d / %d"%[page+1,pages],16,h.sub,h.bold,true)
		h.btn(x+w-72,y+n*42+4,72,35,"›","i:page:"+str((page+1)%pages),3,21)
func detail(p,w):
	if item<0:return
	var x=p.x
	var y=p.y
	var row=a.ITEMS[item]
	var col=a.COLORS[row[1]]
	icon(item,p+Vector2(42,41),col,1.56)
	h.text(x+97,y+5,a.label(item),26,col,h.serif,false,w-97)
	h.text(x+97,y+48,a.RARITY[row[1]]+"   ·   "+a.describe(item),17,h.white,h.bold,false,w-97)
	h.line(x,y+92,w)
	h.para(x,y+113,row[3],w,18,h.sub,24)
func bag(p):
	var x=p.x
	var y=p.y
	var title="Alle Gegenstände" if family=="" else a.SLOTNAMES[a.SLOTS.find(family)]
	h.text(x,y+5,title,20,h.gold,h.bold)
	h.btn(x+286,y,145,35,"Alles zeigen","i:all",3,16)
	list_items(p+Vector2(0,49),431)
	x+=465
	if item<0:
		h.para(x,y+75,"Hier hast du noch kein Stück. In der Werkstatt kannst du dir eigene Ausrüstung herstellen.",550,21,h.sub)
		h.btn(x,y+230,544,53,"Zur Werkstatt","i:tab:4",1)
		return
	detail(Vector2(x,y+8),583)
	var r=a.ITEMS[item]
	if r[4] in a.SLOTS or item>=a.arsenal.start:
		h.text(x,y+198,"Zustand %d / 100   ·   Verbesserung +%d"%( [g.s.tough.get(item,100),g.s.upgrades.get(item,0)] ),18,h.cyan,h.bold)
		if item in g.s.enchanted:h.text(x,y+235,["Glut   +4 Angriff","Frost   +5 % Magie","Blüte   +12 Leben"][g.s.enchanted[item]],17,h.gold,h.bold)
	var action="Ablegen" if a.worn(item) else "Anlegen"
	if r[4]=="ring":action="Finger wählen"
	if r[4]=="food":action="Verwenden"
	if a.locked(item):h.btn(x,y+280,283,50,"Freundschaft nötig","",3,17)
	elif item in [0,6] and a.worn(item):h.btn(x,y+280,283,50,"Grundausrüstung","",3,17)
	elif r[4]!="tool":h.btn(x,y+280,283,50,action,"i:wear",1,19)
	if item>=a.arsenal.start:h.btn(x+298,y+280,282,50,"Waffenkammer","i:inspect",0,18)
	elif r[4] in a.SLOTS:h.btn(x+298,y+280,282,50,"Bearbeiten","i:adjust",0,18)
	h.btn(x,y+343,580,46,"Zur Figur","i:tab:0",3,17)

func jewels(p):
	var x=p.x
	var y=p.y
	var s=g.s
	h.text(x,y+3,"Deine Ringe",21,h.gold,h.bold)
	list_items(Vector2(x,y+44),332)
	h.btn(x,y+349,332,45,"Schmale Ringe einpassen","i:fill",3,16)
	x+=354
	var count=0
	for j in 10:count+=s.rings[j].size()
	h.text(x+352,y,"Linke Hand      ·      %d angelegt      ·      Rechte Hand"%count,18,h.gold,h.bold,true)
	for j in 10:
		var hand=j/5
		var ix=(4-j%5) if hand==0 else j%5
		var px=x+ix*67+hand*366
		var top=y+[84,33,19,43,69][j%5]+21
		var over=h.keyrect(px,y+32,63,156,"i:finger:"+str(j))
		var c=h.gold if j==finger else (h.white if over else h.muted)
		h.box(px,top,61,y+187-top,h.tint if j==finger or over else h.panel,c,21,2 if j==finger else 1)
		var ky=0
		for id in s.rings[j]:
			var w=a.ITEMS[id][7]
			var k=y+160-ky*22-(w-1)*22
			h.box(px+5,k,51,18+22*(w-1),a.COLORS[a.ITEMS[id][1]].darkened(.39),a.COLORS[a.ITEMS[id][1]],6,2)
			var col={"life":Color("ff808d"),"mana":Color("69caff"),"attack":Color("ffce59"),"magic":Color("c49eff"),"guard":Color("93e99d"),"speed":Color("2be7e3")}.get(a.ITEMS[id][6],h.white)
			h.gem(px+30,k+9+11*(w-1),9,h.ink)
			h.gem(px+30,k+9+11*(w-1),7,col)
			ky+=w
		for l in range(ky,3):h.box(px+6,y+160-l*22,49,17,h.ink,Color(h.sub,.22),5)
		h.text(px+31,y+193,["Da","Ze","Mi","Ri","Kl"][j%5],15,c,h.bold,true)
		if a.width(j)<3:h.text(px+31,top+3,str(3-a.width(j)),14,c,h.bold,true)
	h.text(x,y+223,("Links" if finger<5 else "Rechts")+"   ·   "+FINGER[finger%5]+"   ·   %d von 3 frei"%(3-a.width(finger)),18,h.cyan,h.bold)
	h.btn(x+506,y+215,194,37,"Alle ablegen","i:clear",3,16)
	for j in s.rings[finger].size():
		var id=s.rings[finger][j]
		h.btn(x+j*235,y+264,228,41,"×  "+short_label(id,188),"i:take:"+str(j),0,15)
	if item>=0:
		h.text(x,y+322,a.label(item)+"   ·   "+a.describe(item),17,h.white,h.bold,false,680)
		h.btn(x,y+352,475 if item>=a.arsenal.start else 700,44,"An diesem Finger anlegen   ·   %d im Gepäck"%a.freeqty(item),"i:ring",1,17)
		if item>=a.arsenal.start:h.btn(x+485,y+352,215,44,"Waffenkammer","i:inspect",0,16)
func storage(p):
	var x=p.x
	var y=p.y
	var s=g.s
	for i in 3:
		var k=["box","chest_items","vault"][i]
		h.btn(x+i*151,y,146,36,["Itembox","Gildendepot","Gefährte"][i],"i:vault:"+k,1 if k==vault else 0,15)
	list_items(p+Vector2(0,51),448)
	x+=478
	var lvl=s.box_lv
	var ok=true
	if vault=="box":
		h.text(x,y+4,("Itembox   ·   Stufe %d"%lvl) if lvl else "Die erste Raumfalte",24,h.gold,h.serif)
		h.text(x+480,y+42,"%d / %s Plätze"%[a.boxused(),"∞" if lvl==100 else str(a.boxsize())],16,h.cyan,h.bold,true,160)
		h.bar(x,y+47,359,9,float(s.box_xp)/a.xp_need() if lvl<100 else 1.,h.cyan)
		var next=0
		for key in a.BOX:
			if key>lvl:
				next=key
				break
		var label="Nächster Schritt   ·   %d   %s"%( [next,a.POWERS[next]] ) if next>0 else "Raumkunst vollendet."
		h.text(x,y+79,label,16,h.sub,h.bold,false,566)
		h.btn(x,y+112,270,42,"Erlernen   ·   kostenlos" if not lvl else "Studieren   ·   1 LP (%d)"%s.lp,"i:study",3,16)
		if lvl>=40:h.btn(x+281,y+112,285,42,"Beute einlagern   ·   "+("An" if s.box_auto else "Aus"),"i:auto",0,16)
		if lvl>=60:
			h.btn(x,y+161,270,35,("%d Erz zurückholen"%s.reserve if s.reserve else "Erz einlagern"),"i:ore",3,15)
			if lvl>=90:h.btn(x+281,y+161,285,35,"Taschendimension" if lvl==100 else "Lagerraum betreten","p:pocket",3,16)
			else:h.text(x+285,y+168,"Werkstatt nutzt die Reserve.",15,h.sub)
		else:h.text(x,y+172,"Neue Funde, Abenteuer und Handwerk trainieren die Box.",16,h.sub,h.body,false,566)
		if not lvl:ok=false
	elif vault=="chest_items":
		ok=a.home_access()
		h.text(x,y+5,"Gildendepot   ·   %d Stapel"%s.chest_items.size(),23,h.gold,h.serif)
		h.para(x,y+55,"Die Gilde verwahrt überschüssige Funde kostenlos. In der Gildenhalle und im eigenen Haus hast du Zugriff. Fernzugriff ab Itembox 75 oder mit der Verlorenen Schatzkammer.",558,18,h.sub,25)
		if not ok:h.btn(x,y+170,566,48,"Zur Gildenhalle laufen","walkdirect:gilde",1,17)
	else:
		ok=g.company.buddy_access()
		h.text(x,y+5,"Gefährtentasche   ·   %d / 16 Stapel"%s.vault.size(),23,h.gold,h.serif)
		h.para(x,y+61,"Wer mitreist, hilft beim Tragen. Gepäck und Ausrüstung der Gruppe bleiben erhalten, wenn du alleine losziehst.",555,18,h.sub,25)
		if not ok:h.btn(x,y+170,566,48,"Reisegruppe öffnen","p:tab:0",1,17)
	if not ok:return
	h.btn(x,y+211,568,42,"Gepäck zeigen" if reading else "Lager öffnen","i:dir",3,17)
	h.text(x,y+273,"Aus "+("dem Lager" if reading else "dem Gepäck")+"   ·   "+(a.label(item) if item>=0 else "Keine Gegenstände"),17,h.white,h.bold,false,566)
	if item>=0:
		h.btn(x,y+322,274,54,"Eins entnehmen" if reading else "Eins einlagern","i:move:0",1,17)
		h.btn(x+287,y+322,281,54,"Gesamter Stapel","i:move:1",0,17)
func crafting(p):
	var x=p.x
	var y=p.y
	var s=g.s
	for j in 6:h.btn(x+178*j,y,170,41,a.JOBS[j],"i:job:"+str(j),3 if job!=j else 1,16)
	list_items(p+Vector2(0,56),414)
	x+=445
	detail(Vector2(x,y+61),608)
	if item<0:return
	var lv=mini(10,s.trade[job])
	h.text(x,y+235,a.JOBS[job]+"   ·   Stufe %d / 10   ·   Benötigt %d"%[lv,a.needed(item)],18,h.cyan,h.bold)
	h.text(x,y+275,"Kosten   ·   %s   /   %d Erz"%[Coins.full(a.price(item)),a.materials(item)]+("   ·   Box +%d Erz"%s.reserve if s.reserve else ""),18,h.sub,h.bold)
	h.btn(x,y+325,189,55,"2 × herstellen" if a.craft_amount(item)==2 else "Herstellen","i:craft",1,17)
	var price=a.practice_cost(job)
	h.btn(x+201,y+325,201,55,("Üben   ·   %s"%Coins.full(price) if price else "Gratis lernen") if lv<10 else "Meisterstufe","i:train" if lv<10 else "",0,16)
	h.btn(x+414,y+325,196,55,"Spezialisieren","job:open:"+str(job),3,16)
func atelier(p):
	var x=p.x
	var y=p.y
	h.text(x,y,"Ausrüstung bearbeiten",20,h.gold,h.bold)
	list_items(p+Vector2(0,44),353)
	if item<0:return
	x+=386
	var s=g.s
	var k=a.ITEMS[item][4]
	if item>=a.arsenal.start:
		a.arsenal.draw_icon(h,item,Vector2(x+34,y+33),66)
		h.text(x+78,y+1,a.label(item)+"    /    "+a.describe(item),22,h.white,h.serif,false,580)
		h.btn(x+494,y+34,164,37,"Waffenkammer","i:inspect",0,15)
	else:h.text(x,y+1,a.label(item)+"    /    "+a.describe(item),22,h.white,h.serif,false,661)
	h.text(x+(78 if item>=a.arsenal.start else 0),y+46,"Zustand %d / 100   ·   Verbesserung +%d"%( [s.tough.get(item,100),s.upgrades.get(item,0)] ),16,h.cyan,h.bold,false,410)
	var cost=a.repair_price(item)
	if k not in ["pack","pouch"]:
		h.btn(x,y+82,321,42,"Reparieren   ·   %d K"%cost,"i:repair",3,16)
		h.btn(x+335,y+82,325,42,"Verstärken   ·   15 K + 1 Erz","i:improve",3,16)
	h.text(x,y+144,"Farbe wählen   ·   %d K"%a.dye_price(),17,h.gold,h.bold)
	for j in 7:
		var xx=x+94*j
		var active=h.keyrect(xx,y+175,88,45,"i:dye:"+str(j))
		h.box(xx,y+175,88,45,a.DYE[j],h.white if active or s.dyed.get(item,-1)==j else h.edge,7,2)
		h.text(xx+44,y+224,a.PAINT[j],13,h.sub,h.bold,true)
	h.text(x,y+254,"Verzaubern   ·   %d K + 1 Erz"%a.enchant_price(),17,h.gold,h.bold)
	for j in 3:h.btn(x+j*222,y+284,216,40,["+4 Angriff","+5 % Magie","+12 Leben"][j],"i:enchant:"+str(j),3 if s.enchanted.get(item,-1)!=j else 1,16)
	if editing:
		h.box(x,y+342,487,46,h.ink,h.gold)
		h.text(x+12,y+354,(draft if draft!="" else "Name eintippen")+" |",17,h.white,h.bold)
		h.btn(x+505,y+342,153,46,"Übernehmen","i:finish",1,16)
	else:h.btn(x,y+342,659,46,"Umbenennen","i:name",0,17)

