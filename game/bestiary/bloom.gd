extends "res://bestiary/base.gd"
## Kleine Wunder, Uferjäger und zwei alte Herren des Waldes.
const LIST=[
["Tauschleim","Schleime","wiese",1,"leap","Tropfensprung","Taukern","Die Goldkörnchen im Bauch stammen aus dem Sieb eines Goldwäschers. Er wartet seit dem Frühjahr darauf, dass der Schleim sie wieder ausspuckt.","Wasser"],
["Kesselsülze","Schleime","pass",3,"slam","Siedestoß","Glutgelee","Hat sich in einem alten Kochtopf eingenistet. Wenn der Deckel klappert, ist die Suppe fertig.","Feuer"],
["Stachelgelee","Schleime","schlund",4,"fan","Splitterschauer","Drusenspitze","In den Gängen des Schlunds frisst es Edelsteinabfälle. Ein abgebrochener Zacken wächst über Nacht nach.","Erde"],
["Schirmqualle","Schleime","ufer",2,"bolt","Salzperle","Schillerhaut","Bei Flut hebt der Wind sie über die Dünen. Mancher Fischer hat ihren Schirm schon für ein Segel gehalten.","Blitz"],
["Rotkappe","Pilzgeister","wald",1,"bite","Knollenhieb","Pfeffersporen","Wo zwei weiße Punkte auf dem Hut fehlen, hat ein Eichhörnchen genascht. Jetzt traut sie keinem Besucher mehr.","Natur"],
["Alraunensprössling","Wurzelgeister","wiese",2,"ring","Wurzelschrei","Sängerwurzel","Auf frischen Äckern hält sich das kleine Wesen an den Halmen fest. Erst die Stille verrät, dass es tief Luft holt.","Wind"],
["Schnappkelch","Fangpflanzen","wald",3,"twin","Doppelbiss","Kelchzahn","Er imitiert mit seinem Duft die Honigbrötchen der Bäckerei. Die Krümel vor ihm sind abgeworfene Zähne.","Gift"],
["Sonnenstachel","Schwarminsekten","wiese",1,"charge","Honiglanze","Sonnenwachs","Die Imker von Kleehagen lassen ihm jeden siebten Korb. An diesem Vertrag hängt der ganze Obstgarten.","Licht"],
["Erzschröter","Panzerkäfer","pass",3,"charge","Schaufelstoß","Erzhorn","Er schiebt verlorene Hufeisen in kleinen Haufen zusammen. Die Schmiede folgt ihm dafür bis hoch in den Pass.","Stahl"],
["Witwenspinne","Spinnentiere","gruft",4,"leap","Fadensprung","Grabseide","Ihre Fäden vibrieren sogar im Takt eines Herzschlags. Die leeren Häute im Gewölbe stehen dort schon seit dem letzten Winter.","Gift"],
["Sichelmantis","Schwarminsekten","wald",5,"twin","Gegenschnitt","Sichelblatt","Auf dem Ast über dem Weg faltet sie die Klingen zum Gebet. Unter ihr liegen lauter sauber halbierte Tannenzapfen.","Wind"],
["Wellenkneifer","Schalentiere","ufer",2,"bite","Zangenhieb","Gezeitenschere","Angelblei hält er für schmackhafte Muscheln. An den Schnüren hinter seinem Panzer erkennt man seinen Lieblingssteg.","Wasser"],
["Krönchenkröte","Amphibien","ufer",2,"leap","Bauchsprung","Krötengold","In Salzsteg erzählt man, sie sei ein verwunschener Prinz. Tatsächlich hat sie die Krone aus einem Puppentheater gestohlen.","Wasser"],
["Eilpostschnecke","Schnecken","wiese",1,"drain","Tintenraub","Siegelschleim","Ihre Schale trägt einen nie zugestellten Brief. Seit sie den Leim der Umschläge entdeckt hat, legt Ylvie die Post höher.","Äther"],
["Riffmeduse","Quallen","ufer",4,"ring","Nesselkranz","Blaues Nesselband","Ein Fischer maß ihre Fäden einmal mit der Armspanne. Seitdem misst er alles mit dem Ruder.","Blitz"],
["Sehstein","Augenwesen","ruine",4,"bolt","Blickstrahl","Fokuslinse","Die alten Torbögen haben keine Schlösser. Solange das Auge offen ist, brauchen sie auch keine.","Licht"],
["Bissiges Grimoire","Zauberbücher","ruine",5,"fan","Schnittseiten","Fliegendes Blatt","Ein Randvermerk warnt vor dem letzten Kapitel. Niemand hat es bisher geschafft, das Buch dort offen zu halten.","Äther"],
["Dochtspuk","Irrlichter","gruft",3,"drain","Lichtzehrung","Hohlflamme","Er leuchtet genau so hell wie die Laterne des Wanderers, den er zuletzt vom Weg gelockt hat.","Schatten"],
["Zwillingsgallert","Schleime","schlund",6,"twin","Wechselschlag","Doppelkern","Zwei Kerne teilen sich einen Körper und streiten selbst darüber, in welche Richtung sie fliehen sollen.","Eis"],
["Glockenmorchel","Pilzgeister","wald",5,"rain","Sporenläuten","Klangmyzel","Unter ihrem Hut schwingen hohle Messingglocken. Bei Nebel antworten ihr manchmal die Glocken der Stadt.","Gift"],
["Mondseidenspinner","Schwarminsekten","pass",6,"fan","Staubfächer","Mondseide","Die schimmernden Augenflecken täuschen selbst erfahrene Jäger. Das wirkliche Augenpaar sitzt unter zwei goldenen Fühlern.","Wind"],
["Ankerkrake","Kopffüßer","ufer",7,"slam","Grundbrecher","Ankerkette","Man zahlt in Hellerbucht gutes Geld für verlorene Anker. Dieses Exemplar hat bereits drei Angebote abgelehnt.","Wasser"],
["Sternenorakel","Augenwesen","riss",8,"rain","Sternenfall","Sternenlinse","Die kleineren Augen suchen den Himmel ab. Das große schaut stets dorthin, wo gerade ein Stern zu Boden fallen wird.","Äther"],
["König Platsch","Schleime","ufer",4,"ring","Königsflut","Perle der Gezeiten","Als die Flut eine Krone anspülte, krönte sich der größte Schleim im Hafenbecken selbst. Seitdem verlangt er Zoll in Form von Äpfeln.","Wasser"],
["Virdis, der Blütenrachen","Fangpflanzen","schlund",9,"rain","Dornenregen","Virdisblüte","Drei Mäuler teilen sich eine Wurzel tief unter dem Schlund. Wenn sie gleichzeitig blühen, regnet es an der Oberfläche rote Blätter.","Natur"]
]

