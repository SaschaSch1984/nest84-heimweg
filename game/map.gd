extends RefCounted
## The map uses metres in the same X/Z system as the movement grid.
## The relief and selected route are cached while the game is paused.
var g
var h
var sheet:=0
var page:=0
var places: Array=[]
var selected:=""
var arrival:=""
var trail:=PackedVector2Array()
var distance:=0.
var relief:Texture2D
var page_size:=10
var region:=Rect2()
var area:=Rect2()
var scale:=1.
var centre:=Vector2.ZERO
var marks:=[]
const PAGES=[
	["lina","dungeon","academy_gate","observatory","mill","tree","pier","start","karst","quell"],
	["mira","jorin","gilde","schmiede","taverne","haus","brannok","westkai","ostmarkt","nordtor","garten"],
	["brannok","ravna","rosen","wagon","dhoran","teren","asgard","yuna","liora","tavia"]]
const NAMES={"academy_gate":"Abenteurerakademie","mira":"Mira · Gilde","jorin":"Jorin · Markt","brannok":"Brannok · Südtor","start":"Südweg","boss":"Nordruine","slime":"Quellschleime","wolf":"Wölfe","lina":"Linas Spur"}
const SITES=[
	[Vector2(112,82),Vector2(0,-156),Vector2(-108,-102),Vector2(152,-118),Vector2(-110,85),Vector2(68,77),Vector2(76,157),Vector2(-30,56)],
	[Vector2(-24,-4),Vector2(4,-4),Vector2(-26,-15),Vector2(-9,-16),Vector2(-18,8),Vector2(8,7),Vector2(30,10),Vector2(-80,7),Vector2(80,7),Vector2(0,-68),Vector2(-57,52)],
	[Vector2(28,11),Vector2(21,12),Vector2(30,-14),Vector2(42,-3),Vector2(18,3),Vector2(39,5),Vector2(29,1),Vector2(34,-6),Vector2(25,-6),Vector2(34,1)]]
const ATLAS=Rect2(-1024,-1024,2048,2048)
const TABS=[4,0,1,2,5]
const LAND=Color("34574a")
const WOOD=Color("28493e")
const LAKE=Color("24607a")

func open():
	var start:=0
	if g.room=="":
		if maxf(absf(g.a.x),absf(g.a.y))>=256:start=4
		elif g.POP.grow(2.).has_point(g.a):start=2
		elif g.wild86.safe(g.a):start=1
		if g.track in g.world86.PLACES:start=1 if g.wild86.safe(g.target(g.track)) else 4
		elif g.track in g.trail.KEYS:start=0
		elif g.track.begins_with("life"):start=5
		elif g.track in g.landscape.SITES or g.track=="expedition":start=4
		elif start!=4:
			for i in 3:
				if g.track in PAGES[i]:
					start=i
					break
		_switch(start,g.track)
	else:_switch(3,g.track)

func _switch(index:int,focus:String=""):
	sheet=index
	page=0
	page_size=14 if sheet==0 else 12 if sheet in [5,1] else 10
	if sheet==3:
		places=["leave"]
		for k in g.npcs:
			if k!="leave" and g.available(k):places.append(k)
		var d:=maxf(g.bound.size.x,g.bound.size.y)*1.13
		region=Rect2(g.bound.get_center()-Vector2.ONE*d*.5,Vector2.ONE*d)
	elif sheet==4:
		region=ATLAS
		places=g.landscape.SITES.keys()+["start"]+g.world86.PLACES.keys().slice(4)
		if "expedition" in g.npcs:places.append("expedition")
	elif sheet==5:
		region=ATLAS
		places=[]
		for i in 11:
			var id:="life"+str(i)
			var job:="lifejob"+str(i)
			if id not in g.npcs:continue
			if job in g.npcs:
				if focus==id:focus=job
				id=job
			places.append(id)
		places.append("lina")
	else:
		places=PAGES[index].duplicate()
		region=[Rect2(-256,-256,512,512),Rect2(-112,-112,224,224),Rect2(10,-25,43,43)][index]
		if sheet==0 and "expedition" in g.npcs and region.has_point(g.target("expedition")):places.append("expedition")
	if sheet==0 and "emberwing" in g.npcs:places.append("emberwing")
	if sheet in [0,5] and g.trail.current()!="":places.push_front(g.trail.current())
	if sheet in [0,4,5] and relief==null:_make_relief()
	scale=458./region.size.x
	if focus in places:page=floori(places.find(focus)/float(page_size))
	_select(focus if focus in places else places[0])

