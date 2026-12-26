extends RefCounted
## Sculpted portraits. Coordinates in millimetres, relative to the head joint.
## All details are batched into the actor's existing head mesh.
const EYES=preload("res://identity.gd").EYES
const F=Vector3.FORWARD
const U=Vector3.UP
const R=Vector3.RIGHT
const O=Vector3.ZERO
# Heights, skull widths, anterior and posterior silhouette, jaw weight.
const SLICES=[
	[-187,2,117,-114,0],[-184,27,133,-92,.25],[-176,46,143,-64,.65],
	[-164,67,145,-31,.9],[-151,83,143,10,1],[-137,93,145,54,1],
	[-118,106,148,88,.95],[-100,113,148,106,.85],[-82,120,147,118,.72],
	[-63,126,148,128,.47],[-46,131,149,141,.28],[-31,133,150,149,.12],
	[-16,134,152,156,.05],[0,134,155,162,0],[24,135,154,166,0],
	[57,134,150,165,0],[84,130,142,158,0],[108,122,130,148,0],
	[132,110,112,135,0],[150,92,91,117,0],[167,67,67,94,0],
	[177,41,38,64,0],[183,1,-9,12,0]]
# Recent hero heads are shared between the mirror, equipment and world.
# Changing gloves, cloak dyes or posture does not resculpt the same face.
static var _recent:Dictionary={}
var bat
var offset:Vector3
var skin:Color
var whiskers:Color
var hair:Color
var iris:Color
var shape:int
var nose:int
var beard:int
var brow:int
var mark:int
var cut:int
var aspect:int
var folk:int
var hero:bool
var town:=false
var width:float
var jaw:float
var nose_width:float
var eye:float
var build:bool
var rows:=PackedVector3Array()
var verts:=PackedVector3Array()
var norms:=PackedVector3Array()
var cols:=PackedColorArray()
var details:=PackedVector2Array()

func _assign()->void:
	# Jaw/ear ornaments are authored through the main mesh builder.
	# Pad the neutral area separately so they never blink with the lids.
	details.resize(verts.size())
	bat.portrait_uv.resize(bat.a.size())
	bat.portrait_uv.append_array(details)

func make(actor,p:Vector3,eyes:Color,sk:Color,h:Color,fem:bool)->void:
	bat=actor
	offset=p-actor.origin
	skin=sk
	hair=h
	build=fem
	hero=actor.kind=="hero"
	var config:Dictionary=actor.outfit_data.get("portrait",{}) if hero else {}
	folk=int(config.get("folk",0))
	aspect=int(config.get("aspect",0))
	var hue:int=clampi(config.get("bristle",0),0,8)
	whiskers=hair if hue==0 else preload("res://identity.gd").HAIR[hue-1]
	var id:String=actor.kind
	var head_mode:int=actor._item("head") if hero else 0
	var covered:=head_mode in [1,2,3,4,5,6]
	town=id in actor.VILLAGERS or id=="lina1"
	var dice:int=absi((id+str(actor.heritage)).hash()) if town else absi(id.hash())
	shape=int(config.get("face",0 if hero else dice%4))
	if id in ["mira","jorin","asgard","asgardfight","yuna","liora","sabela","tavia","hasko"]:
		shape={"mira":0,"jorin":2,"asgard":1,"asgardfight":1,"yuna":3,"liora":0,"sabela":2,"tavia":0,"hasko":1}[id]
	nose=int(config.get("nose",0 if hero else (1 if fem else (dice/11)%4)))
	iris=Color(EYES[int(config.get("eye",0))]) if hero else eyes
	mark=int(config.get("mark",1 if id in ["mira","jorin","elin"] else 0))
	beard=int(config.get("beard",4 if id in ["hasko","innkeeper"] else (1 if id=="teren" else 0)))
	cut=int(config.get("haircut",0 if hero else (3 if fem else dice%3)))
	brow=int(config.get("brow",0 if hero else dice%4))
	if id=="mira":cut=5
	if id in ["elou","sabela","smith","tavia","ravna"]:cut=4
	if id=="mareva":cut=5
	if id=="liora":cut=3
	if town:
		# Use the same face design as the speaking cast at a lower sampling rate.
		# Inherited colours and features remain stable when a resident ages.
		shape=int(actor.heritage)%4
		cut=3 if fem else (actor.heritage%3)
		if id in ["mother","grandma","girl"]:cut=1
		if id in ["father","grandpa"]:beard=1
	if head_mode in [5,6]:beard=0
	var start:int=actor.a.size()
	var key:=[]
	if hero:
		key=[offset,skin,hair,whiskers,iris,shape,nose,beard,brow,mark,cut,build,head_mode,folk,aspect]
		if _recent.has(key):
			var record:Array=_recent[key]
			actor.a.append_array(record[0])
			actor.ns.append_array(record[1])
			actor.cs.append_array(record[2])
			actor.portrait_uv.resize(start)
			actor.portrait_uv.append_array(record[3])
			return
	width=[-3,3,9,-7][shape]
	jaw=[-1,18,11,-7][shape]
	nose_width=[20,16,25,18][nose]
	eye=[55,56,59,53][shape]
	if hero:
		jaw+=(-9. if build else -2.)+float([0,-3,8,7,-2,-2,0,-1][folk])
		width+=(-4. if build else 0.)+float([0,-2,3,5,-2,-1,0,0][folk])
		nose_width*=.93 if build else 1.04
		if folk==3:nose_width*=1.24
	# Sample the profile once for all skin details.
	var k:=1
	for yi:int in range(-187,184):
		if yi>SLICES[k][0]:k+=1
		var a:Array=SLICES[k-1]
		var b:Array=SLICES[k]
		var t:=inverse_lerp(float(a[0]),float(b[0]),float(yi))
		var w:=lerpf(a[1],b[1],t)
		var j:=lerpf(a[4],b[4],t)
		if hero:
			w-=curve((yi+154.)/23.)*(1. if build else 4.)
			w-=curve((yi+91.)/23.)*3.4
		rows.append(Vector3(w+width*minf(1.,w/60.)+j*jaw,lerpf(a[2],b[2],t),lerpf(a[3],b[3],t)))
	_skull()
	for side in [-1,1]:
		if folk not in [4,5]:_ear(side)
		_eye(side)
		_brow(side)
	_mouth()
	_marks()
	if beard>=2:_whiskers()
	elif id in ["father","grandpa"]:_village_beard(id=="grandpa")
	_coif(covered)
	if hero and (folk>0 or aspect>0):_heritage(head_mode)
	_assign()
	actor.a.append_array(verts)
	actor.ns.append_array(norms)
	actor.cs.append_array(cols)
	if hero:
		if _recent.size()>=4:_recent.erase(_recent.keys()[0])
		_recent[key]=[actor.a.slice(start),actor.ns.slice(start),actor.cs.slice(start),actor.portrait_uv.slice(start)]

