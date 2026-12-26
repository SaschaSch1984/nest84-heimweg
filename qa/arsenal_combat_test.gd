extends SceneTree
# Isolated simulated playtest, using the original game loop's active combat.
# XDG_DATA_HOME="$(mktemp -d /tmp/heimkampf.XXXXXXXX)" godot --headless --path game --script "$PWD/qa/arsenal_combat_test.gd"
var g
var b
var arm
var ids={}
var passed=0
var failed=0
var hp=100000
var pool_size=0
const FIELD_ORIGIN=Vector2(144,112)

func _initialize():call_deferred("run")

func check(ok,msg):
	if ok:passed+=1
	else:
		failed+=1
		printerr("FAIL ",msg)

func prepare(kind,positions=[]):
	g.blocks.clear()
	g.a=FIELD_ORIGIN
	g.face=Vector2.RIGHT
	b.hits=0
	b.blade_cd=0.0
	b.haste=0.0
	b.blessings=0
	for i in g.units.size():
		var u=g.units[i]
		u.p=FIELD_ORIGIN+(positions[i] if positions.size()>i else Vector2(30,40+i))
		u.home=u.p
		u.hp=hp
		u.maxhp=hp
		u.ice=60.0
		u.anger=false
		u.fire=0
		u.burn_cd=0.0
	var id=kind if typeof(kind)==TYPE_INT else ids.get(kind,0)
	g.s.worn.weapon=id
	g.s.tough[id]=100
	g.inv.recount()
	return arm.current()

func wall(x,y,h):
	x+=FIELD_ORIGIN.x
	y+=FIELD_ORIGIN.y
	var rect=Rect2(x,y,.032,h)
	for z in range(floori(y/16.),floori((y+h)/16.)+1):
		g.blocks[Vector2i(floori(x/16.),z)]=[rect]

func settle(step=.025):
	for i in 64:
		if b.jobs.is_empty():break
		b.tick(step)

func safe_areas():
	var u=g.units[0]
	prepare("bow")
	g.a=Vector2(105,0)
	u.p=Vector2(108,0)
	b.attack()
	check(b.jobs.is_empty() and u.hp==hp,"city protection on release")
	prepare("longbow")
	g.a=Vector2(106.2,0)
	u.p=Vector2(113,0)
	b.attack()
	b.tick(.12)
	check(b.jobs.size()==1,"arrow in flight outside city")
	g.a=Vector2(105.9,0)
	b.tick(.02)
	check(b.jobs.is_empty() and u.hp==hp and g.actor_pool.size()==pool_size,"retreat cancels arrow")
	prepare("staff")
	g.a=Vector2(103,-87)
	u.p=Vector2(107,-84)
	g.face=g.a.direction_to(u.p)
	b.attack()
	settle()
	check(u.hp==hp and b.hits==0,"no shooting across city corner")
	prepare("spear")
	g.a=Vector2(0,81)
	u.p=Vector2(0,79)
	b.attack()
	settle()
	check(u.hp==hp and b.hits==0,"west quarter protection")

func all_weapons():
	var count=0
	var full="full" in OS.get_cmdline_user_args()
	for n in range(arm.start,g.inv.ITEMS.size() if full else arm.base_end):
		var w=arm.get_item(n)
		if w.slot!="weapon":continue
		count+=1
		var temp=g.inv.qty(n)==0
		if temp:g.inv.deposit(n,1)
		var p=Vector2.RIGHT.rotated(TAU*(count%41)/41.)*(w.reach*.89)
		prepare(n,[p])
		var power=b._weapon_power(false)*w.power
		if w.kind in ["staff","wand","tome"]:power*=1.0+minf(.25,g.inv.total.magic*.005)
		b.attack()
		check(is_equal_approx(b.blade_cd,w.delay*(1.-g.classes.amount("tempo")*.07)),w.title+" timing")
		settle(.048)
		if w.get("legacy",-1)==g.inv.ritter+1:check(g.units[0].fire==3,"burn")
		check(hp-g.units[0].hp==roundi(power) and b.hits==1 and b.jobs.is_empty(),w.title+" contact")
		g.s.worn.weapon=0
		if temp:g.inv.subtract(n,1)
		if count%1000==0:
			print("ATTACKS ",count)
			await process_frame
	check(count==(79704 if full else 1007),"all attacks exercised")
	print("ATTACKS ",count)

