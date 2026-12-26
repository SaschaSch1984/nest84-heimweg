extends RefCounted
## Pure previews, fixed-rate decisions. Intent only. No nodes, global RNG,
## spawning, resource consumption, damage, movement or world-state writes.
const RangeRules=preload("res://wild86.gd")
const Traits=preload("res://wildlife810/traits.gd")
const Diet=preload("res://ecology/diet.gd")
const THINK=.20
const MAX_SOURCES=64
const WORLD=Rect2(-1024,-1024,2048,2048)
const PROTECTED=[RangeRules.CITY,RangeRules.WEST,RangeRules.FIELD]
const DRAGONS=["dragon","hw048","hw050"]
const WOLVES=["wolf","hw041"]
const GOBLINS=["goblin","hw051","hw054","hw069"]
const FOXES=["hw028","hw049"]
const HUNTERS=["hw034","hw035","hw037","hw039","hw042","hw044","hw046","hw047"]
const QUARRY=["hw026","hw027","hw030","hw032","hw038","hw013","hw014"]
const BIG_GAME=["hw032","hw038"]
const BOSSES=["hw024","hw025","hw049","hw050","hw074","hw075","hw099","hw100"]
var _credit:=0.
var _clock:=0.
var _first:=true

func reset():
	_credit=0.
	_clock=0.
	_first=true

func plan(entity_id:String, animals:Dictionary, context:Dictionary)->Dictionary:
	# Preview does not modify inputs, tick accumulator or the random stream.
	var f=_frame(animals,context)
	if entity_id not in f.live:return {}
	return _intent(f.live[entity_id],f,0.)

func tick(delta:float, animals:Dictionary, context:Dictionary)->Array:
	if not is_finite(delta) or delta<=0.:return []
	if animals.is_empty() or _paused(context):
		_first=true
		_credit=0.
		return []
	_clock+=delta
	_credit+=delta
	if not _first and _credit<THINK:return []
	_first=false
	# A long frame expires timers without emitting missed attacks in bulk.
	var elapsed=_credit
	_credit=0.
	var f=_frame(animals,context)
	var decisions=[]
	for k in f.live:
		var action=_intent(f.live[k],f,elapsed)
		if not action.is_empty():decisions.append(action)
	# Commit after all decisions so peers see the same state regardless of order.
	for a in decisions:
		var u=animals[a.entity_id]
		u.mode=a.mode
		u.remaining=a.remaining
		u.target=a.target
		u.group=a.group
	return decisions

static func _paused(c:Dictionary)->bool:
	return c.get("indoors",false) or c.get("paused",false) or c.get("sandbox",false)

static func _social(base:String)->String:
	if base in DRAGONS:return "wyrm"
	if base in GOBLINS:return "goblin"
	if base in WOLVES:return "wolf"
	if base in FOXES:return "fox"
	return base

static func _open(p:Vector2,c:Dictionary)->bool:
	if not p.is_finite() or not WORLD.has_point(p):return false
	for area in PROTECTED:
		if area.has_point(p):return false
	var safe=c.get("safe")
	if safe is Callable and safe.is_valid() and safe.call(p):return false
	var path=c.get("passable")
	return not (path is Callable and path.is_valid()) or bool(path.call(p))

static func _segment(a:Vector2,b:Vector2,c:Dictionary)->bool:
	for area in PROTECTED:
		if area.intersects(Rect2(a,b-a).abs()):return false
	var steps=maxi(1,ceili(a.distance_to(b)/.29))
	for j in range(1,steps+1):
		if not _open(a.lerp(b,float(j)/steps),c):return false
	return true

static func _ally_first(a:Dictionary,b:Dictionary)->bool:
	if a.young!=b.young:return b.young
	if a.injured!=b.injured:return b.injured
	if a.priority!=b.priority:return a.priority>b.priority
	return a.id<b.id