func _sheet(v:PackedVector3Array,c:PackedColorArray,w:int,dir:Vector3,flip:bool=false,dermis:bool=false,fiber:float=0.)->void:
	# Two central differences produce smooth normals on curved surfaces.
	var n:=PackedVector3Array()
	var center:=(v.size()/w/2)*w+w/2
	var last:=v.size()-w
	for i:int in v.size():
		var u:=i%w
		var dx:=v[i+(1 if u<w-1 else 0)]-v[i-(1 if u>0 else 0)]
		var dy:=v[i+(w if i<last else 0)]-v[i-(w if i>=w else 0)]
		var normal:=dx.cross(dy).normalized()
		if dermis and v[i].z< -92.:
			# Skin scatters light around the underside of the nose, cheeks and chin.
			# Smooth the shading here while preserving an expressive side profile.
			var facial:=Vector3(-v[i].x/147.,-.045,1.).normalized()
			var falloff:=smoothstep(-95.,-143.,v[i].z)
			var tip:=curve(v[i].x/34.)*curve((v[i].y+71.)/32.)
			var cheeks:=curve((v[i].y+68.)/55.)*curve((absf(v[i].x)-68.)/48.)
			normal=normal.lerp(facial,falloff*(.12+.32*tip+.265*cheeks)).normalized()
		n.append(normal)
		if i==center and dir!=O:flip=dir.dot(normal)<0.
	var old:bool=bat.kind in ["grandpa","grandma","innkeeper"]
	var patch:=Vector2(1.25 if old else 1.,offset.y)
	var section:=PackedVector2Array()
	if fiber>0.:
		for i:int in v.size():
			section.append(Vector2(fiber+float(i%w)/(w-1),float(i/w)/(v.size()/w-1)))
	if dermis or fiber>0.:details.resize(verts.size())
	var step1:=w if flip else 1
	var step2:=1 if flip else w
	var s:= -1. if flip else 1.
	for i:int in v.size():
		v[i]=offset+v[i]*.001
		n[i]*=s
	for i:int in last:
		if i%w==w-1:continue
		for j:int in [i,i+step2,i+step1,i+step1,i+step2,i+w+1]:
			verts.append(v[j])
			norms.append(n[j])
			cols.append(c[j])
			if dermis:details.append(patch)
			elif fiber>0.:details.append(section[j])

func curve(x:float)->float:
	return exp(-x*x)

func _surface(x:float,y:float)->float:
	var row:Vector3=rows[clampi(roundi(y)+187,0,370)]
	var ax:=absf(x)
	var t:=minf(ax/row.x,1.)
	var edge:=sqrt(maxf(0.,1.-pow(t,2.38)))
	var z:=(row.y+row.z)*.5*edge+(row.y-row.z)*.5
	if t>.9999:return z
	var bridge:float=[28.,21.,24.,37.][nose]
	var tip:float=[-59.,-53.,-58.,-64.][nose]
	# A broad bridge with a round, lower tip. Both alae have independent ridges.
	z+=bridge*curve((y-tip*.53)/49)*curve(x/(nose_width*.96))*smoothstep(tip-23.,tip+7.,y)
	z+=17.3*curve((y-tip)/16.)*curve(x/(nose_width*.89))
	z+=9.7*curve((y-tip+6.)/10.5)*curve((ax-nose_width*1.03)/9.4)
	z+=5.*curve((y-12.)/14)*curve((ax-eye)/49)
	z-=6.5*curve((y+13.)/19.)*curve((ax-eye)/35)
	z+=7.3*curve((y+43.)/24)*curve((ax-eye-14.)/39)
	z+=5.*curve((y+97)/21)*curve(x/44.)
	z+=1.8*curve((y+86)/11)*curve((ax-6)/5.7)
	if hero:
		z+=2.8*curve((y+149)/19)*curve(ax/27.)
		z-=2.2*curve((y+126)/11)*curve(ax/28.)
		z-=2.1*curve((ax-94.)/23.)*curve((y+86.)/26.)
	return z

func _at(x:float,y:float,rise:float=0.)->Vector3:
	return Vector3(x,y,-_surface(x,y)-rise)

func _tint(x:float,y:float)->Color:
	var ax:=absf(x)
	var blush:=curve((ax-eye-18.)/34)*curve((y+49)/22)
	var tint:=skin.lerp(Color("bf4142"),blush*.296)
	tint=tint.darkened(.127*smoothstep(.58,1.,ax/131.)+.082*curve((ax-86.)/39.)*curve((y+83.)/26.))
	tint=tint.darkened(.138*curve((y+74.)/6.)*curve(ax/25.)+.111*curve((ax-20.)/7.)*curve((y+53.)/18.))
	tint=tint.lerp(Color("78403d"),.158*curve((ax-eye)/32.)*curve((y+27.)/7.))
	tint=tint.lightened(.053*curve((ax-eye-11.)/27.)*curve((y+41.)/10.))
	tint=tint.lerp(Color("a84236"),curve((y+64)/14.)*curve(ax/26.)*.19)
	tint=tint.darkened(.08*curve((y+72.)/7.)*curve(ax/27.))
	tint=tint.lightened(.044*curve((y+53.)/10.)*curve(ax/11.))
	tint=tint.darkened(.18*curve((ax-eye)/37.)*curve((y+6.)/18.))
	tint=tint.darkened(.17*curve((y+125)/10.)*curve(ax/33.))
	tint=tint.darkened(.16*smoothstep(32.,95.,y))
	if not town or bat.kind in bat.VILLAGERS:
		var browline:=curve((y+29.)/5.)*curve((ax-eye)/21.)
		var lid:=curve((y-1.)/8.)*curve((ax-eye)/25.)
		tint=tint.lerp(Color("8e4653") if build else Color("81472f"),.221*lid+.102*browline)
		tint=tint.darkened(.082*curve((ax-nose_width*1.18)/6.7)*curve((y+66.)/9.3))
		tint=tint.darkened(.154*curve((ax-43.)/9.1)*curve((y+102.)/6.))
		tint=tint.lightened(.041*curve((y+146.)/15.)*curve(ax/19.4))
		tint=tint.darkened(.147*smoothstep(-157.,-182.,y))
		tint=tint.darkened(.076*smoothstep(.72,.925,ax/134.))
	if bat.kind in ["grandpa","grandma","innkeeper"]:
		var smile:=curve((ax-42.-.34*(y+64.))/5.)*curve((y+85.)/28.)
		var lid_fold:=curve((ax-eye-4.)/29.)*curve((y+30.-.005*pow(ax-eye,2))/4.)
		tint=tint.darkened(.17*smile+.16*lid_fold)
	if beard in [1,4]:
		var beardline:= -103.+smoothstep(37.,124.,ax)*75.
		var strength:=smoothstep(beardline+19.,beardline-15.,y)
		strength*=smoothstep(.53,1.38,Vector2(ax/48.,(y+108.)/17.).length())
		tint=tint.lerp(whiskers,strength*(.43 if beard==1 else .91))
		if beard==1:
			var speckle:=.023*(sin(x*21.35+y*.54)+cos(x*4.25+y*8.15))+.082
			tint=tint.lerp(whiskers,speckle*strength+.27*curve((y+91.)/9)*curve(ax/43))
	return tint

