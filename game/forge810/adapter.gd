extends RefCounted
## Optional read-only connector. Call after Arsenal.init_save() and saga.init_save().
## 01 supplies policy extras for new features, loans, stash, stands and protection.
## Never run this on every frame. Rebuild on inventory change and just before a transaction.
static func public_key(d):
	return d.key.trim_prefix("user/") if d.has("archived") else d.key

static func snapshot(g,policy={}):
	var a=g.inv
	var ar=a.arsenal
	var s=g.s
	var ids={}
	for i in s.bag_items:ids[i]="bag"
	for group in ["chest_items","box","vault"]:
		for i in s[group]:
			if s[group][i]>0 and i not in ids:ids[i]=group
	var owned={}
	var originals=[]
	for old in ar.legacy_rows:
		if a.have(old.legacy)>0:originals.append(old.key)
	var bonds=s.get("saga",{}).get("weapons",{})
	for i in ids:
		if not i is int or i<0 or i>=a.ITEMS.size():continue
		if i<ar.start:continue
		var d=ar.get_item(i)
		if d.is_empty():continue
		var key=public_key(d)
		# Keep damaged / colliding package slots outside forge operations.
		if d.has("archived") and (key.begins_with("?") or key in ar.lookup):continue
		var b=bonds.get(i,{})
		var rings=ar.runes(i)
		var loan=ids[i]=="vault"
		var rarity=d.has("legacy") or d.get("archived",false) or d.get("conflict",false)
		var alias=s.aliases.get(i,"")
		var info={
			"worn":a.worn(i)>0,"bound":b.get("path",-1)>=0 or b.get("bond",0)>0,
			"protected":rarity or a.have(i)!=1,"irreplaceable":rarity,"lent":loan,
			"location":ids[i],"owner":policy.get("hero","hero"),"hp":s.tough.get(i,100),"level":mini(50,1+int(b.get("xp",0)/6)),
			"path":b.get("path",-1),"enchant":s.enchanted.get(i,-1),"alias":alias,
			"rune_color":ar.RUNE_COLOR[rings[0]] if not rings.is_empty() else "",
			"runes":rings.duplicate(),"upgrade":s.upgrades.get(i,0),"memories":b.duplicate(true),
			"unlocked":not a.locked(i) and not d.get("archived",false)
		}
		var extra=policy.get("facts",{}).get(key,{})
		for k in ["unlocked","black_rose","relic","curse","location","owner","heirloom","stand","sealed","stored_items","cosmetic","quest","lent","protected","irreplaceable","bound"]:
			if k not in extra:continue
			if k in ["lent","protected","irreplaceable","bound"] and info[k]:continue
			if k=="unlocked" and not info[k]:continue
			info[k]=extra[k]
		owned[key]=info
	var ctx={"arsenal":ar,"owned":owned,"coins":s.coins,"ore":a.ore_total(),"stock":s.hw_stock.duplicate(),"trade":s.trade.duplicate(),
		"hero":"hero","hammer":18 in s.bag_items,"originals":originals,"day":s.day,"rose":s.rose,
		"rose_academy":g.academy.unlocked(2),"revision":policy.get("revision",0),"can_receive":a.carried()<a.capacity() or a.can_box(ar.start,1)}
	for k in ["features","profession_pct","form_yields","max_bytes","hero","can_receive","settled_encounters"]:
		if k in policy:ctx[k]=policy[k]
	return ctx
