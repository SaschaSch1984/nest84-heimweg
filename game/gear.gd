extends RefCounted
const Coins=preload("res://coins810.gd")

var g
const BASE=[
	["Reiseschwert",0,0,"Dein erstes Schwert aus Aurecanto."],
	["Forstaxt",1,5,"Die Goblins am Südweg tragen sie."],
	["Wachspieß",1,9,"Beim Schmied für 3 Erz herstellbar."],
	["Mondklinge",2,14,"In der zweiten Dungeontruhe."],
	["Runenklinge",3,20,"Schatz der vierten Etage."],
	["Sternenschwert",4,30,"Den Sternendrachen bezwingen oder den Faden trennen."],
	["Reisekleidung",0,0,"Leichtes Tuch für lange Wege."],
	["Lederwams",1,9,"Beim Schmied für 2 Erz herstellbar."],
	["Stahlpanzer",2,16,"In der ersten Dungeontruhe."],
	["Granatpanzer",3,23,"Schwarze Platten mit rot schimmernden Kanten. Auch in Etage 3."],
	["Kristallrüstung",4,32,"Die fünfte Dungeontruhe oder Linas Vertrauen."]]
const RARITY=["Gewöhnlich","Fein","Selten","Episch","Legendär"]
const COLORS=[Color("d8dfe2"),Color("80e9ab"),Color("6cc6ff"),Color("dc9eff"),Color("ffd174")]
# Rows preserve the first eleven IDs across versions. Fields after the description:
# slot, appearance, statistic, width (ring), trade.
var ITEMS=[]
var work=preload("res://work814.gd").new()
var arsenal=preload("res://arsenal/arsenal.gd").new()
const SLOTS=["weapon","offhand","head","necklace","shoulder","shirt","armor","gloves","belt","legs","boots","cloak","pack","quiver","pouch"]
const SLOTNAMES=["Hauptwaffe","Nebenhand","Kopf","Hals","Schultern","Hemd","Brust","Hände","Gürtel","Hose","Stiefel","Mantel","Rucksack","Köcher","Raumbeutel"]
const JOBS=["Schmieden","Schneidern","Goldschmieden","Raummagie","Verzaubern","Alchemie"]
const PACK=[0,4,12,24,36,48,64,100]
const POUCH=[0,25,50,100,250,500,1000]
const BOX={1:10,5:30,10:75,20:150,30:300,40:500,50:1000,60:2000,75:5000,90:10000,100:999999999}
const POWERS={1:"Privater Stauraum",5:"Gleiche Gegenstände stapeln",10:"Automatische Sortierung",20:"Schwerelosigkeit",30:"Proviant konservieren",40:"Automatische Beuteablage",50:"Zeitstillstand für Speisen",60:"Zutaten aus der Box",75:"Fernzugriff aufs Gildendepot",90:"Direktportal aus der Itembox",100:"Meisterportal zum Sternenhort"}
const CREST={"cloak":6,"head":6,"offhand":6,"pack":7}
const PERMISSION="Nur Freunde der Schwarzen Rosen dürfen ihr Wappen tragen."
const DYE=[Color("aa273b"),Color("2d6d66"),Color("3c579b"),Color("72288e"),Color("f7ce66"),Color("eae8dc"),Color("262534")]
const PAINT=["Karmin","Tanne","Azur","Veilchen","Gold","Perlmutt","Schwarz"]
const STAT={"attack":"Angriff","guard":"Schutz in %","life":"Leben","mana":"Mana","speed":"Tempo in %","magic":"Magie in %","space":"Plätze","work":"Handwerk","use":"Verbrauch"}
const THEMES=["","Reise","Wald","Stahl","Runen","Drachen","Rosen","Sternen"]
const ACCESS={"head":["Ledermütze","Waldläuferkapuze","Stahlhelm","Zauberhut","Drachenhelm","Rosenvisier","Sternendiadem"],"offhand":["Faustschild","Walddolch","Stahlschild","Zauberbuch","Drachenklaue","Rosenschild","Sternenfokus"],"pack":["Stoffbeutel","Lederrucksack","Abenteurerrucksack","Expeditionsrucksack","Meisterrucksack","Drachenlederrucksack","Rosenrucksack"],"pouch":["Kleiner Manabeutel","Magischer Beutel","Raumbeutel","Dimensionsbeutel","Beutel der Ewigkeit","Verlorene Schatzkammer"]}
const ENDINGS={"necklace":"kette","shoulder":"schultern","shirt":"hemd","gloves":"handschuhe","belt":"gürtel","legs":"hose","boots":"stiefel","cloak":"mantel","quiver":"köcher"}
var ringstart=0
var ritter=-1
var provisions=0
var total={}
var notice=""
var hand_notice=""
var ready=false
func _init():
	for i in 11:
		ITEMS.append(BASE[i]+(["weapon",i,"attack",0,0] if i<6 else ["armor",i-6,"guard",0,0]))
	make("Lederrucksack","pack",2)
	make("Das Familienerbstück","pack",6,"Die Handschrift zweier Generationen. Von der Enkelin verzaubert.")
	ITEMS.append(["Drachenring",4,12,"Ein warmer Herzschlag aus dem Nest.","ring",5,"magic",2,2])
	make("Rosenvisier","head",6)
	make("Wappenmantel","cloak",6)
	make("Raumbeutel","pouch",3)
	ITEMS.append(["Bund fürs Leben",4,20,"Ein Versprechen, das die Jahre überdauert.","ring",6,"life",1,2])
	ITEMS.append(["Der erste Schmiedehammer",4,1,"Halbiert den Erzverbrauch beim Schmieden. Im Gepäck aufbewahren.","tool",1,"work",0,0])
	for k in SLOTS:
		if k in ["weapon","armor"]:continue
		for v in range(1,7 if k=="pouch" else 8):
			if k in ["head","cloak"] and v==6 or k=="pack" and v==2 or k=="pouch" and v==3:continue
			make(ACCESS[k][v-1] if k in ACCESS else THEMES[v]+ENDINGS[k],k,v)
	ringstart=ITEMS.size()
	for j in 10:
		for i in 6:
			var width=[1,1,1,2,2,3][i]
			var stat=["life","mana","attack","magic","speed","guard"][i]
			var gem=["Zinn","Bernstein","Jade","Mondstein","Opal","Rubin","Saphir","Smaragd","Onyx","Sternenglas"][j]
			var sign=["Herz","Quelle","Klinge","Rune","Wind","Schild"][i]
			var amount=([4,3,1,3,2,2][i])*(j/4+1)
			ITEMS.append([gem+" · "+sign,mini(4,j/2),amount,"Ein Ring der Goldschmiede. "+str(width)+" von 3 Breiten am Finger.","ring",j+1,stat,width,2])
	provisions=ITEMS.size()
	for i in 12:
		ITEMS.append([["Waldtee","Feuertrank","Honigbrot","Eisbeeren","Kräutersud","Sonnenapfel","Sternenwein","Blütenwasser","Rosenkeks","Bergminze","Goldmilch","Mondelixier"][i],i/3,22+i*6,("Stellt Mana wieder her." if i%2 else "Stellt Leben wieder her."),"food",i+1,"use",0,5])
	ritter=ITEMS.size()
	ITEMS.append(["Rosenritter-Umhang",4,28,"Der Eid am Rosenhof verleiht diesem Mantel seinen Schutz.","cloak",6,"guard",0,-1])
	ITEMS.append(["Sengendes Schwert",3,24,"Setzt mit jedem normalen Treffer das Ziel in Brand.","weapon",4,"attack",0,-1])
	ITEMS.append(["Raumhemd",3,14,"24 weitere Plätze im Gepäck, solange du es trägst.","shirt",4,"life",0,-1])
	for i in 3:
		ITEMS.append(["Runenring · "+["Klinge","Funke","Quelle"][i],3,3,"Mit Magie veredelt. Eine Breite pro Finger.","ring",7,"mana",1,-1])
	for i in 13:
		var gem=["Glut","Rudel","Raum","Gruft","Eis","Blitz","Quelle","Wind","Schatten","Licht","Blut","Fels","Zeit"][i]
		ITEMS.append(["Sternring · "+gem,4,2,"Legendäre Fassung. Die Ringmagie wirkt über F9.","ring",i%10+1,"mana",1,-1])
	arsenal.attach(self)
