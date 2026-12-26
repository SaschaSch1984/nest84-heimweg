extends "res://actors.gd"
## Jointed pact creatures. Geometry is merged by moving piece and cached by
## stable oath ID, so a seven-member group reuses the same mesh data.
const BEASTS=["wolf","hound","cat","boar","stag","fox","bear","drake","dragon","toad","turtle"]
const FLIGHT=["hawk","owl","crow","bat","moth","bee","phoenix","ray"]
const HUMAN=["ghoul","skeleton","guard","knight","archer","spear","lich","mage","wraith","bard","queen","reaper","angel","fairy","demon","imp"]
const FLOAT=["water","air","flame","ice","eye","skull","orb","jelly","sword","shield","angel","fairy","wraith","lich","wyrm"]
const SHADE=["reaper","lich","skeleton","archer","wraith","ghoul","skull"]
const ASPECT={
 "wolf":"486486","fox":"aa4728","hound":"582e37","cat":"af7340","boar":"624737","bear":"82533e","stag":"905e33","dragon":"1d4352","drake":"275462","toad":"538552","turtle":"336246",
 "owl":"79583b","crow":"242336","hawk":"80432b","phoenix":"d04223","bat":"472c4f","bee":"bf7318","moth":"522561","ray":"28759a",
 "mage":"372867","fairy":"3d8d85","bard":"6c2b49","queen":"542359","angel":"9c7d55","imp":"942d26","demon":"792b27","skeleton":"8c7752","ghoul":"5a715a","wraith":"393964","reaper":"372746","lich":"283752","archer":"3e5449","knight":"2d3542","spear":"58462e","guard":"455467",
 "golem":"465675","rock":"675848","tree":"644632","titan":"3a4055","cannon":"594331","ice":"4986bb","water":"2370a1","air":"7299ac","flame":"b3481f","plant":"478644","eye":"512468","skull":"736450","orb":"243e60","jelly":"467090","sword":"415472","shield":"4b3b58","snake":"276149","wyrm":"386470","spider":"45344f","scorpion":"482939"}
static var _cached_oaths=[]
var gait813
var form_id=""
var oath=0
var rank=0
var dead=false
var tiny=false
var airborne=false
var dye:Color
var trim:Color
var charge:Color
var coat:Color
var shade:Color
var white:Color
var star:Color
var height_off=0.
var phase:int=0
var harness:int=0
var affinity:int=0
const AURAS=["ffffff","9c63f9","81f0ff","fd4166","ffbc53","87f5cf","b3a5ff","ffdf83"]
const MANTLES=["ffffff","342650","9bb5ca","762340","463123","66bdba","5a5181","e8dcb9"]
func create(shape:String,id:int,color:Color,tier:int,aura:bool,blob:Mesh,evo:int=0,kit:int=0,art_form:int=0)->void:
	affinity=art_form
	phase=evo
	harness=kit
	if phase:color=Color(AURAS[phase])
	if affinity:
		var tint=Color(preload("res://evolution89.gd").TINT[affinity])
		color=tint.lerp(color,.28 if phase else 0.)
	gait813=preload("res://figures813/formation.gd").new() if blob!=null else null
	form_id=shape
	oath=id
	rank=tier
	dead=(id>=525 or id in [-2,-3] or (id==105 and affinity==4))
	tiny=aura
	kind="pact"
	airborne=shape in FLIGHT or shape in FLOAT
	if mat==null:
		var temp=load("res://actors.gd").new()
		temp.setup("wolf")
		temp.free()
	dye=Color(color,1.)
	charge=Color(dye,.25)
	star=Color(dye.lerp(Color.WHITE,.54),.18)
	coat=Color(ASPECT[shape]).lerp(dye,.18)
	white=Color("dfd0a6").lerp(dye,.16) if dead else Color("f5edd6").lerp(dye,.17)
	if dead and shape not in SHADE:coat=coat.lerp(INK,.32)
	if shape=="wolf" and id==105:coat=Color("6087a7")
	if shape=="fox" and id==119:coat=Color("cedad8")
	if phase:coat=coat.lerp(Color(MANTLES[phase]),.89)
	if affinity:
		if id==105:
			var mantle=Color(["6087a7","932d1b","80b6de","347360","282035"][affinity])
			coat=mantle.lerp(coat,.26 if phase else 0.)
			white=Color(["f5edd6","ffd572","ecfaff","c0ed82","e5d6b2"][affinity])
		else:coat=coat.lerp(dye,.23)
	shade=coat.darkened(.48)
	trim=(Color("bd9752") if not dead else Color("b49772")).lerp(dye,.14)
	if shape in ["golem","knight","guard","cannon","ice","sword"]:trim=SILVER.lerp(dye,.17)
	clock=posmod(id,17)*.293
	size=.95+float(rank)*.075
	if shape in ["wolf","boar","cat","hound"]:size*=.90
	if shape=="fox":size*=.81
	if shape=="stag":size*=.94
	if shape=="dragon":size*=1.24
	if shape=="toad":size*=.82
	if shape=="imp":size*=.72
	if shape=="titan":size*=1.23
	if shape=="fairy":size*=.56
	if shape in ["hawk","crow","bee","moth","bat","owl"]:size*=.83
	if phase:size*=[1.,1.08,1.10,1.13,1.37,1.,1.20,1.25][phase]
	if shape=="wolf" and id==105 and affinity==4:size*=1.12
	if tiny:size*=.38
	if airborne:height_off=2.28 if shape in FLIGHT else (.42 if shape in HUMAN else 1.05)
	if shape=="fairy":height_off=1.04
	if shape=="wyrm":height_off=1.28
	if shape=="phoenix":height_off=2.57
	if tiny:height_off=1.03+posmod(id,3)*.17
	mesh_key="pact/%d/%d/%d/%d/%d"%[oath,phase,harness,tier,int(aura)]
	if affinity:mesh_key+="/a"+str(affinity)
	body=Node3D.new()
	add_child(body)
	rig.base=body
	if stored.has(mesh_key):
		for t in stored[mesh_key]:
			var n:=MeshInstance3D.new()
			rig[t[1]].add_child(n)
			n.position=t[2]
			n.mesh=t[3]
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rig[t[0]]=n
	else:
		while _cached_oaths.size()>=36:stored.erase(_cached_oaths.pop_front())
		_cached_oaths.append(mesh_key)
		stored[mesh_key]=[]
		if shape in BEASTS:_beast()
		elif shape in FLIGHT:_flyer()
		elif shape in HUMAN:_walker()
		elif shape in ["spider","scorpion"]:_carapace()
		elif shape in ["wyrm","snake"]:_coil()
		elif shape in ["tree","golem","rock","titan","cannon","plant"]:_giant()
		else:_wisp()
		if harness>0 or phase>0:_regalia()
		_finish()
	if blob!=null:
		var floor_disc=MeshInstance3D.new()
		floor_disc.mesh=blob
		floor_disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		floor_disc.position.y=.042
		floor_disc.scale=Vector3(1.,1.,1.43 if shape in BEASTS else 1.)*size
		add_child(floor_disc)
	animate(0.,false,0.,.5,1.)

