extends RefCounted
## Each pact binds an elemental signature, a creature and a behaviour.
## All damage and kill credit flow through the normal battle engine.
const Book=preload("res://pact_book.gd")
const Fight=preload("res://fight.gd")
const Body=preload("res://pact_body.gd")
const Fx=preload("res://pact_fx.gd")
const LIMIT=12
const ELEMENT=["Frost","Feuer","Heilung","Blitz","Schatten","Dornen","Zeit","Blut","Gift","Licht","Stein","Wind","Kristall","Leere","Äther","Funken"]
# Fragments from the margin of each master's page.
const TALES=[
	"Neun Leben, neun offene Tore.",
	"Sie grub das erste Flussbett.",
	"Beide trugen einst denselben Namen.",
	"Jedes Licht sucht eine Tür.",
	"Vor dem Krieg war er ein Leuchtturm.",
	"Ihr erster Kuss weckte den Wald.",
	"Sein Schatten fraß einst die Sonne.",
	"Kein Stein trägt ihre Namen.",
	"Sie zählt auch die Vergessenen.",
	"Wo er ruht, wächst blauer Schimmel.",
	"Sein Nest liegt unter dem ersten Eis.",
	"Er träumt vom Meer, das hier lag.",
	"Er trinkt aus vergessenen Eiden.",
	"Er kennt den Heimweg der Toten."]
const DURATION=[14.,13.,15.,12.,16.,14.,0.,0.,0.,0.,8.,9.,18.,20.,24.]
const COST=[13,14,16,15,17,18,0,0,0,0,8,10,26,29,34]
const CD=[10.,10.,12.,9.,13.,12.,0.,0.,0.,0.,14.,15.,23.,26.,31.]
const SPECIAL={
	"Donnerwolf":["Donnerwolf","wolf","chain",3,1],
	"Knochenfeuerkrieger":["Knochenfeuerkrieger","knight","burn",1,1],
	"Schattengarde":["Schattengarde","reaper","flank",4,3],
	"Junger Drache":["Junger Drache","dragon","fan",1,1]}
