extends "res://bestiary/base.gd"
## Arvennas Wildtiere. Ein Schritt entspricht einem vollständigen Bodenkontaktzyklus.
const LIST = [
	["Hornhase","Hasen","wiese",1,"leap","Kleesprung","Kleehorn","Wo er landet, klappt der Klee die Blätter zusammen. So lässt sich sein Zickzackpfad noch Minuten später lesen.","Natur"],
	["Glockenküken","Laufvögel","wiese",1,"ring","Mittagsläuten","Goldenes Glöckchen","Seine Halsglocke klingt wie die der Postkutsche. Schon mancher Bote lief ihm bis zum Waldrand nach.","Licht"],
	["Laubfuchs","Füchse","wald",2,"twin","Roter Haken","Ahornquaste","Ein roter Schweif streift über den Weg. Der Fuchs selbst hat im Unterholz schon kehrtgemacht.","Wind"],
	["Mooseber","Keiler","wald",2,"charge","Furchenbrecher","Bemooster Hauer","Er pflügt den Boden nach Trüffeln um. Zwei parallele Rillen im Moos verraten die Breite seiner Hauer.","Erde"],
	["Perlenotter","Otter","ufer",2,"bolt","Perlenwurf","Blaue Flussperle","Er sammelt Kiesel in einer Muschelschale und schleudert sie nach jedem, der seine Sandbank betritt.","Wasser"],
	["Sichelreiher","Watvögel","ufer",3,"fan","Schilfschnitt","Sichelkiel","Zwischen den Halmen steht er oft eine Stunde still. Erst beim Ausholen sieht man den silbernen Schnabel.","Wind"],
	["Schneckenwidder","Wildschafe","pass",3,"slam","Felsklopfer","Spiralhorn","Er prüft die Schneedecke mit den Hufen. Im Frühjahr hallen seine Kopfnüsse durch den ganzen Pass.","Erde"],
	["Kohlenmolch","Salamander","ruine",4,"rain","Funkenregen","Glühkammschuppe","Wenn er sich schüttelt, fliegen Kohlen aus seinem Rückenkamm. Man findet ihn auch im kalten Ofen einer Schmiede.","Feuer"],
	["Lachhyäne","Hyänen","ruine",4,"bite","Schlossknacker","Kerbzahn","Ein abgebrochener Schlüssel steckt zwischen ihren Zähnen. Er klappert beim Laufen wie eine kleine Rassel.","Stahl"],
	["Reifluchs","Raubkatzen","pass",4,"leap","Firnsprung","Reifpinsel","An seinen Ohrpinseln wachsen kleine Eiskristalle. Im Gegenlicht funkeln sie noch über der Schneewehe.","Eis"],
	["Panzerdachs","Marder","ruine",5,"charge","Torbock","Gewölbeplatte","Die Platten auf seinem Rücken greifen wie Dachziegel ineinander. Er nutzt sie, um eingestürzte Gänge anzuheben.","Stahl"],
	["Mondkauz","Eulen","wald",4,"drain","Mondsog","Mondspiegelfeder","Er dreht den Kopf nach dem leisesten Atemzug. Nach einer Begegnung fallen selbst ausgeschlafenen Wachen die Augen zu.","Äther"],
	["Blütenhirsch","Hirsche","wald",5,"rain","Blütenschauer","Geweihknospe","Weit vom nächsten Kirschbaum treiben rosa Blüten über das Laub. Der Hirsch hat die Krone gesenkt.","Natur"],
	["Pfauenbasilisk","Basilisken","ufer",5,"fan","Pfauengift","Smaragdauge","Zuerst stellt er sein Rad auf. Dann zischt ein feiner grüner Nebel zwischen den Federn hervor.","Gift"],
	["Glasrabe","Rabenvögel","gruft",5,"bolt","Spiegelsplitter","Schwarzer Flugkristall","Er stiehlt Stücke zerbrochener Spiegel. In seinen Schwingen sieht man die Gruft aus hundert Blickwinkeln.","Schatten"],
	["Rippenwolf","Wölfe","gruft",6,"bite","Grabesbiss","Silberrippe","Er trägt die Gebeine seines Rudels im Fell. Bei jedem Schritt klopfen die Rippen im Takt seines Herzens.","Schatten"],
	["Donnersäbel","Raubkatzen","schlund",7,"twin","Gewitterzange","Blitzfang","Ein Funke springt zwischen den langen Fängen hin und her. Danach schlägt er zweimal dicht hintereinander zu.","Blitz"],
	["Samtnacht","Fledertiere","schlund",7,"drain","Nachtdurst","Samtmembran","Sie schläft kopfüber an alten Seilbrücken. Wer eine Fackel trägt, erkennt ihren Schatten an der Höhlendecke.","Schatten"],
	["Kupfergreif","Greife","pass",5,"leap","Fallwind","Kupferkralle","Er sammelt die kupfernen Knöpfe der Passwache. Sein Nest glänzt schon bei der ersten Morgensonne.","Wind"],
	["Sonneneinhorn","Einhörner","wald",6,"charge","Mittagsspeer","Sonnenhaar","Es folgt den schmalen Lichtbahnen zwischen den Stämmen. An jeder Kreuzung dieser Bahnen scharrt es mit dem Huf.","Licht"],
	["Gletscherbär","Bären","schlund",7,"slam","Eisscholle","Gletschermark","Ein Stück des Gletschers wandert auf seinem Rücken talwärts. Seine Pranken brechen das Eis in handtellergroße Stücke.","Eis"],
	["Skorpionslöwe","Chimären","riss",8,"bolt","Stachelwurf","Purpurstachel","Während der Löwe den Blick hält, tastet sein Schwanz über die Mähne nach vorn. Der Stachel wächst über Nacht nach.","Gift"],
	["Schlackendrache","Drachen","schlund",9,"fan","Schmelzatem","Schlackenherz","Die Spalten seines Panzers glühen, sobald er Luft holt. Am Eingang seines Baus hat sich der Sand in Glas verwandelt.","Feuer"],
	["Mirai, die Sechsflamme","Füchse","wald",7,"ring","Sechs Irrlichter","Mirais Geweihperle","Jede ihrer sechs Flammen bewacht einen Pfad im Grauforst. Am siebten, so erzählen die Boten, wartet sie selbst.","Äther"],
	["Vael, der Sturmrufer","Drachen","riss",10,"rain","Himmelsbruch","Vaels Gewitterkrone","Die Kämme seiner Flügel ziehen Wolken durch den Riss. Wenn er sie ausbreitet, schlagen drei Blitze in die Erde.","Blitz"]
]

