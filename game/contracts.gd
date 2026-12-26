extends RefCounted
const Coins=preload("res://coins810.gd")
## Gildenexpeditionen. Four ways to play a three-stop route through 12 different sites.
var g
const COUNT=5280
const TITLES=["Die verlorene Post","Wärmesteine","Das verschollene Lager","Der Weg der Lichter"]
const DESC=["Ein Bote ist vom Weg abgekommen. Nimm die Spur auf, lass Theo die Posttasche finden und bring die Briefe zur nächsten Station.","Finde die kalte Rune der Heiler. Wecke sie am zweiten Stein mit deiner Magie. Bringe sie zum Lager der Reisenden.","Eine Patrouille hat einen Hilferuf hinterlassen. Lies das Zeichen, sichere die zweite Station und überbringe die Nachricht.","Trage die Zeichen der Gilde über drei Bergrücken. Merke dir das Muster am ersten Stein. Nur die richtige Folge öffnet das Leuchtfeuer."]
const REWARDS=[65,85,110,85]
const MOTIFS=["Mond · Sonne · Stern","Stern · Mond · Sonne","Sonne · Stern · Mond"]
const LOCATIONS=[Vector2(30,126),Vector2(-122,-22),Vector2(-122,158),Vector2(16,218),Vector2(-190,66),Vector2(196,68),Vector2(162,158),Vector2(-210,-20),Vector2(50,-212),Vector2(220,-102),Vector2(-216,-116),Vector2(-198,-194)]
const LANDMARKS=["Lindenhöhe", "Brückenblick", "Schneekamm", "Südpass", "Westhain", "Morgenwiese", "Seerosenbucht", "Abendgrat", "Sternengipfel", "Ostwarte", "Eiskrone", "Fernpass"]
var beacons=[]
func decode(n):
	# A coprime stride avoids presenting nearly identical routes in sequence.
	var seed=posmod(int(n/4.)*853+55,1320)
	var pool=range(12)
	var out=[]
	for base in [12,11,10]:
		out.append(pool.pop_at(seed%base))
		seed=floori(seed/float(base))
	return out
func active():return g.s.ticket>=0
func kind():return g.s.ticket%4
func now():
	if not active():return -1
	return decode(g.s.ticket)[g.s.step]
func target():return LANDMARKS[now()]
func sentries():
	var n=0
	for u in g.units:
		if u.code.begins_with("watch.") and u.hp>0:n+=1
	return n
func setup():
	if g.room!="":return
	for p in beacons:
		if is_instance_valid(p):
			p.visible=false
			g.actor_pool.erase(p)
			p.queue_free()
	beacons.clear()
	if "expedition" in g.npcs:
		var old=g.npcs.expedition.ob
		g.actor_pool.erase(old)
		old.visible=false
		old.queue_free()
		g.npcs.erase("expedition")
	if not active():return
	var p=g.freepoint(LOCATIONS[now()])
	g.new_npc("expedition",p,"",target())
	var root=Node3D.new()
	g.world.add_child(root)
	g.actor_pool.append(root)
	beacons.append(root)
	root.position=g.v3(p)
	var mode=kind()
	var hue=[g.GOLD,g.ICE,g.RED,g.GREEN][mode]
	# A paired brass waystone and a luminous diamond.
	var base=MeshInstance3D.new()
	var pillar=CylinderMesh.new()
	pillar.top_radius=.41
	pillar.bottom_radius=.63
	pillar.height=.54
	pillar.radial_segments=7
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("656280")
	pillar.material=mat
	base.mesh=pillar
	root.add_child(base)
	base.position.y=.23
	for j in 3:
		var ring=MeshInstance3D.new()
		var tor=TorusMesh.new()
		tor.outer_radius=.56-j*.09
		tor.inner_radius=.522-j*.09
		tor.material=g.solid(hue)
		ring.mesh=tor
		root.add_child(ring)
		ring.position.y=.39+j*.15
	if mode==2 and g.s.step==1:
		for i in 3:
			var code="watch.%d.%d"%[g.s.ticket,i]
			if code not in g.s.defeated:g.battle.spawn(["goblin","skeleton","goblin"][i],g.freepoint(p+Vector2.RIGHT.rotated(TAU*i/3.)*3),code)
