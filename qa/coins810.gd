extends SceneTree
# Only run in an empty temporary profile. All values in this test are copper.
const Coins=preload("res://coins810.gd")
var g
var checks=0
var failures=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func press(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	if code==KEY_M:e.unicode=109
	g.hud._input(e)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	for amount in [0,1,99,100,101,120,125,9999,10000,10001,1234567,Coins.LIMIT]:
		var parts=Coins.split(amount)
		ck(parts[1]<100 and parts[2]<100 and Coins.total(parts[0],parts[1],parts[2])==amount,"int roundtrip "+str(amount))
	ck(Coins.total(0,0,100)==Coins.SILVER and Coins.total(0,100,0)==Coins.GOLD,"exchange")
	ck(Coins.full(0)=="0 Kupfer" and Coins.full(100)=="1 Silber" and Coins.full(10000)=="1 Gold","units")
	ck(Coins.full(1234567)=="123 Gold 45 Silber 67 Kupfer" and Coins.digits(1234567)=="1.234.567","format")
	ck(Coins.full(-1)=="—" and Coins.total(-1,1,1)==-1 and Coins.total(0,0,-1)==-1,"invalid prices")
	ck(Coins.total(1,0,Coins.LIMIT)==-1 and Coins.total(0,1,Coins.LIMIT-99)==-1,"overflow rejected")
	ck(Coins.remaining(10000,1)==9999 and Coins.remaining(99,100)==-1,"change")
	var trial={"coins":100}
	ck(not Coins.debit(trial,-1) and not Coins.debit(trial,101) and trial.coins==100,"atomic debit")
	ck(Coins.debit(trial,0) and Coins.debit(trial,100) and trial.coins==0,"zero and exact payment")
	ck(not Coins.debit({},1) and not Coins.debit({"coins":1.5},1),"invalid wallet")
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	var s=g.s
	ck(s.coins is int,"existing wallet")
	g.a=g.npcs.mira.p
	s.mail=true
	s.talked=true
	s.coins=9999
	g.story.turn_in(0)
	g.story.turn_in(0)
	ck(s.coins==9999+g.story.JOBS[0][3] and s.done.count(0)==1,"Mira pays once across gold boundary")
	g.show_screen("")
	s.coins=10000
	var before=s.pots
	g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
	g.story.shop()
	g.story.act("buy")
	ck(s.pots==before+1 and s.coins==10000-Coins.POTION and "99 Silber 88 Kupfer" in g.story.words,"merchant breaks gold")
	s.power=2
	s.coins=114
	g.story.act("blade")
	ck(s.power==2 and s.coins==114 and "1 Kupfer" in g.story.words,"merchant short by one")
	s.coins=115
	g.story.act("blade")
	ck(s.power==3 and s.coins==0,"merchant exact silver and copper")
	g.show_screen("")
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	s.trade[0]=1
	s.coins=14
	ck("1 Kupfer" in g.inv.practice(0) and s.trade[0]==1 and s.coins==14,"training denied")
	s.coins=10000
	g.inv.practice(0)
	ck(s.coins==9985 and s.trade[0]==2,"training breaks gold")
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	s.trade[0]=10
	s.metal=99
	var sword=g.inv.arsenal.lookup.hw1_sword_0_4
	var price=g.inv.price(sword)
	s.coins=price-1
	ck(price>=100 and "1 Kupfer" in g.inv.craft(sword) and s.metal==99 and s.coins==price-1,"craft denied")
	s.coins=10000
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(sword)]].p
	g.inv.craft(sword)
	ck(s.coins==10000-price and g.inv.have(sword)==1,"craft charge once")
	s.coins=100
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(sword)]].p
	g.inv.modify(sword,"improve")
	ck(s.coins==85,"improve breaks silver")
	g.a=g.npcs.haus.p
	s.house=true
	s.coins=Coins.ESTATE-1
	g.company.act("p:estate")
	ck(not s.estate and s.coins==Coins.ESTATE-1 and "1 Kupfer" in g.company.message,"estate short by one")
	s.coins=Coins.ESTATE+10000
	g.company.act("p:estate")
	ck(s.estate and s.coins==10000,"estate price")
	g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
	g.company.act("p:horse")
	ck(s.mount and s.coins==10000-Coins.HORSE,"horse price")
	s.coins=9999
	g.loot86.open("test810","Münzen",[["coins",126]])
	g.loot86.act("take:0")
	ck(s.coins==10125 and g.loot86.rewards().is_empty(),"chest income")
	g.show_screen("")
	press(KEY_M)
	ck(g.menu=="map","map key in world")
	g.show_screen("")
	g.closet.open(2)
	g.closet.editing=true
	g.closet.draft=""
	press(KEY_M)
	ck(g.menu=="pack" and g.closet.draft=="m","rename protected")
	g.closet.editing=false
	press(KEY_M)
	var w=g.hud.purse
	ck(g.menu=="purse" and w.cost==48*Coins.GOLD,"open calculator")
	var held=InputEventKey.new()
	held.pressed=true
	held.echo=true
	held.keycode=KEY_M
	g.hud._input(held)
	ck(g.menu=="purse","held key")
	g.hud.action("purse:clear")
	g.hud.action("purse:minus:0")
	ck(w.cost==0,"preview lower bound")
	g.hud.action("purse:plus:0")
	g.hud.action("purse:minus:2")
	ck(w.cost==9999 and Coins.remaining(s.coins,w.cost)==126,"calculator exchange")
	g.hud.action("purse:example:3")
	ck(w.cost==75*Coins.GOLD and s.coins==10125,"example is read only")
	press(KEY_ESCAPE)
	ck(g.menu=="pack" and g.closet.tab==2,"return to previous tab")
	g.show_screen("")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	ck(g.s.coins is int and g.s.coins==10125 and Coins.full(g.s.coins)=="1 Gold 1 Silber 25 Kupfer","save roundtrip")
	print("COINS810 checks ",checks," failures ",failures)
	for bank in g.soundbanks:bank.stop()
	await create_timer(.2).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
