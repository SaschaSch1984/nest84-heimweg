extends "res://portrait.gd"
## E2. Millimetres in the same joint space as E1. Tables contain topology,
## anatomical sections and strand coordinates only, never scene or actor objects.
var _role:String
var _age:=0
var _small:=false
var _slope:=0.
var _bridge:=0.
var _tip:=0.
var _span:=0.
var _lip:=0.
var _under:Color
var _blush:Color
var _parting:=0.
static var _study_heads:Dictionary={}
static var _meshes:Dictionary={}
static var _arcs:Dictionary={}
static var _sockets:Dictionary={}
static var _base_rows:=PackedVector4Array()
static var _sculpt:=PackedVector4Array()
const COMPACT=[-187,-176,-151,-131,-114,-105,-96,-82,-70,-62,-54,-43,-30,-16,0,13,35,74,112,150,175,183]
const CLOSE=[-187,-183,-173,-158,-146,-134,-124,-116,-109,-105,-99,-92,-83,-75,-69,-63,-58,-53,-47,-39,-32,-24,-14,-7,0,7,15,28,47,74,100,124,145,164,177,183]

static func prepare():
	if not _base_rows.is_empty():return
	var k:=1
	for yi:int in range(-187,184):
		if yi>SLICES[k][0]:k+=1
		var a:Array=SLICES[k-1]
		var b:Array=SLICES[k]
		var t:=inverse_lerp(float(a[0]),float(b[0]),float(yi))
		var w:=lerpf(a[1],b[1],t)
		_base_rows.append(Vector4(w,lerpf(a[2],b[2],t),lerpf(a[3],b[3],t),lerpf(a[4],b[4],t)))
		_sculpt.append(Vector4(exp(-pow((yi+126.)/48.,2.)),exp(-pow((yi+92.)/32.,2.)),exp(-pow((yi+165.)/25.,2.)),exp(-pow((yi+46.)/25.,2.))))
	# Precompute the skin and eye triangles for a street resident and a close portrait.
	_topology(25,COMPACT.size(),true)
	_topology(41,CLOSE.size(),true)
	for flip in [false,true]:
		_topology(15,11,flip)
		_topology(25,18,flip)

static func _topology(w:int,h:int,flip:bool)->PackedInt32Array:
	var key:=(w<<16)+(h<<1)+int(flip)
	if _meshes.has(key):return _meshes[key]
	var first:=1 if flip else w
	var last:=w if flip else 1
	var tris:=PackedInt32Array()
	tris.resize((h-1)*(w-1)*6)
	var j:=0
	for row in h-1:
		for col in w-1:
			var start:=row*w+col
			tris[j]=start
			tris[j+1]=start+first
			tris[j+2]=start+last
			tris[j+3]=start+last
			tris[j+4]=start+first
			tris[j+5]=start+w+1
			j+=6
	_meshes[key]=tris
	return tris

# One geometry kernel for the skin, hair, eyes, marks and the inherited ornaments.
# Build normals on shared control points first. The E1 actor then expects triangle soup.
func _sheet(v:PackedVector3Array,c:PackedColorArray,w:int,dir:Vector3,flip:bool=false,dermis:bool=false,fiber:float=0.)->void:
	var h:=v.size()/w
	var last:=v.size()-w
	var n:=PackedVector3Array()
	n.resize(v.size())
	for i:int in v.size():
		var u:=i%w
		var dx:=v[i+(1 if u<w-1 else 0)]-v[i-(1 if u>0 else 0)]
		var dy:=v[i+(w if i<last else 0)]-v[i-(w if i>=w else 0)]
		var normal:=dx.cross(dy).normalized()
		if dermis and v[i].z< -92.:
			var soft:=Vector3(-v[i].x/147.,-.045,1.).normalized()
			var mask:=smoothstep(-95.,-143.,v[i].z)
			normal=normal.lerp(soft,mask*(.19+.23*exp(-pow((v[i].y+64.)/44.,2.)))).normalized()
		n[i]=normal
	if dir!=O:flip=dir.dot(n[(h/2)*w+w/2])<0.
	for i:int in v.size():
		v[i]=offset+v[i]*.001
		if flip:n[i]=-n[i]
	var indices:=_topology(w,h,flip)
	var first:=verts.size()
	var size:=first+indices.size()
	verts.resize(size)
	norms.resize(size)
	cols.resize(size)
	for j:int in indices:
		verts[first]=v[j]
		norms[first]=n[j]
		cols[first]=c[j]
		first+=1
	if not dermis and fiber==0.:return
	details.resize(size-indices.size())
	if dermis:
		var old:=_age==3
		var stamp:=Vector2(1.25 if old else 1.09 if _age==2 else 1.,offset.y)
		var skin_uv:=PackedVector2Array()
		skin_uv.resize(indices.size())
		skin_uv.fill(stamp)
		details.append_array(skin_uv)
	else:
		var key:=(w<<16)+(h<<4)+(int(fiber)<<1)+int(flip)
		if not _arcs.has(key):
			var uv:=PackedVector2Array()
			for i:int in indices:uv.append(Vector2(fiber+float(i%w)/(w-1),float(i/w)/(h-1)))
			_arcs[key]=uv
		details.append_array(_arcs[key])

