extends SceneTree
# Integrated campaign checks. All saves and rotations live in disposable profiles.
var g
var r
var checks=0
var failures=0
var done=false
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		if failures<10:printerr("FAIL ",label)
		failures+=1
	return ok

func shot(name):
	if DisplayServer.get_name()=="headless" or OS.get_environment("SHOTS")=="":return
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+name+".png")==OK,"screenshot "+name)

func reload_game():
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")

func trade():
	var h=g.hud
	var k=g.roadfolk.TRADER
	g.s.hour=11.
	g.roadfolk.tick(1.)
	if not ck(k in g.npcs,"merchant reached bridge"):return
	g.a=g.START
	g.s.coins=10000
	h.action("realms:trade")
	var row=r.offers()[0]
	var n=g.inv.qty(row.item)
	var click="realms:buy:0:"+str(g.s.day)
	h.action(click)
	ck(g.s.coins==10000 and g.inv.qty(row.item)==n,"no remote sale")
	g.a=g.npcs[k].p
	g.show_screen("")
	ck(g.roadfolk.interact(k) and r.can_trade() and g.menu=="realms" and r.page=="trade","merchant dialogue at cart")
	await shot("Karawane")
	h.action(click)
	ck(g.s.coins==10000-row.price and g.inv.qty(row.item)==n+1 and r.d.sold[0]==1,"one debit and one portion")
	await reload_game()
	ck(g.s.coins==10000-row.price and g.inv.qty(row.item)==n+1 and r.d.sold[0]==1,"saved receipt")
	h.action("realms:trade")
	for j in 4:h.action(click)
	ck(r.d.sold[0]==3 and g.inv.qty(row.item)==n+3 and g.s.coins==10000-3*row.price,"cannot exhaust twice")
	var price=r.offers()[2].price
	var copper=g.s.coins
	var metal=g.s.metal
	h.action("realms:buy:2:"+str(g.s.day))
	ck(g.s.metal==metal+1 and g.s.coins==copper-price,"ore purchase")
	h.action("realms:buy:4:"+str(g.s.day))
	ck(g.s.metal==metal and g.s.coins==copper-price+3,"sell ore below bid")
	g.s.coins=0
	h.action("realms:buy:2:"+str(g.s.day))
	ck(g.s.metal==metal and r.d.sold[2]==1,"no debt")
	g.s.coins=copper
	g.reward_depth+=1
	h.action("realms:buy:2:"+str(g.s.day))
	g.reward_depth-=1
	ck(g.s.metal==metal and r.d.sold[2]==1 and g.s.coins==copper,"save refusal rolls back")
	g.clockwork.advance(24.)
	g.roadfolk.tick(1.)
	h.action(click)
	ck(g.s.coins==copper and r.d.sold==[0,0,0,0,0],"no stale quote")

func exercise():
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	r=g.realms
	var h=g.hud
	var initial=g.s.day
	var places=[]
	var guilds=[0,0]
	for i in 13:
		ck(r.ruler(i)!="" and r.capital(i)!="" and r.realm(i)!="","seat")
		guilds[0]+=r.TRADE[i]
		guilds[1]+=r.QUEST[i]
		if i<12:
			places.append(r.caravan().id)
			g.s.day+=1
	g.s.day=initial
	for i in 12:ck(i in places,"caravan rotation")
	ck(guilds==[59,61] and r.ruler(0)=="König Edric","charter")
	h.action("map")
	g.charts.book.owned["world"]=g.s.day # Besitz vor dem Atlas-Test
	h.action("realms:map")
	ck(g.menu=="realms","map opens")
	await shot("Kronen")
	h.action("realms:seat:11")
	h.action("realms:lore")
	ck(g.menu=="worldbook" and g.routes86.seat==1 and g.routes86.atlas_id==5,"atlas cross-reference")
	await shot("Weltbuch811")
	g.show_screen("")
	await trade()
	var first=r.d.known.duplicate(true)
	g.clockwork.advance(24.)
	ck(not r.d.pending.is_empty() and first==r.d.known and first!=r.d.live,"pending news")
	var sealed=r.d.duplicate(true)
	ck(g.save_game(),"save pending dispatch")
	await reload_game()
	ck(r.d==sealed,"reload exact pending")
	g.clockwork.advance((r.d.pending.arrival-g.s.day)*24.)
	ck(r.d.pending.is_empty() and r.d.known==r.d.live and r.d.archive.size()==2,"mail upon arrival")
	r.tick(0.)
	ck(r.d.archive.size()==2,"no duplicate")
	h.action("realms:news")
	ck(r.d.unread==2 and r.page=="news" and r.d.bag814.is_empty(),"no remote pickup")
	var kinds={}
	var capture=false
	var snapshot=r.d.duplicate(true)
	var start=g.s.day
	var year={}
	var request=[]
	for i in 15000:
		g.s.day+=1
		r.tick(0.)
		if i==364:year=r.d.duplicate(true)
		var m=r.d.archive[0]
		if m.arrival!=g.s.day:continue
		kinds[m.kind]=kinds.get(m.kind,0)+1
		ck(m.day<m.arrival and m.arrival-m.day<=4 and r.d.known==r.d.live,"delivery delay")
		ck(r._valid(r.d),"reciprocal relations, bounded save")
		if not request.is_empty():
			var accepted=m.kind=="ally" and r.d.known.ally[request[0]]==request[1]
			var declined=m.kind=="decline" and r.d.known.ally[request[0]]==-1
			ck((accepted or declined) and r.d.known.petition.is_empty(),"petition answered")
		request=r.d.known.petition.duplicate()
		if m.kind=="war":
			ck(r.tariff(m.id)==25 and r.tariff(r.d.known.war[m.id])==25,"war premiums")
			if not capture and r.d.archive.size()>=6:
				capture=true
				h.action("realms:seat:"+str(m.id))
				await shot("Weltatlas")
				var before=r.d.unread
				h.action("realms:news")
				await shot("Gildenbriefe")
				ck(r.d.unread==before,"visiting archives never collects mail")
		if m.kind=="ally" and r.d.live.war[m.id]<0:ck(r.tariff(m.id)==-20,"allied rebate")
	ck(r.d.archive.size()==32 and var_to_bytes(r.d).size()<32000,"bounded history")
	for key in ["natural","murder","removed","war","ally","decline","split","peace"]:ck(kinds.has(key),"event "+key)
	print("15000 days ",kinds," bytes ",var_to_bytes(r.d).size())
	g.s.realms811=snapshot
	g.s.day=start
	r.init_save()
	g.s.day+=365
	r.tick(0.)
	ck(year==r.d,"one year at once matches every day")
	g.s.realms811={"v":1,"last":"corrupt"}
	r.init_save()
	ck(r._valid(r.d) and not r._valid({"v":"1"}),"corrupt optional field isolated")
	done=true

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
	await exercise()
	g.queue_free()
	await process_frame
	ck(done,"test reached final stage")
	print("REALMS811 checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
