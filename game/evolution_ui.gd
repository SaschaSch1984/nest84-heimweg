extends RefCounted
## Detail view in the existing skill tree. All progression is owned by the grimoire.
const STYLES=[Color("ff9766"),Color("82dcff"),Color("82e0b0"),Color("cd9bfa")]
const SYMBOLS=[2,12,7,13]

static func draw(u,x,y):
	var h=u.h
	var book=u.b
	var id=u.sid
	var e=book.evo
	var known=book.in_book(id)
	var trial=book.trial()
	var base=book.name_of(id)
	if not e.supports(id):
		h.box(x,y,931,503,u.CARD,u.BORDER,12)
		u.emblem(Vector2(x+465,y+110),id%15,u.AQUA,2.)
		h.text(x+465,y+185,base,27,u.PEARL,h.serif,true,800)
		u.mid(Vector2(x+465,y+246),"Passive Künste entwickeln sich über ihre Kunststufe.",18,u.DUST)
		u.mid(Vector2(x+465,y+280),"Wähle für eine Evolution eine aktive Kunst, eine Reaktion oder eine Fusion.",16,u.DUST)
		u.button(x+310,y+355,310,47,"Entwicklung im Grimoire","dev",1)
		u.button(x+310,y+416,310,42,"Zum Skillbaum","skill:"+str(id),3)
		return
	var options=e.options(id)
	if options.size()!=4:return
	var current=e.active(id)
	var selected=options[u.preview-1]
	var accent=STYLES[u.preview-1]
	var here=selected.active
	var usable=known and not trial
	u.label(x+2,y+2,"URSPRUNGSFORM    /    "+book.KINDS[book.kind(id)].to_upper(),u.SUN,390)
	h.text(x+2,y+24,base,25,u.PEARL,h.serif,false,366)
	u.button(x+394,y+5,200,40,"Ursprung aktiv" if current==0 else "Zur Grundform","switch:0" if usable and current!=0 else "",3,15)
	for i in 4:
		var r=options[i]
		var yy=y+67+91*i
		var col=STYLES[i]
		var on=u.preview==i+1
		var hover=h.keyrect(x,yy,594,82,"tree88:peek:"+str(i+1))
		h.box(x,yy,594,82,u.CANVAS.lerp(col,.13 if on else (.09 if hover else .035)),col if on else u.BORDER,11,2 if on else 1)
		var p=Vector2(x+47,yy+41)
		if r.active:h.draw_circle(p,32,Color(col,.12),true,-1,true)
		u.emblem(p,SYMBOLS[i],col,1.14)
		h.draw_arc(p,29,-PI*.5,PI*1.5,50,Color(col,.23),1.3,true)
		if r.count>0:h.draw_arc(p,29,-PI*.5,TAU*minf(1.,float(r.count)/r.need)-PI*.5,50,col,2.4,true)
		u.txt(x+96,yy+12,r.name,20,col if on or r.active else u.PEARL,290,true)
		u.txt(x+96,yy+43,r.requirement,15,u.DUST,290)
		var state="Aktiv" if r.active else ("Freigeschaltet" if r.ready else "%d / %d Paare"%[r.count,r.need])
		u.txt(x+410,yy+17,state,15,col if r.ready else u.DUST,152,true)
		for j in r.need:
			var width=150./r.need
			h.box(x+410+j*width,yy+50,width-5,6,col if j<r.count else Color("305066"),Color.TRANSPARENT,3)
	u.txt(x+2,y+442,"Setze zwei passende Künste innerhalb von 15 Sekunden ein.",16,u.PEARL,592,true)
	u.txt(x+2,y+470,"Beide Reihenfolgen zählen. Im Übungssaal pausiert der Fortschritt.",15,u.DUST,592)
	var a=x+609
	h.box(a,y,322,503,u.CARD,u.BORDER,12)
	u.label(a+18,y+18,"FORM   %02d    /    %s"%[u.preview,"AKTIV" if here else ("FREI" if selected.ready else "VORSCHAU")],accent)
	h.text(a+17,y+44,selected.name,25,u.PEARL,h.serif,false,289)
	h.para(a+18,y+87,selected.desc,287,16,u.PEARL,21)
	h.line(a+18,y+162,285,u.BORDER)
	u.label(a+18,y+179,"SO SCHALTEST DU SIE FREI",accent)
	var task="Kombiniere "+base+" mit einer passenden Kunst."
	if u.preview==4:task="Aktiviere "+options[0].name+" und kombiniere die Kunst mit Nekromantie."
	h.para(a+18,y+205,task,286,15,u.PEARL,19)
	var partner=selected.partner
	u.button(a+16,y+270,290,42,"Beispiel    ›    "+book.name_of(partner),"partner:"+str(partner),3,15)
	var state="Du kannst jederzeit kostenlos wechseln. Die Wahl gilt ab dem nächsten Einsatz."
	var action="Form wählen"
	var cmd="switch:"+str(u.preview)
	if trial:
		state="Verlasse den Übungssaal, um die Form zu wechseln."
		action="Im Übungssaal gesperrt"
		cmd=""
	elif not known:
		state="Lerne zuerst die Ausgangskunst. Danach zählen passende Kombinationen."
		cmd="skill:"+str(id)
		action="Zur Ausgangskunst"
	elif here:
		action="Aktiv"
		cmd=""
	elif not selected.ready:
		state="Noch %d passende Paare. Jeder Einsatz zählt für höchstens ein Paar."%(selected.need-selected.count)
		action="Zur Kunst"
		cmd="skill:"+str(id)
		if u.preview==4 and current!=1:
			state="Zuerst brauchst du die aktive Form "+options[0].name+"."
			action="Zu "+options[0].name
			cmd="peek:1"
	h.para(a+18,y+326,state,286,15,u.DUST,19)
	u.button(a+16,y+397,290,45,action,cmd,1 if usable and selected.ready and not here else 3)
	u.button(a+16,y+452,290,37,"Entwicklung im Grimoire","dev",3,14)
