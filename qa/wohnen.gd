extends SceneTree
const Coins=preload("res://coins810.gd")
# Run with a fresh XDG_DATA_HOME under /tmp. Visits use the regular E action.
var g
var failed=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok,note):
	checks+=1
	if not ok:
		failed+=1
		print("FAIL ",note,"  ",g.room," ",g.menu," ",g.story.words)
func has_choice(action):
	for opt in g.story.options:
		if opt[1]==action:return true
	return false
func visit(id):
	g.show_screen("")
	if not id in g.npcs:
		ck(false,"missing "+id)
		return
	g.a=g.npcs[id].p
	g._process(.01)
	ck(g.near==id,"nearest "+id)
	g.interact()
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
	var s=g.s
	ck(not s.house and not s.estate and g.npcs.haus.title=="Stadthaus","no property")
	ck(not g.inv.home_access(),"no remote storage")
	g.enter("haus")
	ck(g.room=="","cannot enter unowned town house")
	g.enter("hof")
	ck(g.room=="","cannot enter unowned farm")
	s.coins=250
	g.company.act("p:estate")
	g.company.act("p:hof")
	ck(not s.house and not s.estate and s.coins==250 and g.room=="","no back door through farm")
	visit("haus")
	ck(g.room=="" and not s.house and "Mira" in g.story.words and not has_choice("a:buy_house"),"no free house")
	g.story.act("a:buy_house")
	ck(not s.house and s.coins==250,"direct purchase refused")
	visit("taverne")
	s.coins=5
	visit("bed")
	ck(has_choice("a:sleep") and not "Theo" in g.story.words,"solo sleep")
	g.story.act("a:sleep")
	ck(s.coins==5 and not has_choice("walk:haus"),"no bed on credit")
	s.coins=6
	visit("innkeeper")
	var hour=s.hour
	g.story.act("a:sleep")
	ck(s.coins==0 and is_equal_approx(fposmod(s.hour-hour,24.),8.),"paid sleep")
	visit("leave")
	visit("gilde")
	ck(g.room=="gilde" and g.inv.home_access(),"guild storage")
	visit("depot")
	ck(g.menu=="loot86" and g.loot86.depot=="chest_items","depot marker")
	var test_item=g.inv.provisions
	g.inv.award(test_item)
	g.inv.transfer(test_item,"chest_items",true)
	ck(s.chest_items.get(test_item,0)==1,"item in guild storage")
	visit("leave")
	ck(not g.inv.home_access(),"no remote storage after visiting guild")
	s.talked=true
	s.mail=true
	visit("mira")
	g.story.turn_in(0)
	ck(0 in s.done and s.rank==0,"guild job")
	var price=g.atlas.HOUSE_PRICE
	var funds=price+Coins.ESTATE
	s.coins=price-1
	visit("haus")
	g.story.act("a:lease_offer")
	ck(not has_choice("a:buy_house") and "1 Kupfer" in g.story.words,"exact amount missing")
	g.story.act("a:buy_house")
	ck(s.coins==price-1 and not s.house,"insufficient funds")
	s.coins=funds
	visit("haus")
	g.story.act("a:lease_offer")
	ck(has_choice("a:buy_house"),"offer after first job")
	g.story.act("close")
	ck(s.coins==funds and not s.house,"can decline")
	g.a=g.START
	g.story.act("a:buy_house")
	ck(s.coins==funds and not s.house,"cannot buy remotely")
	visit("haus")
	g.story.act("a:lease_offer")
	g.story.act("a:buy_house")
	ck(s.house and not s.estate and s.coins==Coins.ESTATE and g.room=="haus","purchase and enter")
	g.story.act("a:buy_house")
	ck(s.coins==Coins.ESTATE,"single charge")
	var metal=s.metal
	visit("chest")
	ck(s.metal==metal and g.menu=="loot86","preview before transfer")
	g.hud.action("loot86:take:0")
	g.hud.action("loot86:take:0")
	ck(s.metal==metal+2 and g.loot86.depot=="chest_items","one time gift")
	g.story.act("a:depot")
	ck(g.menu=="pack" and g.closet.vault=="chest_items" and g.inv.home_access(),"chest access")
	g.inv.transfer(test_item,"chest_items",false)
	ck(g.inv.qty(test_item)==1 and test_item not in s.chest_items,"same stored item")
	visit("chest")
	ck(s.metal==metal+2 and g.menu=="loot86","no repeat gifts")
	visit("bed")
	g.story.act("a:sleep")
	ck(s.coins==Coins.ESTATE,"own bed")
	g.to_title()
	await g.begin(-1)
	ck(g.room=="haus" and g.s.house and g.inv.home_access(),"house persisted")
	visit("leave")
	ck(g.npcs.haus.title=="Dein Stadthaus","renamed")
	visit("haus")
	ck(g.room=="haus" and g.s.coins==Coins.ESTATE,"owner returns freely")
	g.company.act("p:estate")
	g.company.act("p:estate")
	ck(g.s.estate and g.s.house and g.s.coins==0,"buy farm once")
	g.company.act("p:hof")
	ck(g.room=="hof" and g.s.rank==0,"farm visit at rank F")
	g.to_title()
	await g.begin(-1)
	ck(g.room=="hof" and g.s.estate and g.s.house,"farm persisted")
	g.to_title()
	g.choose_slot(2)
	await g.begin(0)
	ck(not g.s.house and not g.s.estate and g.npcs.haus.title=="Stadthaus","clean other slot")
	print("Housing checks ",checks," failures ",failed)
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
