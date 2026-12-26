extends RefCounted
## The pause menu routes to existing systems. It does not execute any recipes.
const TABS=["Unterwegs","Werkstätten","Figur & Können","Geschichten","Einstellungen","Karten & Handel"]
const LINE=Color("805e42")
const ROSE=Color("612833")
const BRASS=Color("e2be86")
var page=0
var lang_page=0

func open_languages(h):
	lang_page=maxi(0,h.g.lang814.locales().find(h.g.lang814.code))/8
	h.g.show_screen("languages")

func languages(h):
	var l=h.g.lang814
	var codes=l.locales()
	var at=h.pane("Sprache","Language   /   "+l.label())
	var x=at.x
	var y=at.y
	h.text(x,y+8,"Wähle die Sprache der Oberfläche.",23,h.white,h.serif)
	h.text(x,y+53,"Fehlende Übersetzungen erscheinen auf Deutsch.",17,h.sub)
	for i in 8:
		var j=8*lang_page+i
		if j>=codes.size():break
		var code=codes[j]
		var bx=x+(i%2)*536
		var by=y+107+(i/2)*67
		var active=code==l.code
		h.btn(bx,by,516,55,l.label(code)+"    /    "+code.to_upper(),"language:"+code,1 if active else 0,19)
	if codes.size()>8:
		h.btn(x+790,y+1,60,48,"‹","langpage:-1" if lang_page else "",3,22)
		h.text(x+908,y+12,"%d / %d"%[lang_page+1,ceili(codes.size()/8.)],17,h.gold,h.bold,true)
		h.btn(x+990,y+1,60,48,"›","langpage:1" if (lang_page+1)*8<codes.size() else "",3,22)
	h.line(x,y+392,1052)
	h.para(x,y+419,"Eigene Sprache hinzufügen? Lege eine JSON-Datei im Ordner Sprachen ab und starte das Spiel neu. Die Anleitung steht in SPRACHEN.md.",795,16,h.sub,23)
	h.btn(x+827,y+420,224,53,"Zurück","back",1,19)

func act(h,id):
	var g=h.g
	var cmd=id.get_slice(":",0)
	var value=id.get_slice(":",1)
	match cmd:
		"languages":
			if g.menu in ["title","pause"]:open_languages(h)
		"langpage":
			if g.menu=="languages":lang_page=clampi(lang_page+int(value),0,(g.lang814.locales().size()-1)/8)
		"language":
			if g.menu=="languages" and g.lang814.select(value):h.back()
		"guide":
			if g.started and g.menu in ["","pause"]:
				if g.menu=="":g.show_screen("pause")
				page=clampi(int(value),0,TABS.size()-1)
		"guidework":
			if g.menu!="pause" or not g.started or g.dungeon() or g.academy.trial():return
			var job=int(value)
			if not job in range(7):return
			if not g.inv.work.allowed(job):g.inv.work.go(job)
			elif job==6 and g.room=="pocket":g.company.open(2)
			elif job==6:g.story.talk("jorin")
			else:h.action("i:desk:"+str(job))
		"read814":
			if g.menu=="pause":g.press813.open(int(value))
	h.queue_redraw()

