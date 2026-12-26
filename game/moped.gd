extends RefCounted
## Moped, returning travellers and the house patrol.
const Bike=preload("res://moped_model.gd")
const LOCATION=Vector2(-13.37,-10.65)
const MOTOR=Vector2(-13.85,-8.58)
const PEOPLE={
	"karl":[Vector2(-12.29,-8.93),"smith","Karl · Zweiradwerkstatt"],
	"misao":[Vector2(7.81,-7.12),"woman","Misao · Feinmechanik"],
	"evariste":[Vector2(-22.8,1.91),"man","Évariste · Uhrmacher"]}
var g
var state={}
var vehicle
var showbike
var driving=false
var vel=0.
var last=Vector2.ZERO
var last_rotation=0.
var gearbox=0
var player
var page=0
var note=""
var inspect
var display
var bearing=1.28
var throttle=0.
var heard=false
var parked
func init_save():
	var d=g.s.get("zweirad",{})
	if not d is Dictionary:d={}
	state={"stage":0,"km":0.,"seen":[],"ride":0,"signed":false,"paid":[],"rescue":-1,"tips":0,"limit":-1,"runs":0}
	for k in state:
		if typeof(d.get(k))==typeof(state[k]):state[k]=d[k]
	state.stage=clampi(state.stage,0,6)
	state.km=maxf(state.km,0.)
	state.ride=clampi(state.ride,0,5) if state.stage==5 else 0 if state.stage<5 else 6
	state.tips=clampi(state.tips,0,3) if state.stage<=3 else 4
	g.s.zweirad=state
	for k in PEOPLE:g.Names[k]=PEOPLE[k][2]
	g.Names["rosenritt"]="Rosenstaffel"
	page=0
	bearing=1.28
	note=""
func owned():return state.get("stage",0)>=5
func riding():return driving
func speed():return maxf(2.2,vel)
func stored():return g.s.get("domain",{}).get("bike",false)
func stow(value):
	if value and driving:_off()
	if value and g.room=="pocket" and not is_instance_valid(parked):park(Vector2(27,3))
	if is_instance_valid(parked):parked.visible=value
func _node():
	var o=Bike.new()
	g.world.add_child(o)
	g.actor_pool.append(o)
	return o
func park(p):
	if not is_instance_valid(parked):
		parked=_node()
		parked.bike()
		parked.scale=Vector3.ONE*1.12
	parked.position=g.v3(p,.035)
	parked.rotation.y=1.27
	parked.visible=true
	return parked
func spawn():
	if g.room!="":return
	for k in PEOPLE:
		var row=PEOPLE[k]
		g.new_npc(k,row[0],row[1],row[2])
		if k=="misao":g.npcs[k].ob.life_style(7)
		if k=="evariste":g.npcs[k].ob.life_style(1)
	var work=_node()
	work.workshop()
	work.position=g.v3(LOCATION)
	showbike=_node()
	showbike.bike()
	showbike.scale=Vector3.ONE*1.12
	showbike.position=g.v3(MOTOR,.032)
	showbike.rotation=Vector3(0,1.776,-.117)
	showbike.visible=not owned()
	_spawn_patrol()
func silence():
	if is_instance_valid(player) and player.playing:player.stop()
func clear():
	if is_instance_valid(inspect):inspect.queue_free()
	inspect=null
	display=null
	goal_now=-1
	marker=null
	silence()
	vehicle=null
	parked=null
	showbike=null
	if is_instance_valid(player):player.queue_free()
	player=null
	driving=false
	vel=0.
	gearbox=0
	heard=false
	throttle=0.
	_clear_patrol()
func _off():
	if not driving:return
	if is_instance_valid(vehicle):vehicle.visible=false
	driving=false
	vel=0.
	gearbox=0
	g.hound.dismount()
	silence()
	if is_instance_valid(g.hero):
		g.hero.saddle(g.company.riding)
		g.hero.body.rotation=Vector3.ZERO
		g.inv.dress()
		g.hero.position=g.v3(g.a)
func handle():
	if driving:
		_off()
		g.toast("Abgestiegen   ·   "+g.codex.key_name(51)+" zum Aufsteigen")
		g.save_game()
		return
	if not owned() or stored() or g.room!="":
		open()
		note="Dein Moped steht in der Garage der Taschendimension." if stored() else ("Du brauchst draußen eine freie Straße." if owned() else "Besuche die Werkstatt zwischen Gildenhalle und Schmiede.")
		return
	if g.company.riding:g.company.mount()
	if not is_instance_valid(vehicle):
		vehicle=_node()
		vehicle.bike()
		vehicle.scale=Vector3.ONE*1.12
	vehicle.position=g.v3(g.a,.026)
	vehicle.rotation.y=g.hero.rotation.y
	vehicle.visible=true
	driving=true
	g.hound.board()
	last=g.a
	last_rotation=g.hero.rotation.y
	g.hero.saddle(true)
	vel=2.2
	_pose(0.,0.)
	g.toast("Die Rote   ·   WASD fahren   ·   "+g.codex.key_name(51)+" absteigen")
func open():
	page=0
	_preview()
	note=""
	g.show_screen("moped")
func back():g.show_screen("")
static var engine_snd
var stage_clock=0.
var marker
var goal_now=-1
const TRAIL=[Vector2(0,8),Vector2(0,29),Vector2(0,41),Vector2(0,24),Vector2(0,3),Vector2(-13.45,-6.47)]
const ROAD=["Zur Brücke","Über die Brücke","Wende am Südweg","Zurück in die Stadt","Geradeaus zum Markt","Links zur Werkstatt"]
func _sputter():
	# One pulse per crank revolution. Noise, combustion wave and chamber decay
	# come from a short seamless synthetic loop, varied by load and gearbox.
	if engine_snd!=null:return engine_snd
	var rng=RandomNumberGenerator.new()
	rng.seed=5151984
	var wav=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=24000
	var block=PackedByteArray()
	var n=24000
	block.resize(n*2)
	var amp=[]
	for j in 35:amp.append(rng.randf_range(.66,1.) if j not in [5,17,29] else .52)
	var hiss=0.
	for i in n:
		var t=float(i)/n
		var cycles=t*35.+.027*sin(TAU*4.*t)+.015*sin(TAU*7.*t)
		var u=fposmod(cycles,1.)
		hiss=lerpf(hiss,rng.randf_range(-1.,1.),.43)
		var bang=(sin(TAU*u*3.)*.8+sin(TAU*u*7.)*.2)*exp(-6.*u)
		var tail=(sin(TAU*u)+.36*sin(TAU*u*2.)+.07*sin(TAU*u*9.))*.44
		var puff=.53*hiss*exp(-7.*u)+.09*hiss
		var value=(bang+tail+puff)*amp[posmod(floori(cycles),35)]
		block.encode_s16(i*2,roundi(clampf(value,-1.,1.)*21000))
	wav.data=block
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin=0
	wav.loop_end=n
	engine_snd=wav
	return wav
