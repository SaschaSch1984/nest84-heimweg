extends RefCounted
## Nahrungsformen der Wildtiere, Völker, Pflanzen und Kreaturen der Tiefe.
## Passpunkte liegen in der ungestellten Bindepose. Jede Erweiterung wird
## einmal mit dem Elternteil zwischengespeichert, nie in dessen Mesh geschrieben.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
# Tiefen, Mitteltöne, helle Flächen, Saum, magische Lichtpunkte
const PALETTE={
	"iron":[Color("151d32"),Color("465a73"),Color("a7c8db"),Color("dd7439"),Color("ffd194",.28)],
	"crystal":[Color("241144"),Color("7242b9"),Color("d8b8ff"),Color("f48bf4"),Color("79f6ff",.21)],
	"moss":[Color("0c322f"),Color("248363"),Color("a8dc59"),Color("fbc85f"),Color("caff75",.30)],
	"honey":[Color("36192b"),Color("b96612"),Color("ffda56"),Color("fff6ad"),Color("ffb918",.29)],
	"tide":[Color("102c60"),Color("008fbd"),Color("81ebe2"),Color("ff9982"),Color("b2fffa",.29)],
	"salt":[Color("583445"),Color("b96f68"),Color("ffebc5"),Color("ff5042"),Color("fff9dc",.43)],
	"frost":[Color("19365b"),Color("479bce"),Color("d9f9ff"),Color("87eaff"),Color("d8fcff",.20)],
	"ember":[Color("22162e"),Color("682539"),Color("f95025"),Color("ff9529"),Color("ffdf55",.18)],
	"venom":[Color("220f38"),Color("6d297b"),Color("bef32c"),Color("fc73ad"),Color("9bff24",.21)],
	"storm":[Color("111f57"),Color("1b56c8"),Color("62b9ff"),Color("ffb90a"),Color("fff534",.23)],
	"shade":[Color("0e1028"),Color("39357e"),Color("a264e8"),Color("f040ac"),Color("fc77e4",.20)],
	"soul":[Color("173853"),Color("4e9591"),Color("fff9de"),Color("f2bb52"),Color("78ffdd",.18)]}
const FACES=["hw053","hw057","hw058","hw060","hw061","hw062","hw066","hw070","hw073"]
static var swatches:Dictionary={}

# Helligkeit und Zeichnung des Originals erhalten. Teint von Menschen und
# Zwergen bleibt warm. Leuchtende Augen behalten ihre eigene Lichtstärke.
static func tone(c:Color,key:String,profile:String)->Color:
	if not PALETTE.has(profile):return c
	if key in FACES and c.r>.57 and c.r>c.g*1.075 and c.b>.287 and c.g>c.b*1.097 and c.a>.98:
		return c
	if not swatches.has(profile):swatches[profile]={}
	var cache:Dictionary=swatches[profile]
	if cache.has(c):return cache[c]
	var p:Array=PALETTE[profile]
	var value:=c.r*.265+c.g*.462+c.b*.103+.17*c.v
	var out:Color
	if c.a<.975:
		out=p[4].lerp(p[3],.24 if c.s>.55 else .053)
		if c.r>.95 and c.g>.95 and c.b>.95:out=Color.WHITE
	elif value<.158:
		out=Color("050715").lerp(p[0],value*5.01)
	elif value<.478:
		out=p[0].lerp(p[1],(value-.158)/.32)
	elif value<.836:
		out=p[1].lerp(p[2],(value-.478)/.358)
	else:
		out=p[2].lerp(Color.WHITE,(value-.836)*4.37)
	if c.a>=.975 and c.s>.656 and c.v>.772:
		out=out.lerp(p[3],.57)
	out=out.lerp(c,.124)
	out.a=c.a
	cache[c]=out
	return out

# Das Drehzentrum ist der genaue Ansatzpunkt am vorhandenen Skelett.
static func _anchor(b,part:String,parent:String,at:Vector3):
	b._part("eco"+part,at,parent)

static func _point(b,parent:String)->Vector3:
	var node:Node3D=b.rig[parent]
	var p:=Vector3.ZERO
	while node!=b.body:
		p+=node.position
		node=node.get_parent()
	return p

# Gefaltetes Blatt mit geripptem Rücken und kontrastierender Unterseite.
static func _leaf(b,a:Vector3,z:Vector3,v:Vector3,ridge:Vector3,c:Color,edge:Color):
	var mid:=a.lerp(z,.435)
	var l:=mid-v
	var r:=mid+v
	var k:=mid+ridge
	var low:=mid-ridge*.45
	b._tri(a,l,k,c.darkened(.15))
	b._tri(l,z,k,c)
	b._tri(z,r,k,c.lightened(.143))
	b._tri(r,a,k,c)
	b._quad(a,low,z,l,c.darkened(.165))
	b._quad(a,r,z,low,c.darkened(.237))
	var w:=v.length()*.098
	b._rod(a,k,w,w*.798,edge,4)
	b._rod(k,z,w*.79,0.,edge,4)

