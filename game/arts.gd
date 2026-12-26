extends RefCounted
var g
var passive_used=[]
const ArtBook=preload("res://art_book.gd")
var pages={}
func rows(c,j):
	if c in [1,5] or c<0 or c>15 or j<0 or j>6:return []
	var page=c*7+j
	if not pages.has(page):pages[page]=ArtBook.make(c,j)
	return pages[page]

const FX=preload("res://art_fx.gd")
var fx=FX.new()
var jobs=[]
var passive_ids=[]
var timers={}
var scan=0.
var flags=0

func clear():
	jobs.clear()
	fx.clear()
	passive_ids.clear()
	timers.clear()
	passive_used.clear()
	scan=0.
	flags=0
func passives(ids):
	passive_ids=[]
	for id in ids:
		if id>=0 and id<1680 and int(id/105) not in [1,5] and id%15 in [6,7,8,9] and id not in passive_ids:
			passive_ids.append(id)

func _test_trigger(code,foe,d,events):
	match code:
		"A":return events&(1<<8)!=0
		"D":return events&(1<<5)!=0
		"K":return events&(1<<4)!=0
		"V":return events&(1<<3)!=0
		"H":return g.s.hp<.65*g.maxhp()
		"M":return g.s.mp<.55*g.maxmp()
		"C":return g.battle.calm<2.
		"N":return d<=4.
		"F":return foe!=null and d>=6.
		"B":return foe!=null and foe.id in g.battle.MAJOR
		"W":return foe!=null and foe.hp<foe.maxhp*.45
		"U":return foe!=null and foe.wind>0.
	return false

func _check_passives(dt):
	if passive_ids.is_empty() and timers.is_empty():return
	for id in timers.keys():
		timers[id]-=dt
		if timers[id]<=0.:timers.erase(id)
	# Gather discrete combat events even if the passive scan runs on a slower clock.
	flags|=g.codex.flags
	scan-=dt
	if scan>0.:return
	scan=.12
	var events=flags
	flags=0
	if passive_ids.is_empty():return
	var target=g.battle._nearest(g.a,15.)
	var d=g.a.distance_to(target.p) if target!=null else INF
	for id in passive_ids:
		if timers.has(id):continue
		var c=int(id/105)
		var j=int(id/15)%7
		var k=id%15
		var row=rows(c,j)[k]
		if not _test_trigger(row.trigger,target,d,events):continue
		timers[id]=row.cd
		if cast(c,j,k,g.codex.level(id),g.codex.mods(id)):
			passive_used.append(id)
			g.battle._label(g.a,row.name,g.battle.COLORS[row.element])

func tick(dt):
	passive_used.clear()
	if not fx.live.is_empty():fx.tick(dt)
	for i in range(jobs.size()-1,-1,-1):
		var job=jobs[i]
		job.wait-=dt
		if job.kind in ["mine","trap"] and job.wait>0.:
			if job.delay-job.wait>.40 and g.battle._nearest(job.p,2.2*job.sp.span)!=null:job.wait=0.
		if job.kind=="sticky":
			if _alive(job.sp.foe):job.p=job.sp.foe.p
			if job.shard!=null:
				job.shard.start=g.v3(job.p,1.04)
				job.shard.end=g.v3(job.p,1.04)
				job.shard.size=Vector3.ONE*(.21+.066*sin(job.wait*23.))
		if job.wait>0.:continue
		jobs.remove_at(i)
		_resolve(job)
	_check_passives(dt)

func _job(sp,delay,kind,p,r,n,other=Vector2.ZERO):
	var payload={"sp":sp,"wait":delay,"delay":delay,"kind":kind,"p":p,"r":r,"n":n,"other":other}
	jobs.append(payload)
	return payload
