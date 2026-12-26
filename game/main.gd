extends Node3D
## Heimweg – Aurecanto. X/Z ground positions are represented as Vector2.
var ost=preload("res://ost/reise.gd").new()
var harbor=preload("res://hafen/hafen.gd").new()
const EastGate=preload("res://ost/osttor.gd")
const Figure813=preload("res://figures813/motion.gd")
const Beasts=preload("res://bestiary/catalog.gd")
const HUD=preload("res://hud.gd")
const Story=preload("res://story.gd")
const Fight=preload("res://fight.gd")
var signs=preload("res://stadtzeichen815.gd").new()
var lang814=preload("res://language814.gd").new()
var press813=preload("res://press813.gd").new()
var frontier813=preload("res://frontier813.gd").new()
var guild813=preload("res://guild813.gd").new()
var rivals813=preload("res://rivals813.gd").new()
var arts813=preload("res://arts813.gd").new()
var city=preload("res://city.gd").new()
var change=preload("res://change.gd").new()
var hound=preload("res://hound.gd").new()
var former_life=-1
var world86=preload("res://world86.gd").new()
var life86=preload("res://life86.gd").new()
var packs87=preload("res://packs87.gd").new()
var fauna=preload("res://fauna_link.gd").new()
var roadfolk=preload("res://roadfolk811.gd").new()
var realms=preload("res://realms811.gd").new()
var smith=preload("res://smith.gd").new()
var forge_style=preload("res://forge_style.gd").new()
var reward_depth=0
var wild86=preload("res://wild86.gd").new()
var routes86=preload("res://routes86.gd").new()
var loot86=preload("res://loot86.gd").new()
var worldbook=preload("res://worldbook.gd").new()
var moped=preload("res://moped.gd").new()
var legion=preload("res://legion.gd").new()
var domain=preload("res://domain.gd").new()
var saga=preload("res://saga.gd").new()
var lives=preload("res://lives.gd").new()
var polish=preload("res://polish.gd").new()
var trail=preload("res://trail.gd").new()
var company=preload("res://company.gd").new()
var closet=preload("res://wardrobe.gd").new()
var contracts=preload("res://contracts.gd").new()
var charts=preload("res://charts816.gd").new()
var economy=preload("res://economy816.gd").new()
var arvenna=preload("res://arvenna816.gd").new()
var slot=1
var FILE="user://heimweg_e2_0816_1.sav"
var academy=preload("res://academy.gd").new()
var arts=preload("res://arts.gd").new()
var pacts=preload("res://pacts.gd").new()
var study88=preload("res://study88.gd").new()
var codex=preload("res://codex.gd").new()
var classes=preload("res://classes.gd").new()
var beruf=preload("res://beruf.gd").new()
var inv=preload("res://gear.gd").new()
var atlas=preload("res://atlas.gd").new()
var clockwork=preload("res://sky.gd").new()
var quest=preload("res://lina.gd").new()
var room=""
var indoor
var origin=Vector2(0,40)
var bound=Rect2(-1024,-1024,2048,2048)
var blocks={}
var last_stream=0.
const Identity=preload("res://identity.gd")
var designing={}
var creating=[0,0,0,0]
var new_name="Wanderer"
var is_switching=false
var returning=false
var outside_goal=""
var place_cooldown=0.0
const START=Vector2(0,40)
const RANKS=["F","E","D"]
const GOLD=Color("ffd371")
const ICE=Color("82ddff")
const RED=Color("ff856d")
const GREEN=Color("85edab")
var Names={"mira":"Mira","jorin":"Jorin","brannok":"Brannok","kareth":"Kareth","ravna":"Ravna","liora":"Liora","yuna":"Yuna","asgard":"Asgard","oskar":"Herr Oskar","tavia":"Tavia","wagon":"Manawagen","trailer":"Rosenanhänger","bag":"Ledertasche","north":"Nordrune","east":"Ostrune","box":"Fundkiste","plant":"Quellkraut","portal":"Goldener Riss","wolf":"Waldwolf","slime":"Quellschleim","boss":"Risswächter","armor":"Wächterrüstung"}
const anchors={"mira":Vector2(-22,-6),"jorin":Vector2(3,-4),"brannok":Vector2(28,10),"kareth":Vector2(32,10),"ravna":Vector2(21,12),"asgard":Vector2(30,0),"liora":Vector2(26,-5),"yuna":Vector2(34,-6),"tavia":Vector2(35,0),"oskar":Vector2(24,1),"wagon":Vector2(39,-3),"trailer":Vector2(39,-12),"bag":Vector2(-29,46),"north":Vector2(-34,-43),"east":Vector2(22,-33),"box":Vector2(34,-44),"portal":Vector2(0,22)}
const POP=Rect2(14,-23,35,32)
var hud
var story=Story.new()
var battle=Fight.new()
var world
var landscape
var hero
var theo
var cam:Camera3D
var actor_script
var s={}
var a:Vector2=START
var dog:Vector2=START+Vector2(1,0.5)
var yaw=0.0
var elev=0.205
var zoom=6.4
var face=Vector2.UP
var running=false
var menu="title"
var msg=""
var msgtime=0.
var age=0.
var save_time=0.
var near=""
var npcs={}
var units=[]
var obstacles=[]
var grid=AStarGrid2D.new()
var route=[]
var track=""
var label_points=[]
var dest:Vector2
var footsteps=0.
var gate_open=false
var gem={}
var sound={}
var soundbanks=[]
var soundidx=0
var saved=false
var title
var trigger_timer=0.
var saving=false
var started=false
var soft_shadow
var lastloc=""
var playtime=0.
var optsound=true
var smooth_cam=6.0
var path_interval=0.
var aimset=0
var circle_mesh
var skyenv
var light
var actor_pool=[]
var dialogue_markers=[]
var loading=false
var ambient=0.
var bridge=[]
var nav_tween=0.
var fx=[]
var latest_save=""