# Schulterhöhe, Brustbreite (Radius), Rumpflänge (Radius), Kopfhöhe, Kopfgröße, Schnauzenlänge
const FRAME = [
	[.332,.204,.31,.549,.217,.27],[.425,.258,.26,.716,.275,0.],[.50,.174,.47,.74,.213,.91],
	[.59,.338,.59,.56,.292,1.0],[.359,.193,.48,.56,.215,.40],[.89,.212,.46,1.49,.199,0.],
	[.74,.317,.56,.99,.232,.83],[.312,.219,.58,.398,.225,.56],[.74,.244,.63,.94,.228,.84],
	[.62,.222,.51,.89,.24,.51],[.416,.294,.61,.49,.247,.72],[.93,.315,.32,1.26,.336,0.],
	[1.14,.308,.66,1.64,.242,1.07],[.46,.292,.59,.86,.231,.80],[.95,.206,.37,1.22,.19,0.],
	[.79,.255,.73,1.10,.241,1.14],[.81,.294,.80,1.09,.282,.59],[1.16,.183,.22,1.38,.196,.38],
	[.94,.37,.79,1.48,.324,0.],[1.26,.369,.84,1.84,.246,1.40],[.91,.54,.91,1.17,.314,.72],
	[.99,.362,.92,1.32,.36,.61],[.83,.444,.94,1.24,.354,1.24],[.902,.327,.87,1.33,.323,.87],
	[1.21,.55,1.13,2.01,.419,1.29]
]
# Fell, Schatten, Bauch, Schmuck, Magie
const DYES = [
	["ffedd7","a17764","fff9ef","e58b93","72f9ab"],["48c5e0","225590","fff4cc","ffad38","fff388"],
	["e55527","5a2936","ffe6b3","ffb637","a9ff78"],["76503a","362331","d1a26d","679638","d0fb6a"],
	["95613e","432739","ffddba","50bec4","aff7ff"],["d2eee9","233758","fcf7ed","da3053","87fbea"],
	["faf1d2","443754","debc8a","bb6a39","ffdd99"],["2e2634","160f22","dc5b26","ff7b13","ffd038"],
	["b7713d","37202d","f6c578","a52a38","ff9759"],["c1d9e3","303b62","f7fdff","57cdee","a1fbff"],
	["554451","241b30","fff3c9","829db0","ffb438"],["35468d","152143","ccedff","daa04a","9cf9ff"],
	["a3583d","52192f","ffdbb0","f47399","ffc0d7"],["20867e","192753","64f8b3","d89234","d9ff4e"],
	["282342","131025","51467d","9982db","fc75fb"],["3e4559","1a182e","baa993","e8dabe","53ffc9"],
	["ffa323","25182f","fff2c2","543571","fff438"],["654379","20142c","b580cd","c64c89","ff62a4"],
	["b56633","4c2631","fff1c7","d0864a","67f7fa"],["f8f2de","755053","ffcf62","db8036","fff6b8"],
	["8fb7d2","25335f","ddfaff","42abdb","64fbff"],["ab3e36","341a35","fed595","6c337a","a6ff46"],
	["5f3540","201b31","e97d3c","b63e27","ff9d26"],["f7ffff","2c4470","b7e5f5","d53652","3cffe2"],
	["344875","171632","94e6f4","d89335","87faff"]
]
const BIRDS=[1,5,11,14,18]
const FLIERS=[11,14,17]
const HOOFED=[3,6,12,19]
const SCALED=[7,13,22,24]
const WINGS=[1,5,11,14,17,18,22,24]

# A closed, bent blade with a light ridge for feathers, fur and crystal facets.
func _blade(a0:Vector3,b0:Vector3,w:Vector3,c:Color,bend:Vector3=O)->void:
	var mid:=a0.lerp(b0,.43)+bend
	var n:=(b0-a0).cross(w).normalized()*w.length()*.49
	var v:=[a0,mid-w,b0,mid+w]
	for j in 4:
		_tri(v[j-1],v[j],mid+n,c.lightened(.045*(j%2)))
		_tri(v[j],v[j-1],mid-n,c)

func _curve(pts:Array,radii:Array,c:Color,n:int=7)->void:
	for j in range(1,pts.size()):
		_rod(pts[j-1],pts[j],radii[j-1],radii[j],c,n)

func _light(p:Vector3,r:float,c:Color)->void:
	_gem(p,r,r*1.41,r,c)
	_gem(p-Y*.17*r-Z*.52*r,r*.46,r*.97,r*.46,Color("fafffc",.18))

