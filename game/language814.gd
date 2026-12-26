extends RefCounted
## Render-time lookup only. No translated value is fed back to gameplay.
## The two pack locations contain plain JSON, never resources or executable code.
const FORMAT = "heimweg.lang/1"
const PREF = "user://sprache.txt"
const FILE_LIMIT = 4 * 1024 * 1024
const BUDGET = 16 * 1024 * 1024
const MAX_KEYS = 30000
const MAX_PATTERNS = 1536
const CACHE_SIZE = 4096
const MAX_LEN = 1600
var code = "de"
var notes = []
var _names = {"de":"Deutsch"}
var _entries = {}
var _strings = {}
var _templates = {}
var _cache = {}
var _used = 0
var _bytes = 0
var _patterns = 0
var _codes = RegEx.create_from_string("^[a-z]{2,3}(-[a-z0-9]{2,8}){0,2}$")
var _space = RegEx.create_from_string("[ \\t]{2,}")
var _marker = RegEx.create_from_string("\\{([0-5])\\}")
var _controls = RegEx.create_from_string("[\\x00-\\x1f\\x7f-\\x9f\\x{202a}-\\x{202e}\\x{2066}-\\x{2069}]")
func _base():
	var base = OS.get_executable_path().get_base_dir()
	if OS.has_feature("editor"):
		var project = ProjectSettings.globalize_path("res://")
		base = project.path_join("..").simplify_path() if project.is_absolute_path() else DirAccess.open(".").get_current_dir()
	return base.path_join("Sprachen")

func setup(folders=null):
	_names = {"de":"Deutsch"}
	_entries.clear()
	_used = 0
	_bytes = 0
	_patterns = 0
	notes.clear()
	if folders == null:
		folders = [_base(), ProjectSettings.globalize_path("user://Sprachen")]
	for folder in folders:
		_scan(folder)
	var selected = "de"
	if FileAccess.file_exists(PREF):
		var f = FileAccess.open(PREF, FileAccess.READ)
		if f and f.get_length() < 48:
			selected = f.get_as_text().strip_edges()
	select(selected if selected in _names else "de", false)

func _warn(file, reason):
	if notes.size() < 50:notes.append(file.left(96) + " · " + reason)

func _scan(folder):
	var dir = DirAccess.open(folder)
	if dir == null:return
	var files = dir.get_files()
	files.sort()
	var count = 0
	for file in files:
		if file.get_extension().to_lower() != "json":continue
		count += 1
		if count > 128:
			_warn(file,"Zu viele Sprachdateien")
			break
		if dir.is_link(file):
			_warn(file,"Dateiverweis")
			continue
		var f = FileAccess.open(folder.path_join(file), FileAccess.READ)
		if f == null or f.get_length() > FILE_LIMIT or f.get_length() + _bytes > BUDGET:
			_warn(file,"Dateigröße oder Lesefehler")
			continue
		_bytes += f.get_length()
		var parser = JSON.new()
		if parser.parse(f.get_as_text().trim_prefix(String.chr(65279))) != OK:
			_warn(file,"JSON · %d" % parser.get_error_line())
			continue
		_load(file, parser.data)

func _valid(value, limit=MAX_LEN):
	return value is String and value.length() <= limit and value.strip_edges() != "" and _controls.search(value) == null

func _key(value:String)->String:
	var s = value.strip_edges()
	return _space.sub(s, " ", true) if "  " in s or "\t" in s else s

# Split both sides once. Pattern fragments are literal text, never user-supplied regex.
func _parts(s):
	var chunks = []
	var last = 0
	var ids = []
	for m in _marker.search_all(s):
		var id = int(m.get_string(1))
		if id in ids:return []
		ids.append(id)
		chunks.append(s.substr(last, m.get_start()-last))
		chunks.append(id)
		last = m.get_end()
	chunks.append(s.substr(last))
	for x in chunks:
		if x is String and ("{" in x or "}" in x):return []
	ids.sort()
	if ids != range(ids.size()):return []
	return [ids.size(),chunks]

