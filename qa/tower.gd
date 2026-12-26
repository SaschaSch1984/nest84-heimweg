extends SceneTree
# In a fresh XDG_DATA_HOME under /tmp run chronicle.gd first. Then run this
# script on the resulting two saves. Optional arguments after -- are
# "basic" for starter gear or "normal" for gear found on the journey.
# Add "slow" to check for attack, spell or potion input every 400 ms.
# Only basic uses timed dodges, during a boss telegraph's final 200 ms.
# Movement uses walk_to for destinations and a simulated joystick to chase.
# Dungeon enemies, cooldowns, level gains and rewards follow game rules.
var g
var basic:=false
var slow:=false
var ticks:=0
var dt:=.05
var seconds:=0.
var damage:=0
var lowest:=1.
var potions:=0
var deaths:=0
var stuck:=0
var blows:=0
var spells:=0
var rolls:=0
var dragon_start:=-1.
var dragon_time:=0.
var dragon_hurt:=0
var titan_start:=-1.
var titan_time:=0.
var titan_hurt:=0
var total_deaths:=0
var total_stuck:=0
var total_kills:=0
var errors:=0

func _initialize():call_deferred("run")

func fail(why:String)->bool:
	errors+=1
	printerr("FAIL ",why," room=",g.room," pos=",g.a," menu=",g.menu," msg=",g.msg)
	return false

func choose(id:String)->bool:
	if g.menu!="dialog":return fail("Missing dialog for "+id)
	for i in g.story.options.size():
		if g.story.options[i][1]==id:
			g.hud.action("dialog:"+str(i))
			return true
	return fail("Missing option "+id)

# The two legal endings each grant a unique reward. Extra hunts on the way
# can fill the bag and send it to the guild depot. Follow the route a player
# would use to claim it. Never silently run the "normal" test in starter gear.
func collect_reward(id:int)->bool:
	var inventory=g.inv
	if inventory.have(id)!=1:return fail("Missing unique chronicle reward "+str(id))
	var bag=id in g.s.bag_items
	var needed=int(not bag)+int(inventory.hand_count(id)==2 and g.s.worn.has("offhand"))
	var limit=inventory.capacity()-needed
	if bag and inventory.carried()<=limit:return true
	var where="chest_items" if g.s.chest_items.get(id,0)>0 else "box"
	if not bag and g.s[where].get(id,0)!=1:return fail("No reward in depot or itembox")
	if not visit("gilde") or g.room!="gilde":return fail("Cannot reach guild depot")
	if not visit("depot") or g.menu!="loot86" or g.loot86.depot!="chest_items":
		return fail("Guild storage unavailable")
	if inventory.carried()>limit:
		for other in g.s.bag_items.duplicate():
			if other in [0,1,2,3,4,5,6,7,8,9,10] or inventory.freeqty(other)<1:continue
			var owned=inventory.have(other)
			var moved=inventory.freeqty(other)
			var stored=g.s.chest_items.get(other,0)
			g.hud.action("loot86:in:%d:1"%other)
			if inventory.have(other)!=owned or g.s.chest_items.get(other,0)!=stored+moved:
				return fail("Depot swap lost a stack")
			if inventory.carried()<=limit:break
	if inventory.carried()>limit:return fail("No free bag slot after swap")
	if bag:pass
	elif where=="chest_items":g.hud.action("loot86:out:"+str(id))
	else:
		g.closet.open(3,"box")
		inventory.transfer(id,where,false)
	if inventory.have(id)!=1 or id not in g.s.bag_items:return fail("Reward retrieval failed")
	print("DEPOT ",g.s.name," collected ",inventory.label(id)," from ",where)
	g.show_screen("")
	if not visit("leave") or g.room!="":return fail("Cannot leave guild")
	return true

func equip_best():
	if basic:return
	for i in [5,4,3,2,1]:
		if i in g.s.bag_items:
			g.inv.equip(i)
			break
	for i in [10,9,8,7]:
		if i in g.s.bag_items:
			g.inv.equip(i)
			break