func _ready():
	DisplayServer.window_set_title("Heimweg 0.8.16 · Westkai und Osttor · Alpha")
	get_tree().auto_accept_quit=false
	get_tree().quit_on_go_back=false
	if OS.get_name()=="Android":
		get_viewport().scaling_3d_scale=0.68
		get_viewport().msaa_3d=Viewport.MSAA_DISABLED
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	lang814.setup()
	signs.setup()
	hud=HUD.new()
	add_child(hud)
	hud.g=self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	story.g=self
	battle.g=self
	for system in [press813,frontier813,guild813,rivals813,arts813,roadfolk,realms,smith,fauna,forge_style,world86,life86,wild86,routes86,loot86,worldbook,city,change,hound,moped,legion,domain,saga,codex,academy,arts,pacts,classes,beruf,trail,lives,company,closet,contracts,atlas,clockwork,inv,quest]:system.g=self
	Names.merge(atlas.LABELS,true)
	Names["titan"]="Ewiger Titan"
	get_window().files_dropped.connect(packs87.install.bind(self))
	packs87.scan(Names.keys()+battle.FOES.keys())
	Beasts.load_extras(packs87)
	inv.arsenal.read_packs(packs87)
	print("Heimweg 0.8.16 · Westkai Alpha | Pakete ",packs87.included.size()," | Gegner +",Beasts.extras.size()," | Ausrüstung +",inv.arsenal.custom.definitions.size()," | Hinweise ",packs87.notes.size())
	battle.register_book()
	for j in Beasts.count():Names[Beasts.id(j)]=Beasts.row(Beasts.id(j))[0]
	saved=not slots_empty()
	build_audio()
	preload("res://figures813/e1_model.gd").prepare()
	set_process(true)

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if hud!=null and is_instance_valid(hud): hud.back()
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
		get_tree().quit()
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if started and menu=="": show_screen("pause")
		save_game()

func choose_slot(index):
	slot=index
	FILE="user://heimweg_e2_0816_%d.sav"%slot
func slots_empty():
	for j in range(1,4):
		if not inspect_slot(j).is_empty():return false
	return true
func valid_slot(data):
	if typeof(data)!=TYPE_DICTIONARY or data.get("schema",0) not in [1,2,3]:return false
	if typeof(data.get("build"))!=TYPE_ARRAY or data.build.size()!=4:return false
	for k in data.build:
		if typeof(k)!=TYPE_INT or k<0 or k>(15 if data.schema==3 else 7):return false
	if typeof(data.get("pos"))!=TYPE_VECTOR2 or not data.pos.is_finite():return false
	if data.get("rank",0) not in [0,1,2]:return false
	if data.schema>=2:
		for key in ["name","skin","day","clock","lina","origin","lv","hp","mp","room","rank"]:
			if not data.has(key):return false
		if data.room not in ["","taverne","schmiede","gilde","haus","wagen","rosen","d1","d2","d3","d4","d5","d6","d7","d8","d9","d10","pocket","hof","aula","echo","karst","quell"]:return false
		if data.lina not in range(15) or data.get("armor",0) not in range(5) or data.get("weapon",0) not in range(6):return false
		if typeof(data.skin)!=TYPE_ARRAY or data.skin.size()!=4:return false
	return true
func inspect_slot(index):
	var path="user://heimweg_e2_0816_%d.sav"%index
	var old_path="user://heimweg_02_%d.sav"%index
	var prior="user://heimweg_03_%d.sav"%index
	var last="user://heimweg_031_%d.sav"%index
	var fourth="user://heimweg_04_%d.sav"%index
	var fifth="user://heimweg_05_%d.sav"%index
	var sixth="user://heimweg_06_%d.sav"%index
	var seventh="user://heimweg_07_%d.sav"%index
	var previous="user://heimweg_08_%d.sav"%index
	var prior86="user://heimweg_086_%d.sav"%index
	var prior87="user://heimweg_087_%d.sav"%index
	var prior89="user://heimweg_089_%d.sav"%index
	var prior88="user://heimweg_088_%d.sav"%index
	var prior812="user://heimweg_0812_%d.sav"%index
	var prior811="user://heimweg_0811_%d.sav"%index
	var prior810="user://heimweg_0810_%d.sav"%index
	var prior816="user://heimweg_0816_%d.sav"%index
	var prior815="user://heimweg_0813_%d.sav"%index
	var e1="user://heimweg_e1_0816_%d.sav"%index
	var names=[path,path+".bak",e1,e1+".bak",prior816,prior816+".bak",prior815,prior815+".bak",prior812,prior812+".bak",prior811,prior811+".bak",prior810,prior810+".bak",prior89,prior89+".bak",prior88,prior88+".bak",prior87,prior87+".bak",prior86,prior86+".bak",previous,previous+".bak",seventh,seventh+".bak",sixth,sixth+".bak",fifth,fifth+".bak",fourth,fourth+".bak",last,last+".bak",prior,prior+".bak",old_path,old_path+".bak"]
	if index==1:names.append_array(["user://heimweg_01.sav","user://heimweg_01.sav.bak"])
	for file in names:
		if not FileAccess.file_exists(file):continue
		var f=FileAccess.open(file,FileAccess.READ)
		if f and f.get_length()>16 and f.get_length()<8388608:
			var data=f.get_var(false)
			f.close()
			if valid_slot(data):return data
	return {}
