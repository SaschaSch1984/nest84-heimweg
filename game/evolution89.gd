extends RefCounted
## A form belongs to the underlying grimoire art. Slots, masteries, pact names,
## legion skins, learned arts and recipe ingredients keep their original IDs.
const WINDOW=15.
const NEED=[0,3,3,3,5]
const EXAMPLE=[-1,1050,1110,630,525]
const OTHER=[-1,120,105,107,540]
const TINT=["a2b7c8","ff963e","79ddff","73e9a6","ff597a"]
const WOLF=["","Glutwolf","Eiswolf","Lebenswolf","Untoter Höllenwolf"]
const PACT=["","Glutpakt","Eispakt","Lebenspakt","Höllenpakt"]
const SPELL=["","Glutkunst","Eiskunst","Lebenskunst","Höllenkunst"]
const REACTION=["","Glutwacht","Eiswacht","Lebenswacht","Höllenwacht"]
const FUSION=["","Glutfusion","Eisfusion","Lebensfusion","Höllenfusion"]
const PACT_EFFECTS=[
	"",
	"Treffer setzen Feinde in Brand. Gegen brennende Ziele +12 % Kraft.",
	"Treffer verlangsamen 3 s. Vereiste Ziele erleiden 15 % mehr Schaden.",
	"Du erhältst 12 % des ausgeteilten Schadens als Leben zurück.",
	"Treffer entfachen Feuer und übertragen 15 % des Schadens als Leben."
]
const SPELL_EFFECTS=[
	"",
	"Ein Feuerfunke trifft den nächsten Feind in 12 m und entzündet ihn.",
	"Eine Frostwelle vereist Feinde in 6 m. Bosse tauen schneller auf.",
	"Jeder Einsatz heilt dich um 4 % deiner maximalen Lebenspunkte.",
	"Ein Höllenfunke entfacht Feuer in 12 m und raubt 40 % des Schadens."
]
var g
var data={}
# Only completed pairs are persisted. One cast cannot power several pairs.
var pending={}

func init_save(game):
	g=game
	clear()
	var raw=g.s.get("evolution89",{})
	data={"progress":{},"selected":{}}
	if raw is Dictionary:
		if raw.get("progress") is Dictionary:
			for id in raw.progress:
				if not supports(id) or not g.codex.in_book(id):continue
				var row=raw.progress[id]
				if not row is Array or row.size()!=4:continue
				var valid=[0,0,0,0]
				for i in 4:
					if row[i] is int:valid[i]=clampi(row[i],0,NEED[i+1])
				if valid[0]<NEED[1]:valid[3]=0
				data.progress[id]=valid
		restore(raw.get("selected",{}))
	g.s.evolution89=data

func restore(selection):
	if not selection is Dictionary:return
	clear()
	data.selected={}
	for id in selection:
		var key=selection[id]
		if key is int and key>0 and _ready(id,key):data.selected[id]=key

func clear():pending.clear()
func tick(dt):
	if pending.is_empty():return
	for id in pending.keys():
		pending[id]-=dt
		if pending[id]<0.:pending.erase(id)

func supports(id):
	return g.codex.valid(id) and g.codex.kind(id)!=1
func _pact(id):
	return id<g.codex.SIZE and g.codex.base(id) in [1,5]
func _names(id):
	if id==105:return WOLF
	if _pact(id):return PACT
	if id>=g.codex.SIZE:return FUSION
	if g.codex.kind(id)==2:return REACTION
	return SPELL
func tint(key):
	return Color(TINT[key] if key is int and key>=0 and key<5 else TINT[0])
func active(id):
	return data.get("selected",{}).get(id,0)
func title(id):
	var key=active(id)
	return "" if key==0 else _names(id)[key]
func _ready(id,key):
	return key is int and key>=1 and key<5 and data.progress.has(id) and data.progress[id][key-1]>=NEED[key]
func count_ready(id):
	var n=0
	for key in range(1,5):
		if _ready(id,key):n+=1
	return n
