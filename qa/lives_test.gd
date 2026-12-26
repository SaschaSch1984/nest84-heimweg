extends SceneTree
# Automated branch check. Disposable XDG_DATA_HOME, teleport via world positions,
# synthetic lethal hits for quest guards. No external saves are consumed.
var g
var l
var errors=0
var count=0
var stages=0
var errands=0
var show_markers=false
var screenshots=""
func _initialize():call_deferred("run")
func ck(ok,msg):
	count+=1
	if not ok:
		errors+=1
		printerr("FAIL ",msg,"  ",l.selected," ",l.path(l.selected)," ",g.menu," ",g.story.words)
	return ok
func save_shot(title):
	if screenshots=="":return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(screenshots+"/"+title+".png")
func dialog_lines():
	var line=""
	var total=1
	for part in g.story.words.split(" "):
		if g.hud.body.get_string_size(line+" "+part,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x>1010 and line!="":
			line=""
			total+=1
		line+=(" " if line!="" else "")+part
	return total
func reply(id):
	ck(dialog_lines()<=3,"dialogue height")
	var exists=false
	for row in g.story.options:
		if row[1]==id:exists=true
	if not ck(exists and g.menu=="dialog","reply "+id):return false
	g.story.act(id)
	return true
func move_to(k):
	g.show_screen("")
	if not ck(k in g.npcs,"actor "+k):return false
	var p=g.npcs[k].p
	g.a=p
	g.dog=g.freepoint(p+Vector2(.6,.4))
	g._process(.05)
	if not ck(g.near==k,"interaction "+k+" instead "+g.near):return false
	if not ck(g.passable(p) and not g.grid.is_point_solid(Vector2i(p.round())),"position "+str(p)):return false
	if show_markers:print(k,"	",p)
	return true
func episode(i,branch):
	var st=l.path(i)
	var k="life"+str(i)
	if not l.kin(i).is_empty():
		var cousin="lifekin"+str(i)
		if not move_to(cousin):return false
		g.interact()
		if not reply("v:close"):return false
		if not ck(l.kin(i)[0] in st.met,"met "+cousin):return false
	if not move_to(k):return false
	g.interact()
	if not ck(g.menu=="dialog","talk"):return false
	if not l.work(i).is_empty() and not l.ready(i):
		errands+=1
		var work=l.work(i)
		if work[0]=="cost" and branch==1:
			if not reply("v:buy"):return false
		else:
			if not reply("v:start"):return false
			if not ck(st.work==1 and g.track==l.target(i),"start"):return false
			if not ck(not g.route.is_empty() or g.a.distance_to(g.target(g.track))<2.5,"path"):return false
			if not move_to(l.target(i)):return false
			if work[0]=="magic":
				g.s.mp=g.maxmp()
				g.battle.cd=0
				g.battle.cast()
			else:
				if work[0]=="hunt":
					for u in g.units:
						if u.code.begins_with(l.wave(i)):g.battle._damage(u,9999,g.GOLD)
					if not ck(st.hits==l.required(i),"hunt"):return false
				g.interact()
				if not reply("v:go"):return false
			if not ck(st.work==2,"return"):return false
			if not move_to(k):return false
			g.interact()
	if not ck(g.menu=="dialog" and l.ready(i),"resolution"):return false
	var j=mini(l.prompt(i).size()-1,branch)
	if not ck("{" not in g.story.words and "}" not in g.story.words,"tags"):return false
	if not reply("v:choose:"+str(j)):return false
	if not ck(st.done or st.waiting,"post chapter"):return false
	if st.waiting:
		var old=st.chapter
		l.act("v:jump")
		if not ck(st.chapter==old and st.waiting and l.delayed(i),"no immediate jump"):return false
		g.playtime+=g.clockwork.wait_length(l.interval_years(i))
		l.next_dialog(i)
		if not reply("v:jump"):return false
	stages+=1
	return true

func family_sites():
	# Check all possible moves even if the two narrative runs never roll them.
	for home in l.Family.HOMES:
		for pt in [home[1],home[2]]:
			var pos=g.freepoint(pt)
			var route=g.grid.get_id_path(Vector2i(g.freepoint(g.START).round()),Vector2i(pos.round()))
			ck(not route.is_empty() and pos.distance_to(pt)<9,"family route "+home[0])
			for id in g.npcs:
				if id=="life10":continue
				ck(g.npcs[id].p.distance_to(pos)>3.35,"family location "+id)
			for i in 10:
				for row in l.Stories.BOOKS[i].scenes:
					if row.size()<5:continue
					var work=row[4]
					var p=g.freepoint(work[5] if work[0]=="cost" else work[2])
					ck(p.distance_to(pos)>3.35,"family task "+work[1])
func interrupt_quest():
	if not move_to("life3"):return false
	g.interact()
	if not reply("v:start"):return false
	for u in g.units:
		if u.code.begins_with(l.wave(3)):
			g.battle._damage(u,9999,g.GOLD)
			break
	if not ck(l.path(3).hits==1 and l.path(3).work==1,"one guard down"):return false
	g.to_title()
	await g.begin(-1)
	var remaining=0
	for u in g.units:
		if u.code.begins_with(l.wave(3)) and u.hp>0:remaining+=1
	return ck(remaining==2 and l.path(3).hits==1 and l.target(3) in g.npcs,"restored guard count")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		printerr("Use a fresh disposable XDG_DATA_HOME under /tmp.")
		quit(2)
		return
	for entry in DirAccess.get_files_at("user://"):
		if entry.contains(".sav"):
			printerr("A save is present. Use a fresh disposable XDG_DATA_HOME.")
			quit(2)
			return
	screenshots=OS.get_environment("LIVES_SHOTS")
	show_markers=OS.get_environment("LIVES_MARKERS")=="yes"
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	l=g.lives
	for branch in 2:
		g.choose_slot(branch+1)
		await g.begin(branch)
		# Fixture for later content. The new prologue is exercised by spur.gd and nav.gd.
		g.s.theo_found=true
		g.s.paw_step=3
		g.theo.visible=true
		g.optsound=false
		g.show_screen("lives")
		if branch==0:
			family_sites()
			await save_shot("stories")
		else:
			if not await interrupt_quest():quit(1);return
		for i in 11:
			l.act("v:pick:"+str(i))
			if branch==0:
				g.a=g.START
				g.walk_to("life"+str(i))
				if not ck(not g.route.is_empty(),"walk from start"):quit(1);return
				l.act("v:pick:"+str(i))
			if i==10 and branch==0:await save_shot("dynasty")
			var repeats=4 if i==10 else 1
			for turn in repeats:
				var previous=l.elapsed_years()
				for ch in l.book(i).scenes.size():
					if not episode(i,branch):
						quit(1)
						return
					if not ck(previous<=l.elapsed_years(),"age decreasing"):quit(1);return
					previous=l.elapsed_years()
					if i==0 and ch==2:
						g.save_game()
						g.to_title()
						await g.begin(-1)
						if not ck(l.path(i).chapter==3 and l.choice(i,2)==branch,"save"):quit(1);return
					if i==0 and ch==3 and branch==0:await save_shot("choose")
				ck(l.path(i).done and l.path(i).answers.size()==l.book(i).scenes.size(),"finished")
				if i==10:
					ck(l.person().gen==turn+1 and g.s.lives.archive.size()==turn+1,"next generation")
					var name=l.person().child
					if turn<repeats-1:
						if not reply("v:heir") or not reply("v:inherit"):quit(1);return
						ck(l.person().first==name,"lineage")
				await process_frame
			if not move_to("life"+str(i)):quit(1);return
			g.interact()
			if not reply("v:book"):quit(1);return
			l.act("v:tab:1")
			if i==0 and branch==0:await save_shot("memo")
			l.act("v:tab:2")
			if i==9 and branch==0:await save_shot("family")
			if i==10 and branch==0:
				await save_shot("tree")
				l.act("v:move:1")
				await save_shot("history")
			await process_frame
		ck(g.s.rank==0 and g.s.lina==0,"separate stories")
		ck(l.elapsed_years()>=100 and l.elapsed_years()==136,"whole life")
		for id in [5,11,12,13,14,16,18]:ck(g.inv.have(id)>=1,"item "+str(id))
		if branch==0:ck(g.inv.have(17)>0 and g.s.hatchling,"partner and dragon")
		g.to_title()
		await g.begin(-1)
		ck(l.path(10).done and g.s.lives.archive.size()==4 and l.elapsed_years()==136,"family save")
		for h in g.soundbanks:h.stop()
		g.to_title()
		await process_frame
	for egg in [2,3]:
		g.choose_slot(3)
		await g.begin(2)
		# Fixture for later content. The new prologue is exercised by spur.gd and nav.gd.
		g.s.theo_found=true
		g.s.paw_step=3
		g.theo.visible=true
		g.optsound=false
		var starting_money=g.s.coins
		for ch in l.book(1).scenes.size():
			# Recover trust after a sale, but allow a dragon to stay independent.
			if not episode(1,egg if ch==0 else (0 if ch==2 and egg==3 else 1)):quit(1);return
			if ch==0:ck(g.s.coins==starting_money+18+(100 if egg==2 else 0),"egg sale")
		ck(g.s.hatchling==(egg==2),"dragon trust")
		ck(g.inv.have(13)>0,"dragon ring")
		for h in g.soundbanks:h.stop()
		g.to_title()
		await process_frame
	print("LIVES checks=",count," stages=",stages," errands=",errands," errors=",errors)
	g.queue_free()
	await process_frame
	quit(1 if errors>0 else 0)

