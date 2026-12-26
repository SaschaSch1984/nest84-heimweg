extends RefCounted
## Stable IDs, separate from localized names. Food history is oldest first.
const Lines=preload("res://ecology/lineages.gd")
const REGION={"wiese":"Honigwiesen","wald":"Bernsteinwald","ufer":"Salzhafen","pass":"Windpass","ruine":"Eisglocken","gruft":"Schleierwarte","schlund":"Feuertiegel","riss":"Sternenlinse","karst":"Windkluft","quell":"Tropfsteinhöhle"}
# Nahrung, Lebensräume, Element, Angriff, Technik, LP, Tempo, Kraft, Fundstück, Feldnotiz
const FOOD={
"iron":["Eisen",["karst","schlund","pass"],"Stahl","slam","Eisenstampfer",1.58,.69,1.18,"Erzplatte","Die Schichten klirren beim Gehen. Wer genau hinhört, kann den nächsten Stampfer abzählen."],
"crystal":["Quellglas",["quell","karst","riss","ruine"],"Äther","rain","Prismenregen",.91,.96,1.28,"Prismensplitter","Im ersten Licht brechen sich drei Schatten. Die Splitter treffen genau dort auf, wo sie sich kreuzen."],
"moss":["Waldmoos",["wald","wiese","quell"],"Natur","leap","Rankensprung",1.21,.91,1.04,"Wurzelknospe","Vor einem Sprung krallen sich feine Wurzeln in den Boden. Zurück bleiben kleine grüne Sterne."],
"honey":["Blütennektar",["wiese","wald"],"Licht","twin","Doppelstich",1.09,1.08,.94,"Wachswabe","Der süße Duft lockt Bienen an. Beim zweiten Stich fliegt der ganze Schwarm auf."],
"tide":["Quellwasser",["ufer","quell","wiese"],"Wasser","ring","Gezeitenkranz",1.13,1.03,1.08,"Flutperle","Kurz vor der Welle läuft das Wasser nach innen. Im Auge des Strudels bleibt der Boden trocken."],
"salt":["Steinsalz",["ufer","karst","pass"],"Erde","fan","Salzsalve",1.28,.86,1.12,"Salzrose","Das Salz wächst in scharfen Fächern. Nach einem Schauer sieht man die Abdrücke noch im feuchten Sand."],
"frost":["Gletschereis",["pass","ruine","quell"],"Eis","bolt","Reiflanze",1.16,.90,1.21,"Reifnadel","In der Luft bilden sich winzige Eiskristalle. Einen Atemzug später schießt die Lanze aus dem Boden."],
"ember":["Glutkohle",["schlund","karst","ruine"],"Feuer","charge","Glutwalze",1.07,1.11,1.20,"Glutkern","Die Glut wandert vor dem Ansturm nach vorn. Ein schwarzer Streifen verrät die letzte Laufbahn."],
"venom":["Giftsporen",["wald","gruft","ufer"],"Gift","bite","Giftbiss",.96,1.24,1.23,"Gifttropfen","Fliegen meiden die hellen Tropfen. Färben sie sich gelbgrün, steht der Biss unmittelbar bevor."],
"storm":["Blitzfunken",["pass","riss","ufer"],"Blitz","charge","Blitzritt",.89,1.43,1.12,"Funkenzahn","Zuerst stellen sich die Haare auf. Wenn der Donner ankommt, ist der Angriff schon vorbei."],
"shade":["Nachttau",["gruft","wald","riss"],"Schatten","drain","Schattensog",.94,1.18,1.09,"Dunkelsichel","Die Sichel verdunkelt sich mit jedem geraubten Herzschlag. An ihrer Spitze tropft purpurnes Licht herab."],
"soul":["Seelenlicht",["gruft","riss","ruine"],"Licht","ring","Seelenkreis",1.19,.98,1.12,"Seelenfunke","Die Lichter ziehen den Kreis zuerst in der Luft. Erst beim letzten Ton wandert er auf die Erde."]}
const SLIME={
"hw001":["Eisenschleim","Glasschleim","Moosschleim","Honigschleim","Wellenschleim","Salzschleim","Eisschleim","Glutschleim","Giftschleim","Blitzschleim","Schattenschleim","Seelenschleim"],
"hw002":["Eisenkessel","Glasbrauer","Kräutersülze","Metkessel","Flutkessel","Solebrauer","Reiftopf","Vulkantopf","Hexensud","Donnerkessel","Nachtsud","Seelenbrauer"],
"hw003":["Nagelgelee","Prismengallert","Klettgelee","Wabengelee","Flossenstachel","Soleigel","Eiszapfengelee","Glutdorn","Pestigel","Funkengallert","Dunkeldorn","Lichtstachel"],
"hw004":["Panzerqualle","Glasfallschirm","Farnqualle","Nektarschirm","Gezeitenqualle","Korallenschirm","Schneequalle","Lavaqualle","Sporenqualle","Gewitterschirm","Nebelqualle","Irrlichtschirm"],
"hw019":["Ambosszwillinge","Spiegelpaar","Flechtenpaar","Honigzwillinge","Ebbe und Flut","Solezwillinge","Raureifpaar","Zwillingsglut","Giftdoppel","Donner und Blitz","Zwei Schatten","Zwillingslichter"],
"hw024":["König Eisenbauch","König Facett","Fürst Moosbart","König Schlecker","König Brandung","Fürst Salzkruste","Zar Winterplatsch","Kaiser Glutbad","König Bittergift","König Donnerschlag","König Nachtflor","König Leuchtkrone"]}
# The slash is unavailable to JSON pack IDs, including old names such as
# hw001/iron. Only the internal form key is qualified. A pack ID remains intact.
static func base(key:String)->String:return key.get_slice("/",0)
static func profile(key:String)->String:return key.substr(6) if key.length()>6 and key[5]=="/" else ""
static func full(parent:String,branch:String)->String:return parent if branch=="" else parent+"/"+branch
static func profiles(parent:String)->Array:return FOOD.keys() if SLIME.has(parent) else Lines.DATA.get(parent,{}).keys()
static func regions(branch:String)->Array:return FOOD[branch][1]
static func required(branch:String)->int:return 5 if branch=="iron" else 3
static func areas(branch:String)->String:
	var names=[]
	for region in regions(branch):names.append(REGION[region])
	return " · ".join(names)
