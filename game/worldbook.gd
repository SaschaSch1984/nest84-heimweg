extends RefCounted
const Coins=preload("res://coins810.gd")
## Weltbuch. Only settled days use the simulation. No wall clock or network.
var g
var d={}
var tree=preload("res://orchard.gd").new()
var people=preload("res://citizens.gd").new()
var arch=preload("res://memoryroad.gd").new()
var craft=preload("res://assembly.gd").new()
const TAB=["home","folk","city","change","hound","breach","origin","guild","research","army","log","view","post","routes","atlas","laws"]
const CAP=["Stadtleben","Menschen","Bauviertel","Tiefenwandel","Theos Wege","Weltenbruch","Vorleben","Eigene Gilde","Zauberlabor","Totenwerk","Stadtchronik","Bild & Sicht","Paketdienst","Reisen","Weltatlas","Siegelrecht"]
const HUES=["f6cb82","ffb696","a7d988","91d7fb","ffc687","c1a8ff","70d9da","ff9584","bbb7fc","92d8c6","f0d7b4","9cd8f7","c7e38e","f0b879","89d7dd","d4acf7"]
const EDGE=Color("314e5b")
const BASE=Color("0d202f")
var page="home"
var note=""
var column=0
var ask=0
var typing=""
var input=""
var selected=0
var last_weather=-1
var immediate=false
func init_save():
	g.s.merge({"worldbook":{}})
	d=g.s.worldbook
	d.merge({"seed":posmod(hash(g.s.name),21413),"people":[],"bread":21,"workers":11,"supply":5,"projects":0,"log":[],"journal":[],"settled":g.s.day,"origin":g.former_life,"group":{},"break":{},"view":2 if g.s.outdoor_detail else 1,"eye":false,"weather":-1,"winter":-1,"esteem":0,"fest":0})
	if d.log.is_empty():record("Ankunft am Südweg","Die Menschen nehmen dich in ihren Alltag auf. Karl hat am Markt einen roten Zweitakter entdeckt.")
	page="home"
	note=""
	ask=0
	selected=0
	column=0
	typing=""
	people.w=self
	people.init()
	for sys in [craft,arch,tree]:
		sys.w=self
		sys.init()
func record(heading,detail):
	if not d.has("log"):return
	var row=[g.s.day,str(heading),str(detail)]
	if not d.log.is_empty() and d.log[0]==row:return
	d.log.push_front(row)
	if d.log.size()>120:d.log.pop_back()
func remember(heading,detail):
	record(heading,detail)
	d.journal.push_front([g.s.day,heading,detail])
	if d.journal.size()>100:d.journal.pop_back()
func dice(salt,lim):
	return posmod(hash([d.seed,g.s.day,salt]),lim)
func guild_member(i):return i in d.group.get("roster",[])
func dawn():
	if d.is_empty() or d.settled>=g.s.day:return
	d.settled=g.s.day
	people.day()
	craft.dawn()
	arch.dawn()
	tree.dawn()
	g.city.new_day(g.s.day,clampi(d.workers,0,17),clampi(d.supply,0,12))
	if g.s.day%7==0:
		record("Wochenmarkt",str(d.workers)+" Menschen im Dienst. Im Speicher liegen "+str(d.bread)+" Rationen. Die Stadt erreicht "+str(g.city.prosperity())+" von 100 Punkten.")
	if g.s.day%365==1:
		remember("Jahreswechsel   ·   Jahr "+str(1+(g.s.day-1)/365),"Die Bewohner haben "+str(d.projects)+" Vorhaben verwirklicht. Dein Beitrag zur Stadt ist auf "+str(d.esteem)+" gestiegen.")
func clear():
	people.reset_routes()
	arch.clear()
	tree.clear()
	last_weather=-1
func spawn():
	people.spawn()
	arch.spawn()
	tree.refresh()
