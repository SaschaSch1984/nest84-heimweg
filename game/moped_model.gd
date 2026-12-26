extends Node3D
## 16-inch wheels in local YZ, front at -Z. Meshes cached per process.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const O=Vector3.ZERO
const R=.289
const REAR=Vector3(0,R,.606)
const FRONT=Vector3(0,R,-.606)
const RED=Color("df171f")
const SCARLET=Color("fa322c")
const DARK=Color("76151e")
const BLACK=Color("171b20")
const TREAD=Color("25292d")
const ALU=Color("abb9bf")
const ALLOY=Color("68757c")
const CHROME=Color("d4e4ee")
const WHITE=Color("fff2d6")
const GOLD=Color("ffcc5d")
const AMBER=Color("ff800d")
const LEATHER=Color("2a2626")
const WOOD=Color("79482c")
const TARP=Color("245060")
static var cache={}
var wheels=[]
var headlight
var phase=0.
var pts=PackedVector3Array()
var ns=PackedVector3Array()
var cs=PackedColorArray()
func _tri(a,b,c,tint,inside):
	var n=(c-a).cross(b-a)
	if n.length_squared()<.0000000000000001:return
	n=n.normalized()
	if n.dot(a-inside)<0:
		var t=c
		c=b
		b=t
		n=-n
	pts.append(a)
	pts.append(b)
	pts.append(c)
	for i in 3:
		ns.append(n)
		cs.append(tint)
func quad(a,b,c,d,tint,inside):
	_tri(a,b,c,tint,inside)
	_tri(a,c,d,tint,inside)
func done(tag):
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=pts
	arrays[Mesh.ARRAY_NORMAL]=ns
	arrays[Mesh.ARRAY_COLOR]=cs
	var surface=ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.43 if tag!="work" else .85
	mat.metallic=.11 if tag=="chassis" else 0.
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface.surface_set_material(0,mat)
	cache[tag]=surface
	pts=PackedVector3Array()
	ns=PackedVector3Array()
	cs=PackedColorArray()
func _mesh(tag,p):
	var m=MeshInstance3D.new()
	m.mesh=cache[tag]
	m.position=p
	add_child(m)
	m.visibility_range_end=68. if tag=="work" else 53.
	return m
func box(p,x,y,z,c,axis=Basis.IDENTITY):
	var v=[axis.x*x*.5,axis.y*y*.5,axis.z*z*.5]
	for i in 3:
		for d in [-1,1]:
			var r=p+v[i]*d
			var a=v[(i+1)%3]
			var b=v[(i+2)%3]
			quad(r+a+b,r-a+b,r-a-b,r+a-b,c,p)
func rod(p,q,r,tone,n=8,e=-1.):
	var w=(p-q).normalized()
	var y=w.cross(Y if absf(w.y)<.9 else Z).normalized()
	var z=w.cross(y)
	if e<0:e=r
	var mid=(p+q)*.5
	for i in n:
		var t=TAU*i/n
		var b=t+TAU/n
		var u=y*cos(t)+z*sin(t)
		var v=y*cos(b)+z*sin(b)
		quad(p+u*r,p+v*r,q+v*e,q+u*e,tone,mid)
		_tri(p,p+v*r,p+u*r,tone,mid)
		_tri(q,q+v*e,q+u*e,tone,mid)
func beam(a,b,w,c):
	var axis=(b-a).normalized()
	var side=axis.cross(Y if absf(axis.y)<.88 else Z).normalized()
	box((a+b)*.5,w,w,(b-a).length(),c,Basis(side,axis.cross(side),axis))
func band(p,rad,rx,ry,c,start=0.,span=TAU,n=48,m=8):
	var around=TAU/m
	for i in n:
		var t=start+span*i/n
		var a=Y*cos(t)+Z*sin(t)
		var b=Y*cos(t+span/n)+Z*sin(t+span/n)
		var u=p+a*rad
		var v=p+b*rad
		for j in m:
			var r=around*j
			var x0=X*(rx*cos(r))
			var x1=X*(rx*cos(r+around))
			var y0=ry*sin(r)
			var y1=ry*sin(r+around)
			quad(u+x0+a*y0,v+x0+b*y0,v+x1+b*y1,u+x1+a*y1,c,(u+v)*.5)
