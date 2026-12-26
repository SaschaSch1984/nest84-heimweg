extends RefCounted
## Only regular placements get an identity. All mobile opponents are still
## spawned, counted, fed and removed by wild86. This bridge never rolls a spawn.
const Wildlife=preload("res://wildlife810/wildlife.gd")
const Link=preload("res://wildlife810/link.gd")
const Look=preload("res://wildlife810/look.gd")
const Book=preload("res://bestiary/catalog.gd")
var g
var animals=Wildlife.new()
var views=Link.new()
var status={}
var enabled=false
var seed_value=0
var serial=0
var live={}
var moves={}
var blows={}
var threats={}
var locations={}
var plan_time=0.
var previous_env={}
var resume_camps={}
var buddy={}
var buddy_look=Look.new()
var follower=""

func init_save():
	clear()
	locations.clear()
	resume_camps={}
	serial=0
	seed_value=g.s.wild_seed
	var data=g.s.get("wildlife810")
	status=animals.init_state(data,{"wild_seed":seed_value,"period":g.wild86.period()})
	if data!=null and not data is Dictionary:status={"ok":false,"error":"format"}
	enabled=status.ok
	follower=""
	if not enabled:return
	if data is Dictionary:
		follower=data.get("follower","") if data.get("follower") is String else ""
		if not animals.describe(follower).get("active",false):follower=""
		if data.get("camps811") is Dictionary:resume_camps=data.camps811.duplicate()
		var previous=data.get("locations",{})
		if previous is Dictionary:
			for id in previous:
				if id is String and previous[id] is Vector2 and previous[id].is_finite() and animals.describe(id).get("period",-1)==g.wild86.period():
					locations[id]=previous[id]
	# No receipt exists for an interrupted third-party report. Close it
	# negatively; never replay credits while reading an old profile.
	for report in animals.pending_reports():
		report.merge({"confirmed":true,"sandbox":false,"credited":false})
		animals.settle_defeat(report)
	sync_save()

func sync_save():
	if not enabled or seed_value!=g.s.wild_seed:return
	animals.advance_watch(g.wild86.period())
	var block=animals.export_state()
	for id in live:
		if live[id].hp>0:locations[id]=live[id].p
	for id in locations.keys():
		var row=block.animals.get(id,{})
		if row.get("period",-1)!=g.wild86.period() or row.get("outcome","")!="" or row.get("tamed",false):locations.erase(id)
	block.locations=locations.duplicate()
	block.camps811=g.wild86.camp_snapshot()
	g.s.wildlife810=block

func clear():
	for id in live:
		if live[id].hp>0:locations[id]=live[id].p
	animals.apply_environment({"indoors":true,"lod":2})
	_remove_buddy()
	views.clear(animals)
	live.clear()
	moves.clear()
	blows.clear()
	threats.clear()
	previous_env.clear()
	plan_time=0.

func _event(kind:String,ids:Dictionary={}):
	serial+=1
	var e=ids.duplicate()
	e.merge({"event_id":"%s.%d.%d.%d"%[kind,g.wild86.period(),Time.get_ticks_usec(),serial],"confirmed":true,"sandbox":false,"period":g.wild86.period(),"day":g.s.day})
	return e

func _open(p):
	return g.room=="" and not g.wild86.safe(p) and not g.wild86.FIELD.has_point(p) and g.passable(p)

func bind(u):
	if not enabled or g.room!="" or not u.has("pack86"):return
	# Test worlds can replace the seed before the first scout. Never
	# reinterpret records of another seed or overwrite a foreign schema.
	if seed_value!=g.s.wild_seed:
		if not live.is_empty() or not animals.export_state().animals.is_empty():return
		seed_value=g.s.wild_seed
		animals.init_state({},{"wild_seed":seed_value,"period":u.period})
	var returns=animals.returning(u.id,u.get("biome",Book.habitat(u.p)),u.period)
	var row=views.bind(animals,u,g.room,returns.front() if not returns.is_empty() else "")
	if row.is_empty():return
	var id=row.entity_id
	live[id]=u
	u.hp=clampi(roundi(u.maxhp*row.hp_ratio),1,u.maxhp)
	if id in locations:
		var old=locations[id]
		if old.distance_to(u.home)<=55. and _open(old) and Book.habitat(old)==row.biome:
			u.p=old
			u.ob.position=g.v3(u.p)
	u.fauna_id=id
	u.ob.figures813.fauna(row)
	u.fauna_power=row.power_multiplier
	if u.has("threat812"):preload("res://threat812.gd").bind(u,seed_value,row)
	if row.rival:u.label=row.label
	g.rivals813.bind(u,row)
	if u.has("tag_y"):u.tag_y=u.ob.tag_height*u.ob.scale.y*row.scale
	if previous_env.has("lod_by_id"):previous_env.lod_by_id.erase(id)