func _alive(u):return u!=null and g.battle._hostile(u)
func _mana(amount):g.s.mp=minf(g.maxmp(),g.s.mp+amount)
func _heal(sp,fraction):g.battle._heal(g.maxhp()*fraction*sp.heal*sp.strength)
func _buff(sp):
	var r=sp.row
	var b=g.battle
	var t=sp.time*sp.strength
	var shields=false
	# These school effects remain attached to the ability even after a class change.
	match r.class_id:
		3:
			b.shield=maxf(b.shield,.85*t)
			shields=true
		4:b.haste=maxf(b.haste,1.3*t)
		6:_heal(sp,.041)
		11:b.blade_cd=maxf(0.,b.blade_cd-.22*t)
		12:_mana(3.*sp.strength)
		15:b.dashcd=maxf(0.,b.dashcd-.56*t)
	# The second part of the verb applies to the caster here or per victim in _hit.
	match r.boon:
		"W":b.blessings=maxi(b.blessings,1 if sp.passive else 3)
		"A":b.haste=maxf(b.haste,2.75*t)
		"Q":b.cd=maxf(0.,b.cd-1.6*t)
		"S":
			b.shield=maxf(b.shield,2.5*t)
			shields=true
		"L":_heal(sp,.063)
		"M":_mana(7.*sp.strength)
		"R":b.mirror=maxf(b.mirror,2.8*t)
		"D":b.dashcd=0.
		"H":b.hidden=maxf(b.hidden,1.05*t)
		"G":b.greed=maxf(b.greed,4.7*t)
	if shields or r.boon in ["W","R"]:fx.ward(sp.col,1.)
	# Duration and healing choices also help attacks with no status component.
	if sp.support>0.:b._heal(g.maxhp()*.073*sp.support*sp.strength)
	if sp.extend>0.:b.haste=maxf(b.haste,2.5*sp.extend*sp.strength)

func _displace(u,p,dist):
	if u.get("dummy",false):return
	var amount=dist*(.17 if u.id in g.battle.MAJOR else 1.)
	for k in ceili(amount/.37):
		g.battle._move(u,p,minf(.37,amount-.37*k))
	u.ob.position=g.v3(u.p)

func _hit(sp,u,scale):
	if not _alive(u):return
	var b=g.battle
	var r=sp.row
	var dmg=sp.damage*scale
	var major=u.id in b.MAJOR
	var vulnerable=u.hp<u.maxhp*.45
	match r.class_id:
		0:
			if g.s.hp<g.maxhp()*.5:dmg*=1.24
		2:
			if g.a.distance_squared_to(u.p)>=49.:dmg*=1.18
		7:
			if u.hp>=u.maxhp*.98:dmg*=1.33
		8:
			if u.wind>0.:dmg*=1.32
		13:
			if u.rooted>0. or u.ice>0.:dmg*=1.27
	match r.boon:
		"F":
			if vulnerable:dmg*=1.46
		"U":
			if u.hp>=u.maxhp*.8:dmg*=1.37
		"J":
			if major:dmg*=1.32
	b._magic(u,sp.build,dmg)
	if u.get("dummy",false):u.p=u.home
	if u.hp<=0.:return
	var t=sp.time
	var resist=.28 if major else 1.
	match r.boon:
		"K":u.fragile=maxf(u.fragile,(6. if r.element==12 else 3.4)*t)
		"C":u.blinded=maxf(u.blinded,(6. if r.element==9 else 3.8)*t)
		"P":
			if u.fire<=0:u.burn_cd=.65
			u.fire=maxi(u.fire,ceili((4. if r.element==1 else 2.)*t))
		"B":u.rooted=maxf(u.rooted,(4. if r.element==5 else 2.2)*t*resist)
		"I":u.ice=maxf(u.ice,(1.89 if r.element==0 else .92)*t*resist)
		"O":u.slow=maxf(u.slow,(5.4 if r.element==6 else 3.)*t)
		"V":
			if u.venom<=0:u.venom_cd=.88
			u.venom=maxi(u.venom,ceili(t*4.))
			u.toxic=mini(3,u.toxic+1)
		"X":
			for other in g.units:
				if other!=u and _alive(other) and u.p.distance_squared_to(other.p)<=7.84:
					b._damage(other,dmg*.26,sp.col)
		"Z":
			if not major:b._cancel(u)
			u.ice=maxf(u.ice,(1.15 if r.element==10 else .84)*t*resist)
		"N":_displace(u,u.p+g.a.direction_to(u.p)*3.,2.15)
		"Y":_displace(u,g.a,2.65)
	# Scale a native status only when the codex grants an extension.
	if t>1.:
		match r.element:
			0:u.ice=maxf(u.ice,(.45 if major else 1.3)*t)
			1:u.fire=maxi(u.fire,ceili(3*t))
			5:u.rooted=maxf(u.rooted,(1.2 if major else 2.65)*t)
			6:u.slow=maxf(u.slow,3.8*t)
			8:u.venom=maxi(u.venom,ceili(4.*t))
			9:u.blinded=maxf(u.blinded,4.*t)
			12:u.fragile=maxf(u.fragile,4.*t)