func shell(slices,tint,power=.67,n=16):
	var prev=[]
	var last=O
	for slice in slices:
		var at=Vector3(0,slice[1],slice[0])
		var ring=[]
		for j in n:
			var a=TAU*j/n
			var x=signf(cos(a))*pow(absf(cos(a)),power)
			var y=signf(sin(a))*pow(absf(sin(a)),power)
			ring.append(at+X*slice[2]*x+Y*slice[3]*y)
		if prev.size():
			for j in n:
				var k=(j+1)%n
				quad(prev[j],prev[k],ring[k],ring[j],tint if j<n/2 else tint.darkened(.16),.5*(at+last))
		prev=ring
		last=at
func _wheel():
	band(O,.251,.041,.038,TREAD,0.,TAU,48,12)
	band(O,.213,.033,.011,CHROME)
	band(O,.204,.026,.008,ALLOY)
	rod(X*-.049,X*.049,.072,ALU,18)
	for d in [-1,1]:
		var f=X*d
		band(f*.036,.245,.0067,.016,WHITE,0.,TAU,48,8)
		band(f*.032,.224,.005,.004,CHROME,0.,TAU,48,6)
		rod(f*.049,f*.052,.061,ALLOY,20)
		rod(f*.052,f*.058,.049,ALU,20)
		rod(f*.058,f*.07,.021,ALLOY,12)
		rod(f*.079,f*.092,.015,CHROME,6)
		for j in 18:
			var t=TAU*j/18+.084*d
			var p=Y*cos(t)+Z*sin(t)
			var u=Y*cos(t+.28)+Z*sin(t+.28)
			var v=Y*cos(t-.28)+Z*sin(t-.28)
			rod(p*.059+f*.036,u*.205+f*.012,.0023,CHROME,4)
			rod(p*.059+f*.036,v*.205+f*.012,.0022,ALU,4)
	for i in 40:
		var b=Basis(X,i*TAU/40.)
		box(b.y*.288,.042,.003,.009,BLACK,b*Basis(Y,.21 if i%2 else -.21))
	done("wheel")
