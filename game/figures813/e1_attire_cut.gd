extends RefCounted
## Original folded double collar, tailor's pin, tab closures and travelling scarf.
## Drafted in the actor's neutral stance, metres above the boots.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const HIP=Vector3(0,.81,0)
const HIDE=Color("5b3327")
const EDGE=Color("ad6f42")
const ROPE=Color("f1d09d")
const BRASS=Color("d99746")
const DARK=Color("36212a")
var _p:=PackedVector3Array()
var _n:=PackedVector3Array()
var _c:=PackedColorArray()
var _i:=PackedInt32Array()
var role:int
var mode:int
var dye:Color
var trim:Color

func make(key:Array)->ArrayMesh:
	role=key[0]
	mode=key[1]
	var pack:int=key[2]
	dye=key[3]
	trim=key[4]
	_collar()
	if role==0:
		if mode==1:_streamer()
		if pack>0 and mode>0:_lift_straps(pack,key[5])
		if pack==1:_pack_binding()
		elif pack==2:_leather_binding()
	elif role==1:_pin()
	else:_tabs()
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=_p
	data[Mesh.ARRAY_NORMAL]=_n
	data[Mesh.ARRAY_COLOR]=_c
	data[Mesh.ARRAY_INDEX]=_i
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh

func _v(p:Vector3,n:Vector3,c:Color,tag:int):
	_p.append(p-HIP)
	_n.append(n.normalized())
	_c.append(Color(c,.1*tag))

func _tri(a:int,b:int,c:int):
	var n:=(_p[b]-_p[a]).cross(_p[c]-_p[a])
	if n.length_squared()<1e-16:return
	_i.append(a)
	if n.dot(_n[a]+_n[b]+_n[c])>0.:
		_i.append(c)
		_i.append(b)
	else:
		_i.append(b)
		_i.append(c)

func _cell(a:int,b:int):
	_tri(a,a+1,b)
	_tri(a+1,b+1,b)

func _pipe(a:Vector3,b:Vector3,r:float,h:float,col:Color,tag:int=3,sides:int=5):
	var axis:=(b-a).normalized()
	var e1:=axis.cross(X if absf(axis.x)<.8 else Y).normalized()
	var e2:=axis.cross(e1)
	var start:=_p.size()
	# Both ends use the same radial normal and wrap to the first vertex.
	for i in sides:
		var u:=float(i)*TAU/sides
		var n:=cos(u)*e1+sin(u)*e2
		_v(a+n*r,n,col,tag)
		_v(b+n*h,n,col,tag)
	for i in sides:_cell(start+2*i,start+2*((i+1)%sides))

func _stud(p:Vector3,r:float,col:Color,tag:int=3):
	var base:=_p.size()
	for band in 3:
		for j in 11:
			var t:=TAU*j/10.
			var d:=cos(t)*X+sin(t)*Y
			var n:=d-Z*(.15 if band==0 else 1.65 if band==1 else 4.)
			var pt:=p+d*r*(1. if band==0 else .81 if band==1 else 0.)-Z*r*band*.25
			_v(pt,n,col.darkened(.22 if band==0 else 0.),tag)
		if band>0:
			for i in 10:_cell(base+i,base+i+11)
			base+=11

func _section(theta:float,slice_data:Array)->Vector3:
	var across:=sin(theta)
	var back:=-cos(theta)
	var front:=maxf(0.,-back)
	var dip:=float(slice_data[3])
	var y:=float(slice_data[0])+front*dip
	var w:=float(slice_data[1])
	var depth:=float(slice_data[2])
	var wave:=.008*sin(3.*theta+1.3)+.01*across
	if role==1:
		wave+=.006*cos(theta*16.)*front
		depth+=.005*cos(theta*16.)
	elif role==0:
		wave+=front*(.009*across-.025*maxf(0.,1.-absf(across+.18)*1.8))
	else:
		wave+=.004*sin(6.*theta)
	if mode==0:wave*=.38
	return Vector3(across*w,y+wave,back*depth)

