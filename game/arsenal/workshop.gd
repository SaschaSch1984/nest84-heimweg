extends RefCounted
const Coins=preload("res://coins810.gd")
## Inventar > Waffenkammer. Die Auswahl wird beim Filtern neu aufgebaut.
## Die Grafik lädt nur für sichtbare Stücke. Alle Werte bleiben in gear.gd.
const GROUPS=["Alle","Waffen","Rüstung","Ringe","Zubehör"]
const WEIGHTS=["Alle Gewichte","Leicht","Mittel","Schwer"]
const MODES=["Werkbank","Runen","Magie","Set","Anprobe"]
const STAGES=["Wie neu","Benutzt","Verschlissen","Defekt"]
const HEALTH=["70–100 %","35–69 %","1–34 %","0 %"]
const SIGILS=["Glut","Frost","Blüte"]
const SPELLS=["+4 Angriff","+5 % Magie","+12 Leben"]
const PER_PAGE=18
const MATERIALS_PER_PAGE=8
const RIM=Color("385465")
const NIGHT=Color("0a1a26")
const BUTTON=Color("183444")
const TEAL=Color("74d5c0")

var g
var a
var ar
var h
var index=[]
var rows=[]
var filters=[]
var picked=[]
var group=0
var mode=0
var owned=false
var custom_only=false
var index_by_id={}
var popup=-1
var query=""
var previous_query=""
var focus=-1
var hover_id=-1
var stage=0
var spin=-.44
var showing_materials=false
var material_page=0
var material_choices=[]
var material_index={}
var material_keys={}
var material_query=""
var recent={}

func setup(game):
	g=game
	a=g.inv
	ar=a.arsenal
	h=g.hud
	index.clear()
	material_index.clear()
	material_keys.clear()
	recent.clear()
	# Sortimente basieren auf dem Katalog, nicht auf alten Save-IDs.
	var kinds=[["Alle Plätze"],["Alle Waffen"],["Alle Teile"],["Alle Ringe"],["Alles Zubehör"]]
	var houses=["Alle Sets"]
	for mat in ar.materials_list:
		material_index[mat.key]=mat.name.to_lower()
		material_keys[mat.name.to_lower()]=mat.key
	index_by_id.clear()
	for id in ar.by_design:
		var d=ar.get_item(id)
		var category=1 if d.slot=="weapon" else 3 if d.slot=="ring" else 2 if d.weight>0 else 4
		var place="Ringe" if d.slot=="ring" else a.SLOTNAMES[a.SLOTS.find(d.slot)]
		var kind=d.type if category==1 else place
		if place not in kinds[0]:kinds[0].append(place)
		if kind not in kinds[category]:kinds[category].append(kind)
		if d.house not in houses:houses.append(d.house)
		var find_text=(" ".join([d.title,d.type,d.house,d.key,place,WEIGHTS[d.weight] if d.weight else "",a.STAT[d.stat],a.RARITY[d.rank]])).to_lower()
		index_by_id[id]=index.size()
		index.append([id,category,kinds[0].find(place),kinds[category].find(kind),houses.find(d.house),d.rank+1,d.weight,find_text])
	filters=[kinds,houses,["Seltenheit"]+a.RARITY,WEIGHTS]
	reset()
	mode=0
	focus=-1

func reset():
	showing_materials=false
	material_page=0
	material_choices.clear()
	recent.clear()
	group=0
	picked=[0,0,0,0]
	query=""
	owned=false
	custom_only=false
	popup=-1

func options(j):
	return filters[0][group] if j==0 else filters[j]

func enter(w,detail=-1):
	showing_materials=false
	popup=-1
	if mode==4:mode=0
	if detail>=ar.start and detail<a.ITEMS.size():
		reset()
		owned=true
		mode=0
		focus=detail
		recent[ar.get_item(detail).base_id]=detail
	rebuild(w,focus)

func matching_id(row,words,candidates):
	# Der Mustertext grenzt die Auswahl ein. Werkstoffnamen werden nur einmal
	# je Suchbegriff durchsucht, unabhängig von der Anzahl ihrer Varianten.
	var base=row[0]
	var preferred=recent.get(base,base)
	if words.is_empty():return preferred
	var name=row[7]+" "+str(g.s.aliases.get(base,"")).to_lower()
	var missing=[]
	for word in words:
		if not word in name:missing.append(word)
	if missing.is_empty():
		# Bei „Gold“ auch Designs wie „Goldregen“ in Gold anzeigen.
		for word in words:
			if not word in material_keys:continue
			var exact=ar.variant_for(base,material_keys[word])
			if exact>=ar.start and (not picked[2] or picked[2]==a.ITEMS[exact][1]+1):return exact
		return preferred
	var key=" ".join(missing)
	if not key in candidates:
		var matches=[]
		for mat in material_index:
			if key==material_index[mat]:matches.push_front(mat)
			elif includes_all(material_index[mat],missing):matches.append(mat)
		candidates[key]=matches
	for mat in candidates[key]:
		var found=ar.variant_for(base,mat)
		if found>=ar.start and (not picked[2] or picked[2]==a.ITEMS[found][1]+1):return found
	if includes_all(ar.get_item(base).material.to_lower(),missing):return base
	return -1

