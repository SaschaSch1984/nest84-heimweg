extends RefCounted
## Append-only extension of gear.gd. Native numeric IDs stay in the save.
## Static data is read once. State of each unique item lives on the player.
const RUNE_NAMES=["Zahn","Bastion","Herz","Fluss","Wind","Stern"]
const RUNE_BONUS=["+1 Angriff","+1 % Schutz","+4 Leben","+4 Mana","+1 % Tempo","+2 % Magie"]
const RUNE_TYPES=["attack","guard","life","mana","speed","magic"]
const RUNE_VALUES=[1,1,4,4,1,2]
const RUNE_COLOR=["ff8759","98ceff","ff7096","37ecdc","d7ff70","d29bff"]
const TILE=192
const PER_PAGE=100
const Beasts=preload("res://bestiary/catalog.gd")
const PACK_FIRST=1380
var custom=preload("res://arsenal/custom.gd").new()
var reward_sources={}
var legacy_rows=[]
var plans={}
var indices={}
var variant_end=0
var start=0
var base_end=0
var materials_list=[]
var materials_by_key={}
var sources={}
var by_design={}
var profiles=[]
var cache={}
var rows=[]
var lookup={}
var buckets=[[],[],[],[],[]]
var parent_ref
var pages={}
var worn_icons={}
var last_sheet
var sheet_name=""
var sets={}
var a:
	get:return parent_ref.get_ref()

func attach(inventory):
	parent_ref=weakref(inventory)
	start=inventory.ITEMS.size()
	var source=FileAccess.get_file_as_string("res://arsenal/catalog.json")
	var db=JSON.parse_string(source)
	if not db is Array or db.size()!=1387:
		push_error("Waffenkammer: Katalog fehlt oder hat die falsche Version.")
		return
	for i in db.size():
		var d=db[i]
		for field in ["school","rank","weight","style","sockets","value","width","job","look"]:
			d[field]=int(d[field])
		d.icon=i
		if i<PACK_FIRST:
			register(d)
		else:
			d.legacy=int(d.legacy)
			legacy_rows.append(d)
	custom.attach(self)
	var groups=JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/materials.json"))
	plans=JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/plans.json"))
	materials_list=groups.materials
	sources=groups.specials.duplicate()
	for enemy in groups.beasts:sources[enemy.key]=enemy.mat
	for m in materials_list:materials_by_key[m.key]=m
	# Each material/part combination is shared by all designs of its type.
	for code in plans.profiles:
		indices[code]={}
		for key in plans.profiles[code]:
			var p=plans.profiles[code][key]
			var m=materials_by_key[key]
			indices[code][key]=profiles.size()
			profiles.append({"mat":key,"material":m.name,"family":m.family,"tint":m.tint,"part":p.part,"surface":p.surface,"source":m.source,"units":int(p.units),"unit_price":int(m.price),"hardness":int(p.hp),"mode":p.mode,"delta":int(p.delta),"speed":p.speed,"mult":p.power,"tier":int(p.tier)})
	extend_catalog()

func register(d,enabled=true):
	var id=a.ITEMS.size()
	rows.append(d)
	lookup[d.key]=id
	if enabled:buckets[d.rank].append(id)
	a.ITEMS.append([d.title,d.rank,d.value,d.desc,d.slot,d.look,d.stat,d.width,d.job])
	d.base_id=id
	d.design=d.title
	d.merge({"mat":"","family":"","tint":"","part":"","surface":"","source":"","mode":"","hardness":100,"units":0,"unit_price":0})
	by_design[id]=[id]

func read_packs(packs):
	custom.read(self,packs)

# 0.8.7/8 slots begin immediately after the first 1,380 designs. The
# save freezes their extent on first use; reloading a different character
# rebuilds this table, never the character's inventory or saved references.
func reset_catalog():
	for i in range(custom.baseline,rows.size()):
		var d=rows[i]
		if d is Dictionary:lookup.erase(d.key)
	rows.resize(custom.baseline)
	a.ITEMS.resize(start+custom.baseline)
	buckets=custom.original_pools.duplicate(true)
	by_design.clear()
	for i in range(start,start+custom.baseline):by_design[i]=[i]
	worn_icons.clear()
	cache.clear()

