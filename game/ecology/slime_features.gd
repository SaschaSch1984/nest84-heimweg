extends RefCounted
const F=preload("res://ecology/features.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
static func grow(b,key:String,branch:String)->void:
	var size:float={"hw001":.56,"hw002":.63,"hw003":.72,"hw004":.53,"hw019":.617,"hw024":1.28}[key]
	if key=="hw019":
		for s in [-1,1]:
			_grow(b,"head"+str(s),Vector3(.428*s,.56,.05*s),size,branch,s)
		return
	var pivot:=Y*(.67*size+(.25 if key=="hw002" else 0.))
	if key=="hw004":pivot=Y*1.168
	_grow(b,"mantle" if key=="hw004" else "belly",pivot,size,branch,0)

static func _grow(b,anchor:String,p:Vector3,w:float,branch:String,side:int)->void:
	var c:Array=F.PALETTE[branch]
	b._part("growth"+str(side),p,anchor)
	if branch=="iron":
		# Kalt geschmiedeter Helm mit Stirnplatte, Nieten und Kupferfassung.
		b._form(p,[[.215*w,.924*w,.852*w],[.31*w,.914*w,.857*w],[.58*w,.564*w,.566*w],[.68*w,.23*w,.26*w]],c[1],12)
		b._rod(p+Y*.213*w,p+Y*.292*w,w*.936,w*.938,c[3],12)
		b._gem(p+Vector3(0,.403,-.816)*w,.193*w,.235*w,.103*w,c[2])
		b._gem(p+Vector3(0,.404,-.90)*w,.085*w,.131*w,.043*w,c[4])
		for j in 10:
			var u:=float(j)*TAU/10
			b._egg(p+Vector3(cos(u)*.86,.315,sin(u)*.862)*w,w*.063,w*.064,w*.063,c[2],6)
	if branch=="soul":
		var center:=p+Y*1.32*w
		for j in 18:
			var a:=TAU*j/18.
			var d:=TAU*(j+1)/18.
			b._rod(center+Vector3(cos(a),.16*sin(a),sin(a))*.86*w,center+Vector3(cos(d),.16*sin(d),sin(d))*.86*w,w*.037,w*.039,c[3])
	for s in [-1,1]:
		if side and side!=s:continue
		var v:=X*float(s)
		var root:=p+(v*.75+Y*.204-Z*.09)*w
		match branch:
			"iron":
				b._rod(root,root+v*w*.277,.288*w,.242*w,c[0],8)
				b._rod(root+v*w*.226,root+v*w*.356,.198*w,.148*w,c[2],6)
				b._rod(root+v*w*.30,root+v*w*.414,.109*w,.098*w,c[3],6)
				b._rod(root+Y*w*.13,root+(v*.39+Y*.561)*w,.148*w,.022*w,c[2],5)
			"crystal":
				for j in 3:
					var v0:=root+Vector3(.06*j*s,-.211*j,.03*j)*w
					var end:=v0+(v*(.401+j*.14)+Y*(.710-.19*j))*w
					b._rod(v0,end,.178*w,.149*w,c[1 if j!=1 else 3],5)
					b._rod(end,end+(end-v0)*.39,.149*w,.002*w,c[4],5)
			"moss":
				for j in 4:
					b._leaf(root,root+(v*(.42+.163*j)+Y*(.68-.342*j)+Z*(.25-.18*j))*w,.217*w,c[1+j%2],Vector3(-s*.27,.65,.76))
				for j in 6:
					var u:=j*TAU/6.
					b._egg(root+Vector3(.188*cos(u),.188*sin(u),-.304)*w,w*.137,w*.137,w*.093,Color("fffbe6"),6)
				b._egg(root-Z*.417*w,w*.145,w*.145,w*.093,c[3])
			"honey":
				for j in 3:
					var v0:=root+(v*(.143+.334*(j%2))+Y*(.49-.196*j)-Z*.115*j)*w
					b._rod(v0,v0-Z*.154*w,.229*w,.237*w,c[2],6)
					b._rod(v0-Z*.159*w,v0-Z*.191*w,.168*w,.158*w,c[1],6)
				b._rod(root,root+(v*.136+Y*.97)*w,w*.047,w*.026,c[0])
				b._egg(root+(v*.136+Y*.97)*w,w*.138,w*.127,w*.135,c[4])
			"tide","soul":
				for j in 4:
					var tip:=root+(v*(.87-.138*j)+Y*(.788-.392*j)+Z*.13*j)*w
					var start:=root-Y*.09*j*w
					if branch=="tide":
						b._tri(start,tip,tip-(v*.06+Y*.45)*w,c[2 if j%2==0 else 1])
						b._rod(start,tip,w*.044,w*.009,c[3])
						b._egg(tip,w*.062,w*.061,w*.062,c[4])
					else:
						b._egg(start.lerp(tip,.53),(.213-.02*j)*w,.172*w,.099*w,c[2])
						b._rod(start.lerp(tip,.43),tip,w*.192,0.,c[2 if j%2==0 else 4])
			"salt":
				var arm:=root+(v*.414+Y*.334)*w
				b._rod(root,arm,w*.157,w*.115,c[2])
				for j in 3:
					var tip:=arm+(v*(.382-.243*j)+Y*(.22+.16*j))*w
					b._rod(arm,tip,.097*w,.073*w,c[3 if j!=1 else 2])
					b._egg(tip,.099*w,.115*w,.1*w,c[4])
				for j in 4:b._square(root+(v*.166*j-Y*.22)*w,.217*w,.327*w,.22*w,c[2 if j%2 else 1])
			"frost":
				for j in 4:
					var tip:=root+(v*.192*j+Y*.11*j)*w
					b._rod(tip,tip-Y*(.78-.14*j)*w,.163*w,0.,c[2 if j%2 else 3],5)
					b._rod(tip,tip+(v*.177+Y*(.65-.126*j))*w,.173*w,0.,c[4 if j%2 else 2],5)
			"ember":
				for j in 3:
					var flame:=root+(v*.264*j+Y*(.09-.12*j))*w
					for q in 2:
						var height:float=(1.03-.25*j)*w*(1.-q*.48)
						var r:float=.266*w*(1.-q*.42)
						b._form(flame-Z*q*.172*w,[[-r,.15*r,.22*r],[.1*height,r,r],[.48*height,.53*r,.58*r,.03*w,s*r*.48],[height,0,0,0,-s*r*.23]],c[2+q*2],7)
			"venom":
				for j in 5:
					var v0:=root+(v*(.34+.173*sin(j*2.35))+Y*(.53-.209*j)-Z*.21*cos(j*2.5))*w
					var size:=w*(.117+.081*(1.+cos(j*3.1)))
					b._egg(v0,size,size,size,c[2 if j%2 else 1])
					b._gem(v0-Z*size,size*.37,size*.43,size*.119,c[4])
				b._rod(root,root+(v*.93+Y*.277)*w,.167*w,0.,c[2])
			"storm":
				var line:=[root-Y*.279*w,root+(v*.513+Y*.331)*w,root+(v*.253+Y*.335)*w,root+(v*.878+Y*1.021)*w]
				b._arc(line,.149*w,0.,c[3],5)
				b._arc([root-Z*.34*w,root+(v*.483+Y*.346-Z*.22)*w,root+(v*.329+Y*.346-Z*.22)*w,line[-1]],.063*w,0.,c[4],5)
			"shade":
				var a:=root+(v*.247+Y*.29)*w
				var last:=a-Y*.64*w
				for j in 1+10:
					var t:float=float(j+1)*PI/11
					var tip:=a+(v*sin(t)-Y*cos(t))*.644*w
					b._rod(last,tip,w*(.02+.144*sin(t)),w*(.01+.147*sin(t)),c[2 if j%3 else 3],5)
					last=tip
				b._gem(a-Z*.167*w,w*.133,w*.309,w*.113,c[4])