const SAVE_LIMIT=8*1024*1024
func save_game()->bool:
	# A loot transaction can trigger other requests to save. The outer
	# caller commits once after inventory, quest and encounter agree.
	if not started or loading or saving or is_switching or reward_depth>0:return false
	saving=true
	s.pos=a
	ost.write(self)
	harbor.write(self)
	s.goal=track
	s.room=room
	s.origin=origin
	s.outside_goal=outside_goal
	s.schema=3
	s.yaw=yaw
	s.clock=playtime
	s.fx=optsound
	fauna.sync_save()
	smith.sync_save()
	var bytes=var_to_bytes(s)
	if bytes.size()+4>=SAVE_LIMIT:
		return _save_failed("Spielstand zu groß · Letzte Sicherung bleibt erhalten.")
	var dir=DirAccess.open("user://")
	var temp=FILE+".new"
	var f=FileAccess.open(temp,FileAccess.WRITE)
	if not f:return _save_failed()
	f.store_32(bytes.size())
	f.store_buffer(bytes)
	f.flush()
	var ok=f.get_error()==OK and f.get_length()==bytes.size()+4
	f.close()
	if not ok:
		dir.remove(temp)
		return _save_failed()
	# Never displace a usable backup with a corrupt primary.
	var rotated=false
	if dir.file_exists(FILE):
		var old=FileAccess.open(FILE,FileAccess.READ)
		if not old:return _save_failed()
		var valid=old.get_length()>16 and old.get_length()<SAVE_LIMIT and valid_slot(old.get_var(false))
		old.close()
		var target=FILE+".bak" if valid else FILE+".bad"
		if dir.rename(FILE,target)!=OK:return _save_failed()
		rotated=valid
	if dir.rename(temp,FILE)!=OK:
		if rotated:dir.rename(FILE+".bak",FILE)
		return _save_failed()
	saved=true
	latest_save="Gespeichert"
	saving=false
	return true

func _save_failed(label="Speichern fehlgeschlagen")->bool:
	latest_save=label
	toast(latest_save)
	saving=false
	return false

func read_slot():return inspect_slot(slot)

func begin(which:int):
	if loading:return
	smith.close()
	if started:fauna.clear()
	loading=true
	show_screen("load")
	await get_tree().process_frame
	await get_tree().process_frame
	started=false
	hud.photo=false
	s={"schema":1,"rank":0,"lv":1,"xp":0,"lp":3,"coins":36,"pots":4,"power":0,"mail":false,"talked":false,"rose":0,"welcome":false,"dog":false,"favor":false,"wire":false,"fix":false,"seen":[],"flags":[],"done":[],"wolf":0,"slime":0,"boss":0,"plant":0,"kill":0,"bounty":0,"stage":0,"hp":110.0,"mp":80.0,"build":[0,0,0,0],"known":[[0],[0],[0],[0]],"clock":0.0,"fx":true,"pos":START,"yaw":0.0,"name":"Wanderer"}
	s.merge({"ticket":-1,"preview":0,"journeys":[],"step":0,"lina":0,"heart":0,"lesson":0,"opening":0,"ending":0,"hour":9.0,"day":1,"weather":0,"weather_age":0.0,"skin":creating.duplicate(),"weapon":0,"armor":0,"bag_items":[0,6],"room":"","origin":START,"outside_goal":"","reputation":{},"training":{},"defeated":[],"events":[],"metal":0,"chests":[],"scrolls":0,"forged":0,"shadow":true,"quests":[],"dragon":0,"goblin":0,"skeleton":0,"wraith":0,"crossbow":0,"asgardfight":0,"page":0,"spent":0,"unlocked":1})
	s.name=new_name.strip_edges().left(18)
	if s.name.is_empty():s.name="Wanderer"
	if which<0:
		var old=read_slot()
		if old.is_empty():
			loading=false
			show_screen("title")
			toast("Kein lesbarer Spielstand")
			return
		s.merge(old,true)
		if not old.has("theo_found"):
			s.theo_found=true
			s.paw_step=3
			s.paw_way=-1
			s.house=old.schema>=2
		if old.get("schema",1)==1:
			s.skin=[0,0,0,0]
			s.origin=old.pos
			if s.rose==1:
				if 9 not in s.bag_items:s.bag_items.append(9)
				atlas.adjust(atlas.FAMILIE,25)
			elif s.rose<0:atlas.adjust(atlas.FAMILIE,-40)
			if s.dog:atlas.rep("asgard",20)
			if s.fix:atlas.adjust(["tavia","hasko"],35)
		s.schema=3
	else:
		s.build[0]=which
		s.known[0]=[which]
	if not s.get("trophies") is Dictionary:s.trophies={}
	s.skin=Identity.clean_base(s.skin)
	s.portrait=Identity.clean_profile(s.get("portrait",{}) if which<0 else designing,s.skin[3])
	s.merge({"compact":true,"outdoor_detail":true,"theo_found":false,"paw_step":0,"paw_way":-1,"tempo":120,"hatchling":false,"weather_epoch":0.0})
	charts.setup(self,which<0)
	arvenna.setup(self)
	if not world:
		build_world()
	saga.reset()
	classes.init_save(which)
	academy.init_save()
	codex.init_save()
	study88.init_save(self)
	hud.tree88.reset(self)
	beruf.init_save()
	inv.init_save()
	if which>=0:preload("res://starters812.gd").grant(self,which)
	packs87.link_rewards(inv.arsenal)
	lives.init_save()
	company.init_save()
	atlas.lease.setup(self)
	closet.init_save()
	for mod in [saga,legion,moped,domain,city,worldbook,change,hound,world86,life86,wild86,routes86,loot86,realms]:mod.init_save()
	fauna.init_save()
	smith.init_save()
	for mod in [press813,frontier813,guild813,rivals813,arts813]:mod.init_save()
	if world:world.visible=true
	story=Story.new()
	story.g=self
	playtime=s.clock
	economy.setup(self)
	clockwork.load_chapters()
	optsound=s.fx
	age=0.
	msgtime=0
	save_time=0.
	origin=s.origin
	outside_goal=s.outside_goal
	transition(s.room,s.pos,s.get("goal",story.next_goal()),s.yaw)
	if which<0 and ost.restore(self):
		if not await ost.warm_resume(self):
			ost.clear(self)
			transition("",Vector2(826,-147),track,s.yaw)
	started=true
	loading=false
	show_screen("")
	if which>=0:story.talk("intro")
	elif not ost.active:toast("Strg + H   Westkai    ·    Strg + K   Kleehagen")
	save_game()

