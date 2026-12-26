extends RefCounted
var g
var rain
var drops=[]
var stars
var lamps=[]
var lightning=0.
var wait=7.
var interval=0.
var sky
var rain_field
var old_drop
var fine_drop=QuadMesh.new()
var mist=ShaderMaterial.new()
var bloom
var rng=RandomNumberGenerator.new()
const WEATHER=["Sonne","Regen","Nebel","Gewitter","Klar"]
func weather_name():return "Schneefall" if g.s.weather==1 and g.worldbook.winter() else WEATHER[g.s.weather]
func time_label():
	var minutes=floori(g.s.hour*60)
	return "Tag %d   ·   %02d:%02d   ·   %s"%[g.s.day,int(minutes/60.),minutes%60,weather_name()]
func multimesh(mesh,count):
	var v=MultiMeshInstance3D.new()
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=mesh
	m.instance_count=count
	v.multimesh=m
	v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(v)
	return v
func setup():
	rng.seed=86442
	sky=g.skyenv.sky.sky_material
	var line=BoxMesh.new()
	line.size=Vector3(.009,.34,.009)
	line.material=g.solid(Color(.765,.866,1.,.348))
	old_drop=line
	mist.shader=preload("res://precip810.gdshader")
	fine_drop.material=mist
	rain=multimesh(line,780)
	for i in 780:drops.append(Vector3(rng.randf_range(-10,10),rng.randf_range(0,12),rng.randf_range(-10,10)))
	rain_field=Basis(Vector3.FORWARD,-.22)
	var star=SphereMesh.new()
	star.radius=.27
	star.height=.54
	star.radial_segments=4
	star.rings=2
	star.material=g.solid(Color("dbedff"))
	stars=multimesh(star,680)
	for j in 680:
		var sc=rng.randf_range(.43,1.9)
		var offset=Vector3(rng.randf_range(-1,1),rng.randf_range(.03,1),rng.randf_range(-1,1)).normalized()*435.
		stars.multimesh.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*sc),offset))
	for p in [Vector2(2,27),Vector2(-2,17),Vector2(-21,-7),Vector2(4,-4),Vector2(30,8),Vector2(30,-3),Vector2(36,0),Vector2(-16,1),Vector2(72,83),Vector2(-108,-102)]:
		var l=OmniLight3D.new()
		l.omni_range=10.
		l.light_color=Color("ffb454")
		l.position=g.v3(p,3.8)
		g.world.add_child(l)
		lamps.append(l)
	bloom=OmniLight3D.new()
	g.world.add_child(bloom)
	bloom.omni_range=8.
	bloom.light_color=Color("ffdbad")