const NIGHT=Color("181532")
const PEARL=Color("fff9df")
const LEAF=Color("25825b")
const LIME=Color("a7df48")
const TEAL=Color("0ab6b5")
const SKY=Color("51d7fe")
const LAVA=Color("fc4d45")
const VIOLET=Color("7940b9")
const FUCHSIA=Color("f33981")
const HOT=Color("fff98d",.37)
const ICE=Color("9effff",.24)
const PINK=Color("ff6199",.31)
const STEEL=Color("475372")
const WINE=Color("5a163f")

func _arc(points:Array,r:float,end:float,c:Color,n:int=7)->void:
	var segments:int=points.size()-1
	for j in segments:
		var w0:=lerpf(r,end,float(j)/segments)
		var w1:=lerpf(r,end,float(j+1)/segments)
		_rod(points[j],points[j+1],w0,w1,c,n)
		if j>0:_egg(points[j],w0,w0,w0,c,n)

func _eye(p:Vector3,w:float,tone:Color,angry:bool=false)->void:
	_egg(p,w,w*1.28,w*.79,NIGHT,10)
	_egg(p-Z*w*.24-Y*w*.12,w*.86,w*1.01,w*.67,tone,10)
	_egg(p-Z*w*.48+Y*w*.10,w*.59,w*.80,w*.50,NIGHT,10)
	_egg(p-Z*w*.94+Y*w*.46-X*w*.26,w*.24,w*.26,w*.16,PEARL)
	_egg(p-Z*w*.87-Y*w*.44+X*w*.38,w*.11,w*.11,w*.09,ICE,6)
	if angry:
		var s:=X*signf(p.x)
		_rod(p+(Y*.64-s*.72-Z*.67)*w,p+(Y*1.4+s*1.32-Z*.33)*w,w*.23,w*.08,NIGHT)

func _leaf(p:Vector3,tip:Vector3,w:float,c:Color,side:Vector3=Z)->void:
	var d:=tip-p
	var md:=p+d*.44+Y*w*.5
	var crosswise:=side.normalized()*w
	var ridge:=md-Z*w*.26+Y*w*.32
	for s in [-1,1]:
		var edge:Vector3=md+s*crosswise
		_tri(p,edge,ridge,c if s==1 else c.darkened(.19))
		_tri(ridge,edge,tip,c.lightened(.13) if s==1 else c)
	_arc([p,ridge,tip],w*.069,.002,c.lightened(.50),4)

func _crown(p:Vector3,w:float)->void:
	_form(p,[[0,w,w],[w*.32,w*1.12,w*1.12]],GOLD,12)
	_rod(p,p+Y*w*.1,w*1.04,w*1.08,SUN,12)
	for k in 8:
		var radial:=Vector3(sin(k*PI/4),0,-cos(k*PI/4))
		var v:=p+radial*w+Y*w*.23
		var b:=p+radial*w*1.25+Y*w*(1.15 if k%2==0 else .8)
		_rod(v,b,w*.32,w*.04,GOLD)
		_egg(b,w*.135,w*.135,w*.135,SUN)
		_gem(v+radial*w*.25+Y*w*.09,w*.126,w*.27,w*.126,PINK if k%2==0 else ICE)