static func _jewel(b,p:Vector3,r:float,pal:Array):
	b._gem(p,r*.822,r*1.04,r*.646,pal[0])
	b._gem(p-Z*r*.292,r*.689,r*.925,r*.576,pal[3])
	b._gem(p-Z*r*.688,r*.43,r*.611,r*.269,pal[4])

static func _circle(b,p:Vector3,ax:Vector3,ay:Vector3,k:float,col:Color,steps:int=12):
	var last:=p+ax
	for j in range(1,steps+1):
		var phi:=TAU*j/steps
		var q:=p+ax*cos(phi)+ay*sin(phi)
		b._rod(last,q,k,k,col,5)
		last=q

# Kamm, Schuppe oder Schmuckstück in einem lokalen Koordinatensystem.
# Alle Längen beziehen sich auf die übergebene Wachstumsrichtung.
static func _bud(b,profile:String,p:Vector3,ray:Vector3,detail:bool=true):
	var pal:Array=PALETTE[profile]
	var dark:Color=pal[0]
	var coat:Color=pal[1]
	var light:Color=pal[2]
	var edge:Color=pal[3]
	var glow:Color=pal[4]
	var r:=ray.length()
	var u:=ray
	var v:=u.cross(Z).normalized()*r
	var f:=u.cross(v).normalized()*r
	var tip:=p+u
	match profile:
		"iron":
			# Drei vernietete, überlappende Platten mit hochgezogenem Mittelkiel.
			b._rod(p-u*.093,p+u*.591,r*.255,r*.14,dark,7)
			for j in 3:
				var a:=p+u*(.21*j)+f*(.071*j)
				var h:=.56-.033*j
				var w:=.419-.068*j
				var z:=a+u*h-f*.082
				_leaf(b,a-u*.127,z,v*w,f*.145,coat.lightened(.095*j),light)
				for s:int in [-1,1]:
					var q:=a+v*(w*s)+u*(.172-.013*j)
					b._rod(q,z,r*.041,r*.021,edge,5)
					if detail:b._egg(q+f*.024,r*.049,r*.049,r*.039,light,5)
			if detail:_jewel(b,p+u*.503+f*.251,r*.134,pal)
		"crystal":
			for j:int in [-1,0,1]:
				var s:=float(j)
				var start:=p+v*s*.092
				var dir:=u*(1.-absf(s)*.424)+v*s*.386-f*s*.106
				var w:=r*(.212-.083*absf(s))
				var facet:=start+dir*.733
				b._rod(start,facet,w*.547,w,coat.lightened(.14*absf(s)),5)
				b._rod(facet,start+dir,w,0,light,5)
				b._rod(start+dir*.606,start+dir*.653,w*.979,w*.988,edge,5)
				b._rod(start+f*w/r*.479,facet+f*w/r,w*.11,w*.051,glow,4)
			if detail:b._gem(tip+u*.146,r*.056,r*.094,r*.053,glow)
		"moss":
			var q:=p+u*.512+v*.122
			b._rod(p-u*.058,q,r*.097,r*.062,dark)
			b._rod(q,tip,r*.08,r*.009,coat)
			for j in 4:
				var s:=1. if j%2==0 else -1.
				var a:=p.lerp(q,.23+.181*j)
				var reach:=a+u*(.164+.071*j)+v*s*(.592-.054*j)+f*.037
				_leaf(b,a,reach,(u*.184-v*s*.126)*(.974-.07*j),f*.068,coat if j<2 else light,light if j<2 else glow)
			_leaf(b,q,tip+u*.064,v*.149,f*.097,light,edge)
			if detail:
				var core:=q+f*.118
				for j in 5:
					var petal:=core+(u*sin(j*TAU/5)+v*cos(j*TAU/5))*.157
					b._egg(petal,r*.108,r*.111,r*.082,edge.lightened(.28),5)
				b._egg(core+f*.047,r*.119,r*.124,r*.098,glow,6)
		"honey":
			# Der Wabenverband verjüngt sich zur Spitze, das Wachs tropft lotrecht.
			b._rod(p,p+u*.633,r*.132,r*.068,dark,6)
			for j in 3:
				var a:=p+u*(.291 if j<2 else .703)+v*(.238*(j*2-1) if j<2 else 0.)
				b._rod(a-f*.142,a+f*.053,r*.231,r*.261,coat,6)
				b._rod(a+f*.047,a+f*.094,r*.26,r*.241,light,6)
				b._rod(a+f*.09,a+f*.104,r*.19,r*.182,dark,6)
				b._rod(a+f*.105,a+f*.123,r*.149,r*.153,glow,6)
				if j==1:
					var drop:=a+f*.123-Y*r*.341
					b._rod(a+f*.12,drop,r*.047,r*.034,light)
					b._egg(drop,r*.079,r*.102,r*.081,glow,6)
			if detail:
				for s:int in [-1,1]:_leaf(b,p+u*.367,p+u*.889+v*.637*s,v*.131-f*.12,f*.031,edge,light)
		"tide":
			var last:=p
			var prev:=p
			for j in 5:
				var a:=p+v*(.088*(j-2))
				var end:=p+u*(1.021-.127*j)+v*(.241*(j-1.6))-f*(.036*j)
				if j>0:b._quad(prev,last,end,a,light if j%2==1 else coat)
				b._rod(a,end,r*.057,r*.012,edge if j in [0,4] else glow,5)
				prev=a
				last=end
			var pearl:=p+u*.164
			b._egg(pearl,r*.211,r*.196,r*.213,coat,8)
			b._egg(pearl+f*.101,r*.156,r*.161,r*.151,glow,7)
			if detail:b._egg(pearl+f*.224+Y*r*.064,r*.059,r*.061,r*.062,Color.WHITE,6)
		"salt":
			# Verzweigte Korallen mit kalkweißen Spitzen.
			var stem:=p+u*.465
			b._rod(p-u*.051,stem,r*.155,r*.114,coat,7)
			for j:int in [-1,0,1]:
				var a:=stem-u*(.17*absf(j))
				var q:=a+v*(.361*j)+u*(.254-.121*j)
				var end:=q+u*(.276-.107*absf(j))
				b._rod(a,q,r*.102,r*.086,edge,7)
				b._rod(q,end,r*.096,r*.068,edge.lightened(.23),7)
				b._egg(end,r*.079,r*.087,r*.08,light,6)
				if detail and j!=0:
					b._rod(q,q+v*(.155*j)+u*.106,r*.063,r*.034,light)
			b._rod(p-v*.159,p+u*.267+v*.063,r*.231,r*.187,light,4)
			b._rod(p+f*.129,p+u*.222+f*.213+v*.17,r*.131,r*.087,glow,4)
		"frost":
			b._rod(p-u*.076,tip,r*.188,0,light,5)
			b._rod(p+f*.094,tip+u*.192,r*.091,0,glow,5)
			for s:int in [-1,1]:
				for j in 3:
					var mid:=p+u*(.157+.219*j)
					var to:=mid+u*.268+v*(s*(.441-.116*j))
					b._rod(mid,to,r*(.116-.018*j),0.,edge if j%2 else coat,5)
					if detail:b._rod(mid.lerp(to,.437)+f*.018,to+u*.103+f*.019,r*.046,0,glow,4)
		"ember":
			for j:int in [-1,0,1]:
				var a:=p+v*(.133*j)
				var flame:=u*(1.067-.444*absf(j))+v*.222*j
				var mid:=a+flame*.36+v*.127
				var q:=a+flame*.657-v*.072
				b._rod(a,mid,r*.19,r*.176,dark,6)
				b._rod(mid,q,r*.176,r*.086,light,6)
				b._rod(q,a+flame,r*.097,0,edge)
				b._rod(a+f*.121,mid+f*.088,r*.078,r*.112,edge,5)
				b._rod(mid+f*.088,q+f*.15,r*.092,0,glow,5)
			if detail:b._gem(tip+v*.236+u*.113,r*.058,r*.107,r*.056,glow)
		"venom":
			var g:=p+u*.373
			b._rod(p,g,r*.175,r*.211,coat)
			b._egg(g,r*.309,r*.322,r*.317,light,9)
			b._egg(g+f*.172,r*.19,r*.224,r*.161,glow,7)
			b._egg(g+f*.274+v*.087+u*.082,r*.058,r*.053,r*.062,Color.WHITE,6)
			for s:int in [-1,1]:
				var bend:=g+v*s*.313
				b._rod(p,bend,r*.131,r*.082,dark)
				b._rod(bend,tip-v*s*.11,r*.093,0,coat)
				if detail:b._rod(bend,bend+v*s*.219+u*.11,r*.076,0,edge)
			b._rod(g+u*.187,tip+v*.091,r*.157,0.,dark,6)
		"storm":
			_leaf(b,p,tip+v*.116,v*.347,f*.131,coat,light)
			for s:int in [-1,1]:
				var path:=[p,p+u*.437-v*.064*s,p+u*.366+v*.313*s,tip+v*.496*s]
				for j in 3:
					var a:Vector3=path[j]+f*.156
					var z:Vector3=path[j+1]+f*.156
					b._rod(a,z,r*.103,r*.076 if j<2 else 0.,edge,4)
					b._rod(a+f*.065,z+f*.063,r*.036,0,glow,4)
			if detail:_jewel(b,p+u*.29+f*.237,r*.122,pal)
		"shade":
			# Offene Sichel um einen Stern aus Schattenlicht.
			var q:=p+u*.546
			var last:=p
			for j in 11:
				var a:=PI*(.03+j*.099)
				var z:=q-u*cos(a)*.545+v*sin(a)*.381
				var w:=.037+.119*sin(a)
				b._rod(last,z,r*w,r*maxf(.013,w-.032),coat if j<6 else light,6)
				b._rod(last+f*w*.774,z+f*w*.793,r*.032,r*.02,edge,4)
				last=z
			b._gem(q,r*.103,r*.241,r*.109,glow)
			b._rod(q-v*.207,q,r*.005,r*.089,glow,5)
			b._rod(q,q+v*.207,r*.089,0,glow,5)
			if detail:b._gem(q-v*.291,r*.045,r*.104,r*.047,edge)
		"soul":
			var q:=p+u*.549
			b._rod(p-u*.051,p+u*.21,r*.148,r*.061,light)
			_circle(b,q,v*.297,u*.396,r*.039,edge,14)
			b._egg(q,r*.144,r*.161,r*.144,glow,8)
			b._rod(q,q+u*.331+v*.04,r*.133,0,glow)
			if detail:
				for s:int in [-1,1]:
					_leaf(b,p,p+v*(s*.616)+u*.683,(u-v*.51*s)*.108,f*.074,light,edge)
				b._gem(tip+u*.081,r*.061,r*.138,r*.078,glow)