func extend_catalog():
	var inventory=a
	for d in legacy_rows:register(d,false)
	base_end=inventory.ITEMS.size()
	for batch in plans.batches:
		var base=lookup[batch[0]]
		var d=rows[base-start]
		var group=indices[d.kind+"_"+str(d.weight)]
		for key in batch[1]:
			var index=group[key]
			var p=profiles[index]
			var id=inventory.ITEMS.size()
			var rank=maxi(d.rank,p.tier)
			var value=maxi(1,d.value+p.delta)
			rows.append(Vector2i(base,index))
			by_design[base].append(id)
			lookup[d.key+"@"+key]=id
			if not d.has("legacy"):buckets[rank].append(id)
			inventory.ITEMS.append([d.title+" · "+p.material,rank,value,d.desc,d.slot,d.look,d.stat,d.width,d.job])

	variant_end=inventory.ITEMS.size()

func is_variant(id):
	return id>=base_end and id<variant_end
func is_custom(id):
	return id>=start and id<start+rows.size() and rows[id-start] is Dictionary and rows[id-start].has("archived")

func get_item(id):
	if id<start or id>=start+rows.size():return {}
	if not is_variant(id):return rows[id-start]
	if id in cache:return cache[id]
	var ref=rows[id-start]
	var d=rows[ref.x-start].duplicate()
	var p=profiles[ref.y]
	d.merge(p,true)
	d.key+="@"+p.mat
	var item=a.ITEMS[id]
	d.title=item[0]
	d.rank=item[1]
	d.value=item[2]
	d.sockets=maxi(d.sockets,1+int(d.rank>=2)+int(d.rank==4))
	if d.slot=="weapon":
		d.delay*=p.speed
		d.power*=p.mult
	if cache.size()>=1536:cache.clear()
	cache[id]=d
	return d

func choices(id):
	var d=get_item(id)
	return [] if d.is_empty() else by_design[d.base_id]

func variant_for(id,key):
	var d=get_item(id)
	if d.is_empty():return -1
	if key=="":return d.base_id
	return lookup.get(rows[d.base_id-start].key+"@"+key,-1)

func stock(id):
	var d=get_item(id)
	return int(a.g.s.hw_stock.get(d.mat,0)) if is_variant(id) and not d.is_empty() else 0

func surcharge(id):
	var d=get_item(id)
	return maxi(0,d.units-stock(id))*d.unit_price if is_variant(id) and not d.is_empty() else 0

func consume(id):
	var d=get_item(id)
	if is_variant(id) and not d.is_empty():
		a.g.s.hw_stock[d.mat]=maxi(0,stock(id)-d.units)

func source_hint(enemy_key):
	if enemy_key is int:return reward_hint(enemy_key)
	return materials_by_key[sources[enemy_key]].name if enemy_key in sources else ""

func salvage(enemy_key):
	if not enemy_key in sources:return
	var key=sources[enemy_key]
	var store=a.g.s.hw_stock
	store[key]=store.get(key,0)+1

func reward_hint(id):
	if not reward_sources.has(id):return ""
	var entries=reward_sources[id]
	var best=entries[0]
	for row in entries:
		if row[1]>best[1]:best=row
	var other=" und %d weitere"%(entries.size()-1) if entries.size()>1 else ""
	return "Beute   ·   "+best[0]+"   ·   "+String.num(best[1],4).replace(".",",")+" % je Sieg"+other

func current():
	var s=a.g.s
	var id=s.worn.get("weapon",-1)
	if s.tough.get(id,100)<=0:return {}
	var source=get_item(id)
	if source.is_empty() or not ("smith" in a.g) or a.g.smith==null:return source
	var stats=a.g.smith.profile(id)
	if stats.is_empty():return source
	# Combat reads the effective profile, never modify the shared catalogue.
	var item=source.duplicate()
	for field in ["value","power","delay","hardness"]:
		if field in stats:item[field]=stats[field]
	return item

