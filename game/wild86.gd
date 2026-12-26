extends RefCounted
## A cell gets one roll per watch, shared by walking, fast travel and reloads.
var g
const Beasts=preload("res://bestiary/catalog.gd")
const Eco=preload("res://ecology/diet.gd")
const CITY=Rect2(-106,-86,212,151)
const WEST=Rect2(-106,64,126,16)
const GOALS={"slime":Vector2(-46,104),"wolf":Vector2(-132,-89),"boss":Vector2(0,-115)}
const FIELD=Rect2(161,-113,52,54)
const EDGE=46.
const Groups=preload("res://groups811.gd")
var pending=[]
var seen={}
var step=0.
var last=Vector2.INF
var watch=-1

func safe(p):
	return CITY.has_point(p) or WEST.has_point(p) or Rect2(-154,-14,58,76).has_point(p)
func init_save():
	g.s.merge({"wild_seed":randi(),"wild_taken":{},"wild_watch":-1,"wild_meals":{},"cave_meals":{},"cave_morning":-1})
	for field in ["wild_meals","cave_meals"]:
		if not g.s[field] is Dictionary:g.s[field]={}
func clear():
	pending.clear()
	seen.clear()
	step=0.
	last=Vector2.INF
	watch=-1
func outside(p):
	if not safe(p):return p
	var delta=p-Vector2(0,-3)
	if delta.is_zero_approx():delta=Vector2.UP
	var aim=delta.normalized()
	for i in range(100,190,8):
		var spot=g.freepoint(aim*i)
		if not safe(spot):return spot
	return GOALS.slime

func spawn():
	if g.room!="":return
	var rng=RandomNumberGenerator.new()
	rng.seed=g.s.wild_seed+g.s.day*813
	for mark in ["slime","wolf","boss"]:
		for i in (6 if mark=="slime" else 4 if mark=="wolf" else 1):
			var p=GOALS[mark]+Vector2.from_angle(i*2.4+rng.randf())*rng.randf_range(2.5,10.5)
			if mark=="boss":p=GOALS.boss
			g.battle.spawn(mark,g.freepoint(p))
	scout()

func tick(dt):
	for u in g.units:
		if not u.has("diet_slot") or u.hp<=0 or u.anger or u.wind>0 or u.ice>0:continue
		if u.p.distance_squared_to(g.a)>64*64:continue
		u.feed_cd-=dt
		if u.feed_cd<=0.:
			# Linked animals search the pre-existing forage sites first.
			# Preserve the legacy meal if no path is available after 10 s.
			if u.has("fauna_id") and u.forage!="" and u.feed_cd> -10.:continue
			feed(u,u.forage)

	if g.room!="":return
	step-=dt
	if step<=0.:
		step=.6
		if last.distance_squared_to(g.a)>121 or watch!=period():scout(true)
	if not pending.is_empty():
		if watch!=period():pending.clear()
		else:
			var job=pending.pop_front()
			var dist=job.at.distance_squared_to(g.a)
			if dist>=12.*12. and dist<112.*112.:_arrive(job)

func period():return g.s.day*4+int(g.s.hour/6.)
func down(u):
	if u.has("pack86") and u.get("period",-1)==period():g.s.wild_taken[u.pack86]=true

## Independent tickets for families and explicit pack chances. Neither catalog
## order nor adding a new species changes a dragon's ticket in an existing cell.
const Pack=preload("res://packs87.gd")
const CAP=24
var cached={}
func region(p):return "startwald" if p.length()<202. else Beasts.habitat(p)
func stream(cell,salt):
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([g.s.wild_seed,cell,watch,salt])
	return rng
static func win(percent,ticket):return ticket<Pack.threshold(percent)
func rolled(cell,salt,percent):
	return win(percent,stream(cell,salt).randi_range(0,999999))