func _skull()->void:
	var v:=PackedVector3Array()
	var c:=PackedColorArray()
	var seg:=18 if town else 48 if hero else 34
	var ys:Array=range(-178,62,5 if hero else 7)
	ys.push_front(-184)
	ys.push_front(-187)
	ys.append_array([69,84,108,132,150,167,177,183])
	if town:ys=[-187,-173,-158,-135,-117,-105,-85,-71,-65,-59,-44,-28,-14,0,21,48,93,135,166,183]
	var back:=6 if town else 12
	for y:int in ys:
		var row:Vector3=rows[y+187]
		for i:int in range(seg+1):
			var u:=2.*i/seg-1.
			var x:=sin(PI*.5*u*(.66+.34*absf(u)))*row.x
			v.append(_at(x,y))
			c.append(_tint(x,y))
		for i:int in range(1,back+1):
			var angle:=PI*i/back
			v.append(Vector3(row.x*cos(angle),y,.5*(row.z-row.y)+.5*(row.y+row.z)*sin(angle)))
			c.append(skin.darkened(.11))
	_sheet(v,c,seg+back+1,O,true,true)
	for side in [-1,1]:
		var x:float=nose_width*.735*side
		var y:float=[-70,-64,-69,-74][nose]
		_spot(x,y,4.7,2.1,skin.darkened(.54),2.45)

func _spot(x:float,y:float,rx:float,ry:float,color:Color,rise:float)->void:
	var p:=_at(x,y,rise)
	var normal:=F
	if absf(x)<25 and y< -60:normal=Vector3(x/55.,-.47,-1.).normalized()
	for i in 12:
		var a:=TAU*i/12.
		var b:=TAU*(i-1)/12.
		var q:=_at(x+rx*cos(a),y+ry*sin(a),rise)
		var r:=_at(x+rx*cos(b),y+ry*sin(b),rise)
		for point in [p,r,q]:
			verts.append(offset+point*.001)
			norms.append(normal)
			cols.append(color)

func _ear(side:int)->void:
	var m:float=side*(136.+width)
	for i in 2:
		var at:Vector3=offset+bat.origin+Vector3(m,-33.+i*2,-6-i*13)*.001
		bat._egg(at,.023-i*.009,.046-i*.016,.021-i*.011,skin.darkened(.078+i*.17),10)
	var root:Vector3=offset+bat.origin+Vector3(m,-58,-19)*.001
	bat._egg(root,.015,.013,.012,skin,8)

func _eye(side:int)->void:
	var start:=verts.size()
	var v:=PackedVector3Array()
	var c:=PackedColorArray()
	var shadow:=hair.lerp(Color("1d1011"),.85)
	var stride:=2 if town else 1
	for j in range(0,17,stride):
		for i in range(0,33,stride):
			var u:float=(i-16)/16.
			var span:float=[28.,29.,30.,27.5][shape]
			var x:float=side*(eye+u*span)
			var f:float=pow(maxf(0,1.-u*u),.86)
			var mid:float=-14.+u*float([2.35,1.3,1.55,3.8][shape])
			var top:=mid+f*(12.7 if build else 11.)*float([1.,.92,1.11,.98][shape])
			var base:=mid-f*(8.7 if shape==2 else 8.2)
			var t:=j/12.
			var y:=lerpf(base,top,t)
			var r:=minf(1.,Vector2(u,(y+13)/18).length())
			var depth:=2.1+8.2*sqrt(maxf(0,1.-r*r))
			var tint:=Color("f7eddf").darkened(.23*absf(u)+.25*pow(t,4))
			tint=tint.lerp(Color("af6456"),smoothstep(-.76,-1.,u)*.67)
			var z:=Vector2(x-side*eye,y+11.).length()
			if z<13.:
				var sparkle:=sin(atan2(y+11.,x-side*eye)*17.)*.055+.091*curve((z-8.3)/1.88)
				tint=iris.lightened(.32*(1.-t)+sparkle).darkened(.27*t)
				tint=tint.lerp(Color("241d24"),smoothstep(9.,12.,z)*.95)
				var pupil:=Vector2((x-side*eye)*2.1,(y+11.)*.67).length() if folk in [5,6] else z
				tint=tint.lerp(Color("15111a"),smoothstep(6.6,4.,pupil))
			if j==0:tint=skin.darkened(.23)
			if j>=12:
				y=top+[0,2.6,4.7,9.,12.][j-12]*sqrt(f)
				depth=lerpf(8.6*f+2.8,1.35,(j-12)/4.)
				tint=[shadow,shadow,skin.darkened(.13),skin.darkened(.25),skin.darkened(.09)][j-12]
			v.append(_at(x,y,depth))
			c.append(tint)
	_sheet(v,c,17 if town else 33,F)
	_spot(eye*side-3.8,-7.,2.38,2.4,Color("fff6df"),11.2)
	_spot(eye*side+5.,-15.,1.05,1.1,Color("cbe4ef"),10.9)

	if not town:
		# A wing of individual lashes follows the lifted outer corner.
		for i in (8 if hero else 4):
			var u:float=.36+(.079 if hero else .16)*i
			var x:float=side*(eye+u*float([28.,29.,30.,27.5][shape]))
			var f:float=pow(maxf(0.,1.-u*u),.86)
			var y:float=-14.+u*float([2.35,1.3,1.55,3.8][shape])+f*(12.7 if build else 11.)*float([1.,.92,1.11,.98][shape])
			var a:=_at(x,y+1.,8.6*f+2.8)
			var b:=a+Vector3(side*3.,1.,-2.)
			var d:=a+Vector3(side*(4.+4.1*u),4.+1.8*sin(i*7.),-4.)*(1. if build else .56)
			_lock(a,b,d-U*3.,d,1.14,1.11,shadow,F,.072,4)

	# Compress all eye geometry, including lashes and corneal highlights,
	# toward a slightly curved resting eyelid. Phase is stable per appearance.
	var phase:=float(absi((str(bat.kind)+str(bat.heritage)+str(shape)+str(cut)).hash())%997)/997.
	var slope:float=[2.35,1.3,1.55,3.8][shape]
	var radius:float=[28.,29.,30.,27.5][shape]
	details.resize(verts.size())
	for i:int in range(start,verts.size()):
		var point:Vector3=(verts[i]-offset)*1000.
		var u:float=clampf((absf(point.x)-eye)/radius,-1.,1.)
		var shut:float=-14.+slope*u-4.9*(1.-u*u)
		details[i]=Vector2(6.+(shut-point.y)*.000907,phase)

