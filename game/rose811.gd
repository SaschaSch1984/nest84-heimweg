extends RefCounted
## The actual hotbar acts on the player's three configured sets, including remaps.
const CROWN=preload("res://filigree/crown.svg")
const BRIAR=preload("res://filigree/briar.svg")
const LIGHT=preload("res://filigree/glass.svg")
const BLOOD=preload("res://filigree/blood.svg")
const TIDE=preload("res://filigree/tide.svg")
const ICONS=[preload("res://filigree/vial.svg"),preload("res://filigree/dash.svg"),preload("res://filigree/sword.svg"),preload("res://filigree/arcana.svg"),preload("res://filigree/book.svg")]
const BRASS=Color("987040")
const PALE=Color("ffdb91")
const VEIL=Color("120f16ec")
const INSET=Color("0a080ded")
var mode=1
var frames=0
var peak=0.
var sample=0
var last=0
var history=[]
var fps=0
var milliseconds=0.
var worst=0.
var tip=""
var h
var g
const PREFS="user://display811.cfg"
var scale_step=0
var scales=[1.,.85,.70]

func restore(hud):
	var cfg=ConfigFile.new()
	if cfg.load(PREFS)!=OK:return
	var value=cfg.get_value("video","fps",1)
	if value is int and value in [0,1,2]:mode=value
	value=cfg.get_value("video","scale",0)
	if value is int and value in [0,1,2]:scale_step=value
	if not OS.has_feature("mobile"):hud.get_viewport().scaling_3d_scale=scales[scale_step]

func persist():
	var cfg=ConfigFile.new()
	cfg.set_value("video","fps",mode)
	cfg.set_value("video","scale",scale_step)
	if cfg.save(PREFS)!=OK:push_warning("Anzeigeoptionen konnten nicht gespeichert werden.")

func resolution(hud):
	scale_step=(scale_step+1)%scales.size()
	hud.get_viewport().scaling_3d_scale=scales[scale_step]
	hud.g.clockwork.apply()
	persist()


func sample_frame():
	# Wall time bypasses both physics clamping and the game's own time scale.
	var now=Time.get_ticks_usec()
	if last>0 and now>last and mode>0:
		peak=maxf(peak,(now-last)*.001)
		frames+=1
		if now-sample>=500000:
			milliseconds=(now-sample)*.001/frames
			fps=1000./milliseconds
			worst=peak
			history.append(peak)
			if history.size()>32:history.pop_front()
			frames=0
			sample=now
			peak=0.
	else:sample=now
	last=now

func reset():
	sample=0
	last=0
	frames=0
	peak=0.

func cycle():
	mode=(mode+1)%3
	reset()
	history.clear()
	persist()

func monitor(hud):
	if mode==0:return
	h=hud
	var classic=not h.g.s.compact or h.touch
	var x=28 if classic else 22
	var y=(h.H-116) if classic else 99
	var focus=h.keyrect(x,y,115,36,"frames")
	var color=h.green if fps>=50 else (PALE if fps>=30 else h.red)
	if fps==0:color=h.sub
	h.box(x,y,115,36,h.tint if focus else VEIL,BRASS,4)
	h.draw_circle(Vector2(x+14,y+18),3.5,color,true,-1,true)
	h.text(x+26,y+8,(("%.1f FPS"%fps) if fps<10. else ("%d FPS"%roundi(fps))) if fps>0. else "– FPS",16,color,h.bold,false,85)
	if mode==1 and not focus:return
	y=h.H-293 if classic else 275
	h.box(x,y,286,148,VEIL,BRASS,5)
	h.text(x+13,y+10,"Bildzeit   ·   letzte 16 Sekunden",15,PALE,h.bold)
	h.text(x+13,y+34,"Ø %.1f ms     Spitze %.1f ms"%[milliseconds,worst],15,h.white,h.bold,false,254)
	for i in history.size():
		var v=minf(42.,history[i]*.52)
		h.draw_rect(Rect2(x+14+(32-history.size()+i)*8,y+103-v,6,v),h.red if history[i]>33.34 else h.gold if history[i]>18. else h.green)
	h.line(x+14,y+94,256,Color(h.white,.29))
	h.line(x+14,y+104,256,h.edge)
	h.text(x+13,y+116,"Umschalt + F3    ·    Anzeige wechseln",13,h.sub,h.body,false,260)