func apply():
	var e=g.skyenv
	var sun=g.light
	var outdoors=g.room in ["","hof"]
	sun.shadow_enabled=outdoors and g.s.shadow
	rain.visible=outdoors and g.s.weather in [1,3]
	var intensity=clampf((sin((g.s.hour-6.)*PI/12.)+.12)*1.95,0.,1.)
	var flurry=outdoors and g.worldbook.winter() and g.s.weather==1
	var drop=fine_drop if g.room=="" and g.polish.enabled else old_drop
	if rain.multimesh.mesh!=drop:rain.multimesh.mesh=drop
	mist.set_shader_parameter("winter",flurry)
	mist.set_shader_parameter("wind",.18 if g.s.weather==3 else .245)
	mist.set_shader_parameter("sunlight",intensity)
	stars.visible=outdoors and intensity<.23 and g.s.weather in [0,4]
	for l in lamps:
		l.visible=outdoors and intensity<.6 and g.a.distance_squared_to(g.flat(l.position))<2100.
		l.light_energy=.94*(1-intensity)
	bloom.visible=outdoors and intensity<.55
	bloom.light_energy=.55
	e.fog_enabled=outdoors
	if not outdoors:
		e.ambient_light_color=Color("c4d2ff") if g.dungeon() or g.room=="pocket" else Color("fff3e3")
		e.ambient_light_energy=.31 if g.dungeon() or g.room=="pocket" else .43
		sun.light_energy=.14 if g.dungeon() or g.room=="pocket" else .20
		sun.light_color=Color("b1c6f3") if g.dungeon() or g.room=="pocket" else Color("ffe6cd")
		sun.rotation_degrees=Vector3(-52,-24,0)
		g.polish.apply()
		return
	var overcast=[1.,.64,.8,.42,1.][g.s.weather]
	var day=intensity*overcast
	var sunset=clampf(1.-absf(intensity-.52)*2.,0,1)
	var cloud=Color("ffb882").lerp(Color("becbd9"),1.-overcast)
	sky.sky_top_color=Color("08122f").lerp(Color("308dde").lerp(Color("848c9f"),1.-overcast),day)
	sky.sky_horizon_color=Color("30395c").lerp(Color("d3f0ff"),day).lerp(cloud,sunset*.86)
	sky.ground_horizon_color=sky.sky_horizon_color
	e.ambient_light_color=Color("9fb5fb").lerp(Color("eef0ff"),day)
	e.ambient_light_energy=.255+.135*day+lightning
	e.fog_density=[.002,.005,.021,.009,.0014][g.s.weather]
	e.fog_light_color=Color("283654").lerp(Color("c3d9ee"),day).lerp(cloud,.49*sunset)
	sun.light_energy=.09+.36*day+lightning
	sun.light_color=Color("b6c4ff").lerp(Color("fff1d4"),intensity).lerp(Color("ff9856"),sunset*.56)
	sun.rotation_degrees=Vector3(-22.-intensity*31.,-35.+(g.s.hour-9.)*8,0)
	g.polish.apply()
# The slot's active play clock advances only during gameplay. Neither the world
# calendar nor a different story's time skips can finish these personal waits.
const STORY_SECOND=90
const MAX_CHAPTER_WAIT=300
const STUDY_WAIT=15*STORY_SECOND
var chapter_deadlines={}
func wait_length(years):
	return clampi(int(years)*STORY_SECOND,STORY_SECOND,MAX_CHAPTER_WAIT)
func start_chapter(key,years=1):
	chapter_deadlines[key]=g.playtime+wait_length(years)
func close_chapter(key):
	chapter_deadlines.erase(key)
func seconds_left(key):
	return maxi(0,ceili(chapter_deadlines.get(key,0.)-g.playtime-.000001))
func duration(seconds):
	return "%d Min. %02d Sek."%[int(seconds)/60,int(seconds)%60]
func chapter_hint(key):
	return "Noch "+duration(seconds_left(key))+" Spielzeit außerhalb der Menüs."
func _restore_chapter(saved,key,limit):
	var deadline=saved.get(key)
	var end=g.playtime+limit
	if (deadline is float or deadline is int) and is_finite(float(deadline)) and deadline>=0.:
		end=minf(end,float(deadline))
	chapter_deadlines[key]=end