func _collar():
	var profile:Array
	if mode==0:
		profile=[[1.389,.193,.151,-.016,.36],[1.408,.18,.154,-.017,.09],[1.433,.159,.149,-.017,.22],[1.442,.148,.15,-.012,.03],[1.45,.137,.144,-.011,.05],[1.452,.09,.097,-.004,.3]]
	elif role==0:
		# The top fold clears the brass pin and braid of every equipped cloak.
		profile=[[1.362,.266,.188,.005,.35],[1.367,.304,.224,.011,.26],
			[1.378,.304,.228,.012,.08],[1.394,.284,.211,.008,.12],
			[1.401,.27,.198,.004,.26],[1.413,.262,.195,.004,.11],
			[1.427,.228,.183,.002,.04],[1.436,.209,.179,.002,.23],
			[1.45,.195,.175,.002,.05],[1.468,.173,.158,.002,.02],
			[1.473,.151,.135,.002,.14],[1.474,.084,.085,.002,.3]]
	else:
		# The seam closes above the natural shoulders. Narrow alternating rings
		# make fold valleys hold a cooler shadow from every camera angle.
		profile=[[1.314,.28,.215,-.029,.37],[1.328,.313,.229,-.024,.24],
			[1.343,.315,.235,-.021,.045],[1.365,.3,.232,-.018,.09],
			[1.38,.29,.221,-.018,.29],[1.397,.278,.215,-.018,.07],
			[1.415,.249,.199,-.011,.033],[1.425,.224,.19,-.009,.25],
			[1.438,.211,.181,-.008,.07],[1.459,.188,.161,-.005,.014],
			[1.467,.153,.143,-.003,.17],[1.47,.085,.09,-.002,.38]]
	# Sample the offset once per grid point. Central differences on adjacent
	# rows give the fold its normal. The seam wraps to vertex 0 without a split.
	var steps:=36 if role==1 else 24
	var stride:=TAU/steps
	var start:=_p.size()
	var grid:=PackedVector3Array()
	for row:Array in profile:
		for i in steps:grid.append(_section(stride*i,row))
	for j in profile.size():
		var base:=j*steps
		var prev:=maxi(0,base-steps)
		var next:=mini(grid.size()-steps,base+steps)
		var valley:=float(profile[j][4])
		var wash:=dye.lerp(Color("273454"),valley*.47)
		for i in steps:
			var tangent:=grid[base+(i+1)%steps]-grid[base+(i+steps-1)%steps]
			var up:=grid[next+i]-grid[prev+i]
			var tone:=wash.lightened(.034+.036*sin(stride*i*5.+j*.3)).darkened(valley*.46)
			_v(grid[base+i],up.cross(tangent),tone,1)
		if j==0:continue
		for i in steps:
			var a:=start+base-steps+i
			var b:=start+base-steps+(i+1)%steps
			_tri(a,b,a+steps)
			_tri(b,b+steps,a+steps)
	# Sew narrow piping from shared, raised ribbon edges. Individual tube
	# segments on every stitch of the collar cost many tiny hidden faces.
	var edge_tone:=dye.darkened(.34) if role!=1 else Color("8f2d47")
	for line:int in [1,profile.size()-2]:
		start=_p.size()
		for i in steps:
			var u:=float(i)*stride
			var n:=Vector3(sin(u),.3,-cos(u)).normalized()
			var center:=grid[line*steps+i]+n*(.003 if line==1 else .002)
			var dir:=(grid[(line+1)*steps+i]-grid[(line-1)*steps+i]).normalized()
			if line==1:
				_v(center-dir*.005,n,edge_tone,4)
				_v(center+dir*.002+n*.001,n,edge_tone.lightened(.17),4)
				_v(center+dir*.004+n*.001,n,trim,4)
				_v(center+dir*.007,n,trim.lightened(.075),4)
			else:
				_v(center-dir*.002,n,dye,4)
				_v(center+dir*.002,n,dye.lightened(.2),4)
		var size:=4 if line==1 else 2
		for i in steps:
			var a:=start+size*i
			var b:=start+size*((i+1)%steps)
			for k in size-1:_cell(a+k,b+k)