func _frame():
	# Red steel mudguards with rolled edges.
	for wh in [FRONT,REAR]:
		var t=-1.22 if wh==FRONT else -1.55
		var a=2.58 if wh==FRONT else 3.17
		band(wh,.337,.059,.021,RED,t,a,32,12)
		for d in [-1,1]:band(wh+X*.057*d,.332,.004,.006,SCARLET,t,a,32,5)
	rod(FRONT-X*.089,FRONT+X*.089,.013,ALU)
	rod(REAR-X*.09,REAR+X*.09,.016,ALU)
	# Tubular central frame and headstock.
	var head=Vector3(0,.866,-.422)
	var pivot=Vector3(0,.315,.106)
	rod(head,pivot,.034,BLACK)
	rod(head,Vector3(0,.521,.203),.034,BLACK)
	rod(head,head+Vector3(0,-.17,-.05),.046,BLACK)
	for d in [-1,1]:
		var s=X*d
		var fork=FRONT+s*.079
		var stop=head+s*.079
		rod(fork-Y*.028,fork.lerp(stop,.54),.024,ALU,12)
		rod(fork.lerp(stop,.5),stop+Y*.036,.016,CHROME)
		for i in 10:
			var p=fork.lerp(stop,.47+i*.022)
			rod(p,p+Vector3(0,.013,.004),.027,BLACK,10,.021)
		rod(fork.lerp(stop,.68),stop,.024,BLACK)
		rod(fork.lerp(stop,.49),FRONT+Vector3(d*.045,.307,.093),.009,ALU)
		rod(fork.lerp(stop,.49),FRONT+Vector3(d*.046,.291,-.139),.009,ALU)
		var swing=REAR+s*.075
		var top=Vector3(d*.075,.667,.452)
		rod(pivot+s*.073,swing,.021,BLACK)
		rod(swing,swing.lerp(top,.61),.02,ALU)
		rod(swing.lerp(top,.4),top,.019,BLACK)
		for j in 9:
			var p=swing.lerp(top,.426+j*.054)
			rod(p,p+Vector3(0,.011,-.004),.028,CHROME,10,.027)
		rod(top-Y*.014,top+Y*.036,.025,ALU)
		rod(pivot+s*.08,Vector3(.107*d,.659,.126),.017,BLACK)
		rod(top,pivot+s*.067,.015,BLACK)
		rod(Vector3(.083*d,.664,.076),Vector3(.079*d,.664,.735),.015,BLACK)
		rod(top,Vector3(d*.068,.658,.808),.009,CHROME)
		rod(Vector3(.075*d,.304,.144),Vector3(.1*d,.242,.391),.012,ALLOY)
		rod(Vector3(.09*d,.242,.391),Vector3(.211*d,.242,.391),.018,BLACK)
		rod(Vector3(.099*d,.228,-.059),Vector3(.228*d,.228,-.059),.023,BLACK)
		rod(Vector3(d*.047,.6,.698),Vector3(d*.145,.632,.929),.012,ALLOY)
		rod(Vector3(d*.082,.774,.65),Vector3(d*.082,.774,.882),.01,CHROME)
		rod(Vector3(d*.082,.774,.882),Vector3(d*.117,.705,.882),.01,CHROME)
		rod(Vector3(d*.117,.705,.882),Vector3(d*.08,.674,.747),.01,CHROME)
	for j in 4:rod(Vector3(-.085,.775,.69+j*.052),Vector3(.085,.775,.69+j*.052),.008,CHROME)
	rod(Vector3(-.214,.228,-.059),Vector3(.214,.228,-.059),.011,ALU)
	# Chain case, chain tubes and long polished exhaust.
	rod(REAR-X*.068,REAR-X*.093,.087,BLACK,16)
	for d in [-1,1]:rod(REAR-X*.084+Y*.064*d,Vector3(-.084,.326+.037*d,.047),.021,TREAD)
	var pipe=[Vector3(0,.442,-.226),Vector3(.022,.433,-.302),Vector3(.04,.37,-.341),Vector3(.078,.278,-.327),Vector3(.127,.219,-.249),Vector3(.143,.208,-.111)]
	for i in pipe.size()-1:rod(pipe[i],pipe[i+1],.019,CHROME,10)
	rod(pipe.back(),Vector3(.14,.223,.181),.02,ALU,16,.036)
	rod(Vector3(.14,.223,.181),Vector3(.14,.277,.814),.037,CHROME,16)
	for t in [0.,.36,.74,.96]:
		var p=Vector3(.14,.223,.181).lerp(Vector3(.14,.277,.814),t)
		rod(p,p+Z*.019,.041,ALLOY,12)
	rod(Vector3(.14,.277,.814),Vector3(.14,.288,.905),.037,ALU,16,.022)
	rod(Vector3(.14,.288,.905),Vector3(.14,.289,.928),.017,BLACK,10)
	# Clutch covers, fan-cooled engine, carburettor, spark plug.
	rod(X*-.102+Y*.317-Z*.029,X*.102+Y*.317-Z*.029,.105,ALLOY,20)
	box(Vector3(0,.319,.035),.188,.146,.153,ALLOY)
	rod(X*-.107+Y*.324+Z*.06,X*.107+Y*.324+Z*.06,.069,ALU,16)
	for d in [-1,1]:
		var p=X*.103*d+Y*.317-Z*.029
		rod(p,p+X*.023*d,.099,ALU,20,.084)
		rod(p+X*.023*d,p+X*.027*d,.063,ALLOY,18)
		for i in 6:
			var at=p+X*.019*d+Basis(X,TAU*i/6).y*.082
			rod(at,at+X*.01*d,.006,BLACK,6)
	rod(Vector3(0,.326,-.055),Vector3(0,.519,-.167),.073,ALLOY,8)
	for i in 9:
		var b=Basis(X,-.47)
		var p=Vector3(0,.362,-.085)+b.y*.018*i
		box(p,.181,.009,.149,ALU if i%2 else CHROME,b)
	rod(Vector3(0,.509,-.157),Vector3(0,.562,-.183),.011,WHITE)
	rod(Vector3(0,.562,-.183),Vector3(0,.586,-.242),.01,BLACK)
	rod(Vector3(.018,.445,-.075),Vector3(.018,.478,.1),.023,ALLOY)
	rod(Vector3(.026,.424,.012),Vector3(.026,.528,.012),.027,ALU)
	# Curved, pinstriped tank, petrol cap, side panels, one-piece seat.
	shell([[-.443,.789,.003,.008],[-.424,.781,.069,.076],[-.361,.788,.108,.107],[-.26,.775,.122,.115],[-.125,.741,.119,.096],[-.058,.726,.098,.069],[.011,.715,.061,.045],[.039,.705,.002,.003]],RED,.84,24)
	var cap=Vector3(0,.896,-.321)
	rod(cap,cap+Y*.014,.035,ALLOY,20)
	rod(cap+Y*.014,cap+Y*.021,.036,CHROME,20)
	shell([[.052,.544,.005,.012],[.099,.554,.136,.096],[.231,.533,.143,.117],[.299,.535,.132,.115],[.378,.559,.068,.074],[.404,.611,.005,.015]],RED,.48)
	shell([[-.03,.729,.008,.003],[-.007,.725,.099,.034],[.053,.728,.119,.052],[.278,.723,.131,.055],[.574,.731,.136,.063],[.66,.746,.127,.067],[.694,.751,.094,.057],[.714,.749,.003,.004]],LEATHER,.47)
	for d in [-1,1]:
		rod(Vector3(.135*d,.733,.31),Vector3(.139*d,.741,.612),.005,WHITE)
		rod(Vector3(.117*d,.739,.03),Vector3(.135*d,.733,.31),.005,WHITE)
		for i in 2:
			var z=.159+i*.119
			rod(Vector3(.14*d,.48,z),Vector3(.15*d,.48,z),.008,CHROME,6)
		for j in 2:
			var p=Vector3(.146*d,.505-j*.01,.171)
			rod(p,p+Z*.092,.0025,WHITE if j==0 else GOLD,4)
		var line=[Vector3(.089*d,.732,-.391),Vector3(.111*d,.728,-.332),Vector3(.116*d,.719,-.238),Vector3(.112*d,.696,-.141),Vector3(.094*d,.69,-.067)]
		for i in line.size()-1:rod(line[i],line[i+1],.0032,WHITE,5)
	box(Vector3(0,.761,.328),.272,.047,.034,BLACK)
	# Lighting, speedometer and handlebar.
	for h in [.715,.863]:rod(Vector3(-.113,h,-.682+.29*h),Vector3(.113,h,-.682+.29*h),.021,ALLOY)
	var lamp=Vector3(0,.841,-.518)
	rod(lamp+Z*.058,lamp-Z*.058,.061,BLACK,20,.089)
	rod(lamp-Z*.055,lamp-Z*.072,.093,CHROME,20)
	rod(lamp-Z*.072,lamp-Z*.084,.081,Color("ffdf8b"),20,.071)
	rod(lamp-Z*.084,lamp-Z*.09,.071,Color("fff7cf"),20,.017)
	rod(Vector3(0,.894,-.478),Vector3(0,.988,-.441),.044,BLACK,14)
	rod(Vector3(0,.981,-.444),Vector3(0,.991,-.44),.045,CHROME,16)
	for d in [-1,1]:
		var p=Vector3(d*.144,.547,.922)
		for v in [p,Vector3(.144*d,.793,-.494)]:
			rod(v,v-X*.085*d,.01,BLACK)
			rod(v-Z*.024,v+Z*.024,.037,BLACK,14)
			rod(v-Z*.036,v+Z*.036,.032,AMBER,14)
		var grip=[Vector3(0,.917,-.405),Vector3(.102*d,.917,-.405),Vector3(.176*d,.995,-.377),Vector3(.264*d,1.016,-.337),Vector3(.36*d,1.012,-.3)]
		for j in grip.size()-1:rod(grip[j],grip[j+1],.011 if j<3 else .018,CHROME if j<3 else BLACK)
		rod(grip[2],grip[2]+Vector3(.163*d,.02,-.061),.006,ALU)
		rod(grip[2],grip[2]+Vector3(0,-.12,-.07),.007,BLACK)
		if d==-1:
			var mirror=Vector3(d*.306,1.167,-.379)
			rod(grip[2],mirror,.007,CHROME)
			rod(mirror-Z*.017,mirror,.054,BLACK,16)
			rod(mirror,mirror+Z*.004,.049,ALU,16)
	box(Vector3(0,.63,.924),.137,.085,.074,BLACK)
	box(Vector3(0,.633,.96),.126,.067,.039,Color("ee2327"))
	box(Vector3(0,.487,.97),.17,.145,.013,WHITE)
	done("chassis")