func _bubble(p:Vector3,w:float,c:Color,highlight:Color,i:int)->void:
	_form(p,[[-.66*w,.66*w,.68*w],[-.55*w,.91*w,.85*w],[-.34*w,w,.94*w],[.04*w,.89*w,.83*w],[.36*w,.69*w,.68*w],[.56*w,.4*w,.37*w],[.62*w,.13*w,.12*w]],c,16)
	_form(p,[[-.67*w,.65*w,.65*w],[-.56*w,.92*w,.86*w],[-.39*w,1.001*w,.94*w],[-.24*w,.99*w,.93*w]],c.lightened(.18),16)
	for s in [-1,1]:
		var v:=X*float(s)
		_eye(p+(v*.310-Y*.001-Z*.812)*w,w*.133,highlight,i in [0,2,23])
		_egg(p+(v*.509-Y*.176-Z*.785)*w,w*.105,w*.036,w*.03,Color("fd92ac"))
		_egg(p+(v*.56+Y*.29-Z*.46)*w,w*.076,w*.05,w*.06,PEARL)
	_egg(p+(-Z*.939-Y*.190)*w,w*.106,w*.113,w*.049,WINE,10)
	_egg(p+(-Z*.985-Y*.253)*w,w*.083,w*.052,w*.02,Color("ff887f"))
	_arc([p+(-X*.56+Y*.27-Z*.49)*w,p+(-X*.44+Y*.397-Z*.49)*w,p+(-X*.26+Y*.49-Z*.455)*w],w*.066,w*.033,ICE)
	for j in 17:
		var u:=float(j)*2.399
		var v:=Vector3(cos(u)*.985,-.425+cos(6.7*j)*.07,sin(u)*.927)*w
		_gem(p+v,w*.033,w*.042,w*.033,highlight if j%3==0 else SUN)

func _ooze(i:int)->void:
	_part("belly")
	if i==18:
		_egg(Y*.26,.94,.28,.59,TEAL,14)
		for s in [-1,1]:
			var p:=Vector3(.428*s,.56,.05*s)
			_part("head"+str(s),p-Y*.33)
			_bubble(p,.617,Color("1678c7") if s==-1 else Color("28d4ca"),ICE,i)
			for j in 3:
				_gem(p+Y*.36+Vector3(s*.14*j,0.,.016*j),.094,.32-.064*j,.115,ICE if j%2==0 else SKY)
		return
	var w:float={0:.56,1:.63,2:.72,23:1.28}[i]
	var p:=Y*(w*.67+(.25 if i==1 else 0.))
	var c:Color={0:Color("118ee7"),1:Color("ff5f24"),2:VIOLET,23:Color("1555ca")}[i]
	_bubble(p,w,c,ICE if i!=1 else HOT,i)
	if i==1:
		_form(O,[[.02,.45,.45],[.12,.66,.66],[.395,.705,.705],[.41,.63,.63]],STEEL,14)
		_rod(Y*.36,Y*.41,.72,.72,Color("c2774a"),14)
		for s in [-1,1]:
			_square(Vector3(s*.75,.34,0),.32,.11,.24,NIGHT)
			for j in 3:_egg(Vector3(.19*s,.15+.04*j,-.647),.022,.025,.02,SUN)
		_part("hat",p+Y*w*.55)
		_rod(p+Y*.337,p+Y*.433,.47,.25,STEEL,12)
		_egg(p+Y*.478,.107,.079,.107,BROWN)
		for k in 4:
			_gem(p+Vector3(cos(1.63*k)*.32,.64+.14*sin(k*5.),sin(1.63*k)*.24),.036,.112,.036,HOT)
	elif i==2:
		for j in 11:
			var v:=Vector3(sin(j*.46-2.3),.54+.33*cos(j*2.7),cos(j*.46-2.3))
			var tip:=p+v*.93
			_rod(p+v*.36,tip,.11,.104,Color("cf65ef"),5)
			_rod(tip,tip+v*.17,.104,0,Color("ffadf6",.63),5)
	else:
		_part("hat",p+Y*w*.52)
		if i==0:
			var b:=p+Y*.468
			_rod(p+Y*.28,b,.031,.021,LEAF)
			for s in [-1,1]:
				_leaf(b,b+Vector3(.34*s,.14-.067*s,.07),.13,LIME if s==1 else Color("63bb3e"),Vector3(0,1,.6))
		else:
			_crown(p+Y*w*.54,.466)
			for s in [-1,1]:
				var v:=Vector3(1.41*s,.71,.24)
				_part("fist"+str(s),v)
				_egg(v,.34,.47,.35,Color("2689eb"))
				_rod(v-Y*.19,v-Y*.08,.37,.38,GOLD,10)
				_gem(v-Y*.143-Z*.367,.09,.122,.06,PINK)
				for k in 3:_egg(v+Vector3(.17*(k-1),.29,-.13),.108,.215,.11,SKY)

