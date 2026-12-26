extends SceneTree
## In-editor integration rehearsal with the unmodified 0.8.9 rig.
const Gear=preload("res://gear.gd")
const Identity=preload("res://identity.gd")
const Recipes=preload("res://forge810/recipes.gd")
const View=preload("res://forge810/appearance.gd")
const Mount=preload("res://forge810/visual_mount.gd")
const Weapon=preload("res://forge810/visual_weapon.gd")
const MIX={"blade":"mithril","grip":"dragonleather","pommel":"ruby","guard":"gold","scabbard":"rosewood"}
var gear:=Gear.new()
var ar=gear.arsenal
var rules:=Recipes.new()
var failures:=0
var checks:=0
var models:={}
var rigs:=0

class PreviewHero:
	extends "res://actors.gd"
	const Builder=preload("res://forge810/visual_weapon.gd")
	const Coats=preload("res://forge810/appearance.gd")

	func _weapon(hand:Vector3,w:int)->void:
		if kind=="hero" and _kit("weapon").has("forge810"):
			Builder.new().build(self,hand,_kit("weapon"))
			return
		super(hand,w)

	func _dye(key:String,base:Color)->Color:
		var row:=_kit(key)
		if not row.has("forge810"):return super(key,base)
		var dye=outfit_data.get("dyes",{}).get(key)
		if key=="shirt" and row.get("surface","")=="primary" and dye in Identity.LINEN:dye=null
		return Coats.fabric(row,dye,key)

	func _magic(key:String,base:Color)->Color:
		var row:=_kit(key)
		if not row.has("forge810"):return super(key,base)
		return Coats.edging(row,outfit_data.get("glow",{}).get(key))

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		if failures<24:push_error(msg)
		failures+=1

func hero()->PreviewHero:
	var actor:=PreviewHero.new()
	root.add_child(actor)
	actor.setup("hero")
	actor.clock=0.
	return actor

func sample(d:Dictionary,wear:int=0,stage:int=4)->Dictionary:
	var mix:={}
	var table:Dictionary=rules.table(ar,d)
	for z in table:
		if mix.size()>=5:break
		for mat in ["mithril","dragonleather","ruby","moonmetal","moonsilk","worldwood","dragonhide","gold","rosewood","frost","opal","linen"]:
			if mat in table[z] and not mat in mix.values():
				mix[z]=mat
				break
		if not mix.has(z):mix[z]=table[z].keys().back()
	if d.kind=="sword":mix=MIX.duplicate()
	return {"key":d.key,"item":d,"stage":stage,"wear":wear,"parts":rules.components(ar,d,mix),"path":2,"enchant":1,"rune_color":"47e8ff","mark":"Südtor"}

func wardrobe(rows:Array,portrait:int=0)->Dictionary:
	var cfg:Dictionary=Identity.starter([0,1,1,1],Identity.preset(portrait))
	var mapping:={}
	cfg.arsenal={}
	for v in rows:
		var d:Dictionary=v.item
		mapping[v.key]=v
		if d.slot=="ring":
			cfg.ring_models=[[],[],[],[d],[],[],[],[],[],[]]
		else:
			cfg.arsenal[d.slot]=d
			cfg[d.slot]=int(d.look)
	var dressed:=View.outfit(cfg,mapping)
	for slot in cfg.arsenal:
		check(not cfg.arsenal[slot].has("forge810"),"No changes to input rows")
		check(dressed.arsenal[slot].has("forge810"),"Missing slot "+slot)
	return dressed

