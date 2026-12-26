extends RefCounted

const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const O=Vector3.ZERO
const EDGE=Color("fdb769")
const LIGHT=Color("ffeeb2",.33)
const FACES=preload("res://ecology/features.gd")
const Wild=preload("res://bestiary/wild.gd")

var verts:=PackedVector3Array()
var norms:=PackedVector3Array()
var colors:=PackedColorArray()

func _tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
	var n:=(b-a).cross(c-a)
	if n.length_squared()<1e-14:return
	n=n.normalized()
	for p in [a,c,b]:
		verts.append(p)
		norms.append(n)
		colors.append(col)

func _rod(a:Vector3,b:Vector3,r:float,h:float,col:Color,n:=6):
	var d:=(b-a).normalized()
	var u:=d.cross(Y if absf(d.y)<.9 else X).normalized()
	var v:=d.cross(u)
	var prev:=u
	for j in range(1,n+1):
		var theta:=TAU*float(j)/n
		var point:=u*cos(theta)+v*sin(theta)
		_tri(a+prev*r,a+point*r,b+point*h,col)
		_tri(a+prev*r,b+point*h,b+prev*h,col)
		_tri(a,a+point*r,a+prev*r,col)
		_tri(b,b+prev*h,b+point*h,col)
		prev=point

func _gem(p:Vector3,w:float,h:float,col:Color):
	_rod(p-Y*h,p,.0,w,col,5)
	_rod(p,p+Y*h,w,.0,col,5)

func finish()->ArrayMesh:
	var arr:=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=verts
	arr[Mesh.ARRAY_NORMAL]=norms
	arr[Mesh.ARRAY_COLOR]=colors
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return mesh

# Joined necks cover the stock neck and connect both jaws to the sternum.
func necks(i:int,origin:Vector3,radius:float,spread:float,fur:Color)->ArrayMesh:
	var chest:=Vector3(0.,0.,-.56*Wild.FRAME[i][2])
	for side in [-1,1]:
		var aim:Vector3=origin+X*side*spread
		var mid:=chest.lerp(aim,.68)+Y*radius*.11
		_rod(chest,mid,radius*.98,radius*.78,fur,9)
		_rod(mid,aim-Z*radius*.26,radius*.79,radius*.60,fur.lightened(.065),8)
		for j in 3:
			var p:=chest.lerp(mid,.51+j*.23)
			_rod(p,p+Vector3(side*.83,.96-.11*j,.44)*radius,radius*.38,0.,fur.darkened(.17))
	return finish()

# One contiguous side plate, cross-beveled with two copper rivets. Front eyes stay clear.
func _plate(side:int,theta:float,w:float,col:Color,broken:bool):
	var d:=Vector3(sin(theta)*side,0.,-cos(theta))
	var c:=d*.982-Y*.21
	var tangent:=Vector3(cos(theta)*side,0.,sin(theta))
	var corners:=[c+tangent*.211+Y*.172,c-tangent*.211+Y*.172,c-tangent*.183-Y*.095,c-Y*.253,c+tangent*.183-Y*.095]
	if broken:
		corners[1]+=Y*.016+tangent*.24
		corners[2]+=Y*.11+tangent*.15
		corners[3]+=Y*.198
	for k in 5:
		var a:Vector3=corners[k-1]*w
		var b:Vector3=corners[k]*w
		_tri(a,b,(c+d*.113)*w,col if k%2==0 else col.lightened(.22))
		_rod(a,b,w*.018,w*.018,EDGE,4)
	for k in 2:
		var peg:Vector3=(c+d*.054+tangent*(.107-.214*k)+Y*.099)*w
		if broken and k==1:continue
		_rod(peg,peg+d*.034*w,w*.037,w*.028,LIGHT)

func budding(profile:String,w:float,step:int,broken:bool,side:int)->ArrayMesh:
	var pal:Array=FACES.PALETTE[profile]
	for signum in [-1,1]:
		if side and signum!=side:continue
		var d:=X*float(signum)
		if profile=="iron" and step>1:
			_plate(signum,1.14,w,pal[1],broken and signum==1)
			if step>=3:_plate(signum,1.60,w,pal[1],false)
			if step>=4:_plate(signum,2.06,w,pal[1],false)
		else:
			for j in step:
				var pos:Vector3=(d*(.89+.076*sin(.9*j))+Y*(.091*j-.14)-Z*(.36-.19*j))*w
				_gem(pos,.116*w,.136*w,pal[2])
				_gem(pos-Z*w*.052,.061*w,.098*w,pal[4])
		if step>=4 and not broken:
			var p:=d*w*.74+Y*w*.27-Z*w*.217
			_rod(p,p+(d*.32+Y*.41)*w,w*.129,0.,pal[2],5)
	return finish()

# Six-pointed orbit around a named legend, using one draw call.
func halo(w:float)->ArrayMesh:
	for j in 18:
		var u:=TAU*j/18.
		var v:=TAU*(j+1)/18.
		var a:=(X*cos(u)+Z*sin(u))*w
		var b:=(X*cos(v)+Z*sin(v))*w
		if j%3!=0:_rod(a,b,.021*w,.021*w,EDGE,4)
		else:
			_gem(a,w*.092,w*.21,LIGHT)
			_rod(a+Y*.15*w,a+Y*.43*w,w*.051,.0,EDGE,5)
	return finish()
