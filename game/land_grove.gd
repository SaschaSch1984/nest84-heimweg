extends RefCounted
## Detail profile around Aurecanto. Separate RNG, no gameplay nodes,
## colliders or navigation changes. Shared meshes keep the meadows cheap.
const Y:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const BARK:=preload("res://grove_bark.gdshader")
const LEAVES:=preload("res://grove_leaves.gdshader")
const LEAF_COLOURS:=[Color("689541"),Color("74913a"),Color("8da44b"),Color("659549")]
const BARK_COLOURS:=[Color("735645"),Color("69523f"),Color("755642"),Color("695343")]
const BLOSSOM:=[Color("f8f6df"),Color("ffbf30"),Color("cc3325"),Color("8389df"),Color("db6783")]

class Batch:
	var pts:=PackedVector3Array()
	var ns:=PackedVector3Array()
	var cs:=PackedColorArray()
	var uv:=PackedVector2Array()
	var ix:=PackedInt32Array()
	func add(p:Vector3,n:Vector3,c:Color,u:Vector2=Vector2.ZERO):
		pts.append(p)
		ns.append(n)
		cs.append(c)
		uv.append(u)

	func triangle(a:Vector3,b:Vector3,c:Vector3,n:Vector3,low:Color,mid:Color,high:Color):
		var i:=pts.size()
		add(a,n,low)
		add(b,n,mid)
		add(c,n,high)
		ix.append_array([i,i+1,i+2])

	func leaf(p:Vector3,u:Vector3,v:Vector3,n:Vector3,low:Color,high:Color):
		var i:=pts.size()
		add(p-u*.49,n,low,Vector2(0,1))
		add(p+u*.49,n,low,Vector2(1,1))
		add(p+v+u*.51,n,high,Vector2(1,0))
		add(p+v-u*.51,n,high,Vector2(0,0))
		ix.append_array([i,i+1,i+2,i,i+2,i+3])

	func mesh(mat:Material)->ArrayMesh:
		var attr:=[]
		attr.resize(Mesh.ARRAY_MAX)
		attr[Mesh.ARRAY_VERTEX]=pts
		attr[Mesh.ARRAY_NORMAL]=ns
		attr[Mesh.ARRAY_COLOR]=cs
		attr[Mesh.ARRAY_TEX_UV]=uv
		attr[Mesh.ARRAY_INDEX]=ix
		var m:=ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,attr)
		m.surface_set_material(0,mat)
		return m

var rng:=RandomNumberGenerator.new()
var leaf_mat:=ShaderMaterial.new()
var wood_mat:=ShaderMaterial.new()
var plant_mat:=ShaderMaterial.new()
var dry_mat:=StandardMaterial3D.new()
var sprays:=Batch.new()
var root:=Node3D.new()

func _r(a:float,b:float)->float:
	return rng.randf_range(a,b)

func _rad(t:float)->Vector3:
	return Vector3(cos(t),0,sin(t))

func _angle()->Vector3:
	return _rad(_r(-PI,PI))

## Sprays of individually drawn leaves. Texture lives only in this profile
## and is generated once. Preserve luminance variation in the silhouette.
func _branch_texture()->ImageTexture:
	var s:='<svg xmlns="http://www.w3.org/2000/svg" width="384" height="384" viewBox="0 0 384 384">'
	s+='<path d="M183,383 Q214,240 195,57 Q211,237 193,383Z" fill="#604538"/>'
	for k in 6:
		for side:int in [-1,1]:
			var p:=Vector2(199,348.-45.*k+_r(-9.,9.))
			var v:=Vector2(side*_r(102.,141.)*(1.-k*.083),-_r(48.,102.))
			s+='<path d="M%.1f,%.1f l%.1f,%.1f" fill="none" stroke="#847455" stroke-width="2.5"/>'%[p.x,p.y,v.x,v.y]
			for j in 6:
				var pos:=p+v*(j*.16+.17)
				var a:=v.angle()+_r(-.26,.24)
				if j<5:a+=(-1. if j%2==0 else 1.)*_r(.65,1.42)
				var factor:=_r(.81,1.15)
				var tint:=rng.randi_range(115,236)
				var dark:="#%02x%02x%02x"%[tint-17,tint-9,tint-22]
				var light:="#%02x%02x%02x"%[tint+9,tint+7,tint]
				s+='<g transform="translate(%.2f %.2f) rotate(%.2f) scale(%.2f)">'%[pos.x,pos.y,rad_to_deg(a),factor]
				s+='<path d="M0,0 Q7,-16 24,-11 L23,-9 Q32,-8 46,1 Z" fill="'+dark+'"/>'
				s+='<path d="M0,-.8 Q10,14 19,11 L18,12 Q38,8 46,1 Z" fill="'+light+'"/>'
				s+='<path d="M1,0 L39,1" stroke="#ebedc1" stroke-width=".92"/></g>'
	s+='</svg>'
	var img:=Image.new()
	var result:=img.load_svg_from_string(s)
	assert(result==OK)
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## Parallel cross-sections along curved stems. Each radius and orientation
## interpolates continuously from the previous section. Coarser, lobed roots.
func _limb(b:Batch,nodes:Array,radii:Array,col:Color,segments:int,rooted:bool=false):
	var width:=float(radii[0])*TAU
	var start:=b.pts.size()
	var phase:=_r(0.,TAU)
	var d:=0.
	var shift:=_r(0.,3.)
	var axis:Vector3
	for k in nodes.size():
		var p:Vector3=nodes[k]
		if k>0:d+=p.distance_to(nodes[k-1])
		var dir:Vector3=(nodes[mini(k+1,nodes.size()-1)]-nodes[maxi(0,k-1)]).normalized()
		if k==0:axis=X if absf(dir.x)<.7 else Z
		axis=(axis-dir*dir.dot(axis)).normalized()
		var v:=axis.cross(dir)
		var r:float=radii[k]
		var count:=segments+1
		for i in count:
			var a:=TAU*i/segments
			var n:=axis*cos(a)+v*sin(a)
			var lobes:=cos(6.*a+phase)*.24+sin(5.*a-phase)*.10
			var variation:=.094*cos(3.*a+phase+d*.13)
			if rooted:variation+=lobes*exp(-d*1.74)
			var pos:=p+n*r*(1.+variation)
			var tint:=col.darkened(.065+.08*cos(a*3.+phase))
			if rooted:tint=tint.darkened(.33*exp(-d*2.7))
			b.add(pos,n,tint,Vector2(shift+width*i/segments,d))
			if k>0 and i>0:
				var j:=start+k*count+i
				b.ix.append_array([j-count-1,j-count,j,j-count-1,j,j-1])

