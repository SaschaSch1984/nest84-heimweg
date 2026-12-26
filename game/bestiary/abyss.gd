extends "res://bestiary/base.gd"
## Die verlassene Münze und der Hof unter Tage.
const LIST = [
	["Zollgerippe","Knochenwachen","ruine",3,"bite","Säbelzoll","Gelochter Zollpfennig","Die Hand unter dem Schild hält noch immer einen Pfennig fest. Niemand hat je das Wechselgeld abgeholt.","Stahl"],
	["Fahlbogner","Knochenwachen","pass",4,"bolt","Knochensehne","Pfeife aus Bein","Vor jedem Schuss pfeift der Wind durch die hohlen Schäfte im Köcher. Die Maultiere der Passstraße kennen den Ton.","Wind"],
	["Grabungsmeister","Knochenwachen","gruft",4,"slam","Spatensturz","Schlüssel zur Totenkasse","Er gräbt nach einer Kasse, die er selbst vergraben hat. Jede Nacht beginnt er ein Grab weiter links.","Erde"],
	["Kalkpriester","Knochenwachen","gruft",6,"drain","Letzte Salbung","Kreidehostie","Seine Litanei endet stets einen Namen zu früh. Er hält den letzten Platz im Totenbuch für seinen nächsten Gast frei.","Schatten"],
	["Kupferknecht","Konstrukte","ruine",3,"twin","Doppelprägung","Prägestempel","Der Münzmeister ließ zwei Hämmer anbringen, einen für jede Seite des Geldstücks. Nun schlägt der Knecht nach allem, was glänzt.","Stahl"],
	["Leere Pike","Bannrüstungen","pass",4,"charge","Spießgang","Wachssiegel der Passwache","Vor dem verfallenen Tor hebt sich ein Visier. Dahinter weht Schnee durch den leeren Helm.","Eis"],
	["Schlackengolem","Golems","schlund",7,"slam","Tiegelbruch","Noch warme Schlacke","Er legt die Hände um erloschene Schmelzöfen und wartet auf ein Glimmen. Selbst seine Schritte hinterlassen Brandmale.","Feuer"],
	["Eisgrat","Golems","pass",5,"fan","Splitterfächer","Raureifkern","Der Golem wächst mit jedem Schneesturm. Wenn die Sonne zurückkehrt, schleudert er seine brüchige Kruste ins Tal.","Eis"],
	["Dochtgeist","Irrseelen","ufer",2,"bolt","Flackerfunke","Docht aus Seide","Die Fährleute zählen abends ihre Lichter. Brennt am Ufer eines zu viel, bleiben die Boote an Land.","Feuer"],
	["Klagefrau","Irrseelen","ruine",5,"ring","Hohler Ton","Rissige Stimmgabel","Ihr Lied beginnt als leises Summen zwischen den Steinen. Der letzte Ton rüttelt Staub aus den Fugen.","Wind"],
	["Kettenlotse","Irrseelen","ufer",4,"leap","Ankersprung","Kettenglied vom Grund","Der Lotse band sich einst an den Mast, um im Sturm Kurs zu halten. Noch heute folgt der Anker jedem seiner Sprünge.","Wasser"],
	["Seidenschleier","Irrseelen","gruft",6,"rain","Sterntau","Nachtschleier","Der Schleier trägt die Muster alter Trauerkleider. Seine Flügel werfen drei kalte Lichtflecken auf den Stein.","Äther"],
	["Wegezolltruhe","Mimiken","ruine",4,"bite","Schnappschloss","Federnder Goldzahn","Das Schloss schmatzt leise, sobald jemand nach dem Deckel greift. Ein Händler schwört, es erkenne ihn am Geschmack seines Handschuhs.","Erde"],
	["Buch der hungrigen Namen","Mimiken","gruft",5,"fan","Scherenschnitt","Hungriges Lesezeichen","Wer das Buch aufschlägt, findet auf der ersten Seite seinen eigenen Namen. Zur zweiten Seite kommt selten jemand.","Äther"],
	["Wandersarg","Mimiken","schlund",7,"charge","Leichenzug","Sargnagel aus Silber","Ein Klopfen wandert nachts die Stufen hinab. Es stammt von den Riegeln, die verzweifelt den Deckel festhalten.","Schatten"],
	["Runenauge","Sphären","ruine",5,"bolt","Starrer Blick","Geschliffene Iris","Die früheren Münzprüfer hielten falsches Gold vor seine Linse. Selbst ein verirrter Sonnenstrahl weckt den alten Prüfer.","Licht"],
	["Stundendieb","Sphären","gruft",6,"drain","Geliehene Zeit","Korn aus der letzten Stunde","Der Sand im Glas steigt aufwärts, solange ein Herz in der Nähe schlägt. Erst in völliger Stille fällt er wieder.","Äther"],
	["Irrgestirn","Sphären","riss",8,"ring","Bannumlauf","Splitter eines kleinen Mondes","In der Messingkugel dreht sich ein Himmel mit zwei Monden. Bei jeder Finsternis erzittert der äußere Ring.","Blitz"],
	["Ritter der Hohlmark","Knochenwachen","gruft",6,"twin","Zweifacher Eid","Hohlmarker Wappenspange","Das rote Banner blieb am Grab zurück. Der Ritter trägt seitdem einen Fetzen davon am Helm und sucht die andere Hälfte.","Stahl"],
	["Glockenbrecher","Golems","ruine",6,"ring","Vespergeläut","Glockenbronze","Die Glocke im Brustkorb stammt aus einem versunkenen Kloster. Beim letzten Schlag antworten die Türme auf der anderen Seite des Sees.","Licht"],
	["Henker ohne Gesicht","Irrseelen","schlund",8,"fan","Fallbeilkante","Schwarzer Richtstein","Er flüstert vor jedem Schlag ein Urteil in seine Kapuze. Von drinnen kommt ein zweites Flüstern zurück.","Schatten"],
	["Prismengarde","Bannrüstungen","riss",9,"leap","Glassturz","Prismatische Parierstange","In jeder Facette der Rüstung spiegelt sich ein anderer Saal. Die Garde hält die Türen zu allen zugleich geschlossen.","Äther"],
	["Schatzschlund","Mimiken","schlund",8,"rain","Münzhagel","Gezackter Kronreif","Er fraß den Inhalt der Schatzkammer mitsamt der Krone. Nur wenn er lacht, kommt ein Teil des Goldes wieder ans Licht.","Gift"],
	["Veyl, der letzte Lich","Totenhof","gruft",7,"rain","Requiem der Drei","Veyls Seelenkamee","Drei Schreiber strichen Veyls Namen aus den Registern. Nun ruft er sie bei jeder Krönung einzeln zum Dienst.","Schatten"],
	["Orun, die Weltenuhr","Uhrwerk","riss",10,"slam","Schlag der dreizehnten Stunde","Oruns Unruh","Orun baute die erste Uhr, die auch jenseits des Risses ging. Als sie zum dreizehnten Mal schlug, setzte er sich selbst als Pendel ein.","Blitz"]
]
const SOOT=Color("202039")
const BRASS=Color("bf7840")
const LIGHT=Color("fff1ba")
const RUST=Color("783e36")
const TEAL=Color("246477")
const SNOW=Color("b2eeff")
const PEARL=Color("eceff5")
const PURPLE=Color("522a72")
const VELVET=Color("942343")
const MOSS=Color("356853")
const WOOD=Color("905035")
const DUST=Color("9b7963")
const TIN=Color("68789b")
const HOLE=Color("100f22")
const GLOW=Color("5af9ff",.17)
const EMBER=Color("ff6124",.16)
const ROSE=Color("ff426b",.14)
const SUNLIT=Color("ffdc61",.23)
const AMETHYST=Color("cd74ff",.15)

func sculpt(i:int)->void:
	match i:
		0,1,2,3,18: _sentry(i)
		4,5,6,7,19,21,24: _giant(i)
		8,9,10,11,20,23: _veil(i)
		12,13,14,22: _mimic(i)
		_: _orrery(i)

