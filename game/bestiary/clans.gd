extends "res://bestiary/base.gd"
## Reisende, Räuberbanden und Gefolge aus den Rissen.
## Ein Eintrag beschreibt die konkrete Begegnung, nie die Gesinnung eines Volks.
const LIST = [
	["Rotzipfel","Goblins","wiese",1,"bite","Taschenschnitt","Roter Schalknoten","An der Poststraße hängt ein roter Faden in jeder Hecke. Rotzipfel bleibt beim Davonlaufen ständig mit dem Schal hängen.","Stahl"],
	["Garbenklau","Schuppenkobolde","wiese",1,"twin","Sichelernte","Ährenkranz","Im Stroh eines abgestellten Wagens hört man zwei kurze Pfiffe. Dann schnellt eine Sichel über die Bordwand.","Natur"],
	["Die falsche Zöllnerin","Straßenräuber","wiese",2,"charge","Zollschranke","Gefälschter Zollstempel","Ihr Schlagbaum hat Räder. Sobald die Gildenpost kommt, zieht sie damit auf die nächste Straße um.","Stahl"],
	["Leimsieder","Goblins","wald",2,"bolt","Klebegranate","Harzkolben","Sein bester Klebstoff hält seit Jahren. Davon zeugt der Rucksack, den er auch nachts nicht ablegt.","Gift"],
	["Farnschütze","Schuppenkobolde","wald",3,"rain","Fiederregen","Grüne Hornsehne","Die Schäfte seiner Pfeile treiben im Frühjahr aus. Manche Schneise im Grauforst geht auf einen einzigen Überfall zurück.","Natur"],
	["Schilfstecher","Flussvolk","ufer",3,"leap","Hechtsprung","Zackige Flussperle","Bei Ebbe versteckt er sich zwischen den Reusen. Wer seine Rückenflosse für Schilf hält, kommt dem Dreizack gefährlich nahe.","Wasser"],
	["Käpt’n Kupferrot","Freibeuter","ufer",3,"fan","Kaperhieb","Enterhaken aus Messing","Er lässt die Boote abtreiben und verlangt am nächsten Steg Finderlohn. Am Haken hängen noch Fasern der gekappten Taue.","Stahl"],
	["Klippenräuberin","Harpyien","ufer",4,"leap","Sturzflug","Gestreifte Schwungfeder","Sie sammelt silberne Löffel für ihr Nest. Auf dem Küstenweg erkennt sie das Klappern von Reisebesteck selbst bei Sturm.","Wind"],
	["Passriegler","Orksöldner","pass",4,"slam","Ambossschlag","Schlagfeste Ofentür","Für drei Silber hält er den Pass einen Tag lang dicht. Seine Schildscharniere quietschen bei jedem Schritt.","Erde"],
	["Keilbart","Stollenräuber","pass",4,"charge","Stollenbruch","Gravierter Setzkeil","Er prüft jede Brücke mit seinem Hammer auf lose Steine. Erst wenn die Fracht im Tal liegt, steigt er zum Plündern hinunter.","Erde"],
	["Nadelstich","Klingenbund","ruine",5,"twin","Kreuznaht","Seidener Waffenriemen","Zwei feine Schnitte neben dem Schloss sind ihr Zeichen. Die Beute lässt sie sogar liegen, wenn sie einen seltenen Schlüssel findet.","Gift"],
	["Raureifhexe","Zirkel der Stille","pass",5,"rain","Glaswinter","Bereiftes Zauberblatt","Jeden Namen in ihrem Buch hat sie von einem Wegweiser abgeschrieben. Über den zugehörigen Pfaden fällt Schnee bis in den Sommer.","Eis"],
	["Jadewache","Schuppenkobolde","ruine",5,"charge","Sonnenlanze","Gravierte Jadescheibe","Wenn die Sonne durch das geborstene Tor fällt, folgt die Wache dem Lichtfleck auf dem Boden. Genau dort lag einst der Thron.","Licht"],
	["Gruftknacker","Oger","gruft",6,"slam","Sargsprenger","Verbogener Gruftschlüssel","Nach stundenlangem Probieren hat er alle Schlüssel an seinen Gürtel gebunden. Türen öffnet er seither mit der Keule.","Erde"],
	["Dornkavalier","Hof der Dornen","gruft",6,"twin","Etikette der Klinge","Schwarze Duellrose","Mitten im Gefecht verbeugt er sich ein zweites Mal. Wer den Gruß erwidert, übersieht leicht den nächsten Stich.","Schatten"],
	["Rauchrichter","Zirkel der Stille","gruft",6,"drain","Letzter Atem","Gläsernes Räuchersiegel","Er trägt den Weihrauch der verschlossenen Kapelle hinaus. Im Dunst unter seiner Maske flüstern die Stimmen der letzten Besucher.","Schatten"],
	["Schlackentreiber","Oni","schlund",7,"fan","Glutwalze","Lavafester Keilzahn","Er schiebt glutrote Brocken über die Kante des Schlunds. Nach dem Aufprall lauscht er minutenlang auf das Echo.","Feuer"],
	["Splitterruferin","Hof der Dornen","riss",8,"ring","Spiegelbruch","Singender Spiegelsplitter","Wo sie geht, spiegelt sich ein zweiter Himmel in der Luft. Der Ton der Splitter steigt, sobald sich ihr Kreis schließt.","Äther"],
	["Kesselflick","Goblins","wald",3,"bolt","Dampfschuss","Winziges Überdruckventil","Der Kessel stammt aus einer Garküche. Auf die Laufmündung hat Kesselflick mit Kreide einen viel zu kleinen Suppenteller gemalt.","Feuer"],
	["Hagelbart","Stollenräuber","pass",5,"twin","Zwillingslawine","Runenblatt der Nordaxt","Er schlägt mit zwei Äxten einen alten Bergmannstakt. Unter seinen Stiefeln antwortet der gefrorene Pass.","Eis"],
	["Der Saphirkhan","Oger","ruine",6,"slam","Gletscherfaust","Kern der Eisfaust","Er ließ sich zwei Saphire als Handschuhe schleifen. Seitdem muss sein Gefolge ihm das Essen kleinschneiden.","Eis"],
	["Obsidiangarde","Orksöldner","schlund",8,"charge","Schwarze Front","Stern aus Obsidian","Am Schildrand sitzt ein Kranz aus schwarzem Glas. Jede Scharte darin steht für eine Karawane, die umkehren musste.","Feuer"],
	["Sturmkanzel","Harpyien","riss",9,"rain","Drei Donner","Aufgeladener Goldkiel","Sie singt den ersten Ton eines Gewitters. Der Donner fällt erst ein, wenn sich der goldene Fächer um ihr Gesicht öffnet.","Blitz"],
	["Brakk Eisenhorn","Minotauren","ruine",5,"fan","Königsschneide","Eisenhorns Nasenring","Der Arenachampion wartet seit dem Fall der Stadt auf den letzten Herausforderer. Man hört ihn im Sand mit dem Huf die Startlinie ziehen.","Stahl"],
	["Vespara","Hof der Dornen","riss",10,"drain","Abendmahl der Sterne","Diadem des Abendsterns","Bei jedem Pulsschlag wandert ein Licht von ihrer Krone zu den Flügelspitzen. Sind alle erloschen, holt sie sich neue bei den Lebenden.","Äther"]
]