func _plant(i:int)->void:
	_part("root")
	var cap:=i in [4,19]
	var snap:=i in [6,24]
	var head:=Y*(.64 if cap else .58)
	for s in [-1,1]:
		var f:=X*float(s)
		_egg(f*.155+Y*.107-Z*.044,.139,.11,.21,BROWN if cap else LEAF)
		_arc([f*.10+Y*.28,f*.13+Y*.17,f*.33+Y*.048+Z*.16],.11,.018,Color("d9a367") if i==5 else LEAF)
	for k in 9:
		var radial:=Vector3(sin(k*TAU/9),0,cos(k*TAU/9))
		_leaf(Y*.12,Y*(.127+.088*cos(k*8.))+radial*(.69 if snap else .43),.16 if snap else .107,LEAF if k%2==0 else LIME,radial.cross(Y))
	if snap:
		for j in ([-1,0,1] if i==24 else [0]):
			var p:=Vector3(.82*j,1.39-.40*absf(j),.25*absf(j))
			_part("neck"+str(j),Y*.16)
			_arc([Y*.13,p*.33+Z*.09,p*.69+Z*.23,p+Z*.09],.144,.079,LEAF,9)
			for s in [-1,1]:
				var v:=X*float(s)
				_leaf(p*.51+Z*.175,p*.52+Z*.09+v*.49+Y*.18,.13,LIME,Vector3(0,1,1))
				for k in 5:
					var f:=Vector3(sin(k*PI/5+PI/10),cos(k*PI/5+PI/10),0)*0.69
					f.x*=s
					_leaf(p+Z*.12,p+f+Z*.30,.20,FUCHSIA if k%2==0 else LAVA,f.cross(Z))
			var jaw:=p-Y*.10
			_egg(p,.429,.355,.39,LAVA,12)
			_egg(jaw-Z*.22,.39,.27,.249,WINE,12)
			for s in [-1,1]:
				_eye(p+Vector3(s*.183,.137,-.287),.081,HOT,true)
				_rod(jaw+Vector3(s*.315,.13,-.312),jaw+Vector3(s*.23,-.047,-.51),.056,.002,PEARL)
			for k in 9:
				var u:float=.279*sin((k-4)*.36)
				var d:=Vector3(u,.114-.49*u*u,-.447+1.3*u*u)
				_rod(jaw+d,jaw+d-Y*(.122 if k%2==0 else .071)-Z*.045,.04,0,PEARL)
			_part("jaw"+str(j),jaw,"neck"+str(j))
			_egg(jaw-Y*.205-Z*.185,.373,.11,.315,Color("b32456"),10)
			_egg(jaw-Y*.148-Z*.29,.204,.073,.19,Color("ff6987"))
			for k in 7:
				var u:=float(k-3)*.084
				var d:=Vector3(u,-.162,-.424+1.46*u*u)
				_rod(jaw+d,jaw+d+Y*.114-Z*.081,.034,0,PEARL)
		return
	var c:=Color("ffdc9a") if cap else Color("de8742")
	_form(O,[[.128,.168,.172],[.35,.257,.206],[.61,.297,.274],[.78,.261,.213]],c,12)
	for s in [-1,1]:
		var f:=X*float(s)
		_eye(head+f*.132-Z*.232-Y*.097,.061,TEAL,i==19)
		_egg(head+f*.19-Z*.212-Y*.18,.059,.022,.023,Color("fa7055"))
		_part("fist"+str(s),Y*.381+f*.20)
		_arc([Y*.381+f*.20,Y*.305+f*.332,Y*.427+f*.411-Z*.103],.082,.054,c)
		_egg(Y*.427+f*.411-Z*.103,.084,.093,.099,BROWN if cap else LEAF)
	_egg(head-Y*.196-Z*.26,.036,.044,.014,WINE)
	_part("hat",head)
	if cap:
		var h:=.882 if i==19 else .47
		_form(head,[[0,.46,.46],[.096,.62,.62],[.148,.59,.59]],PEARL,16)
		_form(head,[[.078,.625,.625],[.16,.65,.65],[h*.70,.39,.39],[h,.09,.09]],VIOLET if i==19 else LAVA,16)
		for k in 13:
			var v:=Vector3(cos(k*TAU/13),0,sin(k*TAU/13))
			_egg(head+v*.51+Y*(.096+h*.29),.058,.064,.058,HOT if i==19 else PEARL)
			_rod(head+v*.295,head+v*.59+Y*.08,.013,.018,Color("e69862"))
			if i==19 and k%2==1:
				_rod(head+v*.555+Y*.11,head+v*.555-Y*.11,.013,.017,GOLD)
				_rod(head+v*.555-Y*.064,head+v*.555-Y*.23,.051,.116,GOLD,9)
				_egg(head+v*.555-Y*.247,.048,.045,.048,HOT)
		_egg(head+Y*h,.119,.039,.127,HOT if i==19 else PEARL)
		if i==19:_crown(head+Y*h,.114)
	else:
		for j in 8:
			var v:=Vector3(sin(j*.7854),0,cos(j*.7854))
			_leaf(head+Y*.063,head+v*(.44 if j%2==0 else .22)+Y*(.42+.222*(j%2)),.155,LEAF if j%2==0 else LIME,v.cross(Y))
		for k in 6:_egg(head+Y*.607+Vector3(cos(k)*.109,sin(k)*.109,-.13),.089,.09,.065,PEARL)
		_egg(head+Y*.607-Z*.18,.092,.084,.079,GOLD)