# A filigree ring in the vertical plane. Tilt around Y for orbitals.
func _halo(p:Vector3,r:float,gauge:float,c:Color,turn:float=0.,steps:int=16)->void:
	var axis:=X.rotated(Y,turn)
	for j in steps:
		var axis_s:=TAU*j/steps
		var b:=TAU*(j+1)/steps
		_rod(p+(axis*cos(axis_s)+Y*sin(axis_s))*r,p+(axis*cos(b)+Y*sin(b))*r,gauge,gauge,c,5)

func _dial(p:Vector3,r:float,c:Color,has_hands:bool=false)->void:
	_rod(p,p-Z*.05,r,r*.97,BRASS,16)
	_rod(p-Z*.05,p-Z*.06,r*.87,r*.84,SOOT,16)
	p-=Z*.072
	for n in (12 if has_hands else 8):
		var axis_s:=TAU*n/(12. if has_hands else 8.)
		var d:=X*cos(axis_s)+Y*sin(axis_s)
		_rod(p+d*r*.64,p+d*r*.82,.019,.012,LIGHT,4)
	if has_hands:
		_rod(p,p+Vector3(.34,.66,0)*r,r*.07,r*.008,c,5)
		_rod(p,p+Vector3(-.44,.22,0)*r,r*.06,r*.01,c,5)
	_gem(p-Z*.025,r*.25,r*.35,.055,c)

func _crown(p:Vector3,r:float,c:Color)->void:
	_form(p,[[0,r*.91,r*.81],[r*.24,r,r*.88]],GOLD,12)
	for n in 9:
		var v:=Vector3(sin(n*TAU/9.),0,-cos(n*TAU/9.))*r
		var top:=p+v*1.12+Y*r*(.61 if n%3 else .98)
		_rod(p+v*.85,top,r*.24,.007,GOLD,4)
		_gem(top,.026,.046,.026,c)
		_gem(p+v*.958+Y*r*.17,.054,.072,.054,c)

func _skull(p:Vector3,c:Color)->void:
	_egg(p,.205,.202,.193,BONE,10)
	_form(p,[[-.215,.105,.09,-.057],[-.12,.154,.139,-.04],[-.043,.182,.145,-.028]],DUST)
	_square(p+Vector3(0,-.153,-.15),.204,.07,.07,HOLE)
	for j in 5:
		_square(p+Vector3((j-2)*.038,-.142,-.193),.031,.066,.03,BONE)
	for s:int in [-1,1]:
		var axis_s:Vector3=X*s
		_egg(p+axis_s*.088-Z*.153,.078,.073,.04,HOLE)
		_egg(p+axis_s*.084-Z*.192,.027,.039,.022,c)
		_rod(p+axis_s*.013-Z*.185+Y*.037,p+axis_s*.16-Z*.12+Y*.09,.027,.035,BONE)
		_egg(p+axis_s*.13-Y*.072-Z*.13,.052,.04,.05,BONE)
	_rod(p-Z*.181-Y*.104,p-Z*.193-Y*.028,.032,.006,HOLE,4)

func _shield(p:Vector3,r:float,c:Color)->void:
	_rod(p,p-Z*.09,r*.91,r,GOLD,12)
	_rod(p-Z*.09,p-Z*.13,r*.88,r*.84,c,12)
	for n in 8:
		var v:=X*cos(n*PI/4)+Y*sin(n*PI/4)
		_gem(p+v*.74*r-Z*.14,.021,.022,.021,LIGHT)
	_gem(p-Z*.143,r*.44,r*.71,.048,GOLD)
	_gem(p-Z*.182,r*.28,r*.44,.054,SOOT)
	_gem(p-Z*.223,r*.13,r*.26,.042,GLOW)

func _blade(p:Vector3,h:float,col:Color)->void:
	_rod(p-Y*.17,p+Y*.21,.031,.042,LEATHER)
	_gem(p-Y*.165,.048,.077,.048,GOLD)
	p+=Y*.167
	_form(p,[[0,.054,.027],[.12,.107,.04],[h*.83,.066,.027],[h,0,0]],col,6)
	_rod(p,p+Y*h*.82,.024,0,GLOW,4)
	for s:int in [-1,1]:
		_rod(p,p+X*s*.217+Y*.069,.053,.019,GOLD)
	_gem(p,.064,.082,.062,ROSE)

