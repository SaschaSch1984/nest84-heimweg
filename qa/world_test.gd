extends SceneTree
# Explicitly isolated; includes live input handling, routes, combat, guild,
# end choices and save reload. The real user's profile is never used.
var g
var w
var h
var checks=0
var failures=0
func ck(condition,label):
	checks+=1
	if not condition:
		failures+=1
		printerr("FAIL "+str(label))
func _initialize():call_deferred("run")
func type_word(k,t):
	h.action("worldbook:name:"+k)
	var key=InputEventKey.new()
	key.pressed=true
	for i in t.length():
		key.unicode=t.unicode_at(i)
		h._input(key)
	key.keycode=KEY_ENTER
	h._input(key)
func arrive():
	for i in 1800:
		if g.route.is_empty():break
		g._process(.05)
	g._process(.016)
	var to=w.arch.target()
	ck(g.near==to,"at "+to+" near "+g.near+" position "+str(g.a))
	g.interact()
	ck(g.menu=="dialog","dialog "+to)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	g.former_life=9
	await g.begin(1)
	g.set_process(false)
	h=g.hud
	w=g.worldbook
	g.optsound=false
	g.show_screen("")
	var a=w.arch
	var c=w.craft
	var d=c.d
	ck(w.d.origin==9 and c.job==9,"former life")
	ck(g.s.rank==0 and not g.s.theo_found and not g.s.house,"start alone")
	h.action("worldbook:breach")
	ck(w.page=="breach","open")
	h.action("worldbook:breach:go")
	for i in 4:
		arrive()
		h.action("dialog:0")
		ck(a.d.step==i+1,"milestone "+str(i))
	arrive()
	h.action("dialog:2")
	ck(a.pending==3 and a.d.pick==0,"confirm")
	h.action("dialog:1")
	ck(a.d.step==4 and not a.d.pick,"decline")
	h.action("dialog:2")
	h.action("dialog:0")
	ck(a.d.pick==3 and a.d.next==g.s.day,"postal route")
	var stock=d.notes
	h.action("dialog:0")
	ck(a.d.visits==1 and d.notes==stock+1 and a.d.next==g.s.day+7,"first delivery")
	a.act("sell")
	ck(a.d.visits==1,"cannot double collect")
	g.show_screen("")
	w.open()
	w.act("wait:7")
	ck(g.s.day==1 and w.ask==7,"jump confirmation")
	w.act("wait:7")
	ck(g.s.day==8 and a.disc.visible,"letter delivered")
	a.act("sell")
	ck(a.d.visits==2,"weekly")
	w.open("guild")
	type_word("guild","Waldkäuze")
	ck(d.name=="Waldkäuze","guild name")
	c.act("found")
	c.act("hire")
	ck(d.roster.is_empty(),"trust needed")
	w.people.folk[0].trust=6
	c.act("hire")
	ck(w.guild_member(0) and d.vault==6,"recruited")
	g.s.rose=1
	d.renown=12
	c.act("ally")
	ck(d.ally,"alliance")
	c.act("task:2")
	w.people.folk[0].plan=0
	w.people.folk[0].health=80
	w.people.folk[0].energy=80
	stock=d.notes
	c.dawn()
	ck(d.notes==stock+2 and d.vault==5,"paid guild service")
	g.s.rose=-1
	c.dawn()
	ck(not d.ally,"alliance revoked")
	g.s.rose=0
	w.open("research")
	for i in 6:
		d.notes=4
		c.act("slot:"+str(i))
		c.act("copy")
		c.d.sig=i
		c.act("write")
		ck(d.active==i and d.notes==1,"research "+str(i))
		type_word("spell","Rabenruf "+str(i))
		ck(g.battle.skill_name()=="Rabenruf "+str(i),"name "+str(i))
		g.s.mp=g.maxmp()
		g.s.hp=50
		g.battle.cd=0.
		g.battle.cast()
		ck(d.pages[i].uses==1,"actual Q "+str(i))
		if i==0:ck(g.s.hp>50,"healed")
		if i==4:ck(g.s.hp==46,"sacrifice")
		if i==5:ck(g.battle.shield>0,"shield")
		c.act("teach")
		ck(d.pages[i].taught,"lessons")
	c.act("off")
	ck(c.current().is_empty(),"turn off")
	c.act("draft:2:2")
	d.draft[2]=2
	d.notes=9
	c.act("write")
	ck(d.notes==9,"no early pet")
	g.legion.book.ranks[0]=4
	type_word("bones","Flieder")
	c.act("duty:1")
	for i in 4:c.dawn()
	c.act("link")
	ck(d.bones=="Flieder" and d.days==4 and d.learned==5 and c.strength()>1,"work and lessons")
	for i in 10:
		c.act("life:"+str(i))
		c.act("pick")
		c.act("work")
		c.act("work")
		ck(d.life_day==g.s.day and d.life_points[i]==1,"once per day "+str(i))
		g.clockwork.advance(24.)
	ck(d.charge==1,"power reserve")
	w.open("view")
	for i in 4:
		w.act("view:"+str(i))
		ck(g.s.shadow==(i>0) and g.s.outdoor_detail==(i>=2),"profile "+str(i))
	w.act("season:1")
	w.act("weather:1")
	ck(w.winter() and "Schneefall" in g.clockwork.time_label(),"snow")
	w.act("eye")
	ck(not g.hero.visible and g.cam.position.distance_to(g.v3(g.a,1.58))<.01,"first person")
	w.act("eye")
	ck(not w.d.eye,"third person")
	ck(g.s.rank==0 and not g.s.theo_found,"no rank no dog")
	var prior=w.d.duplicate(true)
	g.save_game()
	await g.begin(-1)
	ck(w.d==prior,"full reload")
	ck(w.arch.d.pick==3 and w.arch.d.visits==2,"choice remembered")
	ck(w.craft.d.name=="Waldkäuze" and w.craft.d.pages[0].uses==1,"research remembered")
	for i in [1,2]:
		a.d.step=4
		a.d.pick=0
		a.act("select:"+str(i))
		a.act("promise")
		ck(a.d.pick==i,"other endings "+str(i))
		a.act("give")
	a.d.step=1
	a.act("go")
	arrive()
	h.action("dialog:0")
	ck(a.d.step==3 and d.charge==1 and c.d.charge==0,"alternate electrician path")
	print("World checks ",checks," failures ",failures)
	quit(1 if failures>0 else 0)
