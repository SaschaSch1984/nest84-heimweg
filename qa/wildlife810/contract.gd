extends SceneTree
# Cross-module protocol. Synthetic centrally accepted decisions, never a real inventory.
const W=preload("res://wildlife810/wildlife.gd")
const R=W.R
const T=W.T
const Book=T.Book
const SEED=814083
var w=W.new()
var checks=0
var failures=0
var serial=0
func ck(valid,label):
	checks+=1
	if not valid:
		failures+=1
		if failures<=24:printerr("FAIL ",label)
	return valid
func reset(period=4):
	ck(w.init_state({},{"wild_seed":SEED,"period":period}).ok,"init")
func reload_world(period):
	var save=w.export_state()
	var payload=var_to_bytes(save)
	ck(not payload.is_empty() and payload.size()<W.SOFT_BYTES,"size")
	w=W.new()
	var result=w.init_state(bytes_to_var(payload),{"wild_seed":SEED,"period":period})
	ck(result.ok and result.ignored==0,"restore")
	ck(w.export_state()==save,"stable save")
func spawn(base:String="hw001",cell:int=0,period:int=4,area:String="pass")->Dictionary:
	return {"placed":true,"base":base,"pack86":"%d/3/ordinary"%cell,"period":period,"biome":area,
		"p":Vector2(310.+cell%20,32.+cell%5),"wild_seed":SEED}
func event(a:Dictionary,data:Dictionary={})->Dictionary:
	serial+=1
	var d={"entity_id":a.entity_id,"encounter_id":a.encounter_id,"event_id":"ev%d"%serial,"confirmed":true,"sandbox":false}
	d.merge(data,true)
	return d
func lifetime():
	reset()
	var first=w.individualize(spawn())
	var other=w.individualize(spawn("hw001",1))
	ck(first.entity_id!=other.entity_id,"different identity")
	var empty=["","","","",""]
	var history=empty.duplicate()
	for i in 5:
		history.pop_front()
		history.append("iron")
		var form="hw001/iron" if i==4 else "hw001"
		var s=w.sync_food(event(first,{"form":form,"meals":history,"forage":"iron"}))
		ck(s.form==form and is_equal_approx(s.growth,(i+1)*.2),"gradient "+str(i))
		ck(s.scale==first.scale and w.describe(other.entity_id).form=="hw001","independence")
	ck(w.sync_food(event(other,{"form":"hw001/iron","meals":empty})).is_empty(),"no cosmetic cheat")
	var facts=w.field_notes(first.entity_id)
	ck(facts.progress.count==5 and facts.progress.required==5 and facts.progress.possible=="Eisenschleim" and facts.progress.food=="Eisen" and not facts.has("location"),"field notes")
	var earlier=event(first,{"hp_ratio":.75,"cause":"wildlife"})
	ck(not w.on_hit(earlier).is_empty(),"first impact")
	var injury=event(first,{"hp_ratio":.22,"cause":"wildlife"})
	ck(w.on_hit(injury).fracture,"broken")
	ck(w.on_hit(injury).is_empty(),"no duplicate hit")
	var plans=w.tick_wildlife(.25,{"player":Vector2(308,34),"period":4})
	ck(not plans.is_empty() and w.describe(first.entity_id).mode=="flee","flight")
	var damage=w.visual_state(first.entity_id)
	reload_world(4)
	var p=w.individualize(spawn())
	ck(p.mode=="flee" and p.remaining>0 and p.target!="","resume in flight")
	ck(w.on_hit(earlier).is_empty(),"older hit cannot roll back an injury after reload")
	ck(w.visual_state(p.entity_id)==damage,"exact restored appearance")
	var test=event(p,{"source":"free_feeding"})
	ck(w.sync_food(test).is_empty() and w.describe(p.entity_id).is_empty(),"quarantine")
	ck(w.care(event(p,{"action":"offer","food":"iron","day":1,"period":4})).is_empty(),"no trust")
	ck(w.on_defeat(event(p,{"cause":"player","outcome":"creature_down"})).is_empty(),"no test score")
	reload_world(4)
	ck(w.individualize(spawn()).is_empty(),"sandbox not rolled back by reload")
	w.advance_watch(5)
	ck(w.audit_state().stored==0,"expired rows cleared")
