extends RefCounted
const Threat=preload("res://threat812.gd")
const Coins=preload("res://coins810.gd")
## Gildenbestie im eigenen 3D-Raum. Die Vorschau gehört nicht zur Kampfgruppe.
const Book=preload("res://bestiary/catalog.gd")
const Eco=preload("res://ecology/diet.gd")
const PER_PAGE=10
const RANKS=["Alle","Normal","Elite","Boss","Pakete"]
const AREAS=["","wiese","wald","ufer","pass","ruine","gruft","schlund","riss"]
const TONES={
	"Feuer":"ff9060","Eis":"a3e6ff","Wind":"a5f9cf","Blitz":"f6da73",
	"Gift":"b5e477","Licht":"fff3ba","Schatten":"caaff4","Erde":"eab483",
	"Wasser":"75caff","Äther":"edb5f2","Stahl":"cad7e4","Natur":"8de5a1"
}

var viewport:SubViewport
var lens:Camera3D
var actor
var angle:=.32
var turning:=true
var elapsed:=0.
var attack:=0.
var selected:="hw001"
var section:=0
var zone:=0
var entries:Array[String]=[]
var acquired:=0
var acquired_forms:=0
var total_forms:=0
var variants:Array=[]
var forms_by_species:Dictionary={}
var displayed_base:=""
var forms_open:=false
var _screen_center:=Vector2.ZERO
var _last_size:=0.
var _lower:=0.

func open(h):
	close(h)
	h.g.show_screen("fauna")
	_filter()
	_count(h)
	_stage(h)
	_select(selected)
	h.queue_redraw()

func close(_h):
	forms_open=false
	if is_instance_valid(viewport):
		viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
		viewport.queue_free()
	viewport=null
	lens=null
	actor=null

func _count(h):
	var trophies:Dictionary=h.g.s.get("trophies",{})
	acquired=0
	acquired_forms=0
	total_forms=0
	forms_by_species.clear()
	for i in Book.count():
		var species:=Book.id(i)
		if int(trophies.get(species,0))>0:acquired+=1
		var profiles:Array=Eco.profiles(species)
		total_forms+=profiles.size()
		forms_by_species[species]=0
		for food_group in profiles:
			if int(trophies.get(Eco.full(species,food_group),0))>0:
				acquired_forms+=1
				forms_by_species[species]+=1

func _base()->String:
	return Eco.base(selected)

func _profile()->String:
	return Eco.profile(selected)

func _filter():
	entries.clear()
	for i in Book.count():
		var key:=Book.id(i)
		if section==4:
			if not Book.extras.has(key):continue
		elif section>0 and Book.rank(key)!=RANKS[section]:continue
		if zone>0 and Book.row(key)[2]!=AREAS[zone]:continue
		entries.append(key)
	if entries.is_empty():
		# Ein Gebiet ohne passenden Rang zeigt wieder seine gesamte Fauna.
		section=0
		zone=0
		_filter()
	if not entries.has(_base()):selected=entries.front()

func _page_count()->int:
	return ceili(float(entries.size())/PER_PAGE)

func _page()->int:
	return maxi(0,entries.find(_base()))/PER_PAGE

func _lure_ok(h)->bool:
	return h.g.room=="" and not h.g.wild86.safe(h.g.a)

func act(h,id):
	if h.g.menu!="fauna":return
	var command:String=id.get_slice(":",1)
	var value:String=id.get_slice(":",2)
	forms_open=not forms_open if command=="forms" and not variants.is_empty() else false
	if is_instance_valid(viewport):
		viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED if forms_open else SubViewport.UPDATE_ALWAYS
	match command:
		"select":
			if entries.has(Eco.base(value)) and Book.matches(value):_select(value)
		"form":
			# Null steht für die Grundform. In beide Richtungen wird umgeblättert.
			var pos:=variants.find(_profile())+1
			var target:=0 if value=="0" else posmod(pos+int(value),variants.size()+1)
			_select(Eco.full(_base(),"" if target==0 else variants[target-1]))
		"prev","next":
			var step:=1 if command=="next" else -1
			_select(entries[posmod(entries.find(_base())+step,entries.size())])
		"page":
			var target:=posmod(_page()+int(value),_page_count())
			_select(entries[target*PER_PAGE])
		"rank":
			section=clampi(int(value),0,RANKS.size()-1)
			zone=0
			_filter()
			_select(selected)
		"area":
			section=0
			zone=0 if value=="0" else posmod(zone+int(value),AREAS.size())
			_filter()
			_select(selected)
		"turn":turning=not turning
		"left","right":
			turning=false
			angle+=PI/6.*(-1. if command=="left" else 1.)
		"reset":
			turning=false
			angle=0.
		"strike":
			attack=.78
			turning=false
			angle=.4
	h.queue_redraw()

