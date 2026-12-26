extends RefCounted
## Character editor. Uses a separate world with soft key, fill and edge lights.
## The player and inventory are only changed once the draft is committed.
const Id=preload("res://identity.gd")
const TAB=["Vorlagen","Gesicht","Haar & Bart","Körper","Herkunft"]
const HEADINGS=["Wähle einen Ausgangspunkt","Gesichtszüge","Frisur und Bart","Statur und Reisekleidung","Geschlecht und Volk"]
const VIEWS=["Porträt","Figur","Rücken"]
const LIGHTS=["Morgen","Tageslicht","Abend"]
const STEEL=Color("213a42")
const PALE=Color("abc6c8")
const LINE=Color("395056")
const GOLD=Color("f1cc89")
const WHITE=Color("fcf4e3")
const DARK=Color("0d1d24")
const FACE=Color("172e37")
const DEEP=Color("08151d")
var h
var g
var tab=0
var view=0
var light=0
var zoom=1.
var turn=-.23
var dragging=-2
var gallery=[]
var equipment=false
var x
var y
var source=-1
var editing=false
var vp
var actor
var area=Rect2()
var rng=RandomNumberGenerator.new()
var original=[]
var redo=[]
var undo=[]
func start(hud,edit=false,returning=false):
	h=hud
	g=h.g
	editing=edit
	dragging=-2
	if not returning:
		equipment=false
		g.creating=g.s.skin.duplicate() if edit else Id.PRESETS[0][1].duplicate()
		g.designing=g.s.portrait.duplicate() if edit else Id.preset(0)
		g.new_name=g.s.name if edit else "Wanderer"
		g.former_life=g.worldbook.d.get("origin",-1) if edit else -1
		original=state()
		h.typing=false
		tab=4
		turn=-.23
		view=0
		light=0
		zoom=1.
		undo=[]
		redo=[]
	g.show_screen("create")
	if not is_instance_valid(vp):
		vp=stage(Vector2i(850,850))
		actor=vp.get_node("Model")
	if tab==0:prepare_gallery()
	refresh()

func state():
	return [g.creating.duplicate(),g.designing.duplicate(),g.new_name,g.former_life]

func restore(st):
	g.creating=st[0].duplicate()
	g.designing=st[1].duplicate()
	g.new_name=st[2]
	g.former_life=st[3]
	h.typing=false

func commit():
	if g.new_name.strip_edges()=="":g.new_name="Wanderer"
	g.new_name=g.new_name.strip_edges().left(18)
	if editing:
		g.s.name=g.new_name
		g.s.skin=g.creating.duplicate()
		g.s.portrait=g.designing.duplicate()
		g.inv.dress()
		g.polish.actors()
		g.show_screen("pause")
		g.toast("Deine Gestalt wurde übernommen")
		free_stages()
	else:g.show_screen("choose")

func cancel():
	dragging=-2
	free_stages()
	if editing:g.show_screen("pause")
	else:h.action("slots")

func free_stages():
	for item in gallery:
		if is_instance_valid(item):item.queue_free()
	gallery.clear()
	if is_instance_valid(vp):vp.queue_free()
	vp=null
	actor=null

func stage(dimensions):
	var scene=SubViewport.new()
	scene.own_world_3d=true
	scene.transparent_bg=true
	scene.size=dimensions
	scene.msaa_3d=Viewport.MSAA_4X
	scene.render_target_update_mode=SubViewport.UPDATE_ONCE
	h.add_child(scene)
	var cam=Camera3D.new()
	cam.name="Lens"
	scene.add_child(cam)
	cam.current=true
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d8e6ff")
	env.ambient_light_energy=.325
	cam.environment=env
	for row in [["Key",Vector3(-32,-31,0)],["Edge",Vector3(-19,148,0)],["Fill",Vector3(-12,63,0)]]:
		var lum=DirectionalLight3D.new()
		lum.name=row[0]
		scene.add_child(lum)
		lum.rotation_degrees=row[1]
	var model=load("res://actors.gd").new()
	model.name="Model"
	scene.add_child(model)
	model.setup("hero","hero")
	model.clock=0.
	model.pose(0.,false,0.)
	lights(scene,0)
	return scene

