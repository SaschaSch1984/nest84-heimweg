extends RefCounted
## Pure CPU work package. All inputs are read-only snapshots and no rendering
## or scene-tree object is touched from WorkerThreadPool.
var cell: Vector2i
var elevation: PackedFloat32Array
var paths: PackedFloat32Array
var forest: Array
var batches: Array = []
var task := -1

func _linear(data:PackedFloat32Array,x:float,z:float) -> float:
	var u := clampf(x*.5+512.,0.,1023.9999)
	var v := clampf(z*.5+512.,0.,1023.9999)
	var gx:=int(u)
	var gz:=int(v)
	var index:=gz*1025+gx
	u-=gx
	v-=gz
	if u+v<=1.:
		return data[index]*(1.-u-v)+data[index+1]*u+data[index+1025]*v
	return data[index+1026]*(u+v-1.)+data[index+1]*(1.-v)+data[index+1025]*(1.-u)

func bake() -> void:
	var r := RandomNumberGenerator.new()
	r.seed=781*cell.x+93017*cell.y+578119
	batches=[[],[],[],[],[],[],[],[],[],[],[]]
	for rec in forest:
		batches[rec[0]].append(rec[1])
	# Shrubs, wind-swept tufts and flower clumps are only populated close to the camera.
	# The last 4 batches are only displayed on High and Ultra. All
	# transforms remain shared across presets and deterministic per cell.
	for i in 443:
		var x := cell.x*32.+r.randf()*32.
		var z := cell.y*32.+r.randf()*32.
		if x> -152. and x< -97. and z> -13. and z<59.:continue
		if absf(x)<58 and absf(z)<60:continue
		if z>17.9 and z<26.2: continue
		if absf(z+3.)<33. and absf(x)<99.:continue
		if absf(x)<32. and z> -82. and z<0.:continue
		if x> -89. and x< -40. and z>26. and z<63.:continue
		if absf(x-112.)<45 and absf(z-157.)<34:
			if Vector2((x-112.)/43.,(z-157.)/32.).length()<1.025:continue
		if x>=265. and z>=34.:
			if Vector2((x-370.)/53.,(z-318.)/44.).length_squared()<1.11:continue
			if Vector2((x-475.)/54.,(z-115.)/52.).length_squared()<1.11:continue
		if Vector2((x-853.)/44.,(z-685.)/57.).length_squared()<1.11:continue
		if absf(z-157)<2.4 and x>60 and x<83:continue
		if _linear(paths,x,z)>.32:continue
		var h:=_linear(elevation,x,z)
		if h>29 and r.randf()>.3:continue
		var species:=4 if i%6>0 else 5
		if i%14==0:species=6
		var scale:=r.randf_range(.66,1.37)
		var heading:=r.randf()*TAU
		var slope:=Vector3(
			_linear(elevation,x-.4,z)-_linear(elevation,x+.4,z),.8,
			_linear(elevation,x,z-.4)-_linear(elevation,x,z+.4)).normalized()
		if i>=185:
			# Meadows crowd the path margins, thickets and ferns gather in
			# hollows. Small stones sit on inclines instead of hovering over
			# one side of the slope.
			var patch:=sin(x*.33+z*.5)+cos(z*.71-x*.2)
			species=7
			if i%10==0 or (slope.y<.85 and i%3==0):
				species=9
				scale*=1.24 if slope.y<.88 else .49
			elif patch<-.7 and h<22.:species=8
			elif patch>.82 and i%4==0:species=10
			else:scale*=1.18
		var rot:=(Basis(Quaternion(Vector3.UP,slope))*Basis(Vector3.UP,heading)).scaled(Vector3.ONE*scale)
		batches[species].append(Transform3D(rot,Vector3(x,h-.026,z)))
