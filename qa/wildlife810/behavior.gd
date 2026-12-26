extends SceneTree
# Standalone tests. No scene, saved games, inventory or live profile.
const AI=preload("res://wildlife810/behavior.gd")
const Traits=preload("res://wildlife810/traits.gd")
const Record=preload("res://wildlife810/record.gd")
const W=preload("res://wild86.gd")
const X=Vector2.RIGHT
const Y=Vector2.DOWN
const O=Vector2(314,215)
var checks=0
var bad=0

func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		if bad<=25:printerr("FAIL ",msg)

func animal(base:String,loc:Vector2,extra:Dictionary={})->Dictionary:
	var unit={"base":base,"form":base,"seed":120,"location":loc,"home":loc,"hp_ratio":1.,
		"period":17,"origin":"test-17","mode":"rest","target":"","group":"","remaining":0.,
		"biome":"wald","tamed":false,"active":false,"young":false,"sandbox":false}
	unit.merge(extra,true)
	return unit

func action(result:Array,key:String)->Dictionary:
	for r in result:
		if r.entity_id==key:return r
	return {}

func test_hunt():
	var ai=AI.new()
	var a={"c":animal("hw041",O+Y*4),"h":animal("hw026",O+X*11),"a":animal("wolf",O,{"strong":true})}
	var copy=a.duplicate(true)
	var preview=ai.plan("a",a,{})
	ck(a==copy,"preview is read-only")
	ck(preview==ai.plan("a",a,{}) and preview.mode=="hunt" and preview.target=="h","consistent hunt")
	var now=ai.tick(.01,a,{})
	ck(action(now,"a")==preview,"initial plan and tick agree")
	ck(a.c.group=="a" and a.c.target=="h" and a.a.group=="a","wolf pack targets same hare")
	ck(action(now,"a").to.x>O.x and action(now,"a").to.y==O.y,"leader direct pursuit")
	ck(action(now,"c").to.distance_to(a.c.location)<=1.71 and action(now,"c").to.y!=O.y+4,"wing flanks")
	ck(a.h.mode=="flee" and action(now,"h").to.x>a.h.location.x,"hare escapes predators")
	ck(ai.tick(.1,a,{}).is_empty(),"fixed rate")
	for id in a:
		for k in copy[id]:
			if k in ["target","group","remaining","mode"]:continue
			ck(a[id][k]==copy[id][k],"no gameplay side effects "+k)
	a.h.location=O+X
	var strike=action(ai.tick(.11,a,{}),"a")
	ck(strike.action=="attack" and strike.cause=="wildlife" and strike.target=="h","attack request without damage")
	ck(a.h.hp_ratio==1. and strike.origin=="test-17" and strike.period==17,"encounter preserved")
	var saved=a.duplicate(true)
	var reloaded=AI.new()
	ck(action(reloaded.tick(.21,saved,{}),"a").action=="wait","attack interval survives save")
	ck(action(reloaded.tick(8.,saved,{}),"a").action=="attack","no multi-hit burst after stall")
	var prey={"h":animal("hw038",O+X*11),"a":animal("wolf",O)}
	ck(ai.plan("a",prey,{}).mode!="hunt","solo wolf avoids large game")
	prey.b=animal("wolf",O+Y)
	ck(ai.plan("a",prey,{}).mode=="hunt","pack chases deer")
	prey.a.wound=.8
	var escaped=ai.plan("a",prey,{"threats":{"a":"player"},"player":O-X})
	ck(escaped.mode=="flee" and escaped.to.x>O.x,"injured wolf runs from hit source")
	var family={"kid":animal("hw029",O+X*3,{"young":true}),"sow":animal("hw029",O),"wolf":animal("wolf",O+X*9)}
	var response=ai.tick(.21,family,{})
	ck(family.sow.mode=="guard" and family.sow.target=="wolf","adult defends young")
	ck(family.kid.mode=="flee" and action(response,"kid").to.x<family.kid.location.x,"young seeks safety")
	family.erase("wolf")
	ck(action(ai.tick(.21,family,{}),"kid").mode=="flee","retain flight briefly")
	ck(action(ai.tick(2.5,family,{}),"kid").mode=="follow" and family.kid.target=="sow","family reunites")
	ck(ai.plan("sow",family,{"player":O+X*5}).mode=="guard","close approach to young provokes guard")
	var alone={"kid":family.kid}
	ck(ai.plan("kid",alone,{}).mode=="rest","no invented parent or spawn")