func lights(scene,i):
	var colors=[["ffe1be","ffe0a2","bbdaff"],["fff6ef","bde7ff","e4ecff"],["ffb671","ff965d","889eee"]][i]
	var j=0
	for key in ["Key","Edge","Fill"]:
		var l=scene.get_node(key)
		l.light_energy=[.62,.76,.17][j]*[.95,.93,.87][i]
		l.light_color=Color(colors[j])
		j+=1
	scene.get_node("Lens").environment.ambient_light_energy=[.30,.365,.228][i]
	scene.render_target_update_mode=SubViewport.UPDATE_ONCE

func camera(scene,angle,style,factor):
	var model=scene.get_node("Model")
	model.rotation.y=PI+angle
	var cam=scene.get_node("Lens")
	var profile=model.outfit_data.get("portrait",{})
	var mode=model.outfit_data.get("head",0)
	var tall=profile.get("folk",0) in [4,5,6,7] or mode in [3,7] or (profile.get("folk",0)==1 and profile.get("aspect",0)==2)
	var ratio=model.body.scale.y
	# Keep wide and high headgear within the portrait aperture before manual zoom.
	var framing=1.43 if mode==4 else 1.414 if mode in [5,6] else 1.17 if tall else 1.
	var offset=.21 if mode==4 else .18 if mode in [5,6] else .131 if tall else .102
	var center=model.rig.head.global_position.y+offset if style==0 else .863*ratio
	var lift=.026 if style==0 else .238
	var dist=2.53 if style==0 else 4.12
	cam.fov=(14.5*framing if style==0 else 33.6*maxf(1.,.91*ratio)*(.98+.19*(framing-1.)))*factor
	cam.position=Vector3(0,center+lift,dist)
	cam.look_at(Vector3(0,center,0))
	scene.render_target_update_mode=SubViewport.UPDATE_ONCE

func prepare_gallery():
	if not gallery.is_empty():return
	for i in Id.PRESETS.size():
		var tile=stage(Vector2i(352,272))
		var model=tile.get_node("Model")
		model.outfit(Id.starter(Id.PRESETS[i][1],Id.preset(i)))
		camera(tile,.21 if i%2 else -.21,0,.92)
		gallery.append(tile)

func refresh():
	if equipment and editing:
		var kit=g.inv.config()
		if kit.shirt==1 and not g.s.worn.get("shirt",-1) in g.s.dyed:kit.dyes.erase("shirt")
		actor.outfit(Id.appearance(kit,g.creating,g.designing))
	else:
		actor.outfit(Id.starter(g.creating,g.designing))
	actor.clock=0.
	actor.pose(0.,false,0.)
	source=-1
	for i in Id.PRESETS.size():
		if g.creating==Id.PRESETS[i][1] and g.designing==Id.preset(i):source=i
	lights(vp,light)
	camera(vp,turn,view,zoom)
	h.queue_redraw()

func get_field(key):
	var pos=Id.COLUMNS.find(key)
	return g.creating[pos] if pos>=0 else g.designing[key]

func set_field(key,value):
	var pos=Id.COLUMNS.find(key)
	var val=posmod(value,Id.SHADES[key].size())
	if pos>=0:g.creating[pos]=val
	else:g.designing[key]=val

func select_view(index):
	view=index
	turn=[-.23,.25,PI-.15][index]
	zoom=1.
	camera(vp,turn,view,zoom)

func spin(dx):
	turn=wrapf(turn+dx,-PI,PI)
	camera(vp,turn,view,zoom)

func wheel(step):
	zoom=clampf(zoom+.075*step,.64,1.31)
	camera(vp,turn,view,zoom)

