extends RefCounted
## Stable numbering c*105 + j*15 + k. A learned art stays in the grimoire.
const D=preload("res://class_book.gd")
const BOOK=D.BOOK
const SIZE=1680
const TOTAL=1688
const PRICE=[1,1,2,3,5,7,1,3,6,9,2,5,8,12,16]
const KINDS=["Aktiv","Passiv","Reaktion","Ultimativ","Meister","Fusion"]
const TRIGGERS=["LP unter 30 %","LP unter 60 %","Mana unter 40 %","Treffer erlitten","Gegner besiegt","Ausweichrolle","Feind in 4 m","3 Feinde in 8 m","Waffentreffer","Im Kampf","Nach Klassenkunst","Wenn bereit"]
const PRESET=[KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_MINUS,KEY_PLUS,KEY_COMMA,KEY_PERIOD,KEY_F5,KEY_F6,KEY_1,KEY_2,KEY_Q,KEY_R,KEY_E,KEY_SPACE,KEY_CTRL,KEY_SHIFT,KEY_W,KEY_S,KEY_A,KEY_D,KEY_X,KEY_K,KEY_Y,KEY_Z,KEY_F7,KEY_F2,KEY_F3,KEY_F4,KEY_F8,KEY_M,KEY_L,KEY_I,KEY_N,KEY_H,KEY_T,KEY_P,KEY_V,KEY_U,KEY_O,KEY_B,KEY_G,KEY_J,KEY_C,KEY_HOME,KEY_F9,KEY_F10]
const KEYS=["Platz 1","Platz 2","Platz 3","Platz 4","Platz 5","Platz 6","Platz 7","Platz 8","Platz 9","Platz 10","Platz 11","Platz 12","Leiste wechseln","Grimoire","Hauptklasse","Nebenklasse","Eigene Kunst","Trank","Interagieren","Schlagen","Rollen","Sprinten","Vorwärts","Rückwärts","Links","Rechts","Klassen","Schmiede","Akademie","Berufe","Legendenkunst","Fotomodus","Anzeige","Spiegel","Details","Karte","Lina","Inventar","Spur","Leben","Zeit","Reich","Reiten","Ringe","Itembox","Personen","Expedition","Aufträge","Gilde","Nordblick","Abenteuer","Moped fahren"]
const FIRE=["Fünf Splitter","Durchschlag","Flammenfeld","Haftladung","Feuerorbit"]
const PICKS=[["Kraft +25 %","Kraft +8 % • Weite +35 %","Kraft +8 % • Zeit +45 %","Mana −25 %","Wartezeit −20 %"],["Kraft +20 %","Kraft +12 % und Heilung +40 %","Kraft +12 % und Dauer +35 %"],["Kraft +30 %","Kraft +8 % und Zusatzwirkung","Kraft +15 % und Reichweite +40 %"]]
const PSTATUS=[["Kraft +25 %","Kraft +15 % und Heilung +15 %","Kraft +10 % und Dauer +45 %"],["Kraft +20 %","Kraft +12 % und Heilung +40 %","Kraft +12 % und Dauer +35 %"],["Kraft +30 %","Kraft +18 % und Zusatzwirkung","Kraft +15 % und Reichweite +40 %"]]
const TIERS=[30,50,75]
var g
var evo=preload("res://evolution89.gd").new()
var ui=preload("res://codex_ui.gd").new()
var forge=preload("res://fusion.gd").new()
var state={}
var rows=[]
var cooldowns={}
var recent={}
var flags=0
var rt=0.
var pass_time=0.
var queue_bind=false
var current=[]
var trial_bar={}
var slot_set={}
var draft={}
func index(c,j,k):return c*105+j*15+k
func base(id):return int(id/105)
func path(id):return int(id/15)%7
func kind(id):
	if id>=SIZE:return 5
	var k=id%15
	return 0 if k<6 else 1 if k<10 else 2 if k<12 else 3 if k<14 else 4
func valid(id):return id is int and id>=0 and id<TOTAL
func name_of(id):return rows[id].name if valid(id) else "Leer"
func lineage(id):
	if id>=SIZE:return "Fusion"
	return BOOK[base(id)][5][path(id)][0]
func source(id):return BOOK[base(id)][0]+"   /   "+lineage(id) if id<SIZE else "Fusion"
func level(id):return clampi(1+state.xp.get(id,0),1,100)
func trial():return g.academy.trial()
func in_book(id):return valid(id) and state.known.has(id)
func usable(id):return valid(id) and (in_book(id) or trial())
func editable():return slot_set
func can_learn(id):
	if not valid(id) or id>=SIZE or in_book(id):return false
	var c=base(id)
	return g.classes.training(c).level>=PRICE[id%15] and (id%15==0 or g.classes.is_trained(c,path(id),0) or g.classes.training(c).level>=16)