func _spray(center:Vector3,direction:Vector3,r:float,hue:Color,count:int):
	var seed_angle:=_r(-PI,PI)
	for i in count:
		var ray:=_rad(seed_angle+2.4*i)+Y*_r(-1.,1.4)
		ray=(ray.normalized()+direction*.36).normalized()
		var u:=ray.cross(Y).normalized().rotated(ray,_r(-1.5,1.5))
		var low:=hue.darkened(_r(.16,.36))
		var high:=hue.lightened(_r(-.04,.113))
		var normal:=(ray*.69+direction*.22+Y*.71).normalized()
		var p:=center+ray*_r(-.17,.23)*r
		var v:=ray*r*_r(.76,1.21)
		sprays.leaf(p,u*r*_r(.91,1.37),v,normal,low,high)

## Four different silhouettes, full geometry for joints and roots, no
## solid low-poly core. Tertiary branches each carry a loose crown.
func _tree(variant:int)->ArrayMesh:
	var trunk:=Batch.new()
	sprays=Batch.new()
	var bark:Color=BARK_COLOURS[variant]
	var leaf:Color=LEAF_COLOURS[variant]
	var phase:=_r(-PI,PI)
	var spine:=[Vector3(0,-.48,0),Y*.23,Y*.57+_angle()*.034,Y*1.21+_angle()*.08]
	var lean:=_angle()*_r(.27,.75)
	for j in 7:spine.append(Y*(1.9+j*.88)+lean*(j*.14)+_angle()*_r(.085,.20))
	_limb(trunk,spine,[.54,.392,.321,.287,.253,.224,.183,.146,.11,.07,.017],bark,16,true)
	for j in 7:
		var v:=_rad(phase+.897*j)
		_limb(trunk,[Y*_r(.44,1.),v*.31+Y*.19,v*.65+Y*.04,v*_r(.99,1.5)-Y*.14],[.133,.176,.144,.052],bark,6,true)
	for j in 12:
		var frac:=j/11.
		var dir:=_rad(phase+2.4*j+_r(-.25,.25))
		var sideways:=dir.cross(Y)
		var l:=_r(.87,1.27)
		var joint:=3+j/2
		var base:Vector3=spine[joint].lerp(spine[joint+1],.18+.46*float(j%2))
		var mid:=base+(dir*_r(.58,.94)+Y*_r(.58,1.09))*l
		var tip:=base+dir*l*(2.18-1.10*frac)+Y*(1.68-.80*frac)+sideways*_r(-.42,.42)
		var r:=_r(.11,.155)*(1.-.56*frac)
		_limb(trunk,[base,mid,mid.lerp(tip,.48)+sideways*_r(-.24,.24)-Y*.2,tip],[r,r*.71,r*.46,r*.22],bark,7)
		var color:=leaf.lerp(Color("b4b843"),frac*.39).darkened(.23*(1.-frac))
		for k in 4:
			var side:=1. if k%2==0 else -1.
			var a:=dir.rotated(Y,side*_r(.43,1.52))
			var node:=mid if k<2 else tip
			var end:=node+a*_r(.51,1.21)+Y*_r(.29,1.14)
			var half:=node.lerp(end,.48)-Y*_r(.04,.31)
			_limb(trunk,[node,half,end],[r*.37,r*.26,.006],bark,4)
			var hue:=color.lerp(Color("debd44"),_r(-.057,.19))
			_spray(end,(a+dir*.6).normalized(),_r(.96,1.36),hue,11)
		_spray(tip,dir,1.35,color,9)
	_spray(spine.back(),Y,1.31,leaf.lightened(.086),21)
	var mesh:=trunk.mesh(wood_mat)
	var leaves:=sprays.mesh(leaf_mat)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,leaves.surface_get_arrays(0))
	mesh.surface_set_material(1,leaf_mat)
	return mesh

func _put(mesh:Mesh,p:Vector3,scale:float,heading:float,range_end:float=145.)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.mesh=mesh
	m.position=p
	m.rotation.y=heading
	m.scale=Vector3.ONE*scale
	m.visibility_range_end=range_end
	m.visibility_range_end_margin=7.
	root.add_child(m)
	return m