func _frame(animals:Dictionary,c:Dictionary)->Dictionary:
	var f={"live":{}, "packs":{}, "c":c, "player":Vector2.INF, "resources":[], "time":_clock}
	if _paused(c) or animals.is_empty():return f
	# One independently managed follower can accompany at most 24 wild units.
	if animals.size()>RangeRules.CAP+1:return f
	var now=c.get("time_s",_clock)
	if typeof(now) in [TYPE_FLOAT,TYPE_INT] and is_finite(now):f.time=clampf(now,0.,1.e9)
	var player=c.get("player")
	if player is Vector2 and _open(player,c):f.player=player
	var names=[]
	for k in animals:
		if (k is String or k is StringName) and k!="" and k!="player":names.append(String(k))
	names.sort()
	var count=0
	var follower=false
	for k in names:
		var u=animals[k]
		if not u is Dictionary or u.get("entity_id",k)!=k or u.get("sandbox",false):continue
		if u.get("protected",false) or u.get("lured",false) or u.get("code","")!="":continue
		if u.get("outcome","")!="" or u.get("dead",false):continue
		var base=u.get("base","")
		var p=_from_context(f,"positions",k,u.get("location"))
		if not base is String or not Traits.valid_base(base) or not p is Vector2 or not _open(p,c):continue
		var health=u.get("hp_ratio",1.)
		if not typeof(health) in [TYPE_FLOAT,TYPE_INT] or not is_finite(health) or health<=0.:continue
		var tame=u.get("tamed",false)
		if tame:
			if not u.get("active",false) or follower:continue
			follower=true
		else:
			if count>=RangeRules.CAP:continue
			count+=1
		var home=u.get("home",p)
		if not home is Vector2 or not _open(home,c):home=p
		var young=u.get("young",false)
		var rank=int(u.get("ancient",false))*4+int(u.get("strong",false))*2+int(u.get("giant",false))
		var family=_social(base)
		f.live[k]={"id":k,"p":p,"home":home,"u":u,"family":family,"priority":rank,
			"base":base,"tame":tame,"young":young,"group":"","seat":0,"adults":0,"named":false,"seed":int(u.get("seed",0)),
			"injured":health<=.30 or u.get("wound",0.)>=.70,
			"dragon":family=="wyrm" and not young,
			"predator":not young and (family in ["wolf","fox","wyrm"] or base in HUNTERS)}
	# Named sightings come from the story layer. They do not turn an ordinary
	# creature into a random legendary or summon a replacement.
	for story in ["mirai","orun"]:
		var sight=_from_context(f,"sightings",story,{})
		if not sight is Dictionary:continue
		var who=sight.get("entity_id","")
		if who in f.live and f.live[who].u.get("origin","")==sight.get("encounter_id"):
			f.live[who].named=true
	var all=f.live.values()
	all.sort_custom(_ally_first)
	for leader in all:
		if leader.tame or leader.young or leader.group!="":continue
		var members=[leader.id]
		for peer in all:
			if peer.id==leader.id or peer.tame or peer.group!="" or leader.family!=peer.family:continue
			var reach=46. if leader.family in ["wolf","goblin"] else 26.
			if peer.u.get("group","")==leader.id:reach+=8.
			if leader.p.distance_squared_to(peer.p)>reach*reach:continue
			peer.group=leader.id
			peer.seat=members.size()
			members.append(peer.id)
			if members.size()>=6:break
		if members.size()>1 or leader.family=="goblin":
			leader.group=leader.id
			f.packs[leader.id]=members
			for member in members:
				if not f.live[member].young and not f.live[member].injured:leader.adults+=1
	var resources=c.get("resources",[])
	if resources is Array:
		for i in mini(resources.size(),MAX_SOURCES):
			var src=resources[i]
			if src is Dictionary and src.get("food","") in Diet.FOOD and src.get("p") is Vector2 and _open(src.p,c) and src.get("available",true):
				f.resources.append(src)
	return f

static func _result(a:Dictionary,mode:String,target:String="",ttl:float=0.)->Dictionary:
	return {"entity_id":a.id,"origin":a.u.get("origin",""),"encounter_id":a.u.get("origin",""),"period":a.u.get("period",-1),
		"mode":mode,"target":target,"group":a.group,"action":"wait","to":a.p,"speed":0.,
		"remaining":maxf(0.,ttl),"ttl":THINK*1.5}

static func _move(a:Dictionary,f:Dictionary,result:Dictionary,goal:Vector2,speed:float)->Dictionary:
	if not goal.is_finite():return result
	var offset:Vector2=goal-a.p
	if offset.length_squared()<.16:return result
	var stride=offset.limit_length(1.7)
	var side=1. if a.seed%2==0 else -1.
	for angle in [0.,.52,-.52,1.05,-1.05,1.46,-1.46]:
		var next=a.p+stride.rotated(angle*side)
		if not _segment(a.p,next,f.c):continue
		result.action="move"
		result.to=next
		result.speed=speed
		break
	return result

static func _from_context(f:Dictionary,field:String,id:String,fallback):
	var table=f.c.get(field,{})
	return table.get(id,fallback) if table is Dictionary else fallback