func make(actor,p:Vector3,eyes:Color,sk:Color,h:Color,fem:bool)->void:
	prepare()
	_role=actor.e1_role
	var id:String=actor.kind
	bat=actor
	offset=p-actor.origin
	skin=sk
	hair=h
	build=fem
	hero=id=="hero"
	town=id in actor.VILLAGERS or id=="lina1"
	_small=town and _role not in ["elske","falk"]
	_age=2
	if id in ["boy","girl","lina1"]:_age=0
	elif id in ["youth","maid","lina2","elou"]:_age=1
	elif id in ["grandpa","grandma","innkeeper"]:_age=3
	var config:Dictionary=actor.outfit_data.get("portrait",{}) if hero else {}
	folk=int(config.get("folk",0))
	aspect=int(config.get("aspect",0))
	var hue:=clampi(config.get("bristle",0),0,8)
	whiskers=hair if hue==0 else preload("res://identity.gd").HAIR[hue-1]
	var head_mode:int=actor._item("head") if hero else 0
	var covered:=head_mode in [1,2,3,4,5,6]
	var family:String="asgard" if id=="asgardfight" else id
	var dice:int=absi((family+str(actor.heritage)).hash()) if town else absi(family.hash())
	shape=int(config.get("face",0 if hero else dice%4))
	shape={"mira":0,"jorin":2,"asgard":1,"yuna":3,"liora":0,"sabela":2,"tavia":0,"hasko":1}.get(family,shape)
	nose=int(config.get("nose",0 if hero else (1 if fem else (dice/11)%4)))
	iris=Color(EYES[int(config.get("eye",0))]) if hero else eyes
	mark=int(config.get("mark",1 if id in ["mira","jorin","elin"] else 0))
	beard=int(config.get("beard",4 if id in ["hasko","innkeeper"] else (1 if id=="teren" else 0)))
	cut=int(config.get("haircut",0 if hero else (3 if fem else dice%3)))
	brow=int(config.get("brow",0 if hero else dice%4))
	if id in ["mira","mareva"]:cut=5
	if id in ["elou","sabela","smith","tavia","ravna"]:cut=4
	if town:
		shape=int(actor.heritage)%4
		cut=3 if fem else actor.heritage%3
		if id in ["mother","grandma","girl"]:cut=1
		if id in ["father","grandpa"]:beard=1
	if _role=="elske":
		nose=1
		shape=0
		brow=2
	elif _role=="falk":
		nose=3
		shape=1
		brow=3
	if head_mode in [5,6]:beard=0
	var start:int=actor.a.size()
	var key:=[]
	if hero:
		key=[offset,skin,hair,whiskers,iris,shape,nose,beard,brow,mark,cut,build,head_mode,folk,aspect]
		if _study_heads.has(key):
			var record:Array=_study_heads[key]
			actor.a.append_array(record[0])
			actor.ns.append_array(record[1])
			actor.cs.append_array(record[2])
			actor.portrait_uv.resize(start)
			actor.portrait_uv.append_array(record[3])
			return
	var variation:float=0. if hero else (float(dice%97)/96.-.5)*2.
	width=[-3,3,9,-7][shape]
	jaw=[-1,15,10,-7][shape]
	nose_width=[20,16,25,18][nose]
	eye=[55,56,59,53][shape]
	if hero:
		jaw+=(-8. if build else -2.)+float([0,-3,8,7,-2,-2,0,-1][folk])
		width+=(-4. if build else 0.)+float([0,-2,3,5,-2,-1,0,0][folk])
		nose_width*=.93 if build else 1.04
		if folk==3:nose_width*=1.24
	elif _role=="falk":
		nose_width=21.
		eye=58.
	elif _age>0:
		jaw+=-6. if build else -2.
		nose_width+=variation*1.7
		eye+=variation*1.6
	_span=float([27.5,27.7,28.5,26.8][shape])+(1.6 if _age==0 else 0.)
	_slope=float([2.4,1.3,1.1,3.8][shape])+variation*1.5
	_tip=float([-59.,-53.,-58.,-64.][nose])+variation*2.9
	_bridge=(float([30.,23.,26.,38.][nose])+variation*1.5)*float([.63,.88,1.,1.02][_age])
	_lip=1.5 if _role=="elske" else -.95 if _role=="falk" else .13+variation*1.3
	_parting=variation
	_blush=skin.lerp(Color("bd5244"),.28 if _age==0 else .19)
	_under=skin.lerp(Color("6e3840"),.22)
	_skull()
	for side in [-1,1]:
		if folk not in [4,5]:_ear(side)
		_eye(side)
		_brow(side)
	_mouth()
	_marks()
	if beard>=2:_whiskers()
	elif id in ["father","grandpa"]:_village_beard(id=="grandpa")
	# Keep the fuller E1 silhouette on the named pair, including Elske's long locks.
	if _role in ["elske","falk"]:town=false
	_coif(covered)
	if hero and (folk>0 or aspect>0):_heritage(head_mode)
	_assign()
	actor.a.append_array(verts)
	actor.ns.append_array(norms)
	actor.cs.append_array(cols)
	if hero:
		if _study_heads.size()>=4:_study_heads.erase(_study_heads.keys()[0])
		_study_heads[key]=[actor.a.slice(start),actor.ns.slice(start),actor.cs.slice(start),actor.portrait_uv.slice(start)]