func pools(p):
	var area=Beasts.habitat(p)
	var dist=p.length()
	var limit=2 if dist<202 else (4 if dist<390 else (6 if dist<560 else 10))
	var stamp=area+str(limit)
	if cached.has(stamp):return cached[stamp]
	var group={"Normal":[],"Elite":[],"Boss":[],"slime":["slime"],"dragon":["dragon"],"extra":[]}
	for i in Beasts.count():
		var key=Beasts.id(i)
		var d=Beasts.row(key)
		var tag=Pack.family(key)
		var addon=Beasts.extras.get(key,{})
		if tag=="dragon":
			# Native dragons also travel. Add-on variants respect their specified habitat.
			if addon.is_empty() or area==d[2]:
				group.dragon.append(key)
				if area==d[2]:group.dragon.append(key)
			continue
		if d[2]!=area:continue
		if tag=="slime":
			if d[3]<=limit:group.slime.append(key)
		elif addon.has("chance"):
			group.extra.append([key,addon.chance])
		elif d[3]<=limit:
			group[Beasts.rank(key)].append(key)
	# Migration is a substitution inside the winning family, never an
	# independent chance to bypass a disabled slime or dragon ticket.
	group.migrants={"slime":[],"Normal":[],"Elite":[],"Boss":[]}
	for rank in ["Normal","Elite","Boss"]:
		for k in Beasts.migrants(area,rank,limit):
			match Pack.family(k):
				"slime":group.migrants.slime.append(k)
				"other":group.migrants[rank].append(k)
	group.extra.sort_custom(func(a,b):return a[1]<b[1] or (a[1]==b[1] and a[0]<b[0]))
	cached[stamp]=group
	return group
func choose(pool,rng):return pool[rng.randi_range(0,pool.size()-1)]
func encounters(cell,p):
	var zone=g.packs87.rules[region(p)]
	var group=pools(p)
	var result=[]
	for tag in ["dragon","slime"]:
		if rolled(cell,tag,zone[tag]):
			var chosen=choose(group[tag],stream(cell,tag+"_type"))
			if tag=="slime" and not Beasts.extras.has(chosen) and not group.migrants.slime.is_empty():
				var wander=stream(cell,"slime_migrant")
				if wander.randf()<.35:chosen=choose(group.migrants.slime,wander)
			result.append([tag,chosen])
	var hits=[]
	for e in group.extra:
		if rolled(cell,e[0]+"/spawn",e[1]):
			hits.append([e[0],e[1],stream(cell,e[0]+"/order").randi()])
	# Rare hits have priority if many packs request simultaneous spawns.
	hits.sort_custom(func(a,b):return a[1]<b[1] or (a[1]==b[1] and a[2]<b[2]))
	for hit in hits:result.append(["extra/"+hit[0],hit[0]])
	var rng=stream(cell,"ordinary")
	var night=watch%4 in [0,3]
	var v=rng.randf()
	var rank="Boss" if p.length()>555 and v<(.12 if night else .077) else ("Elite" if p.length()>244 and v<.32 else "Normal")
	var travelers=group.migrants[rank]
	if group[rank].is_empty():rank="Normal"
	var list=["wolf","goblin"]
	if p.length()>=202:
		list.append("skeleton")
		if night:list.append_array(["wraith","wraith"])
	var usual=choose(group[rank],rng) if not group[rank].is_empty() and rng.randf()<.86 else choose(list,rng)
	if not travelers.is_empty() and not Beasts.extras.has(usual):
		var wander=stream(cell,"ordinary_migrant")
		if wander.randf()<.275:usual=choose(travelers,wander)
	result.append(["ordinary",usual])
	return result

func valid_site(p):
	if not g.bound.grow(-6).has_point(p) or safe(p) or FIELD.has_point(p) or not g.passable(p):return false
	return not g.npcs.values().any(func(n):return not n.get("road811",false) and n.p.distance_squared_to(p)<110)
