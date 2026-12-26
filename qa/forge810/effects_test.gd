extends SceneTree
# Isolated snapshots and the real 0.8.9 inventory catalogue. No profile writes.
const FX = preload("res://forge810/effects.gd")
const Move = preload("res://forge810/effects_handoff.gd")
const Gear = preload("res://gear.gd")
const Packs = preload("res://packs87.gd")
const Diet = preload("res://ecology/diet.gd")
var passed := 0
var failed := 0
var gear
var c := {}
var rows: Array = []

func check(ok, label):
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ", label)

func changed(source: Dictionary, mods: Dictionary) -> Dictionary:
	var next := source.duplicate()
	next.merge(mods, true)
	return next

func row(key: String) -> Dictionary:
	var ar = gear.arsenal
	var d = ar.get_item(ar.lookup.get(key, ar.lookup.get("user/" + key, -1)))
	return {"key": key, "instance_id": "id." + key, "worn": true, "hp": 100,
		"slot": d.slot, "base_key": key.get_slice("@", 0), "unlocked": true, "black_rose": true}

func sets():
	for key in ["hw1_sword_0_0", "hw1_head_0_1", "hw1_necklace_0_0", "hw1_shoulder_0_1",
		"hw1_shirt_0_0", "hw1_armor_0_1", "hw1_gloves_0_1", "hw1_belt_0_0",
		"hw1_legs_0_1", "hw1_boots_0_1", "hw1_cloak_0_1", "hw1_pack_0_0"]:
		rows.append(row(key))
	var old := rows.duplicate(true)
	for count in range(13):
		var selected := rows.slice(0, count)
		var out := FX.rose_set(selected, c)
		check(out.count == count and out.slots == FX.ROSE_SLOTS.slice(0, count), "slots " + str(count))
		check(out.stats.mana == (30 if count >= 2 else 0), "mana")
		check(out.stats.life == (50 if count >= 4 else 0), "life")
		check(out.stats.summon_pct == (10 if count >= 6 else 0), "summon")
		check(out.stats.mana_regen_pct == (5 if count >= 8 else 0) and out.petals == (count >= 8), "regen")
		check(out.guard_count == int(count >= 10) and out.guard_key == FX.GUARD_KEY, "bodyguard")
		check(out.heerbann == (count == 12) and out.ability_key == FX.BANNER_KEY, "Heerbann")
		check(out == FX.rose_set(selected + selected, c), "repeatable")
	for off in [{"features": {}}, {"rose": 0}, {"rose": -1}, {"rose_academy": false}]:
		check(FX.rose_set(rows, changed(c, off)).count == 0, "Rose access")
	for bad in [{"hp": 0}, {"hp": -1}, {"hp": "1"}, {"worn": false}, {"locked": true}, {"lent": true},
		{"location": "vault"}, {"owner": "companion"}, {"stand": true},
		{"archived": true}, {"preview": true}, {"cosmetic": true}, {"unlocked": false}, {"black_rose": false},
		{"slot": "ring"}, {"key": "hw1_sword_0_0@gibtesnicht"}, {"instance_id": rows[1].instance_id}]:
		check(FX.rose_set([changed(rows[0], bad)] + rows.slice(1), c).count == 11, "reject " + str(bad))
	var copy := rows.duplicate(true)
	copy[2].key = "hw1_sword_0_0@mithril"
	copy[2].base_key = "hw1_sword_0_0"
	check(FX.rose_set(copy, changed(c, {"arsenal": null})).count == 11, "one pattern once")
	check(FX.rose_set(rows + [row("hw1_sword_0_0@mithril")], c).count == 12, "one slot once")
	var old_set := row("hw1_armor_0_1")
	old_set.erase("black_rose")
	old_set.house = "Rosenhof"
	old_set.skin = rows[1].key
	check(FX.rose_set([old_set], c).count == 0, "neither house nor skin activates set")
	check(rows == old, "immutable loadout")