static func food(parent:String,branch:String)->String:
	if branch=="":return "Mischkost"
	return FOOD[branch][0] if SLIME.has(parent) else Lines.DATA[parent][branch][1]
static func title(parent:String,branch:String)->String:
	return SLIME[parent][FOOD.keys().find(branch)] if SLIME.has(parent) else Lines.DATA[parent][branch][0]
static func local(parent:String,area:String)->Array:
	var result=[]
	for branch in profiles(parent):
		if area in regions(branch):result.append(branch)
	return result
static func remember(meals:Array,portion:String)->Array:
	var recent=meals.slice(-4) if meals.size()>4 else meals.duplicate()
	recent.append(portion)
	return recent
static func resolve(parent:String,area:String,meals:Array)->String:
	var recent=meals.slice(-5) if meals.size()>5 else meals
	for branch in local(parent,area):
		if recent.count(branch)>=required(branch):return full(parent,branch)
	return parent
static func born(parent:String,area:String,seed_value:int)->Array:
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var options=local(parent,area)
	var portions=["","","","",""]
	if options.is_empty():return portions
	var pick=options[rng.randi_range(0,options.size()-1)]
	var n=rng.randi_range(0,5)
	if rng.randf()<.32:n=5
	for i in n:portions[4-i]=pick
	return portions
static func variant(key:String,entry:Array)->Array:
	var branch=profile(key)
	if branch=="":return entry
	var f=FOOD[branch]
	var parent=base(key)
	var label=title(parent,branch)
	var info=f[9]
	if key=="hw001/iron":info="In der Windkluft schleckt er das Eisen aus dem Fels. Nach fünf reinen Eisenmahlzeiten kann man an seiner Stirn ein Hufeisen richten."
	return [label,entry[1],f[1][0],entry[3],f[3],f[4],f[8]+" · "+label,info,f[2]]
