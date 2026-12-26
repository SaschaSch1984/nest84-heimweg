extends RefCounted
## Pure trait table. One personal random stream, never the map stream.
const Book=preload("res://bestiary/catalog.gd")
const Eco=preload("res://ecology/diet.gd")
const LEGACY=["slime","wolf","goblin","skeleton","wraith","dragon"]
const TWO_HEADS=["hw033","hw039","hw041","hw047","hw048","hw050"]
const BONDED=["hw001","hw002","hw003","hw004","hw008","hw009","hw012","hw013","hw014","hw015","hw019","hw021","hw026","hw027","hw028","hw029","hw030","hw031","hw032","hw033","hw034","hw035","hw036","hw037","hw038","hw039","hw040","hw041","hw042","hw043","hw044","hw045","hw046","hw047","wolf","slime"]
const MODES=["rest","hunt","guard","flee","forage","camp","patrol","follow","challenge","roam","rally","defend"]
const TINT={"normal":Color.WHITE,"albino":Color(1.09,1.12,1.16),"dark":Color(.60,.54,.73),"gold":Color(1.25,1.05,.55)}
const LABELS={"strong":"kräftig","young":"Jungtier","giant":"Riese","ancient":"uralt","two_heads":"zweiköpfig","legendary":"legendär","scar":"vernarbt","broken":"verletzt"}
const NAMES={"wolf":"Waldwolf","goblin":"Goblin","slime":"Quellschleim","dragon":"Sternendrache","skeleton":"Knochenwache","wraith":"Irrgeist"}
const BIOMES=["startwald","wald","wiese","schlund","ruine","riss","gruft","pass","ufer","karst","quell"]

static func valid_base(key:String)->bool:
	return key in LEGACY or Book._built_in(key)

static func form_ok(base:String,form:String)->bool:
	return base==form or (Book._built_in(base) and Eco.base(form)==base and Book.matches(form))

static func label(form:String)->String:
	if NAMES.has(form):return NAMES[form]
	return Book.row(form)[0] if Book.matches(form) else "Unbekannt"

static func token_ok(x:Variant,limit:int=96)->bool:
	if not x is String or x.is_empty() or x.length()>limit:return false
	for i in x.length():
		var n=x.unicode_at(i)
		if not ((n>=48 and n<=57) or (n>=65 and n<=90) or (n>=97 and n<=122) or n in [45,46,47,58,95]):return false
	return true

static func million(rng:RandomNumberGenerator)->int:
	return rng.randi_range(0,999999)

# Disjoint age/size intervals preserve the nominal frequencies among eligible animals.
static func draw(base:String,seed_value:int)->Dictionary:
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	rng.randi()
	var age=million(rng)
	var hue=million(rng)
	var strength=million(rng)
	var heads=million(rng)
	var rare=million(rng)
	var result=classify(base,age,hue,strength,heads,rare)
	var size=snappedf(rng.randf_range(.91,1.09),.001)
	result.scale=snappedf(size*(.62 if result.young else (1.39 if result.giant else 1.)),.001)
	result.seed=seed_value
	return result

static func classify(base:String,age:int,hue:int,strength:int,heads:int,rare:int)->Dictionary:
	var organic=base in BONDED or base in ["dragon","hw048","hw049","hw050","hw010","hw011","hw022"]
	var young=organic and age>=100 and age<80100
	var giant=age>=80100 and age<100100
	var ancient=age<100
	var morph="albino" if hue<5000 else ("dark" if hue<10000 else ("gold" if hue<10500 else "normal"))
	return {"morph":morph,"strong":strength<100000,"young":young,"giant":giant,
		"ancient":ancient,"legendary":rare<10,"two_heads":base in TWO_HEADS and heads<1000}

static func flags(a:Dictionary)->Array:
	var result=[]
	for k in LABELS:
		if a[k]:result.append(LABELS[k])
	if a.morph!="normal":result.append({"albino":"Albino","dark":"dunkel","gold":"golden"}[a.morph])
	return result

static func threat(a:Dictionary)->int:
	return (1 if a.strong else 0)+(2 if a.giant else 0)+(3 if a.two_heads else 0)+(4 if a.ancient else 0)+(5 if a.legendary else 0)+int(a.rival_rank)

static func rarity(a:Dictionary)->int:
	if a.legendary:return 100000
	if a.ancient:return 10000
	if a.morph=="gold":return 2000
	if a.two_heads:return 1000
	if a.morph!="normal":return 200
	if a.giant:return 50
	if a.young:return 13
	return 10 if a.strong else 1

static func rival_name(a:Dictionary)->String:
	var names=["Narbenmond","Sturmbiss","Fährtenbrecher","Nachtkamm","Aschenspur","Rostrot","Schiefzahn","Windschatten","Grimmblick","Eisenherz","Salzträne","Donnerhall"]
	return names[posmod(a.seed,names.size())]+" · "+label(a.base)

static func diet_for(base:String,biome:String,history:Array)->Dictionary:
	var local=Eco.local(base,biome)
	var choice=""
	var progress=0.
	var recent=history.slice(-5)
	recent.reverse()
	for q in recent:
		if not q is String or q not in local:continue
		var share=minf(1.,float(recent.count(q))/Eco.required(q))
		if share>progress:
			choice=q
			progress=share
	return {"diet":choice,"growth":progress}

static func title(a:Dictionary)->String:
	return a.name if a.name!="" else label(a.form)