func _fire(load_value,volume):
	if not g.optsound or not g.menu.is_empty():
		silence()
		return
	if not is_instance_valid(player):
		player=AudioStreamPlayer.new()
		g.world.add_child(player)
		# Sound only exists for the current exterior. Freed in clear().
		player.stream=_sputter()
	player.volume_db=volume
	player.pitch_scale=load_value
	if not player.playing:player.play()
func _pose(dt,d):
	var hero=g.hero
	if not hero.outfit_data.get("greeting",false):
		var config=g.inv.config()
		config.greeting=true
		hero.outfit(config)
	var yaw=hero.rotation.y
	var turn=angle_difference(last_rotation,yaw)
	last_rotation=yaw
	var lean=clampf(-turn*1.12,-.33,.33)*(vel/16.66)
	var ahead=Vector2.UP.rotated(-yaw)
	if is_instance_valid(vehicle.pod) and vehicle.pod.visible:
		var right=Vector2.RIGHT.rotated(-yaw)
		lean=clampf(atan2(g.height(g.a+right*1.16)-g.height(g.a),1.16)+lean*.065,-.19,.19)
	var pitch=clampf(atan2(g.height(g.a+ahead*.65)-g.height(g.a-ahead*.65),1.3),-.36,.36)
	vehicle.rotation.y=yaw
	vehicle.rotation.x=lerpf(vehicle.rotation.x,pitch,1.-exp(-dt*12.))
	vehicle.rotation.z=lerpf(vehicle.rotation.z,lean,1.-exp(-dt*6.))
	vehicle.position=g.v3(g.a,.027)
	vehicle.spin(d/1.12)
	g.hound.passenger()
	vehicle.headlight.visible=g.s.hour<6.45 or g.s.hour>18.6 or g.s.weather in [1,2,3]
	var r=hero.rig
	var scale_y=hero.body.scale.y
	hero.position=vehicle.position+vehicle.basis*Vector3(0,.957-.783*scale_y,.173)
	hero.body.position=Vector3(0,.004*sin(g.age*16.)*vel/16.6,0)
	hero.body.rotation.x=vehicle.rotation.x
	hero.body.rotation.z=vehicle.rotation.z
	r.trunk.rotation=Vector3(-.092-.058*vel/16.6,0.,0.)
	var basis=r.trunk.basis
	for i in [-1,1]:
		var suffix="r" if i==1 else "l"
		var hand=Vector3(.34*i,1.127,-.348)
		var shoulder=Vector3(.277*i,1.305,0.)
		var target=(hand-Vector3(0,.957,.173))/scale_y-shoulder+Vector3.UP*.783
		var arm=Vector3(.056*i,-.551,-.16)
		var b=Basis(Quaternion(arm.normalized(),target.normalized()))*clampf(target.length()/arm.length(),.75,1.1)
		r[suffix+"arm"].basis=basis.inverse()*b
		var thigh=Vector3(.024*i,-.354,-.045)
		var shin=Vector3(.002*i,-.335,.045)
		var upper=Basis(Quaternion(thigh.normalized(),Vector3(.132*i,-.236,-.23).normalized()))
		var calf=Basis(Quaternion(shin.normalized(),Vector3(-.032*i,-.315,.096).normalized()))
		r[suffix+"leg"].basis=upper
		r[suffix+"shin"].basis=upper.inverse()*calf
		r[suffix+"foot"].basis=calf.inverse()*Basis(Vector3.UP,-.096*i)
	if r.has("cape"):
		r.cape.rotation=Vector3(-.395-vel*.023+.025*sin(g.age*4.),0.,0.)
		r.cape.scale.y=.74
func _wheel_tick(dt):
	if g.company.riding or stored():
		_off()
		return
	var moved=last.distance_to(g.a)
	if moved>2.1:moved=0.
	last=g.a
	if moved>0.:state.km+=moved*.001
	var moving=g.running and moved>.0001
	vel=move_toward(vel,16.66666 if moving else 0.,dt*((7.2 if g.worldbook.d.group.tuned==g.s.day else 5.6) if moving else 26.))
	gearbox=0 if not moving else 1 if vel<4.2 else 2 if vel<8.48 else 3 if vel<12.5 else 4
	var rate=vel/[1.,4.2,8.48,12.5,16.66][gearbox]
	var rpm=(.74+.042*sin(g.age*7.)) if gearbox==0 else .58+2.49*rate
	throttle=lerpf(throttle,rpm,1.-exp(-dt*13.))
	_fire(maxf(.66,throttle),-14. if moving else -21.)
	_pose(dt,moved)
	if state.stage==5:_lap()
func _lap():
	if state.ride>=TRAIL.size():return
	if goal_now!=state.ride:
		goal_now=state.ride
		if not is_instance_valid(marker):
			marker=g.make_marker("simquest",TRAIL[goal_now])
			marker.scale=Vector3.ONE*1.4
		marker.position=g.v3(TRAIL[goal_now],1.)
	marker.visible=true
	marker.rotation.y=g.age*2.7
	if g.a.distance_to(TRAIL[state.ride])<3.12:
		g.pulse(TRAIL[state.ride],g.GOLD,1.73,.65)
		g.snd("tap")
		state.ride+=1
		if state.ride>=TRAIL.size():
			state.stage=6
			marker.visible=false
			g.gain(85,55,1)
			g.toast("Eingefahren   ·   +55 Kupfer   ·   +85 EP   ·   +1 Lernpunkt")
		else:g.toast(ROAD[state.ride])
		g.save_game()