func create(land)->Node3D:
	var rows:Array=land.AVENUE
	root.name="Uferhain"
	rng.seed=177420
	wood_mat.shader=BARK
	leaf_mat.shader=LEAVES
	leaf_mat.set_shader_parameter("bough",_branch_texture())
	plant_mat.shader=preload("res://grove_grass.gdshader")
	var shapes:=[]
	for i in 4:shapes.append(_tree(i))
	for i in rows.size():
		var row:Array=rows[i]
		var p:=Vector3(row[0],0.,row[1])
		_put(shapes[i%4],p,float(row[2])/8.32,_r(-PI,PI))
	dry_mat.vertex_color_use_as_albedo=true
	dry_mat.vertex_color_is_srgb=true
	dry_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	dry_mat.roughness=.97
	_meadows(land.wilds)
	_litter()
	_planters(land.sills)
	var fringe:=_fringe(land.town_woods,shapes)
	_river()
	_highlands(land,shapes[3],fringe[0],fringe[1])
	return root

## Static meshes are shared within a patch. Each plant still gets its own
## position, rotation and size, without a separate Node or draw call.
func _many(mesh:Mesh,xforms:Array,limit:float,casts:bool=false):
	var zones:={}
	for xf:Transform3D in xforms:
		var p:=xf.origin
		# Keep the two dense riverbanks independent. Combine the sparse
		# outskirts in quadrants instead of drawing each patch separately.
		var cell:=Vector2i(int(p.x>=0.),int(p.z>=0.))
		if limit<100. and absf(p.x)<25. and p.z>7.:
			cell=Vector2i(2,int(p.z>22.))
		if cell not in zones:zones[cell]=[]
		zones[cell].append(xf)
	for zone:Array in zones.values():
		_batch(mesh,zone,limit,casts)

func _batch(mesh:Mesh,xforms:Array,limit:float,casts:bool):
	if xforms.is_empty():return
	var batch:=MultiMesh.new()
	batch.mesh=mesh
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.instance_count=xforms.size()
	for i in xforms.size():
		batch.set_instance_transform(i,xforms[i])
	var m:=MultiMeshInstance3D.new()
	m.multimesh=batch
	m.visibility_range_end=limit
	m.visibility_range_end_margin=3.
	if not casts:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(m)

func _xf(p:Vector3,s:float)->Transform3D:
	return Transform3D(Basis(Y,_r(-PI,PI)).scaled(Vector3.ONE*s),p)

## Clumps of thin bent blades; the outer edge lies flat where feet pass.
func _grass(i:int)->ArrayMesh:
	var b:=Batch.new()
	var mid:Color=[Color("829647"),Color("849945"),Color("9f9e4f"),Color("66843e"),Color("83984d")][i]
	for k in 11:
		var ray:=_angle()
		var p:=ray*_r(.015,.102)-Y*.016
		var h:=_r(.09,.255)
		var n:=(Y+ray*.55).normalized()
		var bend:=ray*h*_r(.23,.89)
		var w:=ray.cross(Y)*_r(.007,.017)
		var q:=p+bend*.31+Y*h*.67
		var r:=p+bend+Y*h
		var tip:=mid.lightened(_r(.03,.24))
		var low:=mid.darkened(_r(.43,.64))
		if k%2==1:
			b.triangle(p+w,p-w,r,n,low,low,tip)
			continue
		var idx:=b.pts.size()
		b.add(p+w,n,low)
		b.add(p-w,n,low)
		b.add(q-w*.59,n,mid)
		b.add(q+w*.59,n,mid)
		b.add(r,(n+Y*.23).normalized(),tip)
		b.ix.append_array([idx,idx+1,idx+2,idx,idx+2,idx+3,idx+3,idx+2,idx+4])
	return b.mesh(plant_mat)

func _petal(b:Batch,p:Vector3,ray:Vector3,u:Vector3,n:Vector3,v:Vector3,base:Color,tip:Color):
	var idx:=b.pts.size()
	b.add(p,n,base)
	b.add(p+ray*.61+u+v*.45,n,tip)
	b.add(p+ray*.61-u+v*.45,n,tip)
	b.add(p+ray+u*.44+v,n,tip)
	b.add(p+ray-u*.44+v,n,tip)
	b.ix.append_array([idx,idx+1,idx+2,idx+1,idx+3,idx+2,idx+2,idx+3,idx+4])