func load_chapters():
	# Only rebuild pending waits. Old profiles keep completed milestones and
	# receive a fresh interval for every letter still in transit.
	var old=g.s.get("chapter814",{})
	var known=old is Dictionary and old.get("v",1)==1
	var saved=old.get("until",{}) if known else {}
	if not saved is Dictionary:saved={}
	chapter_deadlines={}
	if known:g.s.chapter814={"v":1,"until":chapter_deadlines}
	if g.s.lina in [2,6,10]:_restore_chapter(saved,"lina",MAX_CHAPTER_WAIT)
	for i in g.lives.N+1:
		if g.lives.path(i).waiting:
			_restore_chapter(saved,"life"+str(i),wait_length(g.lives.interval_years(i)))
	var mentor=g.saga.mentor
	for i in mentor.s.all:
		var r=mentor.s.all[i]
		if r.n>0 and r.n<7 and r.year<mentor.YEARS[r.n]:
			_restore_chapter(saved,"pupil"+str(i),wait_length(mentor.YEARS[r.n]-r.year))
	for i in 3:
		var academy=g.academy.book
		var key="academy"+str(i)
		if academy.progress[i] in [2,3,4] and (academy.days[i]>g.s.day or saved.has(key)):
			_restore_chapter(saved,key,STORY_SECOND)
	for r in g.legion.book.spirits.values():
		if r.anniversary>0:_restore_chapter(saved,"oath"+str(r.id),STORY_SECOND)
	var tree=g.worldbook.tree
	for i in 17:
		var phase=tree.rows[i].phase
		if phase in [1,2,3,4]:
			_restore_chapter(saved,"tree"+str(i),wait_length(tree.YEARS[phase]-tree.YEARS[phase-1]))
	var d=g.guild813.d
	if d.paid and d.years<15:
		_restore_chapter(saved,"solenne",STUDY_WAIT-d.years*STORY_SECOND)

func tick(dt):
	advance(dt*24./(60.*g.s.tempo))
	interval-=dt
	if interval<0:
		interval=.43
		apply()
	if not g.room in ["","hof"]:return
	if g.s.weather==3:
		wait-=dt
		if wait<=0:
			wait=rng.randf_range(8.,16.)
			lightning=.48
			g.snd("thunder")
	if lightning>0:
		lightning=maxf(0.,lightning-dt*1.25)
		apply()
	bloom.position=g.hero.position+Vector3.UP*2. if ("ost" in g and g.ost.active) else g.v3(g.a,2.)
	stars.position=g.cam.position
	if rain.visible:
		rain.position=g.hero.position
		var frost:bool=g.worldbook.winter() and g.s.weather==1
		var field:MultiMesh=rain.multimesh
		var fall:float=15. if g.s.weather==3 else 11.
		var step:float=dt
		var form:Basis=Basis.IDENTITY.scaled(Vector3(4.1,.105,4.1)) if frost else rain_field
		for i in drops.size():
			var d:Vector3=drops[i]
			d.y-=step*((1.17+.59*sin(i*3.48)) if frost else fall)
			d.x+=step*(.35+cos(i+d.y)*.65 if frost else 2.7)
			if frost:d.z+=step*.42*sin(i+d.y*.8)
			if d.y<-.4 or d.x>10. or absf(d.z)>10.:
				d.y=fposmod(d.y+.4,12.)-.4 if d.y<-.4 else 11.6
				d.z=rng.randf_range(-10.,10.)
				d.x=rng.randf_range(-10.,10.)
			drops[i]=d
			field.set_instance_transform(i,Transform3D(form,d))

const TEMPO=[30,60,120,240]
const NAMES=["30 Minuten","1 Stunde","2 Stunden","4 Stunden"]
const MONTHS=["Schneemond","Eismond","Saatmond","Blütenmond","Rosenmond","Sonnenmond","Heumond","Kornmond","Erntemond","Nebelmond","Windmond","Sternenmond"]
func advance(hours):
	g.life86.depart(hours)
	var s=g.s
	s.hour+=hours
	while s.hour>=24.-.0000001:
		s.hour=maxf(0.,s.hour-24.)
		s.day+=1
		if "atlas" in g:g.atlas.lease.dawn()
		g.inv.age_food()
		g.company.dawn()
		g.domain.dawn()
		g.legion.dawn()
		g.saga.dawn()
		g.life86.dawn()
		g.worldbook.dawn()
		g.routes86.dawn()
		g.hound.new_day(s.day)
		if "press813" in g:g.press813.dawn(s.day)
	s.weather_epoch+=hours
	while s.weather_epoch>=4.:
		s.weather=(s.weather+1)%WEATHER.size()
		s.weather_epoch-=4.
	g.life86.arrive()
func rest(hours):
	advance(hours)
	g.s.hp=g.maxhp()
	g.s.mp=g.maxmp()
	apply()
	g.save_game()