func rewards():
	reset()
	for j in 4:
		var a=w.individualize(spawn("hw001",j))
		var e=event(a,{"outcome":"creature_down","cause":["wildlife","player","companion","environment"][j]})
		w.sync_food(event(a,{"form":"hw001/iron","meals":["iron","iron","iron","iron","iron"]}))
		var report=w.on_defeat(e)
		ck(report.form=="hw001/iron" and report.base=="hw001" and not report.grants,"ground truth")
		ck(w.on_defeat(e).is_empty(),"defeat only once")
		ck(w.on_defeat(event(a,{"cause":"player","outcome":"creature_down"})).is_empty(),"new event cannot farm")
		if j in [0,3]:
			ck(w.yield_candidates(report).is_empty() and not report.review,"world has no rewards")
			continue
		ck(report.review,"pending")
		reload_world(4)
		ck(w.pending_reports().size()==1,"pending retained")
		var hint=w.yield_candidates(report)
		ck(hint.material_hint=="quartz" and hint.additional.is_empty() and not hint.grants,"never iron or extra")
		var stale=e.duplicate()
		stale.encounter_id="x"
		stale.credited=true
		ck(w.settle_defeat(stale).is_empty(),"cross-encounter mismatch")
		e.credited=j==1
		ck(w.settle_defeat(e).recorded==(j==1),"central decision")
		ck(w.settle_defeat(e).is_empty() and w.yield_candidates(report).is_empty(),"once")
		ck(w.pending_reports().is_empty(),"closed")
	ck(w.journal().records.hw001.count==1 and w.journal().forms==["hw001/iron"],"only affirmed player")
	reload_world(4)
	ck(w.journal().records.hw001.count==1,"hunt record durable")
func trust():
	reset()
	var first=""
	for j in 2:
		var period=4+j*4
		var e=spawn("hw001",j,period)
		var a=w.individualize(e)
		for n in 3:
			w.advance_watch(period+n)
			var meal=event(a,{"action":"offer","food":"iron","day":period/4,"period":period+n})
			var before=w.export_state()
			ck(w.preview_care(meal).trust==mini(100,35*(n+1)) and w.export_state()==before,"pure preview")
			var res=w.care(meal)
			ck(res.trust==mini(100,35*(n+1)) and res.tamed==(n==2),"trust")
			ck(w.care(meal).is_empty(),"no feeding loop")
			if n==0:
				reload_world(period)
				ck(w.individualize(e).trust==35,"reload during trust")
		var safe=event(a,{"safe_place":true})
		var swap=w.choose_follower(a.entity_id,safe)
		ck(swap.active==a.entity_id and swap.previous==first,"one slot")
		first=a.entity_id
		ck(w.accompany(Vector2(400.,80.)).active,"active ally")
		ck(w.tick_wildlife(.22,{"player":Vector2(405,80)}).any(func(d):return d.mode=="follow"),"follows")
		ck(w.on_defeat(event(a,{"outcome":"creature_down","cause":"player"})).is_empty(),"no ally rewards")
		ck(w.companions().size()==j+1,"safe waiting companion")
		reload_world(period+2)
		ck(w.companions().filter(func(d):return d.active).size()==1,"exactly one after reload")
		w.accompany(Vector2(400.,80.))
	ck(w.choose_follower("theo",{"event_id":"abc","confirmed":true,"sandbox":false,"safe_place":true}).is_empty(),"no Theo slot")