func _skull()->void:
	# Siblings share the same cranial scaffold, never iris, colour, expression or
	# silhouette ornaments. As the face matures the cheek pad gives way to a plane.
	var key:=[width,jaw,_age,build,_role]
	if _sockets.has(key):
		rows=_sockets[key]
	else:
		var youth:float=[1.,.48,0.,0.][_age]
		for i:int in _base_rows.size():
			var base:=_base_rows[i]
			var s:=_sculpt[i]
			var w:=base.x+width*minf(1.,base.x/60.)+base.w*jaw
			var chin:=s.z
			var cheek:=s.w
			var hollow:=s.y
			var bony:=2.8*cheek-(4.8 if build else 6.4)*hollow-4.*chin
			var soft:=1.5*cheek+3.6*hollow
			w+=smoothstep(3.,56.,base.x)*lerpf(bony,soft,youth)
			var z:=base.y-4.*youth*chin
			if _role=="elske":
				w*=1.-.048*s.x-.022*chin
				z+=2.8*cheek-1.6*chin
			elif _role=="falk":
				w*=1.+.017*s.x+.042*chin
				z+=4.4*chin
			elif _age==3:
				w+=2.1*s.x-1.8*cheek
				z+=1.3*chin
			rows.append(Vector3(w,z,base.z))
		if _sockets.size()>=48:_sockets.erase(_sockets.keys()[0])
		_sockets[key]=rows
	var half:=9 if _small else 16
	var back:=6 if _small else 8
	var ys:Array=COMPACT if _small else CLOSE
	var w:=half*2+back+1
	var vx:=PackedVector3Array()
	var dye:=PackedColorArray()
	vx.resize(ys.size()*w)
	dye.resize(vx.size())
	var dark:=skin.darkened(.13)
	var j:=half
	for y:int in ys:
		var row:=rows[y+187]
		for i:int in half+1:
			var u:=float(i)/half
			var x:=sin(PI*.5*u*(.57+.43*u))*row.x
			var v:=_at(x,y)
			var tone:=_tint(x,y)
			vx[j+i]=v
			vx[j-i]=Vector3(-v.x,v.y,v.z)
			dye[j+i]=tone
			dye[j-i]=tone
		for i:int in range(1,back+1):
			var angle:=PI*i/back
			vx[j+half+i]=Vector3(row.x*cos(angle),y,.5*(row.z-row.y)+.5*(row.y+row.z)*sin(angle))
			dye[j+half+i]=dark
		j+=w
	_sheet(vx,dye,w,O,true,true)
	for side in [-1,1]:
		_spot(nose_width*.732*side,_tip-10.5,4.,1.95,skin.darkened(.55),2.6)

func _surface(x:float,y:float)->float:
	var row:=rows[clampi(roundi(y)+187,0,370)]
	var ax:=absf(x)
	var t:=minf(ax/row.x,1.)
	var edge:=sqrt(maxf(0.,1.-pow(t,2.38)))
	var z:=(row.y+row.z)*.5*edge+(row.y-row.z)*.5
	if t>.9999 or y>58. or y< -178.:return z
	# Broad glabella, descending bridge, lateral cartilage and the alar boundary.
	if ax<55.:
		var ratio:=ax/nose_width
		var distance:=y-_tip
		z+=_bridge*exp(-pow((y-_tip*.53)/49.,2.)-ratio*ratio*1.14)*smoothstep(-22.,8.,distance)
		z+=16.3*exp(-distance*distance*.0041-1.29*ratio*ratio)
		z+=9.7*exp(-pow((distance+6.)*.096,2.)-pow((ax-nose_width*1.03)*.106,2.))
		if _role=="elske":z-=3.*exp(-ax*ax*.004-pow((y+31.)/23.,2.))
		elif _role=="falk":z+=4.5*exp(-ax*ax*.0028-pow((y+21.)/21.,2.))
	# Keep the orbit open under a stronger brow. Support the lid on its entire arc.
	if y> -83.:
		var orbit:=ax-eye
		var browline:=y-10.-orbit*.04
		var brow_mass:=5.3 if _age<=1 else 7.3 if build else 9.7
		z+=brow_mass*exp(-browline*browline*.0052-orbit*orbit*.00068)
		z-=9.2*exp(-pow((y+13.)/17.,2.)-orbit*orbit*.00091)
		z+=11.*exp(-pow((y+43.)/24.,2.)-pow((orbit-12.)/34.,2.))
	if y< -48.:
		z+=5.8*exp(-pow((y+97.)/20.,2.)-ax*ax*.00051)
		z+=1.8*exp(-pow((y+86.)/11.,2.)-pow((ax-6.)/5.7,2.))
		if _age>=1:
			z+=5.4*exp(-ax*ax*.00127-pow((y+149.)/19.,2.))
			z-=4.2*exp(-ax*ax*.00139-pow((y+126.)/11.,2.))
			z-=(1.9 if build else 5.3)*exp(-pow((ax-92.)/23.,2.)-pow((y+84.)/32.,2.))
	return z