func _sentry(i:int)->void:
	var robe:=i==3
	var knight:=i==18
	var hue:Color={0:ROSE,1:GLOW,2:SUNLIT,3:AMETHYST,18:EMBER}[i]
	var cloth:Color={0:TEAL,1:MOSS,2:WOOD,3:PURPLE,18:VELVET}[i]
	_part("torso",Y*.82)
	_rod(Y*.74,Y*1.56,.058,.068,DUST)
	for j in 7:_rod(Y*(.84+j*.1),Y*(.9+j*.1),.086,.072,BONE,6)
	_egg(Y*.82,.223,.118,.121,BONE)
	for s:int in [-1,1]:
		var axis_s:Vector3=X*s
		_rod(Y*1.31,axis_s*.312+Y*1.355,.051,.056,BONE)
		for j in 4:
			var p:=Y*(1.025+j*.081)
			var q:=p+axis_s*(.188+j*.022)
			_rod(p+Z*.056,q,.029,.035,BONE)
			_rod(q,p-Z*.146-Y*.035,.035,.02,BONE)
	if robe or knight:
		_form(O,[[.68,.288,.202],[.99,.209,.151],[1.27,.327,.218],[1.407,.266,.175]],SOOT)
		_form(O,[[1.24,.32,.231],[1.43,.394,.24],[1.53,.252,.154]],cloth)
		_gem(Y*1.31-Z*.226,.093,.13,.057,GOLD)
		_gem(Y*1.31-Z*.267,.053,.074,.036,hue)
		if robe:
			_form(O,[[.15,.41,.29],[.86,.238,.179]],cloth,12)
			_form(O,[[.143,.427,.30],[.198,.404,.296]],GOLD,12)
			for s:int in [-1,1]:_rod(Vector3(s*.078,.14,-.28),Vector3(s*.06,.84,-.169),.028,.018,LIGHT)
			for j in 3:
				_gem(Y*(1.008+j*.073)-Z*(.166+j*.014),.018,.029,.026,GOLD)
		else:
			_form(Y*.819,[[-.311,.312,.176,.09],[-.057,.288,.17,.052],[.036,.257,.152,.025]],VELVET)
			_form(Y*.819,[[-.314,.32,.184,.09],[-.269,.311,.182,.087]],BRASS)
			for s:int in [-1,1]:
				_gem(Y*.656+X*s*.14-Z*.084,.044,.111,.044,GOLD)
	else:
		_form(Y*1.372,[[0,.235,.155],[.065,.219,.164],[.111,.176,.138]],cloth)
		_gem(Vector3(.193,1.30,.125),.1,.2,.068,cloth)
	_form(Y*.838,[[0,.237,.157],[.09,.242,.162]],LEATHER)
	_square(Y*.882-Z*.159,.118,.095,.044,GOLD)
	if i==1:
		_rod(Vector3(.2,.87,.148),Vector3(-.28,1.44,.162),.083,.112,WOOD)
		for j in 4:
			var end:=Vector3(-.52,1.62+j*.049,.15+j*.017)
			_rod(Vector3(-.225,1.40,.17),end,.013,.012,LIGHT)
			_gem(end,.039,.074,.02,RED)
	_part("head",Y*1.47,"torso")
	var p:=Vector3(0,1.637,-.069)
	_skull(p,hue)
	match i:
		0,18:
			_form(p,[[.067,.239,.237],[.154,.218,.221],[.248,.092,.102]],TIN)
			_form(p,[[.058,.249,.246],[.102,.242,.24]],BRASS)
			_square(p+Vector3(0,.068,-.236),.035,.152,.04,GOLD)
			if knight:
				for s:int in [-1,1]:
					var k:=p+X*s*.214+Y*.102
					_rod(k,k+X*s*.16+Y*.07,.094,.069,BRASS)
					_rod(k+X*s*.16+Y*.07,k+X*s*.23+Y*.36,.072,0,BONE)
				_form(p,[[.2,.06,.085],[.35,.098,.2,.09],[.45,.045,.112,.128]],RED)
				_rod(p+Vector3(0,.386,.261),p+Vector3(0,.136,.454),.101,.027,VELVET)
		1:
			_form(p,[[.07,.227,.221],[.193,.197,.191,.026],[.28,.071,.074,.19],[.24,0,0,.342]],MOSS)
			_rod(p+X*.165+Y*.136,p+X*.343+Y*.369+Z*.151,.044,.008,SUN)
		2:
			_form(p,[[.078,.378,.359],[.107,.351,.342],[.114,.221,.214],[.268,.167,.162]],LEATHER,12)
			_form(p,[[.115,.225,.218],[.16,.214,.208]],BRASS,12)
			_gem(p+Y*.149-Z*.225,.04,.045,.034,SUNLIT)
		3:
			_form(p,[[.069,.222,.234],[.227,.254,.175],[.514,.024,.044]],PURPLE)
			_rod(p+Y*.084-Z*.219,p+Y*.49-Z*.05,.039,.014,GOLD)
			_gem(p+Y*.208-Z*.19,.067,.102,.056,hue)
	for s:int in [-1,1]:
		var axis_s:Vector3=X*s
		var hip:=Y*.803+axis_s*.143
		var knee:=Y*.453+axis_s*.168-Z*.081
		var ankle:=axis_s*.193+Y*.11
		_part("leg"+str(s),hip)
		_rod(hip,knee,.041,.046,BONE)
		_egg(knee,.065,.067,.074,BONE)
		for f:int in [-1,1]:_rod(knee+X*.028*f,ankle+X*.025*f,.031,.026,BONE)
		_egg(ankle-Y*.039-Z*.069,.086,.065,.149,LEATHER)
		if knight or i==0:
			_rod(ankle,knee,.078,.103,TIN)
			_gem(knee-Z*.052,.099,.156,.095,BRASS)
		var upper:=Y*1.35+axis_s*.315
		var elbow:=Y*1.025+axis_s*.409-Z*.045
		var hand:=Y*1.01+axis_s*.427-Z*.351
		if i==1:
			hand=Vector3(-.102,1.326,-.27) if s==-1 else Vector3(.411,1.265,-.58)
			elbow=Vector3(-.472,1.278,-.023) if s==-1 else (upper+hand)*.5
		_part("arm"+str(s),upper,"torso")
		_rod(upper,elbow,.045,.051,BONE)
		_egg(elbow,.067,.069,.069,BONE)
		for f:int in [-1,1]:_rod(elbow+Y*f*.032,hand+Y*f*.022,.028,.022,BONE)
		_egg(hand,.069,.078,.064,BONE)
		for n in 3:_square(hand+Y*(n-1)*.039-Z*.055,.096,.031,.041,BONE)
		if robe or knight:
			_rod(upper,elbow,.105,.126,cloth)
			_egg(upper,.175,.146,.168,TIN if knight else cloth)
			_rod(upper-Y*.076,upper-Y*.047,.181,.177,GOLD)
		if s==1:
			match i:
				0,18: _shield(hand-Z*.038,.327 if i==0 else .449,cloth)
				1:
					for f:int in [-1,1]:
						var end:=hand+Y*f*.617+Z*.143-X*.216+X*.127*f
						var mid:=hand+Y*f*.333-Z*.051+X*.089*f
						_rod(hand,mid,.036,.024,BRASS)
						_rod(mid,end,.029,.012,WOOD)
						_rod(end,Vector3(-.102,1.326,-.27),.006,.005,LIGHT,4)
					var arrow:=hand+Vector3(-.102,1.326,-.27).direction_to(hand)*.24
					_rod(Vector3(-.102,1.326,-.27),arrow,.014,.013,WOOD)
					_gem(arrow,.042,.065,.056,GLOW)
				2,3:
					_halo(hand-Y*.102,.083,.012,BRASS,0.,8)
					var lamp:=hand-Y*.29
					_egg(lamp,.107,.133,.107,hue)
					for f:int in [-1,1]:_rod(lamp+Y*f*.142,lamp+Y*f*.107,.075,.132,BRASS)
					for f:int in [-1,1]:_rod(lamp+X*f*.102-Y*.109,lamp+X*f*.102+Y*.109,.014,.014,SOOT)
		elif i==0:_blade(hand,.601,SILVER)
		elif i!=1:
			_rod(hand-Y*.89,hand+Y*.944,.029,.031,WOOD)
			var tip:=hand+Y*.89
			if i==2:
				_form(tip,[[0,.053,.02],[.052,.165,.031],[.281,.165,.044],[.369,.036,.021]],TIN,6)
				_rod(tip,tip+Y*.283,.052,.011,BRASS)
			elif i==3:
				_halo(tip,.163,.029,GOLD)
				_gem(tip,.095,.147,.079,AMETHYST)
			else:
				_gem(tip+Y*.083,.079,.364,.062,SILVER)
				_form(tip,[[-.231,.043,.039,-.209],[-.091,.066,.15,-.157],[.114,.06,.139,-.143],[.185,.036,.018,-.203]],TIN,8,Basis(Y,1.067))
				_rod(tip-X*.253-Y*.172-Z*.138,tip-X*.243+Y*.114-Z*.132,.018,.023,SILVER)
				_gem(tip-Z*.075,.086,.111,.084,EMBER)

