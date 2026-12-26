extends RefCounted
## Distant forests. A single cut-out for each tree, baked from four original
## botanical silhouettes. No texture files, image readbacks or per-frame CPU
## billboarding. Coordinates, hitboxes and RNG streams remain those of 0.8.9.
const SHADER = preload("res://grove_skyline.gdshader")
var mat := ShaderMaterial.new()
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.seed=177411
	var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="256">'
	for kind in 4:
		svg+='<g transform="translate(%d 0)">'%(kind*256)
		svg+='<path d="M116 255 L128 17 L138 255Z" fill="#624637"/>'
		if kind==0 or kind==3:
			svg+=_spruce(kind==3)
		else:
			svg+=_oak(kind==2)
		svg+='</g>'
	var image:=Image.new()
	var result:=image.load_svg_from_string(svg+'</svg>')
	assert(result==OK)
	image.fix_alpha_edges()
	image.generate_mipmaps()
	mat.shader=SHADER
	mat.set_shader_parameter("stand",ImageTexture.create_from_image(image))

func _spruce(snow:bool)->String:
	var s:=""
	for j in 17:
		for side:int in [-1,1]:
			var w:=(88.-j*4.6)*rng.randf_range(.69,1.15)
			var col:=Color("2e5241").lerp(Color("688552"),.034*j)
			if snow:col=col.lerp(Color("cad7d6"),.45+j*.02)
			var y:=185.-j*10.+rng.randf_range(-4.,4.)
			s+='<g transform="translate(128 %.1f) scale(%d 1)">'%[y,side]
			for i in 12:
				var pos:=w*i/12.
				var a:=pos*rng.randf_range(.24,.57)-4.
				var u:=rng.randf_range(7.,19.)
				var v:=rng.randf_range(13.,29.)
				var tint:=col.lightened(rng.randf_range(-.08,.14))
				s+='<path d="M%.1f %.1f l-8 -12 l%.1f %.1f l-4 -9 l9 14 l-15 -4 l3 5 Z" fill="#%s"/>'%[pos,a,u,v,tint.to_html(false)]
			s+='</g>'
	return s

func _oak(red:bool)->String:
	var s:=""
	var base:=Color("80351b") if red else Color("224027")
	var sun:=Color("f8872e") if red else Color("9cab44")
	# Low-reaching limbs, then higher shoots. Articulated strokes preserve
	# gaps and highlights after mipmapping a whole tree to 30–80 pixels.
	for i in 23:
		var side:=1. if i%2 else -1.
		var a:=rng.randf_range(-.83,1.35)
		var x:=128.+side*cos(a)*rng.randf_range(24.,84.)
		var y:=105.-sin(a)*68.
		s+='<path d="M128 215 L118 139 L%.1f %.1f L129 150Z" fill="#604437"/>'%[x,y]
		var col:=base.lerp(sun,.65-.005*(y-62.))
		for j in 23:
			var r:=rng.randf_range(.43,1.3)
			var dx:=rng.randf_range(-23.,23.)
			var dy:=rng.randf_range(-21.,24.)
			var t:=col.lightened(rng.randf_range(-.1,.07)-dy*.006)
			s+='<path transform="translate(%.1f %.1f) scale(%.2f)" d="M-13 6 l3 -7 -4 -6 6 2 4 -11 4 5 6 -4 -1 8 8 -2 -1 7 5 4 -8 2 -4 5 -4 -3 -5 5 -2 -6Z" fill="#%s"/>'%[x+dx,y+dy,r,t.to_html(false)]
	return s

func cluster(records:Array)->MeshInstance3D:
	var pts:=PackedVector3Array()
	var tex:=PackedVector2Array()
	var offsets:=PackedVector2Array()
	var ix:=PackedInt32Array()
	for record in records:
		var kind:int=record[0]
		var tr:Transform3D=record[1]
		var size:=tr.basis.y.length()
		var p:=tr.origin-Vector3.UP*.43*size
		var h:=8.72*size
		var r:=(3.18 if kind==0 or kind==3 else 4.3)*size
		var tint:=.90+.103*tr.basis.x.x/size
		var mirror:=tr.basis.x.z<0.
		var first:=pts.size()
		for i in 4:
			var dx:=r if i==1 or i==2 else -r
			pts.append(p+Vector3(dx,h if i>=2 else 0.,0.))
			tex.append(Vector2((kind+(.997 if (dx>0)!=mirror else .003))*.25,.003 if i>=2 else .997))
			offsets.append(Vector2(dx,tint))
		ix.append_array([first,first+1,first+2,first,first+2,first+3])
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=pts
	a[Mesh.ARRAY_TEX_UV]=tex
	a[Mesh.ARRAY_TEX_UV2]=offsets
	a[Mesh.ARRAY_INDEX]=ix
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,mat)
	var group:=MeshInstance3D.new()
	group.mesh=mesh
	group.extra_cull_margin=6.5
	group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.visibility_range_end=262.
	group.visibility_range_end_margin=20.
	return group