func sculpt(i:int)->void:
	var h:float=FRAME[i][0]
	var w:float=FRAME[i][1]
	var l:float=FRAME[i][2]
	var k:float=FRAME[i][4]
	var fur:=Color(DYES[i][0])
	var dark:=Color(DYES[i][1])
	var pale:=Color(DYES[i][2])
	var trim:=Color(DYES[i][3])
	var glow:=Color(DYES[i][4],.28)
	var root:=Y*h
	var head:=Vector3(0,FRAME[i][3],-l*(.52 if i in [1,11,17] else 1.12))
	var chest:=root-Z*l*.56
	var rump:=root+Z*l*.73
	_part("torso",root)
	# Ribcage and hips taper independently. A smaller belly layer catches bounce light.
	_form(root,[[-l,.27*w,.51*w,0],[-l*.69,w,w*1.19,-.04*w],[-l*.16,w*.96,w*1.1,0],[l*.33,w*.81,w*.87,-.085*w],[l*.69,w*.88,w*.94,-.034*w],[l,.31*w,.41*w,-.05*w]],fur,12,Basis(X,Z,-Y))
	_egg(chest-Y*w*.24-Z*w*.18,w*.839,w*1.06,w*.954,pale,10)
	_rod(chest,head,w*.93,k*.735,fur,10)
	_rod(chest-Y*w*.38-Z*w*.17,head-Z*k*.23-Y*k*.28,w*.768,k*.63,pale,10)
	if i in [2,8,9,15,16,18,19,21,23,24]:
		for d:int in [-1,1]:
			var s:=X*d
			for j in 4:
				var p:=chest.lerp(head,.57-j*.14)+s*w*.49-Y*w*.115*j
				var shade:=pale if i in [2,9,18,23] else dark if i in [8,15,21] else trim
				_rod(p,p+s*w*(.815-.08*j)+Z*w*.57-Y*w*(.55+j*.078),w*.435,0,shade.lightened(.06*j),6)
			for j in 3:
				var p:=chest+Y*w*(.31-j*.37)-Z*w*.71+s*w*.23
				_rod(p,p-Y*w*.813+s*w*.47+Z*w*.04,w*.326,0,pale.lightened(.06*j))
	if i in [8,12,16,19,21,23,24]:
		for d:int in [-1,1]:
			var s:=X*d
			var flank:=root+s*.94*w
			if i in [12,16]:
				for j in 4:
					var v:=flank+Z*l*(.226*j-.473)+Y*w*(.304+.157*(j%2))
					_gem(v,w*.096,w*.135,w*.156,glow if i==16 else pale)
			if i in [8,19,21,23,24]:
				var c0:=GOLD if i in [19,23,24] else trim
				var clasp:=chest+Y*w*.176+s*w*1.151
				for j in 3:
					var v:=chest.lerp(flank,.51+j*.204)+s*w*(.56-j*.09)+Y*w*(.86-j*.309)
					_rod(v,v-Z*w*.618-Y*w*.725,w*.066,w*.039,c0)
				_gem(clasp,w*.112,w*.42,w*.366,c0)
				_gem(clasp+s*w*.117,w*.08,w*.229,w*.181,glow)
				_rod(clasp+s*w*.027,clasp+Z*w*.417-Y*w*.586,w*.048,w*.029,c0)
				_gem(clasp+Z*w*.417-Y*w*.586,w*.082,w*.152,w*.091,c0)
	if i in [3,7,8,10,15,19,20,22,24]:
		for j in 7:
			var p:=head.lerp(chest,.18+.205*j) if j<4 else chest.lerp(rump,.293*(j-3))
			if i in [7,10,3,8,20]:p=chest.lerp(rump,.161*j)
			p+=Y*w*(.69 if j<5 else .58)
			if i==10:
				_form(p,[[-1.28*w,1.06*w,.29*w],[-.6*w,w*1.11,w*.36],[.21*w,.89*w,w*.29],[.57*w,.25*w,.07*w]],trim.darkened(.13*(j%2)),8)
				_gem(p+Y*.5*w,w*.23,w*.18,w*.15,GOLD)
			elif i==3:
				_egg(p,w*.81,w*.51,w*.68,trim.darkened(.1*(j%3)),6)
				for d:int in [-1,1]:
					_blade(p+X*w*d*.29,p+Vector3(w*d*(1.+.137*(j%3)),w*(.61+.185*(j%3)),w*.32),Z*w*.25,trim.lightened(.117+.055*(j%3)),Y*w*(.04+j*.018))
			else:
				var tall:=w*(1.22-.102*j)
				if i==19 and j>=4:continue
				var col:=trim if i in [7,19,20,24] else dark
				_rod(p-Y*.37*w,p+Y*tall+Z*.83*w,w*.48,0,col,5)
				if i in [7,20,22,24]:
					for d:int in [-1,1]:
						_rod(p+X*d*.49*w-Y*.31*w,p+X*d*w*1.01+Y*tall*.64+Z*.68*w,w*.315,0,glow if j%2==0 else trim,5)
	for d:int in [-1,1]:
		var s:=X*d
		if i in [8,9,12,16,15,7,13,22,24]:
			for j in 5:
				var p:=chest+Z*l*.273*j+s*w*(1.01-.063*j)
				if i==15:
					_curve([p-s*w*.37+Y*w*.9,p+s*.08*w,p-Y*w*.51-s*w*.17,p-Y*w*.83-s*w*.351],[w*.105,w*.097,w*.079,0],trim,5)
				elif i in [7,13,22,24]:
					_gem(p+Y*w*.2,w*.13,w*.24,w*.33,glow if j%2==0 else trim)
				else:
					_rod(p-s*w*.18+Y*w*.78,p-Y*w*.35+Z*.37*w,w*.203,0,pale if i==12 else dark)
					_egg(p-Y*w*.06,w*.101,w*.122,w*.12,pale if i==12 else dark,5)
	if i in [1,4,19,23]:
		var p:=chest-Z*w*1.1-Y*w*.24
		_rod(chest.lerp(head,.21),chest.lerp(head,.32),w*1.045,w*.964,trim,12)
		_gem(p,w*.382,w*.52,w*.256,GOLD)
		if i==1:
			_egg(p-Z*w*.1,w*.336,w*.36,w*.3,GOLD,12)
			_square(p-Z*w*.401-Y*w*.15,w*.283,w*.042,w*.037,dark)
		elif i==4:
			for j in range(-3,4):
				var dir:=Y.rotated(Z,.33*j)
				_rod(p-Y*w*.29,p+dir*w*.612-Z*w*.18,w*.033,w*.151,trim.lightened(.125*(j%2)))
			_egg(p-Z*w*.33,w*.22,w*.22,w*.22,glow)
		else:_light(p-Z*w*.205,w*.218,glow)
	if i==6:
		for d:int in [-1,1]:
			for j in 5:
				var at:=chest.lerp(rump,.243*j)+X*d*w*.558
				_egg(at+Y*w*(.218+.134*(j%2)),w*.679,w*1.036,w*.67,fur.darkened(.055*(j%2)),7)
				_egg(at+X*d*w*.512+Y*w*(.444-.315*(j%2)),w*.343,w*.483,w*.406,fur.darkened(.036*(j%3)),7)
	_skull(i,head,k,fur,dark,pale,trim,glow)
	_feet(i,h,w,l,fur,dark,pale,trim)
	_tail(i,rump,w,fur,dark,pale,trim,glow)
	if i in WINGS:_wings(i,chest,w,fur,dark,pale,trim,glow)

