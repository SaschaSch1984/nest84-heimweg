extends SceneTree
# Pure data, diet and rig tests. Does not load the game scene, read a profile
# or create a save. Example from the project root on Linux:
# godot --headless --path game --script "$PWD/qa/ecology_catalog.gd"
const Catalog=preload("res://bestiary/catalog.gd")
const Hits=preload("res://bestiary/hits.gd")
const Model=preload("res://bestiary/base.gd")
const Diet=preload("res://ecology/diet.gd")
const Slimes=["hw001","hw002","hw003","hw004","hw019","hw024"]
# Independently pin the food order (used for slime names) and habitat rules.
const Habitat={
	"iron":["karst","schlund","pass"],
	"crystal":["quell","karst","riss","ruine"],
	"moss":["wald","wiese","quell"],
	"honey":["wiese","wald"],
	"tide":["ufer","quell","wiese"],
	"salt":["ufer","karst","pass"],
	"frost":["pass","ruine","quell"],
	"ember":["schlund","karst","ruine"],
	"venom":["wald","gruft","ufer"],
	"storm":["pass","riss","ufer"],
	"shade":["gruft","wald","riss"],
	"soul":["gruft","riss","ruine"]
}
var failures=0
var checks=0
var ids={}
var names={}
var drops={}
var foods={}
var styles={}
var ranks={"Normal":0,"Elite":0,"Boss":0}
var geometry={}
var colors={}
var signatures={}
var counts={}
var masks=[]
var vertices_total=0

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=36:printerr("FAIL ",label)
	return ok

func unique(table,value,key,what):
	ck(not table.has(value),key+" duplicate "+what+" "+table.get(value,""))
	table[value]=key

func rules():
	ck(Diet.REGION.size()==10 and Diet.FOOD.keys()==Habitat.keys(),"regions and ordered food IDs")
	ck(Diet.Lines.DATA.size()==94 and Diet.SLIME.size()==6,"lineage counts")
	for id in Slimes:ck(id in Diet.SLIME and Diet.SLIME[id].size()==12,id+" slime")
	for branch in Habitat:
		var f=Diet.FOOD[branch]
		ck(f.size()==10 and f[0]!="" and f[4]!="" and f[8]!="" and f[9]!="",branch+" profile data")
		ck(Diet.regions(branch).size()==Habitat[branch].size(),branch+" habitat count")
		for area in Habitat[branch]:
			ck(area in Diet.regions(branch) and Diet.REGION[area] in Diet.areas(branch),branch+" habitat "+area)
		ck(Diet.required(branch)==(5 if branch=="iron" else 3),branch+" threshold")
	for bad in ["","wolf","hw000","hw101","hw-01","hw1","hw1000","hw001/","hw001/_iron","HW001/iron","hw001/IRON","hw001/iron_iron","hw001/wood","hw001-iron","hw100/soul ","hw101/iron"]:
		ck(not Catalog.matches(bad),"invalid ID "+bad)
	var previous=["one","two","three","four","five"]
	var current=Diet.remember(previous,"six")
	ck(previous==["one","two","three","four","five"] and current==["two","three","four","five","six"],"rolling copy")
	ck(Diet.remember([],"moss")==["moss"] and Diet.remember(["iron"],"")==["iron",""],"new history")
	ck(Diet.remember(["a","b","c","d","e","f"],"g")==["c","d","e","f","g"],"truncate overlong history")
	for mask in 32:
		var slots=[]
		for j in 5:slots.append((mask & (1<<j))!=0)
		masks.append(slots)

func diet_test(parent,branch,key):
	var threshold=5 if branch=="iron" else 3
	var first_area=Habitat[branch][0]
	var wrong="iron" if branch!="iron" else "moss"
	var full=[branch,branch,branch,branch,branch]
	# Every ordering of zero to five meals must use the last five slots only.
	for slots in masks:
		var meals=[]
		for flagged in slots:meals.append(branch if flagged else "")
		var enough=slots.count(true)>=threshold
		var expected=key if enough else parent
		ck(Diet.resolve(parent,first_area,full+meals)==expected,key+" five-meal window "+str(slots))
		ck(Diet.resolve(parent,first_area,meals)==expected,key+" threshold "+str(slots))
	# Both the pristine diet and an interrupted diet in each of the ten areas.
	for area in Diet.REGION:
		var native=area in Habitat[branch]
		var expected=key if native else parent
		ck((branch in Diet.local(parent,area))==native,key+" local list "+area)
		ck(Diet.resolve(parent,area,full)==expected,key+" region "+area)
		var mixed=[branch,wrong,branch,wrong,branch]
		ck(Diet.resolve(parent,area,mixed)==(expected if threshold==3 else parent),key+" mixed meals "+area)
		ck(Diet.resolve(parent,area,[wrong,branch,branch,branch,branch])==(expected if threshold==3 else parent),key+" four meals "+area)
	ck(Diet.resolve(parent,"unknown",full)==parent,key+" unknown area")
	ck(Diet.resolve(parent,first_area,["no_meal","no_meal","no_meal","no_meal","no_meal"])==parent,key+" unknown food")
	var recent=full.duplicate()
	for j in 5:
		recent=Diet.remember(recent,"")
		ck(Diet.resolve(parent,first_area,recent)==(key if 4-j>=threshold else parent),key+" reversion "+str(j))

