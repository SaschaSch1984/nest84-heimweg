extends "res://moped_model.gd"
## Reuse the local vertex-colour mesh builder. The trade cart has its own cache
## keys and no lights or physics bodies. Its crest is the brass compass rose.
const IRON=Color("3a424f")
const OAK=Color("a46232")
const LINE=Color("e5ad55")
const SAIL=Color("f1dcad")
const BLUE=Color("155760")
const COPPER=Color("b56d38")
const RW=.446

func _compass(p,c):
	for j in 8:
		var axis=Basis(Z,PI*j/4.)
		var length=.19 if j%2==0 else .092
		var point=p+axis.y*length
		var middle=p+Z*.019
		var a=p+axis.x*.035
		var b=p-axis.x*.035
		_tri(a,middle,point,c,p-Z)
		_tri(b,middle,point,c.darkened(.24),p-Z)
	rod(p+Z*.013,p+Z*.032,.045,BLUE,10,.03)

func _spokes():
	band(O,.425,.048,.021,IRON,0.,TAU,22,6)
	band(O,.391,.046,.039,OAK,0.,TAU,22,6)
	rod(-X*.121,X*.121,.092,WOOD,12)
	rod(-X*.129,X*.129,.056,LINE,10)
	for i in 12:
		var p=(Y*cos(TAU*i/12)+Z*sin(TAU*i/12))
		rod(p*.08,p*.377,.026,OAK,5,.018)
	done("811spokes")

func _cart():
	box(Y*.579,1.4,.175,2.29,WOOD)
	for d in [-1,1]:
		var f=Vector3(d*.635,0,0)
		rod(Vector3(-.84,RW,.758*d),Vector3(.84,RW,.758*d),.066,IRON,7)
		beam(f+Y*.573+Z*.82,f*.71+Y*1.03-Z*2.85,.072,OAK)
		rod(f*.71+Y*1.03-Z*2.85,Y*1.03-Z*2.57,.026,LEATHER,6)
		for j in 4:
			box(f+Y*(.708+j*.116),.088,.107,2.21,OAK.darkened(.04*j))
		box(f+Y*1.14,.11,.08,2.24,WOOD)
		for x in [-1,0,1]:
			box(f*1.08+Y*.88+Z*x,.066,.526,.086,WOOD)
			rod(f*1.11+Y*1.085+Z*x,f*1.15+Y*1.085+Z*x,.023,LINE,6)
	# Covered basket of trade goods, two lanterns, open back with a woven seal.
	for j in 6:
		var p=Vector3(-.4+.4*(j%3),.832+j/3*.288,.84)
		box(p,.37,.277,.44,OAK.lightened(.11))
		for s in [-1,1]:box(p+X*s*.115,.033,.29,.45,LEATHER)
	for d in [-1,1]:
		var p=Vector3(.593*d,1.376,1.08)
		rod(p-Y*.128,p+Y*.201,.091,IRON,6)
		rod(p-Y*.095,p+Y*.089,.096,Color("ffba3f"),6)
		rod(p+Y*.103,p+Y*.167,.128,IRON,6,.037)
		box(p-Y*.44,.076,.984,.076,WOOD)
	for i in 9:
		var z=-1.121+i*.25
		var tint=BLUE if i in [0,4,8] else SAIL.darkened(.052*(i%2))
		for j in 16:
			var a=Vector3(cos(PI*j/16)*.74,1.143+sin(PI*j/16)*1.063,z)
			var b=Vector3(cos(PI*(j+1)/16)*.74,1.143+sin(PI*(j+1)/16)*1.063,z)
			quad(a,b,b+Z*.25,a+Z*.25,tint,Vector3(0,1.14,z))
			if i in [0,4,8]:rod(a,b,.022,LINE,4)
			if i==8:rod(a+Z*.25,b+Z*.25,.022,LINE,4)
			if i==0:_tri(a,b,Y*1.141+Z*z,tint,Y*1.141)
	box(Vector3(0,1.775,1.133),.54,.742,.025,BLUE)
	for d in [-1,1]:box(Vector3(d*.25,1.776,1.157),.019,.742,.01,LINE)
	_compass(Vector3(0,1.779,1.158),LINE)
	done("811cart")