func _bloom(i:int)->ArrayMesh:
	var b:=Batch.new()
	var colour:Color=BLOSSOM[i]
	var base:=Color("485728")
	var green:=Color("7e993e")
	var petal_count:int=[10,6,5,7,5][i]
	var size:float=[.054,.043,.066,.059,.054][i]
	for j in 3:
		var p:=_angle()*_r(.01,.12)
		var d:=_angle()
		var h:=_r(.25,.51)*(1.07 if i in [2,3] else .93)
		var top:=p+d*_r(.023,.12)+Y*h
		var mid:=p.lerp(top,.57)+X*.024
		_limb(b,[p-Y*.02,mid,top],[.006,.005,.003],base,3)
		for a in 5:
			var start:=p.lerp(mid,.16+a*.17)
			var u:=_rad(a*2.4+j)
			var n:=(Y-u*.46).normalized()
			var length:=u*_r(.057,.118)
			var width:=u.cross(Y)*_r(.012,.029)
			var lift:=Y*_r(.011,.082)
			if a%2==0:
				b.triangle(start-width*.68,start+width*.68,start+length+lift,n,base,base,green)
			else:_petal(b,start,length,width,n,lift,base,green)
		var axis:=(Y+_angle()*_r(.22,1.)).normalized()
		var c:=colour.lightened(_r(-.01,.16))
		var center:=Color("e7a52e") if i!=2 else Color("4a262b")
		var extent:=size*_r(.84,1.12)
		for k in petal_count:
			var a:=k*TAU/petal_count
			var u:=axis.cross(X).normalized().rotated(axis,a)
			var n:=(axis-u*.35).normalized()
			var w:=u.cross(axis)*extent*3.1/petal_count
			var h0:=extent*_r(.21,.57)
			_petal(b,top,u*extent,w,n,axis*h0,colour.darkened(.17),c)
			var next:=u.rotated(axis,TAU/petal_count)
			var ctr:=top+axis*.009
			b.triangle(ctr+u*extent*.36,ctr+next*extent*.36,ctr+axis*.011,n,center,center,center.lightened(.23))
	return b.mesh(plant_mat)

func _bush(i:int)->ArrayMesh:
	sprays=Batch.new()
	var color:Color=[Color("577533"),Color("779a43"),Color("4b753e")][i]
	for k in 11:
		var ray:=_rad(k*2.4)
		var h:=_r(.25,.52)
		var center:=ray*_r(.019,.42)+Y*h
		_spray(center,(ray+Y*.46).normalized(),_r(.38,.60),color.darkened(.16*(1.-h)),7)
		_spray(center*.54,ray,.52,color.darkened(.23),5)
	return sprays.mesh(leaf_mat)

func _curb(x:float,z:float)->bool:
	# Leave the footpath to the slime meadows and the two ends of the bridge open.
	if x<0 and z>30 and absf(z-(35.9-x*.125))<1.53:return true
	if z>17.9 and z<26.1:return true
	if z<14.4 and x>0 and z>9.6:return true
	return false

func _meadows(wilds:Array):
	var herb:=[]
	var grass:=[]
	var bushes:=[]
	for i in 5:
		grass.append([])
		herb.append([])
	for i in 3:bushes.append([])
	for j in 10800:
		var side:=1. if j%2==0 else -1.
		var z:=_r(26.56,50.)
		var x:=side*(2.54+pow(_r(0.,1.),1.47)*7.9)
		if j>6400:
			x=side*(4.41+pow(_r(0.,1.),1.4)*20.)
			z=_r(15.05,17.92) if j%3>0 else _r(26.,28.14)
		if j>9250:
			x=side*_r(2.96,8.4)
			z=_r(7.5,17.57)
		if _curb(x,z):continue
		var fade:=smoothstep(2.56,3.54,absf(x)+.24*sin(z*1.5+x))
		var patch:=clampf(.66+.24*cos(z*1.87+x*.72)+.17*sin(x*2.92-z*.35)+.14*sin(z*.93+x*1.3),.20,1.15)
		if _r(0.,1.)>patch*fade+.12:continue
		var size:=_r(.76,1.42)*(.39+.61*fade)*(.53+.59*patch)
		grass[j%5].append(_xf(Vector3(x,0.,z),size))
	# Break up the straight seam at the road boundaries with shorter tufts.
	for j in 1950:
		var side:=1. if j%2==0 else -1.
		var z:=_r(26.7,51.)
		var x:=side*(_r(2.81,3.36)+sin(z*1.7)*.11+.08*sin(z*5.7))
		if j>1550:
			x=_r(-11.,-2.85)
			z=(35.9-x*.125)+side*_r(1.23,1.81)
		elif _curb(x,z):continue
		var size:=_r(.42,.86)*(1.+.31*sin(z*2.7+x))
		grass[j%5].append(_xf(Vector3(x,.0,z),size))
	# Colours cluster in islands instead of being evenly mixed in a border.
	for j in 154:
		var side:=1. if j%2==0 else -1.
		var x:=side*_r(3.2,6.37)
		var z:=_r(26.83,48.)
		if j>75:
			x=side*_r(4.78,22.)
			z=_r(15.44,17.52) if j%3>0 else _r(26.32,27.88)
		if j>118:
			x=side*_r(3.24,5.51)
			z=_r(9.74,16.9)
		var colour:int=[0,0,1,1,2,2,2,3,3,4][j%10]
		for k in rng.randi_range(2,7):
			var p:=Vector3(x,0,z)+_angle()*_r(.06,.74)
			if absf(p.x)<3.07 or _curb(p.x,p.z):continue
			herb[colour].append(_xf(p,_r(.58,1.10)))
	for j in wilds.size():
		var p:Vector3=wilds[j]
		for k in 4:grass[j%5].append(_xf(p+_angle()*_r(.08,.38),_r(.87,1.58)))
		herb[j%5].append(_xf(p,_r(.61,1.02)))
	for j in 64:
		var side:=1. if j%2==0 else -1.
		var x:=side*_r(5.42,7.77)
		var z:=_r(27.5,51.)
		if j>36:
			x=side*_r(6.23,23.)
			z=_r(15.81,17.0)
		if _curb(x,z):continue
		if absf(z-30.)<.81 and absf(x-5.)<1.2:continue
		if absf(z-32.)<.81 and absf(x+5.)<1.2:continue
		bushes[j%3].append(_xf(Vector3(x,0,z),_r(.47,1.19)))
	for i in 5:
		_many(_grass(i),grass[i],48.)
		_many(_bloom(i),herb[i],68.)
	for i in 3:_many(_bush(i),bushes[i],82.,true)

