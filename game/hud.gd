extends Control
var rose=preload("res://rose811.gd").new()
var box_styles={}
var fieldbook=preload("res://fieldbook810.gd").new()
const Coins=preload("res://coins810.gd")
const title_pic=preload("res://title.png")
const logo=preload("res://icon.svg")
const body=preload("res://Inter_400Regular.ttf")
const bold=preload("res://Inter_700Bold.ttf")
const serif=preload("res://Lora_700Bold.ttf")
const ink=Color("0d0b10")
const dark=Color("100f16fa")
const panel=Color("211f29")
const gold=Color("f4c778")
const edge=Color("866743")
const white=Color("fff3dc")
const sub=Color("b8cbd3")
const muted=Color("85a6b0")
const cyan=Color("7ed9f3")
const green=Color("94e6b5")
const red=Color("ff907c")
const tint=Color("352935")
const titles=["Technik","Magie","Auslöser","Verstärkung"]
var feeding=preload("res://ecology/feeding.gd").new()
var fauna=preload("res://bestiary/book.gd").new()
var guide=preload("res://guide814.gd").new()
var tree88=preload("res://tree88.gd").new()
var school=preload("res://class_ui.gd").new()
var cart=preload("res://map.gd").new()
var snapshots=[]
var item=0
var preview
var doll
var typing=false
var photo=false
var purse=preload("res://wallet810.gd").new()
var mirror=preload("res://mirror.gd").new()
var g
var W:float
var H:float
var cx:float
var cy:float
var pad=34.
var hot=[]
var tab=0
var sk=0
var qi=0
var mi=0
var joy=-2
var pending_ctrl=false
var joy_base=Vector2.ZERO
var joy_vec=Vector2.ZERO
var look=-2
var attack_down=false
var action_key=-2
var mouse=Vector2(-1,-1)
var touch=false
var nameboxes=[]
var licenses
func _ready():
	touch=OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	rose.restore(self)
func reset_input():
	pending_ctrl=false
	joy=-2
	look=-2
	joy_vec=Vector2.ZERO
	attack_down=false
	action_key=-2
	hot.clear()
	mouse=Vector2(-20,-20)
	if licenses:licenses.visible=false
func motion_vector():
	var m=Vector2(float(g.codex.held(25))-float(g.codex.held(24)),float(g.codex.held(23))-float(g.codex.held(22)))
	if m.length()>.1:return m.normalized()
	return joy_vec
func back():
	if g.smith.active():
		g.smith.close()
		return
	match g.menu:
		"load":return
		"site_e1":g.show_screen("arvenna816")
		"survey816":g.arvenna.leave()
		"arvenna816":g.charts.browse("world")
		"signs":g.signs.act(self,"signs:back")
		"purse":g.show_screen("pack")
		"":g.show_screen("pause")
		"title":g.show_screen("quit")
		"quit","slots":g.show_screen("title")
		"create":mirror.cancel()
		"reset":action("slots")
		"choose":mirror.start(self,false,true)
		"licenses":g.show_screen("credits")
		"roses":g.show_screen("card")
		"worldbook":g.worldbook.back()
		"moped":g.moped.back()
		"legion":g.legion.back()
		"domain":g.domain.back()
		"saga":g.saga.back()
		"academy":g.academy.back()
		"codex":g.codex.ui.back()
		"profession":action("classes")
		"tree88":tree88.back()
		"classes":school.back()
		"help","credits","packs87","languages":g.show_screen("pause" if g.started else "title")
		_:g.show_screen("")