# Ein Ansatz pro Tiergruppe, jeweils in den Maßen des ursprünglichen Modells.
static func grow(b,key:String,profile:String)->void:
	if not PALETTE.has(profile):return
	var n:=int(key.substr(2,3))-1
	if n in [0,1,2,3,18,23]:return
	if n<25:_bloom(b,n,profile)
	elif n<50:_wild(b,n-25,profile)
	elif n<75:_clan(b,n-50,profile)
	else:_abyss(b,n-75,profile)
	b._finish()

static func _bloom(b,i:int,profile:String):
	var pal:Array=PALETTE[profile]
	var p:=Vector3.ZERO
	match i:
		4,5,19:
			p=_point(b,"hat")
			var is_cap:=i!=5
			for d:int in [-1,1]:
				var side:=X*d
				var at:=p+side*(.452 if is_cap else .122)+Y*(.17 if is_cap else .188)
				_anchor(b,"frond"+str(d),"hat",at)
				_bud(b,profile,at,(side*.318+Y*.343-Z*.119) if is_cap else (side*.493+Y*.106-Z*.103))
				if is_cap:
					var v:=at-side*.232-Z*.369
					b._rod(at,v,.044,.052,pal[1])
					_bud(b,profile,v,side*.116+Y*.237-Z*.257,false)
			_anchor(b,"spots","hat",p)
			for j in 7:
				var dir:=Vector3(sin((j-3)*.361),0,-cos((j-3)*.361))
				_jewel(b,p+Y*.124+dir*(.607 if is_cap else .237),.042 if j%2 else .058,pal)
		6,24:
			for j in ([-1,0,1] if i==24 else [0]):
				p=Vector3(.82*j,1.39-.40*absf(j),.25*absf(j))
				_anchor(b,"calyx"+str(j),"neck"+str(j),p)
				for d:int in [-1,1]:
					var at:=p+X*d*.304+Y*.151-Z*.123
					_bud(b,profile,at,X*d*.343+Y*.438+Z*.064,j==0)
					b._rod(at,at-Y*.218+X*d*.085,.054,.041,pal[1])
					_jewel(b,at-Y*.209+X*d*.085,.076,pal)
				_jewel(b,p+Y*.216-Z*.292,.083,pal)
		7,8,9,10,20:
			p=_point(b,"thorax")
			_anchor(b,"carapace","thorax",p)
			var head:=p-Z*.322+Y*(.61 if i==10 else .063)
			for d:int in [-1,1]:
				var q:=p+X*d*.243+Y*.238+Z*.403
				_bud(b,profile,q,X*d*.358+Y*.416+Z*.238)
				_bud(b,profile,head+X*d*.271+Y*.047,X*d*.284+Y*.157-Z*.074,false)
			_jewel(b,head+Y*.153-Z*.203,.078,pal)
			if i in [7,20]:
				for d:int in [-1,1]:
					var at:=_point(b,"wing"+str(d))+X*d*.852+Y*.441+Z*.092
					_anchor(b,"frond"+str(d),"wing"+str(d),at)
					_bud(b,profile,at,X*d*.382+Y*.399-Z*.117,false)
			elif i==10:
				for d:int in [-1,1]:
					var joint:=_point(b,"fist"+str(d))+X*d*.455-Z*.157
					_anchor(b,"fang"+str(d),"fist"+str(d),joint)
					_bud(b,profile,joint,X*d*.207+Y*.203-Z*.094,false)
		11,12,13,14,21:
			p=_point(b,"mantle")
			_anchor(b,"carapace","mantle",p)
			if i in [11,12]:
				for d:int in [-1,1]:
					_bud(b,profile,p+X*d*.36+Y*.111,X*d*.264+Y*.346+Z*.132)
				if i==11:
					for d:int in [-1,1]:
						var claw:=_point(b,"fist"+str(d))+X*d*.447+Y*.129-Z*.402
						_anchor(b,"fang"+str(d),"fist"+str(d),claw)
						_bud(b,profile,claw,X*d*.249+Y*.091-Z*.215,false)
			elif i==13:
				for d:int in [-1,1]:
					_bud(b,profile,p+X*d*.262+Y*.427+Z*.07,X*d*.384+Y*.346+Z*.129)
				_anchor(b,"beak","neck0",p-Z*.478)
				_jewel(b,p+Y*.143-Z*.656,.077,pal)
			else:
				var w:=.63 if i==21 else .54
				for d:int in [-1,1]:
					var s:=X*d
					_bud(b,profile,p+s*w*.734+Y*w*.486,(s*.854+Y*.679-Z*.17)*w)
					_bud(b,profile,p+s*w*.977-Y*w*.217,(s*.524-Y*.264-Z*.183)*w,false)
				_jewel(b,p+Y*w*.535-Z*w*.76,w*.156,pal)
		15,16,17,22:
			p=_point(b,"relic")
			var parent:="relic"
			if i==16:parent="jaw0"
			for d:int in [-1,1]:
				var at:=p+X*d*(.376 if i==16 else .256)+Y*(.338 if i==16 else .224)
				_anchor(b,"frond"+str(d),parent,at)
				_bud(b,profile,at,X*d*.283+Y*.476-Z*.114)
			if i!=16:
				_anchor(b,"seal",parent,p)
				for d:int in [-1,1]:
					_bud(b,profile,p+X*d*.19-Y*.221,X*d*.263-Y*.302-Z*.086,false)

