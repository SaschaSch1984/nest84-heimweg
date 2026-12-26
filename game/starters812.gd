extends RefCounted
## Only the new-character branch grants items. Catalog keys survive pack changes.
const PICKS=["","tome_2","bow_1","mace_0","greatsword_7","scythe_2","wand_6","dagger_8",
	"spear_0","crossbow_5","staff_9","staff_5","rapier_3","staff_8","longbow_1","twin_8"]

static func weapon(inv,job:int)->int:
	if job==0:return 0
	return inv.arsenal.lookup["hw1_"+PICKS[job]+"_0"]

static func grant(g,job:int):
	var id=weapon(g.inv,job)
	if g.inv.have(id)==0:g.inv.deposit(id,1)
	g.s.worn.weapon=id
	if job in [0,3]:g.s.worn.offhand=g.inv.find("offhand",1)
	if job in [2,9,14]:
		var quiver=g.inv.find("quiver",1)
		if g.inv.have(quiver)==0:g.inv.deposit(quiver,1)
		g.s.worn.quiver=quiver
	g.inv.recount()

static func preview(h,job:int,x,y):
	var inv=h.g.inv
	var id=weapon(inv,job)
	var a=inv.arsenal
	var suffix="  +  Faustschild" if job in [0,3] else ("  +  Köcher" if job in [2,9,14] else "")
	h.box(x,y,50,50,Color("141520"),h.gold,6,1)
	var dst=Rect2(x+2,y+2,46,46)
	if id==0:h.draw_texture_rect(h.rose.ICONS[2],dst,false)
	else:
		# There is no live save (or rune/enchantment data) at the mirror.
		var i=a.get_item(id).icon
		var page=int(i/a.PER_PAGE)
		if page not in a.pages:
			if a.pages.size()>=14:a.pages.erase(a.pages.keys()[0])
			a.pages[page]=load("res://arsenal/icons/a%02d.png"%page)
		h.draw_texture_rect_region(a.pages[page],dst,Rect2((i%10)*a.TILE,((i%a.PER_PAGE)/10)*a.TILE,a.TILE,a.TILE))
	h.text(x+63,y,"Startwaffe    "+inv.ITEMS[id][0]+suffix,16,h.gold,h.bold,false,465)
	h.text(x+63,y+25,"Später mit X eine zweite Klasse wählen. F6 öffnet das Grimoire.",15,h.sub,h.body,false,465)
