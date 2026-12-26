extends SceneTree
# Isolated playthrough. Supplying SHOTS also checks the actual renderer.
const Coins=preload("res://coins810.gd")
var g
var h
var e
var checks=0
var failures=0
var shots=OS.get_environment("SHOTS")
func _initialize():call_deferred("run")
func ck(cond,label):
	checks+=1
	if not cond:
		failures+=1
		printerr("FAIL ",label)
func press(action):
	h.action("economy816:"+action)
func frame(label):
	if shots=="":return
	g.msgtime=0.
	h.queue_redraw()
	await process_frame
	await process_frame
	for i in h.hot.size():
		var pair=h.hot[i]
		ck(Rect2(Vector2.ZERO,h.size).encloses(pair[0]),"outside "+pair[1])
		for j in i:ck(not pair[0].intersects(h.hot[j][0]),"overlap "+pair[1]+"/"+str(h.hot[j][1]))
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(shots.path_join(label+".png"))==OK,"save "+label)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	h=g.hud
	e=g.economy
	g.optsound=false
	g.show_screen("")
	var s=g.s
	var copper=s.coins
	var skill=s.trade.duplicate()
	ck(e.book.wins==0 and e.job()==-1 and s.economy816==e.book,"clean start")
	press("open")
	ck(g.menu=="economy816","open from world")
	press("select:1")
	press("sign:1")
	ck(e.job()==-1,"no remote contracts")
	g.a=g.npcs.mira.p
	press("sign:1")
	ck(e.job()==-1,"registration required")
	s.talked=true
	g.story.talk("mira")
	ck(g.story.options.any(func(a):return a[1]=="economy816:open"),"Mira offers work")
	g.story.act("economy816:open")
	ck(g.menu=="economy816","real dialogue routing")
	await frame("Gildenarbeit")
	press("budget")
	await frame("Hausbuch")
	press("budget")
	press("select:1")
	var agreed=e.quote(1)
	press("sign:1")
	press("select:3")
	press("sign:3")
	press("select:1")
	ck(e.job()==1 and e.quote(1)==agreed,"one quoted contract")
	press("seal:1")
	press("settle:1")
	ck(s.coins==copper and not e.book.slip.sealed,"no forged stamp")
	g.a=g.npcs.tailor814.p
	g.inv.work.interact("tailor814")
	ck(g.story.options.any(func(a):return a[1]=="economy816:open"),"at the actual desk")
	g.story.act("economy816:open")
	press("seal:1")
	press("seal:1")
	ck(e.book.slip.sealed,"work accepted")
	await frame("Arbeitszettel")
	press("settle:1")
	ck(s.coins==copper,"only Mira pays")
	g.a=g.npcs.mira.p
	g.clockwork.advance(48.)
	press("settle:1")
	ck(e.left()==e.WAIT and s.coins==copper and e.quote(1)==agreed,"calendar cannot skip actual play and cannot change pay")
	g.playtime+=10
	ck(g.save_game(),"save pending contract")
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	s=g.s
	press("open")
	ck(e.job()==1 and e.book.slip.sealed and e.left()==e.WAIT-10,"restored partial time and stamp")
	g.a=g.npcs.mira.p
	g.playtime+=14
	press("settle:1")
	ck(s.coins==copper,"one second early")
	g.playtime+=1
	s.coins=Coins.LIMIT
	press("settle:1")
	ck(s.coins==Coins.LIMIT and e.job()==1,"full wallet leaves claim")
	s.coins=copper
	g.reward_depth=1
	press("settle:1")
	ck(s.coins==copper and e.job()==1,"pending outer transaction")
	g.reward_depth=0
	press("settle:1")
	press("settle:1")
	ck(s.coins==copper+agreed and e.book.total==agreed and e.book.wins==1 and e.job()==-1,"exactly one payment")
	ck(s.rank==0 and s.trade[1]==skill[1]+1,"profession learning without forced guild rank")
	press("sign:1")
	ck(e.job()==-1,"trade locked until next day")
	press("select:0")
	press("sign:0")
	ck(e.job()==0,"different trade remains open")
	press("cancel:0")
	press("drop:0")
	ck(e.job()==-1 and s.coins==copper+agreed and e.book.wins==1,"return note for no payment")
	g.to_title()
	await g.begin(-1)
	g.set_process(false)
	s=g.s
	ck(e.job()==-1 and e.book.total==agreed and e.book.wins==1 and s.coins==copper+agreed,"payment restored once")
	g.clockwork.advance(24.)
	g.enter("gilde")
	g.a=g.npcs.mira.p
	press("open")
	press("select:1")
	press("sign:1")
	ck(e.job()==1 and e.quote(1)>agreed,"indoor desk and qualified wage")
	g.leave()
	g.enter("schmiede")
	g.a=g.npcs.smith.p
	press("open")
	press("seal:1")
	ck(not e.book.slip.sealed,"other station rejected")
	for j in range(6):
		var basic=e.wage(j,0,j+2)
		var skilled=e.wage(j,10,j+2)
		ck(skilled>basic and e.wage(j,10,j+1)==skilled+skilled/4,"demand "+str(j))
	g.leave()
	g.a=g.npcs.jorin.p
	for day in 15:
		s.day=day+1
		var rates=g.company.rates()
		ck(rates[0]>rates[1] and rates[1]<4,"ore resale protected "+str(day))
		ck(rates[4]>g.inv.price(g.inv.provisions+day%2)/2,"food resale protected "+str(day))
	var metal=s.metal
	var cash=s.coins
	var prices=g.company.rates()
	g.company.act("p:exchange:0")
	ck(s.metal==metal+1 and s.coins==cash-prices[0],"ore sold as quoted")
	g.company.act("p:exchange:1")
	ck(s.metal==metal and s.coins==cash-prices[0]+prices[1] and s.coins<cash,"no buyback exploit")
	cash=s.coins
	var pots=s.pots
	g.company.act("p:exchange:5")
	ck(s.pots==pots+1 and s.coins==cash-Coins.POTION and prices[5]==Coins.POTION,"one price for both Jorin menus")
	g.company.open(1)
	await frame("Wohnen")
	g.company.open(2)
	await frame("Markt")
	ck(Coins.ESTATE>g.atlas.HOUSE_PRICE and g.atlas.HOUSE_PRICE==48*Coins.GOLD,"property ladder")
	print("ECONOMY816 checks ",checks," failures ",failures)
	for bank in g.soundbanks:bank.stop()
	await create_timer(.2).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
