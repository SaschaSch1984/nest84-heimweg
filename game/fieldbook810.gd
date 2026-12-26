extends RefCounted
# Paused field journal. Keep the identity when a list changes. All commands
# revalidate distance, resource and ownership in the gameplay service.
const Traits=preload("res://wildlife810/traits.gd")
const TAB=["In der Nähe","Begleiter","Rivalen","Jagdrekorde","Legenden"]
const EMPTY=["In 32 Metern ist kein wildes Tier zu sehen. Verlasse die Stadt und halte im Freien Ausschau.","Gewinne das Vertrauen eines Tieres. In der sicheren Stadt kannst du deinen Begleiter wechseln.","Hier erscheinen Wildtiere, die dich besiegt haben.","Dein erster bestätigter Sieg über ein wildes Tier eröffnet das Jagdbuch.","Im Moment ist es still. Sieh an einem anderen Tag nach."]
var tab=0
var rows=[]
var selected=0
var note=""
var journal={}
var g

func open(h):
	g=h.g
	g.show_screen("fieldbook")
	tab=0
	selected=0
	note=""
	_reload()

func _reload():
	rows=[]
	var a=g.fauna.animals
	journal=a.journal()
	if not g.fauna.enabled:
		note="Wildnisdaten konnten nicht gelesen werden. Der ursprüngliche Stand bleibt erhalten."
		return
	match tab:
		0:rows=g.fauna.nearby()
		1:
			for item in a.companions():
				rows.append(a.field_notes(item.entity_id))
		2:rows=a.rivals()
		3:
			for key in journal.records:
				var entry=journal.records[key].duplicate()
				entry.name=Traits.label(key)
				rows.append(entry)
			rows.sort_custom(func(x,y):return x.count>y.count)
		4:rows=g.fauna.stories()
	selected=clampi(selected,0,maxi(rows.size()-1,0))
	g.hud.queue_redraw()

func act(h,id):
	if id=="fieldbook":
		open(h)
		return
	if h.g.menu!="fieldbook":return
	var cmd=id.get_slice(":",1)
	var arg=id.get_slice(":",2)
	var row=rows[selected] if selected<rows.size() else {}
	note=""
	match cmd:
		"tab":
			tab=clampi(arg.to_int(),0,TAB.size()-1)
			selected=0
		"pick":selected=arg.to_int()
		"trail":note=g.fauna.trail()
		"care":
			if row.has("entity_id"):note=g.fauna.care(row.entity_id,arg)
		"iron":
			var u=g.fauna.live.get(row.get("entity_id",""))
			note="Eine Portion Eisen verfüttert." if u!=null and g.fauna.feed_iron(u) else "Dafür brauchst du Eisen und ein geeignetes Tier in 8 m Nähe."
		"choose":
			if tab==1 and row.has("entity_id"):note=g.fauna.follow("" if row.active else row.entity_id)
		"story":
			if tab==4 and row.has("story"):note=g.fauna.story(row.story,arg)
	_reload()

func draw(h):
	var p=h.pane("Wildnis","Tag %d   ·   Dokumentierte Formen %d   ·   Besiegt %d"%[g.s.day,journal.seen.size(),journal.forms.size()])
	var x=p.x
	var y=p.y
	h.btn(x+565,y-91,219,47,"Theos Fährte","fieldbook:trail" if g.s.theo_found and not g.hound.away() else "",3,17)
	h.btn(x+795,y-91,185,47,"Bestiarium","fauna",0,17)
	for j in TAB.size():
		h.btn(x+j*214,y,203,45,TAB[j],"fieldbook:tab:"+str(j),int(j==tab),18)
	h.box(x,y+60,350,354,h.panel,h.edge,12)
	h.box(x+364,y+60,696,354,h.panel,h.edge,12)
	if rows.is_empty():
		h.text(x+175,y+156,"Noch keine Einträge",20,h.sub,h.serif,true,320)
		h.para(x+390,y+106,EMPTY[tab],622,20,h.white,32)
	else:
		var first=(selected/6)*6
		for i in range(first,mini(first+6,rows.size())):
			var r=rows[i]
			var label=r.name
			if r.has("distance"):label+="   ·   %d m"%ceili(r.distance)
			if tab==1 and r.active:label="◆  "+label
			h.btn(x+12,y+72+47*(i-first),326,41,label,"fieldbook:pick:"+str(i),int(i==selected),16)
		h.btn(x+13,y+359,57,42,"‹","fieldbook:pick:"+str(first-6) if first>0 else "",0,24)
		h.text(x+175,y+369,"%d / %d"%[selected+1,rows.size()],17,h.sub,h.bold,true)
		h.btn(x+280,y+359,57,42,"›","fieldbook:pick:"+str(first+6) if first+6<rows.size() else "",0,24)
		var xx=x+387
		var r=rows[selected]
		h.text(xx,y+77,r.name,26,h.gold,h.serif,false,642)
		if tab==4:_story(h,xx,y,r)
		elif tab==3:
			h.text(xx,y+134,"Siege   ·   %d      Besiegte Rivalen   ·   %d"%[r.count,r.rivals],20,h.white,h.bold)
			h.text(xx,y+183,"Größtes Exemplar   ·   %d %% der Normalgröße"%roundi(100.*r.scale),18,h.sub)
			var rare={"legendary":"Legendär","ancient":"Uralt","gold":"Golden","two_heads":"Zweiköpfig","albino":"Albino","dark":"Dunkel","giant":"Riese","young":"Jungtier","strong":"Kräftig","normal":"Gewöhnlich"}
			h.text(xx,y+227,"Seltenstes Merkmal   ·   "+rare.get(r.feature,r.feature),18,h.sub)
		else:_animal(h,xx,y,r)
	h.text(x+531,y+437,note if note!="" else ["Pflege bis 8 m Entfernung   ·   Eine Wache dauert sechs Spielstunden.","Ein aktives Wildtier kann dich zusätzlich zu Theo und Funkel begleiten.","Das Phönixamulett verhindert bei einer Rettung auch den Rivaleneintrag.","Die Jagdstatistik zählt nur bestätigte Siege.","Folge den Hinweisen. Für eine Geschichte wird kein Gegner erzwungen."][tab],17,h.gold if note!="" else h.sub,h.bold,true,1058)
	h.text(x+531,y+474,"F12   ·   Zurück zum Spiel",15,h.muted,h.body,true,1010)