func _tint(x:float,y:float)->Color:
	# Skin pigment and broad cavities only. The shader adds fine creases close up.
	var ax:=absf(x)
	var d:=ax-eye
	var tone:=skin
	var shade:=.19*smoothstep(.62,1.,ax/131.)+.125*smoothstep(29.,99.,y)
	if y> -98.:
		var blush:=exp(-pow((d-15.)/32.,2.)-pow((y+51.)/23.,2.))
		var warmth:=.51*exp(-pow((y+62.)/15.,2.)-ax*ax*.0027)
		tone=tone.lerp(_blush,blush+warmth)
		tone=tone.lerp(_under,exp(-d*d*.00121-pow((y+13.)/20.,2.)))
		shade+=.18*exp(-d*d*.00064-pow((y-1.)/11.,2.))
		shade+=.15*exp(-pow((y+73.)/7.,2.)-ax*ax*.0016)
		shade+=.13*exp(-pow((ax-nose_width)/7.,2.)-pow((y+61.)/15.,2.))
		shade-=.048*exp(-pow((d-11.)/27.,2.)-pow((y+41.)/10.,2.))
		shade-=.043*exp(-pow((y+48.)/14.,2.)-ax*ax*.008)
	if y< -37.:
		shade+=(.067 if _age==0 else .109)*exp(-pow((ax-86.)/33.,2.)-pow((y+87.)/30.,2.))
		shade+=.151*exp(-pow((y+125.)/10.,2.)-ax*ax*.00093)
		shade+=.149*smoothstep(-157.,-182.,y)
		if _age==3:shade+=.154*exp(-pow((ax-42.-.34*(y+64.))/5.,2.)-pow((y+85.)/28.,2.))
		if beard in [1,4] or _role=="falk":
			var line:= -109.+smoothstep(39.,123.,ax)*74.
			var strength:=smoothstep(line+23.,line-18.,y)*smoothstep(.59,1.31,Vector2(ax/49.,(y+107.)/19.).length())
			var dust:=.04*(sin(x*21.35+y*.54)+cos(x*4.25+y*8.15))
			var amount:=.21 if _role=="falk" else .89 if beard==4 else .394+dust
			tone=tone.lerp(whiskers,strength*amount)
			if beard==1:tone=tone.lerp(whiskers,.25*exp(-pow((y+91.)/9.,2.)-ax*ax*.00054))
	return tone.darkened(shade)

func _spot(x:float,y:float,rx:float,ry:float,color:Color,rise:float)->void:
	# Approximate only a very small local disc by its tangent plane. This avoids
	# evaluating all facial features again for every edge of every freckle.
	var p:=_at(x,y,rise)
	var normal:=Vector3(x/151.,-.016,-1.).normalized()
	if absf(x)<25. and y< -60.:normal=Vector3(x/55.,-.47,-1.).normalized()
	var count:=6 if rx<2. else 9
	var at:=offset+p*.001
	var prev:=at+Vector3(rx,0.,normal.x*rx)*.001
	for i:int in range(1,count+1):
		var angle:=TAU*i/count
		var next:=at+Vector3(rx*cos(angle),ry*sin(angle),normal.x*rx*cos(angle)+normal.y*ry*sin(angle))*.001
		verts.append(at)
		verts.append(prev)
		verts.append(next)
		for j in 3:
			norms.append(normal)
			cols.append(color)
		prev=next

func _ear(side:int)->void:
	var vx:=PackedVector3Array()
	var dye:=PackedColorArray()
	var count:=9 if _small else 14
	for ring in 6:
		var r:float=[.04,.36,.53,.73,.92,1.][ring]
		var relief:float=[0.,1.,7.,4.,11.,1.][ring]
		var tone:=skin.lerp(Color("963f38"),float([.63,.43,.12,.29,.05,.22][ring]))
		for k in count+1:
			var u:=k*TAU/count
			var dy:=sin(u)*r
			var dx:float=cos(u)*r*(.94+.14*dy)
			vx.append(Vector3(float(side)*(135.+width+20.*dx+5.*dy),-34.+46.*dy,-9.+14.*dx+5.*dy-relief))
			dye.append(tone)
	_sheet(vx,dye,count+1,F)
	var at:Vector3=offset+bat.origin
	bat._egg(at+Vector3(side*(133.+width),-31.,1.)*.001,.019,.045,.013,skin.darkened(.16),6 if _small else 8)
	if not _small:bat._egg(at+Vector3(side*(136.+width),-67.,-13.)*.001,.012,.014,.011,skin,6)

