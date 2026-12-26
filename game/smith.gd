extends RefCounted
## Central bridge to module 02. The module calculates proposals, this bridge
## changes the canonical inventory and commits via the game's single save writer.
const Forge=preload("res://forge810/forge.gd")
const Adapter=preload("res://forge810/adapter.gd")
const Coins=preload("res://coins810.gd")
const PHOENIX="hw1_necklace_0_0"
const SAVE_LIMIT=8388608

class Bench extends "res://forge810/workbench.gd":
	const Money=preload("res://coins810.gd")
	func _header() -> void:
		super._header()
		if _key=="hw1_necklace_0_0":
			_label(_canvas,496,6,577,23,"Phönix   ·   Rubin als Einlage schmieden und Amulett tragen",14,TEAL,BOLD,2)
	func _funds() -> String:
		return "%s   ·   %d Erz"%[Money.short(_forge.context.coins),_forge.context.ore]
	func _invoice() -> void:
		super._invoice()
		var costs=_quote.get("costs",{})
		for line in _summary.get_children():
			if line is Label and line.position==Vector2(98,285):
				line.text=_ui814("%s   +   %d Erz"%[Money.short(costs.get("coins",0)),costs.get("ore",0)])
				line.tooltip_text=Money.full(costs.get("coins",0))

var g
var forge=Forge.new()
var bench
var _session
var _revision=0
var _last={}
var _profiles={}
var _busy=false
var _hit=0
var _status={"ok":false,"errors":["Schmiede noch nicht bereit."]}

func _no(why):
	return {"ok":false,"errors":[why]}

func init_save():
	close()
	_session=g.s
	_revision+=1
	_hit=0
	_busy=false
	_profiles.clear()
	_last={}
	forge=Forge.new()
	_status=refresh()
	if _status.ok:
		g.s.forge810=forge.export_state()
		g.inv.recount()
	return _status

func sync_save():
	# The canonical block is already the committed result. Never overwrite
	# future or corrupt versions, even on a routine autosave.
	if is_same(g.s,_session) and _status.ok and not g.s.has("forge810"):
		g.s.forge810=forge.export_state()

func key_for(id):
	var d=g.inv.arsenal.get_item(id)
	return "" if d.is_empty() else Adapter.public_key(d)

func _id(key):
	var ar=g.inv.arsenal
	if key in ar.lookup and "user/"+key in ar.lookup:return -1
	return ar.lookup.get(key,ar.lookup.get("user/"+key,-1))

func _snapshot():
	var facts={}
	var data=g.s.get("forge810")
	if data is Dictionary and data.get("instances") is Dictionary:
		var neck=data.instances.get(PHOENIX)
		if neck is Dictionary and neck.get("parts") is Dictionary and neck.get("paid") is Dictionary:
			if neck.parts.get("gem")=="ruby" and neck.paid.get("gem")==1:
				facts[PHOENIX]={"relic":"phoenix"}
	var current=Adapter.snapshot(g,{"features":{"phoenix":true},"facts":facts})
	# A move, a new rune, a change of weapon memories or a purchase invalidates
	# every quote produced for the previous inventory, even if its price is equal.
	current.erase("revision")
	if current!=_last:
		_revision+=1
		_last=current.duplicate()
	current.revision=_revision
	return current

# Changes in basic attributes and mundane clothing do not require inspecting
# every stored item. A trade, a forge action or any personalised item still
# takes the full path, including validation on rollback.
func refresh_equipment():
	if _busy or active() or not _status.ok or not is_same(g.s,_session):return refresh()
	var state=g.s.get("forge810")
	if not state is Dictionary or state.get("v")!=1 or not state.get("instances") is Dictionary or not state.instances.is_empty() or not _profiles.is_empty():return refresh()
	var first=g.inv.arsenal.start
	for id in g.s.worn.values():
		if id>=first:return refresh()
	for row in g.s.rings:
		for id in row:
			if id>=first:return refresh()
	return _status

func refresh():
	if not is_same(g.s,_session):return _no("Bitte zuerst den Spielstand laden.")
	var ctx=_snapshot()
	_status=forge.init_state(g.s.get("forge810"),ctx)
	_profiles.clear()
	if _status.ok and g.s.get("forge810") is Dictionary:
		for key in g.s.forge810.get("instances",{}):
			if key not in ctx.owned or not ctx.owned[key].unlocked:continue
			var iid=forge.instance_for(key)
			var effect=forge.equipment_effects(iid)
			if effect.has("profile"):_profiles[_id(key)]=effect.profile
	return _status

func profile(id):
	if not is_same(g.s,_session):return {}
	return _profiles.get(id,{})

func active()->bool:
	return is_instance_valid(bench) and bench.visible

