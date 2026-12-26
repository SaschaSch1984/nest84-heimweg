extends RefCounted
## Only the forge-specific metadata is serialized. All other fields belong to 01.
## A record exists only for a modified item; old inventory entries cost no extra space.
const MAX_BYTES=1048576
const MAX_RECORDS=4096
const MAX_REV=999999999
const ROOT_FIELDS=["v","rev","instances","phoenix_day"]
const FIELDS=["id","name","mark","skin","quality","parts","paid","heirloom"]

static func empty():
	return {"v":1,"rev":0,"instances":{},"phoenix_day":-1}

static func valid_text(s,n):
	if not s is String or s.length()>n or s.strip_edges()!=s:return false
	for i in s.length():
		var c=s.unicode_at(i)
		if c<32 or (c>=127 and c<=159) or c in [0x2028,0x2029,0x200b,0xfeff] or (c>=0x202a and c<=0x202e) or (c>=0x2066 and c<=0x2069):return false
	return true

static func valid_key(key):
	if not valid_text(key,136) or key.is_empty():return false
	for i in key.length():
		var c=key.unicode_at(i)
		if (c<97 or c>122) and (c<48 or c>57) and not c in [46,45,95,64]:return false
	return true

static func default_entry(key,d,recipes,ar):
	return {"id":"alt/"+key,"name":"","mark":"","skin":"","quality":0,"parts":recipes.fixed(ar,d),"paid":{},"heirloom":false}

static func _range(n,lo,hi):
	return n is int and n>=lo and n<=hi

static func _fields(row,names):
	if not row is Dictionary or row.size()!=names.size():return false
	for name in names:
		if name not in row:return false
	return true

static func validate(saved,service):
	# Deliberately validate primitive leaves before any recursive copy or serialization.
	if not _fields(saved,ROOT_FIELDS) or not _range(saved.v,1,1):
		return "Unbekanntes Schmiedeschema. Originaldaten beibehalten."
	if not _range(saved.rev,0,MAX_REV) or not _range(saved.phoenix_day,-1,2147483647):
		return "Ungültiger Stand der Schmiede."
	if not saved.instances is Dictionary or saved.instances.size()>MAX_RECORDS:return "Zu viele Schmiedestücke."
	var ids={}
	for key in saved.instances:
		var r=saved.instances[key]
		if not valid_key(key) or not _fields(r,FIELDS):return "Unbekannte Exemplardaten."
		if not valid_text(r.id,150) or r.id in ids:return "Doppelte oder ungültige Exemplar-ID."
		ids[r.id]=true
		if r.id!="alt/"+key:
			var serial=r.id.trim_prefix("esse/")
			if not serial.is_valid_int() or serial.length()>9 or serial.to_int()<1 or serial.to_int()>saved.rev or "esse/"+str(serial.to_int())!=r.id:
				return "Exemplar-ID liegt außerhalb der Schmiedefolge."
		if not valid_text(r.name,32) or not valid_text(r.mark,12) or not valid_text(r.skin,136) or not r.heirloom is bool:
			return "Name, Zeichen oder Erbstückstatus ungültig."
		if not _range(r.quality,0,4) or not r.parts is Dictionary or not r.paid is Dictionary or r.paid.size()>6:return "Ungültige Qualität oder Bauteile."
		var d=service.describe(key)
		if d.is_empty():return "Unbekannter Ausrüstungsschlüssel. Ursprünglichen Stand erhalten."
		if not r.skin.is_empty():
			if not valid_key(r.skin):return "Ungültige Erscheinung."
			var other=service.describe(r.skin)
			if other.is_empty() or other.kind!=d.kind or other.slot!=d.slot:return "Unpassende Erscheinung."
		var problem=service.rules.validate_parts(service.context.arsenal,d,r.parts)
		if problem!="":return problem
		var table=service.rules.table(service.context.arsenal,d)
		for z in r.paid:
			if not z is String or z not in r.parts or not _range(r.paid[z],1,table[z][r.parts[z]].units):
				return "Ungültiger Materialnachweis."
	if var_to_bytes(saved).size()>MAX_BYTES:return "Speicherbudget für Schmiededaten erschöpft."
	return ""