func _select(k:String):
	selected=k
	arrival=k
	if sheet!=3:
		if k=="lina":arrival=g.quest.goal()
		if k in ["asgard","tavia","wagon","trailer","yuna","liora","oskar","rosen","dhoran","teren"] and (not g.gate_open or g.s.rose<0):
			arrival="ravna" if g.s.rose<0 else "brannok"
	var dest:Vector2=g.target(arrival)
	var path=g.grid.get_id_path(Vector2i(g.freepoint(g.a).round()),Vector2i(g.freepoint(dest).round()))
	distance=0.
	trail=PackedVector2Array([g.a])
	for j in range(1,path.size()):
		var pos:=Vector2(path[j])
		distance+=pos.distance_to(trail[-1])
		trail.append(pos)
	if path.size()>0:
		distance+=trail[-1].distance_to(dest)
		trail.append(dest)

func act(id):
	var op=id.get_slice(":",1)
	var arg=id.get_slice(":",2)
	match op:
		"sheet":_switch(int(arg))
		"page":
			page=int(arg)
			_select(places[page*page_size])
		"pick":_select(arg)
		"walk":g.walk_to(selected)
		"travel":
			if selected in g.s.ways:g.routes86.open(selected)
		"out":
			g.show_screen("")
			g.leave()

func _make_relief():
	var img:=Image.create(257,257,false,Image.FORMAT_RGBA8)
	for j in 257:
		for i in 257:
			var p:=Vector2(8*i-1024,8*j-1024)
			var alt:float=g.landscape.height_at(p)
			var light:float=alt-g.landscape.height_at(p-Vector2(1.7,1.3))
			var c:=WOOD.lerp(Color("567354"),.45+.23*sin(p.x*.056)+.27*cos(p.y*.061+p.x*.027))
			c=c.lerp(Color("727870"),smoothstep(8.,29.,alt))
			c=c.lerp(Color("afc4b8"),smoothstep(31.,55.,alt))
			if light>0:c=c.lightened(minf(.21,.057*light))
			else:c=c.darkened(minf(.27,-light*.077))
			var r:float=((p-g.landscape.LAKE)/g.landscape.SHORE).length()
			if p.x>265. and p.y>30.:
				for bay:Vector4 in g.landscape.BAYS:
					r=minf(r,((p-Vector2(bay.x,bay.y))/Vector2(bay.z,bay.w)).length())
			if r<1.09:c=Color("a59672")
			if r<1.:c=LAKE.lerp(Color("488697"),r*r)
			img.set_pixel(i,j,c)
	relief=ImageTexture.create_from_image(img)

func _xy(v:Vector2)->Vector2:
	return centre+(v-region.get_center())*scale