func _motor(dt):
	if driving:
		_wheel_tick(dt)
		return
	if is_instance_valid(marker):marker.visible=false
	if is_instance_valid(showbike):
		showbike.visible=not owned() and g.a.distance_to(MOTOR)<47.
	if not owned() and g.a.distance_to(MOTOR)<10.3:
		if not heard:
			heard=true
			stage_clock=2.1
			g.toast("Ein Zweitakter?   ·   Bei der Schmiede knattert es.")
		if stage_clock>0.:
			stage_clock-=dt
			_fire(.79+absf(sin(stage_clock*4.))*.42,-19.-.48*g.a.distance_to(MOTOR))
			return
	silence()
func overlay(h):
	if not driving:return
	var w=196
	var x=h.W-225
	var y=275 if g.s.compact and not h.touch else 268
	var height=106 if state.stage==5 else 77
	h.box(x,y,w,height,h.dark,Color("947451"),10)
	h.text(x+13,y+8,"Moped  /  "+("N" if gearbox==0 else "Gang "+str(gearbox)),14,h.gold,h.bold)
	h.text(x+153,y+8,"%d km/h"%roundi(vel*3.6),16,h.white,h.bold,true,64)
	h.bar(x+13,y+31,169,6,vel/16.6667,Color("e95442"))
	h.text(x+13,y+45,"%.2f km   ·   %s absteigen"%[state.km,g.codex.key_name(51)],13,h.sub,h.bold,false,170)
	if state.stage==5:
		h.line(x+10,y+65,w-20)
		h.text(x+10,y+75,"• "+ROAD[state.ride]+"   %d m"%roundi(g.a.distance_to(TRAIL[state.ride])),15,h.gold,h.bold,false,175)
const PATH=["karl","misao","evariste","karl","karl","karl","karl"]
const STEPS=["Das Knattern am Markt","Die Feder aus Kyoto","Ein Licht aus Lyon","Vier Teile und ein Wunder","Der erste Funke","Die erste Runde","Zwei Takte Heimat"]
const BRIEF=[
"Zwischen der Gilde und der Schmiede knattert etwas. Karl hat ein Zweirad aus deiner Welt gefunden. Sprich ihn an.",
"Misao am Ostrand des Marktes kann die gebrochene Feder ersetzen. Frag sie nach dem Messingstreifen.",
"Uhrmacher Évariste wartet gegenüber der Taverne mit einer Düse. Nimm dir Zeit für die Geschichte seiner Taschenuhr.",
"Bring die Teile zu Karl. Lege sie in der Reihenfolge seiner Werkstattnotiz auf die Werkbank.",
"Der Vergaser sitzt. Geh zu Karl und tritt in seiner Werkstatt zum ersten Mal den Kickstarter.",
"Fahre im Sattel durch sechs goldene Punkte bis zum Südweg und zurück. Du kannst jederzeit absteigen und später weiterfahren.",
"Die Rote gehört dir. Fahre mit WASD und lenke mit der Kamera. Rufe sie per Tastendruck auf der Straße herbei oder steige ab."]
const FRIENDS=[
	["Karl Neubert","Suhl   /   DDR, 1984","Zweiradmechaniker","Vor der Nachtschicht presste er seinem Sohn noch fünf Mark für ein Eis in die Hand. Jetzt arbeitet Karl am Markt. Am liebsten würde er den Jungen einmal mitnehmen."],
	["Misao Akiyama","Kyoto   /   Japan, 1927","Feinmechanikerin","In einer Fabrik für Spieluhren stanzte sie winzige Teile. Nun faltet sie Vögel aus Blech. Einer von ihnen kommt immer wieder mit einem Brief aus einer anderen Welt zurück."],
	["Évariste Colin","Lyon   /   Frankreich, 1813","Uhrmacher","Er kam in einer eisigen Nacht am Mühlbach an. Jede seiner Uhren zeigt eine andere Stunde. Nur die kaputte Taschenuhr seiner Schwester bleibt am selben Tag stehen."]]
const CLOSE=["Bis bald","close"]
const TO_KARL=["Zu Karl","walk:karl"]
const TO_MISAO=["Zu Misao","walk:misao"]
const TO_CLOCK=["Zum Uhrmacher","walk:evariste"]
const HISTORY=["Deine alte Welt","moped:history"]
const PARTS=["Messingdüse","Schwimmer","Dichtung","Bowdenzug"]
const HINTS=["Das Teil aus Lyon hat die kleinste Öffnung.","Jetzt benötige ich das Teil mit der Feder aus Kyoto.","Leg den weichen Ring auf die Kante.","Der Griff am Lenker wartet auf seinen Zug."]
func _say(who,text,options,sub="Zwei Takte Heimat"):
	g.story.dialog(who,text,options,sub)
func _close_to(k):
	return g.room=="" and k in g.npcs and g.a.distance_to(g.npcs[k].p)<=3.21
func _guide(k):
	if _close_to(k):
		g.near=k
		g.show_screen("")
		g.interact()
	else:g.walk_to(k)