# Find an actual camp in the same habitat. Passing predators, dragons and
# incompatible parties keep a gap. Additional members stay close together.
func _site(origin,center,points,rng,apart,viewer):
	var angle=rng.randf()*TAU
	for i in 20:
		var r=rng.randf_range(18.,26.) if apart else rng.randf_range(2.6,5.75)
		var aim=center+Vector2.from_angle(angle+2.4*i)*r
		if aim.distance_squared_to(viewer)<16.*16. or aim.distance_squared_to(viewer)>75.*75.:continue
		if region(aim)!=region(origin) or Beasts.habitat(aim)!=Beasts.habitat(origin):continue
		var gap=16.*16. if apart else 2.4*2.4
		if points.any(func(v):return v.distance_squared_to(aim)<gap):continue
		if valid_site(aim):return aim
	return Vector2.INF

# All heads retain their pre-0.8.11 tokens. Reserve them before the
# siblings so no ordinary litter can crowd out a rarer ticket in its cell.
func plans(cell,p,choices,limit,viewer):
	var points=[]
	var camps=[]
	var heads=[]
	var jobs=[]
	for pair in choices:
		if jobs.size()>=limit or points.size()>=CAP:break
		var token="%d/%d/%s"%[cell.x,cell.y,pair[0]]
		var key=pair[1]
		var at=p
		var camp=token
		if not camps.is_empty():
			var shared=false
			for c in camps:
				var roll=stream(cell,pair[0]+"/meet/"+c.token).randi_range(0,99)
				if not c.people.all(func(k):return roll<Groups.acceptance(k,key)):continue
				at=_site(p,c.at,points,stream(cell,token+"/guest"),false,viewer)
				if not at.is_finite():continue
				shared=true
				camp=c.token
				c.people.append(key)
				break
			if not shared:
				at=_site(p,p,points,stream(cell,token+"/camp"),true,viewer)
				if not at.is_finite():continue
		if camp==token:camps.append({"token":token,"at":at,"people":[key]})
		points.append(at)
		var head={"viewer":viewer,"species":key,"token":token,"at":at,"cell":cell,"camp":camp}
		if token not in g.s.wild_taken:jobs.append(head)
		# A slain leader does not resurrect or make its siblings disappear.
		var size=Groups.size_at(key,stream(cell,pair[0]+"/size").randi_range(0,99))
		if size>1:heads.append([head,size])
	for seat in range(1,6):
		for h in heads:
			if jobs.size()>=limit:return jobs
			if seat>=h[1]:continue
			var head=h[0]
			var token=head.token+"/"+str(seat)
			var at=_site(p,head.at,points,stream(cell,token+"/seat"),false,viewer)
			if not at.is_finite():continue
			points.append(at)
			if token not in g.s.wild_taken:
				jobs.append({"viewer":viewer,"species":head.species,"token":token,"at":at,"cell":cell,"camp":head.camp})
	return jobs

func _arrive(job):
	var at=job.at
	var token=job.token
	if token in g.s.wild_taken or not valid_site(at):return
	var before=g.units.size()
	var species=job.species
	if Beasts._built_in(species):
		var seed_value=hash([g.s.wild_seed,token,watch,species])
		var biome=Beasts.habitat(at)
		birth(species,at,"",token,Eco.born(species,biome,seed_value),seed_value)
	else:g.battle.spawn(species,at)
	if before==g.units.size():return
	var u=g.units.back()
	u.merge({"cell86":job.cell,"pack86":token,"period":watch,"approach811":job.viewer,"camp811":job.camp,"social811":Groups.kind(species)})
	g.fauna.bind(u)
	u.ob.visible=u.p.distance_to(g.a)<75

# Remember where the player was when each live cell was first explored.
# Replaying the same plans avoids empty camps when saving beside a creature.
# Only old tokens confirmed by a fresh map/pack check are admitted.
func camp_snapshot():
	if g.room!="" or watch!=period():return {}
	var camps={}
	for u in g.units:
		if not u.has("pack86") or u.hp<=0 or u.period!=watch or not u.has("approach811"):continue
		if not camps.has(u.cell86):camps[u.cell86]={"viewer":u.approach811,"tokens":{}}
		camps[u.cell86].tokens[u.pack86]=u.id
	for job in pending:
		if not camps.has(job.cell):camps[job.cell]={"viewer":job.viewer,"tokens":{}}
		camps[job.cell].tokens[job.token]=job.species
	return camps

