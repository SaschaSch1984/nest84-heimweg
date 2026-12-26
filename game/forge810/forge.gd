extends RefCounted
## Entry point for 01. This class has no tree, save path, inventory writes or RNG.
## Each staged change must be adopted by 01 together with the corresponding transaction.
const Recipes=preload("res://forge810/recipes.gd")
const Ledger=preload("res://forge810/ledger.gd")
const Effects=preload("res://forge810/effects.gd")
const LIMIT=8388608
const STAGES=[1,10,20,30,40,50]
var context={}
var rules=Recipes.new()
var _saved=Ledger.empty()
var _reverse={}
var _problem=""
var _environment={"wetness":0.0,"snow":0.0,"mud":0.0,"lod":0,"indoor":false}
var _hits={}

func init_state(saved,ctx):
	_reverse.clear()
	_hits.clear()
	_saved=Ledger.empty()
	rules=Recipes.new()
	context=ctx.duplicate() if ctx is Dictionary else {}
	_problem=""
	if not context.has("owned"):_problem="Vollständiger Besitzindex fehlt."
	if not context.get("arsenal") is Object or not is_instance_valid(context.arsenal) or not context.arsenal.has_method("get_item"):
		_problem="Der Waffenkatalog fehlt."
	for k in ["stock","owned"]:
		if not context.get(k,{}) is Dictionary:_problem="Ungültiger Inventarstand."
		else:context[k]=context.get(k,{})
	for k in ["coins","ore","revision"]:
		if not context.get(k,0) is int or context.get(k,0)<0:_problem="Ungültiger Kontostand."
		else:context[k]=context.get(k,0)
	var trade=context.get("trade",[0,0,0,0,0,0])
	if not trade is Array or trade.size()!=6 or not trade.all(func(x):return x is int and x>=0):_problem="Ungültige Berufsstufen."
	else:context.trade=trade
	if saved==null or (saved is Dictionary and saved.is_empty()):saved=Ledger.empty()
	if _problem=="":
		for mat in context.stock:
			if not mat is String or not context.stock[mat] is int or context.stock[mat]<0:
				_problem="Ungültiges Werkstofflager."
				break
	if _problem=="":
		for key in context.owned:
			if not Ledger.valid_key(key) or not context.owned[key] is Dictionary:
				_problem="Ungültiger Besitzindex."
				break
			var data=context.owned[key]
			for k in ["hp","level","path","enchant","stored_items"]:
				if data.has(k) and not data[k] is int:_problem="Ungültiger Ausrüstungszustand."
			for k in ["worn","stand","sealed","unlocked","protected","quest","bound","heirloom","irreplaceable","lent"]:
				if data.has(k) and not data[k] is bool:_problem="Ungültige Besitzmerkmale."
			if not data.get("rune_color","") is String or not data.get("alias","") is String:_problem="Ungültige Darstellung."
			if _problem!="":break
	if _problem=="" and (not context.get("max_bytes",Ledger.MAX_BYTES) is int or context.get("max_bytes",Ledger.MAX_BYTES)<0):
		_problem="Ungültiges Speicherbudget."
	if _problem=="":_problem=Ledger.validate(saved,self)
	if _problem!="":return _error(_problem)
	_saved=saved.duplicate(true)
	for key in _saved.instances:_reverse[_saved.instances[key].id]=key
	return {"ok":true,"errors":[],"bytes":var_to_bytes(_saved).size()}

func export_state():
	# Never replace a damaged or future state with an empty state.
	return _saved.duplicate(true) if _problem=="" else null

func _error(msg):
	return {"ok":false,"errors":[msg]}

func describe(key):
	if _problem!="" or not Ledger.valid_key(key) or not is_instance_valid(context.get("arsenal")):return {}
	var ar=context.arsenal
	var id=ar.lookup.get(key,ar.lookup.get("user/"+key,-1))
	if id<ar.start or (key in ar.lookup and "user/"+key in ar.lookup):return {}
	var d=ar.get_item(id).duplicate(true)
	d.key=key
	return d