# Role label, rules, attack interval, engagement range, power per contact
const BEHAVIOR={
	"flank":["Zange","Umstellt ein Ziel. Weitere Angreifer am selben Ziel verstärken den Biss.",1.55,1.35,.95],
	"ram":["Ansturm","Stürmt vor und stößt normale Feinde zurück. Bosse werden kurz verlangsamt.",2.45,1.5,1.68],
	"well":["Quelle","Angriffe heilen dich. Unter halbem Leben verdoppelt sich die Heilung.",2.6,6.,.89],
	"dive":["Sturzflug","Wechselt nach jedem Angriff das Ziel, falls möglich. Der erste Treffer ist doppelt stark.",1.9,1.7,1.2],
	"hunt":["Treibjagd","Sucht den schwächsten Gegner. Unter 30 % Leben verdoppelt sich der Schaden.",1.6,1.45,1.13],
	"guard":["Schildwacht","Hält sich bei dir. Jeder zweite Treffer gewährt dir 1,6 s halben Schaden.",1.95,4.,1.16],
	"strike":["Gegenschlag","Eilt sofort zum Feind. Der erste Schlag trifft auch ein Gebiet von 3 m.",1.45,1.7,1.16],
	"rescue":["Beistand","Heilt dich beim Erscheinen um 9 % und blendet Gegner bei jedem Treffer.",2.15,7.,.99],
	"storm":["Unwetter","Ruft alle 3 s einen Einschlag auf ein Ziel und seine Nachbarn in 3,5 m.",3.,9.,1.38],
	"feast":["Ernte","Jagt angeschlagene Feinde. Für einen tödlichen Treffer bekommst du 6 % Leben und 4 Mana.",1.56,1.45,1.24],
	"gate":["Sternentor","Zieht nahe Gegner zum Ziel und trifft sie. Jeder dritte Impuls reicht 5 m weit.",2.65,8.,1.40],
	"burn":["Brandmal","Legt zusätzlich zum Element eine Brandspur auf das Ziel. Brennende Ziele erleiden 50 % mehr.",2.2,5.6,1.14],
	"tide":["Gezeiten","Erste Welle zieht Gegner heran, zweite stößt sie fort. Jede trifft in 3 m.",2.33,5.5,.9],
	"rain":["Geschosse","Schießt auf drei Feinde. Ein einzelnes Ziel erhält stattdessen einen stärkeren Treffer.",2.37,10.,.79],
	"fan":["Fächer","Greift mit einem breiten Fächer an. Nahe Gegner erleiden mehr Schaden.",2.18,7.,1.06],
	"pin":["Fessel","Bindet Gegner und verwundet bereits festgesetzte Ziele doppelt so stark.",2.05,5.,.97],
	"nova":["Explosion","Jede dritte Attacke löst zusätzlich eine mächtige Explosion im Umkreis von 5 m aus.",1.67,5.2,1.13],
	"mark":["Mal","Markiert den stärksten Gegner. Gegen das Mal wirken alle Angriffe 25 % stärker.",2.17,8.,1.32],
	"copy":["Widerhall","Jeder zweite Angriff wiederholt den eigenen Treffer mit dem Element deiner Q-Kunst.",2.,6.4,1.07],
	"sap":["Entzug","Zapft ein Ziel an und gewinnt dir bei jedem Treffer 3 Mana zurück.",1.85,3.8,.99],
	"order":["Befehl","Verstärkt bei jedem Treffer alle anderen Paktangriffe 2 s lang um 25 %.",1.85,5.4,1.29],
	"chain":["Kette","Springt über bis zu vier Feinde im Abstand von höchstens 5 m. Die Kraft sinkt je Sprung.",2.22,7.,1.2],
	"song":["Lied","Verleiht dir alle zwei Angriffe 1,8 s Hast und macht die Rolle sofort bereit.",2.1,7.3,1.03],
	"lance":["Durchstoß","Ein Speer durchdringt alle Feinde in einer 11 m langen Linie.",2.2,9.,1.56],
	"duel":["Duell","Fordert den größten Gegner heraus. Jeder Folgeschlag wird bis zu 80 % stärker.",1.93,1.53,1.45],
	"swarm":["Schwarm","Verteilt sich auf Gegner. Nach jedem dritten Stich folgen zwei schnelle Angriffe.",1.59,1.31,.84],
	"shell":["Schutzhülle","Gewährt dir bei einem Treffer 0,9 s halben Schaden.",4.,7.,.63],
	"thorn":["Dornenhaut","Ein Treffer lässt dich 1,2 s lang Schaden zurückwerfen.",4.2,7.,.59],
	"blink":["Flimmern","Eine Attacke verbirgt dich kurz vor deinen Gegnern.",4.4,7.,.6],
	"wind":["Rückenwind","Verleiht dir mit jedem Treffer 1,6 s Hast.",4.,7.,.6],
	"ember":["Glut","Setzt getroffene Gegner zusätzlich für drei Brennschübe in Brand.",4.9,7.,.67],
	"mind":["Geisteskraft","Treffer erstatten dir 4 Mana.",4.,7.,.72],
	"spring":["Quellwasser","Treffer heilen dich um 3 % deiner maximalen Lebenspunkte.",4.4,7.,.58],
	"greed":["Goldsuche","Ein Treffer bringt dir 2 s lang doppeltes Kupfer bei Siegen.",5.,7.,.74],
	"mirror":["Spiegelglas","Macht das Ziel kurz für alle Angriffe 25 % verwundbarer.",4.5,7.,.64],
	"guide":["Leitstern","Ein Treffer blendet. Das Ziel verursacht 2,5 s lang 35 % weniger Schaden.",4.,7.,.61],
	"rewind":["Zeitgeschenk","Jeder Treffer verkürzt die Abklingzeit der Q-Kunst um 1,2 s.",4.2,7.,.67],
	"forge":["Klingenweihe","Ein Treffer segnet deinen nächsten Waffenhieb für 60 % mehr Schaden.",4.3,7.,.63],
	"thirst":["Blutdurst","Treffer gegen verwundete Gegner heilen dich um 6 % deiner Lebenspunkte.",5.,7.,.75]
}
var g
var pack=[]
var _familiars=[]
var _next=0
var _march=0.
var _scan=0.
var _targets=[]
var _history_clock=0.
var _thread=null
var _tied=0.
var _charge=1.
var _spark={}
var _phase=0.
var _fx=[]
var _leash_bodies=[]
var _built={}
func rows(c,j):
	if c not in [1,5] or j<0 or j>6:return []
	var index=j+(7 if c==5 else 0)
	if _built.has(index):return _built[index]
	var out=[]
	for k in 15:
		var template=Book.ROLES[index][k]
		var role=BEHAVIOR[template[2]]
		var info
		if k in [6,7,8,9]:
			info="Vertrauter · %s. "%ELEMENT[template[3]]
		else:
			info="%d × %s · %d s. "%[template[4],ELEMENT[template[3]],int(DURATION[k])]
		info+=role[1]
		if k==14:info+=" "+TALES[index]
		out.append({"name":template[0],"desc":info,"tag":role[0],"element":template[3],"mp":COST[k],"cd":CD[k],"count":template[4]})
	_built[index]=out
	return out