func globe(p,value,cap,life):
	var ratio=clampf(float(value)/maxf(1,cap),0.,1.)
	var at=Rect2(p-Vector2.ONE*72,Vector2.ONE*144)
	h.draw_texture_rect(CROWN,at,false)
	if ratio>0:
		var texture=BLOOD if life else TIDE
		var cut=(142.-124.*ratio)/160.
		var region=Rect2(0,cut*texture.get_height(),texture.get_width(),(1.-cut)*texture.get_height())
		h.draw_texture_rect_region(texture,Rect2(at.position+Vector2(0,cut*144),Vector2(144,(1.-cut)*144)),region)
		if ratio<.995:
			var radius=55.8
			var dx=radius*sqrt(maxf(.0,1.-pow(1.-2.*ratio,2)))
			h.line(p.x-dx,p.y+radius*(1.-2.*ratio),2*dx,Color("ffebc5ac"))
	h.draw_texture_rect(LIGHT,at,false)
	var col=Color("ffc9b1") if life else Color("bcefff")
	h.text(p.x+1,p.y-22,str(ceili(value)),29,h.ink,h.serif,true,92)
	h.text(p.x,p.y-24,str(ceili(value)),29,h.white,h.serif,true,92)
	h.text(p.x+1,p.y+12,"von "+str(cap),14,h.ink,h.bold,true,83)
	h.text(p.x,p.y+11,"von "+str(cap),14,col,h.bold,true,83)
	if h.keyrect(p.x-55,p.y-55,110,110,"card" if life else "skills"):
		tip="Leben   ·   Gildenkarte" if life else "Mana   ·   Künste kombinieren"
	for i in [-1,1]:
		h.draw_texture_rect(BRIAR,Rect2(p.x+(29 if i>0 else -74),p.y+27,i*45,34),false)