func material(key):
	return context.arsenal.materials_by_key.get(key,{}).duplicate()

func parts_for(key):
	if _problem!="":return []
	return rules.slots(context.arsenal,describe(key),context.stock)

func instance_for(key):
	if _problem!="" or not Ledger.valid_key(key) or not context.owned.get(key) is Dictionary:return ""
	return _saved.instances.get(key,{}).get("id","alt/"+key)

func key_for(id):
	if _problem!="" or not id is String:return ""
	var key=_reverse.get(id,id.trim_prefix("alt/"))
	if id!="" and instance_for(key)==id:return key
	return ""

func _entry(key,d):
	if key in _saved.instances:return _saved.instances[key].duplicate(true)
	return Ledger.default_entry(key,d,rules,context.arsenal)

func _row(key):
	var d=describe(key)
	if d.is_empty() or instance_for(key)=="":return {}
	var row=context.owned[key].duplicate(true)
	row.merge({"instance_id":instance_for(key),"key":key,"slot":d.slot,"kind":d.kind,
		"base_key":key.get_slice("@",0),"archived":d.get("archived",false),"conflict":d.get("conflict",false)},true)
	return row

func _usable(key,d,skin):
	var item=describe(skin)
	if item.is_empty() or key==skin or item.kind!=d.kind or item.slot!=d.slot:return false
	if item.get("archived",false) or item.get("conflict",false):return false
	var facts=context.owned.get(skin)
	return facts is Dictionary and facts.get("unlocked",true)==true and not facts.get("lent",false) and facts.get("owner","hero")==context.get("hero","hero")

func appearances(key):
	var d=describe(key)
	var result=[]
	if d.is_empty() or _problem!="":return result
	for other in context.owned:
		if _usable(key,d,other):result.append({"key":other,"title":describe(other).title})
	result.sort_custom(func(x,y):return x.title.naturalnocasecmp_to(y.title)<0)
	return result

func current_request(key):
	var d=describe(key)
	if d.is_empty() or _problem!="":return {}
	var r=_entry(key,d)
	var alias=context.owned.get(key,{}).get("alias","")
	var n=alias if Ledger.valid_text(alias,32) and not alias.is_empty() else r.name
	return {"key":key,"parts":r.parts,"name":n,"mark":r.mark,"skin":r.skin,"buy_tier2":false,"instance_id":instance_for(key)}

func _components(d,parts):
	var result=rules.components(context.arsenal,d,parts)
	var fixed=rules.fixed(context.arsenal,d)
	for p in result:p.fixed=p.zone in fixed
	return result

static func stage_for(level):
	var stage=0
	for i in STAGES.size():
		if level>=STAGES[i]:stage=i
	return stage

func apply_environment(values):
	if not values is Dictionary:return _environment.duplicate()
	_environment.indoor=values.get("indoor",false)==true
	for k in ["wetness","snow","mud"]:
		var x=values.get(k,0)
		if not (x is int or x is float) or not is_finite(float(x)):x=0
		_environment[k]=0.0 if _environment.indoor else clampf(float(x),0.,1.)
	_environment.lod=clampi(values.lod,0,2) if values.get("lod") is int else 0
	return _environment.duplicate()

func _visual(key,d,r,facts):
	var skin=r.skin
	var view=d
	var record=r
	# A skin never imports stats, further skins, name, set flags, bond, or ownership.
	if skin!="" and _usable(key,d,skin):
		view=describe(skin)
		record=_entry(skin,view)
	var hp=clampi(int(facts.get("hp",100)),0,100)
	var level=clampi(int(facts.get("level",1)),1,50)
	var parts=_components(view,record.parts).filter(func(p):return not p.fixed)
	var label=facts.get("alias","") if r.name=="" else r.name
	return {"item":view.duplicate(true),"parts":parts,"instance_id":r.id,"key":key,"name":d.title if label=="" else label,
		"mark":r.mark,"quality":r.quality,"hp":hp,"wear":context.arsenal.band(hp),"stage":stage_for(level),"level":level,
		"path":facts.get("path",-1),"enchant":facts.get("enchant",-1) if hp>0 else -1,"rune_color":facts.get("rune_color","") if hp>0 else "",
		"environment":_environment.duplicate(),"skin_active":view.key!=key}