func _skull(i:int,p:Vector3,k:float,fur:Color,dark:Color,pale:Color,trim:Color,glow:Color)->void:
	var beak:=i in BIRDS
	var scale_skin:=i in SCALED
	var muzzle:float=FRAME[i][5]
	var tip:=p-Z*(.82+muzzle)*k-Y*.22*k
	var cheek:=p-Y*k*.29-Z*k*.63
	_part("skull",p+Z*k*.29,"torso")
	_egg(p,k,k*(.772 if scale_skin else .965),k,pale if i in [11,18] else fur,12)
	if i in [0,1,2,4,9,10,11,12,16,19,21,23]:
		_egg(p-Y*k*.317-Z*k*.236,k*.937,k*.586,k*.766,pale,10)
	if beak:
		var col:=trim if i==1 else SILVER if i==5 else dark if i==14 else GOLD
		var b:=p-Z*k*.769-Y*k*.142
		if i==5:
			_rod(b,b-Z*k*2.35-Y*k*.26,.287*k,0,col,5)
			_rod(b-Y*k*.119,b-Z*k*2.19-Y*k*.36,k*.134,0,dark,5)
		else:
			var dist:=1.14 if i in [14,18] else .717
			var end:=b-Z*k*dist
			_curve([b,end+Y*k*.07,end-Z*k*.08-Y*k*.378],[k*.397,k*.187,0],col,7)
			_rod(b-Y*.18*k,end-Y*.089*k,k*.248,.085*k,col.darkened(.24))
			for d:int in [-1,1]:
				_egg(b+Vector3(.158*d,.229,-.339)*k,k*.05,k*.042,k*.106,dark,6)
		for j in range(-1,2):
			var crown:=p+Y*k*.743+X*j*k*.212
			var height:=1.15 if i==1 else .813
			_blade(crown,crown+Vector3(j*.42,height-.35*absf(j),.783)*k,X*k*.238,trim if i!=11 else fur,-Z*k*.086)
	elif i==3:
		_rod(cheek,tip,k*.682,k*.507,dark,9)
		_egg(tip,k*.59,k*.386,k*.18,Color("d78272"),10)
		for d:int in [-1,1]:
			_egg(tip+X*.248*k*d-Z*.153*k,.097*k,.188*k,.043*k,dark,8)
			var tusk:=tip+Vector3(.39*d,-.16,.47)*k
			_curve([tusk,tusk+Vector3(.46*d,-.02,-.20)*k,tusk+Vector3(.83*d,.305,-.437)*k,tusk+Vector3(.93*d,1.012,-.469)*k],[.195*k,.174*k,.121*k,0],LINEN,8)
	elif scale_skin:
		_rod(cheek,tip,k*.666,k*.371,fur,8)
		_egg(tip,k*.455,k*.296,k*.344,fur,8)
		for d:int in [-1,1]:
			_egg(tip+Vector3(.227*d,.245,-.119)*k,k*.083,k*.044,k*.11,dark,6)
			for j in 4:
				var p0:=tip+Vector3((.33+j*.057)*d,-.211,j*.235)*k
				_rod(p0,p0-Y*k*(.193+.105*(j%2)),k*.095,0,LINEN,5)
			for j in 3:
				var p0:=p+Vector3(.706*d,.19-j*.283,.18)*k
				_rod(p0,p0+Vector3(.843*d,.284-.21*j,1.11)*k,k*.29,0,trim)
	else:
		var nose_color:=Color("914053") if i in [0,4,9] else dark if i in [6,12,19] else INK
		var m:=.443 if i in [6,12,19] else .328
		var bridge:=p-Z*k*.531
		_rod(bridge,tip+Z*.038*k,k*.484,k*m,fur if i not in [0,4] else pale,9)
		for d:int in [-1,1]:
			var q:=tip+Vector3(.224*d,-.101,.15)*k
			_egg(q,k*.29,k*.229,k*(.27+muzzle*.227),pale,8)
			if i in [0,4,9,16,21,23]:
				for j in 3:
					var v:=q+Vector3(.137*d,-.036*j,-.23)*k
					_rod(v,v+Vector3(.86*d,.213-.17*j,.05)*k,k*.019,0,dark,4)
			if i in [6,12,19]:
				_egg(tip+Vector3(.27*d,.122,-.241)*k,k*.103,k*.123,k*.065,nose_color,7)
			if i in [8,9,15,16,21,23]:
				var fang:=q+Vector3(.115*d,-.149,-.169)*k
				var f:=.774 if i==16 else .49 if i in [15,21] else .301
				_rod(fang,fang+Vector3(.027*d,-f,-.062)*k,k*(.154 if i==16 else .085),0,Color("fffce0"),7)
		if i in [6,12,19]:
			_egg(tip-Z*k*.06,k*.433,k*.345,k*.241,fur,9)
		else:
			_egg(tip-Z*k*.165+Y*k*.082,k*.254,k*.161,k*.176,nose_color,9)
			_egg(tip-Z*k*.303+Y*k*.151,k*.111,k*.041,k*.039,nose_color.lightened(.351),7)
	for d:int in [-1,1]:
		var s:=X*d
		var oval:=i in [0,1,4,11,17]
		var eye:=p+(s*(.449 if oval else .53)+Y*(.096 if scale_skin else .066)-Z*(.868 if oval else .784))*k
		if i in [2,8,10,11,14,15,16,23]:
			var stain:=trim if i in [2,23] else fur if i==11 else dark
			_rod(eye-Z*k*.011-Y*.083*k,eye+s*k*.362+Y*k*.295+Z*k*.29,k*.224,k*.126,stain)
			_rod(eye,eye-Y*k*.49-s*k*.138+Z*.042*k,k*.183,0,stain)
		if i==11:
			_egg(eye,k*.494,k*.501,k*.139,dark,12)
			_egg(eye-Z*k*.057,k*.433,k*.424,k*.164,trim,12)
			eye-=Z*k*.124
		var rad:=k*(.219 if oval else .204)
		var rh:=rad*(1.212 if oval else .737)
		_egg(eye,rad*1.21,rh*1.23,rad*.787,Color("16132b"),10)
		var iris:=eye-Z*.536*rad-s*.107*rad
		_egg(iris,rad*.852,rh*.922,rad*.489,glow,10)
		_egg(iris-Z*.367*rad-s*.074*rad,rad*(.347 if scale_skin else .537),rh*.812,rad*.231,Color("0d0e26"),8)
		_egg(iris-Z*.56*rad+Y*.417*rh+s*.185*rad,.221*rad,.232*rh,.127*rad,Color("ffffff",.18),6)
		if not oval or i==11:
			var arch:=eye+Y*rh*.996-Z*k*.068
			_rod(arch-s*k*.23,arch+s*k*.429+Y*k*.257+Z*k*.281,k*.076,k*.177,trim if i in [9,18,24,23] else dark)
		if i in [2,6,9,15,16,18,20,21,23,24,11]:
			for j in 3:
				var tuft:=p+s*k*.694+Y*k*(.166-.221*j)-Z*k*.178
				_rod(tuft,tuft+s*k*(.807-.081*j)+Z*k*.38+Y*k*(.32-.42*j),k*.303,0,pale if i!=11 else fur,6)
		if i in [9,17,23,18]:
			for j in 2:
				_rod(p+s*k*.78+Y*k*(.61+.11*j),p+s*k*(1.387+.28*j)+Y*k*(1.42+.111*j)+Z*k*.62,.174*k,0,dark if i==9 else trim,5)
		if i in [6,21]:
			var center:=p+s*.986*k+Y*.42*k
			var last:=p+s*.61*k+Y*.614*k
			for j in 12:
				var a0:=.594*j
				var horn:=center+(s*sin(a0)+Y*cos(a0))*(1.03-j*.063)*k-Z*k*(.02+j*.059)
				_rod(last,horn,k*(.324-j*.022),k*(.31-j*.026),trim.lightened(.152*(j%2)),7)
				last=horn
		if i in [12,23]:
			var base0:=p+s*.381*k+Y*.61*k
			var shaft:=base0+s*k*.662+Y*k*.939+Z*k*.139
			var fork:=shaft+s*k*.926+Y*k*.499+Z*k*.203
			var top:=fork+s*k*.167+Y*k*1.33+Z*k*.33
			var bark:=GOLD if i==23 else dark
			_curve([base0,shaft,fork,top],[.211*k,.167*k,.112*k,0],bark,7)
			_curve([fork,fork+s*k*.61+Y*k*.23,fork+s*k*.947+Y*k*.913],[.103*k,.079*k,0],bark)
			_rod(shaft,shaft+Y*k*1.344-s*k*.269,k*.114,0,bark)
			if i==12:
				for place:Vector3 in [shaft-Y*k*.141,fork,fork.lerp(top,.57)]:
					for j in 5:
						var petal:=place+Y.rotated(Z,TAU*j/5.)*k*.194
						_egg(petal,k*.183,k*.186,k*.137,trim.lightened(.071*j),5)
					_gem(place-Z*k*.148,k*.142,k*.143,k*.142,SUN)
			else:
				_light(fork+s*.577*k,k*.211,glow)
				_rod(fork+s*.573*k,fork+s*.573*k-Y*.68*k,k*.027,k*.027,GOLD,4)
				_light(fork+s*.573*k-Y*.679*k,k*.154,glow)
		if i in [7,13,14,22,24]:
			var a0:=p+s*.56*k+Y*.433*k
			var b0:=a0+Vector3(.53*d,.58,.619)*k
			var c0:=b0+Vector3(.117*d,1.12,1.4)*k
			if i in [7,13,14]:c0=b0+Y*.426*k+Z*k*.361
			_curve([a0,b0,c0],[.348*k,.194*k,0],trim if i!=22 else dark,7)
			_rod(b0.lerp(c0,.29),c0+Y*k*.052,k*.126,0,glow,6)
	if i in [0,19,13]:
		var p0:=p+Y*k*.62-Z*k*.53
		var end:=p0+Y*k*(2.344 if i==19 else 1.036)-Z*k*.602
		_rod(p0,end,.205*k,0,GOLD if i!=13 else trim,9)
		for j in 4:
			_rod(p0.lerp(end,.184*j),p0.lerp(end,.184*j+.089),(.216-.038*j)*k,(.21-.038*j)*k,glow,9)
	if i in [13,15,18,19,21,22,23,24]:
		_gem(p+Y*k*.472-Z*k*.816,k*.216,k*.379,k*.114,GOLD if i in [18,19,23,24] else dark)
		_light(p+Y*k*.482-Z*k*.91,k*.144,glow)
	if i in [21,18]:
		for j in range(-3,4):
			var rad:=Vector3(sin(j*.521),cos(j*.521),.195)
			_rod(p+rad*k*.738,p+rad*k*(1.873-.091*absf(j))+Z*k*.745,k*.441,0,dark if i==21 else pale,7)
	if not beak:
		_part("jaw",cheek+Z*k*.144,"skull")
		var jaw_tip:=tip-Y*k*.367+Z*k*.075
		var chin:=fur if i in [3,6,12,19] else pale
		_rod(cheek-Y*.078*k,jaw_tip,.373*k,.267*k,chin,8)
		_egg(jaw_tip,k*.29,k*.151,k*.177,chin,8)
		_rod(cheek,tip-Y*k*.227+Z*k*.018,.264*k,.211*k,Color("54182f"),8)
		if i in [0,4]:
			for d:int in [-1,1]:
				_square(tip+Vector3(d*.071,-.293,-.091)*k,.119*k,.178*k,.103*k,LINEN)
		if i not in SCALED:
			for d:int in [-1,1]:
				var s:=X*d
				var start:=p+s*k*.561+Y*k*.53
				if i!=23:_part("ear"+str(d),start,"skull")
				if i in [4,8,16,20,21,10]:
					var bump:=start+s*k*.272+Y*k*.19
					_egg(bump,k*.339,k*.371,k*.217,fur,9)
					_egg(bump-Z*k*.111,k*.245,k*.281,k*.144,dark,8)
				else:
					var high:=2.379 if i==0 else 1.611 if i==17 else .32 if i in [6,12] else 1.036
					var far:=.169 if i==0 else 1.01 if i in [6,12,17] else .466
					var tip0:=start+(s*far+Y*high+Z*.31)*k
					var mid:=start.lerp(tip0,.535)
					_curve([start,mid,tip0],[.297*k,.312*k,0],fur if i!=10 else dark)
					var tint:=trim if i in [0,2,9,17,23] else dark
					_curve([start-Z*k*.193,mid-Z*k*.209,tip0.lerp(mid,.124)-Z*k*.046],[.131*k,.169*k,0],tint)
					if i in [0,9,15]:
						_rod(tip0.lerp(mid,.288),tip0.lerp(mid,-.091),k*.117,0,dark)

