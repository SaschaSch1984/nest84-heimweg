# End-to-end school, combat and legend checks. Run only on a temporary profile.
extends SceneTree
var g
var a
var failed=0
var checks=0
func _initialize():call_deferred('run')
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr('FAIL ',label)
func visit(k,walk=false):
	g.show_screen('')
	ck(k in g.npcs,k+' exists in '+g.room)
	if not k in g.npcs:return
	var point=g.npcs[k].p
	if walk:
		g.walk_to(k)
		for j in 450:
			if g.route.is_empty():break
			g._process(.05)
	else:g.a=point
	g._process(.001)
	ck(g.near==k,k+' reachable (near '+g.near+' at '+str(g.a)+')')
	g.interact()
func choose(id):
	for i in g.story.options.size():
		if g.story.options[i][1]==id:
			g.hud.action('dialog:'+str(i))
			return
	ck(false,'Missing '+id+' in '+str(g.story.options))
func year(i):
	var day=g.s.day
	ck(a.waiting(i),'anniversary '+str(i))
	a.act('acad:year:'+str(i))
	ck(a.waiting(i) and a.pending(i),'letter cannot be forced '+str(i))
	g.playtime+=g.clockwork.STORY_SECOND
	a.act('acad:arc:'+str(i))
	choose('acad:year:'+str(i))
	ck(not a.waiting(i) and g.s.day==day,'personal clock '+str(i))
func defeat_all():
	for u in g.units.duplicate():
		if u.hp>0:g.battle._damage(u,999999,g.GOLD)
