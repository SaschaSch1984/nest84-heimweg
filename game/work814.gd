extends RefCounted
## Physical desks only. Neither an open menu nor a stored destination grants access.
var g
const PLACE=["Silja · Schmiede","Elske · Seidenmarkt","Silja · Schmiede","Runentisch · Schmiede","Runentisch · Schmiede","Mirael · Gärtnerhof","Jorin · Markt"]
const ROAD=["Zur Schmiede","Zur Schneiderin","Zur Schmiede","Zum Runentisch","Zum Runentisch","Zur Alchemistin","Zum Markt"]
const OUTSIDE=["smith814","tailor814","smith814","runes814","runes814","alchemy814","jorin"]
const FUSION=[0,2,1,5,5,1]

func spawn():
	if g.room=="":
		# Linen merchant, the embroiderers' rune expert, herbalist and village smith.
		g.new_npc("tailor814",Vector2(59,7.6),"woman","Elske · Schneiderin")
		g.new_npc("runes814",Vector2(70,7.6),"ally1","Lev · Runenmeister")
		g.new_npc("alchemy814",Vector2(-61,55),"maid","Mirael · Alchemistin")
		g.new_npc("smith814",g.landscape.SITES.anvilstead+Vector2(-1, -6.4),"smith","Inga · Dorfschmiedin")
	elif g.room=="schmiede":
		g.new_npc("runes814",Vector2(-7,1),"","Runentisch")

func near(id):
	if id not in g.npcs:return false
	var npc=g.npcs[id]
	return is_instance_valid(npc.ob) and npc.ob.visible and g.a.distance_squared_to(npc.p)<3.15*3.15

func allowed(j):
	if j<0 or j>=PLACE.size() or not g.started or g.is_switching or g.academy.trial():return false
	if g.room=="":return near(OUTSIDE[j])
	if g.room=="pocket":
		var site={0:1,2:1,5:4,6:7}.get(j,-1)
		return site>=0 and g.domain.in_realm() and g.domain.present(site) and near("dom"+str(site))
	if g.room!="schmiede":return false
	if j in [0,2]:return near("smith") or near("anvil") or near("rack")
	return j in [3,4] and near("runes814")

func job(id):
	if id<0 or id>=g.inv.ITEMS.size():return -1
	var row=g.inv.ITEMS[id]
	if row[8] in range(6):return row[8]
	# Quest or fusion gear without a regular recipe.
	if row[4]=="ring" or row[4]=="necklace":return 2
	if row[4] in ["shirt","cloak","legs","boots","pack","belt","quiver"]:return 1
	return 0

func place(j):
	if domain_site(j)!="":return g.title_for(domain_site(j))
	if g.room=="" and allowed(j):return g.title_for(OUTSIDE[j])
	return PLACE[j]

func hint(j):
	return "Nur vor Ort   ·   "+PLACE[j] if j in range(PLACE.size()) else "Unbekanntes Handwerk."

func way(j):
	if domain_site(j)!="":return "Zu "+g.domain.SITES[int(domain_site(j).substr(3))][5]
	if j in [0,2] and g.room=="schmiede":return "Zu Silja"
	return ROAD[j]

func domain_site(j):
	if g.room!="pocket":return ""
	var site={0:1,2:1,5:4,6:7}.get(j,-1)
	return "dom"+str(site) if site>=0 and g.domain.present(site) else ""

func destination(j):
	if domain_site(j)!="":return domain_site(j)
	if j in [0,2]:return "smith" if g.room=="schmiede" else "schmiede"
	if j in [3,4]:return "runes814" if g.room=="schmiede" else "schmiede"
	return OUTSIDE[j]

func go(j):
	if j not in range(PLACE.size()):return
	if g.dungeon() or g.academy.trial():
		g.toast("Verlasse zuerst diesen Bereich.")
		return
	g.walk_to(destination(j))
	if g.room=="" and j in [0,2,3,4]:
		g.toast("Schmiede betreten   ·   E   /   "+("Runentisch links" if j in [3,4] else "Zu Silja"))

func button(h,x,y,w,height,j):
	if g.dungeon() or g.academy.trial():
		h.text(x+w*.5,y+height*.5-10,PLACE[j],16,h.gold,h.bold,true,w-4)
	else:
		h.btn(x,y,w,height,way(j),"i:route:"+str(j),3,16)

func interact(k):
	if k not in ["tailor814","alchemy814","smith814","runes814","smith","anvil","rack"]:return false
	var j=1 if k=="tailor814" else 5 if k=="alchemy814" else 4 if k=="runes814" else 0
	if not allowed(j):
		g.toast(hint(j))
		return true
	var opts=[]
	var msg=""
	match j:
		0:
			msg="„Hier entstehen Waffen, Rüstungen und Schmuck. Bring dein Erz mit, dann zeige ich dir den ersten Schlag.“"
			if g.inv.have(2)==0 and g.inv.ore_total()>0 and g.inv.ore_total()>=(2 if 18 in g.s.bag_items else 3):opts.append(["Spieß","a:forge2"])
			if g.inv.have(7)==0 and g.inv.ore_total()>=(1 if 18 in g.s.bag_items else 2):opts.append(["Wams","a:forge7"])
			opts.append_array([["Schmieden","i:desk:0"],["Goldschmieden","i:desk:2"]])
		1:
			msg="„Such dir einen Stoff aus. Ich zeige dir, wie du Nähte setzt, Leder verarbeitest und deine Kleidung färbst.“"
			opts=[["Schneidern","i:desk:1"],["Färben","i:tab:5"]]
		4:
			msg="„Hier webe ich Magie in Beutel und Kleidung. Wähle in der Waffenkammer einen Gegenstand, um Runen einzusetzen.“"
			opts=[["Raummagie","i:desk:3"],["Verzaubern","i:desk:4"],["Rune einsetzen","i:tab:6"]]
		5:
			msg="„Ein guter Sud braucht Geduld. Koche mit mir oder lerne, einen doppelten Ansatz zu bereiten.“"
			opts=[["Alchemie","i:desk:5"],["Zum Grimoire","codex"]]
	g.story.dialog("Meisterin Silja" if k in ["smith","anvil","rack"] else g.title_for(k),msg,opts,"Handwerk   /   "+g.atlas.title())
	return true
