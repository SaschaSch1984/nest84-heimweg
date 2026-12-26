extends RefCounted
## Reuse the game's batch primitives. The parcel is just one opaque surface.
## Neither the shared builder cache nor the inventories know it exists.
const Batch=preload("res://moped_model.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OAK=Color("ac6939")
const HIDE=Color("55332b")
const CORNER=Color("dfab64")
const BLUE=Color("1e6461")
static var _parcel:ArrayMesh

static func mesh()->ArrayMesh:
	if _parcel!=null:return _parcel
	var b=Batch.new()
	# Three ash boards, dark rebated edges and reinforced brass corners.
	b.box(Vector3.ZERO,.45,.226,.261,HIDE)
	for i in 3:
		b.box(Y*(.077*(i-1)),.459,.072,.272,OAK.lightened(i*.083))
		b.box(Y*.122+Z*(.085*(i-1)),.462,.018,.082,Color("d8a66e").darkened(i*.056))
	for signum in [-1,1]:
		var edge:Vector3=X*(.191*signum)
		b.box(edge,.036,.276,.292,HIDE)
		b.box(edge+Z*.148,.02,.262,.011,OAK)
		for j in [-1,1]:
			b.box(edge+Y*(.109*j),.052,.038,.303,CORNER)
			b.rod(edge+Y*(.109*j)-Z*.15,edge+Y*(.109*j)-Z*.16,.008,HIDE,6)
		# Handles sit centred in both glove sockets.
		var grip:Vector3=X*(.254*signum)
		for j in [-1,1]:
			b.rod(grip+Z*(.07*j),grip*.87+Z*(.07*j),.015,CORNER,6)
		b.rod(grip-Z*.08,grip+Z*.08,.017,HIDE,7)
	# Merchant's teal cord and octagonal customs seal. No faction mark.
	b.box(Vector3.ZERO,.042,.272,.284,BLUE)
	b.rod(-Z*.141,-Z*.153,.056,CORNER,8)
	b.rod(-Z*.153,-Z*.158,.042,BLUE,8)
	b.box(-Z*.158,.028,.028,.008,CORNER,Basis(Z,.25*PI))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=b.pts
	arrays[Mesh.ARRAY_NORMAL]=b.ns
	arrays[Mesh.ARRAY_COLOR]=b.cs
	_parcel=ArrayMesh.new()
	_parcel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.69
	_parcel.surface_set_material(0,mat)
	b.free()
	return _parcel