func rows(h):
	var g=h.g
	var d=g.s
	match page:
		5:
			var rows816=[["Kartenmappe","Blätter und Notizen","charts816:book","Strg M"],["Arvenna","Gebiete und Wege" if g.charts.world_access() else "Weltkarte bei der Gilde","arvenna816:open","Strg G"],["Erwerb","Arbeit und Verdienst","economy816:open","Strg P"],["Wohnen","Besitz und Schlüssel","p:tab:1","P"]]
			if not g.dungeon() and not g.academy.trial():
				rows816.append(["Stadthaus","Zur Tür am Markt","walkdirect:haus","›"])
				rows816.append(["Gildenhalle","Zum Kartentisch" if g.room=="gilde" else "Zu Mira","walkdirect:maptable" if g.room=="gilde" else "walkdirect:gilde","›"])
			return rows816
		1:
			var list=[]
			if g.dungeon() or g.academy.trial():
				return [["Rezepte ansehen","Material und Kosten","i:tab:4",""],["Karte","Ausgang finden","map","M"]]
			for i in [0,1,2,4,5,6]:
				var ready=g.inv.work.allowed(i)
				var label=["Schmieden","Schneidern","Goldschmieden","","Runen & Magie","Alchemie","Markt"][i]
				var where=g.inv.work.place(i) if ready else g.inv.work.way(i)+"  ·  "+g.inv.work.PLACE[i].get_slice(" · ",0)
				list.append([label,where,"guidework:"+str(i),"E" if ready else "›"])
			return list
		2:
			return [["Inventar","Ausrüstung und Taschen","pack","I"],["Skillbaum","Alle Lernwege","tree88","Tab"],["Klassen","Klassen und Unterklassen","classes","X"],["Berufe","Erfahrung im Handwerk","profession","Z"],["Grimoire","Künste und Belegung","codex",""],["Monsterkünste","Studien und aktive Paare","read814:4",""]]
		3:
			return [["Abenteuer","Längere Geschichten","saga","F9"],["Rivalen","Spuren und Kopfgelder","read814:1",""],["Abenteurer","Kurierdienste und Solenne","read814:2",""],["Wildnis","Lager und Wegzeichen","read814:3",""],["Bestiarium","Arten und Unterarten","fauna","F12"],["Lebenswege","Familien und Erinnerungen","lives","H"] if d.theo_found else ["Die Spur","Suche nach Theo","trail","N"]]
		4:
			return [["Ton","An" if g.optsound else "Aus","sound",""],["Schatten","An" if d.shadow else "Aus","shadows",""],["Außenwelt","Details" if d.outdoor_detail else "Klassisch","polish","F8"],["Bildrate",["Aus","Kompakt","Bildzeiten"][h.rose.mode],"frames","⇧ F3"],["Bild & Sicht","Grafikprofil und Kamera","worldbook:view",""],["Vollbild","Fenstermodus wechseln","screen","F11"] if not OS.has_feature("mobile") else ["Pakete","Verfügbare Erweiterungen","packs87",""]]
		_:
			return [["Auftragsbuch","Ziel und nächster Schritt","jobs","J"],["Gildenpost",g.realms.post_label(),"realms:news",""],["Karte","Wege durch Aurecanto","map","M"],["Der Bote","Nachrichten und Berichte","press813","F"],["Weltbuch","Stadt und Reisen","worldbook:home","F1"],["Weltatlas","Reiche und Karawanen","realms","⇧ F1"]]

func entry(h,row,x,y):
	var hot=h.keyrect(x,y,373,96,row[2])
	h.box(x,y,373,96,Color("3d3040") if hot else Color("211f29"),BRASS if hot else Color("604e43"),6)
	h.line(x+10,y+3,353,Color("97734455"))
	if page==1 and row[2].begins_with("guidework:"):
		h.g.signs.put(h,[3,3,3,6,6,3,4][int(row[2].get_slice(":",1))],Vector2(x+21,y+28),30)
	elif row[2]=="realms:news":h.g.signs.put(h,h.g.signs.MAIL,Vector2(x+21,y+28),30)
	elif row[2]=="trail":h.g.signs.put(h,h.g.signs.PAW,Vector2(x+21,y+28),30)
	else:h.gem(x+22,y+29,6,h.gold if hot else LINE)
	h.text(x+40,y+14,row[0],23,h.white,h.serif,false,250)
	h.text(x+40,y+54,row[1],16,h.gold if hot else h.sub,h.body,false,317)
	if row[3]!="":h.text(x+330,y+21,row[3],15,h.gold,h.bold,true,66)