func _feet(i:int,h:float,w:float,l:float,fur:Color,dark:Color,pale:Color,trim:Color)->void:
	var bird:=i in BIRDS or i==17
	var biped:=bird and i!=18
	var splay:=i in SCALED
	var hoof:=i in HOOFED
	for j in (2 if biped else 4):
		var d:=1. if j%2==0 else -1.
		var hind:=j>1
		var talon:bool=bird and not hind
		var length:=l*(.13 if biped else .658 if hind else -.589)
		var hp:=h-.186*w
		var joint:=Vector3(.687*w*d,hp,length)
		var size0:=w*(.47 if talon else .604 if hoof else .726)
		var sole:=size0*(.52 if hoof else .414)
		var y0:=.688 if i in FLIERS else 0.
		var z0:=l*.513 if i in FLIERS else 0.
		var paw:=Vector3(w*d*(1.316 if splay else .799),sole+y0,length+z0)
		var knee:=joint.lerp(paw,.412)+Z*size0*(-.742 if hind else -.055 if talon else .351)
		var heel:=joint.lerp(paw,.699)+Z*size0*(.566 if hind else .376 if talon else .139)
		if splay:
			knee+=X*d*size0*.55
			heel+=X*d*size0*.244
		var coat:=pale if i in [1,2,4,9,16,19,23] else fur
		var cuff:=trim if i in [18,19,22,23,24] else dark if i in [2,3,6,8,10,12,16,15,21] else coat
		_part("leg"+str(j),joint)
		_egg(joint,size0*.72,size0*.793,size0*.834,fur,7)
		_rod(joint,knee,size0*(.876 if hind else .671),size0*(.497 if hind else .466),fur,8)
		if talon:
			_curve([knee,heel,paw],[size0*.339,size0*.218,size0*.161],GOLD if i!=17 else trim,6)
		else:
			_rod(knee,heel,size0*.51,size0*.397,coat,7)
			_rod(heel,paw,size0*.43,size0*.38,cuff,7)
			if i in [18,19,22,23,24]:
				_rod(heel,heel.lerp(paw,.461),size0*.498,size0*.469,GOLD if i!=22 else dark,9)
				_rod(heel,heel.lerp(paw,.273),size0*.512,size0*.506,trim,9)
			elif i in [9,15,21]:
				_rod(knee,knee+Z*size0*1.04-Y*.39*size0,size0*.451,0,fur)
		if hoof:
			_form(paw,[[-sole,.673*size0,.744*size0,-size0*.216],[-sole*.42,.643*size0,.701*size0,-size0*.144],[sole,.487*size0,.508*size0]],GOLD if i==19 else dark,7)
			_square(paw-Z*size0*.79-Y*sole*.278,size0*.068,sole*.82,size0*.161,INK)
		else:
			_egg(paw-Z*size0*.206,size0*.598,sole,size0*(1.15 if i==0 and hind else .81),coat if talon else cuff,7)
			for toe in range(-1,2):
				var root:=paw+Vector3(toe*.314,-.083,-.603+absf(toe)*.145)*size0
				var nail:=root+Vector3(toe*.121,-.225,-.631 if talon else -.492)*size0
				if talon or splay or i in [10,20]:
					_rod(root,nail,size0*.198,size0*.097,GOLD if talon else LINEN,6)
					_rod(nail,nail+Vector3(toe*.09,-.095,-.364)*size0,.109*size0,0,dark if talon else LINEN,5)
				else:
					_egg(root,.229*size0,.262*size0,.371*size0,cuff.lightened(.071),6)
					if i in [9,15,16,18,21]:_rod(root,nail,.11*size0,0,LINEN,5)