func test_territory():
	var ai=AI.new()
	var a={"ear":animal("hw026",O+X*8),"fang":animal("wolf",O),"wing":animal("hw048",O-X*7)}
	var out=ai.tick(.25,a,{})
	ck(a.fang.mode=="flee" and a.ear.mode=="flee" and a.fang.target=="wing","dragon interrupts hunt")
	ck(a.wing.mode=="patrol" and action(out,"wing").target=="fang","real dragon claims territory")
	a.wing.location=O-X*60
	ck(ai.plan("wing",a,{}).to.x>a.wing.location.x,"dragon returns to territory")
	var legend={"king":animal("hw050",O,{"legendary":true})}
	var one=ai.plan("king",legend,{"time_s":1.})
	var two=ai.plan("king",legend,{"time_s":9.})
	ck(one.mode=="roam" and not one.to.is_equal_approx(two.to),"roaming legend follows time")
	ck(ai.plan("king",legend,{"player":O+X*5}).mode=="challenge","defend dragon territory")
	var gob={"fire":animal("hw051",O,{"ancient":true}),"scout":animal("hw054",O+X),"worker":animal("goblin",O+X*3)}
	out=ai.tick(.25,gob,{})
	ck(gob.scout.mode=="patrol" and gob.worker.mode=="forage","goblin roles")
	ck(action(out,"fire").action=="camp" and action(out,"fire").site==O,"one camp intent for leader")
	ck(gob.scout.group=="fire" and gob.worker.group=="fire","camp membership")
	var reversed={"worker":gob.worker,"scout":gob.scout,"fire":gob.fire}
	ck(ai.plan("worker",reversed,{})==ai.plan("worker",gob,{}),"membership independent of insertion")
	var rival={"old":animal("hw046",O,{"rival":true})}
	ck(ai.plan("old",rival,{"player":O+X*11}).mode=="challenge","rival recognizes player")

func test_food():
	var ai=AI.new()
	var a={"ta":animal("hw001",O,{"food":"iron","biome":"schlund"}),"tb":animal("hw001",O+X*42)}
	var c={"resources":[{"p":O+X*3,"food":"iron","id":"vein"},{"p":O+Y,"food":"frost"}]}
	var out=ai.tick(.25,a,c)
	ck(action(out,"ta").action=="move" and action(out,"ta").resource=="vein","seeks matching mineral")
	ck(not action(out,"tb").has("resource"),"distant slime independent")
	a.ta.location+=X*2.
	ck(not ai.plan("ta",a,{"resources":c.resources,"feed_cd":{"ta":3.}}).has("resource"),"central feed cooldown")
	out=ai.tick(.25,a,c)
	var bite=action(out,"ta")
	ck(bite.action=="meal" and bite.food=="iron" and bite.remaining==32.,"propose diet only on site")
	ck(not a.ta.has("meals") and a.ta.form=="hw001","01 owns actual meal and adaptation")
	ck(ai.plan("ta",a,c).action=="wait","no repeat each frame")
	ck(action(ai.tick(31.,a,c),"ta").action=="wait","cooldown")
	ck(action(ai.tick(1.1,a,c),"ta").action=="meal","meal interval")
	var early={"ta":animal("hw001",O+X*3)}
	ck(ai.plan("ta",early,{"resources":[c.resources[0]]}).action!="meal","no iron in forest")
	c.resources[0].available=false
	ck(not ai.plan("ta",a,c).has("resource"),"respect depleted source")
	var fake=animal("hw001",O,{"sandbox":true})
	ck(ai.plan("ta",{"ta":fake},c).is_empty(),"test isolation")

func test_follower():
	var ai=AI.new()
	var a={"theo":animal("theo",O),"funkel":animal("funkel",O),"pet":animal("hw028",O,{"tamed":true,"active":true}),
		"sleep":animal("wolf",O+Y,{"tamed":true}),"hostile":animal("hw042",O+X)}
	var c={"player":O+X*7,"attacker":"hostile"}
	var out=ai.tick(.2,a,c)
	ck(out.size()==2 and action(out,"pet").action=="attack" and action(out,"pet").cause=="companion","one defender")
	ck(a.theo.mode=="rest" and a.funkel.mode=="rest" and a.sleep.mode=="rest","no story/bench updates")
	c.attacker="theo"
	var follow=ai.plan("pet",a,c)
	ck(follow.mode=="follow" and follow.to.x>O.x and follow.target=="player","no attacks on Theo")
	c.attacker="hostile"
	a.pet.young=true
	ck(ai.plan("pet",a,c).mode=="follow","young tamed animal keeps safe")
	a.pet.young=false
	c.player=O-X*18
	ck(ai.plan("pet",a,c).mode=="follow","no chase beyond tether")
	c.player=Vector2.ZERO
	ck(ai.plan("pet",a,c).mode=="rest","safe player zone")