func requirement(id):
	if id>=SIZE:return "Verbinde die beiden Zutaten im Reiter Fusionen."
	var c=base(id)
	var need=PRICE[id%15]
	var parts=[]
	if g.classes.training(c).level<need:parts.append(BOOK[c][0]+" auf Stufe "+str(need))
	if id%15!=0 and not g.classes.is_trained(c,path(id),0) and g.classes.training(c).level<16:parts.append("Element bei "+lineage(id)+" unter X")
	return " & ".join(parts)
func grant(id):
	if not valid(id) or in_book(id):return false
	state.known[id]=true
	return true
func open():
	ui.open(self)
func _slots(v,n,mode):
	var out=[]
	for j in n:
		var id=v[j] if v is Array and j<v.size() and valid(v[j]) else -1
		if id!=-1 and not (kind(id) in mode and in_book(id)):id=-1
		if id!=-1 and mode.size()==1 and id in out:id=-1
		out.append(id)
	return out
func _load_set(data):
	var d=data if data is Dictionary else {}
	var out={"bars":_slots(d.get("bars",[]),36,[0,3,4,5]),"passives":_slots(d.get("passives",[]),6,[1]),"react":_slots(d.get("react",[]),3,[2]),"triggers":[0,3,7],"bar":0}
	var t=d.get("triggers",[])
	for i in 3:
		if t is Array and i<t.size() and t[i] is int and t[i] in range(TRIGGERS.size()):out.triggers[i]=t[i]
	if d.get("bar") in [0,1,2]:out.bar=d.bar
	return out
func init_save():
	ui.c=self
	ui.g=g
	forge.c=self
	forge.g=g
	if rows.is_empty():
		for c in 16:
			for j in 7:rows.append_array((g.pacts if c in [1,5] else g.arts).rows(c,j))
		rows.append_array(forge.rows())
	var old=g.s.get("grimoire",{})
	if not old is Dictionary:old={}
	state={"known":{},"xp":{},"favorite":{},"choices":{},"keys":PRESET.duplicate(),"sets":[{},{},{}],"recipes":{},"crafted":{},"track":0}
	for field in ["known","xp","favorite","choices"]:
		var group=old.get(field,{})
		if not group is Dictionary:continue
		for id in group:
			if not valid(id):continue
			var value=group[id]
			match field:
				"known","favorite":
					if value==true:state[field][id]=true
				"xp":
					if in_book(id) and value is int:state.xp[id]=clampi(value,0,99)
				"choices":
					if value is Array and value.size()==3:
						for t in 3:
							if value[t] is int and value[t]>=0 and value[t]<options(id,t).size():choose(id,t,value[t],false)
	if old.get("sets") is Array and old.sets.size()==3:
		for i in 3:
			if old.sets[i] is Dictionary:state.sets[i]=old.sets[i]
	if old.get("crafted") is Dictionary:state.crafted=old.crafted
	var keys=old.get("keys",[])
	if keys is Array and keys.size()==50:
		keys=keys.duplicate()
		for n in [KEY_F9,KEY_F10]:
			var free=n
			if n in keys:
				for fallback in PRESET:
					if fallback not in keys:
						free=fallback
						break
			keys.append(free)
	if keys is Array and keys.size()==PRESET.size():
		var seen={}
		for key in keys:
			if key is int and key>0 and key not in [KEY_ESCAPE,KEY_F1,KEY_F11,KEY_F12] and not seen.has(key):seen[key]=1
		if seen.size()==keys.size():state.keys=keys
	var first=index(g.classes.slot(0),g.classes.selected(g.classes.slot(0)),0)
	grant(first)
	if g.classes.slot(1)>=0:grant(index(g.classes.slot(1),g.classes.selected(g.classes.slot(1)),0))
	state.loadout=_load_set(old.get("loadout",{}))
	if not old.has("loadout"):
		state.loadout.bars[0]=first
		if g.classes.slot(1)>=0:state.loadout.bars[1]=index(g.classes.slot(1),g.classes.selected(g.classes.slot(1)),0)
	slot_set=state.loadout
	trial_bar={}
	g.s.grimoire=state
	evo.init_save(g)
	ui.reset(first)
	queue_bind=false
	current=[]
	draft={}
func clear():
	evo.clear()
	cooldowns.clear()
	recent.clear()
	flags=0
	rt=0.
	pass_time=0.
	g.arts.clear()
	g.pacts.clear()
	forge.clear()
func bind():
	if state.is_empty():return
	if trial():
		evo.clear()
		if trial_bar.is_empty():trial_bar=state.loadout.duplicate(true)
		slot_set=trial_bar
	else:
		trial_bar={}
		slot_set=state.loadout
	var active=[]
	for id in slot_set.passives:
		if usable(id) and id not in active:active.append(id)
	current=active
	g.arts.passives(active)
	g.pacts.passives(active)
	queue_bind=false
