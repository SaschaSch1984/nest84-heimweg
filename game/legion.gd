extends "res://legion_field.gd"
const Portrait=preload("res://legion_portrait.gd")
const TAB=["Gefährten","Talent & Rüstung","Wandlung","Totenheer","Befehle"]
const COLORS=[Color("b998ff"),Color("db888d"),Color("7cd8ec"),Color("face83")]
const PANEL=Color("102633")
const EDGE=Color("334f60")
const BASE=Color("0a1a25")
const FREE=[1,3,6,12]
var vp
var page=0
var here=0
var browse=0
var list=[]
var unit=0
var commander=0
var batch=1
var chosen=0
var editing=false
var input=""
var story=false
var peek=-1
func init_save():
	_load()
	unit=0
	commander=0
	page=0
	batch=1
	browse=0
	here=0
	list=[]
	story=false
	editing=false
	peek=-1
func spawn():_deploy()
func clear():
	_release()
	_drop()
func _drop():
	if is_instance_valid(vp):vp.queue_free()
	vp=null
func interact(_k):return false
func open(tab=0):
	page=tab
	notice=""
	confirm=""
	story=false
	editing=false
	browse=0
	peek=-1
	_rebuild()
	g.show_screen("legion")
	_view()
func roll_call():open(3)
func _rebuild():
	list=[]
	for id in book.list:
		var necro=id>=525 or id==-2
		if browse==1 and necro or browse==2 and not necro:continue
		list.append(id)
	if not list.is_empty() and selected not in list:selected=list.front()
	here=maxi(0,list.find(selected))/7
func _view():
	if not is_instance_valid(vp) or vp.is_queued_for_deletion():
		vp=Portrait.new()
		vp.setup(g)
	if page<3:
		vp.show_oath(self,_pet(),-1,false,peek if page==2 and not story else -1)
	elif page==3:vp.show_oath(self,null,unit,false,-1)
	else:vp.show_oath(self,null,[2,4,7,9][commander],true,-1)
func back():
	if editing:
		editing=false
		notice=""
		return
	if story:
		story=false
		peek=-1
		notice=""
		_view()
		return
	_drop()
	g.saga.open()
func _pet():return book.spirits.get(selected) if not list.is_empty() else null
func key(e):
	if editing and e is InputEventKey and e.pressed:
		if e.keycode==KEY_ESCAPE:
			editing=false
			notice=""
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
			_save_name()
		elif e.keycode==KEY_BACKSPACE:input=input.left(-1)
		elif e.unicode>=32 and e.unicode<0x250 and input.length()<20 and not e.ctrl_pressed:input+=String.chr(e.unicode)
		return true
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and page<3 and not editing:
		act("legion:page:"+str(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1))
		return true
	return false
func _save_name():
	if _pet()==null:return
	if input.strip_edges()=="":
		notice="Gib einen Namen mit bis zu 20 Zeichen ein."
		return
	_pet().name=input.strip_edges()
	editing=false
	notice="Ein neuer Name für deinen Pakt."
	g.save_game()
func _tell(r):
	if r==null:return
	var name=g.pacts._data(r.id)[0]
	if r.id<0:name=g.pacts.SPECIAL.values()[-r.id-1][0]
	notice=name+"   ·   "+g.pacts.BEHAVIOR[g.pacts._data(r.id)[2]][1]
