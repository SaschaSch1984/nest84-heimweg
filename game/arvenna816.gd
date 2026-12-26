extends RefCounted
## Survey workspace. The campaign position and clock stay put during route trials.
const ISLAND=preload("res://arvenna/insel.png")
const Passage=preload("res://wege_e2/torraum.gd")
const Site=preload("res://ort_e1.gd")
var site
const Terrain=preload("res://field816.gd")
const MAP=Vector2(672,432)
const ROOT="res://arvenna/"
var g
var registry={}
var catalog={}
var selected="a05"
var choice=0
var current={}
var progress={}
var error=""
var stage:Node3D
var camera:Camera3D
var cache
var saved_transform:Transform3D
var saved_visible=true
var saved_pose=true
var sources=[]
var loaded={}
var at=Vector2.ZERO
var yaw=0.
var looking=false
var facing=0.
var measured=false
var label=""
var real_mode=false

func _data(path):
	if FileAccess.file_exists(path):
		var raw=FileAccess.get_file_as_string(path)
		if raw.length()<1024*1024:
			var result=JSON.parse_string(raw)
			if result is Dictionary:return result
	return {}

func setup(game):
	g=game
	if registry.is_empty():
		registry=_data(ROOT+"index.json")
		for r in registry.get("districts",[]):
			if r is Dictionary and str(r.get("id","")).length()==3:catalog[r.id]=r
	var old=g.s.get("arvenna816")
	progress={"v":1,"surveyed":[],"last":"a05"}
	if old is Dictionary and old.get("v")==1:
		if old.get("last") is String and old.last in catalog:progress.last=old.last
		if old.get("surveyed") is Array:
			for link in registry.get("links",[]):
				if link.id in old.surveyed:progress.surveyed.append(link.id)
	g.s.arvenna816=progress
	selected=progress.last
	current={}
	choice=0
	error=""

func get_region(id):
	if not id in catalog:return {}
	var f=ROOT+id+"/region.json"
	var row=_data(f)
	if row.get("schema")!="arvenna.plan/1" or row.get("id")!=id or not row.get("gates") is Array or row.gates.is_empty():return {}
	if FileAccess.get_sha256(f)!=catalog[id].sha256:return {}
	return row

func pick(id):
	var r=get_region(id)
	if r.is_empty():
		error="Gebietsblatt fehlt oder gehört zu einer anderen Ausgabe."
		return false
	current=r
	selected=id
	progress.last=id
	choice=0
	for i in r.gates.size():
		if r.gates[i].id=="P14":choice=i
	error=""
	return true

func open():
	if not g.started or g.loading or stage!=null:return
	if not g.charts.world_access():
		g.charts.browse("world")
		return
	if not pick(selected) and current.is_empty():
		g.toast(error)
		return
	g.show_screen("arvenna816")

func visit():
	if g.menu!="arvenna816" or not g.charts.world_access() or site!=null or stage!=null:return
	if g.dungeon() or g.academy.trial():
		error="Verlasse erst die Prüfung oder den Dungeon."
		return
	var candidate=Site.new()
	if candidate.start(g,current,_data(Site.HOST+selected+"/bau/inhalt.json")):
		site=candidate
		error=""
		g.msgtime=0.
		g.show_screen("site_e1")
	else:error="Ortsprobe fehlt. Das Planmodell ist verfügbar."

func inspect_pair():
	if g.menu!="arvenna816" or not g.charts.world_access() or site!=null or stage!=null:return
	if g.dungeon() or g.academy.trial():return
	var pair=_pair()
	if pair.size()!=2:
		error="Kein abgestimmtes Anschlusspaar."
		return
	var candidate=Passage.new()
	if candidate.start(g,pair):
		site=candidate
		error=""
		g.msgtime=0.
		g.show_screen("site_e1")
	else:error="Grenzprobe fehlt. Das Planmodell ist verfügbar."

func site_input(event):
	if site==null:return true
	var result=site.key(event)
	if result=="leave":g.show_screen("arvenna816")
	return result!=""

func close_site():
	if site!=null:site.dispose(g)
	site=null