func options(id,t):
	if id==1050 and t==0:return FIRE
	return (PSTATUS if kind(id)==1 else PICKS)[t]
func choice(id,t):
	if not state.choices.has(id) or level(id)<TIERS[t]:return -1
	return state.choices[id][t]
func choose(id,t,val,commit=true):
	if not in_book(id) or t not in range(3) or level(id)<TIERS[t] or val<0 or val>=options(id,t).size():return false
	if not state.choices.has(id):state.choices[id]=[-1,-1,-1]
	state.choices[id][t]=val
	if commit:
		if kind(id)==1:bind()
		g.save_game()
	return true
func mods(id):
	var lv=level(id)
	var power=1.+minf(.50,(lv-1)*.005)+(.22 if lv>=100 else 0.)
	var span=1.15 if lv>=10 else 1.
	var dur=1.
	var extra=0
	var heal=1.
	var p=kind(id)==1
	for t in 3:
		var opt=choice(id,t)
		if t==0 and id==1050:continue
		if p and opt>0:power+=[[.15,.10],[.12,.12],[.18,.15]][t][opt-1]
		if not p and opt in [1,2]:power+=[[.08,.08],[.12,.12],[0.,.15]][t][opt-1]
		if opt==0:power+=[.25,.20,.30][t]
		elif opt==1:
			if t==0:
				if p:heal+=.15
				else:span+=.35
			elif t==1:heal+=.40
			else:
				extra+=1
				power+=.08
		elif opt==2:
			if t==2:span+=.40
			else:dur+=[.45,.35][t]
	return {"power":power,"range":span,"duration":dur,"heal":heal*power,"extra":extra,"fireball":choice(id,0) if id==1050 else -1}
func cost(id):
	if trial() or kind(id)==1:return 0
	var factor=1.-(.15 if level(id)>=20 else 0.)-(.25 if id!=1050 and choice(id,0)==3 else 0.)
	return maxi(1,roundi(rows[id].mp*factor*(.8 if g.saga.got(3) else 1.)))
func delay(id):
	var value=rows[id].cd*(.80 if id!=1050 and choice(id,0)==4 else 1.)
	return maxf(.4,minf(1.25,value) if trial() else value)
func practice(id):
	if not in_book(id) or trial() or level(id)>=100:return
	if recent.get(id,0.)>0.:return
	recent[id]=4. if kind(id)==1 else .25
	state.xp[id]=level(id)
	var lv=level(id)
	if lv in [10,20,30,50,75,100]:
		if kind(id)==1:queue_bind=true
		g.toast(name_of(id)+"   ·   "+("Gemeistert!" if lv==100 else "Stufe "+str(lv))+("   ·   Entwicklung frei" if lv in TIERS else ""))
func event(n):flags|=(1<<n)
func ready(id):return cooldowns.get(id,0.)<=0.
func assign(id,k,slot):
	if not usable(id) or not k in ["bars","passives","react"] or slot<0 or slot>=slot_set[k].size():return false
	if (k=="bars" and kind(id) in [1,2]) or (k=="passives" and kind(id)!=1) or (k=="react" and kind(id)!=2):return false
	if k!="bars":
		for i in slot_set[k].size():
			if slot_set[k][i]==id:slot_set[k][i]=-1
	slot_set[k][slot]=id
	if k=="passives":bind()
	if not trial():g.save_game()
	return true
func cast(id,auto=false):
	if not g.started or g.menu!="" or not usable(id) or kind(id)==1:return false
	if not ready(id):
		if not auto:g.toast("%s   ·   %.1f s"%[name_of(id),cooldowns[id]])
		return false
	var mp=cost(id)
	if not trial() and g.s.mp<mp:
		if not auto:g.toast("Es fehlen %d Mana."%ceili(mp-g.s.mp))
		return false
	var m=mods(id)
	if not trial() and evo.active(id):m.aspect=evo.active(id)
	var lv=level(id)
	var ok=false
	var c=base(id)
	var j=path(id)
	var k=id%15
	var b=g.battle
	var cd=delay(id)
	match id:
		1080:ok=g.pacts.leash(7.*m.duration,m.power)
		1066:ok=g.pacts.rewind()
		_:
			if id>=SIZE:ok=forge.cast(id-SIZE,m)
			elif c in [1,5]:ok=g.pacts.cast(c,j,k,lv,m)
			else:ok=g.arts.cast(c,j,k,lv,m)
	if ok==false:
		if not auto:g.toast("Kein passendes Ziel für "+name_of(id))
		return false
	g.s.mp=maxf(0.,g.s.mp-mp)
	cooldowns[id]=cd
	practice(id)
	g.snd("spell")
	if m.has("aspect"):b._label(g.a,evo.title(id),evo.tint(m.aspect))
	else:b._label(g.a,name_of(id),b.COLORS[rows[id].element])
	evo.on_cast(id)
	forge.on_cast(id)
	if c in [1,5] or id in [1681,1682]:g.saga.on_call(id)
	return true