func _survey(cell,viewer):
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([g.s.wild_seed,cell,watch])
	var raw=Vector2(cell)*EDGE+Vector2(rng.randf_range(6,40),rng.randf_range(6,40))
	var dist=raw.distance_squared_to(viewer)
	if dist>78.*78. or dist<18.*18.:return []
	if not g.bound.grow(-6).has_point(raw) or safe(raw) or FIELD.has_point(raw) or rng.randf()>.72:return []
	var p=g.freepoint(raw)
	if raw.distance_to(p)>9 or p.distance_to(viewer)<18 or not valid_site(p):return []
	# One independent draw per eligible cell. Preserve the existing
	# priority for dragon tickets before filling open space with siblings.
	var choices=encounters(cell,p)
	var priority=p.distance_squared_to(viewer)
	if choices.front()[0]=="dragon":priority-=10000
	return [priority,cell,p,choices]

func _resume(camps):
	if not camps is Dictionary or camps.size()>CAP:return
	for cell in camps:
		if not cell is Vector2i or absi(cell.x)>23 or absi(cell.y)>23:continue
		var c=camps[cell]
		if not c is Dictionary or not c.get("tokens") is Dictionary or c.tokens.size()>CAP:continue
		if not c.get("viewer") is Vector2 or not c.viewer.is_finite():continue
		var site=_survey(cell,c.viewer)
		if site.is_empty():continue
		for job in plans(cell,site[2],site[3],CAP,c.viewer):
			if pending.size()>=CAP:return
			if job.at.distance_squared_to(g.a)>112.*112. or c.tokens.get(job.token)!=job.species:continue
			pending.append(job)
			seen[cell]=true

func scout(progressive=false):
	if g.room!="":return
	last=g.a
	if watch!=period():
		watch=period()
		pending.clear()
		if g.s.wild_watch!=watch:
			g.s.wild_watch=watch
			g.s.wild_taken.clear()
			g.s.wild_meals.clear()
			g.fauna.resume_camps.clear()
		seen.clear()
		if not g.fauna.resume_camps.is_empty():
			_resume(g.fauna.resume_camps)
			g.fauna.resume_camps.clear()
	var pop=0
	var held={}
	for u in g.units.duplicate():
		if not u.has("pack86"):continue
		if u.home.distance_squared_to(g.a)>112*112 or (u.period!=watch and u.p.distance_squared_to(g.a)>52*52):
			g.fauna.release(u)
			g.battle._cancel(u)
			g.units.erase(u)
			g.actor_pool.erase(u.ob)
			u.ob.queue_free()
		else:
			held[u.cell86]=true
			pop+=1
	for job in pending:
		held[job.cell]=true
		pop+=1
	var here=Vector2i((g.a/EDGE).floor())
	for cell in seen.keys():
		if cell not in held and (Vector2(cell)*EDGE+Vector2.ONE*EDGE*.5).distance_to(g.a)>95:seen.erase(cell)
	var sites=[]
	if pop<CAP:
		for i in range(-2,3):
			for j in range(-2,3):
				var cell=here+Vector2i(i,j)
				if cell in seen or cell in held:continue
				var site=_survey(cell,g.a)
				if not site.is_empty():sites.append(site)
	sites.sort_custom(func(a,b):return a[0]<b[0])
	for site in sites:
		if pop>=CAP:break
		seen[site[1]]=true
		var jobs=plans(site[1],site[2],site[3],CAP-pop,g.a)
		pending.append_array(jobs)
		pop+=jobs.size()
	# Loading a scene can fill the field synchronously. When exploring it,
	# the tick drains this bounded queue instead of building 24 models at once.
	if not progressive:
		for job in pending:_arrive(job)
		pending.clear()