static func _threat(a:Dictionary,f:Dictionary)->String:
	var key=_from_context(f,"threats",a.id,"")
	if key=="player" and f.player.is_finite() and not a.tame:return key
	if key in f.live and key!=a.id and not f.live[key].tame and f.live[key].family!=a.family and a.p.distance_squared_to(f.live[key].p)<42.*42.:
		return key
	return ""

static func _position(f:Dictionary,id:String)->Vector2:
	if id=="player":return f.player
	if id in f.live:return f.live[id].p
	return Vector2.INF

static func _closest(a:Dictionary,f:Dictionary,kind:String,radius:float)->String:
	var best=radius*radius
	var key=""
	for k in f.live:
		var b=f.live[k]
		if b.tame or k==a.id or a.family==b.family:continue
		var d=a.p.distance_squared_to(b.p)
		if d>=best:continue
		match kind:
			"dragon":
				if not b.dragon:continue
			"danger":
				if not b.predator:continue
			"prey":
				if b.base not in QUARRY:continue
				if b.base in BIG_GAME and not b.young and a.family=="fox":continue
				if b.base in BIG_GAME and not b.young and a.family=="wolf" and a.adults<2:continue
			"border":
				if a.home.distance_squared_to(b.p)>22.*22.:continue
		best=d
		key=k
	return key

static func _flee(a:Dictionary,f:Dictionary,key:String,keep:float)->Dictionary:
	var p=_position(f,key)
	var escape=a.home if not p.is_finite() else a.p+(a.p-p).normalized()*9.
	if escape==a.p:escape=a.p+Vector2.from_angle(posmod(a.seed,360)*PI/180.)*7.
	return _move(a,f,_result(a,"flee",key,keep),escape,1.12 if a.injured else 1.26)

static func _chase(a:Dictionary,f:Dictionary,mode:String,key:String,cd:float)->Dictionary:
	var target=_position(f,key)
	var intent=_result(a,mode,key,cd)
	if not target.is_finite():return intent
	var distance=a.p.distance_to(target)
	if distance<=1.68:
		# 01 is the only authority for player attacks, hit tests and damage.
		if key!="player" and cd<=0. and _segment(a.p,target,f.c):
			intent.action="attack"
			intent.cause="companion" if a.tame else "wildlife"
			intent.remaining=1.65 if a.dragon else 1.1
		return intent
	if a.seat>0 and distance>4. and mode=="hunt":
		var flank=1. if a.seat%2==1 else -1.
		target+=a.p.direction_to(target).orthogonal()*flank*minf(4.,distance*.32)
	return _move(a,f,intent,target,1.14 if mode=="hunt" else 1.)

static func _forage(a:Dictionary,f:Dictionary,cd:float)->Dictionary:
	if f.resources.is_empty() or _from_context(f,"feed_cd",a.id,0.)>0.:return {}
	var allowed=Diet.local(a.base,a.u.get("biome",""))
	if allowed.is_empty():return {}
	var best=22.*22.
	var found={}
	for src in f.resources:
		if not src.food in allowed:continue
		var cost=a.p.distance_squared_to(src.p)
		# Prefer a familiar food when two edible sources are comparably close.
		if a.u.get("food","")==src.food:cost*=.82
		if cost<best:
			best=cost
			found=src
	if found.is_empty():return {}
	var intent=_result(a,"forage","",cd)
	intent.resource=found.get("id","")
	intent.food=found.food
	if a.p.distance_squared_to(found.p)<=1.4*1.4 and _segment(a.p,found.p,f.c):
		if cd<=0.:
			intent.action="meal"
			intent.remaining=32.
		return intent
	return _move(a,f,intent,found.p,.72)

static func _circle(a:Dictionary,f:Dictionary,mode:String,center:Vector2,radius:float,speed:float)->Dictionary:
	var step=floori(f.time/4.)
	var heading=posmod(a.seed,360)*PI/180.+step*.89
	return _move(a,f,_result(a,mode),center+Vector2.from_angle(heading)*radius,speed)

