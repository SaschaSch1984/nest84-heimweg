extends RefCounted
## Pure forge presentation. Inventory state and equipment ownership stay with 01.
## All caches below are read-only to consumers. Every returned Image is independent.
const Finish=preload("res://arsenal/finish.gd")
const Custom=preload("res://arsenal/custom.gd")
const Models=preload("res://arsenal/models.gd")
const TILE=192
const LIMIT=32
const MAGIC=["ff7932","76cdff","81ffb6"]
const PATH=["ffac48","8bdd65","b598ff"]
static var _sheet:Image
static var _page:=-1
static var _images:Dictionary={}
static var _palettes:Array=[]

static func reset_cache()->void:
	_sheet=null
	_page=-1
	_images.clear()
	_palettes.clear()

static func _tint(value:String)->String:
	return value if value.length()==6 and Color.html_is_valid(value) else ""

## Small visual record. Deliberately omit costs, owner and live weather from the
## actor's outfit cache key. The same row can be used in a mirror or on a mannequin.
static func avatar_row(v:Dictionary)->Dictionary:
	var d:Dictionary=v.get("item",{}).duplicate(true)
	if d.is_empty():return {}
	for key in ["icon","slot","kind","weight","metal","cloth","gem","trim"]:
		if key not in d:return {}
	d.wear=clampi(int(v.get("wear",0)),0,3)
	d.enchant=clampi(int(v.get("enchant",-1)),-1,2) if d.wear<3 else -1
	d.rune_color=_tint(v.get("rune_color","")) if d.wear<3 else ""
	var path:int=clampi(int(v.get("path",-1)),-1,2)
	var mark:String=str(v.get("mark","")).left(12)
	var info={"stage":clampi(int(v.get("stage",0)),0,5),"path":path,"quality":clampi(int(v.get("quality",0)),0,4),"mark":mark,"coats":[],"sheath":{}}
	d.forge810=info
	var parts:Array=[]
	if d.get("surface","")!="":parts.append(d.duplicate())
	parts.append_array(v.get("parts",[]))
	var dominant:Dictionary={}
	for p in parts:
		if not p is Dictionary or not p.get("family","") in Finish.FAMILIES or p.get("family","")=="" or _tint(p.get("tint",""))=="":continue
		if p.get("surface","") not in ["primary","wrap","inlay"]:continue
		var c={"icon":d.icon,"kind":d.kind,"slot":d.slot,"weight":d.weight,"part":p.get("part",""),"mat":p.get("mat",""),"zone":p.get("zone",""),"family":p.family,"surface":p.surface,"tint":p.tint}
		if c.zone=="scabbard" or c.part=="Scheide":
			info.sheath=c
			continue
		c.mask=Finish.zones(c)
		if c.mask==0:continue
		if c.surface=="primary" or dominant.is_empty():dominant=c
		# Preserve independent tints in the base clothing, cape, gem and trim builders.
		if c.mask&Finish.METAL:d.metal=c.tint
		if c.mask&Finish.WRAP:d.cloth=c.tint
		if c.mask&Finish.JEWEL:d.gem=c.tint
		if c.mask&Finish.TRIM:d.trim=c.tint
		for i in range(info.coats.size()-1,-1,-1):
			if info.coats[i].part==c.part:info.coats.remove_at(i)
		info.coats.append(c)
	for key in ["part","mat","surface","family","tint"]:
		if key in dominant:d[key]=dominant[key]
	return d

static func _image(index:int)->Image:
	if index<0 or index>=1387:return null
	var page:=int(index/100)
	if _page!=page or _sheet==null:
		var texture=load("res://arsenal/icons/a%02d.png"%page)
		if not texture is Texture2D:return null
		var image:Image=texture.get_image()
		if image==null or image.get_width()!=TILE*10 or image.get_height()!=TILE*10:return null
		if image.is_compressed() and image.decompress()!=OK:return null
		_sheet=image
		_page=page
	return _sheet.get_region(Rect2i(index%10*TILE,int(index%100/10)*TILE,TILE,TILE))

static func _ink(pic:Image,pos:Vector2,c:Color,amount:float,radius:int=0,keep:bool=true)->void:
	var x:=roundi(pos.x)
	var y:=roundi(pos.y)
	for dx in range(-radius,radius+1):
		for dy in range(-radius,radius+1):
			if dx*dx+dy*dy>radius*radius or x+dx<0 or x+dx>=TILE or y+dy<0 or y+dy>=TILE:continue
			var old:=pic.get_pixel(x+dx,y+dy)
			if keep and old.a<.2:continue
			pic.set_pixel(x+dx,y+dy,old.lerp(Color(c,old.a if keep else 1.),amount))

