extends RefCounted
## Pure proposals. Only 01 may change HP, inventory, saves or summons.
## Read-only snapshots are prepared by 01, never loaded from a user package.
const Diet = preload("res://ecology/diet.gd")
const ROSE_SLOTS = [
	"weapon", "head", "necklace", "shoulder", "shirt", "armor",
	"gloves", "belt", "legs", "boots", "cloak", "pack"
]
const GUARD_KEY = "forge810.rose.guard"
const BANNER_KEY = "forge810.rose.heerbann"
const RELIC_ARMOR = ["armor", "head", "shoulder", "gloves", "legs", "boots", "cloak"]

static func _flag(source: Dictionary, key: String) -> bool:
	return source.get(key) is bool and source[key]

static func _enabled(context: Dictionary, key: String) -> bool:
	var features = context.get("features")
	return features is Dictionary and _flag(features, key)

static func _text(source: Dictionary, key: String) -> String:
	var s = source.get(key)
	if s is String and s.length() <= 160 and s.strip_edges() == s and s.strip_escapes() == s:
		return s
	return ""

static func _active(row: Dictionary, context: Dictionary) -> bool:
	var hp = row.get("hp")
	if not hp is int or hp <= 0 or hp > 100 or not _flag(row, "worn"):
		return false
	if _text(row, "instance_id").is_empty() or _text(row, "key").is_empty():
		return false
	if row.get("owner", "hero") != context.get("hero", "hero") or row.get("location", "bag") != "bag":
		return false
	for field in ["archived", "conflict", "cosmetic", "lent", "locked", "preview", "stand"]:
		if row.has(field) and (not row[field] is bool or row[field]):
			return false
	return not row.has("unlocked") or _flag(row, "unlocked")

## For custom pieces the icon is the index of the actual source blueprint.
## A borrowed appearance is deliberately never read here.
static func _pattern(row: Dictionary, context: Dictionary) -> String:
	var key := _text(row, "key")
	var base := key.get_slice("@", 0)
	if row.has("base_key") and not _text(row, "base_key").is_empty():
		base = _text(row, "base_key").get_slice("@", 0)
	var ar = context.get("arsenal")
	if ar == null:
		return base
	var item_id = ar.lookup.get(key, ar.lookup.get("user/" + key, -1))
	if item_id < ar.start or (key in ar.lookup and "user/" + key in ar.lookup):
		return ""
	var item = ar.get_item(item_id)
	if item.slot != row.get("slot") or item.get("archived", false) or item.get("conflict", false):
		return ""
	if item.has("archived"):
		return ar.get_item(ar.start + item.icon).key
	return key.get_slice("@", 0)

## Desired state, not deltas to stack. The coordinator reconciles guard_key
## with guard_count (0 or 1) and grants the active skill once, never auto-casts it.
static func rose_set(rows: Array, context: Dictionary) -> Dictionary:
	var slots: Array = []
	var patterns := {}
	var identities := {}
	var rose = context.get("rose")
	if _enabled(context, "black_rose") and rose is int and rose == 1 and _flag(context, "rose_academy"):
		for row in rows:
			if not row is Dictionary or not _flag(row, "black_rose") or not _flag(row, "unlocked") or not _active(row, context):
				continue
			var slot := _text(row, "slot")
			if slot not in ROSE_SLOTS or slot in slots or row.instance_id in identities:
				continue
			var base := _pattern(row, context)
			if base.is_empty() or patterns.has(base):
				continue
			identities[row.instance_id] = true
			patterns[base] = true
			slots.append(slot)
	var n := slots.size()
	return {
		"count": n, "slots": slots,
		"stats": {"mana": 30 if n >= 2 else 0, "life": 50 if n >= 4 else 0,
			"summon_pct": 10 if n >= 6 else 0, "mana_regen_pct": 5 if n >= 8 else 0},
		"petals": n >= 8, "guard_key": GUARD_KEY, "guard_count": 1 if n >= 10 else 0,
		"heerbann": n >= 12, "ability_key": BANNER_KEY
	}