# Kopf, Haut, Haar, Stoff, Besatz, Metall, Zauber, Kopfschmuck, Haupt- und Nebenhand.
const LOOK = [
	["gob","88bc53","283239","7b4938","ed273c","bbd4e5","ffbf40","tuft","short","none"],
	["liz","d4853d","944638","476238","f5c448","d2d7b7","65ffc8","straw","sickle","none"],
	["human","dc9365","5b342b","274751","49bf9b","ccaa72","90eac8","brim","saber","roll"],
	["gob","a9cc71","eadda9","5d3862","bcdb41","ce9450","adff30","goggle","vial","none"],
	["liz","479070","c5df6d","4d3728","adcb4b","ebb865","ffee84","crest","bow","none"],
	["fin","4bb6bc","225186","193d5e","fb8575","e1ce94","fcf5ba","fin","fork","shell"],
	["human","cc774f","b84121","24385a","ed443b","efb355","ffd168","tricorn","saber","hook"],
	["bird","dea977","292944","432952","70e5ce","e5cc98","55e5fc","tuft","claw","claw"],
	["orc","719360","2e2a35","523835","4487c7","718498","ffd062","bucket","mace","door"],
	["dwarf","ebae83","b73623","194b57","e89738","acb4b1","ffd789","helm","hammer","door"],
	["human","af7856","e9def7","312842","b73476","b7bfde","c6ff63","hood","knife","knife"],
	["human","ffe0c5","e9f9ff","2758a2","82e3f7","ffd979","80ffff","witch","ice","book"],
	["liz","269e87","214962","0f4957","ffd037","e49b39","54ffaf","fan","spear","sun"],
	["ogre","d79a5e","482433","6c3641","ddaa42","59434a","fdb459","tuft","log","none"],
	["devil","c27d94","eff1fd","681836","d83345","f8ce70","ff336b","brim","foil","rose"],
	["human","a97855","202537","182e36","1f8578","c3a763","9ef6a1","mask","incense","book"],
	["oni","d8482d","332538","483356","ffa41e","40414f","ff9d22","mane","kanabo","none"],
	["devil","917bc7","d4eeff","29234e","cb74e5","b1b8fa","e9a1ff","crown","orb","orb"],
	["gob","7bad46","652f1a","215770","f18e39","d59043","fff594","welder","cannon","wrench"],
	["dwarf","d69276","edf5ff","144068","56b3cd","a8d0dd","61ffff","wings","axe","axe"],
	["ogre","509ddd","e3f4fc","1e2462","57eaf6","e7c56e","6fffff","crest","fist","fist"],
	["orc","8d765b","471c20","262338","ed492b","4b5164","ff773d","spikes","axe","sun"],
	["bird","bf724a","225584","1f2c56","fbcf45","ecad49","efffff","fan","claw","claw"],
	["bull","542d27","271c2c","b22726","f1a638","8998b4","ff9141","mane","great","none"],
	["devil","b19bde","f6d8ff","341846","dc2861","ffcb67","43ffe0","crown","star","orb"]
]
const SCALE=[.68,.74,.98,.69,.83,.97,1.05,.94,1.12,.84,.99,1.,1.,1.30,1.10,1.04,1.22,1.07,.75,.91,1.48,1.25,1.12,1.56,1.23]
const DARK=Color("202031")
const BRASS=Color("efae48")
var n:int
var race:String
var skin:Color
var hair:Color
var coat:Color
var trim:Color
var metal:Color
var glow:Color
var hat:String
var wide:float
var hip:float
var shoulder:float
var head:Vector3
var heavy:bool
var mage:bool
var size_head:float

func sculpt(i:int)->void:
	var info:Array=LOOK[i]
	n=i
	race=info[0]
	skin=Color(info[1])
	hair=Color(info[2])
	coat=Color(info[3])
	trim=Color(info[4])
	metal=Color(info[5])
	glow=Color(info[6],.25)
	hat=info[7]
	heavy=race in ["orc","ogre","oni","bull","dwarf"]
	mage=n in [11,15,17,24]
	wide={"gob":.92,"liz":.9,"fin":1.0,"orc":1.31,"dwarf":1.44,"ogre":1.80,"oni":1.55,"bull":1.85}.get(race,.94)
	hip=.58 if race=="dwarf" else (.69 if race in ["ogre","bull","gob"] else .82)
	shoulder=hip+(.56 if race=="gob" else (.69 if heavy else .61))
	size_head=1.46 if race=="gob" else (1.21 if heavy else (1.13 if race in ["liz","bird","fin"] else 1.))
	head=Vector3(0,shoulder+.194,-.148 if race in ["ogre","bull","gob"] else -.052)
	_torso()
	_skull()
	for s:int in [-1,1]:
		_leg(s)
		_arm(s,info[8 if s==1 else 9])
		if race=="bird" or i==24:_wing(s)
	if race in ["fin","liz","bull","devil"]:_tail()
	if n in [0,2,10,14,17,24]:_train()

