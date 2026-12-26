extends SceneTree
const Forge=preload("res://forge810/forge.gd")
const Gear=preload("res://gear.gd")
const KEY="hw1_sword_0_0"
const PARTS={"blade":"mithril","grip":"dragonleather","pommel":"ruby"}
var a=Gear.new()
var ar=a.arsenal
var f=Forge.new()
var checks=0
var failed=0
func ck(verdict,msg):
	checks+=1
	if not verdict:
		if failed<15:printerr("FAIL ",msg)
		failed+=1
	return verdict

func ctx():
	return {"arsenal":ar,"coins":100000,"ore":99,"trade":[10,10,10,10,10,10],"revision":1,
		"stock":{"mithril":2,"dragonleather":1,"ruby":1},"owned":{}}

func economy():
	var c=ctx()
	ck(f.init_state({},c).ok,"empty state")
	var original=c.duplicate(true)
	var start=f.export_state()
	var req={"key":KEY,"parts":PARTS,"name":"Nachtzorn","mark":"S · 84"}
	var p=f.preview_recipe(req)
	if not ck(p.ok,str(p.errors)):return
	print("Südtor ",p.costs," ",p.quality_name," ",p.stats)
	ck(p.costs.used==c.stock and p.costs.stock==c.stock and p.costs.coins==192 and p.costs.ore==5,"price")
	ck(p.quality==4 and p.required==9 and p.visual.parts.size()==3,"skill / parts")
	ck(p==f.plan_craft(req) and c==original and start==f.export_state(),"preview purity")
	var m=p.duplicate(true)
	m.costs.coins=0
	ck(not f.stage_transaction(m,start,c).ok,"forged quote")
	var poor=c.duplicate(true)
	poor.stock.mithril=1
	ck(not f.stage_transaction(p,start,poor).ok,"missing rare")
	poor=c.duplicate(true)
	poor.revision+=1
	ck(not f.stage_transaction(p,start,poor).ok,"concurrent change")
	poor=c.duplicate(true)
	poor.max_bytes=32
	ck(not f.stage_transaction(p,start,poor).ok,"save budget")
	var issued=f.stage_transaction(p,start,c)
	if not ck(issued.ok,str(issued.errors)):return
	var s=bytes_to_var(var_to_bytes(issued.next_state))
	var iid=p.instance_id
	ck(not f.stage_transaction(p,s,c).ok and f.export_state()==start,"no replay")
	c.owned[KEY]={"hp":62,"worn":true,"level":30,"path":1,"bound":true,"unlocked":true,"runes":[0,1],"rune_color":"ff8759","enchant":1,"owner":"hero","memories":{"visits":6}}
	c.stock={"gold":1}
	ck(f.init_state(s,c).ok and f.instance_for(KEY)==iid and f.key_for(iid)==KEY,"round trip")
	var copy=f.export_state()
	copy.instances.clear()
	ck(f.export_state()==s,"state isolated")
	var vis=f.visual_state(iid)
	ck(vis.hp==62 and vis.name=="Nachtzorn" and vis.rune_color=="ff8759" and vis.stage==3 and vis.mark=="S · 84","metadata")
	ck(f.equipment_effects(iid).active,"worn")
	ck(not f.plan_craft(req).ok,"second item refused")
	var rename=f.plan_craft({"key":KEY,"instance_id":iid,"name":"Nachtzorn II"})
	ck(rename.ok and rename.record.parts==PARTS and rename.record.paid==s.instances[KEY].paid and rename.costs.used.is_empty(),"rename keeps components")
	var re=f.current_request(KEY)
	re.parts.guard="gold"
	var r=f.plan_craft(re)
	ck(r.ok and r.action=="reforge" and r.costs.used=={"gold":1} and r.instance_id==iid,"reforge difference "+str(r.errors)+str(r.costs))
	var b=f.stage_transaction(r,s,c)
	if not ck(b.ok,str(b.errors)):return
	s=b.next_state
	ck(s.instances.size()==1 and s.instances[KEY].name=="Nachtzorn" and s.instances[KEY].id==iid,"stable identity")
	ck(f.init_state(s,c).ok and not f.plan_craft(f.current_request(KEY)).ok,"no reroll")
	var e={"hit_id":"frame.32","instance_id":iid,"confirmed":true,"previous_level":29}
	ck(f.on_hit({}).is_empty() and f.on_hit(e).evolved and f.on_hit(e).is_empty(),"hit once")
	for i in 6:ck(f.stage_for(Forge.STAGES[i])==i,"bond")
	for i in 24:
		var w=f.apply_environment({"wetness":i*0.1,"snow":-1,"mud":0.5,"lod":i/5,"indoor":i==23})
		ck(w.snow==0 and w.mud==(0.0 if i==23 else .5) and w.lod<=2 and w.wetness<=1 and f.visual_state(iid).environment==w,"weather")
	var salvage={"instance_id":iid}
	ck(not f.plan_salvage(salvage).ok,"bound and worn")
	for flag in ["bound","lent","worn","protected","quest","irreplaceable","heirloom","stand","sealed","stored_items","path","location","owner"]:
		var x=c.duplicate(true)
		var data={}
		data[flag]=1 if flag in ["path","stored_items"] else ("other" if flag in ["location","owner"] else true)
		x.owned[KEY]=data
		ck(f.init_state(s,x).ok and not f.plan_salvage(salvage).ok and f.instance_for(KEY)==iid,"protection "+flag)
	c.owned[KEY]={}
	ck(f.init_state(s,c).ok,"unequip")
	var melt=f.plan_salvage(salvage)
	ck(melt.ok and melt.returns=={"mithril":1},"half floor")
	ck(not f.stage_transaction(melt,s,c).ok,"mandatory confirmation")
	var done=f.stage_transaction(melt,s,c,true)
	ck(done.ok and done.next_state.instances.is_empty() and not f.stage_transaction(melt,done.next_state,c,true).ok,"consume once")
	var old=f.current_request(KEY)
	old.parts.blade="iron"
	var changed=f.stage_transaction(f.plan_craft(old),s,c)
	if ck(changed.ok and f.init_state(changed.next_state,c).ok,"replace blade"):
		ck(f.plan_salvage(salvage).returns=={"iron":1},"no recycling previous blade")
	for bad in [null,1,{},{"key":KEY,"parts":{"pommel":"iron"}},{"key":KEY,"parts":{"blade":"ruby"}},{"key":"user/mondhain.winterzahn"}]:
		ck(not f.plan_craft(bad).ok,"invalid request")
	for field in ["id","quality","name","mark","skin","paid","heirloom","parts"]:
		var bad=s.duplicate(true)
		bad.instances[KEY][field]=RefCounted.new()
		ck(not f.init_state(bad,c).ok and f.export_state()==null,"unsafe "+field)
	var corrupt=s.duplicate(true)
	corrupt.instances[KEY].paid.blade=999
	ck(not f.init_state(corrupt,c).ok,"material proof")
	corrupt=s.duplicate(true)
	corrupt.instances[KEY+"@mithril"]=corrupt.instances[KEY].duplicate(true)
	ck(not f.init_state(corrupt,c).ok,"duplicate ID")
	for data in [{"hp":null},{"bound":"false"},{"worn":0},{"level":[]},{"alias":RefCounted.new()}]:
		var broken=ctx()
		broken.owned[KEY]=data
		ck(not f.init_state(s,broken).ok and f.export_state()==null and not f.plan_salvage(salvage).ok,"invalid snapshot")
	for bad in [1,["name"],{"v":2,"rev":0,"instances":{},"phoenix_day":-1}]:
		ck(not f.init_state(bad,c).ok and f.export_state()==null,"corrupt save")
	c=ctx()
	c.stock={}
	f.init_state(null,c)
	for part in [{"blade":"wood"},{"blade":"iron"},{"guard":"gold"},{"pommel":"ruby"},{"blade":"mithril"}]:
		var mat=part.values()[0]
		var tier=int(f.material(mat).tier)
		var request={"key":KEY,"parts":part}
		var quote=f.plan_craft(request)
		ck(quote.ok==(tier<2) and quote.confirm==(tier==2),"tier "+mat)
		request.buy_tier2=true
		quote=f.plan_craft(request)
		ck(quote.ok==(tier<=2) and (mat in quote.costs.missing)==(tier>=3),"confirmation "+mat)
	var legacy={"key":"hw2_legacy_0","parts":{"blade":"iron"}}
	ck(not f.plan_craft(legacy).ok,"legacy without blueprint")
	c.originals=["hw2_legacy_0"]
	f.init_state({},c)
	ck(f.plan_craft(legacy).ok,"legacy blueprint present")
	var variant=KEY+"@mithril"
	f.init_state({},ctx())
	ck(f.current_request(variant).parts=={"blade":"mithril"},"fixed component")
	ck(not f.plan_craft({"key":variant,"parts":{"blade":"iron"}}).ok,"avoid variant substitution")
	for n in ["A\nB","\u202eWerk","x".repeat(33)," Wald"]:
		ck(not f.plan_craft({"key":KEY,"parts":PARTS,"name":n}).ok,"invalid name")
	var x=ctx()
	x.owned[KEY]={"worn":true,"hp":100,"unlocked":true}
	x.owned[variant]={"black_rose":true,"unlocked":true}
	f.init_state({},x)
	var cosmetic=f.current_request(KEY)
	cosmetic.skin=variant
	var coat=f.stage_transaction(f.plan_craft(cosmetic),{},x)
	if ck(coat.ok and f.init_state(coat.next_state,x).ok,"cosmetics"):
		var v=f.visual_state(f.instance_for(KEY))
		ck(v.skin_active and v.item.key==variant and v.key==KEY and f.set_effects().rose.count==0,"appearance only")
		x.owned.erase(variant)
		ck(f.init_state(coat.next_state,x).ok and not f.visual_state(f.instance_for(KEY)).skin_active,"lost cosmetic origin")
		ck(not f.plan_salvage({"instance_id":f.instance_for(KEY)}).ok,"no paid proof")

