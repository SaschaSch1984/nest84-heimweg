extends SceneTree
# Private user-data directory required. Full door, inn, save and key lifecycle.
var g
var failures:=0
var checks:=0
func _initialize():call_deferred("run")
func ck(ok,note):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",note," ",g.room," ",g.menu," ",g.story.words)
func visit(target):
	g.show_screen("")
	ck(target in g.npcs,"location "+target)
	if target not in g.npcs:return
	g.a=g.npcs[target].p
	g._process(.01)
	ck(g.near==target,"interaction "+target)
	g.interact()
func has_choice(id):
	for opt in g.story.options:
		if opt[1]==id:return true
	return false
func press(id):
	ck(g.menu=="dialog" and has_choice("a:"+id),"option "+id)
	for i in g.story.options.size():
		if g.story.options[i][1]=="a:"+id:
			g.hud.action("dialog:"+str(i))
			return
func reload():
	g.to_title()
	await g.begin(-1)
	g.optsound=false
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if not g.slots_empty():
		quit(2)
		return
	await g.begin(0)
	g.optsound=false
	var lease=g.atlas.lease
	var s=g.s
	ck(not s.house and not lease.renting() and not lease.bed(),"empty start")
	visit("haus")
	ck(has_choice("a:lease_tour") and not has_choice("a:lease_offer"),"tour before Mira")
	press("lease_tour")
	ck(g.room=="haus" and not lease.may_enter() and not g.inv.home_access(),"tour without key")
	ck(g.hound._select()==-1,"no free walk bonus on tour")
	g.loot86.house()
	ck(g.menu!="loot86","owner reward gated at source")
	visit("stove")
	ck(not has_choice("a:sleep") and s.pots==4,"no free potion")
	visit("bed")
	var hour=s.hour
	g.story.act("a:sleep")
	ck(not has_choice("a:sleep") and s.hour==hour,"no free rest on tour")
	visit("chest")
	ck(g.menu=="dialog" and not g.inv.home_access(),"no chest on tour")
	var old_books=g.saga.s.books
	g.saga.focus=3
	g.saga.act("saga:task")
	ck(g.saga.s.books==old_books,"no free reading bonus on tour")
	visit("haus")
	press("lease_tour")
	await reload()
	s=g.s
	ck(g.room=="" and not s.house,"tour doesn't persist a key")
	visit("taverne")
	s.coins=119
	visit("innkeeper")
	press("lease_bed")
	ck(not has_choice("a:lease_pay_bed") and "1 Kupfer" in g.story.words,"insufficient bed price")
	s.coins=120
	visit("innkeeper")
	press("lease_bed")
	press("lease_pay_bed")
	ck(s.coins==0 and s.lease816.bed_end==s.day+30,"prepaid bed")
	g.story.act("a:lease_pay_bed")
	ck(s.lease816.bed_end==s.day+30,"bed day not repeated")
	visit("bed")
	hour=s.hour
	press("sleep")
	ck(is_equal_approx(fposmod(s.hour-hour,24.),8.) and s.coins==0,"bed covered")
	await reload()
	s=g.s
	ck(lease.bed() and s.coins==0,"bed restored")
	g.clockwork.advance(30*24)
	ck(not lease.bed(),"bed expires")
	visit("leave")
	s.done.append(0)
	s.coins=1399
	visit("haus")
	press("lease_terms")
	press("lease_week")
	ck(not has_choice("a:lease_pay_7") and "1 Kupfer" in g.story.words,"exact rent shortfall")
	s.coins=10000
	visit("haus")
	press("lease_terms")
	press("lease_week")
	g.a=g.START
	g.story.act("a:lease_pay_7")
	ck(s.coins==10000 and not lease.renting(),"no remote payment")
	visit("haus")
	press("lease_terms")
	press("lease_week")
	g.saving=true
	press("lease_pay_7")
	g.saving=false
	ck(s.coins==10000 and not lease.renting() and s.lease816.bond==0,"failed save rolls back contract")
	visit("haus")
	press("lease_terms")
	press("lease_week")
	press("lease_pay_7")
	ck(s.coins==8600 and s.lease816.bond==700 and s.lease816.home_end==s.day+7 and not s.house,"rent and bond")
	g.story.act("a:lease_pay_7")
	ck(s.coins==8600 and s.lease816.home_end==s.day+7,"duplicate payment refused")
	press("lease_terms")
	press("lease_month")
	press("lease_pay_30")
	ck(s.coins==5600 and s.lease816.home_end==s.day+37 and s.lease816.bond==700,"one bond across terms")
	press("lease_enter")
	ck(g.room=="haus" and g.inv.home_access() and not s.house,"tenant access")
	ck(g.hound._select()==6,"house dog walk while renting")
	var coins=s.coins
	s.coins=1000000
	g.company.act("p:estate")
	ck(not s.estate and s.coins==1000000,"tenant cannot buy a farm")
	s.coins=coins
	visit("chest")
	ck(g.menu=="pack" and not "haus" in s.chests,"tenant storage without owner gift")
	var item=g.inv.provisions
	g.inv.award(item)
	g.inv.transfer(item,"chest_items",true)
	ck(s.chest_items.get(item,0)==1,"stored")
	await reload()
	s=g.s
	ck(g.room=="haus" and lease.renting() and g.inv.home_access() and not s.house,"tenant restored")
	g.clockwork.advance(24*365)
	ck(not lease.renting() and not s.house and not g.inv.home_access() and s.lease816.bond==0,"expiry inside")
	ck(s.coins==6300,"year skip refunds once")
	visit("bed")
	ck(not has_choice("a:sleep"),"expired bed blocked")
	await reload()
	s=g.s
	ck(g.room=="" and s.coins==6300,"no refund duplicate on reload")
	visit("gilde")
	visit("depot")
	ck(g.inv.home_access() and s.chest_items.get(item,0)==1,"depot retained")
	visit("leave")
	visit("haus")
	press("lease_terms")
	press("lease_month")
	press("lease_pay_30")
	ck(s.coins==2600,"new deposit")
	g.clockwork.advance(48)
	visit("haus")
	press("lease_cancel")
	press("lease_end")
	g.story.act("a:lease_end")
	ck(not lease.renting() and s.coins==6000 and not s.house,"cancel after two days, three days consumed")
	s.coins=480100
	visit("haus")
	press("lease_terms")
	press("lease_week")
	press("lease_pay_7")
	press("lease_offer")
	press("buy_house")
	ck(s.coins==0 and s.house and g.room=="haus" and not lease.renting() and s.lease816.bond==0,"buy credits future days and deposit")
	g.clockwork.advance(24*50)
	ck(s.house and s.coins==0 and g.inv.home_access(),"ownership persists")
	s.erase("lease816")
	await reload()
	s=g.s
	ck(s.house and g.room=="haus" and g.inv.home_access(),"existing owner retains key")
	s.house=false
	s.lease816={"v":1,"home_end":s.day+99999,"bond":700,"bed_end":"bad"}
	await reload()
	s=g.s
	ck(not lease.home_access() and g.room=="" and not lease.bed() and s.coins==0,"invalid lease cannot mint property or money")
	print("Lease816 checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