func _bug(i:int)->void:
	var fly:=i in [7,20]
	var spider:=i==9
	var mantis:=i==10
	var c:Color={7:GOLD,8:Color("254597"),9:Color("38204e"),10:Color("62af41"),20:Color("6962cf")}[i]
	var trim:Color={7:BROWN,8:Color("64cedc"),9:Color("ea3172"),10:LIME,20:ICE}[i]
	var p:=Y*(.89 if fly else (.45 if mantis else .36))
	_part("thorax",p)
	_egg(p,.31,.296,.36,c,12)
	var abdomen:=p+Vector3(0,.038,.39)
	_egg(abdomen,.406,.362,.525,c if i!=9 else NIGHT,12)
	if i in [8,9]:
		for s in [-1,1]:
			_egg(abdomen+X*(s*.177),.247,.386,.524,c,10)
			for j in 3:
				_gem(abdomen+Vector3(.233*s,.357-.027*j,.13*j),.051,.059,.087,trim)
	else:
		for j in 3:
			_rod(abdomen+Z*(.112*j),abdomen+Z*(.112*j+.073),.385-.012*j,.38-.012*j,trim if j%2==0 else c,12)
		_rod(abdomen+Z*.45,abdomen+Z*.77,.098,.002,NIGHT)
	var head:=p-Z*.322+Y*(.61 if mantis else .063)
	if mantis:_arc([p,head+Y*.04],.124,.103,c)
	_egg(head,.337,.273,.266,c,12)
	for s in [-1,1]:
		var f:=X*float(s)
		_eye(head+f*.204-Y*.005-Z*.183,.108 if !spider else .081,trim if i!=7 else SKY,i in [8,9,10])
		if spider:
			for j in 2:_eye(head+f*(.081+.092*j)+Y*.154-Z*(.185-.042*j),.047,PINK)
		else:
			var tip:=head+f*.32+Y*.575
			_arc([head+f*.076+Y*.149,head+f*.162+Y*.41,tip],.034,.009,NIGHT)
			_egg(tip,.046,.061,.042,trim)
		_arc([head+f*.106-Y*.145-Z*.116,head+f*.14-Y*.205-Z*.264,head+f*.071-Y*.27-Z*.41],.052,.003,PEARL)
		if fly:
			_part("wing"+str(s),p+f*.106+Y*.13)
			for j in 2:
				var base:=p+f*.079+Y*.146+Z*(j*.16)
				var axis:=f*(1.17-.31*j)+Y*(.73-j*.90)+Z*(.115+j*.50)
				var side:=Vector3(.19*s,-.39,.18).normalized()
				var w:=.326 if i==20 else .219
				var outer:=base+axis
				_leaf(base,outer,w*1.28,trim if i==20 else SKY,side)
				_leaf(base-Z*.021,base+axis*.85-Z*.021,w,c if i==20 else PEARL,side)
				_rod(base,outer,.026,.004,PEARL)
				if i==20:
					var mark:=base+axis*.68-Z*.12
					_egg(mark,.18,.176,.045,NIGHT,10)
					_egg(mark-Z*.037,.129,.125,.02,TEAL,10)
					_gem(mark-Z*.066,.078,.115,.016,HOT)
		if mantis:
			var shoulder:=head+f*.137-Y*.218
			_part("fist"+str(s),shoulder)
			var joint:=shoulder+f*.455-Z*.157
			var apex:=joint+Y*.374-Z*.269
			_rod(shoulder,joint,.079,.059,LEAF)
			_rod(joint,apex,.095,.041,LIME)
			_rod(apex,joint-Z*.533,.081,.017,PEARL)
			for j in 5:
				var point:=apex.lerp(joint-Z*.533,j*.189)
				_rod(point,point+Z*.115-Y*.052,.038,0,LINEN)
		for j in (4 if spider else (2 if mantis else 3)):
			var offset:=float(j)*.24
			var v:=p+f*.177+Z*(offset-.185)
			var elbow:=v+f*(.46+.075*sin(j*2.7))+Y*(.25 if !fly else -.13)+Z*(offset-.276)
			var toe:=elbow+f*.223-Y*(elbow.y-.032 if !fly else .198)+Z*(offset-.23)
			_part("leg"+str(s)+"_"+str(j),v)
			_rod(v,elbow,.058,.044,NIGHT)
			_egg(elbow,.064,.068,.07,trim)
			_rod(elbow,toe,.055,.013,NIGHT)
			_rod(elbow.lerp(toe,.39),elbow.lerp(toe,.55),.055,.046,c)
	if i==8:
		_arc([head-Z*.15,head-Z*.493+Y*.067,head-Z*.583+Y*.357],.092,.033,trim)
		for s in [-1,1]:
			_rod(head-Z*.583+Y*.30,head-Z*.665+Y*.422+X*(.12*s),.051,.003,SILVER)