func _brow(side:int)->void:
	var v:=PackedVector3Array()
	var c:=PackedColorArray()
	for j:int in 4:
		for i:int in 18:
			var u:=i/17.
			var x:=side*(eye-34.+u*75.)
			var height:float=[6.,2.,14.,8.][brow]
			var thick:float=[4.,5.,4.5,7.2][brow]
			var y:float=11.+sin(PI*u*.89)*height-6.*pow(u,5.)+(j/3.-.5)*thick*(1.9-u*u*1.72)*(.25+.75*smoothstep(-.02,.16,u))
			if brow==3:y+=u*6.-3.
			if not build:y-=4.
			if j==3:y+=.65*sin(i*1.85)
			v.append(_at(x,y,2.5))
			c.append(hair.lerp(skin.darkened(.84),.41).lightened(.035*sin(i*1.1)))
	_sheet(v,c,18,F)

func _mouth()->void:
	var c:=PackedColorArray()
	var v:=PackedVector3Array()
	for j:int in 9:
		for i in range(0,25,2 if town else 1):
			var t:float=(i-12.)/12.
			var f:=1.-t*t
			var x:=t*float([44.,47.,45.,41.][shape])
			var cupid:=curve((absf(t)-.27)/.3)
			var y:float=-106.+(6.5 if build else 4.)*t*t+1.6*curve(t/.15)
			var rise:float=[.7,2.3,4.,4.,3.4,4.,5.,3.5,.7][j]
			y+=f*(j-4.)*(2.13 if j<=4 else (1.46+cupid*.85))
			v.append(_at(x,y,1.+rise*f))
			var color:=skin.lerp(Color("a23837"),.55 if build else .32)
			if j==4:color=skin.lerp(Color("2a1414"),.74)
			elif j==0 or j==8:color=skin
			elif j<=3:color=color.lightened(.072+.12*curve(t/.455) if j==2 else .081)
			else:color=color.darkened(.15)
			c.append(color)
	_sheet(v,c,13 if town else 25,F)

func _paint(x:float,y:float,x2:float,y2:float,thick:float,tone:Color)->void:
	var v:=PackedVector3Array()
	var c:=PackedColorArray()
	var normal:=Vector2(y-y2,x2-x).normalized()*thick
	for i in 12:
		var t:=i/11.
		for j in [-1,1]:
			var p:Vector2=Vector2(lerpf(x,x2,t),lerpf(y,y2,t))+normal*j
			v.append(_at(p.x,p.y,2.1))
			c.append(tone)
	_sheet(v,c,2,F)

func _marks()->void:
	if mark==1:
		for i:int in 53:
			var x:=fmod(i*71.37,195.)-97.5
			var y:=-49.+sin(i*18.31)*8.+cos(i*9.39)*6.+6.*sin(i*1.72)
			if absf(x)<20.:continue
			var radius:=1.52+.64*cos(i*27.)
			_spot(x,y,radius,radius*.92,skin.lerp(Color("59201a"),.43+.08*sin(i)),1.6)
	elif mark==2:
		var faint:=skin.lerp(Color("9e2522"),.43)
		_paint(-80,48,-65,9,2.3,faint)
		_paint(-56,-31,-41,-63,1.9,faint)
		_paint(-57,-31,-43,-63,.78,skin.lightened(.32))
		_paint(-80,48,-67,11,.76,skin.lightened(.28))
	elif mark==3:
		var v:=PackedVector3Array()
		var c:=PackedColorArray()
		for i in 16:
			var t:=i/15.
			var a:=lerpf(-1.85,1.85,t)
			v.append(_at(80.+12.*cos(a),-66.+13.*sin(a),2.1))
			v.append(_at(80.+12.*cos(a)-8.*sin(t*PI),-66.+13.*sin(a),2.1))
			c.append(Color("d99235"))
			c.append(Color("ffe589"))
		_sheet(v,c,2,F)
		_spot(70,-68,2,2,Color("ffe994"),2.)
	elif mark==4:
		for s:int in [-1,1]:
			_paint(-80,-66,-80+s*7,-66,1.45,Color("eed7a1"))
			_paint(-80,-66,-80,-66+s*13,1.7,Color("eed7a1"))
			_paint(-80,-66,-80+s*5,-66+s*5,1.55,Color("e2ad62"))
			_paint(-80,-66,-80-s*5,-66+s*5,1.55,Color("e2ad62"))
		_spot(-80,-66,3.8,4.,Color("fff3d4"),2.7)