func date_label():
	var day=g.s.day-1
	var count=day%365
	var i=0
	for n in [31,28,31,30,31,30,31,31,30,31,30,31]:
		if count<n:break
		count-=n
		i+=1
	return "%d. %s   ·   Jahr %d"%[count+1,MONTHS[i],1+day/365]
func experienced():return maxi(maxi(g.saga.s.get("years",0),g.academy.experienced()),maxi((g.s.day-1)/365,maxi(g.lives.elapsed_years(),g.quest.year())))
func act(id):
	var key=id.get_slice(":",1)
	var n=int(id.get_slice(":",2))
	if key=="pace" and n in TEMPO:
		g.s.tempo=n
		g.save_game()
	if key=="wait":
		if g.battle._nearest(g.a,12.)!=null or g.dungeon():
			g.toast("Suche zum Warten einen sicheren Ort.")
			return
		advance(n)
		apply()
		g.show_screen("")
		g.save_game()
		g.toast(time_label())
func panel_time():
	var h=g.hud
	var p=h.pane("Die Zeit von Aurecanto",date_label()+"     /     "+time_label())
	var col=h.gold
	var x=p.x
	var y=p.y
	var center=p+Vector2(145,140)
	h.draw_circle(center,129,h.panel)
	for j in 96:
		var v=Vector2.UP.rotated(TAU*j/96.)
		h.draw_line(center+v*116,center+v*(105 if j%4==0 else 112),h.gold if j%4==0 else h.muted,2,true)
	for j in 24:
		var a=j*TAU/24.-PI*.5
		h.draw_arc(center,124,a,a+TAU/24.,8,h.cyan if j<6 or j>=18 else col,4,true)
	var hand=Vector2.UP.rotated(g.s.hour*TAU/24.)
	h.draw_circle(center+hand*124.,9,h.white)
	h.text(center.x,center.y-44,"%02d:%02d"%[int(g.s.hour),int(g.s.hour*60)%60],41,h.white,h.serif,true)
	h.text(center.x,center.y+22,weather_name(),19,col,h.bold,true)
	x+=319
	h.text(x,y+12,"Wie lange dauert ein Spieltag?",26,h.white,h.serif)
	for i in 4:h.btn(x+186*i,y+65,175,53,NAMES[i],"t:pace:"+str(TEMPO[i]),1 if g.s.tempo==TEMPO[i] else 0,18)
	h.text(x,y+140,"1 Stunde im Spiel dauert %d min %02d s in deiner Welt."%[(g.s.tempo*60/24)/60,(g.s.tempo*60/24)%60],19,h.cyan,h.bold)
	h.para(x,y+178,"Beim Spielen läuft die Uhr. Menüs und Gespräche halten sie an. Schlafen dauert acht Stunden und heilt dich. Warten bringt nur die Uhr voran.",725,18,h.sub,26)
	h.text(x,y+265,"Warten",18,col,h.bold)
	for i in 4:h.btn(x+133+i*151,y+251,143,50,["1 Stunde","3 Stunden","6 Stunden","12 Stunden"][i],"t:wait:"+str([1,3,6,12][i]),3,17)
	h.line(p.x,y+325,1060)
	h.text(p.x,y+346,"Gebunden an die Zeit   ·   "+str(experienced())+" erlebte Jahre",24,col,h.serif)
	h.para(p.x,y+393,"Ein Stadtjahr hat 365 Tage. Briefe brauchen Spielzeit außerhalb der Menüs. Schlafen, Warten und Zeitsprünge verkürzen sie nicht. Mehrere Geschichten können gleichzeitig weiterlaufen.",765,18,h.white,26)
	h.btn(p.x+822,y+374,232,54,"Lebenswege   H","lives",1,18)
	h.text(p.x+938,y+446,"Gealtert  +%d Jahre"%(experienced()/10),17,h.cyan,h.bold,true)