func make(n,k,v,desc=""):
	var q=[0,0,1,2,2,3,3,4][v]
	var job=0 if k in ["head","offhand","shoulder","gloves"] else 1
	var stat="guard"
	var val=1+int(v/2)
	if k in ["pack","pouch"]:
		val=PACK[v] if k=="pack" else POUCH[v]
		stat="space"
		if k=="pouch":
			q=mini(4,v-1)
			job=3
			desc=["Halbiert die Last des Inhalts.","Wiegt nichts.","Sortiert automatisch.","Hält Speisen frisch.","Hält die Zeit für Speisen an.","Eigener magischer Lagerraum."][v-1]
	if k in ["shirt","legs","necklace"]:
		stat="life" if k!="necklace" else "mana"
		val=v*3
		if k=="necklace":job=2
	if k=="offhand" or k=="quiver":
		stat="attack" if v!=4 else "magic"
		val=v
	if k=="boots":
		stat="speed"
		val=v*2
	if k=="cloak":
		stat="magic"
		job=4
		val=v*2
	if CREST.get(k,-1)==v:desc=PERMISSION
	elif desc=="":desc=SLOTNAMES[SLOTS.find(k)]+" aus der Serie "+THEMES[v]+"."
	ITEMS.append([n,q,val,desc,k,v,stat,0,job])
func find(k,v):
	for i in arsenal.start:
		if ITEMS[i][4]==k and ITEMS[i][5]==v and i!=12:return i
	return -1
func init_save():
	work.g=g
	var s=g.s
	ready=false
	notice=""
	var old=not "worn" in s
	s.merge({"worn":{},"copies":{},"rings":[[],[],[],[],[],[],[],[],[],[]],"gearsets":[{},{},{}],"dyed":{},"enchanted":{},"aliases":{},"tough":{},"upgrades":{},"shown":true,"box_lv":0,"box_xp":0,"box":{},"chest_items":{},"vault":{},"box_auto":true,"box_first":[],"trade":[0,0,0,0,0,0],"study":0,"stock":{},"reserve":0,"expire_day":s.day,"bag_version":3,"titan":0,"learned":[]})
	arsenal.init_save()
	if old:
		s.worn={"weapon":s.weapon,"armor":s.armor+6}
		for k in ["shirt","legs","boots","cloak"]:
			var n=find(k,1)
			s.worn[k]=n
			if not n in s.bag_items:s.bag_items.append(n)
		for n in [find("pack",1),find("head",2),find("legs",3),find("pouch",1),find("offhand",1),ringstart,ringstart+1,ringstart+2,ringstart+3,ringstart+5]:
			if not n in s.bag_items:s.bag_items.append(n)
		for n in range(ringstart,ringstart+3):s.copies[n]=10
		s.copies[ringstart+3]=2
		s.worn.pack=find("pack",1)
		if carried()>capacity() or s.rose==1:s.worn.pouch=find("pouch",1)
		s.metal+=6
		s.coins+=60
		var prev=s.training
		s.training={}
		for key in prev:s.training[int(key/10)*20+key%10]=prev[key]
	if s.rose==1:
		for id in [find("pack",7),find("cloak",6)]:
			if have(id)>0:continue
			if carried()<capacity():deposit(id,1)
			else:store_in(s.chest_items,id,1)
	else:_return_crest()
	_restore_hands()
	ready=true
	recount()

