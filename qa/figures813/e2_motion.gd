extends SceneTree
# Integrated actors, mirror viewport and actual equipment sockets. Synthetic
# positions and clock, no saves or player inventory. Distances are world units.
const Actor=preload("res://actors.gd")
const Driver=preload("res://figures813/motion.gd")
const Identity=preload("res://identity.gd")
const Cart=preload("res://roadcart811.gd")
const Mirror=preload("res://mirror.gd")
const Gear=preload("res://gear.gd")
const View=preload("res://forge810/appearance.gd")
const Mount=preload("res://forge810/visual_mount.gd")
const Weapon=preload("res://forge810/visual_weapon.gd")
const RIGHT=Vector3(.056,-.551,-.16)
const LEFT=Vector3(-.056,-.551,-.16)
const DT=1./60.
var hero
var room=""
var a=Vector2.ZERO
var menu=""
var near=""
var npcs={}
var s={"outdoor_detail":true,"hour":9.14,"weather":0,"day":1}
var polish={"environment":{"wetness":0.0}}
var tests=0
var failures=0
var max_gap={}
var contacts={}
var completed=0
var lod_parts=0

func _initialize():call_deferred("run")

func ck(ok,label):
	tests+=1
	if not ok:
		failures+=1
		if failures<=12:printerr("FAIL E2 ",label)

func contact(p:Vector3,q:Vector3,label:String):
	var gap:=p.distance_to(q)
	max_gap[label]=maxf(gap,max_gap.get(label,0.))
	contacts[label]=contacts.get(label,0)+1
	ck(gap<.0001,label+" drift "+str(gap))

func make(kind,role,id,heritage=-1):
	var obj=Actor.new()
	root.add_child(obj)
	obj.setup(kind,role)
	if heritage>=0:obj.life_style(heritage)
	obj.figures813=Driver.new()
	obj.figures813.attach(self,obj)
	obj.figures813.tag(id,kind)
	ck(obj.e1_role==role and obj.e1_model!=null,"role "+id)
	return obj

func discard(obj):
	obj.figures813.release()
	obj.free()

func strides():
	var peak=0.
	var low=0.
	var hi=0.
	var p=hero.position
	var cfg=hero.outfit_data.duplicate(true)
	var start=hero.step
	for i in 240:
		var v=Vector2.UP*(1.62 if i<98 else 5.1)*DT if i<210 else Vector2.ZERO
		hero.locomotion(DT,v,0.,Vector2.ZERO)
		hero.pose(DT,i<210,0.)
		ck(hero.position==p and hero.outfit_data==cfg,"pose authority")
		for side in ["r","l"]:
			var sum_x=hero.rig[side+"leg"].rotation.x+hero.rig[side+"shin"].rotation.x+hero.rig[side+"foot"].rotation.x
			var phase=hero.step+(PI if side=="l" else 0.)
			if cos(phase)<=0. or hero.pace==0.:peak=maxf(peak,absf(sum_x))
			else:
				hi=maxf(hi,sum_x)
				low=minf(low,sum_x)
		if i==209:start=hero.step
	ck(low<-.2 and hi>.06 and peak<.0001,"heel, toe, plant")
	ck(hero.pace==0. and hero.step==start,"stop without extra stride")
	completed+=1
	print("BOOT pitch range rad=",[low,hi]," peak stance pitch=",peak)

func look(i):
	var profile=Identity.preset(i%6)
	for key in Identity.EXTRA:
		profile[key]=(i+Identity.EXTRA.find(key))%Identity.SHADES[key].size()
	profile.folk=i/6%8
	profile.aspect=i/2%3
	profile.sex=i%2
	var cfg=Identity.starter([i%8,(i*3)%8,(i*5)%8,i%3],profile)
	for key in Actor.CLOTHING:
		cfg[key]=(i+Actor.CLOTHING.find(key)*3)%(7 if key=="pouch" else 8)
	cfg.weapon=i%6
	cfg.armor=i%5
	return cfg