func _burst(sp,p,r,n,control="",inner=0.):
	var radius=r*sp.span
	var b=g.battle
	g.pulse(p,sp.col,radius,.34,.14)
	for u in g.units:
		if not _alive(u):continue
		var dist=u.p.distance_to(p)
		if dist>radius or dist<inner*sp.span:continue
		var major=u.id in b.MAJOR
		match control:
			"pull":_displace(u,p,2.47)
			"push":_displace(u,u.p+g.a.direction_to(u.p)*3.,2.32)
			"prison":u.rooted=maxf(u.rooted,(1.1 if major else 3.45)*sp.time)
			"freeze":u.ice=maxf(u.ice,(.87 if major else 3.57)*sp.time)
		_hit(sp,u,n)

func _ray(sp,a,dest,width,scale,interrupt=false):
	if a.distance_squared_to(dest)<.01:return
	g.beam(a,dest,sp.col)
	for u in g.units:
		if not _alive(u):continue
		var at=Geometry2D.get_closest_point_to_segment(u.p,a,dest)
		if u.p.distance_to(at)>width:continue
		if interrupt and u.id not in g.battle.MAJOR:
			g.battle._cancel(u)
			u.recover=maxf(u.recover,.8*sp.time)
		_hit(sp,u,scale)

func _cone(sp,r,n,angle):
	var p=g.a
	var dir=sp.dir
	var radius=r*sp.span
	if angle<.5:fx.blade(p,dir,sp.col,radius)
	else:
		for i in range(-3,4):
			var dest=p+dir.rotated(i*.19)*radius
			fx.missile(p,dest,sp.col,.25,.25,1.12,.2)
			if i%2==0:g.beam(p,dest,sp.col)
	for u in g.units:
		if _alive(u) and u.p.distance_to(p)<=radius and (u.p.distance_to(p)<.88 or dir.dot(p.direction_to(u.p))>=angle):
			_hit(sp,u,n)

func _jump(dir,dist,col):
	# A chain of short passability checks prevents vaulting walls and scene exits.
	var at=g.a
	for i in ceili(dist/.25):
		var to=at+dir*minf(.25,dist-i*.25)
		if not g.passable(to):break
		at=to
	if at.distance_squared_to(g.a)>.01:
		g.beam(g.a,at,col)
		g.a=at
		g.hero.position=g.v3(at)
		g.route.clear()
	return at

func _strike(sp,a,reach,scale,kind=""):
	var b=g.battle
	var u=b._nearest(a,reach*sp.span)
	if u==null:
		if kind=="slash":fx.blade(a,sp.dir,sp.col,2.15)
		else:g.pulse(a,sp.col,1.3,.27,.68)
		return
	if kind=="slash":fx.blade(a,a.direction_to(u.p),sp.col,2.32)
	else:g.beam(a,u.p,sp.col)
	_hit(sp,u,scale)

func _chain(sp):
	var at=g.a
	var excluded=[]
	for i in 4+sp.extra:
		var u=g.battle._nearest(at,(15. if i==0 else 6.1)*sp.span,excluded)
		if u==null:break
		var dest=u.p
		g.beam(at,dest,sp.col)
		fx.bolt(dest,sp.col)
		_hit(sp,u,1.15-i*.12)
		excluded.append(u)
		at=dest
	if excluded.is_empty():fx.bolt(sp.at,sp.col)

