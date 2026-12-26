extends RefCounted
## N leads to the current step. Asgard's separate s.dog encounter never
## changes s.theo_found. Old saves retain their companion and residence.
var g
const NAME="Zweimal kurz pfeifen"
const SPOTS=[Vector2(12,30),Vector2(28,49),Vector2(46,57)]
const KEYS=["pawprint","threadbare","lostfriend"]
const LABEL=["Pfoten im Sand","Roter Faden","Rascheln im Gras"]
const REPORT=[
	"Am Südufer sind kleine Pfotenabdrücke im Sand. Mira hat sie nach dem letzten Regen gesehen. An der Brücke beginnt die Spur.",
	"Die Abdrücke führen nach Südosten. Ein roter Faden hängt zwischen den Halmen. Geh mit E der Spur nach.",
	"Von der Wiese kommt ein leises Schnauben. Du kennst das Geräusch von früher, kurz bevor sich jemand auf deinen Schoß geschlichen hat."
]
func current():
	if g.s.theo_found or g.s.done.is_empty():return ""
	return KEYS[g.s.paw_step]
func hint():
	var s=g.s
	if s.theo_found:
		if g.hound.away():
			g.worldbook.open("hound")
			return
		var words="Ein kurzer Pfiff, dann ein zweiter." if s.paw_way==1 else "Deine Hand wartet dicht über dem Boden."
		if s.paw_way<0:words="Du streckst die Hand aus."
		g.story.dialog("Theo",words+" Theo stubst deine Hand mit der kalten Nase an. Du hast einen treuen Begleiter fürs Leben. Theos Bellen steht unter K als Auslöser bereit.",[["Streicheln","trail:pet"],["Streifzüge","worldbook:hound"],["Lebenswege","lives"],["Weiter","close"]],"Begleiter   /   Unsterblich")
	elif s.done.is_empty():
		var target="walk:mira" if not s.talked else "jobs"
		g.story.dialog("Eine fremde Stadt","Mira von der Gilde sieht jeden Tag die Reisenden am Südtor. Vielleicht hat sie etwas von deinem kleinen Freund gehört. Erledige einen beliebigen Gildenauftrag und hol bei ihr deinen Lohn ab.",[["Zu Mira" if not s.talked else "Auftragsbuch",target],["Später","close"]],"Prolog   /   Allein in Aurecanto")
	else:
		g.story.dialog(NAME,REPORT[s.paw_step],[["Zur Spur laufen","walk:"+current()],["Später","close"]],"Suche   /   %d von 3"%(s.paw_step+1))
func spawn():
	var key=current()
	if key=="" or g.room!="":return
	var n=g.s.paw_step
	var spot=g.freepoint(SPOTS[n])
	g.new_npc(key,spot,"theo" if n==2 else "",LABEL[n])
	if n==2:return
	if n==0:
		g.npcs[key].prints=paws(spot,spot.direction_to(SPOTS[n+1]),Color("ffcf68"))
		return
	# Small, fixed paw prints under the floating quest marker.
	var marks=Node3D.new()
	g.world.add_child(marks)
	g.actor_pool.append(marks)
	g.npcs[key].prints=marks
	if n==1:
		# Piece of a scarf, frayed edge and three slightly uneven stitches.
		for j in 17:
			var patch=BoxMesh.new()
			var ix=j-6
			patch.size=Vector3(.073,.022,.42+.024*sin(j*3.1)) if j<13 else Vector3(.012,.012,.082)
			patch.material=g.solid(Color("b41c39").lightened(.10+.063*sin(j*.7)) if j<13 else Color("f5c070"))
			var piece=MeshInstance3D.new()
			piece.mesh=patch
			piece.rotation.y=-.43+(j*.14-2. if j>13 else 0.)
			var offset=Vector2(ix*.068,0.) if j<13 else Vector2((j-15)*.055,.052)
			if j==13:
				patch.size=Vector3(.32,.016,.018)
				patch.material=g.solid(Color("692039"))
				offset=Vector2(0.,.052)
			piece.position=g.v3(spot+offset.rotated(.43),.055+.013*cos(ix*.66) if j<13 else (.092 if j==13 else .108))
			marks.add_child(piece)
		return
func paws(spot,dir,tint):
	var marks=Node3D.new()
	g.world.add_child(marks)
	g.actor_pool.append(marks)
	var bean=SphereMesh.new()
	bean.radius=.092
	bean.height=.05
	bean.radial_segments=10
	bean.rings=4
	bean.material=g.solid(tint)
	var side=dir.orthogonal()
	for i in 6:
		var mid=spot+dir*(i*.53-1.3)+side*(.14 if i%2 else -.14)
		for j in 5:
			var pad=MeshInstance3D.new()
			pad.mesh=bean
			var pos=mid
			if j:
				pos+=dir*(.12 if j in [1,4] else .184)+side*(j-2.5)*.084
				pad.scale=Vector3(.4,.8,.4)
			pad.position=g.v3(pos,.033)
			marks.add_child(pad)
	return marks
func remove_clue():
	var id=current()
	if id not in g.npcs:return
	var n=g.npcs[id]
	for ob in [n.ob,n.get("prints")]:
		if is_instance_valid(ob):
			g.actor_pool.erase(ob)
			ob.visible=false
			ob.queue_free()
	g.npcs.erase(id)
	g.near=""