## Gravel and dry, upturned leaves carried onto the cobbles.
func _litter():
	var b:=Batch.new()
	for i in 860:
		var s:=1. if i%2==0 else -1.
		var z:=_r(26.65,50.)
		var x:=s*_r(2.28,3.54)
		var y:=.005
		if i>=730:
			z=_r(8.,17.43)
			x=s*_r(2.68,3.35)
			y=.014
			if _curb(x,z):continue
		if _curb(x,z):continue
		var p:=Vector3(x,y,z)
		var d:=_angle()
		var u:=d.cross(Y)
		if i%6==0:
			var c:=Color("925124").lerp(Color("bfa236"),_r(.0,1.))
			var r:=_r(.054,.14)
			var n:=Y*.97+u*.14
			_petal(b,p,d*r,u*r*.29,n,Y*r*_r(.039,.24),c.darkened(.17),c)
			_limb(b,[p,p-d*.022+Y*.006],[.003,.002],Color("695236"),3)
		else:
			var r:=_r(.008,.045)
			var c:=Color("69594a").lerp(Color("b69f81"),_r(.0,1.))
			var ray:=p+d*r
			var tip:=p+Y*r*.55
			for j in 5:
				var next:=p+d*cos((j+1)*TAU/5)*r+u*sin((j+1)*TAU/5)*r*.81
				var n:=(Y+(ray+next-2.*p).normalized()*.45).normalized()
				b.triangle(ray,next,tip,n,c.darkened(.25),c.darkened(.25),c)
				ray=next
	var m:=_put(b.mesh(dry_mat),Vector3.ZERO,1.,0.,53.)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _planters(sills:Array):
	# Attach trailing plants to the existing flower boxes on market facades.
	var planters:=[]
	var baskets:=[]
	sprays=Batch.new()
	var stalks:=Batch.new()
	for box:Transform3D in sills:
		var p:=box.origin
		var u:=box.basis.x
		var d:=box.basis.z
		for i in 8:
			var start:=p+u*(i-3.5)*.212
			var center:=start+Y*_r(.08,.15)+d*.091
			_spray(center,d,_r(.24,.38),Color("527344"),11)
			var tip:=center+d*.16
			for k in rng.randi_range(1,3):
				var t:=tip+d*_r(.0,.08)+u*_r(-.082,.082)
				if k==1:baskets.append(_xf(t-Y*.12,_r(.5,.82)))
				else:planters.append(_xf(t-Y*.08,_r(.38,.73)))
			if i%3==0:
				for j in rng.randi_range(2,7):
					var low:=tip+d*.025+u*_r(-.05,.05)-Y*.14
					_limb(stalks,[tip,low],[.012,.013],Color("486338"),3)
					_spray(low,d-Y*.26,_r(.12,.22),Color("648243"),6)
					tip=low
	# Climbing vines against the posts of the two market stalls and guild.
	for pos:Vector3 in [Vector3(-29.,0.,1.97),Vector3(-11.4,0.,1.97),Vector3(-16.1,0.,-10.2),Vector3(-27.9,0.,-10.2),Vector3(-4.4,0.,-12.98),Vector3(4.14,0.,-12.92),Vector3(6.65,0.,7.37),Vector3(-11.76,0.,9.62)]:
		var length:=rng.randi_range(14,32)
		var tip:=pos
		for j in length:
			var ray:=_rad(j*.61)
			var low:=pos+Y*(.171*j+.169)+ray*.165
			_limb(stalks,[tip,low],[.015,.014],Color("544927"),4)
			var t:=1.-j/float(length)
			_spray(low,ray+Y*.12,_r(.19,.42)*(.55+.55*t),Color("698844"),6)
			if j%4==0:planters.append(_xf(low+ray*.15-Y*.12,_r(.42,.58)))
			tip=low
	_put(stalks.mesh(dry_mat),Vector3.ZERO,1.,0.,89.)
	_put(sprays.mesh(leaf_mat),Vector3.ZERO,1.,0.,110.)
	_many(_bloom(4),planters,74.)
	_many(_bloom(0),baskets,74.)

## The herb pickup retains its own animation, prompt and map marker.
## The mint leaves taper towards world up; the parent prism has a half roll.
func herb_mesh()->Mesh:
	var b:=Batch.new()
	var leaf:=Color("5ae08e")
	var bud:=Color("f3ffd4")
	var stem:=Color("218053")
	for k in 6:
		var ray:=_rad(k*1.0472)
		var u:=ray.cross(Y)
		var base:=Y*.15
		var v:=ray*(.207 if k%2==0 else .132)-Y*(.131 if k%2==0 else .225)
		var joint:=base+v*.49-Y*.03
		var center:=joint-Y*.043
		var tip:=base+v-Y*.085
		for s:int in [-1,1]:
			var edge:=joint+u*.077*s
			var bright:=leaf.lightened(.32 if s>0 else .0)
			b.triangle(base,edge,center,ray,stem,bright,leaf)
			b.triangle(edge,center,tip,ray,bright,leaf,bud)
		_limb(b,[center,tip],[.003,.001],bud,3)
		var mid:=_rad(k*1.0472)*.064
		var next:=_rad((k+1)*1.0472)*.064
		b.triangle(mid-Y*.13,next-Y*.13,-Y*.276,ray,leaf,Color("caffdb"),bud)
		b.triangle(mid-Y*.13,next-Y*.13,Y*.042,ray,leaf,Color("caffdb"),leaf)
	_limb(b,[Y*.13,Y*.252+X*.028],[.021,.009],stem,6)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return b.mesh(mat)