func locked(id):
	if id>=arsenal.start:return false
	if id==ritter:return g.s.rose!=1 or not g.academy.unlocked(2)
	return g.s.rose!=1 and CREST.get(ITEMS[id][4],-1)==ITEMS[id][5]

func _return_crest():
	var s=g.s
	var removed=[]
	for k in CREST:
		if not k in s.worn or not locked(s.worn[k]):continue
		removed.append(s.worn[k])
		s.worn.erase(k)
		# Use only unmarked replacements actually carried by the player.
		if k=="offhand":
			var shield=find("offhand",1)
			if freeqty(shield)>0 and fits_offhand(s.worn.get("weapon",0),shield):s.worn.offhand=shield
		if k=="cloak" and freeqty(find("cloak",1))>0:s.worn.cloak=find("cloak",1)
		if k=="pack":
			for i in s.bag_items:
				if ITEMS[i][4]=="pack" and not locked(i) and ITEMS[i][5]>variant("pack"):s.worn.pack=i
	if removed.is_empty():return
	# All free copies of one item share one slot. Worn copies never leave the player.
	var order=s.bag_items.duplicate()
	order.reverse()
	for id in removed+order:
		if carried()<=capacity():break
		if id in [0,6]:continue
		var count=freeqty(id)
		if count>0 and subtract(id,count):store_in(s.chest_items,id,count)

func rose_changed():
	if g.s.rose!=1:_return_crest()
	dress()
func qty(id):
	return g.s.copies.get(id,1) if id in g.s.bag_items else 0
func worn(id):
	if id<0:return 0
	if ITEMS[id][4]=="ring":
		var n=0
		for row in g.s.rings:n+=row.count(id)
		return n
	return 1 if id in g.s.worn.values() else 0
func freeqty(id):return qty(id)-worn(id)
func carried():
	var n=0
	for i in g.s.bag_items:
		if freeqty(i)>0:n+=1
	return n
func variant(k):
	if not k in g.s.worn or locked(g.s.worn[k]):return 0
	return ITEMS[g.s.worn[k]][5]
func storage_bonus(k):
	var id=g.s.worn.get(k,-1)
	if id<0 or locked(id):return 0
	return ITEMS[id][2]
func capacity():
	return 12+g.saga.nose.capacity()+(24 if g.s.worn.get("shirt",-1)==ritter+2 else 0)+storage_bonus("pack")+storage_bonus("pouch")
func boxsize():
	var n=0
	for lv in BOX:
		if g.s.box_lv>=lv:n=BOX[lv]
	if n>0 and g.saga.forge.has(2):n+=120
	return n
func boxused():
	if g.s.box_lv>=5:return g.s.box.size()+int(g.s.reserve>0)
	var n=0
	for id in g.s.box:n+=g.s.box[id]
	return n
func width(f):
	var n=0
	for item in g.s.rings[f]:n+=ITEMS[item][7]
	return n
func label(id):
	return g.s.aliases.get(id,ITEMS[id][0])
func describe(id):
	var row=ITEMS[id]
	if row[4]=="food":return ("Mana" if row[5]%2==0 else "Leben")+" +"+str(value(id))
	var v=value(id)
	var n="+"+str(v)+" "+STAT[row[6]]
	if row[4]=="ring":n+="  ·  Breite "+str(row[7])
	return n
func value(id):
	var base=ITEMS[id][2]
	if id>=arsenal.start and g!=null and "smith" in g and g.smith!=null:
		base=g.smith.profile(id).get("value",base)
	if id>=arsenal.start and ITEMS[id][6]!="space" and g.s.tough.get(id,100)<=0:return 0
	if ITEMS[id][4]=="food":return roundi(float(base)*g.beruf.food_potency()*.01)
	if ITEMS[id][4] in ["pack","pouch","tool","food","ring"]:return base
	if g.s.tough.get(id,100)<=0:return 0
	return base+g.s.upgrades.get(id,0)
func recount():
	if g!=null and "smith" in g and g.smith!=null:g.smith.refresh_equipment()
	total={"attack":0,"guard":0,"mana":0,"life":0,"speed":0,"magic":0,"space":0,"work":0,"use":0}
	var s=g.s
	s.weapon=variant("weapon")
	s.armor=variant("armor")
	var ids=s.worn.values()
	for hand in s.rings:ids.append_array(hand)
	for id in ids:
		if locked(id):continue
		var attr=ITEMS[id][6]
		total[attr]+=value(id)
		if id in s.enchanted and s.tough.get(id,100)>0:total[["attack","magic","life"][s.enchanted[id]]]+=[4,5,12][s.enchanted[id]]
	arsenal.recount(ids,total)
	g.saga.forge.recount()
	var expertise=g.beruf.bonuses()
	for key in expertise:total[key]+=expertise[key]
	if ready:
		s.hp=minf(s.hp,g.maxhp())
		s.mp=minf(s.mp,g.maxmp())