func visual_state(entity_id):
	var key=key_for(entity_id)
	var d=describe(key)
	if d.is_empty():return {}
	var r=_entry(key,d)
	r.name=current_request(key).name
	return _visual(key,d,r,context.owned[key])

func equipment_effects(instance_id):
	var key=key_for(instance_id)
	var d=describe(key)
	if d.is_empty():return {}
	var row=_row(key)
	var r=_entry(key,d)
	var result=Effects.equipment_effects(row,context)
	var stats=Recipes.stats(d,_components(d,r.parts),r.quality)
	result.profile=stats
	result.quality=r.quality
	# 01 already applies the old item stats. Only add the difference while worn.
	result.value_delta=stats.value-d.value if result.active else 0
	return result

func _worn():
	var rows=[]
	if _problem!="":return rows
	for key in context.owned:
		if context.owned[key].get("worn",false):rows.append(_row(key))
	return rows

func set_effects():
	var worn=_worn()
	return {"rose":Effects.rose_set(worn,context),"monster":Effects.special_set(worn,context)}

func on_hit(event):
	# VFX only. 01 advances the bond and provides the authoritative post-hit level.
	if not event is Dictionary or event.get("confirmed")!=true or event.get("test",false):return {}
	var hit=event.get("hit_id","")
	if not Ledger.valid_text(hit,144) or hit.is_empty() or hit in _hits:return {}
	var id=event.get("instance_id","")
	var row=_row(key_for(id))
	if row.is_empty() or row.get("archived",false) or row.get("conflict",false) or _blocked(row,false)!="" or not row.get("worn",false) or row.get("hp",0)<=0 or row.slot!="weapon":return {}
	if _hits.size()>=64:_hits.erase(_hits.keys()[0])
	_hits[hit]=true
	var visual=visual_state(id)
	var previous=event.get("previous_level",visual.level)
	return {"hit_id":hit,"instance_id":id,"visual":visual,"evolved":previous is int and stage_for(previous)<visual.stage}

func on_defeat(event):
	if _problem!="" or not event is Dictionary:return _error("Kein auswertbarer Sieg.")
	return Effects.on_defeat(event,context)

func _revision():
	return {"rev":_saved.rev,"revision":context.get("revision",0)}

func _blank():
	return {"ok":false,"errors":[],"confirm":false,"key":"","action":"craft","instance_id":"","quality":0,"quality_name":Recipes.GRADES[0],
		"stats":{},"before":{},"visual":{},"costs":{"coins":0,"ore":0,"stock":{},"buy":{},"missing":{},"used":{}},"job":"","required":0,"token":_revision()}

func _stop(plan,message):
	plan.errors.append(message)
	return plan

func _blocked(facts,destructive):
	if facts.get("owner","hero")!=context.get("hero","hero") or facts.get("lent",false):return "Das Stück ist verliehen oder gehört jemand anderem."
	if facts.get("location","bag")!="bag" or facts.get("stand",false):return "Nimm das Stück zuerst ins Gepäck."
	if not facts.get("unlocked",true) or facts.get("sealed",false):return "Das Stück ist gesperrt."
	if destructive:
		if facts.get("worn",false):return "Lege das Stück zuerst ab."
		if facts.get("bound",false) or facts.get("path",-1)>=0:return "Die Waffenbindung schützt dieses Stück."
		for flag in ["protected","irreplaceable","heirloom","quest"]:
			if facts.get(flag,false):return "Dieses Stück ist geschützt."
		if facts.get("stored_items",0):return "Leere das Geheimfach zuerst."
	return ""

func preview_recipe(request):
	return plan_craft(request)