# Sweep a compressed oval along a tapered cubic. Lighting across ridges simulates locks.
func _lock(a:Vector3,b:Vector3,c:Vector3,d:Vector3,wide:float,depth:float,col:Color,out:Vector3,end:float=0.05,parts:int=8)->void:
	var v:=PackedVector3Array()
	var palette:=PackedColorArray()
	var m:=4 if town else 8 if hero and wide>12. else 6 if hero else 5
	if town:parts=mini(parts,5)
	var lateral:=O
	for step in range(parts+1):
		var t:=float(step)/parts
		var point:=a.bezier_interpolate(b,c,d,t)
		var tangent:=a.bezier_derivative(b,c,d,t).normalized()
		var target:=tangent.cross(out).normalized()
		if target.dot(lateral)<0.:target*=-1.
		if lateral==O:lateral=target
		lateral=lateral.lerp(target,.54).normalized()
		var facing:=lateral.cross(tangent).normalized()
		lateral=tangent.cross(facing)
		var taper:=.88+.20*sin(t*4.05)
		if a.z<150. and (wide>14. or a.y< -80.):taper*=smoothstep(-.06,.23,t)
		if end<1.:taper=lerpf(taper,end,pow(t,3.3))
		for j:int in range(m+1):
			var u:=TAU*j/m
			v.append(point+taper*(wide*lateral*sin(u)+depth*facing*cos(u)))
			var shine:=.076*curve((t-.36)/.15)+.025*curve((t-.69)/.09)
			if hero and wide>12.:shine+=.056*curve((t-.31+.09*cos(u))/.095)+.021*sin(3.*u+t*.6)
			palette.append(col.lightened(shine).darkened(.1*(1.-cos(u))+.12*t*t))
	_sheet(v,palette,m+1,O,false,false,2.)

# Sideburns, moustache and beard follow the individual's cheek/jaw profile.
# Three short curves on either side leave room within the town mesh budget.
func _village_beard(old:bool)->void:
	var tone:=whiskers.darkened(.124)
	for side:int in [-1,1]:
		var apex:=_at(side*8.,-89.,7.)
		var tip:=_at(side*66.,-123.,12.)
		_lock(apex,apex+R*side*15.+F*6.,tip+U*28.+F*17.,tip,10.,11.,tone,F,.172,4)
		_lock(_at(side*119.,-42.,3.),_at(side*126.,-87.,9.),_at(side*86.,-129.,17.),_at(side*54.,-184.,17.),21.,12.,tone,F+R*side,.23,4)
		for j in 3:
			var x:=side*(9.+j*23.)
			var end:=Vector3(x*.61,(-241. if old else -205.)+j*11.,-124.)
			var point:=_at(x,-124.+j*3.1,-3.)
			_lock(point,point+Vector3(x*.26,-41.,-36.),end+Vector3(x*.36,21.,-43.),end,23.,19.,tone.lightened(.037*j),F,.18,4)

func _whiskers()->void:
	var tone:=whiskers.lerp(Color("291b1c"),.16)
	for side:int in [-1,1]:
		for i:int in 7:
			var t:=i/6.
			var a:=_at(side*(1.+13.*t),-83.-9.*t,2.)
			var b:=_at(side*(18.+8.*t),-81.-9.*t,8.)
			var c:=_at(side*(41.+5.*t),-103.-4.*t,5.)
			var d:=_at(side*(60.-8.*t),-108.-13.*t,5.)
			if beard==2:d+=Vector3(10*side,13,-2)
			if beard==4:d+=Vector3(6*side,-12,-12.)
			_lock(a,b,c,d,6.1,5.,tone.lightened(.016*float(i%3)),F,.02,6)
		if beard==4:
			for i in 17:
				var u:=i/16.
				var x:=side*(49+u*(70+width*.62+jaw*.41))
				var y:=-112.+u*67.+4.*sin(i*4.5)
				var a:=_at(x,y,-4.)
				var b:=_at(x*.99,y-21,6.)
				var end:=Vector3(side*(18.+u*76.),-218.+u*62.+3.*sin(i*1.7),-152.+u*50.)
				var c:=end+Vector3(side*25.,24.,-16.)
				_lock(a,b,c,end,14.,8.,tone.lightened(.025*float(i%3)),F,.07,6)
	if beard>=3:
		for i:int in 21:
			var t:float=(i-10)/10.
			var a:=_at(44*t,-120.-8.*absf(t)+4.*sin(27.*t),-1.)
			var b:=_at(47*t,-145.,16.)
			var c:=_at(39*t,-168.,19.)
			var d:=Vector3(28.*t,-206.+3.*cos(18.*t)+9.*t*t,-148.+t*7.)
			if beard==4:d+=Vector3(7*t,-12,0)
			_lock(a,b,c,d,7.,7.,tone.lightened(.023*float(i%4)),F,.05,6)

func _root(u:float,t:float,amount:float)->Vector3:
	var h:=cos(u)
	var ridge:=sin(u*19.0-2.85*t)*sin(t*6.)
	var lip:=2.55-1.21*smoothstep(-.1,.81,h)-.18*smoothstep(.57,1.,h)
	lip-=.48*curve((absf(u)-1.5)/.32)
	lip+=.012*ridge+.025*sin(u*5.)+.021*cos(u*9)
	var b:=t*lip
	var pos:=Vector3((149.+width)*sin(u)*sin(b),12.+182.*cos(b),6.-179.*cos(u)*sin(b))
	return pos+Vector3(sin(b)*sin(u),cos(b),-cos(u)*sin(b))*amount