func _torso()->void:
	_part("chest",Y*hip)
	var w:=wide
	var d:=.175 if heavy else .137
	var armor:=n in [8,9,12,16,19,21,23]
	var jacket:=metal if armor else coat
	# Tailored silhouette and stepped collar
	_form(O,[[hip-.103,.211*w,d],[hip+.08,.183*w,d*.91],[shoulder-.19,.222*w,d+.022,-.025],[shoulder-.01,w*.245,d+.012,-.018],[shoulder+.08,w*.13,d*.79]],skin if n in [13,20,23] else jacket,12)
	_rod(Y*shoulder,head,.116*size_head,.09*size_head,skin)
	if mage or n in [6,14]:
		var low:=.14 if mage else .48
		_form(O,[[low,.36,.25,.077],[hip-.18,.26,.18,.04],[hip+.06,.167,.136]],coat,14)
		_form(O,[[low,.365,.255,.077],[low+.042,.35,.25,.074]],trim,14)
		_form(O,[[low,.155,.05,-.164],[hip+.084,.052,.041,-.115]],coat.lightened(.25))
		for s:int in [-1,1]:
			_rod(Vector3(s*.138,low,-.186),Vector3(s*.056,hip+.069,-.143),.012,.013,metal)
		for j in 3:_gem(Vector3(0,hip-.037-j*.15,-.17-j*.013),.028,.051,.023,metal)
		for j in 12:
			var phi:=j*TAU/12
			var q:=Vector3(.357*cos(phi),low+.031,.25*sin(phi)+.077)
			var tip:=Vector3(.279*cos(phi),low+.178,.221*sin(phi)+.063)
			_rod(q,tip,.027,.001,metal if n==24 else trim,4)
	elif n in [8,9,12,16,19,21,23]:
		for j in range(-2,3):
			var q:=Vector3(.079*w*j,hip-.03,-.193+.013*absf(j))
			var end:=q+Vector3(.035*j,-.31+.041*absf(j),-.058+.026*absf(j))
			_rod(q,end,.078*w,.047*w,coat if j%2==0 else metal.darkened(.24),4)
			_rod(q.lerp(end,.847),q.lerp(end,.92),.064*w,.065*w,trim,4)
			_gem(q.lerp(end,.451)-Z*.064*w,.022,.044,.024,BRASS)
	elif n in [0,1,2,3,4,5,7,10,13,18,20,22]:
		var sash:=trim if n in [0,2,5,10,13,20] else coat
		_form(O,[[hip-.153,.238*w,d+.05],[hip,.22*w,d+.025]],sash,12)
		_form(O,[[hip-.153,.24*w,d+.057],[hip-.119,.242*w,d+.053]],sash.lightened(.18),12)
		for j in range(-2,3):
			var q:=Vector3(.071*w*j,hip-.105,-.18+.013*absf(j))
			_rod(q,q+Vector3(.016*j,-.168+.041*absf(j),-.064),.069*w,.001,sash,4)
	if armor:
		for j in 3:
			var p:=Y*(shoulder-.135-j*.085)-Z*(d+.034)
			for s:int in [-1,1]:
				_rod(p,p+Vector3(s*w*.206,.118,.089),.043,.061,jacket.lightened(.11*j),5)
				_rod(p-Y*.039,p+Vector3(s*w*.205,.078,.09),.014,.016,trim,5)
	else:
		for s:int in [-1,1]:
			_rod(Vector3(.145*s*w,shoulder+.035,-d*.85),Vector3(0,shoulder-.24,-d-.046),.048,.018,trim,5)
		var a:=Vector3(-.2*w,shoulder,-d*.8)
		var b:=Vector3(.158*w,hip+.07,-d*.68)
		var m:=Y*(shoulder-.248)-Z*(d+.06)
		_rod(a,m,.047,.045,LEATHER,5)
		_rod(m,b,.046,.039,LEATHER,5)
	_gem(Y*(shoulder-.181)-Z*(d+.078),.063,.084,.039,metal)
	_gem(Y*(shoulder-.181)-Z*(d+.106),.037,.057,.024,glow)
	_form(O,[[hip,.214*w,d+.025],[hip+.101,.204*w,d+.015]],LEATHER,12)
	_square(Y*(hip+.05)-Z*(d+.027),.152*w,.099,.037,BRASS)
	_square(Y*(hip+.05)-Z*(d+.048),.088*w,.051,.014,DARK)
	for s:int in [-1,1]:
		var q:=Vector3(.201*w*s,hip-.005,-.079)
		_egg(q,.064,.103,.071,BROWN,6)
		_square(q+Y*.037-Z*.046,.112,.058,.068,LEATHER)
		_gem(q+Y*.027-Z*.083,.016,.018,.012,GOLD)
	if n==13:
		for j in 3:
			var q:=Vector3(.159+j*.068,hip-.035,-.173)
			_loop(q,.03,.008,BRASS)
			_rod(q-Y*.03,q-Y*(.17+.034*j),.01,.012,BRASS)
			_square(q-Y*(.154+j*.034)-X*.016,.037,.04,.02,BRASS)
	if n in [0,2,10,14,17,24]:
		_form(Y*shoulder-Z*.048,[[-.072,.231,.204],[-.016,.28,.249],[.055,.245,.21],[.086,.199,.19]],trim,12)
		_egg(Vector3(.17,shoulder-.03,-.171),.087,.078,.062,trim.darkened(.16),7)
	if n in [3,4,18]:
		var p:=Y*(shoulder-.14)+Z*.212
		if n==4:
			_rod(p-Y*.22,p+Y*.26+X*.154,.087,.113,LEATHER)
			for j in 4:
				var tip:=p+Vector3(.12+j*.055,.43+sin(j)*.04,0)
				_rod(p,tip,.01,.009,BROWN)
				_rod(tip-Y*.12,tip,.029,.016,trim,4)
		elif n==3:
			_square(p,.45,.5,.26,LEATHER)
			for j in 3:
				_flask(p+Vector3((j-1)*.142,.3,0),[glow,Color("d24b62",.4),Color("62d3fc",.4)][j],.077)
		else:
			_rod(p-Y*.365,p+Y*.314,.205,.211,metal,12)
			for j:int in [-1,1]:
				_rod(p+Y*j*.266,p+Y*j*.325,.222,.217,DARK,12)
				var chimney:=p+X*j*.087+Y*.28
				_rod(chimney,chimney+Y*.31,.051,.062,metal,9)
				_rod(chimney+Y*.274,chimney+Y*.334,.078,.081,DARK,9)
				_rod(chimney+Y*.334,chimney+Y*.337,.06,.06,glow)

func _loop(p:Vector3,r:float,g:float,c:Color)->void:
	for j in 10:
		var a:=TAU*j*.1
		var b:=a+TAU*.1
		_rod(p+Vector3(cos(a),sin(a),0)*r,p+Vector3(cos(b),sin(b),0)*r,g,g,c,5)