func act(id):
	var cmd=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	var r=_pet()
	var prev=confirm
	if cmd!="chapter":confirm=""
	if cmd!="save":editing=false
	notice=""
	var view=false
	var save=false
	match cmd:
		"tab":
			page=i
			story=false
			peek=-1
			view=true
		"filter":
			browse=i
			_rebuild()
			view=true
			story=false
			peek=-1
		"page":
			if not list.is_empty():
				var step=clampi(here+i,0,(list.size()-1)/7)
				if step!=here:act("legion:pet:"+str(list[step*7]))
			return
		"pet":
			if i in list:
				selected=i
				book.focus=i
				here=list.find(i)/7
				view=true
				save=true
				story=false
				peek=-1
		"gear":
			if r==null:return
			notice=_gear(r,i)
			g.pacts.redress(r.id)
			save=true
			view=true
		"talent":
			if r==null:return
			if _level(r)<FREE[i]:
				notice="Noch nicht gelernt. Übe im Kampf bis Stufe %d."%FREE[i]
			else:
				r.choice=0 if r.choice==i+1 else i+1
				notice="Talent abgelegt." if r.choice==0 else "Aktiv   ·   "+ARTS[_skill(r,i)][0]
				save=true
		"turn":
			if is_instance_valid(vp):vp.yaw+=i*.79
			view=true
		"name":
			if r==null:return
			editing=true
			input=""
			notice="Gib bis zu 20 Zeichen ein. Enter bestätigt, Esc bricht ab."
		"save":
			if editing:_save_name()
		"food":
			if r==null:return
			notice=_food(r)
			save=true
		"talk":
			if r==null:return
			notice=_speak(r)
			save=true
		"show":_tell(r)
		"story":
			page=2
			story=not story
			peek=-1
			notice=""
			view=true
		"chapter":
			if r==null:return
			notice=_advance(r)
			save=true
		"peek":
			if r==null:return
			peek=i
			notice=EVO[i-1][3]+"   ·   "+gates(r)[i-1]
			view=true
		"evolve":
			if r==null:return
			if i<0:i=peek
			if i<0:return
			notice=_evolve(r,i)
			g.pacts.redress(r.id)
			peek=-1
			view=true
			save=true
		"unitjump":
			unit=i
			page=3
			view=true
		"officerjump":
			commander=i
			page=4
			view=true
		"unit":
			unit=i
			view=true
		"batch":batch=i
		"raise":
			notice=_raise(unit,batch)
			save=true
		"dismiss":
			if prev=="release" and book.ranks[unit]>0:
				notice=_dismiss(unit,batch)
				save=true
			else:
				confirm="release"
				notice="Wirklich %d Einheiten freilassen? Du erhältst 75 %% der Splitter zurück."%mini(batch,book.ranks[unit])
		"toggle":
			if count()==0:notice="Hebe zuerst einen Trupp aus."
			else:
				book.enabled=1-book.enabled
				_refresh=true
				save=true
				notice="Die Vorhut begleitet dich draußen, im Dungeon und in deiner Taschendimension." if book.enabled else "Deine Vorhut wartet im Lager."
		"command":
			book.order=i
			notice=TACTICS[i]
			save=true
		"officer":
			commander=i
			view=true
		"captain":
			notice=_captain(commander)
			save=true
		"orders":
			notice=_duty(commander,i)
			save=true
		"lead":
			book.head=commander
			if _on_duty(commander):_duty(commander,0)
			notice=OFFICERS[commander][0]+" führt die Vorhut an."
			_refresh=true
			save=true
		"learn":
			_drop()
			g.codex.open()
			g.codex.ui.show_skill(i)
			return
	if view:_view()
	if save:g.save_game()
func _row_btn(h,pos:Vector2,w,hh,id,on=false,tone=null):
	var hi=h.keyrect(pos.x,pos.y,w,hh,id)
	h.box(pos.x,pos.y,w,hh,h.tint.lightened(.08) if hi else h.tint if on else BASE,
		(tone if tone!=null else h.gold) if on or hi else EDGE,8)
func _portrait(h,x,y,w,hh,tone):
	var center=Vector2(x+w*.5,y+hh*.53)
	h.box(x,y,w,hh,Color("0c1e2d"),EDGE,12)
	for k in range(11,0,-1):h.draw_circle(center,hh*k*.039,Color(tone,.009*k),true,-1,true)
	h.draw_arc(center,hh*.42,0,TAU,80,Color(tone,.26),1.2,true)
	h.draw_arc(center,hh*.38,0,TAU,80,Color(tone,.18),1.,true)
	for i in 12:
		var a=Vector2.UP.rotated(TAU*i/12.)
		var p=center+a*hh*.42
		h.gem(p.x,p.y,3.8 if i%3==0 else 2.4,Color(tone,.63))
	if is_instance_valid(vp):
		h.draw_texture_rect(vp.get_texture(),Rect2(x+2,y+2,w-4,hh-4),false)
	h.btn(x+7,y+hh-43,40,36,"‹","legion:turn:-1",3,24)
	h.btn(x+w-47,y+hh-43,40,36,"›","legion:turn:1",3,24)