func relics():
	var test := [changed(rows[1], {"relic": "skeleton"}), changed(rows[3], {"relic": "skeleton"}),
		changed(rows[6], {"relic": "skeleton"}), changed(rows[5], {"hp": 60, "relic": "slime"}),
		changed(rows[8], {"relic": "dragon", "curse": "glass"}), changed(rows[9], {"relic": "frostwolf"}),
		changed(row("hw1_ring_0_1"), {"relic": "vampire", "curse": "blood_price"})]
	var effect := FX.special_set(test + test, c)
	check(effect.stats == {"undead_summon_pct": 10, "cold_resist_pct": 12, "fire_resist_pct": 12,
		"intimidation_pct": 5, "attack": 4, "life": -12, "magic": 6, "guard": -4}, "special stats")
	check(effect.specials.self_repair.out_of_combat and effect.specials.life_steal_pct == 3, "slime/vampire")
	check(not FX.special_set(test.slice(0, 2), c).stats.has("undead_summon_pct"), "skeleton threshold")
	check(FX.special_set(test, {}).stats.is_empty(), "disabled")
	check(not FX.equipment_effects(changed(test[3], {"hp": 100}), c).specials.has("self_repair"), "no over-repair")
	check(FX.equipment_effects(changed(test[6], {"hp": 0}), c).stats.is_empty(), "broken")
	check(FX.equipment_effects(changed(rows[0], {"relic": "vampire"}), c).specials.is_empty(), "slot")
	var amulet := changed(rows[2], {"relic": "phoenix"})
	var hit := {"hit_id": "hit.15", "day": 7, "target": "hero", "confirmed": true, "fatal": true}
	var save := {"v": 1, "phoenix_day": -1}
	var plan := FX.plan_rescue(hit, [amulet], c, save.phoenix_day)
	check(plan.ok and plan.restore_pct == 25 and plan.expected_day == -1 and save.phoenix_day == -1, "phoenix plan only")
	save.phoenix_day = plan.day
	var restored = bytes_to_var(var_to_bytes(save))
	var swapped := changed(amulet, {"instance_id": "another"})
	check(not FX.plan_rescue(hit, [swapped], c, restored.phoenix_day).ok, "re-equip and reload")
	check(FX.plan_rescue(changed(hit, {"day": 8}), [swapped], c, restored.phoenix_day).ok, "next day")
	for no in [{"test": true}, {"hit_id": ""}, {"confirmed": false}, {"fatal": false}, {"target": "theo"}, {"day": 0}, {"settled": true}]:
		check(not FX.plan_rescue(changed(hit, no), [amulet], c, -1).ok, "no rescue " + str(no))
	for no in [{"worn": false}, {"hp": 0}, {"cosmetic": true}, {"relic": "dragon"}, {"unlocked": false}]:
		check(not FX.plan_rescue(hit, [changed(amulet, no)], c, -1).ok, "amulet checks")
	check(not FX.plan_rescue(hit, [amulet], {}, -1).ok, "phoenix gated")