func run():
	var temp=OS.get_environment('XDG_DATA_HOME').simplify_path()
	if not temp.begins_with('/tmp/') or not OS.get_user_data_dir().begins_with(temp+'/'):
		quit(3)
		return
	g=load('res://main.tscn').instantiate()
	root.add_child(g)
	await process_frame
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.s.welcome=true
	a=g.academy
	ck(not a.trial() and a.enabled()==-1,'migrate untrained')
	ck(g.inv.locked(g.inv.ritter),'cloak locked')
	visit('academy_gate')
	ck(a.trial() and g.units.size()==3,'training room')
	if not a.trial():
		quit(1)
		return
	var original=g.codex.state.loadout.duplicate(true)
	ck(g.codex.assign(1679,'bars',11) and g.codex.cost(1679)==0,'trial mastery')
	var defeats=g.s.kill
	a.act('acad:ring')
	g.battle._damage(g.units[0],500,g.GOLD)
	g.battle._damage(g.units[1],500,g.GOLD)
	for k in 151:a.tick(.10)
	ck(a.book.exam_best>=1000 and a.hits==2 and g.s.kill==defeats,'15 s report')
	g.battle._damage(g.units[1],200,g.GOLD)
	a.tick(.2)
	ck(a.total==a.book.exam and is_equal_approx(a.elapsed,15.) and a.frozen,'frozen time and stats')
	a.act('acad:reset')
	ck(not a.frozen and a.total==0 and a.book.exam_best>=1000,'free drill after report')
	a.act('acad:pressure')
	for j in 20:a.tick(2.2)
	ck(g.s.hp==1,'nonlethal drill')
	a.act('acad:pressure')
	visit('lehrpult',true)
	visit('nachtschrift',true)
	ck(a.book.hollow and a.book.scroll,'both secrets')
	choose('acad:arc:0')
	choose('acad:step:0')
	for idx in 8:
		for c in a.SUBJECTS[idx]:
			visit(a.MENTORS[idx],true)
			choose('acad:learn:'+str(idx))
			choose('acad:lesson:'+str(c))
			choose('acad:answer:'+str(a.lecture(c,idx)[3]))
			ck(a.page==3,'reward choices')
			g.hud.action('acad:reward:'+str(c%7))
			g.hud.action('acad:graduate')
			ck(g.codex.in_book(c*105+(c%7)*15+1),'taught '+str(c))
	ck(a.book.taught.size()==16,'all subjects')
	visit('falknerin')
	choose('acad:arc:1')
	choose('acad:step:0')
	visit('rektor')
	choose('acad:arc:2')
	ck(a.book.progress[2]==0,'rose gate')
	g.s.theo_found=true
	g.s.dog=true
	g.s.rose=1
	g.s.fix=true
	visit('rektor')
	choose('acad:arc:2')
	choose('acad:step:0')
	ck(a.book.progress==[1,1,1],'three stories')
	g.show_screen('')
	g.leave()
	ck(not a.trial() and g.codex.slot_set==original,'original loadout')
	g.enter('d1')
	defeat_all()
	visit('seal')
	visit('grabhand')
	choose('acad:step:0')
	ck(a.waiting(0),'waiting for year')
	g.s.day+=365
	ck(a.waiting(0),'calendar cannot bypass the letter')
	g.playtime+=g.clockwork.STORY_SECOND
	ck(not a.waiting(0),'natural anniversary after normal play')
	g.leave()
	visit('academy_gate')
	visit('schleier')
	choose('acad:arc:0')
	choose('acad:step:1')
	g.leave()
	g.enter('d1')
	year(0)
	visit('grabhand')
	choose('acad:wave:8')
	for u in g.units:
		if u.get('rising',false):
			g.battle._damage(u,999999,g.GOLD)
			break
	g.leave()
	g.enter('d1')
	ck(g.atlas.enemies_left()==7,'wave survives reentry')
	defeat_all()
	ck(a.book.wave==0,'finished wave')
	ck(a.book.graves>=8,'undead wave')
	visit('grabhand')
	choose('acad:step:0')
	g.leave()
	visit('academy_gate')
	year(0)
	visit('schleier')
	choose('acad:arc:0')
	ck(not a.unlocked(0),'experience gate')
	g.classes.training(5).level=40
	g.classes.training(7).level=30
	g.s.skeleton=1000
	visit('schleier')
	choose('acad:arc:0')
	choose('acad:step:0')
	ck(a.unlocked(0),'shadow')
	g.leave()
	visit('emberwing')
	choose('acad:step:0')
	year(1)
	visit('emberwing')
	choose('acad:step:1')
	visit('academy_gate')
	year(1)
	visit('sternengast',true)
	choose('acad:step:0')
	year(1)
	g.classes.training(4).level=50
	g.classes.training(14).level=40
	visit('sternengast')
	choose('acad:step:0')
	ck(a.unlocked(1),'dragon')
	g.leave()
	visit('tavia')
	choose('acad:arc:2')
	choose('acad:step:0')
	year(2)
	visit('academy_gate')
	visit('protokoll',true)
	choose('acad:arc:2')
	choose('acad:step:0')
	g.leave()
	year(2)
	visit('ravna')
	choose('acad:arc:2')
	choose('acad:step:1')
	year(2)
	visit('asgard')
	choose('acad:arc:2')
	choose('close')
	ck(not a.unlocked(2),'choice respected')
	visit('asgard')
	choose('acad:arc:2')
	choose('acad:step:0')
	ck(a.unlocked(2) and g.inv.have(g.inv.ritter)>0 and not g.inv.locked(g.inv.ritter),'rose cloak')
	g.s.rose=-1
	ck(g.inv.locked(g.inv.ritter),'friendship required')
	g.s.rose=1
	ck(g.s.rank==0,'no forced rank')
	visit('academy_gate')
	a.act('acad:ring')
	for i in 3:
		a.act('acad:equip:'+str(i))
		g.show_screen('')
		a.cooldown=0.
		ck(a.cast(),'legend ability '+str(i))
		for j in 6:a.tick(.1)
	ck(a.hits>=2,'legend hits')
	for i in 3:
		ck(a._years(i)==3,'all letters')
		a.act('acad:read:'+str(i)+':0')
		choose('acad:read:'+str(i)+':1')
		choose('acad:read:'+str(i)+':2')
		ck(a.POSTSCRIPT[i][1] in g.story.words,'letter reflects choice')
		choose('acad:path:'+str(i))
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(a.book.taught.size()==16 and a.book.progress==[5,5,5] and a.enabled()==2,'persistent legends')
	print('Academy checks ',checks,' failures ',failed)
	quit(1 if failed>0 else 0)
