extends RefCounted
const Coins=preload("res://coins810.gd")
## Only the remaining rows are saved. Deposits share the real inventory backend.
var g
var key=""
var caption=""
var depot=""
var note=""
var pages=[0,0]
const SIZE=24
const WORDS={"metal":"Erz","pots":"Heiltrank","coins":"Kupfer","lp":"Lernpunkt","plant":"Quellkraut","xp":"Erfahrung","quest":"Miras Frachtbrief","cash":"Ersatz in Kupfer"}
const NEAR=[Vector2(-13,34),Vector2(-76,11),Vector2(75,10),Vector2(-53,54),Vector2(-4,-65),Vector2(-44,99),Vector2(-127,-95),Vector2(91,100),Vector2(6,-119),Vector2(145,32),Vector2(5,-186),Vector2(-149,156)]
func init_save():
	g.s.merge({"treasures86":{}})
func clear():
	key=""
	depot=""
func tick(_dt):pass

func spawn():
	if g.room!="":return
	var sites=NEAR.duplicate()
	for k in g.landscape.SITES:sites.append(g.landscape.SITES[k]+Vector2(7,-7))
	for line in g.landscape.Routes.TRAILS.slice(0,16):
		sites.append(line[line.size()/2]+Vector2(4,4))
		sites.append(line.back()+Vector2(4 if sites.size()%4==1 else -4,3))
	for i in sites.size():
		var id="find86_"+str(i)
		var spot=g.freepoint(sites[i])
		if spot.distance_to(sites[i])>14:continue
		for offset in [Vector2(4,4),Vector2(-3,-6),Vector2(-8,0),Vector2(8,3)]:
			if not g.lives.reserved(spot) and not g.npcs.values().any(func(n):return n.p.distance_squared_to(spot)<12):break
			spot=g.freepoint(sites[i]+offset)
		if spot.distance_to(sites[i])>16:continue
		g.new_npc(id,spot,"","Reisetruhe" if i<12 else "Wegschatz")
		model(id)
	model("box")

func plank(root,p,dim,c):
	var b=BoxMesh.new()
	b.size=dim
	var material=StandardMaterial3D.new()
	material.albedo_color=Color(c)
	material.metallic=.59 if c=="dab36a" else .1
	material.roughness=.56
	b.material=material
	var m=MeshInstance3D.new()
	m.mesh=b
	m.position=p
	root.add_child(m)
func model(id):
	var n=g.npcs[id]
	var base=n.ob
	n.fixed=true
	base.position=g.v3(n.p)
	base.rotation.y=.33*sin(n.p.x)
	var marker=base.get_child(0)
	marker.position.y=1.27
	marker.scale*=.52
	plank(base,Vector3(0,.29,0),Vector3(1.31,.53,.77),"351e17")
	for side in [-1,1]:
		for i in 3:plank(base,Vector3(0,.122+i*.166,.39*side),Vector3(1.32,.151,.033),"83401d" if i!=1 else "995329")
		plank(base,Vector3(.485*side,.29,0),Vector3(.096,.55,.849),"374149")
		for face in [-1,1]:
			for y in [.12,.42]:plank(base,Vector3(.485*side,y,.434*face),Vector3(.047,.048,.04),"dab36a")
	var lid=Node3D.new()
	base.add_child(lid)
	n.lid=lid
	lid.position=Vector3(0,.54,-.405)
	for i in 4:
		plank(lid,Vector3(0,.042+.068*i,.405),Vector3(1.34,.073,.827-.123*i),"844729" if i>0 else "dab36a")
		for side in [-1,1]:plank(lid,Vector3(side*.485,.045+.068*i,.405),Vector3(.11,.08,.865-.123*i),"374149")
	for side in [-1,1]:plank(lid,Vector3(0,.024,.405+side*.435),Vector3(.198,.238,.068),"dab36a")
	plank(base,Vector3(0,.564,0),Vector3(1.07,.038,.61),"231910")
	refresh(id)
func refresh(id):
	if id not in g.npcs or not g.npcs[id].has("lid"):return
	var opened=g.s.treasures86.has(id) and g.s.treasures86[id].is_empty()
	g.npcs[id].lid.rotation.x=-1.42 if opened else 0.
	g.npcs[id].ob.get_child(0).visible=not opened
	if opened:g.npcs[id].title="Leere Truhe"