static func _line(pic:Image,a:Vector2,b:Vector2,c:Color,radius:int=0,keep:bool=true)->void:
	var n:=maxi(1,ceili(a.distance_to(b)*1.3))
	for i in n+1:_ink(pic,a.lerp(b,float(i)/n),c,1.,radius,keep)

static func _scabbard(pic:Image,row:Dictionary)->void:
	var spec:Dictionary=row.forge810.sheath
	if spec.is_empty():return
	var color:=Models.aged(Color(spec.tint),row.wear)
	var trim:=Models.aged(Color(row.trim),row.wear)
	var eye:=Vector2(81,161)
	var end:=Vector2(163,79)
	if row.kind=="dagger":end=Vector2(139,103)
	var side:=Vector2.ONE.normalized()
	for off in range(-7,8):
		var t:=float(off)/7.
		var paint:=color.lerp(Color.WHITE,.43*exp(-16.*(t+.28)*(t+.28))).darkened(absf(t)*.55)
		if abs(off)==7:paint=Color("111525")
		_line(pic,eye+side*off,end+side*off*.51,paint,0,false)
	for t:float in [.0,.055,.175,.835,.94,.99]:
		var p:=eye.lerp(end,t)
		var m:=side*(8.-t*3.)
		_line(pic,p-m,p+m,trim.darkened(.5),2,false)
		_line(pic,p-m,p+m,trim,1,false)
		_ink(pic,p-side*2.,Color("ffefb9"),1.,1,false)

## The atlas shows single blades from lower left to upper right. Use their
## actual outline along each diagonal. Paint sheaths separately afterwards.
static func _patina(pic:Image,d:Dictionary)->void:
	var wear:=int(d.wear)
	if wear<1:return
	var blade:bool=d.kind in ["sword","greatsword","dagger","rapier","saber"]
	var wood:bool=d.get("family","")=="wood"
	var age:=float([0.,.1,.24,.43][wear])
	var dark:=Color("342720") if wood else Color("332e38")
	var core:=Color("eec27e") if wood else Color("b8c2c9")
	var area:=pic.get_used_rect()
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c:=pic.get_pixel(x,y)
			if c.a<=.01:continue
			var dusty:=age*(.85+.24*sin(.43*x+.27*y)*sin(.17*x-.37*y))
			if blade and wear==3:
				var v:=x+y-186.
				var split:=54. if d.kind=="dagger" else 71.
				split+=cos(v*.63)*3.1+sin(v*.34)*4.3+v*.17
				if wood:split+=sin(v*2.7)*6.
				var gap:=split-(x-y)
				if gap<0.:
					pic.set_pixel(x,y,Color.TRANSPARENT)
					continue
				if gap<4.2:
					pic.set_pixel(x,y,Color(dark if gap<1.6 else core,c.a))
					continue
			pic.set_pixel(x,y,c.lerp(Color(dark,c.a),dusty))
	if not blade:return
	# Knock small triangular chips from alternating sides of the cutting edge.
	for j in [1,3,2][wear-1]:
		var strike:int=[20,64,99][j]
		var side:=1 if j%2==0 else -1
		var radius:int=3+wear+j
		for offset in range(-radius,radius+1):
			var u:=strike+offset
			var count:=0
			for i in 58:
				var x:=int((186+u)/2)+side*(29-i)
				var y:=x-u
				if x<0 or y<0 or x>=TILE or y>=TILE:continue
				var c:=pic.get_pixel(x,y)
				if c.a<.1:continue
				var depth:=maxi(0,roundi(.82*(radius-absi(offset))))
				if count<depth:pic.set_pixel(x,y,Color.TRANSPARENT)
				elif count==depth:pic.set_pixel(x,y,dark)
				else:
					pic.set_pixel(x,y,c.lerp(core,.81))
					break
				count+=1