func _karl():
	match state.stage:
		0:_say("Karl Neubert","„Sag mal, du weißt nicht zufällig, wo man hier einen vernünftigen Vergaser herbekommt?“ Karl wischt sich die Finger am Lappen ab. Unter dem Tuch blitzt ein roter Tank auf. Weißwandreifen. „Die Rote“, sagt Karl und grinst. „Willst du sie mal hören?“",[["Ein Moped? Hier?!","moped:accept"],HISTORY,CLOSE],"Eine fremde Welt   /   Ein vertrautes Geräusch")
		1:_say("Karl Neubert","„Meine Feder hat sich verdünnisiert. Misao biegt aus einem Fitzelchen Messing die tollsten Sachen. Such sie hinter dem Obststand.“",[TO_MISAO,HISTORY,CLOSE])
		2:_say("Karl Neubert","„Da ist die Feder ja! Jetzt fehlt noch eine winzige Messingdüse. Versuch es bei Évariste gegenüber der Taverne.“",[TO_CLOCK,HISTORY,CLOSE])
		3:_say("Karl Neubert","„Halt mir mal die Schale. Das winzige Teil aus Lyon kommt zuerst. Dann das, was schwimmt. Dann dichten wir ab und zum Schluss hängst du den Zug ein. Alles klar?“",[["An die Werkbank","moped:repair"],HISTORY,CLOSE],"Werkstatt   /   Der zerlegte Vergaser")
		4:_say("Karl Neubert","„Sieh dir das an. Die passt wieder! Weißt du noch, wie sich das anfühlt, wenn der Motor beim ersten Tritt anspringt?“ Karl reicht dir den Schlüssel.",[["Kickstarter treten","moped:kick"],CLOSE],"Werkstatt   /   Der erste Funke")
		5:_say("Karl Neubert","„Worauf wartest du? Über die Brücke, am Südweg umdrehen und dann schnurstracks zurück zu mir.“ Auf dem Tank liegt eine Skizze mit sechs Punkten.",[["Zur Probefahrt","moped:ride"],HISTORY,CLOSE])
		6:
			if not state.signed:
				state.signed=true
				_say("Karl Neubert","„Ich wusste doch, dass da noch ein bisschen Heimat drinsteckt.“ Karl zieht einen Ölbleistift aus der Tasche. Er schreibt deinen Namen unter den Sitz. „Die gehört dir. Fahr gelegentlich eine Runde für mich mit.“",[["Versprochen","close"],HISTORY],"Zwei Takte Heimat   /   Unter der Sitzbank")
			else:_say("Karl Neubert","„Alle reden über Drachen und Flugschiffe. Und ich? Ich freu mich, wenn der Leerlauf stimmt.“ Karl tippt mit dem Stiefel gegen einen Reifen.",[["Zum Moped","moped:ride"],HISTORY,CLOSE],"Die Rote    /    %.2f km"%state.km)
func interact(k):
	if k=="rosenritt":
		_escort()
		return true
	if not k in PEOPLE:return false
	if k not in state.seen:state.seen.append(k)
	match k:
		"karl":_karl()
		"misao":
			if state.stage==1:
				_say("Misao","„Da war doch diese kleine Zunge, die immer wieder zurückfedert. Das ist wie die Nadel an meiner alten Spieluhr.“ Sie faltet einen Streifen Messing zweimal. „Évariste hat noch eine Düse im Schubfach.“",[["Feder mitnehmen","moped:spring"],HISTORY,CLOSE],"Das zweite Leben   /   Kyoto")
			else:_say("Misao","Oben auf der Laterne hockt ein kupferner Kranich. „Karl meint, für seinen Motor müsste ich eine Feder opfern. Hoffentlich denkt er dabei an den richtigen Vogel.“",[TO_KARL if state.stage==0 else TO_CLOCK,HISTORY,CLOSE],"Das zweite Leben   /   Kyoto")
		"evariste":
			if state.stage==2:
				_say("Évariste","„Eine Düse? Für die Maschine des Mannes aus Suhl?“ Er öffnet die Schachtel seiner Taschenuhr. Zwischen den Samtfalten liegt ein winziges Messingteil. „Sage ihm, irgendwann höre ich diesen Motor laufen.“",[["Düse mitnehmen","moped:jet"],HISTORY,CLOSE],"Das zweite Leben   /   Lyon")
			else:_say("Évariste","Er hält dir eine Uhr hin. „Hörst du den Doppelschlag? In der einen Welt ist es schon morgen. In der anderen sitzt meine Schwester noch auf der warmen Treppe vor der Tür.“",[TO_MISAO if state.stage==1 else TO_KARL,HISTORY,CLOSE],"Das zweite Leben   /   Lyon")
	return true
func _history():
	if not g.near in PEOPLE or not _close_to(g.near):return
	var i=PEOPLE.keys().find(g.near)
	var line=[
		"„Der Junge wollte unbedingt hinten mitfahren. Meine letzte Runde mit ihm endete an einem Kiosk in Suhl. Die Rote kam durch den Riss. Er ist drüben geblieben.“",
		"„Jedes Jahr im April versuche ich es noch einmal. Ein Vogel für jede Kirschblüte vor unserem Haus. Wenn meine Mutter auch nur einen sieht, weiß sie, dass es mir gut geht.“",
		"„Kurz bevor ich hier aufwachte, lief ihre Uhr rückwärts. Jetzt steht sie still. Jeden Abend sehe ich nach, ob sie eine Sekunde näher bei mir ist.“"][i]
	_say(FRIENDS[i][0],line,[["Weiterreden","moped:talk"],CLOSE],FRIENDS[i][1])
func _parts(i):
	if state.stage!=3 or not _close_to("karl") or i not in range(4):return
	if state.tips==i:
		state.tips+=1
		g.snd("tap")
		if state.tips==4:
			state.stage=4
			_karl()
			return
		note=PARTS[i]+" eingesetzt."
		g.save_game()
	else:
		g.snd("hurt")
		note="„Noch nicht. Versuch es mit einem anderen Teil.“"