func build():
	if not cache.has("811cart"):_cart()
	if not cache.has("811spokes"):_spokes()
	_mesh("811cart",O)
	for i in [-1,1]:
		for j in [-1,1]:
			wheels.append(_mesh("811spokes",Vector3(i*.824,RW,j*.758)))

func roll(dist):
	for w in wheels:w.rotation.x=fposmod(-dist/RW,TAU)

func _watch_gear():
	# Polearm anchored directly to the watchman's own right hand.
	var p=Vector3(.056,-.551,-.16)
	var top=p+Y*1.254-Z*.141
	rod(p-Y*.633+Z*.06,top,.025,OAK,7)
	rod(top-Y*.21,top,.032,IRON)
	rod(top-Y*.059,top,.037,LINE)
	rod(top,top+Y*.143,.032,ALU,4,.075)
	rod(top+Y*.143,top+Y*.329,.075,CHROME,4,.001)
	# A gathered, split pennant with gilt hem and a compass point.
	for j in 8:
		var x=j*.035
		var b=top+Vector3(x,-.047+.01*sin(j*.7),.023*sin(j*1.07))
		var e=top+Vector3(x+.035,-.047+.01*sin((j+1)*.7),.023*sin((j+1)*1.07))
		for d in [0,1]:
			var lo=b-Y*(.18*d)
			var hi=e-Y*(.18*d)
			var slope=1. if d==0 else -1.
			quad(lo,hi,hi-Y*.088*slope*minf(1.,(7-j)*.46),lo-Y*.088*slope*minf(1.,(8-j)*.46),BLUE,top+Z)
			rod(lo,hi,.004,LINE,4)
	var seal=top-Y*.139+X*.105
	rod(seal-Z*.041,seal+Z*.041,.053,LINE,4)
	rod(seal-Z*.045,seal+Z*.045,.027,SAIL,4)
	for k in 5:
		var handwrap=p+Y*(.091+k*.025)-Z*.016
		rod(handwrap-Y*.009,handwrap+Y*.006,.032,LEATHER,7)
	done("811lance")
	rod(Y*.282,Y*.309,.241,IRON,20,.228)
	rod(Y*.284,Y*.295,.244,LINE,20,.244)
	rod(Y*.308,Y*.381,.221,ALLOY,20,.205)
	rod(Y*.38,Y*.459,.204,ALLOY,20,.151)
	rod(Y*.456,Y*.501,.154,ALLOY,20,.059)
	rod(Y*.311,Y*.346,.224,BLUE,20,.224)
	rod(Y*.34,Y*.35,.226,LINE,20,.224)
	for i in 12:
		var radial=X*sin(TAU*i/12)+Z*cos(TAU*i/12)
		rod(Y*.321+radial*.215,Y*.321+radial*.23,.007,LINE,6)
		if i%3==0:
			rod(Y*.35+radial*.219,Y*.453+radial*.159,.009,LINE,6)
			rod(Y*.453+radial*.159,Y*.503+radial*.045,.009,LINE,6)
	for d in [-1,1]:
		var brow=X*(.19*d)+Y*.302-Z*.047
		var cheek=brow-Y*.16-X*(.02*d)-Z*.064
		rod(brow,cheek,.046,IRON,7,.037)
		rod(brow-Z*.04,cheek-Z*.03,.007,LINE,6)
		rod(cheek-Y*.014,cheek+Y*.004,.039,LINE,7)
	rod(Y*.493,Y*.542,.064,LINE,10,.042)
	for k in range(-2,3):
		var tassel=Y*(.659-.013*abs(k))+Z*.091+X*(k*.023)
		rod(Y*.529,tassel,.023,BLUE.lightened(.043*(k+2)),7,.037)
		rod(tassel,Y*(.537-.021*abs(k))+Z*.285+X*(k*.02),.037,BLUE,7,.004)
	done("811morion")
	var shield=Vector3(-.159,-.41,-.119)
	rod(shield-X*.034,shield+X*.054,.31,LINE,12)
	rod(shield-X*.041,shield+X*.044,.281,BLUE,12)
	rod(shield-X*.095,shield+X*.044,.047,LINE,10,.111)
	for i in 8:
		var r=Y*cos(TAU*i/8)+Z*sin(TAU*i/8)
		rod(shield-X*.044+r*.07,shield-X*.044+r*.241,.038,LINE,4,.003)
	for i in 16:
		var p2=shield+(Y*cos(TAU*i/16)+Z*sin(TAU*i/16))*.265
		rod(p2-X*.043,p2-X*.057,.011,LINE,6)
	rod(shield-X*.104,shield-X*.092,.025,SAIL,8,.042)
	done("811shield")