func interact(k):
	if k=="box" and g.room=="" and g.available(k):
		open(k,"Fundkiste am alten Posten",[["pots",1],["coins",15],["quest",1]])
	elif k.begins_with("find86_") and g.room=="":
		var rng=RandomNumberGenerator.new()
		rng.seed=hash([k,g.s.wild_seed])
		var distance=g.npcs[k].p.length()
		var result=[["coins",rng.randi_range(6,23)+int(distance/48)],["pots",rng.randi_range(1,3)],["metal",rng.randi_range(1,4)]]
		if distance>400:result.append(["xp",45])
		var goods=[]
		for i in g.inv.arsenal.start:
			var row=g.inv.ITEMS[i]
			if row[4] in ["food","ring"] and row[1]<=2 and not g.inv.locked(i):goods.append(i)
		if not goods.is_empty():result.append([goods[rng.randi()%goods.size()],1])
		# Old rewards keep their order. Roll one new design only at first opening.
		if not k in g.s.treasures86:
			var tier=clampi(int(distance/260.0),0,3)
			# Four resources without a monster source, once per site.
			var mat=["ebony","slate","antler","ruby"][int(k.get_slice("_",1))%4]
			result.append(["mat_"+mat,2])
			var pool=g.inv.arsenal.buckets[tier]
			var begin=0 if pool.is_empty() else rng.randi_range(0,pool.size()-1)
			for offset in pool.size():
				var candidate=pool[(begin+offset)%pool.size()]
				if g.inv.have(candidate)==0:
					result.append([candidate,1])
					break
		open(k,"Reisetruhe" if distance<190 else "Wegschatz",result)
	elif k=="depot" and g.room=="gilde":open("","Gildendepot",[],"chest_items")
	elif k=="stockpile" and g.room in ["pocket","hof"]:
		if g.room=="pocket" and not g.s.box_lv:
			g.closet.open(3,"box")
		else:open("","Itembox" if g.room=="pocket" else "Gildendepot",[],"box" if g.room=="pocket" else "chest_items")
	else:return false
	return true

func house():
	if g.room!="haus" or not g.s.house:return
	open("haus","Haustruhe",[] if "haus" in g.s.chests else [["metal",2],["pots",2]],"chest_items")

func dungeon(n):
	var item=[8,3,9,4,10,g.inv.find("pack",5),g.inv.find("cloak",7),g.inv.find("offhand",7),g.inv.find("head",7),g.inv.find("pack",6)][n-1]
	var rows=[[item,1],["coins",20*n],["pots",1],["lp",1],["xp",25*n]]
	open(g.room,"Schatz der Tiefe  ·  Etage "+str(n),[] if g.room in g.s.chests else rows)

func open(id,title,rows,store=""):
	key=id
	caption=title
	depot=store
	note=""
	pages=[0,0]
	if id!="" and not id in g.s.treasures86:
		g.s.treasures86[id]=rows
		g.save_game()
	g.route.clear()
	g.show_screen("loot86")

func rewards():
	return g.s.treasures86.get(key,[])
func list_for(right):
	var rows=[]
	if right:
		for item in rewards():rows.append([item[0],item[1],"take"])
		if depot!="":
			for i in g.s[depot]:rows.append([i,g.s[depot][i],"out"])
	else:
		for i in g.s.bag_items:
			var n=g.inv.freeqty(i)
			if n>0:rows.append([i,n,"in" if depot!="" and i not in [0,6] else ""])
		for label in ["pots","metal","plant","coins","lp"]:
			if g.s[label]>0:rows.append([label,g.s[label],""])
		for i in g.s.bag_items:
			if g.inv.worn(i)>0:rows.append([i,g.inv.worn(i),"worn"])
	return rows

func take(row):
	var obj=row[0]
	var n=row[1]
	if typeof(obj)==TYPE_INT:
		if not g.inv.award(obj,n):
			g.gain(0,15)
			note="Bereits im Besitz. Händlerersatz von 15 Kupfer erhalten."
		elif "Gildendepot" in g.inv.notice or "Itembox" in g.inv.notice:note=g.inv.notice
	elif obj.begins_with("mat_"):
		var mat=obj.trim_prefix("mat_")
		g.s.hw_stock[mat]=g.s.hw_stock.get(mat,0)+n
	elif obj=="xp":g.gain(n,0)
	elif obj!="quest":g.s[obj]+=n
	rewards().erase(row)
	if rewards().is_empty():
		if key==g.room and key not in g.s.chests:
			g.s.chests.append(key)
			if g.dungeon():
				g.npcs.chest.title="Leere Truhe"
				g.track="seal" if not key in g.s.events else "stairs"
		if key=="box" and g.available("box"):
			g.story.collect("box")
			note="Fracht geborgen. Bring Mira den Frachtbrief."
		refresh(key)

func act(id):
	if g.menu!="loot86":return
	var op=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	var dir=int(id.get_slice(":",2))
	if op=="page":
		pages[i]=maxi(0,pages[i]+dir)
		return
	note=""
	if op=="all":
		for row in rewards().duplicate():take(row)
		if depot!="":
			for item in g.s[depot].keys():
				var msg=g.inv.transfer(item,depot,false,true)
				if not msg.begins_with("Umgelagert"):note=msg
	elif op=="take" and i>=0 and i<rewards().size():take(rewards()[i])
	elif op in ["in","out"] and depot!="" and i>=0 and i<g.inv.ITEMS.size():note=g.inv.transfer(i,depot,op=="in",dir==1)
	else:return
	g.snd("loot")
	if note=="":note="Alles eingepackt." if list_for(true).is_empty() else "Eingepackt."
	g.save_game()