func _skull()->void:
	var h:=head
	var k:=size_head
	_part("face",h-Y*.113,"chest")
	var long_muzzle:=race in ["liz","bull","fin"]
	var long_hair:=n in [2,7,10,11,14,17,22,24]
	_egg(h,.167*k,.181*k,.179*k,skin,12)
	_egg(h-Y*.079*k-Z*.049*k,.128*k,.106*k,.122*k,skin,10)
	if race in ["orc","ogre","gob","oni"]:
		_egg(h+Vector3(0,-.091,-.125)*k,.144*k,.087*k,.103*k,skin,10)
		_rod(h+Vector3(-.099,-.082,-.216)*k,h+Vector3(.099,-.069,-.221)*k,.008*k,.012*k,LEATHER)
		for j in range(-2,3):
			var tooth:=h+Vector3(.028*j,-.068+.002*j,-.224)*k
			_rod(tooth,tooth-Y*.017*k,.01*k,.002,BONE,4)
		_egg(h+Vector3(0,-.036,-.168)*k,.049*k,.038*k,.064*k,skin.lightened(.11))
	elif long_muzzle:
		var mu:=skin.lightened(.25)
		_egg(h+Vector3(0,-.077,-.163)*k,.143*k,.084*k,.151*k,mu,10)
		_egg(h+Vector3(0,-.109,-.18)*k,.141*k,.039*k,.13*k,LEATHER)
		_egg(h+Vector3(0,-.14,-.165)*k,.135*k,.05*k,.131*k,mu)
		if race=="bull":_loop(h+Vector3(0,-.134,-.331)*k,.067*k,.014,GOLD)
	else:
		_gem(h-Y*.052-Z*.176,.021,.046,.023,skin.lightened(.07))
		_rod(h+Vector3(-.043,-.104,-.158),h+Vector3(.043,-.102,-.158),.006,.005,Color("773544"))
	if hat in ["tuft","mane","brim","witch","tricorn","crown"] or long_hair:
		_egg(h+Vector3(0,.064,.03)*k,.183*k,.144*k,.178*k,hair,10)
		for j in 5:
			var u:float=(j-2.)*.051
			_rod(h+Vector3(u,.117,-.092)*k,h+Vector3(u*1.52+.038,.061+.03*cos(j*2.7),-.189)*k,.046*k,.002,hair.lightened(.037*j))
		if hat in ["tuft","mane"]:
			for j in 5:
				var p:=h+Vector3((j-2)*.041,.149,.007)*k
				_rod(p,p+Vector3((j-2)*.045,.159-.029*absf(j-2),.193)*k,.072*k,.002,hair.lightened(.037*j))
	if race=="dwarf" or n==6:
		_egg(h+Vector3(0,-.156,-.087),.189,.195,.114,hair,10)
		for j in 5:
			var p:=h+Vector3((j-2)*.057,-.167,-.136)
			var q:=p+Vector3((j-2)*.006,-.306+.048*absf(j-2),-.115)
			_rod(p,q,.064,.009,hair.lightened(.045*j),7)
			_rod(p.lerp(q,.55),p.lerp(q,.66),.044,.037,BRASS)
	if n in [2,10]:
		_form(h,[[-.213,.109,.116,-.028],[-.117,.151,.171,-.034],[-.047,.17,.192,-.023]],coat.lightened(.1),12)
		_rod(h+Vector3(-.114,-.105,-.162),h+Vector3(.13,-.057,-.148),.015,.009,trim)
	if race=="bird" or hat=="mask":
		_form(h,[[-.164,.007,.008,-.288],[-.047,.065,.09,-.232],[.018,.043,.041,-.174]],metal if hat!="mask" else BONE)
	for s:int in [-1,1]:
		var f:=Vector3(s,1.,1.)
		if race in ["gob","orc","devil","fin","bull","oni"]:
			var ear:=h+f*Vector3(.118,-.012,0)*k
			var tip:=ear+f*Vector3(.242 if race=="gob" else .161,.127 if race!="bull" else -.06,.074)*k
			_rod(ear,tip,.084*k,.002,skin,6)
			_rod(ear+f*Vector3(.042,0,-.07)*k,tip-Z*.016,.041*k,.002,skin.lerp(Color("ee7968"),.55),5)
			if s==-1 or n==24:_gem(ear+f*Vector3(.081,-.062,-.063)*k,.024,.062,.025,GOLD)
		if race=="fin":
			for j in 3:
				_rod(h+X*.143*s,h+f*Vector3(.36,j*.137-.103,.07),.054,.002,trim,5)
		if race in ["devil","bull","oni"]:
			var horn:=BONE if race!="devil" else DARK
			if race=="bull" and s==-1:horn=SILVER
			var start:=h+f*Vector3(.114,.1,.036)*k
			var bulge:=start+f*Vector3(.27 if race=="bull" else .136,.08,.048)*k
			var point:=bulge+f*Vector3(.126 if race=="bull" else -.051,.257,-.13)*k
			if race=="oni":
				bulge=start+f*Vector3(.045,.106,-.065)
				point=bulge+f*Vector3(.048,.108,-.106)
			_rod(start,bulge,.097*k,.071*k,horn,9)
			_rod(bulge,point,.072*k,.002,horn,9)
			_rod(start.lerp(bulge,.26),start.lerp(bulge,.5),.102*k,.093*k,GOLD,9)
			_rod(bulge.lerp(point,.4),bulge.lerp(point,.49),.054*k,.042*k,trim)
			if n==17:_rod(bulge.lerp(point,.42),bulge+f*Vector3(.119,.218,-.044),.037,.002,glow)
		if long_hair or hat=="mane":
			for j in 3:
				var p:=h+f*Vector3(.14,.059,.089*j-.069)*k
				var m:=p+f*Vector3(.029,-.234,.068)*k
				var q:=m+f*Vector3(.043,-.15-j*.074,.203)
				_rod(p,m,.052*k,.078*k,hair.lightened(.07*j))
				_rod(m,q,.078*k,.003,hair.lightened(.07*j))
		if race=="dwarf" or n==6:
			_rod(h-Y*.088-Z*.18,h+f*Vector3(.167,-.118,-.194),.046,.007,hair.lightened(.21))
		if long_muzzle:
			_egg(h+Vector3(.067*s,-.056,-.302)*k,.02*k,.017*k,.012*k,LEATHER,6)
			for j in 3:
				var p:=h+f*Vector3(.073+j*.021,-.088,-.292+j*.021)*k
				_rod(p,p-Y*.043,.017,.001,BONE)
		if race in ["gob","orc","ogre","oni"]:
			var q:=h+f*Vector3(.088,-.122,-.192)*k
			_rod(q,q+f*Vector3(.026,.073 if race=="gob" else .142,-.042)*k,.025*k,.001,BONE)
		var eye:=h+f*Vector3(.072,.004,-.163)*k
		if long_muzzle:eye+=f*Vector3(.009,.049,-.024)*k
		var e:=k*(1.12 if race=="gob" else (1. if long_muzzle else .83))
		_egg(eye,.061*e,.041*e,.023*e,DARK,9)
		_egg(eye-Z*.007,.052*e,.03*e,.022*e,glow if race!="human" else LINEN,9)
		_egg(eye-X*s*.01-Z*.028*e,.014*e,.023*e,.009*e,INK,7)
		_egg(eye-X*.016-Z*.036*e+Y*.01,.006,.007,.005,Color.WHITE,5)
		_rod(eye+f*Vector3(-.049,.016,-.022)*k,eye+f*Vector3(.071,.061,.012)*k,.014*k,.022*k,hair.darkened(.18))
		if hat in ["goggle","welder","mask"]:
			_loop(eye-Z*.053,.065*e,.013,BRASS)
			_egg(eye-Z*.056,.056*e,.057*e,.019,Color(glow.darkened(.53),.72))
			_rod(eye-Z*.081-X*.017,eye-Z*.076+Y*.039+X*.016,.008,.007,LINEN)
			_gem(eye-Z*.082-X*.031-Y*.026,.009,.01,.004,LINEN)
		if n==6 and s==1:
			_egg(eye-Z*.032,.064,.054,.019,DARK)
			_rod(eye-Z*.031,h+Vector3(.158,.088,-.033),.014,.016,DARK)
	_headgear(h,k)