func _stage(h):
	viewport=SubViewport.new()
	viewport.name="Bestiarium"
	viewport.size=Vector2i(686,686)
	viewport.own_world_3d=true
	viewport.transparent_bg=true
	viewport.msaa_3d=Viewport.MSAA_2X
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	h.add_child(viewport)
	lens=Camera3D.new()
	viewport.add_child(lens)
	lens.current=true
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.rotation.x=-.158
	lens.far=60.
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color.TRANSPARENT
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dfecff")
	env.ambient_light_energy=.41
	lens.environment=env
	for lamp in [[-37.,-31.,"ffebce",.72],[-23.,141.,"9fe9ff",.97],[-11.,58.,"c1d9ff",.23]]:
		var light:=DirectionalLight3D.new()
		viewport.add_child(light)
		light.rotation_degrees=Vector3(lamp[0],lamp[1],0.)
		light.light_color=Color(lamp[2])
		light.light_energy=lamp[3]

func _select(key:String):
	if not is_instance_valid(viewport):return
	var keep_view:=is_instance_valid(actor) and displayed_base==Eco.base(key)
	if is_instance_valid(actor):
		actor.visible=false
		actor.queue_free()
	selected=key
	displayed_base=_base()
	variants=Eco.profiles(_base())
	actor=Book.actor(key)
	viewport.add_child(actor)
	actor.setup(key)
	actor.scale=Vector3.ONE*Book.stats(key)[7]
	if not keep_view:angle=.32
	elapsed=0.
	attack=0.
	actor.rotation.y=PI+angle
	_frame(0.)

func _frame(dt:float):
	# Der Blickraum jedes beweglichen Körperteils wird separat gemessen.
	# Dadurch bleiben auch Flügelspitzen und weit ausgeholte Waffen im Bild.
	var screen:Transform3D=Transform3D(lens.basis.inverse(),Vector3.ZERO)
	var bounds:=AABB()
	var valid:=false
	for limb in actor.rig.values():
		if not limb is MeshInstance3D or limb.mesh==null:continue
		var b:AABB=(screen*limb.global_transform)*limb.get_aabb()
		bounds=bounds.merge(b) if valid else b
		valid=true
	if not valid:return
	var center:=Vector2(bounds.get_center().x,bounds.get_center().y)
	var height:=maxf(.1,maxf(bounds.size.x,bounds.size.y))
	var span:=height*1.10
	if dt==0.:
		_last_size=span
		_screen_center=center
	else:
		_screen_center=_screen_center.lerp(center,1.-exp(-dt*5.))
		var delta:Vector2=(center-_screen_center).abs()
		var need:=maxf(bounds.size.x+2.*delta.x,bounds.size.y+2.*delta.y)
		_last_size=maxf(need*1.02,lerpf(_last_size,span,1.-exp(-dt*4.)))
	lens.size=_last_size
	lens.position=lens.basis*Vector3(_screen_center.x,_screen_center.y,18.)
	_lower=clampf(.5+(_screen_center.y-bounds.position.y)/_last_size,.5,.988)

func tick(h,dt):
	if h.g.menu!="fauna" or forms_open or not is_instance_valid(actor):return
	elapsed+=dt
	attack=maxf(0.,attack-dt)
	if turning and elapsed>1.3:angle+=dt*.445
	actor.rotation.y=PI+angle
	actor.pose(dt,false,attack/.78)
	_frame(dt)