func _world():
	var crop:=Rect2(Vector2(.5,.5)+(region.position-ATLAS.position)*.125,region.size*.125)
	h.draw_texture_rect_region(relief,area,crop)
	var large:=sheet!=0
	# Clip the trails at the edge of the inner valley inset.
	for line in g.landscape.TRAILS+g.landscape.Routes.TRAILS:
		for i in range(1,line.size()):
			var a:Vector2=line[i-1]
			var b:Vector2=line[i]
			if not large:
				if not region.has_point(a) and not region.has_point(b):continue
				for axis in 2:
					for edge in [-256.,256.]:
						if (a[axis]-edge)*(b[axis]-edge)>=0.:continue
						var cross:=a.lerp(b,(edge-a[axis])/(b[axis]-a[axis]))
						if absf(a[axis])>256.:a=cross
						else:b=cross
			h.draw_line(_xy(a),_xy(b),Color("e0c290b6"),1.45 if large else 1.8,true)
	var y:=_xy(Vector2(0,22)).y
	var river:=4.3*scale
	h.draw_rect(Rect2(area.position.x,y-river,458,2*river),LAKE)
	var home:=Rect2(_xy(Vector2(-43,-26)),Vector2(88,42)*scale)
	h.draw_rect(home,Color("836649"))
	h.draw_rect(home,Color("d8b27b"),false,1.4)
	for x in [-880,-660,-365,-155,-80,0,80,155,365,660,880]:
		if not large and absi(x)>256:continue
		var here:=_xy(Vector2(x,22))
		var span:=Vector2(3.5,6)*(.74 if large else 1.)
		h.draw_rect(Rect2(here-span,span*2),Color("cfad76"))
	for x in [-34,-19,-9,4,26,38]:
		h.draw_rect(Rect2(_xy(Vector2(x,-15)),Vector2(8,9)),Color("bf684a") if x<12 else h.ink)
	var peaks:=[[-194,-114],[-203,-202],[63,-205],[208,197],[207,-37],[123,-173]]
	if large:peaks=[[-380,-188],[-127,-387],[13,-427],[295,-382],[346,-131],[-204,-121],[214,205]]
	for mark in peaks:
		var v:=_xy(Vector2(mark[0],mark[1]))
		for i in 3:
			var q:=v+Vector2(14*i-14,-7 if i==1 else 0)
			h.draw_colored_polygon(PackedVector2Array([q+Vector2(-14,9),q-Vector2(0,16),q+Vector2(14,9)]),Color("495c5b"))
			h.draw_colored_polygon(PackedVector2Array([q+Vector2(-6,-5),q-Vector2(0,16),q+Vector2(6,-5),q+Vector2(1,-8)]),Color("c4d2be"))
	var groves:=[[-173,157],[192,79],[-61,147],[-115,-42],[67,-75],[-180,66]]
	if large:groves=[[-425,221],[-207,173],[-164,370],[126,281],[289,99],[-263,-241],[198,-188]]
	for mark in groves:
		_pines(_xy(Vector2(mark[0],mark[1])))
	if not large:
		var pin:=centre-Vector2(0,39)
		h.btn(pin.x-53,pin.y-15,106,30,"Aurecanto","cart:sheet:1",3,14)

func _pines(v:Vector2):
	for i in 7:
		var a:=v+Vector2(sin(i*2.7+v.x)*18,cos(i*3.84)*16)
		for j in 2:
			var b:=a-Vector2(0,4*j)
			h.draw_colored_polygon(PackedVector2Array([b-Vector2(0,10),b+Vector2(6,5),b+Vector2(-6,5)]),Color("183e33") if j==0 else Color("59825b"))

