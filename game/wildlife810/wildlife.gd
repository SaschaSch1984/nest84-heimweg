extends RefCounted
## One instance per save slot. The main game owns all world actions.
const R=preload("res://wildlife810/record.gd")
const T=R.T
const Eco=T.Eco
const Tales=preload("res://wildlife810/tales.gd")
const Journal=preload("res://wildlife810/journal.gd")
const Brain=preload("res://wildlife810/behavior.gd")
const RangeRules=preload("res://wild86.gd")
const MAX_WILD=24
const MAX_HISTORY=240
const MAX_TRANSIENT=256
const MAX_BONDS=40
const MAX_TEST=MAX_TRANSIENT+MAX_HISTORY+1
const VERSION=1
const SOFT_BYTES=1800000
var _seed:=0
var _period:=0
var _all:Dictionary={}
var _live:Dictionary={}
var _slots:Dictionary={}
var _follower:=""
var _brain=Brain.new()
var _stories=Tales.new()
var _book=Journal.new()
var _weather:Dictionary={}
var _lod:Dictionary={}
var _test:Dictionary={}
var _ready:=false

func init_state(saved:Variant,context:Dictionary)->Dictionary:
	_ready=false
	_all.clear()
	_live.clear()
	_slots.clear()
	_test.clear()
	_lod.clear()
	_brain.reset()
	_follower=""
	_weather={"wetness":0.,"snow":0.,"mud":0.,"lod":0,"night":false}
	if not context.get("wild_seed") is int:return {"ok":false,"error":"wild_seed"}
	_seed=context.wild_seed
	_period=R.integer(context.get("period"),0,R.MAX_WATCH,0)
	var src:Dictionary=saved if saved is Dictionary else {}
	if not src.is_empty() and (src.get("v")!=VERSION or src.get("wild_seed",_seed)!=_seed):
		return {"ok":false,"error":"version_or_seed"}
	_stories.init_state(src.get("tales",{}),context)
	_book.init_state(src.get("journal",{}))
	var has_nera=not _stories.companion().is_empty()
	var rows=src.get("animals",{})
	var skipped=0
	if rows is Dictionary:
		if rows.size()>MAX_HISTORY+MAX_TRANSIENT+1:return {"ok":false,"error":"capacity"}
		for uid in rows:
			var a=R.revive(uid,rows[uid],_seed,has_nera) if T.token_ok(uid,R.MAX_ID) else {}
			if a.is_empty() or _slots.has(a.origin):
				skipped+=1
				continue
			_all[uid]=a
			_slots[a.origin]=uid
	if has_nera:_adopt_nera()
	var who=R.word(src,"follower")
	if _all.has(who) and _all[who].tamed:
		_all[who].active=true
		_follower=who
	var isolation=src.get("test_slots",{})
	if isolation is Dictionary:
		for key in isolation:
			if _test.size()>=MAX_TEST:break
			if T.token_ok(key,R.MAX_ID) and isolation[key] is int and isolation[key]>=_period-1:
				_test[key]=isolation[key]
	_ready=true
	_cleanup()
	return {"ok":true,"v":VERSION,"ignored":skipped,"size":_all.size()}

func export_state()->Dictionary:
	# Return no replacement after unsupported input. Caller keeps its original block.
	if not _ready:return {}
	_cleanup()
	var block={"v":VERSION,"wild_seed":_seed,"animals":{},"follower":_follower,"journal":_book.export_state(),
		"tales":_stories.export_state(),"test_slots":_test.duplicate()}
	for key in _all:block.animals[key]=R.dump(_all[key])
	return block

func audit_state()->Dictionary:
	var block=export_state()
	var size=var_to_bytes(block).size()
	return {"ok":_ready and size<=SOFT_BYTES,"bytes":size,"limit":SOFT_BYTES,"active":_live.size(),
		"stored":_all.size(),"bonded":_bonded(),"follower":_follower}

func _bonded()->int:
	var count=0
	for a in _all.values():
		if a.trust>0 or a.tamed:count+=1
	return count

func _cleanup():
	for id in _all.keys():
		var a=_all[id]
		if _live.has(id) or a.period>=_period or R.durable(a):continue
		_slots.erase(a.origin)
		_all.erase(id)
		_lod.erase(id)
	for slot in _test.keys():
		if _test[slot]<_period and not _slots.has(slot):_test.erase(slot)

func advance_watch(period:int):
	if period>_period and period<=R.MAX_WATCH:
		_period=period
		_cleanup()