func _coast(i:int)->void:
	var crab:=i==11
	var frog:=i==12
	var snail:=i==13
	var squid:=i==21
	var p:=Y*(.37 if crab else (.286 if snail else (.365 if frog else 1.03)))
	var c:Color={3:Color("ee64a8"),11:Color("d73b24"),12:Color("6cb138"),13:Color("5bb89e"),14:Color("3169d7"),21:Color("8941b4")}[i]
	_part("mantle",p)
	if crab or frog:
		_egg(p,.483,.282,.366,c,12)
		_egg(p-Y*.12-Z*.107,.39,.189,.306,Color("ffcc80"),12)
		for s in [-1,1]:
			var f:=X*float(s)
			var v:=p+f*.23+Y*(.31 if crab else .246)-Z*.196
			_rod(p+f*.175,v,.093,.058,c)
			_egg(v,.149,.158,.135,c)
			_eye(v-Z*.081,.112,HOT)
			if crab:
				for k in 3:
					var v0:=p+f*.32+Z*(.18*k-.07)
					var v1:=v0+f*(.36+.07*sin(k*2.7))+Y*.082
					_part("leg"+str(s)+"_"+str(k),v0)
					_arc([v0,v1,v1+f*.198-Y*.407+Z*(.22*k-.21)],.076,.012,c)
					_egg(v1,.091,.092,.084,Color("ff9747"))
				var pivot:=p+f*.355-Z*.157
				_part("fist"+str(s),pivot)
				var knuckle:=pivot+f*.376+Y*.099-Z*.346
				_arc([pivot,pivot+f*.309-Y*.113-Z*.152,knuckle],.092,.106,c)
				_egg(knuckle,.216,.239,.21,Color("fa6532"),10)
				for m in [-1,1]:
					var mid:Vector3=knuckle+f*(.167*m)+Y*.228
					_arc([knuckle,mid,knuckle+f*(.041*m)+Y*.365-Z*.134],.124,.008,Color("ff9c49"))
			else:
				var joint:=p+f*.27+Z*.173
				_part("leg"+str(s)+"_0",joint)
				var foot:=joint+f*.215-Y*.283-Z*.228
				_egg(joint+f*.127-Y*.074,.213,.233,.251,c)
				_rod(joint+Y*.063,foot,.101,.055,LIME)
				_arc([p+f*.169-Z*.166,p+f*.258-Z*.26-Y*.174,foot-f*.26-Z*.225],.085,.06,c)
				for k in 3:
					var end:=foot-Z*.121+X*((k-1)*.063)
					_rod(foot,end,.03,.021,LEAF)
					_egg(end,.045,.033,.049,LIME)
					_egg(end-f*.26-Z*.205,.038,.03,.05,LIME)
		if frog:
			_arc([p+Vector3(-.175,.028,-.296),p+Vector3(0,-.021,-.384),p+Vector3(.175,.028,-.296)],.016,.016,WINE)
			for s in [-1,1]:
				_egg(p+Vector3(s*.088,.116,-.30),.022,.028,.021,NIGHT)
			_part("hat",p+Y*.233)
			_crown(p+Y*.233,.124)
		return
	if snail:
		_egg(p-Y*.172,.275,.109,.715,c,12)
		_egg(p+Y*.193+Z*.129,.375,.49,.503,BROWN,14)
		for s in [-1,1]:
			var prev:Vector3=p+Z*.126+X*(s*.38)+Y*.196
			for j in 17:
				var tip:=p+Z*.126+Y*.196+Vector3(s*(.381-.009*j),sin(j*.612)*.024*j,cos(j*.612)*.024*j)
				_rod(prev,tip,.036,.034,GOLD,6)
				prev=tip
		_square(p+Y*.655+Z*.158,.523,.065,.336,PEARL)
		_square(p+Y*.655+Z*.158,.072,.077,.349,LAVA)
		_gem(p+Y*.676+Z*.13,.09,.066,.094,RED)
		_part("neck0",p-Y*.13-Z*.37)
		p-=Z*.478
		_egg(p,.26,.273,.221,c)
		_egg(p+Y*.047-Z*.205,.081,.052,.022,NIGHT)
		_egg(p+Y*.021-Z*.221,.043,.027,.014,LAVA)
		for s in [-1,1]:
			_egg(p+Vector3(s*.146,.096,-.167),.038,.021,.022,Color("ff8970"))
		for s in [-1,1]:
			var v:=p+Vector3(s*.207,.421,-.138)
			_rod(p,v,.057,.032,c)
			_eye(v,.086,HOT)
		return
	var w:=.63 if squid else (.46 if i==3 else .54)
	_egg(p+Y*.095,w,.84*w,w,c,14)
	_form(p,[[-.33*w,w*1.05,w*1.05],[-.20*w,1.19*w,1.19*w],[.04*w,1.076*w,1.076*w]],c.lightened(.36),16)
	for j in 16:
		var b:=Vector3(cos(j*PI/8),0,sin(j*PI/8))
		_gem(p+b*w*1.092-Y*w*.238,w*.091,w*.149,w*.091,ICE if i==14 else HOT)
	for s in [-1,1]:_eye(p+Vector3(.34*s,.245,-.916)*w,.177*w,ICE if i==14 else HOT,squid)
	if i==14:
		for k in 6:
			var dir:=Vector3(sin(k*PI/3),0,cos(k*PI/3))
			var tip:=p+dir*.379+Y*(.60+.183*(k%2))
			_rod(p+dir*.268+Y*.37,tip,.05,.024,SKY)
			_gem(tip,.061,.14,.061,ICE)
			_rod(p+dir*.47-Y*.147,p+dir*.676-Y*.278,.076,.02,GOLD)
	if squid:
		_rod(p-Z*.59,p-Z*.819,.144,.085,Color("fa8846"))
		_rod(p-Z*.811,p-Z*.828,.059,.055,NIGHT)
	else:
		for j in 6:
			var v:=Vector3(cos(j*PI/3),0,sin(j*PI/3))
			_arc([p+Y*w*.997,p+Y*w*.747+v*w*.744,p+v*w*1.145],.03,.009,ICE if i==14 else SUN)
	for j in (8 if squid else 7):
		var dir:=Vector3(sin(j*PI*.25),0,cos(j*PI*.25))
		var b:=p+dir*w*.63-Y*w*.245
		_part("tendril"+str(j),b)
		var hand:=b+dir*(.776 if squid else .15)-Y*(.707 if squid else (.49+.186*cos(j*4.)))
		var turn:=hand+(dir*.24+Y*(.33+.18*sin(2.4*j)) if squid else dir*.066)
		_arc([b,b+dir*(.19 if squid else .05)-Y*.417,hand,turn],.155 if squid else .057,.021,c)
		_egg(turn,.05,.089,.045,ICE if i!=21 else FUCHSIA)
		if squid:
			for k in 4:
				var v:=hand.lerp(turn,k*.242)
				_egg(v-dir*.057,.062,.047,.061,PINK)
			if j==5:
				_rod(turn-Y*.27,turn+Y*.411,.047,.047,STEEL)
				_rod(turn-X*.176+Y*.257,turn+X*.176+Y*.257,.04,.04,SILVER)
				for s in [-1,1]:
					_arc([turn-Y*.246,turn+X*(.222*s)-Y*.172,turn+X*(.255*s)],.057,.011,STEEL)