func config():
	var s=g.s
	var d={"dyes":{},"glow":{}}
	for k in SLOTS:
		d[k]=variant(k)
		if k not in s.worn or locked(s.worn[k]):continue
		var id=s.worn[k]
		if id in s.dyed:d.dyes[k]=DYE[s.dyed[id]]
		if id in s.enchanted:d.glow[k]=[Color("ff6637"),Color("79dcff"),Color("78ffa9")][s.enchanted[id]]
	if s.worn.get("cloak",-1)==ritter and not locked(ritter):d.glow.cloak=Color("f04265")
	if s.worn.get("weapon",-1)==ritter+1:d.glow.weapon=Color("f07425")
	var bond=g.saga.forge.s.get(s.worn.get("weapon",-1))
	if bond!=null and bond.path>=0:d.glow.weapon=[Color("ff6437"),Color("6bffc7"),Color("ae9aff")][bond.path]
	if not s.shown:d.head=0
	arsenal.clothe(d)
	return preload("res://identity.gd").appearance(d,s.skin,s.portrait)
func dress():
	recount()
	if g.hero.has_method("outfit"):
		var outfit=config()
		var layers="forge_style" in g and g.forge_style!=null
		if layers:outfit=g.forge_style.prepare(outfit)
		g.hero.outfit(outfit)
		if layers:g.forge_style.dress()
	else:g.hero.dress(g.s.skin[0],g.s.skin[1],g.s.skin[2],g.s.skin[3],g.s.weapon,g.s.armor)
func bonus():return total.attack+g.s.power*4
func defense():return 1.-mini(75,total.guard)*.01
func speed():
	var extra=maxi(0,carried()-12-storage_bonus("pack")) if variant("pouch")==1 else 0
	var load=maxi(0,carried()-extra-8)+int(extra*.5)
	if variant("pouch")>=2:load=maxi(0,load-storage_bonus("pouch"))
	if g.s.box_lv<20:load+=int(boxused()*.25)
	if g.beruf.is_on(3,1):load*=.5
	return (1.12 if g.saga.got(1) else 1.)*(1.+mini(45,total.speed)*.01)*(1.-minf(.21,.006*load))
func deposit(id,n):
	if n<=0:return
	var s=g.s
	var amount=qty(id)+n
	if id not in s.bag_items:s.bag_items.append(id)
	s.copies[id]=amount
	if variant("pouch")>=3:s.bag_items.sort()
func subtract(id,n):
	if freeqty(id)<n or n<1:return false
	var amount=qty(id)-n
	if amount==0:
		g.s.bag_items.erase(id)
		g.s.copies.erase(id)
	else:g.s.copies[id]=amount
	return true
func store_in(dest,id,n):
	dest[id]=dest.get(id,0)+n
func have(id):
	return qty(id)+g.s.box.get(id,0)+g.s.chest_items.get(id,0)+g.s.vault.get(id,0)
func award(id,amount=1,drop=false):
	var s=g.s
	# The visor can be kept as a keepsake from the bandit's story.
	if locked(id) and (id!=14 or drop):return false
	if have(id)>0 and (id>=arsenal.start or ITEMS[id][4] not in ["ring","food"]):return false
	if id>=arsenal.start:amount=1
	var title=label(id)
	if drop and s.box_auto and s.box_lv>=40 and can_box(id,amount):
		store_in(s.box,id,amount)
		train(2)
		title+="   ·   Itembox"
	elif freeqty(id)>0 or carried()<capacity():deposit(id,amount)
	elif can_box(id,amount):
		store_in(s.box,id,amount)
		title+="   ·   Itembox"
	else:
		store_in(s.chest_items,id,amount)
		title+="   ·   Gildendepot"
	if (id>=arsenal.start or id==18) and "smith" in g and g.smith!=null:g.smith.refresh()
	g.snd("loot")
	notice=title
	g.toast("Erhalten   ·   "+title)
	return true
func can_box(id,n):
	return g.s.box_lv>0 and boxused()+(int(not id in g.s.box) if g.s.box_lv>=5 else n)<=boxsize()
func transfer(id,where,to_store,all=false):
	var s=g.s
	if where=="box" and not s.box_lv:return "Erlerne zuerst die Itembox."
	if where=="chest_items" and not home_access():return "Besuche die Gilde. Fernzugriff ab Itembox 75."
	if where=="vault" and not g.company.buddy_access():return "Ein Gefährte muss mitreisen."
	var container=s[where]
	if to_store:
		if id in [0,6]:return "Die Grundausrüstung bleibt in deinem Gepäck."
		var n=freeqty(id) if all else 1
		if n<=0:return "Angelegte Stücke bleiben am Körper."
		if where=="box" and not can_box(id,n):return "Die Itembox ist voll."
		if where=="vault" and not id in container and container.size()>=16:return "Die Gefährtentasche ist voll."
		if not subtract(id,n):return "Kein freies Stück."
		store_in(container,id,n)
		if where=="box" and id not in s.box_first:
			s.box_first.append(id)
			train(7)
	else:
		var n=container.get(id,0) if all else mini(1,container.get(id,0))
		if n<1:return ""
		if freeqty(id)==0 and carried()>=capacity():return "Kein Platz im Gepäck."
		container[id]-=n
		if container[id]==0:container.erase(id)
		deposit(id,n)
	if id>=arsenal.start and "smith" in g and g.smith!=null:g.smith.refresh()
	return "Umgelagert   ·   "+label(id)