func _eye(side:int)->void:
	var start:=verts.size()
	var vx:=PackedVector3Array()
	var dye:=PackedColorArray()
	var ink:=hair.lerp(Color("25171d"),.87)
	var uplift:float=[1.,.91,1.035,.97][shape]
	var lift:=uplift*(13.9 if _age==0 else 11.6 if build else 9.5)
	var rim:=skin.lerp(Color("864343"),.44)
	var radius:=13.6 if _age==0 else 11.5 if build else 10.9
	var bottom:=8.8 if _age==0 else 7.9 if build else 7.1
	var w:=15 if _small else 25
	var steps:=6 if _small else 10
	var h:=11 if _small else 18
	vx.resize(w*h)
	dye.resize(vx.size())
	var lid:=[ink,ink,rim,skin.lerp(rim,.36),rim,rim.darkened(.21),skin.darkened(.094)]
	var lid_height:=[0.,2.2,3.8,5.6,7.8,9.3,12.6]
	var lid_depth:=[8.6,9.1,8.5,6.8,4.3,3.8,0.]
	for i:int in w:
		var v:=float(2*i)/(w-1)-1.
		var u:=v*(.76+.24*absf(v))
		var x:=side*(eye+u*_span)
		var f:=pow(maxf(0.,1.-u*u),.86)
		var mid:= -14.+_slope*u
		var upper:=mid+f*lift*(1.-.11*u)
		var lower:=mid-f*bottom
		var near:=_surface(x,lower)
		var far:=_surface(x,upper)
		var lid_top:=_surface(x,upper+12.6*sqrt(f))
		for j:int in h:
			var t:=clampf(float(j-1)/steps,0.,1.)
			var y:=lerpf(lower,upper,t)
			var z:=lerpf(near,far,t)+2.5+f*(6.9+1.6*sin(t*PI))
			var tone:=Color("f7eadc").darkened(.14*absf(u)+.28*t*t*t)
			if j==0:
				y-=2.2*f
				z-=2.*f
				tone=rim.darkened(.13)
			elif j>=steps+1:
				var k:int=[0,1,3,6][j-steps-1] if _small else j-steps-1
				var elevation:float=lid_height[k]
				y+=elevation*sqrt(f)
				z=lerpf(far,lid_top,elevation/12.6)+1.85+f*float(lid_depth[k])
				tone=lid[k]
			else:
				tone=tone.lerp(Color("ba6b61"),smoothstep(-.73,-1.,u)*.88)
				var dx:=u*_span
				var dy:=y+(12.2 if build else 13.1)
				var d:=Vector2(dx,dy).length()/radius
				if d<1.17:
					var light:=.31*(1.-t)+sin(atan2(dy,dx)*19.+d*4.)*.041
					var tint:=iris.lightened(light).darkened(.36*t)
					tint=tint.lerp(Color("efd797"),.20*curve((d-.65)/.14)*smoothstep(.59,.12,t))
					tint=tint.lerp(Color("271c28"),.97*smoothstep(.71,.95,d))
					var pupil:=Vector2(dx*2.35,dy*.66).length()/radius if folk in [5,6] else d
					tint=tint.lerp(Color("160f1d"),smoothstep(.54,.39,pupil))
					tone=tint.lerp(tone,smoothstep(.96,1.15,d))
			vx[j*w+i]=Vector3(x,y,-z)
			dye[j*w+i]=tone
	_sheet(vx,dye,w,F)
	_spot(eye*side-3.4,-9.6 if build else -10.,2.2,2.4,Color("fff9e3"),13.)
	if not _small:
		_spot(eye*side+4.4,-16.,.94,1.06,Color("cbe4ef"),12.9)
		for i in (4 if build else 2):
			var u:float=.55+i*(.108 if build else .22)
			var f:float=pow(maxf(0.,1.-u*u),.86)
			var y:= -13.1+u*_slope+f*lift*(1.-.11*u)
			var a:=_at(side*(eye+u*_span),y,1.6+9.*f)
			var b:=a+Vector3(side*3.,1.,-2.)
			var d:=a+Vector3(side*5.,3.+1.8*sin(i*7.),-4.)*(1. if build else .57)
			_lock(a,b,d-U*3.,d,1.01,1.01,ink,F,.07,3)
	var phase:=float(absi((str(bat.kind)+str(bat.heritage)+str(shape)+str(cut)).hash())%997)/997.
	details.resize(verts.size())
	for i:int in range(start,verts.size()):
		var point:Vector3=(verts[i]-offset)*1000.
		var u:float=clampf((absf(point.x)-eye)/_span,-1.,1.)
		var shut:float=-14.+_slope*u-4.9*(1.-u*u)
		details[i]=Vector2(6.+(shut-point.y)*.000966,phase)

func _brow(side:int)->void:
	var v:=PackedVector3Array()
	var c:=PackedColorArray()
	var count:=8 if _small else 12
	var height:float=[6.,2.,14.,8.][brow]
	var thick:float=[4.,5.,4.5,6.7][brow]
	var pigment:=hair.lerp(skin.darkened(.84),.41)
	for j:int in 3:
		for i:int in count+1:
			var u:=float(i)/count
			var x:=side*(eye-33.+u*73.)
			var y:float=11.+sin(PI*u*.89)*height-6.*pow(u,5.)+(j*.5-.5)*thick*(1.9-u*u*1.72)*(.25+.75*smoothstep(-.02,.16,u))
			if brow==3:y+=u*6.-3.
			if not build:y-=4.
			if j==2:y+=.65*sin(i*1.85)
			v.append(_at(x,y,2.67))
			c.append(pigment.lightened(.039*sin(i*1.1)))
	_sheet(v,c,count+1,F)

