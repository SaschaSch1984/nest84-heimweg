extends RefCounted
## Pure component rules on top of arsenal.plans. Never adds IDs to the arsenal.
const GRADES = ["Einfach", "Solide", "Fein", "Meisterlich", "Vollendet"]
const JOBS = ["Schmieden", "Schneidern", "Goldschmieden", "Raummagie", "Verzaubern", "Alchemie"]
const BLADES = ["sword","greatsword","saber","rapier","dagger","twin"]
const LABELS = {
	"blade":"Klinge", "head":"Kopf", "shaft":"Schaft", "body":"Grundkörper",
	"limbs":"Wurfarme", "rail":"Bolzenführung", "string":"Sehne", "grip":"Griff",
	"pommel":"Knaufstein", "guard":"Parierstange", "scabbard":"Scheide",
	"gem":"Einlage", "trim":"Beschlag", "lining":"Polsterung", "strap":"Riemen",
	"focus":"Fokus", "staff":"Stab", "cover":"Einband", "clasp":"Verschluss"
}
const ORDER = ["blade","body","head","limbs","shaft","staff","cover","rail","string","grip","guard","lining","strap","clasp","trim","pommel","gem","focus","scabbard"]
var _cache={}

static func zone(d, part):
	match part:
		"Klinge":return "blade"
		"Blatt":return "blade" if d.kind in BLADES else "head"
		"Stiel","Schaft":return "shaft" if d.slot=="weapon" else "body"
		"Spitze","Axtblatt","Kopf":return "head"
		"Knaufstein":return "pommel"
		"Zierbeschlag":return "guard" if d.kind in BLADES else "trim"
		"Griffwicklung","Griff":return "grip"
		"Einlage":return "gem"
		"Verstärkung","Fassung":return "trim"
		"Futter":return "lining" if d.weight>=2 and d.kind!="cloak" else "body"
		"Polster","Bezug":return "lining"
		"Riemen":return "strap"
		"Verschluss":return "clasp"
		"Wurfarme":return "limbs"
		"Sehne":return "string"
		"Bolzenführung":return "rail"
		"Stab":return "staff"
		"Einband":return "cover"
		"Fokus":return "focus"
	return "body"

static func _add(table, id, m, p, label=""):
	if not table.has(id):table[id]={}
	var r=p.duplicate()
	r.merge({"key":m.key,"mat":m.key,"name":m.name,"price":int(m.price),"family":m.family,
		"zone":id,"tint":m.tint,"source":m.source,"units":int(p.units),"tier":int(m.tier),
		"part":label if not label.is_empty() else p.part},true)
	table[id][m.key]=r

func table(ar,d):
	if d.is_empty() or d.has("archived"):return {}
	var code=d.kind+"_"+str(d.weight)
	if code in _cache:return _cache[code]
	var result={}
	var group=ar.plans.profiles.get(code,{})
	for key in group:
		var p=group[key]
		var m=ar.materials_by_key[key]
		var component=zone(d,p.part)
		_add(result,component,m,p)
		if d.kind in BLADES and component=="blade" and m.family=="metal":
			var guard=p.duplicate()
			guard.merge({"units":1,"surface":"inlay","delta":roundi(p.delta*.3),"hp":100+(m.hp-100)*.3,
				"speed":1.0,"power":1.0,"mode":""},true)
			_add(result,"guard",m,guard,"Zierbeschlag")
		if d.kind in BLADES and m.family in ["wood","leather","scale"]:
			var sheath=p.duplicate()
			sheath.merge({"units":1,"surface":"wrap","delta":0,"hp":100,"speed":1.0,"power":1.0,"mode":""},true)
			_add(result,"scabbard",m,sheath,"Scheide")
	_cache[code]=result
	return result

func fixed(ar,d):
	if d.get("mat","")=="" or d.has("archived"):return {}
	var g=ar.plans.profiles[d.kind+"_"+str(d.weight)]
	return {zone(d,g[d.mat].part):d.mat}

func slots(ar,d,stock):
	var options=table(ar,d)
	var locked=fixed(ar,d)
	var result=[]
	for id in ORDER:
		if id not in options:continue
		var rows=[]
		for m in options[id]:
			var r=options[id][m].duplicate()
			r.stock=stock.get(m,0)
			rows.append(r)
		var name=LABELS[id]
		if id=="head" and d.kind in ["axe","greataxe"]:name="Axtblatt"
		if id=="head" and d.kind=="spear":name="Spitze"
		if id=="body" and d.slot=="ring":name="Ringschiene"
		if id=="body" and d.weight>0:name="Außenschicht"
		result.append({"id":id,"name":name,"options":rows,"fixed":locked.get(id,"")})
	return result