static func _detail(pic:Image,d:Dictionary)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(d.get("key",""))+17
	var wear:=int(d.wear)
	if wear:
		var damage:=Color("34170e") if d.get("family","")=="metal" else Color("211922")
		for i in 28*wear:
			var a:=Vector2(rng.randf_range(24,166),rng.randf_range(21,167))
			var heading:=Vector2(1,.51 if i%3 else -.28).rotated(rng.randf_range(-.25,.25))
			var n:=rng.randi_range(10,32)
			for j in n:
				var p:=a+heading*(j-n*.5)
				var factor:=sin(PI*j/n)
				_ink(pic,p,damage,.89*factor)
				_ink(pic,p+Vector2.UP,Color("ffddae"),.6*factor)
	if wear>=3:return
	var info:Dictionary=d.forge810
	var level:int=info.stage
	if not level and d.rune_color=="" and d.enchant<0:return
	var tint:=Color(MAGIC[d.enchant] if d.enchant>=0 else d.rune_color if d.rune_color!="" else PATH[info.path] if info.path>=0 else d.gem)
	if d.kind in ["sword","greatsword","dagger","rapier","twin","saber"]:
		var tangent:=Vector2(.682,-.731)
		var normal:=Vector2(.731,.682)
		for j in maxi(level,1):
			var p:=Vector2(96,96)+tangent*(j*8-4)
			var a:=p-tangent*3.
			var b:=p+tangent*3.
			for signum in [-1,1]:
				var c:Vector2=p+normal*2.35*signum
				_line(pic,a,c,tint.darkened(.47),1)
				_line(pic,c,b,tint.darkened(.47),1)
				_line(pic,a,c,tint.lightened(.42))
				_line(pic,c,b,tint.lightened(.42))
	# Sparkle is anchored at the nearest painted pixel, independently of weapon type.
	var best:=INF
	var focus:=Vector2.ZERO
	for y in range(50,133,2):
		for x in range(50,133,2):
			var c:=pic.get_pixel(x,y)
			if c.a<.65:continue
			var score:float=Vector2(x,y).distance_to(Vector2(102.,91.))-c.v*8.
			if score<best:
				best=score
				focus=Vector2(x,y)
	if best<INF:
		var radius:=5+level
		for j in range(-radius,radius+1):
			var factor:=1.-absf(float(j)/radius)
			_ink(pic,focus+Vector2(j,0),tint.lightened(.55),factor)
			_ink(pic,focus+Vector2(0,j),tint.lightened(.65),factor)
		_ink(pic,focus,Color.WHITE,.91,1)

static func icon(v:Dictionary)->Image:
	var d:=avatar_row(v)
	var index:=int(d.get("icon",-1))
	if index<0 or index>=1387:return Image.create(TILE,TILE,false,Image.FORMAT_RGBA8)
	var code:=str([d.get("key",""),index,d.metal,d.cloth,d.trim,d.gem,d.wear,d.rune_color,d.enchant,d.forge810])
	if _images.has(code):return _images[code].duplicate()
	var pic:=_image(index)
	if pic==null:return Image.create(TILE,TILE,false,Image.FORMAT_RGBA8)
	if d.get("recolored",false):
		if _palettes.is_empty():
			var source=JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/catalog.json"))
			if source is Array:_palettes=source
		if index<_palettes.size():Custom.recolor(pic,_palettes[index],v.item)
	# If shaft and leather use the same crossbow mask, paint the shaft first.
	for surface in ["primary","wrap","inlay"]:
		for layer:Dictionary in d.forge810.coats:
			if layer.surface==surface:Finish.apply(pic,layer)
	_patina(pic,d)
	_scabbard(pic,d)
	_detail(pic,d)
	if _images.size()>=LIMIT:_images.erase(_images.keys()[0])
	_images[code]=pic
	return pic.duplicate()

## After Arsenal.clothe, replace only already visible slots. Each value in
## by_key is visual_state() indexed by the original, fully qualified key.
static func outfit(config:Dictionary,by_key:Dictionary)->Dictionary:
	var next:=config.duplicate(true)
	var slots:Dictionary=next.get("arsenal",{})
	for slot in slots:
		var old:Dictionary=slots[slot]
		var key:String=old.get("key","").trim_prefix("user/")
		if not by_key.has(key):continue
		var row:=avatar_row(by_key[key])
		if row.is_empty() or row.slot!=slot:continue
		slots[slot]=row
		if slot!="weapon":next[slot]=row.look
		if row.wear>=3:next.get("glow",{}).erase(slot)
	for finger in next.get("ring_models",[]):
		for i in finger.size():
			var old:Dictionary=finger[i]
			var key:String=old.get("key","").trim_prefix("user/")
			if not by_key.has(key):continue
			var row:=avatar_row(by_key[key])
			if row.get("slot","")!="ring":continue
			row.width=old.width
			finger[i]=row
	return next

## The hero's clothing, face and hands share meshes. Mark garment colours only.
static func fabric(row:Dictionary,dye,slot:String)->Color:
	var col:=Models.tone(row,dye,slot)
	return Color(col,30./32.) if col.a>.98 else col

static func edging(row:Dictionary,glow)->Color:
	if glow!=null or row.rune_color!="":return Models.trim(row,glow)
	if row.enchant>=0 and row.wear<3:return Color(Color(MAGIC[row.enchant]),.11)
	for p in row.forge810.coats:
		if p.mask&Finish.TRIM:
			return Models._surface(Models.aged(Color(p.tint),row.wear),p)
	return Color(Models.aged(Color(row.trim),row.wear),30./32.)
