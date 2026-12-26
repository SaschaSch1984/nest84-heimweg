extends SceneTree
var g
var h
var f
var ok:=0
var bad:=0

func _initialize():
	call_deferred("run")
func press(key):
	var e=InputEventKey.new()
	e.keycode=key
	e.pressed=true
	h._input(e)
func check(test,note):
	if test:
		ok+=1
	else:
		print("FAIL ",note)
		bad+=1
func candidates():
	return h.hot.map(func(p):return p[1])
const B=preload("res://bestiary/catalog.gd")
const Eco=preload("res://ecology/diet.gd")
func click(label):
	for hit in h.hot.duplicate():
		if hit[1]==label:
			h.down(-1,hit[0].get_center())
			return true
	return false
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.optsound=false
	g.s={"talked":false,"day":1,"hour":9.0,"theo_found":true,"trophies":{"hw001":25,"hw001/moss":1,"hw001/iron":2,"hw001/bad":99,"hw043":3,"hw043/honey":0,"hw100":2,"hw100/crystal":1}}
	g.saving=true
	g.started=true
	g.menu="pause"
	h=g.hud
	f=h.fauna
	g.a=Vector2(166,0)
	press(KEY_F12)
	await process_frame
	await process_frame
	check(f.acquired==3 and f.acquired_forms==3,"distinct base and subform counts")
	check(f.forms_by_species["hw001"]==2,"per-species count")
	check(f.total_forms==448,"total forms")
	check(f.entries.size()==B.count(),"entry count")
	check(candidates().has("feeding"),"feeding button")
	check(click("fauna:form:1"),"next form button")
	check(f.selected=="hw001/iron","slime to iron")
	press(KEY_RIGHT)
	check(f.selected=="hw002","species navigation after subtype")
	press(KEY_LEFT)
	check(f.selected=="hw001","back to base")
	var count:=0
	var check_name=0.
	var check_trophy=0.
	var check_habitat=0.
	var check_food=0.
	var check_food_small=0.
	g.s.trophies={}
	for i in 100:
		var parent=B.id(i)
		var profiles=Eco.profiles(parent)
		check(f.selected==parent,"parent "+parent)
		check(profiles.size()==f.variants.size(),"variant count "+parent)
		check(f._page()==i/10,"current page "+parent)
		h.action("fauna:forms")
		await process_frame
		await process_frame
		check(f.forms_open,"forms open")
		var actions=candidates()
		for profile in profiles:
			check(actions.has("fauna:select:"+Eco.full(parent,profile)),"form selector "+profile)
		check(click("fauna:select:"+Eco.full(parent,profiles.back())),"direct click "+parent)
		check(f.selected==Eco.full(parent,profiles.back()) and not f.forms_open,"direct selected")
		h.action("fauna:form:1")
		check(f.selected==parent,"cyclic back to parent")
		for profile in profiles:
			count+=1
			var key=Eco.full(parent,profile)
			h.action("fauna:form:1")
			check(f.selected==key,"correct full id "+key)
			check(f.actor.mesh_key==key,"mesh "+key)
			check(f._page()==i/10,"current page after form "+key)
			h.action("fauna:strike")
			for j in 4:
				f.tick(h,.1)
				check(f.lens.size>.01 and is_finite(f.lens.size),"valid lens")
			g.s.trophies[key]=1
			await process_frame
			check(candidates().has("lure:"+key),"lure full id "+key)
			var r=B.row(key)
			var fs=12
			var compact=profiles.size()>4
			check_name=maxf(check_name,h.bold.get_string_size(r[0],HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x/(155. if compact else 338.))
			check_trophy=maxf(check_trophy,h.bold.get_string_size(r[6],HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x/321.)
			check_habitat=maxf(check_habitat,h.bold.get_string_size(Eco.areas(profile),HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x/406.)
			check_food=maxf(check_food,h.bold.get_string_size(Eco.food(parent,profile)+"   ·   3 von 5 Portionen",HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x/348.)
			check_food_small=maxf(check_food_small,h.body.get_string_size("3 × "+Eco.food(parent,profile),HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x/(167. if compact else 342.))
		g.s.trophies[parent]=f.variants.size()
		press(KEY_RIGHT)
	check(count==448,"visited all 448")
	for k in B.extras:
		check(f.selected==k and f.variants.is_empty(),"isolated addon "+k)
		press(KEY_RIGHT)
	h.action("fauna:form:-1")
	check(f.selected=="hw001/soul","reverse to last form")
	h.action("fauna:form:0")
	check(f.selected=="hw001","direct reset")
	h.action("fauna:rank:3")
	check(f.entries.size()==8+B.extras.keys().filter(func(k):return B.rank(k)=="Boss").size(),"boss filter")
	h.action("fauna:form:1")
	check(f.selected=="hw024/iron","first boss form")
	press(KEY_F12)
	g.set_process(false)
	h.visible=false
	await process_frame
	press(KEY_F12)
	check(f.acquired==100 and f.acquired_forms==448,"full trophies")
	check(f.selected=="hw024/iron","preserve form")
	press(KEY_ESCAPE)
	print("Text overflow (each must be <=1) ",[check_name,check_trophy,check_habitat,check_food,check_food_small])
	print("Book forms ",ok," passed, ",bad," failed")
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if bad>0 else 0)
