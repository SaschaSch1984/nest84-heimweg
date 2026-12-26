extends SceneTree
## Run from the game directory with godot --headless -s ../qa/arsenal_models_test.gd
## Add -- --full to build every weapon in addition to the 80 wear checks.
const Actor=preload("res://actors.gd")
const Identity=preload("res://identity.gd")
var vertices:=0
var checks:=0
var failures:=0
var weapons:={}
var clothing:={}

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		push_error(what)
		failures+=1

func outfit_for(d:Dictionary,wear:int,profile:int)->Dictionary:
	var w:int=1+(int(d.school)+profile)%3
	var data=Identity.starter([profile%6,profile%5,profile%7,profile%3],Identity.preset(profile%6))
	data.arsenal={}
	var kit:Dictionary=clothing[d.school]
	for slot in kit:
		if slot=="offhand" and profile%2==0:continue
		if slot=="head" and profile%7==0:continue
		var candidate:Dictionary=kit[slot].get(w,kit[slot].get(0,{}))
		if candidate.is_empty():continue
		data[slot]=candidate.look
		data.arsenal[slot]=candidate.duplicate()
	data.weapon=d.look
	data.arsenal.weapon=d.duplicate()
	for slot in data.arsenal:
		data.arsenal[slot].wear=wear
		data.arsenal[slot].rune_color="ffaa72" if wear<3 and profile%2 else ""
	if profile%3==1:
		data.dyes.weapon=Color("4e6378")
		data.dyes.armor=Color("784e4e")
	if profile%3==2 and wear<3:data.glow.weapon=Color("62daff")
	return data

func check_rig(actor,d:Dictionary):
	var kind:String=d.kind
	var shooting:=kind in ["bow","longbow","crossbow","repeater"]
	check(actor.rig.has("lance")== (kind in ["spear","halberd","scythe","staff"]),d.key+" pole pose")
	check(actor.rig.has("ranged")==shooting,d.key+" ranged pose")
	check(actor.rig.has("bowstring")== (kind in ["bow","longbow"]),d.key+" string")
	check(actor.rig.has("folio")== (kind=="tome"),d.key+" book")
	check(actor.rig.has("wand")== (kind=="wand"),d.key+" wand")
	for mounted in [true,false]:
		actor.saddle(mounted)
		for attack in [1.,.72,.59,.22,0.]:
			actor.pose(.05,true,attack)
			if shooting:
				check(actor.rig.loaded.visible==(attack>.652 or attack==0.),d.key+" projectile")
			for part in actor.rig.values():
				check(part.global_transform.is_finite(),d.key+" transform")
	for part in actor.rig.values():
		if not part is MeshInstance3D:continue
		check(part.mesh!=null and part.mesh.get_surface_count()==1,d.key+" mesh")
		if part.mesh==null or part.mesh.get_surface_count()==0:continue
		var aa=part.mesh.surface_get_arrays(0)
		var count:int=aa[Mesh.ARRAY_VERTEX].size()
		check(count>0 and count%3==0,d.key+" triangles")
		check(count==aa[Mesh.ARRAY_NORMAL].size() and count==aa[Mesh.ARRAY_COLOR].size(),d.key+" attributes")
		vertices+=count
		for p in aa[Mesh.ARRAY_VERTEX]:
			if not p.is_finite():
				check(false,d.key+" vertex")
				break
		for n in aa[Mesh.ARRAY_NORMAL]:
			if not n.is_finite() or n.length()<.9:
				check(false,d.key+" normal")
				break

func run():
	var rows=JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/catalog.json"))
	for d in rows:
		for field in ["school","rank","weight","style","sockets","value","width","job","look"]:
			d[field]=int(d[field])
		if d.slot=="weapon":
			if d.kind not in weapons:weapons[d.kind]=[]
			weapons[d.kind].append(d)
		elif d.slot!="ring":
			if d.school not in clothing:clothing[d.school]={}
			if d.slot not in clothing[d.school]:clothing[d.school][d.slot]={}
			clothing[d.school][d.slot][d.weight]=d
	check(weapons.size()==20,"expected 20 weapon families")
	var actor=Actor.new()
	root.add_child(actor)
	actor.setup("hero")
	var kits:=0
	var full:bool=OS.get_cmdline_user_args().has("--full")
	for kind in weapons:
		var list:Array=weapons[kind]
		check(list.filter(func(row):return not row.has("legacy")).size()==50,kind+" expected 50 variants")
		for i in (list.size()+4 if full else 4):
			var wear:=i if i<4 else 0
			var d:Dictionary=list[(kits*11+i*7)%50 if i<4 else i-4]
			var data=outfit_for(d,wear,kits)
			actor.outfit(data)
			check_rig(actor,d)
			var body=actor.body
			actor.outfit(data)
			check(body==actor.body,d.key+" rebuild on unchanged state")
			kits+=1
			await process_frame
	# The original spear and ordinary clothes must still work after an arsenal weapon.
	var ordinary=Identity.starter([1,1,1,0],Identity.preset(0))
	ordinary.weapon=2
	actor.outfit(ordinary)
	check(actor.rig.has("lance") and not actor.outfit_data.has("arsenal"),"legacy spear")
	ordinary.greeting=true
	actor.outfit(ordinary)
	actor.pose(.04,false,.6)
	check(not actor.rig.has("lance"),"greeting without weapons")
	print("Arsenal 3D · %d kits · %d vertices · %d checks · %d failures"%[kits,vertices,checks,failures])
	quit(1 if failures>0 else 0)