func badge(text,p,rot,scale_factor,color=WHITE):
	var l=Label3D.new()
	add_child(l)
	l.text=text
	l.font_size=42
	l.pixel_size=scale_factor
	l.position=p
	l.rotation.y=rot
	l.modulate=color
	l.outline_size=4
	l.outline_modulate=BLACK
	l.visibility_range_end=18.
	l.double_sided=false
	return l
func bike():
	if not cache.has("wheel"):_wheel()
	if not cache.has("chassis"):_frame()
	for p in [FRONT,REAR]:wheels.append(_mesh("wheel",p))
	_mesh("chassis",O)
	badge("EU\nH 84",Vector3(0,.488,.979),0.,.00116,BLACK)
	headlight=SpotLight3D.new()
	headlight.position=Vector3(0,.841,-.632)
	headlight.rotation.x=-.14
	headlight.light_color=Color("ffe7bb")
	headlight.spot_range=9.6
	headlight.spot_angle=32
	headlight.light_energy=2.8
	headlight.visible=false
	add_child(headlight)
# Passenger tub in the local coordinates of the chassis. The side wheel
# rolls independently because its diameter is smaller than the main pair.
const CARTX=.677
const AXLE=Vector3(1.038,R*.78,.214)
const PILLOW=Vector3(CARTX,.319,.121)
var pod
var sidewheel
var sidephase=0.
func _tub():
	# Low suspended cradle, wheel bearings and suspension springs.
	for z in [-.214,.374]:
		rod(Vector3(.023,.264,z),Vector3(.886,.217,z),.023,BLACK)
		rod(Vector3(.11,.438,z),Vector3(.475,.201,z),.018,ALLOY)
		rod(Vector3(.27,.26,z),Vector3(.378,.251,z),.028,CHROME)
		rod(Vector3(.873,.217,z),AXLE,.022,BLACK)
		for d in [-1,1]:
			var p=Vector3(CARTX+d*.164,.212,z)
			rod(p,p+.089*Y,.017,ALLOY)
			for i in 4:rod(p+.018*i*Y,p+(.018*i+.009)*Y,.03,CHROME)
	rod(AXLE-X*.19,AXLE+X*.082,.025,ALU,8)
	rod(AXLE+X*.08,AXLE+X*.093,.038,CHROME,12)
	band(AXLE,.264,.05,.016,RED,-1.23,2.77,34,10)
	for d in [-1,1]:
		band(AXLE+X*.05*d,.262,.004,.006,SCARLET,-1.23,2.77,32,5)
		for angle in [-.7,.64]:
			rod(AXLE+X*.066*d,AXLE+X*.06*d+(Y*cos(angle)+Z*sin(angle))*.25,.008,CHROME)
	# Upholstered tub. Individual sections are open at the top.
	var last=[]
	var inside=Vector3(CARTX,.371,.12)
	var ribs=[[-.618,.017,.452,.443],[-.599,.109,.471,.378],[-.538,.19,.516,.31],[-.442,.243,.534,.255],[-.305,.257,.518,.24],[-.083,.268,.46,.235],[.215,.264,.464,.237],[.422,.252,.545,.251],[.552,.229,.59,.274],[.675,.169,.555,.312],[.727,.087,.516,.36],[.748,.019,.459,.44]]
	for row in ribs:
		var z=row[0]
		var w=row[1]
		var low=row[3]
		var high=row[2]
		var h=high-low
		var section=[]
		for key in [[-.924,1.],[-1.,.823],[-1.,.539],[-.949,.239],[-.75,.057],[-.415,0.],[.415,0.],[.75,.057],[.949,.239],[1.,.539],[1.,.823],[.924,1.]]:
			section.append(Vector3(CARTX+w*key[0],low+key[1]*h,z))
		if last.size():
			for j in 11:
				var c=DARK if j in [3,4,5,6,7] else RED
				if j in [0,10]:c=WHITE
				quad(last[j],last[j+1],section[j+1],section[j],c,inside)
			for k in [0,11]:
				rod(last[k],section[k],.011,LEATHER)
				rod(last[k]-Y*.013,section[k]-Y*.013,.005,CHROME,6)
			for k in [1,10]:rod(last[k],section[k],.006,GOLD,6)
			if z<=-.442 or z>=.675:
				quad(last[0],last[11],section[11],section[0],RED if z<0 else LEATHER,inside)
		last=section
	box(PILLOW,.41,.068,.973,LEATHER)
	for j in 8:box(PILLOW+Y*.037+Z*(j*.115-.412),.4,.02,.093,Color("683637"))
	# Headlight, rear light and guard rail.
	var c=Vector3(CARTX,.423,-.583)
	rod(c+Z*.058,c-Z*.042,.073,CHROME,20,.054)
	rod(c-Z*.042,c-Z*.052,.048,Color("fff3bf"),20,.039)
	c=Vector3(CARTX,.431,.718)
	rod(c,c+Z*.035,.068,ALLOY,16,.049)
	rod(c+Z*.035,c+Z*.059,.044,Color("ff3a26"),16,.033)
	for d in [-1,1]:
		var t=Vector3(CARTX+.226*d,.51,-.356)
		rod(t,t+Y*.05,.01,CHROME)
		rod(t+Y*.05,t+Y*.07-Z*.082,.01,CHROME)
		rod(t+Y*.07-Z*.082,Vector3(CARTX,.572,-.542),.01,CHROME)
		# Small embossed brass paw.
		var e=Vector3(CARTX+d*.269,.359,.048)
		rod(e,e+X*d*.01,.03,GOLD,12)
		for j in 4:
			var p=e+Y*(.04+(.016 if j in [1,2] else 0))+Z*(j-1.5)*.026
			rod(p,p+X*d*.009,.011,GOLD,8)
		for j in 6:
			var p=Vector3(CARTX+.265*d,.301,-.137+j*.051)
			rod(p,p+X*d*.008,.005,CHROME,6)
	done("hound_pod")