func _coif(covered:bool)->void:
	var v:=PackedVector3Array()
	var c:=PackedColorArray()
	var special:=hair.lightened(.025)
	var ring:=18 if town else 52 if hero else 34
	var levels:=6 if town else 14 if hero else 9
	var bulk:float=[12.,3.,21.,17.,9.,8.][cut]
	if covered:bulk=-2.
	for j:int in range(levels+1):
		var t:float=1.-float(j)/levels
		for i:int in range(ring+1):
			var u:float=(float(i)/ring-.5)*TAU
			var ridge:=sin(u*21.-t*3.)
			var body:=bulk*(1.-t*t*t*.62)
			if cut==1 and not covered:body+=3.8*curve((t-.52)/.36)
			if cut==2 and not covered:body+=10.*curve((t-.53)/.22)
			var pos:=_root(u,t,body+ridge*2.)
			if covered:pos.y=minf(pos.y,85.)
			v.append(pos)
			c.append(special.lightened((.042+ridge*.028)*(1.-t*.72)).darkened(t*.22))
	_sheet(v,c,ring+1,O,true,false,4.)
	if covered:
		for s:int in [-1,1]:
			_lock(Vector3(s*124.,32,-70),Vector3(s*132.,26,-62),Vector3(s*137.,-38,-54),Vector3(s*136.,-71,-59),27,10,hair,R*s,.04)
		return
	var count:=14 if town else 37 if hero else 22
	for i:int in count:
		var u:float=(float(i)/count-.5)*TAU+.048*sin(i*8.15)
		var front:=cos(u)
		var side:=signf(sin(u))
		var wave:=sin(i*17.98)*.7+sin(i*3.13)*.24+cos(23.55*i)*.4
		var facing:=Vector3(sin(u),.36,-cos(u)).normalized()
		var tan:=Vector3(cos(u),0,sin(u))
		var body:=hair.lightened(.014*(i%3)+.012+.008*wave)
		var a:=_root(u-.21,.08,bulk-2.)
		var b:=_root(u-.24,.41,bulk+33.)
		var c1:=_root(u,.86,bulk+25.)
		var d:=_root(u,1.,6.)
		var width0:=27.
		var thick:=13.
		if cut==1:
			a=_root(u,.16,2.)
			b=_root(u+.22,.47,27.+(1.-front)*21.)
			c1=_root(u+.14,.81,18.+(1.-front)*10.)
			d=_root(u,1.03,5.+wave*4.)
			width0=17.
			thick=6.5
		elif cut in [4,5]:
			a=_root(u,1.02,1.5)
			b=_root(u-.18,.61,58.+wave*5.)
			c1=Vector3(sin(u)*165,196.,122.)
			d=Vector3(0,151.,170.)
			thick=9.
		elif front>.29:
			var slip:=1. if u>-.45 else -1.
			a=Vector3(-57.,136.,-97.+u*24.)
			b=Vector3(-42.+176.*sin(u*.69),214.+wave*11.,-151.)
			c1=_root(u+.23*slip,.74,bulk+46.)
			d=_root(u+.75*slip,1.06,8.)-U*(13.+wave*8.)
			b.y-=39.*absf(sin(u))
			if cut==3:
				d.y-=maxf(0.,absf(u)*185.)
				d.x=slip*(143.+width)
				d.z=-92.+u*6.
				c1.x=slip*(179.+width)
			elif cut==2:
				a=_root(u-.39,.26,bulk-8.)
				b=_root(u-.59,.58,bulk+45.+wave*7.)
				c1=_root(u+.35,.89,bulk+43.+wave*9.)
				d=_root(u+.08+.135*wave,1.14,12.)-U*(15.+wave*18.)
				width0=35.+4.*wave
				thick=20.+wave*4.
		else:
			d+=tan*(10.*wave)-U*(19.+wave*11.)
			if cut==3:
				d=facing*180.+Vector3(0,-432.+wave*20.,97.)+tan*(14.*wave)
				c1=_root(u-.08,.79,59.)-U*123.+tan*31.
				b=_root(u-.09,.52,147.)+U*61.
				a=_root(u-.2,.075,4.)
				width0=44.
				thick=28.
			if cut==2:
				b+=tan*88.
				c1-=tan*51.
				d+=tan*(47.+wave*38.)-U*19.
				width0=37.
				thick=21.
		_lock(a,b,c1,d,width0,thick,body,facing,.08,9)
		if cut!=1 and hero:
			_lock(a+R*5,b+tan*6.+U*8,c1+facing*12.+tan*4,d+tan*6.-U*4,4.,3.,body.lightened(.041),facing,.02,10)
	# Loose wisps break up the temple silhouette, following the parting.
	for side:int in [-1,1]:
		var strands:=1 if town else 6 if hero else 2
		for i:int in strands:
			var a:=Vector3(side*(54.+12.*i),126.,-97.)
			var b:=Vector3(side*(123.+width-i*3.),133.-i*4.,-151.)
			var c1:=Vector3(side*(153.+width-i*4.),26.+i*8.,-118.)
			var d:=Vector3(side*(116.+width+i*2.),-17.+i*4.,-97.)
			if cut==3:
				d+=Vector3(side*15.,-48.-i*11.,-8.)
				b+=Vector3(0.,38.,-6.)
			if cut==1:d.y+=33.
			_lock(a,b,c1,d,5.6 if i==0 else 2.8,3.8,hair.lightened(.042),F+R*side,.025,4 if town else 7)
		var root:=Vector3(side*(118.+width),51.,-65.)
		var tip:=Vector3(side*(137.+width),-54.,-62.)
		if cut in [3,4,5]:tip+=Vector3(side*6.,-83.,-11.)
		if cut==1:tip.y=-21.
		_lock(root,root+R*side*18.,tip+U*31.-F*13.,tip,17.,8.,hair,R*side,.06)
	if cut==2 and not town:
		# Soft overlapping waves around the part.
		for i in (15 if hero else 9):
			var u:float=TAU*(i/15.-.5)
			var n:=Vector3(sin(u),.4,-cos(u)).normalized()
			var a:=_root(u+.48,.17,7.)
			var b:=_root(u+.41,.51,71.+7.*sin(i*2.7))
			var c1:=_root(u-.29,.68,57.+4.*sin(i*2.7))
			var d:=_root(u+.15,.89,28.)
			_lock(a,b,c1,d,28.,14.,hair.lightened(.024*(i%3)),n,.06,9)
	if cut in [4,5]:
		for side:int in [-1,1]:
			for i in 4:
				var p:=Vector3(side*(81.+6.*i),71.+i*4.,-111.)
				var q:=Vector3(side*(107.+9.*i),105.+i*2.,-135.)
				var r:=Vector3(side*(145.+6.*i),-27.-i*11.,-94.)
				var s:=Vector3(side*(138.+4.4*i),-79.-i*14.,-75.)
				if cut==5:
					q-=U*20.
					r+=Vector3(22.*side,-7.,-17)
					s+=Vector3(-4.*side,-17.,-25)
				_lock(p,q,r,s,10.,7.,hair.lightened(.018*i),F,.02,9)
		var bun:=Vector3(0,151,154)
		var join:Vector3=offset+bat.origin
		bat._egg(join+bun*.001,.079,.078,.073,hair,12)
		for j:int in 17:
			var phi:=TAU*j/17.
			var radial:=Vector3(cos(phi),sin(phi),0)
			var tangent:=Vector3(-sin(phi),cos(phi),0)
			var a:=bun+radial*26.-Vector3(0,0,66.)
			var b:=bun+radial*119.+tangent*44.
			var c1:=bun+radial*91.+tangent*64.+Vector3(0,0,92.)
			var d:=bun+tangent*24.+Vector3(0,0,52.)
			if cut==4:
				a=bun+radial*29.
				b=bun+Vector3(38.,-17.,117.)+radial*98.
				c1=bun+Vector3(-53.,-218.,56.)+radial*63.
				d=Vector3(16.+radial.x*35.,-321.+45.*cos(phi*5.),279.+radial.y*32.)
			_lock(a,b,c1,d,28.,23.,hair.lightened(.013*(j%4)),radial,.14,10)
		var tie:Color=Color("c69d59")
		bat._rod(join+Vector3(-.092,.126,.165),join+Vector3(.099,.094,.165),.007,.005,tie,8)
		bat._gem(join+Vector3(-.096,.127,.165),.012,.013,.012,tie)