func _data(id):
	if id<0:return SPECIAL[SPECIAL.keys()[-id-1]]
	return Book.ROLES[int(id/15)%7+(7 if id>=525 else 0)][id%15]

func cast(c,j,k,lv,mods):
	if c not in [1,5] or j<0 or j>=7 or k<0 or k>=15 or k in [6,7,8,9]:return false
	var id=c*105+j*15+k
	return _call(id,lv,mods)

func special(key,power=1.):
	if not SPECIAL.has(key):return false
	return _call(-1-SPECIAL.keys().find(key),1,{"power":power})

func _call(id,lv,mods):
	if not is_instance_valid(g.world):return false
	var tpl=_data(id)
	g.legion.summoned(id)
	var count=clampi(tpl[4]+int(mods.get("extra",0)),1,9)
	var k=id%15 if id>=0 else 13
	var left=0
	for m in pack:
		if not m.aura:left+=1
	for m in pack.duplicate():
		if left+count<=LIMIT:break
		if not m.aura:
			left-=1
			_release(m,false)
	var col=g.codex.evo.tint(mods.aspect) if mods.has("aspect") else g.battle.COLORS[tpl[3]]
	g.pulse(g.a,col,1.75,.48)
	if tpl[2]=="rescue":g.battle._heal(g.maxhp()*.09*mods.get("heal",1.))
	for q in count:
		var pet=_spawn(id,lv,mods,false)
		pet.delay=.16+.11*q
		pet.charge=DURATION[k]*mods.get("duration",1.)+g.classes.amount("conjure")*2.
		pet.life=pet.charge
		pet.followers=count
		pet.order=q
		pet.p=_at_rest(pet)
		if tpl[2]=="strike":
			var u=g.battle._nearest(g.a,15.)
			if u!=null:pet.p=g.shift(u.p,Vector2.UP.rotated(q*TAU/count)*1.13)
		pet.ob.position=g.v3(pet.p)
		g.pulse(pet.p,col,.66,.33)
		_trail(g.a,pet.p,col,2)
	return true

func redress(id):
	var skin=g.legion.skin(id)
	for pet in pack:
		if pet.id!=id or not is_instance_valid(pet.ob):continue
		var old=pet.ob
		var body=Body.new()
		g.world.add_child(body)
		body.create(_data(id)[1],id,Color(pet.color,.24),pet.tier,pet.aura,g.soft_shadow,skin[0],skin[1],pet.mods.get("aspect",0))
		body.rotation=old.rotation
		body.position=old.position
		body.animate(0.,false,0.,.5,1.)
		pet.ob=body
		old.visible=false
		old.queue_free()