func _space()->bool:
	if _all.size()<MAX_HISTORY:return true
	var durable=0
	var transient=0
	for a in _all.values():
		if R.durable(a):durable+=1
		else:transient+=1
	if durable>=MAX_HISTORY or _all.size()>=MAX_TRANSIENT+MAX_HISTORY:return false
	if transient<MAX_TRANSIENT:return true
	# Forget only inactive ordinary encounters that can be reconstructed.
	# Keep defeated slots, injuries and isolated tests until their watch passes.
	for id in _all.keys():
		var old=_all[id]
		if _live.has(id) or R.durable(old) or old.outcome!="" or old.scar or old.hp_ratio!=1. or _test.has(old.origin):continue
		_slots.erase(old.origin)
		_all.erase(id)
		_lod.erase(id)
		return true
	return false

func _ok_position(p:Variant)->bool:
	return p is Vector2 and p.is_finite() and absf(p.x)<=1024. and absf(p.y)<=1024.

func _tag(e:Dictionary)->bool:
	if Tales._simulated(e):return true
	for k in ["simulation","practice"]:
		if e.get(k,false)!=false:return true
	return false

func _approved(e:Dictionary)->bool:
	return _ready and R.flag(e,"confirmed") and e.get("sandbox")==false and not _tag(e) and T.token_ok(e.get("event_id"))

func individualize(encounter:Dictionary)->Dictionary:
	if not _ready or not R.flag(encounter,"placed") or _tag(encounter):return {}
	if (encounter.has("form") and not T.token_ok(encounter.form)) or (encounter.has("biome") and not T.token_ok(encounter.biome)):return {}
	if encounter.get("room","")!="" or encounter.get("code","")!="" or encounter.get("protected",false):return {}
	if encounter.get("wild_seed",_seed)!=_seed:return {}
	var base=R.word(encounter,"base",R.word(encounter,"id"))
	var form=R.word(encounter,"form",base)
	var token=R.word(encounter,"pack86","",96)
	var period=encounter.get("period")
	if not period is int or period>R.MAX_WATCH:return {}
	if token=="" or token=="nera" or not T.valid_base(base) or not T.form_ok(base,form) or period<0:return {}
	var p=encounter.get("p")
	if not _ok_position(p) or RangeRules.CITY.has_point(p) or RangeRules.WEST.has_point(p) or RangeRules.FIELD.has_point(p):return {}
	var area=R.word(encounter,"biome",T.Book.habitat(p))
	if not area in T.BIOMES:return {}
	var origin=R.identifier(_seed,period,token,base)
	var id=_slots.get(origin,origin)
	if _test.has(origin) or (_test.size()>=MAX_TRANSIENT and not _slots.has(origin)):return {}
	if _live.has(id):return describe(id)
	if _live.size()-int(_live.has(_follower))>=MAX_WILD:return {}
	if period<_period and not _all.has(id):return {}
	advance_watch(period)
	var prior=R.word(encounter,"returning_id")
	if prior!="" and not _slots.has(origin):
		if not _all.has(prior) or _live.has(prior):return {}
		var old=_all[prior]
		if old.base!=base or old.tamed or old.outcome!="" or not R.durable(old) or old.period>=period:return {}
		if old.biome!=area or old.rival_until>period:return {}
		_slots.erase(old.origin)
		old.period=period
		old.pack86=token
		old.origin=origin
		old.last_period=period
		id=prior
	if not _all.has(id):
		if not _space():return {}
		_all[id]=R.fresh(_seed,period,token,base,area)
	var a=_all[id]
	if a.tamed or a.outcome!="":return {}
	_slots[origin]=id
	R.place(a,p)
	if encounter.has("form"):a.form=form
	a.biome=area
	R.meals(a,encounter.get("forage",a.food),encounter.get("meals",a.meals))
	_live[id]=a
	return describe(id)

func describe(id:String)->Dictionary:
	if not _ready or not _all.has(id) or _test.has(_all[id].origin):return {}
	var a=_all[id]
	var d:Dictionary=a.duplicate(true)
	d.encounter_id=a.origin
	d.label=T.title(a)
	d.features=T.flags(a)
	d.rarity=T.rarity(a)
	d.threat=T.threat(a)
	# Modifier is a proposal for 01, never applied to a collision or a shared stat table.
	d.power_multiplier=snappedf(1.+(.10 if a.strong else 0.)+.06*a.rival_rank,.001)
	return d

func detach(id:String):
	_live.erase(id)
	_lod.erase(id)

func clear_scene():
	_live.clear()
	_lod.clear()
	_brain.reset()
	_cleanup()

func _current(e:Dictionary,require_live:=true)->Dictionary:
	var id=R.word(e,"entity_id")
	if not _ready or not _all.has(id) or (require_live and not _live.has(id)):return {}
	var a=_all[id]
	if e.get("encounter_id")!=a.origin or _test.has(a.origin):return {}
	return a