func draw(h):
	var g=h.g
	var p=h.pane("Wegweiser",g.atlas.title()+"   /   "+g.clockwork.time_label()+"   /   Spiel pausiert")
	var x=p.x
	var y=p.y
	h.btn(x+305,y-96,211,46,"Stadtzeichen   ⇧ M","signs",3,16)
	h.btn(x+527,y-96,247,46,"Sprache  ·  "+g.lang814.label(),"languages",3,16)
	if not OS.has_feature("mobile"):h.btn(x+785,y-96,195,46,"3D-Auflösung   %d %%"%roundi(100.*h.rose.scales[h.rose.scale_step]),"resolution",3,16)
	for i in TABS.size():
		var b=y+1+i*54
		var active=i==page
		var over=h.keyrect(x,b,270,48,"guide:"+str(i))
		h.box(x,b,270,48,ROSE if active else h.tint if over else h.panel,h.gold if active else LINE,5)
		h.gem(x+21,b+24,7,h.gold if active else LINE)
		h.text(x+43,b+11,TABS[i],19,h.gold if active else h.white,h.bold,false,215)
	var items=rows(h)
	for i in items.size():
		var r=items[i]
		entry(h,r,x+294+(i%2)*388,y+i/2*106)
	var line=y+335
	h.line(x,line,1057,LINE)
	if page==5:
		h.text(x,line+26,"Weltkarte mit E am Gildentisch.",17,h.gold,h.body,false,304)
		if g.room=="":h.btn(x+305,line+14,351,47,"Westkai   ·   Heimkehr   Strg + H","westkai816",3,16)
		if g.room=="" and g.ost.eligible(g)=="":h.btn(x+675,line+14,380,47,"Osttor   ·   Kleehagen   Strg + K","ost816",3,16)
	elif page==4:
		h.btn(x,line+14,332,47,"Spiegel   ·   Aussehen","mirror",3,17)
		h.btn(x+348,line+14,331,47,"Pakete","packs87",3,17)
		if not g.academy.trial():h.btn(x+695,line+14,360,47,"Zurück zum Südweg","warp",3,17)
	elif page==1:
		h.text(x,line+24,"Wähle einen Ort für den Weg dorthin. Vor Ort öffnet sich die Werkbank." if not g.dungeon() and not g.academy.trial() else "Hier ist keine Werkstatt erreichbar.",16,h.sub,h.body,false,761)
		h.btn(x+780,line+14,276,47,"Rezepte ansehen","i:tab:4",3,16)
	elif page==3:
		h.text(x,line+24,"Briefe brauchen Spielzeit. Warten im Menü verkürzt die Frist nicht.",17,h.sub,h.body,false,759)
		h.btn(x+780,line+14,275,47,"Zeit einstellen   T","time",3,16)
	elif page==2:
		h.btn(x,line+14,332,47,"Meine Gildenkarte","card",3,17)
		h.btn(x+348,line+14,331,47,"Künste kombinieren","skills",3,17)
		h.btn(x+695,line+14,360,47,"Gefährten und Besitz","company",3,17)
	else:
		var tracked=g.track!=""
		h.text(x,line+24,("Ziel   ·   "+g.title_for(g.track)) if tracked else "Wähle dein nächstes Ziel auf der Karte.",18,h.gold,h.bold,false,500)
		if g.realms.d.unread and not g.dungeon() and not g.academy.trial():h.btn(x+498,line+14,277,47,g.realms.post_label(),g.realms.post_action(),1,16)
		h.btn(x+789,line+14,266,47,"Zum Ziel laufen" if tracked else "Ziel wählen","follow" if tracked else "map",3,16)
	for a in [[0,230,"Weiterspielen","close"],[241,196,"Speichern","save"],[449,164,"Steuerung","help"],[625,193,"Mitwirkende","credits"],[830,226,"Zum Titelbild","home"]]:
		h.btn(x+a[0],y+422,a[1],57,a[2],a[3],1 if a[3]=="close" else 0,17)