func _tail(i:int,p:Vector3,w:float,fur:Color,dark:Color,pale:Color,trim:Color,glow:Color)->void:
	if i==23:
		for d:int in [-1,1]:
			for j in 3:
				var s:=X*d
				var origin0:=p+s*.207*w
				_part("tail%d_%d"%[d,j],origin0,"torso")
				var m:=j*.5
				var bend:=p+(s*(1.273+1.436*m)+Y*(2.036-1.583*m)+Z*1.144)*w
				var tip:=p+(s*(1.54+2.931*m)+Y*(4.169-3.746*m)+Z*(1.46-m))*w
				var end:=tip+Y*w*.892-s*w*.52
				_curve([origin0,bend.lerp(p,.45),bend,bend.lerp(tip,.611)],[w*.31,w*.449,w*.636,w*.53],fur,9)
				_curve([bend.lerp(tip,.441),tip,end],[w*.606,w*.371,0],pale,9)
				_rod(bend.lerp(tip,.679),bend.lerp(tip,.758),w*.566,w*.501,trim,10)
				_rod(bend.lerp(tip,.739),bend.lerp(tip,.816),w*.514,w*.478,GOLD,10)
				var fire:=end+Y*w*.195
				_light(fire,w*.326,glow)
				_rod(fire,fire+Vector3(d*.42,1.176,.152)*w,w*.281,0,glow,6)
				_rod(fire-Y*w*.124,fire-s*w*.554+Y*w*.738,w*.214,0,glow)
		return
	_part("tail",p,"torso")
	match i:
		0,6,9,12,20:
			var end:=p+Z*w*(1.189 if i==9 else .896)
			_rod(p,end,w*.36,w*.289,fur)
			_egg(end,w*.42,w*.453,w*.522,dark if i==9 else pale,9)
		1,5,11,14,17,18:
			for j in range(-2,3):
				var span:float=1.742 if i in [1,11,17] else 3.791
				var tailend:=p+Vector3(j*.463,1.131 if i==1 else -.161,span-absf(j)*.381)*w
				_blade(p-Z*w*.691,tailend,X*w*.392,trim if j==0 else dark if j%2==0 else fur,Y*w*.293)
		2,15:
			var up:=1.042 if i==2 else -.947
			var a0:=p+Z*w*1.542+Y*up*w*.37
			var b0:=p+Z*w*3.436+Y*up*w*1.162
			var c0:=b0+Y*up*w*1.121+Z*w*.438
			_curve([p,a0,a0.lerp(b0,.53),b0],[w*.36,w*.757,w*.813,w*.498],fur,8)
			_curve([a0.lerp(b0,.728),b0,c0],[w*.708,w*.516,0],pale,8)
			for d:int in [-1,1]:
				for j in 3:
					var v:=a0.lerp(b0,.19*j)
					_rod(v+X*d*.401*w,v+X*d*.938*w+Z*w*.813+Y*up*w*.918,w*.358,0,trim if i==2 else dark)
		3:
			var last:=p
			for j in 11:
				var a0:=.652*j
				var v:=p+Vector3(.256*sin(a0),.386+.286*cos(a0),.543+.04*j)*w
				_rod(last,v,.064*w,.057*w,dark,5)
				last=v
		7,4,10,22,24:
			var long0:=3.48 if i in [4,10] else 4.93
			var last:=p
			for j in 6:
				var u:float=(j+1.)/6.
				var v:=p+Vector3(sin(u*3.45)*.553,(-.576 if i in [4,7,10] else -1.35)*sin(u*2.761),long0*u)*w
				_rod(last,v,w*(.863-u*.757),w*(.71-u*.69),fur if i!=10 else trim.darkened(.096*(j%2)),8)
				if i in [7,22,24]:
					_rod(last,last+Y*w*(1.652-u*1.131)+Z*w*.731,w*(.302-u*.117),0,glow if j%2==0 else trim)
				last=v
			if i in [22,24]:
				for d:int in [-1,1]:
					_blade(last-Z*.92*w,last+Z*w*.94,X*w*.415,trim,X*w*d*.493)
				_gem(last,w*.21,w*.261,w*.513,glow)
		13:
			for j in range(-5,6):
				var a0:=.239*j
				var axis:=Y.rotated(Z,a0)
				var tangent:=X.rotated(Z,a0)
				var v:=p+(axis*(4.957-.163*absf(j))+Z*1.189)*w
				_blade(p,v,tangent*w*.571,fur if j%2==0 else dark)
				_rod(p,v,w*.097,w*.042,trim,4)
				var eye:=v-axis*w*.739-Z*w*.207
				_egg(eye,w*.442,w*.572,w*.16,trim)
				_egg(eye-Z*.089*w,w*.333,w*.394,w*.141,dark)
				_gem(eye-Z*.207*w,w*.182,w*.284,w*.078,glow)
		19:
			for j in range(-2,3):
				var q:=p+Vector3(j*.284,-.694,1.162)*w
				var v:=q+Vector3(j*.139,-1.89+.144*absf(j),.433)*w
				_curve([p,q,v,v-Y*w*.41+Z*w*.747],[w*.154,w*.329,w*.217,0.],pale if j%2 else trim,6)
		21:
			var last:=p
			for j in 10:
				var a0:=.328*j
				var v:=p+Vector3(.536*sin(a0),1.618-1.664*cos(a0),.55+1.879*sin(a0))*w
				_rod(last,v,w*.279,w*.324,trim.lightened(.117*(j%2)),8)
				last=v
			_egg(last,w*.538,w*.543,w*.75,dark)
			_rod(last,last-Z*w*1.584-Y*w*.701,w*.421,0,glow)
		_:
			var last:=p
			for j in 11:
				var u:=float(j)/10.
				var q:=p+w*Vector3(.815*sin(PI*u),-1.42*sin(PI*u)+u*.366,3.376*sin(u*1.328)+.429)
				_rod(last,q,w*(.276-.095*u),w*(.27-.097*u),fur if i==8 or j%3!=2 else dark,7)
				last=q
			_rod(last-Y*w*.227,last+Y*w*.741,w*.249,0,dark)
			if i==16:_rod(last+Y*w*.206,last+Y*w*.929+X*w*.148,w*.158,0,glow)

