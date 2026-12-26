extends SceneTree
# Original E1 scenes in isolation. No main scene, input dispatch, profile or campaign.
# Use an empty disposable XDG_DATA_HOME under /tmp/heim-test.XXXXXXXX.
# Dynamic probes describe source-module semantics, not a live transfer or an entitlement.
var n=0
var bad=0
var events=[]
var textpool={}
var dialogpool={}
var observed=0
var trl
func _initialize():call_deferred("run")
func ck(ok,label):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",label)
func emitted(id):events.append(id)
func collect_dialogues(folder,data):
	var entries=data.dialogues
	if data.id=="a03":
		entries=JSON.parse_string(FileAccess.get_file_as_string(folder+"a03_meldung.json"))
	for entry in entries:
		if not entry is Dictionary:
			ck(false,"dialogue format "+data.id)
			continue
		for field in ["text","de","day","night","closed","repaired","offer"]:
			if field in entry:dialogpool[entry[field]]=true
	for hook in data.hooks:
		if hook is Dictionary and "text" in hook:textpool[hook.text]=true

func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or temp.simplify_path()!=temp or not OS.get_user_data_dir().simplify_path().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty() or DirAccess.dir_exists_absolute("user://Sprachen"):
		printerr("Use a fresh disposable XDG_DATA_HOME under /tmp/heim-test.XXXXXXXX.")
		quit(2)
		return
	trl=load("res://language814.gd").new()
	trl.setup()
	if not trl.select("en",false) or not trl.notes.is_empty():
		printerr("English data missing or invalid ",trl.notes)
		quit(3)
		return
	for i in range(1,13):
		var id="a%02d"%i
		var folder="res://arvenna/"+id+"/bau/"
		var data=JSON.parse_string(FileAccess.get_file_as_string(folder+"inhalt.json"))
		collect_dialogues(folder,data)
		var r=load(folder+"region.tscn").instantiate()
		r.position=Vector3(data.origin_m[0],0,data.origin_m[1])
		root.add_child(r)
		await process_frame
		var c=r.get_child(0)
		var prev=bad
		var lines=[]
		var count=n
		events=[]
		for h in [9,21]:
			var day=h==9
			match i:
				1:
					var f=c.get_node("a01_fenn")
					ck(not c.has_method("a01_hour") and not r.has_method("a01_hour"),"A01 no auto-hour")
					ck(f.position.is_equal_approx(Vector3(-51,.5,2)),"A01 still at pier")
					lines.append(data.dialogues[0].text)
				2:
					c.a02_set_state(h,not day,false)
					var w=r.to_global(Vector3(-166 if day else -171,48,45))
					ck(c.a02_talk(w)==(data.dialogues[0].day if day else data.dialogues[0].night),"A02 hour")
					c.a02_set_state(h,not day,true)
					ck(c.a02_talk(w)==data.dialogues[0].closed and c.a02_gate.collision_layer==1,"A02 gate")
					lines.append(c.a02_talk(w))
				3:
					r.a03_schicht(h)
					r.a03_details(day)
					var w=r.to_global(Vector3(-6,56,-259.5))
					ck(r.a03_am_pult(w) and not r.a03_am_pult(r.to_global(Vector3(-6,60,-259.5))),"A03 pult")
					lines.append(r.a03_abholen(w,11))
					for t in [12,13]:
						ck(r.a03_abholen(w,t)==r.a03_brief[t-12].text,"A03 letter")
						lines.append(r.a03_abholen(w,t))
				4:
					if day:r.a04_ereignis.connect(emitted)
					r.a04_stunde(h)
					var w=r.to_global(Vector3(-1270 if day else -1274,36,762))
					ck(r.a04_lesen(w)==data.dialogues[1].text,"A04 Eda")
					ck(r.a04_lesen(w)==data.dialogues[1].text and events.size()==(2 if day else 4),"A04 repeat")
					lines.append(data.dialogues[1].text)
				5:
					r.a05_hour(h)
					var p=Vector3(-1954,0,-1406) if day else Vector3(-1978,0,-1414)
					ck(r.a05_talk(p) and r.message==data.dialogues[0].text,"A05 Nela")
					ck(r.get_node("a05_feuertiegel").position==Vector3(-1024,0,-220),"A05 height")
					lines.append(r.message)
					lines.append(r.a05_hint(p))
					lines.append(r.a05_hint(Vector3(-1030,0,-220)))
					lines.append(r.a05_hint(Vector3(-1400,0,-1400)))
					lines.append(r.a05_hint(Vector3(-1400,0,-1200)))
				6:
					r.a06_hour(h)
					r.a06_low(not day)
					var up=Vector3(-649,27,-1518)
					var dn=Vector3(-650,24,-1519)
					ck(r.a06_near(up)=="a06_zimmer" and r.a06_near(dn)=="a06_laden","A06 stacked")
					ck(r.a06_read(r.a06_near(up))==data.dialogues[0].text and r.a06_read("a06_tuer_fenster")=="","A06 room")
					lines.append(r.a06_read(r.a06_near(up)))
				7:
					c.a07_hour(h)
					var p=Vector3(12,0,-16) if day else Vector3(15,0,-16)
					ck(c.a07_interact(p)==data.dialogues[0].text,"A07 Jette")
					ck(c.a07_interact(Vector3(-8,0,-11))==data.dialogues[1].text,"A07 bucket")
					lines.append(c.a07_interact(p))
				8:
					if day:r.a08_event.connect(emitted)
					r.a08_state(h,not day,not day)
					var p=Vector3(-4594,20,3337.5)
					ck(r.a08_use(p)==data.dialogues[1].text,"A08 counter")
					ck(r.a08_use(p)==data.dialogues[1].text and events.size()==1,"A08 local once")
					lines.append(data.dialogues[1].text)
				9:
					c.a09_hour(h)
					var p=Vector3(-13,1,68) if day else Vector3(14,4,9)
					ck(c.a09_interact(p).ends_with(data.dialogues[0].text),"A09 shift")
					ck(c.a09_interact(Vector3(17,4,8))==data.dialogues[1].text,"A09 counter")
					lines.append(c.a09_interact(p))
				10:
					c.a10_hour(h)
					c.a10_detail(not day)
					var w=r.to_global(Vector3(2336,26,-3556.65))
					ck(c.a10_near(w).get("id")=="a10_druck","A10 press")
					ck(c.a10_near(c.lina.global_position).get("id")=="a10_lina","A10 Lina")
					lines.append(data.hooks[0].text)
				11:
					r.a11_hour(h)
					var p=Vector3(1654,9,5754)
					ck(r.a11_use(r.a11_mira.position)==data.dialogues[0].text,"A11 Mira")
					ck(r.a11_use(p)==(data.dialogues[1].text if day else "Das Peilblatt liegt schon bereit."),"A11 dispatch")
					lines.append(data.dialogues[0].text)
					lines.append(r.a11_use(p))
				12:
					r.a12_hour(h)
					r.a12_details(not day)
					var p=Vector3(1807,1,1654)
					ck(r.a12_check(p,not day)==data.dialogues[0 if day else 1].text,"A12 copy")
					ck(r.a12_check(r.to_global(p),day)=="","A12 distant")
					lines.append(r.a12_check(p,not day))
		for t in lines:textpool[t]=true
		observed+=1
		print("HOOK ",id," checks ",n-count," failures ",bad-prev," events ",events)
		r.free()
		if i in [8,11]:
			var sec=load(folder+"region.tscn").instantiate()
			root.add_child(sec)
			await process_frame
			if i==8:ck(not sec.letter,"A08 reset")
			if i==11:ck(not sec.a11_given,"A11 reset")
			sec.free()
	var hook_checks=n
	ck(observed==12,"all districts loaded")
	ck(hook_checks==52,"all original E1 probes reached")
	ck(dialogpool.size()==34,"original dialogue lines with A03 reports")
	textpool.merge(dialogpool)
	ck(textpool.size()==42,"dialogues, hints and interactive variants")
	for key in textpool:
		var translation=trl.line(key)
		ck(not translation.is_empty() and translation!=key,"English missing "+key)
	trl.select("de",false)
	for key in textpool:ck(trl.line(key)==key,"German changed "+key)
	ck(DirAccess.get_files_at("user://").is_empty(),"no profile writes")
	print("E1 inputs | regions=",observed," probes=",hook_checks," dialogue_lines=",dialogpool.size()," text_keys=",textpool.size()," checks=",n," failures=",bad)
	quit(0 if bad==0 else 1)
