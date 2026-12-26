extends MeshInstance3D
## Arc, lightning, summoning spiral and sky discharge. A glowing filament
## has two perpendicular fins, so the bolt stays readable from a low camera.
static var spark_mat:StandardMaterial3D
var stream:=ImmediateMesh.new()
var clock:=0.
var total:=.28
var mode:=0
var a:=Vector3.ZERO
var b:=Vector3.ZERO
var tone:=Color.WHITE
func _init()->void:
	if spark_mat==null:
		spark_mat=StandardMaterial3D.new()
		spark_mat.vertex_color_use_as_albedo=true
		spark_mat.vertex_color_is_srgb=true
		spark_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		spark_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh=stream

func begin(start:Vector3,target:Vector3,col:Color,kind:int)->void:
	mode=kind
	a=start
	b=target
	tone=col
	total=[.27,.33,.41,.38][kind]
	beam(a,b,tone,mode,0.)
func advance(dt:float)->bool:
	clock+=dt
	if clock>=total:
		hide()
		queue_free()
		return true
	beam(a,b,tone,mode,clock/total,1.-clock/total)
	return false

func beam(start:Vector3,target:Vector3,col:Color,kind:int,time:float,power:=1.)->void:
	stream.clear_surfaces()
	if kind==3:start+=Vector3(.34,5.9,0.)
	var axis:Vector3=target-start
	if axis.length_squared()<.0001:
		start+=Vector3(.04,.9,0.)
		axis=target-start
	var d:=axis.normalized()
	var side:=d.cross(Vector3.UP if absf(d.y)<.9 else Vector3.RIGHT).normalized()
	var ortho:=side.cross(d)
	var count:=18 if kind in [1,3] else (12 if kind>0 else 8)
	stream.surface_begin(Mesh.PRIMITIVE_TRIANGLES,spark_mat)
	var radius:float=[.029,.042,.045,.089][kind]*power
	for stripe in 2:
		var prev:=start
		var width:Vector3=(side if stripe==0 else ortho)*radius*(1. if stripe==0 else .60)
		var tint:=col.lerp(Color.WHITE,.15 if stripe==0 else .8)
		stream.surface_set_color(tint)
		for q:int in range(1,count+1):
			var t:=float(q)/count
			var arc:=sin(PI*t)
			var pos:=start.lerp(target,t)
			match kind:
				0:pos.y+=arc*minf(axis.length()*.15,1.)
				1,3:
					var v:=q*5.82+time*24.+cos(q*1.71+time*6.8)*4.5
					pos+=arc*(side*sin(v)*.157+ortho*cos(v)*.117)
					if stripe==1 and q%4==2:
						var tip:=pos+ortho*(.28*sin(v*1.83))+side*cos(v)*.21+d*.26
						var bend:=pos.lerp(tip,.42)-d*.094+ortho*.071
						stream.surface_set_color(col)
						for normal in [side,ortho]:
							var offset:Vector3=normal*radius*.5
							stream.surface_add_vertex(pos+offset)
							stream.surface_add_vertex(bend-offset*.4)
							stream.surface_add_vertex(pos-offset)
							stream.surface_add_vertex(pos+offset)
							stream.surface_add_vertex(bend+offset*.4)
							stream.surface_add_vertex(bend-offset*.4)
							stream.surface_add_vertex(bend-offset*.4)
							stream.surface_add_vertex(bend+offset*.4)
							stream.surface_add_vertex(tip)
						stream.surface_set_color(tint)
				2:
					var angle:=t*TAU*1.5+time*3.
					pos+=arc*(side*cos(angle)*.29+ortho*sin(angle)*.29+Vector3.UP*.43)
			stream.surface_add_vertex(prev-width)
			stream.surface_add_vertex(prev+width)
			stream.surface_add_vertex(pos+width)
			stream.surface_add_vertex(pos+width)
			stream.surface_add_vertex(pos-width)
			stream.surface_add_vertex(prev-width)
			prev=pos
	stream.surface_end()