func clear_scene():
	harbor.clear()
	ost.clear(self)
	frontier813.clear()
	arts813.clear()
	smith.close()
	forge_style.clear()
	fauna.clear()
	for mod in [saga,legion,moped,domain,worldbook,city,change,hound,world86,life86,wild86,routes86,loot86,roadfolk]:mod.clear()
	academy.clear()
	codex.clear()
	company.clear_scene()
	for u in actor_pool+fx:
		if is_instance_valid(u):
			u.visible=false
			u.queue_free()
	actor_pool.clear()
	fx.clear()
	npcs.clear()
	units.clear()
	if is_instance_valid(indoor):
		indoor.visible=false
		indoor.queue_free()
	indoor=null
	battle=Fight.new()
	battle.g=self
	near=""
	route.clear()
	hud.reset_input()
func transition(id,at=null,goal="",facing=0.):
	is_switching=true
	show_screen("")
	clear_scene()
	room=id
	landscape.visible=room==""
	for m in bridge:m.visible=room==""
	if room!="":
		indoor=load("res://refuge.gd").new() if room in ["hof","pocket"] else load("res://interiors.gd").new()
		world.add_child(indoor)
		if room in ["hof","pocket"]:indoor.setup(self,room)
		else:indoor.build(room,change.cycle())
	bound=Rect2(-1024,-1024,2048,2048) if room=="" else indoor.bounds
	city.after_build()
	change.after_build()
	world86.after_build()
	rebuild_grid()
	zoom=5.1 if room=="" else (5.1 if dungeon() else 3.9)
	elev=.148 if room=="" else (.30 if dungeon() else .31)
	yaw=facing
	face=Vector2.UP.rotated(-yaw)
	a=at if at!=null else (START if room=="" else indoor.entry)
	if room=="":a=harbor.rescue(a)
	a=freepoint(a)
	if room=="" and s.rose<0 and POP.has_point(a):a=START
	dog=freepoint(a+Vector2(1,.7))
	hero=make_actor("hero",a,1.,"hero")
	theo=make_actor("theo",dog)
	theo.visible=s.theo_found
	quest.knots()
	hero.rotation.y=yaw
	inv.dress()
	if room=="":
		spawn_all()
		harbor.spawn(self)
		landscape.stream(a)
	else:atlas.populate_room()
	company.spawn()
	for mod in [domain,legion,moped,saga,city,hound,worldbook,change,world86,life86,wild86,routes86,loot86,roadfolk,frontier813,guild813]:mod.spawn()
	polish.tracks.reset()
	polish.set_enabled(s.outdoor_detail)
	polish.actors()
	track=goal
	running=false
	last_stream=0.
	place_cooldown=.1
	clockwork.apply()
	update_cam(.1,true)
	is_switching=false
	codex.bind()
	save_game()

func update_crop(day):
	if started and s.day==day and room=="hof" and menu=="":
		var old_zoom=zoom
		var old_elev=elev
		transition(room,a,track,yaw)
		zoom=old_zoom
		elev=old_elev
		update_cam(.1,true)
func dungeon():return room.begins_with("d")
func enter(id):
	if (id=="haus" and not atlas.lease.may_enter()) or (id=="hof" and not s.estate):
		toast("Hierfür brauchst du den Schlüssel.")
		return
	if room=="":
		origin=a
		outside_goal=track
	transition(id,null,"stairs" if id.begins_with("d") else "leave")
	toast(atlas.title())
func leave():
	var target_id=outside_goal
	if dungeon():target_id="dungeon"
	transition("",origin,target_id,PI)
	toast("Aurecanto   /   "+clockwork.time_label())
func portrait():
	if trail.close_up():return
	if near=="" or not near in npcs or npcs[near].item or not npcs[near].ob.visible:return
	var n=npcs[near]
	if a.distance_to(n.p)>3.2:return
	var dir=n.p.direction_to(a)
	if dir.length()<.05:dir=Vector2.DOWN
	var h=1.02 if not near in ["brannok","kareth"] else 1.18
	if near in ["tavia","lina"] and (near=="tavia" or s.lina<=1):h=.74
	if near in ["alva","elian"]:h=.34
	if near=="lostfriend":h=.16
	if near.begins_with("life") and not npcs[near].item:h=lives.portrait_height(near)
	var offset=dir*2.35
	for r in [0.,.6,-.6,1.2,-1.2,PI]:
		var d=dir.rotated(r)
		if passable(n.p+d*2.35) and passable(n.p+d):
			offset=d*2.35
			break
	n.ob.rotation.y=angle(offset)
	for key in ["gilde","taverne","schmiede","haus","rosen","wagon","trailer"]:
		if key in npcs and npcs[key].item and npcs[key].ob.visible:
			dialogue_markers.append(npcs[key].ob)
			npcs[key].ob.visible=false
	cam.position=v3(n.p+offset,h+.54)
	cam.look_at(v3(n.p,h-.06))
	hero.visible=false
	theo.visible=false

func show_screen(id):
	var visiting=menu=="site_e1" or id=="site_e1"
	if menu=="site_e1" and id!="site_e1":arvenna.close_site()
	if menu=="survey816" and id!="survey816":arvenna.restore()
	if menu=="fauna" and id!="fauna":hud.fauna.close(hud)
	if id!="" and started:moped.silence()
	if menu=="dialog" and id!="dialog":
		for marker in dialogue_markers:
			if is_instance_valid(marker) and not marker.is_queued_for_deletion():marker.visible=true
		dialogue_markers.clear()
	if started and menu=="dialog" and id!="dialog":
		theo.visible=s.theo_found
		trail.resume()
		update_cam(.1,true)
	if id=="pause" and menu=="":hud.guide.page=0
	menu=id
	if started and id=="dialog":portrait()
	if is_instance_valid(hud):
		hud.reset_input()
		hud.queue_redraw()
	if not visiting and id!="" and id!="load":
		if started:save_game()
	route.clear()