# Soul gear is a separate joint on the same cached mesh skeleton.
func _regalia()->void:
	var beast=form_id in BEASTS
	var humanoid=form_id in HUMAN
	var center:=Y*.12
	if rig.has("head") and not form_id in ["sword","shield"]:
		center=rig.head.position+rig.torso.position+Y*(.20 if humanoid else .105)
	elif form_id in ["golem","titan","tree","cannon","rock"]:center=Y*1.1
	elif form_id in ["snake","wyrm"]:center=Y*.6
	elif form_id in ["scorpion","spider"]:center=Y*.36
	var parent="head" if rig.has("head") else "torso"
	_part("talisman",center,parent)
	var w:float=.266 if humanoid else .178
	var jewel:Color=Color(Color(["777778","ffb247","76bbff","91ffbd","ec9df5"][harness]),.23)
	if harness>0:
		var brow:Vector3=center+Y*(.15 if humanoid else .057)
		if beast or humanoid:
			_form(brow,[[0,w*1.17,w*1.24],[.048,w*1.11,w*1.18]],jewel,11)
			_form(brow,[[-.024,w*1.18,w*1.24],[0,w*1.19,w*1.26]],trim,11)
			_gem(brow-Z*w*1.21,.048,.095,.043,jewel)
		for side in [X,-X]:
			var point:Vector3=brow+side*w*1.14
			if harness==1:
				_rod(point-Z*w*.64,point+side*.079-Z*.20-Y*.16,.048,.004,jewel,5)
			elif harness==2:
				_egg(point-Y*.051,.063,.133,.122,SILVER,9)
				_gem(point-Y*.054-Z*.10,.043,.081,.047,jewel)
			elif harness==3:
				for k in 3:
					var peak:Vector3=point+side*.12+Z*.19+Y*(.24-.074*k)
					_rod(point+Z*(.02*k),peak,.033,.004,jewel,5)
			else:
				_rod(point,point-Y*.153,.014,.014,GOLD,5)
				_gem(point-Y*.156,.036,.075,.036,jewel)
	if phase==0:return
	var anchor:Vector3=center+Y*(.25 if humanoid else .145)
	if phase in [6,7]:
		_crown(anchor,w*.94)
	elif phase in [1,3,4]:
		for side in [X,-X]:_horn(anchor+side*w*.58,side,1.34 if phase==4 else .86)
	elif phase==2:
		for i in 7:
			var root:Vector3=anchor+(i-3)*X*w*.26
			var tip:Vector3=root+Y*(.23-.031*absf(3.-i))+Z*.075+X*((i-3)*.035)
			_rod(root,tip,.04,.004,charge,6)
	if phase in [5,7]:
		var radius:float=.29 if phase==5 else .41
		var halo:Vector3=anchor+Y*(.23 if phase==5 else .39)
		for i in 18:
			var a0:float=TAU*i/18.
			var a1:float=TAU*(i+1)/18.
			var start:Vector3=halo+Vector3(sin(a0),0,cos(a0))*radius
			_rod(start,halo+Vector3(sin(a1),0,cos(a1))*radius,.014,.014,charge,4)
			if i%3==0:_gem(start,.026,.057,.026,star)
	if beast and phase in [1,5,7]:
		var chest:Vector3=rig.torso.position
		_part("plumes",chest,"torso")
		for side in [-X,X]:
			for i in 7:
				var p:Vector3=chest+side*.14+Y*.163+Z*(i*.065-.14)
				var q:Vector3=p+side*(.21+.068*i)+Y*(.52-.072*i)+Z*.33
				_rod(p,q,.076,.002,charge if i%2==0 else white,6)

func _ribbon(p:Vector3,q:Vector3,r:Vector3,left:Vector3,c:Color)->void:
	_quad(p-left,p+left,q+left*.71,q-left*.71,c)
	_tri(q-left*.71,q+left*.71,r,c)
	_quad(q-left*.71,q+left*.71,p+left,p-left,c)
	_tri(r,q+left*.71,q-left*.71,c)

func _crown(p:Vector3,w:float)->void:
	_form(p,[[0.,w,w],[.045,w*1.08,w*1.08]],trim,10)
	for i in 7:
		var side=Vector3(sin(TAU*i/7.),0,-cos(TAU*i/7.))
		var tail=p+side*w+Y*.04
		var point=tail+Y*(.12 if i!=0 else .19)+side*.048
		_rod(tail,point,w*.24,.005,trim,5)
		_gem(point,.019,.036,.019,star if i==0 else charge)
	_gem(p-Z*w*1.08+Y*.055,.037,.058,.022,charge)

func _horn(p:Vector3,side:Vector3,big:=1.)->void:
	var high=p+(side*.117+Y*.131+Z*.038)*big
	var tip=p+(side*.189+Y*.302+Z*.174)*big
	_rod(p,high,.063*big,.046*big,trim)
	_rod(high,tip,.046*big,.002,white)
	_rod(p,p.lerp(high,.36),.071*big,.066*big,shade)
	_rod(high,high.lerp(tip,.14),.049*big,.043*big,charge)

func _antler(p:Vector3,side:Vector3)->void:
	var base=p
	for j in 4:
		var angle=side*(.097 if j<2 else .04)+Vector3(0,.132,.093 if j<2 else -.041)
		var prev=base
		base+=angle
		_rod(prev,base,.041-j*.007,.033-j*.007,trim,7)
		var tine=prev+side*.074+Y*(.125+j*.009)-Z*(.136 if j%2==0 else .073)
		_rod(prev,tine,.025,.002,white,6)
		_gem(tine,.011,.029,.012,charge)
	_rod(base,base+side*.055+Y*.119,.013,.001,charge)

# These crests belong to the moving torso. The separate legion crown or
# harness remains attached to the head, even when both layers are worn.
func _wolf_mantle(ch:Vector3)->void:
	var ember:=Color("ffe07b",.25)
	for side in [X,-X]:
		for i in 5:
			var root:Vector3=ch+Y*(.183-.009*i)+Z*(.058+i*.105)+side*.113
			var height:float=.15+.045*(4-i)
			match affinity:
				1,4:
					var peak:Vector3=root+Y*height+Z*.16+side*(.064+.019*(i%2))
					_rod(root,peak,.082,.002,charge,6)
					_rod(root+side*.045,peak+side*.014-Y*.064,.051,.003,ember if affinity==1 else Color("b895fd",.25),5)
					if affinity==4:
						# Bone ribs curve over the dark coat.
						var apex:Vector3=root+side*.117-Y*.108
						_rod(root,apex,.042,.032,white,7)
						_rod(apex,apex-Y*.161+Z*.063,.032,.011,white,7)
				2:
					var crystal:Vector3=root+side*.036+Y*height*.43+Z*.08
					_rod(root,crystal,.049,.084,charge,5)
					_rod(crystal,root+Y*height+Z*.131+side*.106,.084,.002,star,5)
				3:
					var bud:Vector3=root+side*.086+Y*height*.68+Z*.184
					_rod(root,bud,.042,.005,trim,6)
					_ribbon(root,root.lerp(bud,.54)+side*.045,bud,X*.071,charge if i%2 else white)
					_gem(bud,.031,.048,.036,star)