# Creature details in portrait coordinates. Swept ridges and double-sided ears
# join the normal head surface so the preview, combat rig and wardrobe agree.
const BRASS=Color("c68a41")
const LIT_GOLD=Color("ffde87")
const BONE=Color("f7ead0")
const ONYX=Color("281d2c")
func _sweep(a:Vector3,b:Vector3,c:Vector3,d:Vector3,wide:float,tip:float,tone:Color,edge:Color,mode:int=0,count:int=22,steps:int=12)->void:
	var v:=PackedVector3Array()
	var palette:=PackedColorArray()
	var axis:=F
	for j:int in count+1:
		var t:=float(j)/count
		var point:=a.bezier_interpolate(b,c,d,t)
		var tangent:=a.bezier_derivative(b,c,d,t).normalized()
		if absf(axis.dot(tangent))>.97:axis=U if absf(tangent.y)<.9 else R
		var lateral:=tangent.cross(axis).normalized()
		axis=lateral.cross(tangent).normalized()
		var diameter:=lerpf(wide,tip,pow(t,1.22))
		var ridge:=sin(1.7*PI*j)
		if mode==1:
			diameter*=1.+ridge*.047
			if j in [5,6,13,14]:diameter*=1.067
		var col:=tone.lerp(edge,t*t)
		if mode==1:
			col=col.lightened(.054*ridge)
			if j in [5,6,13,14]:col=BRASS if j in [5,13] else LIT_GOLD
		for i:int in steps+1:
			var u:=float(i)*TAU/steps
			var r:=diameter*(1.+.041*cos(7.*u+3.*t) if mode==1 else 1.)
			v.append(point+(cos(u)*axis+sin(u)*lateral)*r)
			palette.append(col.darkened(.115-.109*cos(u)))
	_sheet(v,palette,steps+1,O)

func _trinket(at:Vector3,size:float,tone:Color)->void:
	var p:Vector3=bat.origin+offset+at*.001
	bat._gem(p,size*.00078,size*.0013,size*.00071,LIT_GOLD)
	bat._gem(p+F*size*.000264,size*.00058,size*.00107,size*.00069,tone)

func _hoop(pos:Vector3,radius:float)->void:
	var v:=PackedVector3Array()
	var palette:=PackedColorArray()
	for i in 25:
		var t:=TAU*i/24.
		var dir:=R*cos(t)+U*sin(t)
		for j in 7:
			var a:=TAU*j/6.
			v.append(pos+dir*(radius+2.55*cos(a))+F*2.7*sin(a))
			palette.append(BRASS.lerp(LIT_GOLD,(.75+.25*cos(a))*(.5+.5*cos(t*3.-.5))))
	_sheet(v,palette,7,O)

func _leaf_ear(side:int,distance:float)->void:
	var orc:=folk==3
	var tip:Vector3=Vector3(244.,43.,46.) if orc else [Vector3(299.,86.,46.),Vector3(246.,184.,29.),Vector3(353.,42.,58.)][aspect]
	var color:=skin.lerp(Color("96473c"),.49 if not orc else .23)
	var rim:=skin.lightened(.125)
	for front:int in range(2):
		var v:=PackedVector3Array()
		var tint:=PackedColorArray()
		for j in 23:
			var t:=j/22.
			var base:=Vector3(distance,-24.,-16.).lerp(tip,t)
			var span:float=lerpf(50.,1.5,pow(t,1.19))
			for i in 17:
				var u:=i/8.-1.
				var p:=base+U*(u*span+14.*cos(t*3.1)*t)
				var shell:=curve((absf(u)-.832)/.172)
				p.y+=u*9.*sin(t*3.5)
				var detailed:=shell+.3*curve((u+.3+t*.42)/.24)
				p.z+=(-8.-detailed*12.-6.*sin(t*4.))*(1.-t) if front==0 else (6.+11.*(1.-u*u))*(1.-t)
				if absf(u)>.989:p.z=base.z-14.*(1.-t)
				p.x+=8.*u
				p.x*=side
				v.append(p)
				tint.append(color.lerp(rim,minf(1.,.22+.78*shell+.17*t)) if front==0 else skin.darkened(.13))
		_sheet(v,tint,17,F if front==0 else -F)
	if not orc:
		var a:=Vector3(189.*side,-25.,-12.) if aspect!=1 else Vector3(181.*side,26.,-20.)
		_hoop(a,14.)
		_trinket(a-U*23.,11.,Color("16937e"))
		for i in 2:
			var stem:=Vector3((191.+i*12)*side, -22.+i*8., -18.+i*3)
			if aspect==1:stem+=U*56.-R*side*15.
			_sweep(stem,stem+U*14.,stem+U*21.+R*6*side,stem+R*26.*side+U*44.,3.7,1.6,BRASS,LIT_GOLD,0,9,7)
	else:_hoop(Vector3(156*side,-63,-18),14.)