func accounts():
	var c=ctx()
	# Multiple slots consume the same material. Round the total down once.
	c.stock={"mithril":3}
	f.init_state({},c)
	var quote=f.plan_craft({"key":KEY,"parts":{"blade":"mithril","guard":"mithril"}})
	ck(quote.ok and quote.costs.stock=={"mithril":3} and quote.costs.used==quote.costs.stock,"two uses of the same stock")
	var create=f.stage_transaction(quote,{},c)
	if not ck(create.ok,"same metal, separate components"):return
	c.owned[KEY]={"hp":100}
	ck(f.init_state(create.next_state,c).ok and f.plan_salvage({"instance_id":quote.instance_id}).returns=={"mithril":1},"floor by material")
	var key=KEY+"@mithril"
	c.owned[key]={"hp":100}
	ck(f.init_state(create.next_state,c).ok and f.instance_for(key)!=quote.instance_id,"independent material variants")
	var old=f.current_request(key)
	old.name="Altbestand"
	var named=f.plan_craft(old)
	ck(named.ok and named.record.paid.is_empty() and named.costs.used.is_empty() and named.stats.value==f.describe(key).value,"no double counting fixed blade")
	var adopted=f.stage_transaction(named,create.next_state,c)
	if not ck(adopted.ok and f.init_state(adopted.next_state,c).ok,"customize old variant"):return
	ck(not f.plan_salvage({"instance_id":f.instance_for(key)}).ok,"no recovery from legacy blade")
	c.owned[key].location="depot"
	ck(f.init_state(adopted.next_state,c).ok and f.instance_for(key)==named.instance_id,"depot identity")
	var deported=f.current_request(key)
	deported.name="Im Lager"
	ck(not f.plan_craft(deported).ok,"no remote reforge")
	c.owned.erase(key)
	ck(f.init_state(adopted.next_state,c).ok and not f.plan_craft({"key":key}).ok,"no remint on missing holder")
	c=ctx()
	c.stock={"iron":1}
	var mixed={"key":KEY,"parts":{"blade":"iron","guard":"iron"}}
	f.init_state({},c)
	var split=f.plan_craft(mixed)
	ck(split.ok and split.costs.stock=={"iron":1} and split.costs.buy=={"iron":2},"consume first then buy")
	c.stock={}
	c.coins=0
	c.ore=0
	c.trade.fill(0)
	c.can_receive=false
	f.init_state({},c)
	ck(f.plan_craft({"key":KEY,"parts":PARTS}).errors.size()>=6,"all shortages together")