func isolate_test(entity_id:String)->bool:
	if not _live.has(entity_id) or _live[entity_id].tamed:return false
	var a=_live[entity_id]
	if _test.size()>=MAX_TEST:return false
	_test[a.origin]=a.period
	detach(entity_id)
	# Bound/rival history survives testing. This particular encounter can no longer pay.
	return true

func sync_food(event:Dictionary)->Dictionary:
	var a=_current(event)
	if a.is_empty() or a.tamed:return {}
	if _tag(event):
		isolate_test(a.entity_id)
		return {}
	if not _approved(event):return {}
	var form=R.word(event,"form")
	var history=event.get("meals")
	if not history is Array or history.size()!=5 or not T.form_ok(a.base,form):return {}
	var options=Eco.profiles(a.base)
	for q in history:
		if not q is String or (q!="" and q not in options):return {}
	if Eco.resolve(a.base,a.biome,history)!=form:return {}
	a.form=form
	R.meals(a,event.get("forage",a.food),history)
	return visual_state(a.entity_id)

func apply_environment(context:Dictionary):
	if not _ready:return
	for key in ["wetness","snow","mud"]:
		_weather[key]=0. if context.get("indoors",false) else R.number(context.get(key),0.,1.)
	_weather.night=R.flag(context,"night")
	_weather.lod=R.integer(context.get("lod"),0,2)
	_lod.clear()
	var map=context.get("lod_by_id",{})
	if map is Dictionary:
		for key in _live:
			if map.has(key):_lod[key]=R.integer(map[key],0,2)

func visual_state(entity_id:String)->Dictionary:
	if not _all.has(entity_id):return {}
	var a=_all[entity_id]
	if not _ready or _test.has(a.origin):return {}
	var state=_weather.duplicate()
	state.lod=_lod.get(entity_id,state.lod)
	state.tint=Color(.35,.34,.48) if a.story=="nera" else T.TINT[a.morph]
	for k in ["entity_id","base","form","scale","morph","strong","young","giant","ancient","legendary","two_heads","scar","wound","broken","diet","growth","mode","seed","story","tamed","rival"]:
		state[k]=a[k]
	return state

func tick_wildlife(delta:float,context:Dictionary)->Array:
	if not _ready or _tag(context) or context.get("paused",false) or not is_finite(delta) or delta<=0.:return []
	advance_watch(R.integer(context.get("period"),0,R.MAX_WATCH,_period))
	var positions=context.get("positions",{})
	if positions is Dictionary:
		for key in _live:
			if positions.has(key) and _ok_position(positions[key]):_live[key].location=positions[key]
	return _brain.tick(minf(delta,1.),_live,_behavior_context(context))

func sightings(context:Dictionary)->Dictionary:
	if not _ready or _tag(context):return {}
	return _stories.sightings(_live,{"period":context.get("period",_period),"indoors":context.get("indoors",false)})

func _behavior_context(context:Dictionary)->Dictionary:
	var c=context.duplicate()
	c.sightings=sightings(context)
	return c

func plan_behavior(entity_id:String,context:Dictionary)->Dictionary:
	if not _ready or _tag(context) or not _live.has(entity_id):return {}
	return _brain.plan(entity_id,_live,_behavior_context(context))

func on_hit(event:Dictionary)->Dictionary:
	if not _approved(event):return {}
	var a=_current(event)
	if a.is_empty() or event.event_id in a.hit_log or a.outcome!="":return {}
	var hp=R.number(event.get("hp_ratio"),0.,1.,-1.)
	if hp<0. or event.hp_ratio<0. or event.hp_ratio>1.:return {}
	if a.base in ["hw049","hw100"] and hp<=0. and a.hp_ratio>0.:
		for row in sightings({"period":_period}).values():
			if row.entity_id==a.entity_id:a.mark=row.story
	a.hit_log.append(event.event_id)
	if a.hit_log.size()>6:a.hit_log.pop_front()
	a.hp_ratio=hp
	a.wound=1.-hp
	if hp<.60:a.scar=true
	var snap=hp<.35 and not a.broken
	if snap:a.broken=true
	if hp>.85:a.broken=false
	if event.get("cause")=="player" and not a.tamed:a.trust=maxi(0,a.trust-25)
	return {"entity_id":a.entity_id,"visual":visual_state(a.entity_id),"fracture":snap,"grants":false}

