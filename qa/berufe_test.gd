extends SceneTree
var passed=0
var failed=0
func ck(condition,label):
	if condition:passed+=1
	else:
		failed+=1
		print("FAIL ",label)
func _initialize():call_deferred("run")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	var s=g.s
	var a=g.inv
	var b=g.beruf
	var h=g.hud
	var meal=a.provisions
	var base=a.bonus()
	var speed=a.speed()
	var dmg=a.defense()
	var scale=a.factor(s.build)
	var purse=s.coins
	var maxlife=g.maxhp()
	var mana=g.maxmp()
	ck(s.specialty==[-1,-1,-1,-1,-1,-1] and s.trade==[0,0,0,0,0,0],"no automatic bonuses")
	h.action("profession")
	ck(g.menu=="profession","open from HUD")
	for j in 6:
		h.action("job:choose:"+str(j))
		h.action("job:focus:0")
		ck(b.active(j)==-1 and b.selected==j,"unlock required "+str(j))
		g.a=g.npcs[g.inv.work.OUTSIDE[j]].p
		h.action("job:learn")
		ck(b.active(j)==0 and b.level(j)==1 and s.coins==purse,"first lesson "+str(j))
		h.action("job:focus:1")
		ck(b.active(j)==0,"second gated "+str(j))
		h.action("job:craft")
		ck(g.menu=="pack" and g.closet.tab==4 and g.closet.job==j and g.closet.item in a.recipes(j),"recipes "+str(j))
		h.action("job:open:"+str(j))
		ck(g.menu=="profession" and b.selected==j,"return "+str(j))
	ck(a.bonus()==base+3 and a.speed()>speed and is_equal_approx(a.factor(s.build),scale+.05),"starter buffs")
	ck(s.rank==0 and b.food_potency()==150,"alchemy and free guild choice")
	s.coins=14
	h.action("job:learn")
	ck(s.coins==14 and b.level(5)==1,"no debt")
	s.coins=3000
	s.metal=99
	a.study()
	a.train(4)
	ck(s.box_lv==1 and s.box_xp==6,"itembox training")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(meal)]].p
	a.craft(meal)
	ck(a.have(meal)==1 and s.coins==2996 and b.level(5)==2,"recipe progression")
	s.hp=1
	a.use_food(meal)
	ck(s.hp==1+roundi(a.ITEMS[meal][2]*1.5),"food bonus")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(0,"enchant",1)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(0)]].p
	a.modify(0,"improve")
	g.a=g.npcs[g.inv.work.OUTSIDE[1]].p
	a.modify(s.worn.shirt,"dye",2)
	ck(s.trade==[2,2,1,1,2,2] and not b.pair_bonus(0),"atelier progression")
	for j in 6:
		g.a=g.npcs[g.inv.work.OUTSIDE[j]].p
		for step in range(b.level(j),3):a.practice(j)
		ck(b.level(j)==3,"level "+str(j))
		b.select(j,2)
		ck(b.active(j)==0,"third gated "+str(j))
	ck(b.pair_bonus(0) and not b.pair_bonus(1) and not b.pair_bonus(2),"runic steel")
	ck(a.bonus()==base+3+1+4,"actual attack")
	b.select(0,1)
	s.tough[0]=50
	var coins=s.coins
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(0)]].p
	a.modify(0,"repair")
	ck(s.coins==coins-5 and s.tough[0]==100 and is_equal_approx(a.defense(),dmg-.05),"defense and repairs")
	b.select(1,1)
	ck(g.maxhp()==maxlife+18,"padding")
	b.select(3,1)
	# The warrior starts with a buckler equipped and only eight free stacks.
	if a.carried()<=8:a.award(a.find("head",1))
	ck(a.carried()>8,"load fixture")
	var loaded=a.speed()
	b.select(3,0)
	ck(loaded>a.speed(),"load")
	a.equip(a.find("pouch",1))
	ck(b.pair_bonus(1) and g.maxmp()==mana+12,"pack and pouch")
	b.select(4,1)
	ck(g.maxmp()==mana+12+5,"enchantment mana")
	b.select(4,-1)
	ck(not b.pair_bonus(0) and a.bonus()==base+1 and g.maxmp()==mana+12,"disable techniques")
	b.select(4,1)
	g.closet.open(2)
	h.action("i:fill")
	ck(b.ring_count()==30 and b.bonuses().mana==18+12+5,"ring cap")
	ck(b.pair_bonus(2) and b.food_potency()==175,"lifecycle synergy")
	b.select(2,1)
	ck(b.bonuses().attack==6+4,"finger cap")
	for j in 6:
		g.a=g.npcs[g.inv.work.OUTSIDE[j]].p
		for i in 7:a.practice(j)
		ck(b.level(j)==10 and b.master(j),"mastery "+str(j))
		coins=s.coins
		g.a=g.npcs[g.inv.work.OUTSIDE[j]].p
		a.practice(j)
		ck(coins==s.coins,"paid practice limit "+str(j))
		b.select(j,2)
		ck(b.is_on(j,2),"third unlocked "+str(j))
	coins=s.coins
	g.a=g.npcs[g.inv.work.OUTSIDE[1]].p
	a.modify(s.worn.boots,"dye",1)
	ck(s.coins==coins and b.bonuses().magic==4+5,"color and goldsmith master")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(s.worn.boots,"enchant",2)
	ck(s.coins==coins-15 and b.bonuses().attack==1+4+4,"enchant discount and combat runes")
	ck(b.bonuses().life==40+10,"ring life and master alchemy")
	s.box_lv=29
	s.box_xp=0
	a.recount()
	var oldmp=g.maxmp()
	var oldmagic=a.total.magic
	a.train(a.xp_need())
	ck(g.maxmp()==oldmp+1 and a.total.magic==oldmagic+7,"box threshold refresh")
	coins=s.coins
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(meal)]].p
	a.craft(meal)
	ck(a.have(meal)==2 and s.coins==coins-4,"double food")
	a.wear("boots",100)
	ck(b.bonuses().attack==1+2+4 and b.bonuses().magic==2+5+7,"broken item ignored")
	b.select(5,1)
	s.kill=4
	var ore=s.metal
	var pots=s.pots
	a.loot({"id":"wolf","code":""})
	ck(s.pots==pots+2 and s.metal==ore+2,"extra potions and ore")
	var old=s.specialty.duplicate()
	var totals=a.total.duplicate()
	var history=s.trade.duplicate()
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.s.specialty==old and g.s.trade==history and a.total==totals,"save and reload")
	g.s.erase("specialty")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.s.specialty==[-1,-1,-1,-1,-1,-1] and g.s.trade==history and b.bonuses().attack==0,"legacy progress")
	h.action("job:open:0")
	h.action("job:focus:2")
	ck(b.active(0)==2 and b.master(0),"legacy specialization")
	h.action("job:focus:2")
	ck(b.active(0)==-1 and not b.master(0),"disable")
	print("Profession checks ",passed+failed," failures ",failed)
	for player in g.soundbanks:player.stop()
	await create_timer(.24).timeout
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