func test_guards():
	var ai=AI.new()
	var a={"w":animal("wolf",O),"h":animal("hw026",O+X*9)}
	var c={"busy":{"w":true}}
	ck(ai.plan("w",a,c).is_empty(),"01 has priority over plan")
	for flag in ["indoors","paused","sandbox"]:
		c={}
		c[flag]=true
		ck(ai.tick(.2,a,c).is_empty(),"protected "+flag)
	for p in [Vector2(1,1),Vector2(-12,73),Vector2(180,-83),Vector2(1500,100),Vector2.INF]:
		a.w.location=p
		ck(ai.plan("w",a,{}).is_empty(),"protected area or invalid position")
	a.w.location=O
	for field in ["lured","protected","sandbox","code","hp_ratio"]:
		a.h[field]=({"code":"quest","hp_ratio":0.}).get(field,true)
		var guarded=ai.tick(.24,a,{})
		ck(guarded.size()==1 and guarded[0].target!="h","no interaction with protected "+field)
		if field=="hp_ratio":a.h.hp_ratio=1.
		else:a.h.erase(field)
	var barrier=func(p):return p.x<O.x+.45 or p.x>O.x+.85
	var alternate=ai.plan("w",a,{"passable":barrier})
	ck(alternate.to.x<O.x+.45,"avoid wall")
	a.h.location=O+X*1.25
	ck(ai.plan("w",a,{"passable":barrier}).action!="attack","no strike through a wall")
	ck(ai.plan("w",a,{"safe":func(p):return p.x>O.x+.5}).target!="h","respect extra safe areas")
	ck(ai.tick(-1.,a,{}).is_empty() and ai.tick(NAN,a,{}).is_empty(),"invalid clock")
	var edge={"b":animal("hw026",Vector2(106.5,0)),"f":animal("hw028",Vector2(112,0))}
	ck(ai.plan("b",edge,{}).to.x>=106.,"no fleeing into settlement")

func test_restore_and_preview():
	var ai=AI.new()
	var rabbit=Record.fresh(10209,22,"7/5/ordinary","hw026","wiese")
	var wolf=Record.fresh(10209,22,"8/5/ordinary","wolf","wiese")
	Record.place(rabbit,O)
	Record.place(wolf,O-X*7)
	wolf.young=false  # Companion to this test is an adult predator.
	var animals={rabbit.entity_id:rabbit,wolf.entity_id:wolf}
	ai.tick(.05,animals,{})
	ck(rabbit.mode=="flee" and rabbit.target==wolf.entity_id,"real record in flight")
	var body=bytes_to_var(var_to_bytes(Record.dump(rabbit)))
	var restored=Record.revive(rabbit.entity_id,body,10209,false)
	ck(restored.mode=="flee" and restored.target==wolf.entity_id and restored.remaining>1.,"flight serialization")
	# 01 supplies actual world positions after loading.
	Record.place(restored,O)
	var next=AI.new()
	var survivors={restored.entity_id:restored}
	var delayed=action(next.tick(.25,survivors,{}),restored.entity_id)
	ck(delayed.mode=="flee" and delayed.remaining<rabbit.remaining and delayed.target=="","flight persists after disappearing predator")
	var nera=Record.story_dragon(10209)
	Record.place(nera,O-X)
	nera.active=true
	var brood={nera.entity_id:nera,rabbit.entity_id:restored}
	restored.mode="rest"
	restored.remaining=0.
	var c={"player":O-X*4}
	var plans=next.tick(.25,brood,c)
	ck(action(plans,nera.entity_id).mode=="follow" and action(plans,restored.entity_id).mode!="flee","Nera follows without frightening wildlife")
	Record.mature(nera)
	ck(next.plan(restored.entity_id,brood,c).mode!="flee","tamed adult never treated as hostile dragon")
	var outing={"o":animal("hw100",O)}
	c={"sightings":{"orun":{"entity_id":"o","encounter_id":"test-17"}}}
	ck(ai.plan("o",outing,c).mode=="roam","named boss roams during matching sighting")
	c.sightings.orun.encounter_id="unrelated"
	ck(ai.plan("o",outing,c).mode!="roam","no stale sighting")
	var wander={"w":animal("wolf",O),"h":animal("hw026",O-X*90)}
	var prediction=ai.plan("w",wander,{"positions":{"h":O+X*6}})
	ck(prediction.mode=="hunt" and wander.h.location==O-X*90,"preview positions stay local")
	wander.h.outcome="wildlife"
	ck(ai.plan("w",wander,{"positions":{"h":O+X*6}}).mode!="hunt","ignore defeated targets")
	var deer={"w":animal("wolf",O),"k":animal("wolf",O+Y,{"young":true}),"d":animal("hw038",O+X*8)}
	ck(ai.plan("w",deer,{}).mode!="hunt","young wolves do not enable large game")
	var calf={"doe":animal("hw038",O),"kid":animal("hw038",O+X,{"young":true}),"fox":animal("hw028",O+2*X)}
	ck(ai.plan("doe",calf,{}).mode=="guard","doe protects fawn before flight")