func _giant(i:int)->void:
	var knight:=i in [5,21]
	var stone:=i in [6,7]
	var king:=i==24
	var b:=.67 if i==4 else (1.45 if king else (1.02 if not knight else .87))
	var w:=.29 if knight else (.68 if king else .479)
	if i==6:
		b=.867
		w=.562
	elif i==7:
		b=1.179
		w=.411
	var plate:Color={4:BRASS,5:TIN,6:Color("473745"),7:Color("578cc3"),19:Color("498c88"),21:PURPLE,24:Color("24305f")}[i]
	var trim:Color={4:TEAL,5:SILVER,6:RUST,7:SNOW,19:BRASS,21:Color("80dfea"),24:GOLD}[i]
	var hue:Color={4:SUNLIT,5:GLOW,6:EMBER,7:GLOW,19:SUNLIT,21:AMETHYST,24:SUNLIT}[i]
	_part("torso",Y*b)
	_form(Y*b,[[-.19,w*.79,w*.64],[.03,w*.62,w*.56],[.28,w*.85,w*.76],[.55,w*1.14,w*.82],[.68,w*.91,w*.62]],SOOT)
	for j in 3:
		var tj:=j*.181
		var size:=w*(.74+j*.206)
		_form(Y*(b+tj),[[0,size*.94,size*.77],[.064,size,size*.8],[.163,size*1.03,size*.79]],plate,8)
		_form(Y*(b+tj),[[.004,size*.93,size*.77],[.033,size,size*.806]],hue if stone else trim,8)
	_form(Y*b,[[-.05,w*.782,w*.71],[.057,w*.748,w*.68]],trim)
	var heart:=Y*(b+.399)-Z*(w*.868)
	if i==19:
		_form(Y*b,[[-.319,.664,.519],[-.231,.69,.535],[-.128,.571,.481],[.427,.463,.448],[.529,.285,.346]],plate,12)
		for j in 3:_rod(Y*(b-.302+.09*j),Y*(b-.272+.09*j),.668-j*.05,.664-j*.05,BRASS,12)
		_gem(Y*(b-.37),.126,.208,.126,SUNLIT)
		heart-=Z*.055
		for j in 12:
			var radial:=Vector3(sin(j*PI/6),0,-cos(j*PI/6))
			_gem(Y*(b+.027)+radial*.53,.043,.082,.046,SUNLIT)
	if i==6:
		# Two furnace stacks feed the great crucible on its back.
		for s:int in [-1,1]:
			var furnace:=Y*(b+.337)+Z*.341+X*s*.315
			_form(furnace,[[0,.163,.167],[.472,.124,.129],[.631,.174,.186]],SOOT)
			_rod(furnace+Y*.582,furnace+Y*.678,.193,.192,BRASS,8)
			_rod(furnace+Y*.676,furnace+Y*.693,.156,.159,EMBER,8)
			for j in 3:
				var coal:=furnace+Y*(.721+.098*j)+X*sin(j+s)*.07
				_gem(coal,.053,.104,.061,SUNLIT if j==0 else EMBER)
		_form(Y*b-Z*.4,[[-.078,.235,.124],[.14,.278,.154],[.249,.217,.132]],SOOT)
		for j in 5:_rod(Y*b-Z*.534+X*(j-2)*.072,Y*(b+.148)-Z*.548+X*(j-2)*.076,.016,.018,EMBER)
	if i==4 or king:
		if king:
			heart-=Y*.137
			_rod(Y*(b+.526),Y*(b+.925),.288,.199,plate,10)
			_rod(Y*(b+.695),Y*(b+.807),.262,.236,GOLD,10)
			for s:int in [-1,1]:
				for n in 5:
					var pendulum:=Vector3((.46+.039*n)*s,b-.081-n*.108,-.284)
					_halo(pendulum,.068,.018,GOLD,n*PI*.5,8)
				_gem(Vector3(.63*s,b-.672,-.284),.087,.167,.077,SUNLIT)
		_dial(heart,w*.631,hue,true)
		var rotor:=Y*(b+.71)+Z*.417
		_part("wheel",rotor,"torso")
		var rad:=1.29 if king else .547
		_halo(rotor,rad,.062,trim,0.,24)
		for j in 12:
			var ray:=X*cos(PI*j/6.)+Y*sin(PI*j/6.)
			_rod(rotor+ray*(rad-.1),rotor+ray*(rad+.12),.108,.074,trim,4)
			_gem(rotor+ray*rad-Z*.076,.039,.056,.042,hue)
			if king:
				_rod(rotor+ray*(rad-.396),rotor+ray*(rad-.211),.01,.035,hue,4)
				_gem(rotor+ray*(rad+.143),.062,.062,.063,PEARL)
	else:
		_gem(heart,.154,.228,.086,trim)
		_gem(heart-Z*.061,.104,.159,.072,hue)
		for s:int in [-1,1]:
			var edge:=heart+Vector3(w*.82*s,.147,.117)
			_rod(heart,edge,.035,.034,trim)
			_gem(edge,.062,.094,.051,hue)
	var p:=Y*(b+.753)-Z*.115
	if king:p+=Y*.288-Z*.117
	_part("head",p-Y*.173,"torso")
	if stone:
		_form(p,[[-.159,.148,.156],[-.012,.231,.232],[.221,.199,.191],[.271,.098,.101]],plate,7)
		for s:int in [-1,1]:
			var eye:=p+X*s*.091-Z*.211
			_rod(eye-X*s*.049,eye+X*s*.079+Y*.037,.026,.031,hue,5)
			_rod(eye+Y*.056-X*.05*s,eye+X*s*.131+Y*.125,.079,.053,trim,4)
		_rod(p-Z*.18,p-Z*.213-Y*.266,.111,.023,trim,5)
		if i==7:
			for j in 7:
				var spike:=p+X*(j-3)*.06+Y*.159
				_rod(spike,spike+Y*(.488-absf(j-3)*.097)+X*(j-3)*.045,.079,.002,PEARL if j%2 else GLOW,5)
				_rod(spike-Y*.292-Z*.016,spike-Y*(.566-absf(j-3)*.068)-Z*.148,.065,.001,SNOW,5)
		else:
			for s:int in [-1,1]:
				_rod(p+X*s*.182,p+X*s*.263-Y*.08-Z*.131,.096,.071,BRASS)
				_rod(p+X*s*.263-Y*.08-Z*.131,p+X*s*.285+Y*.134-Z*.242,.072,.003,EMBER)
	else:
		_form(p,[[-.156,.116,.147],[.013,.228,.216],[.157,.195,.189],[.249,.106,.099]],plate)
		_form(p,[[-.008,.238,.226],[.087,.232,.228]],HOLE)
		_rod(p+Y*.023-Z*.212,p+Y*.059-Z*.212,.122,.129,hue,10)
		_form(p,[[.066,.242,.239],[.122,.224,.222]],trim)
		_square(p-Z*.224+Y*.034,.048,.215,.032,trim)
		for s:int in [-1,1]:
			_gem(p+X*s*.154-Z*.109-Y*.05,.065,.152,.093,trim)
			if i in [5,21]:
				for j in 3:
					var f:=p+X*s*.161+Y*.047+Z*j*.037
					_rod(f,f+X*s*(.161-j*.012)+Y*(.421-j*.078)+Z*.136,.081,.008,PEARL if i==5 else trim,4)
		if i==4:
			_rod(p+Y*.195,p+Y*.357,.049,.034,TEAL)
			_egg(p+Y*.364,.078,.075,.076,hue)
		if i==19:_halo(p+Y*.251,.135,.039,GOLD)
		if king:
			_crown(p+Y*.134,.257,hue)
			for s:int in [-1,1]:
				_rod(p+X*s*.173-Z*.131,p+X*s*.381+Y*.263-Z*.102,.071,.003,GOLD,4)
				_rod(p+X*s*.062-Z*.234+Y*.039,p+X*s*.173-Z*.188+Y*.071,.02,.031,SUNLIT,5)
	for s:int in [-1,1]:
		var axis_s:Vector3=X*s
		var hip:=Y*(b-.053)+axis_s*(w*.61)
		var knee:=Y*(b*.534)+axis_s*(w*.73)-Z*.091
		var ankle:=Y*.162+axis_s*(w*.78)
		var thick:=.135 if knight else w*.411
		_part("leg"+str(s),hip)
		_rod(hip,ankle,thick,thick*.88,SOOT)
		_rod(knee,hip,thick*.711,thick*1.06,plate,7)
		_rod(ankle,knee+Y*.043,thick*1.16,thick,plate,7)
		_rod(knee-Y*.079,knee-Y*.019,thick*1.105,thick*1.111,trim,7)
		_gem(knee-Z*thick*.73,thick,thick*1.31,thick*.77,trim)
		_gem(knee-Z*thick*1.4,thick*.36,thick*.54,.054,hue)
		_form(ankle,[[-.151,thick*1.32,thick*1.6,-.087],[-.059,thick*1.35,thick*1.62,-.087],[.076,thick,thick*1.29,-.055]],plate)
		var upper:=Y*(b+.441)+axis_s*(w*1.21)
		var elbow:=Y*(b+.043)+axis_s*(w*1.58)
		var fist:=elbow-Z*.394-Y*(.11 if knight else .257)
		_part("arm"+str(s),upper,"torso")
		_rod(upper,elbow,thick*.95,thick*.83,SOOT)
		_egg(upper,thick*1.48,thick*1.36,thick*1.43,plate,7)
		_rod(upper-Y*.093,upper-Y*.022,thick*1.53,thick*1.57,trim,7)
		_rod(elbow,fist,thick*1.07,thick*1.185,plate)
		_rod(elbow.lerp(fist,.6),elbow.lerp(fist,.75),thick*1.25,thick*1.26,hue)
		_egg(fist,thick*1.19,thick*1.154,thick*1.18,trim,6)
		for n in 3:
			var digit:=fist+X*(n-1)*thick*.64-Z*thick
			_rod(digit,digit-Y*thick,.061,.053,plate,5)
		if i==7 or i==21:
			for n in 4:
				var p1:=upper+Z*(n-1)*.111
				var p2:=p1+axis_s*(.134+.085*n)+Y*(.391+sin(n*2.)*.158)
				_rod(p1,p1.lerp(p2,.66),.114,.09,trim,5)
				_rod(p1.lerp(p2,.66),p2,.09,0,hue,5)
		if i==6:
			_egg(upper,.366,.323,.334,plate)
			_rod(upper-Y*.119,upper-Y*.059,.378,.374,EMBER,9)
			for j in 3:
				var stud:=upper-Z*.318+axis_s*(j-1)*.142
				_gem(stud,.052,.071,.089,BRASS)
			_rod(elbow.lerp(fist,.267),fist,.282,.374,SOOT,8)
			_rod(fist,fist+(fist-elbow)*.124,.374,.357,BRASS,8)
			_rod(fist+(fist-elbow)*.124,fist+(fist-elbow)*.214,.274,.261,EMBER,8)
			for j in 4:
				var knuckle:=fist+X*(j-1.5)*.136-Z*.141-Y*.101
				_rod(knuckle,knuckle-Y*.182,.085,.081,plate,6)
		if i==7:
			for j in 3:
				var finger:=fist+X*(j-1)*.089-Z*.145-Y*.101
				_rod(finger,finger-Y*.356-Z*.092,.067,0,PEARL if j%2 else GLOW,5)
		if i==4:
			_rod(fist-Y*.209,fist+Y*.38,.038,.041,SOOT)
			var hammer:=fist+Y*.324
			_rod(hammer-Z*.175,hammer+Z*.129,.162,.135,TEAL)
			_rod(hammer-Z*.245,hammer-Z*.175,.172,.158,BRASS)
			_gem(hammer-Z*.253,.075,.081,.04,hue)
		if knight:
			if s==1:_shield(fist-Z*.092,.387,plate)
			elif i==5:
				_rod(upper+Y*.024,upper+axis_s*.319+Y*.184,.104,.006,SILVER)
				_rod(fist-Y*.703,fist+Y*1.18,.032,.031,WOOD)
				_gem(fist+Y*1.09,.089,.382,.063,SILVER)
				_gem(fist+Y*1.035-Z*.049,.043,.114,.03,hue)
				for j in 3:
					_rod(fist+Y*(.811-.057*j),fist+Y*(.847-.057*j),.051,.051,BRASS)
				_rod(fist+Y*.804,fist+Vector3(-.338,.693,.076),.058,.026,TEAL,5)
			else:_blade(fist,1.256,trim)
		if king:
			for j in 3:
				_rod(upper+Y*.153+Z*j*.134,upper+Y*(.82-.161*j)+axis_s*(.36+j*.174)+Z*.149,.176,.007,GOLD,4)
			_dial(upper-Z*.368,.236,hue)
			_rod(fist+Y*.21,fist+Y*.254,.295,.286,BRASS,10)
			_dial(fist-Z*.28,.201,hue)