func rivals():
	reset()
	var a=w.individualize(spawn("hw041",6))
	var duel=event(a,{"outcome":"player_down","cause":"creature","rescued":true})
	ck(w.on_defeat(duel).is_empty(),"rescue/phoenix blocks rival")
	duel.rescued=false
	ck(w.on_defeat(duel).rank==1 and w.on_defeat(duel).is_empty(),"rival once")
	reload_world(4)
	ck(w.individualize(spawn("hw041",6)).rival,"reload rival")
	ck(w.rivals().size()==1 and w.rivals()[0].rival_rank==1,"rival list")
	w.clear_scene()
	w.advance_watch(6)
	ck(w.returning("hw041","pass",6)==[a.entity_id],"return by invitation")
	var other=spawn("hw026",8,6)
	other.returning_id=a.entity_id
	ck(w.individualize(other).is_empty(),"no substitution")
	var back=spawn("hw041",8,6)
	back.returning_id=a.entity_id
	var r=w.individualize(back)
	ck(r.entity_id==a.entity_id and r.encounter_id!=a.encounter_id and r.power_multiplier>1.,"rival identity")
	ck(w.on_hit(event(a,{"hp_ratio":0.1})).is_empty(),"stale encounter")
	ck(w.trail({"theo":true,"player":r.location+Vector2(3,0),"period":6}).get("entity_id")==r.entity_id,"Theo senses rival")
	var won=event(r,{"outcome":"creature_down","cause":"player","credited":true})
	w.on_defeat(won)
	ck(w.settle_defeat(won).recorded and w.journal().records.hw041.rivals==1,"revenge")
	reload_world(7)
	ck(w.returning("hw041","pass",7).is_empty(),"defeated rival retired")
func protected_and_validation():
	reset()
	for modifier in [{"placed":false},{"protected":true},{"p":Vector2.ZERO},{"room":"d3"},{"code":"quest"},{"p":Vector2.INF},{"wild_seed":-7},{"sandbox":true},{"lured":true},{"form":"hw002/iron"},{"base":"mondhain.frostwolf"},{"pack86":""},{"period":-1},{"form":false},{"id":"theo","base":"theo"}]:
		var d=spawn()
		d.merge(modifier,true)
		ck(w.individualize(d).is_empty(),"skip "+str(modifier))
	ck(w.audit_state().stored==0,"no rejected state")
	ck(not w.init_state({"v":2},{"wild_seed":8}).ok and w.export_state()=={},"never overwrite future save")
	reset()
	var a=w.individualize(spawn())
	var s=w.export_state()
	var raw=s.animals[a.entity_id]
	raw.remaining=NAN
	raw.meals=[{},null,Color.AQUA,["x"],NodePath("bad")]
	raw.arbitrary=Callable()
	raw.form="hw009"
	raw.morph="gold"
	raw.broken="yes"
	raw.trust=170
	raw.story="nera"
	s.animals.zz=42
	ck(w.init_state(s,{"wild_seed":SEED}).ignored==2,"bogus story and foreign row")
	raw.story=""
	ck(w.init_state(s,{"wild_seed":SEED}).ignored==1,"normalized")
	var good=w.export_state().animals[a.entity_id]
	ck(good.form=="hw001" and good.meals==["","","","",""] and not good.has("arbitrary") and not good.broken and good.remaining==0.,"safe values")