func test_facade():
	var facade=load("res://wildlife810/wildlife.gd")
	var layer=facade.new()
	var state={"wild_seed":7891341,"period":8}
	ck(layer.init_state({},state).ok,"fresh state")
	var wolf={"base":"wolf","p":Vector2(300,220),"period":8,"pack86":"6/4/ordinary","placed":true}
	var hare={"base":"hw026","p":Vector2(301,221),"period":8,"pack86":"7/4/ordinary","placed":true}
	var w=layer.individualize(wolf)
	var h=layer.individualize(hare)
	ck(not w.young,"adult fixture")
	var plans=layer.tick_wildlife(.25,{})
	ck(action(plans,w.entity_id).action=="attack" and layer.describe(w.entity_id).mode=="hunt","hunt via public facade")
	ck(layer.describe(h.entity_id).mode=="flee","flight via public facade")
	var stored=bytes_to_var(var_to_bytes(layer.export_state()))
	var layer2=facade.new()
	ck(layer2.init_state(stored,state).ok,"restore state")
	var restored=layer2.individualize(hare)
	ck(restored.mode=="flee" and restored.target==w.entity_id,"restore flight via public facade")
	ck(action(layer2.tick_wildlife(.25,{}),h.entity_id).mode=="flee","continue after reload")

func test_budget():
	var ai=AI.new()
	var a={}
	var c={"player":O,"resources":[]}
	for i in 64:c.resources.append({"p":O+Y*float(i),"food":"moss"})
	for j in W.CAP:
		var s=["hw001","wolf","hw026","hw051","hw054","hw048","hw037","hw049"][j%8]
		a["p"+str(j)]=animal(s,O+Vector2.from_angle(j*2.39)*(j+1)*1.6,{"seed":j})
	var initial=a.duplicate(true)
	var before=Time.get_ticks_usec()
	var count=0
	for j in 128:
		var results=ai.tick(.21,a,c)
		count+=results.size()
		for event in results:
			ck(event.mode in Traits.MODES and event.to.is_finite(),"known, finite action")
			ck(event.entity_id in a and (event.target in ["","player"] or event.target in a),"only existing entities")
			if event.action=="attack":ck(event.target in a and event.cause=="wildlife","no auto-hit on player")
	var elapsed=Time.get_ticks_usec()-before
	ck(count==128*24 and a.size()==initial.size(),"24 unchanged wild slots")
	print("Wildlife behavior 24 x 128, resources 64, mean µs including assertions ",elapsed/128.)
	a["friend"]=animal("hw028",O+X*4,{"tamed":true,"active":true})
	ck(ai.tick(.2,a,c).size()==25,"24 and separate pet")
	a["overflow"]=animal("wolf",O+X*5)
	ck(ai.tick(.2,a,c).is_empty(),"reject invalid population")

func _initialize():
	test_hunt()
	test_territory()
	test_food()
	test_follower()
	test_guards()
	test_restore_and_preview()
	test_facade()
	test_budget()
	print("Wildlife behavior checks=",checks," failures=",bad)
	quit(1 if bad else 0)