func _veil(i:int)->void:
	var king:=i==23
	var bare:=i==8
	var hue:Color={8:EMBER,9:GLOW,10:GLOW,11:AMETHYST,20:ROSE,23:AMETHYST}[i]
	var robe:Color={8:VELVET,9:SNOW,10:TEAL,11:PURPLE,20:SOOT,23:Color("40225f")}[i]
	var trim:Color={8:BRASS,9:PEARL,10:TIN,11:Color("ee8fd5"),20:VELVET,23:GOLD}[i]
	var h:=1.91 if king else (1.12 if bare else 1.546)
	var width:=.216 if bare else (.392 if i==20 or king else .319)
	_part("torso",Y*(h-.691))
	var p:=Y*h
	_form(p,[[-h+.226,.056,.049,.183],[-.796,width*.89,width*.77,.09],[-.543,width*.683,width*.562],[-.302,width,width*.761],[-.115,width*.54,width*.469]],robe,10)
	for j in 11:
		var v:=Vector3(sin(TAU*j/11.),0,-cos(TAU*j/11.))
		var tail:=p-Y*.519+v*width*.544
		var end:=Y*(.162+sin(j*3.4)*.123)+v*width*1.14+Z*.219
		var midpoint:=end.lerp(tail,.42)+v*.049
		_rod(tail,midpoint,width*.232,width*.379,robe,5)
		_rod(midpoint,end,width*.379,.005,trim if j%3==0 else robe,5)
		_gem(end-Y*.031,.022,.054,.022,hue)
	_form(p,[[-.488,width*.944,width*.75],[-.286,width*1.269,width*.836],[-.136,width*.883,width*.692]],trim)
	_gem(p-Y*.373-Z*width*.784,.109,.162,.064,SOOT)
	_gem(p-Y*.369-Z*width*.932,.065,.101,.061,hue)
	if king or i==9:
		_halo(p+Z*.183,.422,.024,trim)
		for j in 13:
			var r:=X*cos(j*PI/12)+Y*sin(j*PI/12)
			_rod(p+Z*.183+r*.404,p+Z*.183+r*(.663 if j%2==0 else .533),.046,.003,GOLD if king else GLOW,5)
	if king:
		for s:int in [-1,1]:
			var top:=p+X*s*.092-Y*.451-Z*.273
			var mid:=Vector3(s*.088,.936,-.181)
			var hem:=Vector3(s*.256,.247,-.17)
			_rod(top,mid,.037,.044,GOLD,4)
			_rod(mid,hem,.044,.023,GOLD,4)
			for j in 3:
				var stone:=top.lerp(mid,j*.36+.116)
				_gem(stone-Z*.033,.035,.068,.021,AMETHYST)
			_gem(hem,.048,.118,.053,AMETHYST)
			_rod(p+X*s*.117-Y*.283-Z*.286,p+X*s*.456-Y*.174-Z*.082,.026,.014,AMETHYST)
		_gem(Y*.765-Z*.206,.064,.174,.046,LIGHT)
		_gem(Y*.765-Z*.237,.033,.116,.039,AMETHYST)
	if i==20:
		for n in 9:
			var angle:=n*PI/8.
			var chain:=p+Vector3(.34*cos(angle),-.269-.274*sin(angle),-.056-.179*sin(angle))
			_halo(chain,.074,.016,BRASS,n%2*1.16,7)
		_gem(p-Y*.62-Z*.244,.086,.129,.054,TIN)
		_gem(p-Y*.62-Z*.29,.047,.075,.026,ROSE)
	_part("head",p-Y*.174,"torso")
	if king:
		_skull(p-Z*.08,AMETHYST)
		_crown(p+Y*.089-Z*.081,.229,AMETHYST)
		for s:int in [-1,1]:
			_rod(p+X*s*.143-Y*.137,p+X*s*.45+Y*.103,.087,.013,GOLD)
	else:
		_form(p,[[-.213,.201,.18],[-.064,.27,.249],[.134,.236,.214],[.241,.168,.146,.028],[.302 if bare else .39,.023,.023,.046 if bare else .136]],robe,10)
		_egg(p-Z*.113,.22,.21,.182,HOLE)
		for s:int in [-1,1]:
			var d:Vector3=X*s
			_rod(p+d*.046-Z*.29,p+d*.119+Y*.029-Z*.264,.02,.031,hue,5)
			_rod(p+d*.098+Y*.214-Z*.154,p+d*.209-Z*.187,.023,.03,trim)
			_rod(p+d*.209-Z*.187,p+d*.229-Y*.253-Z*.127,.033,.014,trim)
			if i==9 or i==11:
				for n in 3:
					var strand:=p+d*(.147+n*.049)+Z*n*.069
					_rod(strand+Y*.159,strand+d*.189-Y*.488+Z*.148,.068,.024,trim)
					_rod(strand+d*.189-Y*.488+Z*.148,strand+d*.193-Y*(.86+.12*n)+Z*.437,.042,.003,trim)
		if i==10:
			_form(p,[[.102,.378,.333],[.149,.311,.284],[.206,.207,.19],[.32,.161,.14]],LEATHER,10)
			_dial(p+Y*.182-Z*.221,.077,GLOW)
		if bare:
			_form(p,[[.114,.319,.294],[.159,.32,.294],[.293,.159,.138],[.345,.061,.049]],BRASS)
			_halo(p+Y*.422,.112,.02,GOLD)
			_rod(p-Y*.201,p-Y*.153,.261,.262,BRASS)
			for s:int in [-1,1]:
				var bar:=X*s*.238-Z*.079
				_rod(p+bar-Y*.191,p+bar+Y*.127,.019,.019,GOLD)
			for n in 3:
				var flame:=p-Y*.642+X*(n-1)*.063-Z*.161
				_gem(flame,.027,.063,.032,SUNLIT if n==1 else EMBER)
		if i==20:
			for n in 4:_square(p+Vector3((n-1.5)*.064,-.096,-.274),.022,.119,.024,BRASS)
	for s:int in [-1,1]:
		var axis_s:Vector3=X*s
		var upper:=p+axis_s*width-Y*.269
		var hand:=upper+axis_s*(.17 if bare else .316)-Y*.355-Z*.348
		_part("arm"+str(s),upper,"torso")
		var elbow:=upper+axis_s*.123-Y*.293
		_rod(upper,elbow,.092,.134,robe)
		_rod(elbow,hand+Z*.096,.134,.172,robe)
		_rod(hand+Z*.105,hand+Z*.053,.179,.172,trim)
		_egg(hand,.073,.064,.082,BONE)
		for n in 4:
			var tip:=hand+X*(n-1.5)*.04+Y*.054-Z*.133
			_rod(hand+X*(n-1.5)*.032,tip,.019,.013,BONE)
			_rod(tip,tip+Y*.064,.014,0,hue)
		if i==11:
			_part("wing"+str(s),upper,"torso")
			for n in 3:
				var root:=upper+Z*.14-Y*n*.139
				var tip:=root+axis_s*(.834-n*.091)+Y*(.757-n*.641)+Z*.166
				var mid:=root.lerp(tip,.64)
				_rod(root,mid,.037,.199,robe,5)
				_rod(mid,tip,.199,0,trim,5)
				_gem(mid-Z*.178,.109,.147,.048,hue)
			continue
		if i==10:
			for n in 6:_halo(hand-Y*(.065+.085*n),.065,.017,TIN,n*PI/2,7)
			var anchor:=hand-Y*.513
			_rod(anchor,anchor-Y*.267,.035,.043,TIN)
			for j in [-1,1]:
				_rod(anchor-Y*.259,anchor-Y*.213+X*.137*j,.045,.023,TIN)
				_rod(anchor-Y*.213+X*.137*j,anchor-Y*.093+X*.154*j,.032,.004,SILVER)
			_gem(anchor,.041,.087,.047,GLOW)
		elif s==-1 and (king or i==20):
			_rod(hand-Y*1.004,hand+Y*.893,.039,.039,BRASS)
			var tip:=hand+Y*.85
			if king:
				_halo(tip,.227,.029,GOLD)
				_skull(tip,AMETHYST)
				_gem(tip+Y*.299,.061,.124,.061,hue)
			else:
				for f:int in [-1,1]:
					var axe:=Basis(Y,1.14)
					_form(tip,[[ -.344,.034,.02,f*.305],[-.144,.071,.162,f*.227],[.097,.071,.188,f*.183],[.254,.025,.03,f*.253]],TIN,8,axe)
					_rod(tip+axe.z*.33*f-Y*.282,tip+axe.z*.351*f+Y*.086,.027,.02,SILVER)
				_gem(tip,.123,.155,.119,ROSE)
		else:
			_gem(hand+Y*.224,.112,.193,.112,hue)
			_gem(hand+Y*.216-Z*.059,.054,.121,.064,PEARL)
			if king:_halo(hand+Y*.224,.188,.021,GOLD)

