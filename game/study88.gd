extends RefCounted
## A short list of individual spells, never a second set of learned flags.
## Progress belongs to disciplines, so changing a goal cannot erase experience.
const LIMIT=5
var g
var book
var data={}
var search_index=[]
var by_skill={}
var known_count=-1
var last_target=-1

func init_save(game):
	g=game
	book=g.codex
	var raw=g.s.get("study88",{})
	if not raw is Dictionary:raw={}
	data={"goals":[],"carry":{}}
	if raw.get("goals") is Array:
		for id in raw.goals:
			if id is int and id>=0 and id<book.SIZE and id not in data.goals and not book.in_book(id):
				data.goals.append(id)
				if data.goals.size()==LIMIT:break
	if raw.get("carry") is Dictionary:
		for key in raw.carry:
			if key is int and key>=0 and key<16 and raw.carry[key] is int:
				data.carry[key]=clampi(raw.carry[key],0,3)
	g.s.study88=data
	last_target=-1
	known_count=-1
	if search_index.is_empty():
		for id in book.TOTAL:
			var r=book.rows[id]
			var txt=[r.name,book.source(id),r.tag,g.battle.SK[1][r.element][0],book.KINDS[book.kind(id)],r.desc]
			if id>=book.SIZE:
				for n in [1,2]:txt.append(book.forge.ingredient(id-book.SIZE,n))
			search_index.append(norm(" ".join(txt)))
		for j in book.forge.LIST.size():
			for n in [1,2]:
				var id=book.forge.LIST[j][n]
				if id>=0:
					if not by_skill.has(id):by_skill[id]=[]
					by_skill[id].append(book.SIZE+j)

static func norm(v):
	return v.to_lower().replace("ä","ae").replace("ö","oe").replace("ü","ue").replace("ß","ss").strip_edges()
func list_for(query,filter_id):
	var words=norm(query).split(" ",false)
	var result=[]
	for id in book.TOTAL:
		if filter_id==1 and not learnable(id):continue
		if filter_id==2 and not book.in_book(id):continue
		if filter_id==3 and not book.state.favorite.has(id):continue
		if filter_id==4 and not by_skill.has(id) and id<book.SIZE:continue
		var ok=true
		for word in words:
			if not search_index[id].contains(word):ok=false;break
		if ok:result.append(id)
	return result

func learnable(id):
	if not book.valid(id) or book.in_book(id):return false
	return book.forge.ready(id-book.SIZE) if id>=book.SIZE else book.can_learn(id)
func need_root(id):
	if not book.valid(id) or id>=book.SIZE or book.in_book(id):return false
	var c=book.base(id)
	return id%15!=0 and g.classes.training(c).level<16 and not g.classes.is_trained(c,book.path(id),0)
func root(id):
	if book.trial() or not need_root(id):return false
	return g.classes.learn(book.base(id),book.path(id),0)
func prune():
	if known_count==book.state.known.size():return
	known_count=book.state.known.size()
	for id in data.goals.duplicate():
		if book.in_book(id):data.goals.erase(id)
func toggle(id):
	if book.trial() or not book.valid(id) or id>=book.SIZE or book.in_book(id):return false
	prune()
	if id in data.goals:data.goals.erase(id)
	elif data.goals.size()<LIMIT:data.goals.append(id)
	else:return false
	g.save_game()
	return true
func missing_parts(id):
	var result=[]
	if not book.valid(id) or id<book.SIZE or book.in_book(id):return result
	for n in [1,2]:
		var part=book.forge.LIST[id-book.SIZE][n]
		if part>=0 and not book.in_book(part) and part not in data.goals and part not in result:result.append(part)
	return result
func plan_fusion(id):
	if book.trial():return false
	prune()
	var parts=missing_parts(id)
	if parts.is_empty() or data.goals.size()+parts.size()>LIMIT:return false
	data.goals.append_array(parts)
	g.save_game()
	return true
# Sum of 12+6*level at levels 1 through level-1.
func xp_at(level):
	return (level-1)*(12+3*level)
func progress(id):
	if learnable(id) or book.in_book(id):return 1.
	var t=g.classes.training(book.base(id))
	var goal=book.PRICE[id%15]
	if t.level>=goal and need_root(id):goal=16
	return clampf(float(xp_at(t.level)+t.xp)/maxi(1,xp_at(goal)),0.,1.)
func prioritize(id):
	if book.trial() or id not in data.goals:return false
	data.goals.erase(id)
	data.goals.push_front(id)
	g.save_game()
	return true
func study_target():
	prune()
	for id in data.goals:
		if not g.classes.active(book.base(id)) and not learnable(id):return id
	return -1
func hint_target():
	prune()
	for id in data.goals:
		if learnable(id):return id
	var free=study_target()
	return free if free>=0 else (-1 if data.goals.is_empty() else data.goals[0])

func earn(xp):
	if xp<=0 or book.trial() or data.goals.is_empty():return
	var id=study_target()
	if id==-1:return
	var c=book.base(id)
	var sum_xp=int(xp)+data.carry.get(c,0)
	data.carry[c]=sum_xp%4
	if sum_xp<4:return
	var up=g.classes.study(c,sum_xp>>2)
	if up>0:
		last_target=id
		g.toast(("Lernbereit   ·   "+book.name_of(id)) if learnable(id) else "Selbststudium   ·   "+book.BOOK[c][0]+"   ·   Stufe "+str(g.classes.training(c).level))
func learn(id):
	if not learnable(id) or book.trial():return false
	if id>=book.SIZE:book.forge.discover(id-book.SIZE)
	elif book.grant(id):g.snd("loot")
	if not book.in_book(id):return false
	prune()
	g.save_game()
	return true
func equipped(id):
	if not book.valid(id):return ""
	var s=book.slot_set
	var idx=s.bars.find(id)
	if idx!=-1:return "Leiste "+["I","II","III"][idx/12]+"   ·   Platz "+str(idx%12+1)
	idx=s.passives.find(id)
	if idx!=-1:return "Passiv   ·   Platz "+str(idx+1)
	idx=s.react.find(id)
	if idx!=-1:return "Reaktion   ·   Platz "+str(idx+1)
	return ""
func equip(id):
	if not book.usable(id) or not equipped(id).is_empty():return false
	var kind=book.kind(id)
	var group="passives" if kind==1 else ("react" if kind==2 else "bars")
	var slot=book.slot_set.bar*12 if group=="bars" else 0
	var count=12 if group=="bars" else book.slot_set[group].size()
	for j in range(slot,slot+count):
		if book.slot_set[group][j]==-1:return book.assign(id,group,j)
	return false