func draw(h):
	var x=h.cx-612
	var y=h.cy-338
	h.box(x,y,1224,676,Color("091a24fc"),h.edge,18,2)
	h.text(x+24,y+12,"Seelenbund",33,h.white,h.serif)
	h.text(x+25,y+56,"%d %s    /    %d SPLITTER"%[bonds(),"BUND" if bonds()==1 else "BÜNDE",book.souls],13,h.gold,h.bold,false,225)
	var tx=x+261
	for i in 5:
		var w=[133,153,129,130,128][i]
		h.btn(tx,y+21,w,44,TAB[i],"legion:tab:"+str(i),1 if page==i else 0,16)
		tx+=w+7
	h.btn(x+975,y+21,159,44,"Abenteuer   F9","saga",3,16)
	h.btn(x+1143,y+21,57,44,"×","close",3,25)
	h.line(x+24,y+83,1176,h.edge)
	var top=y+98
	var ix=x+24
	for pair in [[0,278],[290,339],[641,535]]:
		h.box(ix+pair[0],top,pair[1],508,PANEL,EDGE,13)
	if page<3:
		_browse(h,ix,top)
		var r=_pet()
		_sheet(h,ix+290,top,r)
		if r==null:_empty(h,ix+641,top)
		elif page==0:_bond(h,ix+641,top,r)
		elif page==1:_skills(h,ix+641,top,r)
		elif story:_chapter(h,ix+641,top,r)
		else:_evo(h,ix+641,top,r)
	elif page==3:_army(h,ix,top)
	else:_orders_ui(h,ix,top)
	h.line(x+24,y+621,1176)
	var tips=["Dein erster Ruf außerhalb der Akademie stiftet einen Bund. Ein Rudel teilt sich Namen und Erinnerung seines Anführers.",
	 "Dein Gefährte lernt durch Treffer und Siege. Ein Talent und ein Ausrüstungsstück können gleichzeitig wirken.",
	 "Wähle eine Gestalt zur Vorschau. Freigeschaltete Formen kannst du jederzeit wechseln.",
	 "Jeder Sieg bringt Splitter. Pro Trupp kämpft eine kleine Vorhut an deiner Seite, der Rest verstärkt ihre Kraft.",
	 "Generäle mit einem Auftrag sind mit ihren Truppen unterwegs. Ihre Abrechnung erfolgt bei Tageswechsel."]
	h.text(x+26,y+635,notice if notice!="" else tips[page],16,h.green if notice!="" else h.sub,h.bold,false,1150)
func _browse(h,x,y):
	h.text(x+15,y+14,"Deine Pakte",24,h.white,h.serif)
	h.text(x+238,y+20,list.size(),16,h.gold,h.bold,true)
	for j in 3:
		h.btn(x+11+87*j,y+55,81,35,["Alle","Rufe","Untote"][j],"legion:filter:"+str(j),1 if browse==j else 0,14)
	for i in 7:
		if here*7+i>=list.size():break
		var id=list[here*7+i]
		var r=book.spirits[id]
		var a=g.pacts._data(id)
		var tone=g.battle.COLORS[a[3]]
		var yy=y+100+i*50
		_row_btn(h,Vector2(x+10,yy),258,46,"legion:pet:"+str(id),id==selected,tone)
		h.gem(x+26,yy+22,6,tone)
		h.text(x+42,yy+4,r.name,15,h.white,h.bold,false,167)
		h.text(x+42,yy+23,a[0],13,h.sub,h.body,false,175)
		h.text(x+241,yy+13,_level(r),16,tone,h.bold,true)
	if list.is_empty():h.para(x+25,y+159,"Hier erscheinen deine Rufe nach der ersten Begegnung außerhalb der Akademie.",223,17,h.sub,25)
	h.btn(x+10,y+460,54,36,"‹","legion:page:-1" if here>0 else "",0,18)
	h.btn(x+214,y+460,54,36,"›","legion:page:1" if (here+1)*7<list.size() else "",0,18)
	h.text(x+139,y+469,"%d / %d"%[here+1,maxi(1,ceili(list.size()/7.))],15,h.sub,h.bold,true)