func act(id):
	var cmd=id.get_slice(":",1)
	var j=int(id.get_slice(":",2))
	note=""
	match cmd:
		"page":
			page=clampi(j,0,2)
			if page==0:_preview()
		"turn":
			bearing=wrapf(bearing+.38*sign(j),-PI,PI)
			_preview()
		"find":
			var k=PATH[state.stage]
			if state.stage==5:
				if not driving:act("moped:ride")
				else:g.show_screen("")
			else:_guide(k)
		"go":_guide(PEOPLE.keys()[clampi(j,0,2)])
		"peace":_guide("ravna")
		"history":_history()
		"talk":
			if _close_to(g.near):interact(g.near)
		"accept":
			if state.stage==0 and _close_to("karl"):
				state.stage=1
				_say("Karl Neubert","„Endlich einer, der sie kennt! Von Suhl bis hier, das macht mir keiner mehr nach.“ Er hält dir das leere Gehäuse hin. „Misao am Markt hat mir eine Feder versprochen. Bringst du sie mir?“",[TO_MISAO,["Ich sehe mich um","close"]],"Zwei Takte Heimat   /   Auftrag angenommen")
		"spring":
			if state.stage==1 and _close_to("misao"):
				state.stage=2
				g.snd("loot")
				_say("Misao","Die Feder verschwindet in einer Papierschachtel, auf der ein winziger Kranich steht. „Bring sie sicher zum Meister. Und vergiss nicht, beim Uhrmacher nach der Düse zu fragen.“",[TO_CLOCK,CLOSE],"Zwei Takte Heimat   /   Feder erhalten")
		"jet":
			if state.stage==2 and _close_to("evariste"):
				state.stage=3
				g.snd("loot")
				_say("Évariste","Der Uhrmacher reicht dir das polierte Stück. „Wenn Karl glaubt, so ein kleiner Gegenstand könnte zwei Welten zusammenbringen, will ich ihm das glauben.“",[TO_KARL,CLOSE],"Zwei Takte Heimat   /   Düse erhalten")
		"repair":
			if state.stage==3 and _close_to("karl"):open()
		"part":_parts(j)
		"kick":
			if state.stage==4 and _close_to("karl"):
				state.stage=5
				g.track=""
				g.snd("level")
				g.save_game()
				if is_instance_valid(showbike):showbike.visible=false
				g.show_screen("")
				handle()
				_fire(2.07,-12.)
				g.toast("Sie läuft! Fahre durch die goldenen Punkte am Südtor.")
		"ride":
			if owned() and not stored() and g.room=="":
				g.show_screen("")
				if not driving:handle()
			elif stored():note="Hole dein Moped zuerst aus der Garage deiner Taschendimension."
			else:note="Fahren kannst du nur unter freiem Himmel in Aurecanto."
		"mount":
			if driving or (owned() and not stored() and g.room==""):
				g.show_screen("")
				handle()
			elif not owned():act("moped:find")
			else:act("moped:ride")
		_:_patrol_action(cmd,j)

const DUTY=[
	["Nachtwache",Vector2(24,13),"Südtor",0,"„Spuren im Tau. Jetzt fehlen uns nur noch zwei Leute mit guten Augen.“","Wache halten","Du entdeckst eine umgeworfene Laterne im Gras. In der Halterung steckt der silberne Faden eines Umhangs."],
	["Ausritt",Vector2(0,43),"Südweg",5,"„Unser Erkundungstrupp sucht die Spuren der Nacht ab. Du kannst unsere Karten vergleichen.“","Karte ergänzen","Du zeichnest den Pfad entlang des Mühlbachs ein. Ein Reiter hebt zum Dank seine Laterne."],
	["Handelszug",Vector2(-3.1,-3.22),"Markt",8,"„Zwei Körbe Brot, ein Fass Lampenöl. Die Satteltaschen der dritten Reihe sind noch leer.“","Beim Laden helfen","Die Gurte halten. Zwischen zwei Mehlsäcken findest du einen Beutel Geld und gibst ihn der Wache zurück."],
	["Mittagstafel",Vector2(-12.15,-1.47),"Vor der Laterne",11,"„Setz dich zu uns, solange der Eintopf warm ist. Rike hat genug für eine halbe Kompanie eingepackt.“","Mitessen","Beim zweiten Teller verrät dir einer der Reiter das Geheimnis des Eintopfs. Rike kocht die Zwiebeln in Apfelsaft."],
	["Musterung",Vector2(-26.75,-1.67),"Gildenplatz",13,"„Drei Bewerber können reiten. Keiner will zugeben, dass er noch nie vom Pferd gefallen ist. Zeigst du ihnen den sicheren Griff?“","Rekruten anleiten","Eine der neuen Wachen hält sich im Sattel und schafft die Runde. Die nächste Reiterin wartet schon."],
	["Heerbann",Vector2(1.7,-27),"Nordstraße",16,"„Im Norden streichen Wölfe um die Karren. Hältst du uns die Straße frei, bis die Sanitäter durch sind?“","Geleit geben","Der letzte Wagen zieht vorbei. Jemand winkt mit einem kleinen weißen Tuch durchs Fenster."],
	["Abendfest",Vector2(7.21,12.76),"Stadtbrücke",19,"„Ein Lied für die, die heute heimkamen. Ein Licht für die, die noch draußen sind. Gibst du uns Feuer?“","Lichter entzünden","Die Laternen spiegeln sich im Fluss. Für einen Augenblick schweigen alle, dann klatscht jemand in die Hände."],
	["Torbau",Vector2(18.9,14.46),"Am Rosenhof",22,"„Der Ostflügel wird erweitert. Für die neuen Tore brauchen wir zwei starke Hände, damit die Angeln gerade sitzen.“","Torbänder halten","Der letzte Bolzen gleitet fast ohne Widerstand durch das Band. Die Schmiedin klopft dir auf die Schulter."]]
var patrol_route=[]
var riders=[]
var duty=-1
var aid_time=0.
var skirmish=0.
var patrol_pause=0.
var pursuit=0.
var duty_day=-1
var public_light=0.
var dispatch_left=0.
func _today():
	for i in range(DUTY.size()-1,-1,-1):
		if g.s.hour>=DUTY[i][3]:return i
	return 0
func _next_stand(id):
	if id==1 and g.s.day%2==0:return Vector2(-30,33)
	return DUTY[id][1]
func _clear_patrol():
	patrol_route=[]
	dispatch_left=0.
	riders=[]
	aid_time=0.
	skirmish=0.
	patrol_pause=0.
	pursuit=0.
	duty=-1
	duty_day=-1
	public_light=0.
func _spawn_patrol():
	duty=_today()
	duty_day=g.s.day
	var p=g.freepoint(_next_stand(duty))
	g.new_npc("rosenritt",p,"ally2","Rosenstaffel · "+DUTY[duty][0])
	for j in 3:
		_rider(j)
func _rider(i):
	var r=g.npcs.rosenritt
	var at=g.freepoint(r.p+Vector2((-1 if i%2 else 1)*(1.77+i%3*.55),-1.42-2.7*int(i/2)))
	var horse=g.make_actor("horse",at)
	var knight=g.make_actor("hero",at)
	knight.outfit({"armor":2,"hair":2,"skin":1,"style":1,"cloak":6,"head":6,"shirt":4,"boots":4,"legs":4,"weapon":2,"offhand":6,"cape_color":1})
	knight.saddle(true)
	knight.position.y+=.53
	horse.rotation.y=PI
	knight.rotation.y=PI
	riders.append({"knight":knight,"horse":horse,"p":at,"yaw":PI,"phase":i})
