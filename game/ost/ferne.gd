extends Node3D
## A visual horizon, in three continuous bands. No physics, extra terrain or region loads.
## The road may project farther than the streaming radius. Keep it in front of the
## painted scenery even when looking straight down a long stretch of road.
const DIST=[342.,224.,151.]
const COUNT=224
const BACKDROP="""
shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled, specular_disabled;
uniform float arrival : hint_range(0.,1.) = 0.;
void vertex() {
	// Keep actual view-space distance for lighting and weather. Bias only clip
	// depth, using the active projection (also handles reverse Z and GL).
	vec4 p = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.);
	vec4 last = PROJECTION_MATRIX * vec4(0.,0.,-501.,1.);
	POSITION = vec4(p.xy,p.w*last.z/last.w,p.w);
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.;
	ALPHA = arrival;
}
"""
static var meshes:Array=[]
static var program:Shader
var layers:Array=[]
var previous:=-1.

func _ready():
	visible=false
	if meshes.is_empty():
		program=Shader.new()
		program.code=BACKDROP
		for i in 3:meshes.append(_band(i))
	for i in 3:
		var strip:=MeshInstance3D.new()
		strip.name=["Schneekamm","Blauer Forst","Waldsaum"][i]
		strip.mesh=meshes[i]
		var mat:=ShaderMaterial.new()
		mat.shader=program
		mat.render_priority=-100+i
		strip.material_override=mat
		strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		strip.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
		add_child(strip)
		layers.append(strip)

# Broad saddles, sharp spurs and smaller crags all wrap at the same azimuth.
static func _elevation(t:float,i:int)->float:
	var f:=t+i*3.71
	var mass:=.5+.24*cos(3.*f+.74)+.16*sin(5.*f-.6)+.1*cos(9.*f+.7)
	var crest:=1.-absf(sin(f*9.+.77*sin(f*6.)-.3))
	var spur:=1.-absf(sin(21.*f+sin(11.*f)))
	var chatter:=sin(37.*f+1.4)+.5*sin(69.*f)
	match i:
		0:return 24.+76.*mass+45.*crest*crest+14.*spur+4.*chatter
		1:return 13.+40.*mass+9.*crest+4.*spur+1.2*chatter
		_:return 3.8+14.*mass+2.*crest+1.5*spur+.62*chatter

static func _triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,low:Color,mid:Color,high:Color):
	var n:=(b-a).cross(c-a).normalized()
	if n.dot(a)>0:n=-n
	st.set_normal((n+Vector3.UP*.62).normalized())
	st.set_color(low)
	st.add_vertex(a)
	st.set_color(mid)
	st.add_vertex(b)
	st.set_color(high)
	st.add_vertex(c)

static func _woods(st:SurfaceTool,a:Vector3,b:Vector3,rng:RandomNumberGenerator,i:int):
	var k:float=1. if i==2 else .65
	var side:=(b-a).normalized()
	for j in 3:
		var p:=a.lerp(b,(j+rng.randf())/3.)-Vector3.UP*.8
		var h:=rng.randf_range(2.4,8.)*k
		var across:=side*rng.randf_range(.8,2.1)*k
		var tip:=p+Vector3.UP*h+side*rng.randf_range(-.5,.5)
		var shade:=Color("2f5549") if i==2 else Color("38555f")
		shade=shade.lerp(Color("5b7757") if i==2 else Color("4a716a"),rng.randf())
		_triangle(st,p-across,p+across,tip,shade.darkened(.13),shade,shade.lightened(.08))
		if i==2 and h>4.2:
			var crown:=p.lerp(tip,.33)
			_triangle(st,crown-across*.85,crown+across*.85,tip+Vector3.UP*.55,shade,shade,shade.lightened(.12))

static func _band(i:int)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=18005+i*750
	var base:Color=[Color("526780"),Color("3b625f"),Color("748855")][i]
	var grey:Color=[Color("647996"),Color("456776"),Color("3e674c")][i]
	var ridge:Color=[Color("899aae"),Color("4d686e"),Color("3d654d")][i]
	var prev:Array=[]
	for j in COUNT+1:
		var t:=TAU*(j%COUNT)/COUNT
		var h:=_elevation(t,i)
		var r:float=DIST[i]+5.*sin(4.*t+i)+2.4*cos(11.*t)
		var axis:=Vector3(cos(t),0,sin(t))
		var foot:=axis*r-Vector3.UP*64.
		var low:=axis*r
		var spur:=axis*r+Vector3.UP*h*(.41+.13*sin(13.*t))
		var top:=axis*r+Vector3.UP*h
		var snow:=smoothstep(80.,128.,h) if i==0 else 0.
		var ledge:=top-Vector3.UP*(h*(.04+snow*(.09+.085*sin(t*24.))))
		var sun:=.5+.5*cos(t*17.+sin(5.*t))
		var face:=grey.lerp(ridge,sun)
		var summit:=ridge.lerp(Color("f4f4e3"),snow)
		var neck:=face.lerp(Color("cedee6"),snow*.56)
		if j>0:
			_triangle(st,prev[0],foot,prev[1],base,base,base)
			_triangle(st,prev[1],foot,low,base,base,base)
			_triangle(st,prev[1],low,prev[2],base,base,prev[5])
			_triangle(st,prev[2],low,spur,prev[5],base,face)
			_triangle(st,prev[2],spur,prev[3],prev[5],face,prev[6])
			_triangle(st,prev[3],spur,ledge,prev[6],face,neck)
			_triangle(st,prev[3],ledge,prev[4],prev[6],neck,prev[7])
			_triangle(st,prev[4],ledge,top,prev[7],neck,summit)
			if i>0:_woods(st,prev[4],top,rng,i)
		prev=[foot,low,spur,ledge,top,face,neck,summit]
	return st.commit()

func tick(held:Vector3):
	var arrival:=smoothstep(1056.,1144.,held.x)
	visible=arrival>0.
	if not visible:return
	position=held
	var x:=held.x
	var z:=held.z
	# Slight differential movement; no rotation with the camera or the traveller.
	for i in layers.size():
		var strip:MeshInstance3D=layers[i]
		if previous!=arrival:strip.material_override.set_shader_parameter("arrival",arrival)
		var k:=1.+i
		strip.position=Vector3(sin(z*.004+x*.002+i)*k*4.,0.,cos(x*.003-z*.002+i)*k*4.)
		strip.scale.y=1.+.14*sin(x*.0014+z*.002+k*2.7)
	previous=arrival