func data_test(i,parent,branch,key):
	unique(ids,key,key,"ID")
	ck(Catalog.matches(key) and Catalog.index_of(key)==i and Diet.base(key)==parent and Diet.profile(key)==branch,key+" round trip")
	var data=Catalog.row(key)
	if not ck(data.size()==9,key+" row length"):return
	for field in [0,1,2,4,5,6,7,8]:
		ck(data[field] is String and not data[field].strip_edges().is_empty(),key+" field "+str(field))
	unique(names,data[0].to_lower(),key,"name")
	unique(drops,data[6].to_lower(),key,"trophy")
	ck(data[2] in Catalog.ZONE and data[3] in range(1,11),key+" habitat and tier")
	var move=data[4]
	ck(move in Catalog.HINT and move in Hits.WINDOWS and move in Catalog.REACH and Catalog.HINT[move]!="",key+" move")
	styles[move]=true
	var rank=Catalog.rank(key)
	var expected="Boss" if i%25>=23 else ("Elite" if i%25>=18 else "Normal")
	ck(rank==expected,key+" rank")
	ranks[rank]+=1
	var stats=Catalog.stats(key)
	if not ck(stats.size()==8 and stats.all(func(x):return is_finite(x) and x>0),key+" positive stats"):return
	ck(stats[3]==Catalog.REACH[move] and stats[2]>stats[3],key+" attack and detection range")
	var meal=Diet.food(parent,branch)
	if branch=="":
		ck(meal=="Mischkost" and not Diet.local(parent,data[2]).is_empty(),key+" native form")
		return
	var f=Diet.FOOD[branch]
	var base=Catalog.row(parent)
	var original=Catalog.stats(parent)
	ck(data[0]==Diet.title(parent,branch) and data[0].length()<=26,key+" subtype name")
	ck(data[1]==base[1] and data[3]==base[3] and data[2] in Habitat[branch],key+" ancestry")
	ck(move==f[3] and data[5]==f[4] and data[8]==f[2],key+" signature move")
	ck(data[6]==f[8]+" · "+data[0],key+" named drop")
	ck(not meal.strip_edges().is_empty() and meal!="Mischkost",key+" specific food")
	if parent in Slimes:ck(meal==f[0],key+" slime diet")
	else:unique(foods,meal.to_lower(),key,"food")
	ck(stats[0]==roundi(original[0]*f[5]) and is_equal_approx(stats[1],snappedf(original[1]*f[6],.01)) and stats[4]==roundi(original[4]*f[7]),key+" HP, speed, damage")
	ck(stats[2]>=original[2] and stats[5]==ceili(original[5]*1.18) and stats[6]==ceili(original[6]*1.18) and stats[7]==original[7],key+" detection, rewards, scale")
	diet_test(parent,branch,key)

