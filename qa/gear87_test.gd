extends SceneTree
# Run only in a disposable profile. Builds variants using the public JSON shape.
const DESIGNS=[
	{"id":"probe.blade","template":"hw1_sword_0_0","name":"Erlenspitze","rank":0,"value":7,"sockets":2,"metal":"457460","trim":"e3af5b"},
	{"id":"probe.coat","template":"hw1_armor_0_2","name":"Mooswacht","rank":0,"value":4,"cloth":"a0b0c0"},
	{"id":"probe.ring","template":"hw1_ring_0_2","name":"Laubring","rank":0,"gem":"FFAABB"},
	{"id":"probe.pack","template":"hw1_pack_0_0","name":"Weidenkorb","rank":0,"value":41},
	{"id":"probe.cache","template":"hw1_head_0_1","name":"Im Schatz","rank":0},
	{"id":"probe.hidden","template":"hw1_boots_0_1","name":"Entfernte Schuhe","rank":0}
]
class Loader:
	var gear=[]
	var accepted=[]
	var rejected=[]
	func accept(row):accepted.append(row.id)
	func reject(row,message):rejected.append([row.id,message])
var g
var ar
var passed=0
var failed=0
func check(ok,msg):
	if ok:passed+=1
	else:
		printerr("FAIL ",msg)
		failed+=1
func _initialize():call_deferred("run")
func setup(data):
	var io=Loader.new()
	io.gear=JSON.parse_string(JSON.stringify(data))
	for row in io.gear:row._file="probe.json"
	ar.read_packs(io)
	return io
