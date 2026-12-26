extends SceneTree
## Optional gallery rendered by the runtime icon path. No game save / user://.
## Set FORGE_PORTRAITS to an existing, absolute output directory.
const View=preload("res://forge810/appearance.gd")
const Recipes=preload("res://forge810/recipes.gd")
const Gear=preload("res://gear.gd")
const MIXES=[
	["mithril","dragonleather","ruby","gold","rosewood","moonsilk","dragonhide"],
	["ember","rosewood","fox","fireopal","rubyhide","sunhair","bronze"],
	["moonmetal","worldwood","sapphire","silk","frost","wolf","silver"],
	["thorn","ebony","emerald","dragonhide","grave","pig","brass"],
	["stariron","ash","starglass","astral","moonsilk","bear","gold"],
]
var gallery:=[]
var recipes:=Recipes.new()
var out_dir:=OS.get_environment("FORGE_PORTRAITS")
var ar
var failed:=false

func _initialize()->void:
	if out_dir.is_empty() or not DirAccess.dir_exists_absolute(out_dir):
		printerr("FORGE_PORTRAITS benötigt einen vorhandenen Zielordner.")
		quit(1)
		return
	var gear:=Gear.new()
	ar=gear.arsenal
	var sword=ar.get_item(ar.start)
	var mixed={"blade":"mithril","grip":"dragonleather","pommel":"ruby","guard":"gold","scabbard":"rosewood"}
	for i in 4:
		add(sword,mixed,5,i)
	add(sword,{"blade":"wood","grip":"pig"},0,0)
	add(sword,{"blade":"steel","grip":"fox","pommel":"amber"},2,0)
	add(sword,{"blade":"mithril","grip":"dragonleather","pommel":"ruby"},5,0)
	add(sword,{},0,0)
	var kinds:={}
	for id in range(ar.start,ar.base_end):
		var d=ar.get_item(id)
		if d.kind in kinds:continue
		if d.slot=="weapon" and int(d.rank)<4:continue
		if d.kind in ["armor","gloves","boots","legs","head","shoulder"] and int(d.weight)<3:continue
		kinds[d.kind]=true
		var parts:={}
		var palette:Array=MIXES[kinds.size()%MIXES.size()]
		var options:=Dictionary(recipes.table(ar,d))
		for zone in options:
			if zone=="scabbard" or parts.size()>=5:continue
			for key in palette:
				if options[zone].has(key) and key not in parts.values():
					parts[zone]=key
					break
			if not parts.has(zone) and not options[zone].is_empty():
				parts[zone]=options[zone].keys().back()
		add(d,parts,3,0)
	var file:=FileAccess.open(out_dir.path_join("poses.json"),FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify(gallery,"  "))
	file.close()
	print("Forge portraits • ",gallery.size()," PNG, ",kinds.size()," Grundtypen.")
	quit(1 if failed else 0)

func add(d:Dictionary,parts:Dictionary,stage:int,wear:int)->void:
	var rows:Array=recipes.components(ar,d,parts)
	if rows.size()!=parts.size():
		printerr(d.key," ungültige Auswahl ",parts)
		failed=true
		return
	var v:={"item":d,"parts":rows,"stage":stage,"wear":wear,"rune_color":"59f8ff" if stage>0 and d.slot=="weapon" else ""}
	var pic:=View.icon(v)
	var filename:="%02d_%s.png"%[gallery.size(),d.kind]
	if pic.get_used_rect().get_area()==0 or pic.save_png(out_dir.path_join(filename))!=OK:
		printerr("PNG-Fehler ",filename)
		failed=true
	var details:=[]
	for p in rows:
		details.append({"part":p.part,"material":p.name,"zone":p.zone,"key":p.mat,"tone":p.tint})
	gallery.append({"file":filename,"key":d.key,"title":d.title,"slot":d.slot,"kind":d.kind,"house":d.house,"stage":stage,"wear":wear,"parts":parts,"details":details,"rune":v.rune_color})