func _spawn(id,lv,mods,aura):
	if aura:g.legion.summoned(id)
	var tpl=_data(id)
	var key=tpl[2]
	var role=BEHAVIOR[key]
	if id in [-1,-2]:
		role=role.duplicate()
		role[3]=1.41 if id==-1 else 1.77
	var k=id%15 if id>=0 else 13
	var tier=3 if k==14 else (2 if k>=12 else (1 if k>=10 else 0))
	var col=g.codex.evo.tint(mods.aspect) if mods.has("aspect") else g.battle.COLORS[tpl[3]]
	var ob=Body.new()
	g.world.add_child(ob)
	var skin=g.legion.skin(id)
	ob.create(tpl[1],id,Color(col,.24),tier,aura,g.soft_shadow,skin[0],skin[1],mods.get("aspect",0))
	ob.rotation.y=g.angle(g.face)
	ob.position=g.v3(g.a)
	var x=0
	while true:
		var occupied=false
		for other in pack:
			if other.aura==aura and other.slot==x:occupied=true
		if not occupied:break
		x+=1
	_next+=1
	var m={"id":id,"ob":ob,"p":g.a,"life":0.,"charge":0.,"aura":aura,"key":key,"slot":x,"serial":_next,
		"level":lv,"mods":mods.duplicate(),"role":role,"tier":tier,"element":tpl[3],"color":col,"anim":0.,"delay":.17+x*.13,
		"target":null,"rethink":0.,"last":null,"hits":0,"streak":0,"followers":1,"order":0,
		"path":[],"retreat":[],"base":1.,"age":0.,"burst":0}
	pack.append(m)
	return m

func _release(m,fx=true):
	if is_instance_valid(m.ob):
		if fx and is_instance_valid(g.world):g.pulse(m.p,m.color,.59,.22)
		m.ob.hide()
		m.ob.queue_free()
	pack.erase(m)

func clear():
	for m in pack.duplicate():_release(m,false)
	pack.clear()
	for ob in _fx:
		if is_instance_valid(ob):ob.queue_free()
	_fx.clear()
	_unlink()
	_march=0.
	_scan=0.
	_history_clock=0.
	_phase=0.
	_targets.clear()

func passives(ids):
	var keep=[]
	for id in ids:
		if id is int and int(id/105) in [1,5] and id%15 in [6,7,8,9] and id not in keep:keep.append(id)
	_familiars=keep
	for m in pack.duplicate():
		if not m.aura:continue
		if not keep.has(m.id):
			_release(m,false)
			continue
		m.level=g.codex.level(m.id)
		m.mods=g.codex.mods(m.id)

func _call_familiars():
	for id in _familiars:
		var exists=false
		for m in pack:
			if m.aura and m.id==id:
				exists=true
				break
		if exists:continue
		var m=_spawn(id,g.codex.level(id),g.codex.mods(id),true)
		m.p=_at_rest(m)
		m.ob.position=g.v3(m.p)

func _at_rest(m):
	var slot=m.slot
	var side=1 if slot%2==0 else -1
	var rank=int(slot/2)
	var across=g.face.orthogonal()
	if m.aura:
		return g.shift(g.a,across*side*(.91+.48*rank)-g.face*(.65+.37*rank))
	# Keep the central corridor of the chase camera clear, and leave the
	# innermost step to wolves summoned via the existing Q spell.
	var step=1 if not g.battle.spirits.is_empty() else 0
	var spread=float((rank+step)%3)
	var back=int((rank+step)/3)
	var lateral=(1.49+spread*1.36-back*.49)*side
	var depth=.56+spread*.22+back*1.90
	if m.ob.form_id in Body.FLIGHT:
		lateral*=.78
		depth-=1.36
	var offset=across*lateral+g.face*depth
	if g.passable(g.a+offset):return g.a+offset
	# When standing beside a wall or bench, fold this pair into a file.
	var folded=across*(.74+.18*(rank%2))*side+g.face*(.41+rank*.91)
	if g.passable(g.a+folded):return g.a+folded
	if g.passable(g.a-folded):return g.a-folded
	return g.shift(g.a,offset*.59)

func _scan_foes():
	_targets.clear()
	for u in g.units:
		if g.battle._hostile(u) and u.p.distance_squared_to(g.a)<=26.*26.:_targets.append(u)