func _mimic(i:int)->void:
	var chest:=i==12 or i==22
	var king:=i==22
	var cloth:Color={12:WOOD,13:PURPLE,14:LEATHER,22:Color("306e65")}[i]
	var trim:=SILVER if i==14 else GOLD
	var hue:Color={12:SUNLIT,13:AMETHYST,14:ROSE,22:Color("bef959",.18)}[i]
	var w:=.747 if king else (.53 if chest else .396)
	var jaw:=.675 if king else (.489 if chest else .945)
	var d:=.437 if king else (.318 if chest else .336)
	var p:=Y*jaw
	_part("torso",p)
	if chest:
		var low:=.204 if king else .114
		_square(Y*(jaw+low)*.5,w*2.,jaw-low,d*2.,LEATHER)
		for j in 3:
			var h:=(jaw-low)/3.
			_square(Y*(low+h*(j+.5)),w*2.013,h-.009,d*2.031,cloth)
		for j in [low,jaw-.028]:
			_square(Y*j,w*2.092,.075,d*2.152,trim)
		for s:int in [-1,1]:
			_square(X*s*w*.752+Y*(jaw+low)*.5,w*.187,jaw-low,d*2.176,BRASS)
			for j in 3:
				_rod(X*s*w*.752+Y*(low+(jaw-low)*(.21+.272*j))-Z*d*1.081,X*s*w*.752+Y*(low+(jaw-low)*(.21+.272*j))-Z*d*1.141,.027,.027,LIGHT)
			_halo(X*s*w*1.043+Y*(jaw-.128),.089,.019,BRASS,PI/2,10)
		if king:
			for n in 9:
				_gem(p+X*(n-4)*.111-Y*.149-Z*d*1.049,.041,.067,.034,hue)
	elif i==13:
		_square(p-Y*.147,w*2.,.249,d*2.,PEARL)
		_square(p-Y*.283,w*2.154,.068,d*2.23,cloth)
		_square(p-Y*.302,w*2.177,.018,d*2.25,GOLD)
		for j in 5:_square(p-Y*(.046+j*.041),w*2.025,.01,d*2.031,DUST)
		for s:int in [-1,1]:
			_part("wing"+str(s),p+X*s*w,"torso")
			for j in 4:
				var base:=p+X*s*w+Z*(j*.09-.2)
				var end:=base+X*s*(.483+j*.033)+Y*(.403-j*.137)
				_rod(base,end,.065,.016,PEARL,4)
				_rod(end,end-X*s*.076-Y*.061,.021,.006,GOLD,4)
		_part("bookmark",p-Z*.269-Y*.248,"torso")
		_rod(p-Z*.269-Y*.248,p-Z*.31-Y*.619,.039,.037,VELVET,4)
		_gem(p-Z*.31-Y*.658,.054,.096,.033,GOLD)
	else:
		_form(O,[[.169,.242,.162],[1.339,.491,.223],[1.716,.272,.206]],cloth,4)
		_form(O,[[.176,.252,.18],[.248,.266,.191]],trim,4)
		_form(O,[[1.634,.332,.216],[1.738,.299,.218]],trim,4)
		_form(O,[[.24,.183,.131,-.109],[1.317,.401,.222,-.112],[1.657,.21,.173,-.103]],HOLE,4)
		for s:int in [-1,1]:
			var r:Vector3=X*s
			_rod(r*.148+Y*.212-Z*.151,r*.321+Y*1.353-Z*.223,.037,.048,trim)
			_rod(r*.321+Y*1.353-Z*.223,r*.188+Y*1.693-Z*.187,.051,.041,trim)
			for j in 7:
				var start:=r*(.141+.027*j)+Y*(.359+.154*j)-Z*.217
				_rod(start,start-r*(.068+j*.01)+Y*.037-Z*.061,.051,.005,BONE,5)
		_rod(p+Y*.115-Z*.247,p-Y*.459-Z*.227,.044,.033,BONE,6)
		for n in 4:
			var rib:=p-Z*.231+Y*(.033-n*.078)
			for s:int in [-1,1]:
				var elbow:=rib+X*s*(.17-.016*n)
				_rod(rib,elbow,.025,.02,DUST)
				_rod(elbow,rib-Z*.104-Y*.034,.023,.016,BONE)
		_gem(p-Y*.355-Z*.282,.073,.105,.054,ROSE)
		_part("lid",Vector3(.302,1.173,-.235),"torso")
		_form(O,[[.17,.23,.041,-.231],[1.338,.454,.048,-.231],[1.703,.266,.046,-.231]],WOOD,4)
		_halo(Y*1.12-Z*.195,.171,.016,BRASS,0.,10)
		_gem(Y*1.12-Z*.175,.071,.116,.037,ROSE)
		for s:int in [-1,1]:
			var top:=Y*1.313+X*s*.297-Z*.197
			_rod(top,Y*.254+X*s*.156-Z*.197,.018,.02,BRASS)
			_rod(top,Y*1.666+X*s*.168-Z*.197,.018,.02,BRASS)
		_square(Y*1.041-Z*.278,.047,.801,.037,trim)
		_square(Y*1.255-Z*.278,.427,.051,.039,trim)
		_gem(Y*1.255-Z*.301,.096,.13,.057,hue)
		for j in 3:_square(Y*(.296+.247*j)-Z*.265,.324+j*.043,.059,.042,TIN)
		_part("head",p+Y*.199-Z*.243,"torso")
		_skull(p+Y*.34-Z*.247,hue)
		_rod(p-Z*.215+Y*.189,p-Z*.226-Y*.11,.064,.041,BONE)
		for s:int in [-1,1]:
			var shoulder:Vector3=p+Vector3(s*.179,.109,-.241)
			_part("arm"+str(s),shoulder,"torso")
			var elbow:=shoulder+X*.224*s-Y*.227-Z*.139
			var hand:=elbow+Vector3(s*.131,.329,-.211)
			_rod(shoulder,elbow,.048,.045,BONE)
			_rod(elbow,hand,.041,.059,BONE)
			_egg(hand,.069,.081,.082,BONE)
			for n in 4:
				var finger:=hand+X*(n-1.5)*.043+Y*.126-Z*.124
				_rod(hand+X*(n-1.5)*.031,finger,.019,.016,BONE)
				_rod(finger,finger-Y*.078-Z*.072,.016,0,hue)
		return
	_part("gum",p,"torso")
	_egg(p+Y*.023,w,d*.337,d,HOLE,12)
	_egg(p+Y*.046,w*.916,d*.329,d*.811,VELVET,12)
	for n in 11:
		var tooth:=p+X*(n-5)*w*.172-Z*(d*.919-.026*absf(n-5))
		_rod(tooth,tooth+Y*(.128 if n%3 else .194)-Z*.023,w*.085,.003,BONE,5)
	for s:int in [-1,1]:
		for j in 4:
			var tooth:Vector3=p+X*s*w*.912+Z*d*(j-1)*.45
			_rod(tooth,tooth+Y*.139,w*.078,.002,BONE,5)
	_part("tongue",p+Y*.104,"torso")
	var rootp:=p+Y*.099
	var bend:=rootp-Z*(d+.183)+Y*.016
	var end:=bend+X*.108-Y*(.337 if king else .214)-Z*.171
	_rod(rootp,bend,.092,.084,RED,7)
	_rod(bend,end,.084,.057,RED,7)
	_rod(end,end+X*.049-Z*.11+Y*.019,.057,.003,VELVET)
	var hinge:=p+Z*d
	_part("lid",hinge,"torso")
	_square(p+Y*.043,2.079*w,.091,d*2.134,LEATHER)
	_square(p-Y*.009,2.*w,.035,d*2.,VELVET)
	if chest:
		_form(p,[[.07,w*1.04,d],[.18,w*1.04,d*.901],[.264,w*1.033,d*.623],[.303,w*1.025,d*.313]],cloth,4)
		# Rounded barrel lid with two brass straps.
		for j in 8:
			var bend_a:=Vector3(0,sin(j*PI/8)*d,-cos(j*PI/8)*d)
			var bend_b:=Vector3(0,sin((j+1)*PI/8)*d,-cos((j+1)*PI/8)*d)
			var start:=p+Y*.069+bend_a
			var finish:=p+Y*.069+bend_b
			_quad(start-X*w,start+X*w,finish+X*w,finish-X*w,cloth if j%2 else cloth.lightened(.065))
			for s:int in [-1,1]:
				var side:=p+Y*.069+X*s*w
				_tri(side,side+bend_a,side+bend_b,cloth)
				_rod(start+X*w*.749*s,finish+X*w*.749*s,.042,.042,BRASS,5)
		_square(p+Y*.087,2.107*w,.065,d*2.203,trim)
		if king:
			_crown(p+Y*(d+.049),w*.391,hue)
			for s:int in [-1,1]:
				var horn:=p+X*w*s+Y*.114
				_rod(horn,horn+X*s*.172+Y*.146,.126,.089,GOLD)
				_rod(horn+X*s*.172+Y*.146,horn+X*s*.181+Y*.419,.089,.009,BONE)
	else:
		_square(p+Y*.133,w*2.071,.167,d*2.004,LIGHT)
		_square(p+Y*.239,w*2.202,.061,d*2.209,PURPLE)
		_square(p+Y*.27,w*2.213,.021,d*2.224,GOLD)
		_square(p+Y*.284,w*1.969,.016,d*1.947,PURPLE)
		_rod(p+Y*.283,p+Y*.302,.18,.176,GOLD,8)
		_gem(p+Y*.303,.126,.076,.124,AMETHYST)
		for s:int in [-1,1]:
			for f:int in [-1,1]:
				_gem(p+X*s*.302+Y*.292+Z*f*.251,.048,.024,.054,GOLD)
		_rod(p+Y*.148+X*.406+Z*.299,p+Y*.148-X*.406+Z*.299,.135,.135,PURPLE,8)
	for s:int in [-1,1]:
		var eye:=p+X*s*w*.392+Y*.146-Z*d*.992
		_egg(eye,.101,.082,.065,HOLE)
		_egg(eye-Z*.042,.075,.062,.047,hue)
		_egg(eye-Z*.087,.018,.047,.012,HOLE)
		_rod(eye-X*s*.091+Y*.032-Z*.051,eye+X*s*.116+Y*.109-Z*.017,.029,.039,BRASS)
	_square(p+Y*.052-Z*d*1.098,.131,.161,.044,trim)
	_egg(p+Y*.07-Z*(d*1.099+.024),.029,.03,.021,HOLE)
	_square(p+Y*.037-Z*(d*1.099+.026),.019,.051,.014,HOLE)
	for j in 10:
		var tooth:=p+X*(j-4.5)*w*.186-Z*d*.92
		_rod(tooth,tooth-Y*(.111 if j%3 else .181)-Z*.026,w*.082,.003,LIGHT,5)
		if j in [0,9]:_rod(tooth,tooth-Y*.227-Z*.069,.079,.005,GOLD)
	if chest:
		for s:int in [-1,1]:
			var hip:Vector3=X*s*w*.731+Y*.203
			_part("leg"+str(s),hip)
			for f:int in [-1,1]:
				var foot:=hip+Vector3(s*.089,-.134,f*d*.77)
				_rod(hip,foot,.065,.079,VELVET)
				_egg(foot,.145,.066,.132,LEATHER)
				for n in 3:
					var root:=foot+X*(n-1)*.068
					_rod(root,root-Z*.18-Y*.044,.048,.004,BONE,5)
			if king:
				var shoulder:Vector3=p-Y*.183+X*s*w
				_part("arm"+str(s),shoulder,"torso")
				var elbow:=shoulder+X*s*.356-Y*.168
				var palm:=elbow+Y*.45-Z*.313
				_rod(shoulder,elbow,.094,.1,TEAL)
				_rod(elbow,palm,.093,.132,cloth)
				_rod(palm-Y*.104,palm-Y*.052,.145,.15,GOLD)
				for n in 3:
					var tip:=palm+X*(n-1)*.131+Y*.143-Z*.162
					_rod(palm+X*(n-1)*.067,tip,.059,.037,cloth)
					_rod(tip,tip-Y*.128-Z*.11,.041,.003,BONE)