func _tone(h,key:String)->Color:
	match Book.rank(key):
		"Boss":return h.red
		"Elite":return h.gold
	return h.cyan

func _shorten(t:String,font:Font,width:float,sz:=12)->String:
	if font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x<=width:return t
	var lo:=0
	var hi:=t.length()
	while lo+1<hi:
		var mid:=(lo+hi)/2
		if font.get_string_size(t.left(mid)+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:hi=mid
		else:lo=mid
	return t.left(lo)+"…"

func _index(h,x:float,y:float):
	var count:=entries.size()
	var page:=_page()
	h.btn(x,y,38,34,"‹","fauna:area:-1",3,22)
	h.btn(x+43,y,164,34,"Alle Gebiete" if zone==0 else Book.ZONE[AREAS[zone]],"fauna:area:0",3 if zone==0 else 1,16)
	h.btn(x+212,y,38,34,"›","fauna:area:1",3,22)
	var trophies:Dictionary=h.g.s.get("trophies",{})
	for j in PER_PAGE:
		var idx:=j+page*PER_PAGE
		if idx>=count:break
		var key:String=entries[idx]
		var r:=Book.row(key)
		var top:float=y+43+j*39.4
		var chosen:=_base()==key
		var hover:bool=h.keyrect(x,top,250,37,"fauna:select:"+key)
		var color:=_tone(h,key)
		if chosen or hover:
			h.box(x,top,250,37,h.tint if chosen else h.panel,h.edge if chosen else h.tint,6)
		else:
			h.line(x+3,top+37,243,Color("263e4d"))
		h.text(x+7,top+9,"MOD" if Book.extras.has(key) else key.right(3),14,color,h.bold)
		h.text(x+46,top+7,_shorten(h.local814(r[0]),h.bold,179),17,h.white if chosen or hover else h.sub,h.bold if chosen else h.body,false,179)
		if int(trophies.get(key,0))>0:h.gem(x+236,top+18,6,h.green)
		elif chosen:h.gem(x+236,top+18,5,h.gold)
	var pages:=_page_count()
	h.btn(x,y+445,48,44,"‹","fauna:page:-1" if pages>1 else "",0,26)
	h.text(x+125,y+456,"Seite %d / %d"%[page+1,pages],17,h.white,h.bold,true)
	h.btn(x+202,y+445,48,44,"›","fauna:page:1" if pages>1 else "",0,26)

func _percent(value:float)->String:
	return String.num(value,4).replace(".",",")+" %"

func _rule(data:Dictionary)->String:
	match data.get("family","other"):
		"dragon":return "Drachenregel"
		"slime":return "Schleimregel"
	if data.has("chance"):return "Auftauchen "+_percent(data.chance)
	return "Regionaler Pool"

func _drop_label(h,data:Dictionary)->String:
	var armory=h.g.inv.arsenal
	var key:String=data.drop
	var id:int=armory.lookup.get(key,armory.lookup.get("user/"+key,-1))
	var item:Dictionary=armory.get_item(id)
	if item.is_empty() or item.get("archived",false):return "Beute derzeit nicht verfügbar"
	return "Beute  ·  "+_percent(data.get("drop_chance",100))+"  ·  "+item.title

func _pack_plate(h,x:float,y:float,r:Array):
	var color:=Color(TONES.get(r[8],"a6eaff"))
	var rank:=_tone(h,selected)
	var center:=Vector2(x+187,y+225)
	h.box(x,y,374,431,Color("0a1c29"),Color("385468"),13)
	# Die Tinte des Rings entspricht dem Element des Wesens.
	for j in 17:
		h.draw_circle(center,169.-j*9.,Color(color,.012))
	for radius in [158.,165.]:
		h.draw_arc(center,radius,0.,TAU,100,Color(color,.23),1.,true)
	for j in 48:
		var ray:=Vector2.RIGHT.rotated(TAU*j/48.)
		if j%6==0:
			var p:=center+ray*165.
			h.gem(p.x,p.y,5.,Color(color,.67))
		else:h.draw_line(center+ray*158.,center+ray*(165. if j%3==0 else 162.),Color(color,.37),1.,true)
	var badge:="Nr. "+selected.right(3)
	if Book.extras.has(selected):
		badge="Modell "+Book.extras[selected].model.right(3)+"  ·  ×"+String.num(actor.scale.x,2).replace(".",",")
	h.text(x+19,y+14,badge,16,h.sub,h.bold,false,175)
	h.text(x+279,y+14,Threat.badge(selected),16,rank,h.bold,true,163)
	if is_instance_valid(viewport):
		var contact:=y+47+_lower*343.
		for j in 8:
			var shadow:=PackedVector2Array()
			for k in 40:
				var pos:=Vector2.RIGHT.rotated(TAU*k/40.)
				shadow.append(Vector2(x+187,contact)+pos*Vector2(90.-j*9.,11.-j*.9))
			h.draw_colored_polygon(shadow,Color(0.,.01,.035,.095))
		h.draw_texture_rect(viewport.get_texture(),Rect2(x+15.5,y+47.,343.,343.),false)
	var caption:String=r[8]
	if Book.extras.has(selected):caption+="  ·  "+_rule(Book.extras[selected])
	h.text(x+187,y+397,caption,17,color,h.bold,true,352)
	h.btn(x,y+445,48,44,"‹","fauna:left",0,26)
	h.btn(x+55,y+445,129,44,"Anhalten" if turning else "Drehen","fauna:turn",0,17)
	h.btn(x+191,y+445,128,44,"Angriff","fauna:strike",3,17)
	h.btn(x+326,y+445,48,44,"›","fauna:right",0,26)

func _plate(h,x:float,y:float,r:Array):
	if Book.extras.has(selected):
		_pack_plate(h,x,y,r)
		return
	var idx:=variants.find(_profile())+1
	var caption:="Unterart %d von %d"%[idx,variants.size()] if idx else "Grundform  +  %d Unterarten"%variants.size()
	h.btn(x,y,44,40,"‹","fauna:form:-1",3,24)
	h.btn(x+330,y,44,40,"›","fauna:form:1",3,24)
	var hover:bool=h.keyrect(x+50,y,274,40,"fauna:forms")
	h.box(x+50,y,274,40,h.tint if hover or forms_open else h.panel,h.gold if forms_open else h.edge,9)
	for j in 3:h.line(x+64,y+14+j*6,17,h.gold)
	h.text(x+199,y+9,"Zur 3D-Ansicht" if forms_open else caption,17,h.gold,h.bold,true,222)
	if forms_open:_chooser(h,x,y+50)
	else:_portrait(h,x,y+50,r)
	h.btn(x,y+445,48,44,"‹","fauna:left",0,26)
	h.btn(x+55,y+445,129,44,"Anhalten" if turning else "Drehen","fauna:turn",0,17)
	h.btn(x+191,y+445,128,44,"Angriff","fauna:strike",3,17)
	h.btn(x+326,y+445,48,44,"›","fauna:right",0,26)

func _chooser(h,x:float,y:float):
	# Die Grundform bleibt oben. Ein Klick springt direkt zum Eintrag.
	var parent:=_base()
	var trophies:Dictionary=h.g.s.get("trophies",{})
	var compact:=variants.size()>4
	var columns:=2 if compact else 1
	var w:=183. if compact else 374.
	var pitch:=55. if compact else 82.
	h.btn(x,y,374,44,"Grundform   ·   "+Book.row(parent)[0],"fauna:select:"+parent,1 if selected==parent else 0,17)
	for i in variants.size():
		var profile:String=variants[i]
		var key:=Eco.full(parent,profile)
		var row:=Book.row(key)
		var color:=Color(TONES.get(row[8],"a6eaff"))
		var left:=x+(i%columns)*(w+8.)
		var top:=y+53+(i/columns)*pitch
		var hi:bool=h.keyrect(left,top,w,pitch-6,"fauna:select:"+key)
		var active:=selected==key
		h.box(left,top,w,pitch-6,h.tint if active or hi else h.panel,color if active else Color("385468"),7)
		var pad:=8. if compact else 16.
		var line_y:=top+(4. if compact else 12.)
		h.text(left+pad,line_y,row[0],15 if compact else 19,h.white,h.bold,false,w-pad-20)
		var food:="%d × %s"%[Eco.required(profile),Eco.food(parent,profile)]
		h.text(left+pad,line_y+(21. if compact else 30.),food,14 if compact else 16,color,h.body,false,w-pad*2)
		if int(trophies.get(key,0))>0:h.gem(left+w-12,line_y+10,5,h.green)

func _portrait(h,x:float,y:float,r:Array):
	var color:=Color(TONES.get(r[8],"a6eaff"))
	var rank:=_tone(h,selected)
	var center:=Vector2(x+187,y+190)
	h.box(x,y,374,381,Color("0a1c29"),Color("385468"),13)
	for j in 16:
		h.draw_circle(center,150.-j*9.,Color(color,.012))
	for radius in [141.,148.]:
		h.draw_arc(center,radius,0.,TAU,100,Color(color,.24),1.,true)
	for j in 48:
		var ray:=Vector2.RIGHT.rotated(TAU*j/48.)
		if j%6==0:
			var p:=center+ray*148.
			h.gem(p.x,p.y,5.,Color(color,.67))
		else:h.draw_line(center+ray*141.,center+ray*(148. if j%3==0 else 145.),Color(color,.37),1.,true)
	h.text(x+15,y+10,"Nr. "+_base().right(3),15,h.sub,h.bold)
	h.text(x+131,y+10,r[8],15,color,h.bold,true,92)
	h.text(x+280,y+10,Threat.badge(selected),15,rank,h.bold,true,156)
	if is_instance_valid(viewport):
		var contact:=y+34+_lower*311.
		for j in 8:
			var shadow:=PackedVector2Array()
			for k in 40:
				var pos:=Vector2.RIGHT.rotated(TAU*k/40.)
				shadow.append(Vector2(x+187,contact)+pos*Vector2(83.-j*8.,10.-j*.9))
			h.draw_colored_polygon(shadow,Color(0.,.01,.035,.095))
		h.draw_texture_rect(viewport.get_texture(),Rect2(x+31.5,y+34.,311.,311.),false)
	var profile:=_profile()
	if profile=="":
		var n:int=forms_by_species.get(_base(),0)
		h.text(x+187,y+348,"%d von %d Unterarten besiegt"%[n,variants.size()],16,h.green if n else h.sub,h.bold,true,344)
	else:
		var food:=Eco.food(_base(),profile)
		h.text(x+187,y+348,"%s   ·   %d von 5 Portionen"%[food,Eco.required(profile)],16,color,h.bold,true,348)

func _fit_note(h,x:float,y:float,w:float,t:String,lines:int):
	t=h.local814(t)
	var font_size:=17
	var parts:Array[String]=[]
	while font_size>=13:
		parts.clear()
		var ln:=""
		for wd in t.split(" ",false):
			var phrase:String=wd if ln=="" else ln+" "+wd
			if h.body.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>w:
				if ln!="":parts.append(ln)
				ln=_shorten(wd,h.body,w,font_size)
			else:ln=phrase
		parts.append(ln)
		if parts.size()<=lines or font_size==13:break
		font_size-=1
	if parts.size()>lines:
		parts[lines-1]=_shorten(parts[lines-1]+"…",h.body,w,font_size)
	for j in mini(lines,parts.size()):
		h.text(x,y+j*21,parts[j],font_size,h.sub,h.body,false,0,true)

func _details(h,x:float,y:float,r:Array):
	var values:=Book.stats(selected)
	var info=Threat.profile(selected)
	values[0]=Threat.health(values[0],info)
	values[4]=roundi(values[4]*(1.+info.hit_pct*.01))
	var qty:=int(h.g.s.get("trophies",{}).get(selected,0))
	h.text(x,y-2,_shorten(h.local814(r[0]),h.serif,406),30,h.white,h.serif,false,406)
	var habitat:String=_shorten(h.local814(r[1]),h.bold,228)+"   /   "+Book.ZONE[r[2]] if _profile()=="" else Eco.areas(_profile())
	h.text(x,y+40,habitat,17,h.gold,h.bold,false,406)
	h.box(x,y+76,406,67,h.panel,Color("29414e"),8)
	var stats:=[["Leben",0],["Schaden",4],["EP",5],["Münzen",6]]
	for idx in stats.size():
		var px:=x+50+idx*102
		if idx>0:h.draw_line(Vector2(px-51,y+88),Vector2(px-51,y+130),Color("38505e"))
		h.text(px,y+84,stats[idx][0],14,h.sub,h.bold,true)
		h.text(px,y+104,Coins.short(values[6]) if idx==3 else values[stats[idx][1]],21,h.white,h.bold,true,94)
	var rate=0 if Book.extras.has(selected) else Threat.chance(info)
	var odds="Gabe je nach Merkmal" if rate==0 else "%d %% Gabe"%rate
	if Book.extras.has(selected):odds="Paketwerte"
	h.text(x,y+149,"LP +%d %%   ·   Schaden +%d %%   ·   "%[info.hp_pct,info.hit_pct]+odds,15,h.gold,h.bold,false,405)
	_fit_note(h,x,y+174,405,r[7],3)
	h.box(x,y+253,406,109,Color("102c39"),Color("345364"),8)
	h.text(x+15,y+262,_shorten(h.local814(r[5]),h.bold,375),19,h.cyan,h.bold,false,375)
	_fit_note(h,x+15,y+290,376,Book.HINT[r[4]],3)
	h.text(x,y+375,"TROPHÄE DER ART" if _profile()=="" else "TROPHÄE DER UNTERART",13,h.muted,h.bold)
	h.text(x,y+397,_shorten(h.local814(r[6]),h.bold,321),19,h.white,h.bold,false,321)
	h.text(x+366,y+397,"× "+str(qty),19,h.green if qty else h.muted,h.bold,true,76)
	var data:Dictionary=Book.extras.get(selected,{})
	if data.has("drop"):
		h.text(x,y+421,_shorten(_drop_label(h,data),h.bold,406),15,h.gold,h.bold,false,406)
	if data.is_empty():
		var material:String=h.g.inv.arsenal.source_hint(_base())
		if material!="":h.text(x,y+421,_shorten("Werkstoff   ·   "+material,h.bold,406),15,h.gold,h.bold,false,406)
		h.btn(x,y+445,175,44,"Füttern","feeding",3,18)
		if _lure_ok(h):
			h.btn(x+184,y+445,222,44,"Anlocken","lure:"+selected,2 if Book.rank(selected)=="Boss" else 1,18)
		else:
			h.box(x+184,y+445,222,44,h.panel,Color("425461"),8)
			h.text(x+295,y+456,"Anlocken nur in der Wildnis",16,h.sub,h.body,true,204)
	elif _lure_ok(h):
		h.btn(x,y+445,406,44,"Anlocken","lure:"+selected,2 if Book.rank(selected)=="Boss" else 1,18)
	else:
		h.box(x,y+445,406,44,h.panel,Color("425461"),8)
		h.text(x+203,y+456,"Anlocken ist nur in der Wildnis möglich.",16,h.sub,h.body,true,389)

func draw(h):
	if entries.is_empty():return
	var progress:="%d / %d Arten   ·   %d / %d Unterarten besiegt"%[acquired,Book.count(),acquired_forms,total_forms]
	var p:Vector2=h.pane("Bestiarium der Gilde",progress)
	var x:=p.x
	var y:=p.y
	var tabs:=4 if Book.extras.is_empty() else 5
	var stride:=443./tabs
	h.btn(x+422,y-85,124,43,"Wildnis","fieldbook",3,16)
	for i in tabs:
		h.btn(x+553+i*stride,y-85,stride-8,43,RANKS[i],"fauna:rank:"+str(i),1 if section==i and zone==0 else 0,17)
	var r:=Book.row(selected)
	_index(h,x,y)
	_plate(h,x+266,y,r)
	_details(h,x+656,y,r)
