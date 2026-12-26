extends RefCounted
## Future, opt-in 01 hook. One operation = move one existing unique ID from
## one holder to another. No clone, leave-behind, nested bag or local inventory.
const GATES = {
	"stand": "home", "workshop": "home", "companion": "companion",
	"summon": "companion", "heir": "heirloom", "pocket": "pockets", "depot": "depot"
}
const STORAGE_SLOTS = ["pack", "pouch", "quiver", "belt"]
const Fx = preload("res://forge810/effects.gd")

static func _blocked(note: String) -> Dictionary:
	return {"ok": false, "errors": [note]}

static func _holder(context: Dictionary, holder_id: String) -> Dictionary:
	var holders = context.get("holders")
	if not holders is Dictionary or not holders.get(holder_id) is Dictionary:
		return {}
	var holder = holders[holder_id]
	if not Fx._flag(holder, "granted") or not Fx._flag(holder, "root"):
		return {}
	var kind := Fx._text(holder, "kind")
	if kind not in GATES or not Fx._enabled(context, GATES[kind]):
		return {}
	return holder

static func can_use_workshop(holder_id: String, context: Dictionary) -> bool:
	var holder := _holder(context, holder_id)
	return not holder_id.is_empty() and holder.get("kind") == "workshop" and Fx._flag(holder, "nearby") and Fx._flag(holder, "active")

## Valid snapshots are prepared centrally from 01's real holder index:
## {holders:{id:{kind, root, granted, active, free, accepts, ...}}}.
## The observed source, holder revision and unique ID become preconditions.
static func plan_move(row: Dictionary, destination: String, context: Dictionary) -> Dictionary:
	var iid := Fx._text(row, "instance_id")
	var key := Fx._text(row, "key")
	var slot := Fx._text(row, "slot")
	var source := Fx._text(row, "holder")
	var rev = context.get("holder_revision")
	if iid.is_empty() or key.is_empty() or slot.is_empty() or source.is_empty() or destination.is_empty() or destination == source:
		return _blocked("Exemplar oder Übergabeziel unklar.")
	if not rev is int or rev < 0 or not Fx._flag(row, "unique") or not Fx._flag(row, "movable"):
		return _blocked("Besitz muss vor der Übergabe geprüft werden.")
	var reclaim := destination == "hero"
	if not reclaim and source != "hero":
		return _blocked("Zuerst das Original zurückholen.")
	var info := _holder(context, source if reclaim else destination)
	var kind := Fx._text(info, "kind")
	if kind.is_empty() or kind == "workshop" or (reclaim and kind == "heir"):
		return _blocked("Dieser Übergabeweg ist gesperrt.")
	var proposal := {"ok": true, "errors": [], "action": "move", "key": key,
		"instance_id": iid, "from": source, "to": destination, "expected_revision": rev}
	if reclaim:
		# A despawned summon may already be inactive. Use the reserved route.
		if not Fx._flag(row, "return_reserved") and not Fx._flag(context, "hero_space"):
			return _blocked("Kein Platz für die Rückgabe.")
		return proposal
	if not Fx._flag(info, "active") or not info.get("free") is int or info.free <= 0 or not info.get("accepts") is Array or slot not in info.accepts:
		return _blocked("Kein freier passender Platz am Ziel.")
	for flag in ["archived", "locked", "protected", "lent", "bound", "irreplaceable", "worn", "cosmetic", "occupied"]:
		if row.has(flag) and (not row[flag] is bool or row[flag]):
			return _blocked("Löse zuerst Schutz, Bindung oder Belegung.")
	if kind == "pocket":
		var host := Fx._text(info, "host_instance")
		if host.is_empty() or host == iid or slot in STORAGE_SLOTS or not row.get("container") is bool or row.container:
			return _blocked("Geheimfächer nehmen keine Behälter auf.")
		proposal.host_instance = host
	if kind in ["companion", "summon"]:
		if not Fx._flag(info, "can_reserve_return"):
			return _blocked("Für Leihgaben ist ein freier Rückgabeplatz nötig.")
		proposal.reserve_return = true
	if kind == "heir":
		if not Fx._flag(row, "heirloom") or not Fx._flag(info, "succession_confirmed"):
			return _blocked("Vermächtnis oder Nachfolge fehlt.")
		proposal.transfer_owner = true
	return proposal
