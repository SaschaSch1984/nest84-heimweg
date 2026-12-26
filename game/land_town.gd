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

func _canopy(c:Color):
	for j in 9:
		var d:=c if j%2==0 else PORCELAIN
		d.a=.12
		var a:Vector3=b.origin
		var rot:Basis=b.orient
		var i:int=fabric.pts.size()
		for r in 15:
			for k in 9:
				var u:=k*.125
				var v:=minf(r/13.,1.)
				var x:=(j-4.5+u)*.5
				var z:=-1.38+v*2.76
				var y:=2.46+.76*sin(PI*v)+.1*(1.-v)-.08*(1.-x*x*.199)-.024*sin(PI*u)
				var nrm:=Vector3(0,1,-.82*cos(PI*v)).normalized()
				var tint:=d
				var coord:=Vector2(u,v)
				if r==14:
					y-=.22+sqrt(1.-pow(u*2.-1.,2.))*.115
					z+=.033
					tint.a=.39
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
		var dye:Color=[Color("c63128"),Color("f1ac35"),Color("93ad50"),Color("733849")][j]
		for k in 13:
			var q:=p+Y*(.338 if k>8 else .167)
			q+=X*((k%3-1)*.243 if k<9 else (.5-k%2)*.24)
			q+=Z*((floorf(k/3.)-1)*.234 if k<9 else (.5-floorf((k-9)/2.))*.24)
			q+=Vector3(b._r(-.02,.02),b._r(-.02,.02),b._r(-.021,.021))
			if herbs and j%2==0:
				if k>=9:continue
				b._tube(q-Y*.16,q+Y*.051,.083,.102,dye)
				b._tube(q+Y*.051,q+Y*.139,.101,.042,dye)
				b._tube(q+Y*.139,q+Y*.23,.046,.046,GOLD)
				b._tube(q+Y*.23,q+Y*.27,.038,.03,WALNUT)
			elif herbs:
				b._blob(q,Vector3(.143,.17,.138),b._tone(MOSS,.26),5)
				b._blob(q+Y*.125,Vector3(.086,.098,.087),b._tone(Color("b388bc") if j==3 else HONEY),4)
			else:
				b._blob(q,Vector3(.133,.125,.129),b._tone(dye,.11),6)
				b._tri(q+Y*.04,q+Y*.163+X*.048,q+Y*.139+X*.11,MOSS)
				b._tri(q+Y*.04,q+Y*.139+X*.11,q+Y*.163+X*.048,MOSS)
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

func _emblem(p:Vector3,facing:Vector3,horizontal:Vector3,size:float,pattern:int=0):
	var v:=horizontal*size
	var up:=Y*size
	b._tube(p-facing*.119,p-facing*.086,size*1.14,size*1.14,OAK,16)
	b._tube(p-facing*.086,p-facing*.048,size*1.026,size*1.028,BRASS,16)
	b._tube(p-facing*.048,p-facing*.019,size*.93,size*.93,COBALT if pattern!=3 else WINE,16)
	match pattern:
		1: # Gilde
			for s:int in [-1,1]:
				var k:=v*s
				b._beam(p-k*.45-up*.52,p+k*.53+up*.58,.078,GOLD)
				b._beam(p-k*.48,p-up*.48,.067,GOLD)
		2: # Schmiede
			b._beam(p-v*.286-up*.57,p+v*.214+up*.47,.071,GOLD)
			b._beam(p-v*.346+up*.643,p+v*.604+up*.232,.18,GOLD)
		3: # Taverne
			b._tube(p-v*.092-up*.438,p-v*.092+up*.29,.16,.126,GOLD)
			b._tube(p-v*.092+up*.28,p-v*.092+up*.438,.144,.139,PORCELAIN)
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
	var center:=p+Z*1.15-Y*.836
	b._tube(center-X*.09,center+X*.09,.54,.54,WALNUT,16)
	for s:int in [-1,1]:
		_emblem(center+X*.18*s,X*s,-Z*s,.465,badge)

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
	for level in levels:
		for j in range(-bays,bays+1):
			if level==0 and j==0:continue
			var p:=Vector3(j*spacing,1.64+level*3.15,front)
			_shutters(p,window,spacing,tone)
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
	if badge:_boardsign(Vector3(1.135 if badge!=1 else -3.612,3.451,front+.074),badge)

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
	var palette=[Color("cc293f"),Color("e75567"),Color("a42148"),Color("ffc3a0"),Color("f7e5cd")]
	for side:int in [-1,1]:
		for j in 4:
			var start=Vector3(3.55*side,.86,19.41+1.725*j)
			b._box(start,Vector3(.34,.202,1.42),WALNUT)
			b._box(start+Y*.099,Vector3(.389,.041,1.48),CEDAR)
			for offset in [-.58,.58]:
				var pin=start+Z*offset
				b._box(pin,Vector3(.361,.231,.045),IRON)
				b._box(pin-X*side*.17,Vector3(.062,.066,.074),BRASS)
			for k in 13:
				var p=start+Z*(k-6)*.108+Y*b._r(.14,.28)+X*b._r(-.129,.129)
				var leaf=Color("2a4e39").lerp(Color("90a844"),b._r(.08,.88))
				b._blob(p,Vector3(.21,.12,.16),leaf,5)
				var count=1 if k%4 else 6
				for i in count:
					var v=p-X*side*(.167+.22*sin(i*.36))-Y*i*.105+Z*.044*cos(i*3.)
					b._blob(v,Vector3(.10,.093,.122)*(1.-i*.074),leaf.darkened(i*.066),4)
					var hue=palette[(k+2*j+i)%5]
					var center=v+Y*.082-X*side*.04
					for q in 5:
						var phi=TAU*q*.2
						b._blob(center+(Y*sin(phi)+Z*cos(phi))*.05,Vector3.ONE*b._r(.034,.06),hue,4)
					b._blob(center-X*side*.032,Vector3.ONE*.025,GOLD,4)
	_seal("Brueckengaerten",false,53.)