func _headgear(h:Vector3,k:float)->void:
	var high:=h+Y*.131*k
	match hat:
		"straw","brim","witch","tricorn":
			if hat=="straw":h+=Y*.112
			elif hat=="tricorn":h+=Y*.046
			else:h+=Y*.024
			var c:=Color("e2ad53") if hat=="straw" else coat
			var r:=.449 if hat=="witch" else .334
			if hat=="straw":
				_form(h,[[.048,.362,.362],[.07,.359,.359],[.293,.043,.043]],c,16)
				_form(h,[[.168,.233,.233],[.196,.203,.203]],BROWN,16)
				return
			_form(h,[[.081,r,r*.94],[.112,r,r*.94],[.165,.205,.211],[.261,.149,.162]],c,16)
			_form(h,[[.083,r+.007,r*.94+.005],[.096,r+.007,r*.94+.005]],metal,16)
			_form(h,[[.155,.217,.217],[.199,.197,.199]],trim,14)
			if hat=="witch":
				_form(h,[[.234,.171,.179],[.381,.135,.118,.026,.057],[.502,.084,.093,.019,.167],[.472,.053,.052,.007,.296],[.401,0,0,-.012,.362]],coat,13)
				_gem(h+Vector3(.354,.357,-.023),.036,.084,.033,glow)
			if hat=="tricorn":
				for j in 3:
					var v:=X.rotated(Y,TAU*j/3.)
					var w:=X.rotated(Y,TAU*(j+1)/3.)
					_rod(h+v*.335+Y*.103,h+w*.335+Y*.103,.078,.084,coat)
					_rod(h+v*.336+Y*.181,h+w*.336+Y*.181,.016,.017,GOLD)
			if hat=="brim":
				for j in 3:
					_rod(high-X*.164,high+Vector3(-.272-.091*j,.437-.101*j,.093),.048,.001,trim.lightened(.21*j))
			_gem(h+Y*.171-Z*.217,.051,.056,.029,metal)
		"bucket","helm","wings","spikes","welder":
			_form(h,[[.026*k,.205*k,.194*k],[.152*k,.197*k,.191*k],[.219*k,.122*k,.137*k],[.229*k,.031,.042]],metal,12)
			_form(h,[[.031*k,.213*k,.205*k],[.066*k,.214*k,.206*k]],trim,12)
			_square(h+Y*.009-Z*.202*k,.052,.199,.025,metal)
			for s:int in [-1,1]:
				_square(h+Vector3(.145*s,-.018,-.097)*k,.064,.214,.093,metal)
				if hat=="wings":
					for j in 3:_rod(h+X*.171*s*k,h+Vector3((.403-j*.069)*s,.191+.089*j,.006),.058,.002,LINEN,5)
				if hat=="spikes":_rod(high+X*.074*s,high+Vector3(.37*s,.25,.055),.097,.002,DARK)
			if hat=="helm":_rod(high+Y*.099,high+Y*.275,.076,.012,hair)
			if hat=="welder":_square(high-Z*.142,.339,.124,.211,metal)
		"hood","mask":
			_form(h,[[-.272,.249,.183,.127],[.031,.213,.186,.092],[.21,.134,.152,.025],[.259,.034,.024,-.042]],coat,10)
			for s:int in [-1,1]:
				var p:=h+Y*.242-Z*.081
				var q:=h+Vector3(.174*s,.099,-.147)
				_rod(p,q,.045,.054,coat)
				_rod(q,h+Vector3(.187*s,-.212,-.056),.062,.085,coat)
				_rod(p-Z*.045,q-Z*.051,.009,.014,trim)
		"crest","fin":
			for j in 6:
				var p:=high+Vector3(0,-j*.053,j*.067-.083)
				_rod(p,p+Vector3(0,.292-j*.023,.127+j*.029),.073,.003,trim if j%2==0 else hair)
		"crown","fan":
			_form(h,[[.065,.194,.208],[.136,.206,.211]],metal,14)
			for j in range(-4,5):
				var v:=Vector3(sin(j*.366),cos(j*.366),0)
				var p:=h+v*.15+Z*.012
				var z:=.54-absf(j)*.048 if hat=="crown" else .46
				var q:=h+v*z+Z*.093
				_rod(p,q,.089,.009,metal if j%2==0 else trim,5)
				_gem(q,.029,.054,.035,glow)
			_gem(high-Z*.218,.048,.083,.037,glow)

func _leg(s:int)->void:
	var sp:=X*s*wide
	var above:=Y*hip+sp*.109
	var knee:=Y*hip*.549+sp*.174-Z*.062
	var ankle:=Y*.148+sp*.18+Z*.048
	var hoof:=race=="bull"
	var claw:=race in ["liz","fin","bird"]
	var greave:=n in [8,9,12,16,19,21,23]
	var stock:=skin if n in [7,13,16,20,22,23] else coat.darkened(.29)
	var shoe:=metal.darkened(.18) if greave else LEATHER
	_part("leg"+str(s),above)
	_rod(above,knee,.119*wide,.081*wide,stock,9)
	_rod(knee,ankle,.095*wide,.057*wide,skin if claw else shoe)
	_rod(knee,knee.lerp(ankle,.192),.111*wide,.104*wide,trim)
	if greave:
		_gem(knee-Z*.079*wide,.105*wide,.127,.067,metal)
		_gem(knee-Z*.126*wide,.062,.069,.032,trim)
	if hoof:
		for j:int in [-1,1]:
			var toe:=ankle+X*.069*j-Y*.071-Z*.087
			_form(toe,[[-.077,.083,.167],[-.046,.089,.169],[.073,.063,.133,.035]],DARK,7)
	elif claw:
		_egg(ankle-Y*.052-Z*.057,.091,.077,.143,skin)
		for j:int in [-1,0,1]:
			_rod(ankle+Vector3(j*.043,-.063,-.098),ankle+Vector3(j*.106,-.142,-.31+.054*absf(j)),.04,.002,BONE,6)
	else:
		var boot:=ankle-Y*.148-Z*.069
		_form(boot,[[0,.087*wide,.165],[.056,.095*wide,.179],[.124,.083*wide,.147,.024],[.162,.069*wide,.087,.067]],shoe)
		_rod(ankle-Y*.012,ankle+Y*.037,.088*wide,.093*wide,BRASS if greave else BROWN)
		_form(boot,[[.001,.092*wide,.171],[.027,.1*wide,.181]],DARK)