func home_access():return g.room in ["gilde","pocket","hof"] or g.room=="haus" and g.atlas.lease.home_access() or g.s.box_lv>=75 or variant("pouch")==6
# Weapon size follows the original design, never a dye, nickname, skin,
# durability or material. Armour weight classes are unrelated to grip.
const TWO_HANDS=["greatsword","twin","greataxe","hammer","spear","halberd","scythe","bow","longbow","crossbow","repeater","staff"]
const LEGACY_WEAPONS=["sword","axe","spear","saber","sword","greatsword"]
const SHIELD_ROW=8*105+4*15+1 # Speerkämpfer / Phalanx / Schildreihe

func _weapon_kind(id):
	if id>=arsenal.start:return arsenal.get_item(id).get("kind","")
	return LEGACY_WEAPONS[ITEMS[id][5]]

func hand_count(id):
	if id<0 or id>=ITEMS.size():return 0
	match ITEMS[id][4]:
		"weapon":return 2 if _weapon_kind(id) in TWO_HANDS else 1
		"offhand":return 1
	return 0

func is_spear(id):
	return hand_count(id)==2 and _weapon_kind(id)=="spear"

func is_shield(id):
	return id>=0 and id<ITEMS.size() and ITEMS[id][4]=="offhand" and ITEMS[id][5] in [1,3,6]

func shield_row():
	# A temporary academy trial must not unlock an illegal saved outfit.
	return g.codex.in_book(SHIELD_ROW)

func fits_offhand(main,off):
	if main<0 or main>=ITEMS.size() or ITEMS[main][4]!="weapon":return false
	if off==-1:return true
	if off<0 or off>=ITEMS.size() or ITEMS[off][4]!="offhand":return false
	return hand_count(main)==1 or (is_spear(main) and is_shield(off) and shield_row())

func offhand_blocked(id):
	return ITEMS[id][4]=="offhand" and not fits_offhand(g.s.worn.get("weapon",0),id)

func hand_hint(id):
	var main=g.s.worn.get("weapon",0)
	if ITEMS[id][4]=="offhand":
		if offhand_blocked(id):
			if is_spear(main):
				if is_shield(id):return "Für Speer und Schild fehlt die Kunst Schildreihe (Phalanx)."
				return "Ein Speer erlaubt mit Schildreihe nur einen Schild."
			return "Beide Hände belegt. Wechsle zuerst zum Einhänder."
		if is_spear(main):return "Schildreihe   ·   Speer und Schild"
		return "Nebenhand   ·   Passt zu deiner Hauptwaffe"
	if ITEMS[id][4]!="weapon":return ""
	if hand_count(id)==1:return "Einhändig   ·   Schild oder andere Nebenhand möglich"
	if not fits_offhand(id,g.s.worn.get("offhand",-1)):
		return "Beidhändig   ·   Die Nebenhand wandert ins Gepäck."
	if is_spear(id):
		return "Schildreihe   ·   Ein Schild ist zusätzlich möglich." if shield_row() else "Beidhändig   ·   Mit Schildreihe (Phalanx) auch mit Schild"
	return "Beidhändig   ·   Keine zusätzliche Nebenhand"

func _restore_hands():
	hand_notice=""
	var s=g.s
	var off=s.worn.get("offhand",-1)
	if off<0 or fits_offhand(s.worn.get("weapon",0),off):return
	# Worn items are references into the bag. Clearing the reference frees
	# that same instance. Only an old full bag needs a physical transfer.
	s.worn.erase("offhand")
	if off>=ITEMS.size() or freeqty(off)<=0:return
	var target="Gepäck"
	if carried()>capacity():
		var count=freeqty(off)
		if subtract(off,count):
			store_in(s.chest_items,off,count)
			target="Gildendepot"
	hand_notice="Beide Hände belegt   ·   "+label(off)+" liegt jetzt im "+target+"."

func equip(id):
	if id<0 or id>=ITEMS.size():return "Unbekanntes Stück."
	if locked(id):return PERMISSION
	if not id in g.s.bag_items:return "Das Stück fehlt im Gepäck."
	var slot=ITEMS[id][4]
	if slot not in SLOTS:return "Wähle dafür die passende Rubrik."
	if offhand_blocked(id):return hand_hint(id)
	var backup=g.s.worn.duplicate()
	var previous_capacity=capacity()
	var off=backup.get("offhand",-1)
	var stow=slot=="weapon" and off>=0 and not fits_offhand(id,off)
	g.s.worn[slot]=id
	if stow:g.s.worn.erase("offhand")
	if carried()>capacity() and capacity()<=previous_capacity:
		g.s.worn=backup
		if stow:return "Schaffe zuerst Platz im Gepäck für die Nebenhand."
		return "Lege zuerst Stücke ins Lager oder in die Box."
	dress()
	g.snd("loot")
	g.save_game()
	return "Angelegt   ·   "+label(id)+("   ·   "+label(off)+" im Gepäck" if stow else "")
func remove(id):
	var k=ITEMS[id][4]
	if g.s.worn.get(k,-1)!=id:return ""
	if k in ["weapon","armor"]:return equip(0 if k=="weapon" else 6)
	g.s.worn.erase(k)
	if carried()>capacity():
		g.s.worn[k]=id
		return "Zu wenig Platz. Lagere zuerst etwas aus."
	dress()
	g.save_game()
	return "Abgelegt   ·   "+label(id)