func act(id):
	var cmd=id.get_slice(":",1)
	var k=id.get_slice(":",2)
	var i=int(k)
	var old=state()
	h.typing=false
	match cmd:
		"past":g.former_life=posmod(g.former_life+1+i,11)-1
		"tab":
			tab=i
			if tab==0:prepare_gallery()
			if tab==3 and view==0:select_view(1)
			elif tab!=3 and view!=0:select_view(0)
		"view":select_view(i)
		"turn":spin(i*PI/6)
		"outfit":
			equipment=not equipment
			refresh()
		"light":
			light=(light+1)%3
			lights(vp,light)
		"set":set_field(k,int(id.get_slice(":",3)))
		"cycle":set_field(k,get_field(k)+int(id.get_slice(":",3)))
		"preset":
			g.creating=Id.PRESETS[i][1].duplicate()
			g.designing=Id.preset(i)
		"random":
			for key in Id.SHADES:
				set_field(key,rng.randi_range(0,Id.SHADES[key].size()-1))
			if rng.randf()<.52 or g.designing.sex==1:g.designing.beard=0
			if rng.randf()<.48:g.designing.mark=0
		"undo":
			if not undo.is_empty():
				redo.append(old)
				restore(undo.pop_back())
		"redo":
			if not redo.is_empty():
				undo.append(old)
				restore(redo.pop_back())
		"reset":restore(original)
	if state()!=old:
		if cmd not in ["undo","redo"]:
			redo.clear()
			undo.append(old)
			if undo.size()>50:undo.pop_front()
		refresh()
	h.queue_redraw()

func button(px,py,w,ht,t,id,selected=false,sz=17):
	var hover=h.keyrect(px,py,w,ht,id)
	var c=FACE.lightened(.07) if hover else FACE
	h.box(px,py,w,ht,Color("3c3b31") if selected else c,GOLD if selected else LINE,7)
	h.text(px+w/2.,py+(ht-sz*1.24)*.5,t,sz,PALE.darkened(.38) if id=="" else GOLD if selected else WHITE,h.bold,true,w-10,id=="rename" and g.new_name!="")

func row(key,label,top):
	var v=get_field(key)
	var choices=Id.ASPECTS[g.designing.folk][1] if key=="aspect" else Id.SHADES[key]
	h.text(x,top+9,label,18,PALE,h.bold)
	button(x+190,top,46,43,"‹","m:cycle:"+key+":-1",false,26)
	button(x+482,top,46,43,"›","m:cycle:"+key+":1",false,26)
	h.text(x+359,top+3,choices[v],19,WHITE,h.bold,true,228)
	var gap=14.
	var p=x+359-gap*(choices.size()-1)*.5
	for i in choices.size():
		h.gem(p,top+36,4 if i==v else 2.8,GOLD if i==v else LINE.lightened(.25))
		h.keyrect(p-7,top+28,14,16,"m:set:"+key+":"+str(i))
		p+=gap

func colors(key,title,top):
	var sel=get_field(key)
	h.text(x,top+1,title,17,PALE,h.bold)
	h.text(x,top+26,Id.SHADES[key][sel],16,GOLD,h.body)
	for j in 8:
		var col=Id.complexion(j,g.designing.folk) if key=="skin" else Id.PALETTE[key][j]
		var at=Vector2(x+183+j*46,top+24)
		var hover=h.keyrect(at.x-21,at.y-23,42,46,"m:set:"+key+":"+str(j))
		h.draw_circle(at,20.5,GOLD if sel==j else WHITE if hover else Color("506368"),true,-1,true)
		h.draw_circle(at,19.,DEEP,true,-1,true)
		h.draw_circle(at,16. if sel==j else 17.8,col,true,-1,true)
		h.draw_arc(at,15.,3.59,5.25,18,col.lightened(.2),1.2,true)
		if sel==j:h.gem(at.x,at.y+24,3.8,GOLD)

func presets(top):
	for i in 6:
		var px=x+(i%3)*179.
		var py=top+floori(float(i)/3.)*173.
		var hover=h.keyrect(px,py,169,161,"m:preset:"+str(i))
		h.box(px,py,169,161,Color("314542") if i==source else Color("203842") if hover else Color("192f37"),GOLD if i==source else PALE if hover else LINE,8)
		h.draw_arc(Vector2(px+84,py+72),60,PI,TAU,55,Color(GOLD,.3),1.,true)
		if i<gallery.size():h.draw_texture_rect(gallery[i].get_texture(),Rect2(px+3,py+2,163,126),false)
		h.box(px+2,py+126,165,33,Color("263a3f") if i==source else DEEP,Color.TRANSPARENT,5)
		h.text(px+84,py+132,Id.PRESETS[i][0],16,GOLD if i==source else WHITE,h.bold,true)
	h.text(x,top+349,"Eine Vorlage ersetzt deine Gestalt einschließlich Volk und Geschlecht.",16,PALE,h.body,false,530)