func _city():
	if sheet==1:
		for patch in [[-147,-131,72],[-157,149,67],[113,152,59],[136,-140,59],[1,-161,59]]:
			h.draw_circle(centre+Vector2(patch[0],patch[1]),patch[2],WOOD)
		for row in [[-51,-44],[-30,-53],[-19,-35],[17,-54],[47,-32],[-50,35],[-38,53],[-14,50],[24,42],[45,48],[-49,-17],[-31,14],[9,36],[-11,36]]:
			_pines(_xy(Vector2(row[0],row[1])))
		var y:=_xy(Vector2(0,22)).y
		h.draw_rect(Rect2(area.position.x,y-17.5,458,35),Color("769981"))
		h.draw_rect(Rect2(area.position.x,y-14.5,458,29),LAKE)
		for i in 20:
			var start=Vector2(area.position.x+6+i*22,y+sin(i*4.2)*8)
			h.draw_line(start,start+Vector2(15,0),Color("528b9d"),1.7)
		for seg in [[0,60,0,-38],[-80,13,-35,13],[45,12,80,8],[0,-38,0,-83],[-80,-28,-80,41],[-80,39,-26,39],[-57,39,-57,53],[80,-28,80,41],[-32,-4,12,-4],[-22,-4,-32,-30],[0,12,45,12],[30,12,30,-12],[0,36,-25,39]]:
			var a:=_xy(Vector2(seg[0],seg[1]))
			var b:=_xy(Vector2(seg[2],seg[3]))
			h.draw_line(a,b,Color("766649"),9,true)
			h.draw_line(a,b,Color("b39969"),5,true)
		for bx in [-80,80]:
			var pos=_xy(Vector2(bx,22))
			h.box(pos.x-6,pos.y-17,12,34,Color("b7986a"),Color("e0c58f"),2,1)
			for i in 5:h.draw_line(pos+Vector2(-5,i*6-12),pos+Vector2(5,i*6-12),Color("815831"))
		for k in g.world86.DISTRICTS:
			h.draw_circle(_xy(g.world86.PLACES[k][0]),13,Color("b99d71"))
		for i in 3:
			h.draw_rect(Rect2(_xy(Vector2(-67-i*3.5,43.7)),Vector2(5,9)),Color("94b459"))
		h.draw_circle(centre-Vector2(0,7),34,Color("967c5d"))
		h.box(centre.x-13,y-19,26,38,Color("b7986a"),Color("e0c58f"),2,2)
		for j in 6:h.draw_line(Vector2(centre.x-11,y-14+j*6),Vector2(centre.x+11,y-14+j*6),Color("7a6045"),1.4)
		var ruin:=_xy(Vector2(0,-45))
		h.draw_circle(ruin,36,Color("454b56"))
		h.draw_arc(ruin,32,0,TAU,32,Color("857992"),3,true)
		for j in 12:
			var dot:=ruin+Vector2.from_angle(j*PI/6)*32
			h.draw_rect(Rect2(dot-Vector2(3,3),Vector2(6,6)),Color("c0aac4"))
	else:
		h.draw_line(_xy(Vector2(10,12)),_xy(Vector2(45,12)),Color("ae9464"),42,true)
	var manor:=_xy(Vector2(15,-22))
	h.box(manor.x,manor.y,33*scale,30*scale,Color("34463e"),Color("bbb6a4"),3,3)
	if g.gate_open:h.draw_line(_xy(Vector2(27.5,8)),_xy(Vector2(32.5,8)),Color("b39969"),5)
	if sheet==2:
		h.draw_line(_xy(Vector2(30,12)),_xy(Vector2(30,-14)),Color("a59b85"),38)
		h.draw_line(_xy(Vector2(21,-3)),_xy(Vector2(42,-3)),Color("7e827a"),24)
	var roofs=[[-22,-15,13,9],[-8,-16,7,6],[8,-16,9,7],[-16,6,9,7],[-30,7,11,7],[-44,-1,8,9],[9,4,6,6],[47,-48,8,8],[30,-15,16,10],[43,-8,7,24],[36,5,3,3]]
	if sheet==1:
		for side in [-1,1]:
			for row in [[18,-72,8,10],[14,-60,7,8],[9,-77,6,6],[92,5,8,9],[91,-7,8,11],[69,-11,8,9],[61,-16,7,7],[94,-21,5,5],[91,32,8,6]]:
				roofs.append([side*row[0],row[1],row[2],row[3]])
		roofs.append_array([[-69,57,7,10],[-46,49,7,8],[-70,32,9,6]])
	for row in roofs:
		var v:=Vector2(row[0],row[1])
		if not region.has_point(v):continue
		var m:=_xy(v)
		var sz:=Vector2(row[2],row[3])*scale
		var c:=Color("657083") if row[0]>12 and row[0]<50 else Color("ac5f43")
		h.draw_rect(Rect2(m-sz*.5-Vector2(1,1),sz+Vector2(2,2)),h.ink)
		h.draw_rect(Rect2(m-sz*.5,sz),c)
		h.draw_rect(Rect2(m-sz*.5,sz*Vector2(.44,1)),c.lightened(.23))

func _floor():
	var hall:=Rect2(_xy(g.bound.position),g.bound.size*scale)
	h.draw_rect(hall,Color("4b4254") if g.dungeon() else Color("705c4c"))
	for j in range(1,ceili(g.bound.size.x/2)):
		var p:=hall.position+Vector2(j*scale*2,0)
		h.draw_line(p,p+Vector2(0,hall.size.y),Color("1c253129"))
	for j in range(1,ceili(g.bound.size.y/2)):
		var p:=hall.position+Vector2(0,j*scale*2)
		h.draw_line(p,p+Vector2(hall.size.x,0),Color("1c253129"))
	h.draw_rect(hall,Color("d4b884"),false,4)
	for ob:Rect2 in g.indoor.obstacles:
		var r:=Rect2(_xy(ob.position),ob.size*scale).intersection(hall)
		if r.has_area():
			h.draw_rect(r,h.ink)
			h.draw_rect(r,Color("948477"),false,1.36)

