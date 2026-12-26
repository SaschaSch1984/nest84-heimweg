extends RefCounted
## Active combat only. No guild rank is required or changed here.
const Threat=preload("res://threat812.gd")
const Coins=preload("res://coins810.gd")
const Motion=preload("res://motion810.gd")
const ArsenalCombat=preload("res://arsenal/combat.gd")
const SK = [
	[
		["Rundschlag","Schwertmeister","Trifft alle Feinde im Umkreis von 4 m."],
		["Geisterwolf","Beschwörer","Ein Wolf kämpft 8 s an deiner Seite."],
		["Pfeilregen","Waldläufer","Eine Salve trifft ein fernes Gebiet."],
		["Schildwall","Paladin","Stößt Gegner weg und schützt 4 s."],
		["Drachenatem","Drachenreiter","Fegt als Kegel 9 m nach vorn."],
		["Knochenhand","Nekromant","Packt und fesselt ein fernes Ziel."],
		["Siegelkreis","Runenschmied","Fünf Treffer im Kreis über 4 s."],
		["Wurfmesser","Assassine","Springt auf bis zu vier Gegner über."],
		["Sternlanze","Speerkämpfer","Durchbohrt Gegner in einer 15 m langen Linie."],
		["Runenmine","Fallensteller","Explodiert bei Annäherung oder nach 7 s."],
		["Meteor","Astrologe","Ein Meteor schlägt nach 1,2 s im Zielgebiet ein."],
		["Wirbeltanz","Klingentänzer","Drei Hiebe im Gehen im Umkreis von 3,5 m."],
		["Irrlichter","Feenrufer","Fünf Lichter jagen nacheinander nahe Ziele."],
		["Gezeiten","Seefahrer","Zieht Gegner zusammen. Zweite Welle nach 1 s."],
		["Bumerang","Jäger","Durchschlägt Gegner auf Hin- und Rückweg."],
		["Sternenspur","Nachtläufer","Legt alle 0,7 s eine Rune unter deine Füße."]
	],[
		["Frost","Eismagier","Friert Feinde kurz ein."],
		["Feuer","Pyromant","Verbrennt das Ziel über 3 s."],
		["Heilung","Heiler","Jeder Treffer heilt 8 LP."],
		["Blitz","Sturmrufer","Blitz springt zum nächsten Gegner."],
		["Schatten","Illusionist","Du bist kurz unverwundbar."],
		["Dornen","Druide","Bindet getroffene Feinde am Boden."],
		["Zeit","Zeitmagier","Verlangsamt Bewegung und Angriffe."],
		["Blut","Blutmagier","20 % des Schadens als Lebenspunkte."],
		["Gift","Giftmischer","Vergiftet für 4 s. Bis zu drei Schichten."],
		["Licht","Sonnenpriester","Blendet für 4 s. Gegner verursachen 35 % weniger Schaden."],
		["Stein","Geomant","Unterbricht normale Angriffe. Bosse zögern kurz."],
		["Wind","Luftakrobat","Drückt Gegner bis zu 3 m zurück."],
		["Kristall","Glasbläser","Macht Gegner für 4 s um 25 % verwundbarer."],
		["Leere","Hexenmeister","Doppelter Zauberschaden gegen Ziele unter 30 % LP."],
		["Äther","Seelenweber","Verkürzt die Abklingzeit um 0,4 s pro Treffer."],
		["Funken","Feuerwerker","Umstehende Feinde erleiden 30 % des Schadens."]
	],[
		["Auf Befehl","Feldherr","Manuell mit 2 s kürzerer Abklingzeit."],
		["Konter","Duellant","Auch nach erlittenem Schaden."],
		["Theos Bellen","Tiermeister","Auch wenn ein Feind auf 8 m naht."],
		["Ausweichen","Schattentänzer","Auch nach einer Ausweichrolle."],
		["Dritter Hieb","Berserker","Auch nach jedem dritten Schwerttreffer."],
		["Hilferuf","Wächter","Auch bei weniger als 35 % Leben."],
		["Hinterhalt","Späher","Auch nach einem besiegten Feind."],
		["Heiltrank","Alchemist","Auch nach dem Trinken eines Tranks."],
		["Perfekte Rolle","Akrobat","Auch nach einer Rolle durch einen Angriff."],
		["Umzingelt","Gladiator","Auch bei drei Feinden in 7 m Entfernung."],
		["Fernsicht","Scharfschütze","Auch bei Feinden zwischen 9 und 15 m."],
		["Fährte","Fährtenleser","Auch bei verwundeten Feinden unter 30 % LP in 8 m."],
		["Große Gefahr","Riesenjäger","Auch wenn ein Boss zum schweren Angriff ausholt."],
		["Volle Kraft","Energist","Auch bei vollem Mana und einem Gegner in 8 m."],
		["Sturmlauf","Kurier","Auch nach 12 m Laufweg im Gefecht."],
		["Geduld","Mönch","Auch alle 7 s im Nahkampf bis 4 m."]
	],[
		["Echo","Barde","Wiederholt den Zauber nach 1,3 s."],
		["Schutz","Templer","Halbiert 4 s lang erlittenen Schaden."],
		["Vakuum","Raummagier","Zieht Feinde zum Zielpunkt."],
		["Manasog","Arkanist","Jeder Treffer schenkt 4 Mana."],
		["Hast","Windläufer","Schneller laufen und kämpfen für 5 s."],
		["Beute","Schatzjäger","5 s doppelt so viel Kupfer für Siege."],
		["Rücksprung","Kartograf","Nach 3 s zurück an den Zauberort."],
		["Rudelruf","Bestienreiter","Ein Geisterwolf jagt mit dir für 6 s."],
		["Überladung","Erzmagier","Zaubert mit 35 % mehr Wucht für mehr Mana."],
		["Quellwasser","Kräuterkundler","Heilt dreimal 5 % deiner maximalen LP."],
		["Fernwirkung","Bogenmeister","50 % mehr Zauberschaden ab 7 m Distanz."],
		["Erholung","Pilger","Regeneriert zusätzlich 6 Mana pro Sekunde für 4 s."],
		["Spiegel","Spiegelmagier","Wirft 5 s lang den erlittenen Schaden zurück."],
		["Bannspruch","Exorzist","40 % mehr Zauberschaden gegen Bosse."],
		["Federtritt","Wolkentänzer","Die Ausweichrolle ist sofort wieder bereit."],
		["Waffensegen","Kampfmagier","Die nächsten drei Waffenhiebe treffen 60 % stärker."]
	]
]
const PREFIX = ["Frost","Glut","Lebens","Donner","Schatten","Dornen","Zeiten","Blut","Gift","Licht","Stein","Wind","Kristall","Leeren","Äther","Funken"]
const SUFFIX = ["klinge","wolf","regen","wall","atem","griff","kreis","dolch","lanze","mine","meteor","tanz","licht","flut","bogen","spur"]
const COLORS = [Color("94e6ff"),Color("ff782e"),Color("80ff92"),Color("fff69b"),Color("cea0ff"),Color("8ae352"),Color("8cafff"),Color("ff557b"),
	Color("bfef49"),Color("ffeeb0"),Color("da946d"),Color("5af7dd"),Color("fd9bf9"),Color("a980ff"),Color("50abff"),Color("ffa629")]
