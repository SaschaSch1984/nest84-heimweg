extends RefCounted
## Physical threat, separate from player and adventurer guild ranks.
const Book=preload("res://bestiary/catalog.gd")
const RANKS=["F","E","D","C","B","A","S"]
const LEGACY={"slime":1,"goblin":1,"wolf":2,"skeleton":3,"wraith":4,"boss":5,"armor":6,"crossbow":6,"dragon":8,"titan":10,"asgardfight":10}
const SKILLS={
	"Panzerhaut":"Über halbem Leben 20 % weniger Schaden. Bruch hebt den Schutz auf.",
	"Blutdurst":"Heilt sich um 30 % des zugefügten Schadens.",
	"Windschritt":"Verfolgt dich 25 % schneller.",
	"Raserei":"Unter 40 % Leben trifft es 25 % härter.",
	"Frostherz":"Befreit sich doppelt so schnell aus Eis und Verlangsamung.",
	"Donnerhall":"Jeder dritte Angriff erzeugt einen Ring. Geh in die Mitte oder hinaus!"
}

static func profile(key:String,depth:int=0)->Dictionary:
	var named=Book.matches(key)
	var family=Book.Eco.base(key) if named else key
	var level=int(Book.row(family)[3]) if named else LEGACY.get(key,1)
	var tag=Book.rank(family) if named else ("Boss" if key in ["boss","dragon","titan","asgardfight"] else ("Elite" if key in ["wraith","armor","crossbow"] else "Normal"))
	level=clampi(level+depth,1,15)
	var grade=clampi((level-1)/2+{"Normal":0,"Elite":1,"Boss":2}.get(tag,0),0,6)
	# Scale once, on top of existing species/form stats. Pack overrides are absolute.
	var spec=Book.extras.get(key,{})
	return {"level":level,"rank":RANKS[grade],"tag":tag,
		"hp_pct":0 if spec.has("hp") else 2*(level-1)+2*grade,
		"hit_pct":0 if spec.has("damage") else level-1+grade}

static func health(raw,info,depth:int=0)->int:
	return roundi(raw*(1.+depth*.41)*(1.+info.hp_pct*.01))

static func chance(info,row:Dictionary={})->int:
	if row.get("legendary",false):return 100
	var n={"Normal":0,"Elite":40,"Boss":75}.get(info.tag,0)
	if row.get("ancient",false) or row.get("two_heads",false) or row.get("morph","")=="gold":return maxi(n,85)
	if row.get("giant",false) or row.get("morph","normal")!="normal":return maxi(n,55)
	if row.get("strong",false):return maxi(n,25)
	return n

static func pick(info,seed_value:int,identity:String,base:String,row:Dictionary={})->String:
	# Two independent deterministic draws. Do not disturb the global RNG or
	# use mutable position, time, health, form or player progress as entropy.
	var rate=chance(info,row)
	if rate==0 or identity=="" or base in ["armor","crossbow","asgardfight"] or Book.extras.has(base):return ""
	var salt="%s/%s/%s/"%[seed_value,base,identity]
	if (salt+"gift").hash()%100>=rate:return ""
	var list=SKILLS.keys()
	# Authored multi-stage encounters depend on fixed wound thresholds.
	if base in ["boss","dragon","titan"]:
		list.erase("Panzerhaut")
		list.erase("Blutdurst")
	if not Book.matches(base) or Book.row(base)[4]=="ring":list.erase("Donnerhall")
	return list[("kind/"+salt.reverse()).hash()%list.size()]

static func bind(u,seed_value:int,row:Dictionary={}):
	var identity=row.get("entity_id",u.get("code",""))
	if identity=="" and u.has("pack86"):identity="%s:%s"%[u.pack86,u.period]
	if identity=="" and u.has("home"):identity=str(u.home)
	u.gift812=pick(u.threat812,seed_value,identity,u.id,row)

static func badge(key:String)->String:
	var info=profile(key)
	return "%s  ·  St. %d  ·  %s"%[info.tag,info.level,info.rank]

static func factor(u)->float:
	var scale=1.+u.get("threat812",{}).get("hit_pct",0)*.01
	return scale*1.25 if u.get("gift812","")=="Raserei" and u.hp<.4*u.maxhp else scale
