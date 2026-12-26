extends RefCounted

## Independent little keepsakes. Render as one vertex-coloured mesh per site;
## no extra collision, NPC waypoint, texture or physics body is created.
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const EARTH=Color("645048")
const PINE=Color("226043")
const BRASS=Color("e9ab44")
const LIGHT=Color("ffe7af")
const WOOD=Color("774a33")
const COPPER=Color("be743f")
const SKY=Color("7ed4f1")
const INK=Color("323047")
var mesh=SurfaceTool.new()

func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var n=(b-a).cross(c-a).normalized()
	mesh.set_color(color)
	mesh.set_normal(n)
	mesh.add_vertex(a)
	mesh.add_vertex(b)
	mesh.add_vertex(c)
func shaft(a:Vector3,b:Vector3,w:float,v:float,color:Color,sides=8):
	var d=(b-a).normalized()
	var axis=d.cross(Y if absf(d.y)<.9 else X).normalized()
	for j in sides:
		var first=axis.rotated(d,j*TAU/sides)
		var second=axis.rotated(d,(j+1)*TAU/sides)
		var col=color.darkened(.04*(j%3))
		tri(a+first*w,a+second*w,b+first*v,col)
		if v>0:tri(a+second*w,b+second*v,b+first*v,col)
		if v>0:tri(b,b+first*v,b+second*v,color)
		if w>0:tri(a,a+second*w,a+first*w,color)
func bulb(c:Vector3,w:float,h:float,col:Color):
	shaft(c-Y*h,c-Y*h*.46,.003,w*.83,col)
	shaft(c-Y*h*.46,c+Y*h*.33,w*.83,w,col)
	shaft(c+Y*h*.33,c+Y*h*.82,w,w*.64,col.lightened(.11))
	shaft(c+Y*h*.82,c+Y*h,w*.64,.003,col.lightened(.16))
func tree(stage:int,apple:Color):
	var r=[.23,.42,.71,.89,1.][clampi(stage,0,4)]
	shaft(Y*.03,Y*.22,.77,.65,EARTH,10)
	shaft(Y*.18,Y*2.7*r,.25*r,.16*r,WOOD)
	for k in 6:
		var end=Y*(2.45+k*.23)+X.rotated(Y,TAU*k/6.)*(1.15+.34*sin(k))
		shaft(Y*1.25*r,r*end,.131*r,.07*r,WOOD)
		bulb(end*r,1.25*r,1.12*r,PINE.lightened(.06*(k%4)))
		for j in 4:
			var fruit=end+X.rotated(Y,TAU*j/4.)*.83-Y*.73
			if stage>=1:bulb(fruit*r,r*.128,r*.154,Color("ffe0dd") if stage==1 else apple)
	bulb(Y*3.94*r,r*1.54,r*1.24,Color("529a50"))
func stack(level:int,color:Color):
	shaft(Y*.035,Y*.14,.55,.49,EARTH)
	shaft(Y*.14,Y*1.04,.08,.08,WOOD)
	shaft(Y*1.04,Y*1.11,.29,.26,BRASS)
	shaft(Y*1.11,Y*1.63,.197,.19,color,6)
	shaft(Y*1.63,Y*1.9,.384,.016,INK,6)
	for i in 6:
		var u=X.rotated(Y,i*TAU/6.)*.2
		shaft(Y*1.09+u,Y*1.66+u,.031,.023,BRASS,4)
	for i in level:
		var u=X.rotated(Y,i*2.4)*.36
		bulb(u+Y*.24,.083,.11,color)
func bowl(level:int,color:Color):
	shaft(Y*.04,Y*.4,.47,.61,WOOD)
	for i in 4:shaft(Y*(.12+i*.1),Y*(.17+i*.1),.535+i*.037,.57+i*.037,COPPER,10)
	for i in range(2+level*3):
		var u=X.rotated(Y,i*2.4)*(.12+.26*sin(i*.36))
		bulb(u+Y*(.6+.03*i),.142,.1,color)
func dial(level:int):
	shaft(Y*.06,Y*.36,.57,.316,WOOD,8)
	shaft(Y*.3,Y*1.25,.25,.18,WOOD,8)
	var center=Y*1.36
	shaft(center-Z*.14,center,.55,.55,BRASS,24)
	shaft(center,center+Z*.036,.49,.49,LIGHT,24)
	for j in 13:
		var end=X.rotated(Z,j*TAU/13.)
		shaft(center+Z*.046+end*.36,center+Z*.046+end*.43,.02,.018,INK if j!=12 else Color("de3341"),5)
	for h in [level,level*2+4]:
		shaft(center+Z*.06,center+Z*.06+X.rotated(Z,h*TAU/13.)*.303,.039,.011,INK,5)
func build(i,level,answer):
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	match i:
		1:
			shaft(Y*.04,Y*.36,1.1,.94,EARTH,12)
			for j in 16:
				var p=X.rotated(Y,j*TAU/16.)
				shaft(p*1.1+Y*.29,X.rotated(Y,(j+3)*TAU/16.)*1.16+Y*.49,.11,.08,WOOD.lightened(.05*(j%3)),5)
			if level==3:
				for j in 3:bulb(X.rotated(Y,j*TAU/3.)*.45+Y*.73,.27,.54,[Color("473c84"),Color("db6a31"),Color("3fa480")][j])
			else:
				for j in 3:
					var v=X.rotated(Y,j*TAU/3.)*.45+Y*.5
					shaft(v,v+Y*.16,.18,.28,SKY)
		2:bowl(level,BRASS if answer!=1 else Color("dda45f"))
		5:stack(level,Color("fff592") if answer!=1 else SKY)
		6:tree(level,Color("ec3d27") if answer==0 else BRASS)
		7:dial(level)
		_:return null
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.8
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.set_material(mat)
	var node=MeshInstance3D.new()
	node.mesh=mesh.commit()
	node.visibility_range_end=70.
	node.visibility_range_end_margin=7.
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