func _pick(m):
	var best=null
	var score=INF
	var z=clampf(float(m.mods.get("range",1.)),.7,1.75)
	var span=(10. if m.aura else 14.)*z
	for u in _targets:
		if not g.battle._hostile(u):continue
		var d=u.p.distance_to(g.a)
		if d>span:continue
		var weight=d
		if m.aura or m.key=="guard":
			weight=m.p.distance_to(u.p)
		elif m.key not in ["flank","hunt","feast","mark","duel","dive","swarm"]:
			# A pair stays on its target. The next pair fans out when
			# another foe stands alongside it, especially in the arena.
			var focus=0
			for member in pack:
				if member!=m and member.target==u:focus+=1
			weight+=floori(focus*.5)*3.1
			if u==m.target:weight-=1.77
		match m.key:
			"hunt","feast":weight=100.*u.hp/maxf(u.maxhp,1.)+d*.1
			"mark","duel":weight=-u.maxhp+.04*d
			"dive":weight=d+(45 if u==m.last else 0)
			"swarm":
				for actor in pack:
					if actor!=m and actor.target==u:weight+=5.
		if weight<score:
			score=weight
			best=u
	return best

func _near_target(m,u):
	if m.aura or m.key=="guard":return _at_rest(m)
	var axis=g.a.direction_to(u.p)
	if axis==Vector2.ZERO:axis=g.face
	var lane=_slot_at(m,u)
	var angle_step=1.035 if lane<6 else .52
	var yaw=(floori(lane/2.)*angle_step-.48)*(1 if lane%2==0 else -1)
	if m.role[3]<2.:
		var delta=axis.orthogonal()*(1 if lane%2==0 else -1)
		delta=delta.rotated((floori(lane/2.)*.86-.36)*(1 if lane%2==0 else -1))
		if m.key=="ram" and m.delay>.36:return g.shift(u.p,delta*2.66)
		if m.key=="dive" and m.delay>.42:return g.shift(u.p,delta*2.44)
		return g.shift(u.p,delta*(1.05 if lane<8 else 1.31))
	var reach=m.role[3]*float(m.mods.get("range",1.))
	return g.shift(u.p,-axis.rotated(yaw)*minf(reach*.74,5.4))

func _slot_at(m,u):
	var rank=0
	for other in pack:
		if other==m:break
		if other.target==u and not other.aura and (other.role[3]<2.)==(m.role[3]<2.):rank+=1
	return rank

func _step(m,dt):
	var ob=m.ob
	if not is_instance_valid(ob):
		pack.erase(m)
		return
	if not m.aura:
		m.life-=dt
		if m.life<=0.:
			_release(m)
			return
	var b=g.battle
	m.age+=dt
	m.delay=maxf(0.,m.delay-dt)
	m.anim=maxf(0.,m.anim-dt)
	m.rethink-=dt
	if m.rethink<=0. or (m.target!=null and not b._hostile(m.target)):
		m.target=_pick(m)
		m.rethink=.23+.021*(m.slot%4)
	var u=m.target
	var pos=_at_rest(m) if u==null else _near_target(m,u)
	var speed=11.2
	if m.key=="ram" or m.key=="dive":speed=21.5 if m.delay<.4 else 8.5
	if m.p.distance_squared_to(g.a)>29.*29.:
		m.p=_at_rest(m)
		m.path.clear()
		m.retreat.clear()
	var moved=m.p.distance_to(pos)>.25
	if m.retreat.is_empty():
		if moved:m.p=m.p.move_toward(pos,speed*dt)
	else:
		moved=true
	var reach=m.role[3]*float(m.mods.get("range",1.)) if m.role[3]>=2. else m.role[3]+.19
	if m.key=="guard":reach=maxf(reach,5.5)
	if u!=null and m.delay<=0. and m.p.distance_to(u.p)<=reach and m.retreat.is_empty():
		m.anim=.38
		m.delay=m.role[2]
		m.hits+=1
		m.streak=m.streak+1 if u==m.last else 0
		m.last=u
		_strike(m,u)
		if not pack.has(m) or not is_instance_valid(ob):return
	var facing=g.face
	if u!=null:facing=m.p.direction_to(u.p)
	elif moved:facing=m.p.direction_to(pos)
	if facing.length_squared()>.01:ob.rotation.y=lerp_angle(ob.rotation.y,g.angle(facing),1.-exp(-dt*12.))
	ob.position=g.v3(m.p)
	ob.animate(dt,moved,m.anim/.38,m.age,1. if m.aura else m.life)