func ring(id,f):
	if f<0 or f>9 or freeqty(id)<1 or ITEMS[id][4]!="ring":return "Dieser Ring ist schon angelegt."
	if width(f)+ITEMS[id][7]>3:return "Zu breit für diesen Finger."
	g.s.rings[f].append(id)
	dress()
	g.snd("loot")
	g.save_game()
	return label(id)+" angelegt."
func unring(f,j):
	if j<0 or j>=g.s.rings[f].size():return ""
	var id=g.s.rings[f][j]
	if not freeqty(id) and carried()>=capacity():return "Zuerst einen Platz im Rucksack freimachen."
	g.s.rings[f].remove_at(j)
	dress()
	g.save_game()
	return label(id)+" abgelegt."
func preset(i,save):
	var s=g.s
	if save:
		if not fits_offhand(s.worn.get("weapon",0),s.worn.get("offhand",-1)):return "Die Nebenhand passt nicht zur Hauptwaffe."
		s.gearsets[i]={"worn":s.worn.duplicate(),"rings":s.rings.duplicate(true),"shown":s.shown}
		g.save_game()
		return "Set %d gespeichert."%(i+1)
	var setdata=s.gearsets[i]
	if setdata.is_empty():return "Speichere hier zuerst ein Set."
	if not setdata.worn.has("weapon"):return "Im Set fehlt die Hauptwaffe."
	for slot in setdata.worn:
		var id=setdata.worn[slot]
		if slot not in SLOTS or not id is int or id<0 or id>=ITEMS.size() or ITEMS[id][4]!=slot:return "Ein Teil passt nicht zum Ausrüstungsplatz."
		if locked(id):return PERMISSION
	if not fits_offhand(setdata.worn.get("weapon",0),setdata.worn.get("offhand",-1)):
		return "Unpassende Nebenhand. Speichere das Set ohne Nebenhand neu."
	for hand in setdata.rings:
		for id in hand:
			if not id is int or id<0 or id>=ITEMS.size() or ITEMS[id][4]!="ring":return "An den Fingern sind nur Ringe erlaubt."
	var old=s.worn
	var rings=s.rings
	s.worn=setdata.worn.duplicate()
	s.rings=setdata.rings.duplicate(true)
	var ok=carried()<=capacity()
	var ids=s.worn.values()
	for finger in s.rings:ids.append_array(finger)
	for id in ids:
		if worn(id)>qty(id):ok=false
	if not ok:
		s.worn=old
		s.rings=rings
		return "Ein Teil fehlt im Gepäck oder der Platz reicht nicht."
	s.shown=setdata.shown
	dress()
	g.save_game()
	return "Set %d angelegt."%(i+1)

func train(n,announce=true):
	var s=g.s
	if s.box_lv==0 or s.box_lv==100:return
	s.box_xp+=ceili(n*1.5) if g.beruf.is_on(3,0) else n
	var old=s.box_lv
	while s.box_lv<100 and s.box_xp>=xp_need():
		s.box_xp-=xp_need()
		s.box_lv+=1
	if s.box_lv!=old:
		if g.beruf.active(3)>=0:recount()
		if s.box_lv==100:s.box_xp=0
		if announce:g.toast("Itembox   ·   Stufe %d   %s"%[s.box_lv,POWERS.get(s.box_lv,"")])
func xp_need():return 7+int(g.s.box_lv/5)
func study():
	var s=g.s
	if s.box_lv==0:
		s.box_lv=1
		if g.beruf.active(3)>=0:recount()
		g.snd("level")
		g.save_game()
		return "Itembox erlernt. Lagere deinen ersten Gegenstand ein."
	if s.box_lv>=100:return "Du beherrschst die Raumkunst."
	if s.lp<=0:return "Du brauchst einen Lernpunkt."
	s.lp-=1
	train(64)
	g.save_game()
	return "Unterricht abgeschlossen   ·   Stufe "+str(s.box_lv)
func age_food():
	var s=g.s
	var elapsed=s.day-s.expire_day
	if elapsed<=0:return
	s.expire_day=s.day
	var lost=0
	for j in 3:
		if j==0 and variant("pouch")>=5 or j==1 and s.box_lv>=50:continue
		if (j==0 and variant("pouch")==4 or j==1 and s.box_lv>=30) and s.day%4!=0:continue
		for i in range(provisions,provisions+12,2):
			if j==0:
				if freeqty(i)>0:
					var num=mini(elapsed,freeqty(i))
					subtract(i,num)
					lost+=num
			else:
				var bag=s.box if j==1 else s.vault
				if i in bag:
					lost+=mini(elapsed,bag[i])
					bag[i]-=elapsed
					if bag[i]<=0:bag.erase(i)
	if lost>0:g.toast("Tageswechsel   ·   %d Portionen Proviant verbraucht."%lost)
func use_food(i):
	if ITEMS[i][4]!="food" or freeqty(i)<=0:return ""
	if ITEMS[i][5]%2==0:
		if g.s.mp>=g.maxmp():return "Dein Mana ist voll."
		g.s.mp=minf(g.maxmp(),g.s.mp+value(i))
	else:
		if g.s.hp>=g.maxhp():return "Dein Leben ist voll."
		g.s.hp=minf(g.maxhp(),g.s.hp+value(i))
	subtract(i,1)
	g.save_game()
	return label(i)+" verwendet."