func _sheet(h,x,y,r):
	var a=g.pacts._data(r.id) if r!=null else g.pacts._data(105)
	var f=peek if page==2 and not story and peek>=0 else (r.form if r!=null else 0)
	var tone=Color(Body.AURAS[f]) if f>0 else g.battle.COLORS[a[3]]
	h.text(x+170,y+12,r.name if r!=null else "Nebelwölfe",25,h.white,h.serif,true,313)
	h.text(x+170,y+47,("Vorschau   ·   " if peek>=0 and page==2 and not story else "")+(form_name(r,f-1) if f>0 else a[0]),15,tone,h.bold,true,311)
	_portrait(h,x+14,y+78,311,243,tone)
	if r==null:
		h.text(x+170,y+349,"Noch kein Bund",21,h.gold,h.serif,true)
		h.para(x+24,y+398,"Ein Pakt beginnt, wenn du zum ersten Mal ein Wesen rufst.",294,17,h.sub,24)
		return
	for i in 3:
		var yy=y+336+i*47
		var n=[r.xp,r.trust,r.faith][i]
		h.text(x+20,yy,["Stufe %d"%_level(r),"Vertrauen","Treue"][i],15,h.white,h.bold)
		h.text(x+279,yy,"Meister" if i==0 and _level(r)==100 else ("%d / %d"%[n%10 if i==0 else n,10 if i==0 else 100]),14,h.sub,h.body,true,80)
		h.bar(x+20,yy+25,299,8,(1. if _level(r)==100 else (r.xp%10)/10.) if i==0 else n/100.,[h.gold,h.cyan,h.green][i])
	h.text(x+169,y+477,"%d %s    ·    %d %s    ·    Seit Tag %d"%[r.calls,"Ruf" if r.calls==1 else "Rufe",r.wins,"Sieg" if r.wins==1 else "Siege",r.born],14,h.sub,h.bold,true,306)
func _empty(h,x,y):
	h.text(x+22,y+21,"Eine Stimme im Nebel",27,h.white,h.serif)
	h.para(x+22,y+75,"Kommt dein erster Ruf zurück, behält das Wesen seine eigene Geschichte. Erlerne im Grimoire eine der beiden Einstiegskünste und wirke sie in der Welt.",474,18,h.sub,27)
	h.para(x+22,y+209,"Für besondere Talente und Gestalten zählen eure Erlebnisse. Ein Gefährte kann Vertrauen fassen, sprechen lernen oder sogar eine alte Erinnerung mit dir teilen.",474,17,h.white,26)
	h.btn(x+21,y+368,493,48,"Nebelwölfe im Grimoire öffnen","legion:learn:105",1,17)
	h.btn(x+21,y+427,493,48,"Knochenrotte im Grimoire öffnen","legion:learn:525",3,17)
func _bond(h,x,y,r):
	h.text(x+20,y+17,TEMPS[r.mood],26,h.white,h.serif)
	h.btn(x+301,y+13,214,36,"Kampfverhalten","legion:show",3,15)
	h.para(x+20,y+57,NATURE[r.mood],489,16,h.sub,21)
	h.line(x+20,y+107,495)
	if editing:
		h.box(x+20,y+119,314,42,BASE,h.gold,8)
		h.text(x+32,y+129,input+"▏",17,h.white,h.bold,false,287)
	else:
		h.text(x+21,y+128,"Seelenname    ·    "+r.name,17,h.white,h.bold,false,315)
	h.btn(x+341,y+119,174,42,"Übernehmen" if editing else "Umbenennen","legion:save" if editing else "legion:name",1 if editing else 0,16)
	h.btn(x+20,y+176,245,48,"Mahl teilen   ·   2 K" if r.fed!=g.s.day else "Heute schon satt","legion:food" if r.fed!=g.s.day else "",0,16)
	h.btn(x+273,y+176,242,48,("Reden" if r.word else "Zuwenden") if r.praise!=g.s.day else "Morgen wieder","legion:talk" if r.praise!=g.s.day else "",0,16)
	h.text(x+20,y+240,"Erinnerungen",21,h.gold,h.serif)
	h.text(x+365,y+246,"Letzte Einträge",14,h.sub,h.body)
	for i in mini(3,r.notes.size()):
		var yy=y+276+i*51
		h.gem(x+26,yy+10,4,h.cyan)
		h.para(x+41,yy,r.notes[i],470,15,h.white,19)
	h.btn(x+20,y+447,495,44,"Sternenlied   ·   Kapitel %d / 4"%(r.saga+1),"legion:story",3,17)