func can_open(id):
	if not g.inv.work.allowed(g.inv.work.job(id)):return false
	if not is_same(g.s,_session) or id<g.inv.arsenal.start or id>=g.inv.ITEMS.size():return false
	var d=g.inv.arsenal.get_item(id)
	if d.is_empty() or d.get("archived",false) or d.get("conflict",false) or _id(key_for(id))!=id:return false
	if g.inv.have(id)>0:return g.inv.have(id)==1 and g.inv.qty(id)==1
	# Ordinary package recipes stay on their original bench until first acquired.
	if d.has("archived"):return false
	return not d.has("legacy") or g.inv.have(d.legacy)>0

func open(key:String):
	if active() or not g.started or g.menu=="":return false
	var valid=refresh()
	if not valid.ok:
		g.closet.note=valid.errors[0]
		g.toast(g.closet.note)
		return false
	var d=forge.describe(key)
	if d.is_empty() or not can_open(_id(key)):
		g.closet.note="Dieser Bauplan ist nicht verfügbar."
		return false
	g.hud.reset_input()
	bench=Bench.new()
	g.hud.add_child(bench)
	bench.submitted.connect(_submitted)
	bench.closed.connect(close)
	bench.setup(forge,key)
	return true

func close():
	if is_instance_valid(bench):
		bench.hide()
		bench.queue_free()
	bench=null

func _submitted(plan):
	if not active():return
	var result=transact(plan,plan.action=="salvage")
	if not result.ok:
		refresh()
		bench.show_result(false,result.errors[0])
		return
	var p=result.plan
	var id=_id(p.key)
	var label=g.inv.label(id)
	if p.action=="salvage":
		g.closet.note="Eingeschmolzen   ·   "+label
	else:
		g.closet.note=("Gefertigt" if p.action=="craft" else "Umgeschmiedet")+"   ·   "+label+"   ·   "+Coins.short(p.costs.coins)
		if p.key==PHOENIX and p.record.parts.get("gem")=="ruby":
			g.closet.note="Phönix   ·   Angelegt rettet dich der Rubin einmal pro Spieltag."
	if g.closet.tab==6:
		g.closet.workshop.rebuild(g.closet,id)
	g.snd("loot")
	bench.show_result(true)

func _can_commit():
	return not _busy and is_same(g.s,_session) and g.started and not g.loading and not g.saving and not g.is_switching

func _allowed_to_remove(id):
	if id<g.inv.arsenal.start or g.inv.have(id)!=1 or g.inv.freeqty(id)!=1:return false
	var row=g.inv.arsenal.get_item(id)
	if row.is_empty() or row.get("archived",false) or row.get("conflict",false) or row.has("legacy"):return false
	var memory=g.s.saga.weapons.get(id,{})
	if memory.get("bond",0)>0 or memory.get("path",-1)>=0:return false
	if not _status.ok or not is_same(g.s,_session):return false
	var key=key_for(id)
	if _id(key)!=id:return false
	if g.s.forge810.instances.get(key,{}).get("heirloom",false):return false
	return true

func can_sell(id):
	return g.inv.work.allowed(6) and _allowed_to_remove(id)

func _backup():
	var b={}
	# Shallow copies suffice for immutable entries. Preset lists are edited in place.
	for name in ["coins","metal","reserve","hp","mp","forged","forge810","box_lv","box_xp"]:
		b[name]=g.s[name]
	for name in ["bag_items","copies","box","trade","specialty","hw_stock","hw_runes","hw_abrasion","tough","aliases","upgrades","dyed","enchanted"]:
		b[name]=g.s[name].duplicate()
	b.gearsets=g.s.gearsets.duplicate(true)
	b.weapons=g.s.saga.weapons.duplicate()
	return b

func _restore(b):
	var weapons=g.s.saga.weapons
	weapons.clear()
	weapons.merge(b.weapons)
	b.erase("weapons")
	g.s.merge(b,true)
	g.inv.recount()

func _remove(id,next):
	if not _allowed_to_remove(id) or not g.inv.subtract(id,1):return false
	var key=key_for(id)
	next.instances.erase(key)
	for other in next.instances.values():
		if other.skin==key:other.skin=""
	var s=g.s
	for name in ["aliases","dyed","upgrades","tough","enchanted","hw_abrasion"]:s[name].erase(id)
	s.hw_runes.erase(g.inv.arsenal.get_item(id).key)
	s.saga.weapons.erase(id)
	# Don't let a saved set equip a later replacement with the same catalogue ID.
	for preset in s.gearsets:
		if preset.is_empty():continue
		for slot in preset.worn.keys():
			if preset.worn[slot]!=id:continue
			if slot in ["weapon","armor"]:preset.worn[slot]=0 if slot=="weapon" else 6
			else:preset.worn.erase(slot)
		for hand in preset.rings:hand.erase(id)
	return true