func _plan(row):
	duty=row
	duty_day=g.s.day
	var n=g.npcs.rosenritt
	n.title="Rosenstaffel · "+DUTY[duty][0]
	var from=Vector2i(g.freepoint(n.p).round())
	var to=Vector2i(g.freepoint(_next_stand(row)).round())
	var path=g.grid.get_id_path(from,to)
	patrol_route.clear()
	for i in range(1,path.size()):patrol_route.append(Vector2(path[i]))
func _rush():
	if g.s.rose!=1 or state.rescue==g.s.day or aid_time>0. or g.room!="":return
	if g.s.hp>g.maxhp()*.35 or g.battle.calm>=3.:return
	var enemy=g.battle._nearest(g.a,13.)
	if enemy==null:return
	state.rescue=g.s.day
	aid_time=16.
	g.battle._heal(g.maxhp()*.32)
	g.battle.shield=maxf(4.,g.battle.shield)
	g.pulse(g.a,g.GREEN,4.)
	g.toast("Grünes Leuchtfeuer   ·   Die Schwarzen Rosen greifen ein!")
	for r in riders:
		r.p=g.freepoint(g.a+Vector2.UP.rotated(r.phase*TAU/riders.size())*6.)
	g.save_game()
func _column(dt):
	if not "rosenritt" in g.npcs:return
	dispatch_left+=dt
	if dispatch_left<.045 and g.a.distance_squared_to(g.npcs.rosenritt.p)>365. and aid_time<=0. and pursuit<=0.:return
	dt=dispatch_left
	dispatch_left=0.
	var n=g.npcs.rosenritt
	var hostile=g.s.rose<0 and not g.wild86.safe(g.a) and not g.wild86.safe(n.p)
	var distance=g.a.distance_to(n.p)
	patrol_pause=maxf(0.,patrol_pause-dt)
	if g.track=="rosenritt" and not g.route.is_empty():patrol_pause=3.
	if (duty!=_today() or duty_day!=g.s.day) and patrol_pause<=0.:_plan(_today())
	n.moving=false
	if not patrol_route.is_empty() and patrol_pause<=0. and distance>2.42:
		var step=n.p.direction_to(patrol_route.front())
		n.p=n.p.move_toward(patrol_route.front(),dt*2.9)
		n.ob.position=g.v3(n.p)
		n.moving=true
		n.ob.rotation.y=lerp_angle(n.ob.rotation.y,g.angle(step),1.-exp(-dt*12.))
		if n.p.distance_squared_to(patrol_route.front())<.005:patrol_route.pop_front()
	aid_time=maxf(0.,aid_time-dt)
	skirmish=maxf(0.,skirmish-dt)
	pursuit=maxf(0.,pursuit-dt)
	if not hostile: pursuit=0.
	elif distance<13.:pursuit=3.5
	if g.s.rose!=1:aid_time=0.
	_rush()
	var target=g.battle._nearest(g.a,13.) if aid_time>0. or (g.s.rose==1 and distance<17. and g.battle.calm<3.) else null
	var size=6 if hostile else 3
	if hostile and riders.size()<size:_rider(riders.size())
	var selected=target.p if target!=null else (g.a if pursuit>0. or aid_time>0. else n.p)
	var close_range=selected.distance_squared_to(g.a)<53.*53.
	var lowest=INF
	for i in riders.size():
		var r=riders[i]
		var shown=i<size and (close_range or r.p.distance_squared_to(g.a)<50.*50.)
		r.knight.visible=shown
		r.horse.visible=shown
		if not shown:
			r.p=n.p+Vector2(i%2*4-2,2.*int(i/2)+1.)
			continue
		var flank=Vector2((-1 if i%2 else 1)*(1.93+.47*(i%3)),1.+2.5*int(i/2))
		var goal=selected+flank.rotated(-n.ob.rotation.y)
		if target!=null or pursuit>0. or aid_time>0.:goal=selected+Vector2.UP.rotated(TAU*i/size+g.age*.176)*(2.68 if pursuit>0. or target==null else 1.53)
		var dp=goal-r.p
		var moving=dp.length_squared()>.24
		if moving:
			var dir=dp.normalized()
			var step=dir*dt*(8.4 if target!=null or pursuit>0. or aid_time>0. else 4.2)
			r.p=g.shift(r.p,step)
			if dp.length_squared()>35.*35.:r.p=g.freepoint(goal)
			r.yaw=lerp_angle(r.yaw,g.angle(dir),1.-exp(-dt*8.))
		else:r.yaw=lerp_angle(r.yaw,g.angle(r.p.direction_to(selected)) if pursuit>0. or target!=null else n.ob.rotation.y,1.-exp(-dt*4.))
		var at=g.v3(r.p)
		r.horse.position=at
		r.horse.rotation.y=r.yaw
		r.knight.position=at+Vector3.UP*.53
		r.knight.rotation.y=r.yaw
		r.horse.pose(dt,moving,0.)
		r.knight.pose(dt,moving,.71 if skirmish>1.3 and target!=null else 0.)
		lowest=minf(lowest,r.p.distance_to(selected))
	if lowest<3.75 and skirmish<=0.:
		if target!=null:
			skirmish=1.6
			g.beam(riders[0].p,selected,Color("f9779c"))
			g.battle._damage(target,16+g.s.lv*3,Color("ec82a7"))
		elif pursuit>0. and distance<17. and g.battle.roll<=0. and g.battle.hidden<=0. and g.s.hp>1.:
			skirmish=4.5
			g.pulse(g.a,g.RED,2.)
			g.s.hp=maxf(1.,g.s.hp-6.)
			g.toast("Rosenreiter   ·   Warnhieb −6 LP   ·   Ravna kann Frieden stiften")
	# Recruitment and lights can be observed without interrupting the journey.
	public_light-=dt
	if duty==6 and public_light<=0. and distance<29. and patrol_route.is_empty():
		public_light=4.
		g.pulse(n.p,g.GOLD,1.3,.8,2.2)