func _report(a:Dictionary)->Dictionary:
	return {"entity_id":a.entity_id,"encounter_id":a.origin,"base":a.base,"form":a.form,"cause":a.cause,
		"event_id":a.last_duel,"review":a.pending!="","grants":false,"outcome":a.outcome}

func on_defeat(event:Dictionary)->Dictionary:
	# A defeat of the player is sent after the central rescue/amulet check.
	if not _approved(event):return {}
	var a=_current(event)
	if a.is_empty() or a.tamed or a.outcome!="" or a.last_duel==event.event_id:return {}
	if event.get("outcome")=="player_down":
		if event.get("rescued",false) or event.get("cause")!="creature":return {}
		a.last_duel=event.event_id
		a.rival=true
		a.rival_rank=mini(5,a.rival_rank+1)
		a.trust=0
		a.name=T.rival_name(a)
		a.rival_until=_period+1
		return {"entity_id":a.entity_id,"encounter_id":a.origin,"rival":true,"name":a.name,"rank":a.rival_rank,"grants":false}
	if event.get("outcome")!="creature_down" or event.get("cause") not in ["player","companion","wildlife","environment"]:return {}
	a.last_duel=event.event_id
	a.cause=event.cause
	if a.cause=="player":
		for row in sightings({"period":_period}).values():
			if row.entity_id==a.entity_id:a.mark=row.story
	a.outcome="defeated" if a.cause in ["player","companion"] else a.cause
	a.pending=event.event_id if a.outcome=="defeated" else ""
	a.trust=0
	a.hp_ratio=0.
	a.wound=1.
	detach(a.entity_id)
	return _report(a)

func yield_candidates(event:Dictionary)->Dictionary:
	var a=_current(event,false)
	if _tag(event) or a.is_empty() or a.pending=="" or a.pending!=event.get("event_id"):return {}
	return _book.candidates(a)

func pending_reports()->Array:
	var reports=[]
	for a in _all.values():
		if a.pending!="":reports.append(_report(a))
	return reports

func settle_defeat(decision:Dictionary)->Dictionary:
	# 01 uses the stable (encounter_id,event_id) pair for its own atomic transaction.
	# Only a credited central decision changes this module's journal.
	if not _approved(decision) or not decision.get("credited") is bool:return {}
	var a=_current(decision,false)
	if a.is_empty() or a.pending=="" or a.pending!=decision.event_id:return {}
	a.pending=""
	if decision.credited:
		a.credited=true
		_book.record(a)
	if a.rival or a.legendary:a.outcome="retired"
	return {"closed":true,"recorded":decision.credited,"grants":false}

func observe(event:Dictionary)->bool:
	if not _approved(event):return false
	var a=_current(event)
	if a.is_empty() or a.tamed:return false
	_book.observe(a)
	return true

func journal()->Dictionary:
	return _book.export_state()

func trail(context:Dictionary)->Dictionary:
	return {} if not _ready or _tag(context) else _stories.trail(_live,context)

func rumors(context:Dictionary)->Array:
	return _stories.rumors(context) if _ready else []

func logbook()->Array:
	return _stories.logbook() if _ready else []

func _adopt_nera():
	var a=R.story_dragon(_seed)
	if not _all.has(a.entity_id):
		_all[a.entity_id]=a
		_slots[a.origin]=a.entity_id
	return a.entity_id

func story_action(event:Dictionary)->Dictionary:
	if not _approved(event):return {}
	if event.get("action")=="defeat":
		var a=_current(event,false)
		if a.is_empty() or a.cause!="player" or a.pending!="" or a.last_duel!=event.event_id or a.outcome not in ["defeated","retired"]:return {}
		if not a.credited or a.mark=="" or a.mark!=event.get("story") or event.get("period")!=a.period:return {}
		if a.base!=event.get("base") or a.biome!=event.get("biome"):return {}
	var result=_stories.act(event)
	if result.has("companion"):
		result.entity_id=_adopt_nera()
		_all[result.entity_id].last_day=event.day
	return result

func field_notes(entity_id:String)->Dictionary:
	# Return a compact snapshot for HUD and stable-yard menus, never a world coordinate.
	var a=describe(entity_id)
	if a.is_empty():return {}
	var diet=a.diet
	var progress={}
	if diet!="":
		progress={"food":Eco.food(a.base,diet),"key":diet,"count":a.meals.count(diet),
			"required":Eco.required(diet),"possible":Eco.title(a.base,diet)}
	var offers=[]
	if a.base in T.BONDED and not a.rival and not a.tamed and a.outcome=="":
		offers=_offers(a)
	return {"entity_id":entity_id,"encounter_id":a.origin,"name":a.label,"species":T.label(a.base),
		"form":T.label(a.form),"features":a.features,"region":Eco.REGION.get(a.biome,"Anfängerwald"),
		"mode":a.mode,"progress":progress,"trust":a.trust,"offers":offers,"tamed":a.tamed,
		"active":a.active,"raised":a.raised,"rival_rank":a.rival_rank,"outcome":a.outcome}

