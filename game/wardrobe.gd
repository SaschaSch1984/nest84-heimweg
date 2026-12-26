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
const TABS=["Ausrüstung","Gepäck","Ringe","Itembox","Werkstätten","Anpassen","Waffenkammer"]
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
	if i==4:job=-1
	g.show_screen("pack")
	note=a.hand_notice
	a.hand_notice=""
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
	if tab==4:return [] if job<0 else a.recipes(job)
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
		"route":
			a.work.go(n)
			return
		"desk":
			if n in range(6):
				open(4)
				job=n
				select_first()
			return
		"ars":
			if tab==6:workshop.act(self,id)
			return
		"phalanx":
			g.codex.open()
			g.codex.ui.show_skill(a.SHIELD_ROW)
			g.codex.ui.hint="Einmal gelernt, kannst du Speer und Schild zusammen tragen."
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
			if n not in range(6):return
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
func per_page():return 24 if tab==1 else workshop.PER_PAGE if tab==6 else 6 if tab==2 else 7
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
	# Each cell links to the real equipment filter, including empty slots.
	var note_slot=""
	for i in 15:
		var col_index=(i%8)%2
		var xx=(x if i<8 else x+731)+col_index*169
		var yy=y+int((i%8)/2)*84
		var k=a.SLOTS[i]
		var id=s.worn.get(k,-1)
		var hover=h.keyrect(xx,yy,162,79,"i:slot:"+k)
		var color=a.COLORS[a.ITEMS[id][1]] if id>=0 else h.muted
		h.box(xx,yy,162,79,h.tint if hover else h.panel,h.gold if hover else h.edge,4)
		h.box(xx+6,yy+7,53,64,h.ink,color.darkened(.37) if id>=0 else Color("4a3e34"),3)
		if id>=0:icon(id,Vector2(xx+32,yy+39),color,.9)
		else:
			h.gem(xx+32,yy+39,10,h.edge)
			h.gem(xx+32,yy+39,8,h.ink)
		var value=short_label(id,90) if id>=0 else "Frei"
		if hover:note_slot=a.SLOTNAMES[i]+"   ·   "+(a.label(id) if id>=0 else "Platz frei")+"    /    Passende Stücke im Gepäck ansehen"
		if k=="offhand" and id<0 and a.hand_count(s.worn.weapon)==2:
			var allowed=a.is_spear(s.worn.weapon) and a.shield_row()
			value="Nur Schild" if allowed else "Belegt"
			color=h.cyan if allowed else h.gold
			h.gem(xx+32,yy+39,6,color)
			if not allowed:h.draw_line(Vector2(xx+20,yy+51),Vector2(xx+44,yy+27),color,2.,true)
			if hover:note_slot=a.hand_hint(s.worn.weapon)
		elif hover and k=="weapon" and id>=0:
			note_slot=a.label(id)+"   ·   "+a.hand_hint(id)
		h.text(xx+65,yy+13,a.SLOTNAMES[i],14,h.gold,h.bold,false,91)
		h.line(xx+65,yy+36,88,Color(h.edge,.65))
		h.text(xx+65,yy+44,value,14,color,h.bold,false,90)
	if note_slot!="":h.text(x+530,y+412,note_slot,16,h.gold,h.bold,true,1050)
	h.btn(x+900,y+252,162,79,"Helm "+("verbergen" if s.shown else "zeigen"),"i:helm",3,16)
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
	label=h.local814(label)
	if h.bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<=width:return label
	while label.length()>1 and h.bold.get_string_size(label+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>width:
		label=label.left(-1)
	return label+"…"

const KIT={
	"armor":preload("res://filigree/kit/armor.svg"),
	"shirt":preload("res://filigree/kit/shirt.svg"),
	"legs":preload("res://filigree/kit/legs.svg"),
	"boots":preload("res://filigree/kit/boots.svg"),
	"cloak":preload("res://filigree/kit/cloak.svg"),
	"pack":preload("res://filigree/kit/pack.svg"),
	"head":preload("res://filigree/kit/head.svg"),
	"ring":preload("res://filigree/kit/ring.svg"),
	"tool":preload("res://filigree/kit/tool.svg"),
	"offhand":preload("res://filigree/kit/offhand.svg")
}
func icon(i,p,c,scale=1.):
	if i>=a.arsenal.start:
		a.arsenal.draw_icon(h,i,p,54*scale)
		return
	var k=a.ITEMS[i][4]
	if k in KIT or k=="pouch":
		var dim=54.*scale
		var tint=Color.WHITE if a.ITEMS[i][1]==0 else Color.WHITE.lerp(c,.31)
		var key="pack" if k=="pouch" else k
		h.draw_texture_rect(KIT[key],Rect2(p-Vector2.ONE*dim*.5,Vector2.ONE*dim),false,Color("d4a3ff") if k=="pouch" else tint)
		return
	if k=="weapon":
		if i in [0,3,4,5]:
			var dim=47.*scale
			h.draw_texture_rect(h.rose.ICONS[2],Rect2(p-Vector2.ONE*dim*.5,Vector2.ONE*dim),false,c)
			return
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
	if row[4] in ["weapon","offhand"]:
		h.text(x+97,y+71,a.hand_hint(item),14,h.gold if a.offhand_blocked(item) else h.cyan,h.bold,false,w-97)
	h.line(x,y+92,w)
	h.para(x,y+113,row[3],w,18,h.sub,24)
func frame_cell(xx,yy,w,col,hi=false,selected=false):
	var base=Color("100e15")
	var hot=hi or selected
	h.box(xx,yy,w,w,base.lerp(col,.19 if hot else .065),h.gold if hot else col.darkened(.57),3,2 if hot else 1)
	h.line(xx+4,yy+3,w-8,Color(col,.24))
	h.line(xx+5,yy+w-4,w-10,Color(h.ink,.65))

func item_grid(p):
	var list=choices()
	var pages=maxi(1,ceili(float(list.size())/24.))
	page=clampi(page,0,pages-1)
	var hovered=""
	for j in 24:
		var xx=p.x+72*(j%6)
		var yy=p.y+72*int(j/6)
		var index=page*24+j
		if index>=list.size():
			h.box(xx,yy,68,68,h.ink,Color("483a32"),3)
			continue
		var id=list[index]
		var col=a.COLORS[a.ITEMS[id][1]]
		var over=h.keyrect(xx,yy,68,68,"i:item:"+str(id))
		if over:hovered=a.label(id)
		frame_cell(xx,yy,68,col,over,id==item)
		icon(id,Vector2(xx+34,yy+34),col,1.08)
		if a.worn(id)>0:
			h.gem(xx+10,yy+11,7,h.green)
			h.gem(xx+10,yy+11,3,h.ink)
		if a.qty(id)>1:h.text(xx+49,yy+47,"×"+str(a.qty(id)),13,h.white,h.bold,true,34)
		if a.locked(id):h.text(xx+34,yy+48,"Gesperrt",12,h.red,h.bold,true,66)
	if pages>1:
		h.btn(p.x,p.y+295,48,38,"‹","i:page:"+str(posmod(page-1,pages)),3,21)
		h.btn(p.x+380,p.y+295,48,38,"›","i:page:"+str((page+1)%pages),3,21)
	var info="Seite %d / %d    ·    Grün = angelegt"%[page+1,pages] if pages>1 else "Grüne Raute    ·    Am Körper getragen"
	h.text(p.x+214,p.y+305,hovered if hovered!="" else info,15,h.gold if hovered!="" else h.sub,h.bold,true,324 if pages>1 else 424)

# Keep a useful action available in both inventory views when a hand is occupied.
func hand_button(x,y,w,height,id):
	if a.is_spear(g.s.worn.weapon) and a.is_shield(id):
		h.btn(x,y,w,height,"Schildreihe ansehen","i:phalanx",0,17)
	else:h.btn(x,y,w,height,"Hauptwaffe wechseln","i:slot:weapon",0,17)

func bag(p):
	var x=p.x
	var y=p.y
	var title="Alle Gegenstände" if family=="" else a.SLOTNAMES[a.SLOTS.find(family)]
	h.text(x,y+5,title,20,h.gold,h.bold)
	h.btn(x+286,y,145,35,"Alles zeigen","i:all",3,16)
	item_grid(p+Vector2(0,49))
	x+=465
	if item<0:
		h.para(x,y+75,"Hier hast du noch kein Stück. Unter Werkstätten findest du Baupläne und die passenden Handwerker.",550,21,h.sub)
		h.btn(x,y+230,544,53,"Werkstätten","i:tab:4",1)
		return
	detail(Vector2(x,y+8),583)
	var r=a.ITEMS[item]
	if r[4] in a.SLOTS or item>=a.arsenal.start:
		h.text(x,y+198,"Zustand %d / 100   ·   Verbesserung +%d"%( [g.s.tough.get(item,100),g.s.upgrades.get(item,0)] ),18,h.cyan,h.bold)
		if item in g.s.enchanted:h.text(x,y+235,["Glut   +4 Angriff","Frost   +5 % Magie","Blüte   +12 Leben"][g.s.enchanted[item]],17,h.gold,h.bold)
	var current=g.s.worn.get(r[4],-1)
	if current>=0 and current!=item and not g.s.enchanted.has(item):
		var compare="Angelegt   ·   "+a.label(current)+"    /    "+a.describe(current)
		var hue=h.sub
		if a.ITEMS[current][6]==r[6]:
			var diff=a.value(item)-a.value(current)
			compare+="     (%+d)"%diff
			if diff!=0:hue=h.green if diff>0 else h.red
		h.text(x,y+235,compare,16,hue,h.bold,false,575)
	var action="Ablegen" if a.worn(item) else "Anlegen"
	if r[4]=="ring":action="Finger wählen"
	if r[4]=="food":action="Verwenden"
	if a.locked(item):h.btn(x,y+280,283,50,"Freundschaft nötig","",3,17)
	elif item in [0,6] and a.worn(item):h.btn(x,y+280,283,50,"Grundausrüstung","",3,17)
	elif a.offhand_blocked(item):hand_button(x,y+280,283,50,item)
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
		h.para(x,y+55,"Die Gilde verwahrt überschüssige Funde kostenlos. Zugang in der Gilde sowie im gemieteten oder eigenen Haus. Fernzugriff ab Itembox 75 oder mit der Verlorenen Schatzkammer.",558,18,h.sub,25)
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
	if job<0:
		h.text(x,y,"Wo möchtest du arbeiten?",24,h.white,h.serif)
		h.text(x+389,y+7,"Baupläne ansehen oder den Weg zur Werkstatt starten.",17,h.sub,h.body,false,662)
		for j in 6:
			var xx=x+(j%2)*534
			var yy=y+48+(j/2)*116
			var local=a.work.allowed(j)
			var col=h.green if local else h.gold
			h.box(xx,yy,522,107,h.panel,col if local else h.edge,8)
			h.gem(xx+23,yy+24,7,col)
			h.text(xx+40,yy+10,a.JOBS[j],21,h.white,h.serif,false,239)
			h.text(xx+388,yy+14,"Vor Ort" if local else a.work.PLACE[j],16,col,h.bold,true,241)
			h.btn(xx+12,yy+53,237,42,"Baupläne","i:job:"+str(j),1 if local else 0,17)
			if local:h.btn(xx+261,yy+53,249,42,"Beruf   ·   Stufe "+str(mini(10,s.trade[j])),"job:open:"+str(j),3,16)
			else:a.work.button(h,xx+261,yy+53,249,42,j)
		return
	h.btn(x,y,172,41,"‹  Werkstätten","i:tab:4",0,16)
	h.text(x+195,y+4,a.JOBS[job],23,h.gold,h.serif)
	h.text(x+428,y+9,"Vor Ort" if a.work.allowed(job) else a.work.PLACE[job],17,h.green if a.work.allowed(job) else h.sub,h.bold,false,352)
	h.btn(x+822,y,234,41,"Waffenkammer","i:tab:6",3,16)
	list_items(p+Vector2(0,56),414)
	x+=445
	detail(Vector2(x,y+61),608)
	if item<0:return
	var lv=mini(10,s.trade[job])
	h.text(x,y+235,a.JOBS[job]+"   ·   Stufe %d / 10   ·   Benötigt %d"%[lv,a.needed(item)],18,h.cyan,h.bold)
	h.text(x,y+275,"Kosten   ·   %s   /   %d Erz"%[Coins.full(a.price(item)),a.materials(item)]+("   ·   Box +%d Erz"%s.reserve if s.reserve else ""),18,h.sub,h.bold)
	if a.work.allowed(job):
		var blocked=a.craft_blocked(item)
		if blocked!="":h.text(x,y+301,blocked,15,h.gold,h.body,false,610)
		h.btn(x,y+325,189,55,"2 × herstellen" if a.craft_amount(item)==2 else "Herstellen","i:craft" if blocked=="" else "",1 if blocked=="" else 3,17)
		var price=a.practice_cost(job)
		h.btn(x+201,y+325,201,55,("Üben   ·   %s"%Coins.full(price) if price else "Gratis lernen") if lv<10 else "Meisterstufe","i:train" if lv<10 and s.coins>=price else "",0,16)
	else:a.work.button(h,x,y+325,402,55,job)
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
	var cost=0 if g.saga.got(5) else a.repair_price(item)
	var trades=a.work.job(item)
	if k not in ["pack","pouch"]:
		if a.work.allowed(trades):
			var broken=s.tough.get(item,100)<100
			h.btn(x,y+82,321,42,"Reparieren   ·   %d K"%cost if broken else "Intakt","i:repair" if broken and s.coins>=cost else "",3,16)
			var upgrade=s.upgrades.get(item,0)<5
			h.btn(x+335,y+82,325,42,"Verstärken   ·   15 K + 1 Erz" if upgrade else "Maximal verstärkt","i:improve" if upgrade and s.coins>=15 and a.ore_total()>0 else "",3,16)
		else:
			h.text(x,y+94,"Reparieren und verstärken",16,h.white,h.bold,false,319)
			a.work.button(h,x+335,y+82,325,42,trades)
	if a.work.allowed(1):
		h.text(x,y+144,"Farbe wählen   ·   %d K"%a.dye_price(),17,h.gold,h.bold)
		for j in 7:
			var xx=x+94*j
			var active=s.coins>=a.dye_price() and s.dyed.get(item,-1)!=j and h.keyrect(xx,y+175,88,45,"i:dye:"+str(j))
			h.box(xx,y+175,88,45,a.DYE[j],h.white if active or s.dyed.get(item,-1)==j else h.edge,7,2)
			h.text(xx+44,y+224,a.PAINT[j],13,h.sub,h.bold,true)
	else:
		h.text(x,y+162,"Färben",17,h.white,h.bold)
		a.work.button(h,x+335,y+151,325,42,1)
	if a.work.allowed(4):
		h.text(x,y+254,"Verzaubern   ·   %d K + 1 Erz"%a.enchant_price(),17,h.gold,h.bold)
		for j in 3:h.btn(x+j*222,y+284,216,40,["+4 Angriff","+5 % Magie","+12 Leben"][j],"i:enchant:"+str(j) if s.enchanted.get(item,-1)!=j and s.coins>=a.enchant_price() and a.ore_total()>0 else "",3 if s.enchanted.get(item,-1)!=j else 1,16)
	else:
		h.text(x,y+269,"Verzaubern",17,h.white,h.bold)
		a.work.button(h,x+335,y+257,325,42,4)
	if editing:
		h.box(x,y+342,487,46,h.ink,h.gold)
		h.text(x+12,y+354,(draft if draft!="" else "Name eintippen")+" |",17,h.white,h.bold)
		h.btn(x+505,y+342,153,46,"Übernehmen","i:finish",1,16)
	else:h.btn(x,y+342,659,46,"Umbenennen","i:name",0,17)