func _arcane(i:int)->void:
	var p:=Y*1.123
	_part("relic",p)
	if i==16:
		_square(p,.93,.197,.566,LINEN)
		_square(p-Y*.116,.991,.055,.617,WINE)
		_square(p+Z*.294,.991,.241,.077,BROWN)
		for s in [-1,1]:
			for j in 3:_rod(p+Vector3(s*(.082+.116*j),-.014,-.265),p+Vector3(s*(.082+.116*j),.217,-.301),.046,0,PEARL)
			_part("wing"+str(s),p+X*(.43*s))
			var f:=X*float(s)
			for k in 6:
				_leaf(p+f*.41,p+f*(1.135-.067*k)+Y*(.56-.162*k)+Z*(.091*k),.119,LINEN if k%2==0 else PEARL,Y)
		_part("jaw0",p+Z*.281)
		_square(p+Y*.258-Z*.017,.917,.151,.583,PEARL)
		_square(p+Y*.35-Z*.017,.994,.065,.615,WINE)
		_square(p+Y*.125,.85,.132,.52,NIGHT)
		for s in [-1,1]:
			_square(p+X*(s*.39)+Y*.278-Z*.023,.08,.23,.618,GOLD)
			_eye(p+Y*.297+X*(s*.151)-Z*.308,.095,HOT,true)
		return
	if i==17:
		_rod(p-Y*.244,p+Y*.189,.218,.268,Color("ffa336",.3),7)
		_rod(p-Y*.376,p-Y*.222,.145,.32,STEEL,7)
		_rod(p+Y*.187,p+Y*.394,.386,.088,STEEL,7)
		for j in 7:
			var v:=Vector3(sin(j*TAU/7),0,cos(j*TAU/7))
			_rod(p-Y*.254+v*.241,p+Y*.19+v*.287,.023,.023,GOLD)
			_gem(p+v*.193-Y*.403,.043,.115,.039,PINK)
		for s in [-1,1]:_eye(p+Vector3(.089*s,.017,-.253),.058,PINK)
		_part("hat",p+Y*.38)
		_arc([p+Y*.34,p-X*.105+Y*.56,p+Y*.697,p+X*.105+Y*.56,p+Y*.34],.024,.028,GOLD)
		return
	var big:=i==22
	_egg(p,.438,.435,.409,NIGHT,12)
	_eye(p-Z*.255,.254,PINK if big else ICE)
	for j in 12:
		var f:=Vector3(cos(j*PI/6),sin(j*PI/6),0.)
		_rod(p+f*.351,p+f*(.53 if j%2==0 else .449)-Z*.209,.085,.016,GOLD)
	for s in [-1,1]:
		var f:=X*float(s)
		_part("wing"+str(s),p+f*.336)
		for j in 5:
			var tip:=p+f*(.666+.10*j)+Y*(.60-.203*j)+Z*(.173-.03*j)
			_leaf(p+f*.23,tip,.117,VIOLET if big else TEAL,Y)
			_gem(tip,.046,.078,.057,PINK if big else ICE)
	if big:
		_part("wheel",p)
		var last:=p+X*.891
		for j in range(1,33):
			var next:=p+Vector3(cos(j*PI/16),sin(j*PI/16),0)*.891
			_rod(last,next,.022,.022,GOLD)
			last=next
			if j%4==0:_eye(next-Z*.145,.111,PINK)
	else:
		_gem(p-Y*.498,.144,.335,.16,SKY)