func interact(k):
	if k=="apfel":
		if not tree.rows[people.focus].phase:
			for j in 17:
				if tree.rows[j].phase:
					people.focus=j
					break
		tree.act("show")
		return true
	if k.begins_with("citizen"):
		people.meet(people.idx(k))
		return true
	return arch.interact(k)
func tick(dt):
	people.tick(dt)
	arch.tick(dt)
	if g.room=="" and last_weather!=g.s.day:
		last_weather=g.s.day
		tree.refresh()
func open(which="home"):
	if which=="atlas" and g.started and not g.charts.world_access():
		g.charts.browse("world")
		return
	tree.open=false
	page=which if which in TAB else "home"
	if page=="post":g.life86.person=false
	ask=0
	note=""
	typing=""
	g.show_screen("worldbook")
func back():
	if typing!="":typing=""
	elif ask!=0:ask=0
	elif tree.open:open("folk")
	elif page=="home":g.show_screen("")
	else:open()
func key(e):
	if typing=="":return false
	if e is InputEventKey and e.pressed:
		if e.keycode==KEY_ESCAPE:typing=""
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
			if input.strip_edges()!="":craft.rename(typing,input.strip_edges().left(24))
			typing=""
			g.save_game()
		elif e.keycode==KEY_BACKSPACE:input=input.left(-1)
		elif e.unicode>=32 and e.unicode<=0x24f and input.length()<24:input+=String.chr(e.unicode)
		return true
	return false
func wait(days):
	if g.dungeon() or g.room in ["karst","quell","aula","pocket"] or g.moped.riding() or g.battle._nearest(g.a,12.)!=null:
		note="Suche einen sicheren Ort und steige ab, bevor du wartest."
		return
	if days>0 and ask!=days:
		ask=days
		return
	ask=0
	if days==0:g.clockwork.advance(6.)
	else:
		for i in days:g.clockwork.advance(24.)
	g.clockwork.apply()
	if g.room=="":
		people.reset_routes()
		arch.refresh()
	note="Jetzt ist "+g.clockwork.time_label()+". Unter Stadtchronik findest du die Veränderungen."
func act(id):
	if id=="" or id in TAB:
		open(id)
		return
	var k=id.get_slice(":",0)
	var j=int(id.get_slice(":",1))
	note=""
	if k!="wait":ask=0
	if k in ["craft","name","rename","season"]:last_weather=-1
	match k:
		"wait":
			if j in [0,1,7,30,365]:wait(j)
		"tree":tree.act(id.substr(5))
		"people":people.act(id.substr(7))
		"breach":arch.act(id.substr(7))
		"craft":craft.act(id.substr(6))
		"name":
			typing=id.get_slice(":",1)
			input=""
		"rename":
			if not input.strip_edges().is_empty():craft.rename(typing,input.strip_edges().left(24))
			typing=""
		"cancel":typing=""
		"archive":
			column=j
			selected=0
		"next":selected=posmod(selected+j,maxi(1,ceili((d.log if column==0 else d.journal).size()/5.)))
		"view":set_view(j)
		"eye":
			d.eye=not d.eye
			g.update_cam(.01,true)
			g.show_screen("")
		"season":
			d.winter=j
			g.clockwork.apply()
		"weather":
			if j>=0 and j<5:g.s.weather=j
			g.s.weather_epoch=0.
			g.life86.arrive()
			g.clockwork.apply()
	g.save_game()
func set_view(j):
	d.view=clampi(j,0,3)
	g.s.outdoor_detail=d.view>1
	g.s.shadow=d.view>0
	g.polish.set_enabled(g.s.outdoor_detail)
	g.clockwork.apply()
	note="Aktiv   ·   "+["Sparsam","Mittel","Hoch","Ultra"][d.view]
func winter():
	if d.is_empty():return false
	if d.winter!=-1:return d.winter==1
	var day=(g.s.day-1)%365
	return g.s.day>=5 and (day>=330 or day<46)