func includes_all(haystack,words):
	for word in words:
		if not word in haystack:return false
	return true

func filter_ok(row):
	var base=row[0]
	var custom_item=ar.is_custom(base)
	if custom_only and not custom_item:return false
	if custom_item:
		var d=ar.get_item(base)
		if d.archived and not d.conflict and a.have(base)==0:return false
	if group!=0 and group!=row[1]:return false
	if picked[0] and picked[0]!=row[2 if group==0 else 3]:return false
	if picked[1] and picked[1]!=row[4]:return false
	if picked[3] and picked[3]!=row[6]:return false
	return true

func own_ids(words):
	# Der Besitzfilter benutzt die echten Inventarplätze. Zwei Werkstoffe
	# desselben Musters dürfen hier gleichzeitig erscheinen.
	var seen={}
	var s=g.s
	for id in s.bag_items+s.box.keys()+s.chest_items.keys()+s.vault.keys():
		if id<ar.start or id>=a.ITEMS.size() or id in seen:continue
		seen[id]=true
		var d=ar.get_item(id)
		var row=index[index_by_id[d.base_id]]
		if not filter_ok(row) or (picked[2] and picked[2]!=d.rank+1):continue
		if not words.is_empty():
			var text=(row[7]+" "+d.material+" "+d.part+" "+d.key+" "+a.label(id)+" "+a.RARITY[d.rank]).to_lower()
			if not includes_all(text,words):continue
		rows.append(id)

func rebuild(w,select=-1):
	rows.clear()
	var words=query.strip_edges().to_lower().split(" ",false)
	var featured=[]
	var seen={}
	# Eine gemischte erste Seite zeigt direkt mehrere Klassen und Rüstungsteile.
	var showcase=not custom_only and not owned and group!=3 and picked==[0,0,0,0] and words.is_empty()
	var examples=["sword","bow","staff","dagger","crossbow","hammer","head","armor","shoulder","gloves","legs","boots","ring","necklace","offhand","quiver","pack","cloak"]
	var candidates={}
	if owned:own_ids(words)
	for row in ([] if owned else index):
		if not filter_ok(row):continue
		var id=matching_id(row,words,candidates)
		if id<ar.start:continue
		if picked[2] and picked[2]!=a.ITEMS[id][1]+1:
			if words.is_empty() and picked[2]==row[5]:id=row[0]
			else:continue
		if showcase:
			var d=ar.get_item(row[0])
			var pos=examples.find(d.kind) if group==0 else seen.size()
			var pick=d.school==pos%10 and d.rank==(pos*3)%5 if d.slot=="weapon" else d.school==(pos*3+2)%10 and (d.weight==0 or d.weight==1+pos%3)
			if pos>=0 and not d.kind in seen and pick:
				seen[d.kind]=id
				continue
		rows.append(id)
	if showcase:
		if group==0:
			for k in examples:
				if k in seen:featured.append(seen[k])
		else:featured=seen.values()
		rows=featured+rows
	w.item=select if select in rows else (-1 if rows.is_empty() else rows[0])
	w.page=maxi(0,rows.find(w.item)/PER_PAGE)
	focus=w.item

func type_key(w,e):
	var text=material_query if showing_materials else query
	if e.keycode==KEY_ESCAPE:
		text=previous_query
		w.editing=false
	elif e.keycode==KEY_ENTER or e.keycode==KEY_KP_ENTER:
		w.editing=false
		return
	elif e.keycode==KEY_BACKSPACE:text=text.left(-1)
	elif e.unicode>=32 and e.unicode<0x250 and text.length()<80 and not e.ctrl_pressed:text+=String.chr(e.unicode)
	else:return
	if showing_materials:
		material_query=text
		filter_materials(w.item)
	else:
		query=text
		rebuild(w)

func filter_materials(item):
	material_choices=[]
	material_page=0
	var words=material_query.strip_edges().to_lower().split(" ",false)
	for id in ar.choices(item):
		var d=ar.get_item(id)
		var name=("Original "+d.material if d.mat=="" else d.material)
		if includes_all((name+" "+d.part+" "+d.source).to_lower(),words):
			material_choices.append(id)