func _skills(h,x,y,r):
	h.text(x+20,y+14,"Gelerntes Talent",22,h.white,h.serif)
	h.text(x+351,y+18,"Ein Platz",14,h.sub,h.bold)
	for i in 4:
		var a=ARTS[_skill(r,i)]
		var yy=y+54+i*49
		var active=r.choice==i+1
		var known=_level(r)>=FREE[i]
		_row_btn(h,Vector2(x+16,yy),503,45,"legion:talent:"+str(i),active)
		h.text(x+28,yy+3,a[0],16,h.gold if active else h.white if known else h.muted,h.bold)
		h.text(x+461,yy+4,"Aktiv" if active else "Erlernt" if known else "Stufe %d"%FREE[i],14,h.green if known else h.sub,h.bold,true)
		h.text(x+28,yy+24,a[1],14,h.sub,h.body,false,480)
	h.text(x+20,y+258,"Paktgeschirr",22,h.white,h.serif)
	h.text(x+280,y+263,"%d Erz   ·   %s"%[g.inv.ore_total(),Coins.short(g.s.coins)],14,h.sub,h.bold,false,226)
	for i in range(1,5):
		var a=KIT[i]
		var yy=y+295+(i-1)*50
		var active=r.kit==i
		var owned=_bit(r.chest,i-1)
		_row_btn(h,Vector2(x+16,yy),503,46,"legion:gear:"+str(0 if active else i),active)
		h.text(x+28,yy+4,a[0],16,h.gold if active else h.white,h.bold)
		h.text(x+432,yy+5,"Ablegen" if active else "Anlegen" if owned else "%d Erz   ·   %s"%[a[2],Coins.short(a[3])],14,h.green if owned else h.gold,h.bold,true,148)
		h.text(x+28,yy+24,a[1],14,h.sub,h.body,false,480)
func _evo(h,x,y,r):
	h.text(x+20,y+14,"Sieben Gestalten",22,h.white,h.serif)
	h.btn(x+350,y+9,165,36,"Sternenlied","legion:story",3,15)
	var req=gates(r)
	for i in 7:
		var at=y+53+i*55
		var on=(peek==i+1 if peek!=-1 else r.form==i+1)
		var ready=evolve_ready(r,i)
		_row_btn(h,Vector2(x+16,at),503,51,"legion:peek:"+str(i+1),on)
		h.gem(x+31,at+24,6,Color(Body.AURAS[i+1]))
		h.text(x+46,at+5,form_name(r,i),16,h.gold if on else h.white,h.bold,false,199)
		h.text(x+46,at+26,EVO[i][3],14,h.sub,h.body,false,459)
		h.text(x+375,at+6,("Aktiv" if r.form==i+1 else "Verfügbar") if ready else req[i],14,h.green if ready else h.sub,h.bold,true,257)
	h.btn(x+16,y+450,191,42,"Ursprung","legion:evolve:0",3,16)
	var can=peek>0 and evolve_ready(r,peek-1)
	h.btn(x+218,y+450,301,42,"Gestalt annehmen" if can else "Bedingung offen" if peek>0 else "Gestalt auswählen","legion:evolve:-1" if can else "",1 if can else 0,16)