# F12 provides one optional test encounter. The wilderness generator and
# the protected story encounters keep their own slots.
func lure(key):
	if not Beasts.matches(key):return
	g.show_screen("")
	if g.room!="" or safe(g.a):
		g.toast("Zum Anlocken musst du die Stadt verlassen.")
		return
	var spot=Vector2.INF
	for k in 16:
		var dir=Vector2.UP.rotated(-g.yaw+PI/8.*k)
		var aim=g.a+dir*6.75
		if safe(aim) or FIELD.has_point(aim) or not g.passable(aim):continue
		if g.npcs.values().any(func(n):return not n.get("road811",false) and n.p.distance_squared_to(aim)<25.):continue
		var ok=true
		for j in range(1,14):
			var step_at=g.a+dir*j*.5
			if not g.passable(step_at) or safe(step_at):
				ok=false
				break
		if ok:
			spot=aim
			break
	if not spot.is_finite():
		g.toast("Suche eine freie Stelle abseits der Häuser und Wege.")
		return
	for u in g.units.duplicate():
		if u.has("lured"):
			g.battle._cancel(u)
			g.units.erase(u)
			g.actor_pool.erase(u.ob)
			u.ob.queue_free()
	g.battle.spawn(key,spot)
	var foe=g.units.back()
	foe.lured=true
	foe.anger=true
	foe.recover=1.15
	foe.ob.rotation.y=g.angle(g.a-spot)
	g.pulse(spot,g.GOLD,1.8,.5)
	g.toast(Beasts.row(key)[0]+"   ·   "+Beasts.row(key)[5])
# Per-cell ration history lives for one watch, cave residents return at the morning bell.
func birth(parent,at,code,token,initial,seed_value,preferred=""):
	var cave=code!=""
	var area=g.room if cave else Beasts.habitat(at)
	if cave and g.s.cave_morning!=g.change.active:
		g.s.cave_morning=g.change.active
		g.s.cave_meals.clear()
	var bank=g.s.cave_meals if cave else g.s.wild_meals
	var recent=bank.get(token,initial)
	# Bad saves and changes in enabled packs cannot turn an old meal ID
	# into a lookup on a different creature's lineage.
	var allowed=Eco.profiles(parent)
	if not recent is Array or recent.size()!=5 or not recent.all(func(v):return v=="" or v in allowed):
		recent=initial
	var before=g.units.size()
	g.battle.spawn(Eco.resolve(parent,area,recent),at,code)
	if g.units.size()==before:return
	var u=g.units.back()
	u.biome=area
	u.diet_slot=token
	u.meals=recent
	var nearby=Eco.local(parent,area)
	u.forage=preferred if preferred!="" else (initial.back() if initial.back()!="" else (nearby[posmod(seed_value,nearby.size())] if not nearby.is_empty() else ""))
	u.feed_cd=19.+float(posmod(seed_value,14))

func feed(u,portion):
	if not u.has("meals") or u.hp<=0 or (portion!="" and portion not in Eco.profiles(u.id)):return
	u.meals=Eco.remember(u.meals,portion)
	u.feed_cd=32.
	if u.has("diet_slot"):
		if u.code!="" and g.s.cave_morning==g.change.active:g.s.cave_meals[u.diet_slot]=u.meals
		elif u.get("period",-1)==g.s.wild_watch:g.s.wild_meals[u.diet_slot]=u.meals
	var next=Eco.resolve(u.id,u.biome,u.meals)
	if next!=u.form and u.has("fauna_id"):g.fauna.views.before_form_change(u)
	g.battle.adapt(u,next)
	g.fauna.food_changed(u)

func cave(at,code,i):
	var seed_value=hash([g.s.wild_seed,g.change.active,code])
	if g.room=="karst":
		if i<2:
			var initial=["iron","iron","iron","iron","iron"] if i==0 else ["","","","",""]
			birth("hw001",at,code,code,initial,seed_value,"iron")
		else:g.battle.spawn("wolf",at,code)
	else:
		if i==0:birth("hw004",at,code,code,["","","tide","tide","tide"],seed_value,"tide")
		else:g.battle.spawn("skeleton" if i==1 else "goblin",at,code)

func act(_id):pass