func restart(slot,mode,designs):
	g.to_title()
	await process_frame
	g.choose_slot(slot)
	setup(designs)
	await g.begin(mode)
	g.set_process(false)
	g.show_screen("")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	var a=g.inv
	ar=a.arsenal
	# Exercise the distributed pack in its actual load order before isolating
	# the variant tests. Use the same link table and award path as a combat win.
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	for key in g.packs87.drops:
		var choice=g.packs87.drops[key]
		var item=choice[0]
		var d=ar.get_item(item)
		check(item not in ar.buckets[d.rank],"named reward reserved "+key)
		check(ar.source_hint(item).contains("% je Sieg"),"source hint "+key)
		var prev=choice[1]
		choice[1]=1000000
		if not a.have(item):check(g.packs87.reward(g,{"id":key}) and a.have(item)==1,"named reward "+key)
		choice[1]=prev
	g.to_title()
	await process_frame
	var invalid=[]
	for bad in [{"name":""},{"name":"\t "},{"name":"a".repeat(51)},{"description":"n\nq"},{"description":"x".repeat(221)},
		{"template":null},{"template":"user/probe.blade"},{"template":"hw1_wrong"},{"file":"res://oops.gd"},{"rank":5},
		{"rank":true},{"value":101},{"value":0},{"value":2.5},{"sockets":0},{"sockets":4},{"metal":"#dddda"},{"cloth":"+aaaaa"},{"gem":"aabbccff"},{"trim":42}]:
		var entry=DESIGNS[0].duplicate()
		entry.merge(bad,true)
		entry.id="bad_"+str(invalid.size())
		invalid.append(entry)
	var input=setup(DESIGNS+invalid)
	check(input.accepted.size()==DESIGNS.size() and input.rejected.size()==invalid.size(),"invalid rows isolated")
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.s.welcome=true
	g.optsound=false
	var blade=ar.lookup["user/probe.blade"]
	var coat=ar.lookup["user/probe.coat"]
	var ring=ar.lookup["user/probe.ring"]
	var pack=ar.lookup["user/probe.pack"]
	var cache=ar.lookup["user/probe.cache"]
	var hidden=ar.lookup["user/probe.hidden"]
	check(blade==1576 and a.ITEMS.size()==ar.variant_end and ar.base_end==ar.start+1387+DESIGNS.size(),"append after original catalog")
	check(not g.s.gear87[0].has("_file") and g.s.gear87[0].value is int,"compact serializable definitions")
	check(ar.get_item(blade).icon==0 and ar.get_item(ar.start).metal!="457460","template unchanged")
	check(ar.get_item(ring).gem=="ffaabb" and ar.get_item(coat).kind=="armor","inheritance")
	for id in [blade,coat,ring,pack,cache,hidden]:
		check(id in ar.buckets[0],"tier pool")
	g.closet.open(6)
	g.hud.action("i:ars:custom")
	await process_frame
	await process_frame
	check(g.closet.workshop.rows==[blade,coat,ring,pack,cache,hidden],"own catalog filter")
	g.hud.action("i:ars:select:"+str(blade))
	g.hud.action("i:ars:mode:4")
	check(g.hud.doll.outfit_data.arsenal.weapon.metal=="457460" and a.have(blade)==0,"free 3D preview")
	g.hud.action("i:ars:mode:0")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(blade)]].p
	g.hud.action("i:ars:craft")
	g.hud.action("i:ars:wear")
	check(a.worn(blade)==1 and ar.current().key=="user/probe.blade" and a.value(blade)==7,"workbench to player")
	check(g.saga.forge.voice()=="Erlenspitze","custom weapon voice")
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(blade,1)
	ar.spoil(blade,42)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(coat)]].p
	a.craft(coat)
	a.equip(coat)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(ring)]].p
	a.craft(ring)
	a.ring(ring,3)
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(pack)]].p
	a.craft(pack)
	var old_capacity=a.capacity()-a.storage_bonus("pack")
	a.equip(pack)
	check(a.capacity()==old_capacity+41,"custom pack capacity")
	ar.spoil(pack,100)
	check(a.capacity()==old_capacity+41,"broken bag keeps capacity")
	check(g.s.rings[3]==[ring] and g.s.worn.armor==coat,"custom armor and ring")
	g.s.treasures86["probe"]=[[cache,1]]
	var extra={"id":"probe.next","template":"hw1_bow_0_0","name":"Bogen"}
	var edit=DESIGNS[0].duplicate()
	edit.name="Erlenspitze II"
	await restart(1,-1,[extra,edit])
	check(ar.lookup["user/probe.blade"]==blade and ar.lookup["user/probe.next"]==ar.variant_end,"reorder and append")
	check(a.label(blade)==edit.name and ar.runes(blade)==[1] and g.s.tough[blade]==58,"persist upgrades")
	check(ar.get_item(coat).archived and a.worn(coat) and g.s.rings[3]==[ring],"removed equipment preserved")
	check(cache not in ar.buckets[0] and hidden not in ar.buckets[0],"missing designs leave loot")
	g.closet.open_custom()
	check(hidden not in g.closet.workshop.rows and coat in g.closet.workshop.rows,"no missing blueprints")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(hidden)]].p
	a.craft(hidden)
	check(a.have(hidden)==0,"missing cannot craft")
	g.loot86.open("probe","Probe",[])
	g.loot86.take(g.loot86.rewards()[0])
	check(a.have(cache)==1 and a.label(cache)=="Im Schatz","part-opened chest numeric reference")
	await restart(2,0,[extra])
	check(a.ITEMS.size()==ar.variant_end and ar.base_end==ar.start+1387+1 and ar.lookup["user/probe.next"]==1576 and not ar.lookup.has("user/probe.blade"),"fresh slot independent")
	var conflict=DESIGNS[0].duplicate()
	conflict.template=DESIGNS[1].template
	await restart(1,-1,[DESIGNS[2],conflict,DESIGNS[1]])
	check(ar.current().kind=="sword" and ar.current().conflict and ar.current().title==edit.name,"same ID cannot change slot")
	check(ar.lookup["user/probe.coat"]==coat and not ar.get_item(coat).archived and a.worn(coat),"old IDs restored")
	check(ar.lookup["user/probe.ring"]==ring and a.worn(ring)==1,"old ring survives two slots")
	for i in ar.Beasts.count():
		var key=ar.Beasts.id(i)
		var rank=ar.Beasts.rank(key)
		var boundary={"Normal":15,"Elite":45,"Boss":100}[rank]
		var tier=ar.beast_tier(key,boundary)
		check(tier>=0 and tier<=4 and (rank=="Boss" or ar.beast_tier(key,boundary+1)==-1),"beast "+key)
	var sample=Image.create(2,2,false,Image.FORMAT_RGBA8)
	sample.set_pixel(1,1,Color(ar.rows[0].metal))
	ar.custom.recolor(sample,ar.rows[0],ar.get_item(blade))
	check(sample.get_pixel(1,1).to_html(false)=="457460" and sample.get_pixel(0,0).a==0.,"icon recolor")
	print("Eigene Ausrüstung ",passed," bestanden, ",failed," Fehler")
	for bank in g.soundbanks:bank.stop()
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