func draw(h):
	var p=h.pane(caption,"Freie Plätze   %d / %d      ·      %s      ·      %d Erz      ·      %d Heiltränke"%[maxi(0,g.inv.capacity()-g.inv.carried()),g.inv.capacity(),Coins.full(g.s.coins),g.s.metal,g.s.pots])
	var x=p.x
	var y=p.y
	for side in 2:
		var a=x+side*544
		var rows=list_for(side==1)
		var color=h.gold if side else h.cyan
		var end=maxi(1,ceili(rows.size()/float(SIZE)))
		pages[side]=clampi(pages[side],0,end-1)
		var page=pages[side]
		h.box(a,y,518,401,h.panel,h.edge,5)
		h.text(a+17,y+9,"Truheninhalt" if side else "Mein Inventar",23,color,h.serif)
		if end>1:
			h.btn(a+351,y+8,43,35,"‹","loot86:page:%d:-1"%side if page>0 else "",3,24)
			h.text(a+428,y+16,"%d / %d"%[page+1,end],15,h.white,h.bold,true)
			h.btn(a+461,y+8,43,35,"›","loot86:page:%d:1"%side if page+1<end else "",3,24)
		else:h.text(a+486,y+16,str(rows.size()),17,color,h.bold,true)
		var focus=""
		var help="Anklicken zum Nehmen" if side else ("Anklicken zum Einlagern" if depot!="" else "Grüne Raute   ·   Ausgerüstet")
		if rows.is_empty():help="Die Truhe ist leer." if side else "Dein Gepäck ist leer."
		for j in SIZE:
			var idx=page*SIZE+j
			var xx=a+14+(j%8)*62
			var yy=y+54+int(j/8)*99
			if idx>=rows.size():
				h.box(xx,yy,57,57,h.ink,Color("443937"),3)
				continue
			var row=rows[idx]
			var id=row[0]
			var action=row[2]
			var label=""
			var pos=Vector2(xx+28.5,yy+28.5)
			var clickable=action in ["in","out","take"]
			var stack=row[1]>1 and action in ["in","out"]
			var prefix=("loot86:"+action+":"+str(idx if action=="take" else id)) if clickable else ""
			var over=h.keyrect(xx,yy,57,57,prefix)
			var col=g.inv.COLORS[g.inv.ITEMS[id][1]] if id is int else color
			g.closet.frame_cell(xx,yy,57,col,over)
			if id is int:
				label=g.inv.label(id)
				g.closet.icon(id,pos,col,.88)
			else:
				label=g.inv.arsenal.materials_by_key[id.trim_prefix("mat_")].name if id.begins_with("mat_") else WORDS[id]
				if id=="pots":h.draw_texture_rect(h.rose.ICONS[0],Rect2(xx+3,yy+3,51,51),false)
				elif id=="coins":
					label=Coins.full(row[1])
					h.purse.emblem(h,pos,18,Coins.metal(row[1]))
				elif id=="plant":
					for k in 5:h.draw_circle(pos+Vector2.UP.rotated(k*TAU/5.)*10,8,h.green)
					h.gem(pos.x,pos.y,9,h.gold)
				else:
					h.gem(pos.x,pos.y,18,h.gold if id=="xp" else color)
					h.gem(pos.x,pos.y,14,Color("322837"))
					h.text(pos.x,yy+17,"EP" if id=="xp" else label.left(1),15,color,h.serif,true)
			if action=="worn":h.gem(xx+9,yy+9,6,h.green)
			if row[1]>1 and (id is int or id!="coins"):
				h.box(xx+21,yy+37,35,19,h.ink,Color.TRANSPARENT,2)
				h.text(xx+38,yy+39,"×"+str(row[1]),13,h.white,h.bold,true,33)
			if stack:h.btn(xx,yy+60,57,28,"Alle",prefix+":1",3,13)
			else:
				var caption_short=Coins.short(row[1]) if id is String and id=="coins" else label
				if id is int and h.bold.get_string_size(h.local814(label),HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>57:
					var item_type=g.inv.ITEMS[id][4]
					var slot_idx=g.inv.SLOTS.find(item_type)
					caption_short={"weapon":"Waffe","offhand":"Zweit","pouch":"Beutel","ring":"Ring","tool":"Gerät","food":"Proviant","shoulder":"Schulter"}.get(item_type,g.inv.SLOTNAMES[slot_idx] if slot_idx>=0 else "Stück")
				h.text(pos.x,yy+61,g.closet.fit_label(caption_short,58),13,h.white,h.bold,true,58)
			if over:
				focus=label+"   ·   "+{"in":"Einlagern","out":"Nehmen","take":"Nehmen","worn":"Angelegt","":"Im Gepäck"}[action]
		h.line(a+15,y+346,488)
		h.text(a+259,y+361,focus if focus!="" else help,16,color if focus!="" else h.sub,h.bold,true,485)
	h.text(x+1,y+416,note if note!="" else "Jeder Fund bleibt in der Truhe, bis du ihn mitnimmst." if depot=="" else "Angelegte Ausrüstung bleibt am Körper.",16,h.sub,h.body,false,640)
	h.text(x+1,y+454,"Esc   ·   Schließen",15,h.muted,h.bold)
	h.btn(x+681,y+418,380,58,"Alles nehmen" if not list_for(true).is_empty() else "Schließen","loot86:all" if not list_for(true).is_empty() else "back",1,20)