func _arm(s:int,item:String)->void:
	var sh:=Vector3(.229*wide*s,shoulder-.034,-.012)
	var el:=Vector3((.252*wide+.105)*s,shoulder-.304,.008)
	var hand:=Vector3((.252*wide+.157)*s,shoulder-.43,-.322)
	if item in ["shield","sun","door","shell","book","bow","orb","cannon","fist"]:
		hand+=Vector3(s*.036,.145,-.073)
	if item in ["ice","star","fork","spear","incense","rose","vial","great"]:
		hand+=Vector3(.048*s,.078,-.059)
	if item in ["knife","claw"]:
		hand.x+=s*.127
		hand.z+=.106
	if n in [11,17,24]:
		el.x+=s*.12
		hand.x+=s*.104
	var k:=sqrt(wide)
	var sleeve:=skin if n in [0,1,7,8,12,13,16,20,22,23] else coat
	var gauntlet:=metal if n in [8,9,12,16,18,19,21,23] else LEATHER
	_part("arm"+str(s),sh,"chest")
	_rod(sh,el,.097*k,.086*k,sleeve,9)
	_egg(sh.lerp(el,.39),.104*k,.129*k,.1*k,sleeve)
	_rod(el,hand,.091*k,.053*k,sleeve if mage else gauntlet,8)
	_rod(el.lerp(hand,.135),el.lerp(hand,.263),.104*k,.096*k,trim)
	_rod(el.lerp(hand,.717),el.lerp(hand,.863),.082*k,.076*k,metal)
	if heavy or n in [4,12,14,18,24]:
		var pad:=sh+X*.04*s
		var steel:=metal if n not in [13,20] else LEATHER
		if n not in [13,20] or s==-1:
			_form(pad,[[-.117,.166*k,.174*k],[-.008,.169*k,.174*k],[.1,.111*k,.126*k],[.129,.052*k,.066*k]],steel,9)
			_form(pad,[[-.119,.177*k,.183*k],[-.084,.176*k,.183*k]],trim,9)
			_gem(pad-Z*.169*k,.049,.067,.041,glow)
			if n in [13,16,20,21,23,24]:
				for j:int in [-1,0,1]:
					var anchor:=pad+Vector3(s*.056,.054,.083*j)
					var tip:=anchor+Vector3(s*(.19-.078*absf(j)),.191,.046*j)
					_rod(anchor,tip,.067,.003,BONE if n!=20 else glow,6)
	else:
		_egg(sh,.12,.124,.129,coat)
		_rod(sh.lerp(el,.242),sh.lerp(el,.343),.119,.117,trim)
	var glove:=skin if n in [0,1,3,5,7,11,13,16,17,20,22,23,24] else gauntlet.darkened(.24)
	_egg(hand,.076*k,.078*k,.078*k,glove)
	for j:int in [-1,0,1]:
		var f:=hand+Y*j*.037*k-Z*.061*k
		_rod(f-X*.041*s*k,f+X*.035*s*k,.022*k,.021*k,glove.lightened(.055),6)
	_egg(hand+Vector3(-.052*s,.032,-.039)*k,.035*k,.037*k,.045*k,glove)
	if item!="none":
		_part("weapon"+str(s),hand,"arm"+str(s))
		_item(item,hand,s)