func hud(h):
	var compact=g.s.compact and not h.touch
	var x=190 if compact else 209
	var y=143 if compact else 202
	if not compact:h.btn(x,y,144,37,"Welt   F1","worldbook:home",3,15)
	if not compact or g.room!="":return
	if g.track.begins_with("citizen") and g.track in g.npcs:
		var i=people.idx(g.track)
		h.text(26,186,people.title(i)+"   ·   "+people.DO[people.folk[i].plan],14,h.white,h.bold,false,270)
	if d.eye and not g.company.riding and not g.moped.riding():
		h.draw_arc(Vector2(h.cx,h.cy),3,0.,TAU,20,Color(1,1,1,.65),1.)
func title(h,x,y,label,sub):
	h.text(x,y+3,label,29,h.white,h.serif,false,936)
	h.text(x+1,y+46,sub,16,h.sub,h.body,false,951)
func draw(h):
	var x=h.cx-618.
	var y=h.cy-332.
	var col=Color(HUES[TAB.find(page)])
	h.box(x,y,1236,664,Color("091825fa"),h.edge,18,2)
	h.text(x+27,y+17,"Weltbuch",30,h.white,h.serif)
	h.text(x+250,y+26,"AURECANTO    /    "+g.clockwork.date_label()+"    /    "+g.clockwork.time_label(),16,col,h.bold,false,684)
	h.text(x+1049,y+26,Coins.short(g.s.coins),16,h.gold,h.bold,true,219)
	h.btn(x+1170,y+12,49,44,"×","close",3,26)
	h.line(x+22,y+67,1190,EDGE)
	var left=x+19
	for i in TAB.size():
		var a=y+79+i*33.5
		var sel=page==TAB[i]
		var hover=h.keyrect(left,a,202,32,"worldbook:"+TAB[i])
		if sel or hover:h.box(left,a,202,32,h.tint if sel else h.panel,Color(HUES[i]) if sel else EDGE,8)
		var center=Vector2(left+22,a+16)
		var hue=Color(HUES[i])
		h.draw_arc(center,10,0.,TAU,24,Color(hue,.56),1.,true)
		if i<9:g.saga.emblem(h,center,i,6.)
		else:
			h.gem(center.x,center.y,6.,hue)
			h.draw_line(center-Vector2(7,0),center+Vector2(7,0),hue)
		h.text(left+43,a+6,CAP[i],16,h.gold if sel else h.white,h.bold,false,150)
	h.draw_line(Vector2(x+232,y+83),Vector2(x+232,y+610),EDGE)
	var ox=x+248
	var oy=y+82
	match page:
		"home":home(h,ox,oy)
		"folk":
			if tree.open:tree.draw(h,ox,oy)
			else:people.draw(h,ox,oy)
		"city":g.city.draw(h,ox,oy)
		"change":g.change.draw(h,ox,oy)
		"hound":g.hound.draw(h,ox,oy)
		"breach":arch.draw(h,ox,oy)
		"log":archive(h,ox,oy)
		"view":view(h,ox,oy)
		"post":g.life86.draw(h,ox,oy)
		"routes","atlas","laws":g.routes86.draw(h,ox,oy,page)
		_:craft.draw(h,ox,oy,page)
	h.line(x+23,y+618,1189,EDGE)
	h.text(x+28,y+631,"F1   ·   Weltbuch         Esc   ·   Zurück",14,h.muted,h.bold)
	h.text(x+303,y+630,note if note!="" else "Stadtzeit läuft beim Spielen und beim Rasten. Geöffnete Menüs halten sie an.",15,h.green if note!="" else h.sub,h.body,false,890)
	if typing!="":
		h.draw_rect(Rect2(x,y,1236,664),Color(.01,.05,.09,.91))
		h.box(h.cx-310,h.cy-123,620,246,h.dark,h.edge,16)
		h.text(h.cx-277,h.cy-100,"Ein Name für die Chronik",25,h.white,h.serif)
		h.text(h.cx-277,h.cy-48,input+"│",25,h.gold,h.bold,false,560)
		h.text(h.cx-277,h.cy+3,"Bis zu 24 Zeichen    /    Eingabe bestätigt",15,h.sub)
		h.btn(h.cx-277,h.cy+48,258,47,"Übernehmen","worldbook:rename",1,17)
		h.btn(h.cx+12,h.cy+48,260,47,"Zurück","worldbook:cancel",0,17)