static func _wild(b,i:int,profile:String):
	var pal:Array=PALETTE[profile]
	var frame:Array=b.FRAME[i]
	var w:float=frame[1]
	var l:float=frame[2]
	var k:float=frame[4]
	var shoulder:=_point(b,"torso")-Z*l*.56
	var skull:=_point(b,"skull")-Z*k*.29
	var rump:=_point(b,"torso")+Z*l*.73
	var dragon:=i in [22,24]
	var canid:=i in [2,15,23]
	var bird:=i in [1,5,11,14,17,18]
	_anchor(b,"mane","skull",skull)
	if i in [3,6,9,12,13,15,19,21,23,24]:
		_jewel(b,skull+Y*k*.451-Z*k*.874,.236*k,pal)
	for d:int in [-1,1]:
		var s:=X*d
		var root:=skull+(s*.763+Y*.184+Z*.053)*k
		if dragon:
			# Ein Fächer am Kiefer, hinter den Augen und vor den alten Hörnern.
			_bud(b,profile,root,(s*1.894+Y*1.335+Z*.429)*k)
			for j in 3:
				var a:=skull+(s*.756-Y*.208*j)*k
				_leaf(b,a,a+(s*(1.07-j*.114)-Y*(.32+.264*j)+Z*1.02)*k,Y*k*.302,-Z*k*.134,pal[2],pal[3])
		elif i==12:
			var fork:=skull+(s*1.969+Y*2.048+Z*.342)*k
			_bud(b,profile,fork,(s*1.234+Y*.597-Z*.271)*k)
		elif i==13:
			_bud(b,profile,root,(s*1.089-Y*.512+Z*.559)*k,false)
		elif canid:
			_bud(b,profile,root,(s*1.36+Y*.508+Z*.476)*k)
			var rim:=skull+(s*.774+Y*.106-Z*.421)*k
			b._rod(rim,rim+(s*.716-Y*.433+Z*.688)*k,k*.119,0.,pal[3])
			_jewel(b,rim-Z*.065*k,k*.185,pal)
		elif i in [4,7,10,16,20,21]:
			_bud(b,profile,root,(s*1.022+Y*.689+Z*.673)*k,false)
		elif bird:
			_bud(b,profile,skull+(s*.538+Y*.601+Z*.016)*k,(s*.766+Y*1.013+Z*.678)*k)
		elif i in [0,3,6,8,9,19]:
			_bud(b,profile,root,(s*1.061+Y*.287+Z*.436)*k,false)
	if i==0:
		for d:int in [-1,1]:
			var a:=_point(b,"ear"+str(d))+(X*d*.113+Y*1.486+Z*.196)*k
			_anchor(b,"frond"+str(d),"ear"+str(d),a)
			_bud(b,profile,a,(X*d*.757+Y*.831-Z*.173)*k,false)
	elif i==13:
		var tail:=_point(b,"tail")
		_anchor(b,"feathers","tail",tail)
		for j in range(-4,5,2):
			var dir:=Y.rotated(Z,.239*j)
			var q:=tail+(dir*(4.957-.163*absf(j))+Z*1.189)*w
			_bud(b,profile,q-dir*w*.412,dir*w*1.127-Z*w*.18,false)
	elif i in [11,14,17,18,22,24]:
		# Auswuchs am Flügelhandgelenk. Er folgt der individuellen Schlagbewegung.
		var extent:=w*(4.64 if i in [17,24] else 3.722)
		for d:int in [-1,1]:
			var s:=X*d
			var parent:="wing"+str(d)
			var wrist:=_point(b,parent)+(s*.771+Y*(.353 if i==11 else .449 if i==14 else .717)-Z*.026)*extent
			_anchor(b,"pinion"+str(d),parent,wrist)
			_bud(b,profile,wrist,(s*1.062+Y*(1.041 if dragon else .912)-Z*.154)*w)
			var el:=_point(b,parent)+(s*.388+Y*.341+Z*.012)*extent
			if dragon:
				for j in 3:
					var centre:=el.lerp(wrist,j*.291)
					b._rod(centre,centre.lerp(wrist,.127),w*.352,w*.278,pal[3],7)
					_jewel(b,centre-Z*w*.312,w*.184,pal)
				_bud(b,profile,el,(Y*.789-s*.125-Z*.107)*w,false)
			else:
				_jewel(b,wrist-Z*w*.196,w*.271,pal)
	if i not in [0,1,5,11,13,14,17]:
		_anchor(b,"mantle","torso",shoulder)
		for d:int in [-1,1]:
			var s:=X*d
			var joint:=shoulder+(s*.84+Y*.273)*w
			_bud(b,profile,joint,(s*.965+Y*.894+Z*.334)*w)
			if i in [2,8,15,16,21,23]:
				# Kragen aus drei Schuppen vor dem Schulterblatt.
				for j in 3:
					var a:=joint-Z*w*.326-Y*w*.271*j
					_leaf(b,a,a+(s*(.55-.056*j)-Y*.677+Z*.341)*w,(s*.133+Z*.316)*w,-Z*w*.103,pal[1 if j%2 else 2],pal[3])
			if i in [3,7,10,15,20,22,24]:
				_bud(b,profile,rump+(s*.541+Y*.542)*w,(s*.632+Y*.947+Z*.528)*w,false)
	if i in [2,15]:
		# Buschiger Schweif: Ansatz und Verjüngung entsprechen dem Grundmodell.
		var sign0:=1.042 if i==2 else -.947
		var q:=rump+Z*w*3.436+Y*sign0*w*1.162
		_anchor(b,"train","tail",q)
		for d:int in [-1,1]:
			_bud(b,profile,q+X*d*.31*w,(X*d*.947+Y*.833+Z*.653)*w)
	elif i==23:
		# Alle sechs Schweife tragen einen eigenen, mitbewegten Flammenkragen.
		for d:int in [-1,1]:
			var s:=X*d
			for j in 3:
				var m:=j*.5
				var tip:=rump+(s*(1.54+2.931*m)+Y*(4.169-3.746*m)+Z*(1.46-m))*w
				var key:="%d_%d"%[d,j]
				_anchor(b,"tails"+key,"tail"+key,tip)
				_bud(b,profile,tip,(s*.928+Y*.749-Z*.341)*w,false)
				_jewel(b,tip-Z*w*.306,w*.254,pal)
	elif dragon:
		var tail_end:=rump+Vector3(sin(3.45)*.553,-1.35*sin(2.761),4.93)*w
		_anchor(b,"train","tail",tail_end)
		for d:int in [-1,1]:
			_bud(b,profile,tail_end,(X*d*1.067+Y*.561+Z*.609)*w,false)

