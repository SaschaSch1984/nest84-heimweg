extends RefCounted

# A day's plan depends on time and room alone. Geometry, including the
# collision footprint, is baked with the other room meshes before pathfinding.
const SHADE=["294656","473b53","573b37","264347","4d3e42","354567"]
const RIM=["5bdbe3","d1a2ff","ff964b","88fbb9","f7cf71","90caff"]
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var q
var tint:Color
var soft:Color
var rock:Color
var wet=false
var day=0
var seed_no=0

func gate(index):
	# A staggered passage, with a second breach on some days.
	var step=posmod(day+seed_no*2,3)
	var move=1+int((day/3+seed_no)%2)
	return (step+index*move)%3

func build(hall,turn):
	q=hall
	day=turn
	var wild=q.theme in ["karst","quell"]
	wet=q.theme=="quell"
	seed_no=11 if q.theme=="karst" else 12 if wet else q.tier
	var hue=posmod(seed_no+turn,6)
	if wild:
		q.tier=1 # stone walls with a vaulted ceiling
		hue=[0,5,1,3][turn%4] if wet else [4,2,1,5,3][turn%5]
	tint=Color(RIM[hue])
	soft=tint.lerp(Color.WHITE,.58)
	rock=Color(SHADE[hue])
	q.rng.seed=turn*230071+seed_no*643+113
	q.stone=rock
	q.marble=rock.lightened(.25)
	q._shell(24.,29.,14.,tint,true)
	q._space()
	var order=posmod(seed_no+turn,3)
	var places=[Vector2(-15,-21),Vector2(0,-21),Vector2(15,-21)]
	var turn_left=(turn+int(seed_no/2))%2==1
	q.eddy=Vector2(8 if turn_left else -8,22)
	q.mineral=places[order] if wild else Vector2(11 if turn_left else -11,-7)
	q.entry=Vector2((-1 if turn_left else 1)*4,23)
	var lanes=[-15.,0.,15.]
	# Horizontal bands between the ridges are kept completely open,
	# so every alcove has a traversable route to every other alcove.
	for j in 3:
		var col=gate(j)
		var center=lanes[col]
		var z=12.-j*12
		var inner=3.63+q._r(0.,.9)
		var left=center-inner
		var right=center+inner
		var split=posmod(turn+seed_no+j*2,4)==1
		var hole=lanes[(col+2)%3]
		if split and hole<center:
			ridge(-24.,hole-3.,z,wild)
			ridge(hole+3.,left,z,wild)
			ridge(right,24.,z,wild)
		elif split:
			ridge(-24.,left,z,wild)
			ridge(right,hole-3.,z,wild)
			ridge(hole+3.,24.,z,wild)
		else:
			ridge(-24.,left,z,wild)
			ridge(right,24.,z,wild)
		if wild:
			for i in 12:
				var p=Vector3(center+q._r(-inner,inner),14.,z+q._r(-1.,1.))
				var end=p-Y*q._r(3.,7.7)
				q._tube(p,end,q._r(.65,1.22),.04,q._tone(rock),6)
				if i%2==0:q._tube_lit(end+Y*.6,end,.08,.01,tint,5)
		else:
			q._arch(center,z,inner+.38,4.,0.,q.marble)
			q._crown(center,z,1.44,7.44)
		q._runes(center,z,2.38,36,1 if j==1 else 0)
		q._space()
		q._light(Vector3(center,3.8,z),tint,2.64,13.)
		for i in 8:
			var p=Vector3(center+q._r(-2.2,2.2),q._r(.4,6.8),z+q._r(-.91,.91))
			q._lit(p,Vector3(.048,.072,.044),soft,Basis(Z,.63))
			q._aura(p,.32,tint,.39)
	# Secrets are physically reachable without the auto-walker.
	if wild:
		for i in 3:
			var p=places[i]
			if i==order:
				q._arch(p.x,p.y-2.2,3.1,4.,0.,q.marble)
				q._crystals(p.x,p.y-4.,2.85)
			else:
				q._crystals(p.x,p.y-4.,1.23)
		q._arch(q.entry.x,27.8,2.4,3.3,PI,q.marble)
		q._space(q.entry.x,28.22,PI)
		q._door(0.,0.,false)
		q._space()
		drape()
		q.tier=0
	else:
		q.points={"stairs":places[order],"seal":places[(order+1)%3],"chest":places[(order+2)%3]}
		var count=[5,5,5,6,6,6,7,7,8,8][seed_no-1]
		var mirror=(-1. if turn_left else 1.)
		var guards=[Vector2(-14*mirror,17),Vector2(14*mirror,6),Vector2(-10*mirror,6),Vector2(1,-6),Vector2(-17*mirror,-6),Vector2(-4,-17),Vector2(8*mirror,-6),Vector2(4,-17)]
		for j in count:
			q.foes.append(guards[j])
		hallmarks()
	# Flattened entrance threshold, lit, with a source that reads from 20 m.
	q._runes(q.entry.x,q.entry.y,1.77,34)
	q._light(Vector3(q.entry.x,3.35,22.),Color("ffe5a0"),2.1,13.)
	q._space()
	q._done("Gänge nach dem Wechsel")