func release(u):
	var id=u.get("fauna_id","")
	if not live.has(id):return
	if u.hp>0:g.rivals813.depart(u)
	if u.hp>0:locations[id]=u.p
	else:locations.erase(id)
	u.ob.figures813.release(true)
	views.release(animals,u)
	live.erase(id)
	moves.erase(id)
	blows.erase(id)
	threats.erase(id)
	u.erase("fauna_id")
	u.erase("fauna_power")
	u.erase("noticed810")
	u.erase("behavior810")
	u.erase("shown813")

func power(u):
	return u.get("fauna_power",1.)*u.get("career813",1.) if u is Dictionary else 1.

func hurt(u,cause="player"):
	if not u is Dictionary or not u.has("fauna_id"):return
	var e=_event("hit",views.identity(u))
	e.hp_ratio=clampf(float(u.hp)/maxi(1,u.maxhp),0.,1.)
	e.cause=cause
	if not animals.on_hit(e).is_empty():
		if cause=="player":
			threats[e.entity_id]="player"
			_alarm(u)
		if cause=="heal":threats.erase(e.entity_id)
		if u.hp>0:
			u.ob.figures813.fauna(animals.visual_state(e.entity_id))
			views.refresh(animals,u)

func player_down(u,rescued):
	if not u is Dictionary or not u.has("fauna_id"):return {}
	var e=_event("down",views.identity(u))
	e.merge({"cause":"creature","outcome":"player_down","rescued":rescued})
	var r=animals.on_defeat(e)
	if not r.is_empty():
		u.ob.figures813.fauna(animals.describe(r.entity_id))
		u.label=r.name
		u.fauna_power=animals.describe(r.entity_id).power_multiplier
		g.rivals813.victory(u)
	return r

func begin_defeat(u,cause:String)->Dictionary:
	if not u is Dictionary or not u.has("fauna_id"):return {}
	var e=_event("defeat",views.identity(u))
	e.merge({"cause":"wildlife" if cause=="creature" else cause,"outcome":"creature_down"})
	return animals.on_defeat(e)

func end_defeat(report:Dictionary,credited:bool):
	if report.is_empty():return {}
	var result={}
	if report.review:
		var e=report.duplicate()
		e.merge({"confirmed":true,"sandbox":false,"credited":credited,"period":g.wild86.period(),"day":g.s.day})
		result=animals.settle_defeat(e)
		var a=animals.describe(report.entity_id)
		if result.get("recorded",false) and a.mark!="" and e.cause=="player":
			e.merge({"biome":a.biome,"story":a.mark,"action":"defeat"})
			animals.story_action(e)
	g.rivals813.defeat(report,result.get("recorded",false))
	if live.has(report.entity_id):
		if result.get("recorded",false) and credited:g.frontier813.defeat(live[report.entity_id])
		release(live[report.entity_id])
	return result

func food_changed(u):
	if not u.has("fauna_id"):return
	var e=_event("food",views.identity(u))
	e.merge({"meals":u.meals.duplicate(),"form":u.form,"forage":u.forage})
	if not animals.sync_food(e).is_empty():
		views.refresh(animals,u)
		var row=animals.describe(u.fauna_id)
		u.ob.figures813.fauna(row)
		u.tag_y=u.ob.tag_height*u.ob.scale.y*row.scale
		if row.rival:u.label=row.label
		g.rivals813.bind(u,row)