func special():
	var c=ctx()
	c.features={"phoenix":true,"profession":true}
	c.day=5
	c.profession_pct=45
	c.owned["hw1_necklace_0_0"]={"worn":true,"hp":100,"relic":"phoenix","unlocked":true}
	ck(f.init_state({},c).ok,"phoenix init")
	var event={"day":5,"target":"hero","hit_id":"d5","confirmed":true,"fatal":true}
	var p=f.plan_phoenix(event)
	var result=f.stage_transaction(p,{},c)
	if ck(result.ok,"phoenix rescue "+str(result)):
		var restored=bytes_to_var(var_to_bytes(result.next_state))
		ck(f.init_state(restored,c).ok and not f.plan_phoenix(event).ok,"daily limit")
		c.day=6
		event.day=6
		event.hit_id="d6"
		ck(f.init_state(restored,c).ok and f.plan_phoenix(event).ok,"next day")
	var kill={"encounter_id":"a.4","individual_id":"a.12","base":"hw001","form":"hw001/iron","cause":"wildlife","confirmed":true,"credited":true}
	ck(not f.on_defeat(kill).ok,"wildlife")
	kill.cause="player"
	var result1=f.on_defeat(kill)
	ck(result1.ok and result1.material=="quartz" and result1==f.on_defeat(kill),"no extra iron or booking")
	kill.settled=true
	ck(not f.on_defeat(kill).ok,"after settlement")