func book(h):
	var s=g.s
	var p=h.pane("Expeditionen der Gilde","Vier Auftragstypen, zwölf Wegmarken   /   %d von 5.280 Varianten abgeschlossen   /   Dein Rang bleibt frei."%s.journeys.size())
	var selected=s.ticket if active() else s.preview
	var mode=selected%4
	var pts=decode(selected)
	var x=p.x
	var y=p.y
	for i in 4:
		h.btn(x+i*268,y,256,51,["Spürnase","Magie","Jagd","Rätsel"][i],"contract:kind:"+str(i) if not active() else "",1 if i==mode else 0,19)
	h.text(x,y+91,TITLES[mode],29,h.gold,h.serif)
	h.text(x+478,y+98,"Nr. %04d"%(selected+1),17,h.sub,h.bold,true)
	h.para(x,y+151,(DESC[mode] if g.s.theo_found or mode!=0 else "Folge der Spur des Boten, suche die Posttasche und bringe die Briefe zur nächsten Station."),508,21,h.white,30)
	h.text(x,y+295,"%s   /   %d EP   /   1 Lernpunkt"%[Coins.full(REWARDS[mode]),REWARDS[mode]+15],19,h.green,h.bold)
	h.line(x,y+342,510)
	for i in 3:
		var yy=y+83+i*88
		var sel=active() and s.step==i
		h.box(x+558,yy,502,78,h.tint if sel else h.panel,h.gold if sel else h.edge)
		h.gem(x+588,yy+39,10,h.green if active() and s.step>i else h.gold if sel else h.muted)
		h.text(x+623,yy+11,["Aufbrechen","Aufgabe lösen","Überbringen"][i],15,h.sub,h.bold)
		h.text(x+623,yy+35,LANDMARKS[pts[i]],22,h.white,h.bold)
	if active():
		h.btn(x,y+380,238,57,"Gildenbuch","jobs",0)
		h.btn(x+251,y+380,260,57,"Aufgeben","contract:cancel",2)
		h.btn(x+558,y+380,502,57,"Zur Station laufen","contract:go",1)
	else:
		h.btn(x,y+380,104,57,"‹","contract:prev",3,24)
		h.btn(x+114,y+380,281,57,"Route wechseln","contract:next",0)
		h.btn(x+406,y+380,104,57,"›","contract:next",3,24)
		h.btn(x+558,y+380,502,57,"Bereits erledigt" if selected in s.journeys else "Auftrag annehmen","" if selected in s.journeys else "contract:start",1)
	if active() and mode==3 and s.step==1:h.text(x,y+456,"Deine Notiz   /   "+MOTIFS[selected%3],18,h.gold,h.bold)
	else:h.text(x,y+456,"Alle Expeditionen sind optional. Du kannst sie jederzeit über J wieder aufrufen.",18,h.sub)
func tell(title,line,choices=[]):
	g.story.dialog(title,line,choices,"Gilde   /   Expedition   /   "+TITLES[kind()])