func _item(item:String,p:Vector3,s:int)->void:
	var sid:=X*s
	var tip:=p+Vector3(.165*s,.691,-.21)
	var grip:=Vector3(.57*s,.61,-.459).normalized()
	if item=="foil":grip=Vector3(.68*s,.423,-.725).normalized()
	var mid:=p+grip*.184
	match item:
		"short","saber","knife","foil":
			var len:=.551 if item=="short" else (.36 if item=="knife" else .772)
			var width:=.025 if item=="foil" else .071
			var axis:=(sid*grip.y-Y*absf(grip.x)).normalized()*width
			var high:=mid+grip*len
			var spine:=mid.lerp(high,.74)
			if item=="saber":
				spine+=sid*.034
				high+=sid*.187+Z*.056
			_rod(p-grip*.171,mid,.037,.031,LEATHER)
			_gem(p-grip*.169,.061,.061,.054,metal)
			_rod(mid-axis.normalized()*.166,mid+axis.normalized()*.166,.024,.026,BRASS)
			if item in ["saber","foil"]:
				_rod(mid+axis.normalized()*.154,p-grip*.134+sid*.103,.02,.018,BRASS)
				_rod(p-grip*.134+sid*.103,p-grip*.16,.018,.02,BRASS)
				if item=="foil":_egg(mid,.121,.071,.089,BRASS)
			for j:int in [-1,1]:
				var side:=axis*j
				var ridge:=Z*.023
				var col:=SILVER if j==1 else LINEN
				_quad(mid-ridge,mid+side,spine+side,spine-ridge,col)
				_quad(mid+ridge,spine+ridge,spine+side,mid+side,col)
				_tri(spine-ridge,spine+side,high,col)
				_tri(spine+ridge,high,spine+side,col)
			_gem(mid-Z*.058,.045,.058,.031,glow)
		"sickle","hook":
			var r:=.168 if item=="sickle" else .093
			var center:=p+Y*(r+.196)
			_rod(p-Y*.098,p+Y*.209,.053,.043,BROWN if item=="sickle" else BRASS)
			for j in 9:
				var a1:=j*.51
				var a2:=(j+1)*.51
				var k:=.049*(1.-j/9.)
				_rod(center-(Y*cos(a1)+sid*sin(a1))*r,center-(Y*cos(a2)+sid*sin(a2))*r,k,k-.005,SILVER)
		"axe","great","mace","log","hammer","kanabo","wrench":
			var large:=item in ["great","kanabo","log"]
			var rad:=.048 if large else .037
			if large:tip+=Y*.227+sid*.175
			if item=="great":tip+=sid*.283-Y*.287
			var dir:=p.direction_to(tip)
			var bottom:=p-dir*(.62 if large else .27)
			_rod(bottom,tip,rad,rad*1.12,BROWN if item!="wrench" else metal,9)
			_rod(bottom,bottom+dir*.083,rad*1.46,rad*1.4,BRASS)
			_rod(p+dir*.136,p+dir*.187,rad*1.24,rad*1.29,BRASS)
			if item=="mace":
				_egg(tip,.174,.194,.173,metal)
				for j in 8:
					_rod(tip,tip+X.rotated(Z,TAU*j/8.)*.281,.096,.008,SILVER)
				_gem(tip-Z*.15,.077,.124,.058,glow)
			elif item in ["axe","great"]:
				var sc:=1.52 if large else 1.
				var lateral:=Vector3(dir.y,-dir.x,0)
				for j:int in [-1,1]:
					if n==19 and j!=s:continue
					var e:=lateral*sc*j
					var a1:=tip+dir*.105*sc
					var b1:=tip-dir*.146*sc
					var c1:=tip+e*.29+dir*.244*sc
					var d1:=tip+e*.293-dir*.29*sc
					var m:=tip+e*.349
					var ridge:=tip+e*.203-Z*.071
					var edge:=metal.lightened(.38)
					_tri(a1,b1,ridge,metal)
					_tri(a1,ridge,c1,metal.lightened(.12))
					_tri(b1,d1,ridge,metal.darkened(.17))
					_tri(c1,ridge,m,edge)
					_tri(m,ridge,d1,edge)
					_rod(c1,m,.012,.017,LINEN)
					_rod(m,d1,.017,.012,LINEN)
					_gem(ridge-Z*.025,.038*sc,.076*sc,.039*sc,glow)
					_tri(c1,a1,b1,metal)
					_tri(b1,d1,c1,metal)
					_rod(b1,ridge,.013,.022,trim)
					_rod(ridge,a1,.023,.014,trim)
				_rod(tip-dir*.171*sc,tip+dir*.118*sc,.084*sc,.076*sc,BRASS)
				_gem(tip-Z*.076*sc,.069*sc,.093*sc,.037,glow)
			elif item=="hammer":
				_square(tip,.51,.245,.242,metal)
				for j:int in [-1,1]:_square(tip+X*.213*j,.081,.271,.267,trim)
				_gem(tip-Z*.123,.079,.096,.033,glow)
			elif item=="wrench":
				_egg(tip,.111,.095,.044,metal)
				for j:int in [-1,1]:
					_rod(tip+X*.079*j,tip+X*.099*j+Y*.179,.047,.041,metal,4)
			else:
				var main:=BROWN if item=="log" else DARK
				var start:=tip-dir*.634
				var end:=tip+dir*.136
				_rod(start,end,.099,.174,main,10)
				for j in 3:
					var z:=start.lerp(end,.16+j*.366)
					_rod(z,z+dir*.056,.133+.026*j,.138+j*.025,metal,10)
					if item=="kanabo":
						for l in range(0,8,2):
							_rod(z,z+X.rotated(Y,TAU*l/8.)*.26,.059,.002,glow)
				if item=="log":
					_rod(end,end+dir*.021,.149,.143,Color("d4a36a"))
					_rod(end+dir*.02,end+dir*.024,.089,.082,BROWN)
		"bow":
			for j:int in [-1,1]:
				var out:=p+Vector3(.08,j*.33,-.177)
				var end:=p+Vector3(.132,j*.641,.015)
				_rod(p,out,.034,.027,BROWN)
				_rod(out,end,.031,.013,BRASS)
				_rod(end,p+Z*.163,.005,.006,LINEN)
				_gem(out,.038,.071,.038,glow)
		"ice","star","fork","spear","incense":
			tip=p+Y*.899+sid*.105
			_rod(p-Y*.906-sid*.105,tip,.031,.034,metal if mage else BROWN,9)
			for j in 3:_rod(tip-Y*(.06+j*.075),tip-Y*(.03+j*.075),.049,.049,BRASS)
			if item in ["fork","spear"]:
				for j:int in [-1,0,1]:
					if item=="spear" and j!=0:continue
					var z:=tip+X*j*.145
					if j!=0:_rod(tip-Y*.096,z,.034,.022,metal)
					_rod(z,z+Y*.214,.021,.022,metal)
					_gem(z+Y*(.293-.078*absf(j)),.048,.183,.034,SILVER)
				_gem(tip-Z*.031,.041,.067,.029,glow)
			elif item=="incense":
				_rod(tip,tip+sid*.217,.026,.031,metal)
				var z:=tip+sid*.217
				_rod(z,z-Y*.232,.01,.01,metal)
				_form(z,[[-.49,.031,.031],[-.436,.127,.127],[-.25,.098,.098],[-.199,.021,.021]],metal)
				_form(z,[[-.391,.13,.13],[-.284,.119,.119]],glow)
			else:
				var z:=tip+Y*.214
				_loop(z,.207,.019,metal)
				for j in 8:
					var v:=X.rotated(Z,TAU*j/8)
					_rod(z+v*.188,z+v*(.337 if j%2==0 else .271),.046,.002,metal if item=="star" else glow)
				_gem(z,.109,.182,.101,glow)
				_gem(z-Z*.09,.046,.078,.022,Color("ffffff",.2))
		"sun","shell","door":
			var z:=p-Z*.152
			var r:=.406 if n==21 else .338
			if item=="door":
				_square(z,r*1.67,.85,.115,metal.darkened(.19))
				_square(z-Z*.066,r*1.44,.727,.04,metal)
				for j:int in [-1,1]:
					_square(z+Y*.319*j-Z*.097,r*1.52,.053,.034,trim)
					for k:int in [-1,1]:_egg(z+Vector3(.197*k,.316*j,-.129),.021,.021,.021,BRASS)
					_square(z+sid*.266+Y*.206*j,.064,.136,.152,LEATHER)
				if n==8:
					for j in 4:_square(z+Vector3(.093*j-.139,.044,-.1),.049,.238,.024,DARK)
			else:
				_rod(z,z-Z*.119,r,r*.936,metal,14)
				_rod(z-Z*.119,z-Z*.148,r*.852,r*.841,coat,14)
				for j in 12:
					var v:=X.rotated(Z,TAU*j/12)
					_rod(z-Z*.146+v*.047,z-Z*.136+v*r*(1.245 if n==21 else .899),.047,.005,trim,5)
				_egg(z-Z*.161,.157,.157,.083,metal)
			_gem(z-Z*(.231 if item!="door" else .157),.093,.138,.059,glow)
		"claw","fist":
			if item=="claw":
				for j:int in [-1,0,1]:
					var q:=p+X*j*.041
					_rod(q,q-Y*.18-Z*.205,.027,.003,metal)
			else:
				_egg(p,.226,.221,.218,Color("719bde"),7)
				for j in range(-2,3):
					_gem(p+Vector3(j*.077,.026,-.175+.022*absf(j)),.074,.159,.079,glow)
				for j:int in [-1,1]:
					_rod(p+sid*.086,p+sid*.257+Y*.271+Z*.093*j,.092,.002,SILVER)
		"cannon":
			_rod(p+Z*.353,p-Z*.457,.171,.129,metal,12)
			for j in 3:
				var z:=p+Z*(.244-j*.35)
				_rod(z,z-Z*.082,.198-j*.015,.199-j*.015,DARK,12)
			_rod(p-Z*.538,p-Z*.543,.112,.112,glow,12)
			_rod(p-Z*.543,p-Z*.547,.084,.085,DARK,12)
		"orb":
			var z:=p+Y*.245
			_gem(z,.126,.176,.128,glow)
			for j in 5:
				var v:=X.rotated(Y,TAU*j/5.)*.18
				_gem(z+v+Y*.034*sin(j*2.7),.031,.066,.032,metal)
		"book":
			_square(p-Z*.089,.274,.32,.073,LINEN)
			_square(p-Z*.117,.292,.35,.042,coat)
			_gem(p-Z*.148,.09,.13,.022,metal)
			_gem(p-Z*.165,.048,.077,.019,glow)
		"vial":_flask(p+Y*.153,glow,.156)
		"roll":
			_rod(p-Y*.207,p+Y*.211,.047,.047,LINEN,10)
			_rod(p+Y*.11,p+Y*.153,.055,.055,RED,10)
		"rose":
			_rod(p-Y*.11,p+Y*.27,.013,.011,SEA)
			for j in 6:_egg(p+Y*.27+X.rotated(Y,TAU*j/6.)*.051,.063,.058,.064,trim,6)
			_gem(p+Y*.322,.052,.044,.048,DARK)

func _flask(p:Vector3,c:Color,r:float)->void:
	_egg(p,r,r,r,c)
	_rod(p+Y*r*.689,p+Y*r*1.37,r*.337,r*.318,SILVER)
	_rod(p+Y*r*1.21,p+Y*r*1.53,r*.406,r*.392,BROWN)
	_gem(p+Vector3(.41,.37,-.797)*r,.143*r,.224*r,.093*r,Color("fffffd",.1))

