extends RefCounted
## Only declarative choices are accepted. Paths, model code and combat logic
## always come from a shipped blueprint. Never store file paths in saves.
const COLORS=["metal","trim","gem","cloth"]
const NUMBERS={"value":[1,100],"rank":[0,4],"sockets":[1,3]}
const TEXT={"name":50,"description":220}
const PREFIX="user/"
var definitions={}
var baseline=0
var original_pools=[]

func attach(ar):
	baseline=ar.rows.size()
	original_pools=ar.buckets.duplicate(true)

func validate(ar,row):
	for field in row:
		if field not in ["_file","id","template"] and field not in TEXT and field not in NUMBERS and field not in COLORS:
			return "Unbekanntes Feld „%s“."%str(field).left(50)
	var source=row.get("template")
	if not source is String or not source in ar.lookup or ar.lookup[source]>=ar.start+baseline:
		return "template muss auf einen Bauplan der Waffenkammer verweisen, z. B. hw1_armor_0_2."
	for field in TEXT:
		if field=="description" and not row.has(field):continue
		var value=row.get(field)
		if not value is String or value.strip_edges()=="" or value.length()>TEXT[field]:
			return "%s braucht 1 bis %d Zeichen."%[field,TEXT[field]]
		for i in value.length():
			var n=value.unicode_at(i)
			if n<32 or (n>=127 and n<=159):return "%s enthält ein Steuerzeichen."%field
	for field in NUMBERS:
		if not row.has(field):continue
		var n=row[field]
		var bounds=NUMBERS[field]
		if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<bounds[0] or n>bounds[1] or n!=int(n):
			return "%s muss eine ganze Zahl zwischen %d und %d sein."%[field,bounds[0],bounds[1]]
	for field in COLORS:
		if not row.has(field):continue
		var color=row[field]
		if not color is String or color.length()!=6 or not color.is_valid_hex_number(false):
			return "%s braucht sechs Hex-Zeichen ohne #, z. B. 55bbaa."%field
		# is_valid_hex_number accepts a leading sign on some Godot versions.
		if not Color.html_is_valid(color):return "Ungültige Farbe für %s."%field
	return ""

func read(ar,packs):
	definitions.clear()
	for row in packs.gear:
		var why=validate(ar,row)
		if why!="":
			packs.reject(row,why)
			continue
		var entry=row.duplicate()
		entry.erase("_file")
		for field in NUMBERS:
			if entry.has(field):entry[field]=int(entry[field])
		for field in TEXT:
			if entry.has(field):entry[field]=entry[field].strip_edges()
		definitions[entry.id]=entry
		packs.accept(row)

# The save owns the order. Reopening another character discards only the
# runtime extension. Never compact a hole, even for an uninstalled package.
func restore(ar,s):
	ar.reset_catalog()
	var entries=[]
	var known={}
	if not s.get("gear87") is Array:s.gear87=[]
	# Freeze the old numeric range before registering newly discovered packs.
	if not s.gear87.is_empty() and not s.get("hw_front") is int:s.hw_front=s.gear87.size()
	for i in s.gear87.size():
		var old=s.gear87[i]
		var active=false
		var conflict=false
		if old is Dictionary and old.get("id") is String and old.id not in known and validate(ar,old)=="":
			known[old.id]=true
			if definitions.has(old.id):
				var current=definitions[old.id]
				if current.template==old.template:
					old=current.duplicate()
					s.gear87[i]=old
					active=true
				else:conflict=true
		else:
			# Preserve even a damaged slot so later references do not shift.
			old={"id":"?"+str(i),"template":"hw1_sword_0_0","name":"Unbekanntes Stück"}
		entries.append([old,active,conflict])
	for key in definitions:
		if known.has(key):continue
		var entry=definitions[key].duplicate()
		s.gear87.append(entry)
		entries.append([entry,true,false])
	# Everything present on the first load retains its 0.8.8 ID. Newly
	# installed packs follow the frozen material range on later loads.
	if not s.get("hw_front") is int:s.hw_front=entries.size()
	s.hw_front=clampi(s.hw_front,0,entries.size())
	for i in s.hw_front:
		var item=entries[i]
		register(ar,item[0],item[1],item[2])
	ar.extend_catalog()
	for i in range(s.hw_front,entries.size()):
		var item=entries[i]
		register(ar,item[0],item[1],item[2])

func register(ar,entry,active,conflict):
	var source=ar.lookup[entry.template]
	var design=ar.get_item(source).duplicate()
	design.key=PREFIX+entry.id
	design.icon=source-ar.start
	design.title=entry.name
	design.desc=entry.get("description",design.desc)
	design.archived=not active
	design.conflict=conflict
	for field in NUMBERS:
		if entry.has(field):design[field]=int(entry[field])
	design.recolored=false
	for field in COLORS:
		if entry.has(field) and design[field]!=entry[field].to_lower():
			design[field]=entry[field].to_lower()
			design.recolored=true
	ar.register(design,active)

# Remap only source palette hues. Retain the brightness variation of the
# painted shading and keep the dark outline, highlights and transparency.
# Each changed thumbnail is generated lazily and shares the wear cache.
static func recolor(tile:Image,original:Dictionary,custom:Dictionary):
	var sources:Array[Vector3]=[]
	var targets:Array[Vector3]=[]
	var changed:Array[bool]=[]
	for field in COLORS:
		var old:=Color(original[field])
		var target:=Color(custom[field])
		var rgb:=Vector3(old.r,old.g,old.b)
		sources.append(rgb.normalized())
		targets.append(Vector3(target.r,target.g,target.b)/maxf(.01,rgb.length()))
		changed.append(old!=target)
	for y in tile.get_height():
		for x in tile.get_width():
			var pixel:=tile.get_pixel(x,y)
			if pixel.a<.1 or pixel.v<.16:continue
			var rgb:=Vector3(pixel.r,pixel.g,pixel.b)
			var direction:=rgb.normalized()
			var best:=-1
			var fit:=.965
			for i in 4:
				var score:=sources[i].dot(direction)
				if score>fit:
					fit=score
					best=i
			if best<0 or not changed[best]:continue
			var tint:=targets[best]*rgb.length()
			var new_color:=Color(tint.x,tint.y,tint.z,pixel.a).clamp()
			tile.set_pixel(x,y,pixel.lerp(new_color,smoothstep(.965,.997,fit)))