func _escort():
	patrol_pause=4.
	var d=DUTY[duty]
	if g.s.rose<0:
		_say("Rosenstaffel","„Du kennst die Regeln. Dreh um! Ravna hört sich deine Geschichte an, wenn du Frieden schließen willst.“",[["Zu Ravna","walk:ravna"],CLOSE],"Schwarze Rosen   /   Fehde")
	elif duty in state.paid and state.limit==g.s.day:
		_say("Rosenstaffel","„Danke für die Hilfe! Beim nächsten Halt haben wir wieder etwas für dich.“",[["Tagesplan","moped:schedule"],CLOSE],"Schwarze Rosen   /   "+d[0])
	elif not patrol_route.is_empty():
		_say("Rosenstaffel","„Wir sind auf dem Weg. Komm mit oder triff uns gleich am nächsten Halt.“",[["Weiterziehen","close"],["Tagesplan","moped:schedule"]],"Schwarze Rosen   /   "+d[0])
	else:_say("Rosenstaffel",d[4],[[d[5],"moped:duty:"+str(duty)],["Tagesplan","moped:schedule"],CLOSE],"Schwarze Rosen   /   "+d[0])
func _patrol_action(cmd,j):
	match cmd:
		"schedule":
			open()
			page=2
		"follow":
			patrol_pause=6.
			_guide("rosenritt")
		"duty":
			if not _close_to("rosenritt") or g.s.rose<0 or j!=duty or not patrol_route.is_empty():return
			if state.limit!=g.s.day:
				state.limit=g.s.day
				state.paid.clear()
			if j in state.paid:return
			state.paid.append(j)
			state.runs+=1
			g.atlas.rep(["ravna","dhoran","hasko","rike","tavia","kareth","liora","brannok"][j],1)
			match j:
				0:g.s.pots+=1
				2,7:g.s.metal+=1
				3:g.s.hp=g.maxhp()
				6:g.s.mp=g.maxmp()
			g.gain(10,6)
			g.snd("loot")
			var msg=["1 Trank","Kartenhilfe","1 Erz","Leben aufgefüllt","Unterricht","Geleit","Mana aufgefüllt","1 Erz"][j]
			_say("Rosenstaffel",DUTY[j][6],[["Schönen Dienst!","close"],["Tagesplan","moped:schedule"]],"Schwarze Rosen   /   +10 EP   /   +6 Kupfer   /   "+msg)
func tick(dt):
	if g.room!="":return
	_motor(dt)
	_column(dt)

const BOARD=Color("102734")
const BRASS=Color("8f7250")
const ICE=Color("7ed9f3")
const WARM=Color("ff856e")
func _preview():
	if not is_instance_valid(inspect):
		inspect=SubViewport.new()
		inspect.own_world_3d=true
		inspect.transparent_bg=true
		inspect.size=Vector2i(1050,590)
		inspect.msaa_3d=Viewport.MSAA_4X
		g.hud.add_child(inspect)
		var eye=Camera3D.new()
		eye.fov=38.
		inspect.add_child(eye)
		eye.current=true
		eye.position=Vector3(0,1.016,2.218)
		eye.look_at(Vector3(0,.633,.0))
		var env=Environment.new()
		env.background_mode=Environment.BG_COLOR
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("d8e6ff")
		env.ambient_light_energy=.42
		eye.environment=env
		for row in [[Vector3(-32,-31,0),"fff4d7",.93],[Vector3(-14,148,0),"ffc786",1.14],[Vector3(-12,63,0),"c4e7ff",.24]]:
			var light=DirectionalLight3D.new()
			inspect.add_child(light)
			light.rotation_degrees=row[0]
			light.light_energy=row[2]
			light.light_color=Color(row[1])
		display=Bike.new()
		inspect.add_child(display)
		display.bike()
	display.rotation.y=bearing
	inspect.render_target_update_mode=SubViewport.UPDATE_ONCE
func draw(h):
	var x=h.cx-586
	var y=h.cy-323
	h.box(x,y,1172,646,Color("0a1925fc"),BRASS,16,2)
	h.text(x+28,y+20,"Zwei Takte Heimat",32,h.white,h.serif)
	h.text(x+29,y+65,"AURECANTO    /    KARLS WERKSTATT",13,h.gold,h.bold)
	for i in 3:
		h.btn(x+481+i*159,y+28,150,46,["Die Rote","Wiedergeborene","Rosenstaffel"][i],"moped:page:"+str(i),1 if page==i else 0,16)
	h.btn(x+969,y+28,115,46,"Abenteuer","saga",3,16)
	h.btn(x+1094,y+28,51,46,"×","back",3,24)
	h.line(x+25,y+99,1122,h.edge)
	match page:
		0:_garage(h,x+25,y+115)
		1:_arrivals(h,x+25,y+115)
		2:_patrol_board(h,x+25,y+115)