func _wings(i:int,p:Vector3,w:float,fur:Color,dark:Color,pale:Color,trim:Color,glow:Color)->void:
	var membrane:=i in [17,22,24]
	var extent:=w*(2.03 if i==1 else 4.64 if i in [17,24] else 3.722)
	for d:int in [-1,1]:
		var s:=X*d
		var anchor:=p+s*w*.658+Y*w*.419
		_part("wing"+str(d),anchor,"torso")
		var elbow:=anchor+(s*.388+Y*.341+Z*.012)*extent
		var wrist:=anchor+(s*.771+Y*(.353 if i==11 else .449 if i==14 else .717)-Z*.026)*extent
		var end:=anchor+(s*1.217+Y*(.061 if i==11 else .279 if i==14 else .443)+Z*.398)*extent
		if i in [1,5]:
			elbow=anchor+(s*.295-Y*.088+Z*.367)*extent
			wrist=anchor+(s*.468-Y*.112+Z*.665)*extent
			end=anchor+(s*.711-Y*.167+Z*.935)*extent
		_curve([anchor,elbow,wrist,end],[w*.382,w*.311,w*.207,0],fur if not membrane else dark,8)
		_rod(wrist,wrist+Y*w*.731-Z*w*.342,w*.189,0,GOLD if i==24 else pale)
		if membrane:
			var prev:=anchor+Z*.674*extent-Y*.204*extent
			for j in 5:
				var u:=j*.25
				var v:=end.lerp(anchor+Z*.671*extent-Y*.327*extent,1.-u)+s*extent*.283*(1.-u)+Z*.153*extent*sin(PI*u)
				var ridge:=prev.lerp(v,.5).lerp(wrist,.127)
				var c:=trim.darkened(.211*j/5.)
				_tri(wrist,prev,ridge,c)
				_tri(wrist,ridge,v,c.lightened(.141))
				_rod(wrist,v,w*.114,w*.024,dark,6)
				_rod(wrist.lerp(v,.213)-Z*w*.075,v.lerp(wrist,.151)-Z*w*.036,.039*w,.019*w,glow,4)
				_rod(v,v+Vector3(.251*d,-.371,.227)*w,.076*w,0,pale,5)
				if j==0:
					_quad(anchor,elbow,wrist,v,trim.darkened(.22))
					_tri(anchor,v,prev,trim.darkened(.18))
				prev=v
			_rod(elbow,wrist+Y*.358*w,.201*w,.102*w,trim)
			_light(wrist-Z*.14*w,.18*w,glow)
		else:
			for j in 9:
				var u:=j*.125
				var start:=anchor.lerp(wrist,u)
				var target:=end.lerp(anchor+Z*extent*.741-Y*extent*.274,1.-u)+s*extent*.231*(1.-u)+Z*extent*.179*sin(PI*u)
				if i in [1,5]:
					target=end.lerp(anchor+Z*extent*.48-Y*extent*.538,1.-u)
				if i in [11,14,18]:
					target+=Y*extent*(.046*sin(PI*u)-.114)+s*extent*.124
				var width:=(s*.839+Y*.618-Z*.144)*extent*.196
				var seam:=start.lerp(target,.316)
				var cover:=start.lerp(target,.508)
				_rod(start,seam,w*.296,w*.391,dark.lightened(.015*j),7)
				_rod(seam,cover,w*.390,w*.116,fur if i!=18 else pale,7)
				var shade:=trim if j%2==0 else fur if i!=18 else pale
				_blade(start-Z*.13*w,target+Z*.058*w,width,dark.lightened(.037*j),Y*.211*w)
				_blade(start-Y*.196*w-Z*w*.125,start.lerp(target,.736)-Z*w*.27,width*.79,shade,-Y*w*.126)
				if i in [11,14,18]:
					_rod(start-Z*w*.265,start.lerp(target,.657)-Z*w*.382,w*.104,0,glow if j%3==0 else pale,5)

