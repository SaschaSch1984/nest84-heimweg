extends SceneTree
var g
var passed=0
var failed=0
func ck(condition,label):
	if condition:passed+=1
	else:
		failed+=1
		print("FAIL ",label)
func _initialize():call_deferred("run")
func run():
	if not OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	# Fixture for later content. The new prologue is exercised by spur.gd and nav.gd.
	g.s.theo_found=true
	g.s.paw_step=3
	g.theo.visible=true
	g.s.house=true
	g.set_process(false)
	var s=g.s
	var a=g.inv
	var c=g.company
	var h=g.hud
	var t=g.clockwork
	var r=a.ringstart
	print("ITEMS ",a.ITEMS.size(),"   starter ",a.carried(),"/",a.capacity())
	ck(s.tempo==120 and s.day==1 and s.hour==9,"initial time")
	g._process(.05)
	ck(s.hour==9,"dialog paused")
	g.show_screen("")
	for pace in [30,60,120,240]:
		t.act("t:pace:"+str(pace))
		var start=s.hour
		t.tick(60.*pace/24.)
		ck(is_equal_approx(s.hour,start+1.),"hour at "+str(pace))
	for k in ["time","company","pack","pause","lives","chronicle","jobs","skills"]:
		h.action(k)
		g._process(.05)
		ck(s.hour==13.,"paused "+k)
	t.act("t:pace:120")
	t.act("t:wait:12")
	ck(s.day==2 and s.hour==1. and g.menu=="","wait midnight")
	s.hp=5
	t.rest(8.)
	ck(s.day==2 and s.hour==9 and s.hp==g.maxhp(),"sleep")
	ck(s.lina==0,"no accidental jump")
	s.lina=14
	s.lives.years=13
	ck(t.experienced()==20,"parallel 20/13")
	s.lives.years=72
	ck(t.experienced()==72,"parallel 20/72")
	s.lina=0
	s.lives.years=0
	ck(a.capacity()==16 and a.carried()<=16,"capacity")
	g.closet.open(2)
	a.ring(r+3,0)
	a.ring(r+3,0)
	ck(a.width(0)==2 and a.freeqty(r+3)==1,"2+2 refused")
	a.ring(r,0)
	ck(a.width(0)==3,"2+1")
	a.ring(r+5,9)
	a.ring(r,9)
	ck(a.width(9)==3 and s.rings[9].size()==1,"wide")
	h.action("i:clear")
	h.action("i:fill")
	h.action("i:fill")
	for j in 10:ck(a.width(j)==3 and s.rings[j].size()==3,"finger"+str(j))
	for j in 3:ck(a.worn(r+j)==10 and a.freeqty(r+j)==0 and a.have(r+j)==10,"qty")
	a.preset(0,true)
	h.action("i:clear")
	ck(a.freeqty(r)==10 and a.worn(r)==0,"clear")
	a.study()
	a.transfer(r,"box",true,true)
	ck(a.have(r)==10 and a.qty(r)==0 and a.boxused()==10,"deposit 10")
	a.transfer(r+1,"box",true)
	ck(a.boxused()==10,"capacity honored")
	a.preset(0,false)
	ck(a.width(0)==0,"missing ring in set refused")
	a.transfer(r,"box",false,true)
	a.preset(0,false)
	ck(a.worn(r)==10 and a.have(r)==10,"set recovered")
	a.transfer(r,"box",true,true)
	ck(a.worn(r)==a.have(r) and a.boxused()==0,"no worn item transfer")
	s.coins=3000
	s.metal=300
	var pid=a.find("pouch",1)
	a.equip(pid)
	ck(a.capacity()==41,"starter pouch")
	s.rose=1
	for i in range(1,8):
		var id=a.find("pack",i)
		a.award(id)
		a.equip(id)
		ck(a.capacity()==12+a.PACK[i]+25,"pack size "+str(i))
	for i in range(1,7):
		var id=a.find("pouch",i)
		a.award(id)
		a.equip(id)
		ck(a.capacity()==112+a.POUCH[i],"pouch size "+str(i))
	for k in a.SLOTS:
		if k in ["pack","pouch"]:continue
		var id=a.find(k,3)
		a.award(id)
		a.equip(id)
		ck(s.worn[k]==id and a.config()[k]==3,"gear "+k)
	ck(s.worn.size()==15,"full gear")
	h.action("i:helm")
	ck(a.config().head==0 and a.variant("head")==3,"hide helm")
	var cap=s.worn.head
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(cap)]].p
	a.modify(cap,"improve")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	a.modify(cap,"enchant",1)
	g.a=g.npcs[g.inv.work.OUTSIDE[1]].p
	a.modify(cap,"dye",2)
	ck(s.upgrades[cap]==1 and s.enchanted[cap]==1 and s.dyed[cap]==2,"custom")
	a.wear("head",100)
	ck(a.value(cap)==0,"wear")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(cap)]].p
	a.modify(cap,"repair")
	ck(a.value(cap)>0,"repair")
	for i in range(71):a.award(i)
	a.remove(s.worn.pouch)
	a.equip(a.find("pack",1))
	ck(a.capacity()>=a.carried() and a.variant("pack")==7,"no overflow pack")
	s.box_lv=29
	var meal=a.provisions
	a.award(meal,6)
	a.transfer(meal,"box",true,true)
	t.advance(24.)
	ck(s.box[meal]==5,"ordinary spoilage")
	s.box_lv=30
	t.advance(24.*4)
	ck(s.box[meal]==4,"preservation")
	s.box_lv=50
	t.advance(24.*8)
	ck(s.box[meal]==4,"freeze")
	s.box_lv=60
	a.send_ore()
	var old=s.reserve
	s.trade[2]=10
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(r+24)]].p
	a.craft(r+24)
	ck(s.metal==0 and s.reserve==old-1,"remote ingredients")
	a.send_ore()
	a.train(5000)
	ck(s.box_lv==100 and a.home_access(),"box master")
	for i in 3:
		g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
		c.act("p:hire:"+str(i))
		g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
		c.act("p:train:"+str(i))
		ck(s.mate_gear[i]==1,"ally gear "+str(i))
	g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
	ck(s.team.size()==2 and s.friends.size()==3 and c.followers.size()==2,"team")
	c.act("p:party:0")
	c.act("p:party:2")
	a.transfer(meal,"box",false)
	a.transfer(meal,"vault",true)
	ck(s.vault.get(meal,0)==1,"ally bag")
	g.a=g.npcs[g.inv.work.OUTSIDE[6]].p
	c.act("p:horse")
	g._process(.05)
	ck(c.riding and is_instance_valid(c.horse),"horse")
	c.act("p:tab:4")
	c.clan="Theos Bande"
	c.act("p:found")
	g.a=g.npcs.haus.p
	s.coins+=preload("res://coins810.gd").ESTATE
	c.act("p:estate")
	g.enter("hof")
	c.act("p:plant")
	c.act("p:hens")
	t.advance(48.)
	ck(s.crop==3 and s.eggs==4 and s.fund==12,"farm and clan")
	c.act("p:plant")
	c.act("p:cook")
	ck(s.harvest==5 and s.eggs==3 and a.have(meal+2)>0,"harvest")
	for room in ["hof","pocket"]:
		c.act("p:"+room)
		ck(g.room==room and "decor" in g.npcs and not c.riding,room+" entry")
		c.open(5)
		for j in 8:
			c.act("p:place:"+str(j))
			c.act("p:furn:"+str(1+j%6))
			ck(s.furniture[room].get(j,-1)==1+j%6,room+" furniture "+str(j))
			await process_frame
		g._process(.05)
		g.leave()
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.s.furniture.pocket.size()==8 and g.s.furniture.hof.size()==8,"room restore")
	ck(g.s.team==[1,2] and g.s.clan=="Theos Bande" and g.s.box_lv==100,"team restore")
	ck(g.inv.config().head==0 and g.inv.worn(r)==10 and g.inv.width(9)==3,"gear restore")
	ck(g.theo!=null and g.theo.visible and g.s.rank==0,"Theo at rank F")
	print("Equipment checks ",passed+failed," failures ",failed)
	# Let the final UI sound finish on the dummy audio driver before teardown.
	for player in g.soundbanks:player.stop()
	await create_timer(.24).timeout
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)