func options(id):
	if not supports(id):return []
	var names=_names(id)
	var effects=PACT_EFFECTS if _pact(id) else SPELL_EFFECTS
	var requirements=["","Mit Feuer","Mit Frost","Mit Heilung",names[1]+" + Nekromantie"]
	var counts=data.progress.get(id,[0,0,0,0])
	var result=[]
	for key in range(1,5):
		var partner=EXAMPLE[key] if id!=EXAMPLE[key] else OTHER[key]
		result.append({"key":key,"name":names[key],"desc":effects[key],"requirement":requirements[key],
			"count":counts[key-1],"need":NEED[key],"ready":_ready(id,key),
			"active":active(id)==key,"partner":partner})
	return result

func choose(id,key):
	if not key is int or not supports(id) or not g.codex.in_book(id) or g.codex.trial():return false
	if key!=0 and not _ready(id,key):return false
	if active(id)==key:return true
	pending.erase(id)
	if key==0:data.selected.erase(id)
	else:data.selected[id]=key
	g.save_game()
	return true

func _link(id,partner):
	if active(id)==1 and g.codex.base(partner)==5 and not _ready(id,4):return 4
	var row=g.codex.rows[partner]
	var key=0
	if row.element==1:key=1
	elif row.element==0:key=2
	elif row.element==2 or row.get("form","")=="h":key=3
	return 0 if _ready(id,key) else key

func _advance(id,key):
	if not data.progress.has(id):data.progress[id]=[0,0,0,0]
	data.progress[id][key-1]+=1
	if _ready(id,key):return _names(id)[key]+" · "+g.codex.name_of(id)
	return ""

func _pair(id):
	# Prefer a second-stage pair, then the most recent compatible cast.
	var mate=-1
	var priority=-1
	var own=0
	var other=0
	for candidate in pending:
		if candidate==id:continue
		var forward=_link(id,candidate)
		var backward=_link(candidate,id)
		if forward==0 and backward==0:continue
		var weight=pending[candidate]+(WINDOW+1. if 4 in [forward,backward] else 0.)
		if weight<priority:continue
		priority=weight
		mate=candidate
		own=forward
		other=backward
	if mate<0:
		pending[id]=WINDOW
		return
	pending.erase(mate)
	var found=[]
	for link in [[id,own],[mate,other]]:
		if link[1]==0:continue
		var note=_advance(link[0],link[1])
		if not note.is_empty():found.append(note)
	if not found.is_empty():
		g.toast("Evolution frei   ·   "+("   /   ".join(found)))
		g.snd("level")

func on_cast(id):
	if not supports(id) or not g.codex.in_book(id) or g.codex.trial():return
	var key=active(id)
	if key and not _pact(id):_spell(key)
	_pair(id)

func _spell(key):
	# The additional hit is separate from projectiles, so even delayed fusions,
	# support and movement skills can trigger it exactly once per cast.
	var battle=g.battle
	var col=tint(key)
	if key==3:
		g.pulse(g.a,col,1.3,.46)
		battle._heal(g.maxhp()*.04)
		return
	if key==2:
		g.pulse(g.a,col,6.,.47)
		for u in g.units:
			if battle._hostile(u) and g.a.distance_squared_to(u.p)<=36.:
				u.ice=maxf(u.ice,.4 if u.id in battle.MAJOR else 1.15)
		return
	var foe=battle._nearest(g.a,12.)
	if foe==null:return
	var before=foe.hp
	g.beam(g.a,foe.p,col)
	battle._magic(foe,[1,1,0,1],(9.+1.2*g.s.lv+g.s.power)*(1.2 if key==4 else 1.))
	if key==4:battle._heal(maxf(0.,before-foe.hp)*.4)

func pact_hit(key,u,damage):
	if key in [1,4] and u.hp>0:
		if u.fire<=0:u.burn_cd=.82
		u.fire=maxi(u.fire,3)
	elif key==2 and u.hp>0:u.slow=maxf(u.slow,3.)
	if damage>0 and key in [3,4]:g.battle._heal(damage*(.12 if key==3 else .15))