func run():
	if not OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav") or FileAccess.file_exists("user://heimweg_08_1.sav"):
		printerr("Bitte leeres Testprofil in /tmp verwenden.")
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	# Built-in catalog only in this suite. Pack IDs and variants are checked together in materials89.gd.
	g.inv.arsenal.custom.definitions.clear()
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	arm=g.inv.arsenal
	b=g.battle
	g.units.clear()
	for i in 3:b.spawn("goblin",FIELD_ORIGIN+Vector2(2,2+i))
	pool_size=g.actor_pool.size()
	for n in range(arm.start,arm.base_end):
		var d=arm.get_item(n)
		if d.slot=="weapon" and d.kind not in ids:
			ids[d.kind]=n
			g.inv.deposit(n,1)
	check(ids.size()==20,"all 20 weapon types exist")
	var u=g.units[0]
	var v=g.units[1]
	var third=g.units[2]
	safe_areas()
	for kind in ids:
		var w=prepare(kind)
		var ranged=kind in ["bow","longbow","crossbow","repeater","staff","wand","tome"]
		u.p=FIELD_ORIGIN+Vector2(w.reach*.8,0)
		var expected=roundi(b._weapon_power(false)*w.power*(1.0+minf(.25,g.inv.total.magic*.005) if kind in ["staff","wand","tome"] else 1.0))
		b.attack()
		check(is_equal_approx(b.blade_cd,w.delay*(1.-g.classes.amount("tempo")*.07)),kind+" delay")
		b.attack()
		if ranged:
			check(b.jobs.size()==1 and u.hp==hp,kind+" one projectile at release")
			b.tick(.13)
			check(b.jobs.size()==1 and b.jobs[0].marker.visible and b.jobs[0].marker.get_child_count()>=4,kind+" projectile visible")
		settle()
		if w.get("legacy",-1)==g.inv.ritter+1:check(g.units[0].fire==3,"burn")
		check(hp-u.hp==expected and b.hits==1,kind+" primary damage expected "+str(expected)+" dealt "+str(hp-u.hp))
		check(b.jobs.is_empty() and g.actor_pool.size()==pool_size,kind+" cleanup")
		prepare(kind,[Vector2(w.reach+.15,0)])
		b.attack()
		settle(.21)
		check(u.hp==hp and b.hits==0,kind+" reach")
		prepare(kind,[Vector2(w.reach*.92,0)])
		wall(.88,-1.,2.)
		b.attack()
		settle(.52)
		check(u.hp==hp and b.hits==0,kind+" thin wall blocks")
		prepare(kind,[Vector2(1.3,0)])
		b.hits=7
		b.blessings=1
		b.attack()
		settle()
		check(b.hits==8 and g.s.tough[ids[kind]]==99 and b.blessings==0,kind+" once per attack")
	for kind in ["longbow","crossbow","repeater","bow","tome","wand","staff"]:
		prepare(kind,[Vector2(4,0),Vector2(3,0),Vector2(6,0)])
		b.attack()
		settle(.46)
		check(v.hp<hp and third.hp==hp and b.hits==1,kind+" nearest first, third untouched")
		var factor=.50 if kind in ["longbow","crossbow"] else (.35 if kind=="tome" else 0.)
		check(abs((hp-u.hp)-(hp-v.hp)*factor)<=1.0,kind+" pierce or burst "+str(hp-u.hp))
	prepare("tome",[Vector2(4,0),Vector2(3,0)])
	wall(3.5,-1.,2.)
	b.attack()
	settle()
	check(v.hp<hp and u.hp==hp,"blast respects wall")
	prepare("crossbow",[Vector2(3,0),Vector2(0,4)])
	wall(1.,-.3,.6)
	b.attack()
	settle()
	check(v.hp<hp and u.hp==hp,"nearest visible target")
	prepare("longbow",[Vector2(6,0)])
	b.attack()
	b.tick(.12)
	u.p.y+=3.0
	settle()
	check(u.hp==hp and b.hits==0,"moving enemy dodges")
	prepare("bow",[Vector2(5,0)])
	b.attack()
	b.tick(.12)
	g.s.worn.weapon=0
	settle()
	check(u.hp==hp and b.hits==0 and g.actor_pool.size()==pool_size,"swap clears flying projectiles")
	prepare("rapier",[Vector2(1,0),Vector2(0,1.3)])
	b.attack()
	settle()
	check(u.hp<hp and v.hp==hp,"narrow stab")
	prepare("scythe",[Vector2(1,0),Vector2(0,1.3),Vector2(-1.5,0)])
	b.attack()
	settle()
	check(u.hp<hp and v.hp<hp and third.hp==hp and b.hits==1,"broad sweep")
	prepare("wand",[Vector2(3,0)])
	b.haste=1.0
	g.inv.total.magic=90
	var magic_damage=roundi(b._weapon_power(false)*arm.current().power*1.25)
	b.attack()
	check(b.blade_cd<arm.current().delay,"haste")
	settle()
	check(hp-u.hp==magic_damage,"magic capped at 25 percent")
	prepare("bow",[Vector2(6,0)])
	g.s.tough[ids.bow]=0
	g.inv.recount()
	b.attack()
	settle()
	check(b.jobs.is_empty() and u.hp==hp and b.hits==0,"broken bow defaults to base melee")
	prepare("base",[Vector2(2.6,0)])
	b.attack()
	settle()
	check(b.hits==1 and u.hp<hp and b.jobs.is_empty(),"original weapon unchanged")
	await all_weapons()
	print("ARSENAL COMBAT checks ",passed+failed," failures ",failed)
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