func _beast()->void:
	var f=form_id
	var bulk=f in ["bear","boar","turtle","toad"]
	var scale_body=1.22 if bulk else (.88 if f in ["stag","cat"] else 1.)
	var h=.70 if not bulk else .62
	if f=="toad":h=.31
	if f=="stag":h=.87
	if f=="turtle":h=.43
	var spine=Y*h
	_part("torso",spine)
	var neck=spine+Vector3(0,.27,-.53)
	if f=="stag":neck=spine+Vector3(0,.55,-.58)
	if f in ["dragon","drake"]:neck=spine+Vector3(0,.57,-.69)
	if f in ["boar","turtle"]:neck.y=h+.06
	if f=="toad":neck=spine+Y*.1-Z*.34
	var ch=spine-Z*.284+Y*.015
	var hip=spine+Z*.31
	if oath==105 and affinity:_wolf_mantle(ch)
	_egg(spine,.211*scale_body,.241*scale_body,.522,coat,12)
	_egg(ch,.235*scale_body,.3*scale_body,.318,coat,11)
	_egg(hip,.213*scale_body,.244*scale_body,.264,coat,11)
	_rod(ch,neck,.251*scale_body,.145,coat,10)
	_rod(ch-Y*.129-Z*.08,neck-Y*.069-Z*.055,.177*scale_body,.119,white,9)
	_rod(neck-Y*.105+Z*.065,neck-Y*.015,.199,.202,shade,10)
	_rod(neck-Y*.056+Z*.029,neck-Y*.031+Z*.01,.207,.21,trim,10)
	_gem(neck-Y*.088-Z*.157,.074,.125,.043,charge)
	# Mounted crest, rib plates and running stripe on the viewer-facing flank.
	for side in [-X,X]:
		for i in 4:
			var start=ch+Y*.17+side*(.167*scale_body)+Z*.106*i
			var end=start-Y*(.153+.015*i)+Z*.114+side*.055
			_rod(start,end,.045,.009,charge if i==1 else shade,6)
		if f=="cat":
			for i in 7:
				var p=hip+side*.172+Z*((i%3)*.061-.073)+Y*(int(i/3)*.074-.041)
				_egg(p,.023,.031,.023,shade,6)
	if f in ["turtle","toad"]:
		_egg(spine+Y*.134,.398,.32,.615,shade,11)
		for j in 8:
			var p=spine+Y*.324+Vector3(sin(j*.7854)*.26,0,cos(j*.7854)*.41)
			_gem(p,.127,.144,.139,coat.lightened(.11))
		_gem(spine+Y*.41,.18,.18,.28,charge)
	elif f in ["wolf","hound","bear","fox"]:
		for side in [-X,X]:
			for i in 5:
				var t=ch+Y*(.29-i*.072)+side*(.14+i*.018)-Z*.084
				_rod(t,t+Z*(.29-i*.021)-Y*(.014+i*.047)+side*.081,.094,.002,shade if i%2==0 else white,7)
		var tip=ch+Y*.321
		for i in 3:
			_rod(tip+Z*.072*i,tip+Z*(.282+.084*i)+Y*(.153-.048*i),.086,.0,shade,6)
			_rod(tip+Z*.076*i+Y*.067,tip+Z*(.26+.082*i)+Y*(.16-.045*i),.024,.0,charge,5)
	elif f in ["boar","drake","dragon"]:
		for i in 7:
			var base=spine+Y*.268+Z*(-.35+i*.113)
			_rod(base,base+Y*(.178-.013*i)+Z*.091,.078,.001,shade if i%2==0 else charge)
	else:
		_rod(ch+Y*.22,hip+Y*.194,.079,.077,shade,7)
		_rod(ch+Y*.278,hip+Y*.241,.033,.024,charge,7)
	_part("head",neck,"torso")
	var p=neck+Y*.077-Z*.042
	var reptile=f in ["dragon","drake"]
	var jaw=.175 if f in ["cat","bear","toad"] else .243
	var w=.218 if bulk else .173
	_egg(p,w,.212 if bulk else .181,.22,coat,12)
	if reptile:
		_rod(p-Z*.084-Y*.021,p-Z*.351-Y*.013,.127,.082,coat,7)
		_rod(p-Z*.084-Y*.103,p-Z*.344-Y*.124,.091,.053,shade,7)
		_rod(p-Z*.111-Y*.074,p-Z*.337-Y*.084,.077,.064,INK,7)
		_rod(p-Z*.146+Y*.103,p-Z*.272+Y*.089,.047,.002,trim,6)
		for side in [X,-X]:
			_gem(p-Z*.329+side*.043+Y*.037,.023,.024,.044,INK)
			_gem(p-Z*.337+side*.039+Y*.036,.013,.024,.028,charge)
			for i in 4:
				var tooth=p-Z*(.162+.057*i)+side*(.097-.009*i)-Y*.051
				_rod(tooth,tooth-Y*(.098 if i==0 else .064),.023,.001,white,5)
				var root=p+side*.13+Y*(.109-.041*i)
				_rod(root,root+side*(.22-.011*i)+Y*(.161-.087*i)+Z*.286,.049,.001,trim if i%2 else coat,6)
				var plate=ch.lerp(neck,i*.196+.10)-Y*.125-Z*.156
				_rod(plate,plate+side*(.145-.016*i)+Z*.083,.069,.029,white if i%2 else trim,7)
	else:
		_egg(p-Y*.057-Z*jaw*.75,w*.64,.098,jaw*.7,white,9)
		_egg(p-Y*.043-Z*jaw*1.38,.078,.047,.049,shade,8)
		_rod(p-Y*.108-Z*.164,p-Y*.106-Z*jaw*1.19,.052,.044,shade)
	for side in [-X,X]:
		var eye=p+side*w*.58+Y*.024-Z*.166
		_egg(eye,.052,.045,.041,INK,7)
		_egg(eye+side*.017-Z*.022,.028,.027,.02,star,7)
		_rod(eye-side*.042+Y*.026,eye+side*.064+Y*.066+Z*.049,.017,.031,shade)
		if oath==105 and affinity==4:
			# Side-swept horns and an ivory cheek guard.
			var horn:Vector3=p+side*.143+Y*.089-Z*.045
			var arc:Vector3=horn+side*.126+Y*.105+Z*.162
			_rod(horn,arc,.076,.056,white,8)
			_rod(arc,arc+Y*.212+Z*.17,.056,.003,shade,7)
			_rod(eye+Y*.107+Z*.024,eye-Y*.111+Z*.014+side*.072,.048,.009,white,6)
			_rod(p+side*.072-Z*.252-Y*.064,p+side*.084-Z*.275-Y*.22,.032,.003,white,6)
		var ear=p+side*w*.74+Y*.114+Z*.042
		if reptile:
			_rod(ear,ear+Y*.23+Z*.31,.094,.006,shade)
		elif f in ["bear","toad","turtle"]:
			_egg(ear,.089,.092,.057,shade,8)
			_egg(ear-Z*.033,.059,.058,.033,charge if f=="toad" else white,8)
		else:
			var tip=ear+side*.111+Y*(.212 if f!="fox" else .287)+Z*.042
			_rod(ear,tip,.092,.002,shade)
			_rod(ear-Z*.049,tip-Z*.024-Y*.062,.042,.001,white)
		if f=="stag":_antler(p+side*.067+Y*.114+Z*.05,side)
		if f in ["dragon","hound","drake"]:_horn(ear,side,1.3)
		if f in ["boar","cat","bear"]:
			var tooth=p-Z*.219+side*.111-Y*.074
			if f=="boar":
				_rod(tooth,tooth+side*.089-Z*.117,.04,.031,white)
				_rod(tooth+side*.089-Z*.117,tooth+side*.157-Z*.124+Y*.133,.033,.001,white)
			else:_rod(tooth,tooth-Y*.161-Z*.035,.036,.002,white)
	if rank>=2 and f not in ["stag","dragon","drake"]:_crown(p+Y*.149,.121)
	_gem(p+Y*.116-Z*.156,.036,.049,.024,charge)
	for i:int in [-1,1]:
		var side=X*i
		for fore in [true,false]:
			var start=(ch if fore else hip)+side*.163*scale_body
			var knee=start-Y*h*.46+Z*(.078 if fore else -.138)
			var elbow=start-Y*h*.72+Z*(.046 if fore else .091)
			var foot=start-Y*(start.y-.098)+Z*(-.04 if fore else .074)
			var width=scale_body*(.77 if f=="stag" else 1.)
			_part(("front" if fore else "rear")+str(i),start)
			_egg(start,.123*width,.174,.152*width,coat)
			_rod(start,knee,.121*width,.068*width,coat,8)
			_rod(knee,elbow,.07*width,.051*width,shade,7)
			_rod(elbow,foot,.058*width,.048*width,shade,7)
			_rod(elbow.lerp(foot,.49),elbow.lerp(foot,.72),.061*width,.066*width,charge,7)
			_egg(foot-Y*.018-Z*.044,.086*width,.076,.121,shade if f=="stag" else white)
			if f not in ["stag","boar"]:
				for toe in [-1,0,1]:
					_rod(foot+X*.039*toe-Z*.093,foot+X*.047*toe-Y*.026-Z*.2,.024,.002,shade)
	if f=="dragon":
		for sign in [-1,1]:_wing(ch+X*.163*sign+Y*.18,sign,1.21,true,"torso")
	_part("trail",hip+Z*.117,"torso")
	var tail=hip+Z*.137
	var amount=9 if oath==119 else 1
	for t in amount:
		var angle=(t-(amount-1)*.5)*.313
		var length=.25 if bulk or f=="stag" else (1.25 if f in ["cat","dragon","drake"] else .84)
		var brush=.038 if f in ["cat","boar"] else (.151 if f=="fox" else .088)
		if f in ["dragon","drake"]:brush=.128
		var delta=Z*length*.53
		if amount>1:delta=Vector3(sin(angle)*.58,.22*(1.-absf(angle))+.14,cos(angle)*.53)
		var knee=tail+delta*.51+Y*.052
		var tip=knee+delta-Y*(.289 if not bulk and amount==1 else -.21)
		var end=tip+delta*.57+Y*(.23 if f in ["fox","cat"] else -.065)
		_rod(tail,knee,brush*.69,brush,coat,7)
		_rod(knee,tip,brush,brush*1.06,shade if f!="fox" else coat,8)
		_rod(tip,tip.lerp(end,.21),brush*1.069,brush*.939,charge,7)
		_rod(tip.lerp(end,.21),end,brush*.95,.003,white,7)

