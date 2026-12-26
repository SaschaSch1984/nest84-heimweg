extends RefCounted
## Only data crosses the pack boundary. No paths, resources or scripts are taken from JSON.
const Beasts=preload("res://bestiary/catalog.gd")
const REGIONS={"startwald":"Anfängerwald","wiese":"Honigwiesen","wald":"Bernsteinwald","ufer":"Salzhafen","pass":"Windpass","ruine":"Eisglocken","gruft":"Schleierwarte","schlund":"Feuertiegel","riss":"Sternenlinse"}
const DRAGON={"startwald":0.0001,"wiese":0.01,"wald":0.05,"ufer":0.1,"pass":12.,"ruine":4.,"gruft":2.,"schlund":25.,"riss":15.}
const MAX_ROWS=2048
var enemies=[]
var gear=[]
var included={}
var notes=[]
var accepted={}
var reserved={}
var rules={}
var sources={}
var drops={}
var folder=""
var pack_ids={}
var page=0
var pattern=RegEx.create_from_string("^[a-z][a-z0-9_.-]{2,63}$")

func _init():
	for k in REGIONS:rules[k]={"slime":100.,"dragon":DRAGON[k]}

func valid_id(k):
	return k is String and k.length()<=64 and pattern.search(k)!=null and k.strip_escapes()==k
func accept(row):
	accepted[row.id]=true
func reject(row,reason):
	warn(row.get("_file","Paket"),str(row.get("id","?")).left(64)+" · "+reason)
func warn(file,why):
	var note=[file.left(120),str(why).strip_escapes().left(220)]
	if notes.size()<2048 and not notes.has(note):notes.append(note)
func scan(blocked=[]):
	for k in blocked:reserved[k]=true
	var base=OS.get_executable_path().get_base_dir()
	if OS.has_feature("editor"):
		# Godot editor --main-pack strips that argument and has no filesystem res://.
		var project=ProjectSettings.globalize_path("res://")
		base=project.path_join("..").simplify_path() if project.is_absolute_path() else DirAccess.open(".").get_current_dir()
	folder=base.path_join("Pakete")
	load_folder(folder)
	var other=ProjectSettings.globalize_path("user://Pakete")
	if other!=folder:load_folder(other,"Profil / ")
func load_folder(path,prefix=""):
	if not DirAccess.dir_exists_absolute(path):return
	var files=DirAccess.get_files_at(path)
	files.sort()
	for f in files:
		if f.get_extension().to_lower()!="json":continue
		var file=prefix+f
		var stream=FileAccess.open(path.path_join(f),FileAccess.READ)
		if stream==null or stream.get_length()>8388608:
			warn(file,"Nicht lesbar oder größer als 8 MiB.")
			continue
		var text=stream.get_as_text().trim_prefix(String.chr(65279))
		stream.close()
		var parser=JSON.new()
		if parser.parse(text)!=OK:
			warn(file,"Zeile %d · %s"%[parser.get_error_line(),parser.get_error_message()])
			continue
		read(file,parser.data)

func read(file,data):
	if not data is Dictionary or data.get("format")!="heimweg.pack/1" or not valid_id(data.get("id")):
		warn(file,"Erwarte heimweg.pack/1 und eine gültige Paket-ID.")
		return
	if pack_ids.has(data.id):
		warn(file,"Paket-ID schon geladen aus "+pack_ids[data.id])
		return
	for k in data:
		if k not in ["format","id","title","enemies","gear","regions"]:
			warn(file,"Unbekanntes Feld „"+str(k).left(52)+"“ im Paket.")
			return
	var title=data.get("title",data.id)
	if not title is String or title.is_empty() or title.length()>80 or title!=title.strip_escapes():
		warn(file,"title braucht 1 bis 80 Zeichen in einer Zeile.")
		return
	pack_ids[data.id]=file
	included[file]=title
	_overrides(file,data.get("regions",{}))
	for kind in ["gear","enemies"]:
		var list=data.get(kind,[])
		if not list is Array:
			warn(file,kind+" muss eine Liste sein.")
			continue
		var pool=gear if kind=="gear" else enemies
		for i in list.size():
			if pool.size()>=MAX_ROWS:
				warn(file,kind+" · Limit von 2.048 Einträgen erreicht.")
				break
			var row=list[i]
			if not row is Dictionary or not valid_id(row.get("id")) or row.has("_file"):
				warn(file,"%s Nr. %d · ungültige ID oder reserviertes Feld."%[kind,i+1])
				continue
			row["_file"]=file
			if row.id in reserved or row.id.begins_with("hw1_") or (row.id.begins_with("hw") and row.id.substr(2).is_valid_int()):
				reject(row,"Doppelte oder reservierte ID.")
				continue
			if kind=="enemies":
				if row.has("drop") and not valid_id(row.drop):
					reject(row,"drop braucht eine gültige Gegenstands-ID.")
					continue
				if row.has("drop_chance") and (not row.has("drop") or not percent(row.drop_chance)):
					reject(row,"drop_chance braucht drop und einen gültigen Prozentwert.")
					continue
			reserved[row.id]=true
			pool.append(row)