func animate(i:int,t:float,phase:float,stride:float,hit:float)->void:
	var h:float=FRAME[i][0]
	var l:float=FRAME[i][2]
	var swing:=sin(phase)*stride
	var bounce:=cos(phase*2.)*stride
	var breath:=sin(t*2.347)
	var airborne:=i in FLIERS
	var gallop:=i in [0,2,9,16,19,23]
	var leap:=maxf(0.,cos(phase-.61))*stride if gallop else 0.
	var flap:=sin(t*(7.93 if i==17 else 5.37 if airborne else 2.67)+.554)
	var jump:=1. if LIST[i][4]=="leap" else .13 if i in SCALED else .29
	var dip:=.28 if i in [3,6,10,19,20] else .112
	var attack:=hit*hit
	body.position=Vector3(0,h*(.21*leap+.35*jump*hit),-l*attack*.413)
	if airborne:body.position.y+=-.089*flap+.042*breath
	rig.torso.position.y=h*(1.+.017*breath-.031*bounce)
	rig.torso.rotation=Vector3(.034*bounce+.107*leap-dip*attack,.085*swing,.032*sin(phase)*stride)
	rig.skull.rotation=Vector3(.033*breath+.064*bounce-dip*hit,.137*sin(t*1.325)*(1.-stride)*(1.-hit),.051*cos(t*1.891))
	if i in [1,5,11,14,17,18]:
		rig.skull.rotation.y+=.242*sin(2.48*t)*(1.-stride)*(1.-hit)
		rig.skull.rotation.x-=.206*hit
	if rig.has("jaw"):
		rig.jaw.rotation.x=-.032-.019*breath-hit*(.31 if i in HOOFED else .573)
	if rig.has("tail"):
		var wag:=.119 if i in [0,5,11,13,14,17,18,19,21] else .297
		rig.tail.rotation=Vector3(.114*sin(2.667*t)+.104*bounce+(.453*hit if i==21 else -.163*hit),wag*sin(2.247*t)-.186*swing,.054*breath)
	for d:int in [-1,1]:
		if rig.has("ear"+str(d)):
			var twitch:=pow(maxf(0.,sin(t*4.76+.41*d)),8.)*.184
			rig["ear"+str(d)].rotation=Vector3(.132*stride+.341*hit-.094*swing,0.,d*(.033*breath-twitch))
		if i in WINGS:
			var amplitude:=.286 if i==11 else .46 if airborne else .083 if i in [1,5] else .146
			var wing:Node3D=rig["wing"+str(d)]
			wing.rotation.z=d*(amplitude*flap+.196*stride*absf(bounce)+(.465 if i in [1,5] else .207)*hit)
			wing.rotation.y=d*(-.112*cos(t*2.23)+.171*hit-.097*stride)
			wing.rotation.x=.114*flap-.197*hit
		if i==23:
			for j in 3:
				var tail:Node3D=rig["tail%d_%d"%[d,j]]
				tail.rotation.x=.117*sin(t*2.611-.7*j)+.147*stride-.218*hit
				tail.rotation.y=d*(.084*cos(t*2.19-j*.49)+.047*hit)
				tail.rotation.z=d*(.081*sin(t*2.756+j*.574)+.16*hit)
	for j in (4 if rig.has("leg2") else 2):
		var leg:Node3D=rig["leg"+str(j)]
		var offset:=PI if j in [1,2] else 0.
		if gallop:offset=.438*(j%2)+(2.39 if j>1 else 0.)
		var arc:=phase+offset
		var forward:=stride*sin(arc)
		var up:=maxf(0.,cos(arc))*stride
		var angular:=forward*(.622 if i in [0,4,7,10] else .419)
		if airborne:angular*=.394
		leg.rotation.x=angular+(.519 if j<2 else -.321)*hit
		leg.rotation.z=(1. if j%2==0 else -1.)*(.105*up+.181*hit)
		leg.scale.y=1.+.299*angular*angular-.21*up-.151*hit