func components(ar,d,parts):
	var source=table(ar,d)
	var result=[]
	for id in ORDER:
		if id in parts and parts[id] in source.get(id,{}):
			result.append(source[id][parts[id]].duplicate())
	return result

func validate_parts(ar,d,parts):
	if not parts is Dictionary or parts.size()>6:return "Ungültige Bauteilliste."
	var group=table(ar,d)
	for z in parts:
		if not (z is String and parts[z] is String and z in group and parts[z] in group[z]):
			return "Dieses Bauteil passt nicht zum gewählten Werkstoff."
	for z in fixed(ar,d):
		if parts.get(z,"")!=d.mat:return "Die Ausführung des Grundmusters ist festgelegt."
	return ""

static func grade(parts,skill):
	var peak=0
	var sum=0
	for p in parts:
		sum+=p.tier
		peak=maxi(peak,p.tier)
	if parts.is_empty():return 0
	# Deterministic: no random rolls, no bonus for repeatedly opening the preview.
	var score=mini(10,skill)+peak+floori(float(sum)/parts.size())+mini(2,parts.size()-1)
	return int(score>=4)+int(score>=8)+int(score>=12)+int(score>=17)

static func stats(d,parts,quality):
	# A catalog variant has already priced and applied its fixed component.
	var diff=0.0
	var resistance=float(d.get("hardness",100))
	var speed=1.0
	var power=1.0
	var sockets=int(d.sockets)
	var delta_stat=0
	if not parts.is_empty():
		for p in parts:
			if p.get("fixed",false):continue
			var weight=1.0 if p.surface=="primary" else .45
			diff+=p.delta*weight
			resistance+=float(p.hp-100)*weight
			speed*=lerpf(1.,p.speed,weight)
			power*=lerpf(1.,p.power,weight)
		delta_stat=clampi(roundi(diff),-8,12)
		resistance+=quality*3
	if d.stat=="space":delta_stat=0
	return {"stat":d.stat,"value":maxi(1,d.value+delta_stat),"hardness":clampi(roundi(resistance),40,280),
		"delay":snappedf(float(d.get("delay",0.0))*clampf(speed,.80,1.22),.0001),
		"power":snappedf(float(d.get("power",1.0))*clampf(power,.58,1.24),.0001),"sockets":sockets}

static func price(context,d,selected,old,reforge,confirmed,issues):
	var need={}
	var rank=int(d.rank)
	var changed=0
	var primary_ore=true
	for p in selected:
		rank=maxi(rank,p.tier)
		if p.surface=="primary" and p.family!="metal" and p.part not in ["Stiel","Schaft"]:primary_ore=false
		if old.get(p.zone,"")==p.mat:continue
		need[p.mat]=need.get(p.mat,0)+p.units
		changed+=1
	for z in old:
		if not selected.any(func(p):return p.zone==z):changed+=1
	var cosmetics_only=reforge and changed==0
	var work=0 if cosmetics_only else rank
	var required=0 if cosmetics_only else [0,1,3,6,9][rank]
	var labour=8+18*work+7*work*work
	if d.slot=="ring":labour=6+8*work
	if reforge:labour=3 if cosmetics_only else maxi(4,ceili(labour*.5))
	var ore=1+work if primary_ore else 0
	if d.slot=="ring":ore=work/2
	if d.job==0 and context.get("hammer",false):ore=ceili(ore*.5)
	if cosmetics_only:ore=0
	var invoice={"coins":labour,"ore":ore,"stock":{},"buy":{},"missing":{},"used":need}
	var confirm=false
	for key in need:
		var m=context.arsenal.materials_by_key[key]
		var supplied=clampi(int(context.stock.get(key,0)),0,need[key])
		if supplied>0:invoice.stock[key]=supplied
		var missing=need[key]-supplied
		if missing<=0:continue
		if m.tier>=3:
			invoice.missing[key]=missing
			issues.append("%d × %s fehlt. Nur aus eigenem Vorrat."%[missing,m.name])
			continue
		if m.tier==2:confirm=true
		invoice.buy[key]=missing
		invoice.coins+=missing*int(m.price)
	if confirm and not confirmed:issues.append("Kauf der Stufe 2 bitte ausdrücklich bestätigen.")
	if context.trade[d.job]<required:issues.append("%s erfordert Stufe %d."%[JOBS[d.job],required])
	if context.coins<invoice.coins:issues.append("Dir fehlen %d Kupfer."%(invoice.coins-context.coins))
	if context.ore<invoice.ore:issues.append("Dir fehlen %d Erz."%(invoice.ore-context.ore))
	return {"costs":invoice,"confirm":confirm,"required":required,"job":JOBS[d.job],"changed":changed}