func _orrery(i:int)->void:
	var p:=Y*(1.298 if i==17 else 1.104)
	var hue:Color={15:SUNLIT,16:AMETHYST,17:GLOW}[i]
	var metal:=TIN if i==16 else BRASS
	_part("torso",p)
	if i==16:
		for s:int in [-1,1]:
			var d:Vector3=Y*s
			_rod(p+d*.047,p+d*.41,.044,.281,PURPLE,10)
			_rod(p+d*.373,p+d*.427,.196,.222,hue,10)
			_rod(p+d*.416,p+d*.483,.354,.342,metal,12)
			_rod(p+d*.472,p+d*.505,.279,.259,GOLD,12)
			_gem(p+d*.536,.093,.152,.093,hue)
			for j in 5:
				var pt:=p+d*(.068+j*.053)+Vector3(sin(j*2.2)*.037,0,-.071-j*.034)
				_gem(pt,.017,.024,.016,LIGHT)
		_rod(p-Y*.1,p+Y*.1,.024,.022,hue)
		for n in 5:
			var axis:=Vector3(cos(n*TAU/5.),0,sin(n*TAU/5.))
			var rib:=p+axis*.313
			_rod(rib-Y*.422,rib+Y*.422,.027,.027,BRASS)
			_gem(rib,.046,.128,.045,GOLD)
		_dial(p-Z*.336,.151,hue,true)
	else:
		_egg(p,.381,.389,.39,SOOT if i==15 else TEAL,12)
		if i==17:
			for n in 9:
				var lat:=(n-4)*.076
				var rad:=sqrt(.393*.393-lat*lat)
				_rod(p+Y*lat,p+Y*(lat+.012),rad,rad,BRASS,12)
		_rod(p-Z*.19,p-Z*.274,.324,.324,metal,12)
		_rod(p-Z*.271,p-Z*.319,.291,.27,HOLE,12)
		_egg(p-Z*.311,.24,.211,.109,hue,12)
		_egg(p-Z*.413,.063,.168,.039,HOLE)
		_egg(p+Vector3(.051,.091,-.444),.032,.032,.019,PEARL)
		for s:int in [-1,1]:
			var v:Vector3=X*s
			_rod(p+Y*.119-Z*.389,p+v*.338+Y*.253-Z*.207,.028,.052,GOLD,5)
			if i==15:
				for n in 4:
					var root:=p+v*.281+Y*(.11-.094*n)
					var tip:=root+v*(.434-n*.057)+Y*(.391-.091*n)
					_rod(root,tip,.091,.005,PEARL,4)
					_rod(root,root.lerp(tip,.519),.095,.071,BRASS,4)
				_gem(p+v*.143-Y*.409,.071,.149,.061,GOLD)
	_part("wheel",p,"torso")
	var r:=.82 if i==17 else .627
	_halo(p+Z*.038,r,.027,metal,0.,20)
	for n in 8:
		var axis:=Vector3(cos(n*PI/4.),sin(n*PI/4.),0)
		var pin:=p+axis*r
		_gem(pin,.073,.078,.073,hue)
		if i==15 and n%2==1:
			_rod(pin,p+axis*(r+.256),.098,.005,BRASS,4)
			_gem(pin-Z*.069,.042,.054,.043,PEARL)
		elif i==15:
			_rod(pin+axis*.02,p+axis*(r+.111),.046,.01,LIGHT)
			_gem(pin-Z*.077,.026,.057,.024,GLOW)
		elif i==17:
			_egg(pin,.134 if n%2 else .086,.134 if n%2 else .086,.134 if n%2 else .086,SOOT if n%2 else BRASS)
			_gem(pin-Z*.116,.063,.086,.041,hue)
	_part("orbit",p,"torso")
	_halo(p,r-.122,.021,GOLD,.86,20)
	for s:int in [-1,1]:
		var pin:=p+X.rotated(Y,.86)*(r-.122)*s
		_egg(pin,.09,.093,.088,metal)
		_gem(pin,.057,.159,.059,hue)