func coverage():
	var c=ctx()
	for k in ar.materials_by_key:c.stock[k]=10
	f.init_state({},c)
	var kinds={}
	var bases=0
	var variants=0
	var mats={}
	for i in range(ar.start,ar.base_end):
		var d=ar.get_item(i)
		if d.has("archived"):continue
		bases+=1
		var slots=f.parts_for(d.key)
		ck(slots.size()>0 and slots.size()<=6,"slots "+d.key)
		var parts={}
		for slot in slots:
			parts[slot.id]=slot.options[0].key
			for m in slot.options:mats[m.key]=true
		if d.kind not in kinds:
			var p=f.plan_craft({"key":d.key,"parts":parts})
			ck(p.ok,"class "+d.key+" "+str(p.errors))
			kinds[d.kind]=true
	for i in range(ar.base_end,ar.variant_end):
		var d=ar.get_item(i)
		var fixed=f.rules.fixed(ar,d)
		ck(fixed.size()==1 and fixed.values()[0]==d.mat and f.rules.validate_parts(ar,d,fixed)=="" and ar.lookup.get(d.key)==i,"variant "+d.key)
		variants+=1
	print("Catalogue bases=",bases," variants=",variants," materials=",mats.size()," kinds=",kinds.size())
	ck(bases==1387 and variants==106207 and mats.size()==81 and kinds.size()==35,"pinned catalogue totals")

func _initialize():
	economy()
	accounts()
	special()
	coverage()
	print("Forge core checks=",checks," failures=",failed)
	quit(1 if failed>0 else 0)
