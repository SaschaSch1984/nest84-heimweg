extends RefCounted
## Only value types cross the save boundary. Recompute immutable traits from the original tuple.
const T=preload("res://wildlife810/traits.gd")
const Eco=T.Eco
const MAX_WATCH=200000000
const MAX_DAY=50000000
const MAX_ID=168

static func integer(n:Variant,lo:int,hi:int,fallback:int=0)->int:
	if typeof(n)==TYPE_INT:return clampi(n,lo,hi)
	if typeof(n)==TYPE_FLOAT and is_finite(n):return clampi(int(n),lo,hi)
	return fallback

static func number(n:Variant,lo:float,hi:float,fallback:float=0.)->float:
	return clampf(n,lo,hi) if typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(n)) else fallback

static func flag(d:Dictionary,key:String)->bool:
	return typeof(d.get(key))==TYPE_BOOL and d[key]

static func word(d:Dictionary,key:String,fallback:String="",max_length:int=MAX_ID)->String:
	var value=d.get(key)
	return value if T.token_ok(value,max_length) else fallback

static func identifier(seed_value:int,period:int,token:String,base:String)->String:
	return "w810:%d:%d:%s:%s"%[seed_value,period,base,token]

static func place(a:Dictionary,p:Vector2):
	a.location=p
	a.home=p

static func fresh(seed_value:int,period:int,token:String,base:String,biome:String)->Dictionary:
	var uid=identifier(seed_value,period,token,base)
	var seed_id=hash("wildlife810/traits/"+uid)
	var a=T.draw(base,seed_id)
	a.merge({"entity_id":uid,"origin":uid,"base":base,"form":base,"period":period,"pack86":token,
		"biome":biome,"birth_period":period,"birth_token":token,"sandbox":false,"story":"","location":Vector2.ZERO,"home":Vector2.ZERO,
		"mode":"rest","target":"","remaining":0.,"group":"","hp_ratio":1.,"wound":0.,"scar":false,"broken":false,
		"food":"","meals":[],"growth":0.,"diet":"","name":"","rival":false,"rival_rank":0,"rival_until":-1,
		"tamed":false,"active":false,"trust":0,"care_stamp":-1,"raised":0,"last_day":-1,"grown":false,
		"outcome":"","credited":false,"mark":"","hit_log":[],"last_care":"","last_duel":"","last_period":period,"pending":"","cause":""})
	return a

static func story_dragon(seed_value:int)->Dictionary:
	var a=fresh(seed_value,0,"nera","hw048","karst")
	a.story="nera"
	a.name="Nera"
	a.trust=100
	a.tamed=true
	a.morph="dark"
	a.scar=true
	a.young=true
	a.scale=.54
	for k in ["giant","ancient","legendary","strong","two_heads"]:a[k]=false
	return a

static func mature(a:Dictionary):
	if not a.young:return
	a.young=false
	a.grown=true
	a.scale=.97 if a.story=="nera" else snappedf(a.scale/.62,.001)

static func meals(a:Dictionary,food:Variant,history:Variant):
	var allowed=Eco.profiles(a.base)
	a.food=food if food is String and food in allowed else ""
	a.meals=[]
	if history is Array:
		for i in range(maxi(0,history.size()-5),history.size()):
			var f=history[i]
			a.meals.append(f if f is String and f in allowed else "")
	var progress=T.diet_for(a.base,a.biome,a.meals)
	a.growth=progress.growth
	a.diet=progress.diet

static func durable(a:Dictionary)->bool:
	return a.tamed or a.story!="" or a.rival or a.trust>0 or a.pending!="" or a.legendary

static func dump(a:Dictionary)->Dictionary:
	var saved={}
	for k in ["base","birth_period","birth_token","period","pack86","biome","form","mode","remaining","target","group",
		"hp_ratio","scar","broken","food","rival_rank","rival_until","tamed","trust","care_stamp","raised","last_day","grown",
		"outcome","last_care","last_duel","last_period","pending","cause","story","credited","mark"]:
		saved[k]=a[k]
	saved.meals=a.meals.duplicate()
	if not a.hit_log.is_empty():saved.hit_log=a.hit_log.duplicate()
	return saved

static func revive(uid:String,raw:Variant,seed_value:int,has_nera:bool)->Dictionary:
	if not raw is Dictionary:return {}
	var base=word(raw,"base")
	var loc=word(raw,"biome")
	var token=word(raw,"birth_token","",96)
	var born=integer(raw.get("birth_period"),0,MAX_WATCH,-1)
	if token=="" or born<0 or not T.valid_base(base) or loc not in T.BIOMES:return {}
	if uid!=identifier(seed_value,born,token,base):return {}
	var is_nera=word(raw,"story")=="nera"
	if is_nera and (not has_nera or token!="nera" or born!=0 or base!="hw048"):return {}
	if not is_nera and token=="nera":return {}
	var a=story_dragon(seed_value) if is_nera else fresh(seed_value,born,token,base,loc)
	a.period=integer(raw.get("period"),born,MAX_WATCH,born)
	a.pack86=word(raw,"pack86",token,96)
	a.origin=identifier(seed_value,a.period,a.pack86,base)
	a.last_period=integer(raw.get("last_period"),a.period,MAX_WATCH,a.period)
	var form=word(raw,"form",base)
	if T.form_ok(base,form):a.form=form
	var mode=word(raw,"mode")
	if mode in T.MODES:a.mode=mode
	a.remaining=number(raw.get("remaining"),0,90)
	for k in ["target","group","last_care","last_duel","pending"]:a[k]=word(raw,k)
	if raw.get("hit_log") is Array:
		for i in mini(6,raw.hit_log.size()):
			if T.token_ok(raw.hit_log[i]):a.hit_log.append(raw.hit_log[i])
	a.hp_ratio=number(raw.get("hp_ratio"),0.,1.,1.)
	a.wound=1.-a.hp_ratio
	a.scar=flag(raw,"scar") or is_nera
	a.broken=flag(raw,"broken")
	a.trust=100 if is_nera else (integer(raw.get("trust"),0,100) if base in T.BONDED else 0)
	a.tamed=is_nera or (a.trust>=100 and flag(raw,"tamed") and base in T.BONDED)
	a.care_stamp=integer(raw.get("care_stamp"),-1,MAX_WATCH,-1)
	a.last_day=integer(raw.get("last_day"),-1,MAX_DAY,-1)
	a.raised=integer(raw.get("raised"),0,60)
	if flag(raw,"grown") and a.tamed and a.raised>=3:mature(a)
	a.rival_rank=0 if a.tamed else integer(raw.get("rival_rank"),0,5)
	a.rival=a.rival_rank>0
	if a.rival:
		a.name=T.rival_name(a)
		a.trust=0
	a.rival_until=integer(raw.get("rival_until"),-1,MAX_WATCH,-1)
	var outcome=word(raw,"outcome")
	if not a.tamed and outcome in ["defeated","wildlife","environment","retired"]:a.outcome=outcome
	var cause=word(raw,"cause")
	if cause in ["player","companion","wildlife","environment"]:a.cause=cause
	if a.outcome!="defeated" or a.cause not in ["player","companion"]:a.pending=""
	a.credited=flag(raw,"credited") and a.pending=="" and a.outcome in ["defeated","retired"] and a.cause in ["player","companion"]
	if word(raw,"mark") in ["orun","mirai"]:a.mark=raw.mark
	meals(a,raw.get("food"),raw.get("meals"))
	return a