func sidecar(on):
	if on and not is_instance_valid(pod):
		if not cache.has("hound_pod"):_tub()
		pod=_mesh("hound_pod",O)
		sidewheel=_mesh("wheel",AXLE)
		sidewheel.scale=Vector3.ONE*.78
	if is_instance_valid(pod):
		pod.visible=on
		sidewheel.visible=on

func spin(meters):
	phase=fposmod(phase-meters/R,TAU)
	for w in wheels:w.rotation.x=phase
	if is_instance_valid(sidewheel) and sidewheel.visible:
		sidephase=fposmod(sidephase-meters/(R*.78),TAU)
		sidewheel.rotation.x=sidephase

func _bench():
	for j in 18:
		box(Vector3(-2.123+.25*j,.012,1.016),.247,.018,2.77,WOOD.darkened(.13+.066*(j%3)))
	# Workshop occupies a shallow niche between the guild and the forge.
	for i in 12:
		var x=-1.98+.36*i
		box(Vector3(x,1.14,-.27),.351,2.25,.069,WOOD.darkened(.05*(i%4)))
		box(Vector3(x,2.4,.554),.362,.058,2.31,TARP if i%4!=3 else WHITE,Basis(X,.155))
		box(Vector3(x,2.152,1.656),.36,.157,.041,TARP if i%4!=3 else WHITE)
		box(Vector3(x,2.063-.03*int(i%4==3),1.656),.31,.048,.028,TARP if i%4!=3 else WHITE)
	box(Vector3(0,2.129,1.595),4.4,.105,.093,WOOD)
	box(Vector3(0,.873,.098),4.29,.125,.655,WOOD)
	box(Vector3(0,.918,.429),4.39,.082,.08,WOOD.lightened(.11))
	box(Vector3(0,.802,.427),4.25,.096,.037,ALLOY)
	for d in [-1,1]:
		var x=d*2.045
		box(Vector3(x,1.21,-.087),.14,2.48,.142,WOOD.darkened(.14))
		box(Vector3(x,.457,.313),.14,.91,.142,WOOD.darkened(.14))
		beam(Vector3(x,1.42,-.084),Vector3(x,2.192,1.14),.089,WOOD.lightened(.06))
		for q in [1.73,.972,.126]:
			box(Vector3(x,q,-.085),.165,.079,.17,ALLOY)
		var cord=Vector3(x*.822,2.27,1.1)
		rod(cord,cord-Y*.31,.009,ALLOY)
		rod(cord-Y*.3,cord-Y*.362,.073,BLACK,8,.112)
		rod(cord-Y*.36,cord-Y*.51,.094,GOLD,8,.066)
		rod(cord-Y*.51,cord-Y*.54,.077,BLACK)
	for i in 6:
		var p=Vector3(.357+.263*i,.474,.208)
		box(p,.249,.576,.329,RED.darkened(.16))
		for r in 4:
			box(p+Y*(.064+.069*r)+Z*.171,.231,.058,.02,SCARLET)
			box(p+Y*(.064+.069*r)+Z*.189,.107,.013,.022,ALU)
	for i in 2:
		var p=Vector3(-1.69+i*.638,.354,.258)
		band(p,.287,.076,.061,BLACK)
		band(p,.297,.077,.034,TREAD)
	box(Vector3(-.69,.537,-.06),1.031,.137,.196,WOOD)
	box(Vector3(-.559,1.405,-.189),2.27,.815,.058,TARP)
	for i in 7:
		var p=Vector3(-1.517+i*.244,1.653,-.108)
		var q=p-Y*(.334+.025*i)
		beam(p,q,.038,CHROME)
		for d in [-1,1]:
			beam(p+X*d*.045,p+X*d*.033+Y*.062,.031,ALU)
		beam(p-X*.052,p+X*.052,.024,CHROME)
		rod(q-Z*.02,q+Z*.02,.047,CHROME)
		rod(q-Z*.026,q+Z*.024,.024,ALLOY,6)
	for i in 6:
		var p=Vector3(.762+.199*i,.937,.144)
		rod(p,p+Y*.26,.066,RED if i%2 else GOLD)
		rod(p+Y*.262,p+Y*.298,.028,BLACK)
		rod(p+Y*.056,p+Y*.177,.067,WHITE)
	box(Vector3(1.198,1.532,-.18),1.16,.52,.06,TARP)
	for j in 3:
		rod(Vector3(-.347,.948+j*.012,.113),Vector3(.288,.948+j*.012,.158),.016,ALU)
	for d in [-1,1]:
		box(Vector3(-.845+d*.168,1.105,.278),.088,.155,.187,ALLOY)
	box(Vector3(-.845,1.011,.278),.481,.129,.15,RED)
	rod(Vector3(-1.184,1.012,.302),Vector3(-.522,1.012,.302),.018,CHROME)
	rod(Vector3(-1.176,.896,.302),Vector3(-1.176,1.141,.302),.013,CHROME)
	done("work")
func workshop():
	if not cache.has("work"):_bench()
	_mesh("work",O)
	badge("KARLS",Vector3(1.196,1.625,-.14),0.,.00528)
	badge("ZWEIRÄDER",Vector3(1.196,1.431,-.14),0.,.00346,GOLD)