# LP, Tempo, Wahrnehmung, Angriffsreichweite, Schaden, EP, Münzen, Maßstab
const Beasts=preload("res://bestiary/catalog.gd")
const FOES = {
	"slime":[52,2.1,7.8,1.35,9,16,6,1.16],
	"wolf":[94,3.8,9.5,1.72,16,27,10,1.06],
	"boss":[980,3.35,15.,2.65,33,185,90,1.18],
	"armor":[325,4.7,15.,2.12,35,32,8,1.10],
	"crossbow":[255,3.8,16.,13.,31,36,9,1.10],
	"goblin":[48,2.7,7.8,1.47,8,19,7,1.],
	"skeleton":[123,2.95,9.,1.95,18,34,11,1.],
	"wraith":[194,3.62,9.25,2.12,24,52,16,1.],
	"dragon":[2460,3.58,12.,3.1,42,340,155,1.],
	"titan":[6650,4.27,16.,3.45,72,920,325,1.],
	"asgardfight":[12500,6.65,20.,2.74,115,1250,350,1.]
}
var MAJOR=["boss","asgardfight","dragon","titan","hw024","hw025","hw049","hw050","hw074","hw075","hw099","hw100"]
var combat_stats=FOES.duplicate()
func _init():register_book()
func register_book():
	for j in Beasts.count():
		var key=Beasts.id(j)
		combat_stats[key]=Beasts.stats(key)
		if Beasts.rank(key)=="Boss" and key not in MAJOR:MAJOR.append(key)

const DANGER=Color("ff4b3b")
var g
var art_cd=[0.,0.]
var link_time=0.
var link_source=-1
var roll=0.
var rollvec=Vector2.ZERO
var haste=0.
var fatal_serial=0
var swing=0.
var swing_speed=1.
var cd=0.
var dashcd=0.
var hurts=0.
var floats=[]
var shield=0.
var hidden=0.
var greed=0.
var calm=0.
var blade_cd=0.
var pot_cd=0.
var blessings=0
var mirror=0.
var restore_mp=0.
var blows_taken=0
var melee_time=0.
var run_length=0.
var last_position=null
var hits=0
var nearby=false
var auto=false
var jobs=[]
var spirits=[]
var arc_mesh
var shield_ob

func cost():
	var b=g.s.build
	return -g.classes.amount("cost")*2 + [12,22,17,15,20,16,21,14,14,16,23,17,20,20,17,20][b[0]] + [3,4,5,6,5,2,4,5,4,4,3,2,6,6,4,5][b[1]] + [8,4,3,2,3,2,2,6,11,7,5,6,5,5,3,6][b[3]]

func skill_name():
	return g.worldbook.craft.skill_title(PREFIX[g.s.build[1]]+SUFFIX[g.s.build[0]])

func spawn(id,p,code=""):
	if id=="boss" and g.s.boss>0:return
	if code!="":
		if code in g.s.defeated:return
		for other in g.units:
			if other.code==code:return
	if g.room=="" and id not in ["armor","crossbow"]:p=g.wild86.outside(p)
	if not combat_stats.has(id) and Beasts.matches(id):combat_stats[id]=Beasts.stats(id)
	var stats=combat_stats[id]
	# Deep floors keep the same enemies but change health, speed and rewards per encounter.
	var depth=clampi(g.atlas.floor_no()-5,0,5) if g.dungeon() and id!="titan" else 0
	var info=Threat.profile(id,depth)
	var life=Threat.health(stats[0],info,depth)
	var ob=g.make_actor(id,p,stats[7]*(1.+depth*.028))
	ob.rotation.y=PI
	g.units.append({"id":id,"code":code,"p":p,"home":p,"ob":ob,"hp":life,"maxhp":life,"dead":0.,
		"depth":depth,"threat812":info,"gift812":"","stars":[],"omens":[],"blinded":0.,"fragile":0.,"venom":0,"toxic":0,"venom_cd":0.,
		"wind":0.,"r":0.,"aim":p,"warning":null,"duration":0.,"recover":.3,"strike":0.,
		"anger":false,"slow":0.,"ice":0.,"rooted":0.,"fire":0,"burn_cd":0.,"turn":0,"heavy":false})

	if Beasts.matches(id):
		var unit=g.units.back()
		# Family credit, boss controls and pack drops use the permanent ID.
		# Only the model, physical stats and attack use the current form.
		unit.id=Beasts.Eco.base(id)
		unit.form=id
		if not Beasts.extras.has(id):
			unit.biome=g.room if g.room!="" else Beasts.habitat(p)
			unit.meals=[]
			unit.feed_cd=32.
			for j in 5:unit.meals.append(Beasts.Eco.profile(id))
		unit.species=Beasts.row(id)
		unit.label=unit.species[0]
		unit.tag_y=ob.tag_height*ob.scale.y
	if g.s.has("wild_seed"):Threat.bind(g.units.back(),g.s.wild_seed)

func adapt(u,key):
	if not u.has("meals") or u.hp<=0 or u.form==key:return
	if not Beasts.matches(key) or Beasts.Eco.base(key)!=u.id:return
	if not combat_stats.has(key):combat_stats[key]=Beasts.stats(key)
	_cancel(u)
	var life=Threat.health(combat_stats[key][0],u.threat812,u.depth)
	u.hp=clampi(roundi(life*float(u.hp)/u.maxhp),1,life)
	u.maxhp=life
	u.form=key
	u.species=Beasts.row(key)
	u.label=u.species[0]
	u.ob.change_form(key)
	u.tag_y=u.ob.tag_height*u.ob.scale.y
	u.recover=maxf(u.recover,.72)
	g.pulse(u.p,g.GOLD,1.3,.52)
	_label(u.p,u.species[0],g.GOLD)

func _defender(u):
	return u.id in ["armor","crossbow","asgardfight"] or u.code.begins_with("shade")

func _hostile(u):
	if u.hp<=0 or u.get("peace813",false):return false
	if g.room=="" and (g.wild86.safe(g.a) or g.wild86.safe(u.p)):return false
	if not _defender(u):return true
	return g.s.rose==-1 and g.wild86.FIELD.has_point(g.a) and g.wild86.FIELD.has_point(u.p)

func _rift(u,opening):
	return g.s.lina==12 and g.s.opening==opening and u.code.begins_with("rift")

func _nearest(at,reach,skip=[]):
	var best=null
	for u in g.units:
		if not _hostile(u) or u in skip:continue
		var d=at.distance_to(u.p)
		if d<=reach:
			reach=d
			best=u
	return best

func _label(p,t,c):
	if floats.size()>=26:floats.pop_front()
	floats.append({"p":p,"text":t,"color":c,"time":1.})

func _heal(n):
	var before=g.s.hp
	g.s.hp=minf(g.maxhp(),before+n*(1.+g.classes.amount("heal")*.10))
	if g.s.hp>before:_label(g.a,"+%d"%int(g.s.hp-before),g.GREEN)

func potion():
	if pot_cd>0:return
	if g.s.pots<=0:
		g.toast("Keine Heiltränke mehr")
		return
	if g.s.hp>=g.maxhp() and g.s.mp>=g.maxmp():
		g.toast("Leben und Mana sind voll")
		return
	g.s.pots-=1
	pot_cd=1.
	_heal(ceilf(g.maxhp()*(.52+.10*g.classes.amount("potion"))))
	g.s.mp=minf(g.maxmp(),g.s.mp+25)
	g.pulse(g.a,g.GREEN,1.35)
	g.snd("loot")
	_trigger(7)
	g.save_game()

func dodge():
	if dashcd>0:return
	for job in jobs.duplicate():
		if job.kind=="melee810":
			jobs.erase(job)
			swing=0.
			swing_speed=1.
	g.route.clear()
	rollvec=g.hud.motion_vector().rotated(-g.yaw)
	if rollvec.length()<.1:rollvec=-g.face
	if rollvec.length()<.1:rollvec=Vector2.DOWN.rotated(-g.yaw)
	rollvec=rollvec.normalized()
	g.codex.event(5)
	dashcd=1.35-.20*g.classes.amount("dash")
	g.s.mp=minf(g.maxmp(),g.s.mp+3.*g.classes.amount("rollmana"))
	roll=.255
	g.pulse(g.a,g.ICE,.94,.24)
	g.snd("swipe")

