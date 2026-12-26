extends RefCounted
## World metres. The distance is the horizontal survey chainage of the unsmoothed roads.
## World offsets are already applied. Side > 0 follows Vector2.orthogonal().
const LENGTH=15811.255774
const ORTE={"osttor":0.,"rand":196.,"abzweig":228.,"wegehaus":4812.255774,"p04":8911.033574,"markthalle":11724.255774,"kleehagen":15783.255774,"treppe":15788.255774,"wohnung":LENGTH}
# Station, X, Z, half-length of rounded corner. The last point is the upper hook.
const TRACK=[
	[0.,828.,-147.,0.],
	[228.,1056.,-147.,2.],
	[4812.255774,5632.,128.,3.],
	[11276.255774,12096.,128.,4.],
	[11660.255774,12096.,512.,4.],
	[13452.255774,13888.,512.,4.],
	[15463.255774,13888.,-1499.,4.],
	[15783.255774,14208.,-1499.,3.],
	[15802.255774,14208.,-1518.,2.],
	[LENGTH,14199.,-1518.,0.]]
var _parts=[]
var _start=PackedFloat64Array()
var _heights=[]
var _stations=PackedFloat64Array()
func _init(sample_only:bool=false):
	var p=Vector2(TRACK[0][1],TRACK[0][2])
	var d=0.
	for i in range(1,TRACK.size()):
		var h=TRACK[i]
		var point=Vector2(h[1],h[2])
		var incoming=(point-p).normalized()
		var before=point-incoming*h[3]
		_push(d,h[0]-h[3],p,before,Vector2.ZERO)
		d=h[0]+h[3]
		if h[3]>0.:
			var nxt=TRACK[i+1]
			var outgoing=(Vector2(nxt[1],nxt[2])-point).normalized()
			p=point+outgoing*h[3]
			_push(h[0]-h[3],d,before,p,(outgoing-incoming)*h[3])
	if sample_only:return
	_heights=JSON.parse_string(FileAccess.get_file_as_string("res://ost/achse.json"))
	for row in _heights:_stations.append(row[0])

# x(t) = a + b*t + c*t². Straight stretches and rounded corners share their tangent.
func _push(d:float,e:float,a:Vector2,last:Vector2,c:Vector2):
	_start.append(d)
	_parts.append([d,e-d,a,last-a-c,c])
func _at(d:float):
	return _parts[maxi(0,_start.bsearch(d,false)-1)]
func _curve(s,t:float)->Vector2:
	return s[2]+(s[3]+s[4]*t)*t
func length()->float:return LENGTH

func width(d:float)->float:
	var limit=2.
	for i in range(3,8):
		var span=absf(d-TRACK[i][0])
		if span<12.:limit=minf(limit,1.3+.7*smoothstep(4.,12.,span))
	limit=minf(limit,2.-1.50*smoothstep(15789.,15802.,d))
	return limit

func tangent(d:float)->Vector2:
	var s=_at(d)
	var t=clampf((d-s[0])/s[1],0.,1.)
	return (s[3]+s[4]*(2.*t)).normalized()

func xz(d:float,side:float=0.)->Vector2:
	var s=_at(d)
	var p=_curve(s,clampf((d-s[0])/s[1],0.,1.))
	if side==0.:return p
	return p+tangent(d).orthogonal()*clampf(side,-width(d),width(d))

func _y(q,u:float)->float:
	if u==0.:return q[1]
	var near_y=q[4] if u<0. else q[5]
	var weight=2.*absf(u)
	if weight<=1.:return lerpf(q[1],near_y,weight)
	return lerpf(near_y,q[2] if u<0. else q[3],weight-1.)

func pos(d:float,side:float=0.)->Vector3:
	d=clampf(d,0.,LENGTH)
	var p=xz(d,side)
	var i=clampi(_stations.bsearch(d,false)-1,0,_stations.size()-2)
	var a=_heights[i]
	var b=_heights[i+1]
	var u=clampf(side/width(d),-1.,1.) if side!=0. else 0.
	var y=lerpf(_y(a,u),_y(b,u),(d-a[0])/(b[0]-a[0]))
	return Vector3(p.x,y,p.y)

# Project on all short analytic pieces, independent of the number of height samples.
func nearest(q:Vector2)->float:
	var best=INF
	var distance=0.
	for s in _parts:
		var b:Vector2=s[3]
		var c:Vector2=s[4]
		var delta:Vector2=q-s[2]
		var chord=b+c
		var t=clampf(delta.dot(chord)/chord.length_squared(),0.,1.)
		if c!=Vector2.ZERO:
			# Test both end points as well as an interior projection.
			for edge in [0.,1.]:
				var err=delta.distance_squared_to(chord*edge)
				if err<best:
					best=err
					distance=s[0]+s[1]*edge
			for i in 6:
				var v=b+2.*t*c
				var offset=(b+c*t)*t-delta
				var slope=v.length_squared()+2.*c.dot(offset)
				if absf(slope)<.000001:break
				var step=offset.dot(v)/slope
				t=clampf(t-step,0.,1.)
				if absf(step)<.0000001:break
		var err2=delta.distance_squared_to((b+c*t)*t)
		if err2<best:
			best=err2
			distance=s[0]+s[1]*t
	return distance