func _mouth()->void:
	var vx:=PackedVector3Array()
	var dye:=PackedColorArray()
	var lip:=skin.lerp(Color("a44143"),.61 if build else .37)
	var count:=12 if _small else 20
	var span:float=[43.,47.,45.,41.][shape]
	for j:int in 9:
		for i:int in count+1:
			var t:=2.*i/count-1.
			var f:=1.-t*t
			var x:=t*span
			var cupid:=curve((absf(t)-.27)/.25)
			var y:float=-105.+_lip*t*t+1.13*curve(t/.15)-1.04*cupid
			var depth:float=[.4,2.6,4.6,4.9,2.,4.8,4.6,2.1,.4][j]
			y+=f*(j-4.)*(2.25 if j<=4 else 1.57+cupid*.70)
			vx.append(_at(x,y,1.35+depth*f))
			var tone:=lip.darkened(.14) if j>4 else lip.lightened(.064)
			if j==4:tone=skin.lerp(Color("341721"),.84)
			elif j==0 or j==8:tone=skin
			elif j==2:tone=tone.lightened(.145*curve(t/.37))
			dye.append(tone.darkened(.20*pow(t,4.)))
	_sheet(vx,dye,count+1,F)
	if not _small:
		for s in [-1,1]:_spot(s*span,-105.+_lip,2.3,1.9,lip.darkened(.38),1.9)

# A tapered elliptical bundle along a cubic. Its analytic normal avoids rebuilding
# a tangent frame from each pair of neighbouring surfaces. UVs are immutable.
static var _spines:Dictionary={}
func _lock(a:Vector3,b:Vector3,c:Vector3,d:Vector3,wide:float,depth:float,col:Color,out:Vector3,end:float=.05,parts:int=8)->void:
	var ring:=3 if wide<7. else 4 if _small else 5 if wide<24. or not hero else 6
	parts=mini(parts,4 if _small or wide<7. else 5 if wide<14. else 7)
	if cut==3 and d.y< -130. and wide>20.:
		var low:=sin(a.x*.03+b.y*.09)
		d+=R*low*16.-U*(26.+15.*low)
		wide*=.89
		depth*=.83
		end=.02
	if not hero and wide>12. and d.y> -133. and a.y>20. and a.z<150.:
		c+=R*(_parting*11.)
		d+=R*(_parting*7.)-U*(3.+3.*_parting)
	var key:=(parts<<8)+ring
	var ids:=_topology(ring+1,parts+1,false)
	if not _spines.has(key):
		var arc:=PackedVector3Array()
		for j in ring+1:
			var u:=TAU*j/ring
			arc.append(Vector3(sin(u),cos(u),.082*(1.-cos(u))))
		var uv:=PackedVector2Array()
		for i:int in ids:uv.append(Vector2(2.+float(i%(ring+1))/ring,float(i/(ring+1))/parts))
		_spines[key]=[arc,uv]
	var arc:PackedVector3Array=_spines[key][0]
	var points:=PackedVector3Array()
	var normal:=PackedVector3Array()
	var palette:=PackedColorArray()
	var lateral:=O
	for step in parts+1:
		var t:=float(step)/parts
		var point:=a.bezier_interpolate(b,c,d,t)
		var tangent:=a.bezier_derivative(b,c,d,t).normalized()
		var target:=tangent.cross(out).normalized()
		if target.dot(lateral)<0.:target*=-1.
		if lateral==O:lateral=target
		lateral=lateral.lerp(target,.54).normalized()
		var facing:=lateral.cross(tangent).normalized()
		lateral=tangent.cross(facing)
		var taper:=.92+.19*sin(t*4.05)
		if a.z<150. and (wide>14. or a.y< -80.):taper*=smoothstep(-.06,.23,t)
		if end<1.:taper=lerpf(taper,end,pow(t,3.3))
		var shine:=.055*exp(-pow((t-.36)/.15,2.))+.024*exp(-pow((t-.69)/.09,2.))
		var pigment:=col.lightened(shine)
		for j:Vector3 in arc:
			points.append(offset+(point+taper*(wide*lateral*j.x+depth*facing*j.y))*.001)
			normal.append((depth*lateral*j.x+wide*facing*j.y).normalized())
			palette.append(pigment.darkened(j.z+.12*t*t))
	details.resize(verts.size())
	details.append_array(_spines[key][1])
	var first:=verts.size()
	var size:=first+ids.size()
	verts.resize(size)
	norms.resize(size)
	cols.resize(size)
	for i:int in ids:
		verts[first]=points[i]
		norms[first]=normal[i]
		cols[first]=palette[i]
		first+=1