func ribbon(s):
	var x=h.cx-326
	var nav=[["Gepäck",37,"pack",97],["Leben",39,"lives",83] if s.theo_found else ["Spur",38,"trail",83],["Gilde",48,"card",82],["Aufträge",47,"jobs",106],["Baum",-1,"tree88",98],["Karte",35,"map",88],["Reich",41,"company",83],["II",-2,"pause",64]]
	h.box(x-7,14,715,41,VEIL,BRASS,4)
	h.line(x+6,16,687,Color("efd19849"))
	for a in nav:
		var hover=h.keyrect(x,15,a[3],39,a[2])
		if hover:h.box(x,17,a[3],35,h.tint,h.edge,3)
		var label="Tab" if a[1]==-1 else ("Esc" if a[1]==-2 else g.codex.key_name(a[1]))
		h.text(x+8,25,a[0],15,PALE if hover else h.white,h.bold,false,a[3]-38)
		h.text(x+a[3]-18,27,label,13,h.gold,h.bold,true,30)
		if a[2]!="pause":h.draw_line(Vector2(x+a[3],26),Vector2(x+a[3],44),BRASS)
		x+=a[3]
	var px=22
	h.box(px,14,275,78,VEIL,BRASS,4)
	h.keyrect(px,14,275,45,"card")
	h.keyrect(px,59,275,33,"time")
	h.draw_texture_rect(CROWN,Rect2(px+6,20,65,65),false)
	h.text(px+38,34,g.RANKS[s.rank],26,PALE,h.serif,true)
	h.text(px+77,23,s.name,19,h.white,h.serif,false,116,true)
	h.text(px+226,29,"Stufe "+str(s.lv),14,PALE,h.bold,true,74)
	h.line(px+77,53,184)
	h.text(px+76,61,g.clockwork.time_label(),14,h.sub,h.bold,false,187)
	h.btn(144,99,153,36,"Wegweiser","guide:0",3,15)
	var mp=Vector2(h.W-99,96)
	h.minimap(mp)
	var place=g.track
	var dist=roundi(g.a.distance_to(g.target(place))) if place!="" else 0
	if dist>3:
		var dp=mp+g.a.direction_to(g.target(place)).rotated(g.yaw)*58
		if dp.distance_to(mp+Vector2.UP.rotated(g.yaw)*64)<24.:dp=mp+(dp-mp)*.66
		g.signs.put(h,g.signs.kind(place),dp,29)
	var gx=h.W-263
	var hi=h.keyrect(gx,188,242,73,"follow")
	h.box(gx,188,242,73,h.tint if hi else VEIL,BRASS,4)
	g.signs.put(h,g.signs.kind(place) if place!="" else g.signs.NAV,Vector2(gx+17,204),22)
	h.text(gx+30,197,g.atlas.title(),14,PALE,h.bold,false,195)
	h.line(gx+14,220,213)
	h.text(gx+14,228,"Ziel wählen" if place=="" else ("Stopp   ·   " if not g.route.is_empty() else "")+g.title_for(place),17,h.white,h.serif,false,155)
	if place!="":h.text(gx+201,231,str(dist)+" m",14,PALE,h.bold,true,64)
	if hi:tip="Weg beenden" if not g.route.is_empty() else ("Auf der Karte wählen" if place=="" else "Zum Ziel laufen")
	var qy=268
	if not g.moped.riding():
		var quest=""
		var picked_job=-1
		if place=="mira" and not s.talked:
			quest="Bei der Gilde melden"
		elif place!="":
			for j in g.story.JOBS.size():
				if j in s.done or g.story.goal(j)!=place:continue
				quest=g.story.JOBS[j][0]+"   ·   "+("Abgeben" if g.story.ready(j) else g.story.progress(j))
				picked_job=j
				break
		if quest!="":
			h.btn(gx,qy,242,35,quest,"trackjob:"+str(picked_job),3,14)
			qy+=42
		var letters=g.realms.d.get("unread",0)
		if letters>0:
			h.btn(gx,qy,242,35,"Post bei Mira   ·   %d"%letters,"realms:news",3,14)
	if g.near!="" and g.near in g.npcs:h.btn(h.cx-169,h.H-174,338,45,g.codex.key_name(18)+"    ·    "+g.npcs[g.near].title,"interact",1,19)
	if g.playtime<28 and g.room=="" and s.done.is_empty() and g.near=="" and g.msgtime<=0:
		h.box(h.cx-183,h.H-167,366,33,VEIL,BRASS,3)
		h.text(h.cx,h.H-159,"WASD laufen   ·   Rechts ziehen   ·   F3 Ansicht",14,h.white,h.bold,true,350)

func cell(x,y,w,action,key,name,slot,cd=0.,amount=-1):
	var hi=h.keyrect(x,y,w, w+15,action)
	var mid=x+w*.5
	var col=PALE if hi else BRASS
	h.box(x,y,w,w,Color("342434") if hi else INSET,col,3,2 if hi else 1)
	h.line(x+3,y+2,w-6,Color("f7d98670"))
	if slot==2 and g.s.worn.weapon>=g.inv.arsenal.start:
		g.inv.arsenal.draw_icon(h,g.s.worn.weapon,Vector2(mid,y+w*.5),w-4)
	elif slot>=0:
		h.draw_texture_rect(ICONS[slot],Rect2(x+3,y+3,w-6,w-6),false)
	elif slot==-1:
		h.text(mid,y+6,["I","II","III"][g.codex.slot_set.bar],21,h.gold,h.serif,true)
	elif slot<=-100:
		var id=-100-slot
		g.codex.ui.badge(Vector2(mid,y+w/2.),id,(w-5)/30.)
	elif slot in [-3,-4]:
		var c=g.classes.slot(-3-slot)
		if c>=0:g.hud.school.emblem(Vector2(mid,y+w/2.),c,.94)
		else:h.text(mid,y+7,"+",22,h.gold,h.serif,true)
	else:
		h.gem(mid,y+w*.5,5,h.edge if not hi else h.gold)
		h.gem(mid,y+w*.5,3,h.ink)
	if cd>.02:
		h.box(x+1,y+1,w-2,w-2,Color("07050cd6"),Color.TRANSPARENT,2)
		h.text(mid,y+w*.5-10,("%.1f"%cd) if cd<10 else str(ceili(cd)),15,h.white,h.bold,true,w-3)
	elif amount>=0:
		h.box(x+w-22,y+w-20,21,19,INSET,Color.TRANSPARENT,3)
		h.text(x+w-12,y+w-19,str(amount),13,h.white,h.bold,true,19)
	h.text(mid,y+w+1,key,13,PALE if hi else h.white,h.bold,true,w+2)
	if hi:tip=name+("    ·    Rechtsklick zum Belegen" if action.begins_with("cx:cast:") else "")