func act(_h,id):
	var verb=id.get_slice(":",1)
	if g.menu=="site_e1":
		if verb in ["talk","stop"]:
			var event=InputEventKey.new()
			event.keycode=KEY_E if verb=="talk" else KEY_TAB
			event.pressed=true
			site_input(event)
		return
	if verb=="open":open();return
	if g.menu=="survey816":
		if verb=="return":leave()
		elif verb=="turn":yaw=wrapf(yaw+PI,-PI,PI)
		return
	if g.menu!="arvenna816" or not g.charts.world_access():return
	match verb:
		"pick":pick(id.get_slice(":",2))
		"next":choice=posmod(choice+int(id.get_slice(":",2)),current.gates.size())
		"test":launch()
		"site":visit()
		"probe":inspect_pair()
		"world":g.charts.browse("world")
		"lore":g.realms.open()

func draw(h):
	var p=h.pane("Arvenna   /   Die Grenzwege","12 Gebiete    ·    20 Verbindungen    ·    %d Wege vermessen    /    Gildenatlas"%progress.surveyed.size())
	var x=p.x
	var y=p.y
	h.box(x-3,y-3,678,438,Color("193541"),h.gold,6)
	h.draw_texture_rect(ISLAND,Rect2(p,MAP),false)
	for link in registry.links:
		var spot=p+Vector2(link.marker[0],link.marker[1])
		var focus=current.gates[choice].id==link.id
		var achieved=link.id in progress.surveyed
		var radius=8. if focus else 4.5 if achieved else 3.
		h.draw_circle(spot,radius+1.85,Color("193342"),true,-1.,true)
		h.draw_circle(spot,radius,h.green if achieved else h.gold if focus else Color("e2be86"),true,-1.,true)
		if focus:
			h.draw_circle(spot,3.,Color("aa3516"),true,-1.,true)
			h.draw_arc(spot,13.,0.,TAU,32,Color("84331c"),2.2,true)
	for id in catalog:
		var r=catalog[id]
		var pos=p+Vector2(r.marker[0],r.marker[1])
		var w=clampf(h.bold.get_string_size(r.name,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+18.,76.,120.)
		var b=pos-Vector2(w*.5,17)
		var focus=h.keyrect(b.x,b.y,w,34,"arvenna816:pick:"+id)
		var on=selected==id
		h.box(b.x,b.y,w,34,Color("954326") if on else h.tint if focus else Color("123341ed"),h.gold if on or focus else Color("c6ac78"),6,2 if on else 1)
		h.text(pos.x,pos.y-10,r.name,15,h.white,h.bold,true,w-10.)
	h.text(x,y+450,"Geplante Trassen   ·   Stern bei Aurecanto   ·   Geländeprobe ohne Zeitreise",16,h.sub,h.body,false,674)
	x+=695
	h.text(x,y,selected.to_upper()+"    "+current.name,29,h.gold,h.serif,false,364)
	h.text(x,y+46,"Orte im Bauplan",17,h.cyan,h.bold)
	for i in current.places.size():
		var v=current.places[i]
		var cy=y+70+i*23
		h.gem(x+7,cy+11,4,h.gold)
		h.text(x+21,cy,v.name,17,h.white,h.bold,false,320)
	h.btn(x,y+192,359,43,"E1  ·  "+Site.STOPS[selected][0]+" erkunden","arvenna816:site",1,17)
	var pnt=current.gates[choice]
	var done=pnt.id in progress.surveyed
	h.text(x,y+247,"Weg %d/%d    ·    %s"%[choice+1,current.gates.size(),"Vermessen" if done else "Unvermessen"],16,h.cyan,h.bold)
	h.btn(x,y+275,45,46,"‹","arvenna816:next:-1",3,24)
	h.btn(x+314,y+275,45,46,"›","arvenna816:next:1",3,24)
	h.text(x+179,y+283,pnt.id+"   /   "+catalog[pnt.to].name,21,h.white,h.serif,true,255)
	h.para(x,y+333,error if error!="" else "%d m befahrbar. Pos1 zum Streckenstart. Deine Reise pausiert."%(600 if pnt.id in ["P04","P14","P20"] else 40),356,16,h.gold if error!="" else h.sub,21)
	h.btn(x,y+391,171,51,"Planmodell","arvenna816:test",3,17)
	h.btn(x+183,y+391,176,51,"E2 prüfen","arvenna816:probe",1,17)
	h.btn(x,y+453,171,41,"Kartenmappe","arvenna816:world",3,16)
	h.btn(x+183,y+453,176,41,"Reiche","arvenna816:lore",0,16)

func _pair():
	var a=current.gates[choice]
	var other=get_region(a.to)
	if other.is_empty():return []
	for b in other.gates:
		if b.id==a.id and b.to==current.id and b.world_m==a.world_m and b.width==a.width and b.y==a.y and b.outward[0]==-a.outward[0] and b.outward[1]==-a.outward[1]:
			return [{"area":current,"gate":a},{"area":other,"gate":b}]
	return []

func launch():
	if g.menu!="arvenna816" or not g.charts.world_access() or stage!=null:return
	sources=_pair()
	if sources.is_empty():
		error="Der Nachbaranschluss ist noch nicht freigegeben."
		return
	# A practice journey cannot bypass a trial, teleport the party or tick the campaign.
	if g.dungeon() or g.academy.trial():
		error="Verlasse erst die Prüfung oder den Dungeon."
		return
	error=""
	g.show_screen("survey816")
	g.msgtime=0.
	stage=Node3D.new()
	stage.name="Grenzweg"
	g.add_child(stage)
	camera=Camera3D.new()
	stage.add_child(camera)
	camera.fov=61
	camera.near=.08
	camera.far=190.
	camera.environment=g.skyenv.duplicate()
	camera.environment.fog_enabled=true
	camera.environment.fog_density=.009
	camera.environment.fog_light_color=Color("b8c6d6")
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("c9dcfc")
	camera.environment.ambient_light_energy=.37
	camera.current=true
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-39,-51,0)
	sun.light_energy=.49
	sun.light_color=Color("ffe2b6")
	sun.shadow_enabled=g.s.shadow
	sun.directional_shadow_max_distance=47.
	sun.shadow_bias=.06
	stage.add_child(sun)
	saved_visible=g.world.visible
	saved_transform=g.hero.transform
	saved_pose=g.hero.visible
	g.hero.reparent(stage,false)
	g.world.visible=false
	g.hero.visible=true
	at=Vector2(0,22)
	yaw=0.
	facing=0.
	measured=false
	looking=false
	cache=Terrain.new()
	cache.prepare(g.s.outdoor_detail)
	stream()
	update_pose(Vector2.ZERO,.016)