func _story(h,x,y,r):
	h.text(x,y+120,r.title+"   ·   "+r.region,18,h.white,h.bold,false,641)
	h.para(x,y+158,r.text,640,18,h.sub,25)
	var hint="Erzählt" if r.finished else "Frühestens an Tag %d"%r.earliest_day if r.earliest_day>g.s.day else "Am richtigen Ort" if r.here else "Reise nach "+r.region
	if r.get("roaming",false):hint+="   ·   Nächste Wache bei "+r.next_region
	h.text(x,y+278,hint,17,h.cyan,h.bold,false,640)
	for j in mini(4,r.choices.size()):
		var c=r.choices[j]
		var available=r.here and g.s.day>=r.earliest_day and c.action!="defeat"
		h.btn(x+322*(j%2),y+312+(j/2)*45,312,40,c.label,"fieldbook:story:"+c.action if available else "",3,16)

func _animal(h,x,y,r):
	h.text(x,y+120,r.form+"   ·   "+r.region+("    ·    "+r.danger if r.has("danger") else ""),17,h.white,h.bold,false,636)
	h.text(x,y+156,"  ·  ".join(r.features) if not r.features.is_empty() else "Keine auffälligen Merkmale",16,h.sub,h.body,false,630)
	if tab==2:
		h.text(x,y+209,"Rivalenrang %d   ·   "%r.rival_rank+("Besiegt" if r.outcome!="" else "Noch unterwegs"),20,h.cyan,h.bold)
		return
	h.text(x,y+192,"Vertrauen   ·   %d / 100"%r.trust,17,h.cyan,h.bold)
	h.bar(x+233,y+199,404,10,r.trust*.01,h.cyan)
	if tab==1:
		h.text(x,y+242,"Folgt dir" if r.active else "Wartet in Sicherheit",18,h.white,h.bold)
		h.btn(x,y+340,313,45,"Warten lassen" if r.active else "Mitnehmen","fieldbook:choose",1,17)
		h.btn(x+324,y+340,312,45,"Jungtier aufziehen","fieldbook:care:raise",0,17)
		return
	if not r.progress.is_empty():
		h.text(x,y+228,"%s   ·   %d / %d Mahlzeiten"%[r.progress.possible,r.progress.count,r.progress.required],17,h.sub,h.body,false,634)
	var close=r.distance<=8.
	var tame=not r.offers.is_empty() and close
	var hint="Das Tier lässt sich hier nicht zähmen." if r.offers.is_empty() else "In Reichweite" if close else "Nähere dich dem Tier bis auf 8 m."
	h.text(x,y+267,hint,16,h.gold,h.body,false,641)
	var iron=g.fauna.can_feed_iron(g.fauna.live.get(r.entity_id))
	h.btn(x,y+306,312,40,"Ruhig nähern","fieldbook:care:approach" if tame else "",3,17)
	h.btn(x+325,y+306,312,40,"Füttern   ·   1 Honigbrot","fieldbook:care:offer" if tame else "",0,17)
	h.btn(x,y+354,312,40,"Versorgen   ·   1 Heiltrank","fieldbook:care:tend" if tame else "",0,17)
	h.btn(x+325,y+354,312,40,"Eisen geben   ·   1 Eisen","fieldbook:iron" if iron else "",1 if iron else 0,17)