func _wing(root:Vector3,i:int,w:float,leather:bool,parent:String)->void:
	var side=X*i
	_part("wing"+str(i),root,parent)
	var wrist=root+(side*.473+Y*.167-Z*.044)*w
	var tip=wrist+(side*.591+Y*.224+Z*.146)*w
	_rod(root,wrist,.069*w,.046*w,coat,7)
	_rod(wrist,tip,.049*w,.013,trim)
	var prev=root
	for j in 8:
		var t=j/7.
		var q=root.lerp(wrist,t*2.) if t<.5 else wrist.lerp(tip,(t-.5)*2.)
		var p=q+Z*w*(.37+.21*sin(PI*t))+side*(.037+t*.104)*w-Y*w*(.18+.101*sin(PI*t))
		if leather:
			if j>0:
				var elbow=(prev+p)*.5-Z*w*.078
				_quad(wrist,prev,elbow,p,shade)
				_quad(wrist,p,elbow,prev,shade)
			_rod(wrist,p,.013*w,.003,charge if j%3==0 else coat.lightened(.16),5)
			if j==7:
				_tri(wrist,p,tip,coat)
				_tri(wrist,tip,p,coat)
			if j==0:
				_tri(root,p,wrist,coat)
				_tri(root,wrist,p,coat)
		else:
			var point=p+side*w*.045
			var inner=coat.lightened(.24) if j%2==0 else coat
			var color=white if j<3 else shade
			if form_id=="phoenix":color=charge
			_ribbon(q,q.lerp(point,.73),point,side*w*.117,color)
			_ribbon(q+Y*.017,q.lerp(point,.39)+Y*.019,q.lerp(point,.65)+Y*.019,side*w*.113,inner)
			_rod(q+Y*.028,q.lerp(point,.51)+Y*.034,.017*w,.007,charge,5)
		prev=p

func _flyer()->void:
	var f=form_id
	_part("torso",O)
	var big=f=="owl"
	_egg(O,.186 if big else .143,.208 if big else .146,.291,coat,11)
	_egg(-Y*.081-Z*.058,.135,.108,.174,white,9)
	_gem(Y*.105,.086,.093,.149,charge)
	if f=="bee":
		for i in 3:_rod(Z*(.023+.083*i),Z*(.069+.083*i),.144-i*.012,.141-i*.013,INK)
		_rod(Z*.19,Z*.452,.112,.002,INK)
	for sign in [-1,1]:
		var side=X*sign
		if f not in ["moth","bee","ray"]:
			_rod(side*.063-Y*.105,side*.091-Y*.214+Z*.058,.019,.028,trim)
			for j in 3:
				_rod(side*.091-Y*.207+Z*.065,side*(.091+(j-1)*.039)-Y*.239-Z*.051,.023,.002,trim,5)
		else:
			if f!="ray":_rod(side*.055-Z*.24,side*.142-Z*.304+Y*.156,.012,.002,shade,5)
	for i in range(-2,3):
		var length=1.13 if f in ["ray","phoenix"] else .53
		var tip=Z*length+X*i*.113-Y*(.117 if f!="phoenix" else .416)
		var p=Z*.123+X*i*.039
		_rod(p,tip,.049,.013,charge if i%2==0 else shade,6)
		if f=="phoenix":_gem(tip,.048,.077,.045,star)
	var neck=Y*.097-Z*.211
	_part("head",neck,"torso")
	var w=.206 if big else .159
	_egg(neck,w,w,.151,coat,11)
	if f not in ["moth","bee","ray","bat"]:
		_rod(neck-Z*.099,neck-Z*.274-Y*.042,.061,.027,trim,7)
		_rod(neck-Z*.269-Y*.045,neck-Z*.253-Y*.106,.029,.002,shade,7)
	for sign in [-1,1]:
		var side=X*sign
		var eye=neck+side*w*.53-Z*.116+Y*.021
		if big:_egg(eye,.092,.101,.064,white,9)
		_egg(eye-Z*.022,.054,.06,.053,shade)
		_egg(eye-Z*.062,.034,.037,.023,charge)
		_gem(eye-Z*.083,.013,.019,.01,INK)
		var ear=neck+side*.092+Y*.063
		_rod(ear,ear+side*.081+Y*(.199 if f in ["bat","owl"] else .073)+Z*.117,.07,.001,coat)
	if f=="phoenix" or rank==3:_crown(neck+Y*.144,.12)
	for sign in [-1,1]:
		var side=X*sign
		var root=side*.095+Y*.062-Z*.073
		if f in ["moth","bee"]:
			_part("wing"+str(sign),root,"torso")
			for j in 2:
				var end=root+side*(.588-j*.137)+Y*.116+Z*(.469*j-.189)
				_ribbon(root,root.lerp(end,.61),end,Z*.159,charge if j==0 else white)
				var spot=root.lerp(end,.73)
				_egg(spot,.067,.021,.081,shade)
				_gem(spot+Y*.018,.042,.024,.049,star)
		else:_wing(root,sign,1.32 if f in ["ray","phoenix"] else (.66 if f=="bat" else 1.),f in ["bat","ray"],"torso")

func _skull(p:Vector3,w:float)->void:
	var ivory=white.lerp(Color("81785d"),.12)
	_egg(p+Y*.018*w,.179*w,.186*w,.17*w,ivory,11)
	_egg(p-Y*.073*w-Z*.083*w,.136*w,.099*w,.127*w,ivory)
	_square(p-Z*.127*w-Y*.121*w,.183*w,.079*w,.147*w,shade)
	_square(p-Z*.105*w-Y*.171*w,.193*w,.049*w,.132*w,ivory)
	for i in range(-2,3):
		_rod(p+(X*.033*i-Y*.094-Z*.189)*w,p+(X*.033*i-Y*.133-Z*.198)*w,.019*w,.013*w,white,5)
		_rod(p+(X*.032*i-Y*.16-Z*.177)*w,p+(X*.032*i-Y*.135-Z*.187)*w,.017*w,.012*w,ivory,5)
	for dir in [-X,X]:
		var eye=p+(dir*.075-Z*.136+Y*.014)*w
		_egg(eye,.067*w,.064*w,.054*w,INK,9)
		_gem(eye-Z*.045*w,.027*w,.027*w,.015*w,charge)
		_rod(eye-dir*.056*w+Y*.041*w-Z*.023*w,eye+dir*.083*w+Y*.089*w,.023*w,.031*w,white)
		_rod(eye-dir*.021*w-Y*.059*w,eye+dir*.072*w-Y*.073*w+Z*.032*w,.016*w,.025*w,ivory)
	_gem(p-Z*.211*w-Y*.053*w,.027*w,.037*w,.01*w,INK)
	_gem(p+Y*.144*w-Z*.131*w,.019*w,.04*w,.016*w,charge)