func at_station():
	var s=g.s
	var mode=kind()
	if s.step==0:
		tell(target(),["Ein Riemen aus gerissenem Leder hängt am Stein. Der nächste Fetzen liegt schon ein Stück weiter.","Ein kalter Stein mit einer Vertiefung, gerade groß genug für deine Hand. Wirke am zweiten Wegstein eine Kunst mit Q.","In die Rinde hat jemand einen Pfeil geritzt. Darunter drei Kerben. Die Patrouille ist in Gefahr.","Eine Inschrift leuchtet auf. Du schreibst sie auf die Rückseite deiner Karte. Die Folge lautet „"+MOTIFS[s.ticket%3]+"“."][mode],[["Spur aufnehmen","c:next"],["Bleiben","close"]])
	elif s.step==1:
		match mode:
			0:tell(target(),("Theo wedelt ungeduldig. " if s.theo_found else "")+"Hinter der alten Steinplatte schaut ein Zipfel Leder hervor.",[["Theo suchen lassen" if s.theo_found else "Tasche bergen","c:next"],["Warten","close"]])
			1:tell(target(),"Die Vertiefung wartet auf einen Funken deiner Magie. Drücke hier am Stein Q.")
			2:
				if sentries()>0:tell(target(),"Hier ist noch jemand. Besiege %d Angreifer und komm zum Stein zurück."%sentries())
				else:tell(target(),"Zwischen den Steinen glimmt ein Feuer. Die Patrouille hat überlebt. Am nächsten Wegpunkt wartet man auf Nachricht.",[["Entwarnung geben","c:next"],["Warten","close"]])
			3:
				var acts=[]
				for i in 3:acts.append([MOTIFS[i],"c:next" if i==s.ticket%3 else "c:wrong"])
				tell(target(),"Du legst die Hand auf die eingelassenen Symbole. In welcher Reihenfolge willst du sie berühren?",acts)
	else:
		var last=["Die Briefe sind trocken. Der Gilde fehlt kein einziger.","Die Rune erwärmt die Luft. Nach und nach strecken sich die ersten Hände ans Licht.","Die Patrouille ist zurück. Nach und nach verstummen die besorgten Stimmen.","Die Signallichter flammen auf. Vom Hang gegenüber antwortet ein kleines goldgelbes Licht."][mode]
		tell(target(),last,[["Auftrag abschließen","c:end"],["Bleiben","close"]])
func use_magic():
	if g.room=="" and active() and kind()==1 and g.s.step==1 and g.a.distance_to(g.npcs.expedition.p)<6.:
		advance()
		g.toast("Der Stein ist warm. Bring ihn zur letzten Station.")
func advance():
	g.s.step+=1
	g.track="expedition"
	g.near=""
	g.show_screen("")
	g.snd("level")
	setup()
	g.save_game()
func act(id):
	var s=g.s
	match id.get_slice(":",0):
		"kind":s.preview=s.preview-s.preview%4+int(id.get_slice(":",1))
		"prev","next":
			if active():
				if g.room!="" or s.step>=2:return
				if s.theo_found and s.step==1 and kind()==0:g.snd("bark")
				advance()
				tell("Auf dem Weg","Das nächste Zeichen weist nach "+target()+".",[["Weiterlaufen","c:go"],["Später","close"]])
			else:s.preview=posmod(s.preview+(4 if id=="next" else -4),COUNT)
		"start":
			if active() or s.preview in s.journeys:return
			if g.room!="":g.leave()
			s.ticket=s.preview
			s.step=0
			setup()
			g.track="expedition"
			g.show_screen("")
			g.save_game()
			g.walk_to("expedition")
		"go":
			if active():g.walk_to("expedition")
		"wrong":tell("Noch einmal","Die Zeichen verblassen. In den Expeditionen unter J steht deine Notiz.")
		"cancel":tell("Expedition aufgeben?","Die aktuelle Route bleibt später wählbar. Du beginnst dann wieder an der ersten Station.",[["Behalten","close"],["Aufgeben","c:stop"]])
		"end","stop":
			if not active():return
			if id=="end":
				if s.step!=2:return
				var pay=REWARDS[kind()]
				s.journeys.append(s.ticket)
				g.gain(pay+15,pay,1)
				s.preview=(s.ticket+1)%COUNT
				g.toast("Expedition abgeschlossen   ·   +%s   ·   +1 Lernpunkt"%Coins.full(pay))
			for u in g.units.duplicate():
				if u.code.begins_with("watch."):
					g.units.erase(u)
					g.actor_pool.erase(u.ob)
					u.ob.visible=false
					u.ob.queue_free()
			for code in s.defeated.duplicate():
				if code.begins_with("watch."):s.defeated.erase(code)
			s.step=0
			s.ticket=-1
			setup()
			if g.outside_goal=="expedition":g.outside_goal=g.story.next_goal()
			g.track=g.story.next_goal() if g.room=="" else "leave"
			g.near=""
			g.show_screen("")
			g.save_game()