func init_save():
	var s=a.g.s
	custom.restore(self,s)
	# Named rewards belong to their designated enemies, even with chance 0.
	# They remain craftable and previously rolled treasures keep their IDs.
	reward_sources.clear()
	for enemy in Beasts.extras.values():
		if not enemy.has("drop"):continue
		var reward=lookup.get(enemy.drop,lookup.get("user/"+enemy.drop,-1))
		if reward<start or get_item(reward).get("archived",false):continue
		buckets[get_item(reward).rank].erase(reward)
		if not reward_sources.has(reward):reward_sources[reward]=[]
		reward_sources[reward].append([enemy.name.strip_edges(),float(enemy.get("drop_chance",100.))])
	s.merge({"hw_runes":{},"hw_wear_steps":0,"hw_stock":{"wood":6,"pig":3,"linen":3},"hw_abrasion":{}})
	s.hw_catalog=2
	sets.clear()
	# Ignore invalid sigils in edited/older saves. A socket never counts twice.
	var clean={}
	for key in s.hw_runes:
		if not key in lookup or not s.hw_runes[key] is Array:continue
		var rings=[]
		for n in s.hw_runes[key]:
			if n is int and n>=0 and n<RUNE_NAMES.size() and not n in rings:rings.append(n)
			if rings.size()>=get_item(lookup[key]).sockets:break
		if rings.size()>0:clean[key]=rings
	s.hw_runes=clean

func runes(id):
	return a.g.s.hw_runes.get(get_item(id).key,[]) if id>=start and id<start+rows.size() else []

func inscribe(id,index):
	if not a.work.allowed(4):return a.work.hint(4)
	var d=get_item(id)
	if d.is_empty() or index<0 or index>=RUNE_NAMES.size():return "Unbekannte Rune."
	if a.qty(id)==0:return "Nimm das Stück zuerst ins Gepäck."
	var s=a.g.s
	var list=runes(id).duplicate()
	var remove=index in list
	if remove:list.erase(index)
	else:
		if list.size()>=d.sockets:return "Alle Sockel sind belegt. Wähle eine eingesetzte Rune zum Entfernen."
		if s.coins<8:return "Du brauchst 8 Kupfer."
		s.coins-=8
		list.append(index)
	if list.is_empty():s.hw_runes.erase(d.key)
	else:s.hw_runes[d.key]=list
	a.dress()
	a.g.save_game()
	return RUNE_NAMES[index]+(" entfernt." if remove else " eingesetzt.")

func recount(ids,total):
	sets.clear()
	var seen={}
	var designs={}
	for id in ids:
		if id<start or id in seen or a.g.s.tough.get(id,100)<=0:continue
		seen[id]=true
		var d=get_item(id)
		if d.is_empty():continue
		if not d.base_id in designs:
			sets[d.school]=sets.get(d.school,0)+1
			designs[d.base_id]=true
		for n in runes(id):total[RUNE_TYPES[n]]+=RUNE_VALUES[n]
	for count in sets.values():
		if count>=2:total.life+=8
		if count>=4:total.attack+=3
		if count>=6:total.magic+=5

	var pair=pairing(current())
	if not pair.is_empty() and pair_active(pair):
		total[pair[1]]+=pair[2]

# Slot, statistic, amount, hint. Pair bonuses are independent of set and tier.
func pairing(d):
	match d.get("kind",""):
		"sword","rapier","saber":return ["offhand","guard",2,"Schild   +2 % Schutz"]
		"dagger","twin":return ["gloves","speed",2,"Armschutz   +2 % Tempo"]
		"axe","greataxe","hammer","mace","greatsword":return ["armor","attack",2,"Brustschutz   +2 Angriff"]
		"spear","halberd","scythe":return ["legs","life",8,"Beinschutz   +8 Leben"]
		"bow","longbow","crossbow","repeater":return ["quiver","attack",3,"Köcher   +3 Angriff"]
		"staff","wand","tome":return ["necklace","magic",4,"Amulett   +4 % Magie"]
	return []

func pair_active(pair):
	var id=a.g.s.worn.get(pair[0],-1)
	return id>=start and a.g.s.tough.get(id,100)>0