func draw():
	var px=h.cx-610.
	var py=h.cy-340.
	x=px+657
	y=py+197
	var center=Vector2(px+298,py+331)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("081821eb"))
	# Embossed, fine compass lines around the real-time bust.
	for i in 80:
		var pct=1.-i*.0125
		h.draw_circle(center,353*pct,Color(.18,.47,.44,.011),true,-1,true)
	for r in [250.,259.,273.]:
		h.draw_arc(center,r,-PI*.91,PI*.91,158,Color(GOLD,.29 if r==259. else .10),1.,true)
	for i in 80:
		var d=Vector2.UP.rotated(TAU*i/80.)
		h.draw_line(center+d*263,center+d*(272 if i%5==0 else 266),Color(GOLD,.64 if i%5==0 else .21),1.1,true)
		if i%10==0:h.gem(center.x+d.x*263,center.y+d.y*263,5,GOLD)
	h.text(px+21,py+4,"H E I M W E G      /      A U R E C A N T O",13,GOLD,h.bold)
	h.text(px+20,py+27,"Der Spiegel" if editing else "Deine Gestalt",38,WHITE,h.serif)
	area=Rect2(center.x-266,py+76,532,532)
	if is_instance_valid(vp):h.draw_texture_rect(vp.get_texture(),area,false)
	for i in 24:
		h.draw_rect(Rect2(area.position.x,area.end.y-48+i*2,area.size.x,2.1),Color(.035,.1,.132,(i/23.) if view==0 else 0.))
	for i in 3:button(px+100+i*132,py+567,125,43,VIEWS[i],"m:view:"+str(i),view==i,16)
	button(px+17,py+306,48,53,"‹","m:turn:-1",false,29)
	button(px+534,py+306,48,53,"›","m:turn:1",false,29)
	if editing:
		button(px+267,py+19,176,40,"Getragene Kleidung" if equipment else "Reisekleidung","m:outfit",equipment,15)
	button(px+450,py+19,126,40,LIGHTS[light]+"   ›","m:light",false,15)
	h.text(px+299,py+619,Id.SHADES.folk[g.designing.folk]+"    ·    "+Id.SHADES.sex[g.designing.sex],17,GOLD,h.bold,true)
	h.text(px+299,py+646,"Ziehen zum Drehen     ·     Mausrad zum Zoomen",15,PALE,h.body,true)
	h.box(px+620,py,599,679,Color("0c1e26fa"),Color("506060"),16)
	h.text(x,py+29,"Name",19,GOLD,h.bold)
	button(x+92,py+17,436,51,(g.new_name if g.new_name!="" else "Namen eingeben")+("  |" if h.typing else ""),"rename",h.typing,20)
	var at=x
	for i in [4,0,1,2,3]:
		var w=[98.,92.,115.,86.,105.][i]
		button(at,py+88,w,46,TAB[i],"m:tab:"+str(i),tab==i,16)
		at+=w+8.
	h.text(x,py+149,HEADINGS[tab],24,WHITE,h.serif)
	h.line(x,py+187,528,LINE)
	match tab:
		4:origins(y+2)
		0:presets(y+2)
		1:
			row("face","Gesichtsform",y+3)
			colors("skin","Hautton",y+60)
			colors("eye","Augenfarbe",y+126)
			row("brow","Brauen",y+193)
			row("nose","Nase",y+251)
			row("mark","Merkmal",y+309)
		2:
			row("haircut","Frisur",y+7)
			colors("hair","Haarfarbe",y+69)
			row("beard","Bart",y+136)
			row("bristle","Bartfarbe",y+195)
			h.line(x,y+258,528,LINE)
			h.text(x,y+280,"Im Inventar kannst du später deinen Helm ausblenden.",17,PALE,h.body,false,528)
			h.text(x,y+309,"Seine Schutzwirkung bleibt erhalten.",17,PALE)
		3:
			row("style","Statur",y+1)
			row("height","Größe",y+57)
			row("shoulder","Körperbreite",y+113)
			colors("cape","Reisemantel",y+173)
			colors("linen","Hemd",y+236)
			h.para(x,y+304,"Der Schalter neben dem Licht wechselt die Kleidung. Eigene Färbungen bleiben erhalten." if editing else "Deine Statur verändert weder Trefferfläche noch Werte.",527,16,PALE,23)
	var z=py+575
	button(x,z,126,37,"Zufall","m:random",false,15)
	button(x+134,z,121,37,"Rückgängig","m:undo" if undo else "",false,15)
	button(x+263,z,116,37,"Wiederholen","m:redo" if redo else "",false,15)
	button(x+387,z,141,37,"Zurücksetzen","m:reset",false,15)
	button(x,z+47,170,45,"Abbrechen" if editing else "Zurück","back",false,17)
	h.btn(x+181,z+47,347,45,"Übernehmen" if editing else "Startklasse wählen","startclass",1,19)