func _pack():
	var p=Y*.367+Z*.25
	box(p,.396,.44,.227,WOOD)
	box(p+Y*.104,.407,.162,.245,OAK)
	rod(p+Y*.244-X*.279,p+Y*.244+X*.279,.106,BLUE,10)
	for d in [-1,1]:
		var a=p+X*(d*.125)
		rod(a+Y*.244-X*.022,a+Y*.244+X*.022,.11,LEATHER,10)
		box(a,.04,.43,.251,LEATHER)
		box(a+Z*.13,.057,.044,.022,LINE)
		rod(a+Y*.244-X*.028,a+Y*.244+X*.028,.112,OAK,12)
		box(a+Z*.156-Y*.009,.036,.027,.014,LEATHER)
		box(a+Z*.168-Y*.009,.007,.036,.014,LINE)
		rod(a+Y*.244+X*(d*.15),a+Y*.244+X*(d*.165),.09,SAIL,10)
		rod(a+Y*.244+X*(d*.165),a+Y*.244+X*(d*.171),.041,BLUE,10)
	box(p+Y*.061+Z*.131,.396,.012,.02,LINE)
	rod(p-Y*.097+Z*.11,p-Y*.097+Z*.125,.079,BLUE,8)
	rod(p-Y*.097+Z*.126,p-Y*.097+Z*.129,.058,LINE,4)
	done("811pack")

# Trade agents wear a guild chain with the same mark as their caravan.
func guild_chain(ob):
	if not cache.has("812chain"):
		for d in [-1,1]:
			var shoulder=Vector3(d*.154,.54,-.185)
			var pin=Vector3(0,.378,-.204)
			for i in 8:
				var at=shoulder.lerp(pin,i/8.)-Z*.032*sin(PI*i/8.)
				var end=shoulder.lerp(pin,(i+1)/8.)-Z*.032*sin(PI*(i+1)/8.)
				rod(at,end,.008,SAIL if i%2 else LINE,6)
		var center=Vector3(0,.361,-.213)
		rod(center,center-Z*.015,.062,LINE,12)
		rod(center-Z*.015,center-Z*.019,.052,BLUE,12)
		rod(center-Z*.019,center-Z*.023,.049,LINE,4)
		rod(center-Z*.023,center-Z*.027,.019,SAIL,4)
		done("812chain")
	_attach_kit(ob,"trunk","812chain")

func _attach_kit(ob,limb,tag):
	var obj=MeshInstance3D.new()
	obj.mesh=cache[tag]
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.visibility_range_end=31.
	ob.rig[limb].add_child(obj)

func kit(ob,watch):
	if not cache.has("811lance"):_watch_gear()
	if not cache.has("811pack"):_pack()
	var parts={"head":"811morion","rarm":"811lance","larm":"811shield"} if watch else {"trunk":"811pack"}
	for limb in parts:_attach_kit(ob,limb,parts[limb])