func _bolt(m,u,amount,element=-1,from=null):
	if not g.battle._hostile(u):return
	var e=m.element if element<0 else element
	var key=m.mods.get("aspect",0)
	var before=u.hp
	if key==1 and u.fire>0:amount*=1.12
	if key==2 and u.ice>0.:amount*=1.15
	var point=m.p if from==null else from
	_trail(point,u.p,g.battle.COLORS[e],1 if e in [3,15] else 0,m.ob.attack_height() if point==m.p else .85)
	# Pact shade hits briefly veil the hero, but simultaneous hits cannot
	# prolong the full-length Q invisibility on every attack.
	if e==4:
		g.battle._damage(u,amount,m.color)
		g.battle.hidden=maxf(g.battle.hidden,.16)
	else:g.battle._magic(u,[1,e,0,1],amount)
	if key:g.codex.evo.pact_hit(key,u,before-u.hp)

func _circle(m,p,r,n,drag=0.):
	g.pulse(p,m.color,r,.41)
	for target in _targets:
		if not g.battle._hostile(target) or p.distance_to(target.p)>r:continue
		if drag!=0. and target.id not in g.battle.MAJOR:
			for step in 4:g.battle._move(target,p if drag>0 else target.p+(target.p-p),absf(drag)*.25)
		_bolt(m,target,n,-1,p)

func _strike(m,u):
	var b=g.battle
	var s=g.s
	var d=m.mods
	var weight=1./pow(float(m.followers),.65)
	var power=(8.6+1.6*s.lv+1.8*s.power)*weight*(1.+m.tier*.21)*d.get("power",1.)
	power*=m.role[4]*(1.+g.classes.amount("bite")*.18)*(1.+.002*(m.level-1))
	power*=g.codex.forge.beast_scale()*g.inv.factor([1,m.element,0,1])
	power*=g.legion.boost(m,u)
	if _march>0. and m.key!="order":power*=1.25
	var heal=maxf(0.,float(d.get("heal",1.)))
	var duration=maxf(.1,float(d.get("duration",1.)))
	var reach=maxf(.6,float(d.get("range",1.)))
	if m.aura:
		_boost(m,heal,duration,u)
		if d.get("extra",0)>0:
			var partner=b._nearest(u.p,5.*reach,[u])
			if partner!=null:_bolt(m,partner,power*.72)
			else:power*=1.24
		_bolt(m,u,power)
		g.codex.practice(m.id)
		m.level=g.codex.level(m.id)
		m.mods=g.codex.mods(m.id)
		return
	match m.key:
		"flank":
			var allies=0
			for member in pack:
				if member.target==u and member!=m:allies+=1
			power*=1.+mini(4,allies)*.16
		"ram":
			if u.id not in g.battle.MAJOR:
				for step in 3:b._move(u,u.p+g.a.direction_to(u.p),.6)
			else:u.slow=maxf(u.slow,.78*duration)
		"well":b._heal(g.maxhp()*.026*heal*(2 if s.hp<g.maxhp()*.5 else 1))
		"dive":
			if m.hits==1:power*=2.
		"hunt":
			if u.hp<u.maxhp*.30:power*=2.
		"guard":
			if m.hits%2==0:b.shield=maxf(b.shield,1.6*duration)
		"strike":
			if m.hits==1:
				_circle(m,u.p,3.*reach,power)
				return
		"rescue":u.blinded=maxf(u.blinded,2.1*duration)
		"storm":
			_trail(u.p,u.p,m.color,3)
			_circle(m,u.p,3.5*reach,power)
			return
		"feast":
			_bolt(m,u,power)
			if u.hp<=0:
				b._heal(g.maxhp()*.06*heal)
				s.mp=minf(s.mp+4.,g.maxmp())
			return
		"gate":
			_circle(m,u.p,(5. if m.hits%3==0 else 3.)*reach,power,1.68)
			return
		"burn":
			if u.fire>0.:power*=1.5
			u.fire=3
			u.burn_cd=.64
			if m.id==-2:
				_circle(m,m.p,3.2*reach,power)
				return
		"tide":
			var aim=m.p.lerp(u.p,.81)
			_circle(m,aim,3.*reach,power,1.1 if m.hits%2==1 else -1.1)
			return
		"rain":
			var others=[]
			for v in _targets:
				if b._hostile(v) and v!=u and v.p.distance_to(m.p)<11.*reach:others.append(v)
				if others.size()==2:break
			for v in others:_bolt(m,v,power)
			if others.is_empty():power*=1.88
		"fan":
			var dir=m.p.direction_to(u.p)
			for v in _targets:
				if not b._hostile(v):continue
				var distance=m.p.distance_to(v.p)
				if distance<=7.*reach and (v==u or dir.dot(m.p.direction_to(v.p))>.69):
					_bolt(m,v,power*(1.53 if distance<=4.*reach else 1.))
			return
		"pin":
			if u.rooted>0.:power*=2.
			u.rooted=maxf(u.rooted,duration*(.46 if u.id in g.battle.MAJOR else 1.92))
		"nova":
			if m.hits%3==0:_circle(m,u.p,5.*reach,power*.85)
		"mark":u.fragile=maxf(u.fragile,3.*duration)
		"copy":
			if m.hits%2==0:_bolt(m,u,power,s.build[1])
		"sap":s.mp=minf(g.maxmp(),s.mp+3.)
		"order":_march=maxf(_march,2.*duration)
		"chain":
			var target=u
			var from=m.p
			var seen=[]
			for jump in 4:
				if target==null:break
				seen.append(target)
				_bolt(m,target,power,-1,from)
				power*=.74
				from=target.p
				target=b._nearest(from,5.*reach,seen)
			return
		"song":
			if m.hits%2==0:
				b.haste=maxf(b.haste,1.8*duration)
				b.dashcd=0.
		"lance":
			var end=m.p+m.p.direction_to(u.p)*11.*reach
			_trail(m.p,end,m.color,1)
			for v in _targets:
				if not b._hostile(v):continue
				var foot=Geometry2D.get_closest_point_to_segment(v.p,m.p,end)
				if foot.distance_to(v.p)<1.08:_bolt(m,v,power)
			return
		"duel":power*=1.+.16*mini(5,m.streak)
		"swarm":
			if m.hits%3==0:m.burst=2
			if m.burst>0:
				m.delay=.37
				m.burst-=1
	_bolt(m,u,power)