func act(w,id):
	var cmd=id.get_slice(":",2)
	var arg=id.get_slice(":",3).to_int()
	var item=w.item
	var previous=popup
	popup=-1
	match cmd:
		"forge":
			if item>=ar.start and item<a.ITEMS.size():g.smith.open(g.smith.key_for(item))
		"materials":
			if item<ar.start:return
			if showing_materials:
				showing_materials=false
				rebuild(w,item)
			else:
				if mode==4:mode=0
				showing_materials=true
				material_choices=ar.choices(item).duplicate()
				material_query=""
				material_page=maxi(0,material_choices.find(item)/MATERIALS_PER_PAGE)
		"matpage":
			if not showing_materials:return
			var pages=maxi(1,ceili(float(material_choices.size())/MATERIALS_PER_PAGE))
			material_page=posmod(material_page+arg,pages)
		"matpick":
			if not showing_materials or arg not in material_choices:return
			var base=ar.get_item(arg).base_id
			recent[base]=arg
			if owned and a.have(arg)==0:
				owned=false
				query=""
			if picked[2] and a.ITEMS[arg][1]+1!=picked[2]:picked[2]=0
			rebuild(w,arg)
			if w.item!=arg:
				query=""
				rebuild(w,arg)
		"search":
			w.editing=true
			previous_query=material_query if showing_materials else query
		"matreset":
			material_query=""
			filter_materials(item)
		"reset":
			reset()
			rebuild(w)
		"custom":
			var enable=not custom_only
			reset()
			custom_only=enable
			rebuild(w)
		"own":
			owned=not owned
			rebuild(w,item)
		"group":
			group=arg
			picked[0]=0
			picked[3]=0
			rebuild(w)
		"menu":popup=arg if arg!=previous else -1
		"filter":
			if previous<0:return
			picked[previous]=arg
			rebuild(w)
		"page":
			if rows.is_empty():return
			w.page=posmod(w.page+arg,ceili(float(rows.size())/PER_PAGE))
			w.item=rows[w.page*PER_PAGE]
			focus=w.item
		"select":
			if arg in rows:
				w.item=arg
				focus=arg
		"mode":
			mode=arg
			if mode==4:
				showing_materials=false
				stage=ar.band(g.s.tough.get(item,100))
				spin=.3 if ar.get_item(item).slot in ["quiver","pack","cloak"] else PI-.44
				preview(item)
		"stage":
			stage=arg
			preview(item)
		"spin":
			spin+=arg*PI/4.
			h.doll.rotation.y=spin
			h.preview.render_target_update_mode=SubViewport.UPDATE_ONCE
		"cycle":
			if rows.is_empty():return
			var idx=posmod(rows.find(item)+arg,rows.size())
			focus=rows[idx]
			w.item=focus
			w.page=idx/PER_PAGE
			preview(focus)
		_:
			if item<ar.start or item>=a.ITEMS.size():return
			var d=ar.get_item(item)
			match cmd:
				"craft":
					w.note=a.craft(item)
				"train":
					if g.s.trade[d.job]<10:w.note=a.practice(d.job)
				"stored":
					var where="box" if g.s.box.has(item) else "chest_items" if g.s.chest_items.has(item) else "vault"
					w.note=a.transfer(item,where,false)
				"wear":
					if d.slot=="ring":
						w.open(2)
						w.item=item
						w.page=maxi(0,w.choices().find(item)/w.per_page())
						return
					w.note=a.remove(item) if a.worn(item) else a.equip(item)
				"rune":w.note=ar.inscribe(item,arg)
				"enchant":
					if g.s.enchanted.get(item,-1)!=arg:w.note=a.modify(item,"enchant",arg)
				"repair":w.note=a.modify(item,"repair")
				"related":
					reset()
					recent[d.base_id]=item
					picked[1]=filters[1].find(d.house)
					mode=0
					rebuild(w,item)
				"fit":
					w.act("i:adjust")
					return
				_:return
			g.save_game()

func draw(w,p):
	var x=p.x
	var y=p.y
	hover_id=-1
	if showing_materials and w.item>=ar.start:
		search_box(w,x,y,material_query,"Werkstoff suchen")
		h.btn(x+648,y-153,133,39,"Alle zeigen","i:ars:matreset",3,16)
		h.btn(x+790,y-153,172,39,"Zurück zur Liste","i:ars:materials",0,16)
		draw_materials(x,y,w.item)
	elif mode==4 and w.item>=ar.start:
		h.text(x+342,y-143,"Anprobe    ·    Deine Ausrüstung bleibt unverändert.",17,TEAL,h.bold,false,436)
		h.btn(x+790,y-153,172,39,"Zurück zur Liste","i:ars:mode:0",0,16)
		draw_preview(x,y,w.item)
	else:draw_browser(w,x,y)
	if w.item>=ar.start:draw_detail(w,x+540,y)
	else:
		h.box(x+540,y,522,395,h.panel,RIM,12)
		h.text(x+801,y+137,"Keine passenden Stücke",24,h.white,h.serif,true)
		h.text(x+801,y+184,"Installiere ein Paket und starte das Spiel neu." if custom_only and ar.custom.definitions.is_empty() else "Prüfe deine Suche oder wähle einen anderen Filter.",16,h.sub,h.body,true,479)
		h.btn(x+667,y+231,268,43,"Alle Stücke anzeigen","i:ars:reset",1,16)
	if w.note=="" and w.item>=ar.start:
		var id=hover_id if hover_id>=ar.start else w.item
		var d=ar.get_item(id)
		var hint=a.label(id)+"   ·   "+d.house+"   ·   "+a.describe(id) if id!=w.item else d.material+"   ·   "+d.desc
		if id==w.item and d.mat!="" and not showing_materials:
			hint=d.part+" aus "+d.material+"   ·   Haltbarkeit %d %%   ·   %s"%[d.hardness,d.source]
		if id==w.item and d.key=="hw1_necklace_0_0":hint="Phönixamulett   ·   Setze in der Feinschmiede einen Rubin ein. Angelegt rettet es dich einmal je Spieltag."
		h.text(x+530,y+414,hint,16,h.sub,h.body,true,1040)