func probe_weapon(actor:PreviewHero,mount,d:Dictionary)->void:
	var name:String=d.kind
	var key:=Weapon.socket(name)
	check(actor.rig.has("forge_hook") and actor.rig.has(key),name+" sockets")
	if not actor.rig.has(key):return
	var node:MeshInstance3D=actor.rig[key]
	var src:=node.mesh
	var count:int=src.surface_get_array_len(0)
	check(src.get_surface_count()==1,name+" single surface")
	if name=="sword":
		var tags:={}
		for c in src.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
			tags[roundi(c.a*32.)-20]=true
		check(tags.has(2) and tags.has(6) and tags.has(9),"Metal, leather and gem need independent tags")
	for step in range(11):
		actor.pose(.05,true,.09*step)
		mount.set_draw(step*.1)
		check(node.global_transform.is_finite(),name+" non-finite draw transform")
		if step==0:
			check(node.global_position.distance_to(actor.rig.forge_hook.global_position)<.0001,name+" holster mismatch")
		if step==10:
			check(node.get_parent().transform.is_equal_approx(Transform3D.IDENTITY),name+" pose mismatch")
	mount.apply_environment({"lod":1,"wetness":1.8,"snow":.36,"mud":-.4})
	check(node.material_override.get_shader_parameter("weather")==Vector3(1.,.36,0.),name+" precipitation limits")
	check(node.material_override.get_shader_parameter("lod")==1,name+" mid range")
	mount.apply_environment({"lod":2})
	var far:=node.mesh
	check(far.surface_get_array_len(0)<count,name+" low geometry")
	mount.apply_environment({"lod":0,"indoor":true,"snow":.96,"wetness":.93})
	check(node.material_override.get_shader_parameter("weather")==Vector3.ZERO,name+" indoor")
	check(node.mesh==src,name+" original restored")
	mount.apply_environment({"lod":7})
	check(node.mesh==far,name+" low geometry reused")
	rigs+=1

func run()->void:
	var actor:=hero()
	var controller:=Mount.new()
	check(not Mount.Weather.get_shader_uniform_list().is_empty(),"Shader uniforms")
	var profiles:={}
	for id in range(ar.start,ar.base_end):
		var d:Dictionary=ar.get_item(id)
		var profile:String=d.kind+"_"+str(d.weight)
		if profiles.has(profile):continue
		profiles[profile]=true
		models[d.kind]=d
		var visual:=sample(d)
		var first:=View.icon(visual)
		check(first.get_used_rect().get_area()>0,d.key+" empty image")
		first.fill(Color.TRANSPARENT)
		check(View.icon(visual).get_used_rect().get_area()>0,d.key+" cache contaminated")
		actor.outfit(wardrobe([visual]))
		actor.pose(.05,true,.3)
		check(controller.bind(actor),d.key+" bind")
		if d.slot=="weapon":probe_weapon(actor,controller,d)
		else:
			controller.apply_environment({"mud":.6,"snow":.5,"wetness":.94,"lod":2})
			check(actor.rig.trunk.material_override.get_shader_parameter("weather")==Vector3(.94,.5,.6),d.key+" clothing climate")
		await process_frame
	check(models.size()==35 and rigs==20,"Missing equipment families")
	var d:Dictionary=ar.get_item(ar.start)
	var prior:PackedByteArray
	for wear in 4:
		var v:=sample(d,wear,5)
		var row:=View.avatar_row(v)
		check((row.rune_color=="")== (wear==3),d.key+" damaged rune")
		var tile:=View.icon(v)
		var data:=tile.get_data()
		var tip:=0
		for y in range(60):
			for x in range(130,192):
				if x-y>110 and tile.get_pixel(x,y).a>.5:tip+=1
		check((tip==0)==(wear==3),"Sword tip and wear band "+str(wear))
		check(prior!=data,d.key+" wear "+str(wear))
		prior=data
		actor.outfit(wardrobe([v]))
		controller.bind(actor)
		controller.set_draw(.0)
		await process_frame
	var other:=hero()
	var dressed:=wardrobe([sample(d)])
	actor.outfit(dressed)
	other.outfit(dressed)
	var second:=Mount.new()
	controller.bind(actor,{"snow":.85})
	second.bind(other,{"wetness":.17})
	var a:MeshInstance3D=actor.rig.forge_hand
	var b:MeshInstance3D=other.rig.forge_hand
	check(a.mesh==b.mesh and a.material_override!=b.material_override,"Shared mesh and local appearance")
	controller.apply_environment({"snow":.84,"lod":2})
	check(b.mesh!=a.mesh and b.material_override.get_shader_parameter("weather")==Vector3(.17,0.,0.),"Independent LOD and weather")
	controller.unbind()
	second.unbind()
	check(a.material_override==null and a.mesh==b.mesh and a.get_parent()==actor.rig.rarm,"Clean detach")
	var skin:=sample(ar.get_item(ar.start+4))
	skin.key=d.key
	var original:=d.duplicate(true)
	var adapted:=View.outfit({"arsenal":{"weapon":d},"weapon":int(d.look)},{d.key:skin})
	check(adapted.arsenal.weapon.key==skin.item.key and d==original,"Skin separation")
	check(not View.outfit({}, {d.key:skin}).has("arsenal"),"Hidden slots remain hidden")
	actor.free()
	other.free()
	await process_frame
	if OS.get_environment("FORGE_MESH")!="":await capture(OS.get_environment("FORGE_MESH"),true)
	if OS.get_environment("FORGE_SCENE")!="":
		if DisplayServer.get_name()=="headless":check(false,"FORGE_SCENE requires an actual display")
		else:await capture(OS.get_environment("FORGE_SCENE"))
	print("FORGE VISUALS kinds=",models.size()," profiles=",profiles.size()," armed=",rigs," checks=",checks," errors=",failures)
	quit(1 if failures>0 else 0)