func roaming(u):
	return u.has("fauna_id") and (moves.has(u.fauna_id) or blows.has(u.fauna_id))

func evade(u):
	return u.has("fauna_id") and moves.get(u.fauna_id,{}).get("mode")=="flee" and u.wind<=0.

func _remove_buddy():
	if buddy.is_empty():return
	buddy_look.detach()
	animals.detach(buddy.id)
	if is_instance_valid(buddy.ob):
		g.actor_pool.erase(buddy.ob)
		buddy.ob.visible=false
		buddy.ob.queue_free()
	buddy={}

func _stats(form):
	# A combat controller can be replaced while its animals remain alive.
	# Restore the same lazy cache entry as battle.spawn for existing forms.
	var table=g.battle.combat_stats
	if not table.has(form) and Book.matches(form):table[form]=Book.stats(form)
	return table.get(form,[])

func _follower(dt):
	if follower=="":return
	if buddy.is_empty():
		var spot=g.freepoint(g.a+Vector2(-1.5,1.3))
		var row=animals.accompany(spot)
		if row.is_empty():return
		var stats=_stats(row.form)
		if stats.size()<8:
			animals.detach(follower)
			return
		var ob=g.make_actor(row.form,spot,stats[7])
		ob.figures813.fauna(row)
		buddy={"id":follower,"p":spot,"ob":ob}
		buddy_look.apply(ob,animals.visual_state(follower))
	var old=buddy.p
	if old.distance_to(g.a)>14.:
		buddy.p=g.freepoint(g.a+Vector2(-1.5,1.3))
	elif old.distance_to(g.a)>2.35:
		buddy.p=g.shift(old,old.direction_to(g.a)*dt*minf(15.,old.distance_to(g.a)*3.))
	if old!=buddy.p:buddy.ob.rotation.y=g.angle(buddy.p-old)
	buddy.ob.position=g.v3(buddy.p)
	buddy.ob.pose(dt,old!=buddy.p,0.)
	buddy_look.animate(dt)

func _weather():
	var s=g.polish.surface_state()
	s.night=g.s.hour>=18. or g.s.hour<6.
	s.lod=0 if s.detail>1 else 1
	s.lod_by_id={}
	for id in live:
		var d=g.a.distance_squared_to(live[id].p)
		s.lod_by_id[id]=2 if d>2500. or (s.detail==0 and d>400.) else (1 if d>529. else s.lod)
	if s==previous_env:return
	# A single actor crossing the LOD boundary must not refresh all 24 coats.
	var old_lod=previous_env.get("lod_by_id",{})
	var climate=false
	for key in ["night","wetness","snow","mud","lod"]:
		if s.get(key)!=previous_env.get(key):climate=true
	previous_env=s
	animals.apply_environment(s)
	for id in live:
		if climate or old_lod.get(id)!=s.lod_by_id[id]:views.refresh(animals,live[id])
	if climate and not buddy.is_empty():buddy_look.apply(buddy.ob,animals.visual_state(follower))

# Only a direct hit alarms fellow sentries, not simply walking nearby.
# Respect the existing leash, line of sight and safe zone rules. A visitor
# may share the clearing without swearing to defend the whole camp.
func _alarm(u):
	if u.get("social811","") not in g.wild86.Groups.SENTRIES:return
	if g.wild86.safe(g.a) or g.room!="":return
	for ally in live.values():
		if ally==u or ally.anger or ally.hp<=0 or ally.get("camp811")!=u.camp811 or ally.id!=u.id:continue
		if ally.p.distance_squared_to(u.p)>64. or ally.p.distance_squared_to(g.a)>16.*16.:continue
		var stats=_stats(ally.get("form",ally.id))
		if stats.size()<3 or ally.home.distance_to(g.a)>stats[2]+9.:continue
		var clear=true
		for step in range(1,9):
			if not _open(ally.p.lerp(u.p,step/9.)):
				clear=false
				break
		if clear:ally.anger=true