func count_set(id):
	var d=get_item(id)
	return sets.get(d.school,0) if not d.is_empty() else 0

static func band(hp):
	return 0 if hp>=70 else 1 if hp>=35 else 2 if hp>0 else 3

func clothe(cfg):
	var s=a.g.s
	var data={}
	for slot in s.worn:
		var id=s.worn[slot]
		if id<start or (slot=="head" and not s.shown):continue
		var d=get_item(id).duplicate()
		if d.is_empty():continue
		d.wear=band(s.tough.get(id,100))
		var list=runes(id)
		d.rune_color=RUNE_COLOR[list[0]] if list.size()>0 and d.wear<3 else ""
		if d.wear==3:cfg.glow.erase(slot)
		data[slot]=d
	if not data.is_empty():cfg.arsenal=data
	var fingers=[]
	var visible=false
	for hand in s.rings:
		var pieces=[]
		for id in hand:
			if id<start:continue
			var d=get_item(id).duplicate()
			if d.is_empty():continue
			d.wear=band(s.tough.get(id,100))
			var list=runes(id)
			d.rune_color=RUNE_COLOR[list[0]] if list.size()>0 and d.wear<3 else ""
			d.enchant=s.enchanted.get(id,-1) if d.wear<3 else -1
			pieces.append(d)
			visible=true
		fingers.append(pieces)
	if visible:cfg.ring_models=fingers

func spoil(id,n):
	if n<=0:return
	var g=a.g
	var before=g.s.tough.get(id,100)
	if before<=0:return
	var stats=g.smith.profile(id) if "smith" in g and g.smith!=null else {}
	if not stats.is_empty() or is_variant(id):
		var hardness=stats.get("hardness",get_item(id).get("hardness",100))
		var accrued=g.s.hw_abrasion.get(id,0)+100*n
		g.s.hw_abrasion[id]=accrued%hardness
		n=int(accrued/hardness)
		if n==0:return
	var after=maxi(0,before-n)
	g.s.tough[id]=after
	if after==0:g.toast(a.label(id)+" beschädigt   ·   In der Waffenkammer reparieren.")
	if band(after)!=band(before):a.dress()

func accessory_wear():
	var s=a.g.s
	s.hw_wear_steps+=1
	if s.hw_wear_steps%3!=0:return
	var extra=[]
	for k in ["necklace","pack","quiver","pouch"]:
		if s.worn.get(k,-1)>=start:extra.append(s.worn[k])
	for hand in s.rings:
		for id in hand:
			if id>=start:extra.append(id)
	if not extra.is_empty():spoil(extra[(s.hw_wear_steps/3-1)%extra.size()],1)

# Catalog enemies use their own level, including user-made variants.
# Separate chance from the unique item draw for deterministic boundary tests.
func beast_tier(key,roll):
	var base=clampi(int((Beasts.row(key)[3]-1)/3),0,3)
	match Beasts.rank(key):
		"Boss":return mini(4,base+2)
		"Elite":return mini(3,base+1) if roll<=45 else -1
	return base if roll<=15 else -1

func drop(u):
	var g=a.g
	if g.s.kill<=0:return
	var tier=-1
	if Beasts.matches(u.id):
		tier=beast_tier(u.id,randi_range(1,100))
	elif u.id in ["goblin","wolf","skeleton","wraith","slime","boss","dragon","titan"]:
		var special=u.id in ["boss","dragon","titan"]
		if not special and g.s.kill%7!=2:return
		var cap=clampi(int(g.s.lv/4),0,3)
		if special:cap=4 if u.id in ["dragon","titan"] else maxi(2,cap)
		tier=cap if special else randi_range(0,cap)
	if tier<0:return
	var pool=buckets[tier]
	if pool.is_empty():return
	var offset=randi_range(0,pool.size()-1)
	for i in pool.size():
		var id=pool[(offset+i)%pool.size()]
		if a.have(id)==0:
			a.award(id,1,true)
			return