func to_title():
	smith.close()
	save_game()
	harbor.clear()
	ost.clear(self)
	fauna.clear()
	forge_style.clear()
	msgtime=0.
	started=false
	if world:world.visible=false
	show_screen("title")

func toast(t):
	msg=t
	msgtime=3.

func maxhp():return 110+15*(s.lv-1)+inv.total.get("life",0)
func maxmp():return 80+6*(s.lv-1)+inv.total.get("mana",0)
func needxp():return 55+(s.lv-1)*25
func gain(xp,coins,lp=0):
	classes.award(xp)
	study88.earn(xp)
	s.coins+=coins
	s.xp+=xp
	s.lp+=lp
	var ups=0
	while s.xp>=needxp():
		s.xp-=needxp()
		s.lv+=1
		s.lp+=2
		s.hp=maxhp()
		s.mp=maxmp()
		ups+=1
	if ups>0:
		pulse(a,GOLD,2.4,.8)
		toast("Stufe %d   ·   +%d Lernpunkte   ·   Rang %s"%[s.lv,ups*2,RANKS[s.rank]])
		snd("level")

func height(p):return landscape.height_at(p) if room=="" and is_instance_valid(landscape) else 0.
func v3(p,h=0.):return Vector3(p.x,height(p)+h,p.y)
func flat(p):return Vector2(p.x,p.z)
func angle(p):return atan2(-p.x,-p.y)

func build_world():
	actor_script=load("res://actors.gd")
	world=Node3D.new()
	add_child(world)
	var node=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var mat=ProceduralSkyMaterial.new()
	mat.sky_top_color=Color("2987d3")
	mat.sky_horizon_color=Color("d9f4ff")
	mat.sky_curve=.24
	mat.ground_horizon_color=Color("cbe4f3")
	mat.ground_bottom_color=Color("55664f")
	mat.sun_angle_max=8
	sky.sky_material=mat
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e8eaff")
	env.ambient_light_energy=.39
	env.fog_enabled=true
	env.fog_density=.0035
	env.fog_light_color=Color("bfddfa")
	env.fog_light_energy=1.
	env.fog_sky_affect=.05
	env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	node.environment=env
	world.add_child(node)
	skyenv=env
	light=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-48,-35,0)
	light.light_energy=.45
	light.light_color=Color("fff1d4")
	light.shadow_enabled=true
	light.directional_shadow_max_distance=36
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	light.shadow_bias=.06
	light.shadow_normal_bias=1.5
	world.add_child(light)
	var land=load("res://land.gd").new()
	world.add_child(land)
	EastGate.install(land)
	harbor.install(land)
	landscape=land

	cam=Camera3D.new()
	cam.fov=55
	cam.far=770
	cam.near=.08
	world.add_child(cam)
	cam.current=true

	soft_shadow=CylinderMesh.new()
	soft_shadow.radial_segments=16
	soft_shadow.rings=1
	soft_shadow.height=.002
	soft_shadow.bottom_radius=.42
	soft_shadow.top_radius=.42
	soft_shadow.material=solid(Color(.10,.09,.16,.28))
	for i in 36:
		var m=MeshInstance3D.new()
		var mesh=SphereMesh.new()
		mesh.radius=.043
		mesh.height=.086
		mesh.radial_segments=5
		mesh.rings=3
		mesh.material=solid(GOLD.lightened(.26))
		m.mesh=mesh
		world.add_child(m)
		bridge.append(m)
	clockwork.setup()
	polish.setup(self)

func solid(color):
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=color
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if color.a<.999:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat

func key_at(p):return Vector2i(floori(p.x*.0625),floori(p.y*.0625))
func rebuild_grid():
	obstacles.clear()
	blocks.clear()
	if room=="":
		for ob in landscape.obstacles:obstacles.append(ob.grow(.35))
		worldbook.arch.boundaries()
		var bank=-1028.
		for bridge in [-880.,-660.,-365.,-155.,-80.,0.,80.,155.,365.,660.,880.,1031.45]:
			obstacles.append(Rect2(bank,18,bridge-3.45-bank,8))
			bank=bridge+3.45
	else:
		for ob in indoor.obstacles:obstacles.append(ob.grow(.35))
	grid=AStarGrid2D.new()
	var low=Vector2i(bound.position.ceil())
	grid.region=Rect2i(low,Vector2i(bound.end.floor())-low+Vector2i.ONE)
	grid.cell_size=Vector2.ONE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for b in obstacles:
		var t=b.grow(.15).position.ceil()
		var e=b.grow(.15).end.floor()
		var area=Rect2i(t,e-t+Vector2.ONE).intersection(grid.region)
		if area.has_area():grid.fill_solid_region(area)
		var k1=key_at(b.position)
		var k2=key_at(b.end)
		for x in range(k1.x,k2.x+1):
			for z in range(k1.y,k2.y+1):
				var k=Vector2i(x,z)
				if k not in blocks:blocks[k]=[]
				blocks[k].append(b)
	create_grid_gate()
func create_grid_gate():
	gate_open=(s.welcome or s.rose==1) and s.rose>=0
	landscape.set_gate(gate_open)
	if room!="":return
	for x in 11:
		for z in 3:
			var point=Vector2i(x+25,z+7)
			grid.set_point_solid(point,not passable(Vector2(point)))
func passable(p):
	if p.x<bound.position.x or p.x>bound.end.x or p.y<bound.position.y or p.y>bound.end.y:return false
	if room=="" and not gate_open and Rect2(25,6.6,10,3).has_point(p):return false
	for o in blocks.get(key_at(p),[]):
		if o.has_point(p):return false
	return true


func freepoint(p):
	var cell=Vector2i(p.round())
	if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell) and passable(p):return p
	for d in range(1,14):
		for j in 16:
			var b=Vector2i((p+Vector2.UP.rotated(TAU*j/16)*d).round())
			if grid.is_in_boundsv(b) and not grid.is_point_solid(b) and passable(Vector2(b)):return Vector2(b)
	return START if room=="" else indoor.entry