func _think(delta):
	var positions={}
	var busy={}
	var food_sources=[]
	var wait_meal={}
	if not buddy.is_empty():positions[follower]=buddy.p
	for id in live:
		var u=live[id]
		positions[id]=u.p
		busy[id]=u.wind>0 or u.hp<=0 or u.ice>0 or u.rooted>0 or blows.has(id)
		var d=u.p.distance_squared_to(g.a)
		if d>42.*42. and threats.get(id)=="player":threats.erase(id)
		var form=u.get("form",u.id)
		if u.ob.visible and d<=32.*32. and u.get("noticed810","")!=form:
			if animals.observe(_event("seen",views.identity(u))):u.noticed810=form
		# Each existing diet-bearing site supplies its own deterministic
		# forage. A nearby animal may prefer another compatible local source.
		if u.has("diet_slot") and u.forage!="":
			food_sources.append({"p":u.home,"food":u.forage,"id":id})
			wait_meal[id]=u.feed_cd if d<64.*64. else 999.
	var actions=animals.tick_wildlife(delta,{"period":g.wild86.period(),"player":g.a,"positions":positions,"passable":g.passable,"busy":busy,"threats":threats,"resources":food_sources,"feed_cd":wait_meal})
	for a in actions:
		if not live.has(a.entity_id):continue
		var u=live[a.entity_id]
		if a.origin!=views.identity(u).encounter_id or busy[a.entity_id]:continue
		if u.get("behavior810","")!=a.mode:
			u.behavior810=a.mode
			views.refresh(animals,u)
		if u.anger and a.mode!="flee":continue
		moves[a.entity_id]=a
		if a.action=="meal" and live.has(a.resource) and u.has("diet_slot") and u.feed_cd<=0.:
			var source=live[a.resource]
			if source.get("forage","")==a.food and source.home.distance_to(u.p)<=1.4 and a.food in Book.Eco.local(u.id,u.biome):
				g.wild86.feed(u,a.food)
		if a.action=="attack" and live.has(a.target):
			blows[a.entity_id]={"target":a.target,"delay":.35}
			u.ob.rotation.y=g.angle(live[a.target].p-u.p)

func _act(u,dt):
	var id=u.fauna_id
	var a=moves.get(id,{})
	if u.hp<=0 or u.wind>0 or u.ice>0 or u.rooted>0 or (u.anger and not evade(u)):
		moves.erase(id)
		blows.erase(id)
		return
	if blows.has(id):
		var hit=blows[id]
		hit.delay-=dt
		u.ob.pose(dt,false,clampf(1.-hit.delay/.35,0.,1.))
		if hit.delay>0:return
		blows.erase(id)
		if not live.has(hit.target):return
		var prey=live[hit.target]
		if prey.hp<=0 or u.p.distance_to(prey.p)>1.85:return
		for i in 9:
			if not _open(u.p.lerp(prey.p,i/8.)):return
		var stats=_stats(u.get("form",u.id))
		if stats.size()<5:return
		threats[hit.target]=id
		g.battle.wild_hurt(prey,maxi(1,roundi(stats[4]*power(u)*g.battle.Threat.factor(u))),"wildlife")
		return
	if a.is_empty():return
	a.ttl-=dt
	if a.ttl<=0:
		moves.erase(id)
		return
	var before=u.p
	if a.action=="move" and (a.target!="player" or a.mode=="flee"):
		var stats=_stats(u.get("form",u.id))
		if stats.size()<2:return
		var speed=stats[1]
		var step=dt*speed*a.speed*(.53 if u.slow>0. else 1.)
		var at=g.shift(before,before.direction_to(a.to)*minf(before.distance_to(a.to),step))
		if _open(at) and at.distance_to(u.home)<54.:
			u.p=at
			u.ob.position=g.v3(at)
			if before!=at:u.ob.rotation.y=g.angle(at-before)
	if u.ob.visible:u.ob.pose(dt,before!=u.p,0.)