func _buckler(hand:Vector3,w:float)->void:
	var p=hand-Z*.139*w
	_rod(p,p-Z*.071*w,.349*w,.346*w,trim,10)
	_rod(p-Z*.072*w,p-Z*.099*w,.31*w,.313*w,shade,10)
	_rod(p-Z*.101*w,p-Z*.112*w,.234*w,.232*w,coat,10)
	_gem(p-Z*.127*w,.072*w,.213*w,.043*w,charge)
	for i in 8:
		var v=(X*cos(i*PI*.25)+Y*sin(i*PI*.25))*w
		_rod(p+v*.262-Z*.11*w,p+v*.286-Z*.103*w,.014*w,.028*w,trim)
		_gem(p+v*.17-Z*.124*w,.012*w,.018*w,.014*w,white)

func _sabre(hand:Vector3,w:float)->void:
	var axis=Vector3(.171,.782,-.601).normalized()
	var cross_axis=Vector3(.032,.64,.768).normalized()
	var guard=hand+axis*.165*w
	var tip=guard+axis*.741*w
	_rod(hand-axis*.12*w,guard,.024*w,.024*w,LEATHER)
	_gem(hand-axis*.133*w,.039*w,.054*w,.039*w,charge)
	_rod(guard-cross_axis*.151*w,guard+cross_axis*.151*w,.023*w,.023*w,trim,5)
	var edge=white if dead else SILVER
	for side in [cross_axis,-cross_axis]:
		var hilt=guard+side*.056*w
		var point=guard.lerp(tip,.77)+side*.039*w
		_quad(guard+X*.014*w,hilt,point,tip,edge)
		_quad(tip,point,hilt,guard-X*.014*w,edge)
		_rod(guard+side*.05*w,point,.007*w,.004*w,charge)
	_rod(guard,guard.lerp(tip,.83),.016*w,.009*w,charge,5)

func _armament(hand:Vector3,side:Vector3)->void:
	var f=form_id
	if side.x<0:
		if f in ["knight","guard","skeleton","imp"]:_buckler(hand,1. if f!="guard" else 1.21)
		elif f in ["mage","lich","wraith","angel","demon"]:
			_gem(hand-Y*.01,.092,.146,.094,charge)
			for i in 3:
				var v=X*cos(TAU*i/3.)+Z*sin(TAU*i/3.)
				_gem(hand+v*.117+Y*.073,.027,.063,.029,star)
		elif f=="archer":
			for v in [-Y,Y]:
				var elbow=hand+v*.343-Z*.084
				var tip=hand+v*.541+Z*.122
				_rod(hand,elbow,.026,.031,trim)
				_rod(elbow,tip,.032,.012,white)
				_rod(tip,hand+Z*.119,.005,.005,charge,4)
		elif f=="bard":
			_egg(hand,.168,.228,.071,trim,10)
			_egg(hand-Z*.037,.151,.208,.052,coat,10)
			_egg(hand-Z*.082+Y*.041,.061,.061,.012,shade)
			_rod(hand,hand+Y*.604-X*.101,.044,.026,trim)
			for i in [-1,0,1]:
				_rod(hand+X*.026*i-Z*.091,hand+Y*.58+X*(.012*i-.095)-Z*.026,.005,.004,star)
		return
	if f in ["knight","guard","skeleton","angel","imp","demon","wraith"]:
		_sabre(hand,1.03 if f!="demon" else 1.33)
	elif f in ["archer","ghoul","bard"]:return
	else:
		var axis=(Y-Z*.112+X*.039).normalized()
		var end=hand+axis*.895
		_rod(hand-axis*.713,end,.029,.026,shade)
		for height in [-.623,.168,.677,.781]:
			_rod(hand+axis*height,hand+axis*(height+.044),.037,.038,trim)
		if f=="spear":
			_rod(end-Y*.04,end+Y*.317,.059,.002,SILVER)
			_rod(end-Z*.039,end+Y*.273-Z*.019,.014,.003,charge)
			_ribbon(end-Y*.079,end+Z*.178-Y*.109,end+Z*.31-Y*.219,Y*.051,coat)
		elif f=="reaper":
			_rod(end+X*.123,end-X*.211+Y*.095,.026,.059,trim)
			_rod(end-X*.211+Y*.095,end-X*.517-Y*.037,.059,.032,SILVER)
			_rod(end-X*.517-Y*.037,end-X*.842-Y*.327,.032,.003,charge)
			_gem(end,.073,.083,.061,charge)
		else:
			_gem(end+Y*.091,.071,.164,.071,charge)
			for v in [X,-X]:
				_rod(end-Y*.121,end+v*.119+Y*.021,.017,.024,trim)
				_rod(end+v*.119+Y*.021,end+v*.093+Y*.203,.02,.004,white)