func _animal_ear(side:int)->void:
	var fox:=folk==4
	var color:Color=preload("res://identity.gd").fur(folk,aspect,hair)
	var outer:=color.darkened(.31)
	var inner:=Color("d58679").lerp(skin,.35)
	var end:=Vector3(204.,317.,-29.) if fox else Vector3(177.,263.,-40.)
	var start:=Vector3(115.,63.,-28.)
	for front:int in range(2):
		var v:=PackedVector3Array()
		var tint:=PackedColorArray()
		for j in 21:
			var t:=float(j)/20.
			var center:=start.lerp(end,t)+R*(4.*sin(4.5*t))
			var span:=lerpf(86.,1.,pow(t,1.52 if fox else 1.77))*(.36+.64*smoothstep(-.05,.247,t))
			for i in 21:
				var u:=float(i)/10.-1.
				var rim:=curve((absf(u)-.815)/.209)
				var p:=center+R*(span*u)+U*(-17.*u*(1.-t))+F*(17.*u*(1.-t))
				if front==0:
					p.z-=(34.+22.*rim+11.*curve((u+.33)/.23))*(1.-t)+40.*sin(t*PI)
				else:
					p.z+=(18.+51.*(1.-u*u))*(1.-t)
				if absf(u)>.989:p.z=center.z-17.*u*(1.-t)
				p.x*=side
				var tinting:=color.lerp(outer,clampf(t*t+.146*sin(19.*u+t*.6),.0,1.))
				if front==0:
					var blush:=smoothstep(.77,.49,absf(u))*smoothstep(.85,.51,t)
					tinting=tinting.lerp(inner.darkened(.33*pow(absf(u),1.2)),blush)
					tinting=tinting.lightened(.12*rim)
				tinting=tinting.lerp(ONYX,.81*smoothstep(.72,.93,t))
				v.append(p)
				tint.append(tinting)
		_sheet(v,tint,21,F if front==0 else -F)
	for i in 12:
		var t:=i/11.
		var p:=Vector3(side*(94.+71.*t),123.-18.*t,-71.)
		var d:=Vector3(side*(103.+78.*t),183.+26.*sin(i*3.)+(25. if fox else 2.),-105.)
		_lock(p,p+F*23.+U*19.,d+R*side*9.-U*14.,d,10.,7.,BONE.lerp(color,t*.4),F,.02,6)
	# Gold cuff near the outer edge, well above the temple.
	var at:=Vector3(side*(201. if fox else 187.),163.,-56.)
	_hoop(at,12.)
	_hoop(at+U*13.+R*side*2.,9.)
	for j in 3:
		var row:= -44.-j*8.
		var outer_x:=116.-5.*j
		_paint((outer_x-22.)*side,row-6.,outer_x*side,row+1.,2.55-j*.5,hair.lerp(skin,.38))


func _dragon_crest(side:int)->void:
	var s:=float(side)
	var warm:Color=[Color("985538"),Color("22537a"),Color("792435")][aspect]
	var glow:Color=[LIT_GOLD,Color("d1f6ff"),Color("ff6d2f")][aspect]
	var crest:Color=[Color("2e5155").lerp(iris,.37),Color("3bc9c9"),Color("cb4133")][aspect]
	var base:=Vector3(s*103.,87.,-52.)
	_sweep(base,Vector3(s*183.,167.,-122.),Vector3(s*201.,261.,81.),Vector3(s*185.,337.,154.),48.,1.,warm,glow,1,29,14)
	_sweep(Vector3(s*169.,184.,-18.),Vector3(s*228.,216.,7.),Vector3(s*228.,260.,90.),Vector3(s*245.,276.,135.),22.,1.,warm,BONE,1,18,12)
	for i in 3:
		var start:=Vector3(s*125.,22.-37.*i,-33.+i*4.)
		var back:=Vector3(s*(218.-i*11.),65.-55.*i,67.)
		_sweep(start,start+R*s*32.,back-R*s*22.,back,18.,.78,crest,iris,0,11,8)
	for i in 4:
		for j in 3:
			var x:float=s*(115.-10.*j-3.*i+5.*(i%2))
			var y:float= -21.-11.*i-4.*j
			var v:=_at(x,y,1.8)
			var tint:=crest.lerp(iris,.68 if (i+j*2)%4==0 else .22)
			var pt:Vector3=offset+bat.origin+v*.001
			bat._gem(pt,.0064,.008,.0062,tint)
			bat._gem(pt+F*.0044,.003,.004,.002,tint.lightened(.41))

func _ram_horn(side:int)->void:
	var s:=float(side)
	var base:=Vector3(109.*s,92.,-39.)
	var joint:=Vector3(264.*s,72.,-5.)
	var end:=Vector3(200.*s,61.,-129.)
	var tone:Color=[Color("6d3e51"),Color("f7ead0"),Color("4e3777")][aspect]
	var mid:Color=[ONYX,Color("947451"),Color("192335")][aspect]
	var glow:Color=[Color("d98c60"),BONE,Color("896aff")][aspect]
	_sweep(base,Vector3(s*154.,273.,-87.),Vector3(s*283.,203.,24.),joint,52.,33.,tone,mid,1,25,16)
	_sweep(joint,Vector3(s*246.,-65.,-52.),Vector3(s*158.,-12.,-135.),end,33.,1.,mid,glow,1,22,14)
	_paint(0.,24.,16.*s,42.,2.3,Color("c13b52"))
	_paint(0.,24.,6.*s,18.,2.,Color("f2b45e"))
	_paint(0.,23.,0.,9.,1.74,Color("8b1636"))

func _dwarf_circlet()->void:
	var silver:=aspect==1
	var rim:=Color("dceefc") if silver else LIT_GOLD
	var p:Vector3=bat.origin+offset
	bat._form(p,[[.036,.18,.208],[.074,.184,.211]],Color("3a4958") if silver else Color("814b30"),32)
	for i in 2:
		var y:=.034+.039*i
		bat._form(p,[[y,.183,.212],[y+.008,.186,.215]],rim,32)
	for i in 20:
		var a:=i*TAU/20.
		var at:=Vector3(183.*sin(a),54.,-214.*cos(a))
		_trinket(at,8.,Color("713a2a") if i%2 else LIT_GOLD)
	_trinket(Vector3(0,51,-219),27.,Color("35419f") if silver else Color("147e76"))
	for s:int in [-1,1]:
		_hoop(Vector3(s*159.,-63.,-21.),20.)
		_trinket(Vector3(s*159.,-88.,-25.),10.,Color("dc7c36"))

func _heritage(mode:int)->void:
	if folk==2 and mode==0 and aspect!=2:_dwarf_circlet()
	for side in [-1,1]:
		match folk:
			0:
				if mode not in [2,5,6]:
					var bead:=Vector3((159.+width)*side,-73.,-35.)
					_hoop(bead,17.)
					if aspect==2:_trinket(bead-U*28.,15.,Color("935ab5"))
			1:
				if mode not in [2,5,6]:_leaf_ear(side,120.)
			3:
				if mode not in [2,5,6]:_leaf_ear(side,122.)
				if mode not in [5,6]:
					var length:float=[46.,26.,68.][aspect]
					_sweep(_at(41.*side,-117.,-2.),_at(41.*side,-117.+.416*length,24.),_at(51.*side,-117.+.71*length,26.),_at(52.*side,-117.+length,19.),10.,.57,Color("b8a388"),BONE,0,15,12)
			4,5:
				if mode in [0,7]:_animal_ear(side)
			6:
				if mode in [0,7]:_dragon_crest(side)
			7:
				if mode in [0,7]:_ram_horn(side)