func _chapter(h,x,y,r):
	h.text(x+20,y+14,"Sternenlied   ·   %d / 4"%(r.saga+1),25,h.white,h.serif)
	h.btn(x+350,y+11,164,37,"Zurück","legion:story",3,15)
	h.text(x+21,y+67,SAGA[r.saga][0],20,h.gold,h.serif)
	h.para(x+21,y+107,SAGA[r.saga][1],486,17,h.white,23)
	var hint=""
	match r.saga:
		0:hint="Vertrauen %d/40    ·    Siege %d/3"%[r.trust,r.wins]
		1,2:hint="Versprechen eingelöst" if r.done else "Versprechen offen"
		3:hint="Vollendet   ·   Wähle die siebte Gestalt."
	var key="oath"+str(r.id)
	var pending=r.anniversary>0 and g.clockwork.seconds_left(key)>0
	if r.anniversary>0:hint=g.clockwork.chapter_hint(key) if pending else "Ein Brief ist eingetroffen."
	h.text(x+20,y+192,hint,15,h.green,h.bold,false,485)
	h.line(x+20,y+229,495)
	h.text(x+20,y+249,"Brief aus dem %d. Winter"%r.letter if r.letter else "Drei Winter",20,h.gold,h.serif)
	h.para(x+21,y+287,LETTERS[r.letter-1] if r.letter else "Erfülle dein Versprechen und schick einen Brief los. Spiele dann weiter. Bei deiner Rückkehr kannst du die Antwort hier lesen.",486,16,h.sub,22)
	var title="Zur Wandlung" if r.saga>=3 else "Versprechen offen"
	if r.saga<3 and _steps(r):
		title="Brief abschicken" if not r.anniversary else "Brief lesen"
	if pending:
		h.btn(x+20,y+434,495,54,"Zurück ins Tal","close",3,17)
		return
	h.btn(x+20,y+434,495,54,title,"legion:story" if r.saga>=3 else "legion:chapter" if _steps(r) else "",1 if _steps(r) or r.saga>=3 else 0,17)
func _army(h,x,y):
	h.text(x+17,y+14,"Deine Truppen",24,h.white,h.serif)
	for i in ROSTER.size():
		var a=ROSTER[i]
		var at=y+53+i*37
		var col=g.battle.COLORS[a[2]]
		_row_btn(h,Vector2(x+10,at),258,34,"legion:unit:"+str(i),unit==i,col)
		h.gem(x+25,at+17,5.5,col)
		h.text(x+40,at+7,a[0],15,h.white if _tier()>=a[4] else h.muted,h.bold,false,160)
		h.text(x+228,at+8,book.ranks[i] if _tier()>=a[4] else "St. "+str(CLIMB[a[4]]),14,h.gold if book.ranks[i] else h.sub,h.bold,true,64)
	x+=290
	var a=ROSTER[unit]
	var color=g.battle.COLORS[a[2]]
	h.text(x+169,y+13,a[0],25,h.white,h.serif,true,312)
	h.text(x+169,y+47,g.pacts.ELEMENT[a[2]]+"    ·    "+OFFICERS[a[5]][0],15,color,h.bold,true)
	_portrait(h,x+14,y+78,311,243,color)
	h.text(x+169,y+339,"%d im Heer   ·   %d Splitter je Einheit"%[book.ranks[unit],a[3]],15,h.gold,h.bold,true,309)
	h.para(x+20,y+375,a[6],300,17,h.white,23)
	h.btn(x+16,y+450,307,42,"Zum General   ·   "+OFFICERS[a[5]][0],"legion:officerjump:"+str(a[5]),3,15)
	x+=351
	var cap=capacity()
	var rank=_tier()
	var ready=_known()
	h.text(x+20,y+15,TITLES[rank],25,h.white,h.serif)
	h.text(x+402,y+22,"%d / %d"%[count(),cap],18,h.gold,h.bold,true,210)
	h.bar(x+20,y+61,495,10,float(count())/cap,Color("be98ed"))
	h.para(x+20,y+88,rank_hint(),493,16,h.sub,21)
	h.line(x+20,y+145,495)
	h.text(x+20,y+163,"Ausheben",23,h.white,h.serif)
	h.text(x+393,y+172,"%d Splitter"%book.souls,16,h.gold,h.bold,true,238)
	for i in 4:
		var n=[1,5,50,500][i]
		h.btn(x+20+i*125,y+211,119,38,"× "+str(n),"legion:batch:"+str(n),1 if n==batch else 0,17)
	var qty=mini(mini(batch,cap-count()),book.souls/a[3])
	var label="Erst Knochenrotte lernen" if not ready else "Ab Stufe %d"%CLIMB[a[4]] if rank<a[4] else "%d rufen   ·   %d Splitter"%[qty,qty*a[3]] if qty>0 else "Heer voll" if count()>=cap else "Splitter fehlen"
	h.btn(x+20,y+259,311,46,label,"legion:raise" if ready else "legion:learn:525",1,16)
	h.btn(x+339,y+259,176,46,"Bestätigen" if confirm=="release" else "Freilassen","legion:dismiss" if book.ranks[unit]>0 else "",2 if confirm=="release" else 0,16)
	h.line(x+20,y+329,495)
	h.text(x+20,y+346,"Vorhut   ·   "+COMMANDS[book.order],20,h.white,h.serif)
	h.para(x+20,y+387,"Bis zu acht Kämpfer vertreten dein Heer im Feld. Der Rest verstärkt ihre Treffer. "+("Kaserne aktiv   ·   +15 % Schaden." if _barracks() else ""),489,15,h.sub,20)
	h.btn(x+20,y+449,305,43,"Vorhut ins Lager schicken" if book.enabled else "Vorhut mitnehmen","legion:toggle",1 if not book.enabled else 3,16)
	h.btn(x+334,y+449,181,43,"Befehle","legion:tab:4",0,16)