func wear(k,n=1):
	if g.academy.trial():return
	if k=="armor":arsenal.accessory_wear()
	if not k in g.s.worn:return
	var id=g.s.worn[k]
	if id in [0,6]:return
	if id>=arsenal.start:
		arsenal.spoil(id,n)
		return
	var hp=g.s.tough.get(id,100)
	if hp<=0:return
	g.s.tough[id]=maxi(0,hp-n)
	if g.s.tough[id]<=0:
		g.toast(label(id)+" beschädigt   ·   In der Werkstatt reparieren.")
		recount()
func price(i):
	var r=ITEMS[i]
	var p=8+r[1]*18+r[1]*r[1]*7
	if r[4]=="ring":p=6+r[1]*8
	if r[4]=="food":p=4+r[1]*5
	if arsenal.is_variant(i):p+=arsenal.surcharge(i)
	return p
func recipes(job):
	var out=[]
	for i in arsenal.start:
		if ITEMS[i][8]!=job or locked(i) or i in [0,1,3,4,5,6,8,9,10,12,13,14,15,17,18,find("pack",7)]:continue
		out.append(i)
	return out
func materials(i):
	if arsenal.is_variant(i):
		var d=arsenal.get_item(i)
		if d.surface=="primary" and d.family!="metal" and d.part not in ["Stiel","Schaft"]:return 0
	var r=ITEMS[i]
	var n=1+r[1]
	if r[8]==0 and 18 in g.s.bag_items:n=ceili(n*.5)
	if r[4] in ["food","ring"]:n=int(r[1]/2)
	return n
func needed(i):return [0,1,3,6,9][ITEMS[i][1]]
func ore_total():return g.s.metal+(g.s.reserve if g.s.box_lv>=60 else 0)
func use_ore(amount):
	var from_bag=mini(amount,g.s.metal)
	g.s.metal-=from_bag
	g.s.reserve-=amount-from_bag
func send_ore():
	var s=g.s
	if s.box_lv<60:return ""
	if s.reserve>0:
		s.metal+=s.reserve
		s.reserve=0
		return "Erz aus der Box genommen."
	if s.metal==0:return "Du hast kein Erz dabei."
	if boxused()>=boxsize():return "Die Box ist voll."
	s.reserve=s.metal
	s.metal=0
	return "Die Werkstatt nutzt das Erz jetzt direkt aus deiner Box."
func craft_amount(id):
	return 2 if ITEMS[id][4]=="food" and g.beruf.is_on(5,2) else 1
func craft(id):
	if id<0 or id>=ITEMS.size():return "Bauplan fehlt."
	if locked(id):return PERMISSION
	var j=ITEMS[id][8]
	if not work.allowed(j):return work.hint(j)
	var blocked=craft_blocked(id)
	if blocked!="":return blocked
	var s=g.s
	var amount=craft_amount(id)
	if not Coins.debit(s,price(id)):return "Der Preis ist ungültig."
	use_ore(materials(id))
	if arsenal.is_variant(id):arsenal.consume(id)
	s.forged+=1
	trade_point(j)
	train(5 if j==3 else 2)
	award(id,amount)
	g.save_game()
	return "Gefertigt   ·   "+("2 × " if amount==2 else "")+notice
func craft_blocked(id):
	if id<0 or id>=ITEMS.size():return "Bauplan fehlt."
	if locked(id):return PERMISSION
	if arsenal.get_item(id).get("archived",false):return "Dieser Bauplan gehört zu einem fehlenden oder geänderten Paket."
	var r=ITEMS[id]
	var s=g.s
	var job=r[8]
	if job not in range(6):return "Dieses Einzelstück wird auf Reisen gefunden."
	if id>=arsenal.start:
		var original=arsenal.get_item(id).get("legacy",-1)
		if original>=0 and have(original)<1:return "Du brauchst das Original als Vorlage."
	if id<arsenal.start and id not in recipes(job):return "Dieses Einzelstück wird auf Reisen gefunden."
	if have(id)>0 and (id>=arsenal.start or r[4] not in ["food","ring"]):return "Schon in deinem Besitz."
	if s.trade[job]<needed(id):return "Erst einfachere Stücke fertigen oder trainieren."
	var ore=materials(id)
	var cost=price(id)
	if ore_total()<ore:return "Du brauchst %d Erz."%ore
	if not Coins.affordable(s.coins,cost):return "Dir fehlen "+Coins.full(cost-s.coins)+"."
	var amount=craft_amount(id)
	if freeqty(id)==0 and carried()>=capacity() and not can_box(id,amount):return "Schaffe etwas Platz im Gepäck."
	return ""
func trade_point(j):
	var s=g.s
	s.trade[j]+=1
	if s.trade[j]==1:s.specialty[j]=0
	recount()
func practice_cost(j):
	return 0 if g.s.trade[j]==0 else 15
func practice(j):
	if j<0 or j>=JOBS.size():return ""
	if not work.allowed(j):return work.hint(j)
	if g.s.trade[j]>=10:return "Meisterstufe erreicht."
	var cost=practice_cost(j)
	if not Coins.debit(g.s,cost):return "Dir fehlen "+Coins.full(cost-g.s.coins)+"."
	trade_point(j)
	if j==3:train(8)
	g.save_game()
	var lv=g.s.trade[j]
	var info="Stufe %d"%lv
	if lv==1:info+="   ·   "+g.beruf.NAMES[j][0]+" aktiv"
	if lv in [3,6]:info+="   ·   Neues Fach unter Z"
	if lv==10:info+="   ·   Meisterstufe"
	return JOBS[j]+"   ·   "+info
