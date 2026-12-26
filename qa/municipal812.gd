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
	g.msgtime=0.
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+name+".png")==OK,"screenshot "+name)

func reload_game():
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")

func marker(i):
	var obj=g.city.roots[i].get_node_or_null("Stadtzeichen")
	return obj!=null and obj.visible

func site(i,name):
	if DisplayServer.get_name()=="headless" or OS.get_environment("SHOTS")=="":return
	var old=g.cam.transform
	var building=g.city.roots[i]
	g.hud.photo=true
	g.hero.visible=false
	g.cam.position=building.to_global(Vector3(-.72,2.4,9.76))
	g.cam.look_at(building.to_global(Vector3(.0,2.12,2.94)))
	await shot(name)
	g.hero.visible=true
	g.hud.photo=false
	g.cam.transform=old

func exercise():
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	r=g.realms
	var h=g.hud
	var a=g.city
	var old=a.d.duplicate(true)
	g.s.city_life.erase("council812")
	a.init_save()
	ck(old==a.d,"existing city values preserved")
	var bad=a.council.read({"v":1,"cash":-9,"guests":800,"origin":-7,"news":[3,{}],"site":45},1)
	ck(bad.cash==0 and bad.guests==0 and bad.news.is_empty() and bad.site==5,"bad fields bounded")
	h.action("realms:seat:12")
	h.action("city:council")
	ck(g.menu=="worldbook" and g.worldbook.page=="city" and a.meeting,"atlas to council")
	h.action("city:select:1")
	ck(not a.meeting and a.selected==1,"back to watch")
	g.show_screen("")
	var visual=DisplayServer.get_name()!="headless" and OS.get_environment("SHOTS")!=""
	var c=a.d.council812
	var watch=0
	var shelter=0
	var fair=0
	var seen_recovery=false
	var shown=false
	var start=g.s.day
	var prior_cash=c.cash
	var obstacles=g.obstacles.size()
	for n in 365:
		var old_guests=c.guests
		var route=r.caravan_id(g.s.day+1)
		var war=r.d.known.war[route]>=0
		g.clockwork.advance(24.)
		var day=g.s.day
		var price=a.council.freight(a)
		ck(c.cash>=0 and c.cash<=999 and c.balance==c.cash-prior_cash,"budget "+str(day))
		prior_cash=c.cash
		ck(a.d.last==day and r.d.last==day and g.worldbook.d.settled==day,"one dawn")
		ck(a.d.history.size()<=40 and c.news.size()<=7 and r.d.archive.size()<=32,"bounded")
		ck(r.offers()[2].price>r.offers()[4].price,"no ore arbitrage")
		if c.guests>0 and old_guests==0:ck(war and c.origin==route,"arrival follows war report and caravan")
		if c.guests==0 and old_guests>0:seen_recovery=true
		if day>=c.blocked and day>=c.fair:ck(price==0,"normal freight")
		if n<6:ck(c.raids==0 and c.guests==0,"early courier protected")
		if not visual and (day==c.blocked or day==c.fair or c.guests==0 and old_guests>0):
			a.tick(.1)
			ck(marker(1)==(day<c.blocked) and marker(2)==(c.guests>0) and marker(5)==(day<c.fair),"restore street after events")
		if day+4==c.blocked:
			watch+=1
			ck("Banditen" in a.d.event and c.site>=0,"interrupted work")
			ck(price==15 and r.offers()[3].price==ceili(r.Coins.POTION*(115+r.tariff(route))/100.),"emergency freight")
			ck("Räuber" in g.roadfolk._line("patrol811"),"guard knows raid")
			if watch==1:
				a.tick(.1)
				ck(marker(1),"watch banners")
				await site(1,"Suedwache812")
				h.action("realms:news")
				ck(r.d.archive.any(func(m):return m.kind=="raid" and m.id==12 and m.arrival==day),"local guild letter")
				var letters=r.d.archive.filter(func(m):return m.kind=="raid")
				if not letters.is_empty():
					h.action("realms:letter:"+str(r.d.archive.find(letters[0])))
					await shot("Suedweg812")
				h.action("city:council")
				ck(a.meeting,"letter to council")
				h.action("realms:trade")
				await shot("Geleit812")
				g.show_screen("")
				var first=a.d.duplicate(true)
				var dispatch=r.d.duplicate(true)
				var frozen=g.s.coins
				a.new_day(day,17,12)
				ck(a.d==first and r.d==dispatch and frozen==g.s.coins,"no double settlement")
				if not visual:
					ck(g.save_game(),"save emergency")
					await reload_game()
					c=a.d.council812
					ck(a.d==first and r.d==dispatch and marker(1) and a.council.freight(a)==15,"reload intact")
		if day+9==c.leave and c.guests>0:
			shelter+=1
			ck(r.d.archive.any(func(m):return m.kind=="shelter" and m.arrival==day),"arrival letter")
			if shelter==1:
				a.tick(.1)
				ck(marker(2),"hospice tents")
				await site(2,"Auenweg812")
		if day+2==c.fair:
			fair+=1
			ck(price==-10 and r.offers()[3].price==ceili(r.Coins.POTION*(90+r.tariff(route))/100.),"fair prices")
			if fair==1:
				a.tick(.1)
				ck(marker(5),"market bunting")
				await site(5,"Marktfest812")
		if not shown and c.guests>0 and (day<c.blocked or n>240):
			shown=true
			h.action("city:council")
			await shot("Stadtrat812")
			g.show_screen("")
	ck(g.s.day==start+365 and c.repairs>0 and a.d.sites!=old.sites,"autonomous year")
	ck(watch>0 and shelter>0 and fair>0 and seen_recovery,"all civic cycles")
	ck(watch+c.saved==c.raids and c.hosted>=shelter*2,"accounted for every family and caravan")
	ck(obstacles==g.obstacles.size(),"clear entrances")
	print("Year 1 | raids ",watch," prevented ",c.saved," families ",c.hosted," repairs ",c.repairs," fairs ",fair)
	# The two-year stress pass with reload runs in the isolated headless suite.
	if not visual:
		var before=c.raids
		g.clockwork.advance(24.*365)
		a.tick(.1)
		ck(g.s.day==start+730 and c.raids>before and a.d.last==g.s.day and r.d.last==g.s.day,"year in one rest")
	ck(r._valid(r.d) and var_to_bytes(c).size()<4096,"compact valid state")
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
	print("MUNICIPAL812 checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