func inspect_model(parent,key):
	var first=Catalog.actor(key)
	var clone=Catalog.actor(key)
	first.setup(key)
	clone.setup(key)
	ck(first.kind==key and clone.kind==key and first.food_species==parent and first.food_kind==Diet.profile(key),key+" model ID")
	ck(first.rig.keys()==clone.rig.keys() and first.rig.size()>1,key+" cached skeleton")
	ck(is_finite(first.tag_height) and first.tag_height>0. and is_finite(clone.tag_height) and clone.tag_height>0.,key+" height")
	var points=[]
	var pigments=[]
	var initial={}
	var count=0
	for name in first.rig:
		var part=first.rig[name]
		var copy=clone.rig[name]
		var label=key+" "+name
		ck(part!=copy and part.transform.is_finite() and copy.transform.is_finite(),label+" independent nodes")
		initial[name]=copy.transform
		if not part is MeshInstance3D:continue
		if not ck(part.mesh!=null and copy.mesh==part.mesh and part.mesh.get_surface_count()>0,label+" mesh cache"):continue
		var box=part.mesh.get_aabb()
		ck(box.position.is_finite() and box.size.is_finite() and box.has_surface(),label+" bounds")
		for surface in part.mesh.get_surface_count():
			var arrays=part.mesh.surface_get_arrays(surface)
			var vertices=arrays[Mesh.ARRAY_VERTEX]
			var palette=arrays[Mesh.ARRAY_COLOR]
			var normals=arrays[Mesh.ARRAY_NORMAL]
			ck(vertices.size()>=3 and vertices.size()%3==0 and part.mesh.surface_get_material(surface)!=null,label+" triangles")
			ck(palette!=null and palette.size()==vertices.size() and normals!=null and normals.size()==vertices.size(),label+" colors and normals")
			points.append(hash(vertices))
			pigments.append(hash(palette))
			count+=vertices.size()
	# Separate signatures make a color swap with unchanged geometry visible.
	unique(geometry,points,key,"geometry")
	unique(colors,pigments,key,"vertex colors")
	unique(signatures,[points,pigments],key,"combined model")
	counts[key]=count
	vertices_total+=count
	ck(count>0 and (key==parent or count>counts[parent]),key+" additional geometry")
	first.pose(.1,true,.5)
	for name in clone.rig:ck(clone.rig[name].transform==initial[name],key+" independent animation")
	# Synchronize the copies, then exercise idle, movement and attack together.
	for actor in [first,clone]:
		actor.clock=.23
		actor.step=.17
		actor.pace=0.
	var changed=false
	for frame in 7:
		var moving=frame in [1,2,3,4]
		var hit=([0.,0.,.25,.5,.75,1.,0.])[frame]
		first.pose(.055,moving,hit)
		clone.pose(.055,moving,hit)
		for name in first.rig:
			var pose=first.rig[name].transform
			if not pose.is_equal_approx(initial[name]):changed=true
			if not pose.is_finite() or not pose.is_equal_approx(clone.rig[name].transform):
				ck(false,key+" invalid or divergent pose on "+name)
	ck(changed,key+" motion")
	if key!=parent:
		var old=first.body
		first.change_form(parent)
		ck(not is_instance_valid(old) and first.kind==parent and first.get_child_count()==1,key+" return to base")
		first.change_form(key)
		first.pose(.031,true,.5)
		ck(first.kind==key and first.get_child_count()==1 and first.rig.keys()==clone.rig.keys(),key+" transform again")
	first.free()
	clone.free()

func run():
	rules()
	for group in Catalog.GROUPS:ck(group.LIST.size()==25,"25 species in each group")
	for i in 100:
		var parent=Catalog.id(i)
		var branches=Diet.profiles(parent)
		ck(parent=="hw%03d"%(i+1) and branches.size()==(12 if parent in Slimes else 4),parent+" form count")
		ck((parent in Diet.Lines.DATA)==(parent not in Slimes),parent+" lineage registration")
		for food in Habitat:
			var key=parent+"/"+food
			ck(Catalog.matches(key)==(food in branches),key+" supported branch")
			if food not in branches:
				var all_five=[food,food,food,food,food]
				ck(Diet.resolve(parent,Habitat[food][0],all_five)==parent,key+" unsupported diet")
		for zone in Diet.REGION:
			var options=Diet.local(parent,zone)
			var born=Diet.born(parent,zone,320+i)
			ck(born.size()==5 and born==Diet.born(parent,zone,320+i),parent+" deterministic birth "+zone)
			ck(born.all(func(x):return x=="" or x in options),parent+" birthplace "+zone)
		for branch in [""]+branches:
			var key=Diet.full(parent,branch)
			data_test(i,parent,branch,key)
			inspect_model(parent,key)
		# Limit peak memory to a single family. Instances have been freed.
		Model.stored.clear()
	ck(ids.size()==548 and names.size()==548 and drops.size()==548 and foods.size()==376,"catalog totals")
	ck(ranks=={"Normal":392,"Elite":108,"Boss":48} and styles.size()==10,"ranks and moves")
	ck(geometry.size()==548 and colors.size()==548 and signatures.size()==548,"distinct geometry and colors")
	print("Ecology catalog IDs=",ids.size()," names=",names.size()," trophies=",drops.size()," geometry=",geometry.size()," colors=",colors.size()," models=",signatures.size()," triangles=",vertices_total/3)
	print("Ecology checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