func _boost(m,heal,duration,u):
	var b=g.battle
	match m.key:
		"shell":b.shield=maxf(b.shield,.9*duration)
		"thorn":b.mirror=maxf(b.mirror,1.2*duration)
		"blink":b.hidden=maxf(b.hidden,.52*duration)
		"wind":b.haste=maxf(b.haste,1.6*duration)
		"ember":
			u.fire=3
			u.burn_cd=.62
		"mind":g.s.mp=minf(g.maxmp(),g.s.mp+4.)
		"spring":b._heal(g.maxhp()*.03*heal)
		"greed":b.greed=maxf(b.greed,2.*duration)
		"mirror":u.fragile=maxf(u.fragile,2.1*duration)
		"guide":u.blinded=maxf(u.blinded,2.5*duration)
		"rewind":b.cd=maxf(0.,b.cd-1.2)
		"forge":b.blessings=maxi(b.blessings,1)
		"thirst":
			if u.hp<u.maxhp:b._heal(g.maxhp()*.06*heal)

# Both old wolves and newly summoned allies record a short track. Once a
# rewind begins, only actual travelled points are replayed in reverse order.
func _allies():
	var found=[]
	for pet in pack:
		if not pet.aura:found.append(pet)
	for wolf in g.battle.spirits:found.append(wolf)
	return found