static func percent(v):
	return (v is float or v is int) and is_finite(v) and v>=0 and v<=100 and absf(v*10000.-roundf(v*10000.))<0.0000001
static func threshold(v):return roundi(v*10000.)
static func fmt(v):return String.num(float(v),4).trim_suffix(".0").replace(".",",")+" %"
func _overrides(file,config):
	if not config is Dictionary:
		warn(file,"regions muss ein Objekt sein.")
		return
	for region in config:
		if not region in REGIONS or not config[region] is Dictionary:
			warn(file,"Unbekanntes oder fehlerhaftes Gebiet „"+str(region).left(32)+"“.")
			continue
		for kind in config[region]:
			var v=config[region][kind]
			var key=region+" / "+kind
			if kind not in ["dragon","slime"] or not percent(v):
				warn(file,key+" · Erwarte slime oder dragon mit 0–100 %, max. vier Nachkommastellen.")
			elif key in sources:
				warn(file,key+" kommt bereits aus "+sources[key])
			else:
				sources[key]=file
				rules[region][kind]=v
func link_rewards(ar):
	drops.clear()
	for k in Beasts.extras:
		var row=Beasts.extras[k]
		if not row.has("drop"):continue
		var id=ar.lookup.get(row.drop,ar.lookup.get("user/"+row.drop,-1))
		if id<0 or ar.get_item(id).get("archived",false):
			reject(row,"Beute „"+row.drop+"“ fehlt. Gegner bleibt aktiv.")
		else:drops[k]=[id,threshold(row.get("drop_chance",100))]
func reward(g,u):
	if not drops.has(u.id):return false
	var opt=drops[u.id]
	return randi_range(0,999999)<opt[1] and g.inv.award(opt[0],1,true)
static func family(key):
	if key in ["dragon","slime"]:return key
	if Beasts.extras.has(key):return Beasts.extras[key].get("family","other")
	if Beasts.matches(key):
		return {"Schleime":"slime","Drachen":"dragon"}.get(Beasts.row(key)[1],"other")
	return "other"
static func credit(key):
	if family(key)=="slime":return "slime"
	if Beasts.row(key)[1]=="Wölfe":return "wolf"
	return ""

func action(h,key):
	match key:
		"book":h.fauna.open(h)
		"gear":h.g.closet.open_custom()
		"prev","next":
			page+=1 if key=="next" else -1
			h.queue_redraw()
		"dir":
			var loc=folder
			if DirAccess.make_dir_recursive_absolute(loc)!=OK:
				loc=ProjectSettings.globalize_path("user://Pakete")
				DirAccess.make_dir_recursive_absolute(loc)
			OS.shell_open(loc)
		"editor":
			var editor=folder.get_base_dir().path_join("Baukasten.html")
			if FileAccess.file_exists(editor):OS.shell_open(editor)
			else:
				warn("Baukasten.html","Datei neben Heimweg ablegen.")
				page=0
				h.queue_redraw()
		_:
			page=0
			h.g.show_screen("packs87")
func draw(h):
	var p=h.pane("Pakete & Begegnungen","AURECANTO    /    Pakete   %d     ·     Eigene Gegner   %d     ·     Eigene Gegenstände   %d"%[included.size(),Beasts.extras.size(),accepted.size()-Beasts.extras.size()])
	var x=p.x
	var y=p.y
	var now="" if h.g.room!="" or h.g.wild86.safe(h.g.a) else h.g.wild86.region(h.g.a)
	h.text(x+12,y+4,"GEBIET",15,h.gold,h.bold)
	h.text(x+298,y+4,"SCHLEIME",15,h.gold,h.bold,true)
	h.text(x+442,y+4,"DRACHEN",15,h.gold,h.bold,true)
	var j=0
	for k in REGIONS:
		var top=y+34+j*40
		h.box(x,top,519,37,h.tint if k==now else h.panel,Color.TRANSPARENT,5)
		h.text(x+12,top+7,REGIONS[k],17,h.gold if k==now else h.white,h.bold)
		h.text(x+298,top+7,fmt(rules[k].slime),17,h.green,h.body,true)
		h.text(x+442,top+7,fmt(rules[k].dragon),17,h.cyan,h.bold,true)
		j+=1
	var left=x+544
	var rows=notes.duplicate()
	for k in pending:rows.append([pending[k],"Wird beim nächsten Spielstart geladen."])
	for f in included:rows.append([f,included[f]])
	var pages=maxi(1,ceili(rows.size()/3.))
	page=posmod(page,pages)
	h.text(left,y+4,"PAKETPRÜFUNG",15,h.gold,h.bold)
	h.text(left+175,y+4,"Alles in Ordnung" if notes.is_empty() else "%d Hinweise"%notes.size(),16,h.green if notes.is_empty() else h.red,h.bold)
	h.btn(left+379,y,40,31,"‹","packs87:prev" if pages>1 else "",3,19)
	h.text(left+446,y+5,"%d/%d"%[page+1,pages],15,h.sub,h.bold,true,48)
	h.btn(left+475,y,40,31,"›","packs87:next" if pages>1 else "",3,19)
	for i in 3:
		var index=page*3+i
		if index>=rows.size():break
		var e=rows[index]
		h.text(left,y+42+64*i,e[0].left(56),16,h.red if index<notes.size() else h.green,h.bold,false,510)
		h.text(left,y+65+64*i,e[1].left(68),17,h.white,h.body,false,514)
	if rows.is_empty():h.text(left,y+60,"Keine Zusatzpakete gefunden.",19,h.sub)
	h.line(left,y+239,515)
	h.text(left,y+256,"Wo gewürfelt wird",22,h.white,h.serif)
	h.para(left,y+295,"An jedem geeigneten Ort in der Wildnis gibt es alle sechs Spielstunden einen eigenen Wurf je Familie. Ein Schleim kann also neben einem Drachen auftauchen. Die Stadt bleibt sicher.",515,17,h.sub,24)
	h.text(x+1,y+407,message if message!="" else "Neue JSON-Dateien hierher ziehen oder in den Paketordner legen. Danach Heimweg neu starten.",17,(h.green if success else h.red) if message!="" else h.sub,h.body,false,1050)
	for i in 4:
		h.btn(x+i*268,y+447,254,48,["Paketordner öffnen","Baukasten öffnen","Bestiarium","Eigene Ausrüstung"][i],"packs87:"+["dir","editor","book","gear"][i],1 if i==1 else 0,17)