func _garage(h,x,y):
	h.box(x,y,623,502,BOARD,Color("405563"),12)
	h.text(x+23,y+17,"DIE ROTE    /    ZWEITAKTER",15,h.gold,h.bold)
	h.text(x+502,y+17,"%.2f km"%state.km,16,h.white,h.bold,true)
	for j in 3:
		h.draw_arc(Vector2(x+310,y+211),134.+j*26.,PI*1.14,TAU-.4,52,Color("223d48"),1.3,true)
	h.draw_line(Vector2(x+75,y+343),Vector2(x+548,y+343),Color("354d59"),1.)
	for j in 2:
		var dir=1 if j else -1
		var u=Vector2(x+310+136*dir*sin(bearing),y+343+17*dir*cos(bearing))
		h.draw_set_transform(u,0.,Vector2(1.,.092))
		h.draw_circle(Vector2.ZERO,62,Color("00091288"))
		h.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if is_instance_valid(inspect):h.draw_texture_rect(inspect.get_texture(),Rect2(x+3,y+40,615,346),false)
	h.btn(x+14,y+170,44,55,"‹","moped:turn:-1",3,26)
	h.btn(x+565,y+170,44,55,"›","moped:turn:1",3,26)
	h.line(x+23,y+379,576,Color("344a53"))
	for j in 3:
		var mid=x+113+j*198
		h.text(mid,y+399,["Antrieb","Spitze","Schaltung"][j],14,h.sub,h.body,true)
		h.text(mid,y+428,["2-Takt","60 km/h","4 Gänge"][j],22,h.white,h.serif,true)
	h.text(x+312,y+470,g.codex.key_name(51)+"    Auf- und absteigen      ·      WASD    Fahren",14,h.gold,h.bold,true)
	var a=x+642
	var step=state.stage
	h.box(a,y,480,502,BOARD,Color("405563"),12)
	h.text(a+23,y+20,"WERKSTATTBUCH     /     %d VON 6"%step,14,h.gold,h.bold)
	for i in 6:h.box(a+23+i*73,y+53,67,6,h.gold if i<step else WARM if i==step else Color("273e4d"),Color.TRANSPARENT,2)
	h.text(a+23,y+78,STEPS[step],26,h.white,h.serif,false,431)
	h.para(a+23,y+128,BRIEF[step],426,17,h.sub,24)
	if step==3 and _close_to("karl"):
		h.text(a+23,y+235,"KARLS NOTIZ    ·    SCHRITT %d"%(state.tips+1),14,h.gold,h.bold)
		h.para(a+23,y+264,HINTS[state.tips],429,16,h.white,22)
		for j in 4:
			var i=[2,0,3,1][j]
			h.btn(a+23+j%2*220,y+326+(j/2)*58,211,49,PARTS[i]+("    ✓" if i<state.tips else ""),"moped:part:"+str(i) if i>=state.tips else "",0,17)
		h.text(a+23,y+451,note,15,h.gold,h.body,false,430)
	else:
		h.line(a+23,y+246,431,Color("344a53"))
		var where=["Gasse zwischen Gilde und Schmiede","Östlich des Marktes","Gegenüber der Taverne","Karls Werkstatt","Karls Werkstatt","Fahre durch die goldenen Punkte","Auf den Straßen von Aurecanto"][step]
		h.text(a+23,y+271,"DEIN NÄCHSTES ZIEL" if step<6 else "STANDORT",14,h.gold,h.bold)
		if stored():where="Remise der Taschendimension"
		elif step==5:where=ROAD[state.ride]+"   ·   "+str(state.ride)+"/6"
		h.text(a+23,y+301,where,18,h.white,h.bold,false,426)
		var hint=note if note!="" else ("Bei Nacht und Regen schaltet sich das Licht automatisch ein." if owned() else "Die Wegführung beginnt mit einem Klick. Sprich am Ziel mit E.")
		h.para(a+23,y+351,hint,425,15,h.sub,22)
		var label="Absteigen" if driving else "Aufsteigen" if owned() else ["Zu Karl","Zu Misao","Zu Évariste","Zu Karl","Zu Karl"][step]
		if stored():label="Zur Taschendimension"
		h.btn(a+23,y+423,433,55,label,"domain" if stored() else "moped:mount",1,19)
func _arrivals(h,x,y):
	for j in 3:
		var xx=x+378*j
		var col=[WARM,h.cyan,h.gold][j]
		var data=FRIENDS[j]
		var known=PEOPLE.keys()[j] in state.seen
		h.box(xx,y,366,502,BOARD,Color("405563"),12)
		h.text(xx+23,y+24,data[1].to_upper(),14,col,h.bold,false,325)
		h.text(xx+23,y+65,data[0],26,h.white,h.serif,false,317)
		h.text(xx+23,y+111,data[2],17,h.sub,h.bold,false,317)
		h.line(xx+23,y+153,317,Color("375261"))
		h.para(xx+23,y+183,data[3],318,18,h.white,28)
		h.text(xx+23,y+372,"Schon getroffen" if known else "Noch unbekannt",16,h.green if known else h.sub,h.bold)
		h.btn(xx+22,y+422,322,55,"Weg zeigen","moped:go:"+str(j),3,18)
func _patrol_board(h,x,y):
	var now=_today()
	h.box(x,y,608,502,BOARD,Color("405563"),12)
	h.text(x+21,y+21,"Dienstplan der Schwarzen Rosen",25,h.white,h.serif)
	h.text(x+21,y+60,g.clockwork.time_label(),16,h.gold,h.bold)
	for j in 8:
		var yy=y+98+j*48.
		var row=DUTY[j]
		if now==j:h.box(x+15,yy,577,43,Color("283d49"),BRASS,7)
		h.text(x+32,yy+11,"%02d Uhr"%row[3],16,h.gold if now==j else h.sub,h.bold)
		h.text(x+127,yy+11,row[0],17,h.white,h.bold)
		h.text(x+287,yy+11,"Westufer" if j==1 and g.s.day%2==0 else row[2],16,h.sub,h.body)
		var done=state.limit==g.s.day and j in state.paid
		h.text(x+524,yy+13,"Erledigt" if done else "Jetzt" if now==j else "·",14,h.green if done else h.gold,h.bold,true)
	var a=x+623
	h.box(a,y,499,502,BOARD,Color("405563"),12)
	h.text(a+23,y+23,"ROSENSTAFFEL   /   "+g.story.rel().to_upper(),14,h.gold,h.bold,false,445)
	h.text(a+23,y+65,DUTY[now][0],29,h.white,h.serif)
	h.para(a+23,y+119,DUTY[now][4],443,18,h.sub,26)
	h.line(a+23,y+238,445,Color("375261"))
	var why="Begleite den Trupp bei seinen Aufgaben. Freunde der Rosen bekommen bei wenig Leben einmal pro Tag Hilfe im Freien."
	if g.s.rose<0:why="Die Reiter verfolgen dich und versetzen dir Warnhiebe. Wenn du Frieden schließen willst, besuche Ravna am Südtor."
	if g.s.rose==1 and state.rescue==g.s.day:why="Heute hat die Staffel dich bereits aus einer Notlage gerettet. Beim nächsten Sonnenaufgang sind die Reiter wieder für dich da."
	h.para(a+23,y+264,why,446,17,h.white,24)
	h.text(a+23,y+369,"Mitgeholfen   ·   "+str(state.runs)+" Mal",16,h.green,h.bold)
	h.btn(a+23,y+423,452,54,"Zu Ravna" if g.s.rose<0 else "Zur Rosenstaffel","moped:peace" if g.s.rose<0 else "moped:follow",1,18)