func tick(dt):
	if not enabled or g.room!="":return
	_follower(dt)
	plan_time+=dt
	if plan_time>=.2:
		_weather()
		_think(plan_time)
		g.rivals813.tick(plan_time)
		# A flight ordered by a rival takes precedence over the earlier wildlife plan.
		for id in live:
			var u=live[id]
			var mode=moves.get(id,{}).get("mode",u.get("behavior810",""))
			if u.get("shown813","")!=mode:
				u.shown813=mode
				u.ob.figures813.fauna({"mode":mode})
		plan_time=0.
	for id in live.keys():
		if not live.has(id):continue
		var u=live[id]
		if u.hp<=0:continue
		_act(u,dt)
		if u.ob.visible:views.pose(u,dt)

# Only the explicit real action consumes iron. The test form in the feeding
# panel is a local copy with no reference to a live actor or an inventory.
func _backup():
	sync_save()
	return g.s.wildlife810

func _rollback(before):
	g.s.wildlife810=before
	var units=live.values()
	for u in units:release(u)
	init_save()
	for u in units:bind(u)

func can_feed_iron(u):
	if not enabled or not u is Dictionary or not u.has("diet_slot") or not u.has("meals") or u.hp<=0 or u.p.distance_to(g.a)>8. or u.get("lured",false):return false
	if "iron" not in Book.Eco.local(u.id,u.biome) or u not in g.units:return false
	if g.room=="":
		return u.get("fauna_id","") in live and not g.wild86.safe(g.a)
	return u.code!="" and g.room in ["karst","quell"] and u.biome==g.room

func feed_iron(u)->bool:
	if not can_feed_iron(u) or g.s.hw_stock.get("iron",0)<1:return false
	var before=_backup()
	var previous=u.meals.duplicate()
	var form=u.form
	var old_hp=u.hp
	var previous_time=u.feed_cd
	var stock=g.s.hw_stock.iron
	var bank=g.s.wild_meals if g.room=="" else g.s.cave_meals
	var history=bank.get(u.diet_slot)
	if stock>1:g.s.hw_stock["iron"]=stock-1
	else:g.s.hw_stock.erase("iron")
	g.wild86.feed(u,"iron")
	if g.save_game():return true
	g.s.hw_stock["iron"]=stock
	if history==null:bank.erase(u.diet_slot)
	else:bank[u.diet_slot]=history
	views.before_form_change(u)
	u.meals=previous
	u.feed_cd=previous_time
	g.battle.adapt(u,form)
	u.hp=old_hp
	_rollback(before)
	return false

func nearby()->Array:
	var rows=[]
	if not enabled or g.room!="":return rows
	for id in live:
		var u=live[id]
		var distance=u.p.distance_to(g.a)
		if u.hp<=0 or distance>32.:continue
		var n=animals.field_notes(id)
		if n.is_empty():continue
		n.distance=distance
		if u.has("threat812"):
			n.danger="Stufe %d  ·  Gefahr %s"%[u.threat812.level,u.threat812.rank]
			if u.gift812!="":n.danger+="  ·  "+u.gift812
		rows.append(n)
	rows.sort_custom(func(a,b):return a.distance<b.distance)
	return rows

func _in_city():
	return g.room=="" and g.wild86.safe(g.a)