func _wing(s:int)->void:
	var q:=Vector3(.158*s,shoulder-.071,.128)
	_part("wing"+str(s),q,"chest")
	var e:=q+Vector3(.548*s,.421,.299)
	var tip:=e+Vector3(.676*s,.195,.267)
	_rod(q,e,.091,.064,hair if n!=24 else DARK)
	_rod(e,tip,.071,.019,metal)
	if n==24:
		var low:=q+Y*.037
		for j in 5:
			var u:float=float(j)/4
			var start:=e.lerp(tip,u)
			var corner:=start+Vector3(s*(.012+u*.379),-.952+u*.566,.29)
			if j==0:
				_tri(low,e,corner,coat)
			else:
				var prior:=e.lerp(tip,u-.25)
				var curve:=low.lerp(corner,.492)+Y*.15-Z*.056
				_quad(prior,start,curve,low,coat.lightened(.025*j))
				_tri(start,curve,corner,trim.darkened(.42))
				_rod(curve,low,.012,.006,trim)
				_rod(curve,corner,.012,.006,trim)
			_rod(start,corner,.033,.005,metal)
			_gem(corner,.027,.059,.024,glow)
			low=corner
		_rod(e,e+Vector3(s*.078,.221,-.067),.046,.003,GOLD)
	else:
		var prev:=q
		var prev_mid:=q
		for j in 13:
			var u:=float(j)/12.
			var root:=q.lerp(e,u*2.) if u<=.5 else e.lerp(tip,(u-.5)*2.)
			var end:=root+Vector3(s*(.263+.239*u),-.49-.358*sin(u*PI)+.482*u,.224)
			var c:=trim if j%3==0 else hair.lightened(.014*j)
			var mid:=root.lerp(end,.706)+Z*.018
			if j>0:_quad(prev,root,mid,prev_mid,coat.lightened(.037*j))
			prev=root
			prev_mid=mid
			_rod(root,end,.119,.004,c,5)
			_rod(root-Z*.059,root.lerp(end,.638)-Z*.045,.093,.003,coat.lightened(.025*j),5)
			_rod(root-Z*.129,root.lerp(end,.316)-Z*.111,.041,.002,metal if n==22 else trim,5)

func _tail()->void:
	var q:=Y*hip+Z*.094
	_part("tail",q,"chest")
	var th:=.044 if race in ["bull","devil"] else .131
	var t:=q+Vector3(-.12,-.29,.35)
	var end:=q+Vector3(-.59,-.34,.719)
	var c:=skin if race not in ["devil","bull"] else hair
	_rod(q,t,th,th*.769,c,9)
	_rod(t,end,th*.769,th*.277,c,9)
	if race=="bull":_rod(end,end-X*.079+Y*.215,.071,.01,hair)
	elif race=="devil":_gem(end,.081,.153,.045,trim)
	else:
		for j in 5:
			var p:=t.lerp(end,j*.222)
			_rod(p,p+Vector3(-.096,.164-j*.018,.027),.062-j*.004,.002,trim,5)

func _train()->void:
	var p:=Y*shoulder+Z*.113
	_part("streamer",p,"chest")
	var scarf:=n in [0,2,10]
	var c:=trim if scarf else coat
	for s:int in [-1,1]:
		var radius:=.067 if scarf else .12
		var right:=.058*s
		var last:=p+X*right
		for j in 7:
			var u:float=(j+1)/7.
			var next:=p+Vector3(right*(1.+3.*u),-1.11*u,.343*u+.11*sin(u*PI))
			if scarf:
				next=p+Vector3(-1.07*u+right,-.133*u+s*.239*u+.059*sin(u*PI*2.),.393*u+.116*sin(u*PI))
			var ws:=(Y if scarf else X)*radius*(1.+.63*u)
			var color:=c if j!=5 else (metal if not scarf else trim.lightened(.31))
			if j==6:
				_tri(last-ws,last+ws,next,color)
			else:
				_quad(last-ws,last+ws,next+ws,next-ws,color)
			_rod(last+ws*s,(next+ws*s) if j!=6 else next,.009,.007,metal if not scarf else trim.darkened(.15),4)
			last=next

func animate(i:int,t:float,phase:float,speed:float,hit:float)->void:
	# Cache hits restore only meshes, so animation reads the immutable profile.
	var g:float=SCALE[i]
	var flying:=i in [7,17,22,24]
	var walk:=sin(phase)*speed
	var breath:=sin(t*2.7+.3*i)
	var style:String=LIST[i][4]
	var swing:=style in ["fan","twin","bite"]
	var cast:=style in ["bolt","rain","drain","ring"]
	var crush:=style in ["slam","leap"]
	body.scale=Vector3.ONE*g
	body.position=Y*(absf(walk)*.041*g)
	if flying:body.position.y=g*(.244+.081*sin(t*3.4)+.097*hit)
	body.position.z=g*hit*(-.142 if swing or crush else -.057)
	rig.chest.rotation=Vector3(-.029*breath-.115*speed-hit*(.309 if crush else .115),.086*walk+hit*(.631 if swing else -.145),.032*walk)
	rig.face.rotation=Vector3(.021*breath+.031*speed+.091*hit,-.074*walk+.087*sin(t*1.41)-(.388*hit if swing else 0.),.019*sin(t*1.85))
	if rig.has("tail"):
		rig.tail.rotation=Vector3(.16*sin(t*3.2),.31*sin(t*2.39)+.24*walk+.317-.28*hit,.083*breath)
	if rig.has("streamer"):
		rig.streamer.rotation=Vector3(-.29*speed-.109*sin(t*3.6),.129*breath-.194*hit,.058*sin(t*4.2))
	for s:int in [-1,1]:
		var key:=str(s)
		var side:=float(s)
		var wkey:="weapon"+key
		var item:String=LOOK[i][8 if s==1 else 9]
		var hand:=.026*breath-.217*side*walk
		var out:=side*(.051+.042*sin(t*2.3))
		var pivot:=0.
		var yaw:=0.
		if flying:
			rig["leg"+key].rotation.x=-.31+.054*breath+.142*side
		else:
			rig["leg"+key].rotation.x=.559*side*walk-.143*hit*side
		if rig.has("wing"+key):
			rig["wing"+key].rotation=Vector3(.153*hit,side*(.267+.193*sin(t*4.)+.24*hit),side*(.182*sin(t*4.3)-.151*hit))
		if cast:
			hand+=.211+.461*hit
			out+=side*(.076+.343*hit)
			pivot=-hand-.272*hit
		elif swing or crush:
			if s==1 or style=="twin":
				hand+=.051+.628*hit
				yaw=hit*.495
				pivot=-.145-hand-hit*(1.12 if crush else .91)
				out+=side*(.145-.148*hit)
			else:hand-=.143*hit
		else:
			hand+=.442*hit
			pivot=-hand-hit*.814
		if item in ["sun","door","shell","book","bow","orb","cannon","fist"]:
			hand=.052+.212*hit
			pivot=-hand
			yaw=0.
		if item in ["spear","ice","fork","star","incense"]:
			pivot=-hand-.64*hit
		if item in ["axe","great","kanabo","log","hammer","mace"]:
			pivot-=.114
		if item in ["short","knife","saber","foil","axe","great","hammer","sickle"]:
			out+=side*(.183 if item!="great" else .237)*(1.-hit)
		if item in ["bow","door","shell","sun"]:
			yaw=side*.209
		rig["arm"+key].rotation=Vector3(hand,yaw,out)
		if rig.has(wkey):rig[wkey].rotation=Vector3(pivot,0.,-.63*out)
