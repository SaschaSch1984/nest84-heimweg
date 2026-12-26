extends RefCounted
## Analytic, battle-clock animation. No cosmetic effect can hit a combatant.
## Arc, crystal, seal, bolt and ward meshes are shared across live instances.
var g
var live=[]
var shapes={}
var materials={}
const CAP=72

func clear():
	for v in live:
		if is_instance_valid(v.node):v.node.queue_free()
	live.clear()

func _tri(mesh,a,b,c,one,two,three):
	mesh.surface_set_color(one)
	mesh.surface_add_vertex(a)
	mesh.surface_set_color(two)
	mesh.surface_add_vertex(b)
	mesh.surface_set_color(three)
	mesh.surface_add_vertex(c)
func _band(mesh,a,b,line,color,to):
	_tri(mesh,a-line,b-line,a+line,color,to,color)
	_tri(mesh,b+line,a+line,b-line,to,color,to)
func _flat(a):return Vector3(sin(a),0,cos(a))
func _jar():
	var mesh=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	return mesh
func _shape(id):
	if shapes.has(id):return shapes[id]
	var mesh=_jar()
	var hot=Color(1.5,1.5,1.5,.96)
	var cold=Color(1.,1.,1.,.04)
	var mid=Color(1.,1.,1.,.65)
	if id.begins_with("dust"):
		var element=int(id.trim_prefix("dust"))
		for i in 42:
			var dir=_flat(i*2.39996323+element*.46)
			var tangent=Vector3(dir.z,0,-dir.x)
			var radius=.49+fmod(i*.347,1.51)
			var h=fmod(i*.913,2.36)
			var center=dir*radius+Vector3.UP*h
			var width=.013+.032*(1.+cos(i*13.4))
			var tall=width*(1.9 if element in [1,3,7,10] else 1.18)
			var side=tangent*width
			var axis=Vector3.UP*tall
			for turn in [1.,-1.]:
				_tri(mesh,center+side,center-side,center+axis*turn,hot,mid,cold)
				_tri(mesh,center+axis*.3,center-axis*.3,center+side*2.*turn,mid,hot,cold)
	elif id=="bolt":
		var last=Vector3.ZERO
		for i in range(1,11):
			var next=Vector3((cos(i*13.4)*.26 if i!=10 else 0.),i*.1,(sin(i*17.1)*.18 if i!=10 else 0.))
			var width=.058-i*.002
			_band(mesh,last,next,Vector3.RIGHT*width,hot,hot)
			_band(mesh,last,next,Vector3.BACK*width,hot,hot)
			_band(mesh,last,next,Vector3.RIGHT*width*3.,mid,cold)
			if i in [3,6,9]:
				_band(mesh,next,next+Vector3(.51 if i==6 else -.53,-.2,.3),Vector3.FORWARD*.04,hot,cold)
			last=next
	elif id=="spike" or id=="shard":
		var parts=5 if id=="spike" else 7
		for i in parts:
			var a=_flat(i*TAU/parts)
			var b=_flat((i+1)*TAU/parts)
			_tri(mesh,a*.4,b*.4,Vector3(.18,1.,.2),mid,hot if i%2 else cold,hot)
			_tri(mesh,a*.4,b*.4,Vector3(0.,-.45,0.),cold,mid,cold)
			_tri(mesh,a*.79,b*.79,Vector3.UP*1.45,cold,cold,mid)
	elif id=="orb":
		for i in 12:
			var a=_flat(TAU*i/12)
			var b=_flat(TAU*(i+1)/12)
			for side in [-1,1]:
				_tri(mesh,a*.8,b*.8,Vector3.UP*side*.8,mid,hot,hot)
				_tri(mesh,a*1.8,b*1.8,Vector3.UP*side*1.8,cold,mid,cold)
				_tri(mesh,a*1.75,Vector3.ZERO,(a+b)*.32+Vector3.UP*side*.34,cold,hot,mid)
	elif id=="blade":
		for i in 26:
			var a=_flat((i-13)*.116)
			var b=_flat((i-12)*.116)
			var u=sin(PI*i/26.)
			var v=sin(PI*(i+1)/26.)
			_tri(mesh,a,b,b*(1.-v*.44),hot,hot,cold)
			_tri(mesh,a,a*(1.-u*.44),b*(1.-v*.44),hot,cold,cold)
	elif id=="ward":
		for i in 21:
			var a=_flat(i*.299)
			var b=_flat((i+1)*.299)
			var top=Vector3.UP*(.79 if i%3==0 else .44)
			_tri(mesh,a,b,a+top,mid,hot,cold)
			_tri(mesh,a,b,a.lerp(b,.5)-top,hot,mid,cold)
			_band(mesh,a,b,Vector3.UP*.021,hot,hot)
			if i%3==0:
				_tri(mesh,a+top,a*.58,b,mid,cold,cold)
	else:
		var n=int(id.trim_prefix("seal")) if id.begins_with("seal") else 6
		for i in 64:
			var a=_flat(TAU*i/64)
			var b=_flat(TAU*(i+1)/64)
			_band(mesh,a,b,a*.013,hot,hot)
			if i%4!=3:_band(mesh,a*.875,b*.875,a*.009,mid,hot)
			_tri(mesh,a,b,Vector3.ZERO,Color(1.,1.,1.,.12),Color(1.,1.,1.,.12),cold)
		for i in n:
			var a=_flat(i*TAU/n)
			var b=_flat((i+2)*TAU/n)
			_band(mesh,a*.78,b*.78,_flat((i+1)*TAU/n)*.011,hot,mid)
			var tangent=Vector3(a.z,0,-a.x)*.052
			_tri(mesh,a*.88,a*1.14+tangent,a*1.14-tangent,hot,mid,mid)
			_tri(mesh,a*1.18,a*1.14+tangent,a*1.14-tangent,cold,mid,mid)
			_tri(mesh,a*.93,Vector3.UP*.78+a*.93,a*.93+tangent*1.37,mid,cold,cold)
	mesh.surface_end()
	shapes[id]=mesh
	return mesh