# Optional 256 m tiles. Preflight every reference before adding any child.
# A cell uses district-local coordinates. Only cells around the current seam are needed.
func _attach_cells(block,base,proof,world_m):
	var cells=proof.get("cells",[])
	if not cells is Array or cells.size()>4096:return false
	if cells.is_empty():return true
	var pending=[]
	var names={}
	var occupied={}
	var box=Rect2(Vector2(world_m[0],world_m[1])-Vector2(184,184),Vector2(368,368))
	for spec in cells:
		if not spec is Dictionary or not spec.get("grid") is Array or spec.grid.size()!=2:return false
		for val in spec.grid:
			if typeof(val) not in [TYPE_FLOAT,TYPE_INT] or val!=floor(val) or abs(val)>10000:return false
		var cell=Vector2i(spec.grid[0],spec.grid[1])
		var filename=spec.get("file")
		if not filename is String or not filename.is_valid_filename() or not filename.ends_with(".tscn") or not filename.begins_with(proof.id+"_"):return false
		if cell in occupied or filename in names:return false
		occupied[cell]=true
		names[filename]=true
		if not box.intersects(Rect2(Vector2(cell)*256.,Vector2(256,256))):continue
		var path=base+"cells/"+filename
		if not ResourceLoader.exists(path,"PackedScene"):return false
		pending.append(path)
	if pending.is_empty():return false
	for path in pending:
		var scene=load(path)
		if not scene is PackedScene:return false
		var piece=scene.instantiate()
		if not piece is Node3D:
			if is_instance_valid(piece):piece.free()
			return false
		block.add_child(piece)
	return true

func mount(row,side):
	var module=Node3D.new()
	module.name=row.area.id
	stage.add_child(module)
	var base=ROOT+row.area.id+"/bau/"
	var scene_path=base+"region.tscn"
	var proof=_data(base+"inhalt.json")
	# Only trusted project scenes, never user packs, are eligible for the loader.
	var valid=proof.get("id")==row.area.id and proof.get("plan_id")==registry.id and proof.get("origin_m")==row.area.origin_m
	if valid and proof.get("schema")=="arvenna.entwurf/1" and proof.get("gate_ready") is Array and row.gate.id in proof.gate_ready and ResourceLoader.exists(scene_path,"PackedScene"):
		var scene=load(scene_path)
		if scene is PackedScene:
			var block=scene.instantiate()
			if block is Node3D and _attach_cells(block,base,proof,row.gate.world_m):
				var p=row.gate.xz
				var normal=row.gate.outward
				var axis=Vector3(normal[0],0.,normal[1])*float(side)
				# Local +Z points back toward the departure side. Both endpoints map to zero.
				var rotation=Basis(Vector3.UP,axis.signed_angle_to(Vector3.FORWARD,Vector3.UP))
				block.transform=Transform3D(rotation,-(rotation*Vector3(p[0],row.gate.y,p[1])))
				module.add_child(block)
				module.set_meta("authored",true)
				return module
			elif is_instance_valid(block):block.free()
	cache.patch(module,row.area.id,side,row.gate.id,row.area.name)
	return module

