extends SceneTree
# Paketdaten, optionale Kampffelder und Modellcache ohne Benutzerprofil prüfen.
const Catalog=preload("res://bestiary/catalog.gd")
const Book=preload("res://bestiary/book.gd")
const FOX={"id":"probe.fuchs","name":"Nebelfuchs","model":"hw028","habitat":"wald","attack":"leap","rank":"Boss",
	"element":"Eis","level":4,"color":"#72c9ff","speed":3.8,"hp":70,"damage":11,"coins":0,"xp":12,"scale":1.15,
	"trophy":"Nebellicht","chance":.0001}
class Loader:
	var enemies:=[]
	var ok:=[]
	var errors:=[]
	func accept(r):ok.append(r.id)
	func reject(r,reason):errors.append([r.id,reason])
	func apply(rows):
		enemies=rows
		ok.clear()
		errors.clear()
		Catalog.load_extras(self)
var n:=0
var bad:=0

func ck(ok,label):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",label)

func malformed(loader):
	var cases:={
		"model":["hw000","hw101","hw1001","hw+01",true,null,"probe.fuchs"],
		"habitat":["grove","Wald",[],null], "name":[""," ","\n","M"+String.chr(127),"M"+String.chr(8232),null,"M".repeat(41)],
		"lore":["a\nb","x".repeat(151)], "type":[42],"dammage":[10], "skill":[false],"trophy":[""],
		"hp":[false,0,100001,13.2],"speed":["2",NAN,.1,9.1],"scale":[0,INF,2.1],
		"rank":["boss",null],"family":["drake",null,"slime"],"attack":["cold",1],"element":["Frost",{}],
		"level":[0,11,2.7],"damage":[0,-1],"xp":[-1,10001],"coins":[-1,1.3],
		"chance":[-.0001,.00001,100.0001,{},NAN],"color":["aabbcc","#11223344","#gggggg",123]
	}
	for key in cases:
		for val in cases[key]:
			var r:=FOX.duplicate()
			r[key]=val
			loader.apply([r])
			ck(loader.errors.size()==1 and loader.errors[0][1].length()>0 and Catalog.count()==100,[key,val])
	loader.apply([FOX,FOX])
	ck(loader.errors.size()==1 and loader.ok==["probe.fuchs"],"duplicate")

func from_templates(loader):
	var rows:=[]
	for i in 100:
		var model:=Catalog.id(i)
		rows.append({"id":"probe.test"+str(i),"model":model,"name":"Probe "+str(i),"habitat":"ufer"})
	loader.apply(rows)
	ck(Catalog.count()==200 and loader.ok.size()==100,"template count")
	for i in 100:
		var key:=Catalog.id(i+100)
		var base:=Catalog.id(i)
		ck(Catalog.matches(key) and Catalog.index_of(key)==i+100 and Catalog.rank(key)==Catalog.rank(base),key+" index/rank")
		ck(Catalog.stats(key)==Catalog.stats(base),key+" defaults")
		var m=Catalog.actor(key)
		var b=Catalog.actor(base)
		m.setup(key)
		b.setup(base)
		ck(m.mesh_key==base and m.kind==key and m.rig.keys()==b.rig.keys() and m.tag_height>0.,key+" model")
		m.pose(.03,true,.5)
		m.free()
		b.free()

func _initialize():
	var loader:=Loader.new()
	malformed(loader)
	from_templates(loader)
	var original:=Catalog.stats("hw028")
	var fox:Dictionary=JSON.parse_string(JSON.stringify(FOX))
	var dog:={"id":"probe.dog","model":"hw028","name":"Dämmerhund","family":"other","habitat":"ufer","color":"#ff8b6a","chance":100}
	loader.apply([fox,dog])
	ck(loader.ok==[fox.id,dog.id] and Catalog.count()==102,"accepted")
	var data:=Catalog.row(fox.id)
	var stats:=Catalog.stats(fox.id)
	ck(data[0]==fox.name and data[3]==4 and data[4]=="leap" and data[6]==fox.trophy and data[8]=="Eis","book")
	ck(stats[0]==70 and stats[1]==3.8 and stats[3]==6.5 and stats[4]==11 and stats[5]==12 and stats[6]==0 and stats[7]==1.15,"stats")
	var book=Book.new()
	book.section=4
	book._filter()
	ck(book.entries==[fox.id,dog.id],"package tab")
	book.section=3
	book._filter()
	ck(book.entries.has(fox.id) and not book.entries.has(dog.id),"boss tab")
	var b=Catalog.actor("hw028")
	var f=Catalog.actor(fox.id)
	var d=Catalog.actor(dog.id)
	f.setup(fox.id)
	d.setup(dog.id)
	b.setup("hw028")
	for part in f.rig:
		if not f.rig[part] is MeshInstance3D:continue
		var m=f.rig[part].material_override
		var alt=d.rig[part].material_override
		ck(b.rig[part].mesh==f.rig[part].mesh and b.rig[part].material_override==null,"base unchanged")
		ck(m!=alt and m.get_shader_parameter("dye")==Color(fox.color) and alt.get_shader_parameter("dye")==Color(dog.color),"independent dyes")
	b.free()
	f.free()
	d.free()
	loader.apply([dog,fox])
	ck(Catalog.id(101)==fox.id and Catalog.row(fox.id)==data and Catalog.stats(fox.id)==stats and Catalog.stats(dog.id)==original,"reorder")
	loader.apply([dog])
	ck(not Catalog.matches(fox.id) and Catalog.matches(dog.id) and Catalog.id(100)==dog.id,"removed record")
	loader.apply([])
	ck(Catalog.count()==100 and not Catalog.matches(dog.id) and Catalog.stats("hw028")==original,"disable pack")
	print("CUSTOM87 ",n-bad," passed, ",bad," failed")
	quit(1 if bad>0 else 0)