func _coif(covered:bool)->void:
	var cap:bool=bat.kind in ["boy","youth"] and bat.heritage%2==0
	# Keep all inherited ornaments and age-specific buns. No flyaway strands
	# above a helmet, cap, linen hood or the three broad-brimmed mage hats.
	if covered or _role=="falk" or cap or bat.kind in ["rike","lina2","lina3","lina4"]:
		super._coif(true)
		# Lina and Rike still have long hair under their hats. Work below
		# the brim, with a soft sweep over the shoulders, clear of the ears.
		if bat.kind in ["rike","lina2","lina3","lina4"]:
			for i in 12:
				var u:=1.42+float(i)*(TAU-2.84)/11.
				var wave:=sin(i*4.79+_parting)
				var radial:=Vector3(sin(u),0.,-cos(u))
				var side:=Vector3(cos(u),0.,sin(u))
				var a:=radial*124.+U*56.
				var b:=radial*214.+side*(15.+8.*wave)-U*51.
				var c:=radial*168.-side*(14.+15.*wave)-U*193.
				var d:=radial*(167.+18.*wave)+side*(9.*wave)-U*(239.+wave*28.+_age*24.)
				_lock(a,b,c,d,34.+wave*4.,21.,hair.lightened(.016*(i%3)),radial,.06,6)
		return
	if _small or not hero and _role!="elske":
		super._coif(false)
		if cut==1 and _age!=3:return
		for side in [-1,1]:
			var s:=float(side)
			var n:=Vector3(s*.47,.09,-.90)
			for i in (2 if _small else 4):
				var a:=Vector3(s*(75.+12.*i),142.,-81.)
				var b:=Vector3(s*(149.+width+7.*i),99.,-122.)
				var c:=Vector3(s*(93.+width+8.*i),-31.+_parting*19.,-166.)
				var d:=Vector3(s*(142.+width+4.*i),-62.-16.*i,-100.)
				_lock(a,b,c,d,10.2 if i==0 else 3.6,5.1 if i==0 else 2.4,hair.lightened(.018*i),n)
		return
	if cut not in [0,2]:
		super._coif(false)
		if cut==1:return
		if cut in [4,5]:
			# Short, tucked strokes soften the hairline of gathered styles.
			for i in 5:
				var a:=Vector3(-34.+i*8.,123.+i*3.,-97.)
				var b:=Vector3(-94.+i*7.,136.,-167.)
				var c:=Vector3(-130.+i*11.,33.+i*8.,-160.)
				var d:=Vector3(-107.+i*5.,-12.+i*12.,-119.)
				_lock(a,b,c,d,6.1+i*2.,3.2+i*.9,hair.lightened(i*.012),F-R*.5)

		# Soft hairline at the temple, with a couple of loose pointed ends.
		for side in [-1,1]:
			var s:=float(side)
			var n:=Vector3(s*.47,.09,-.90)
			for i in 3:
				var a:=Vector3(s*(75.+12.*i),142.,-81.)
				var b:=Vector3(s*(149.+width+7.*i),99.,-122.)
				var c:=Vector3(s*(93.+width+8.*i),-49.,-166.)
				var d:=Vector3(s*(143.+width+4.*i),-113.-16.*i,-100.)
				_lock(a,b,c,d,10.2 if i==0 else 3.6,5.1 if i==0 else 2.4,hair.lightened(.018*i),n)
		return
	var waves:=cut==2
	var volume:=21. if waves else 10.
	# Short cut. A dark inner cap closes the gaps around the ears and nape.
	var scalp:=PackedVector3Array()
	var pigment:=PackedColorArray()
	for j in 9:
		var t:=1.-j/8.
		for i in 33:
			var u:float=(float(i)/32.-.5)*TAU
			var ridge:=sin(u*19.-t*3.)
			scalp.append(_root(u,t,volume*(1.-t*t*t*.62)+ridge*1.7))
			pigment.append(hair.darkened(t*.22).lightened((.04+ridge*.018)*(1.-t*.72)))
	_sheet(scalp,pigment,33,O,true,false,4.)
	# Back crown, then a lower occipital layer. The tips turn out at a
	# staggered length, ending in tapered wisps instead of concentric rings.
	for layer in 2:
		var count:=13 if layer==0 else 16
		for i in count:
			var t:=float(i)/(count-1)
			var u:=1.04+t*(TAU-2.08)+.058*sin(i*31.22+layer)
			var w:=sin(i*18.31+layer*7.7)
			var back:=maxf(0.,-cos(u))
			var side:=signf(sin(u))
			var n:=Vector3(sin(u),.14,-cos(u)).normalized()
			var across:=Vector3(cos(u),0.,sin(u))
			var swirl:float=.33 if waves else .15
			var a:=_root(u-.36,.07,6.)
			var b:=_root(u-.50,.36,65.+12.*w)
			var c:=_root(u+.16,.59,47.+11.*w)
			var d:=_root(u+.08+w*swirl,.76+.05*w,26.)-U*6.
			if layer>0:
				a=_root(u-.36,.37,4.)
				b=_root(u-.42,.56,55.+14.*w)
				c=_root(u+.19,.85,19.+8.*w)
				d=_root(u-.03+w*swirl,.97,14.)-U*(7.+14.*w)
				d+=n*(13.+11.*w)+across*side*(28.+14.*w)
				if back>.85:d-=U*(15.+8.*w)
			if waves:
				b+=across*38.+n*9.
				c-=across*29.
				d+=across*(36.*w)+n*7.
			var col:=hair.lightened(.014*(i%3)+.015*w+.013).darkened(.087*layer)
			var breadth:float=(39. if layer==0 else 29.)+w*4.
			_lock(a,b,c,d,breadth,15.+w*3.,col,n,.04,8)
			if i%3==layer:
				_lock(a,b+n*4.,c+n*15.,d+n*8.+across*(12.*w)-U*8.,4.1,2.1,col.lightened(.052),n)
	# Fringe follows an off-centre part and sweeps away from the open eyes.
	for i in 12:
		var u:float=(i/11.-.5)*2.46
		var drift:float=1. if u>-.4 else -1.
		var w:=sin(i*8.14)
		var n:=Vector3(sin(u),.25,-cos(u)).normalized()
		var a:=Vector3(-56.,145.,-78.+12.*w)
		var b:=Vector3(-41.+134.*sin(u*.9),235.-36.*absf(sin(u))+8.*w,-147.)
		var c:=_root(u+.26*drift,.73,volume+44.+8.*w)
		var d:=_root(u+(.49+.12*w)*drift,1.04,18.)-U*(12.+9.*w)
		if absf(u)>.93:d+=R*drift*13.-U*19.
		if waves:
			a=_root(u-.35,.20,16.)
			b=_root(u-.61,.5,77.+9.*w)
			c=_root(u+.34,.82,61.)
			d=_root(u+.05+.17*w,1.09,12.)-U*(13.+w*12.)
		var col:=hair.lightened(.019*(i%3)+.012)
		_lock(a,b,c,d,29.+w*4.,13.,col,n,.021,7)
		if i%3==1:_lock(a,b+n*9.,c+n*13.,d+R*drift*8.-U*13.,4.1,3.8,col.lightened(.035),n)
	for s in [-1.,1.]:
		var origin:=Vector3(s*(115.+width),53.,-73.)
		var tip:=Vector3(s*(136.+width),-54.,-63.)
		_lock(origin,origin+R*s*16.,tip+U*30.-F*10.,tip,16.,8.,hair,R*s,.04)
	# Wind-lifted locks are sculpted in the plane of the back of the head.
	# Each cubic spine starts inside the crown or the upper occipital layer.
	var trails:=[
		[Vector3(-19,166,45),Vector3(-1,249,34),Vector3(-71,279,9),Vector3(-96,224,20),11.],
		[Vector3(-18,171,29),Vector3(-11,224,20),Vector3(-51,248,15),Vector3(-81,236,17),5.],
		[Vector3(10,171,22),Vector3(83,226,5),Vector3(165,165,65),Vector3(124,231,19),11.],
		[Vector3(-9,181,-3),Vector3(-81,234,51),Vector3(-141,132,82),Vector3(-173,201,57),21.],
		[Vector3(31,167,43),Vector3(103,201,44),Vector3(213,52,42),Vector3(174,158,13),18.],
		[Vector3(5,119,125),Vector3(67,171,153),Vector3(222,28,48),Vector3(204,109,38),17.],
		[Vector3(-32,148,74),Vector3(-129,199,147),Vector3(-143,45,73),Vector3(-216,114,29),25.],
		[Vector3(0,164,101),Vector3(-51,163,214),Vector3(-208,8,121),Vector3(-221,95,11),19.],
		[Vector3(123,32,55),Vector3(182,33,66),Vector3(158,-42,18),Vector3(209,-3,25),16.],
		[Vector3(-128,46,15),Vector3(-182,2,39),Vector3(-171,-33,45),Vector3(-219,7,18),14.],
		[Vector3(-113,-42,61),Vector3(-167,-44,67),Vector3(-126,-111,85),Vector3(-175,-89,49),11.],
		[Vector3(97,153,86),Vector3(63,57,199),Vector3(-28,0,254),Vector3(-92,54,184),23.],
		[Vector3(54,174,88),Vector3(51,109,219),Vector3(-63,32,227),Vector3(-149,49,135),31.],
		[Vector3(-99,143,54),Vector3(-61,126,199),Vector3(-9,60,224),Vector3(102,96,157),25.],
		[Vector3(121,66,103),Vector3(117,16,226),Vector3(-28,7,229),Vector3(-97,-22,188),19.],
		[Vector3(69,12,168),Vector3(52,-35,223),Vector3(-35,-62,202),Vector3(-60,-84,163),18.]
	]
	for i in trails.size():
		var strand:Array=trails[i]
		var out:=Vector3(.19*signf(strand[3].x),.12,1.).normalized()
		var tint:=hair.lightened(.025+.019*(i%3))
		_lock(strand[0],strand[1],strand[2],strand[3]*Vector3(.926,.94,.992),strand[4]*.81,strand[4]*.42,tint,out,.021,12)