func care(id:String,action:String)->String:
	if not enabled:return "Das Wildnisprofil ist gesperrt."
	if action=="raise":
		if not _in_city():return "Pflege Jungtiere in der sicheren Stadt."
	elif action not in ["approach","offer","tend"] or not live.has(id) or g.room!="" or g.wild86.safe(g.a) or live[id].hp<=0 or g.a.distance_to(live[id].p)>8.:
		return "Nähere dich dem Tier draußen bis auf 8 m."
	var row=animals.field_notes(id)
	if row.is_empty():return "Das Tier ist weitergezogen."
	var e=_event("care",{"entity_id":id,"encounter_id":row.encounter_id})
	e.action=action
	var bread=g.inv.find("food",3)
	if action=="offer":
		if row.offers.is_empty():return "Dieser Art kannst du hier kein Futter anbieten."
		if bread<0 or g.inv.freeqty(bread)<1:return "Du brauchst ein Honigbrot im Rucksack."
		e.food=row.offers[0]
	if action=="tend" and g.s.pots<=0:return "Du brauchst einen Heiltrank."
	animals.advance_watch(e.period)
	if animals.preview_care(e).is_empty():
		return "Nur an Folgetagen und solange das Tier klein ist." if action=="raise" else "Jetzt ist keine Pflege möglich. Nur eine Annäherung je Wache und Tier."
	var before=_backup()
	var result=animals.care(e)
	if result.is_empty():return "Das Tier ist weitergezogen."
	var previous_bag=g.s.bag_items.duplicate()
	var previous_copies=g.s.copies.duplicate()
	var previous_pots=g.s.pots
	if action=="offer":g.inv.subtract(bread,1)
	var u=live.get(id)
	var old_hp=0 if u==null else u.hp
	if action=="tend":
		g.s.pots-=1
		u.hp=u.maxhp
		hurt(u,"heal")
	var tamed=result.tamed and action!="raise"
	var taken_before=tamed and u.pack86 in g.s.wild_taken
	if tamed:g.wild86.down(u)
	if not g.save_game():
		g.s.pots=previous_pots
		g.s.bag_items=previous_bag
		g.s.copies=previous_copies
		if u!=null:u.hp=old_hp
		if tamed and not taken_before:g.s.wild_taken.erase(u.pack86)
		_rollback(before)
		return "Pflege konnte nicht gespeichert werden."
	if tamed:
		g.battle._cancel(u)
		release(u)
		g.units.erase(u)
		g.actor_pool.erase(u.ob)
		u.ob.visible=false
		u.ob.queue_free()
		return row.name+" wartet in der Stadt."
	if action=="raise":
		previous_env.clear()
		return "Pflege   ·   %d von 3 Tagen"%result.raised
	return "Vertrauen   ·   %d / 100"%result.trust

func follow(id:String)->String:
	if not enabled or not _in_city():return "Wähle deinen Begleiter in der Stadt."
	var before=_backup()
	var e=_event("follow")
	e.safe_place=true
	if animals.choose_follower(id,e).is_empty():return "Dieses Tier ist nicht verfügbar."
	if not g.save_game():
		_rollback(before)
		return "Der Wechsel konnte nicht gespeichert werden."
	_remove_buddy()
	follower=id
	previous_env.clear()
	_follower(0.)
	return "Dein Tier wartet in der Stadt." if id=="" else animals.describe(id).label+" folgt dir."

func stories()->Array:
	if not enabled:return []
	var rows=animals.rumors({"day":g.s.day,"period":g.wild86.period()})
	for card in animals.logbook():
		if card.finished:rows.append(card)
	for row in rows:
		row.here=(_region()==row.biome and not row.finished)
	return rows

func _region():
	if g.room!="":return g.room
	return "" if g.wild86.safe(g.a) or g.wild86.FIELD.has_point(g.a) else Book.habitat(g.a)

func story(id:String,action:String)->String:
	if not enabled or action=="defeat":return "Nicht verfügbar."
	var card={}
	for q in stories():
		if q.story==id:card=q
	if card.is_empty() or card.finished:return "Dieser Weg ist abgeschlossen."
	if card.earliest_day>g.s.day:return "Komm frühestens an Tag %d wieder."%card.earliest_day
	if not card.here:return "Suche die Spur im Gebiet "+card.region+"."
	if not card.choices.any(func(c):return c.action==action):return "Diese Handlung ist hier nicht möglich."
	var before=_backup()
	var e=_event("tale")
	e.merge({"story":id,"action":action,"biome":card.biome})
	var result=animals.story_action(e)
	if not result.get("ok",false):return "Die Spur ist bereits verblasst."
	if not g.save_game():
		_rollback(before)
		return "Die Entscheidung konnte nicht gespeichert werden."
	return result.get("title","Spur verfolgt")

func trail()->String:
	if not enabled or g.room!="" or not g.s.theo_found or g.hound.away() or not g.theo.visible:return ""
	var row=animals.trail({"theo":true,"player":g.a,"period":g.wild86.period()})
	if row.is_empty():return ""
	var compass=["Osten","Südosten","Süden","Südwesten","Westen","Nordwesten","Norden","Nordosten"]
	return row.reason+"   ·   Theo schnuppert nach "+compass[posmod(roundi(row.direction.angle()/(PI/4.)),8)]