func _material(c):
	if materials.has(c):return materials[c]
	var m=g.solid(Color(c,.78))
	m.vertex_color_use_as_albedo=true
	m.render_priority=1
	m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	materials[c]=m
	return m

func make(kind,a,b,col,height,end_y,size,seconds,loft=0.,axis=0.,spin=0.,owner=false):
	if live.size()>=CAP:return
	var obj=MeshInstance3D.new()
	obj.mesh=_shape(kind)
	obj.material_override=_material(col)
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(obj)
	var v={"node":obj,"kind":kind,"start":g.v3(a,height),"end":g.v3(b,end_y),"size":size,
		"axis":axis,"spin":spin,"loft":loft,"owner":owner,"duration":maxf(.08,seconds),"life":0.}
	live.append(v)
	_step(v)
	return v
func _step(v):
	var f=clampf(v.life/v.duration,0.,1.)
	var p=v.start.lerp(v.end,f)
	p.y+=v.loft*sin(PI*f)
	var obj=v.node
	if v.owner:p=g.v3(g.a,p.y-v.start.y+1.04)
	if v.get("orbit",0.)>0.:
		var theta=v.axis+v.life*v.speed
		p+=Vector3(cos(theta),sin(theta*2.)*.19,sin(theta))*v.orbit
	obj.position=p
	obj.rotation.y=v.axis+v.spin*f
	if v.kind=="blade":obj.rotation.z=.32
	var scale=minf(1.,(1.-f)*5.)
	if v.kind in ["spike","ward","shard"]:scale*=minf(1.,.28+f*6.)
	if v.kind.begins_with("seal"):scale=minf(1.,.55+f*3.)*minf(1.,(1.-f)*10.)
	obj.scale=Vector3(v.size.x*scale,v.size.y*scale,v.size.z*scale)
func tick(dt):
	for i in range(live.size()-1,-1,-1):
		var v=live[i]
		v.life+=dt
		if not is_instance_valid(v.node) or v.life>=v.duration:
			if is_instance_valid(v.node):v.node.queue_free()
			live.remove_at(i)
		else:_step(v)
func seal(p,r,col,n,time=.52):
	return make("seal"+str(n),p,p,col,.135,.17,Vector3(r,.55,r),time,0.,0.,.74)
func ward(col,time):
	make("ward",g.a,g.a,col,1.,1.,Vector3(.96,1.2,.96),time,0.,0.,TAU,true)
func bolt(p,col):
	make("bolt",p,p,col,.12,.12,Vector3(1.,5.8,1.),.29,0.,TAU*.16,.23)
func blade(p,dir,col,r):
	make("blade",p,p,col,1.22,.84,Vector3(r,.86,r),.27,0.,g.angle(dir)+PI-.73,1.5)
func missile(a,b,col,span,loft=0.,height=1.,radius=.26):
	make("orb",a,b,col,height,.63,Vector3.ONE*radius,span,loft,.28,4.2)
func spike(p,col,span=.7):
	make("spike",p,p,col,.0,.16,Vector3(.98,1.73,.98),span,0.,PI*.42,.10)
func arrow(p,col,fall):
	make("shard",p,p,col,5.75,.12,Vector3(.28,.92,.28),fall,0.,.4,1.5)

func orbit(col,theta,life):
	var v=make("orb",g.a,g.a,col,1.,1.1,Vector3.ONE*.15,life,0.,theta,TAU,true)
	if v!=null:
		v.orbit=1.34
		v.speed=3.63
func sparks(at,col,element,strong):
	var rise=element not in [0,2,6,9,11]
	var width=1.6 if strong else 1.1
	make("dust"+str(element),at,at,col,-.25 if rise else .86,.84 if rise else -.21,Vector3(width,1.,width),1.1 if strong else .82,.17,.1,.76)
func whirl(at,col,life,span):
	for i in 5:
		var v=make("blade",at,at,col,.36+i*.51,.24+i*.41,Vector3.ONE*(.8+i*.49)*span,life,0.,i*.34,life*5.31)
		if v!=null:v.speed=1.