func forge(index):
	if index not in [2,7] or not work.allowed(0):
		g.toast(work.hint(0))
		return
	var s=g.s
	if have(index):
		g.story.dialog("Meisterin Silja","Du besitzt das Stück schon. Schau auch in deine Lager.")
		return
	var cost=3 if index==2 else 2
	if 18 in s.bag_items:cost=ceili(cost*.5)
	if ore_total()<cost:
		g.story.dialog("Meisterin Silja","„Für dieses Stück fehlt dir Erz. Hol es dir bei Goblins, Wölfen oder in den Ruinen.“")
		return
	use_ore(cost)
	s.forged+=1
	trade_point(0)
	award(index)
	var msg=equip(index)
	g.story.dialog("Meisterin Silja","„Das sitzt wie angegossen.“ "+msg,[["Inventar öffnen","pack"],["Vielen Dank","close"]],"Schmiede   /   Handwerk")
func repair_price(i):
	return ceili((100-g.s.tough.get(i,100))*(.1 if g.beruf.is_on(0,1) else .2))
func dye_price():
	return 0 if g.beruf.master(1) else 3
func enchant_price():
	return 15 if g.beruf.master(4) else 25
func modify(i,verb,num=0):
	if i<0 or i>=ITEMS.size():return "Im Gepäck fehlt dieses Stück."
	var j=1 if verb=="dye" else 4 if verb=="enchant" else work.job(i)
	if not work.allowed(j):return work.hint(j)
	if verb=="dye" and num not in range(DYE.size()) or verb=="enchant" and num not in range(3):return "Unbekannte Auswahl."
	if i>=arsenal.start and verb=="improve" and ITEMS[i][4] in ["pack","pouch","ring"]:return "Nutze für dieses Stück Runen oder Magie."
	var s=g.s
	if not i in s.bag_items:return "Im Gepäck fehlt dieses Stück."
	var k=ITEMS[i][4]
	var price_cu=0
	var ore=0
	match verb:
		"repair":
			price_cu=repair_price(i)
			if not price_cu:return "Bereits in gutem Zustand."
			if g.saga.got(5):price_cu=0
		"improve":
			if s.upgrades.get(i,0)>=5:return "Maximale Verstärkung."
			price_cu=15
			ore=1
		"enchant":
			price_cu=enchant_price()
			ore=1
		"dye":price_cu=dye_price()
		_:return ""
	if ore_total()<ore:return "Du brauchst %d Erz."%ore
	if not Coins.debit(s,price_cu):return "Dir fehlen "+Coins.full(price_cu-s.coins)+"."
	use_ore(ore)
	match verb:
		"repair":
			s.tough[i]=100
			s.hw_abrasion.erase(i)
			g.saga.s.repairs+=1
		"improve":
			s.upgrades[i]=s.upgrades.get(i,0)+1
			trade_point(j)
		"enchant":
			s.enchanted[i]=num
			trade_point(4)
		"dye":
			s.dyed[i]=num
			trade_point(1)
	dress()
	g.save_game()
	return "Bearbeitet   ·   "+label(i)
func mastery(tab,idx):return mini(10,int(g.s.training.get(tab*20+idx,0)/5.))
func use(b):
	var changed=false
	for i in 4:
		var k=i*20+b[i]
		var xp=g.s.training.get(k,0)
		if xp>=50:continue
		g.s.training[k]=xp+1
		if (xp+1)%5==0:changed=true
	if changed:g.toast("Meisterschaft gewachsen   ·   Details unter K")
func factor(b):
	var extra=total.magic*.01
	for i in 4:extra+=mastery(i,b[i])*.01
	return 1.+extra
func loot(u):
	var s=g.s
	g.lives.killed(u)
	arsenal.salvage(u.id)
	for j in s.team:s.mate_xp[j]+=1
	train(4 if u.code!="" else 2)
	if u.code!="":
		if not u.code in s.defeated:s.defeated.append(u.code)
		if u.code.begins_with("camp") or u.code.begins_with("rift"):
			if g.quest.progress()==3:
				g.track="lina"
				g.toast("Der Weg ist frei. Sprich mit Lina.")
	if u.id=="goblin" and not have(1):award(1)
	if u.id in ["goblin","wolf","skeleton","wraith","dragon","titan"]:s.metal+=2 if g.beruf.is_on(0,2) else 1
	if s.kill>0 and s.kill%4==0:
		var potions=int(u.id in ["slime","wolf","skeleton"])+int(g.beruf.is_on(5,1))
		if potions>0:
			s.pots+=potions
			g.toast(("Feldapotheke" if g.beruf.is_on(5,1) else "Beute")+"   ·   +%d "%potions+("Heiltrank" if potions==1 else "Heiltränke"))
	if u.id=="dragon":award(5)
	if u.id=="titan":
		award(find("pouch",6))
		train(65)
	if u.id=="asgardfight":
		g.toast("Asgard senkt Nachtsang. Das Duell ist zu Ende.")
		s.events.append("duell")
	if s.kill%3==0:
		var list=recipes((s.kill/3)%6)
		var choice=list[(s.kill*7+s.day)%list.size()]
		if not award(choice,1,true):award(ringstart+(s.kill*7+s.day)%60,1,true)
	arsenal.drop(u)
	if g.dungeon() and g.atlas.enemies_left()==0:
		g.track="chest"
		g.toast("Etage gesichert   ·   Öffne die Truhe und aktiviere das Siegel.")