func window_mode():
	if DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func _input(e):
	if g==null or g.loading or g.smith.active():return
	if g.started and g.harbor.input(g,e):return
	if g.started and g.ost.input(g,e):return
	# Wait for release so a shortcut never sends the hero rolling away from a counter.
	if g.started and g.menu=="" and e is InputEventKey and e.keycode==KEY_CTRL and g.codex.key_for(KEY_CTRL)==KEY_CTRL:
		if e.pressed and not e.echo:pending_ctrl=true
		elif not e.pressed and pending_ctrl:
			pending_ctrl=false
			g.battle.dodge()
		return
	if g.started and g.menu=="charts816" and g.charts.key(e):return
	if g.started and g.menu=="site_e1" and g.arvenna.site_input(e):return
	if g.started and g.menu=="survey816" and g.arvenna.input(self,e):return
	if g.started and g.menu in ["","pause"] and e is InputEventKey and e.pressed and not e.echo and e.ctrl_pressed:
		match e.keycode:
			KEY_M:action("charts816:book");return
			KEY_P:action("economy816:open");return
			KEY_G:action("arvenna816:open");return
	if g.started and e is InputEventKey and e.pressed and not e.echo:
		if e.shift_pressed and e.keycode==KEY_M and g.menu in ["","pause","signs"]:
			action("signs")
			return
		if g.menu=="pause" and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
			action("guide:"+str(posmod(guide.page+(-1 if e.keycode in [KEY_UP,KEY_LEFT] else 1),guide.TABS.size())))
			return
		if e.keycode==KEY_F and g.menu=="press813":
			back()
			return
		if e.keycode==KEY_F and g.menu in ["","pause"] and e.shift_pressed:
			if g.menu=="":g.arts813.observe()
			else:g.press813.open(4)
			return
		if e.keycode==KEY_F and g.menu=="pause":
			g.press813.open()
			return
		if e.shift_pressed and e.keycode==KEY_F3 and g.menu in ["","pause"]:
			rose.cycle()
			return
		if e.shift_pressed and e.keycode==KEY_F1 and g.menu in ["","card","realms","worldbook","map"]:
			if g.menu=="realms":back()
			else:g.realms.open()
			return
		if e.keycode==KEY_F12 and g.menu=="fieldbook":
			g.show_screen("")
			return
		if e.keycode==KEY_F12 and e.ctrl_pressed and g.menu in ["","fauna","pause"]:
			fieldbook.open(self)
			return
		if e.keycode==KEY_F12 and g.menu in ["","pause","fauna","feeding"]:
			if g.menu=="feeding":
				back()
				return
			if e.shift_pressed:
				feeding.open(self)
				return
			if g.menu=="fauna":back()
			else:fauna.open(self)
			return
		if g.menu=="fauna":
			var keymap={KEY_LEFT:"prev",KEY_RIGHT:"next",KEY_A:"left",KEY_D:"right",KEY_UP:"form:-1",KEY_DOWN:"form:1"}
			if e.keycode in keymap:
				fauna.act(self,"fauna:"+keymap[e.keycode])
				return
	if g.started and g.menu=="worldbook" and g.worldbook.key(e):return
	if g.started and g.menu=="legion" and g.legion.key(e):return
	if g.started and g.menu=="codex" and g.codex.ui.key(e):return
	if g.started and g.menu=="tree88" and tree88.key(e):return
	if g.started and g.menu=="" and e is InputEventKey and e.pressed:
		if e.echo:return
		if g.codex.press(e.keycode):return
		var resolved=g.codex.key_for(e.keycode)
		if resolved!=e.keycode:
			e=e.duplicate()
			e.keycode=resolved
	if e is InputEventKey and e.pressed:
		if g.menu=="pack" and g.closet.editing:
			g.closet.type_key(e)
			return
		if g.menu=="company" and g.company.active_name:
			g.company.type_key(e)
			return
		if e.echo and e.keycode in [KEY_H,KEY_T,KEY_P]:return
		if e.keycode in [KEY_H,KEY_T,KEY_P] and g.menu=={KEY_H:"lives",KEY_T:"time",KEY_P:"company"}[e.keycode]:
			back()
			return
	if e is InputEventKey and e.pressed and g.menu=="create" and e.keycode not in [KEY_ESCAPE,KEY_F11]:
		if e.keycode==KEY_ENTER or e.keycode==KEY_KP_ENTER:action("startclass")
		elif e.ctrl_pressed and e.keycode in [KEY_Z,KEY_Y]:mirror.act("m:undo" if e.keycode==KEY_Z else "m:redo")
		elif e.keycode in [KEY_LEFT,KEY_RIGHT]:mirror.spin(.17 if e.keycode==KEY_RIGHT else -.17)
		elif e.keycode in [KEY_UP,KEY_DOWN]:mirror.wheel(1 if e.keycode==KEY_DOWN else -1)
		elif e.keycode==KEY_BACKSPACE:
			if not typing:mirror.undo.append(mirror.state())
			g.new_name=g.new_name.left(-1) if typing else ""
			typing=true
		elif e.unicode>=32 and e.unicode<0x250 and not e.ctrl_pressed:
			if not typing:
				mirror.undo.append(mirror.state())
				mirror.redo.clear()
				g.new_name=""
			typing=true
			if g.new_name.length()<18:g.new_name+=String.chr(e.unicode)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:window_mode()
		elif e.keycode==KEY_F8 and g.started and g.menu in ["","pause"]:action("polish")
		elif e.keycode==KEY_F1 and g.started and g.menu in ["","worldbook","pause"]:
			if g.menu=="worldbook":g.show_screen("")
			else:g.worldbook.open()
		elif e.keycode==KEY_ESCAPE:back()
		elif g.menu=="":
			match e.keycode:
				KEY_F:action("press813")
				KEY_M:action("map")
				KEY_F2:photo=not photo
				KEY_F3:g.s.compact=not g.s.compact
				KEY_F4:action("mirror")
				KEY_Z:action("profession")
				KEY_X:action("classes")
				KEY_Y:g.academy.open()
				KEY_F7:g.academy.cast()
				KEY_F9:g.saga.open()
				KEY_F10:g.moped.handle()
				KEY_1:action("art:0")
				KEY_2:action("art:1")
				KEY_L:action("chronicle")
				KEY_I:action("pack")
				KEY_N:action("trail")
				KEY_H:action("lives")
				KEY_T:action("time")
				KEY_P:action("company")
				KEY_V:g.company.mount()
				KEY_U:g.closet.open(2)
				KEY_O:g.closet.open(3)
				KEY_B:action("people")
				KEY_G:action("expeditions")
				KEY_J:action("jobs")
				KEY_K:action("skills")
				KEY_TAB:action("tree88")
				KEY_C:action("card")
				KEY_R:g.battle.potion()
				KEY_E:g.interact()
				KEY_Q:g.battle.cast()
				KEY_CTRL,KEY_ALT:g.battle.dodge()
				KEY_HOME:g.yaw=0.
		elif g.menu=="dialog" and e.keycode>=KEY_1 and e.keycode<=KEY_4:
			var pick=e.keycode-KEY_1
			if pick<g.story.options.size():action("dialog:"+str(pick))
		elif g.menu=="dialog" and e.keycode in [KEY_ENTER,KEY_E] and g.story.options.size()==1:action("dialog:0")
		elif g.menu=="profession" and e.keycode==KEY_Z:action("close")
		elif g.menu=="classes" and e.keycode==KEY_X:action("close")
		elif g.menu in ["classes","skills","codex"] and e.keycode==KEY_TAB:action("tree88")
		elif g.menu=="expeditions" and e.keycode==KEY_G:back()
		elif g.menu=="pack" and e.keycode==KEY_M:action("purse")
		elif g.menu=="purse" and e.keycode in [KEY_M,KEY_I]:back()
		elif (g.menu=="pack" and (e.keycode==KEY_I or e.keycode==KEY_U and g.closet.tab==2 or e.keycode==KEY_O and g.closet.tab==3)) or (g.menu=="chronicle" and e.keycode==KEY_L) or (g.menu=="people" and e.keycode==KEY_B):back()
		elif (g.menu=="map" and e.keycode==KEY_M) or (g.menu=="skills" and e.keycode==KEY_K) or (g.menu=="jobs" and e.keycode==KEY_J) or (g.menu=="card" and e.keycode==KEY_C):back()
		elif g.menu=="title" and e.keycode==KEY_ENTER:action("continue" if g.saved else "choose")
		return
	if e is InputEventScreenTouch:
		touch=true
		if e.pressed:down(e.index,e.position)
		else:up(e.index)
	elif e is InputEventScreenDrag:drag(e.index,e.position,e.relative)
	elif e is InputEventMouseMotion:
		mouse=e.position
		drag(-1,mouse,e.relative)
	elif e is InputEventMouseButton:
		if g.menu=="create" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
			mirror.wheel(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
			return
		if e.button_index==MOUSE_BUTTON_LEFT:
			if e.pressed:down(-1,e.position)
			else:up(-1)
		elif e.button_index==MOUSE_BUTTON_RIGHT:
			if e.pressed and g.menu=="":
				if rose.quick(self,e.position):return
				look=-1
			else:look=-2
		elif e.pressed and g.menu=="" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var inward=e.button_index==MOUSE_BUTTON_WHEEL_UP
			if g.worldbook.d.get("eye",false) and not inward:
				g.worldbook.d.eye=false
				g.zoom=3.7
			elif inward and g.zoom<=3.71:g.worldbook.d.eye=true
			else:g.zoom=clampf(g.zoom+(-.5 if inward else .5),3.7,10.)
func down(id,p):
	for j in range(hot.size()-1,-1,-1):
		var h=hot[j]
		if h[0].has_point(p):
			if h[1]=="hit":
				attack_down=true
				action_key=id
				g.battle.attack()
			else:action(h[1])
			return
	if g.menu=="create" and mirror.area.has_point(p):mirror.dragging=id
	if g.menu!="":return
	if id!=-1 and p.x<W*.43:
		if joy==-2:
			joy=id
			joy_base=p
			joy_vec=Vector2.ZERO
	elif id==-1:
		attack_down=true
		action_key=id
		g.battle.attack()
	elif look==-2:look=id
func up(id):
	if mirror.dragging==id:mirror.dragging=-2
	if joy==id:
		joy=-2
		joy_vec=Vector2.ZERO
	if look==id:look=-2
	if action_key==id:
		action_key=-2
		attack_down=false
func drag(id,p,delta):
	if g.menu=="create" and id==mirror.dragging:mirror.spin(delta.x*.011)
	if joy==id:joy_vec=((p-joy_base)/65.).limit_length()
	if look==id and g.menu=="":
		g.yaw-=delta.x*.006
		g.elev=clampf(g.elev+delta.y*.004,-1.23 if g.worldbook.d.get("eye",false) else .065,1.22)
func action(id):
	if id=="westkai816" and g.started and g.menu=="pause":
		g.show_screen("")
		g.harbor.guide(g)
		return
	if id=="ost816" and g.started and g.menu=="pause":
		g.show_screen("")
		g.ost.guide(g)
		return
	if g.menu=="worldbook" and g.worldbook.typing!="" and not id in ["worldbook:rename","worldbook:cancel"]:return
	if id=="":return
	if id not in ["hit","roll","cast","drink"]:g.snd("tap")
	if g.started and not g.s.theo_found and id in ["lives","chronicle","thread"]:
		g.trail.hint()
		return
	var key=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	match key:
		"signs":g.signs.act(self,id)
		"guide","guidework","languages","langpage","language","read814":guide.act(self,id)
		"press813":
			if id=="press813":g.press813.open()
			elif id=="press813:guild" and g.menu=="dialog":g.press813.open(2)
			elif g.menu=="press813":g.press813.act(id)
		"riv813","guild813","front813","arts813":
			if g.menu=="press813":
				var index=["riv813","guild813","front813","arts813"].find(key)
				if index==g.press813.tab-1:[g.rivals813,g.guild813,g.frontier813,g.arts813][index].act(id)
		"focus813":g.arts813.observe()
		"pick811":rose.change(id)
		"frames":rose.cycle()
		"resolution":rose.resolution(self)
		"realms":
			if id=="realms":g.realms.open()
			else:g.realms.act(self,id)
		"packs87":g.packs87.action(self,id.get_slice(":",1))
		"dialog":
			if i<g.story.options.size():g.story.act(g.story.options[i][1])
		"map":
			cart.h=self
			cart.g=g
			cart.open()
			g.show_screen("map")
		"cart":cart.act(id)
		"arvenna816":g.arvenna.act(self,id)
		"charts816":g.charts.act(self,id)
		"economy816":g.economy.act(self,id)
		"academy":g.academy.open()
		"world86":g.world86.act(id.substr(8))
		"life86":g.life86.act(id.substr(7))
		"wild86":g.wild86.act(id.substr(7))
		"fieldbook":fieldbook.act(self,id)
		"fauna":
			if id=="fauna":fauna.open(self)
			else:fauna.act(self,id)
		"feeding":feeding.open(self)
		"feed":feeding.act(self,id)
		"lure":g.wild86.lure(id.get_slice(":",1))
		"routes86":g.routes86.act(id.substr(9))
		"loot86":g.loot86.act(id.substr(7))
		"worldbook":g.worldbook.act(id.substr(10))
		"city":g.city.act(id.substr(5))
		"hound":g.hound.act(id.substr(6))
		"change":g.change.act(id.substr(7))
		"moped":
			if id==key:g.moped.open()
			else:g.moped.act(id)
		"legion":
			if id==key:g.legion.open()
			else:g.legion.act(id)
		"domain":
			if id==key:g.domain.open()
			else:g.domain.act(id)
		"saga":
			if id==key:g.saga.open()
			else:g.saga.act(id)
		"acad":g.academy.act(id)
		"tree88":tree88.act(id)
		"codex":g.codex.open()
		"codexbox":g.closet.open(3)
		"cx":g.codex.ui.act(id)
		"job":g.beruf.act(id)
		"contract":g.contracts.act(id.substr(9))
		"pack":g.closet.open(0)
		"purse":purse.act(self,id)
		"packrings7":g.closet.open(2)
		"trail":g.trail.hint()
		"company":g.company.open()
		"i":g.closet.act(id)
		"v":g.lives.act(id)
		"p":g.company.act(id)
		"t":g.clockwork.act(id)
		"item":item=i
		"wear":g.inv.equip(item)
		"thread":g.quest.act("travel")
		"who":
			var k=g.atlas.FAMILIE[i]
			var home=k in g.atlas.HOUSE and not k in ["dhoran","teren"]
			if home and g.room!="rosen":k="rosen"
			g.walk_to(k)
		"slots","choose","continue","again":
			snapshots=[]
			for j in range(1,4):snapshots.append(g.inspect_slot(j))
			g.show_screen("slots")
		"slot","replace":
			g.choose_slot(i)
			if not snapshots[i-1].is_empty():
				if key=="slot":g.begin(-1)
				else:g.show_screen("reset")
			else:action("create")
		"create":mirror.start(self)
		"mirror":mirror.start(self,true)
		"m":mirror.act(id)
		"rename":
			if not typing:
				mirror.undo.append(mirror.state())
				mirror.redo.clear()
			typing=true
			g.new_name=""
		"startclass":
			mirror.commit()
			if g.menu=="choose":school.enter(self,true)
		"classes":school.enter(self)
		"cl":school.act(id)
		"art":g.classes.cast(i)
		"trackjob":
			if i in range(g.story.JOBS.size()):
				qi=i
				g.show_screen("jobs")
			else:action("jobs")
		"jobs":
			qi=-1
			for j in 8:
				if j in g.s.done:continue
				if qi<0:qi=j
				if g.story.ready(j):
					qi=j
					break
			if qi<0:qi=0
			g.show_screen("jobs")
		"skills":
			tab=0
			sk=g.s.build[tab]
			g.show_screen(key)
		"tt":
			tab=i
			sk=g.s.build[tab]
		"sk":sk=i
		"equip":
			if tab==2 and sk==2 and not g.s.theo_found:
				g.trail.hint()
				return
			if not sk in g.s.known[tab]:
				if g.s.lp<=0:
					g.toast("Mehr Lernpunkte gibt es für Stufen und Aufträge.")
					return
				g.s.known[tab].append(sk)
				g.s.lp-=1
				g.snd("loot")
			g.s.build[tab]=sk
			g.save_game()
		"q":qi=i
		"deliver":g.story.turn_in(qi)
		"quest":g.walk_to(g.story.goal(qi) if g.s.talked else "mira")
		"walkdirect":g.walk_to(id.get_slice(":",1))
		"dialogmira":g.walk_to("mira")
		"follow":
			if not g.route.is_empty():g.route.clear()
			elif g.track!="":g.walk_to(g.track)
			else:action("map")
		"interact":g.interact()
		"cast":g.battle.cast()
		"roll":g.battle.dodge()
		"drink":g.battle.potion()
		"begin":
			mirror.free_stages()
			g.begin(i)
		"quitnow":
			g.save_game()
			get_tree().quit()
		"back":back()
		"close":g.show_screen("")
		"home":g.to_title()
		"sound":
			g.optsound=not g.optsound
			g.save_game()
		"save":
			g.save_game()
			g.toast(g.latest_save)
		"warp":
			if g.room!="":g.leave()
			g.track=g.story.next_goal()
			g.a=g.START
			g.dog=g.a+Vector2(1,.7)
			g.yaw=0.
			g.elev=.148
			g.show_screen("")
			g.save_game()
		"screen":window_mode()
		"polish":
			g.s.outdoor_detail=not g.s.outdoor_detail
			g.polish.set_enabled(g.s.outdoor_detail)
			g.clockwork.apply()
			g.save_game()
			if g.menu=="":g.toast("Außenwelt   ·   "+("Detailmodus aktiv" if g.s.outdoor_detail else "Klassisch"))
		"shadows":
			g.s.shadow=not g.s.shadow
			g.clockwork.apply()
			g.save_game()
		"north":g.yaw=0.
		"licenses":
			g.show_screen(key)
			if not licenses:
				licenses=TextEdit.new()
				licenses.editable=false
				licenses.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
				licenses.add_theme_font_size_override("font_size",19)
				licenses.text=Engine.get_license_text()
				for f in ["GODOT-COPYRIGHT.txt","GODOT-AUTHORS.md","inter-OFL.txt","lora-OFL.txt"]:
					licenses.text+=String.chr(10)+FileAccess.get_file_as_string("res://LICENSES/"+f)
				add_child(licenses)
			licenses.show()
		_:g.show_screen(key)
func box(x,y,w,h,fill,border=Color.TRANSPARENT,r=10,thick=1):
	# Reuse native style resources across identical frames. Animated colours
	# use a bounded cache and never mutate a resource already queued to draw.
	var key=[fill,border,r,thick]
	var s=box_styles.get(key)
	if s==null:
		if box_styles.size()>=256:box_styles.clear()
		s=StyleBoxFlat.new()
		s.bg_color=fill
		s.border_color=border
		s.set_corner_radius_all(r)
		s.set_border_width_all(thick if border.a>0 else 0)
		box_styles[key]=s
	draw_style_box(s,Rect2(x,y,w,h))
func local814(value) -> String:
	var s=str(value)
	return g.lang814.line(s) if g!=null else s
func text(x,y,t,sz=21,col=white,f=body,mid=false,maxw=0,raw=false):
	t=str(t) if raw else local814(t)
	var length=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	if maxw>0 and length>maxw:
		sz=maxi(12,int(sz*maxw/length))
		length=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var p=Vector2(roundf(x-(length*.5 if mid else 0)),roundf(y+f.get_ascent(sz)))
	draw_string(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func para(x,y,t,width,sz=22,col=sub,lh=31):
	t=local814(t)
	var ln=""
	for wd in t.split(" "):
		if body.get_string_size(ln+" "+wd,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width and ln!="":
			text(x,y,ln,sz,col,body,false,0,true)
			ln=""
			y+=lh
		ln+=(" " if ln!="" else "")+wd
	if ln!="":text(x,y,ln,sz,col,body,false,0,true)
	return y+lh
func keyrect(x,y,w,h,id):
	var r=Rect2(x,y,w,h)
	if str(id)!="":hot.append([r,id])
	return r.has_point(mouse) and not touch
func btn(x,y,w,h,t,id,style=0,fs=21):
	var hi=keyrect(x,y,w,h,id)
	var fill=[tint,gold,Color("552d33"),panel][style]
	var border=[Color("8c704a"),Color("ffe2aa"),Color("bf6466"),edge][style]
	if hi:fill=fill.lightened(.12)
	box(x,y,w,h,fill,border,4)
	if w>=50 and h>=26:
		line(x+4,y+2,w-8,Color(white,.18 if hi or style==1 else .08))
		line(x+4,y+h-3,w-8,Color(ink,.3))
	text(x+w*.5,y+(h-fs*1.25)*.5,t,fs,[white,ink,Color("ffd4c7"),gold][style] if str(id)!="" else muted,bold,true,w-18)
func line(x,y,w,col=edge):
	draw_line(Vector2(x,y),Vector2(x+w,y),col,1,true)
func gem(x,y,r,c):
	var points=PackedVector2Array([Vector2(x,y-r),Vector2(x+r*.76,y),Vector2(x,y+r),Vector2(x-r*.76,y)])
	draw_colored_polygon(points,c)
func bar(x,y,w,h,ratio,col):
	box(x,y,w,h,Color("06111d"),Color.TRANSPARENT,4)
	if ratio>0:box(x,y,maxf(3.,w*clampf(ratio,0.,1.)),h,col,Color.TRANSPARENT,4)
func pane(title,subtitle):
	var x=cx-565
	var y=cy-322
	box(x-5,y-5,1140,654,Color("09060bde"),Color("614634"),10)
	box(x,y,1130,644,dark,edge,7,2)
	line(x+9,y+6,1112,Color(gold,.27))
	line(x+9,y+637,1112,Color(gold,.27))
	for side in [-1,1]:
		var px=x+565+side*563
		for pole in [-1,1]:
			var py=y+322+pole*320
			draw_texture_rect(rose.BRIAR,Rect2(px-(33 if side>0 else 0),py-(45 if pole>0 else 0),-side*33,-pole*45),false)
	draw_texture_rect(logo,Rect2(cx-22,y-20,44,44),false)
	text(x+34,y+19,title,35,white,serif)
	text(x+35,y+68,subtitle,18,gold,bold,false,657 if g.menu=="pack" else 965)
	btn(x+1038,y+26,61,56,"×","back",3,31)
	line(x+33,y+104,1063)
	return Vector2(x+34,y+122)

func _draw():
	if g==null:return
	W=size.x
	H=size.y
	cx=W/2.
	cy=H/2.
	pad=clampf((W-1280.)*.17+27.,27.,82.)
	hot.clear()
	if g.smith.active():return
	if g.started and g.harbor.mode!="":
		g.harbor.overlay(self)
		return
	if g.started and g.ost.active:
		g.ost.overlay(self)
		return
	if not g.started or g.menu=="load":
		var k=maxf(W/title_pic.get_width(),H/title_pic.get_height())
		var span=title_pic.get_size()*k
		draw_texture_rect(title_pic,Rect2((size-span)/2.,span),false)
		for j in 38:
			draw_rect(Rect2(j*W/58.,0,W/58.+.3,H),Color(.01,.05,.1,.54*pow(1.-j/38.,1.1)))
		if g.menu=="title":home()
		elif g.menu=="load":
			text(.073*W,cy-40,"Aurecanto",54,gold,serif)
			text(.074*W,cy+35,"Am Südweg wird es hell …",23,white)
	if g.menu=="" and g.started:
		play()
		if not photo:
			if not g.s.compact or touch:g.codex.ui.hotbar(self,false)
			if g.academy.trial():g.academy.overlay(self)
			g.saga.overlay(self)
			g.moped.overlay(self)
			g.worldbook.hud(self)
			g.change.hud(self)
			tree88.tracker(self)
			rose.monitor(self)
	elif g.menu=="site_e1":g.arvenna.site.overlay(self)
	elif g.menu=="survey816":g.arvenna.overlay(self)
	elif g.menu not in ["title","load"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.045,.085,.09 if g.menu=="dialog" else .48))
		match g.menu:
			"dialog":dialogue()
			"expeditions":g.contracts.book(self)
			"jobs":journal()
			"moped":g.moped.draw(self)
			"worldbook":g.worldbook.draw(self)
			"loot86":g.loot86.draw(self)
			"fauna":fauna.draw(self)
			"fieldbook":fieldbook.draw(self)
			"feeding":feeding.draw(self)
			"legion":g.legion.draw(self)
			"domain":g.domain.draw(self)
			"saga":g.saga.draw(self)
			"academy":g.academy.draw(self)
			"codex":g.codex.ui.draw(self)
			"profession":g.beruf.draw(self)
			"tree88":tree88.draw(self)
			"skills":skills()
			"map":cart.draw()
			"arvenna816":g.arvenna.draw(self)
			"charts816":g.charts.draw(self)
			"economy816":g.economy.draw(self)
			"realms":g.realms.draw(self)
			"quick811":rose.picker()
			"press813":g.press813.draw(self)
			"slots":slots()
			"pack":g.closet.draw()
			"purse":purse.draw(self)
			"company":g.company.draw()
			"lives":g.lives.draw()
			"time":g.clockwork.panel_time()
			"people":relations()
			"chronicle":chronicle()
			"create":mirror.draw()
			"card":card()
			"roses":roses()
			"help","credits":info()
			"choose":school.draw(self,true)
			"classes":school.draw(self)
			"pause":pause()
			"languages":guide.languages(self)
			"signs":g.signs.draw(self)
			"packs87":g.packs87.draw(self)
			"reset","quit":confirm()
			"licenses":
				licenses.position=pane("Lizenzen","Godot   /   Schriften und Bibliotheken")
				licenses.size=Vector2(1062,490)
	if g.msgtime>0 and (g.menu!="" or not photo) and g.menu in ["","pause","skills","title","time","lives","company","map","press813","charts816","economy816","arvenna816"]:
		var w=clampf(bold.get_string_size(local814(g.msg),HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+46,180,630)
		var y=(H-294 if touch or not g.s.compact else (H-236 if g.near!="" else H-180)) if g.menu=="" else (H-55 if g.menu=="press813" else H-62)
		box(cx-w/2.,y,w,46,dark,edge,22)
		text(cx,y+10,g.msg,19,gold,bold,true,w-20)

func home():
	var x=W*.071
	var y=cy-195
	text(x+3,y,"N E S T 8 4     /     A U R E C A N T O",17,gold,bold)
	text(x,y+30,"HEIMWEG",83,white,serif,false,W*.38)
	line(x+3,y+145,382,gold)
	gem(x+194,y+145,8,gold)
	text(x+3,y+163,"Arvenna  ·  E2 Wege",28,gold,serif)
	btn(W-pad-290,26,290,50,"Sprache  ·  "+g.lang814.label(),"languages",3,18)
	btn(x+3,y+245,355,66,"Weiterspielen" if g.saved else "Reise beginnen","continue" if g.saved else "choose",1,25)
	if g.saved:btn(x+3,y+325,355,57,"Neue Reise","again",3)
	btn(x+3,y+397 if g.saved else y+325,172,54,"Steuerung","help",0,19)
	btn(x+186,y+397 if g.saved else y+325,172,54,"Beenden","quit",0,19)
	text(x+4,H-45,"0.8.16 · ALPHA    /    STRG + H   WESTKAI    /    STRG + K   KLEEHAGEN    /    ESC   WEGWEISER",15,sub,bold)
	btn(W-pad-148,H-68,148,48,"Mitwirkende","credits",3,16)
func confirm():
	var reset=g.menu=="reset"
	box(cx-387,cy-142,774,284,dark,edge,16,2)
	text(cx,cy-103,"Neue Reise beginnen?" if reset else "Heimweg beenden?",34,white,serif,true)
	text(cx,cy-36,"Mit der Klassenwahl überschreibst du Platz %d."%g.slot if reset else "Du kannst beim nächsten Start weiterspielen.",21,sub,body,true)
	btn(cx-332,cy+43,314,58,"Abbrechen","back",1)
	btn(cx+18,cy+43,314,58,"Zur Auswahl" if reset else "Beenden","create" if reset else "quitnow",2)

func icon(id,p,c,k=1.):
	draw_set_transform(p,0,Vector2(k,k))
	var pts=[]
	match id:
		"sword":
			pts=[[-20,20,-7,7],[-16,0,0,16],[-6,5,12,-16],[12,-16,21,-21],[21,-21,16,-11],[16,-11,-4,8]]
			draw_colored_polygon(PackedVector2Array([Vector2(-7,6),Vector2(12,-16),Vector2(21,-21),Vector2(16,-11),Vector2(-5,8)]),c)
		"spell":
			for i in 5:draw_circle(Vector2(0,-9).rotated(i*TAU/5.),9,c,false,2,true)
			gem(0,0,7,c)
			draw_arc(Vector2.ZERO,22,0,TAU,42,c,1.5,true)
		"arrow":
			pts=[[-20,20,20,-20],[10,-20,20,-20],[20,-20,20,-10],[-19,10,-10,19],[-21,3,7,17],[7,17,-8,-14],[-8,-14,-21,3]]
		"potion":
			draw_circle(Vector2(0,5),13,c,false,3,true)
			draw_circle(Vector2(0,8),8,c)
			pts=[[-4,-8,-4,-15],[4,-8,4,-15],[-7,-16,7,-16]]
		"roll":pts=[[-14,-11,-3,0],[-3,0,-14,11],[1,-11,12,0],[12,0,1,11]]
	for l in pts:draw_line(Vector2(l[0],l[1]),Vector2(l[2],l[3]),c,3.8,true)
	draw_set_transform(Vector2.ZERO)
func orb(id,pos,r,col,kind,label,cd=0.):
	var focus=keyrect(pos.x-r,pos.y-r,2*r,2*r,id)
	draw_circle(pos,r,dark)
	draw_circle(pos,r-4,Color(col,.3 if focus else .12))
	draw_arc(pos,r-2,0,TAU,54,col if cd<=0 else sub,2.4,true)
	if cd>0:text(pos.x,pos.y-18,"%.1f"%cd,24,sub,bold,true)
	else:icon(kind,pos-Vector2(0,7),col,r/50.)
	text(pos.x,pos.y+r*.42-2,label,15,white,bold,true,r*1.52)

func tag_at(p,height,title,col,health=-1.,seal=-1):
	var v=g.v3(p,height)
	if g.cam.is_position_behind(v):return
	var pt=g.cam.unproject_position(v)
	if pt.x<20 or pt.x>W-20 or pt.y<88 or pt.y>H-25:return
	var extra=28 if seal>=0 else 0
	var w=bold.get_string_size(local814(title),HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+23+extra
	pt.x=clampf(pt.x,w*.5+4,W-w*.5-4)
	var r=Rect2(pt.x-w/2.,pt.y-30,w,38)
	for i in 4:
		var clash=false
		for other in nameboxes:
			if r.intersects(other):
				clash=true
				break
		if not clash:break
		if i==3 or r.position.y<130:return
		pt.y-=40
		r.position.y-=40
	nameboxes.append(r)
	box(pt.x-w/2.,pt.y-30,w,31,dark,Color(g.signs.color(seal),.68) if seal>=0 else Color.TRANSPARENT,8)
	if seal>=0:g.signs.put(self,seal,Vector2(pt.x-w*.5+17,pt.y-16),26)
	text(pt.x+extra*.5,pt.y-26,title,17,col,bold,true)
	if health>=0:bar(pt.x-w/2.,pt.y,w,6,health,Color("d24145"))
func _opponent_panel(compact):
	# A visible enemy near the crosshair. Neither map detection nor lock-on.
	if g.academy.trial():return null
	var cost=INF
	var focus=null
	for u in g.units:
		if not u.has("threat812") or u.hp<=0 or u.has("dummy") or not u.ob.visible:continue
		var dist=u.p.distance_to(g.a)
		if dist>14 or not g.battle._hostile(u):continue
		var pt=g.v3(u.p,1.)
		if not g.cam.is_position_in_frustum(pt):continue
		var dx=absf(g.cam.unproject_position(pt).x-cx)
		var score=dist+dx*.022-(2. if u.anger else 0.)
		if score<cost:
			cost=score
			focus=u
	if focus==null:return null
	var meta=focus.threat812
	var gift=focus.gift812
	var y=(69 if compact else 140)+(35 if g.change.below() else 0)
	var w=minf(W-635,518)
	if w<350:return null
	var x=cx-w*.5
	var height=91 if gift!="" else 64
	nameboxes.append(Rect2(x-2,y-2,w+4,height+4))
	box(x,y,w,height,rose.VEIL,rose.BRASS,5)
	var tint=red if meta.tag=="Boss" else (gold if meta.tag=="Elite" else white)
	draw_texture_rect(rose.CROWN,Rect2(x+5,y+5,53,53),false)
	text(x+31,y+16,meta.rank,23,tint,serif,true)
	text(x+63,y+5,focus.get("label",g.Names.get(focus.id,focus.id)),19,white,serif,false,w-212)
	text(x+w-76,y+8,"%s   ·   St. %d"%[meta.tag,meta.level],14,tint,bold,true,141)
	bar(x+64,y+32,w-79,6,float(focus.hp)/focus.maxhp,Color("d24145"))
	text(x+64,y+42,"%d / %d LP"%[focus.hp,focus.maxhp],13,sub,bold,false,130)
	text(x+w-139,y+42,"Gefahr %s   ·   LP +%d %%   ·   Angriff +%d %%"%[meta.rank,meta.hp_pct,meta.hit_pct],13,gold,bold,true,251)
	if gift!="":
		line(x+13,y+63,w-26,rose.BRASS)
		text(cx,y+68,gift+"    ·    "+g.battle.Threat.SKILLS[gift],14,rose.PALE,bold,true,w-23)
	return focus

func play():
	if photo:return
	var condensed=g.s.compact and not touch
	nameboxes=[Rect2(0,0,pad+338,193),Rect2(W-pad-480,0,500,83),Rect2(W-pad-164,80,170,170)]
	var s=g.s
	var b=g.battle
	if condensed:nameboxes=[Rect2(0,0,303,185),Rect2(cx-338,0,730,67),Rect2(W-275,0,275,350),Rect2(0,H-119,W,119)]
	for k in g.npcs:
		var n=g.npcs[k]
		var d=g.a.distance_to(n.p)
		if d>15 or not n.ob.visible:continue
		if k=="leave" and d<1.6:continue
		if g.room=="" and g.POP.has_point(n.p) and (not g.gate_open or g.a.y>11.5 or g.a.x<14):continue
		if n.item and d>6. and k!=g.track:continue
		var shown=g.signs.permitted(g,k,d)
		if not shown and k!=g.near:continue
		var seal=g.signs.badge(g,k,n) if shown else -1
		var ytag=(2.65 if k in ["gilde","taverne","schmiede","haus","rosen","wagon","trailer"] else 1.94) if n.item else (1.20 if k=="lostfriend" else 2.45)
		tag_at(n.p,ytag,n.title,gold if k==g.near or k==g.track else white,-1.,seal)
	var focus=_opponent_panel(condensed)
	for u in g.units:
		if u.hp<=0 or u.p.distance_to(g.a)>14:continue
		if u.id in ["armor","crossbow"] and s.rose!=-1:continue
		if is_same(u,focus) and u.wind<=0.:continue
		var title=u.get("label",g.Names.get(u.id,u.id))
		var tint=white
		if u.has("species") and u.wind>0:
			title="Donnerhall" if u.gift812=="Donnerhall" and u.move_name=="ring" else ("Nachschuss" if u.get("repeat_move",false) and u.move_name=="bolt" else u.species[5])
		elif u.has("threat812") and not u.has("dummy"):
			title+="  ·  %s %d"%[u.threat812.rank,u.threat812.level]
			if u.gift812!="":
				title+="  ✦"
				tint=gold
		tag_at(u.p,u.get("tag_y",5.44 if u.id=="titan" else 3.87 if u.id in ["boss","dragon"] else (2.40 if u.id in ["armor","crossbow"] else 1.65)),title,red if u.wind>0 else tint,float(u.hp)/u.maxhp)
	for f in b.floats:
		var v=g.v3(f.p,2.08+(1.-f.time)*1.3)
		if not g.cam.is_position_behind(v):
			var pos=g.cam.unproject_position(v)
			text(pos.x+2,pos.y+2,f.text,25,ink,bold,true)
			text(pos.x,pos.y,f.text,25,f.color,bold,true)
	if b.hurts>0:draw_rect(Rect2(Vector2.ZERO,size),Color(.94,.15,.06,b.hurts*.43))
	if condensed:
		rose.draw(self)
		g.press813.hud(self)
		return
	box(pad,24,333,102,dark,edge,15)
	keyrect(pad,24,333,102,"card")
	draw_circle(Vector2(pad+48,75),35,ink)
	draw_arc(Vector2(pad+48,75),33,0,TAU,64,gold,1.5,true)
	text(pad+48,49,g.RANKS[s.rank],31,gold,serif,true)
	text(pad+48,86,"RANG",11,gold,bold,true)
	text(pad+98,36,"Stufe %d"%s.lv,19,white,bold)
	text(pad+197,37,"%d / %d LP"%[s.hp,g.maxhp()],17,white,bold,false,122)
	bar(pad+98,67,211,12,float(s.hp)/g.maxhp(),Color("d94c43"))
	bar(pad+98,85,211,10,float(s.mp)/g.maxmp(),Color("38b9d1"))
	bar(pad+98,103,211,5,float(s.xp)/g.needxp(),gold)
	var place=g.track
	var name=g.title_for(place)
	var dist=roundi(g.a.distance_to(g.target(place)))
	var targettext="Ziel wählen" if place=="" else name+"   ·   "+str(dist)+" m"
	btn(pad,137,333,54,("Stopp    /    " if not g.route.is_empty() else "Ziel   ")+targettext,"follow",3,18)
	var rx=W-pad
	btn(rx-885,24,143,55,"Inventar  I","pack",0,18)
	btn(rx-735,24,134,55,"Leben  H" if s.theo_found else "Spur  N","lives" if s.theo_found else "trail",3 if s.theo_found or s.done.is_empty() else 1,18)
	btn(rx-594,24,112,55,"Lina  L" if s.theo_found else "Gilde  C","chronicle" if s.theo_found else "card",3,18)
	nameboxes.append(Rect2(rx-890,0,696,135))
	box(rx-885,87,450,40,dark,Color.TRANSPARENT,9)
	keyrect(rx-885,87,450,40,"time")
	btn(rx-428,87,145,40,"Reich   P","company",3,16)
	btn(rx-276,87,96,40,"Zeit  T","time",0,16)
	text(rx-660,96,g.atlas.title()+"   /   "+g.clockwork.time_label(),16,sub,bold,true,416)
	btn(rx-475,24,147,55,"Aufträge"+("" if touch else "  J"),"jobs",0,19)
	btn(rx-320,24,134,55,"Baum"+("" if touch else "  Tab"),"tree88",3,18)
	btn(rx-178,24,108,55,"Karte"+("" if touch else "  M"),"map",0,19)
	btn(rx-62,24,62,55,"II","pause",3,21)
	var mp=Vector2(rx-82,175)
	minimap(mp)
	if place!="":
		var dir=g.a.direction_to(g.target(place)).rotated(g.yaw)
		if dist>3:
			var dp=mp+dir*68
			g.signs.put(self,g.signs.kind(place),dp,28)
	
	if g.near!="":
		var n=g.npcs[g.near]
		btn(cx-157,H-239,314,60,("" if touch else "E    ·    ")+n.title,"interact",1,22)
	var jpos=joy_base if joy!=-2 else Vector2(pad+104,H-124)
	if touch:
		draw_circle(jpos,74,Color(ink,.55))
		draw_arc(jpos,71,0,TAU,64,Color(white,.65),2,true)
		draw_circle(jpos+joy_vec*46,30,Color(white,.75))
	else:
		box(pad,H-74,361,47,dark,Color.TRANSPARENT,11)
		text(pad+16,H-63,"WASD  Laufen    /    Rechts ziehen  Kamera",16,white,bold,false,332)
	orb("hit",Vector2(rx-63,H-97),62,gold,"sword","Hieb" if touch else "Klick")
	orb("cast",Vector2(rx-183,H-147),55,cyan,"spell","Kunst" if touch else "Q",b.cd)
	orb("roll",Vector2(rx-282,H-77),43,white,"roll","Rolle" if touch else "Strg",b.dashcd)
	orb("drink",Vector2(rx-61,H-231),43,green,"potion",("" if touch else "R · ")+str(s.pots))
	school.hotbar(self,false)
	box(cx-171,H-129,342,44,dark,edge,18)
	text(cx,H-119,"%s    ·    %d / %d Mana"%[b.skill_name(),s.mp,g.maxmp()],17,cyan,bold,true,315)

func _map_line(p,offset,along,across,origin,lo,hi,width):
	var d=offset*2.85
	if absf(d)>65.:return
	var span=sqrt(4225.-d*d)
	var begin=maxf(-span,(lo-origin)*2.85)
	var end=minf(span,(hi-origin)*2.85)
	if begin>=end:return
	var center=p+across*d
	draw_line(center+along*begin,center+along*end,Color("387591") if width>2. else Color("8a8356"),width*2.85*1.65)

func minimap(p):
	keyrect(p.x-79,p.y-78,158,156,"map")
	if g.s.compact and not touch:draw_texture_rect(rose.CROWN,Rect2(p-Vector2.ONE*90,Vector2.ONE*180),false)
	else:draw_circle(p,77,dark)
	draw_circle(p,70,Color("23493f"))
	var scale_factor=2.85
	for j in 5:
		draw_arc(p,68-j*13,0,TAU,42,Color(white,.1),1,true)
	# Clip three long streets and the two river banks analytically to the
	# compass. Avoid ~400 projected samples and array allocations per redraw.
	if g.room=="":
		var down=Vector2.DOWN.rotated(g.yaw)
		var right=Vector2.RIGHT.rotated(g.yaw)
		_map_line(p,-g.a.x,down,right,g.a.y,-65.,66.,1.6)
		_map_line(p,-g.a.y,right,down,g.a.x,-65.,66.,1.3)
		_map_line(p,22.-g.a.y,right,down,g.a.x,-65.,-2.,4.6)
		_map_line(p,22.-g.a.y,right,down,g.a.x,3.,66.,4.6)
	if not g.route.is_empty():
		var prev=Vector2.ZERO
		for step in g.route:
			var cur=(step-g.a).rotated(g.yaw)*scale_factor
			if cur.length()>69:break
			draw_line(p+prev,p+cur,gold,2.4,true)
			prev=cur
	for key in g.npcs:
		if key.begins_with("find86_"):continue
		var obj=g.npcs[key]
		if not obj.ob.visible:continue
		var delta=(obj.p-g.a).rotated(g.yaw)*scale_factor
		if delta.length()<66:g.signs.dot(self,g,key,obj,p+delta)
	draw_arc(p,73,0,TAU,64,gold,1.8,true)
	var north=p+Vector2.UP.rotated(g.yaw)*64
	draw_circle(north,11,ink)
	text(north.x,north.y-9,"N",14,white,bold,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-12),p+Vector2(8,9),p+Vector2(0,5),p+Vector2(-8,9)]),gold)

func dialogue():
	var t=g.story
	var x=cx-540
	var y=H-363
	box(x,y,1080,330,dark,edge,16,2)
	draw_texture_rect(logo,Rect2(x+29,y+26,61,61),false)
	text(x+112,y+20,t.tag+("   /   Ruf %+d"%g.atlas.rep(g.near) if g.near in g.atlas.FAMILIE else ""),17,gold,bold,false,850)
	text(x+111,y+43,t.who,31,white,serif,false,845)
	btn(x+991,y+20,60,54,"×","close",3,30)
	line(x+30,y+103,1020)
	para(x+35,y+121,t.words,1010,22,white,31)
	var n=t.options.size()
	var width=(1020-(n-1)*12)/float(n)
	for i in n:
		var act=t.options[i]
		var danger=act[1] in ["enemy","warn"]
		var lab=("" if touch else str(i+1)+"   ")+act[0]
		btn(x+30+i*(width+12),y+241,width,62,lab,"dialog:"+str(i),2 if danger else (1 if i==0 else 0),20)

func pause():
	guide.draw(self)
func info():
	var help=g.menu=="help"
	var p=pane("Steuerung" if help else "Mitwirkende","Aurecanto   /   Prolog   /   Heimweg  0.8.16 · Alpha")
	if help:
		var lines=[
			["Laufen","W A S D   ·   Umschalt zum Rennen","Pos1  Nordblick"],
			["Kamera","Rechts ziehen   ·   Mausrad zoomt","F3 HUD   ·   Shift+F3 FPS"],
			["Angriff","Linksklick oder Leertaste halten","M  Wegführung"],
			["Kunst / Ausweichen","Q   /   Strg oder Alt","Rote Kreise meiden"],
			["Reden / Sammeln","E   ·   Antwort 1 bis 4","Auch an Türen"],
			["Trank / Inventar","R   /   I   ·   Im Inventar öffnet M die Münzen","L  Linas Chronik"],
			["Menüs","M Karte   ·   J Aufträge   ·   Tab Skillbaum","F1 Welt   ·   Shift+F1 Atlas"],
			["Pause / Gildenkarte","Esc   /   C     ·     F11 Vollbild","B  Persönlicher Ruf"]]
		for i in lines.size():
			var y=p.y+51*i
			if i%2==0:box(p.x,y,1062,47,panel)
			text(p.x+14,y+10,lines[i][0],20,gold,bold)
			text(p.x+269,y+10,lines[i][1],20,white)
			text(p.x+782,y+10,lines[i][2],19,sub)
		text(p.x+3,p.y+421,"N Spur / Theo    ·    H Lebenswege    ·    T Zeit    ·    P Reich    ·    V Reiten    ·    U Ringe    ·    O Itembox",18,gold,bold,false,1054)
		text(p.x+3,p.y+460,"F6 Grimoire   ·   F5 Leiste   ·   X Klassen   ·   Z Berufe   ·   Y Akademie   ·   F7 Legende   ·   F9 Abenteuer   ·   F10 Moped",18,sub,body,false,1050)
	else:
		var rows=[["Welt & Buchvorlage","Saschas „Die schwarzen Rosen“   /   Stand nach Kapitel 256"],["Spiel und Umsetzung","NEST84 mit ChatGPT   /   3D-Modelle und Welt in Godot"],["Illustration","KI-generiertes Titelbild für Heimweg"],["Technik","Godot 4.8   ·   © Godot Engine contributors, MIT-Lizenz"],["Schriften","Inter und Lora   ·   SIL Open Font License"],["Ausgabe","Eigenständiger Spielprolog mit neu erfundenen Szenen und Stadtplan"]]
		for i in rows.size():
			text(p.x,p.y+16+i*61,rows[i][0],20,gold,bold)
			text(p.x+270,p.y+16+i*61,rows[i][1],20,white,body,false,784)
		btn(p.x,p.y+405,470,56,"Lizenztexte anzeigen","licenses",3)
func card():
	var s=g.s
	var p=pane("Meine Gildenkarte","Abenteurergilde   /   Aurecanto   /   Fähigkeit „Grenzenlos“")
	btn(p.x+742,p.y-89,236,48,"Post bei Mira  ·  "+str(g.realms.d.unread) if g.realms.d.unread else "Briefarchiv","realms:news",3,18)
	var x=p.x
	var y=p.y+15
	box(x,y,396,432,panel,edge,14)
	draw_texture_rect(logo,Rect2(x+139,y+28,118,118),false)
	text(x+198,y+157,"Rang "+g.RANKS[s.rank],44,gold,serif,true)
	text(x+198,y+226,s.name+"   ·   Stufe "+str(s.lv),23,white,bold,true,364)
	bar(x+51,y+287,294,12,float(s.xp)/g.needxp(),gold)
	text(x+198,y+314,"%d / %d Erfahrung"%[s.xp,g.needxp()],19,sub,body,true)
	text(x+198,y+366,"%s   /   %d Tränke"%[Coins.short(s.coins),s.pots],21,white,bold,true,376)
	var marks=0
	for group in s.known:marks+=group.size()
	var info=[
		["Schwarze Rosen",g.story.rel()],
		["Abgeschlossene Aufträge","%d von 8"%s.done.size()],
		["Gelernte Künste","%d von 64"%marks],
		["Lernpunkte",str(s.lp)],
		["Schwertstufe",str(s.power)],
		["Besiegte Gegner",str(s.kill)]]
	for i in info.size():
		var yy=y+5+i*48
		text(x+433,yy,info[i][0],20,sub)
		text(x+838,yy,info[i][1],21,gold,bold)
		line(x+433,yy+36,622,Color("344655"))
	para(x+433,y+298,"Ein Aufstieg ist freiwillig. Sprich nach fünf Aufträgen mit Mira für Rang E, nach acht für Rang D.",610,19,white,26)
	btn(x+433,y+384,164,55,"Zur Gilde","dialogmira",3,18)
	btn(x+607,y+384,214,55,"Schwarze Rosen","roses",3,18)
	btn(x+831,y+384,220,55,"Skill-Schmiede","skills",1,18)

func journal():
	var s=g.s
	var st=g.story
	var p=pane("Auftragsbuch","%d von 8 Gildenaufträgen abgerechnet. Bei Mira holst du deinen Lohn."%s.done.size())
	btn(p.x+510,p.y-95,205,53,"Theo   N" if s.theo_found else "Die Spur   N","trail",3,18)
	btn(p.x+732,p.y-95,237,53,"Expeditionen   G","expeditions",3,19)
	for i in 8:
		var done=i in s.done
		var ok=st.ready(i)
		var y=p.y+i*60
		var h=keyrect(p.x,y,506,54,"q:"+str(i))
		box(p.x,y,506,54,tint if qi==i or h else panel,gold if qi==i else Color.TRANSPARENT)
		gem(p.x+24,y+27,10,green if done else gold if ok else muted)
		text(p.x+46,y+13,st.JOBS[i][0],20,white,bold,false,323)
		text(p.x+394,y+15,"Fertig" if done else ("Abgeben" if ok else st.progress(i)),18,green if done else gold,bold)
	var x=p.x+545
	var y=p.y
	var q=st.JOBS[qi]
	text(x,y+6,q[0],32,white,serif,false,510)
	para(x,y+74,q[1],499,22,sub)
	text(x,y+174,"Fortschritt   "+st.progress(qi),20,green if st.ready(qi) else white,bold)
	bar(x,y+213,500,10,float(st.count(qi))/st.total(qi),green)
	text(x,y+248,"Lohn",21,gold,bold)
	text(x,y+286,"%s   ·   %d EP   ·   1 Lernpunkt"%[Coins.full(q[3]),q[4]],21,white)
	var paid=qi in s.done
	var here="mira" in g.npcs and g.a.distance_to(g.npcs.mira.p)<=3.2 and st.ready(qi) and s.talked
	text(x,y+357,"Bereits abgerechnet." if paid else ("Erst mit Mira sprechen." if not s.talked else ("Abgabe bei Mira in der Gilde." if st.ready(qi) else "Die Markierung führt dich zum Ziel.")),19,sub)
	btn(x,y+400,503,64,"Zurück" if paid else ("Lohn abholen" if here else ("Zur Gilde laufen" if st.ready(qi) or not s.talked else "Zum Ziel laufen")),"close" if paid else ("deliver" if here else "quest"),0 if paid else 1)

func skills():
	var s=g.s
	var b=g.battle
	var p=pane("Skill-Schmiede","%d freie Lernpunkte   /   Deine Q-Kunst bleibt beim Klassenwechsel erhalten."%s.lp)
	btn(p.x+332,p.y-103,164,45,"Skillbaum   Tab","tree88",1,17)
	btn(p.x+506,p.y-103,151,45,"Grimoire","codex",3,16)
	btn(p.x+666,p.y-103,176,45,"Klassen   X","classes",3,17)
	btn(p.x+850,p.y-103,141,45,"Berufe   Z","profession",3,17)
	for j in 4:
		btn(p.x+j*268,p.y,258,53,titles[j],"tt:"+str(j),1 if j==tab else 0)
	var tx=p.x+575
	var y=p.y+70
	var half=int(sk/8)
	for i in range(8*half,mini(b.SK[tab].size(),8*(half+1))):
		var yy=y+(i%8)*45
		var row=b.SK[tab][i]
		var active=i==s.build[tab]
		var known=i in s.known[tab]
		var on=keyrect(p.x,yy,538,41,"sk:"+str(i))
		box(p.x,yy,538,41,tint if sk==i or on else panel,gold if sk==i else Color.TRANSPARENT,8)
		text(p.x+14,yy+10,row[0],20,white,bold,false,177)
		text(p.x+206,yy+11,school.BOOK[i][0] if tab==0 else row[1],18,sub,body,false,188)
		text(p.x+406,yy+11,"Aktiv" if active else ("Gelernt" if known else "1 Punkt"),18,green if active else (cyan if known else gold),bold)
	for half_i in 2:
		var id="sk:"+str(half_i*8) if b.SK[tab].size()>8 else ""
		btn(p.x+half_i*271,y+365,263,38,"Künste 1 – 8" if half_i==0 else "Künste 9 – 16",id,3 if half_i!=half else 1,16)
	var skill=b.SK[tab][sk]
	text(tx,y+2,skill[0],31,gold,serif)
	para(tx,y+51,skill[2],474,21,white,29)
	var learned=sk in s.known[tab]
	var equipped=sk==s.build[tab]
	var mode="Erst Theo finden" if tab==2 and sk==2 and not s.theo_found else "Ausgerüstet" if equipped else ("Ausrüsten" if learned else "Lernen & ausrüsten")
	btn(tx,y+124,478,54,mode,"" if equipped else "equip",0 if equipped else 1)
	text(tx,y+186,"Meisterschaft   %d / 10      ·      %d / 50 Einsätze"%[g.inv.mastery(tab,sk),s.training.get(tab*20+sk,0)],16,gold,bold)
	line(tx,y+214,480)
	text(tx,y+224,"Aktiv   /   "+b.skill_name()+"   ·   %d Mana"%b.cost(),21,cyan,bold,false,477)
	for j in 4:
		text(tx,y+268+j*32,titles[j],18,sub)
		text(tx+190,y+268+j*32,b.SK[j][s.build[j]][0],19,white,bold)


func roses():
	var s=g.s
	var p=pane("Das Haus der Schwarzen Rosen","Aurecanto   /   Privatanwesen   /   "+g.story.rel())
	var x=p.x
	var y=p.y
	var entries=[
		["Die Familie","Asgard, Yuna und Liora leben hier mit Elian und Alva. Tavia und Asgard bilden eine eingetragene Zweiergruppe."],
		["Unter einem Dach","Zum Haushalt gehören auch Elou, Sabela, Mareva, Rike, Elin und Hasko. Herr Oskar, der Lich, hilft bei der Garderobe."],
		["Am Tor","Dhoran, Brannok, Kareth, Ravna und Teren halten Wache. 33 Rüstungen schützen das Grundstück, fünf davon mit Armbrüsten."],
		["Unterwegs","Der große Manawagen steht beim alten Anhänger. Tavia fährt einen Manastuhl. Das Küstenschiff „Heimkehr“ ist noch in der Werft."]]
	for i in 4:
		var xx=x+float(i%2)*539
		var yy=y+floori(i/2.)*158
		text(xx,yy,entries[i][0],25,gold,serif)
		para(xx,yy+40,entries[i][1],502,19,white,25)
	line(x,y+315,1062)
	var hint="Melde dich bei Brannok am Tor."
	var goal="brannok"
	if s.rose<0:
		hint="Ravna kann dir helfen, die Fehde zu beenden."
		goal="ravna"
	elif s.rose>0:
		hint="Die Rosen stehen zu dir. Du verursachst 25 % mehr Schaden."
		goal="asgard"
	elif s.welcome:
		if not s.dog or s.fix:
			hint="Besuche Asgard im Hof. Nimm Theo mit."
			goal="asgard"
		elif s.favor and not s.wire:
			hint="Untersuche den Manawagen mit Theo."
			goal="wagon"
		else:
			hint="Sprich mit Tavia im Hof."
			goal="tavia"
	text(x,y+336,hint,21,cyan,bold)
	btn(x,y+398,514,60,"Zum Ziel laufen","walkdirect:"+goal,1)
	btn(x+536,y+398,520,60,"Ruf bei den 17 Bewohnern   ·   B","people",3)

func slots():
	var p=pane("Deine Reisen","Drei unabhängige Spielstände   /   Zum Wechseln kannst du jederzeit über Esc zum Titelbild zurückkehren.")
	for j in 3:
		var s=snapshots[j]
		var y=p.y+j*146
		box(p.x,y,1062,130,panel,edge,12)
		text(p.x+30,y+39,"0"+str(j+1),35,gold,serif)
		if s.is_empty():
			text(p.x+119,y+46,"Freier Platz",25,sub,serif)
			btn(p.x+721,y+34,309,62,"Neue Reise","slot:"+str(j+1),1)
		else:
			text(p.x+119,y+22,s.get("name","Wanderer")+"   ·   Stufe %d   ·   Rang %s"%[s.get("lv",1),g.RANKS[s.get("rank",0)]],24,white,serif,false,562)
			var note="Aus 0.%d übernehmen  ·  Original bleibt erhalten"%s.schema if not s.has("theo_found") else "Aus 0.3.1 übernehmen  ·  Original bleibt erhalten" if not s.has("portrait") else "Aus 0.4 übernehmen  ·  Original bleibt erhalten" if not s.has("disciplines") else "Aus 0.5 übernehmen  ·  Original bleibt erhalten" if not s.has("grimoire") else "Aus 0.6 übernehmen  ·  Original bleibt erhalten" if not s.has("saga") else "Aus 0.7 übernehmen  ·  Original bleibt erhalten" if not s.has("worldbook") else "Aus 0.8.5 übernehmen  ·  Original bleibt erhalten" if not s.has("routes86") else "Tag %d   /   %d Min.   /   Lina %d Jahre"%( [s.day,int(s.clock/60.),9+g.quest.YEARS[s.lina]] )
			text(p.x+119,y+75,note,18,sub,bold)
			btn(p.x+693,y+34,189,62,"Fortsetzen","slot:"+str(j+1),1)
			btn(p.x+895,y+34,135,62,"Ersetzen","replace:"+str(j+1),2,18)
	text(p.x+4,p.y+455,"Dein Fortschritt wird beim Spielen und beim Öffnen von Menüs automatisch gesichert.",19,sub)

func show_doll():
	if not is_instance_valid(preview):
		preview=SubViewport.new()
		preview.own_world_3d=true
		preview.transparent_bg=true
		preview.size=Vector2i(516,630)
		preview.msaa_3d=Viewport.MSAA_2X
		add_child(preview)
		var c=Camera3D.new()
		preview.add_child(c)
		c.position=Vector3(0,1.43,3.8)
		c.look_at(Vector3(0,1.,0))
		c.fov=35
		c.current=true
		var l=DirectionalLight3D.new()
		preview.add_child(l)
		l.rotation_degrees=Vector3(-37,31,0)
		l.light_energy=.45
		var env=Environment.new()
		env.background_mode=Environment.BG_COLOR
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("f6f6ff")
		env.ambient_light_energy=.42
		c.environment=env
		doll=load("res://actors.gd").new()
		preview.add_child(doll)
		doll.setup("hero","hero")
		doll.rotation.y=PI-.33
	preview.get_child(0).fov=38.
	preview.render_target_update_mode=SubViewport.UPDATE_ONCE
func itemicon(id,at,c,z=1.):
	if id in [0,3,4,5]:
		icon("sword",at,c,z)
		if id>=3:gem(at.x-13*z,at.y-14*z,7*z,c)
		if id==5:gem(at.x+14*z,at.y+13*z,7*z,c)
		return
	draw_set_transform(at,0,Vector2.ONE*z)
	if id in [1,2]:
		draw_line(Vector2(-19,21),Vector2(13,-14),c,4,true)
		var face=[Vector2(3,-21),Vector2(19,-6),Vector2(23,7),Vector2(6,1),Vector2(3,-10),Vector2(-7,-17)] if id==1 else [Vector2(5,-16),Vector2(23,-22),Vector2(16,-4),Vector2(8,-6)]
		draw_colored_polygon(PackedVector2Array(face),c)
	else:
		var contour=PackedVector2Array([Vector2(-23,-8),Vector2(-13,-21),Vector2(-6,-18),Vector2(0,-11),Vector2(6,-18),Vector2(13,-21),Vector2(23,-8),Vector2(15,-3),Vector2(12,18),Vector2(-12,18),Vector2(-15,-3),Vector2(-23,-8)])
		draw_colored_polygon(contour,c.darkened(.58))
		draw_polyline(contour,c,2.4,true)
		draw_line(Vector2(-13,10),Vector2(13,10),c,3.)
		if id>6:gem(0,-1,7,c)
		if id>7:
			for side in [-1,1]:draw_line(Vector2(side*9,-15),Vector2(side*18,-6),c,3.)
	draw_set_transform(Vector2.ZERO)

func chronicle():
	var s=g.s
	var q=g.quest
	var p=pane("Der rote Faden","Linas Chronik    /    Auf diesem Blatt des Atlas vergehen zwanzig Jahre. Aurecanto bleibt in seiner Gegenwart.")
	var chap=[0,6,13,20].find(q.year())
	var jump=s.lina in [2,6,10]
	var history=[
		"Am Südweg unter einem Karren." if not s.heart else ("Du hast deine Angst zugegeben." if s.heart==1 else "Dein erster Gedanke galt ihr."),
		"Ein Brief unter dem alten Baum." if s.lina<4 else ("Ein Steg und ein erster Frostzauber." if s.lesson==0 else "Ein kleines Feuer, das im Regen brennt."),
		"Ein Klassenzimmer wartet." if s.lina<8 else ("Ihre erste Klasse kommt aus dem Tal." if s.opening==1 else "Reisende haben ihre erste Schule."),
		"Ein Experiment mit zwei Welten." if not s.ending else ("Ein Denkmal statt des Tores." if s.ending==1 else "Die Tür zwischen den Welten bleibt offen.")]
	var thread=Color("df6063")
	draw_line(p+Vector2(29,49),p+Vector2(29,373),Color("803839"),4,true)
	draw_line(p+Vector2(29,49),p+Vector2(29,49+chap*108),thread,4,true)
	for j in 4:
		var y=p.y+j*108
		var active=j==chap
		var col=gold if active else (green if j<chap else muted)
		draw_circle(Vector2(p.x+29,y+49),13,ink)
		draw_arc(Vector2(p.x+29,y+49),12,0,TAU,32,col,2,true)
		if j<=chap:gem(p.x+29,y+49,8,thread)
		if active:box(p.x+59,y,436,97,panel,edge)
		text(p.x+77,y+14,["9   /   Die Rettung","15   /   Die Schülerin","22   /   Die Lehrerin","29   /   Die Leiterin"][j],23,col,serif)
		text(p.x+77,y+57,history[j] if j<=chap else "Ein ungeöffneter Brief",17,white if j<=chap else muted,body,false,396)
	var x=p.x+538
	text(x,p.y+9,"LINA    /    %d JAHRE    ·    %d VON 14 SCHRITTEN"%[9+q.year(),s.lina],16,gold,bold)
	text(x,p.y+54,q.line(),31,white,serif,false,510)
	bar(x,p.y+115,509,6,s.lina/14.,thread)
	para(x,p.y+149,q.instruction(),504,21,white,30)
	var hint="Schließe die Chronik und erkunde das Tal. Mit L kannst du später nachsehen." if q.waiting() else "Der Brief ist da. Nur Linas Geschichte schreitet voran." if jump else "Die rote Schnur am Halstuch erinnert Theo an Lina."
	if s.lina==0:hint="Klicke unten, um zum Lager zu laufen. Die drei Goblins liegen auf der Lauer."
	if s.lina==12:hint="Die Talschüler halbieren erlittenen Schaden." if s.opening==1 else "Die Wanderer verstärken deinen Angriff um 50 %."
	if s.lina==14:hint="Der vierte Knoten sitzt. Der Platz neben ihr bleibt frei für euch."
	para(x,p.y+275,hint,512,18,sub,25)
	var label="Zum Ziel laufen"
	if jump:label="Brief öffnen   ·   +%d Jahre"%(6 if s.lina==2 else 7)
	elif s.lina==14:label="Lina besuchen"
	if q.waiting():btn(x,p.y+362,510,62,"Zurück ins Tal","close",3)
	else:btn(x,p.y+362,510,62,label,"thread",1)
	text(p.x,p.y+456,"Du kannst jederzeit mit L zu dieser Seite zurückkehren. Dein Gildenrang bleibt davon unberührt.",18,sub)
func relations():
	var p=pane("Die Schwarzen Rosen","Persönlicher Ruf   /   "+g.story.rel()+"   /   Wähle eine Person als Ziel. Wer im Haus lebt, erwartet dich hinter der Tür.")
	for j in 17:
		var k=g.atlas.FAMILIE[j]
		var x=p.x+float(j%3)*359
		var y=p.y+floori(j/3.)*71
		var v=g.atlas.rep(k)
		var hover=keyrect(x,y,344,62,"who:"+str(j))
		box(x,y,344,62,tint if hover else panel,edge if hover else Color.TRANSPARENT,8)
		text(x+16,y+14,g.Names[k],21,white,bold)
		text(x+160,y+16,"Haus" if k in g.atlas.HOUSE and k not in ["dhoran","teren"] else ("Tor" if k in ["ravna","brannok","kareth"] else "Hof"),17,muted)
		text(x+300,y+14,"%+d"%v,20,green if v>0 else (red if v<0 else sub),bold,true)
		bar(x+16,y+47,306,4,(v+100.)/200.,green if v>0 else red if v<0 else muted)
	btn(p.x+718,p.y+355,344,62,"Zum Hausbuch","roses",3,19)
	text(p.x,p.y+450,"Begegnungen, Einladungen und deine Entscheidungen im Hof verändern den Ruf.",18,sub)

