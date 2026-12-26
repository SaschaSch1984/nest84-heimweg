extends RefCounted
## Pure observations and approved hunt records. No reference to the inventory.
const R=preload("res://wildlife810/record.gd")
const T=R.T
var records:Dictionary={}
var forms:Dictionary={}
var seen:Dictionary={}
var materials:Dictionary={}

func _init():
	# Read-only mirror of the exact 0.8.9 table, used for a hint only.
	var db=JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/materials.json"))
	if not db is Dictionary:return
	var sources:Dictionary=db.specials.duplicate()
	for row in db.beasts:sources[row.key]=row.mat
	var tiers={}
	for row in db.materials:tiers[row.key]=int(row.tier)
	for base in sources:
		var key=sources[base]
		if tiers.has(key):materials[base]={"key":key,"tier":tiers[key]}

func init_state(raw:Variant):
	records.clear()
	forms.clear()
	seen.clear()
	if not raw is Dictionary:return
	for field in ["forms","seen"]:
		var entries=raw.get(field)
		if entries is Array:
			for i in mini(600,entries.size()):
				var f=entries[i]
				if f is String and f.length()<64 and T.valid_base(T.Eco.base(f)) and T.form_ok(T.Eco.base(f),f):
					if field=="seen":seen[f]=true
					else:forms[f]=true
	var data=raw.get("records")
	if not data is Dictionary:return
	for key in data:
		if not key is String or not T.valid_base(key) or not data[key] is Dictionary:continue
		var r:Dictionary=data[key]
		var count=R.integer(r.get("count"),0,99999999)
		if count==0:continue
		records[key]={"count":count,"scale":R.number(r.get("scale"),.1,2.,1.),"largest":R.word(r,"largest"),
			"rarity":R.integer(r.get("rarity"),1,100000,1),"rarest":R.word(r,"rarest"),
			"feature":R.word(r,"feature","normal",24),"rivals":R.integer(r.get("rivals"),0,count)}

func export_state()->Dictionary:
	return {"records":records.duplicate(true),"forms":forms.keys(),"seen":seen.keys()}

func observe(a:Dictionary):
	if not a.sandbox and not a.tamed:seen[a.form]=true

func record(a:Dictionary):
	if a.sandbox or a.tamed:return
	observe(a)
	forms[a.form]=true
	var r=records.get(a.base,{"count":0,"scale":0.,"largest":"","rarity":0,"rarest":"","feature":"","rivals":0})
	r.count=mini(99999999,r.count+1)
	if a.rival:r.rivals+=1
	if a.scale>r.scale:
		r.scale=a.scale
		r.largest=a.entity_id
	var rarity=T.rarity(a)
	if rarity>r.rarity:
		r.rarity=rarity
		r.rarest=a.entity_id
		r.feature={100000:"legendary",10000:"ancient",2000:"gold",1000:"two_heads",200:a.morph,50:"giant",13:"young",10:"strong",1:"normal"}[rarity]
	records[a.base]=r

func candidates(a:Dictionary)->Dictionary:
	# The only table in force is the base-species mapping. 02/01 own all bonus rolls.
	var source:Dictionary=materials.get(a.base,{})
	return {"entity_id":a.entity_id,"encounter_id":a.origin,"base":a.base,"form":a.form,
		"event_id":a.pending,"cause":a.cause,"material_hint":source.get("key",""),
		"ordinary":source.get("tier",99) in [0,1],"additional":[],"grants":false}