func _walker()->void:
	var f=form_id
	var armor=f in ["guard","knight","spear","demon","angel"]
	var bony=f in ["skeleton","lich","archer","reaper"] or (dead and f in ["knight","guard","spear","mage","queen"])
	var cloaked=f in ["lich","reaper","mage","wraith","angel","queen","bard","fairy"]
	var phantom=f in ["wraith","lich","reaper"]
	var waist=Y*.813
	var neck=Y*1.418
	var shoulder=Y*1.304
	var rib=Y*1.179
	var skin=white if bony else (shade if phantom else coat if f in ["imp","demon","ghoul"] else Color("cda888"))
	var radius=.229 if not armor else .275
	_part("torso",waist)
	_rod(waist,neck+Y*.102,.057,.061,skin)
	if bony:
		_egg(waist,.19,.107,.099,skin)
		_rod(shoulder-X*.243,shoulder+X*.243,.049,.043,skin)
		for i in 5:
			var r=.141+i*.015
			var y=1.02+i*.061
			_form(O,[[y,r,.138],[y+.021,r+.012,.144]],skin,10)
		_rod(Y*1.02-Z*.146,Y*1.283-Z*.138,.021,.036,white)
		_gem(Y*1.244-Z*.157,.041,.067,.017,charge)
	else:
		_form(waist,[[0,.203,.155],[.213,.147,.122],[.436,radius,.16],[.554,.207,.142],[.6,.125,.11]],coat,11)
	if armor:
		_form(waist,[[.114,.204,.156],[.251,.199,.171],[.411,.281,.206],[.535,.236,.194],[.589,.137,.141]],shade,12)
		for i in 3:
			var y=.145+.069*i
			_form(waist,[[y,.215+i*.017,.173+i*.015],[y+.04,.203+i*.021,.174+i*.013]],trim if i==0 else coat.lightened(.162),12)
		for side in [X,-X]:
			_rod(shoulder+side*.19-Z*.127,rib-Z*.215,.021,.04,trim)
		_gem(rib-Z*.224,.081,.133,.037,charge)
	if cloaked:
		var base=.044 if not phantom else .293
		_form(O,[[base,.327,.278,.057],[.349,.32,.294,.033],[.767,.241,.179],[.922,.183,.141],[1.21,.246,.18],[1.38,.254,.163]],coat,11)
		_form(O,[[base,.342,.295,.052],[base+.042,.338,.29,.051]],trim,11)
		for side in [X,-X]:
			_rod(Y*base-Z*.222+side*.167,waist-Z*.154+side*.062,.02,.011,trim)
			_rod(neck-Y*.059+side*.184-Z*.117,Y*1.02-Z*.172,.024,.016,trim)
		_gem(rib-Z*.181,.061,.099,.034,charge)
	if f in ["knight","lich","queen","archer","reaper","mage","spear","guard","skeleton"]:
		var hem=.197 if f!="skeleton" else .630
		var back=shoulder+Z*.121
		_quad(back-X*.223,back+X*.223,Y*hem+X*.313+Z*.352,Y*hem-X*.313+Z*.352,coat)
		_quad(back+X*.223,back-X*.223,Y*hem-X*.313+Z*.352,Y*hem+X*.313+Z*.352,shade)
		for side in [X,-X]:
			_rod(back+side*.216,Y*hem+side*.303+Z*.352,.013,.024,trim)
			_rod(Y*1.203+Z*.17+side*.096,Y*1.044+Z*.213,.017,.021,trim)
		_gem(Y*1.089+Z*.213,.046,.091,.031,charge)
	if f=="archer":
		var quiver=Y*1.428+X*.278+Z*.19
		_rod(waist-X*.082+Z*.26,quiver,.088,.106,LEATHER)
		for j in 4:
			var v=quiver+X*((j-2)*.036)
			_rod(v,v+Y*.213+X*.084,.008,.01,trim,4)
			_gem(v+Y*.212+X*.077,.026,.059,.026,charge)
	_form(waist,[[.016,.226,.183],[.111,.218,.173]],LEATHER,10)
	_gem(waist+Y*.061-Z*.18,.067,.062,.025,trim)
	_part("head",neck,"torso")
	var p=neck+Y*.172
	if bony:_skull(p,1.07)
	else:
		_egg(p,.171,.218,.169,skin,11)
		for side in [-X,X]:
			var e=p+side*.074-Z*.143
			_egg(e,.055,.041,.027,shade)
			_egg(e-Z*.019,.027,.022,.021,star,6)
			_rod(e-side*.031+Y*.031,e+side*.078+Y*.063+Z*.031,.016,.024,INK)
			if f in ["demon","fairy","imp","ghoul"]:
				_rod(p+side*.123,p+side*.341+Y*.121+Z*.059,.072,.003,skin)
			if f in ["demon","imp","ghoul"]:
				_rod(p+side*.062-Y*.133-Z*.113,p+side*.07-Y*.058-Z*.174,.021,.003,white)
			if f in ["fairy","angel","queen","bard","mage"]:
				_rod(p+side*.134+Y*.07,p+side*.194-Y*.241+Z*.092,.082,.022,trim)
				_gem(p+side*.177-Y*.171,.021,.068,.015,charge)
		_rod(p-Y*.099-Z*.132-X*.041,p-Y*.099-Z*.132+X*.041,.009,.009,shade,5)
		_egg(p+Y*.147+Z*.025,.195,.112,.166,shade,10)
	if armor:
		_form(p,[[.046,.208,.209],[.144,.184,.198],[.228,.134,.15],[.256,.064,.073]],shade,11)
		_form(p,[[.058,.222,.212],[.097,.219,.209]],trim,11)
		for side in [-X,X]:
			_rod(p+side*.177+Y*.091,p+side*.16-Y*.151-Z*.084,.064,.032,coat)
			if f=="demon":_horn(p+side*.141+Y*.116,side,1.54)
		_gem(p+Y*.107-Z*.21,.046,.071,.021,charge)
		if f=="knight":
			_rod(p+Y*.229,p+Y*.38+Z*.116,.065,.114,charge)
			_rod(p+Y*.38+Z*.116,p+Y*.164+Z*.431,.11,.015,coat)
	if f in ["reaper","wraith","mage","archer","lich"]:
		_form(p,[[-.18,.249,.174,.149],[.014,.224,.165,.153],[.169,.223,.171,.084],[.264,.162,.188],[.321,.051,.041,.115]],coat,11)
		for side in [-X,X]:
			_rod(p+side*.216-Y*.172,p+side*.194+Y*.139-Z*.101,.064,.067,coat)
			_rod(p+side*.194+Y*.139-Z*.101,p+Y*.276-Z*.141,.066,.059,coat)
			_rod(p+side*.196+Y*.152-Z*.153,p+Y*.276-Z*.198,.014,.027,trim)
		if f=="mage":_rod(p+Y*.269,p+Y*.507+Z*.17,.187,.014,shade)
	if f in ["lich","queen"] or rank==3:_crown(p+Y*(.266 if f=="lich" else .207),.185)
	if f=="imp":
		for side in [X,-X]:_horn(p+side*.084+Y*.163,side,.88)
	if f=="angel":
		for i in 12:
			var a0=Vector3(cos(i*TAU/12),0,sin(i*TAU/12))
			var a1=Vector3(cos((i+1)*TAU/12),0,sin((i+1)*TAU/12))
			_rod(p+Y*.38+a0*.254,p+Y*.38+a1*.254,.017,.017,charge)
	for i in [-1,1]:
		var side=X*i
		var arm=shoulder+side*(radius+.032)
		var elbow=arm+side*.041-Y*.267+Z*.034
		var hand=elbow+side*.03-Y*.218-Z*.214
		var width=.042 if bony and not armor else .075
		_part("arm"+str(i),arm,"torso")
		_rod(arm,elbow,width*1.27,width,skin if bony else coat)
		_egg(elbow,width*1.22,width*1.21,width*1.24,skin)
		if bony and not armor:
			for j in [-1,1]:_rod(elbow+X*.019*j,hand+X*.021*j,.021,.026,skin)
		else:
			_rod(elbow,hand,width,width*.92,coat,8)
			_rod(elbow.lerp(hand,.14),elbow.lerp(hand,.83),.084,.078,shade)
			_rod(elbow.lerp(hand,.73),elbow.lerp(hand,.88),.083,.084,trim)
		if armor or cloaked:
			_egg(arm,.144,.139,.163,shade)
			_form(arm,[[-.056,.158,.173],[.011,.169,.175]],trim,9)
			_gem(arm+side*.149,.051,.11,.072,charge)
		_egg(hand,.078,.073,.081,skin)
		_armament(hand,side)
		if not cloaked:
			var hip=waist+side*.124
			var knee=Y*.438+side*.148-Z*.041
			var foot=Y*.106+side*.153
			_part("leg"+str(i),hip)
			_rod(hip,knee,width*1.28,width,skin if bony else coat)
			_egg(knee,width*1.36,width*1.4,width*1.44,skin)
			_part("shin"+str(i),knee,"leg"+str(i))
			if bony and not armor:
				for j in [-1,1]:_rod(knee+side*.02*j,foot+side*.021*j,.023,.023,skin)
			else:
				_rod(knee,foot,width*1.41,width*.91,shade,7)
				_rod(knee.lerp(foot,.12),knee.lerp(foot,.21),.117,.106,trim)
			_egg(foot-Y*.021-Z*.057,.091,.079,.151,shade if armor else skin,8)
		if f in ["angel","fairy","demon"]:
			_wing(shoulder+side*.118+Z*.106,i,1.11,f=="demon","torso")