## These gates intentionally default to off. A relic name is a server-side trait
## selected by the main game, not a gear ID, drop, material label or skin.
static func equipment_effects(row: Dictionary, context: Dictionary) -> Dictionary:
	var active := _active(row, context) and not _pattern(row, context).is_empty()
	var result := {"active": active, "stats": {}, "specials": {}}
	if not active or not _flag(row, "unlocked"):
		return result
	var slot := _text(row, "slot")
	var relic := _text(row, "relic")
	if _enabled(context, "monster"):
		match relic:
			"slime":
				if slot == "armor" and row.hp < 100:
					result.specials.self_repair = {"points": 1, "seconds": 60, "out_of_combat": true}
			"frostwolf":
				if slot in RELIC_ARMOR:
					result.stats.cold_resist_pct = 12
			"vampire":
				if slot == "ring":
					result.specials.life_steal_pct = 3
			"dragon":
				if slot in RELIC_ARMOR:
					result.stats.fire_resist_pct = 12
					result.stats.intimidation_pct = 5
			"skeleton":
				if slot in RELIC_ARMOR:
					result.specials.skeleton_piece = true
	if _enabled(context, "phoenix") and relic == "phoenix" and slot == "necklace":
		result.specials.phoenix = true
	if _enabled(context, "curses"):
		match _text(row, "curse"):
			"blood_price":
				result.stats.attack = 4
				result.stats.life = -12
			"glass":
				result.stats.magic = 6
				result.stats.guard = -4
	return result

## Use this summary for whole-loadout bonuses instead of summing per-item
## effects. Duplicated curses, life steal and resistances cannot stack.
static func special_set(rows: Array, context: Dictionary) -> Dictionary:
	var result := {"stats": {}, "specials": {}, "skeleton_count": 0}
	var slots := {}
	var seen := {}
	var patterns := {}
	for row in rows:
		if not row is Dictionary or not _active(row, context) or row.instance_id in seen:
			continue
		var base := _pattern(row, context)
		if base.is_empty():
			continue
		var effect := equipment_effects(row, context)
		if effect.specials.has("skeleton_piece") and not patterns.has(base):
			patterns[base] = true
			slots[row.slot] = true
		seen[row.instance_id] = true
		result.stats.merge(effect.stats)
		result.specials.merge(effect.specials)
	result.specials.erase("skeleton_piece")
	result.skeleton_count = slots.size()
	if result.skeleton_count >= 3:
		result.stats.undead_summon_pct = 10
	return result

static func _deny(message: String) -> Dictionary:
	return {"ok": false, "errors": [message]}

## Only a confirmed killing blow can consume a charge. An accepted plan must
## update the save-wide day and restore health atomically in 01.
static func plan_rescue(event: Dictionary, rows: Array, context: Dictionary, last_day: int) -> Dictionary:
	if not _enabled(context, "phoenix") or not _flag(event, "confirmed") or not _flag(event, "fatal"):
		return _deny("Keine bestätigte tödliche Verletzung.")
	if event.get("target") != "hero" or _text(event, "hit_id").is_empty() or _sandboxed(event):
		return _deny("Keine gültige Rettung des Helden.")
	var day = event.get("day")
	if not day is int or day < 1 or day <= last_day or day != context.get("day", day):
		return _deny("Heute ist keine weitere Phönixrettung möglich.")
	for row in rows:
		if not row is Dictionary or not equipment_effects(row, context).specials.has("phoenix"):
			continue
		return {"ok": true, "errors": [], "action": "phoenix", "instance_id": row.instance_id,
			"hit_id": event.hit_id, "expected_day": last_day, "day": day, "restore_pct": 25}
	return _deny("Kein einsatzbereites Phönixamulett angelegt.")