# Mehrlagiger Schulterschutz. Durch die lokale Befestigung am Oberarm
# bleiben auch bei einem Hieb die Ellbogen und die Waffen frei.
static func _guard(b,parent:String,d:int,p:Vector3,w:float,profile:String,large:bool):
	var pal:Array=PALETTE[profile]
	var s:=X*d
	_anchor(b,"guard"+str(d),parent,p)
	var size:=w*(1.145 if large else .97)
	var mount:=p+s*size*.37
	b._form(mount,[[-.71*size,1.04*size,1.101*size],[0,1.169*size,1.21*size],[.71*size,.784*size,.88*size],[.931*size,.366*size,.437*size]],pal[1],8)
	b._form(mount,[[-.784*size,1.142*size,1.134*size],[-.542*size,1.193*size,1.182*size]],pal[3],8)
	var face:=mount-Z*size*1.103
	_jewel(b,face,size*.435,pal)
	for j in 3:
		var at:=mount+(s*.813+Z*(.416*j-.41)-Y*.417)*size
		var tip:=at+(s*(.689-.095*j)-Y*(.816+.179*j)+Z*.162)*size
		_leaf(b,at,tip,Z*size*.418,s*size*.21,pal[2 if j==0 else 1],pal[3])
	var height:=1.987 if large else 1.816
	_bud(b,profile,mount+(s*.697+Y*.399)*size,(s*1.249+Y*height+Z*.749)*size)
	if large:_bud(b,profile,mount+(s*.412+Y*.362+Z*.594)*size,(s*.506+Y*1.132+Z*1.026)*size,false)