func plan_craft(request):
	var plan=_blank()
	if _problem!="":return _stop(plan,_problem)
	if not request is Dictionary:return _stop(plan,"Ungültige Anfrage.")
	if not context.has("arsenal"):return _stop(plan,"Keine Initialisierung.")
	var key=request.get("key","")
	var d=describe(key)
	if d.is_empty():return _stop(plan,"Unbekannter Ausrüstungsschlüssel.")
	plan.key=key
	var iid=instance_for(key)
	var reforge=iid!=""
	var facts=context.owned.get(key,{})
	var old=_entry(key,d)
	plan.action="reforge" if reforge else "craft"
	plan.instance_id=iid if reforge else "esse/"+str(_saved.rev+1)
	plan.before=Recipes.stats(d,_components(d,old.parts),old.quality)
	plan.stats=plan.before.duplicate()
	plan.visual=_visual(key,d,old,facts)
	if request.get("instance_id","")!=iid:return _stop(plan,"Besitz hat sich geändert. Werkbank erneut öffnen.")
	if key in _saved.instances and not reforge:return _stop(plan,"Bestehendes Exemplar mit der Besitzverwaltung abgleichen.")
	if d.get("archived",false) or d.get("conflict",false):return _stop(plan,"Paket fehlt oder ist inkompatibel.")
	if d.has("archived") and not reforge:return _stop(plan,"Paketstücke über die bisherige Werkbank herstellen.")
	if reforge:
		var why=_blocked(facts,false)
		if why!="":return _stop(plan,why)
	elif not context.get("can_receive",true):plan.errors.append("Im Gepäck oder in der Itembox fehlt Platz.")
	if not reforge and d.has("legacy") and key.get_slice("@",0) not in context.get("originals",[]):plan.errors.append("Das Original fehlt als Vorlage.")
	var parts=request.get("parts",old.parts if reforge else {})
	if not parts is Dictionary or parts.size()>6:return _stop(plan,"Bauteilliste prüfen.")
	# Dot syntax creates StringName keys. The saved schema always uses String.
	var canonical={}
	for z in parts:
		if not (z is String or z is StringName) or not parts[z] is String:return _stop(plan,"Ungültiges Bauteil.")
		canonical[str(z)]=parts[z]
	parts=canonical
	parts.merge(rules.fixed(context.arsenal,d))
	var reason=rules.validate_parts(context.arsenal,d,parts)
	if reason!="":return _stop(plan,reason)
	var name=request.get("name","")
	var mark=request.get("mark","")
	var skin=request.get("skin",old.skin)
	var confirmed=request.get("buy_tier2",false)
	if not Ledger.valid_text(name,32) or not Ledger.valid_text(mark,12) or not confirmed is bool:
		return _stop(plan,"Name bis 32 und Zeichen bis 12 Zeichen ohne Steuerzeichen eingeben.")
	if not Ledger.valid_text(skin,136):return _stop(plan,"Ungültige Erscheinung.")
	if skin!="" and skin!=old.skin and not _usable(key,d,skin):return _stop(plan,"Nur ein eigenes passendes Stück kann als Vorlage dienen.")
	var current=current_request(key)
	if name=="":name=current.name
	if mark=="":mark=old.mark
	if not reforge and parts.is_empty():plan.errors.append("Wähle mindestens einen Werkstoff.")
	var selected=_components(d,parts)
	var cost=Recipes.price(context,d,selected,old.parts if reforge else {},reforge,confirmed,plan.errors)
	plan.merge(cost,true)
	var quality=old.quality if reforge and cost.changed==0 else Recipes.grade(selected,context.trade[d.job])
	if reforge and cost.changed==0 and name==current.name and mark==old.mark and skin==old.skin:plan.errors.append("Wähle zuerst eine Änderung.")
	var paid={}
	for p in selected:
		if not reforge or old.parts.get(p.zone,"")!=p.mat:paid[p.zone]=p.units
		elif p.zone in old.paid:paid[p.zone]=old.paid[p.zone]
	var record={"id":plan.instance_id,"parts":parts,"name":name,"mark":mark,"skin":skin,"quality":quality,"paid":paid,"heirloom":old.heirloom or facts.get("heirloom",false)}
	plan.quality=quality
	plan.quality_name=Recipes.GRADES[quality]
	plan.stats=Recipes.stats(d,selected,quality)
	plan.visual=_visual(key,d,record,facts)
	plan.request={"key":key,"parts":parts.duplicate(),"instance_id":iid,"name":name,"mark":mark,"skin":skin,"buy_tier2":confirmed}
	plan.record=record
	plan.ok=plan.errors.is_empty()
	return plan