func rivals()->Array:
	var result=[]
	for a in _all.values():
		if a.rival and not _test.has(a.origin):result.append(field_notes(a.entity_id))
	return result

func _offers(a:Dictionary)->Array:
	if a.base=="wolf":return ["prey"]
	if a.base=="slime":return ["moss","honey","tide"]
	return Eco.local(a.base,a.biome)

func preview_care(request:Dictionary)->Dictionary:
	# Read-only eligibility check before 01 reserves an offering or a care action.
	if _tag(request):return {}
	var a=_current(request,false)
	if a.is_empty() or a.rival or a.outcome!="" or a.last_care==request.get("event_id",null):return {}
	var day=request.get("day")
	var period=request.get("period")
	if not period is int or not day is int or period!=_period or day<0 or period/4!=day:return {}
	if a.tamed:
		if request.get("action")!="raise" or day<=a.last_day or not a.young:return {}
		return {"trust":100,"raised":a.raised+1,"tamed":true}
	if not _live.has(a.entity_id) or a.base not in T.BONDED or a.care_stamp>=period:return {}
	if a.trust==0 and _bonded()>=MAX_BONDS:return {}
	var action=request.get("action")
	var trust:int=a.trust
	if action=="offer" and request.get("food") in _offers(a):trust+=35
	elif action=="tend" and a.wound>=.2:trust+=30
	elif action=="approach" and a.mode not in ["hunt","flee","guard","challenge"]:trust+=15
	else:return {}
	return {"trust":mini(100,trust),"raised":a.raised,"tamed":trust>=100}

func care(event:Dictionary)->Dictionary:
	if not _approved(event):return {}
	var plan=preview_care(event)
	if plan.is_empty():return {}
	var a=_current(event,false)
	if a.tamed:
		a.raised=plan.raised
		a.last_day=event.day
		if a.raised>=3:R.mature(a)
	else:
		a.trust=plan.trust
		a.care_stamp=event.period
		if plan.tamed:
			a.tamed=true
			a.last_day=event.day
			a.mode="rest"
			detach(a.entity_id)
	a.last_care=event.event_id
	return {"entity_id":a.entity_id,"trust":a.trust,"tamed":a.tamed,"young":a.young,
		"raised":a.raised,"waiting":a.tamed and not a.active,"grants":false}

func choose_follower(entity_id:String,context:Dictionary)->Dictionary:
	if not _approved(context) or not R.flag(context,"safe_place"):return {}
	if entity_id!="" and (not _all.has(entity_id) or not _all[entity_id].tamed):return {}
	var old=_follower
	if _all.has(old):
		_all[old].active=false
		detach(old)
	_follower=entity_id
	if entity_id!="":_all[entity_id].active=true
	return {"active":entity_id,"previous":old,"slot":"wildlife810"}

func accompany(p:Vector2)->Dictionary:
	# Called after 01 places the selected companion in a legal position.
	if not _all.has(_follower) or not _ok_position(p):return {}
	var a=_all[_follower]
	R.place(a,p)
	_live[_follower]=a
	return describe(_follower)

func companions()->Array:
	var result=[]
	for a in _all.values():
		if a.tamed:result.append(describe(a.entity_id))
	return result

func returning(base:String,biome:String,period:int)->Array:
	# Only a suggestion for an existing same-species spawn. No extra roll or placement.
	var candidates=[]
	for a in _all.values():
		if a.tamed or _live.has(a.entity_id) or a.outcome!="" or a.period>=period:continue
		if a.base==base and a.biome==biome and a.rival_until<=period and R.durable(a):
			candidates.append(a.entity_id)
	candidates.sort()
	return candidates

# Only surviving, confirmed opponents can be remembered through this path.
# This is not a player death or a loot event. The existing stable identity,
# record codec and same-species return rules remain the sole authority.
func remember_escape813(event:Dictionary)->Dictionary:
	if not _approved(event):return {}
	var a=_current(event)
	if a.is_empty() or a.tamed or a.rival or a.trust>0 or a.story!="" or a.outcome!="":return {}
	if a.hp_ratio<=0 or a.hp_ratio>.35 or not a.scar or a.hit_log.is_empty():return {}
	a.rival=true
	a.rival_rank=1
	a.rival_until=_period+1
	a.name=T.rival_name(a)
	return describe(a.entity_id)