func material_name(id):
	var d=ar.get_item(id)
	return d.material if d.mat!="" else "Original"

func material_details(x,y,id):
	var d=ar.get_item(id)
	if ar.is_custom(id):
		h.text(x,y+1,"Paketstück   ·   "+d.material,16,h.gold,h.bold,false,490)
		h.text(x,y+30,"Die Farben und der Werkstoff sind im Paket vorgegeben.",15,h.white,h.body,false,490)
		h.text(x,y+55,"Vorlage   ·   "+ar.rows[d.icon].title,15,h.sub,h.body,false,490)
		return
	if d.mat=="":
		h.text(x,y+1,"Original   ·   "+d.material+"   ·   Haltbarkeit 100 %",16,h.gold,h.bold,false,490)
		h.text(x,y+30,"Wähle oben eine Ausführung, um ihre Werte zu vergleichen.",15,h.white,h.body,false,490)
		h.text(x,y+55,"Jede Variante hat eigene Runen, Magie und Gebrauchsspuren.",15,h.sub,h.body,false,490)
		return
	var base=ar.get_item(d.base_id)
	var diff=d.value-base.value
	var delta="%+d %s"%[diff,a.STAT[d.stat]] if diff else "gleicher Grundwert"
	if d.stat!=base.stat:delta="+%d %s statt +%d %s"%[d.value,a.STAT[d.stat],base.value,a.STAT[base.stat]]
	h.text(x,y+1,"%s   ·   %s   ·   Haltbarkeit %d %%"%[d.part,delta,d.hardness],16,h.gold,h.bold,false,490)
	h.text(x,y+30,"Fundort   ·   "+d.source,15,h.white,h.body,false,490)
	h.text(x,y+55,"%s   ·   Vorrat %d   ·   Bedarf %d"%[d.material,ar.stock(id),d.units],15,TEAL,h.bold,false,490)

func draw_materials(x,y,id):
	var pages=maxi(1,ceili(float(material_choices.size())/MATERIALS_PER_PAGE))
	h.text(x,y+3,"Werkstoffe   ·   "+str(material_choices.size()),23,h.gold,h.serif,false,278)
	h.btn(x+292,y,50,36,"‹","i:ars:matpage:-1" if pages>1 else "",0,22)
	h.text(x+406,y+8,"Seite %d / %d"%[material_page+1,pages],16,h.sub,h.bold,true,112)
	h.btn(x+470,y,50,36,"›","i:ars:matpage:1" if pages>1 else "",0,22)
	if material_choices.is_empty():
		h.text(x+260,y+119,"Kein passender Werkstoff.",21,h.white,h.serif,true)
		h.btn(x+115,y+165,290,43,"Alle Werkstoffe anzeigen","i:ars:matreset",0,16)
	var begin=material_page*MATERIALS_PER_PAGE
	for j in range(begin,mini(begin+MATERIALS_PER_PAGE,material_choices.size())):
		var candidate=material_choices[j]
		var row=ar.get_item(candidate)
		var xx=x+(j%2)*264
		var yy=y+44+((j-begin)/2)*62
		var over=h.keyrect(xx,yy,256,57,"i:ars:matpick:"+str(candidate))
		if over:hover_id=candidate
		var chosen=id==candidate
		h.box(xx,yy,256,57,h.tint if over else BUTTON if chosen else NIGHT,h.gold if chosen else TEAL if over else RIM,8,2 if chosen else 1)
		ar.draw_icon(h,candidate,Vector2(xx+29,yy+28),53)
		h.text(xx+59,yy+6,material_name(candidate),16,h.gold if chosen else h.white,h.bold,false,187)
		var status="Angelegt" if a.worn(candidate) else "Im Besitz" if a.have(candidate)>0 else Coins.short(a.price(candidate))
		h.text(xx+59,yy+31,"+%d %s"%[row.value,a.STAT[row.stat]],14,TEAL,h.bold,false,100)
		h.text(xx+205,yy+31,status,14,h.sub,h.body,true,88)
	h.box(x,y+297,520,98,h.panel,RIM,9)
	material_details(x+13,y+306,id)