static func _clan(b,i:int,profile:String):
	var pal:Array=PALETTE[profile]
	var heavy:bool=b.heavy
	var w:float=sqrt(b.wide)*(.165 if heavy else .142)
	var head:Vector3=b.head
	var k:float=.17*b.size_head
	var cape:=i in [0,2,6,9,10,11,14,15,17,18,19,24]
	var large:=i in [8,13,16,20,21,23,24]
	var mantle:=i in [7,11,15,17,22,24]
	for d:int in [-1,1]:
		var suffix:=str(d)
		var parent:="arm"+suffix
		var joint:=_point(b,parent)
		_guard(b,parent,d,joint,w,profile,large)
		if b.rig.has("weapon"+suffix) and i not in [7,22]:
			var wrist:=_point(b,"weapon"+suffix)
			# Die Manschette gehört zum Unterarm, nicht zur drehbaren Waffe.
			var elbow:=Vector3((.252*b.wide+.105)*d,b.shoulder-.304,.008)
			if i in [11,17,24]:elbow+=X*d*.12
			var a:=wrist.lerp(elbow,.214)
			var z:=wrist.lerp(elbow,.338)
			b._rod(a,z,w*.662,w*.731,pal[1],9)
			b._rod(a,a.lerp(z,.329),w*.68,w*.714,pal[3],9)
			_jewel(b,a.lerp(z,.438)+X*d*w*.449+Y*w*.406,w*.263,pal)
	if cape or heavy:
		_anchor(b,"helm","face",head)
		for d:int in [-1,1]:
			var s:=X*d
			var a:=head+(s*.746+Y*.451+Z*.077)*k
			if i in [2,6,11,14]:a+=Y*k*.292
			var ray:=(s*.732+Y*(1.171 if i in [2,6,11,14] else .913)+Z*.421)*k
			_bud(b,profile,a,ray,false)
			b._rod(a-Y*.156*k,a-Z*.556*k,.107*k,.08*k,pal[3],5)
			_jewel(b,a-Z*.537*k,k*.19,pal)
	if mantle:
		var centre:=Vector3(0,b.shoulder-.132,.092)
		_anchor(b,"frill","chest",centre)
		for d:int in [-1,1]:
			var s:=X*d
			var pivot:=centre+s*.113
			var bridge:=pivot+(s*.211+Y*.394+Z*.152)
			b._rod(pivot,bridge,.048,.024,pal[3],6)
			_bud(b,profile,bridge,(s*.262+Y*.398+Z*.132),i>=22)
			_leaf(b,pivot,bridge+s*.158,(s*.079-Y*.065),Z*.058,pal[1],pal[2])

