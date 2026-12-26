extends SceneTree
# Automated creation + mirror + inventory, persistence and 0.3.1 migration.
var g
var h
var m
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(status,msg):
	checks+=1
	if not status:
		print("FAIL ",msg)
		failures+=1
func press(key,unicode=0):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=key
	e.unicode=unicode
	h._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	h=g.hud
	m=h.mirror
	ck(g.slots_empty(),"fresh")
	h.action("choose")
	h.action("slot:1")
	ck(g.menu=="create" and m.tab==4 and g.designing.folk==0,"start with origin")
	for folk in 8:
		h.action("m:set:folk:"+str(folk))
		for sex in 2:
			h.action("m:set:sex:"+str(sex))
			ck(m.actor.outfit_data.portrait.sex==sex and m.actor.outfit_data.portrait.folk==folk,"origin "+str([sex,folk]))
			ck(m.actor.rig.has("plume")==bool(folk in [4,5]),"tail "+str([sex,folk]))
			await process_frame
	h.action("m:tab:0")
	ck(g.menu=="create" and m.gallery.size()==6,"six templates")
	for j in 6:
		h.action("m:preset:"+str(j))
		ck(m.source==j and m.actor.outfit_data.portrait==g.designing,"template "+str(j))
		await process_frame
	h.action("m:preset:1")
	for k in g.Identity.SHADES:
		var nx=g.Identity.SHADES[k].size()
		h.action("m:set:"+k+":"+str(nx-1))
		ck(m.get_field(k)==nx-1,"set "+k)
		h.action("m:cycle:"+k+":1")
		ck(m.get_field(k)==0,"wrap "+k)
		h.action("m:undo")
		ck(m.get_field(k)==nx-1,"undo "+k)
		h.action("m:redo")
		ck(m.get_field(k)==0,"redo "+k)
		await process_frame
	h.action("m:reset")
	ck(m.source==0,"reset")
	h.action("m:random")
	ck(m.state()!=m.original,"randomized")
	h.action("m:undo")
	ck(m.source==0,"undo random")
	h.action("m:tab:3")
	ck(m.view==1,"full length")
	h.action("m:view:2")
	h.action("m:light")
	ck(m.light==1 and m.view==2,"light and angle")
	var prev=m.turn
	press(KEY_LEFT)
	ck(prev!=m.turn,"keyboard turn")
	press(KEY_UP)
	ck(m.zoom<1.,"keyboard zoom")
	h.action("m:preset:3")
	h.action("m:set:cape:7")
	h.action("m:set:hair:6")
	h.action("m:set:skin:5")
	h.action("m:set:style:2")
	h.action("m:set:height:4")
	h.action("m:set:shoulder:4")
	h.action("m:set:linen:7")
	h.action("m:set:aspect:2")
	for ch in "Färber":press(0,ch.unicode_at(0))
	ck(g.new_name=="Färber","name entry")
	var base=g.creating.duplicate()
	var p=g.designing.duplicate()
	var dims=m.actor.body.scale
	var capture=m.actor.rig.head.mesh.get_aabb()
	h.action("startclass")
	ck(g.menu=="choose","choose")
	h.back()
	ck(g.menu=="create" and g.creating==base and g.designing==p,"keep draft")
	h.action("startclass")
	h.action("begin:2")
	for j in 10:
		if g.started:break
		await process_frame
	ck(g.started and g.s.portrait==p and g.s.skin==base,"save look")
	ck(g.hero.outfit_data.portrait==p and g.hero.costume.slice(0,4)==base and g.hero.body.scale.is_equal_approx(dims),"match editor")
	ck(g.hero.rig.head.mesh.get_aabb().is_equal_approx(capture),"same head shape in game")
	ck(g.s.compact and g.polish.active and not g.s.house and g.s.rose==0 and not g.theo.visible,"new defaults")
	ck(g.hero.outfit_data.dyes.shirt==g.Identity.LINEN[7],"tunic")
	h.action("dialog:0")
	press(KEY_F3)
	ck(not g.s.compact,"classic HUD")
	press(KEY_F8)
	ck(not g.polish.active,"classic rendering")
	h.action("pack")
	g.closet.show_doll()
	ck(h.doll.outfit_data.portrait==p and h.doll.body.scale.is_equal_approx(dims),"inventory")
	g.inv.equip(g.inv.find("head",2))
	ck(g.hero.outfit_data.head==2 and g.hero.outfit_data.portrait==p,"headgear")
	var gear=g.s.worn.duplicate()
	g.show_screen("pause")
	h.action("mirror")
	h.action("m:preset:2")
	h.action("m:outfit")
	ck(m.actor.outfit_data.head==2 and m.equipment,"preview gear")
	h.action("m:set:bristle:7")
	ck(m.actor.outfit_data.portrait.bristle==7,"beard tint")
	h.action("m:outfit")
	ck(not m.equipment and m.actor.outfit_data.head==0 and g.hero.outfit_data.head==2,"preview toggle does not equip")
	h.back()
	ck(g.menu=="pause" and g.s.portrait==p and g.s.skin==base,"cancel without changes")
	h.action("mirror")
	h.action("m:preset:4")
	h.action("startclass")
	ck(g.menu=="pause" and g.s.portrait==g.Identity.preset(4),"apply existing")
	ck(g.hero.outfit_data.head==2 and g.s.worn==gear and g.s.name=="Färber","preserve gear")
	g.to_title()
	await g.begin(-1)
	ck(g.hero.outfit_data.portrait==g.Identity.preset(4) and g.s.skin==g.Identity.PRESETS[4][1] and g.s.worn==gear,"reload")
	ck(not g.s.compact and not g.polish.active,"saved preferences")
	g.inv.remove(g.s.worn.head)
	ck(g.hero.outfit_data.head==0 and g.hero.outfit_data.portrait==g.Identity.preset(4),"remove gear restores face")
	var old=g.s.duplicate(true)
	old.skin=[1,2,3,1]
	old.erase("compact")
	old.erase("portrait")
	old.done=[0]
	old.paw_step=1
	old.theo_found=false
	old.house=false
	g.to_title()
	var path="user://heimweg_031_2.sav"
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_var(old)
	f.close()
	var digest=FileAccess.get_sha256(path)
	g.choose_slot(2)
	await g.begin(-1)
	ck(g.s.portrait.sex==1 and g.s.portrait.folk==0,"0.3.1 defaults")
	ck(g.s.name=="Färber" and g.s.skin==old.skin and g.s.portrait.haircut==4 and not g.s.outdoor_detail,"legacy appearance")
	ck(not g.s.theo_found and not g.s.house and g.s.paw_step==1 and g.s.done==[0],"0.3.1 progress")
	ck(FileAccess.get_sha256(path)==digest and FileAccess.file_exists("user://heimweg_e2_0816_2.sav"),"0.3.1 intact")
	var older=g.s.duplicate(true)
	older.skin=[0,5,0,2]
	older.portrait=g.Identity.preset(5)
	older.portrait.erase("folk")
	older.portrait.erase("aspect")
	older.portrait.erase("sex")
	g.to_title()
	path="user://heimweg_04_3.sav"
	f=FileAccess.open(path,FileAccess.WRITE)
	f.store_var(older)
	f.close()
	digest=FileAccess.get_sha256(path)
	g.choose_slot(3)
	await g.begin(-1)
	ck(g.s.portrait.sex==0 and g.s.portrait.folk==0 and g.s.skin==older.skin,"0.4 defaults")
	for key in older.portrait:ck(g.s.portrait[key]==older.portrait[key],"0.4 keeps "+key)
	ck(FileAccess.get_sha256(path)==digest and FileAccess.file_exists("user://heimweg_e2_0816_3.sav"),"0.4 intact")
	g.queue_free()
	await process_frame
	print("Mirror checks ",checks," failures ",failures)
	quit(1 if failures>0 else 0)
