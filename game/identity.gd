extends RefCounted
## Pure appearance data shared between the mirror, inventory, saves and live actor.
const HAIR=[Color("271d26"),Color("a94b29"),Color("e1ae67"),Color("ced8e2"),Color("654031"),Color("89644c"),Color("862539"),Color("484869")]
const SKINS=[Color("eeb081"),Color("ffe0bd"),Color("c28254"),Color("784436"),Color("e2ad94"),Color("a46849"),Color("583429"),Color("f9ceaa")]
const CLOAKS=[Color("273856"),Color("18634e"),Color("882d45"),Color("553b74"),Color("4a565e"),Color("9e582e"),Color("b8a98c"),Color("244d59")]
const SCARVES=[Color("315e8b"),Color("298472"),Color("bc433c"),Color("886eb8"),Color("718294"),Color("c77b38"),Color("e4d3b1"),Color("498591")]
const EYES=[Color("68b8d5"),Color("668348"),Color("dda234"),Color("814428"),Color("74838d"),Color("41669f"),Color("9a75c8"),Color("2b9382")]
const LINEN=[Color("273650"),Color("384836"),Color("612337"),Color("4f3e5b"),Color("36373d"),Color("7c472f"),Color("c5ae89"),Color("37606a")]
const SHADES={
 "sex":["Männlich","Weiblich"],
 "aspect":["I","II","III"],
 "folk":["Mensch","Waldelf","Zwerg","Ork","Fuchsvolk","Katzenvolk","Drachenblut","Dämon"],
 "hair":["Ebenholz","Kupfer","Goldblond","Silber","Kastanie","Haselnuss","Mahagoni","Nachtlila"],
 "skin":["Honig","Porzellan","Bronze","Umbra","Rosé","Zimt","Kakao","Sand"],
 "cape":["Nachtblau","Waldgrün","Weinrot","Violett","Schiefer","Rostrot","Flachs","Fjord"],
 "linen":["Indigo","Moos","Burgund","Heide","Kohle","Leder","Leinen","Petrol"],
 "eye":["Gletscher","Moos","Bernstein","Hasel","Schiefer","Saphir","Amethyst","Jade"],
 "bristle":["Wie das Haar","Ebenholz","Kupfer","Goldblond","Silber","Kastanie","Haselnuss","Mahagoni","Nachtlila"],
 "face":["Oval","Markant","Rund","Schmal"],
 "brow":["Sanft","Gerade","Bogen","Kräftig"],
 "nose":["Gerade","Fein","Breit","Adler"],
 "haircut":["Seitenscheitel","Kurz","Wellig","Schulterlang","Zopf","Knoten"],
 "beard":["Glatt","Stoppeln","Schnauzer","Kinnbart","Vollbart"],
 "mark":["Ohne","Sommersprossen","Narbe","Mond","Stern"],
 "height":["Sehr klein","Klein","Mittel","Groß","Sehr groß"],
 "style":["Ausgewogen","Schlank","Kräftig"],
 "shoulder":["Schmal","Leicht","Normal","Breit","Sehr breit"]
}
const COLUMNS=["hair","skin","cape","style"]
const EXTRA=["face","eye","brow","nose","haircut","beard","mark","height","shoulder","linen","bristle","sex","folk","aspect"]
const PALETTE={"hair":HAIR,"skin":SKINS,"cape":CLOAKS,"eye":EYES,"linen":LINEN}
const HEIGHTS=[.90,.95,1.,1.05,1.10]
const FORMS=[Vector2(.94,.94),Vector2(.812,.868),Vector2(1.075,1.06)]
const WIDTHS=[.90,.95,1.,1.05,1.10]
const PRESETS=[
 ["Waldläufer",[4,0,1,0],[1,1,3,0,2,1,2,3,2,5]],
 ["Morgenrot",[1,7,7,1],[0,7,2,1,4,0,1,2,2,6]],
 ["Nordwind",[3,2,0,2],[1,0,1,3,1,4,2,4,3,0]],
 ["Sternenlicht",[7,1,3,1],[3,6,0,1,3,0,4,1,2,3]],
 ["Glut",[0,6,5,0],[2,2,3,2,0,3,0,2,1,4]],
 ["Mondhain",[2,3,2,1],[2,4,2,0,5,0,3,2,1,6]]
]
# Proportions are local to the visual rig and deliberately absent from combat data.
const HERITAGE_SCALE=[Vector3(1.,1.,1.),Vector3(.961,1.04,.97),Vector3(1.13,.804,1.13),Vector3(1.123,1.049,1.08),Vector3(.962,.974,.96),Vector3(.955,.96,.96),Vector3(1.02,1.02,1.02),Vector3(1.,1.02,1.)]
const ASPECTS=[
 ["Ohrschmuck",["Ohne","Goldringe","Amethyst"]],
 ["Elfenohren",["Klassisch","Hoch","Lang"]],
 ["Stirnreif",["Erz & Jade","Silber & Saphir","Ohne"]],
 ["Hauer",["Mittel","Kurz","Lang"]],
 ["Fuchsfell",["Rotfuchs","Polarfuchs","Silberfuchs"]],
 ["Katzenfell",["Wie das Haar","Creme","Schwarz"]],
 ["Drachenhörner",["Bernstein","Eisblau","Glutrot"]],
 ["Widderhörner",["Weinrot","Elfenbein","Nachtlila"]]
]
static func fur(folk,aspect,hair):
	if folk==4:return [hair.lerp(Color("c76028"),.48),Color("eae4de"),Color("727284")][aspect]
	return [hair,Color("d4a674"),Color("29212f")][aspect]
static func body_scale(style,p):
	var shape:Vector2=FORMS[style]
	var base=Vector3(shape.x*WIDTHS[p.shoulder],HEIGHTS[p.height],shape.y)
	var frame=Vector3(.928,.98,.962) if p.sex==1 else Vector3.ONE
	return base*frame*HERITAGE_SCALE[p.folk]
static func complexion(index,folk):
	var skin=SKINS[index]
	if folk==3:return skin*Color(.76,1.,.84).lerp(Color(.60,1.13,.70),.75)
	return skin
static func preset(n):
	var d={}
	for k in EXTRA.size():d[EXTRA[k]]=PRESETS[n][2][k] if k<PRESETS[n][2].size() else 0
	d.sex=[0,1,0,1,0,1][n]
	d.folk=[0,4,2,1,6,5][n]
	return d
static func clean_base(v):
	var val=[0,0,0,0]
	if typeof(v)==TYPE_ARRAY and v.size()==4:
		for i in 4:
			if typeof(v[i])==TYPE_INT:val[i]=clampi(v[i],0,SHADES[COLUMNS[i]].size()-1)
	return val
static func clean_profile(profile,style):
	var val={"sex":1 if style==1 else 0,"folk":0,"height":2,"shoulder":2,"haircut":4 if style==1 else 0}
	if typeof(profile)!=TYPE_DICTIONARY:profile={}
	for k in EXTRA:
		var v=profile.get(k,val.get(k,0))
		val[k]=clampi(v,0,SHADES[k].size()-1) if typeof(v)==TYPE_INT else val.get(k,0)
	return val
static func appearance(config,base,p):
	config.merge({"hair":base[0],"skin":base[1],"cape_color":base[2],"style":base[3],"portrait":p.duplicate()},true)
	if config.get("shirt",0)==1 and not config.dyes.has("shirt"):config.dyes.shirt=LINEN[p.linen]
	return config
static func starter(base,p):
	return appearance({"dyes":{},"glow":{},"shirt":1,"legs":1,"boots":1,"cloak":1,"pack":1},base,p)