func cap():
	reset()
	var ids=[]
	for i in 24:
		var a=w.individualize(spawn(Book.id(i),i))
		ids.append(a.entity_id)
	ck(w.individualize(spawn("hw048",42)).is_empty(),"cap at 24")
	var start=Time.get_ticks_usec()
	for j in 250:
		w.apply_environment({"wetness":1.5 if j%2 else 0.,"mud":.2,"snow":.7 if j%2==0 else -.1,"lod":j%3,"night":j%3==0})
		var actions=w.tick_wildlife(.21,{"player":Vector2(311.,32.),"period":4,"time_s":j*.21})
		ck(actions.size()<=24,"no extra spawns")
		for id in ids:
			var v=w.visual_state(id)
			ck(v.lod==j%3 and is_equal_approx(v.wetness,1. if j%2 else 0.) and v.mud>=0. and v.snow>=0.,"weather")
	var ms=(Time.get_ticks_usec()-start)/250000.
	var stats=w.audit_state()
	print("Fixture 24 active, 250 ticks with weather and 24 reads each, mean ms=",snappedf(ms,.001)," bytes=",stats.bytes)
	w.clear_scene()
	w.advance_watch(5)
	ck(w.audit_state().stored<=24,"cleanup")
func pressure():
	reset()
	var first=w.individualize(spawn("hw041",1010))
	w.on_defeat(event(first,{"outcome":"player_down","cause":"creature","rescued":false}))
	w.detach(first.entity_id)
	var waiting=w.individualize(spawn("hw001",1011))
	var claim=event(waiting,{"outcome":"creature_down","cause":"player","credited":true})
	w.on_defeat(claim)
	var ref=w.individualize(spawn("hw001",1012))
	w.on_hit(event(ref,{"hp_ratio":.4}))
	w.detach(ref.entity_id)
	for n in 600:
		var row=w.individualize(spawn("hw001",n))
		if not ck(not row.is_empty(),"roaming capacity"):return
		w.detach(row.entity_id)
	var stats=w.audit_state()
	ck(stats.ok and stats.stored>=256 and stats.stored<270 and stats.active==0,"transient cap")
	print("Wildlife810 roaming rows=",stats.stored," bytes=",stats.bytes)
	reload_world(4)
	ck(w.describe(ref.entity_id).scar,"injury kept under pressure")
	w.advance_watch(6)
	ck(w.describe(ref.entity_id).is_empty() and w.describe(first.entity_id).rival and w.pending_reports().size()==1,"only durable or pending")
	ck(w.settle_defeat(claim).recorded,"pending settled after two watches")
	ck(w.audit_state().stored==1,"only rival left")
func traits():
	var counts={"strong":0,"young":0,"giant":0,"ancient":0,"legendary":0,"two_heads":0,"dark":0,"albino":0,"gold":0}
	var impossible=0
	for n in [0,9,10,99,100,999,1000,4999,5000,9999,10000,10499,10500,80099,80100,99999,100000,100099,100100,999999]:
		var f=T.classify("hw041",n,n,n,n,n)
		ck(f.strong==(n<100000) and f.ancient==(n<100) and f.young==(n>=100 and n<80100) and f.giant==(n>=80100 and n<100100),"size tickets")
		ck(f.legendary==(n<10) and f.two_heads==(n<1000) and not T.classify("hw001",n,n,n,n,n).two_heads,"anatomy and status")
		ck(f.morph==("albino" if n<5000 else ("dark" if n<10000 else ("gold" if n<10500 else "normal"))),"color tickets")
	for i in 100000:
		var d=T.draw("hw041",hash("wildlife810/traits/"+R.identifier(SEED,i,"0/3/ordinary","hw041")))
		for flag in ["strong","young","giant","ancient","legendary","two_heads"]:
			if d[flag]:counts[flag]+=1
		if d.morph!="normal":counts[d.morph]+=1
		if int(d.young)+int(d.giant)+int(d.ancient)>1:impossible+=1
	ck(impossible==0 and counts.gold>0 and counts.two_heads>0,"disjoint variants")
	print("Distribution audit n=100000 ",counts)
	seed(428)
	var expected=randi()
	seed(428)
	T.draw("hw041",42)
	ck(expected==randi(),"RNG independent")
func _initialize():
	protected_and_validation()
	lifetime()
	rewards()
	trust()
	rivals()
	cap()
	pressure()
	traits()
	print("Wildlife contract checks=",checks," failures=",failures)
	quit(1 if failures else 0)