func belt(s,b):
	var c=g.codex
	c.ui.h=h
	h.school.setup(h)
	var mid=h.cx
	var y=h.H-95
	var start=mid-301
	var px=h.pad+60
	var width=(start-px-77)/3.
	h.box(px,y-8,h.W-2*px,85,VEIL,BRASS,4)
	h.line(px+55,y-5,h.W-2*px-110,Color("eacfa64f"))
	globe(Vector2(px,h.H-80),s.hp,g.maxhp(),true)
	globe(Vector2(h.W-px,h.H-80),s.mp,g.maxmp(),false)
	for i in 3:
		var x=start-width*(3-i)+(width-50)*.5
		cell(x,y,50,["drink","roll","hit"][i],[c.key_name(17),c.key_name(20),"Klick"][i],["Heiltrank","Ausweichrolle",g.inv.label(s.worn.weapon)][i],i,[b.pot_cd,b.dashcd,b.blade_cd][i],s.pots if i==0 else -1)
		x=mid+301+i*width+(width-50)*.5
		if i==0:
			cell(x,y,50,"cast",c.key_name(16),b.skill_name()+"   ·   Künste mit K ändern",3,b.cd)
		else:
			var cl=g.classes.slot(i-1)
			var label="Nebenklasse auswählen"
			if cl>=0:
				label=h.school.BOOK[cl][1]+"   ·   "+str(g.classes.mana(cl))+" Mana"
				if g.classes.chain_for(cl):label+="   ·   Kombo %.1f s"%b.link_time
			cell(x,y,50,"art:"+str(i-1) if cl>=0 else "classes",c.key_name(13+i),label,-2-i,b.art_cd[i-1])
	cell(start+2,y,39,"codex",c.key_name(13),"Grimoire öffnen",4)
	for j in 12:
		var id=c.slot_set.bars[c.slot_set.bar*12+j]
		var name="Platz belegen   ·   Im Grimoire eine Kunst auswählen"
		if id>=0:name=(c.evo.title(id) if c.evo.active(id)>0 else c.name_of(id))+"    ·    "+str(c.cost(id))+" Mana"
		cell(start+45+43*j,y,39,"cx:cast:%d:%d"%[id,j],c.key_name(j),name,-100-id if id>=0 else -2,c.cooldowns.get(id,0.))
	cell(start+561,y,39,"cx:next",c.key_name(12),"Zur nächsten Leiste", -1)
	h.keyrect(start,y+57,602,18,"classes")
	h.bar(start+3,y+62,596,5,float(s.xp)/g.needxp(),h.gold)
	h.box(mid-71,y+54,142,21,INSET,h.edge,5)
	h.text(mid,y+56,"%d / %d EP"%[s.xp,g.needxp()],13,PALE,h.bold,true,135)
	var info=[]
	if b.shield>0:info.append("Schutz %.0f s"%ceil(b.shield))
	if b.haste>0:info.append("Eile %.0f s"%ceil(b.haste))
	if b.hidden>0:info.append("Tarnung %.0f s"%ceil(b.hidden))
	if not g.pacts.pack.is_empty():
		var n=0
		for pet in g.pacts.pack:
			if pet.aura:n+=1
		info.append("Rufe %d/12  ·  Vertraute %d/6"%[g.pacts.pack.size()-n,n])
	if not info.is_empty():
		h.box(22,h.H-201,306,37,VEIL,BRASS,5)
		h.text(175,h.H-192,"   ·   ".join(info),15,h.green,h.bold,true,290)
	if tip!="":
		h.box(mid-248,y-45,496,36,INSET,BRASS,3)
		h.text(mid,y-37,tip,16,h.white,h.bold,true,473)