func frame():
	ticks+=1
	var ready=not slow or ticks%8==0
	var u=g.battle._nearest(g.a,15.)
	var b=g.battle
	if basic and u!=null and u.id in b.MAJOR and b.dashcd<=0.:
		if u.wind>0. and u.wind<=.20 and u.ice<=0. and u.slow<=0. and g.a.distance_to(u.aim)<=u.r:
			g.hud.action("roll")
			rolls+=1
	if ready and u!=null:
		var dist=g.a.distance_to(u.p)
		var spell_reach=3.68 if g.s.build[0]==0 else 10.
		if b.cd<=0 and g.s.mp>=b.cost() and dist<spell_reach:
			g.hud.action("cast")
			spells+=1
		if u.hp>0 and dist<(3.23 if u.id=="dragon" else 2.58) and b.blade_cd<=0.:
			g.battle.attack()
			blows+=1
	if ready and g.s.hp<=g.maxhp()*.78 and g.s.pots>0 and b.pot_cd<=0.:
		g.hud.action("drink")
		potions+=1
	var before=g.s.hp
	var old=g.a
	g._process(dt)
	seconds+=dt
	var hurt=maxi(0,roundi(before-g.s.hp))
	damage+=hurt
	lowest=minf(lowest,float(g.s.hp)/g.maxhp())
	if g.a.distance_to(old)>5.:
		deaths+=1
		total_deaths+=1
	if g.room=="d5":
		var boss=g.units.back()
		if boss.hp>0 and (boss.anger or boss.hp<boss.maxhp) and dragon_start<0:dragon_start=seconds
		if dragon_start>=0 and dragon_time==0.:
			dragon_hurt+=hurt
			if boss.hp==0:dragon_time=seconds-dragon_start
	elif g.room=="d10":
		var boss=g.units.back()
		if boss.hp>0 and (boss.anger or boss.hp<boss.maxhp) and titan_start<0:titan_start=seconds
		if titan_start>=0 and titan_time==0.:
			titan_hurt+=hurt
			if boss.hp==0:titan_time=seconds-titan_start

func visit(key:String)->bool:
	g.hud.joy_vec=Vector2.ZERO
	g.walk_to(key)
	var tries=1
	for tick in 2400:
		frame()
		if g.near==key and g.route.is_empty():
			g.hud.action("interact")
			return true
		if g.route.is_empty():
			if g.msg.begins_with("Weg blockiert"):
				stuck+=1
				total_stuck+=1
			tries+=1
			if tries>18:break
			g.walk_to(key)
	return fail("Cannot reach "+key+" nearest "+g.near+" tries "+str(tries))

func fight_floor()->bool:
	g.show_screen("")
	var path=[]
	var stalled=0
	var tracked=""
	for tick in 2800:
		var u=g.battle._nearest(g.a,100.)
		if u==null:
			g.hud.joy_vec=Vector2.ZERO
			return true
		var distance=g.a.distance_to(u.p)
		var move=Vector2.ZERO
		if distance>2.19:
			if tracked!=u.code or path.is_empty() or tick%8==0:
				tracked=u.code
				var a=Vector2i(g.freepoint(g.a).round())
				var b=Vector2i(g.freepoint(u.p).round())
				path=Array(g.grid.get_id_path(a,b))
				if path.is_empty():return fail("No path to "+tracked)
				path.pop_front()
			while not path.is_empty() and g.a.distance_to(Vector2(path.front()))<.29:path.pop_front()
			var goal=u.p if path.is_empty() else Vector2(path.front())
			move=g.a.direction_to(goal)
		g.hud.joy_vec=move.rotated(g.yaw)
		var prev=g.a
		frame()
		if move!=Vector2.ZERO and g.a.distance_to(prev)<.005:
			stalled+=1
			if stalled==8:
				stuck+=1
				total_stuck+=1
				print("STALL at ",g.a," towards ",u.p," on ",g.room)
			if stalled>=60:return fail("Chase blocked "+tracked)
		else:stalled=0
	return fail("Combat timeout "+tracked)