func _route():
	var path:=PackedVector2Array()
	for q in trail:
		if region.has_point(q):path.append(_xy(q))
		else:
			_draw_path(path)
			path.clear()
	_draw_path(path)
	for id in g.npcs:
		if not g.available(id) or id.begins_with("find86_"):continue
		var n=g.npcs[id]
		if not region.has_point(n.p):continue
		if sheet in [0,4,5] and g.wild86.safe(n.p):continue
		var dot:=_xy(n.p)
		if n.item:
			h.gem(dot.x,dot.y,4.5,h.gold)
		else:
			h.draw_circle(dot,4.9,h.ink)
			h.draw_circle(dot,3.5,h.green)
		var go=not id in places and sheet!=3
		if go:h.keyrect(dot.x-5,dot.y-5,10,10,"cart:pick:"+id)
	marks.clear()
	for i in range(page*page_size,mini(places.size(),(page+1)*page_size)):
		var key=places[i]
		var goal:Vector2=g.target(g.quest.goal() if key=="lina" else key)
		var dot:=_xy(goal)
		var marker=dot
		if sheet<3:
			# Optional destinations can be inserted before the fixed pins.
			var idx=PAGES[sheet].find(key)
			if idx>=0 and idx<SITES[sheet].size():marker=_xy(SITES[sheet][idx])
		if sheet==0 and key=="lina":marker=dot+Vector2(31,-22)
		marker=_move_pin(marker)
		if region.has_point(goal) and dot.distance_squared_to(marker)>216.:
			h.draw_line(dot,marker,h.ink,3.7,true)
			h.draw_line(dot,marker,h.gold,1.34,true)
		marks.append(marker)
	for i in marks.size():
		var marker:Vector2=marks[i]
		var j:=page*page_size+i
		var over=h.keyrect(marker.x-15,marker.y-15,30,30,"cart:pick:"+places[j])
		var active=selected==places[j]
		h.draw_circle(marker,16 if active else 14,h.ink)
		h.draw_circle(marker,13.8 if active else 12, h.gold if active else h.tint)
		h.draw_arc(marker,14.4 if active else 12.8,0,TAU,24,h.white if over else h.gold,1.4,true)
		h.text(marker.x,marker.y-11,str(j+1),17,h.ink if active else h.white,h.bold,true)
	if region.has_point(g.a):
		var pos:=_xy(g.a)
		var dir:=Vector2.UP.rotated(-g.yaw)
		h.draw_circle(pos,9,h.ink)
		h.draw_circle(pos,6,h.cyan)
		h.draw_colored_polygon(PackedVector2Array([pos+dir*15,pos+dir*3+dir.orthogonal()*6,pos+dir*3-dir.orthogonal()*6]),h.cyan)

func _move_pin(desired:Vector2) -> Vector2:
	# Several people can share a village and several quests can share a route.
	var inner:=area.grow(-17.)
	var start:=desired.clamp(inner.position,inner.end)
	var player:=_xy(g.a)
	for ring in 6:
		for j in maxi(1,ring*8):
			var point:=start+Vector2.from_angle(j*TAU/maxi(1,ring*8))*34.*ring
			if not inner.has_point(point) or player.distance_to(point)<27.:continue
			if point.distance_to(area.position+Vector2(26,33))<37.:continue
			if sheet==0 and Rect2(centre-Vector2(67,69),Vector2(134,61)).has_point(point):continue
			var clear:=true
			for other:Vector2 in marks:
				if point.distance_to(other)<32.:
					clear=false
					break
			if clear:return point
	return start

func _draw_path(path:PackedVector2Array):
	if path.size()>1:
		h.draw_polyline(path,Color("162b2dcc"),5,true)
		h.draw_polyline(path,h.gold,2.4,true)

func _name(key):
	if sheet==3:return g.title_for(key)
	if key.begins_with("lifejob"):return "◆ "+g.title_for(key.replace("job",""))
	return NAMES.get(key,g.title_for(key))