func _pin():
	# Tailor's bodkin through an oval cabochon and tiny linen eyelets.
	var c:=Vector3(-.085,1.336,-.24)
	var line:=Vector3(.052,.073,.018)
	_pipe(c-line,c+line,.002,.004,BRASS,3,6)
	_stud(c+line,.009,BRASS)
	_stud(c,.039,BRASS)
	_stud(c-Z*.018,.031,DARK,2)
	_stud(c-Z*.023,.025,Color("ae2848"),5)
	_stud(c-Z*.036+Vector3(.007,.009,0),.005,ROPE,4)
	for d:int in [-1,1]:
		var last:=c+X*.019*d-Z*.005
		for i in 7:
			var t:=float(i+1)/7.
			var p:=c+Vector3(.077*t*d,-.029*sin(t*PI)+.008*t,(.015 if d>0 else .04)*t*t-.006*sin(t*PI))
			_pipe(last,p,.0023,.0023,trim,3,4)
			last=p
			if i in [1,3,5]:_stud(p,.006,ROPE,4)
			if i==6:_stud(p,.007,BRASS)

func _tabs():
	# Two pieces of worn binding and a hammered brass ring.
	var c:=Vector3(-.078,1.333,-.242)
	for d:int in [-1,1]:
		var start:=Vector3(.15*d,1.36,-.208)
		var tip:=Vector3(.135*d,1.289,-.204)
		_pipe(start,tip,.023,.02,HIDE,2,7)
		_pipe(start+X*.013*d-Z*.018,tip+X*.011*d-Z*.018,.003,.003,EDGE,2)
		_stud(tip+Y*.018-Z*.019,.009,BRASS)
	_stud(c,.035,BRASS)
	_stud(c-Z*.017,.028,Color("173950"),2)
	_stud(c-Z*.031,.016,Color("d7b572"))
	var last:=c-Z*.006
	for i in 12:
		var t:=float(i+1)/12.
		var pt:=c+Vector3(.209*t,-.044*sin(PI*t),.021*t)
		_pipe(last,pt,.003,.003,BRASS,3,4)
		if i%2==1:_stud(pt,.0055,BRASS)
		last=pt

func _ribbon(t:float,s:float)->Vector3:
	# Two lengths of folded fabric meet the collar. The left tail curves
	# behind the pack with a little weight near the tasselled, tapering end.
	var drop:=.039*sin(7.*t+.76)+.016*sin(14.*t)-.124*t-.034*t*t
	var w:=(.045+.015*sin(4.4*t)+.019*t*t)*(.44+.56*smoothstep(0.,.26,t))
	var slit:=.082*(1.-absf(s))*pow(t,5.)
	var rib:=.016*sin(s*4.7+t*3.)
	return Vector3(-.116-.646*t+slit,1.428+drop-w*s,.098+.432*t+.035*sin(t*9.-1.)+rib+.037*s*cos(6.*t))

func _streamer():
	# Sample the shared ribbon grid only once. The two sides share a position
	# but keep independent normals and a darker lining on the inward face.
	const ROWS=17
	const COLS=7
	var grid:=PackedVector3Array()
	for j in ROWS:
		for i in COLS:grid.append(_ribbon(float(j)/(ROWS-1),float(i)/3.-1.))
	for d:int in [-1,1]:
		var start:=_p.size()
		for j in ROWS:
			var t:=float(j)/(ROWS-1)
			var base:=j*COLS
			for i in COLS:
				var s:=float(i)/3.-1.
				var along:=grid[mini(j+1,ROWS-1)*COLS+i]-grid[maxi(j-1,0)*COLS+i]
				var across:=grid[base+mini(i+1,COLS-1)]-grid[base+maxi(i-1,0)]
				var shade:=.117+.081*cos(t*6.+s*4.7)+(.094 if d<0 else 0.)
				var tone:=dye.lightened(.093).darkened(shade)
				_v(grid[base+i],along.cross(across)*d,tone,7)
			if j>0:
				for i in COLS-1:_cell(start+i,start+i+COLS)
				start+=COLS
	for i in ROWS-1:
		for edge:int in [0,COLS-1]:
			var k:=i*COLS+edge
			_pipe(grid[k],grid[k+COLS],.0025,.0025,trim,8,4)
	for i in COLS-1:
		var k:=(ROWS-1)*COLS+i
		_pipe(grid[k],grid[k+1],.003,.003,trim,8,4)
	# Three fine silk tips continue the existing gold binding.
	for i:int in [0,1,6]:
		var p:=grid[(ROWS-1)*COLS+i]
		var tip:=p+Vector3(-.033-.014*(i%2),-.024-.006*i,.009)
		_pipe(p,tip,.004,.0014,trim,8,4)