func loot():
	var kill := {"encounter_id": "field.4.watch.2", "individual_id": "specimen.5",
		"confirmed": true, "credited": true, "cause": "player", "base": "hw001", "form": "hw001/iron"}
	var out := FX.on_defeat(kill, c)
	check(out.ok and out.material == "quartz" and out.ingredient.is_empty() and not out.uses.is_empty(), "iron slime")
	check(out.bonus == {"material": "quartz", "units": 1, "chance_pct": 20}, "20% cap")
	check(out == FX.on_defeat(kill, c), "stable receipt")
	var temp := changed(c, {"form_yields": {kill.form: "ruby"}})
	check(FX.on_defeat(kill, temp).ingredient.is_empty(), "gated ingredient")
	temp.features = {"form_yields": true}
	check(FX.on_defeat(kill, temp).ingredient == {"material": "ruby", "units": 1}, "test table only")
	for invalid in ["quartz", "unknown", "hw1_sword_0_0"]:
		temp.form_yields[kill.form] = invalid
		check(FX.on_defeat(kill, temp).ingredient.is_empty(), "invalid ingredient")
	check(FX.on_defeat(kill, changed(c, {"profession_pct": 7})).bonus.chance_pct == 7, "7%")
	check(FX.on_defeat(kill, changed(c, {"features": {}})).bonus.is_empty(), "no specialty")
	check(not FX.on_defeat(kill, changed(c, {"settled_encounters": {kill.encounter_id: true}})).ok, "same receipt")
	for flag in [{"cause": "wildlife"}, {"cause": "environment"}, {"wildlife_kill": true}, {"test_feeding": true}, {"confirmed": false},
		{"credited": false}, {"individual_id": ""}, {"settled": true}, {"encounter_id": ""}, {"base": "hw002"}, {"form": "hw001/unknown"}]:
		var deny := FX.on_defeat(changed(kill, flag), c)
		check(not deny.ok and deny.material.is_empty() and deny.bonus.is_empty() and deny.ingredient.is_empty(), "no loot " + str(flag))
	var ar = c.arsenal
	var n := 0
	for base in ar.sources:
		var natural: String = ar.sources[base]
		var tier := int(ar.materials_by_key[natural].tier)
		var forms := [base]
		for branch in Diet.profiles(base):
			forms.append(Diet.full(base, branch))
			n += 1
		for form in forms:
			var candidate := FX.on_defeat(changed(kill, {"base": base, "form": form}), c)
			check(candidate.ok and candidate.material == natural, "base " + form)
			check(candidate.bonus.is_empty() == (tier > 1), "ordinary only " + form)
			check(not candidate.uses.is_empty() and candidate.ingredient.is_empty(), "valid uses only " + form)
			for use in candidate.uses:
				check(ar.plans.profiles[use.profile][natural].part == use.part and use.units > 0, "use")
	check(n == 448, "all subspecies")
	check(FX.verified_drop("hw1_sword_0_0", c), "known key")
	for key in ["hw001", "hw001/iron", "iron", "quartz", "hw1_sword_0_0@mithril", "hw2_legacy_0", "unknown", "user/mondhain.winterzahn"]:
		check(not FX.verified_drop(key, c), "drop refused " + key)
	var packs = c.packs
	packs.read("mondhain.json", JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../Pakete/mondhain.json"))))
	ar.read_packs(packs)
	var prior := {}
	ar.custom.restore(ar, prior)
	for present in [true, false, true]:
		ar.read_packs(packs if present else Packs.new())
		ar.custom.restore(ar, prior)
		check(FX.verified_drop("mondhain.winterzahn", c) == present, "Mondhain drop")
		check(FX.rose_set([row("mondhain.harzwams")], c).count == int(present), "external key")
		check(FX.rose_set([row("mondhain.harzwams"), rows[5]], c).count == 1, "duplicate pack template")
	print("Quellen ", ar.sources.size(), " · Unterarten ", n)

func locations():
	var item := changed(rows[0], {"holder": "hero", "unique": true, "movable": true,
		"worn": false, "container": false, "heirloom": true})
	var dest := {"granted": true, "active": true, "free": 1, "root": true, "accepts": ["weapon"],
		"host_instance": rows[11].instance_id, "succession_confirmed": true, "can_reserve_return": true}
	var world := {"features": {"pockets": true, "home": true, "depot": true, "companion": true, "heirloom": true},
		"holders": {}, "holder_revision": 9}
	for kind in ["stand", "pocket", "companion", "summon", "heir", "depot"]:
		world.holders["destination"] = changed(dest, {"kind": kind})
		var plan := Move.plan_move(item, "destination", world)
		check(plan.ok and plan.instance_id == item.instance_id and item.holder == "hero", "preserve " + kind)
		check(not Move.plan_move(changed(item, {"worn": true}), "destination", world).ok, "worn")
		check(not Move.plan_move(changed(item, {"holder": "vault"}), "destination", world).ok, "no chain")
		check(not Move.plan_move(item, "destination", changed(world, {"features": {}})).ok, "feature disabled")
		if kind == "pocket":
			check(not Move.plan_move(changed(item, {"container": true}), "destination", world).ok, "non recursive")
			world.holders.destination.host_instance = item.instance_id
			check(not Move.plan_move(item, "destination", world).ok, "self pocket")
		if kind in ["companion", "summon"]:
			check(plan.reserve_return, "reservation")
			world.holders.destination.active = false
			var loan := changed(item, {"holder": "destination", "return_reserved": true, "lent": true})
			check(Move.plan_move(loan, "hero", world).ok, "return after despawn")
		if kind == "heir":
			check(plan.transfer_owner and not Move.plan_move(changed(item, {"heirloom": false}), "destination", world).ok, "heirloom")
	world.holders["home"] = changed(dest, {"kind": "workshop", "nearby": true})
	check(Move.can_use_workshop("home", world), "workshop")
	world.holders.home.nearby = false
	check(not Move.can_use_workshop("home", world), "remote workshop")

func _initialize():
	gear = Gear.new()
	c = {"features": {"monster": true, "curses": true, "black_rose": true, "phoenix": true, "profession": true},
		"rose": 1, "rose_academy": true, "arsenal": gear.arsenal, "profession_pct": 90, "packs": Packs.new()}
	sets()
	relics()
	loot()
	locations()
	print("Forge810 Effekte · ", passed, " bestanden · ", failed, " Fehler")
	quit(1 if failed else 0)