func _load(file,data):
	if not data is Dictionary or not data.get("format") is String or data.format != FORMAT or not _valid(data.get("code"), 21) or _codes.search(data.code) == null or data.code == "de" or not _valid(data.get("name"), 32) or not data.get("strings") is Dictionary:
		_warn(file, "Ungültiger Sprachkopf")
		return
	if data.code in _names and _names[data.code] != data.name:
		_warn(file,"Abweichender Sprachname")
		return
	var good = {}
	var bad = 0
	for key in data.strings:
		if _used >= MAX_KEYS:
			_warn(file, "Wörterbuch voll")
			break
		var value = data.strings[key]
		if value is String and value == "":continue
		if not _valid(key) or not _valid(value):
			bad += 1
			continue
		var k = _key(key)
		var v = value.strip_edges()
		if "{" in k or "}" in k or "{" in v or "}" in v:
			var a = _parts(k)
			var b = _parts(v)
			if not a or not b or a[0] != b[0] or _patterns >= MAX_PATTERNS or k.length() <= a[0]*3 or "}{" in k:
				bad += 1
				continue
			good[k] = [a[1],b[1]]
			_patterns += 1
		else:
			good[k] = v
		_used += 1
	if bad:_warn(file, "%d ungültige Zeilen" % bad)
	if good.is_empty():return
	_names[data.code] = data.name
	if not data.code in _entries:_entries[data.code] = {}
	_entries[data.code].merge(good, true)

func locales():
	return _names.keys()
func label(which=""):
	return _names.get(code if which == "" else which, "Deutsch")
func cycle():
	var codes = locales()
	return select(codes[(codes.find(code)+1)%codes.size()])
func select(which,remember=true):
	if not which in _names:return false
	code = which
	_cache.clear()
	_strings.clear()
	_templates.clear()
	for k in _entries.get(code,{}):
		var value = _entries[code][k]
		if value is String:
			_strings[k] = value
		else:
			var stem:String = value[0][0]
			var bucket = stem.left(2) if stem.length() >= 2 else stem
			if not bucket in _templates:_templates[bucket] = []
			_templates[bucket].append(value)
	for list in _templates.values():
		list.sort_custom(func(a,b):return a[0][0].length()+a[0][-1].length() > b[0][0].length()+b[0][-1].length())
	if remember:
		var file = FileAccess.open(PREF, FileAccess.WRITE)
		if file == null:
			_warn(PREF,"Speichern fehlgeschlagen")
			return false
		file.store_string(code)
		file.close()
	return true

func _fill(s:String, rule:Array) -> String:
	var a = rule[0]
	if not s.begins_with(a[0]) or not s.ends_with(a[-1]):return ""
	var values = []
	values.resize(a.size()/2)
	var start = a[0].length()
	for i in range(1, a.size(), 2):
		var end = s.length()-a[-1].length() if i == a.size()-2 else s.find(a[i+1],start)
		if end <= start:return ""
		var field = s.substr(start,end-start)
		values[a[i]] = _strings.get(field,field)
		start = end+a[i+1].length()
	var result = ""
	for chunk in rule[1]:
		result += values[chunk] if chunk is int else chunk
	return result

func _segment(s:String, depth:int) -> String:
	var k = _key(s)
	if k in _strings:return _strings[k]
	if k.length() < 2:return s
	# Split composed HUD columns first, unless a translator supplied an exact sentence.
	if depth < 3:
		for sep in [" · "," / "," | ","  "," – ","\n"]:
			if sep not in s:continue
			var chunks = s.split(sep)
			if chunks.size()>40:continue
			var changed = false
			for i in chunks.size():
				var part = chunks[i].strip_edges()
				var translated = _segment(part, depth+1)
				if translated != part and part != "":
					chunks[i] = chunks[i].replace(part, translated)
					changed = true
			if changed:return sep.join(chunks)
	for prefix in [k.left(2),k.left(1),""]:
		if not prefix in _templates:continue
		for rule in _templates[prefix]:
			var result = _fill(k,rule)
			if result != "":return result
	if k.ends_with("!") or k.ends_with(".") or k.ends_with(":") or k.ends_with("?"):
		var root = k.left(-1)
		if root in _strings:return _strings[root]+k.right(1)
	if k == k.to_upper() and k.capitalize() in _strings:return _strings[k.capitalize()].to_upper()
	return s

func line(source:String) -> String:
	if code=="de" or source.is_empty() or source.length()>MAX_LEN:return source
	if source in _cache:return _cache[source]
	if source in _strings:return _strings[source]
	if source.is_valid_float():return source
	var translated = _segment(source,0)
	if _cache.size() >= CACHE_SIZE:_cache.clear()
	_cache[source] = translated
	return translated