func condition(n):
	var b=g.battle
	match n:
		0:return g.s.hp<=g.maxhp()*.30
		1:return g.s.hp<=g.maxhp()*.60
		2:return g.s.mp<g.maxmp()*.40
		3,4,5,8,10:return flags&(1<<n)!=0
		6:return b._nearest(g.a,4.)!=null
		7:
			var num=0
			for u in g.units:
				if b._hostile(u) and u.p.distance_to(g.a)<=8.:num+=1
				if num>=3:return true
			return false
		9:return b.calm<4.
		11:return true
	return false
func tick(dt):
	evo.tick(dt)
	if queue_bind:bind()
	for group in [cooldowns,recent]:
		for id in group.keys():
			group[id]-=dt
			if group[id]<=0:group.erase(id)
	g.arts.tick(dt)
	for id in g.arts.passive_used:practice(id)
	g.pacts.tick(dt)
	forge.tick(dt)
	if current.size()>0:
		pass_time+=dt
		if pass_time>=5.:
			pass_time=0.
			if g.battle.calm<5.:
				for id in current:practice(id)
	rt-=dt
	if rt>0.:return
	rt=.16
	for i in 3:
		var id=slot_set.react[i]
		if usable(id) and ready(id) and condition(slot_set.triggers[i]):cast(id,true)
	flags=0
func next_bar(change=1):
	slot_set.bar=posmod(slot_set.bar+change,3)
func key_name(i):
	var key=state.keys[i]
	return {KEY_CTRL:"Strg",KEY_SHIFT:"Shift",KEY_SPACE:"Leertaste",KEY_MINUS:"−",KEY_PLUS:"+",KEY_COMMA:",",KEY_PERIOD:"."}.get(key,OS.get_keycode_string(key))
func remap(i,key):
	if key in [KEY_NONE,KEY_ESCAPE,KEY_F1,KEY_F11,KEY_F12] or i<0 or i>=PRESET.size():return false
	var pos=state.keys.find(key)
	if pos>=0:state.keys[pos]=state.keys[i]
	state.keys[i]=key
	g.save_game()
	return true
func held(i):
	if state.is_empty():return Input.is_key_pressed(PRESET[i])
	return Input.is_key_pressed(state.keys[i])
func key_for(key):
	var pos=state.keys.find(key)
	if pos==-1:return key if key not in PRESET else KEY_NONE
	return PRESET[pos]
func press(key):
	var i=state.keys.find(key)
	if i==-1 or i>13:return false
	if i==13:open()
	elif i==12:next_bar()
	else:
		var id=slot_set.bars[slot_set.bar*12+i]
		if id<0:
			open()
			ui.pending=i+slot_set.bar*12
			ui.hint="Fähigkeit wählen und diesem Platz zuweisen."
		else:cast(id)
	return true
func snapshot(i):
	if trial():return "Im Übungsmodus bleiben die echten Sets geschützt."
	var s=g.s
	var cls=[]
	for a in 16:cls.append(g.classes.selected(a))
	state.sets[i]={"evolution89":evo.data.selected.duplicate(),"slots":state.loadout.duplicate(true),"classes":[g.classes.slot(0),g.classes.slot(1)],"paths":cls,"q":s.build.duplicate(),"jobs":s.specialty.duplicate(),"choices":state.choices.duplicate(true),"gear":{"worn":s.worn.duplicate(),"rings":s.rings.duplicate(true),"shown":s.shown}}
	g.save_game()
	return "Gespeichert   ·   Set "+str(i+1)
func restore(i):
	if trial():return "Im Übungsmodus bleiben die echten Sets geschützt."
	var v=state.sets[i]
	if not v is Dictionary or not v.has_all(["slots","classes","paths","q","gear","jobs","choices"]):return "Das Set ist leer."
	var s=g.s
	var old=s.gearsets[0]
	s.gearsets[0]=v.gear
	var was=g.saving
	g.saving=true
	var msg=g.inv.preset(0,false)
	s.gearsets[0]=old
	g.saving=was
	if msg!="Set 1 angelegt.":return msg
	var cls=g.classes
	cls.state.main=v.classes[0]
	cls.state.second=v.classes[1]
	for c in 16:cls.training(c).selected=v.paths[c]
	cls.recompute()
	cls.reset_chain()
	s.build=v.q.duplicate()
	s.specialty=v.jobs.duplicate()
	state.choices=v.choices.duplicate(true)
	if v.has("evolution89"):evo.restore(v.evolution89)
	state.loadout=_load_set(v.slots)
	bind()
	g.inv.dress()
	g.save_game()
	return "Angelegt   ·   Set "+str(i+1)