func _orders_ui(h,x,y):
	h.text(x+16,y+14,"Generäle",24,h.white,h.serif)
	for j in 4:
		var at=y+56+j*91
		var c=OFFICERS[j]
		_row_btn(h,Vector2(x+10,at),258,84,"legion:officer:"+str(j),j==commander,COLORS[j])
		h.gem(x+29,at+21,7,COLORS[j])
		h.text(x+48,at+9,c[0],17,h.white,h.bold)
		h.text(x+193,at+12,"Stufe %d"%_exp(j) if book.captains[j] else "Ungebunden",13,h.green if book.captains[j] else h.muted,h.bold,true)
		h.text(x+24,at+38,"%d im Trupp"%_group(j),15,h.sub,h.body)
		h.text(x+24,at+59,DUTIES[book.tasks[j]] if book.captains[j] else ("Kostenlos" if c[3]==0 else "%d Splitter"%c[3]),14,COLORS[j],h.bold)
	h.text(x+139,y+435,"%d %s mit Vorhut"%[book.battles,"Sieg" if book.battles==1 else "Siege"],15,h.white,h.bold,true)
	h.text(x+139,y+467,"Einsatzbereit   ·   %d"%_total_here(),14,h.gold,h.bold,true)
	x+=290
	var i=commander
	var off=OFFICERS[i]
	var owns=book.captains[i]
	h.text(x+169,y+14,off[0],26,h.white,h.serif,true)
	h.text(x+169,y+49,off[1],15,COLORS[i],h.bold,true)
	_portrait(h,x+14,y+78,311,243,COLORS[i])
	h.text(x+169,y+336,off[2],16,h.gold,h.bold,true,310)
	for j in 3:
		var k=i*3+j
		h.text(x+21,y+365+j*21,ROSTER[k][0],14,h.sub,h.body)
		h.text(x+282,y+365+j*21,book.ranks[k],14,h.white,h.bold,true)
	var title="An die Spitze stellen" if owns else "General berufen   ·   %d Splitter"%off[3]
	if owns and book.head==i and not _on_duty(i):title="Kommandiert die Vorhut"
	if _group(i)==0:title="Einheiten anwerben"
	h.btn(x+16,y+448,307,42,title,"legion:unitjump:"+str(i*3) if _group(i)==0 else "legion:lead" if owns else "legion:captain",1 if not owns else 3,15)
	x+=351
	h.text(x+20,y+16,"Kampfbefehl",24,h.white,h.serif)
	for j in 4:
		h.btn(x+20+j*125,y+59,119,41,COMMANDS[j],"legion:command:"+str(j),1 if j==book.order else 0,15)
	h.para(x+20,y+116,TACTICS[book.order],490,16,h.sub,22)
	h.line(x+20,y+174,495)
	h.text(x+20,y+192,"Tagesauftrag   ·   "+off[0],22,h.white,h.serif)
	for j in 5:
		var xx=x+20+j%3*166
		var yy=y+240+j/3*48
		h.btn(xx,yy,160,40,DUTIES[j],"legion:orders:"+str(j) if owns else "",1 if owns and book.tasks[i]==j else 0,15)
	h.para(x+20,y+343,_orders(i) if owns else "Berufe zuerst einen General und erteile ihm einen Auftrag.",488,17,h.gold,23)
	h.line(x+20,y+396,495)
	h.text(x+20,y+411,"Letzter Tagesbericht",16,h.white,h.bold)
	h.para(x+20,y+445,book.report if book.report!="" else "Generäle mit Tagesaufträgen fehlen im Kampf, bis du sie wieder der Vorhut zuweist.",489,15,h.sub,20)