func panorama(h,x,y):
	var sky=Color("395577") if g.s.hour<6 or g.s.hour>19 else Color("477b84")
	var hill=Color("1c455a")
	var light=Color("ffd69a")
	var city=g.city.prosperity()
	h.box(x,y,967,143,sky,EDGE,13)
	var loc=Vector2(x+737,y+55)
	for i in range(5,0,-1):h.draw_circle(loc,24+i*7,Color(1,.82,.54,.044))
	h.draw_circle(loc,26,light)
	for i in 3:
		var pts=PackedVector2Array([Vector2(x+387,y+142)])
		for j in 17:
			pts.append(Vector2(x+387+j*36,y+66+sin(j*1.1+i)*12+cos(.56*j+i)*20+i*19))
		pts.append(Vector2(x+963,y+142))
		h.draw_colored_polygon(pts,hill.lerp(Color("95b9c9"),(2-i)*.21))
	for i in 24:
		var a=x+419+i*22
		var width=17+i%3*3
		var tall=54 if i in [3,11,14,19] else (17+i*13%21)
		var b=y+140-tall
		var tower=Color("102d3e") if i%2 else Color("173949")
		h.draw_rect(Rect2(a,b,width,tall),tower)
		h.draw_colored_polygon(PackedVector2Array([Vector2(a-3,b),Vector2(a+width*.5,b-14-(20 if tall>40 else 0)),Vector2(a+width+3,b)]),tower)
		if i*17%103<city:
			for j in 2:h.draw_rect(Rect2(a+5+j*7,b+5,3,7),light)
	for j in 60:
		h.draw_rect(Rect2(x+3+j*11,y+2,12,139),Color(.05,.14,.21,clampf(1.38-j*.024,0.,1.)))
	h.text(x+24,y+17,"A U R E C A N T O     /     TAG  %d"%g.s.day,15,h.gold,h.bold)
	h.text(x+22,y+45,"Was sich heute tut",32,h.white,h.serif)
	h.text(x+24,y+100,"Stadtwert %d    ·    %d im Dienst    ·    %d Rationen"%[city,d.workers,d.bread],16,h.white,h.bold)
func home(h,x,y):
	panorama(h,x,y)
	var i=people.focus
	for k in 17:
		if people.folk[k].plan==7 or people.folk[k].contract>0:
			i=k
			break
	var f=people.folk[i]
	for j in 2:
		var a=x+489*j
		h.box(a,y+159,476,155,h.panel,EDGE,11)
		var label=people.nm(i) if j==0 else d.log[0][1]
		h.text(a+17,y+173,label,21,h.white,h.serif,false,439)
		h.para(a+17,y+206,people.plan_text(i)+" "+f.reason if j==0 else d.log[0][2],438,15,h.sub,19)
		h.btn(a+16,y+265,444,36,"Lebensweg ansehen" if j==0 else "Stadtchronik lesen","worldbook:people:show:"+str(i) if j==0 else "worldbook:log",3,15)
	for j in 3:
		h.btn(x+325*j,y+330,316,52,["Stadt verändern","Zum Weltenbruch","Höhlen erkunden"][j],"worldbook:"+["city","breach","change"][j],1 if j==0 else 0,17)
	if ask==0:
		h.text(x,y+404,"Zeit verstreichen lassen",22,h.white,h.serif)
		h.text(x+302,y+411,"Die Stadt wächst weiter. Brieffristen brauchen aktive Spielzeit.",15,h.sub)
		for j in 5:
			h.btn(x+195*j,y+452,186,52,["6 Stunden","1 Tag","7 Tage","30 Tage","1 Jahr"][j],"worldbook:wait:"+str([0,1,7,30,365][j]),3,17)
	else:
		h.box(x,y+397,965,117,h.panel,h.edge,12)
		h.text(x+16,y+413,"%d Tage vergehen lassen?"%ask,20,h.gold,h.bold)
		h.para(x+16,y+450,"Vorräte können verderben, Aufträge auslaufen und Gebäude verfallen. Der Spielstand wird gespeichert.",531,15,h.sub,21)
		h.btn(x+583,y+432,172,46,"Warten","worldbook:wait:"+str(ask),1,17)
		h.btn(x+765,y+432,180,46,"Zurück","worldbook:home",3,17)
