extends SceneTree
# Automated training on the three academy targets. Never touch real saves.
var g
var a
var b
var failures=0
var checks=0
var all=0
var passive_count=0
var names={}
var shape={}
var combinations={}
var before=0
func _initialize():call_deferred("run")
func ck(value,n):
	checks+=1
	if not value:
		failures+=1
		if failures<=18:printerr("FAIL ",n)
func reset_case():
	g.s.mp=g.maxmp()*.5
	g.s.hp=g.maxhp()*.46
	g.face=Vector2.UP
	var primary=g.units[1]
	g.a=primary.home+Vector2.DOWN*2.
	for u in g.units:
		u.hp=u.maxhp
		u.p=u.home
		u.rooted=0.
		u.ice=0.
		u.fragile=0.
		u.slow=0.
		u.fire=0
		u.venom=0
		u.toxic=0
	before=g.academy.total
func resolve():
	for k in 47:
		a.tick(.32)
		if a.jobs.is_empty() and a.fx.live.is_empty():break

func pass_probe(row):
	var foe=g.units[1]
	var id=row.id
	g.codex.flags=0
	a.passives([id])
	a.scan=0.
	b.calm=0.
	var normal=foe.id
	match row.trigger:
		"A":g.codex.event(8)
		"D":g.codex.event(5)
		"K":g.codex.event(4)
		"V":g.codex.event(3)
		"U":foe.wind=.5
		"W":foe.hp=1
		"B":foe.id="dragon"
		"F":g.a=foe.home+Vector2.DOWN*7.
	a.tick(.1)
	ck(id in a.passive_used,"passive trigger "+row.name)
	a.tick(.11)
	ck(a.passive_used.is_empty(),"no double fire "+row.name)
	g.codex.flags=0
	a.passives([])
	foe.wind=0.
	foe.id=normal
	passive_count+=1

func linked_probe(id):
	# The two utility spells are handled by the pack system. Test them via
	# their real bindings in the codex, including the missing-target path.
	var book=g.codex
	var summons=g.pacts
	summons.clear()
	book.cooldowns.clear()
	ck(not book.cast(id) and book.ready(id),"no target is free")
	g.a=g.units[1].home+Vector2.DOWN*6.
	ck(book.cast(105) and summons.pack.size()==2,"training wolves")
	ck(book.cast(1080) and summons._tied>0.,"lightning leash")
	for t in 17:summons.tick(.05)
	if id==1066:
		ck(book.cast(1066) and not summons.pack[0].retreat.is_empty(),"return spell")
		for t in 16:summons.tick(.05)
		ck(summons.pack[0].retreat.is_empty(),"return along path")
	summons.clear()
func validate(c,j,k):
	var row=a.rows(c,j)[k]
	all+=1
	ck(row.id==105*c+15*j+k,"id")
	ck(row.name.length()<=23 and row.desc.length()<=144 and row.tag.length()<=16,"layout "+row.name)
	ck(not names.has(row.name.to_lower()),"unique "+row.name)
	names[row.name.to_lower()]=true
	shape[row.form]=true
	var sig=[c,row.form,row.boon,row.element,row.trigger,row.potency,row.cd,row.mp]
	ck(not combinations.has(sig),"identical behavior "+row.name)
	combinations[sig]=true
	reset_case()
	if row.id in [1066,1080]:linked_probe(row.id)
	elif k>=6 and k<=9:pass_probe(row)
	else:ck(a.cast(c,j,k,1,g.codex.mods(row.id)),"cast "+row.name)
	resolve()
	ck(g.academy.total>before,"impact "+row.name)
	ck(a.jobs.is_empty() and a.fx.live.is_empty(),"expiry "+row.name)
func evolutions():
	var seen={}
	for i in range(-1,5):
		reset_case()
		var mods=g.codex.mods(1050)
		mods.fireball=i
		ck(a.cast(10,0,0,30,mods),"fire variant")
		var special=[a.jobs.size(),a.jobs[0].kind if a.jobs.size() else "through"]
		ck(not seen.has(special),"distinct split "+str(i))
		seen[special]=true
		resolve()
		ck(g.academy.total>before,"fire impact")
	reset_case()
	a.cast(10,0,0,1,g.codex.mods(1050))
	resolve()
	var normal=g.academy.total-before
	reset_case()
	a.cast(10,0,0,100,{"power":2.,"duration":2.,"extra":1,"heal":2.4,"range":1.55})
	resolve()
	ck(g.academy.total-before>normal*2,"level scaling")
	ck(g.s.hp>g.maxhp()*.46,"healing evolution")
	reset_case()
	a.cast(10,1,0,1,g.codex.mods(1065))
	ck(g.units[1].ice>=3.,"time stopped")
	g.transition("")
	ck(a.jobs.is_empty() and a.fx.live.is_empty(),"clear")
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
	await g.begin(10)
	g.set_process(false)
	g.optsound=false
	g.saving=true
	g.transition("aula")
	b=g.battle
	a=g.arts
	for c in 16:
		if c in [1,5]:continue
		for j in 7:
			ck(a.rows(c,j).size()==15,"tree size")
			for k in 15:validate(c,j,k)
			await process_frame
		print("QA ",c," skills=",all," errors=",failures)
	evolutions()
	ck(all==1470 and passive_count==392,"count")
	print("Art checks ",checks," failures ",failures," skills ",all," patterns ",shape.size()," passives ",passive_count)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