# Original folk emblems, all drawn from compact paths at the active UI scale.
const SYMBOLS=[
	[[0,-14,10,-3,8,7,0,14,-8,7,-10,-3,0,-14],[0,-5,0,7],[-5,0,5,0]],
	[[-8,8,-11,0,-8,-6,9,-14,11,-4,9,4,3,9,-8,8],[-12,14,4,-5],[-5,4,-5,-3],[-1,-1,6,-1]],
	[[-12,-5,-6,-12,6,-12,12,-5,0,12,-12,-5],[-12,-5,12,-5],[-1,-12,-5,-5,0,12,5,-5,1,-12]],
	[[0,12,-9,6,-14,-10,-6,-3,0,-5,6,-3,14,-10,9,6,0,12],[-5,1,-2,3],[5,1,2,3]],
	[[-11,-13,-1,-5,1,-5,11,-13,9,0,13,4,7,6,0,13,-7,6,-13,4,-9,0,-11,-13],[-7,1,-3,4],[7,1,3,4],[0,9,0,11]],
	[[-11,-10,-4,-5,4,-5,11,-10,11,4,8,8,0,12,-8,8,-11,4,-11,-10],[-5,0,-5,2],[5,0,5,2],[-2,5,0,6,2,5],[-14,6,-9,5],[14,6,9,5]],
	[[0,13,-10,6,-11,0,-5,-10,-5,-2,3,-14,5,-5,10,-9,9,1,12,4,5,10,0,13],[-4,7,0,-1,4,7]],
	[[0,-4,6,-1,12,-6,10,-13,15,-8,15,-3,9,4,6,9,0,13,-6,9,-9,4,-15,-3,-15,-8,-10,-13,-12,-6,-6,-1,0,-4],[0,-3,0,8],[-5,3,-3,4],[5,3,3,4]]]
func origins(top):
	for i in 2:
		button(x+268*i,top,260,43,Id.SHADES.sex[i],"m:set:sex:"+str(i),g.designing.sex==i,18)
	var selected=g.designing.folk
	for i in Id.SHADES.folk.size():
		var px=x+(i%2)*268
		var py=top+60+floori(i/2.)*55
		var hover=h.keyrect(px,py,260,48,"m:set:folk:"+str(i))
		var chosen=i==selected
		var ink=GOLD if chosen else WHITE
		h.box(px,py,260,48,Color("3c3b31") if chosen else FACE.lightened(.07) if hover else FACE,GOLD if chosen else LINE,7)
		var center=Vector2(px+26,py+24)
		for stroke in SYMBOLS[i]:
			var points=PackedVector2Array()
			for k in range(0,stroke.size(),2):
				points.append(center+Vector2(stroke[k],stroke[k+1]))
			h.draw_polyline(points,ink if chosen else PALE,1.65,true)
		h.text(px+54,py+12,Id.SHADES.folk[i],18,ink,h.bold)
		if chosen:h.gem(px+237,py+24,6,GOLD)
	row("aspect",Id.ASPECTS[selected][0],top+288)
	if editing:h.text(x,top+344,"Vorleben kannst du im Weltbuch mit F1 wählen.",16,PALE,h.body,false,524)
	else:
		button(x,top+339,54,34,"‹","m:past:-1",false,19)
		h.text(x+265,top+345,"Vorleben   ·   "+("Später wählen" if g.former_life<0 else g.worldbook.craft.LIFE[g.former_life]),16,PALE,h.bold,true)
		button(x+474,top+339,54,34,"›","m:past:1",false,19)