func route(slot:int)->bool:
	g.choose_slot(slot)
	ticks=0
	await g.begin(-1)
	if g.s.lina!=14 or g.s.unlocked!=1:return fail("Need fresh post-chronicle saves")
	g.optsound=false
	var reward=5 if g.s.ending==1 else 10
	if not basic and not collect_reward(reward):return false
	equip_best()
	if not basic and g.s.worn["weapon" if reward==5 else "armor"]!=reward:return fail("Chronicle reward not equipped")
	print("START ",g.s.name," level ",g.s.lv," ",g.battle.skill_name()," weapon ",g.s.weapon," armor ",g.s.armor," hp ",g.s.hp," pots ",g.s.pots)
	if not visit("dungeon") or not choose("a:d1"):return false
	dragon_start=-1.
	dragon_time=0.
	dragon_hurt=0
	titan_start=-1.
	titan_time=0.
	titan_hurt=0
	var duration=0.
	var used=0
	for n in range(1,11):
		var id="d"+str(n)
		if g.room!=id:return fail("Wrong room, expected "+id)
		damage=0
		lowest=1.
		potions=0
		deaths=0
		stuck=0
		seconds=0.
		blows=0
		spells=0
		rolls=0
		var kills=g.s.kill
		if not fight_floor():return false
		var combat=seconds
		var defeated=g.s.kill-kills
		total_kills+=defeated
		if defeated!=g.indoor.foes.size():return fail("Missing enemy kills")
		if not visit("chest"):return false
		if g.menu!="loot86":return fail("Missing chest preview")
		g.hud.action("loot86:all")
		if not id in g.s.chests:return fail("Chest locked")
		g.show_screen("")
		equip_best()
		if not visit("seal") or not visit("stairs"):return false
		print("%s sweep=%.1fs total=%.1fs kills=%d sword=%d Q=%d rolls=%d damage=%d low=%.1f%% used=%d left=%d deaths=%d stalled=%d lv=%d"%[id,combat,seconds,defeated,blows,spells,rolls,damage,lowest*100,potions,g.s.pots,deaths,stuck,g.s.lv])
		duration+=seconds
		used+=potions
		if not choose("a:d"+str(n+1) if n<10 else "a:leave"):return false
		await process_frame
	print("Total %.1f seconds, used %d potions"%[duration,used])
	print("Dragon active %.1fs, HP lost %d, final rank %s, final HP %d"%[dragon_time,dragon_hurt,g.RANKS[g.s.rank],g.s.hp])
	print("Titan active %.1fs, HP lost %d, weapon durability %d, armor durability %d"%[titan_time,titan_hurt,g.s.tough.get(g.s.worn.weapon,100),g.s.tough.get(g.s.worn.armor,100)])
	for n in range(1,11):
		var id="d"+str(n)
		if id not in g.s.chests or id not in g.s.events:return fail("Missing rewards for "+id)
	if g.s.dragon!=1 or g.s.titan!=1 or g.s.unlocked!=10 or g.room!="" or g.s.rank!=0:return fail("Final state")
	g.to_title()
	await process_frame
	return true

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		printerr("Use a disposable XDG_DATA_HOME below /tmp.")
		quit(2)
		return
	basic="basic" in OS.get_cmdline_user_args()
	slow="slow" in OS.get_cmdline_user_args()
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for slot in [2,3]:
		if g.inspect_slot(slot).get("lina",0)!=14:
			fail("Run chronicle.gd first")
			break
		if not await route(slot):break
	print("TOWER kills=",total_kills," deaths=",total_deaths," stalls=",total_stuck," errors=",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors==0 and total_kills==126 else 1)