func shift(p,vec):
	if passable(p+vec):return p+vec
	if passable(p+Vector2(vec.x,0)):p.x+=vec.x
	if passable(p+Vector2(0,vec.y)):p.y+=vec.y
	return p

func available(id):
	if room=="" and id=="asgard" and s.rose<0:return false
	if id=="portal":return s.boss>0 and not "portal" in s.flags
	if id in ["box","north","east","bag"] or id.begins_with("plant"):return not id in s.flags
	return true

func make_actor(id,p,scale_factor=1.,sample="person"):
	var u=Beasts.actor(id) if Beasts.matches(id) else actor_script.new()
	world.add_child(u)
	if u.get_script()==actor_script:u.setup(id,sample)
	else:u.setup(id)
	u.position=v3(p)
	u.scale=Vector3.ONE*scale_factor
	u.figures813=Figure813.new()
	u.figures813.attach(self,u)
	var sh=MeshInstance3D.new()
	sh.mesh=soft_shadow
	sh.position.y=.045
	sh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	u.add_child(sh)
	actor_pool.append(u)
	return u

func make_marker(id,p):
	var root=Node3D.new()
	world.add_child(root)
	var m=MeshInstance3D.new()
	root.add_child(m)
	if id.begins_with("plant"):
		var sprout=PrismMesh.new()
		sprout.size=Vector3(.34,.55,.34)
		sprout.material=solid(GREEN)
		m.mesh=sprout
		m.rotation.z=PI
	else:signs.construct(m,id)
	if id in ["north","east","portal","dungeon","rift","stairs","seal"]:
		var ring=MeshInstance3D.new()
		var tor=TorusMesh.new()
		tor.inner_radius=.49
		tor.outer_radius=.56
		tor.material=solid(ICE if id!="portal" else GOLD)
		ring.mesh=tor
		ring.rotation.x=PI/2
		root.add_child(ring)
	root.position=v3(p,.79)
	actor_pool.append(root)
	return root

func spawn_all():
	create_grid_gate()
	var all=anchors.duplicate()
	all.merge(atlas.OUT)
	for j in 6:all["plant"+str(j)]=[Vector2(5,30),Vector2(-5,32),Vector2(-11,27.5),Vector2(8,15),Vector2(-12,15),Vector2(-24,29)][j]
	for key in all:
		var p=freepoint(all[key])
		var item=key in atlas.OUT and not key in ["dhoran","teren"] or key.begins_with("plant") or key in ["wagon","trailer","north","east","box","portal","bag"]
		var ob=make_marker(key,p) if item else make_actor(key,p)
		ob.rotation.y=PI
		ob.visible=available(key)
		npcs[key]={"p":p,"ob":ob,"item":item,"title":Names["plant" if key.begins_with("plant") else key]}
	atlas.populate_world()
	for k in landscape.SITES:new_npc(k,landscape.SITES[k],"",landscape.SITE_NAMES[k])
	contracts.setup()
	lives.populate()
	trail.spawn()
func new_npc(id,p,model="",label=""):
	if id in npcs:
		var old=npcs[id].ob
		actor_pool.erase(old)
		old.visible=false
		old.queue_free()
	p=freepoint(p)
	var sample={"tailor814":"elske","bridge811":"falk","patrol811":"borik"}.get(id,"person")
	var m=make_actor(model,p,1.,sample) if model!="" else make_marker(id,p)
	m.rotation.y=PI
	m.visible=available(id)
	if model!="":m.figures813.tag(id,label)
	npcs[id]={"p":p,"ob":m,"item":model=="","title":label if label!="" else Names.get(id,id.capitalize())}
func title_for(k):return npcs[k].title if k in npcs else Names.get(k,"Südweg" if k=="start" else "Reiseziele")

func target(id):
	if room!="" and not id in npcs:return indoor.entry
	if id=="gate":return npcs.brannok.p
	if id=="start":return START
	if id=="plant":
		var best=1e5
		var point=Vector2(4,30)
		for key in npcs:
			if key.begins_with("plant") and available(key) and a.distance_to(npcs[key].p)<best:
				best=a.distance_to(npcs[key].p)
				point=npcs[key].p
		return point
	if id in npcs:return npcs[id].p
	if id in wild86.GOALS:return wild86.GOALS[id]
	return START

func walk_to(id):
	route.clear()
	show_screen("")
	if room!="" and not id in npcs:leave()
	if id in ["asgard","tavia","wagon","trailer","yuna","liora","oskar","rosen","dhoran","teren"] and (not gate_open or s.rose<0):id="ravna" if s.rose<0 else "brannok"
	if id=="lina":id=quest.goal()
	track=id
	dest=target(id)
	if a.distance_to(dest)<2.4:
		toast("Ziel erreicht")
		return
	var start=Vector2i(freepoint(a).round())
	var finish=Vector2i(freepoint(dest).round())
	var pts=grid.get_id_path(start,finish)
	for j in range(1,pts.size()):
		route.append(Vector2(pts[j]))
	if route.is_empty():
		toast("Weg versperrt")
	else:
		toast("Unterwegs   ·   Bewegung bricht ab")
		path_interval=0.
		nav_tween=0.

func update_cam(dt,snap=false):
	var back=Vector3(sin(yaw)*cos(elev),sin(elev),cos(yaw)*cos(elev))
	if worldbook.d.get("eye",false) and not moped.riding() and not company.riding:
		hero.visible=false
		cam.position=v3(a,1.58)
		cam.look_at(cam.position-back)
		return
	elev=clampf(elev,.065,1.22)
	var goal=v3(a,1.35 if moped.riding() else 1.68 if company.riding else 1.22)
	var dist=zoom
	var t=.44
	while t<dist:
		var pt=goal+back*t
		var q=flat(pt)
		var blocked=false
		if room!="" and not bound.has_point(q):blocked=true
		if room=="" and pt.y<height(q)+.4:blocked=true
		for ob in blocks.get(key_at(q),[]):
			if room=="" and ob.is_equal_approx(harbor.WATER.grow(.35)):continue
			if ob.size.x>50 or (ob.size.x<.88 and ob.size.y<.88):continue
			if ob.has_point(q):
				blocked=true
				break
		if blocked:
			dist=maxf(.68,t-.21)
			break
		t+=.19

	smooth_cam=dist if snap or dist<smooth_cam else lerpf(smooth_cam,dist,1-exp(-8*dt))
	cam.position=goal+back*smooth_cam
	cam.look_at(goal)
	hero.visible=smooth_cam>1.08