func _fireball(sp):
	var p=g.a
	var at=sp.at
	var speed=clampf(at.distance_to(p)*.052,.2,.77)
	match sp.fire:
		0:
			fx.missile(p,at,sp.col,speed,.56,1.18,.37)
			_job(sp,speed,"split",at,2.28,.47)
		1:
			var dest=p+sp.dir*17.*sp.span
			fx.missile(p,dest,sp.col,.44,.16,1.1,.35)
			_ray(sp,p,dest,1.38,1.38)
		2:
			fx.missile(p,at,sp.col,speed,1.45,1.2,.35)
			var count=ceili(5.*sp.time)
			fx.seal(at,3.58*sp.span,sp.col,7,speed+.7*count)
			for i in count:_job(sp,speed+i*.68,"zone",at,3.58,.42)
		3:
			fx.missile(p,at,sp.col,speed,.7,1.12,.26)
			fx.seal(at,1.28,sp.col,5,speed)
			var charge=_job(sp,speed+1.6,"sticky",at,4.34,2.12)
			charge.shard=fx.make("orb",at,at,sp.col,1.,1.,Vector3.ONE*.2,speed+1.6,0.,0.,TAU*1.5)
		4:_orbit(sp,ceili(6.*sp.time),.44)
		_:
			fx.missile(p,at,sp.col,speed,.55,1.16,.38)
			_job(sp,speed,"zone",at,3.47,1.32)

func _orbit(sp,count,n):
	var interval=.73
	var life=interval*count
	for i in 3:fx.orbit(sp.col,i*TAU/3.,life)
	for i in count:_job(sp,i*interval+.12,"orbit",g.a,14.,n)

func _sequence(sp,total,delay,kind,pos,r,n):
	for i in total:_job(sp,.04+i*delay,kind,pos,r,n)

func _split(sp,at,r,n):
	_burst(sp,at,r,n)
	for k in 5:
		var tip=at+sp.dir.rotated(k*TAU/5.)*r*sp.span*1.04
		var path=.21+k*.035
		fx.missile(at,tip,sp.col,path,.91,.7,.21)
		_job(sp,path,"zone",tip,r*.76,n*.91)

func _trap(sp,bind):
	var limit=5.*sp.time
	var radius=3.1 if bind else 3.66
	var job=_job(sp,limit,"trap" if bind else "mine",sp.at,radius,1.37)
	job.rune=fx.seal(sp.at,radius*sp.span,sp.col,6 if bind else 5,limit)
	if bind:fx.spike(sp.at,sp.col,.53)

func _resolve(job):
	var sp=job.sp
	var b=g.battle
	var p=job.p
	match job.kind:
		"sticky","zone":_burst(sp,p,job.r,job.n)
		"split":_split(sp,p,job.r,job.n)
		"mine","trap":
			if job.rune!=null:job.rune.life=job.rune.duration
			_burst(sp,p,job.r,job.n,"prison" if job.kind=="trap" else "")
		"follow":_burst(sp,g.a,job.r,job.n)
		"cut":
			b.swing=maxf(b.swing,.24)
			fx.blade(g.a,sp.dir,sp.col,job.r*sp.span)
			fx.blade(g.a,-sp.dir,sp.col,job.r*sp.span)
			_burst(sp,g.a,job.r,job.n)
		"strike":
			b.swing=maxf(b.swing,.24)
			_strike(sp,g.a,job.r,job.n,"slash")
		"dart":_strike(sp,g.a,job.r,job.n)
		"bolt":
			fx.bolt(p,sp.col)
			_burst(sp,p,job.r,job.n)
		"drain":
			var u=b._nearest(g.a,job.r*sp.span)
			if u!=null:
				g.beam(u.p,g.a,sp.col)
				_hit(sp,u,job.n)
				_heal(sp,.031)
		"whirl":
			fx.seal(p,job.r*sp.span,sp.col,5,.51)
			_burst(sp,p,job.r,job.n,"pull")
		"spike":
			fx.spike(p,sp.col)
			_burst(sp,p,job.r,job.n)
		"wall":
			var a=p-job.other
			var z=p+job.other
			_ray(sp,a,z,job.r*sp.span,job.n)
			for i in 5:fx.spike(a.lerp(z,.25*i),sp.col,.49)
		"orbit":
			var enemy=g.battle._nearest(g.a,job.r*sp.span)
			if enemy!=null:fx.missile(g.a,enemy.p,sp.col,.2,.3,1.15,.18)
			_strike(sp,g.a,job.r,job.n)
		"turret":_strike(sp,p,job.r,job.n)
		"back":
			fx.missile(p,g.a,sp.col,.34,.29,1.18,.27)
			_ray(sp,p,g.a,job.r,job.n)
		"breath":_cone(sp,job.r,job.n,.81)
		"well":
			if g.a.distance_to(p)<=job.r*sp.span:_heal(sp,.04)
			_burst(sp,p,job.r,job.n)
		"ring":_burst(sp,p,job.r,job.n,"",job.other.x)