# Each floor carries its original work or worship into the new passages.
func hallmarks():
	for side in [-1,1]:
		var x=22.*side
		for z in [-18.,-6.,6.,18.]:
			match seed_no:
				1:
					q._sarcophagus(x,z,0.)
					q._torch(Vector3(x,1.54,z),.38)
				2,3:
					q._pool(x,z,2.95,6.8,seed_no==3)
					q._light(Vector3(x,1.9,z),Color("ff7227") if seed_no==3 else Color("4cbfe4"),2.91,8.)
					if seed_no==3:q._chain(Vector3(x,10.,z),Vector3(x*.66,13.,z-8.),4.)
				4,9:
					q._root(x,z,q._r(7.,11.1))
					if seed_no==9:
						for j in 4:q._toadstool(Vector3(x-side,0,z-1.6+j),q._r(.7,3.8))
				5,10:q._monolith(x,z,q._r(0,PI),q._r(5.,9.2))
				6:q._pillar(x,z,13.,true)
				7:q._crystals(x,z,2.53)
				8:
					q._shelf(x,z,side*-.5*PI,"books",6.4)
					q._lamp(Vector3(x,4.14,z))
	if seed_no==6:
		q._done("Uhrwerk")
		for j in [-12.,0.,12.]:
			for side in [-1,1]:
				q._cog(Vector3(7.*side,9.3,j+1.),2.66,18,.14*side)
				q._cog(Vector3(3.1*side,10.2,j+1.),1.46,10,-.25*side)
	if seed_no in [5,10]:
		for j in [-18.,-6.,6.,18.]:
			var center=Vector3(0.,11.57,j)
			q._runes(0.,j,3.47,48,1)
			for i in 40:
				var p=center+X.rotated(Y,TAU*i/40.)*4.8
				q._tube_lit(p,p-Y*(1.56 if i%5==0 else .44),.129,.01,tint,6)
				q._lit(p+Y*q._r(-2.,.4)+X*q._r(-2.,2.),Vector3(.09,.24,.08),soft,Basis(Z,.63))

