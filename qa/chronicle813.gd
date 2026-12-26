extends SceneTree
# Day / study integration. Independent proof against real spawns plus deterministic combat fixtures.
var g
var count=0
var failed=0
func _initialize():call_deferred("run")
func ck(ok,label):
	count+=1
	if not ok:
		printerr("FAIL ",label)
		failed+=1
	return ok
func shot(name):
	if OS.get_environment("SHOTS")=="" or DisplayServer.get_name()=="headless":return
	g.msgtime=0.
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS").path_join(name+".png"))==OK,name)
func key(shift=false):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_F
	e.shift_pressed=shift
	g.hud._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	seed(10471)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(2)
	g.optsound=false
	g.show_screen("")
	var p=g.press813
	var a=g.arts813
	var b=g.battle
	ck(p.d.unread==4 and p.d.news.size()==4 and p.d.news.all(func(m):return m.section!="Gildenpost"),"four public reports, mail sealed")
	g._process(.02)
	await shot("Aurecanto813")
	key()
	ck(g.menu=="press813" and p.tab==0 and p.d.unread==0,"F opens the newspaper")
	await shot("Bote813")
	g.hud.action("press813:item:1")
	ck(p.item==1 and p.d.news[1].section=="Gilde","page selection")
	for i in [3,2,1,4,0]:
		g.hud.action("press813:tab:%d"%i)
		ck(p.tab==i,"tab "+str(i))
	key()
	ck(g.menu=="","F resumes")
	key(true)
	ck(a.d.total==0 and a.analysis()==0,"no study in the city")
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.rivals813.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var examples=[]
	for u in g.fauna.live.values():
		if u.id=="hw001":examples.append(u)
	if not ck(examples.size()>=2,"real slimes"):quit(1);return
	var u=examples[0]
	g.a=u.p+Vector2.RIGHT*.48
	var xp=g.s.xp
	var coins=g.s.coins
	var kills=g.s.kill
	var life=u.hp
	for k in a.BLOCK:
		u[k]=true
		ck(not a.eligible(u),"reject "+k)
		u.erase(k)
	var id=u.fauna_id
	ck(a.eligible(u),"real individual")
	key(true)
	ck(a.d.total==1 and a.analysis()==1 and a.mark(u) in a.d.studied and a.current(a.affinity(u))>0,"Shift-F studies nearest enemy and uses free slot")
	ck(u.hp==life and g.s.xp==xp and g.s.coins==coins and g.s.kill==kills,"no damage or rewards")
	ck(not a.observe(),"scan cooldown")
	var original_key=a.affinity(u)
	var prev=a.d.duplicate(true)
	g.to_title()
	await process_frame
	await g.begin(-1)
	b=g.battle
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.wild86.scout()
	ck(g.fauna.live.has(id) and prev==a.d and not a.observe(),"reload preserves cooldown, notes, identity")
	if not g.fauna.live.has(id):quit(1);return
	u=g.fauna.live[id]
	g.a=u.p+Vector2.RIGHT*.48
	g.playtime+=10.
	for other in g.fauna.live.values():
		if other.fauna_id!=id:other.test_feeding=true
	ck(not a.observe() and a.d.total==1,"same day replay and test feed excluded")
	for other in g.fauna.live.values():other.erase("test_feeding")
	for other in g.fauna.live.values():
		if other.hp>0 and other.fauna_id!=id:
			g.a=other.p
			g.playtime+=5.
			a.observe()
	ck(a.d.total>=2 and original_key in a.d.worn,"more than one creature")
	p.open(4)
	g.hud.action("arts813:pick:"+str(a.KEYS.find(original_key)))
	await shot("Studien813")
	key()
	var old=g.s.day
	g.realms._letter(old,1,"war","Späte Nachricht","Zustellprobe")
	p.open()
	ck(not p.d.news.any(func(m):return m.title=="Späte Nachricht"),"unpublished pending letter")
	key()
	g.clockwork.advance(24.)
	ck(g.s.day==old+1 and g.guild813.d.last==g.s.day and g.frontier813.d.last==g.s.day,"advance shared calendar")
	ck(g.realms.d.archive.any(func(m):return m.title=="Späte Nachricht") and not p.d.news.any(func(m):return m.title=="Späte Nachricht"),"delivered to guild only")
	ck(a.d.studied.is_empty() and a.d.day==g.s.day,"reset notes on dawn")
	var before=p.d.duplicate(true)
	p.dawn(g.s.day)
	p._letters()
	ck(p.d==before,"no duplicate deliveries")
	g.a=u.p
	g.playtime+=5.
	ck(a.observe() and a.d.day==g.s.day and a.d.studied.size()==1,"daily reset")
	var second=null
	for other in g.fauna.live.values():
		if other.fauna_id!=id:
			second=other
			break
	if not ck(second!=null,"pack fixture"):quit(1);return
	second.p=u.p+Vector2.RIGHT
	# Combat fixtures grant knowledge only in this isolated player profile.
	a.d.total=37
	ck(a.analysis()==10 and a.reach()==19,"cap")
	for k in a.KEYS:
		for i in a.GOALS.size():
			a.d.notes[k]=a.GOALS[i]
			ck(a.stage(k)==i+1 and not a.description(k).is_empty(),"mastery "+k)
	p.open(4)
	g.hud.action("arts813:pick:0")
	g.hud.action("arts813:slot:0")
	if a.d.worn[0]!="mend":g.hud.action("arts813:slot:0")
	g.hud.action("arts813:slot:1")
	ck(a.d.worn[1]=="mend" and a.d.worn[0]!="mend","cannot duplicate one power")
	key()
	a.d.worn=["mend","shell"]
	g.s.hp=10
	a.tick(.1)
	ck(g.s.hp>=22 and is_equal_approx(a.reduce(100.),85.),"steel synergy")
	var healed=g.s.hp
	a.tick(.1)
	ck(g.s.hp==healed,"healing cooldown")
	a.d.worn=["blood","pack"]
	g.s.hp=15
	a.strike(u,100,-1)
	ck(g.s.hp>=41 and is_equal_approx(a.reduce(100.),80.),"hunting synergy")
	a.d.worn=["fire","shade"]
	g.s.hp=10
	ck(a.reduce(30.)==0. and b.hidden>=2. and a.reduce(30.)==30.,"shadow dodge cannot be repeated")
	b._damage(u,1,g.GOLD)
	ck(u.fire==6 and u.blinded>=3.,"smoke synergy on live strike")
	a.d.worn=["soul","storm"]
	g.s.mp=1
	b._damage(u,1,g.GOLD,1,true)
	ck(g.s.mp==1,"no recursive burn proc")
	b._damage(u,1,g.GOLD)
	ck(u.fragile>=3. and g.s.mp==12,"soul synergy on live strike")
	g.clockwork.advance(24.*30)
	ck(g.s.day==old+31 and p.d.day==g.s.day and g.guild813.d.last==g.s.day and g.frontier813.d.last==g.s.day and g.realms.d.last==g.s.day,"month simulation")
	ck(p.d.news.any(func(m):return m.section=="Wildnis") and p.d.news.any(func(m):return m.section=="Gilde"),"real local dispatches")
	p.open()
	await shot("Monat813")
	key()
	for i in 121:p.report(g.s.day,"Studien","Probe "+str(i),"Text")
	ck(p.d.news.size()==96 and p.d.unread<=96,"press bounded")
	ck(g.save_game() and var_to_bytes(g.s).size()+4<g.SAVE_LIMIT,"size")
	var data=g.read_slot()
	ck(data.arts813.worn==a.d.worn and data.arts813.until==a.d.until and data.press813.news==p.d.news,"real slot roundtrip")
	g.s.arts813={"v":2,"flag":4}
	g.s.press813={"v":2,"flag":5}
	a.init_save()
	p.init_save()
	ck(not a.enabled and g.s.arts813.flag==4 and g.s.press813.flag==5,"preserve future schema")
	print("CHRONICLE813 checks=",count," failures=",failed)
	quit(int(failed>0))