func animate(i:int,t:float,phase:float,speed:float,hit:float)->void:
	var drift:=sin(t*2.35)
	var stride:=sin(phase)*speed
	var bob:=absf(cos(phase))*speed
	var floaty:=i in [8,9,10,11,13,14,15,16,17,20,23]
	var chest:=i in [12,22]
	var armored:=i in [4,5,6,7,19,21,24]
	var orb:=i in [15,16,17]
	var caster:=i in [3,8,9,11,23]
	var walking:=.39 if armored else (.49 if not chest else .64)
	var torso:Node3D=rig.torso
	if floaty:
		body.position=Vector3(sin(1.74*t)*.024,.108+drift*.078+speed*.04+.121*hit,-hit*.191)
		body.rotation=Vector3(-.082*speed-.089*hit,.046*sin(1.34*t),.037*sin(2.16*t))
	else:
		body.position=Y*(bob*.037+(.107*speed if chest else .0))-Z*.166*hit
		body.rotation=Vector3(0,0,.033*stride)
	torso.rotation=Vector3(-.038*drift-.051*speed-.217*hit,.129*stride+(.251*hit if not caster else 0.),0.)
	if rig.has("head"):
		rig.head.rotation=Vector3(.056*drift+.098*hit+speed*.045,.089*sin(t*1.61)-.103*stride,-.038*drift)
		if i==24:rig.head.scale=Vector3.ONE*1.23
	for s:int in [-1,1]:
		var suffix:=str(s)
		if rig.has("leg"+suffix):
			var leg:Node3D=rig["leg"+suffix]
			leg.rotation.x=walking*stride*s
			leg.rotation.z=.057*s*hit
		if rig.has("arm"+suffix):
			var limb:Node3D=rig["arm"+suffix]
			var arm_roll:=s*(.041+.043*drift)
			var reach:=.034*drift-stride*walking*.42*s
			var turn:=.021*drift
			if caster or i==10:
				reach=.145+.088*sin(t*2.017+s*.8)+hit*.721
				arm_roll=s*(.157+.065*drift+.343*hit)
				turn=s*(.033+.317*hit)
			elif i==1:
				reach=.052*drift-.144*hit
				turn=(-.394 if s==-1 else -.251)*hit
			elif i in [14,22]:
				arm_roll=s*(.117*drift+.181*hit)
				reach=.135*sin(t*3.23+s)-.241*hit
				turn=s*.34*hit
			elif armored and i not in [5,21]:
				reach+=.217+.926*hit
				turn+=s*.214*hit
				if i==4:
					reach+=.122*sin(t*4.2)*s+.2*hit*s
				if i==19:
					arm_roll+=s*(.166+.466*hit)
			elif s==-1:
				# Wrist and torso turn together for a downward cut.
				reach-=.119+.647*hit
				turn-=.639*hit
				arm_roll-=.282*hit
			else:
				reach+=.281*hit
				turn+=.271*hit
			limb.rotation=Vector3(reach,turn,arm_roll)
		if rig.has("wing"+suffix):
			rig["wing"+suffix].rotation.y=s*(.223+sin(t*5.7+speed*phase)*.435+hit*.34)
	if rig.has("wheel"):
		rig.wheel.rotation.z=t*(.623 if orb else -.276)+hit*.221
		if i==24:
			rig.wheel.rotation.z=-floorf(t)*PI/6-smoothstep(.82,1.,fposmod(t,1.))*PI/6+.052*hit
	if orb:
		rig.orbit.rotation.z=-t*1.23
		rig.orbit.rotation.y=.183*drift
		rig.orbit.scale=Vector3.ONE*(1.+hit*.211)
	if i==14:
		rig.lid.rotation.y=-2.08-.139*drift-.53*hit
	elif i in [12,13,22]:
		rig.lid.rotation.x=.675+.072*drift+.074*speed*sin(phase)-.377*hit
		rig.tongue.rotation=Vector3(.096*sin(t*4.12)-.244*hit,.221*sin(t*3.55),0)
		rig.tongue.scale.z=1.-.497*hit
		if i==13:rig.bookmark.rotation.z=.226*sin(t*3.44)-hit*.351
		if chest:
			torso.rotation.x+=.216*speed*bob+.091*drift
			body.position.y+=hit*.137