func mirrors():
	var mirror=Mirror.new()
	mirror.h=root
	var vp=mirror.stage(Vector2i(850,850))
	var other=vp.get_node("Model")
	ck(other.e1_role=="hero","mirror hook")
	var helmets=[]
	var profiles={}
	for i in 48:
		var cfg=look(i)
		var original=cfg.duplicate(true)
		hero.outfit(cfg)
		other.outfit(cfg)
		other.pose(0.,false,0.)
		mirror.camera(vp,.27,i%3,1.)
		ck(vp.get_node("Lens").global_transform.is_finite(),"lens")
		hero.pose(DT,false,0.)
		var key=[cfg.portrait.folk,cfg.portrait.aspect,cfg.portrait.sex]
		profiles[key]=true
		if cfg.head not in helmets:helmets.append(cfg.head)
		ck(original==cfg and hero.outfit_data.portrait==cfg.portrait and other.outfit_data==hero.outfit_data,"identity "+str(key))
		ck(hero.rig.head.mesh==other.rig.head.mesh or hash(hero.rig.head.mesh.surface_get_arrays(0))==hash(other.rig.head.mesh.surface_get_arrays(0)),"mirror geometry")
		ck(hero.body.scale.is_equal_approx(other.body.scale),"mirror stature")
		ck(hero._item("head")==cfg.head and (hero.e1_model.face==null)==(cfg.head in [5,6]),"helmet "+str(cfg.head))
		ck(hero.e1_model!=other.e1_model and (hero.e1_model.face==null or hero.e1_model.face!=other.e1_model.face),"independent faces")
		var fixed=other.rig.head.global_transform
		for riding in [true,false]:
			hero.saddle(riding)
			hero.pose(DT,true,.45)
			if cfg.portrait.folk in [4,5]:ck(hero.rig.plume.visible!=riding,"tail on mount")
			ck(hero.rig.head.global_transform.is_finite() and other.rig.head.global_transform==fixed,"independent poses")
		await process_frame
	ck(profiles.size()==48 and helmets.size()==8,"profile coverage")
	print("MIRROR pairs=",profiles.size()," helmets=",helmets)
	vp.free()
	completed+=1

func weapons():
	var gear=Gear.new()
	var ar=gear.arsenal
	var seen=[]
	var mount=Mount.new()
	for i in range(ar.start,ar.base_end):
		var d=ar.get_item(i)
		if d.slot!="weapon" or d.kind in seen:continue
		var n=seen.size()
		seen.append(d.kind)
		var cfg=look(n)
		cfg.weapon=d.look
		cfg.arsenal={"weapon":View.avatar_row({"item":d,"stage":3,"wear":n%4,"path":1,"enchant":1,"rune_color":"47e8ff"})}
		var original=cfg.duplicate(true)
		hero.outfit(cfg)
		var key=Weapon.socket(d.kind)
		ck(hero.rig.has_all([key,"forge_hook"]) and mount.bind(hero),d.kind+" bind")
		if not hero.rig.has(key):continue
		var held=hero.rig[key]
		var code=hash(hero.rig.rarm.mesh.surface_get_arrays(0))
		for j in 59:
			var lod=j/20
			s.outdoor_detail=j<40
			polish.environment.wetness=1. if j>16 else 0.
			mount.apply_environment({"lod":lod,"wetness":polish.environment.wetness})
			if j==39:hero.saddle(true)
			hero.locomotion(DT,Vector2.UP*.044,0.,Vector2.ZERO)
			hero.pose(DT,true,0. if j<17 else float(j%17)/17.)
			mount.set_draw(minf(j*.1,1.))
			ck(held.global_transform.is_finite() and hero.rig.larm.global_transform.is_finite(),"hand "+d.kind)
			if j==0:contact(held.global_position,hero.rig.forge_hook.global_position,"holster")
			if j>=10:contact(held.global_position,hero.rig.rarm.to_global(RIGHT),"grip")
		hero.saddle(false)
		mount.unbind()
		cfg.greeting=true
		hero.outfit(cfg)
		hero.pose(DT,false,0.)
		ck(key not in hero.rig and "forge_hook" not in hero.rig and hash(hero.rig.rarm.mesh.surface_get_arrays(0))!=code,d.kind+" greeting")
		hero.outfit(original)
		ck(key in hero.rig and hash(hero.rig.rarm.mesh.surface_get_arrays(0))==code,d.kind+" redress")
		await process_frame
	s.outdoor_detail=true
	polish.environment.wetness=0.
	ck(seen.size()==20,"all weapon families")
	completed+=1
	print("GEAR families=",seen)