func plan_salvage(request):
	var iid=request.get("instance_id","") if request is Dictionary else ""
	var key=key_for(iid)
	var plan={"action":"salvage","key":key,"instance_id":iid,"request":{"instance_id":iid},"ok":false,"errors":[],"returns":{},"token":_revision()}
	if _problem!="":return _stop(plan,_problem)
	if key=="":return _stop(plan,"Kein eigenes Exemplar gefunden.")
	var d=describe(key)
	if d.is_empty() or d.has("legacy") or d.get("archived",false) or d.get("conflict",false):return _stop(plan,"Vorlage oder geschütztes Einzelstück.")
	var why=_blocked(context.owned[key],true)
	if why!="":return _stop(plan,why)
	var r=_entry(key,d)
	if r.heirloom:return _stop(plan,"Erbstücke sind geschützt.")
	var amounts={}
	for z in r.paid:
		var mat=r.parts[z]
		amounts[mat]=amounts.get(mat,0)+r.paid[z]
	for mat in amounts:
		var n=int(amounts[mat]/2)
		if n>0:plan.returns[mat]=n
	if plan.returns.is_empty():return _stop(plan,"Keine verwertbare, belegte Werkstoffmenge vorhanden.")
	plan.ok=true
	return plan

func plan_phoenix(event):
	if _problem!="" or not event is Dictionary or not context.get("day") is int:return _error("Keine Rettungsanfrage.")
	var plan=Effects.plan_rescue(event,_worn(),context,_saved.phoenix_day)
	plan.action="phoenix"
	plan.token=_revision()
	plan.request={}
	for field in ["day","target","hit_id","confirmed","fatal"]:
		if field in event:plan.request[field]=event[field]
	return plan

## Second phase: ALWAYS called by 01 with current authoritative snapshots.
## Return proposed replacement, not a side effect. 01 must CAS the token, check
## inventory/capacity, clear consumed-item links, adopt the result and save once.
func stage_transaction(plan,live_saved,live_context,confirm_salvage=false):
	if not plan is Dictionary or plan.get("ok")!=true or not plan.get("request") is Dictionary:
		return _error("Ungültiger Plan.")
	var fresh=get_script().new()
	var checked=fresh.init_state(live_saved,live_context)
	if not checked.ok:return checked
	if plan.get("token")!=fresh._revision():return _error("Stand geändert. Bitte nochmals prüfen.")
	var other
	match plan.get("action",""):
		"salvage":
			if confirm_salvage!=true:return _error("Einschmelzen muss bestätigt werden.")
			other=fresh.plan_salvage(plan.request)
		"craft","reforge":other=fresh.plan_craft(plan.request)
		"phoenix":other=fresh.plan_phoenix(plan.request)
		_:return _error("Unbekannte Aktion.")
	if not other.ok:return other
	# Weather may have changed between opening the workbench and confirmation.
	var lhs=plan.duplicate()
	var rhs=other.duplicate()
	lhs.erase("visual")
	rhs.erase("visual")
	if lhs!=rhs:return _error("Vorschau veraltet. Kosten oder Bedingungen haben sich geändert.")
	var next=fresh.export_state()
	match other.action:
		"salvage":next.instances.erase(other.key)
		"phoenix":next.phoenix_day=other.day
		_:next.instances[other.key]=other.record.duplicate(true)
	next.rev+=1
	var problem=Ledger.validate(next,fresh)
	if problem!="":return _error(problem)
	var bytes=var_to_bytes(next).size()
	if bytes>fresh.context.get("max_bytes",Ledger.MAX_BYTES):return _error("Restliches Speicherbudget reicht nicht.")
	return {"ok":true,"errors":[],"plan":other,"next_state":next,"expected":fresh._revision(),"bytes":bytes}
