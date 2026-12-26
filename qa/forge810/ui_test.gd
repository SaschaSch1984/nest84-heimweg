extends SceneTree
## Runs the actual Control and exercises its connected signals with the real arsenal.
const UI = preload("res://forge810/workbench.gd")
const Gear = preload("res://gear.gd")
const Forge = preload("res://forge810/forge.gd")
const KEY = "hw1_sword_0_0"
const LOOK = "hw1_sword_0_1"
var service = Forge.new()
var gear = Gear.new()
var bench
var holder
var checks = 0
var failures = 0
var closed = 0
var plans = []
var areas = []

func _initialize():
	call_deferred("_run")

func check(condition, message):
	checks += 1
	if not condition:
		print("FAIL ",message)
		failures += 1

func node(id):
	return bench.find_child(id,true,false)

func press(id):
	var b = node(id)
	if b==null or b.disabled:
		check(false, "Unavailable button "+id)
		return
	var point = b.get_global_rect().get_center()
	var m = InputEventMouseMotion.new()
	m.position = point
	root.push_input(m,true)
	for down in [true,false]:
		var click = InputEventMouseButton.new()
		click.position = point
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		root.push_input(click,true)

func type_in(id, value):
	var line = node(id)
	line.text = value
	line.text_changed.emit(value)

func select_option(key):
	for b in bench._list.get_children():
		if b.get_meta("choice",null)==key:
			press(b.name)
			return
	check(false,"Option not found "+key)

func choose(zone, key):
	for i in bench._parts.size():
		if bench._parts[i].id==zone:
			press("Part"+str(i))
			type_in("Filter",key)
			select_option(key)
			return
	check(false,"Slot not found "+zone)

func probe(c):
	if c is Control:
		var outer = c.get_parent()
		if c!=bench._canvas:
			check(Rect2(Vector2.ZERO,outer.size).grow(1.0).encloses(c.get_rect()),"Bounds "+str(c.name))
		if c is Label or c is Button:
			var width = c.get_theme_font("font").get_string_size(c.text,0,-1,c.get_theme_font_size("font_size")).x
			check(width<=c.size.x+1,"Text exceeds width "+c.text)
		if c is Button or c is LineEdit:
			var rect = c.get_global_rect()
			check(bench.get_global_rect().grow(1.0).encloses(rect),"Clip "+str(c.name))
			check(not areas.any(func(r): return r.intersects(rect)),"Overlap "+str(c.name))
			areas.append(rect)
	for child in c.get_children():
		probe(child)

func layout(dimensions: Vector2):
	holder.size = dimensions
	await process_frame
	await process_frame
	areas.clear()
	probe(bench._canvas)
	check(bench.size==dimensions,"Window size")
	check(bench._canvas.get_global_rect().size.is_equal_approx(UI.SIZE*minf(dimensions.x/1280,dimensions.y/720)),"Uniform canvas scale")

func capture():
	if not "--capture" in OS.get_cmdline_user_args(): return
	var dir = OS.get_environment("FORGE_CAPTURE_DIR")
	if DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(dir):
		check(false,"--capture requires a display and FORGE_CAPTURE_DIR")
		return
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	check(image!=null and image.save_png(dir.path_join("Werkbank.png"))==OK,"Save viewport")