func _physics_process(dt):
	if menu=="site_e1" and arvenna.site!=null:
		arvenna.site.move(dt,hud.motion_vector(),8. if Input.is_key_pressed(KEY_SHIFT) else 4.6)

func _process(d):
	if menu=="site_e1":
		hud.queue_redraw()
		return
	if not is_instance_valid(hud):return
	var dt=minf(d,.07)
	if menu=="survey816":
		arvenna.tick(dt)
		hud.queue_redraw()
		return
	if menu=="fauna":hud.fauna.tick(hud,dt)
	if started and menu=="" and not hud.photo:hud.rose.sample_frame()
	else:hud.rose.reset()
	if msgtime>0:msgtime-=dt
	hud.queue_redraw()
	if not ost.active and harbor.mode=="":signs.refresh(self)
	if menu!="" or not started:
		if menu=="dialog" and near in npcs and not npcs[near].item:npcs[near].ob.pose(dt,false,0.)
		return
	age+=dt
	place_cooldown-=dt
	if harbor.mode!="":
		clockwork.tick(minf(d,1.))
		playtime+=minf(d,1.)
		harbor.tick(self,dt)
		return
	if ost.active:
		clockwork.tick(minf(d,1.))
		playtime+=minf(d,1.)
		ost.tick(self,dt)
		save_time+=dt
		if save_time>12.:
			save_time=0.
			save_game()
		return
	clockwork.tick(minf(d,1.))
	last_stream-=dt
	if last_stream<=0.:
		last_stream=.25
		if room=="":
			landscape.stream(a)
			atlas.schedule()
		for u in units:u.ob.visible=u.hp>0 and u.p.distance_squared_to(a)<6200
	save_time+=dt
	playtime+=minf(d,1.)
	if save_time>12:
		save_time=0.
		save_game()
	var move=hud.motion_vector()
	if move.length()>.12:route.clear()
	var moving=move.rotated(-yaw)
	if not route.is_empty():
		while not route.is_empty() and a.distance_to(route.front())<.35:route.pop_front()
		if route.is_empty() or a.distance_to(dest)<1.65:
			route.clear()
			toast("Ziel erreicht")
		else:
			moving=a.direction_to(route.front())
			nav_tween+=dt
			var lookahead=route[mini(4,route.size()-1)]
			if hud.look==-2:yaw=lerp_angle(yaw,angle(a.direction_to(lookahead)),1-exp(-3.6*dt))
	var old=a
	if battle.roll>0.:
		a=shift(a,battle.rollvec*dt*14)
	elif moving.length()>.1:
		var step=(moped.speed() if moped.riding() else 13.5 if company.riding else (7.1 if battle.haste>0. or codex.held(21) else 5.15)*inv.speed()*(1.+classes.amount("pace")*.04))*dt*moving
		if not route.is_empty():step=step.limit_length(a.distance_to(route.front()))
		if (company.riding or moped.riding()) and step.length()>.47:
			step*=.5
			a=shift(a,step)
		a=shift(a,step)
		if a.distance_to(old)<.01 and not route.is_empty():
			path_interval+=dt
			if path_interval>.25:
				route.clear()
				toast("Weg blockiert · kurz selbst steuern")
		else:path_interval=0.
		if battle.swing<.08:face=moving.normalized()
	ost.city(self,old)
	if ost.active:return
	running=old.distance_to(a)>.002
	if running and not moped.riding():
		saga.travel(old.distance_to(a))
		footsteps-=dt
		if footsteps<=0:
			footsteps=.30
			snd("step")
	hero.position=v3(a)
	hero.rotation.y=lerp_angle(hero.rotation.y,angle(face),1.-exp(-16*dt))
	if hero.has_method("locomotion"):hero.locomotion(dt,a-old,battle.roll,battle.rollvec)
	hero.pose(dt,running,clampf(battle.swing/.30,0.,1.))
	var past_dog=dog
	var dogmove=s.theo_found and dog.distance_to(a)>1.65
	if dogmove:
		theo.rotation.y=lerp_angle(theo.rotation.y,angle(dog.direction_to(a)),1-exp(-9*dt))
		dog=dog.move_toward(a,dt*minf(17.,4.7*dog.distance_to(a)))
	if room=="" and dog.x< -98. and dog.x> -147.:dog=harbor.dry_dog(dog)
	if dog.distance_to(a)>8.:dog=freepoint(a+Vector2(1,.5))
	theo.position=v3(dog)
	if s.theo_found:theo.pose(dt,dogmove,0.)
	if polish.active:
		polish.tracks.tick(dt,old,past_dog)
		polish.beacon.tick(dt)
	company.tick(dt)
	if hud.attack_down or codex.held(19):battle.attack()
	battle.tick(dt)
	academy.tick(dt)
	codex.tick(dt)
	for mod in [domain,legion,moped,saga,city,hound,worldbook,change,world86,life86,wild86,routes86,loot86,realms,roadfolk,frontier813,guild813,arts813]:mod.tick(dt)
	fauna.tick(dt)
	forge_style.tick(dt)
	harbor.work(self,dt)
	update_cam(dt)
	near=""
	var closest=2.92 if room=="" else 2.45
	for k in npcs:
		var n=npcs[k]
		n.ob.visible=available(k) and a.distance_squared_to(n.p)<5000.
		if k in ["tree","academy","observatory","pier"] and "lina" in npcs and npcs.lina.p.distance_to(n.p)<2.2:
			n.ob.visible=false
		if not n.ob.visible:continue
		var dist=a.distance_to(n.p)
		if n.get("fixed",false):pass
		elif n.item:
			n.ob.rotation.y+=dt*1.9
			n.ob.position.y=height(n.p)+.79+.13*sin(age*2.7+n.p.x)
		elif dist<38. or n.get("moving",false):
			if dist<5 and not n.get("moving",false):n.ob.rotation.y=lerp_angle(n.ob.rotation.y,angle(n.p.direction_to(a)),1-exp(-4*dt))
			if n.ob.has_method("notice") and (dist<6. or n.ob.noticed):n.ob.notice(dt,a-n.p)
			n.ob.pose(dt,n.get("moving",false),0.)
		if dist<closest:
			closest=dist
			near=k
	if track=="plant":
		for herb in 6:
			var id="plant"+str(herb)
			if id in npcs and available(id) and a.distance_to(npcs[id].p)<1.9:
				near=id
				break
	if track in npcs and npcs[track].ob.visible and a.distance_to(npcs[track].p)<1.9 and (closest>1.0 or near.begins_with("citizen") or (near in npcs and npcs[near].get("road811",false)) or track.begins_with("sniff")):near=track
	if room=="" and near in ["tree","academy","observatory","pier","rift"] and "lina" in npcs and a.distance_to(npcs.lina.p)<2.9:near="lina"
	for i in bridge.size():
		var b=bridge[i]
		var phase=fposmod(i*.618+age*.46,1.)
		b.position=Vector3((3+sin(age+i)*.3)*(-1 if i%2 else 1),.3+phase*1.45,17.4+fposmod(i*1.7+age*.65,9.3))
		b.scale=Vector3.ONE*sin(PI*phase)
	if room=="" and track!="" and not available(track):track=story.next_goal()