func cast(c,j,k,lv,mods):
	if c in [1,5] or c<0 or c>15 or j<0 or j>6 or k<0 or k>14:return false
	var row=rows(c,j)[k]
	fx.g=g
	var b=g.battle
	var p=g.a
	var span=float(mods.get("range",1.))
	var power=float(mods.get("power",1.))
	var duration=float(mods.get("duration",1.))
	var extra=int(mods.get("extra",0))
	var healing=float(mods.get("heal",power))
	var foe=b._nearest(p,15.*span)
	var dir=g.face if g.face!=Vector2.ZERO else Vector2.UP
	if foe!=null and p.distance_squared_to(foe.p)>.001:dir=p.direction_to(foe.p)
	var at=foe.p if foe!=null else p+dir*4.5
	var element=row.element
	var col=b.COLORS[element]
	var passive=row.trigger!=""
	var major=k>=12
	var recipe=[c,element,0,1]
	var n=(29.+g.s.lv*3.1+g.s.power*3.)*g.inv.factor(recipe)*power*row.potency
	if c==10 and g.s.mp>=.8*g.maxmp():n*=1.17
	if c==14 and (not b.spirits.is_empty() or not g.pacts.pack.is_empty()):n*=1.18
	var sp={"row":row,"form":row.form,"foe":foe,"at":at,"dir":dir,"col":col,"passive":passive,
		"build":recipe,"damage":n,"span":span,"time":duration*(1.16 if c==9 else 1.),
		"strength":.58 if passive else (1.38 if major else 1.),"extend":maxf(0.,duration-1.),
		"extra":extra,"fire":int(mods.get("fireball",-1)),
		"support":maxf(0.,healing-power),"heal":healing}
	if not passive:
		g.face=dir
		b.swing=maxf(b.swing,.30 if row.form in ["s","r","t","d","u","k","j","V","B","e"] else .17)
		if major:
			fx.sparks(p,col,element,k==14)
			fx.seal(p,2.4+.22*j,col,5+j,.97)
			if k==14:fx.ward(col,1.52)
		elif lv>=100:
			fx.sparks(p,col,element,false)
			fx.seal(p,1.44,col,5+j,.62)
		else:g.pulse(p,col,.66,.28,.45)
	_buff(sp)
	match row.form:
		"s":_cone(sp,4.2,1.25,-.11)
		"r":_burst(sp,p,4.95,1.08)
		"d":
			var to=_jump(dir,6.6*span,col)
			_ray(sp,p,to,1.64*span,.89)
			_burst(sp,to,2.93,.55)
		"e":
			if foe!=null:
				fx.blade(at,dir,col,1.83)
				g.beam(p,at,col)
				_hit(sp,foe,2.1 if foe.hp<=.42*foe.maxhp else 1.23)
			else:fx.blade(p,dir,col,2.42)
		"t":
			var to=p+dir*6.8*span
			fx.missile(p,to,col,.18,.0,1.02,.16)
			_ray(sp,p,to,1.23*span,1.25,true)
		"l":
			var to=p+dir*18.*span
			_ray(sp,p,to,1.34*span,1.28)
			for side in [-1,1]:
				var side_dir=dir.orthogonal()*.22*side
				g.beam(p+side_dir,to+side_dir,col.lightened(.42))
		"f":
			for i in range(-1,2):
				var to=p+dir.rotated(i*.3)*14.2*span
				fx.missile(p,to,col,.36,.25,1.05,.17)
				_ray(sp,p,to,.95,.62)
		"b":
			g.beam(p,at,col)
			_burst(sp,at,4.27,1.13)
		"o":_fireball(sp)
		"m":
			fx.seal(at,4.96*span,col,7,1.02)
			fx.missile(at+Vector2(.36,.67),at,col,1.,1.24,8.,.78)
			_job(sp,1.,"zone",at,4.96,1.72)
		"c":_chain(sp)
		"x":_sequence(sp,3,.24,"strike",p,4.66,.52)
		"u":
			var front=p+dir*1.56
			fx.spike(front,col)
			_burst(sp,front,3.8,1.12,"push")
		"g":
			fx.seal(at,5.25*span,col,5,.54)
			_burst(sp,at,5.25,.84,"pull")
			_job(sp,.38,"zone",at,2.84,.5)
		"w":
			for i in 5:
				var pos=p+dir*(1.7+2.7*i)*span
				_job(sp,.14*i,"zone",pos,2.58,.81)
			fx.missile(p,p+dir*14.*span,col,.66,.17,.57,.34)
		"p":
			if foe!=null:
				g.beam(p,at,col)
				fx.missile(p,at,col,.17,0.,1.12,.15)
				_hit(sp,foe,1.52)
			else:fx.missile(p,p+dir*15*span,col,.37,.31,1.14,.18)
		"j":
			var dist=clampf(p.distance_to(at)-1.,.1,7.88*span)
			if foe==null:dist=5.28*span
			var to=_jump(dir,dist,col)
			fx.missile(p,to,col,.27,2.54,.6,.18)
			_burst(sp,to,4.39,1.31)
		"a":
			fx.seal(at,3.72*span,col,9,1.21)
			for i in 3:
				var wait=.28+i*.38
				for z in 3:
					var pick=at+Vector2.UP.rotated(z*TAU/3+i*.93)*(1.26+i*.29)*span
					fx.arrow(pick,col,wait)
				_job(sp,wait,"zone",at,3.72,.52)
		"v":_sequence(sp,3,.3,"cut",p,3.92,.53)
		"h":
			_heal(sp,.117)
			fx.ward(col,.74)
			_burst(sp,p,4.82,.73)
		"y":
			b.blessings=maxi(b.blessings,1 if passive else 2)
			fx.ward(col,.91)
			_burst(sp,p,4.2,.95)
		"q":
			b.shield=maxf(b.shield,(3.88 if row.boon=="S" else 2.64)*sp.time*sp.strength)
			fx.ward(col,minf(2.28,b.shield))
			_burst(sp,p,4.57,.82)
		"k":
			b.mirror=maxf(b.mirror,(4.56 if row.boon=="R" else 2.77)*sp.time*sp.strength)
			fx.blade(p,dir,col,2.45)
			_burst(sp,p,4.01,1.03)
		"n":_trap(sp,false)
		"z":
			fx.sparks(at,col,element,false)
			fx.seal(at,4.15*span,col,6,minf(4.5,2.52*sp.time))
			for i in 6:fx.spike(at+Vector2.UP.rotated(i*TAU/6)*3.76*span,col,1.72)
			_burst(sp,at,4.15,1.07,"prison")
		"i":_sequence(sp,3,.26,"dart",p,15.,.51)
		"L":
			fx.bolt(at,col)
			_burst(sp,at,2.88,.84)
			_job(sp,.29,"bolt",at,3.41,.63)
		"E":
			g.beam(p,at,col)
			_burst(sp,at,4.05,.87)
			_job(sp,.76,"follow",p,5.52,.83)
		"G":
			var hammer=p+dir*3.38*span
			fx.seal(hammer,5.27*span,col,5,.63)
			fx.arrow(hammer,col,.57)
			_job(sp,.58,"zone",hammer,5.27,1.29)
			_job(sp,.83,"zone",hammer,7.51,.46)
		"A":
			# The old Q wolf is an independent family from the new pact creatures.
			if b.spirits.size()<8:
				b._summon(recipe,(6. if not major else 8.)*sp.time)
				b.spirits.back().amplify=.86*power*row.potency
			if foe!=null:foe.fragile=maxf(foe.fragile,3.*sp.time)
			g.beam(p,at,col)
			_burst(sp,at,3.4,.74)
		"D":
			_jump(-dir,3.66*span,col)
			b.hidden=maxf(b.hidden,.24)
			fx.seal(p,4.73*span,col,5,.45)
			_job(sp,.37,"zone",p,4.73,1.22)
		"R":
			var end=p+dir*14.*span
			fx.missile(p,end,col,.57,.4,1.24,.39)
			_ray(sp,p,end,1.36,.74)
			_job(sp,.67,"back",end,1.46,.75)
		"B":
			var amount=minf(g.maxhp()*.05,maxf(g.s.hp-1.,0.))
			if amount>0.:
				g.s.hp-=amount
				b._label(p,"−%d"%ceili(amount),g.RED)
			fx.seal(p,5.81*span,col,7,.6)
			_burst(sp,p,5.81,1.42+amount/g.maxhp()*8.)
		"T":
			var dist=minf((p.distance_to(at)+1.2) if foe!=null else 6.73*span,8.5*span)
			var to=_jump(dir,dist,col)
			_burst(sp,p,3.9,.76)
			_burst(sp,to,3.9,.78)
			b.hidden=maxf(b.hidden,.31)
		"M":
			_sequence(sp,4,.17,"strike",p,4.81,.32)
			_job(sp,.76,"strike",p,5.23,.46)
		"S":
			_burst(sp,p,5.94,.72)
			_job(sp,.47,"zone",p,8.42,.78)
		"C":
			fx.seal(at,6.4*span,col,7,1.08)
			_burst(sp,at,2.8,.93)
			fx.sparks(at,col,element,true)
			for i in 2:
				var radius=4.8+i*2.35
				_job(sp,.43*(i+1),"ring",at,radius,.81,Vector2(.93+i*2.3,0))
				for z in 6:
					var off=Vector2.UP.rotated(z*TAU/6.+.42*i)*span*radius*.68
					fx.missile(at,at+off,col,.43*(i+1),.6,.18,.19)
		"Y":
			for i in 5:
				var dest=at+Vector2.UP.rotated(i*TAU/5.)*span*2.09
				var wait=.41+i*.28
				fx.missile(dest+dir*1.8,dest,col,wait,1.17,6.3,.32)
				_job(sp,wait,"zone",dest,3.64,.39)
		"P":_trap(sp,true)
		"F":
			_cone(sp,9.3,.77,.81)
			_job(sp,.34,"breath",p,9.3,.68)
		"W":
			var count=ceili(4.*sp.time)
			_sequence(sp,count,.54,"whirl",at,5.62,.39)
			fx.whirl(at,col,count*.54,span)
		"V":
			for turn in [-1.,1.]:
				var off=dir.rotated(turn*.785)*6.73*span
				_ray(sp,at-off,at+off,1.31*span,.81)
		"H":
			var count=ceili(4.*sp.time)
			fx.seal(p,5.73*span,col,8,.91*count)
			_sequence(sp,count,.91,"well",p,5.73,.34)
		"I":
			for i in 4:
				var tip=p+dir*(2.15+i*2.45)*span
				_job(sp,.09+i*.19,"spike",tip,2.29,.87)
		"N":_orbit(sp,ceili(4.*sp.time),.42)
		"O":
			var count=ceili(6.*sp.time)
			fx.seal(at,1.54,col,6,count*.78)
			fx.make("shard",at,at,col,1.15,1.4,Vector3(.86,.95,.86),count*.78,0.,0.,TAU*1.7)
			_sequence(sp,count,.78,"turret",at,9.8,.32)
		"X":
			_burst(sp,at,3.2,.68)
			for i in 4:
				var pos=at+dir.rotated(i*PI*.5)*2.89*span
				fx.missile(at,pos,col,.37+i*.07,1.49,.62,.22)
				_job(sp,.37+i*.07,"zone",pos,3.12,.28)
		"J":
			var count=ceili(4.*sp.time)
			for i in count:_job(sp,.04+i*.62,"wall",at,1.66,.44,dir.orthogonal()*5.13*span)
		"U":_sequence(sp,3,.51,"drain",at,15.,.47)
		"Z":
			fx.seal(at,6.32*span,col,12,3.57*sp.time)
			_burst(sp,at,6.32,.93,"freeze")
		_:return false
	if extra>0:_job(sp,.59,"zone",at,3.26,.52)
	return true