func bands(obj,watch):
	var m=obj.figures813
	var lance=obj.rig.rarm.get_child(-1) if watch else null
	var shield=obj.rig.larm.get_child(-1) if watch else null
	obj.pose(DT,false,0.)
	var face=obj.e1_model.face
	var near_mesh=obj.rig.head.mesh
	var variants=[]
	for part in obj.rig.values():
		if part is MeshInstance3D and part.mesh and part.mesh.has_meta(&"e2_mid"):
			var mid=part.mesh.get_meta(&"e2_mid")
			var far=part.mesh.get_meta(&"e2_far",mid)
			variants.append([part,part.mesh,mid,far])
			lod_parts+=1
	for reduced in [false,true]:
		s.outdoor_detail=not reduced
		var sequence=[]
		for j in 145:
			obj.position.z-=.016
			a=Vector2(obj.position.x+absf(j-72.)*.5,obj.position.z)
			var last=m.phase()
			obj.pose(DT,true,0.)
			ck(absf(m.phase()-last-TAU*.016/m._stride)<.00001,"phase continuity")
			if sequence.is_empty() or sequence.back()!=m.lod:sequence.append(m.lod)
			var fine=m.lod==0 and not reduced
			ck(obj.rig.head.global_transform.is_finite(),"head transform")
			for v in variants:ck(v[0].mesh==v[m.lod+1],"LOD geometry")
			if face:ck(obj.rig.head.material_override==face and face.get_shader_parameter("fine")==fine,"face LOD "+obj.kind)
			if watch:
				contact(lance.to_global(RIGHT),obj.rig.rarm.to_global(RIGHT),"lance")
				contact(shield.to_global(LEFT),obj.rig.larm.to_global(LEFT),"shield node")
		ck(sequence==[2,1,0,1,2],"LOD "+str(sequence))
		var phase=m.phase()
		var reset=m.resets
		obj.position=Vector3.ZERO
		a=Vector2.ZERO
		obj.pose(DT,false,0.)
		ck(m.resets==reset+1 and m.phase()==phase,"relocation without phantom stride")
	s.outdoor_detail=true
	obj.pose(DT,false,0.)
	ck(obj.rig.head.mesh==near_mesh and obj.e1_model.face==face,"return to close-up")
	completed+=1

func parcel():
	var obj=make("man","person","travelling811",2)
	var style=obj.figures813._style
	for i in 340:
		obj.pose(DT,false,0.)
		if style._carry<.84:continue
		var box=style._parcel
		ck(box.visible,"visible load")
		contact(box.to_global(Vector3.RIGHT*.254),obj.rig.rarm.to_global(RIGHT),"parcel")
		contact(box.to_global(Vector3.LEFT*.254),obj.rig.larm.to_global(LEFT),"parcel")
	ck(contacts.get("parcel",0)>600,"unload")
	completed+=1
	discard(obj)