# Scratches and chips follow the alpha silhouette. Keep a small cache of
# worn icons, so scrolling never builds all variant textures in memory.
func _aged_icon(atlas,source,id,stage):
	var key=id*4+stage
	if key in worn_icons:return worn_icons[key]
	if last_sheet==null or atlas.resource_path!=sheet_name:
		sheet_name=atlas.resource_path
		last_sheet=atlas.get_image()
	if last_sheet==null or last_sheet.get_width()<source.end.x or last_sheet.get_height()<source.end.y:return null
	var piece=last_sheet.get_region(Rect2i(source))
	if piece.is_empty():return null
	if get_item(id).get("recolored",false):custom.recolor(piece,rows[get_item(id).icon],get_item(id))
	if is_variant(id):preload("res://arsenal/finish.gd").apply(piece,get_item(id))
	var rng=RandomNumberGenerator.new()
	rng.seed=500+id
	for i in 12*stage:
		var p=Vector2(rng.randf_range(24,166),rng.randf_range(21,167))
		var len=rng.randi_range(9,43)
		var heading=Vector2(1,.51 if i%3 else -.28).rotated(rng.randf_range(-.25,.25))
		for j in len:
			var pt=Vector2i(p+heading*(j-len/2.0))
			if pt.x<0 or pt.y<0 or pt.x>=TILE or pt.y>=TILE-3:continue
			for r in 3:
				var pix=piece.get_pixel(pt.x,pt.y+r)
				if pix.a<.32:continue
				var tint=Color("fce3bc") if r==0 else Color("2c130f")
				piece.set_pixel(pt.x,pt.y+r,pix.lerp(tint,(.58 if r==0 else .92)*sin(PI*j/len)))
	if worn_icons.size()>=96:worn_icons.erase(worn_icons.keys()[0])
	var texture=ImageTexture.create_from_image(piece)
	worn_icons[key]=texture
	return texture

func draw_icon(h,id,center,size,preview_stage=-1):
	var d=get_item(id)
	if d.is_empty():return false
	var i=d.icon
	var page=int(i/PER_PAGE)
	if not page in pages:
		var filename="res://arsenal/icons/a%02d.png"%page
		if not ResourceLoader.exists(filename):return false
		if pages.size()>=14:pages.erase(pages.keys()[0])
		pages[page]=load(filename)
	var atlas=pages[page]
	var state=preview_stage if preview_stage>=0 else band(a.g.s.tough.get(id,100))
	var dst=Rect2(center-Vector2.ONE*size*.5,Vector2.ONE*size)
	var src=Rect2((i%10)*TILE,((i%PER_PAGE)/10)*TILE,TILE,TILE)
	var texture=null
	if preview_stage<0 and "forge_style" in a.g and a.g.forge_style!=null:texture=a.g.forge_style.icon(id,state)
	if texture==null and (state or d.mat!="" or d.get("recolored",false)):texture=_aged_icon(atlas,src,id,state)
	if texture!=null:
		h.draw_texture_rect(texture,dst,false,[Color.WHITE,Color("eed9c1"),Color("c69a7c"),Color("886564")][state])
	else:h.draw_texture_rect_region(atlas,dst,src)
	var list=runes(id)
	for j in list.size():
		var p=center+Vector2((j-(list.size()-1)*.5)*.136,.393)*size
		var col=Color(RUNE_COLOR[list[j]]) if state<3 else Color.GRAY
		h.gem(p.x,p.y,size*.072,Color("0c1a21"))
		h.gem(p.x,p.y,size*.051,col)
		h.gem(p.x,p.y,size*.022,Color.WHITE)
	if id in a.g.s.enchanted and state!=3:
		var tint=[Color("ff863d"),Color("7bdcff"),Color("86ffac")][a.g.s.enchanted[id]]
		var at=center+Vector2(.33,-.32)*size
		var radius=size*.10
		h.draw_circle(at,radius,Color("122330"))
		h.draw_arc(at,radius*.92,0,TAU,20,tint,maxf(1.,size*.011),true)
		h.gem(at.x,at.y,radius*.61,tint)
	if state==3:
		h.draw_line(center+Vector2(-1,1)*size*.30,center+Vector2(1,-1)*size*.30,Color("ff8672"),maxf(size*.026,1.5),true)
	return true