func draw(hud):
	h=hud
	g=h.g
	tip=""
	ribbon(g.s)
	belt(g.s,g.battle)

# Only active skills go in this picker. Grimoire handles passives, triggers,
# search and training. Right click leaves the camera unchanged.
var picked=-1
var page=0
var selection=[]
func quick(hud,point):
	for target in hud.hot:
		if not target[0].has_point(point) or not target[1].begins_with("cx:cast:"):continue
		h=hud
		g=h.g
		var c=g.codex
		picked=int(target[1].get_slice(":",3))+12*c.slot_set.bar
		page=0
		selection.clear()
		for value in range(c.TOTAL):
			if c.usable(value) and c.kind(value) not in [1,2]:selection.append(value)
		g.show_screen("quick811")
		return true
	return false
func change(command):
	if g.menu!="quick811":return
	var c=g.codex
	var option=int(command.get_slice(":",1))
	match command.get_slice(":",2):
		"page":page=clampi(option,0,maxi(0,(selection.size()-1)/10))
		"all":
			c.open()
			c.ui.pending=picked
			c.ui.hint="Eine Kunst für diesen Platz auswählen."
		"set":
			if option in selection and c.assign(option,"bars",picked):g.show_screen("")
		"clear":
			c.slot_set.bars[picked]=-1
			if not c.trial():g.save_game()
			g.show_screen("")

func picker():
	var x=h.cx-311
	var y=h.H-523
	var c=g.codex
	var pages=maxi(1,ceili(selection.size()/10.))
	h.box(x,y,622,396,h.dark,BRASS,8,2)
	h.text(x+22,y+17,"Künste   ·   "+["I","II","III"][picked/12]+"   /   "+c.key_name(picked%12),23,h.white,h.serif,false,291)
	h.btn(x+359,y+13,42,37,"‹","pick811:%d:page"%(page-1) if page>0 else "",3,18)
	h.text(x+443,y+22,"%d / %d"%[page+1,pages],14,PALE,h.bold,true)
	h.btn(x+487,y+13,42,37,"›","pick811:%d:page"%(page+1) if page+1<pages else "",3,18)
	h.btn(x+561,y+13,42,37,"×","back",3,24)
	h.line(x+20,y+59,582)
	for i in 10:
		var j=i+page*10
		if j>=selection.size():break
		var id=selection[j]
		var at=x+20+(i%2)*294
		var yy=y+70+int(i/2)*50
		var hover=h.keyrect(at,yy,287,45,"pick811:%d:set"%id)
		var active=c.slot_set.bars[picked]==id
		h.box(at,yy,287,45,h.tint if hover or active else h.panel,PALE if active else h.edge,4)
		c.ui.badge(Vector2(at+24,yy+22),id,1.15)
		h.text(at+49,yy+4,c.evo.title(id) if c.evo.active(id)>0 else c.name_of(id),15,h.white,h.bold,false,227)
		h.text(at+49,yy+23,c.lineage(id)+"   ·   "+str(c.cost(id))+" Mana",13,h.sub,h.body,false,224)
	h.btn(x+20,y+334,284,43,"Im Grimoire suchen","pick811:0:all",1,16)
	h.btn(x+313,y+334,288,43,"Platz leeren","pick811:0:clear",3,16)
