extends SceneTree
# Original actor path and E2 module in the same process, without a save or editor cache.
const Actor=preload("res://actors.gd")
const Ident=preload("res://identity.gd")
const Portrait=preload("res://figures813/e1_portrait.gd")
const ShaderE1=preload("res://figures813/e1_face.gdshader")
var checks:=0
var failures:=0
var peak:=0
var cases:=0

func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=10:printerr("FAIL ",label)

func spawn(id:String,role:String):
	var a=Actor.new()
	root.add_child(a)
	a.setup(id,role)
	return a

func inspect(a,profile:Dictionary,label:String):
	var face=a.rig.head
	var mesh:Mesh=face.mesh
	var arrays=mesh.surface_get_arrays(0)
	var pos:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var covered:bool=a.kind=="hero" and a._item("head") in [5,6]
	var norm:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var valid:=true
	for i in pos.size():
		if not pos[i].is_finite() or not norm[i].is_finite():
			valid=false
			break
	ck(valid and mesh.get_aabb().is_finite(),label+" finite")
	if covered:
		# The two stock full visors own the entire surface and the emissive
		# eye slit. Keep this rune shader in control of the helmet.
		ck(arrays[Mesh.ARRAY_TEX_UV]==null and a.e1_model.face==null,label+" covered face")
		ck(mesh.surface_get_material(0)==Actor.runes,label+" visor surface")
	else:
		var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
		var count:=[0,0]
		for i in uv.size():
			if not uv[i].is_finite():valid=false
			if uv[i].x>5.5:
				count[int(pos[i].x>0.)]+=1
				if absf(uv[i].x-6.)>.048:valid=false
		ck(valid and uv.size()==pos.size() and count[0]>300 and count[0]==count[1],label+" eyelid UVs")
		ck(face.material_override.shader==ShaderE1 and mesh.surface_get_material(0)==Actor.portrait812,label+" surface")
	ck(profile.is_empty() or a.outfit_data.portrait==profile,label+" identity")
	ck(mesh.get_surface_count()==1 and norm.size()==pos.size(),label+" batch")
	peak=maxi(peak,pos.size()/3)
	cases+=1
	return hash(arrays)

func run():
	var old=spawn("hero","")
	var hero=spawn("hero","hero")
	var base=Ident.preset(0)
	var outfit=Ident.starter([4,0,1,0],base)
	old.outfit(outfit)
	var ref=hash(old.rig.head.mesh.surface_get_arrays(0))
	hero.outfit(outfit)
	var sample=inspect(hero,base,"sample")
	ck(sample!=ref,"independent portrait caches")
	var twin=spawn("hero","hero")
	twin.outfit(outfit)
	ck(twin.rig.head.mesh==hero.rig.head.mesh,"geometry shared")
	ck(twin.e1_model.face!=hero.e1_model.face,"expression isolated")
	var before=twin.e1_model.face.get_shader_parameter("expression")
	var closed:=0.
	var opened:=1.
	for i in 362:
		hero.pose(1./60.,false,0.)
		var expression:Vector4=hero.e1_model.face.get_shader_parameter("expression")
		closed=maxf(closed,expression.x)
		opened=minf(opened,expression.x)
	ck(closed>.99 and opened<.01,"blink cycle")
	ck(twin.e1_model.face.get_shader_parameter("expression")==before,"twin unchanged")
	ck(hash(hero.rig.head.mesh.surface_get_arrays(0))==sample,"no mesh mutation")
	for key in ["sex","face","nose","eye","beard","brow","mark","haircut"]:
		var seen:=[]
		for i in Ident.SHADES[key].size():
			var p=base.duplicate()
			p[key]=i
			hero.outfit(Ident.starter([4,0,1,0],p))
			var code=inspect(hero,p,key+str(i))
			ck(code not in seen,key+" distinct")
			seen.append(code)
			await process_frame
	for folk in 8:
		var seen:=[]
		for aspect in 3:
			var p=base.duplicate()
			p.folk=folk
			p.aspect=aspect
			hero.outfit(Ident.starter([4,0,1,0],p))
			var token=inspect(hero,p,"folk "+str([folk,aspect]))
			ck(token not in seen,"ears, horns or jewellery "+str(folk))
			seen.append(token)
			await process_frame
	for mode in 8:
		outfit.head=mode
		hero.outfit(outfit)
		inspect(hero,base,"helmet "+str(mode))
		await process_frame
	outfit.head=0
	hero.outfit(outfit)
	ck(inspect(hero,base,"return")==sample,"uncover same face")
	ck(hash(old.rig.head.mesh.surface_get_arrays(0))==ref,"plain actor unchanged")
	ck(Portrait._study_heads.size()<=4,"bounded portrait cache")
	for pair in [["woman","elske"],["man","falk"]]:
		var town=spawn(pair[0],"")
		var npc=spawn(pair[0],pair[1])
		var ordinary=hash(town.rig.head.mesh.surface_get_arrays(0))
		ck(inspect(npc,{},pair[1])!=ordinary,"named head only")
		ck(town.e1_model==null and hash(town.rig.head.mesh.surface_get_arrays(0))==ordinary,"ordinary remains ordinary")
		npc.free()
		town.free()
	old.free()
	twin.free()
	hero.free()
	print("E2 faces checks=",checks," cases=",cases," max_triangles=",peak," failures=",failures)
	quit(1 if failures>0 else 0)