static func _intent(a:Dictionary,f:Dictionary,elapsed:float)->Dictionary:
	if _from_context(f,"busy",a.id,false):return {}
	var previous=a.u.get("mode","rest")
	var last=a.u.get("target","")
	var remaining=maxf(0.,float(a.u.get("remaining",0.))-elapsed)
	var combat_cd=remaining if previous in ["hunt","guard","patrol","defend"] else 0.
	var threat=_threat(a,f)
	var player=f.player
	if a.tame:
		if not player.is_finite():return _result(a,"rest")
		var attacker=f.c.get("attacker",_from_context(f,"threats","player",""))
		if not a.young and not a.injured and attacker in f.live and not f.live[attacker].tame:
			if player.distance_squared_to(f.live[attacker].p)<9.*9. and player.distance_squared_to(a.p)<14.*14.:
				return _chase(a,f,"defend",attacker,combat_cd)
		var follow=_result(a,"follow","player")
		var d=a.p.distance_to(player)
		if d>2.25:return _move(a,f,follow,player,1.3 if d>9. else .89)
		return follow
	if not a.dragon and a.base not in BOSSES:
		var sky=_closest(a,f,"dragon",27.)
		if sky!="":return _flee(a,f,sky,3.)
	if a.injured:
		if threat=="":threat=_closest(a,f,"danger",15.)
		if threat=="" and a.p.distance_squared_to(player)<12.*12.:threat="player"
		if threat!="":return _flee(a,f,threat,2.4)
	if previous=="flee" and remaining>0.:
		return _flee(a,f,last if _position(f,last).is_finite() else "",remaining)
	if a.injured:
		return _move(a,f,_result(a,"rest"),a.home,.6)
	var leader=f.live.get(a.group,a)
	var pack=f.packs.get(a.group,[])
	if a.young:
		if threat=="":threat=_closest(a,f,"danger",18.)
		if threat!="":return _flee(a,f,threat,1.7)
	if a.young and a.group!="":
		var shelter=_result(a,"follow",leader.id)
		if a.p.distance_squared_to(leader.p)>3.8*3.8:return _move(a,f,shelter,leader.p,.95)
		var snack=_forage(a,f,remaining if previous=="forage" else 0.)
		return snack if snack.get("action","")=="meal" else shelter
	if not a.young:
		for peer in pack:
			var child=f.live[peer]
			if not child.young or a.p.distance_squared_to(child.p)>28.*28.:continue
			var hazard=_threat(child,f)
			if hazard=="":hazard=_closest(child,f,"danger",12.)
			if hazard=="" and player.distance_squared_to(child.p)<4.*4.:hazard="player"
			if hazard!="":return _chase(a,f,"guard",hazard,combat_cd)
	if a.base in QUARRY:
		if threat=="":threat=_closest(a,f,"danger",18.)
		if threat!="":return _flee(a,f,threat,1.7)
	if threat!="":return _chase(a,f,"guard",threat,combat_cd)
	if a.u.get("rival",false) and a.p.distance_squared_to(player)<20.*20.:
		return _chase(a,f,"challenge","player",0.)
	if a.dragon:
		if a.p.distance_squared_to(a.home)>28.*28.:
			return _move(a,f,_result(a,"patrol"),a.home,.87)
		var intruder=_closest(a,f,"border",21.)
		if intruder!="":return _chase(a,f,"patrol",intruder,combat_cd)
		if player.distance_squared_to(a.home)<16.*16.:return _chase(a,f,"challenge","player",0.)
	elif a.predator:
		if a.p.distance_squared_to(a.home)>48.*48.:
			return _move(a,f,_result(a,"rally"),a.home,.86)
		var prey=_closest(leader,f,"prey",29.)
		if prey!="" and a.p.distance_squared_to(f.live[prey].p)<37.*37.:
			return _chase(a,f,"hunt",prey,combat_cd)
		if a.seat>0 and a.p.distance_squared_to(leader.p)>7.*7.:
			return _move(a,f,_result(a,"rally",leader.id),leader.p,.89)
	var provision=_forage(a,f,remaining if previous=="forage" else 0.)
	if not provision.is_empty():return provision
	if a.named or a.u.get("legendary",false) or a.u.get("story","")!="":
		return _circle(a,f,"roam",a.home,19.,.78)
	if a.dragon:return _circle(a,f,"patrol",a.home,12.,.67)
	if a.family=="goblin":
		var hearth=leader.home
		if a.seat%3==1:return _circle(a,f,"patrol",hearth,8.,.65)
		if a.seat%3==2:return _circle(a,f,"forage",hearth,14.,.8)
		var camp=_result(a,"camp",leader.id)
		camp.site=hearth
		if a.p.distance_squared_to(hearth)>4.*4.:return _move(a,f,camp,hearth,.73)
		if a.id==leader.id:camp.action="camp"
		return camp
	if a.family=="wolf" and not a.young and a.seat==0:return _circle(a,f,"patrol",a.home,12.,.72)
	if posmod(floori(f.time/4.)+a.seed,3)==0 and not a.young:return _circle(a,f,"forage",a.home,4.,.48)
	return _result(a,"rest")