func _carapace()->void:
	var scorpion=form_id=="scorpion"
	var p=Y*.391
	_part("torso",p)
	_egg(p+Z*.187,.326,.334,.416,shade,11)
	_egg(p-Z*.215,.246,.21,.301,coat)
	for i in 4:
		var r=.317-.02*i
		_rod(p+Z*(.141+i*.085),p+Z*(.173+i*.085),r,r-.01,charge if i%2==0 else trim,10)
	for side in [X,-X]:
		for i in 3:
			var eye=p-Z*(.475-i*.024)+side*(.061+i*.047)+Y*(.032+i*.037)
			_egg(eye,.046,.048,.045,INK)
			_egg(eye-Z*.019,.035,.038,.033,charge)
		var jaw=p-Z*.422+side*.117-Y*.053
		_rod(jaw,jaw+side*.024-Z*.169,.061,.036,trim,6)
		_rod(jaw+side*.024-Z*.169,jaw-side*.046-Z*.203-Y*.12,.036,.003,white,6)
		if scorpion:
			var claw=p+side*.521-Z*.49
			_rod(p-Z*.212,claw,.081,.083,coat)
			_egg(claw,.141,.129,.19,shade)
			for i in [-1,1]:
				_rod(claw+side*.067*i,claw+side*.133*i-Z*.181,.081,.06,trim)
				_rod(claw+side*.133*i-Z*.181,claw+side*.054*i-Z*.308,.06,.003,charge)
	for i in [-1,1]:
		var side=X*i
		for j in 4:
			var hip=p+side*.14+Z*(j*.116-.229)
			var knee=hip+side*(.343+.037*(j%2))+Y*(.204+.051*(j%2))+Z*(j-1.5)*.117
			var foot=knee+side*.149+Z*(j-1.5)*.137
			foot.y=.016
			_part("crab"+str(i)+"_"+str(j),hip)
			_rod(hip,knee,.056,.041,coat)
			_egg(knee,.067,.067,.067,charge,6)
			_rod(knee,foot,.067,.004,shade)
	if scorpion:
		_part("trail",p+Z*.412,"torso")
		var base=p+Z*.439
		for i in 7:
			var q=p+Z*(.43+.377*sin(.433*(i+1)))+Y*(.012+.124*i)
			_rod(base,q,.106-.007*i,.099-.007*i,coat)
			_egg(q,.095-i*.005,.094-i*.005,.094-i*.005,trim,7)
			base=q
		_rod(base,base-Z*.2-Y*.163,.071,.002,charge)

func _coil()->void:
	var w=form_id=="wyrm"
	var p=Vector3(0,.15 if w else .82,-.343)
	_part("torso",p)
	_egg(p,.187,.17,.221,coat)
	for i in 10:
		var q=Vector3(0,0,(i+1)*.178)
		if w:q+=Y*(sin(i*.67)*.147-.093)
		else:
			var turn=maxf(0.,(i-3)*.91)
			q=Vector3(.34*sin(turn),maxf(-.73,-.215*(i+1)),.277+.317*cos(turn))
		var radius=.143-i*.009
		var point=p+q
		var prev=rig["coil"+str(i-1)].position if i>0 else p
		_part("coil"+str(i),point)
		_rod(prev,point,radius+.014,radius,shade)
		_egg(point,radius*1.14,radius*1.09,radius*1.18,coat)
		_rod(point+Y*radius*.84,point+Y*(radius+.097)+Z*.113,.044,.001,charge)
		if w and i in [1,3]:
			for side in [-X,X]:_rod(point+side*.075,point+side*.351-Y*.167+Z*.166,.072,.012,trim)
	_part("head",p,"torso")
	var face=p-Z*.177
	_egg(face,.21,.158,.268,coat,10)
	_egg(face-Y*.048-Z*.204,.153,.102,.136,white,8)
	for side in [X,-X]:
		if w:_horn(face+side*.114+Y*.072,side,1.31)
		else:_egg(p+side*.164-Y*.058,.151,.277,.072,shade)
		var e=face+side*.127-Z*.167+Y*.044
		_egg(e,.062,.047,.061,shade)
		_egg(e-Z*.034,.04,.031,.047,charge)
		_rod(face+side*.077-Z*.257-Y*.096,face+side*.068-Z*.239-Y*.207,.028,.002,white)
		_rod(e+Y*.046-side*.057,e+Y*.091+side*.046+Z*.043,.033,.026,trim)
	_gem(face+Y*.131-Z*.119,.047,.094,.048,charge)
	if rank>=2:_crown(face+Y*.124,.129)

func _giant()->void:
	var f=form_id
	var center=Y*.947
	if f=="plant":
		_part("torso",O)
		_rod(O,Y*.852,.141,.079,shade,7)
		_rod(Y*.587,Y*.796,.107,.116,trim,8)
		for j in 6:
			var v=Vector3(cos(j*PI/3),0,sin(j*PI/3))
			var base=Y*(.12+(j%3)*.125)
			_ribbon(base,base+v*.214+Y*.086,base+v*.447+Y*.214,v.cross(Y)*.131,coat)
		_part("head",Y*.759,"torso")
		_egg(center,.195,.211,.195,shade,11)
		for j in 10:
			var v=Vector3(cos(j*PI/5),0,sin(j*PI/5))
			var base=center-Y*.124
			_ribbon(base,base+v*.248+Y*.117,base+v*.35+Y*(.249+.096*(j%2)),v.cross(Y)*.124,dye if j%2==0 else coat.lightened(.23))
		_gem(center+Y*.224,.134,.199,.134,charge)
		return
	if f=="cannon":
		_part("torso",Y*.57)
		_square(Y*.383,.777,.219,.753,shade)
		_square(Y*.537,.623,.173,.533,trim)
		for side in [X,-X]:
			for offset in [-1,1]:
				var wheel=Y*.271+side*.409+Z*.226*offset
				_rod(wheel-side*.084,wheel+side*.084,.264,.264,coat,10)
				_rod(wheel+side*.088,wheel+side*.107,.189,.19,trim,10)
				_gem(wheel+side*.11,.069,.151,.132,charge)
		_part("head",Y*.627,"torso")
		var butt=Y*.779+Z*.389
		var muzzle=Y*.941-Z*.691
		_rod(butt,muzzle,.208,.186,shade,11)
		for i in 4:_rod(butt.lerp(muzzle,i*.295),butt.lerp(muzzle,i*.295+.057),.218,.218,trim,11)
		_rod(muzzle,muzzle-Z*.03,.177,.177,INK,9)
		_rod(muzzle-Z*.032,muzzle-Z*.04,.096,.096,charge,9)
		_gem(butt+Y*.16,.081,.161,.081,charge)
		return
	var wood=f=="tree"
	var heavy=f in ["golem","titan"]
	_part("torso",center)
	_form(center,[[-.298,.241,.179],[-.117,.341,.247],[.217,.39,.286],[.457,.522,.299],[.601,.343,.266]],coat,10)
	_form(center,[[-.186,.322,.239],[-.117,.394,.284],[-.031,.361,.271]],shade,10)
	_form(center,[[-.137,.403,.291],[-.097,.41,.298]],trim,10)
	for side in [X,-X]:
		_rod(center+Y*.447+side*.348-Z*.17,center+Y*.132-Z*.282,.068,.051,trim)
		_rod(center+Y*.461+side*.313+Z*.181,center+Y*.198+Z*.289,.051,.035,trim)
	_gem(center+Y*.271-Z*.287,.136,.248,.111,charge)
	_gem(center+Y*.281+Z*.278,.105,.173,.077,charge)
	_part("head",center+Y*.472,"torso")
	var p=center+Y*.67-Z*.069
	_egg(p,.248,.238,.222,shade,10)
	for side in [X,-X]:
		var e=p+side*.082-Z*.216
		_gem(e,.069,.028,.031,charge)
		_rod(e+Y*.034-side*.055,e+side*.124+Y*.093+Z*.084,.031,.049,trim)
		if wood:
			_antler(p+side*.095+Y*.084,side)
			for j in 4:
				var pos=p+side*(.128+.069*j)+Y*(.24+.074*(j%2))+Z*(.184*j-.207)
				_egg(pos,.226,.188,.217,Color("3a7637").lerp(dye,.12+j*.084),8)
				_gem(pos-Y*.156,.036,.081,.039,charge)
		if f=="titan":_horn(p+side*.166+Y*.087,side,1.4)
	if heavy:_crown(p+Y*.161,.216)
	for i in [-1,1]:
		var side=X*i
		var joint=center+side*.469+Y*.381
		var elbow=joint+side*.127-Y*.381
		var fist=elbow-Z*.15-Y*.261
		_part("arm"+str(i),joint,"torso")
		_rod(joint,elbow,.132,.102,shade)
		_egg(joint,.226,.218,.221,coat.lightened(.03),8)
		_rod(joint+side*.048+Y*.128,joint+side*.24+Y*.314,.109,.002,trim,7)
		_rod(elbow,fist,.151,.16,coat)
		_rod(elbow.lerp(fist,.14),elbow.lerp(fist,.27),.163,.169,charge,8)
		_rod(elbow.lerp(fist,.71),elbow.lerp(fist,.88),.17,.169,trim,8)
		_egg(fist,.204,.188,.199,shade,8)
		for toe in [-1,0,1]:
			_rod(fist+side*.084*toe-Y*.059,fist+side*.09*toe-Y*.156-Z*.126,.048,.036,coat)
		var start=Y*.768+side*.186
		var knee=Y*.433+side*.244-Z*.051
		var toe=Y*.127+side*.248
		_part("leg"+str(i),start)
		_rod(start,knee,.127,.144,shade)
		_egg(knee,.171,.143,.162,trim)
		_rod(knee,toe,.14,.164,coat)
		_rod(knee.lerp(toe,.184),knee.lerp(toe,.31),.157,.159,charge,7)
		_egg(toe-Z*.051,.194,.134,.27,shade)
		if wood:_rod(toe,toe+side*.232-Z*.218-Y*.111,.107,.013,coat)