static func _abyss(b,i:int,profile:String):
	var pal:Array=PALETTE[profile]
	var p:=_point(b,"torso")
	if i in [12,13,22]:
		var w:=.747 if i==22 else .53 if i==12 else .396
		var depth:=.437 if i==22 else .318 if i==12 else .336
		_anchor(b,"lid","lid",p)
		for d:int in [-1,1]:
			var s:=X*d
			var at:=p+Y*depth*(.83 if i!=13 else .19)+s*w*.758
			_bud(b,profile,at,(s*.511+Y*.721-Z*.286)*w)
			if i!=13:_bud(b,profile,at-s*.116*w-Z*depth*.515,(s*.339+Y*.461-Z*.349)*w,false)
		_anchor(b,"lock","torso",p)
		for d:int in [-1,1]:
			var r:=p+X*d*w*.787-Y*w*.219-Z*depth*1.024
			_jewel(b,r,w*.145,pal)
	elif i==14:
		_anchor(b,"frill","torso",p)
		for d:int in [-1,1]:
			var at:=Y*1.327+X*.289*d
			_bud(b,profile,at,X*d*.37+Y*.381-Z*.067)
			_bud(b,profile,at-Y*.266,X*d*.329-Y*.094+Z*.176,false)
	elif i in [15,16,17]:
		# Umlaufende Kristalle wachsen aus dem Reifen und drehen mit ihm.
		for d:int in [-1,1]:
			var s:=X*d
			var a:=p+Y*d*(.465 if i==16 else .282)
			_anchor(b,"spindle"+str(d),"torso",a)
			for side:int in [-1,1]:
				var at:=a+X*side*.17
				_bud(b,profile,at,X*side*.391+Y*d*.321+Z*.171)
	else:
		var armored:=i in [4,5,6,7,19,21,24]
		var spirit:=i in [8,9,10,11,20,23]
		var big:=i in [6,7,19,20,21,23,24]
		var head:=_point(b,"head")+Y*.17
		var k:=.234 if spirit or armored else .203
		if i==23:head-=Z*.077
		if not armored and i!=8 or i in [6,7,21,24]:
			_anchor(b,"helm","head",head)
			for d:int in [-1,1]:
				var s:=X*d
				var at:=head+(s*.816+Y*.285)*k
				_bud(b,profile,at,(s*.869+Y*1.21+Z*.52)*k,false)
		for d:int in [-1,1]:
			var parent:="arm"+str(d)
			var mount:=_point(b,parent)
			var w:=.173 if spirit else .139
			if armored:
				w={4:.227,5:.181,6:.294,7:.241,19:.281,21:.187,24:.378}[i]
			if i==8:w=.126
			_guard(b,parent,d,mount,w,profile,big)
		if spirit or i==24:
			var bridge:=head-Y*.307+Z*.117
			_anchor(b,"frill","torso",bridge)
			var hx:=.513 if big else .388
			for d:int in [-1,1]:
				var s:=X*d
				var stem:=bridge+(s*.613+Y*.839+Z*.344)*hx
				b._rod(bridge,stem,hx*.133,hx*.084,pal[1])
				_bud(b,profile,stem,(s*.488+Y*1.07+Z*.114)*hx,big)
				b._rod(stem,stem+Y*hx*.266,hx*.122,hx*.08,pal[3],7)
				_jewel(b,stem-Z*.036,hx*.138,pal)