func ridge(lo,hi,z,natural):
	var w=hi-lo
	if w<.45:return
	q._space()
	q._block((lo+hi)*.5,z,w,4.)
	var height=q._r(3.1,5.5) if natural else q._r(2.33,4.7)
	var count=ceili(w/2.1)
	var pitch=w/count
	for i in count:
		var h=height*q._r(.74,1.19)
		var p=Vector3(lo+pitch*(i+.5),0,z)
		var tall=Vector3(pitch*.68,h*.83,2.15)
		if natural:
			q._blob(p+Y*h*.41,tall,q._tone(rock),7)
			q._blob(p+Y*h*1.04,tall*.78,q._tone(rock.lightened(.07)),6)
			if i%2==0:
				q._tube(p+Y*h,p+Y*h*1.86,.86,.06,rock,6)
		else:
			q._box(p+Y*h*.5,Vector3(pitch-.017,h,3.86),q._tone(rock))
			q._box(p+Y*h,Vector3(pitch-.02,.35,4.),q._tone(q.marble))
			q._lit(p+Y*.5,Vector3(pitch,.053,3.9),tint)
			q._box(p+Y*.3,Vector3(pitch-.013,.28,4.),q._tone(q.marble))
		if i%2==0 or i in [0,count-1]:
			for d in [-1.,1.]:
				var base=p+Z*1.72*d
				for stem in 3:
					var v=base+Vector3(q._r(-.25,.25),0,q._r(-.14,.11))
					var tip=v+Vector3(q._r(-.34,.34),q._r(1.09,2.39),d*.41)
					q._tube(v,tip,.27,.005,tint.darkened(.24),5)
					q._tube_lit(v.lerp(tip,.52),tip,.103,.015,tint,6)
					if not stem:q._aura(tip,1.12,tint,.51)
		if wet or (i+day)%4==2:
			for d in [-1.,1.]:
				fungus(p+Z*d*1.87,q._r(.4,.9))
	q._done("Basaltrippe" if natural else "Sperrmauer")

func fungus(p,r):
	for i in 5:
		var v=p+X*q._r(-.6,.6)
		var h=q._r(.24,1.3)*r
		var top=v+Y*h+Z*q._r(-.21,.21)
		q._tube(v,top,.061,.03,soft,5)
		q._tube_lit(top+Y*.06,top,maxf(.13,h*.41),maxf(.11,h*.4),tint,7)
		q._tube(top+Y*.061,top+Y*h*.39,h*.41,.031,tint.darkened(.38),7)
		if i==1:q._aura(top,1.1,tint,.31)

func drape():
	for j in 95:
		var at=Vector3(q._r(-22,22),.011+float(j)*.00008,q._r(-27,27))
		q._disc(at,q._r(.31,2.64),q._r(.18,1.1),q._tone(rock,.22),9)
	for j in [-1,1]:
		for z in range(-27,29,3):
			var x=23.92*j
			var p=Vector3(x,0,z)
			q._blob(p+Y*6.2,Vector3(2.1,q._r(6.7,12.4),2.6),q._tone(rock),7)
			q._block(x,z,3.86,3.)
			if z%2:
				q._tube(p-Y,p+Y*q._r(3.,8.)-X*j,q._r(.91,2.),.11,rock.lightened(.14),7)
				fungus(p-X*j*1.87,1.13)
	# Curtains of calcite, translucent strands, giant stalactites overhead.
	for i in 144:
		var p=Vector3(q._r(-23,23),14.,q._r(-27,27))
		var low=p-Y*q._r(1.,8.7)
		q._tube(p,low,q._r(.53,1.97),.02,q._tone(rock.lightened(.075)),6)
		if wet and i%3==0:
			q._tube_lit(low+Y*.39,low,.039,.005,soft,5)
			q._disc(Vector3(low.x,.025,low.z),q._r(.29,1.34),q._r(.21,.56),Color("346782"))
			q._lit(Vector3(low.x,.034,low.z),Vector3(.52,.026,.057),tint,Basis(Y,.23))
	for i in 40:
		var b=Vector3(-23+i*1.19,0,-28.5)
		q._tube(b,b+Y*q._r(4.,12.),1.8,.16,rock,7)
		if wet:
			for j in 3:
				var p=b+Z*.96+X*j*.33
				q._tube_lit(p,p+Y*q._r(1.3,10.),q._r(.09,.2),.034,tint.darkened(.19+j*.17),5)
	q._space()