func _wisp()->void:
	var f=form_id
	_part("torso",O)
	if f=="shield":_buckler(Z*.146,1.391)
	elif f=="sword":_sabre(-Y*.387+Z*.252,1.45)
	elif f=="skull":_skull(O,1.64)
	elif f=="eye":
		_egg(O,.327,.327,.287,white,12)
		_egg(-Z*.211,.216,.216,.111,dye,10)
		_gem(-Z*.332,.048,.177,.019,INK)
		_gem(-Z*.351+X*.027+Y*.051,.028,.046,.015,star)
		for dir in [X,-X]:_horn(dir*.184+Y*.177,dir,1.3)
	elif f=="jelly":
		_form(O,[[0,.312,.31],[.091,.34,.34],[.236,.209,.211],[.311,.038,.036]],coat,11)
		_form(O,[[0,.333,.33],[.048,.347,.342]],charge,11)
		for i in 8:
			var v=Vector3(sin(i*PI*.25),0,cos(i*PI*.25))
			var high=v*.172
			var low=v*.091-Y*(.46+.085*(i%3))
			_rod(high,low,.021,.014,white,5)
			_gem(low,.027,.077,.027,charge)
	else:
		_gem(O,.229,.421,.226,charge)
		_gem(O,.175,.479,.173,star)
		for j in 8:
			var side=Vector3(cos(PI*.25*j),0,sin(PI*.25*j))
			var p=side*.178-Y*.125
			var tint=shade if j%2==0 else coat
			if f=="ice":
				_rod(p-Y*.196,p+side*.187+Y*(.18+(j%3)*.092),.099,.003,white,5)
			elif f=="flame":
				_rod(p,p+side*.086+Y*(.389+.168*(j%2)),.114,.002,tint,6)
			elif f in ["water","air"]:
				_gem(side*.211+Y*((j%3)*.175-.165),.095,.133,.094,tint)
			else:_rod(p,p+side*.176+Y*(.27 if j%2 else -.139),.068,.011,trim)
	if rank>=2:_crown(Y*.429,.213)
	_part("satellites",O,"torso")
	for j in 6:
		var axis=Vector3(cos(TAU*j/6),0,sin(TAU*j/6))
		var p=axis*.426+Y*(-.13 if j%2 else .126)
		_gem(p,.048,.097,.046,star if j%2 else charge)
		_rod(p,p+axis.cross(Y)*.099,.016,.001,trim,5)

func attack_height()->float:
	if tiny or (form_id in FLIGHT):return height_off
	if form_id in FLOAT and form_id not in HUMAN:return height_off
	if form_id in HUMAN:return height_off+1.12*size
	if form_id in ["stag","dragon","drake"]:return 1.21*size
	if form_id in ["toad","turtle","snake","spider","scorpion"]:return .49*size
	if form_id in ["golem","titan","tree"]:return 1.4*size
	return .88*size

func animate(dt:float,moved:bool,attack:float,age:float,life:float)->void:
	clock+=dt
	if gait813!=null and dt>0.:gait813.apply(self,dt,form_id in BEASTS)
	else:
		pace=move_toward(pace,1. if moved else 0.,dt*7.)
		step+=dt*(14.7 if form_id in BEASTS else 11.5)*pace
	var beat=sin(clock*2.88)
	var fly=sin(clock*9.74+step*.28)
	var walk=sin(step)*pace
	var hit=sin(attack*PI)
	var grow=smoothstep(.0,.27,age)*smoothstep(.0,.31,life)
	var leap=absf(walk)*.043+hit*.082
	var sc=Vector3.ONE*size*maxf(.015,grow)
	body.scale=sc
	body.position=Vector3(0,height_off+(.091*beat+fly*.022 if airborne or tiny else leap),-.142*hit)
	body.rotation.z=beat*.039 if airborne or tiny else 0.
	body.rotation.x=-.105*hit+.037*walk
	if rig.has("head"):
		rig.head.rotation.y=sin(clock*1.23)*.137*(1.-pace)
		rig.head.rotation.x=beat*.044-.356*hit+absf(walk)*.077
	if rig.has("trail"):
		rig.trail.rotation.y=sin(clock*3.13)*(.286+.137*pace)
		rig.trail.rotation.x=.066*beat+.073*hit
	if rig.has("plumes"):rig.plumes.rotation.x=sin(clock*3.1)*.117
	if rig.has("satellites"):
		rig.satellites.rotation.y=clock*2.7
		rig.satellites.rotation.x=sin(clock*2.23)*.225
	for i:int in [-1,1]:
		var side=str(i)
		if rig.has("front"+side):
			rig["front"+side].rotation.x=walk*i*.481+hit*.416
			rig["rear"+side].rotation.x=-walk*i*.459
		if rig.has("leg"+side):
			rig["leg"+side].rotation.x=walk*i*.56
			if rig.has("shin"+side):
				rig["shin"+side].rotation.x=-maxf(0.,cos(step)*i)*.643*pace
		if rig.has("arm"+side):
			var limb=rig["arm"+side]
			limb.rotation.x=-walk*i*.471+hit*(1.44 if i==1 else .466)
			limb.rotation.y=sin(attack*TAU)*.708 if i==1 else 0.
		if rig.has("wing"+side):
			var angle=fly*.586 if form_id in FLIGHT else sin(clock*4.44)*.304
			if form_id=="dragon":angle+=.52
			rig["wing"+side].rotation.z=i*(angle+.311*hit)
			rig["wing"+side].rotation.y=i*(.17+.304*pace)
		if form_id in ["spider","scorpion"]:
			for j in 4:
				var leg=rig["crab"+side+"_"+str(j)]
				leg.rotation.y=sin(step+j*PI)*pace*.39
				leg.rotation.z=i*maxf(0.,cos(step+j*PI)*pace*i)*.306
	if form_id in ["snake","wyrm"]:
		for i in 10:
			var joint=rig["coil"+str(i)]
			joint.position.x=sin(clock*3.9-i*.49)*(.04+.014*i)
			if form_id=="snake" and i>3:joint.position.x+=.34*sin((i-3)*.91)