static func _sandboxed(event: Dictionary) -> bool:
	for flag in ["test", "test_feeding", "preview", "training", "settled", "wildlife_kill", "cancelled"]:
		if event.has(flag) and (not event[flag] is bool or event[flag]):
			return true
	return false

## Return only real applications from the existing profiles, one per class.
## Profile count is bounded and independent of the number of gear variants.
static func _applications(ar, mat: String) -> Array:
	var uses: Array = []
	for profile in ar.plans.profiles:
		var recipe = ar.plans.profiles[profile].get(mat)
		if recipe is Dictionary:
			uses.append({"profile": profile, "part": recipe.part, "units": int(recipe.units)})
	return uses

## A material fact and one optional bonus roll for the central reward receipt.
## No stock change, RNG draw, duplicate natural award, spawn or quest progress.
static func on_defeat(event: Dictionary, context: Dictionary) -> Dictionary:
	var receipt := _text(event, "encounter_id")
	var base := _text(event, "base")
	var form := _text(event, "form")
	var out := {"ok": false, "errors": [], "encounter_id": receipt, "base": base,
		"material": "", "uses": [], "bonus": {}, "ingredient": {}}
	var completed = context.get("settled_encounters", {})
	if receipt.is_empty() or _text(event, "individual_id").is_empty() or not completed is Dictionary or completed.has(receipt):
		out.errors.append("Begegnung fehlt oder ist bereits abgerechnet.")
		return out
	if not _flag(event, "confirmed") or not _flag(event, "credited") or _sandboxed(event) or event.get("cause") != "player":
		out.errors.append("Kein anrechenbarer Spielersieg.")
		return out
	if event.has("form") and form != event.form:
		out.errors.append("Ungültige Unterart.")
		return out
	if not form.is_empty() and form != base and (Diet.base(form) != base or Diet.profile(form) not in Diet.profiles(base)):
		out.errors.append("Die Unterart gehört nicht zu dieser Grundart.")
		return out
	var ar = context.get("arsenal")
	if ar == null or base.is_empty() or not ar.sources.has(base) or not ar.materials_by_key.has(ar.sources[base]):
		out.errors.append("Keine bestätigte Werkstoffquelle.")
		return out
	var mat: String = ar.sources[base]
	var tier := int(ar.materials_by_key[mat].tier)
	out.ok = true
	out.individual_id = _text(event, "individual_id")
	out.form = form
	out.material = mat
	out.uses = _applications(ar, mat)
	# 01 supplies the active profession and its authorized extra chance.
	# There is one extra roll at most and never on an unusual material.
	var chance = context.get("profession_pct", 0)
	if _enabled(context, "profession") and tier in [0, 1] and chance is int and chance > 0 and not out.uses.is_empty():
		out.bonus = {"material": mat, "units": 1, "chance_pct": mini(chance, 20)}
	# No form ingredients are unlocked in the default configuration.
	var table = context.get("form_yields", {})
	if _enabled(context, "form_yields") and not form.is_empty() and form != base and table is Dictionary:
		var ingredient := _text(table, form)
		if not ingredient.is_empty() and ingredient != mat and ar.materials_by_key.has(ingredient):
			out.ingredient = {"material": ingredient, "units": 1}
	return out

## Reference checker for planned handoffs only. 01 remains responsible for
## Packs87.link_rewards. Keys with @ or / cannot occur in heimweg.pack/1.
static func verified_drop(key: String, context: Dictionary) -> bool:
	var ar = context.get("arsenal")
	var packs = context.get("packs")
	if ar == null or packs == null or not packs.valid_id(key) or ar.materials_by_key.has(key):
		return false
	var id = ar.lookup.get(key, ar.lookup.get("user/" + key, -1))
	if id < ar.start or (key in ar.lookup and "user/" + key in ar.lookup):
		return false
	var row = ar.get_item(id)
	return not row.is_empty() and not row.has("legacy") and not row.get("archived", false) and not row.get("conflict", false)