func stream():
	for i in 2:
		var side=1 if i==0 else -1
		var distance=-at.y*side
		if distance<56. and not loaded.has(i):loaded[i]=mount(sources[i],side)
		if distance>70. and loaded.has(i):
			var old=loaded[i]
			loaded.erase(i)
			old.free()
	var i=1 if at.y<0 else 0
	real_mode=loaded[i].get_meta("authored",false)
	label=sources[i].area.name
	if at.y<=-12. and not measured:
		measured=true
		var k=sources[0].gate.id
		if not k in progress.surveyed:
			progress.surveyed.append(k)
			if not g.save_game():
				progress.surveyed.pop_back()
				error="Nicht gespeichert. Wegprobe erneut starten."
			else:g.snd("loot")

func update_pose(vec,dt):
	var v=Vector3(at.x,0.,at.y)
	if vec.length_squared()>.00001:facing=g.angle(vec)
	g.hero.position=v
	g.hero.rotation.y=lerp_angle(g.hero.rotation.y,facing,1.-exp(-dt*13.))
	if g.hero.has_method("locomotion"):g.hero.locomotion(dt,vec,0.,Vector2.ZERO)
	g.hero.pose(dt,vec.length_squared()>.00001,0.)
	camera.position=v+Vector3(sin(yaw)*4.65,2.38,cos(yaw)*4.65)
	camera.look_at(v+Vector3(0,1.42,0),Vector3.UP)

func tick(dt):
	if stage==null:return
	var motion=g.hud.motion_vector()
	var old=at
	at+=motion.rotated(-yaw)*dt*(8. if Input.is_key_pressed(KEY_SHIFT) else 4.7)
	at.x=clampf(at.x,-2.62,2.62)
	at.y=clampf(at.y,-84.,84.)
	stream()
	update_pose(at-old,dt)

func input(_h,e):
	if e is InputEventKey:
		if e.pressed and not e.echo:
			match e.keycode:
				KEY_ESCAPE,KEY_M:leave()
				KEY_R:yaw=wrapf(yaw+PI,-PI,PI)
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		looking=e.pressed
		return true
	if e is InputEventMouseMotion and looking:
		yaw=wrapf(yaw-e.relative.x*.006,-PI,PI)
		return true
	return false

func overlay(h):
	if stage==null:return
	var code=sources[0].gate.id
	var goal=sources[1].area.name
	h.box(23,22,369,86,Color("102532ed"),h.gold,8)
	h.text(41,32,label,26,h.white,h.serif,false,366)
	h.text(41,72,"Wegprobe    /    "+code+"    ·    "+("Gebiet" if real_mode else "Planungsmodell"),16,h.gold,h.bold)
	h.btn(h.W-228,24,202,48,"Zurück   ·   Esc","arvenna816:return",3,17)
	var hint=("Vermessen    ·    "+goal) if measured else ("Weiter nach "+goal+"    ·    "+str(ceili(at.y+12.))+" m")
	if error!="":hint=error
	h.box(h.cx-228,26,456,48,Color("0c212ae8"),h.gold,7)
	h.text(h.cx,37,hint,18,h.cyan if measured else h.white,h.bold,true,438)
	h.box(h.cx-450,h.H-71,900,49,Color("102532ed"),h.gold,6)
	h.text(h.cx,h.H-58,("Ende der Probe   ·   " if absf(at.y)>83 else "")+"WASD  Laufen     /     Umschalt  Sprint     /     Rechts ziehen  Blick     /     R  Umdrehen",17,h.white,h.bold,true,873)

func leave():
	if stage==null:return
	g.show_screen("arvenna816")

func restore():
	if not is_instance_valid(stage):return
	g.hero.reparent(g.world,false)
	g.hero.transform=saved_transform
	g.hero.visible=saved_pose
	g.world.visible=saved_visible
	g.cam.current=true
	stage.free()
	camera=null
	stage=null
	cache=null
	loaded.clear()
	sources=[]
	looking=false