func archive(h,x,y):
	h.text(x,y+10,"Was bleibt",29,h.white,h.serif)
	for j in 2:h.btn(x+465+245*j,y+8,236,43,["Alltag","Meilensteine"][j],"worldbook:archive:"+str(j),1 if j==column else 0,16)
	var rows=d.log if column==0 else d.journal
	for i in 5:
		var k=selected*5+i
		if k>=rows.size():break
		var r=rows[k]
		var a=y+73+i*75
		h.box(x,a,962,68,h.panel,EDGE,8)
		h.text(x+15,a+22,"Tag "+str(r[0]),16,h.gold,h.bold,false,110)
		h.text(x+130,a+7,r[1],17,h.white,h.bold,false,810)
		h.text(x+130,a+36,r[2],16,h.sub,h.body,false,810)
	if rows.is_empty():h.para(x+4,y+125,"Hier bleiben die großen Entscheidungen deiner Reise erhalten. Gehe der Haltestelle im Süden nach oder gründe deine eigene Gilde.",620,20,h.sub,31)
	h.btn(x,y+466,138,42,"‹","worldbook:next:-1",3)
	h.btn(x+824,y+466,138,42,"›","worldbook:next:1",3)
	h.text(x+481,y+478,"Seite %d / %d"%[selected+1,maxi(1,ceili(rows.size()/5.))],16,h.sub,h.bold,true)
func view(h,x,y):
	title(h,x,y,"Licht und Blickwinkel","Die Darstellung kannst du jederzeit ändern. Alle Profile behalten den gleichen Spielstand.")
	for j in 4:h.btn(x+j*242,y+93,232,46,["Sparsam","Mittel","Hoch","Ultra"][j],"worldbook:view:"+str(j),1 if j==d.view else 0,17)
	h.para(x,y+157,["Einfache Materialien und keine Sonnenschatten.","Klassische Landschaft mit Sonnenschatten.","Wald, Ufer, Wetterspuren, Wellen und Abendlicht.","Spiegelungen, Lichtstrahlen, feinere Konturen und weite Schatten."][d.view],950,16,h.sub,22)
	h.text(x,y+215,"Jahreszeiten",22,h.white,h.serif)
	for j in 3:h.btn(x+242*j,y+257,230,45,["Nach Kalender","Grünes Tal","Schneedecke"][j],"worldbook:season:"+str(j-1),1 if d.winter==j-1 else 0,16)
	h.text(x,y+325,"Wetter   ·   vier Spielstunden",20,h.white,h.serif)
	for j in 5:h.btn(x+192*j,y+367,184,41,"Schneefall" if j==1 and winter() else g.clockwork.WEATHER[j],"worldbook:weather:"+str(j),1 if g.s.weather==j else 0,16)
	h.btn(x,y+444,300,51,"Zur Verfolgerkamera" if d.eye else "Zur Egoperspektive","worldbook:eye",1,17)
	h.para(x+330,y+449,"Rechts ziehen und umschauen. Mit dem Mausrad wechselst du beim Zoomen zu Fuß auch die Perspektive.",600,16,h.sub,22)