func _travel(m,dt,remember):
	if not is_instance_valid(m.ob):return
	if not m.has("path"):
		m.path=[]
		m.retreat=[]
	if m.retreat.is_empty():
		if remember:
			m.path.append(m.p)
			if m.path.size()>38:m.path.pop_front()
		return
	if m.path.is_empty():m.path.append(m.p)
	var budget=dt*1.83
	while budget>0. and not m.retreat.is_empty():
		var rec=m.retreat.back()
		var t=minf(budget,rec.time)
		if rec.time>.001:m.p=m.p.lerp(rec.p,t/rec.time)
		else:m.p=rec.p
		rec.time-=t
		budget-=t
		if rec.time<=.0001:m.retreat.pop_back()
	m.ob.position=g.v3(m.p)
	if m.retreat.is_empty():g.pulse(m.p,Color("c4b1f1"),.8,.22)
func rewind():
	var n=0
	for m in _allies():
		if not m.has("path") or m.path.is_empty():continue
		m.retreat.clear()
		var skip=true
		for point in m.path:
			if point.distance_squared_to(m.p)>.001:skip=false
			m.retreat.append({"p":point,"time":.1})
		m.path.clear()
		if skip:m.retreat.clear()
		else:
			n+=1
			_trail(m.p,m.retreat.front().p,Color("b29dff"),2)
	if n>0 and _tied>0.:
		_spark.clear()
		_tether(0.)
	return n>0
func leash(seconds=7.,power=1.):
	var allies=_allies()
	if allies.size()<2:return false
	_unlink()
	_leash_bodies=[allies[0],allies[1]]
	_tied=seconds
	_charge=power
	_thread=Fx.new()
	g.world.add_child(_thread)
	_scan_foes()
	_tether(0.)
	return true
func _unlink():
	_spark.clear()
	_leash_bodies=[]
	if is_instance_valid(_thread):
		_thread.hide()
		_thread.queue_free()
	_thread=null
	_tied=0.
func _tether(dt):
	if _tied<=0.:return
	_tied-=dt
	if _tied<=0. or _leash_bodies.size()<2:
		_unlink()
		return
	var a=_leash_bodies[0]
	var b=_leash_bodies[1]
	if not is_instance_valid(a.ob) or not is_instance_valid(b.ob) or not is_instance_valid(_thread) or a.ob.is_queued_for_deletion() or b.ob.is_queued_for_deletion():
		_unlink()
		return
	var col=Color("78eaff")
	var ah=a.ob.attack_height() if a.has("role") else .92
	var bh=b.ob.attack_height() if b.has("role") else .92
	_thread.beam(g.v3(a.p,ah),g.v3(b.p,bh),col,1,_phase)
	for u in _targets:
		if not g.battle._hostile(u):continue
		var slot=u.ob.get_instance_id()
		if _spark.get(slot,0.)>_phase:continue
		var point=Geometry2D.get_closest_point_to_segment(u.p,a.p,b.p)
		if point.distance_to(u.p)>.92:continue
		_spark[slot]=_phase+.39
		g.battle._magic(u,[1,3,0,1],(8.7+1.15*g.s.lv+2.2*g.s.power)*_charge)
		g.pulse(u.p,col,.77,.24)
func _trail(from,to,color,mode,height=.85):
	if _fx.size()>55:return
	var effect=Fx.new()
	g.world.add_child(effect)
	effect.begin(g.v3(from,height),g.v3(to,.8),color,mode)
	_fx.append(effect)
func tick(dt):
	if pack.is_empty() and _familiars.is_empty() and _tied<=0. and _fx.is_empty() and g.battle.spirits.is_empty():return
	_phase+=dt
	_march=maxf(_march-dt,0.)
	_call_familiars()
	_scan-=dt
	if _scan<=0.:
		_scan_foes()
		_scan=.15
	_history_clock+=dt
	var remember=_history_clock>=.1
	if remember:_history_clock-=.1
	for m in pack.duplicate():
		if m.ob==null or not is_instance_valid(m.ob) or m.ob.is_queued_for_deletion():continue
		_step(m,dt)
		if not m.aura:_travel(m,dt,remember)
	for wolf in g.battle.spirits:_travel(wolf,dt,remember)
	_tether(dt)
	for i in range(_fx.size()-1,-1,-1):
		var effect=_fx[i]
		if not is_instance_valid(effect) or effect.advance(dt):_fx.remove_at(i)