## At the town fringe, the old pine markers get mixed-height whorls of
## fronds. The terrain streamer shares this canopy outside the central grove.
func _fronds()->ImageTexture:
	var s:='<svg xmlns="http://www.w3.org/2000/svg" width="384" height="384" viewBox="0 0 384 384">'
	s+='<path d="M183,383 L193,9 L198,383Z" fill="#806349"/>'
	for k in 21:
		for side:int in [-1,1]:
			var p:=Vector2(191,366.-15.27*k+_r(-5.,5.))
			var v:=Vector2(side*_r(88.,165.)*(1.-k*.034),-_r(48.,89.))
			if k>16:v.y*=.57
			var tint:=rng.randi_range(128,229)
			var col:="#%02x%02x%02x"%[tint-17,tint,tint-19]
			s+='<g transform="translate(%.2f %.2f) rotate(%.2f)" fill="%s">'%[p.x,p.y,rad_to_deg(v.angle()),col]
			s+='<path d="M0,-6 L%.1f,0 L0,6Z"/>'%v.length()
			for j in 17:
				var pos:=v.length()*j*.057
				s+='<path d="M%.1f,0 l21,%.1f l-13,%.1f Z"/>'%[pos,_r(9.,19.),-_r(7.,13.)]
				s+='<path d="M%.1f,0 l23,%.1f l-10,%.1f Z"/>'%[pos,-_r(10.,21.),_r(8.,13.)]
			s+='</g>'
	s+='</svg>'
	var img:=Image.new()
	var result:=img.load_svg_from_string(s)
	assert(result==OK)
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _pine(i:int,needles:Material)->Mesh:
	var trunk:=Batch.new()
	var fronds:=Batch.new()
	var stem:=Color("715244")
	var tint:Color=[Color("52784b"),Color("4c764f"),Color("456d56")][i]
	_limb(trunk,[-Y*.49,Y*.26,Y*1.25,Y*4.29,Y*7.97],[.35,.245,.21,.128,.018],stem,8,true)
	for j in 11:
		var ratio:=j*.1
		var h:=1.52+j*.58
		var angle:=j*2.4
		var count:=9 if j<9 else 6
		for k in count:
			var dir:=_rad(angle+k*TAU/count+_r(-.31,.31))
			var l:=(2.19-ratio*1.72)*_r(.79,1.18)
			var base:=Y*(h+_r(-.16,.16))
			var tip:=base+dir*l+Y*(.37*ratio-_r(.19,.62))
			var w:=dir.cross(Y)
			var mid:=base.lerp(tip,.69)
			var n:=(Y+dir*.87).normalized()
			if j<7:_limb(trunk,[base,mid],[.075-.006*j,.008],stem,3)
			var color:=tint.lightened(_r(-.035,.051)+ratio*.061)
			var shadow:=tint.darkened(.37)
			fronds.leaf(base,w*(.66+l*.51),tip-base,n,shadow,color)
			for side:int in [-1,1]:
				var s:=dir.rotated(Y,side*_r(.31,.77))
				var dy:=Y*(-.58+ratio*.31)
				var u:=s.cross(Y).rotated(s,_r(-1.,1.))
				var v:=s*(.22+l*.62)+dy
				fronds.leaf(base.lerp(tip,.43),u*(.56+.38*l),v,n,shadow,color.lightened(.039))
	for j in 9:
		var dir:=_rad(j*2.4)
		fronds.leaf(Y*7.17,dir.cross(Y)*.64,Y*_r(.69,1.18)+dir*_r(.06,.48),(dir+Y).normalized(),tint,tint.lightened(.16))
	var mesh:=trunk.mesh(wood_mat)
	var leaves:=fronds.mesh(needles)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,leaves.surface_get_arrays(0))
	mesh.surface_set_material(1,needles)
	return mesh

func _fringe(records:Array,shapes:Array)->Array:
	var needles:=ShaderMaterial.new()
	needles.shader=LEAVES
	needles.set_shader_parameter("bough",_fronds())
	var batches:=[[],[],[],[],[],[]]
	for i in records.size():
		var entry:Vector4=records[i]
		var kind:=i%3 if entry.w>0. else 3+i%3
		batches[kind].append(_xf(Vector3(entry.x,0.,entry.y),entry.z/8.32))
	var pines:=[]
	for i in 3:
		pines.append(_pine(i,needles))
		_many(pines[i],batches[i],156.,true)
		_many(shapes[i],batches[i+3],156.,true)
	return [pines[2],needles]

