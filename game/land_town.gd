extends RefCounted
## Detail pass for the southern crossing and the old market.
## Build from scratch with an offline mesh builder and its own RNG.
## All animated meshes run on the GPU. The town has no physics bodies.
const Builder=preload("res://land.gd")
const Grove=preload("res://land_grove.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const IRON=Color("302935")
const OAK=Color("613928")
const WALNUT=Color("774732")
const CEDAR=Color("a76a43")
const BRASS=Color("c48c50")
const GOLD=Color("f7c570")
const PORCELAIN=Color("ffe5b6")
const COBALT=Color("205675")
const VERMILION=Color("c84c36")
const MOSS=Color("456153")
const WINE=Color("874235")
const HONEY=Color("ffb448")
var b
var root
var fabric
var weave=ShaderMaterial.new()
var lamps:PackedVector3Array=[]
var art
var birds
var air=ShaderMaterial.new()
var smoke:PackedVector3Array=[]

func _seal(title:String,shadow:bool=true,limit:float=79.)->void:
	b._done(title,shadow)
	var part=b.get_child(-1)
	b.remove_child(part)
	part.material_override=art
	part.visibility_range_end=limit
	root.add_child(part)

func _place(batch,material,title,range_end=92.):
	var model=MeshInstance3D.new()
	model.name=title
	model.mesh=batch.mesh(material)
	model.visibility_range_end=range_end
	model.extra_cull_margin=1.1
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	root.add_child(model)
	return model

## Aurecanto's sun above the hills. The outline follows the pointed hem.
func _standard()->ImageTexture:
	var design:='<svg xmlns="http://www.w3.org/2000/svg" width="384" height="768" viewBox="0 0 384 768">'
	design+='<rect width="384" height="768" fill="#133b59"/>'
	design+='<path d="M7 0 H377 V741 L192 760 7 741Z" fill="#d5974f"/>'
	design+='<path d="M14 0 H370 V712 L192 748 14 712Z" fill="#144866"/>'
	design+='<path d="M25 35 H359 V686 L192 735 25 686Z" fill="#1d5e75" stroke="#efbc66" stroke-width="3"/>'
	design+='<path d="M29 40 H355 V633 L192 710 29 633Z" fill="#15435f" stroke="#123956" stroke-width="6"/>'
	design+='<path d="M26 40 L192 131 358 40 M26 55 L192 149 358 55 M26 652 L192 727 358 652" fill="none" stroke="#ecb05e" stroke-width="5"/>'
	design+='<path d="M192 69 L215 94 192 119 169 94Z M192 616 L212 640 192 669 172 640Z" fill="#ffda91"/>'
	for h in [155,187,492,525,560]:
		design+='<circle cx="192" cy="%d" r="6" fill="#ffe0a2"/>'%h
	design+='<g transform="translate(192 320)">'
	design+='<circle r="75" fill="#155672" stroke="#d59447" stroke-width="8"/><circle r="64" stroke="#fdd988" stroke-width="4" fill="none"/>'
	for i in 16:
		var ln:int=148 if i%4==0 else (119 if i%2==0 else 96)
		design+='<path transform="rotate(%.1f)" d="M-12 -82 L0 -%d 12 -82 0 -87Z" fill="#f2bc62"/>'%[i*22.5,ln]
	design+='<path d="M0 -63 L16 -16 65 0 16 16 0 63 -16 16 -65 0 -16 -16Z" fill="#ffe2a3"/>'
	design+='<path d="M0 -33 L12 -8 33 0 11 8 0 33 -11 8 -33 0 -12 -8Z" fill="#ad6b2e"/></g>'
	for dir in [-1,1]:
		design+='<g transform="translate(192 0) scale(%d,1)">'%dir
		design+='<path d="M14 459 Q106 409 148 360 Q129 457 82 477 Q91 461 91 447 Q56 467 14 459Z M26 507 Q107 476 131 451 Q120 527 19 545 Q49 525 60 510Z M14 584 Q89 556 142 519 Q134 566 26 614Z" fill="#dea055"/></g>'
	design+='</svg>'
	var img:=Image.new()
	img.load_svg_from_string(design)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _hem(p:Vector3,w:float,h:float,col:Color,standard:bool,slope:float=0.):
	var cols:=16 if standard else 4
	var rows:=18 if standard else 4
	var i:int=fabric.pts.size()
	var dye:=col
	dye.a=1. if standard else .72
	for j in rows+1:
		for k in cols+1:
			var u:=float(k)/cols
			var v:=float(j)/rows
			var hy:=h*(1.-absf(u-.5)*.4) if standard else h
			var taper:=1. if standard else 1.-v*.97
			var q:=p+X*w*(u-.5)*taper-Y*v*hy+Y*slope*(u-.5)*(1.-v)
			fabric.add(q,Z,dye,Vector2(u,v))
			if j and k:fabric.ix.append_array([i-cols-2,i-1,i,i-cols-2,i,i-cols-1])
			i+=1

func _light(p:Vector3):
	lamps.append(b.origin+b.orient*p)
	b._tube(p-Y*.22,p+Y*.19,.112,.166,HONEY,6)
	b._tube(p-Y*.23,p-Y*.194,.146,.146,BRASS,6)
	b._tube(p-Y*.34,p-Y*.23,.017,.163,IRON,6)
	b._tube(p+Y*.19,p+Y*.23,.205,.211,BRASS,6)
	b._tube(p+Y*.23,p+Y*.4,.216,.038,IRON,6)
	for i in 6:
		var t:=TAU*i/6.
		var v:=Vector3(cos(t),0,sin(t))
		b._beam(p+v*.11-Y*.21,p+v*.167+Y*.19,.021,IRON)

func _string(a:Vector3,d:Vector3,dip:float,count:int):
	var palette:=[VERMILION,Color("d99b42"),Color("308680"),COBALT,Color("ac3541")]
	var p:=a
	for k in count:
		var u:=(k+1.)/count
		var q:=a.lerp(d,u)-Y*dip*sin(u*PI)
		b._beam(p,q,.029,OAK)
		var mid:=(p+q)*.5
		if k%6==2:
			b._tube(mid-Y*.21,mid,.016,.016,IRON,4)
			_light(mid-Y*.61)
		else:
			var width:=absf(p.x-q.x)*.89
			_hem(mid,width,b._r(.58,.88),palette[k%5],false,(q.y-p.y)*.89)
			for side:int in [-1,1]:
				var pin:=mid+X*width*.4*side+Y*(q.y-p.y)*side*.356
				b._beam(pin-Y*.04,pin+Y*.12,.028,BRASS)
		p=q

func _bridge():
	for side:int in [-1,1]:
		for z in [17.6,26.4]:
			var p:=Vector3(side*4.91,5,z)
			_hem(p,1.31,2.84,Color.WHITE,true)
			b._tube(p-X*.83,p+X*.83,.044,.044,BRASS)
			for s:int in [-1,1]:
				b._blob(p+X*.85*s,Vector3.ONE*.083,GOLD)
			var pole:=Vector3(side*4.22,0,z)
			b._beam(pole+Y*5.42,pole+Y*5.+X*side*1.36,.026,IRON)
			for j in [1.73,2.56,4.92,5.32]:
				b._tube(pole+Y*j,pole+Y*(j+.094),.093,.085,BRASS)
			var lantern:=Vector3(side*3.86,1.9,z)
			lamps.append(lantern)
			for axis:Vector3 in [X,-X,Z,-Z]:
				var v:=axis.cross(Y)
				for s:int in [-1,1]:
					b._beam(lantern+axis*.165-v*.128+Y*.19*s,lantern+axis*.165+v*.128-Y*.19*s,.018,IRON)
				var pin:=lantern+axis*.251-Y*1.19
				b._box(pin,Vector3(.32,.32,.32),BRASS,Basis(axis,.7854))
				b._box(pin+axis*.068,Vector3(.24,.24,.24),COBALT,Basis(axis,.7854))
				b._box(pin+axis*.112,Vector3(.19,.19,.19),GOLD)
			for j in [.18,.31,.99,1.33]:
				b._box(lantern-Y*(1.9-j),Vector3(.817,.075,.817),Color("8b7666"))
		for i in 5:
			var p:=Vector3(3.86*side,.85,18.55+i*1.725)
			b._tube(p,p+Y*.34,.046,.046,IRON,6)
			b._tube(p,p+Y*.075,.118,.074,BRASS)
			b._blob(p+Y*.35,Vector3.ONE*.081,GOLD)
			if i==4:continue
			for j in 6:
				var a:=p+Y*(.3-.195*sin(j*PI/6.))+Z*(1.725*j/6.)
				var end:=p+Y*(.3-.195*sin((j+1)*PI/6.))+Z*(1.725*(j+1)/6.)
				b._beam(a,end,.028,IRON)
	_string(Vector3(-4.22,5.35,17.6),Vector3(4.22,5.35,17.6),.61,11)
	_seal("Messingstege")
	# Keep the stream used by the rest of the town completely independent.
	var town_rng:RandomNumberGenerator=b.rng
	b.rng=RandomNumberGenerator.new()
	b.rng.seed=815110
	_river_stonework()
	_seal("Sonnenbogen",true,58.)
	_causeway()
	_banks()
	_seal("Sonnensteg",false,46.)
	b.rng=town_rng

# Dressed limestone voussoirs follow a shallow arch on each flank.
# The corbels and the cutwater stones sit outside the existing parapets.
func _river_stonework():
	var stone:=Color("d4b992")
	var slate:=Color("79726b")
	for side:int in [-1,1]:
		var outside:=X*side
		var wall:=Vector3(4.09*side,0,22)
		for i in range(-10,11):
			var t:=float(i)/10.5
			var key:=i==0
			var p:=wall+Z*(3.46*t)+Y*(.332-1.10*t*t)
			var tilt:=Basis(X,atan(.636*t))
			var span:=.317*sqrt(1.+.404*t*t)
			b._box(p,Vector3(.32 if key else .22,.52 if key else .227,span),b._tone(stone,.078),tilt)
			b._box(p-tilt.y*.127,Vector3(.265,.055,span),slate,tilt)
		var shield:=wall+Y*.35+outside*.183
		b._box(shield,Vector3(.083,.4,.4),BRASS,Basis(X,PI*.25))
		b._box(shield+outside*.046,Vector3(.055,.327,.327),COBALT,Basis(X,PI*.25))
		b._tube(shield+outside*.075,shield+outside*.094,.099,.085,GOLD,8)
		for end:int in [-1,1]:
			var foot:=wall+Z*end*3.512
			b._box(foot-Y*.23,Vector3(.65,1.66,.72),slate)
			for i in 4:
				b._box(foot+Y*(.366-i*.35),Vector3(.73,.334,.79),b._tone(stone,.095))
			b._box(foot+Y*.59,Vector3(.82,.13,.86),stone)
			var edge:=Vector3(4.45*side,0,22+5.86*end)
			for k:int in [-1,1]:
				var post:=edge+Z*k*1.12
				b._box(post+Y*.27,Vector3(.308,.54,.308),slate)
				b._box(post+Y*.538,Vector3(.345,.08,.345),stone)
				b._box(post+Y*.989,Vector3(.286,.082,.286),BRASS)
				b._tube(post+Y*1.18,post+Y*1.32,.19,.04,IRON,4)
				b._tube(post+Y*1.31,post+Y*1.4,.064,0.,GOLD,6)
				b._beam(post+Y*.50,post-Z*k*.4+Y*.82,.094,CEDAR)
			for k in range(-1,2):
				var center:=edge+Y*.62+Z*k*.443
				b._box(center,Vector3(.09,.302,.302),BRASS,Basis(X,PI*.25))
				b._box(center,Vector3(.106,.239,.239),COBALT,Basis(X,PI*.25))

# A flat, inlaid sun picked out in contrasting half-rays, matching the standard.
# The existing walkable stones reach y=.008. No raised geometry on the route.
func _causeway():
	var center:=Vector3(0,.015,22)
	var lapis:=Color("266080")
	var deep:=Color("23394a")
	var light:=Color("f4d28c")
	var sand:=Color("bc854c")
	b._disc(center,1.64,1.64,deep,64)
	for i in 64:
		var theta:=TAU*i/64.
		var a:=Vector3(cos(theta),0,-sin(theta))
		var e:=a.rotated(Y,TAU/64.-.01)
		var tile:=center+Y*.003
		b._quad(tile+a*1.42,tile+a*1.61,tile+e*1.61,tile+e*1.42,b._tone(light if i%2 else sand,.075))
		b._quad(tile+a*.36,tile+a*1.35,tile+e*1.35,tile+e*.36,b._tone(lapis,.096))
	for i in 16:
		var ray:=X.rotated(Y,TAU*i/16.)
		var tangent:=Y.cross(ray)
		var tip:=center+Y*.007+ray*(1.546 if i%4==0 else 1.21 if i%2==0 else .898)
		var base:=center+Y*.007+ray*.362
		var width:=.142 if i%2==0 else .087
		b._tri(base-tangent*width,tip,base,light)
		b._tri(base,tip,base+tangent*width,sand)
	b._disc(center+Y*.009,.386,.386,deep,24)
	b._disc(center+Y*.012,.307,.307,light,24)
	b._face(center+Y*.015,(Z+X)*.135,(X-Z)*.135,lapis)
	for side:int in [-1,1]:
		var p:=Vector3(side*3.024,.016,22)
		b._face(p,Z*4.25,X*.198,deep)
		for k:int in [-1,1]:
			b._face(p+X*k*.166+Y*.003,Z*4.23,X*.016,sand)
		for i in range(-9,10):
			var q:=p+Z*i*.445+Y*.003
			b._face(q,(Z+X)*.074,(X-Z)*.074,b._tone(lapis if i%2 else light,.08))
			if i%2==0:b._face(q+Y*.003,Z*.041,X*.041,deep)

# Marginal plants grow only along the slow banks, leaving the channel clear.
func _banks():
	for side:int in [-1,1]:
		for end:int in [-1,1]:
			for d:float in [4.78,5.37,7.17,10.8,11.43,15.78]:
				var foot:=Vector3(side*d,-.88,22.+end*b._r(3.13,3.55))
				for j in 17:
					var v:=X.rotated(Y,b._r(0.,TAU))
					var w:Vector3=Y.cross(v)*b._r(.023,.039)
					var bottom:Vector3=foot+v*b._r(.0,.32)
					var h:float=b._r(.43,1.18)
					var mid:=bottom+Y*h*.72+v*.154
					var tip:Vector3=bottom+Y*h+v*b._r(.22,.56)
					var color:=Color("436846").lerp(Color("acc357"),b._r(0.,1.))
					for face:int in [-1,1]:
						var u:=w*face
						b._quad(bottom-u,bottom+u,mid+u,mid-u,color.darkened(.22))
						b._tri(mid-u,mid+u,tip,color)
				for k in 4:
					var base:=foot+Vector3(b._r(-.31,.31),0.,b._r(-.15,.15))
					var top:=base+Vector3(side*b._r(-.146,.146),b._r(.93,1.29),b._r(-.075,.075))
					b._tube(base,top,.019,.012,MOSS,4)
					if k%2==0:
						b._tube(top-Y*.21,top-Y*.028,.045,.039,Color("824327"),5)
						continue
					var tint:=Color("aa87f1") if end*side==1 else Color("f6bb3c")
					_iris(top,tint,float(k))

func _iris(p:Vector3,tint:Color,angle:float):
	# A folded set of three falls and three upright standards.
	for j in 6:
		var v:=X.rotated(Y,TAU*j/6.+angle)
		var up:=j%2==0
		var edge:=Y.cross(v)*(.042 if up else .057)
		var waist:=p+v*.061+Y*(.068 if up else .036)
		var tip:=p+v*(.053 if up else .142)+Y*(.15 if up else -.066)
		var fold:=waist+(-v if up else Y)*.027
		var hue:=tint.lightened(.21) if up else tint
		for side:int in [-1,1]:
			var outer:=waist+edge*side
			var shade:=hue if side<0 else hue.darkened(.12)
			b._tri(p,outer,fold,shade)
			b._tri(p,fold,outer,shade)
			b._tri(outer,tip,fold,shade.lightened(.1))
			b._tri(outer,fold,tip,shade.lightened(.1))
	b._tube(p,p+Y*.081,.023,.037,GOLD,4)

## All these details share the counter's vertex buffer. A folded, two-sided
## leaf also works for the narrow petals of the geraniums on the bridge.
func _fold(a:Vector3,d:Vector3,w:Vector3,crease:Vector3,c:Color):
	var mid:=a+d*.53
	var end:=a+d
	for s:int in [-1,1]:
		var edge:=mid+w*s
		var tint:=c if s==1 else c.darkened(.21)
		b._tri(a,edge,mid+crease,tint)
		b._tri(mid+crease,edge,end,tint)
		b._tri(a,mid+crease,edge,tint)
		b._tri(mid+crease,end,edge,tint)

func _bloom(o:Vector3,normal:Vector3,wide:Vector3,size:float,dye:Color,phase:float):
	var top:=normal.cross(wide)
	for i in 5:
		var theta:=phase+TAU*i/5.
		var v:=wide*cos(theta)+top*sin(theta)
		_fold(o,v*size+normal*size*.34,normal.cross(v)*size*.38,normal*size*.11,dye)
	b._blob(o+normal*size*.18,Vector3.ONE*size*.225,HONEY,4)

## A woven runner drops from the lip of the stall. The gold border and the
## four pointed petals are actual silhouette geometry, with no text decals.
func _runner(x:float,dye:Color,cup:Color):
	var c:=Vector3(x,.79,.555)
	b._face(c,X*.302,Y*.38,dye)
	b._tri(c-X*.302-Y*.38,c-Y*.56,c+X*.302-Y*.38,dye)
	b._face(c+Y*.38-Z*.051,X*.302,-Z*.052,dye)
	for s:int in [-1,1]:
		var low:=c+X*.266*s-Y*.363
		var edge:=c+X*.266*s+Z*.005
		b._face(edge,X*.014,Y*.37,GOLD)
		b._face(edge-X*.032*s,X*.004,Y*.37,BRASS)
		b._beam(low+Z*.005,c+Z*.005-Y*.517,.021,GOLD)
		b._blob(edge+Y*.335-Z*.013,Vector3.ONE*.038,GOLD,5)
		for dy in [-.27,-.32,.27]:
			b._face(c+Z*.005+X*.12*s+Y*dy,X*.12,Y*.005,BRASS)
	var hub:=c+Z*.012-Y*.016
	for i in 8:
		var v:=X*cos(PI*i*.25)+Y*sin(PI*i*.25)
		var w:=Z.cross(v)
		var len:=.196 if i%2==0 else .153
		var p:=hub+v*.046
		b._quad(p,hub+v*.105-w*.033,hub+v*len,hub+v*.105+w*.033,GOLD if i%2==0 else cup)
	b._face(hub,(X+Y)*.025,(Y-X)*.025,cup)
	b._tube(c-Y*.622,c-Y*.531,.038,.013,GOLD,6)
	b._blob(c-Y*.528,Vector3.ONE*.022,HONEY,4)

## Two separate rails support the striped awning and tied produce underneath.
func _garlands(herbs:bool):
	for s:int in [-1,1]:
		var end:=Y*2.35+Z*1.35*s
		b._beam(end-X*2.19,end+X*2.19,.043,OAK)
	var beam:=Y*2.475+Z*.48
	b._beam(beam-X*1.96,beam+X*1.96,.06,WALNUT)
	for s:int in [-1,1]:
		b._beam(beam+X*1.93*s,beam+X*1.93*s-Z*.5,.06,WALNUT)
	for i in 6:
		var p:=beam+X*((i-2.5)*.51+(.18 if i>2 else -.18))
		var knot:=p-Y*(.251+.11*absf(sin(i*2.)))
		b._tube(p,knot,.009,.009,HONEY,4)
		b._tube(knot,knot+Y*.054,.048,.024,BRASS,6)
		for j in 5:
			var dir:=X*cos(TAU*j*.2)+Z*sin(TAU*j*.2)
			var tip:=knot+dir*.083-Y*(.124+.091*sin(.8+i+j*1.27))
			var col:=Color("c296ed") if i%2 else Color("94b653")
			_fold(knot,tip-knot-Y*.031,dir.cross(Y)*.033,dir*.023,Color("79a251"))
			if herbs:
				b._blob(tip,Vector3(.058,.093,.052),b._tone(col,.17),4)
				b._blob(tip-Y*.067,Vector3(.034,.06,.035),b._tone(col,.11),4)
			else:
				var skin:=Color("f06830") if i%3==0 else Color("e03029")
				b._blob(tip,Vector3(.052,.073,.052),skin,5)
				b._tube(tip,tip-Y*.168+X*.063,.044,0.,skin,5)

func _orchard_fruit(p:Vector3,kind:int,dye:Color):
	var leaf:=Color("83a33a")
	var top:=p+Y*.105
	if kind==2:
		b._blob(p-Y*.01,Vector3(.128,.128,.123),dye,7)
		b._tube(p+Y*.045,p+Y*.179,.097,.046,dye,6)
		top+=Y*.067
	elif kind==3:
		# Four dark berries and one stem share a bunch.
		for k in 3:
			var dir:=X*cos(TAU*k/3.)+Z*sin(TAU*k/3.)
			b._blob(p+dir*.078,Vector3(.074,.096,.073),b._tone(dye,.2),5)
		b._blob(p+Y*.088,Vector3.ONE*.081,dye.lightened(.11),5)
		top+=Y*.035
	else:
		b._blob(p,Vector3(.133,.125,.129),dye,8)
	var dir:=Vector3(cos(p.x*11.+p.z),0,sin(p.x*11.+p.z))
	var stem:=top+Y*.065+dir*.026
	b._beam(top-Y*.014,stem,.014,WALNUT)
	_fold(stem-Y*.019,dir*.146+Y*.04,dir.cross(Y)*.046,Y*.032,leaf)

func _canopy(c:Color):
	for j in 9:
		var d:=c if j%2==0 else PORCELAIN
		d.a=.12
		var a:Vector3=b.origin
		var rot:Basis=b.orient
		var i:int=fabric.pts.size()
		for r in 17:
			for k in 9:
				var u:=k*.125
				var v:=minf(r/13.,1.)
				var x:=(j-4.5+u)*.5
				var z:=-1.38+v*2.76
				var y:=2.46+.76*sin(PI*v)+.1*(1.-v)-.08*(1.-x*x*.199)-.024*sin(PI*u)
				var nrm:=Vector3(0,1,-.82*cos(PI*v)).normalized()
				var tint:=d
				var coord:=Vector2(u,v)
				if r>=14:
					var frac:float=[.76,.86,1.][r-14]
					y-=(.182+sqrt(1.-pow(u*2.-1.,2.))*.132)*frac
					z+=.033*frac
					tint.a=.39
					coord.y=.76 if r==14 else .89
					nrm=Z
				fabric.add(a+rot*Vector3(x,y,z),rot*nrm,tint,coord)
				if k and r:fabric.ix.append_array([i-10,i-9,i,i-10,i,i-1])
				i+=1

func _booth(x:float,z:float,herbs:bool=false):
	b._space(x,z,PI*.5 if herbs else 0.)
	var c:=Color("387e76") if herbs else VERMILION
	_canopy(c)
	b._b(0,.58,0,4,.93,.87,OAK)
	for k in 18:
		b._b((k-8.5)*.22,.55,0,.209,.92,.905,b._tone(CEDAR,.16))
	for k in [.13,.95]:
		b._b(0,k,0,4.09,.106,.977,WALNUT)
	for k in 6:
		b._b(0,1.11,(k-2.5)*.18,4.22,.128,.176,b._tone(CEDAR))
	_garlands(herbs)
	for s:int in [-1,1]:
		_runner(s*1.303,c.darkened(.34),PORCELAIN)
		# Openwork trim bridging the small space between the runners.
		for k in 2:
			var pin:=Vector3(.237*s+k*.464*s,.543,.472)
			var h:=X*.167
			var w:=Y*.229
			for dx in [-h,h]:
				b._beam(pin+dx,pin+w,.027,BRASS)
				b._beam(pin+dx,pin-w,.027,BRASS)
			b._face(pin,(X+Y)*.05,(Y-X)*.05,GOLD)
			b._face(pin+Z*.008,(X+Y)*.032,(Y-X)*.032,c)
	b._b(0,3.124,0,4.5,.1,.132,OAK)
	for s:int in [-1,1]:
		var p:=X*1.96*s
		b._box(p+Y*1.63,Vector3(.133,3.24,.146),WALNUT)
		for y in [.11,.24,.94,1.31,2.5,3.14]:
			b._tube(p+Y*y,p+Y*(y+.047),.129,.129,BRASS)
		b._tube(p+Y*3.21,p+Y*3.49,.082,.0,GOLD)
		for side:int in [-1,1]:
			b._beam(p+Y*2.07,p+Y*2.33+Z*1.36*side,.062,OAK)
			b._beam(p+Y*3.19,p+Y*2.36+Z*1.36*side,.065,WALNUT)
		b._tube(p+Y*2.36+Z*.82,p+Y*2.63+Z*.82,.019,.019,IRON)
		_light(p+Y*1.96+Z*.82)
	for j in 4:
		var p:=X*((j-1.5)*.91)+Y*1.191
		for s:int in [-1,1]:
			b._box(p+Y*.095+Z*.414*s,Vector3(.872,.19,.038),b._tone(CEDAR))
			b._box(p+Y*.095+X*.416*s,Vector3(.045,.19,.85),CEDAR)
			for side:int in [-1,1]:
				b._box(p+Y*.11+X*.377*s+Z*.417*side,Vector3(.052,.227,.072),WALNUT)
		var dye:Color=[Color("de2927"),Color("ffa822"),Color("acc742"),Color("6b3461")][j]
		for k in 13:
			var q:=p+Y*(.338 if k>8 else .167)
			q+=X*((k%3-1)*.243 if k<9 else (.5-k%2)*.24)
			q+=Z*((floorf(k/3.)-1)*.234 if k<9 else (.5-floorf((k-9)/2.))*.24)
			q+=Vector3(b._r(-.02,.02),b._r(-.02,.02),b._r(-.021,.021))
			if herbs and j%2==0:
				if k>=9:continue
				dye=Color("2aa594") if j==2 else Color("de6e28")
				b._tube(q-Y*.16,q+Y*.051,.083,.102,dye)
				b._tube(q+Y*.051,q+Y*.139,.101,.042,dye)
				b._tube(q+Y*.139,q+Y*.23,.046,.046,GOLD)
				b._tube(q+Y*.23,q+Y*.27,.038,.03,WALNUT)
				b._tube(q-Y*.06,q+Y*.031,.102,.107,PORCELAIN)
				b._face(q+Z*.109,(X+Y)*.035,(Y-X)*.035,COBALT if j==2 else WINE)
			elif herbs:
				b._blob(q,Vector3(.143,.17,.138),b._tone(MOSS,.26),5)
				var up:=(Y+Z).normalized()
				for s:int in [-1,1]:
					_fold(q+Y*.028,X*.126*s+Y*.222,Z*.074,Z*.052,Color("8da636"))
				_bloom(q+up*.132,up,X,.125,Color("c291db") if j==3 else HONEY,q.x*4.)
			else:
				_orchard_fruit(q,j,b._tone(dye,.11))
	_seal("Kraeuterstand" if herbs else "Obststand")

func create(surface,walk):
	b=Builder.new()
	b.rng.seed=771235
	root=Node3D.new()
	root.name="Altstadt"
	art=surface
	fabric=Grove.Batch.new()
	_bridge()
	_booth(3.9,-7.2)
	_booth(-7,1.5,true)
	_string(Vector3(-11.8,5.93,3.32),Vector3(6.7,5.98,3.32),1.32,23)
	_seal("Lichterkette",false)
	_facades()
	_approaches(walk)
	_roof_banners()
	_lamplight(surface,walk)
	_air()
	_swallows()
	_planters()
	weave.shader=preload("res://land_loom.gdshader")
	weave.set_shader_parameter("silk",_standard())
	_place(fabric,weave,"Tuchwerk")
	fabric=null
	b.free()
	b=null
	return root

func light(dusk:float,weather:int):
	birds.visible=dusk<.91 and weather in [0,4]
	air.set_shader_parameter("dusk",dusk)
	air.set_shader_parameter("wet",1. if weather in [1,3] else 0.)
	weave.set_shader_parameter("wind",[1.,1.24,.86,1.66,.94][weather])

func _enamel(badge:int)->Color:
	return [COBALT,Color("155771"),Color("9b3824"),Color("226453")][badge]

## Hand-cut brass bezels. All faces go into the existing wall batch.
func _inlay(c:Vector3,right:Vector3,up:Vector3,col:Color):
	b._quad(c-right,c-up,c+right,c+up,col)

func _emblem(p:Vector3,facing:Vector3,horizontal:Vector3,size:float,pattern:int=0):
	var v:=horizontal*size
	var up:=Y*size
	# Only the outer shell and visible bezels are needed for a wall-mounted plaque.
	var ring:=p-facing*.086
	var prev:=v
	for i in 16:
		var theta:float=(i+1)*TAU/16.
		var next:=v*cos(theta)+up*sin(theta)
		b._quad(ring+prev*1.14-facing*.033,ring+next*1.14-facing*.033,ring+next*1.14,ring+prev*1.14,OAK)
		b._quad(ring+prev*1.14,ring+next*1.14,ring+next*1.026+facing*.038,ring+prev*1.026+facing*.038,WALNUT)
		var bevel:=p-facing*.048
		b._quad(bevel+prev*1.026,bevel+next*1.026,bevel+next*.93+facing*.029,bevel+prev*.93+facing*.029,BRASS)
		var paint:=p-facing*.019
		b._tri(paint,paint+prev*.93,paint+next*.93,_enamel(pattern))
		prev=next
	for i in 12:
		var theta:=i*TAU/12.
		var ray:=v*cos(theta)+up*sin(theta)
		var tangent:=up*cos(theta)-v*sin(theta)
		_inlay(p+ray*.979-facing*.025,ray*.034,tangent*.053,PORCELAIN)
	match pattern:
		1: # Guild. Crossed swords and a two-tone shield.
			for s:int in [-1,1]:
				var k:=v*s
				var blade:=k*.57+up*.58
				var guard:=k*.58-up*.57
				b._beam(p-blade,p+blade*.91,.054,GOLD)
				b._beam(p-blade*.59-guard*.29,p-blade*.59+guard*.29,.051,GOLD)
			var crest:=p+facing*.05
			b._quad(crest-v*.403+up*.29,crest-v*.341-up*.24,crest+v*.341-up*.24,crest+v*.403+up*.29,GOLD)
			b._tri(crest-v*.341-up*.24,crest-up*.523,crest+v*.341-up*.24,BRASS)
			_inlay(crest+facing*.006,v*.205,up*.215,COBALT)
		2: # Forge. The hammer and anvil are readable straight on and from the lane.
			b._beam(p-v*.46-up*.004,p+v*.178+up*.54,.054,GOLD)
			b._beam(p-v*.028+up*.673,p+v*.36+up*.212,.122,PORCELAIN)
			b._quad(p-v*.581-up*.085,p-v*.296-up*.34,p+v*.29-up*.34,p+v*.706-up*.085,GOLD)
			b._quad(p-v*.143-up*.309,p-v*.26-up*.533,p+v*.253-up*.533,p+v*.143-up*.309,BRASS)
			b._face(p-up*.569,v*.465,up*.075,GOLD)
			_inlay(p-v*.514+up*.367,v*.081,up*.164,PORCELAIN)
		3: # Tavern. Raised pewter tankard, banded in gold.
			var mug:=p-v*.092
			b._tube(mug-up*.476,mug+up*.276,size*.34,size*.286,GOLD)
			for y:float in [-.46,.18]:
				b._tube(mug+up*y,mug+up*(y+.075),size*.357,size*.357,BRASS,6)
			b._tube(mug+up*.27,mug+up*.434,size*.305,size*.314,PORCELAIN)
			b._beam(p+v*.18+up*.19,p+v*.51+up*.15,.051,GOLD)
			b._beam(p+v*.51+up*.15,p+v*.51-up*.231,.051,GOLD)
			b._beam(p+v*.51-up*.231,p+v*.18-up*.231,.051,GOLD)
		_:
			for j in 8:
				var u:=j*PI*.25
				var ray:=v*cos(u)+up*sin(u)
				var right:=v*sin(u)-up*cos(u)
				b._tri(p+ray*.807,p+ray*.203-right*.173,p+ray*.203+right*.173,GOLD)
			b._tube(p-facing*.021,p+facing*.022,size*.304,size*.304,GOLD,12)

func _boardsign(p:Vector3,badge:int):
	b._beam(p,p+Z*1.74,.083,IRON)
	b._beam(p-Y*.58,p+Z*.58,.083,IRON)
	b._blob(p+Z*1.76,Vector3.ONE*.083,BRASS)
	for s:int in [-1,1]:
		var chain:=p+Z*(1.15+s*.214)
		b._tube(chain-Y*.46,chain,.021,.021,IRON,4)
		b._tube(chain-Y*.136,chain-Y*.055,.046,.046,GOLD,6)
	var center:=p+Z*1.15-Y*.836
	b._tube(center-X*.09,center+X*.09,.54,.54,WALNUT,16)
	for s:int in [-1,1]:
		_emblem(center+X*.18*s,X*s,-Z*s,.465,badge)
	# Wrought-iron scroll on top of the projecting bracket.
	var prev:=p+Z*.28
	for i in 11:
		var angle:=PI*.172*i
		var point:=p+Y*.165+Z*.88+(Z*sin(angle)-Y*cos(angle))*(.335-.022*i)
		if i<2:point.y=maxf(point.y,p.y)
		b._beam(prev,point,.038,IRON)
		prev=point
	b._tube(prev-Y*.042,prev+Y*.042,.061,.03,BRASS,6)

## The overdoor colours identify each shop from the square. No lettering is
## baked into the woodwork, so the motifs also work with other languages.
func _portal(front:float,badge:int):
	var dye:=_enamel(badge)
	var crest:=Vector3(0,2.833,front+.516)
	b._box(crest-Z*.057,Vector3(2.35,.476,.152),IRON)
	b._box(crest+Z*.027,Vector3(2.28,.417,.027),dye)
	for s:int in [-1,1]:
		b._box(crest+Z*.055+Y*.181*s,Vector3(2.264,.022,.03),BRASS)
		var tip:=crest+X*1.214*s+Y*.132
		b._beam(crest+Y*.405,tip,.143,WALNUT)
		b._beam(crest+Y*.391+Z*.081,tip+Z*.081,.042,BRASS)
		# Crescent chain of brass petals below the little gable.
		for k in 4:
			var leaf:=crest+X*s*(.572+.138*k)+Z*.06
			var h:=.128-.018*k
			_inlay(leaf,X*.062,Y*h,GOLD)
			_inlay(leaf+Z*.007,X*.033,Y*h*.631,dye.darkened(.29))
		# Hand-forged hinges, bosses and ring handles on the two door leaves.
		for y:float in [.46,2.04]:
			var plate:=Vector3(.51*s,y,front+.311)
			b._box(plate,Vector3(.703,.076,.031),IRON)
			_inlay(plate-X*.342*s+Z*.021,X*.104,Y*.096,BRASS)
			for k:int in [-1,1]:
				var stud:=plate+X*.187*k
				_inlay(stud+Z*.022,X*.032,Y*.032,GOLD)
		var handle:=Vector3(.17*s,1.165,front+.34)
		_inlay(handle,X*.105,Y*.198,IRON)
		b._tube(handle,handle+Z*.064,.044,.03,BRASS,7)
		var pivot:=handle+Z*.061-Y*.088
		var prev:=Y*.088
		for k in 8:
			var a:float=(k+1)*PI*.25
			var next:=Y*cos(a)*.088-X*sin(a)*.076
			b._quad(pivot+prev*1.17,pivot+next*1.17,pivot+next*.829,pivot+prev*.829,GOLD)
			b._quad(pivot+prev*1.17-Z*.019,pivot+next*1.17-Z*.019,pivot+next*1.17,pivot+prev*1.17,BRASS)
			prev=next
		# Fluted stone plinths and sprung corbels below the lintel.
		var foot:=Vector3(1.087*s,.378,front+.234)
		b._box(foot,Vector3(.305,.487,.322),Color("b29e88"))
		b._box(foot+Y*.244,Vector3(.345,.08,.346),Color("cdb89a"))
		b._box(foot+Y*1.06,Vector3(.071,1.556,.096),dye)
		b._beam(foot+Y*1.641,foot+Y*2.347+Z*.246,.114,OAK)
		for y in [.541,1.303,2.061]:
			_inlay(foot+Y*y+Z*.069,X*.063,Y*.117,BRASS)
	_emblem(crest+Z*.177,Z,X,.409,badge)

## Overlapping, fish-scale bargeboards and a painted cornice on the sunny side.
func _tracery(w:float,h:float,front:float,dye:Color,badge:int):
	var top:=Vector3(0,h+w*.42,front+.692)
	var rail:=Vector3(0,h+.264,front+.142)
	b._box(rail,Vector3(w-.46,.139,.103),dye)
	b._box(rail-Y*.073,Vector3(w-.43,.037,.13),BRASS)
	for s:int in [-1,1]:
		var edge:=Vector3((w*.5+.53)*s,h-.3,front+.692)
		var lower:=(edge-top).normalized()
		var up:=Vector3(-lower.y*s,lower.x*s,0)
		b._beam(top,edge,.088,dye)
		b._beam(top+up*.061,edge+up*.061,.029,BRASS)
		var count:=ceili(top.distance_to(edge)/.442)
		for j in count:
			var start:=top.lerp(edge,float(j)/count)
			var stop:=top.lerp(edge,float(j+1)/count)
			var mid:=start.lerp(stop,.5)-up*.186
			var dir:=X*s*lower.x+Y*s*lower.y
			# Face the street on either side of the ridge.
			b._tri(start if s>0 else stop,mid,stop if s>0 else start,WALNUT)
			_inlay(mid+up*.12+Z*.009,dir*.045,up*.052,BRASS)
		# Short, mitred braces leave an opening around the circular crest.
		var foot:=rail+X*s*w*.393
		b._beam(foot,rail+X*s*w*.201+Y*w*.13,.097,OAK)
		for i in 3:
			var rose:=rail+X*s*w*(.159+i*.099)+Z*.064
			_inlay(rose,X*.062,Y*.075,GOLD)
	if badge:
		b._beam(top-Y*.291,top+Y*.723,.062,IRON)
		b._tube(top+Y*.455,top+Y*.754,.093,.003,BRASS,6)
		for s:int in [-1,1]:
			b._beam(top+Y*.261,top+X*s*.311+Y*.34,.046,IRON)
			_inlay(top+X*s*.322+Y*.337+Z*.028,X*.067,Y*.087,GOLD)

func _trades_glass(p:Vector3,w:float,dye:Color):
	# A narrow stained-glass fanlight, leaving the lit centre panes intact.
	var bar:=p+Y*.64+Z*.178
	b._box(bar-Y*.113,Vector3(w,.044,.042),IRON)
	for s:int in [-1,1]:
		for i in 3:
			var q:=bar+X*s*w*(.097+i*.151)-Y*.04
			_inlay(q,X*w*.071,Y*.101,BRASS)
			_inlay(q+Z*.008,X*w*.051,Y*.079,dye)
		var corner:=p+X*s*(w*.5+.102)+Z*.16
		b._box(corner,Vector3(.049,1.44,.037),CEDAR)
		b._beam(corner+Y*.403,corner+Y*.742-X*.216*s,.066,OAK)

func _shutters(p:Vector3,wide:float,spacing:float,tone:Color):
	var w:=maxf((spacing-wide-.55)*.5,.165)
	for side:int in [-1,1]:
		var q:=p+X*side*(wide*.5+.14+w*.5)+Z*.102
		b._box(q,Vector3(w,1.42,.09),b._tone(tone))
		b._box(q+Z*.052,Vector3(.019,1.41,.016),tone.darkened(.28))
		for y in [-.502,.502]:
			b._box(q+Y*y+Z*.065,Vector3(w*.974,.067,.043),IRON)
			b._box(q+Y*y+Z*.091-X*(side*w*.206),Vector3(.038,.038,.015),BRASS)
	b._box(p+Y*.803+Z*.073,Vector3(wide+.45,.094,.316),WALNUT)

func _house(x:float,z:float,w:float,d:float,levels:int,rot:float,tone:Color,badge:int=0):
	b._space(x,z,rot)
	var h:=3.15*levels
	var front:=d*.5
	var bays:=2 if w>=10 else 1
	var spacing:=w/(bays*2+1.)
	var window:=clampf(spacing*.51,1.05,1.55)
	var ridge:=Vector3(0,h+w*.42,0)
	var stack:=Vector3(w*.29,h+w*.391+.145,-d*.22)
	b._box(stack,Vector3(.86,.11,.73),Color("c4ab90"))
	for s:int in [-1,1]:
		var top:=stack+X*.186*s
		b._tube(top,top+Y*.521,.145,.164,Color("925745"))
		b._tube(top+Y*.468,top+Y*.572,.184,.184,Color("be7961"))
		b._tube(top+Y*.57,top+Y*.583,.123,.123,IRON)
		if s==1:smoke.append(b.origin+b.orient*(top+Y*.58))
		var eave:=ridge+Z*(front+.554)*s
		var finial:=eave-Z*.26*s
		b._tube(finial,finial+Y*.918,.084,.013,BRASS,6)
		b._blob(finial+Y*.477,Vector3(.128,.16,.134),GOLD)
		b._box(Vector3(0,h+.269,(front+.061)*s),Vector3(w-.492,.102,.136),CEDAR)
		for side:int in [-1,1]:
			var edge:=Vector3((w*.5+.53)*side,h-.3,(front+.554)*s)
			b._beam(edge-Y*.113,eave-Y*.113,.134,IRON)
			b._beam(edge,eave,.101,CEDAR)
			b._beam(eave-Y*.12,edge.lerp(eave,.77)-Y*.617,.099,WALNUT)
			var brace:=Vector3(w*.22*side,h+.24,(front+.027)*s)
			b._beam(brace,Vector3(0,h+w*.35,(front+.027)*s),.154,WALNUT)
			var column:=Vector3(w*.5*side,0,front*s)
			for k in levels:
				var corner:=column+Y*(3.15*k+2.996)
				b._box(corner,Vector3(.397,.145,.389),WALNUT)
				b._box(corner-Y*.112,Vector3(.34,.056,.335),BRASS)
				b._beam(corner-Y*.66,corner-X*.618*side,.107,CEDAR)
				b._beam(corner-Y*.66,corner-Z*.617*s,.107,CEDAR)
		_emblem(Vector3(0,h+w*.174,s*(front+.223)),Z*s,X*s,w*.082)
		var xx:=(w*.5+.54)*s
		for i in 9:
			var zz:=(float(i)/8.-.5)*d
			b._box(Vector3(xx*.931,h-.478,zz),Vector3(.496,.133,.107),OAK)
		for j in levels:
			var y:=1.61+3.15*j
			for k in [0,2]:
				var q:=Vector3(w*.5*s,y,(k*.25-.375)*d)
				b._box(q+X*.114*s,Vector3(.049,.079,1.129),CEDAR)
				b._box(q+X*.124*s-Y*.789,Vector3(.28,.11,1.36),Color("a89680"))
			for zi in [-.125,.375]:
				var p:=Vector3(w*.5*s,y,d*zi)
				var v:=Vector3(0,1.52,-d*.125*s)
				b._beam(p-v,p+v,.111,WALNUT)
	_tracery(w,h,front,_enamel(badge) if badge else tone,badge)
	for level in levels:
		for j in range(-bays,bays+1):
			if level==0 and j==0:continue
			var p:=Vector3(j*spacing,1.64+level*3.15,front)
			_shutters(p,window,spacing,tone)
			if badge and level==0:_trades_glass(p,window,_enamel(badge))
			if level>0:
				for side:int in [-1,1]:
					b._beam(p-Y*1.383+X*.22*side+Z*.057,p-Y*.847+X*.68*side+Z*.057,.074,WALNUT)
	var lintel:=Vector3(0,2.788,front+.18)
	b._box(lintel,Vector3(2.56,.156,.52),OAK)
	b._box(lintel+Y*.105,Vector3(2.667,.076,.564),CEDAR)
	for side:int in [-1,1]:
		var q:=lintel+X*1.041*side
		b._box(q-Y*1.416,Vector3(.163,2.652,.158),WALNUT)
		for height in [.22,.48,2.41]:
			b._box(q-Y*height,Vector3(.215,.082,.211),BRASS)
		for j in 3:
			b._b(side*(.21*j+.248),1.27,front+.228,.018,2.18,.014,OAK)
		if badge!=1:
			var bracket:=lintel+X*1.274*side
			b._beam(bracket,bracket+Z*.562,.064,IRON)
			_light(bracket+Z*.53-Y*.393)
	if badge:
		_portal(front,badge)
		_boardsign(Vector3(1.712 if badge!=1 else -3.612,3.675,front+.074),badge)

func _facades():
	_house(9.4,4.3,6.1,5.4,2,-PI*.5,MOSS)
	_house(8,-16.5,8,7,3,0.,WINE)
	_seal("AmOsttor")
	_house(-7.8,-16.2,7,6,2,0.,WINE,2)
	_house(-16,6.4,8.4,6.4,2,PI,Color("356457"),3)
	_seal("AmMarkt")
	_house(-22,-14.5,12,8.2,3,0.,Color("36535d"),1)
	_house(-30,7.3,10,7,2,PI,WINE)
	_seal("Gildenviertel")

func _cloud(batch,p:Vector3,c:Color):
	var i:int=batch.pts.size()
	for coord:Vector2 in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
		batch.add(p,Z,c,coord)
	batch.ix.append_array([i,i+2,i+1,i+2,i,i+3])

# Soft pools on masonry, anchored at the actual lantern positions. A single
# shared 64 KiB mask replaces a separate light pass for each shop/bridge lamp.
func _lamplight(surface,walk):
	if not surface is ShaderMaterial or not walk is ShaderMaterial:return
	var map=Image.create(256,256,false,Image.FORMAT_R8)
	map.fill(Color.BLACK)
	for lamp in lamps:
		var pos:=(Vector2(lamp.x,lamp.z)+Vector2(48,24))*4.
		var r:=12.5 if lamp.y<2.6 else 16.8
		for y in range(maxi(0,floori(pos.y-r)),mini(256,ceili(pos.y+r))):
			for x in range(maxi(0,floori(pos.x-r)),mini(256,ceili(pos.x+r))):
				var t:=clampf(1.-pos.distance_squared_to(Vector2(x+.5,y+.5))/(r*r),0.,1.)
				var old:=map.get_pixel(x,y).r
				var energy:=t*t*(.49 if lamp.y>3.1 else .94)
				map.set_pixel(x,y,Color(old+(1.-old)*energy,0.,0.))
	var atlas=ImageTexture.create_from_image(map)
	for material in [surface,walk]:
		material.set_shader_parameter("city_lamps",atlas)

func _air():
	var clouds=Grove.Batch.new()
	for p in lamps:
		_cloud(clouds,p,Color(.31,.98 if p.z in [17.6,26.4] and p.y<2.1 else .78,0.,1.))
	for chim in smoke:
		for j in 9:
			_cloud(clouds,chim,Color(float(j)/9.,0.,0.,.61))
	for side:int in [-1,1]:
		for z in [16.,28.75,33.21,39.4]:
			for i in 9:
				var p:=Vector3(side*b._r(3.54,8.4),b._r(.37,1.3),z+b._r(-1.9,1.92))
				_cloud(clouds,p,Color(b.rng.randf(),0.,0.,.18))
	air.shader=preload("res://land_air.gdshader")
	var model=_place(clouds,air,"Dunst")
	model.extra_cull_margin=6.
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _roof_banners():
	for side:int in [-1,1]:
		var arm:=Vector3(-22.+side*1.196,6.53,-9.897)
		b._tube(arm-Z*.548,arm+Z*.077,.069,.069,IRON)
		b._tube(arm-X*.61,arm+X*.61,.047,.047,BRASS)
		_hem(arm,1.081,3.126,Color.WHITE,true)
		var pin:=Vector3(-22.+side*1.35,2.35,-9.83)
		lamps.append(pin)
	for tower:Vector4 in [Vector4(-14.,-14.,12.,4.),Vector4(-26.5,-18.4,15.,4.),Vector4(12.4,-12.,9.3,3.8)]:
		var arm:=Vector3(tower.x,tower.z*.59,tower.y+tower.w*.5+.51)
		b._tube(arm-X*1.167,arm+X*1.167,.076,.076,BRASS)
		for s:int in [-1,1]:
			b._tube(arm+X*s-Z*.58,arm+X*s,.077,.077,IRON)
			b._blob(arm+X*1.162*s,Vector3.ONE*.121,GOLD)
		_hem(arm,tower.w*.476,tower.w*1.085,Color.WHITE,true)
		var top:=Vector3(tower.x,tower.z,tower.y)
		for j in 4:
			var face:=Vector3(cos(PI*.5*j),0,sin(PI*.5*j))
			var right:=Y.cross(face)
			var window:=top+face*tower.w*.5+Y*tower.w*.259
			for i in 7:
				var mullion:=window+right*((i-3)*tower.w*.103)
				b._box(mullion,Vector3(.062,tower.w*.51,.062),IRON)
			for s:int in [-1,1]:
				b._beam(window+Y*s*tower.w*.13-right*tower.w*.396,window+Y*s*tower.w*.13+right*tower.w*.396,.088,WALNUT)
				var brace:=top+right*tower.w*.33*s+face*tower.w*.5
				b._beam(brace-Y*.68,brace+face*.325-Y*.136,.133,Color("968477"))
	_seal("Turmgalerien",true,109.)

func _approaches(walk):
	# A wider paved apron in front of the guild, smithy and inn.
	# Laid below the main roads, so the stonework meets without coplanar faces.
	for square:Vector4 in [Vector4(-21.75,-8.65,5.9,1.56),Vector4(-7.8,-11.03,3.8,2.24),Vector4(-16.,1.24,4.23,1.95),Vector4(-29.5,1.26,4.8,2.02)]:
		b._face(Vector3(square.x,.006,square.y),Z*square.w,X*square.z,CEDAR)
	for road in [Vector4(-22,-10.31,-22,-7.16),Vector4(-16,-.73,-16,3.21),Vector4(-7.8,-13.21,-7.8,-7.09),Vector4(8.,-13.,8.,-6.92),Vector4(-30,-.76,-30,3.91)]:
		var start:=Vector3(road.x,.008,road.y)
		var end:=Vector3(road.z,.008,road.w)
		b._face((start+end)*.5,(end-start)*.5,X*1.32,CEDAR)
	b._done("Hauswege",false)
	var paving=b.get_child(-1)
	b.remove_child(paving)
	root.add_child(paving)
	paving.material_override=walk
	paving.visibility_range_end=107.
	# Slate drains, brass grilles and a line of granite setts run parallel to
	# the two street edges. Reproducible decoration independent of world RNG.
	for rail:Vector3 in [Vector3(-27.6,-7.42,16.3),Vector3(-34.,-.56,22.)]:
		var start:=Vector3(rail.x,.015,rail.y)
		var count:=int(rail.z/.59)
		for i in count:
			var q:=start+X*((i+.5)*.59)
			b._face(q,Z*.105,X*.286,Color("636471").lightened(.061*float((i*3)%4)))
			if i%6==1:
				b._face(q+Y*.002,Z*.095,X*.258,IRON)
				for k in 6:b._face(q+X*(k*.081-.206)+Y*.004,Z*.094,X*.013,BRASS)
	_seal("Gildenstieg",false,47.)

func _swallows():
	var flock=Grove.Batch.new()
	for i in 7:
		var dye:=Color(float(i>3),i*.052,b.rng.randf(),.01)
		for s:int in [-1,1]:
			var wing:=X*s
			var shoulder:=wing*.067+Z*.046
			var wrist:=wing*.185+Z*.113+Y*.037
			var back:=wing*.056-Z*.073
			var tip:=wing*.387-Z*.086
			var tail:=wing*.091-Z*.26
			flock.triangle(shoulder,wrist,back,Y,dye,dye,dye)
			flock.triangle(back,wrist,tip,Y,dye,dye,dye)
			flock.triangle(tail,back,-Z*.093,Y,dye,dye,dye)
			flock.triangle(Z*.164,shoulder,-Z*.134,Y,dye,dye,dye)
			var belly:=dye
			belly.a=.77
			flock.triangle(Z*.121,back,-Y*.037-Z*.029,Y,dye,dye,belly)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://land_flight.gdshader")
	birds=_place(flock,mat,"Schwalben")
	birds.custom_aabb=AABB(Vector3(-19.,6.,-2.),Vector3(36.,14.,22.))
	birds.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Geranium planters hang from the outside of the bridge parapet.
# The same batched geometry is used in rain and snow.
func _planters():
	b._space()
	var palette:=[Color("dc2541"),Color("e75567"),Color("a42148"),Color("ffc3a0"),Color("ffede0")]
	for side:int in [-1,1]:
		var out:=-X*side
		for j in 4:
			var start:=Vector3(3.55*side,.86,19.41+1.725*j)
			b._box(start,Vector3(.34,.202,1.42),WALNUT)
			b._box(start+Y*.099,Vector3(.389,.041,1.48),CEDAR)
			b._box(start-Y*.093,Vector3(.37,.036,1.45),CEDAR)
			for offset in [-.58,.58]:
				var pin:Vector3=start+Z*offset
				b._box(pin,Vector3(.361,.231,.045),IRON)
				b._box(pin+out*.17,Vector3(.062,.066,.074),BRASS)
			# Compact leaves at the roots and long trailing stems with
			# alternate leaf pairs. Vary length and direction between boxes.
			for k in 13:
				var p:Vector3=start+Z*(k-6)*.108+Y*b._r(.14,.28)+out*b._r(-.129,.129)
				var leaf:=Color("2a4e39").lerp(Color("acbb4e"),b._r(.08,.88))
				b._blob(p,Vector3(.21,.12,.16),leaf,5)
				var count:=1 if (k+j)%4 else 4+(k+j)%3
				var last:=p
				for i in count:
					var v:=p+out*(.125+.18*sin(i*.36))-Y*i*.105+Z*.046*sin(i*1.72+k)
					if i:
						b._quad(last-Z*.009,last+Z*.009,v+Z*.009,v-Z*.009,leaf)
						b._quad(last+Z*.009,last-Z*.009,v-Z*.009,v+Z*.009,leaf)
					for s:int in [-1,1]:
						var stem:=Z*s*.137+Y*(.097 if not i else -.082)+out*.072
						_fold(v,stem*(1.-.058*i),Y*.081,out*.056,leaf.darkened(i*.037))
					var hue:Color=palette[(k+j*2+(1 if i>2 else 0))%5]
					var face:Vector3=(out+Y*b._r(.05,.56)+Z*b._r(-.47,.47)).normalized()
					var wide:=face.cross(Y).normalized()
					_bloom(v+Y*.045+out*.067,face,wide,b._r(.078,.132)-.004*i,hue,k+i*1.31)
					last=v
	_seal("Brueckengaerten",false,53.)