func _trigger(i):
	if cd<=0. and g.s.build[2]==i and g.s.mp>=cost():auto=true

func _slash(p,dir,col):
	if arc_mesh==null:
		arc_mesh=ImmediateMesh.new()
		arc_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for j in 35:
			var progress=j/34.
			var angle=lerpf(-1.39,1.39,progress)
			var normal=Vector3(sin(angle),0,-cos(angle))
			var tip=normal*2.35+Vector3.UP*(.66-progress*1.04)
			arc_mesh.surface_set_color(Color(1.,1.,1.,sin(progress*PI)))
			arc_mesh.surface_add_vertex(tip)
			arc_mesh.surface_set_color(Color(1.,1.,1.,0.))
			arc_mesh.surface_add_vertex(tip-normal*sin(PI*progress)*.33)
		arc_mesh.surface_end()
	var arc=MeshInstance3D.new()
	arc.mesh=arc_mesh
	arc.material_override=g.solid(Color(col,.97))
	arc.material_override.vertex_color_use_as_albedo=true
	arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(arc)
	arc.position=g.v3(p,.97)
	arc.rotation.y=g.angle(dir)+.37
	arc.scale=Vector3(.57,1,.57)
	var tw=arc.create_tween().set_parallel(true)
	tw.tween_property(arc,"rotation:y",arc.rotation.y-.78,.20)
	tw.tween_property(arc,"scale",Vector3(1.12,.63,1.12),.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(arc.material_override,"albedo_color:a",0.,.16).set_delay(.05)
	tw.chain().tween_callback(arc.queue_free)

func attack():
	if blade_cd>0. or roll>0:return
	for job in jobs:
		if job.kind=="melee810":return
	var piece=g.inv.arsenal.current()
	if not piece.is_empty():
		ArsenalCombat.attack(self,piece)
		return
	var target=_nearest(g.a,3.55)
	if target!=null and target.p.distance_to(g.a)>.05:g.face=g.a.direction_to(target.p)
	blade_cd=(.31 if haste>0. else .46)*(1.-g.classes.amount("tempo")*.07)
	_begin_swing({},g.ICE)

func _begin_swing(piece:Dictionary,tint:Color):
	g.forge_style.start_draw()
	var kind=piece.get("kind",Motion.hand_weapon(g.hero))
	var cfg=Motion.profile(kind)
	var span=minf(cfg[0],maxf(.10,blade_cd*.945))
	swing=.30
	swing_speed=.30/span
	# Capture the weapon and aim, never the contacts. Menus pause the job.
	jobs.append({"kind":"melee810","wait":span*cfg[1],"contact":cfg[1],
		"item":g.s.worn.get("weapon",-1),"weapon":piece,"color":tint,
		"room":g.room,"face":g.face,"style":kind})

func _advance_swing(job,dt):
	if g.s.worn.get("weapon",-1)!=job.item or g.room!=job.room or roll>0. or g.s.hp<=0 or (g.room=="" and g.wild86.safe(g.a)) or (not job.weapon.is_empty() and g.s.tough.get(job.item,100)<=0):
		swing=0.
		swing_speed=1.
		jobs.erase(job)
		return
	job.wait-=dt
	if job.wait>0.:return
	jobs.erase(job)
	g.face=job.face
	# Snap the visible frame to contact even if a slow frame crosses it.
	g.hero.rotation.y=g.angle(job.face)
	g.hero.pose(0.,g.running,1.-job.contact)
	g.snd("swipe")
	if job.weapon.is_empty():_base_contact()
	else:ArsenalCombat._strike(self,job.weapon,job.color)

func _base_contact():
	var connected=false
	var crit=hits%3==2
	ArsenalCombat._sweep(g,2.67,1.53,g.GOLD if crit else g.ICE,false,Motion.hand_weapon(g.hero))
	for u in g.units:
		if not _hostile(u):continue
		var d=g.a.distance_to(u.p)
		if d>(3.7 if u.id=="titan" else 3.42 if u.id=="dragon" else 3.22 if u.id in MAJOR else 2.67):continue
		if d>.82 and g.face.dot(g.a.direction_to(u.p))<.04:continue
		if not ArsenalCombat._clear(g,g.a,u.p):continue
		_damage(u,_weapon_power(crit),g.GOLD if crit else Color.WHITE)
		_melee_feedback(u,g.GOLD if crit else g.ICE,not connected)
		if u.hp>0 and g.s.worn.get("weapon",-1)==g.inv.ritter+1 and g.s.tough.get(g.inv.ritter+1,100)>0:
			u.fire=3
			u.burn_cd=.65
		connected=true
	if connected:_weapon_contact()

func _melee_feedback(u,tint,first):
	if first:g.snd("tap")
	if u.hp<=0:return
	# Only the presentation recoils. No forced movement or stun.
	u.recoil810=.16
	u.recoil_dir810=g.a.direction_to(u.p)*(.048 if u.id in MAJOR else .145)
	if first and g.s.outdoor_detail and DisplayServer.get_name()!="headless":
		ArsenalCombat.sparks(g,u,tint)

func _recoil(u,dt):
	u.recoil810=maxf(0.,u.recoil810-dt)
	var k=u.recoil810/.16
	var bounce=sin(PI*pow(k,2.))*k
	var shift=u.recoil_dir810*bounce
	u.ob.position=g.v3(u.p,u.get("hop",0.))+Vector3(shift.x,.078*bounce,shift.y)
	if k<=0.:
		u.erase("recoil810")
		u.erase("recoil_dir810")

func _weapon_power(crit):
	return (18+3*(g.s.lv-1)+g.inv.bonus())*(1.6 if blessings>0 else 1.)*(1.55+g.classes.amount("critical")*.25 if crit else 1.)*(1.+g.classes.amount("blade")*.08)

# Once per successful strike or shot, including piercing and area attacks.
func _weapon_contact():
	g.codex.event(8)
	g.saga.hit()
	g.smith.on_hit()
	g.forge_style.contact()
	hits+=1
	if hits%8==0:g.inv.wear("weapon",1)
	blessings=maxi(0,blessings-1)
	g.s.mp=minf(g.maxmp(),g.s.mp+2.+g.classes.amount("thirst")*2.)
	if hits%3==0:_trigger(4)

# Only actual, registered animals may be killed by wilderness simulation.
# No calls to the player damage pipeline, even on the last point of life.
func wild_hurt(u,amount,cause="wildlife"):
	if cause not in ["creature","wildlife","environment"] or amount<=0:return false
	if g.room!="" or not u is Dictionary or u.get("hp",0)<=0 or not u.has("pack86"):return false
	if u.get("code","")!="" or g.wild86.safe(u.p) or u.has("lured"):return false
	if not u.has("fauna_id") or g.fauna.views.identity(u).is_empty():return false
	u.hp=maxi(0,u.hp-maxi(1,roundi(amount)))
	g.fauna.hurt(u,"environment" if cause=="environment" else "wildlife")
	if u.hp==0:_finish_down(u,"environment" if cause=="environment" else "wildlife")
	return true

func _damage(u,n,col,element=-1,periodic=false):
	if not _hostile(u):return
	if u.has("fauna_id"):n*=g.rivals813.incoming(u,element)
	n*=g.classes.damage_factor(u)
	if _rift(u,2):n*=1.5
	if u.fragile>0.:n*=1.25
	elif u.get("gift812","")=="Panzerhaut" and u.hp>u.maxhp*.5:n*=.80
	n*=g.academy.factor(u)*g.saga.factor(u)
	var dealt=maxi(1,roundi(n*(1.25 if g.s.rose==1 else 1.)))
	if g.academy.damage(u,dealt):return
	var before_hp=u.hp
	u.hp=maxi(0,u.hp-dealt)
	if u.has("fauna_id"):
		g.fauna.hurt(u)
		if u.hp>0:g.rivals813.wounded(u)
	if not periodic and "arts813" in g:g.arts813.strike(u,mini(dealt,before_hp),element)
	if u.id=="titan" and u.hp>0:
		for threshold in [.70,.35]:
			if before_hp>=u.maxhp*threshold and u.hp<u.maxhp*threshold:
				_cancel(u)
				u.recover=.35
				u.ice=0.
				u.rooted=0.
				u.turn=1 if threshold>.5 else 2
				g.pulse(u.p,Color("59e9ff"),7.,.7)
				g.toast("Der Titan erwacht! Verlass die roten Sternenkreise." if threshold>.5 else "Letzte Phase! Die Sterne fallen schneller.")
	if u.id=="dragon" and u.hp>0 and before_hp>=u.maxhp*.45 and u.hp<u.maxhp*.45:
		g.toast("Der Sternendrache holt tief Luft! Weiche den roten Kreisen aus.")
		g.pulse(u.p,Color("be73ff"),6.,.74)
		u.ice=0.
		u.rooted=0.
		u.turn=2
		u.recover=.02
	u.anger=true
	calm=0.
	_label(u.p,str(dealt),col)
	if u.hp>0:
		g.pulse(u.p,col,.39,.17,.61)
		return
	_finish_down(u,"player")

func _finish_down(u,cause):
	if u.hp>0 or u.get("resolved810",false):return
	u.resolved810=true
	_cancel(u)
	u.ob.visible=false
	u.anger=false
	u.dead=35.
	var simulated=false
	for field in ["test","test_feeding","sandbox","preview","free_feed","practice","training","simulation","test_feed","free_feeding"]:
		if u.get(field,false):simulated=true
	if simulated:
		if u.has("fauna_id"):g.fauna.release(u)
		return
	g.reward_depth+=1
	var linked=u.has("fauna_id")
	var report=g.fauna.begin_defeat(u,cause) if linked else {}
	g.wild86.down(u)
	var grant=cause in ["player","companion"]
	if linked:
		grant=grant and report.get("review",false) and report.get("base")==u.id and report.get("cause")==cause
		if grant and g.smith.forge!=null:
			# The two modules can advise on a material. Only inv.loot writes stock.
			var proposal=report.duplicate()
			proposal.merge({"individual_id":report.entity_id,"confirmed":true,"credited":true})
			var hint=g.smith.forge.on_defeat(proposal)
			if hint.get("ok",false):u.forge_material=hint.get("material","")
		var result=g.fauna.end_defeat(report,grant)
		grant=grant and result.get("recorded",false)
		if u.has("fauna_id"):g.fauna.release(u)
	if grant:
		if not linked and "frontier813" in g:g.frontier813.defeat(u)
		_reward(u)
	g.reward_depth-=1
	if g.reward_depth==0:g.save_game()

func _reward(u):
	g.pulse(u.p,g.GOLD,1.5,.44)
	var credit=u.id
	if u.has("species"):
		credit=g.packs87.credit(u.id)
		if credit!="":g.s[credit]+=1
		g.s.trophies[u.id]=g.s.trophies.get(u.id,0)+1
		if u.form!=u.id:g.s.trophies[u.form]=g.s.trophies.get(u.form,0)+1
		_label(u.p+Vector2(0,1.05),"+1 "+u.species[6],g.GREEN)
	elif u.id!="armor":g.s[u.id]+=1
	g.s.kill+=1
	g.academy.kill(u)
	g.legion.kill(u)
	g.saga.kill(u)
	g.codex.event(4)
	var xp=roundi(combat_stats[u.get("form",u.id)][5]*(1.+.32*u.depth))
	var coins=roundi(combat_stats[u.get("form",u.id)][6]*(1.+.24*u.depth))*(2 if greed>0 else 1)
	g.classes.kill_bonus()
	g.gain(xp,coins)
	g.inv.loot(u)
	g.packs87.reward(g,u)
	_label(u.p+Vector2(.23,-.8),"+%d EP · +%s"%[xp,Coins.short(coins)],g.GOLD)
	if u.id=="boss":
		g.track="portal"
		g.route.clear()
		g.toast("Risswächter besiegt! Der goldene Riss an der Brücke ist offen.")
		g.snd("level")
	else:
		g.snd("loot")
		if credit in ["slime","wolf"] and g.track==credit and g.s[credit]==3:
			g.track="mira"
			g.toast("Auftrag erfüllt · Hol deinen Lohn bei Mira ab.")
	_trigger(6)

func cast():
	if cd>0.:return
	if g.s.mp<cost():
		g.toast("Zu wenig Mana · %d benötigt"%cost())
		return
	auto=false
	var b=g.s.build.duplicate()
	g.s.mp-=cost()
	g.inv.use(b)
	g.quest.use_magic(b)
	g.lives.magic(b)
	g.contracts.use_magic()
	cd=[5.7,9.,6.8,7.3,7.5,6.,8.5,6.,5.8,7.2,8.2,6.6,7.8,8.2,7.1,8.6][b[0]]-(2. if b[2]==0 else 0.)
	cd*=1.-.08*g.classes.amount("echo")
	g.worldbook.craft.sigil(b)
	if g.classes.amount("castheal"):_heal(g.maxhp()*.04*g.classes.amount("castheal"))
	var t=_nearest(g.a,15.)
	var aim=g.face
	if t!=null and t.p.distance_to(g.a)>.05:aim=g.a.direction_to(t.p)
	g.face=aim
	var center=t.p if t!=null else g.a+aim*4.
	if b[0] in [0,1,3,11,12,15]:center=g.a
	if b[0]==6 and t==null:center=g.a
	var x=COLORS[b[1]]
	g.pulse(g.a,x,1.8,.4)
	g.snd("spell")
	match b[3]:
		0:jobs.append({"kind":"echo","wait":1.30,"build":b,"dir":aim,"p":center})
		1:shield=4.
		2:
			g.pulse(center,x,5.,.35)
			for u in g.units:
				if _hostile(u) and u.p.distance_to(center)<6.:
					for k in 6:_move(u,center,.43)
		4:haste=5.
		5:greed=5.
		6:jobs.append({"kind":"back","wait":3.,"p":g.a})
		7:_summon(b,6.)
		9:
			for i in 3:jobs.append({"kind":"heal","wait":.15+1.3*i})
		11:restore_mp=4.
		12:
			mirror=5.
			g.pulse(g.a,Color("facedf"),1.26,.42,.8)
		14:dashcd=0.
		15:
			blessings=3
			g.pulse(g.a,g.GOLD,1.6,.33,1.2)
	_release(b,center,aim)

func _release(b,center,dir):
	var col=COLORS[b[1]]
	var base=(34+g.s.lv*4+g.s.power*5)*g.inv.factor(b)*(1.+.08*g.classes.amount("sorcery"))
	match b[0]:
		0:
			_zone(g.a,4.,b,base)
			_slash(g.a,dir,col)
			_slash(g.a,-dir,col)
		1:_summon(b,8.)
		2:
			g.beam(g.a,center,col)
			for j in 9:
				var pos=center+Vector2.UP.rotated(j*2.4)*(.33*j)
				var v=MeshInstance3D.new()
				var tip=PrismMesh.new()
				tip.size=Vector3(.086,1.7,.105)
				tip.material=g.solid(col)
				v.mesh=tip
				g.world.add_child(v)
				v.position=g.v3(pos,5.+j*.3)
				var t=v.create_tween()
				t.tween_property(v,"position:y",.15,.22+j*.018)
				t.tween_callback(v.queue_free)
			jobs.append({"kind":"rain","wait":.32,"build":b,"p":center,"n":base*1.12})
		3:
			shield=4.
			_zone(g.a,4.5,b,base*.84)
			for u in g.units:
				if _hostile(u) and u.p.distance_to(g.a)<=4.5:
					var dest=u.p+g.a.direction_to(u.p)*3.
					for j in 5:_move(u,dest,.57)
		4:
			for i in range(-4,5):g.beam(g.a,g.a+dir.rotated(.16*i)*9.,col)
			for u in g.units:
				if _hostile(u) and u.p.distance_to(g.a)<9. and dir.dot(g.a.direction_to(u.p))>.74:_magic(u,b,base*1.35)
		5:
			var u=_nearest(center,2.)
			if u!=null and u.p.distance_to(g.a)<=16.:
				g.beam(g.a,u.p,col)
				u.rooted=1.5 if u.id in MAJOR else 3.
				_magic(u,b,base*1.36)
			else:g.pulse(center,col,1.4)
		6:
			_zone(center,3.65,b,base*.45)
			for i in range(1,5):
				jobs.append({"kind":"circle","wait":float(i),"build":b,"p":center,"n":base*.45})
		7:
			var past=[]
			var origin=g.a
			for i in 4:
				var enemy=_nearest(origin,15. if i==0 else 6.5,past)
				if enemy==null:break
				g.beam(origin,enemy.p,col)
				origin=enemy.p
				past.append(enemy)
				_magic(enemy,b,base*1.08)
			if past.is_empty():g.beam(g.a,g.a+dir*9.,col)

		8:_lance(g.a,g.a+dir*15.,b,base*1.6)
		9:
			var trap=_mark(center,2.4,col)
			jobs.append({"kind":"mine","wait":7.,"p":center,"build":b,"n":base*1.74,"marker":trap})
		10:
			var marker=_mark(center,4.4,col)
			var orb=MeshInstance3D.new()
			var meteor=SphereMesh.new()
			meteor.material=g.solid(col)
			meteor.radius=.73
			meteor.height=1.46
			meteor.radial_segments=12
			meteor.rings=6
			orb.mesh=meteor
			marker.add_child(orb)
			orb.position=Vector3(0.,8.,0.)
			jobs.append({"kind":"meteor","wait":1.2,"p":center,"build":b,"n":base*2.08,"marker":marker,"orb":orb})
		11:
			for i in 3:
				jobs.append({"kind":"spin","wait":.02+.66*i,"build":b,"n":base*.61})
		12:
			for i in 5:jobs.append({"kind":"dart","wait":.06+.45*i,"build":b,"n":base*.385})
		13:
			g.pulse(center,col,5.)
			for u in g.units:
				if _hostile(u) and u.p.distance_to(center)<5.:
					for k in 6:_move(u,center,.51)
					_magic(u,b,base*.71)
			jobs.append({"kind":"wave","wait":1.,"p":center,"build":b,"n":base*1.01})
		14:
			var tip=g.a+dir*12.
			_lance(g.a,tip,b,base*.96)
			_slash(tip,-dir,col)
			jobs.append({"kind":"return","wait":.84,"p":tip,"build":b,"n":base*.96})
		15:
			for i in 4:
				jobs.append({"kind":"trail","wait":.03+.7*i,"build":b,"n":base*.57})

func _mark(at,radius,col):
	var marker=_ring(col)
	# Scale the ring's mesh so a child meteor travels in world units.
	marker.mesh.outer_radius=radius
	marker.mesh.inner_radius=radius-.085
	marker.position=g.v3(at,.115)
	g.world.add_child(marker)
	g.actor_pool.append(marker)
	return marker

func _clear_mark(job):
	if job.has("marker") and is_instance_valid(job.marker):
		g.actor_pool.erase(job.marker)
		job.marker.queue_free()

func _lance(start,end,b,amount):
	var col=COLORS[b[1]]
	var wing=start.direction_to(end).orthogonal()*.22
	g.beam(start,end,col)
	g.beam(start+wing,end,col.lightened(.5))
	g.beam(start-wing,end,col.lightened(.5))
	g.pulse(end,col,1.1,.3)
	for u in g.units:
		if not _hostile(u):continue
		var point=Geometry2D.get_closest_point_to_segment(u.p,start,end)
		if u.p.distance_to(point)<1.17:_magic(u,b,amount)

func _zone(center,radius,b,amount):
	g.pulse(center,COLORS[b[1]],radius,.48)
	for u in g.units:
		if _hostile(u) and u.p.distance_to(center)<=radius:_magic(u,b,amount)

func _magic(u,b,n):
	if not _hostile(u):return
	var col=COLORS[b[1]]
	var before=u.hp
	if b[1]==13 and before<u.maxhp*.30:n*=2.
	if b[3]==8:n*=1.35
	if b[3]==10 and u.p.distance_to(g.a)>=7.:n*=1.50
	if b[3]==13 and u.id in MAJOR:n*=1.40
	_damage(u,n,col,b[1])
	if b[3]==3:g.s.mp=minf(g.maxmp(),g.s.mp+4)
	match b[1]:
		0:u.ice=.45 if u.id in MAJOR else 1.3
		1:
			u.fire=3
			u.burn_cd=.82
		2:_heal(8)
		3:
			var t=_nearest(u.p,5.,[u])
			if t!=null:
				g.beam(u.p,t.p,col)
				_damage(t,n*.52,col,3)
		4:hidden=maxf(hidden,.87)
		5:u.rooted=1.2 if u.id in MAJOR else 2.65
		6:u.slow=3.8
		7:_heal(ceili((before-u.hp)*.2))
		8:
			if u.venom<=0:u.venom_cd=.92
			u.venom=4
			u.toxic=mini(3,u.toxic+1)
		9:u.blinded=4.
		10:
			if u.id in MAJOR:u.ice=.28
			else:
				_cancel(u)
				u.recover=1.45
		11:
			var dest=u.p+g.a.direction_to(u.p)*(1. if u.id in MAJOR else 3.)
			for i in 6:_move(u,dest,.5)
		12:u.fragile=4.
		14:cd=maxf(0.,cd-.4)
		15:
			g.pulse(u.p,col,2.8,.29,.45)
			for other in g.units:
				if other!=u and _hostile(other) and u.p.distance_to(other.p)<=2.8:
					_damage(other,n*.30,col,15)

func _formation(side,rank):
	var at=g.face.orthogonal()*(side*1.36)+g.face*(.45-rank*1.42)
	return g.shift(g.a,at)

func _summon(b,life,side=0):
	life+=g.classes.amount("conjure")*2.
	if side==0:side=1 if spirits.size()%2==0 else -1
	var rank=0
	for other in spirits:
		if other.side==side:rank=maxi(rank,other.rank+1)
	var p=_formation(side,rank)
	var ob=g.make_actor("spirit",p,.98)
	ob.rotation.y=g.angle(g.face)
	spirits.append({"side":side,"rank":rank,"ob":ob,"p":p,"life":life,"build":b,"bite":.12})
	g.pulse(p,g.ICE,1.1)

func _pet(pet,dt):
	pet.life-=dt
	pet.bite-=dt
	if pet.life<=0.:
		g.pulse(pet.p,g.ICE,.8)
		g.actor_pool.erase(pet.ob)
		pet.ob.queue_free()
		spirits.erase(pet)
		return
	var prey=_nearest(g.a,14.)
	var pos
	if prey==null:pos=_formation(pet.side,pet.rank)
	else:
		var dir=g.a.direction_to(prey.p)
		if dir==Vector2.ZERO:dir=g.face
		pos=prey.p+dir.orthogonal()*pet.side*.79-dir*.28
	var dist=pet.p.distance_to(pos)
	var moving=dist>.28
	if moving:
		pet.ob.rotation.y=g.angle(pos-pet.p)
		pet.p=pet.p.move_toward(pos,dt*9.5)
	else:
		pet.ob.rotation.y=g.angle(g.face if prey==null else prey.p-pet.p)
	if prey!=null and pet.p.distance_to(prey.p)<=1.18 and pet.bite<=0.:
		pet.bite=1.35
		_magic(prey,pet.build,(9+g.s.lv*1.65+g.s.power*2.)*g.inv.factor(pet.build)*pet.get("amplify",1.+g.classes.amount("sorcery")*.08)*(1.+g.classes.amount("bite")*.18))
	pet.ob.position=g.v3(pet.p)
	pet.ob.pose(dt,moving,clampf((pet.bite-1.05)/.30,0.,1.))

func _delayed(job):
	match job.kind:
		"back":
			if g.passable(job.p):
				g.pulse(g.a,g.ICE,1.7)
				g.a=job.p
				g.route.clear()
				g.hero.position=g.v3(g.a)
				g.pulse(g.a,g.ICE,1.7)
		"echo":
			var t=_nearest(g.a,15.)
			var p=job.p if t==null else t.p
			var dir=job.dir if g.a.distance_to(p)<.1 else g.a.direction_to(p)
			_release(job.build,p,dir)
		"rain":_zone(job.p,3.3,job.build,job.n)
		"circle":_zone(job.p,job.get("radius",3.65),job.build,job.n)
		"heal":_heal(ceili(.05*g.maxhp()))
		"mine":
			_zone(job.p,3.1,job.build,job.n)
			_clear_mark(job)
		"meteor":
			_zone(job.p,job.get("radius",4.4),job.build,job.n)
			_clear_mark(job)
			for j in 8:g.beam(job.p,job.p+Vector2.UP.rotated(TAU*j/8)*4.4,COLORS[job.build[1]])
		"wave":_zone(job.p,5.,job.build,job.n)
		"return":_lance(job.p,g.a,job.build,job.n)
		"spin":
			_slash(g.a,g.face,COLORS[job.build[1]])
			_slash(g.a,-g.face,COLORS[job.build[1]])
			_zone(g.a,job.get("radius",3.5),job.build,job.n)
		"dart":
			var target=_nearest(g.a,15.)
			if target!=null:
				g.beam(g.a,target.p,COLORS[job.build[1]])
				_magic(target,job.build,job.n)
			else:g.pulse(g.a,COLORS[job.build[1]],1.7)
		"trail":
			var marker=_mark(g.a,2.75,COLORS[job.build[1]])
			jobs.append({"kind":"rune","wait":.37,"p":g.a,"build":job.build,"n":job.n,"marker":marker})
		"rune":
			_zone(job.p,2.75,job.build,job.n)
			_clear_mark(job)

func _move(u,to,step):
	var next=g.shift(u.p,u.p.direction_to(to)*minf(step,u.p.distance_to(to)))
	if g.room=="" and g.wild86.safe(next):return
	if _defender(u) and not g.wild86.FIELD.has_point(next):return
	u.p=next

func _ring(color):
	var ob=MeshInstance3D.new()
	var tor=TorusMesh.new()
	tor.outer_radius=1.
	tor.inner_radius=.937
	tor.rings=32
	tor.ring_segments=5
	tor.material=g.solid(color)
	ob.mesh=tor
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ob

func _danger_ring(u):
	var ring=_ring(DANGER)
	u.ob.add_child(ring)
	ring.top_level=true
	var fill=MeshInstance3D.new()
	var disc=CylinderMesh.new()
	disc.radial_segments=30
	disc.rings=1
	disc.height=.012
	disc.bottom_radius=1.
	disc.top_radius=1.
	disc.material=g.solid(Color(1.,.08,.04,.32))
	fill.mesh=disc
	fill.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.add_child(fill)
	return ring

func _show_warning(ring,point,r):
	ring.visible=true
	ring.global_transform=Transform3D(Basis.from_scale(Vector3(r,.5,r)),g.v3(point,.137))
	ring.get_child(0).scale=Vector3(.04,1.,.04)

# Fix the impact positions once, including the petals of the constellation.
# The same positions and radii govern every warning and its matching strike.
func _constellation(u):
	var phase=2 if u.hp<u.maxhp*.35 else (1 if u.hp<u.maxhp*.70 else 0)
	var dir=u.p.direction_to(g.a)
	if dir.length_squared()<.1:dir=Vector2.UP
	u.stars.clear()
	u.heavy=u.turn%3!=1 or g.a.distance_to(u.p)>4.
	if not u.heavy:
		# The close slam can be rolled through. Its petals leave gaps between them.
		u.r=4.25
		u.duration=.92
		if phase>=1:
			for i in 4:u.stars.append(u.p+dir.rotated(i*PI*.5+PI*.25)*6.)
	elif u.turn%3==2:
		# A wall perpendicular to the shot. Escape towards or away from the caster.
		u.aim=g.a
		u.r=2.65
		u.duration=1.27
		for side in [-1,1]:
			for i in range(1,2+phase):u.stars.append(u.aim+dir.orthogonal()*4.*side*i)
	else:
		# A burst surrounds the locked location. A timed dodge makes the center safe.
		u.aim=g.a
		u.r=2.45
		u.duration=1.4
		var amount=3+phase
		for i in amount:u.stars.append(u.aim+dir.rotated(TAU*i/amount+.45)*5.45)
	if phase==2:u.duration*=.95
	for j in u.stars.size():
		if j>=u.omens.size():u.omens.append(_danger_ring(u))
		_show_warning(u.omens[j],u.stars[j],2.08)

const BestiaryHits=preload("res://bestiary/hits.gd")

func _warn(u):
	u.turn+=1
	if u.has("species"):
		BestiaryHits.warn(self,u,"ring" if u.get("gift812","")=="Donnerhall" and u.turn%3==0 else u.species[4])
		return
	u.aim=u.p
	u.heavy=false
	u.r=combat_stats[u.get("form",u.id)][3]+.69
	u.duration=.57 if u.id in ["slime","goblin"] else .48
	match u.id:
		"titan":_constellation(u)
		"crossbow":
			# One aimed shot, locked to the telegraphed location.
			u.aim=g.a
			u.r=1.12
			u.duration=.79
		"boss","dragon":
			u.heavy=u.turn%3==0 or g.a.distance_to(u.p)>3.5
			if u.heavy:u.aim=g.a
			if u.id=="boss":
				u.r=3.25 if u.heavy else 3.9
				u.duration=1.03 if u.heavy else .75
			else:
				u.r=3.6 if u.heavy else 4.12
				u.duration=1.12 if u.heavy else .71
		"asgardfight":
			# Nachtsang is a sword. Asgard's ranged threat comes from his summons.
			u.heavy=u.turn%3==0
			u.r=4.25 if u.heavy else 3.19
			u.duration=.82 if u.heavy else .49
	if u.id in MAJOR and u.hp<u.maxhp*.45:u.duration*=.85
	u.wind=u.duration
	if u.heavy:_trigger(12)
	if u.warning==null:u.warning=_danger_ring(u)
	_show_warning(u.warning,u.aim,u.r)
	if u.aim!=u.p:g.beam(u.p,u.aim,DANGER)

func _cancel(u):
	u.wind=0.
	if u.has("species"):
		u.hop=0.
		u.ob.position=g.v3(u.p)
	if u.warning!=null:u.warning.visible=false
	for ring in u.omens:ring.visible=false

func _species_strike(u):
	if not _hostile(u) or not BestiaryHits.advance(g,u,1.):
		_cancel(u)
		u.recover=.52
		return
	_cancel(u)
	var rage=u.id in MAJOR and u.hp<u.maxhp*.45
	u.recover=(.69 if rage else .99)*(1.-u.depth*.045)
	u.strike=.32
	BestiaryHits.impact(self,u)
	if BestiaryHits.contains(u,g.a):_deliver(u)
	# Kein Nachschlag nach einem Sieg, einem Tod durch Spiegel oder bei Abbruch.
	if not u.anger or not _hostile(u) or u.repeat_move:return
	if u.move_name=="twin":
		BestiaryHits.warn(self,u,"twin",true)
	elif rage and u.turn%3==0:
		BestiaryHits.warn(self,u,"bolt",true)

func _strike(u):
	if u.has("species"):
		_species_strike(u)
		return
	_cancel(u)
	if not _hostile(u):return
	var rage=u.id in MAJOR and u.hp<u.maxhp*.45
	u.recover=.69 if rage else .99
	if u.id in ["crossbow","slime","goblin"]:u.recover=1.38
	if u.id=="titan":
		u.recover=.61 if rage else .84
		for p in u.stars:
			g.pulse(p,DANGER,2.08,.28)
			g.beam(u.p,p,Color("80eaff"))
		g.pulse(u.aim,g.GOLD,u.r,.51,.59)
	u.recover*=1.-u.depth*.045
	u.strike=.32
	g.pulse(u.aim,DANGER,u.r,.23)
	if u.id=="crossbow":
		g.beam(u.p,u.aim,Color("ffdc91"))
	elif u.id=="asgardfight":
		var dir=Vector2.UP.rotated(-u.ob.rotation.y)
		_slash(u.p,dir,Color("f490bd"))
		if u.heavy:_slash(u.p,-dir,Color("cd88ff"))
	elif u.heavy:
		if u.id=="dragon":
			var axis=u.p.direction_to(u.aim)
			for k in range(-2,3):
				g.beam(u.p,u.aim+axis.orthogonal()*(.52*k),Color("ffac40"))
			g.pulse(u.aim,Color("ffce56"),u.r*.8,.34,.54)
		for j in 7:g.beam(u.aim,u.aim+Vector2.UP.rotated(TAU*j/7)*u.r,Color("ff9f55"))
	var hit=g.a.distance_to(u.aim)<=u.r
	if not hit and u.id=="titan":
		for p in u.stars:
			if p.distance_to(g.a)<=2.08:
				hit=true
				break
	if not hit:return
	_deliver(u)

func _deliver(u):
	if roll>0.:
		_trigger(8)
		return
	if hidden>0. or hurts>.17:return
	var hurt=combat_stats[u.get("form",u.id)][4]*(1.32 if u.heavy else 1.)*(.5 if shield>0. else 1.)*g.inv.defense()
	hurt*=Threat.factor(u)*(1.+.18*u.depth)*g.classes.protection(u.heavy)
	if u.has("fauna_id"):hurt*=g.fauna.power(u)
	cd=maxf(0.,cd-g.classes.amount("counter")*.45)
	if u.blinded>0.:hurt*=.65
	if "arts813" in g:
		hurt=g.arts813.reduce(hurt)
		if hurt<=0.:return
	if _rift(u,1):hurt*=.5
	if u.has("species"):
		if u.move_name=="twin":hurt*=.65
		if u.move_name=="drain":
			var gain=mini(u.maxhp-u.hp,roundi(minf(g.s.hp,roundi(hurt))*.5))
			if gain>0:
				u.hp+=gain
				if u.has("fauna_id"):g.fauna.hurt(u,"heal")
				g.beam(g.a,u.p,g.GREEN)
				_label(u.p,"+%d"%gain,g.GREEN)
	if u.get("gift812","")=="Blutdurst":
		var heal=mini(u.maxhp-u.hp,roundi(minf(g.s.hp,roundi(hurt))*.30))
		if heal>0:
			u.hp+=heal
			if u.has("fauna_id"):g.fauna.hurt(u,"heal")
			g.beam(g.a,u.p,g.GREEN)
			_label(u.p,"+%d"%heal,g.GREEN)
	hurts=.35
	if u.id=="slime":g.saga.poison()
	g.s.hp-=roundi(hurt)
	g.codex.event(3)
	blows_taken+=1
	g.inv.wear("armor",1)
	if blows_taken%3==0:
		var pieces=["boots","legs","head","offhand","gloves","shoulder","belt","cloak","shirt"]
		g.inv.wear(pieces[(blows_taken/3-1)%pieces.size()],1)
	g.snd("hurt")
	_label(g.a,"−%d"%roundi(hurt),g.RED)
	# Keep walking past glancing hits on the guided approach. Damage, aggro,
	# durability, rescue and manual cancellation stay in the normal combat system.
	if not "ost" in g or not (g.ost.requested or g.ost.heading_home) or g.s.hp<=g.maxhp()*.35:
		g.route.clear()
	if g.s.hp<=0:
		fatal_serial+=1
		var rescued=g.smith.rescue("hero/%d/%d/%d"%[g.s.day,blows_taken,fatal_serial])
		if not rescued and "guild813" in g and g.guild813.rescue():return
		g.fauna.player_down(u,rescued)
		if rescued:
			g.pulse(g.a,g.GOLD,2.,.66)
			g.toast("Phönixamulett   ·   Ein Viertel deiner Lebenskraft kehrt zurück.")
			return
		_revive()
		return
	if mirror>0.:
		g.beam(g.a,u.p,Color("facedf"))
		_damage(u,roundi(hurt),Color("facedf"))
	_trigger(1)
	if g.s.hp<.35*g.maxhp():_trigger(5)

func _restore(u):
	u.erase("resolved810")
	u.erase("recoil810")
	u.erase("recoil_dir810")
	_cancel(u)
	u.p=u.home
	u.hp=u.maxhp
	if u.has("fauna_id"):g.fauna.hurt(u,"heal")
	u.ob.position=g.v3(u.home)
	u.ob.rotation.y=PI
	u.ob.visible=true
	u.anger=false
	u.turn=0
	u.recover=.30
	u.fire=0
	u.toxic=0
	u.venom=0
	u.fragile=0.
	u.blinded=0.
	u.dead=0.
	u.slow=0.
	u.ice=0.
	u.rooted=0.
	u.strike=0.

func _revive():
	g.codex.clear()
	g.codex.bind()
	link_time=0.
	link_source=-1
	art_cd=[0.,0.]
	for u in g.units:
		if u.hp>0:_restore(u)
	for pet in spirits:
		g.actor_pool.erase(pet.ob)
		pet.ob.queue_free()
	spirits.clear()
	for job in jobs:_clear_mark(job)
	jobs.clear()
	floats.clear()
	restore_mp=0.
	mirror=0.
	blessings=0
	run_length=0.
	melee_time=0.
	last_position=null
	g.a=g.START if g.room=="" else g.indoor.entry
	g.dog=g.freepoint(g.a+Vector2(1,.6))
	g.hero.position=g.v3(g.a)
	g.theo.position=g.v3(g.dog)
	g.s.hp=g.maxhp()
	g.s.mp=g.maxmp()
	g.face=Vector2.UP
	g.yaw=0.
	g.hero.rotation.y=0.
	g.route.clear()
	auto=false
	nearby=false
	roll=0.
	swing=0.
	cd=0.
	dashcd=0.
	hurts=0.
	hidden=0.
	shield=0.
	greed=0.
	haste=0.
	g.update_cam(.15,true)
	g.pulse(g.a,g.GREEN,2.,.8)
	g.toast("Theo hat dich zurückgebracht. Du hast nichts verloren." if g.s.theo_found else "Deine Gildenkarte leuchtet. Du erwachst in Sicherheit.")
	g.save_game()

func _ai(u,dt):
	if u.hp<=0:
		if u.id in ["boss","titan"] or u.code!="" or u.has("pack86") or u.has("lured"):return
		u.dead-=dt
		if u.dead<=0 and g.a.distance_to(u.home)>4.:_restore(u)
		elif u.dead<0.:u.dead=.25
		return
	var stats=combat_stats[u.get("form",u.id)]
	var d=g.a.distance_to(u.p)
	if not _hostile(u):
		if u.anger or u.wind>0 or u.p!=u.home:_restore(u)
		if d<20.:u.ob.pose(dt,false,0.)
		return
	if d>26. and not u.anger and u.p==u.home and u.hp==u.maxhp:return
	if u.fire>0:
		u.burn_cd-=dt
		if u.burn_cd<=0.:
			u.fire-=1
			u.burn_cd=.92
			_damage(u,6+g.s.lv,Color("ff8c35"),1,true)
			if u.hp<=0:return
	if u.venom>0:
		u.venom_cd-=dt
		if u.venom_cd<=0.:
			u.venom-=1
			u.venom_cd+=1.
			_damage(u,(4+g.s.lv*.55)*u.toxic,COLORS[8],8,true)
			if u.venom==0:u.toxic=0
			if u.hp<=0:return
	u.blinded=maxf(0.,u.blinded-dt)
	u.fragile=maxf(0.,u.fragile-dt)
	if d<stats[2] and u.home.distance_to(g.a)<=stats[2]+9.:u.anger=true
	var moved=false
	u.strike=maxf(0.,u.strike-dt)
	var thaw=dt*2. if u.get("gift812","")=="Frostherz" else dt
	u.slow=maxf(0.,u.slow-thaw)
	u.rooted=maxf(0.,u.rooted-dt)
	u.ice=maxf(0.,u.ice-thaw)
	if u.get("dummy",false):return
	if u.anger and (u.home.distance_to(g.a)>stats[2]+9. or d>21.):
		_cancel(u)
		u.anger=false
	if u.ice>0.:
		u.ob.pose(dt*.12,false,0.)
		return
	var step=dt*(.53 if u.slow>0. else 1.)
	u.recover=maxf(0.,u.recover-step)
	if u.has("fauna_id") and g.fauna.evade(u):
		if u.wind>0.:_cancel(u)
		u.anger=false
	if u.anger:
		calm=0.
		if u.wind>0.:
			u.wind-=step
			var fraction=clampf(1.-u.wind/u.duration,.05,1.)
			if u.has("species"):
				var before=u.p
				if not BestiaryHits.advance(g,u,fraction):
					_cancel(u)
					u.recover=.52
				elif u.wind<=0.:_strike(u)
				moved=before!=u.p
			else:
				u.warning.get_child(0).scale=Vector3(fraction,1.,fraction)
				for ring in u.omens:
					if ring.visible:ring.get_child(0).scale=Vector3(fraction,1.,fraction)
				if u.wind<=0.:_strike(u)
		else:
			if d>.06:u.ob.rotation.y=lerp_angle(u.ob.rotation.y,g.angle(g.a-u.p),1-exp(-11*dt))
			if u.recover<=0. and (d<=stats[3] or (u.id in ["boss","dragon","titan"] and d<(17. if u.id=="titan" else 14.) and d>6.)):
				_warn(u)
			elif d>stats[3] and u.rooted<=0. and u.strike<.20:
				var previous=u.p
				_move(u,g.a,stats[1]*(1.+.043*u.depth)*step*(1.25 if u.get("gift812","")=="Windschritt" else 1.))
				moved=u.p!=previous
	elif u.has("fauna_id") and g.fauna.roaming(u):return
	elif u.p.distance_to(u.home)>.1:
		u.ob.rotation.y=g.angle(u.home-u.p)
		_move(u,u.home,stats[1]*dt)
		moved=true
	elif u.hp<u.maxhp:
		_restore(u)
	u.ob.position=g.v3(u.p)
	if u.has("species"):u.ob.position.y+=u.get("hop",0.)
	u.ob.pose(dt,moved,clampf(u.strike/.32,0.,1.))

func tick(dt):
	g.classes.recharge_arts(dt,self)
	cd=maxf(0.,cd-dt)
	dashcd=maxf(0.,dashcd-dt)
	blade_cd=maxf(0.,blade_cd-dt)
	pot_cd=maxf(0.,pot_cd-dt)
	mirror=maxf(0.,mirror-dt)
	if restore_mp>0.:
		g.s.mp=minf(g.maxmp(),g.s.mp+minf(restore_mp,dt)*6.)
		restore_mp=maxf(0.,restore_mp-dt)
	haste=maxf(0.,haste-dt)
	hurts=maxf(0.,hurts-dt)
	hidden=maxf(0.,hidden-dt)
	shield=maxf(0.,shield-dt)
	greed=maxf(0.,greed-dt)
	swing=maxf(0.,swing-dt*swing_speed)
	if swing<=0.:swing_speed=1.
	calm+=dt
	if roll>0.:
		roll=maxf(0.,roll-dt)
		if roll==0.:_trigger(3)
	g.s.mp=minf(g.maxmp(),g.s.mp+dt*((6. if calm>4. else 3.5)+.8*g.classes.amount("focus")))
	for i in range(floats.size()-1,-1,-1):
		floats[i].time-=dt
		if floats[i].time<=0.:floats.remove_at(i)
	for job in jobs.duplicate():
		if job.kind=="melee810":
			_advance_swing(job,dt)
			continue
		if job.kind=="arsenal_shot":
			if ArsenalCombat.advance(self,job,dt):
				jobs.erase(job)
				_clear_mark(job)
			continue
		job.wait-=dt
		if job.kind=="mine" and job.wait<6.65 and _nearest(job.p,2.4)!=null:job.wait=0.
		if job.kind=="meteor":job.orb.position.y=.12+8.*(1.-pow(1.-maxf(0.,job.wait)/1.2,2))
		if job.wait<=0.:
			jobs.erase(job)
			_delayed(job)
	for pet in spirits.duplicate():_pet(pet,dt)
	var enemy=false
	var crowd=0
	var melee=false
	for u in g.units:
		_ai(u,dt)
		if u.has("recoil810") and u.hp>0:_recoil(u,dt)
		if not _hostile(u):continue
		var d=g.a.distance_to(u.p)
		if d<=8.:
			enemy=true
			if u.hp<u.maxhp*.3:_trigger(11)
			if d<=7.:crowd+=1
			if d<=4.:melee=true
		elif d>=9. and d<=15.:_trigger(10)
	if crowd>=3:_trigger(9)
	if enemy and g.s.mp>=g.maxmp():_trigger(13)
	if enemy and last_position!=null and g.s.build[2]==14:
		run_length+=minf(g.a.distance_to(last_position),dt*16.)
		if run_length>=12.:
			_trigger(14)
			run_length-=12.
	else:run_length=0.
	last_position=g.a
	if melee and g.s.build[2]==15:
		melee_time+=dt
		if melee_time>=7.:
			_trigger(15)
			melee_time-=7.
	else:melee_time=0.
	if g.s.theo_found and enemy and not nearby and g.s.build[2]==2:
		g.snd("bark")
		_trigger(2)
	nearby=enemy
	if auto and roll<=0.:
		auto=false
		if cd<=0. and g.s.mp>=cost():cast()
	if calm>6.:g.s.hp=minf(g.maxhp(),g.s.hp+dt*g.maxhp()*.04)
	if shield>0. and shield_ob==null:
		shield_ob=_ring(g.ICE)
		g.hero.add_child(shield_ob)
	if shield_ob!=null:
		shield_ob.visible=shield>0.
		shield_ob.position.y=.66+.25*sin(g.age*5.)