func interact():
	if menu!="" or not started:return
	if near!="" and a.distance_to(npcs[near].p)<3.15 and available(near):
		route.clear()
		if not a.is_equal_approx(npcs[near].p):face=a.direction_to(npcs[near].p)
		snd("tap")
		if not near.begins_with("sniff") and saga.greeting(near):return
		dispatch(near)
	else:toast("Geh näher an die Person oder den Fund heran.")

func dispatch(k):
	if not k in npcs:return
	near=k
	if harbor.interact(self,k):return
	charts.visit(k)
	if guild813.interact(k) or frontier813.interact(k):return
	if roadfolk.interact(k) or loot86.interact(k) or life86.interact(k) or world86.interact(k) or routes86.interact(k):return
	if hound.interact(k) or city.interact(k) or change.interact(k) or worldbook.interact(k):return
	if saga.interact(k) or moped.interact(k) or domain.interact(k) or legion.interact(k):return
	if near in trail.KEYS:trail.meet()
	elif near=="expedition":contracts.at_station()
	elif near.begins_with("life"):lives.interact(near)
	elif company.interact(near):pass
	elif not atlas.interact(near):story.talk(near)

func pulse(p,col,rad,life=.4,height=.12):
	var m=MeshInstance3D.new()
	var tor=TorusMesh.new()
	tor.outer_radius=1.
	tor.inner_radius=.934
	tor.rings=32
	tor.ring_segments=5
	tor.material=solid(col)
	m.mesh=tor
	m.position=v3(p,height)
	m.scale=Vector3(.1,.45,.1)
	world.add_child(m)
	var t=m.create_tween()
	t.tween_property(m,"scale",Vector3(rad,.05,rad),life).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_callback(m.queue_free)

func beam(p,to,col):
	var m=MeshInstance3D.new()
	var b=BoxMesh.new()
	b.size=Vector3(.07,.08,maxf(.05,p.distance_to(to)))
	b.material=solid(col)
	m.mesh=b
	world.add_child(m)
	m.position=v3((p+to)*.5,1.05)
	m.rotation.y=angle(to-p)
	var t=m.create_tween()
	t.tween_property(m,"scale",Vector3(.05,.05,1.),.24)
	t.tween_callback(m.queue_free)

func build_audio():
	var rng=RandomNumberGenerator.new()
	rng.seed=500
	for key in ["tap","swipe","hurt","level","spell","step","loot","bark","thunder"]:
		var spec={"thunder":[1.45,88.,31.,.62],"tap":[.065,680.,290.,.08],"swipe":[.19,220.,65.,.54],"hurt":[.18,125.,38.,.27],"level":[.51,240.,1150.,.03],"spell":[.36,220.,660.,.11],"step":[.089,125.,58.,.39],"loot":[.21,1220.,2090.,.03],"bark":[.20,485.,172.,.20]}[key]
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var data=PackedByteArray()
		var count=int(22050*spec[0])
		data.resize(count*2)
		var phase=0.
		var noise=0.
		for i in count:
			var x=float(i)/count
			phase+=TAU*lerpf(spec[1],spec[2],x)/22050
			noise=lerpf(noise,rng.randf_range(-1,1),.48)
			var value=sin(phase)+sin(phase*2.01)*.22
			if key=="bark":value=sin(phase+2.*sin(phase*.56))
			value=lerpf(value,noise,spec[3])*minf(x*28,1.)*pow(1.-x,1.7)
			data.encode_s16(i*2,int(value*9600))
		wav.data=data
		sound[key]=wav
	for i in 7:
		var player=AudioStreamPlayer.new()
		add_child(player)
		soundbanks.append(player)

func snd(key):
	if not optsound:return
	soundidx=(soundidx+1)%soundbanks.size()
	var player=soundbanks[soundidx]
	player.stream=sound[key]
	player.volume_db=-19 if key=="step" else -7
	player.pitch_scale=randf_range(.94,1.08)
	player.play()


func _exit_tree():
	if ost.loader!=null:ost.clear_window()
	codex.ui.c=null
	codex.forge.c=null