func _lift_straps(pack:int,armor:bool):
	# A padded, bound insert on the shoulder. Its ends meet the original pack
	# straps before the existing front buckles and the loop of the bag.
	var hide:=Color("633929") if pack<3 else Color("442936") if pack<6 else Color("160f23")
	var edge:=hide.lightened(.19)
	for d:int in [-1,1]:
		var points:=PackedVector3Array([
			Vector3(.164*d,1.293,-.234 if armor else -.19),
			Vector3(.164*d,1.328,-.218),
			Vector3(.169*d,1.366,-.216),
			Vector3(.18*d,1.412,-.175),
			Vector3(.196*d,1.445,-.102),
			Vector3(.197*d,1.466,.008),
			Vector3(.191*d,1.445,.12),
			Vector3(.172*d,1.406,.197),
			Vector3(.157*d,1.375,.212),
			Vector3(.15*d,1.361,.215),
		])
		var start:=_p.size()
		var spans:=PackedVector3Array()
		var depth:=PackedVector3Array()
		for j in points.size():
			var n:= (points[mini(j+1,points.size()-1)]-points[maxi(j-1,0)]).cross(X).normalized()
			var span:=X*.026-n*float(d)*(.016 if j in [3,4,5,6,7] else 0.)
			spans.append(span)
			depth.append(n*(.038 if j in [3,4,5,6,7] else .016))
			for sign_:int in [-1,1]:_v(points[j]+span*sign_,n,hide,2)
		for j in points.size()-1:
			_cell(start+j*2,start+j*2+2)
			for sign_:int in [-1,1]:
				_pipe(points[j]+spans[j]*sign_,points[j+1]+spans[j+1]*sign_,.0034,.0034,edge,2,4)
		# The underside goes back into the original shoulder webbing.
		for sign_:int in [-1,1]:
			start=_p.size()
			for j in points.size():
				var p:=points[j]+spans[j]*sign_
				_v(p,X*sign_,hide.darkened(.16),2)
				_v(p-depth[j],X*sign_,hide.darkened(.46),2)
				if j>0:_cell(start+(j-1)*2,start+j*2)
		_stud(points[1]-Z*.005,.008,BRASS)

func _pack_binding():
	# Piping sewn around the two existing fasteners of the simple cloth pack.
	for d:int in [-1,1]:
		var base:=Vector3(.088*d,1.116,.475)
		for edge:int in [-1,1]:
			var p:=base+Vector3(.017*edge,.061,-.003)
			var q:=base+Vector3(.017*edge,-.038,.006)
			var end:=base+Vector3(.017*edge,-.136,-.005)
			_pipe(p,q,.0031,.0031,EDGE,2)
			_pipe(q,end,.0031,.0031,EDGE,2)
		var buckle:=base+Y*.019+Z*.013
		for j:int in [-1,1]:
			var corner:=buckle+X*.027*j
			_pipe(corner-Y*.028,corner+Y*.028,.005,.005,BRASS,3,6)

func _leather_binding():
	for d:int in [-1,1]:
		var center:=Vector3(.0945*d,1.129,.454)
		var a:=center+Y*.163+Z*.02
		var b:=center+Y*.025+Z*.02
		var c:=center-Y*.029+Z*.069
		var e:=center-Y*.119+Z*.069
		for j:int in [-1,1]:
			var edge:=X*.018*j
			_pipe(a+edge,b+edge,.0027,.0027,EDGE,2)
			_pipe(b+edge,c+edge,.0027,.0027,EDGE,2)
			_pipe(c+edge,e+edge,.0027,.0027,EDGE,2)