func draw():
	var title="Karte von Aurecanto" if sheet!=3 else g.atlas.title()
	if sheet==5:title="Lebensgeschichten"
	var p:Vector2=h.pane(title,"Wähle ein Ziel auf der Karte oder in der Liste. Sobald du selbst läufst, endet die Wegführung.")
	centre=p+Vector2(238,238)
	area=Rect2(p+Vector2(9,9),Vector2(458,458))
	h.box(p.x,p.y,476,476,Color("193332"),h.edge,14,2)
	h.box(p.x+8,p.y+8,460,460,LAND if sheet!=3 else h.ink,Color("7d906e"),5,1)
	match sheet:
		0,4,5:_world()
		1,2:_city()
		3:_floor()
	var compass:=p+Vector2(35,42)
	h.draw_circle(compass,21,h.ink)
	h.draw_arc(compass,20,0,TAU,30,h.edge,1.5,true)
	h.draw_colored_polygon(PackedVector2Array([compass+Vector2(0,-16),compass+Vector2(-6,0),compass+Vector2(6,0)]),h.gold)
	h.text(compass.x,compass.y-1,"N",14,h.white,h.bold,true)
	_route()
	var x:=p.x+503
	if sheet==0 and places.size()<=8:
		h.text(x,p.y+276,"Höhe  %d m     ·     Ost  %d     ·     Süd  %d" % [roundi(g.landscape.height_at(g.a)),roundi(g.a.x),roundi(g.a.y)],18,h.muted,h.body,false,545)
	if sheet!=3:
		for i in TABS.size():
			h.btn(x+93*i,p.y,89,43,["Umland","Tal","Stadt","Rosenhof","Leben"][i],"cart:sheet:"+str(TABS[i]),1 if TABS[i]==sheet else 0,16)
		h.btn(x+465,p.y,92,43,"Atlas","realms:map",3,16)
	else:
		h.btn(x,p.y,256,43,"Zur Oberfläche" if g.dungeon() else "Nach draußen","cart:out",3,18)
	if sheet==4 and places.size()>10:
		for i in ceili(places.size()/10.):h.btn(x+205+i*42,p.y+319,38,33,str(1+i),"cart:page:"+str(i),1 if page==i else 0,15)
	elif sheet==3 and places.size()>10:
		for i in 2:h.btn(x+279+143*i,p.y,135,43,"Seite %d"%(i+1),"cart:page:"+str(i),1 if page==i else 0,18)
	for i in range(page*page_size,mini(places.size(),(page+1)*page_size)):
		var a:=x+(i%2)*284.
		var row:=37. if sheet==0 and places.size()>12 else 43. if sheet in [5,1] or places.size()>10 and sheet==0 else 52.
		var b:=p.y+56.+floori((i%page_size)/2.)*row
		var m:=b+(row-6.)*.5
		var active=places[i]==selected
		var over=h.keyrect(a,b,273,row-6.,"cart:pick:"+places[i])
		h.box(a,b,273,row-6.,h.tint if active or over else h.panel,h.gold if active else Color("334958"),9,2 if active else 1)
		h.draw_circle(Vector2(a+25,m),14,h.gold if active else h.ink)
		h.text(a+25,m-11,str(i+1),17,h.ink if active else h.gold,h.bold,true)
		h.text(a+49,m-12,_name(places[i]),18,h.white if active else h.sub,h.bold,false,216)
	for item in [[0,h.cyan,"Du"],[83,h.green,"Bewohner"],[388,h.gold,"Funde"]]:
		var pin=Vector2(x+item[0]+7,p.y+335)
		if item[0]==388:h.gem(pin.x,pin.y,6,item[1])
		else:h.draw_circle(pin,5.2,item[1])
		h.text(pin.x+14,pin.y-12,item[2],18,h.sub)
	if sheet==1:h.text(x+209,p.y+323,"Stadtfrieden",16,h.cyan,h.bold,false,160)
	h.line(x,p.y+359,557)
	var note=g.title_for(arrival)
	if arrival!=selected and selected!="lina":note="Zuerst zu "+note+" am Tor"
	if selected=="lina":note=g.quest.line()
	if not region.has_point(g.a):note+="   ·   Du bist außerhalb des Ausschnitts"
	h.text(x,p.y+371,note,20,h.white,h.bold,false,403)
	h.text(x+482,p.y+371,"ca. %d m"%roundi(distance),20,h.gold,h.bold,true,144)
	if sheet!=3 and (selected in g.landscape.SITES or selected=="start" or selected in g.world86.PLACES):
		h.btn(x,p.y+411,271,62,"Zum Ziel laufen","cart:walk",1,21)
		h.btn(x+283,p.y+411,274,62,"Reise planen","routes86:to:"+selected,3,21)
	else:h.btn(x,p.y+411,557,62,"Zum Ziel laufen","cart:walk",1,22)