func _run():
	var ctx={"arsenal":gear.arsenal, "owned":{LOOK:{"owner":"hero","location":"bag","hp":100}},
		"stock":{"mithril":2, "iron":6,"silver":1,"dragonleather":1,"ruby":1,"oak":4,"gold":3,"steel":4},
		"trade":[9,10,10,0,0,0], "ore":10, "coins":350}
	check(service.init_state({},ctx).ok,"Initial state")
	holder = Control.new()
	holder.size = UI.SIZE
	root.add_child(holder)
	bench = UI.new()
	holder.add_child(bench)
	bench.closed.connect(func():closed+=1)
	bench.submitted.connect(func(p): plans.append(p))
	bench.setup(service,KEY)
	check(node("Submit").disabled and node("Mode2").disabled,"No empty crafting or salvage")
	check(not service.appearances(KEY).is_empty(),"Matching appearance")
	press("NextPage")
	check(bench._page==1,"Page")
	type_in("Filter","keine-Treffer")
	press("Clear")
	press("InStock")
	check(bench._stock_only,"Stock filter")
	press("NextPart")
	press("PreviousPart")
	check(bench._part==0,"Part navigation")
	for row in bench._parts[0].options:
		if row.tier==2 and row.stock<row.units:
			choose("blade",row.key)
			break
	check(node("Submit").disabled and bench._quote.confirm,"Tier 2 waits")
	press("BuyTier2")
	check(not node("Submit").disabled and bench._quote.request.buy_tier2,"Tier 2 approved")
	await layout(UI.SIZE)
	type_in("PieceName","Nachtzorn")
	type_in("MakersMark","N84")
	check(node("Submit").disabled and not bench._draft.buy_tier2,"Changed order needs consent")
	for pair in [["blade","mithril"],["grip","dragonleather"],["pommel","ruby"],["guard","gold"],["scabbard","oak"]]:
		choose(pair[0],pair[1])
	press("Part0")
	press("NextPage")
	press("NextPage")
	check(bench._draft.parts.size()==5 and bench._quote.ok,"Five-part recipe")
	for dim in [Vector2(1024,768),Vector2(1920,1080),Vector2(1600,720),UI.SIZE]:
		await layout(dim)
	await capture()
	var stats = bench._quote.stats.duplicate()
	press("Look")
	select_option(LOOK)
	check(bench._quote.visual.skin_active and bench._quote.stats==stats,"Pure cosmetic")
	await layout(UI.SIZE)
	press("ResetSkin")
	check(not bench._quote.visual.skin_active,"Original appearance")
	press("Mode0")
	service.context.revision=1
	press("Submit")
	check(plans.is_empty() and not bench._warning.is_empty(),"Revised snapshot needs review")
	ctx.revision=1
	press("Submit")
	bench._send()
	check(plans.size()==1 and plans[0].action=="craft" and plans[0].record.mark=="N84","Single plan")
	check(service.export_state().instances.is_empty() and not KEY in ctx.owned,"No side effects")
	bench.show_result(false,"Erneut versuchen.")
	check(bench.visible and not bench._pending,"Rejected")
	press("Submit")
	bench.show_result(true)
	check(closed==1 and not bench.visible,"Success")
	var staged = service.stage_transaction(plans[-1],{},ctx)
	check(staged.ok,"Craft stage")
	if staged.ok:
		ctx.owned[KEY]={"owner":"hero","location":"bag","hp":91}
		check(service.init_state(staged.next_state,ctx).ok,"Stage fixture")
		bench.setup(service,KEY)
		check(node("Submit").disabled,"No-op reforge")
		choose("guard","silver")
		press("Submit")
		check(plans[-1].action=="reforge" and plans[-1].request.instance_id==plans[0].instance_id and plans[-1].record.name=="Nachtzorn","Same identity")
		check(service.stage_transaction(plans[-1],staged.next_state,ctx).ok,"Reforge stage")
		bench.show_result(false)
		type_in("PieceName","Entwurf")
		ctx.owned[KEY].worn=true
		press("Mode2")
		check(node("Submit").disabled and node("PieceName").text=="Nachtzorn","Worn item protected, original name")
		press("Back")
		check(node("PieceName").text=="Entwurf","Draft kept")
		ctx.owned[KEY].worn=false
		press("Mode2")
		check(bench._quote.returns=={"mithril":1},"Salvage preview")
		var before = plans.size()
		var rect = node("Submit").get_global_rect()
		press("Submit")
		check(before==plans.size() and not rect.intersects(node("Submit").get_global_rect()),"Extra confirmation away from first button")
		await layout(UI.SIZE)
		press("Cancel")
		check(before==plans.size(),"Salvage cancelled")
		press("Mode2")
		press("Submit")
		press("Submit")
		check(plans[-1].action=="salvage" and plans.size()==before+1,"Salvage accepted")
		check(service.stage_transaction(plans[-1],staged.next_state,ctx,true).ok,"Salvage stage")
		bench.show_result(true)
	for key in ["hw1_crossbow_0_0","hw1_repeater_0_0"]:
		bench.setup(service,key)
		check(bench._parts.size()==6,"Six parts "+key)
		for p in bench._parts:
			choose(p.id,p.options[0].key)
		check(bench._draft.parts.size()==6 and bench._quote.get("request",{}).get("parts",{}).size()==6,"Six selected parts "+key)
		for dim in [Vector2(1024,768),Vector2(1920,1080),Vector2(1600,720),UI.SIZE]:
			await layout(dim)
	var kinds = {}
	for d in JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/catalog.json")):
		if d.kind in kinds: continue
		kinds[d.kind]=true
		bench.setup(service,d.key)
		var part = bench._parts[0]
		choose(part.id,part.options[0].key)
		check(bench._quote.visual.item.kind==d.kind,"Card "+d.kind)
		await layout(UI.SIZE)
	check(kinds.size()==35,"Base catalog kinds")
	print("Workbench preview by kind ",kinds.size())
	bench.setup(service,KEY+"@mithril")
	check(node("Option0").disabled and bench._draft.parts.blade=="mithril","Fixed variant")
	bench.setup(service,"missing")
	check(node("Submit")==null,"Missing item")
	press("Close")
	holder.queue_free()
	await process_frame
	print("Workbench checks ",checks," failures ",failures,". Craft, reforge, salvage, cosmetics and four viewport sizes.")
	quit(1 if failures>0 else 0)