func nearby():
	var key=current()
	return key!="" and g.room=="" and key in g.npcs and g.a.distance_to(g.npcs[key].p)<3.15
func close_up():
	if g.near not in ["pawprint","threadbare"] or g.near!=current() or not nearby():return false
	var n=g.npcs[g.near]
	var focus=n.p
	var axis=Vector2(.35,.94)
	var span=1. if g.near=="pawprint" else .72
	g.hero.visible=false
	if is_instance_valid(g.company.horse):g.company.horse.visible=false
	for f in g.company.followers:f.ob.visible=false
	n.ob.visible=false
	g.cam.position=g.v3(focus+axis*1.35*span,1.74*span)
	g.cam.look_at(g.v3(focus+axis*.62*span))
	return true
func resume():
	if is_instance_valid(g.hero) and g.hero.outfit_data.get("greeting",false):
		g.inv.dress()
		g.theo.pose(.01,false,0.)
	if g.near in ["pawprint","threadbare"] and g.near in g.npcs:g.npcs[g.near].ob.visible=true
	for f in g.company.followers:f.ob.visible=true
func meet():
	if not nearby():return
	if g.company.riding:g.company.mount()
	match g.s.paw_step:
		0:g.story.dialog("Vier kleine Pfoten","Dicht am Wasser endet eine tiefe Stiefelspur. Daneben ein Dutzend winziger Abdrücke. Rechts vorn ist eine Kralle etwas länger. Ausgerechnet die, die du nie schneiden durftest.",[["Den Abdrücken folgen","trail:one"],["Hierbleiben","close"]],NAME+"   /   1 von 3")
		1:g.story.dialog("Ein Stück Heimat","Ein Stück roter Stoff hat sich im Gras verfangen. Auf der Rückseite siehst du die drei krummen Stiche, mit denen du sein Halstuch geflickt hast. Dann knackt es weiter vorn.",[["Dem Geräusch nachgehen","trail:two"],["Hierbleiben","close"]],NAME+"   /   2 von 3")
		2:g.story.dialog("Das umgeklappte Ohr","Ein Dackel hebt den Kopf. Ein Ohr steht verkehrt herum. Genau wie damals, wenn er auf dem Sofa geschlafen hat. Die Pfoten bleiben stehen. Nur die Schwanzspitze bewegt sich.",[["Zweimal kurz pfeifen","trail:whistle"],["In die Hocke gehen","trail:kneel"],["Noch warten","close"]],NAME+"   /   3 von 3")
func act(cmd):
	var s=g.s
	if cmd=="pet" and s.theo_found:
		g.saga.nose.pet()
		g.show_screen("")
		g.snd("bark")
		g.pulse(g.dog,g.GOLD,.6)
		return
	if not nearby():return
	if cmd in ["one","two"] and s.paw_step==int(cmd=="two"):
		remove_clue()
		s.paw_step+=1
		spawn()
		g.snd("loot")
		g.walk_to(current())
		g.save_game()
	elif s.paw_step==2 and cmd in ["whistle","kneel"]:
		var here=g.npcs[current()].p
		var towards=g.a.direction_to(here)
		if towards.length_squared()<.2:towards=Vector2.RIGHT
		here=g.freepoint(g.a+1.12*towards)
		remove_clue()
		s.paw_step=3
		s.paw_way=int(cmd=="whistle")
		s.theo_found=true
		g.dog=here
		g.theo.position=g.v3(here)
		var flank=Vector2(-towards.y,towards.x)
		g.theo.rotation.y=g.angle(-towards+.47*flank)
		g.face=towards
		g.hero.rotation.y=g.angle(towards+.35*flank)
		g.theo.visible=true
		g.show_screen("")
		g.snd("bark")
		g.pulse(here,g.GOLD,.95)
		g.track=g.story.next_goal()
		var lead="Den zweiten Pfiff schaffst du kaum." if s.paw_way==1 else "Noch bevor deine Hand das Gras berührt, ist er da."
		g.story.dialog("Theo!",lead+" Vier kurze Beine, ein Satz. Eine kalte Nase unter deinem Kinn. „Da bist du ja.“ Durch das Fell spürst du, wie schnell sein kleines Herz schlägt.",[["Zusammen weiter","close"],["Lina finden","chronicle"],["Lebensbuch","lives"]],"Wieder vereint   /   Theo bleibt für immer bei dir")
		var middle=g.a.lerp(here,.5)
		if g.passable(middle+4.4*flank):
			for f in g.company.followers:f.ob.visible=false
			var greeting=g.inv.config()
			greeting.greeting=true
			g.hero.outfit(greeting)
			g.hero.pose(.3,false,0.)
			g.hero.rig.trunk.rotation.x=-.50
			g.hero.rig.head.rotation.x=-.40
			g.hero.rig.rarm.rotation.x=.93
			g.hero.rig.larm.rotation.x=.68
			g.theo.rig.head.rotation.x=.51
			g.polish.actors()
			g.cam.position=g.v3(middle+4.4*flank,1.08)
			g.cam.look_at(g.v3(middle,.012))
			g.hero.visible=true
		g.save_game()