func _apply(p,next):
	var s=g.s
	var a=g.inv
	if p.action=="phoenix":
		if s.hp>0 or s.day!=p.day:return false
		s.hp=maxf(1.,ceilf(g.maxhp()*p.restore_pct*.01))
		return true
	var id=_id(p.key)
	if id<a.arsenal.start or a.locked(id) or not a.work.allowed(a.work.job(id)):return false
	if p.action=="salvage":
		if not _remove(id,next):return false
		for mat in p.returns:
			if s.hw_stock.get(mat,0)>Coins.LIMIT-p.returns[mat]:return false
			s.hw_stock[mat]=s.hw_stock.get(mat,0)+p.returns[mat]
		return true
	var c=p.costs
	if c.ore>a.ore_total() or not Coins.debit(s,c.coins):return false
	a.use_ore(c.ore)
	for mat in c.stock:
		if c.stock[mat]>s.hw_stock.get(mat,0):return false
		s.hw_stock[mat]-=c.stock[mat]
	if p.action=="craft":
		if a.have(id)!=0:return false
		if a.carried()<a.capacity():a.deposit(id,1)
		elif a.can_box(id,1):a.store_in(s.box,id,1)
		else:return false
		s.forged+=1
		var job=a.ITEMS[id][8]
		s.trade[job]+=1
		if s.trade[job]==1:s.specialty[job]=0
		a.train(5 if job==3 else 2,false)
	elif p.action!="reforge" or a.qty(id)!=1:return false
	if a.have(id)!=1:return false
	if p.record.name!="":s.aliases[id]=p.record.name
	return true

func _finish(before,next):
	var ok=false
	if next.rev<=Forge.Ledger.MAX_REV:
		g.s.forge810=next
		g.inv.recount()
		if _status.ok and var_to_bytes(g.s).size()+4<SAVE_LIMIT:
			ok=g.save_game()==true
	if not ok:
		_restore(before)
		_busy=false
		return _no("Änderung zurückgenommen. Speicherplatz und Spielstand prüfen.")
	_revision+=1
	_busy=false
	g.inv.dress()
	return {"ok":true,"errors":[]}

func sell(id):
	if not _can_commit() or not refresh().ok or not can_sell(id):return false
	var income=int(g.inv.price(id)*.5)
	if g.s.coins>Coins.LIMIT-income:return false
	_busy=true
	var before=_backup()
	var next=forge.export_state()
	if not _remove(id,next):
		_busy=false
		return false
	next.rev+=1
	g.s.coins+=income
	return _finish(before,next).ok

func transact(plan,confirm=false):
	if not _can_commit():return _no("Die Schmiede ist gerade beschäftigt.")
	if not plan is Dictionary or plan.get("action") not in ["craft","reforge","salvage"]:
		return _no("Ungültiger Auftrag.")
	return _accept(plan,confirm)

func _accept(plan,confirm):
	if plan.get("action")!="phoenix":
		var j=g.inv.work.job(_id(plan.get("key","")))
		if not g.inv.work.allowed(j):return _no(g.inv.work.hint(j))
	_busy=true
	var live=_snapshot()
	var staged=forge.stage_transaction(plan,g.s.get("forge810"),live,confirm)
	if not staged.ok:
		_busy=false
		return staged
	if staged.expected.rev!=g.s.forge810.rev or staged.expected.revision!=_revision:
		_busy=false
		return _no("Der Bestand hat sich geändert.")
	var before=_backup()
	if not _apply(staged.plan,staged.next_state):
		_restore(before)
		_busy=false
		return _no("Besitz oder Vorrat hat sich geändert.")
	var result=_finish(before,staged.next_state)
	if result.ok:result.plan=staged.plan
	return result

func rescue(hit_id):
	if not _can_commit() or g.s.hp>0 or g.academy.trial():return false
	if not refresh().ok:return false
	var p=forge.plan_phoenix({"confirmed":true,"fatal":true,"target":"hero","hit_id":str(hit_id),"day":g.s.day})
	return p.ok and _accept(p,false).ok

func on_hit():
	if g.academy.trial():return {}
	var id=g.s.worn.get("weapon",-1)
	if id<g.inv.arsenal.start or not g.s.saga.weapons.has(id):return {}
	if not is_same(g.s,_session) or not _status.ok or g.s.tough.get(id,100)<=0:return {}
	var memory=g.s.saga.weapons[id]
	var xp=memory.xp
	if xp<1:return {}
	var key=key_for(id)
	# On a real hit only the held weapon changes. Do not validate thousands of
	# unrelated records or rebuild every profile in the middle of combat.
	if not forge.context.owned.has(key) and not refresh().ok:return {}
	var iid=forge.instance_for(key)
	if iid=="":return {}
	var facts=forge.context.owned[key]
	facts.memories=memory.duplicate(true)
	facts.level=g.saga.forge.level(memory)
	facts.hp=g.s.tough.get(id,100)
	facts.path=memory.get("path",-1)
	facts.bound=facts.path>=0 or memory.get("bond",0)>0
	_revision+=1
	forge.context.revision=_revision
	_hit+=1
	var result=forge.on_hit({"confirmed":true,"hit_id":"contact/"+str(_hit),"instance_id":iid,"previous_level":mini(50,1+int((xp-1)/6))})
	return result