# Biegsame Ansätze schwingen schwach gegen die Bewegungsrichtung.
# Keine akkumulierten Transformationen. So verhält sich die Kopie aus dem
# Mesh-Cache genauso wie das zuerst erzeugte Exemplar.
static func animate(b,_key:String,profile:String,t:float,phase:float,pace:float,hit:float)->void:
	var soft:=profile in ["moss","honey","venom","tide"]
	var magic:=profile in ["crystal","soul","shade","ember","storm"]
	var ripple:=sin(2.886*t)+.517*pace*cos(phase)
	for suffix in ["-1","1"]:
		var d:float=-1. if suffix=="-1" else 1.
		for part in ["ecofrond","ecopinion","ecospindle"]:
			var n:Node3D=b.rig.get(part+suffix)
			if n==null:continue
			n.rotation.z=d*(.117*ripple if soft else .061*ripple)+.144*hit*d
			n.rotation.x=sin(2.526*t+d*.54)*.058+pace*.074
	for part in ["ecotrain","ecofrill","ecohelm","ecomane","ecocalyx0","ecocarapace","ecofeathers","ecolid","ecomantle"]:
		var n:Node3D=b.rig.get(part)
		if n==null:continue
		if soft:n.rotation.x=.037*ripple+.063*hit
		if magic:
			var breathing:=.023*sin(3.21*t)+.075*hit
			n.scale=Vector3(1.+.45*breathing,1.+breathing,1.+.20*breathing)