func twins():
	var first=make("man","person","citizen1",6)
	var second=make("man","person","citizen2",6)
	a=Vector2.ZERO
	first.pose(DT,false,0.)
	second.pose(DT,false,0.)
	var mesh=first.rig.head.mesh
	var left=first.e1_model.face
	var right=second.e1_model.face
	ck(mesh==second.rig.head.mesh and left!=right,"shared mesh and independent expressions")
	var neutral=right.get_shader_parameter("expression")
	var fixed=second.rig.head.global_transform
	for i in 80:
		first.position.z-=.022
		a.x=36. if i<40 else 0.
		first.pose(DT,true,0.)
		ck(second.rig.head.global_transform==fixed and second.rig.head.mesh==mesh,"stationary twin")
		ck(right.get_shader_parameter("fine") and right.get_shader_parameter("expression")==neutral,"independent LOD")
	ck(first.rig.head.mesh==mesh,"shared geometry restored")
	discard(first)
	second.pose(DT,false,0.)
	ck(second.rig.head.mesh==mesh and second.rig.head.material_override==right,"surviving twin")
	discard(second)
	completed+=1

func roster():
	var unique={}
	var people=Actor.VILLAGERS+Actor.LINA+Actor.HOUSE+Actor.GHOULS+["mira","jorin","smith","innkeeper","ally0","ally1","ally2"]
	for kind in people:
		if kind in ["armor","crossbow"]:continue
		var obj=make(kind,"person",kind)
		var total=Actor.LIFE_PALETTE.size() if kind in Actor.VILLAGERS else 1
		for i in total:
			if i>0:obj.life_style(i)
			ck(obj.kind==kind and obj.e1_role=="person" and obj.e1_model!=null,"refresh "+kind)
			ck(not unique.has(obj.mesh_key),"distinct mesh key "+kind)
			unique[obj.mesh_key]=true
			var head=obj.rig.head.mesh
			var chest=obj.rig.trunk.mesh
			for distance in [0.,24.,34.,24.,0.]:
				obj.position.z-=.015
				a=Vector2(distance,obj.position.z)
				obj.pose(DT,true,0.)
				for limb in ["rarm","larm","head","trunk"]:
					ck(obj.rig[limb].global_transform.is_finite(),kind+" "+limb)
			ck(obj.rig.head.mesh==head and obj.rig.trunk.mesh==chest,"mesh restore "+kind)
		discard(obj)
		await process_frame
	for kind in ["elian","alva"]:
		var infant=Actor.new()
		root.add_child(infant)
		infant.setup(kind,"person")
		var first=infant.rig.blanket.scale
		for i in 12:infant.pose(DT,false,0.)
		ck(infant.e1_role=="infant" and infant.rig.blanket.scale!=first,"swaddle "+kind)
		infant.free()
	for kind in ["hero","man","woman","father","armor","crossbow","theo","hatchling"]:
		var original=Actor.new()
		root.add_child(original)
		original.setup(kind)
		ck(original.e1_role=="" and original.e1_model==null,"legacy setup "+kind)
		original.free()
	a=Vector2.ZERO
	print("ROSTER adult/child profiles=",unique.size()," infants=2 legacy=8")
	completed+=1

func run():
	seed(1681603)
	hero=make("hero","hero","hero")
	hero.outfit(Identity.starter([0,0,0,0],Identity.preset(0)))
	strides()
	var cart=Cart.new()
	root.add_child(cart)
	var cast=[["woman","elske","tailor814",0],["man","falk","bridge811",5],["father","borik","patrol811",8],["boy","person","boy",0],["grandma","person","grandma",15],["smith","person","smith",-1]]
	for row in cast:
		var obj=make(row[0],row[1],row[2],row[3])
		var watch=row[1] in ["falk","borik"]
		if watch:cart.kit(obj,true)
		bands(obj,watch)
		discard(obj)
	cart.free()
	print("NPCs=",cast.size()," normal + reduced LOD, relocation, phase")
	parcel()
	twins()
	await mirrors()
	await weapons()
	await roster()
	discard(hero)
	await process_frame
	ck(completed==cast.size()+6,"all tests reached end")
	ck(contacts.get("grip",0)==980 and contacts.get("lance",0)==580,"sample coverage")
	print("LOD mesh groups=",lod_parts)
	print("CONTACT samples=",contacts," max_gap=",max_gap)
	print("E2 MOTION checks=",tests," failures=",failures)
	quit(1 if failures>0 else 0)