func _river():
	# Airy reeds and seed heads break up the stone edge at water level.
	var reeds:=Batch.new()
	var tufts:=Batch.new()
	for i in 310:
		var side:=1. if i%2==0 else -1.
		var x:=side*_r(5.5,35.)
		var toward:=1. if i%3==0 else -1.
		var z:=22.-4.06*toward
		var high:=.49+.21*sin(x*1.04)+.24*cos(x*.61+z)+_r(-.05,.26)
		if high<.29:continue
		var p:=Vector3(x,-.067,z)
		var gold:=Color("a57441")
		var green:=Color("86994b")
		var root_col:=Color("4f5c2c")
		for j in 7:
			var d:=_angle()
			var w:=d.cross(Y)
			var base:=p+X*_r(-.18,.18)-Z*toward*_r(.0,.32)
			var tip:=base+d*_r(.13,.41)+Y*high*_r(.57,1.24)
			var mid:=base.lerp(tip,.65)+Y*.09
			var n:=(Y+d).normalized()
			var width:=w*_r(.013,.029)
			var ix:=tufts.pts.size()
			tufts.add(base-width,n,root_col)
			tufts.add(base+width,n,root_col)
			tufts.add(mid+width*.73,n,green)
			tufts.add(mid-width*.73,n,green)
			tufts.add(tip,n,green.lightened(.13))
			tufts.ix.append_array([ix,ix+1,ix+2,ix,ix+2,ix+3,ix+2,ix+3,ix+4])
		if i%2==1:
			var pole:=(_angle()*.138+Y).normalized()
			var end:=p+pole*high*1.31
			_limb(reeds,[p,end,end+pole*.31],[.018,.013,.004],green,4)
			_limb(reeds,[end,end+pole*.02,end+pole*.211,end+pole*.234],[.013,.044,.036,.006],gold,5)
	_put(reeds.mesh(plant_mat),Vector3.ZERO,1.,0.,86.)
	var m:=_put(tufts.mesh(plant_mat),Vector3.ZERO,1.,0.,86.)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Nature outside Aurecanto. A second set of shared prototypes for the same
## streamed tree positions. Keep the four species indices and the underlying
## collision grid untouched, including when swapping between F8 profiles.
func _highlands(land,oak:Mesh,fir:Mesh,needles:ShaderMaterial):
	rng.seed=177424
	var golden:=leaf_mat.duplicate() as ShaderMaterial
	golden.set_shader_parameter("foliage_tint",Vector3(1.73,.72,.52))
	var snow:=needles.duplicate() as ShaderMaterial
	snow.set_shader_parameter("frost",.85)
	var amber:=oak.duplicate() as Mesh
	var frost:=fir.duplicate() as Mesh
	amber.surface_set_material(1,golden)
	frost.surface_set_material(1,snow)
	var stone:=ShaderMaterial.new()
	stone.shader=preload("res://grove_stone.gdshader")
	var rocks:=_gravel(stone)
	var field:=_field()
	var shade:=_bush(2)
	var frond:=_fern()
	var thyme:=_bloom(3)
	var white:=_bloom(0)
	var rush:=_rush()
	var clumps:=[fir,oak,amber,frost,field,white,shade,field,frond,rocks,thyme]
	land.set_canopy(root,clumps,[leaf_mat,wood_mat,needles,golden,snow,plant_mat,stone])
	for bay:Vector4 in land.BAYS:
		_bank(land,bay,4.52,rush,rocks,field,white,frond)
	_bank(land,Vector4(112.,157.,42.,31.),2.25,rush,rocks,field,white,frond)

## Low, wind-combed patches with scattered seed heads. Root colour is
## darker than the tip so that adjacent patches read as shallow shade.
func _field()->Mesh:
	var b:=Batch.new()
	for i in 51:
		var ray:=_angle()
		var p:=ray*_r(.025,.77)-Y*.046
		var d:=_angle()
		var u:=d.cross(Y)
		var green:=Color("607432").lerp(Color("acc357"),rng.randf())
		var h:=_r(.165,.51)
		var n:=(Y+d*.31).normalized()
		var w:=u*_r(.009,.027)
		var top:=p+Y*h+(d+X*.54)*_r(.05,.24)
		var base:=green.darkened(.56)
		var mid:=p.lerp(top,.59)+Y*.065
		if i%4==0:_petal(b,p,top-p-Y*h,w,n,Y*h,base,green)
		else:b.triangle(p-w,p+w,top,n,base,base,green)
		if i%19==0:
			var pale:=Color("ddc792")
			b.triangle(p-u*.008,p+u*.008,mid,n,base,base,green)
			b.triangle(mid-u*.007,mid+u*.007,top,n,green,green,pale)
			var tip:=top+(top-mid).normalized()*.125
			_petal(b,top,tip-top,u*.023,n,Y*.018,green,pale)
	return b.mesh(plant_mat)

## Curled, paired leaflets along each rachis, keeping the fern silhouette
## distinct from flowering meadow herbs and the dense understorey shrubs.
func _fern()->Mesh:
	var b:=Batch.new()
	for j in 8:
		var dir:=_rad(2.4*j)
		var side:=dir.cross(Y)
		var l:=_r(.33,.75)
		var last:=-Y*.04
		var col:=Color("427347").lerp(Color("9bac3f"),_r(.04,.77))
		var low:=col.darkened(.63)
		for k in range(1,10):
			var t:=k/9.
			var tip:=(dir*t*t+Y*(1.94*t-1.42*t*t))*l
			var hue:=low.lerp(col,sqrt(t))
			b.triangle(last-side*.010,last+side*.010,tip+Y*.006,Y,hue,hue,col)
			for s:float in [-1.,1.]:
				var w:=sin(t*PI)*.22+.041
				var v:=side*s*w*l+dir*.124*l+Y*(.089-.06*t)
				var offset:=(tip-last)*.37
				b.triangle(last-offset,tip,tip+v,(Y-side*.42*s).normalized(),hue,hue,col.lightened(.10))
			last=tip
	return b.mesh(plant_mat)