func search_box(w,x,y,term,hint):
	# Suchfeld und Besitzfilter stehen neben dem Fenstertitel.
	var hi=h.keyrect(x+296,y-153,259,39,"i:ars:search")
	h.box(x+296,y-153,259,39,h.tint if hi else NIGHT,h.gold if w.editing else RIM,9)
	h.draw_arc(Vector2(x+316,y-135),7,0,TAU,24,h.sub,2,true)
	h.draw_line(Vector2(x+321,y-130),Vector2(x+327,y-124),h.sub,2,true)
	var field=term+(" |" if w.editing else "")
	if h.body.get_string_size(field,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>205:
		while field.length()>1 and h.body.get_string_size("…"+field,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>205:
			field=field.substr(1)
		field="…"+field
	h.text(x+337,y-143,field if field!="" else hint,16,h.white if field!="" else h.muted,h.body,false,205,field!="")

func draw_browser(w,x,y):
	search_box(w,x,y,query,"Name, Set, ID, Werkstoff")
	h.btn(x+563,y-153,111,39,"Eigene","i:ars:custom",1 if custom_only else 0,16)
	h.btn(x+682,y-153,120,39,"Mein Besitz","i:ars:own",1 if owned else 0,16)
	h.btn(x+810,y-153,153,39,"Zurücksetzen","i:ars:reset",3,16)
	for j in GROUPS.size():
		h.btn(x+105*j,y,100,36,GROUPS[j],"i:ars:group:"+str(j),1 if group==j else 0,16)
	var menus=[0,1,2,3] if group==2 else [1,2] if group==3 else [0,1,2]
	var step=525./menus.size()
	for j in menus.size():
		var n=menus[j]
		var xx=x+step*j
		var label=options(n)[picked[n]]
		var over=h.keyrect(xx,y+43,step-5,34,"i:ars:menu:"+str(n))
		var active=popup==n or picked[n]>0
		h.box(xx,y+43,step-5,34,h.tint if over else h.panel,TEAL if active else RIM,7)
		h.text(xx+10,y+51,label,15,TEAL if active else h.white,h.bold,false,step-39)
		var end=xx+step-21
		h.draw_polyline(PackedVector2Array([Vector2(end-5,y+58),Vector2(end,y+63),Vector2(end+5,y+58)]),h.sub,1.8,true)
	if popup>=0:draw_menu(x,y+86)
	else:draw_grid(w,x,y+86)

func draw_menu(x,y):
	var list=options(popup)
	var cols=3 if list.size()>7 else 2
	var step=525./cols
	for j in list.size():
		h.btn(x+j%cols*step,y+j/cols*43,step-5,38,list[j],"i:ars:filter:"+str(j),1 if picked[popup]==j else 0,16)

func draw_grid(w,x,y):
	var pages=maxi(1,ceili(float(rows.size())/PER_PAGE))
	for j in range(PER_PAGE*w.page,mini(PER_PAGE*(w.page+1),rows.size())):
		var id=rows[j]
		var pos=j%PER_PAGE
		var xx=x+pos%6*87.5
		var yy=y+pos/6*87
		var col=a.COLORS[a.ITEMS[id][1]]
		var sel=id==w.item
		var over=h.keyrect(xx,yy,82,81,"i:ars:select:"+str(id))
		if over:hover_id=id
		var active=a.worn(id)>0
		var present=a.have(id)>0
		var hp=g.s.tough.get(id,100)
		h.box(xx,yy,82,81,h.tint if sel or over else NIGHT.lerp(col,.065),h.gold if sel else col if over else col.darkened(.58),9,2 if sel else 1)
		ar.draw_icon(h,id,Vector2(xx+41,yy+40),76)
		if present:
			h.box(xx+4,yy+4,16,16,NIGHT,Color.TRANSPARENT,5)
			h.gem(xx+12,yy+12,6,TEAL if active else h.white)
			if not active:h.gem(xx+12,yy+12,3,NIGHT)
		if hp<100:h.bar(xx+9,yy+72,64,4,hp*.01,h.red if hp<35 else h.gold)
	h.btn(x,y+268,58,40,"‹","i:ars:page:-1" if pages>1 else "",0,23)
	h.text(x+260,y+278,"%d %s    ·    Seite %d von %d"%[rows.size(),"Stück" if rows.size()==1 else "Stücke",w.page+1,pages],16,h.sub,h.bold,true)
	h.btn(x+462,y+268,58,40,"›","i:ars:page:1" if pages>1 else "",0,23)

func draw_detail(w,x,y):
	var id=w.item
	var d=ar.get_item(id)
	var hp=g.s.tough.get(id,100)
	var col=a.COLORS[d.rank]
	var in_bag=a.qty(id)>0
	var status="Angelegt" if a.worn(id) else "Im Gepäck" if in_bag else "Im Lager" if a.have(id) else "Bauplan"
	if d.get("archived",false):status="Andere Vorlage" if d.conflict else "Paket fehlt"
	h.box(x,y,522,395,h.panel,RIM,12)
	h.box(x+12,y+12,151,151,NIGHT,Color(col,.35),10)
	for r in [57,64]:h.draw_arc(Vector2(x+87.5,y+87.5),r,0,TAU,80,Color(col,.17),1.,true)
	ar.draw_icon(h,id,Vector2(x+87.5,y+87.5),144)
	var xx=x+179
	h.text(xx,y+11,d.type+"   ·   "+a.RARITY[d.rank],15,col,h.bold,false,220)
	h.text(xx+277,y+11,status,15,h.sub,h.bold,true,98)
	var title=g.s.aliases.get(id,d.design)
	if h.serif.get_string_size(h.local814(title),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x>323 and " · " in title:title=title.get_slice(" · ",1)
	h.text(xx,y+32,title,24,h.white,h.serif,false,327)
	h.text(xx,y+66,a.describe(id),17,TEAL,h.bold,false,217)
	h.text(xx+278,y+67,"Defekt" if hp==0 else "%d / 100"%hp,15,h.red if hp<35 else h.sub,h.bold,true,95)
	h.bar(xx,y+90,326,5,hp*.01,h.red if hp<35 else h.gold if hp<70 else TEAL)
	var spec="Set "+d.house
	var profile=g.smith.profile(id)
	if d.slot=="weapon":
		var hands="2 Hände" if a.hand_count(id)==2 else "1 Hand"
		spec=("%s  ·  %.1f m  ·  %.2f s  ·  %d %% Schaden"%[hands,d.reach,profile.get("delay",d.delay),roundi(profile.get("power",d.power)*100.)]).replace(".",",")
	elif d.weight:spec+="   ·   "+WEIGHTS[d.weight]
	h.text(xx,y+100,spec,15,h.sub,h.body,false,327)
	var hover=h.keyrect(xx,y+123,327,40,"i:ars:materials")
	h.box(xx,y+123,327,40,h.tint if hover else BUTTON,TEAL if showing_materials else h.gold,8)
	h.text(xx+10,y+133,"Werkstoff",15,h.gold,h.bold,false,84)
	h.text(xx+103,y+132,d.material if d.mat!="" else d.material+" · Original",16,h.white,h.bold,false,188)
	var tip=xx+305
	h.draw_polyline(PackedVector2Array([Vector2(tip-5,y+141),Vector2(tip,y+146),Vector2(tip+5,y+141)]),h.gold,1.8,true)
	h.text(x+16,y+174,"Runen %d / %d    ·    %s    ·    Set %s (%d)"%[ar.runes(id).size(),d.sockets,SIGILS[g.s.enchanted[id]] if g.s.enchanted.has(id) else "Ohne Magie",d.house,ar.count_set(id)],15,h.sub,h.bold,false,327)
	var allowed=g.smith.can_open(id)
	var caption="Feinschmiede"
	if not allowed:
		if d.get("archived",false) or d.get("conflict",false):caption="Paket inaktiv"
		elif a.have(id)>0:caption="Zuerst ins Gepäck"
		elif d.has("archived"):caption="Erst herstellen"
		else:caption="Vorlage fehlt"
	if not a.work.allowed(d.job):a.work.button(h,x+349,y+167,159,33,d.job)
	else:h.btn(x+349,y+167,159,33,caption,"i:ars:forge" if allowed else "",1 if allowed else 0,16)
	for j in MODES.size():
		h.btn(x+14+j*100,y+205,94,35,MODES[j],"i:ars:mode:"+str(j),1 if j==mode else 0,16)
	match mode:
		0:bench(w,x+14,y+250,id,d,in_bag,hp)
		1:rune_panel(x+14,y+250,id,in_bag)
		2:magic_panel(x+14,y+250,id,in_bag)
		3:set_panel(x+14,y+250,id,d)
		4:preview_panel(x+14,y+250)

func bench(w,x,y,id,d,in_bag,hp):
	var have=a.have(id)
	if not have and d.get("archived",false):
		h.text(x,y+3,"Dieser Bauplan ist hier bereits vergeben.",16,h.gold,h.bold,false,487)
		h.text(x,y+33,"Nutze für eine andere Vorlage eine neue ID.",15,h.white,h.body,false,487)
		h.text(x,y+69,d.key.trim_prefix("user/"),15,h.sub,h.body,false,487)
		return
	if not have and d.has("legacy") and a.have(d.legacy)<1:
		h.text(x,y+5,"Vorlage fehlt",19,h.gold,h.bold)
		h.text(x,y+38,a.ITEMS[d.legacy][0]+" zuerst im Spiel erhalten.",16,h.white,h.bold,false,490)
		h.text(x,y+68,"Beim Nachbau bleibt das Original erhalten.",15,h.sub,h.body,false,490)
		return
	if not have:
		var level=mini(10,g.s.trade[d.job])
		h.text(x,y+1,"%s   ·   Stufe %d   ·   Benötigt %d"%[a.JOBS[d.job],level,a.needed(id)],16,h.red if level<a.needed(id) else h.white,h.bold,false,490)
		var ore=a.materials(id)
		var costs=Coins.full(a.price(id))+("   +   %d Erz"%ore if ore else "")
		h.text(x,y+26,"Gesamt   ·   "+costs,16,h.sub,h.bold,false,489)
		if d.mat!="":
			var extra=ar.surcharge(id)
			var info="%d × %s im Vorrat"%[d.units,d.material]
			if extra>0:info="Enthält %s für %d × %s im Zukauf"%[Coins.full(extra),d.units-ar.stock(id),d.material]
			h.text(x,y+50,info,14,h.gold if extra>0 else TEAL,h.bold,false,489)
		elif ar.reward_sources.has(id):h.text(x,y+50,ar.reward_hint(id),14,TEAL,h.body,false,490)
		var cost=a.practice_cost(d.job)
		if a.work.allowed(d.job):
			var reason=a.craft_blocked(id)
			h.btn(x,y+76,245,52,"Herstellen" if reason=="" else reason,"i:ars:craft" if reason=="" else "",1 if reason=="" else 3,16)
			h.btn(x+252,y+76,242,52,"Meisterstufe" if level==10 else "Üben   ·   %d Kupfer"%cost if cost else "Kostenlos üben","i:ars:train" if level<10 and g.s.coins>=cost else "",0,16)
		else:h.text(x,y+87,a.work.hint(d.job),17,h.gold,h.bold,false,491)
	elif not in_bag:
		var loc="der Itembox" if id in g.s.box else "der Gefährtentasche" if id in g.s.vault else "dem Gildendepot"
		h.text(x,y+14,"Dieses Stück liegt in "+loc+".",16,h.sub,h.bold,false,487)
		h.btn(x,y+76,494,51,"Ins Gepäck nehmen","i:ars:stored",1,17)
	else:
		var cost=0 if g.saga.got(5) else a.repair_price(id)
		var held=a.worn(id)>0
		var action="Finger wählen" if d.slot=="ring" else "Ablegen" if held else "Anlegen"
		var status="Zustand %d / 100   ·   Haltbarkeit %d %%"%[hp,g.smith.profile(id).get("hardness",d.hardness)]
		if d.slot in ["weapon","offhand"]:status=a.hand_hint(id)
		if hp==0:status="Defekt. Der Stauraum bleibt erhalten." if d.slot in ["pack","pouch"] else "Defekt. Repariere das Stück für seine Boni."
		h.text(x,y+3,status,16,h.red if hp==0 else h.white,h.bold,false,490)
		if a.offhand_blocked(id):w.hand_button(x,y+35,240,41,id)
		else:h.btn(x,y+35,240,41,action,"i:ars:wear",1,17)
		if hp<100 and not a.work.allowed(d.job):a.work.button(h,x+248,y+35,246,41,d.job)
		else:h.btn(x+248,y+35,246,41,"Reparieren   ·   %d Kupfer"%cost if hp<100 else "Intakt","i:ars:repair" if hp<100 and g.s.coins>=cost else "",0,16)
		h.btn(x,y+84,494,44,"Zur Figur" if d.slot=="ring" else "Im Atelier bearbeiten","i:tab:0" if d.slot=="ring" else "i:ars:fit",3,16)

func rune_panel(x,y,id,in_bag):
	var active=ar.runes(id)
	if not a.work.allowed(4):
		var names=[]
		for r in active:names.append(ar.RUNE_NAMES[r])
		h.text(x,y+9,"Runen   ·   "+(" / ".join(names) if not names.is_empty() else "Keine eingesetzt"),17,h.white,h.bold,false,485)
		a.work.button(h,x,y+51,490,53,4)
		return
	h.text(x,y,"Einsetzen für 8 Kupfer   ·   Erneut wählen zum Entfernen" if in_bag else "Nimm das Stück ins Gepäck, um Runen einzusetzen.",15,h.sub,h.bold,false,493)
	for j in ar.RUNE_NAMES.size():
		var xx=x+(j%3)*167
		var yy=y+27+(j/3)*53
		var on=j in active
		var over=in_bag and (on or (active.size()<ar.get_item(id).sockets and g.s.coins>=8)) and h.keyrect(xx,yy,160,47,"i:ars:rune:"+str(j))
		h.box(xx,yy,160,47,h.tint if over else BUTTON if on else NIGHT,TEAL if on else RIM,8,2 if on else 1)
		h.text(xx+80,yy+3,ar.RUNE_NAMES[j],15,Color(ar.RUNE_COLOR[j]),h.bold,true,134)
		h.text(xx+80,yy+24,ar.RUNE_BONUS[j],14,h.sub,h.body,true,147)
		if on:h.gem(xx+13,yy+14,6,TEAL)

func magic_panel(x,y,id,in_bag):
	if not a.work.allowed(4):
		h.text(x,y+9,"Verzaubern   ·   %d Kupfer + 1 Erz"%a.enchant_price(),17,h.white,h.bold,false,485)
		a.work.button(h,x,y+51,490,53,4)
		return
	var active=g.s.enchanted.get(id,-1)
	h.text(x,y,"Verzaubern   ·   %d Kupfer + 1 Erz"%a.enchant_price() if in_bag else "Nimm das Stück zum Verzaubern ins Gepäck.",16,h.white,h.bold,false,493)
	h.text(x,y+29,"Eine neue Magie ersetzt die alte. Runen bleiben erhalten.",15,h.sub,h.body,false,493)
	for j in 3:
		var xx=x+j*167
		var on=j==active
		var over=in_bag and not on and g.s.coins>=a.enchant_price() and a.ore_total()>0 and h.keyrect(xx,y+62,160,65,"i:ars:enchant:"+str(j))
		var tone=[Color("ffa77e"),h.cyan,h.green][j]
		h.box(xx,y+62,160,65,h.tint if over else BUTTON if on else NIGHT,tone if on else RIM,8,2 if on else 1)
		h.text(xx+80,y+70,SIGILS[j],17,tone,h.bold,true)
		h.text(xx+80,y+98,SPELLS[j],15,h.white,h.bold,true)
		if on:h.gem(xx+14,y+80,6,tone)

func set_panel(x,y,id,d):
	var count=ar.count_set(id)
	h.text(x,y,"Set "+d.house+"   ·   %d unterschiedliche Stücke aktiv"%count,16,h.white,h.bold,false,492)
	for j in 3:
		var goal=2+j*2
		var active=count>=goal
		var xx=x+166*j
		h.gem(xx+8,y+46,6,TEAL if active else h.muted)
		h.text(xx+22,y+35,["2    +8 Leben","4    +3 Angriff","6    +5 % Magie"][j],15,TEAL if active else h.sub,h.bold,false,139)
	var pair=ar.pairing(d)
	if not pair.is_empty():
		var active=a.worn(id)>0 and hp_ok(id) and ar.pair_active(pair)
		h.text(x,y+60,("Aktiv" if active else "Kombi")+"   ·   "+pair[3],15,TEAL if active else h.sub,h.bold,false,490)
	else:
		h.text(x,y+60,"Setboni bleiben beim Mischen der Gewichtsklassen aktiv.",15,h.sub,h.body,false,490)
	h.btn(x,y+87,494,41,"Passende Stücke anzeigen","i:ars:related",0,16)

func hp_ok(id):
	return g.s.tough.get(id,100)>0

# Die virtuelle Anprobe nutzt ausschließlich eine Kopie der sichtbaren Kleidung.
# Auch beim Durchschalten der Zustände werden keine Spielwerte geändert.
func preview(id):
	var d=ar.get_item(id).duplicate()
	if d.is_empty() or d.slot=="ring":return
	if not is_instance_valid(h.preview):h.show_doll()
	var cfg=a.config()
	if not cfg.has("arsenal"):cfg.arsenal={}
	# Preview the same legal pair as an equipment switch. A shield preview
	# uses the travel sword if the real main hand cannot carry it.
	var clear_slot=""
	if d.slot=="weapon" and not a.fits_offhand(id,g.s.worn.get("offhand",-1)):clear_slot="offhand"
	if a.offhand_blocked(id):clear_slot="weapon"
	if clear_slot!="":
		cfg.arsenal.erase(clear_slot)
		cfg[clear_slot]=0
		cfg.dyes.erase(clear_slot)
		cfg.glow.erase(clear_slot)
	d.wear=stage
	var list=ar.runes(id)
	d.rune_color=ar.RUNE_COLOR[list[0]] if list and stage<3 else ""
	cfg.arsenal[d.slot]=d
	cfg[d.slot]=d.look
	cfg.dyes.erase(d.slot)
	cfg.glow.erase(d.slot)
	if id in g.s.dyed:cfg.dyes[d.slot]=a.DYE[g.s.dyed[id]]
	if id in g.s.enchanted and stage<3:
		cfg.glow[d.slot]=[Color("ff6637"),Color("79dcff"),Color("78ffa9")][g.s.enchanted[id]]
	h.doll.outfit(cfg)
	h.doll.rotation.y=spin
	h.preview.get_child(0).fov=41.
	h.preview.render_target_update_mode=SubViewport.UPDATE_ONCE

func draw_preview(x,y,id):
	var d=ar.get_item(id)
	var ring=d.slot=="ring"
	h.box(x,y,520,395,h.panel,RIM,12)
	var mid=x+(260 if ring else 394)
	var radius=145 if ring else 99
	for j in 2:h.draw_arc(Vector2(mid,y+170),radius-j*8,0,TAU,92,Color(h.gold,.25-j*.1),1.5,true)
	if not ring:
		if is_instance_valid(h.preview):h.draw_texture_rect(h.preview.get_texture(),Rect2(x+2,y,284,347),false)
		h.btn(x+12,y+280,48,48,"‹","i:ars:spin:-1",3,24)
		h.btn(x+220,y+280,48,48,"›","i:ars:spin:1",3,24)
	ar.draw_icon(h,id,Vector2(mid,y+170),radius*2,stage)
	h.btn(x+12,y+346,142,38,"‹   Voriges","i:ars:cycle:-1",0,16)
	h.text(x+260,y+355,"%d / %d"%[rows.find(id)+1,rows.size()],16,h.sub,h.bold,true)
	h.btn(x+366,y+346,142,38,"Nächstes   ›","i:ars:cycle:1",0,16)

func preview_panel(x,y):
	h.text(x,y+1,"Verschleiß ansehen",17,h.white,h.bold)
	h.text(x,y+29,"Der tatsächliche Zustand steht oben.",15,h.sub,h.body)
	for j in 4:
		var xx=x+j*125
		var over=h.keyrect(xx,y+60,119,66,"i:ars:stage:"+str(j))
		var tone=[TEAL,h.gold,Color("ffb377"),h.red][j]
		h.box(xx,y+60,119,66,h.tint if over else BUTTON if stage==j else NIGHT,tone if stage==j else RIM,8,2 if stage==j else 1)
		h.text(xx+59.5,y+70,STAGES[j],15,tone,h.bold,true,107)
		h.text(xx+59.5,y+96,HEALTH[j],14,h.white,h.body,true)