func capture(path:String,cpu:bool=false)->void:
	var heroes:=[]
	var mounts:=[]
	var lineup:=[
		["sword","armor","gloves","boots","legs","shoulder","belt","shirt","cloak"],
		["greatsword","armor","boots","legs","gloves","shoulder","shirt","cloak"],
		["staff","shirt","legs","boots","gloves","belt","necklace","cloak"],
	]
	for i in 3:
		var actor:=hero()
		var rows:=[]
		for kind in lineup[i]:
			var v:=sample(models[kind],0,5 if i!=1 else 2)
			if kind not in ["sword","greatsword","staff"]:
				v.rune_color=""
				v.enchant=-1
				var tint:Array=[["moonmetal","dragonleather","ruby","gold","royal"],["ember","rosewood","fireopal","gold","grave"],["mithril","dragonhide","moonsilk","opal","stariron"]][i]
				var parts:={}
				var choices:Dictionary=rules.table(ar,v.item)
				for z in choices:
					for code in tint:
						if choices[z].has(code):
							parts[z]=code
							break
				v.parts=rules.components(ar,v.item,parts)
			elif kind=="greatsword":
				v.parts=rules.components(ar,v.item,{"grip":"pig","blade":"ember","pommel":"ruby","guard":"gold","scabbard":"rosewood"})
				v.rune_color="ff8626"
				v.enchant=0
			rows.append(v)
		actor.outfit(wardrobe(rows,[0,3,1][i]))
		actor.pose(.05,false,0.)
		actor.rotation.y=[-.35,PI-.46,-.28][i]
		var mount:=Mount.new()
		mount.bind(actor,{"wetness":.3 if i==0 else .0,"snow":.7 if i==2 else .0})
		mount.set_draw(0. if i==1 else 1.)
		heroes.append(actor)
		mounts.append(mount)
	await process_frame
	if cpu:
		var projection=load(get_script().resource_path.get_base_dir().path_join("visual_projection.gd")).new(1920,970)
		for i in 3:
			projection.portrait(heroes[i],[435.,1040.,1630.][i],890.,371.)
		check(projection.png(path)==OK,"Save mesh projection")
	else:
		var stage:=Node3D.new()
		root.add_child(stage)
		for i in 3:heroes[i].position.x=(1.-i)*1.48
		var camera:=Camera3D.new()
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		camera.size=2.69
		stage.add_child(camera)
		camera.position=Vector3(0.,1.43,-8.)
		camera.look_at(Vector3(0.,1.12,0.))
		camera.current=true
		var world:=WorldEnvironment.new()
		var env:=Environment.new()
		env.background_mode=Environment.BG_COLOR
		env.background_color=Color("111e31")
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("b1c8ec")
		env.ambient_light_energy=.66
		world.environment=env
		stage.add_child(world)
		for dir in [Vector3(3.,4.,-4.),Vector3(-3.,2.,3.)]:
			var light:=DirectionalLight3D.new()
			stage.add_child(light)
			light.position=dir
			light.look_at(Vector3.ZERO)
			light.light_energy=1.22 if dir.z<0. else .87
			light.light_color=Color("ffefda") if dir.z<0. else Color("98eeff")
		await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(path)==OK,"Save viewport")
		stage.free()
	for mount in mounts:mount.unbind()
	for actor in heroes:actor.free()