func sculpt(i:int)->void:
	if i in [0,1,2,18,23]:_ooze(i)
	elif i in [4,5,6,19,24]:_plant(i)
	elif i in [7,8,9,10,20]:_bug(i)
	elif i in [3,11,12,13,14,21]:_coast(i)
	else:_arcane(i)

func animate(i:int,t:float,phase:float,motion:float,hit:float)->void:
	var fly:=i in [3,7,14,15,16,17,20,22]
	var soft:=i in [0,1,2,4,5,12,18,19,23]
	var run:=sin(phase)*motion
	var breath:=sin(t*3.1)
	var size:float={4:.94,6:.89,7:.64,19:1.35,20:1.19,21:1.32,22:1.37,24:1.74}.get(i,1.)
	var height:=1.+(.04*breath+.117*absf(run)-.18*hit if soft else .014*breath)
	body.scale=Vector3(1./sqrt(height),height,1./sqrt(height))*size
	body.position=Vector3(0,.098*breath if fly else (.153*absf(run)+.181*hit if soft else .025*absf(run)),-hit*.228)*size
	body.rotation=Vector3(-.121*hit,run*.06,.047*run)
	for key:String in rig:
		var n:Node3D=rig[key]
		var side:float=-1. if key.contains("-") else 1.
		if key.begins_with("wing"):n.rotation.z=side*(.43*sin(t*(17.0 if i==7 else 5.2))+.28*hit)
		elif key.begins_with("leg"):n.rotation.x=side*run*(.358 if key.ends_with("0") or key.ends_with("2") else -.358)
		elif key.begins_with("fist"):n.rotation.x=side*.178*breath-hit*.98+run*side*.22
		elif key.begins_with("neck"):n.rotation=Vector3(-.373*hit+.037*breath,.092*sin(t+side),.093*side*sin(t*2.1+side))
		elif key.begins_with("jaw"):n.rotation.x=(.363 if i==16 else -.19)+(.061*breath)+(1. if i==16 else -1.)*(.172-.24*hit)
		elif key.begins_with("head"):n.rotation.z=.123*sin(t*3.7)*side-.09*side
		elif key.begins_with("tendril"):n.rotation.x=sin(t*3.+int(key.right(1)))*.21+hit*.42
		elif key=="hat":n.rotation.z=.148*breath+.236*run+.21*hit
		elif key=="wheel":n.rotation.z=t*.55