## Dragging one or more files onto the pack page stages new packages only.
## No writes from other screens, no overwriting and no live catalog changes.
var message=""
var pending={}
var future={}
var success=false
func _stage(g,path):
	if path.get_extension().to_lower()!="json":return "Nur JSON-Dateien können installiert werden."
	var source=FileAccess.open(path,FileAccess.READ)
	if source==null or source.get_length()>8388608:return "Nicht lesbar oder größer als 8 MiB."
	var text=source.get_as_text().trim_prefix(String.chr(65279))
	source.close()
	var parser=JSON.new()
	if parser.parse(text)!=OK:return "JSON-Fehler in Zeile "+str(parser.get_error_line())+"."
	var trial=get_script().new()
	trial.pack_ids=pack_ids.duplicate()
	trial.pack_ids.merge(pending)
	trial.reserved=reserved.duplicate()
	trial.reserved.merge(future)
	trial.read(path.get_file(),parser.data)
	if not trial.notes.is_empty():return trial.notes[0][1]
	var id=parser.data.id
	if trial.enemies.size()+enemies.size()+future.get("#enemies",0)>MAX_ROWS or trial.gear.size()+gear.size()+future.get("#gear",0)>MAX_ROWS:
		return "Mit diesem Paket wird die Grenze von 2.048 pro Kategorie überschritten."
	for row in trial.enemies:
		var why=Beasts._validate(row)
		if why!="":return row.id+" · "+why
	var armory=g.inv.arsenal
	for row in trial.gear:
		var why=armory.custom.validate(armory,row)
		if why!="":return row.id+" · "+why
	if trial.enemies.is_empty() and trial.gear.is_empty() and trial.sources.is_empty():return "Das Paket ist leer."
	for folder_path in [folder,ProjectSettings.globalize_path("user://Pakete")]:
		if DirAccess.make_dir_recursive_absolute(folder_path)!=OK:continue
		var dest=folder_path.path_join("paket-"+id+".json")
		if FileAccess.file_exists(dest) or DirAccess.open(folder_path).is_link(dest.get_file()):return "Die Zieldatei existiert bereits."
		var file=FileAccess.open(dest,FileAccess.WRITE)
		if not file:continue
		file.store_string(text)
		file.flush()
		var done=file.get_error()==OK and file.get_length()==text.to_utf8_buffer().size()
		file.close()
		if not done:
			DirAccess.remove_absolute(dest)
			return "Datei konnte nicht vollständig gespeichert werden."
		pending[id]=dest.get_file()
		for row in trial.enemies+trial.gear:future[row.id]=true
		future["#enemies"]=future.get("#enemies",0)+trial.enemies.size()
		future["#gear"]=future.get("#gear",0)+trial.gear.size()
		return ""
	return "Der Paketordner lässt sich nicht beschreiben."

func install(paths,g):
	if g.menu!="packs87" or paths.is_empty():return
	var issues=[]
	var ok=0
	for path in paths:
		var why=_stage(g,path)
		if why=="":
			ok+=1
		else:
			issues.append([path.get_file(),why])
			warn(path.get_file(),why)
	success=issues.is_empty()
	message="%d neu · Heimweg neu starten, um die Pakete zu aktivieren."%ok
	if not success:
		message=("%d neu · Neustart nötig. "%ok if ok else "")+"Übersprungen · "+issues.front()[1].left(82)
		page=0
	g.hud.queue_redraw()