## Graded banks of tumbled mineral pebbles. The irregular upper two rings
## are shared by all faces, unlike a pointy diamond with a single apex.
func _gravel(mat:Material)->Mesh:
	var b:=Batch.new()
	for j in 7:
		var a:=_angle()
		var p:=a*_r(.14,.68)
		var r:=_r(.028,.16)
		if j==0:
			p=Vector3.ZERO
			r=.368
		var tone:=Color("726961").lerp(Color("c3baa3"),_r(.0,.92))
		var aspect:=Vector3(1.,_r(.42,.93),_r(.68,.95))*r
		var start:=b.pts.size()
		for ring in 3:
			for k in 7:
				var dir:=_rad(k*TAU/7.+.24*ring)
				var inset:float=[.89,1.,.616][ring]
				var height:float=[-.48,.21,.76][ring]
				var q:=dir*inset*_r(.83,1.14)+Y*(height+_r(-.102,.102))
				var n:=(dir+Y*(ring*ring*.36)).normalized()
				b.add(p+q*aspect,n,tone.darkened(.26-.13*ring))
		for k in 7:
			var a0:=start+k
			var a1:=start+(k+1)%7
			b.ix.append_array([a0,a1,a0+7,a1,a1+7,a0+7,a0+7,a1+7,a0+14,a1+7,a1+14,a0+14])
			if k in [1,2,3,4,5]:b.ix.append_array([start+14,a0+14,a1+14])
	return b.mesh(mat)

func _rush()->Mesh:
	var b:=Batch.new()
	var root_tint:=Color("48492b")
	for j in 21:
		var d:=_angle()
		var side:=d.cross(Y)
		var p:=d*_r(.06,.68)-Y*.29
		var h:=_r(.66,1.51)
		var top:=p+d*_r(.08,.33)+Y*h
		var n:=(Y*.92-d*.32).normalized()
		var hue:=Color("668446").lerp(Color("c8be67"),_r(.0,.77))
		if j%5==0:
			var tip:=top+Y*.22
			_limb(b,[p,top.lerp(p,.53),tip],[.019,.016,.009],hue,4)
			var fruit:=Color("835431")
			_limb(b,[tip,tip+Y*.057,tip+Y*.27,tip+Y*.29],[.013,.044,.035,.003],fruit,5)
		for i in 2:
			var v:=top-p+d*(.16*i)-Y*(.27*i)
			var w:=side*_r(.031,.062)
			var m:=p+v*.49+Y*.15-d*.086
			var dark:=hue.darkened(.19)
			b.triangle(p-w,p+w,m+w,n,root_tint,root_tint,dark)
			b.triangle(p-w,m+w,m-w,n,root_tint,dark,dark)
			b.triangle(m-w,m+w,p+v,n,dark,dark,hue)
	return b.mesh(plant_mat)

## Place contours on the real terrain rather than a constant-height hoop.
## Leave sunlit stretches of open water, and keep the jetty clear.
func _bank(land,bay:Vector4,surface:float,rush:Mesh,rocks:Mesh,field:Mesh,flowers:Mesh,fern:Mesh):
	var center:=Vector2(bay.x,bay.y)
	var radii:=Vector2(bay.z,bay.w)
	var early:=bay.x==112.
	for sector in 8:
		var reeds:=[]
		var stones:=[]
		var sedge:=[]
		var white:=[]
		var fronds:=[]
		for j in 56:
			var t:=(sector+(j+rng.randf())/56.)*TAU/8.
			var normal:=Vector2(cos(t),sin(t))
			var bank:=center+radii*normal
			if early and bank.x<88. and absf(bank.y-157.)<5.:continue
			var mass:=.38*sin(t*7.+.31)+.21*cos(19.*t)+.19*sin(t*31.)
			if mass>.09 and j%2==0:
				var edge:=bank-normal*_r(.81,1.86)
				var h:float=maxf(surface,land.height_at(edge))
				reeds.append(_xf(Vector3(edge.x,h-.075,edge.y),_r(.45,.87)+.27*mass))
			var stone:=bank+normal*_r(-1.48,2.38)
			if j%3 or mass>.14:
				var floor_y:float=land.height_at(stone)
				var size:=_r(.22,.85) if j%5 else _r(.94,1.82)
				stones.append(_xf(Vector3(stone.x,floor_y-.03,stone.y),size))
			var w:=bank+normal*_r(.27,4.66)
			var pos:=Vector3(w.x,land.height_at(w),w.y)
			if mass>-.16:
				sedge.append(_xf(pos,_r(.74,1.47)))
				if j%4==0:white.append(_xf(pos,_r(.77,1.31)))
				if j%5==0:fronds.append(_xf(pos,_r(.81,1.29)))
		_batch(rush,reeds,67.,false)
		_batch(rocks,stones,52.,false)
		_batch(field,sedge,43.,false)
		_batch(flowers,white,32.,false)
		_batch(fern,fronds,35.,false)
