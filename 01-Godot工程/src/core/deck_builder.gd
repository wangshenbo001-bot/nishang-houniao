class_name DeckBuilder
extends RefCounted
## Pure-rules 30-card constructed deck validator, 5-slot preset manager,
## 3-element loadout checker, enemy briefing builder, and recommended deck generator.

const DECK_SIZE: int = 30
const PRESET_SLOTS: int = 5
const MAX_EQUIPPED_ELEMENTS: int = 3

const DEFAULT_STARTER_ELEMENTS: Array[String] = ["thermal", "kinetic", "gravity"]

const PRESET_DEFAULT_NAMES: Array[String] = [
	"熔炉突击队",
	"弹珠控场阵",
	"奇点重压队",
	"超频实验组",
	"星际远征队",
]


static func copy_limit_for_card(cdef: Dictionary) -> int:
	if cdef.is_empty() or bool(cdef.get("uncollectible", false)):
		return 0
	var rar: String = str(cdef.get("rarity", "common"))
	if rar == "mythic":
		return 1
	if rar == "rare" or rar == "uncommon":
		return 2
	if rar == "status":
		return 0
	return 3


## Grants a rich, offensive, universal-heavy starter collection (~78 legal card copies)
## so a fresh save immediately forms 5 varied 30-card starter decks (~70-75% Universal+Form,
## >=19 offensive/hybrid cards) with zero early-game bricking.
static func build_starter_collection(gd: GameData) -> Dictionary:
	var col: Dictionary = {}
	var starter_grants: Dictionary = {
		# Universal offensive, tactical, trap, prosthetic-mod & drone staples (40 copies)
		"tactical_dash": 3,
		"phase_blink": 3,
		"hard_shell": 2,
		"insulation_tape": 2,
		"backup_battery": 2,
		"uni_rapid_burst": 3,
		"uni_twin_blades": 3,
		"uni_triple_barrage": 2,
		"uni_pierce_shot": 3,
		"uni_rail_snipe": 2,
		"uni_weakpoint_lock": 3,
		"uni_overwatch_stance": 2,
		"uni_claymore_mine": 2,
		"uni_arm_blade_mod": 2,
		"uni_arm_cleave_mod": 2,
		"uni_gun_drone": 2,
		"uni_drone_salvo": 2,
		# Form staples (16 copies)
		"pulse": 3,
		"backdraft": 3,
		"forward_lunge": 3,
		"focus": 2,
		"spread": 2,
		"pull_tether": 3,
		# Thermal starter pool (8 copies)
		"igniter_fuse": 3,
		"ember_spark": 3,
		"thermal_cryo_lance": 2,
		# Kinetic starter pool (8 copies)
		"rocket_punch": 3,
		"momentum_rush": 3,
		"kinetic_gather_hook": 2,
		# Gravity starter pool (6 copies)
		"micro_well": 2,
		"gravity_siphon": 2,
		"crushing_drop": 2,
	}
	for cid_var: Variant in starter_grants.keys():
		var cid: String = str(cid_var)
		if gd == null or gd.cards.has(cid):
			col[cid] = int(starter_grants[cid_var])
	return col


static func is_offensive_or_hybrid_card(cdef: Dictionary) -> bool:
	if cdef.is_empty():
		return false
	if str(cdef.get("category", "")) == "attack":
		return true
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var on: String = str((op_raw as Dictionary).get("op", ""))
		if on in ["damage", "thermal_shock", "mass_crush", "vacuum_strip", "singularity_collapse", "swap_pos", "detonate_burn", "summon", "counter_trap", "prosthetic_mod"]:
			return true
		if on == "vent_overload" and str((op_raw as Dictionary).get("mode", "")) == "damage":
			return true
	return false


static func count_total_copies(collection: Dictionary) -> int:
	var total: int = 0
	for k: Variant in collection.keys():
		total += maxi(0, int(collection[k]))
	return total


static func validate_deck(
	gd: GameData,
	deck_cards: Array,
	equipped_elements: Array[String],
	collection: Dictionary = {},
	enforce_collection: bool = false
) -> Dictionary:
	var errors: Array[String] = []
	if gd == null:
		return { "ok": false, "errors": ["missing_game_data"] as Array[String] }

	var clean_elems: Array[String] = []
	for el: String in equipped_elements:
		if not gd.elements.has(el):
			errors.append("invalid_element:%s" % el)
		elif not clean_elems.has(el):
			clean_elems.append(el)
	if clean_elems.is_empty():
		errors.append("equipped_elements_empty")
	if clean_elems.size() > MAX_EQUIPPED_ELEMENTS:
		errors.append("too_many_equipped_elements:%d>%d" % [clean_elems.size(), MAX_EQUIPPED_ELEMENTS])

	if deck_cards.size() != DECK_SIZE:
		errors.append("deck_size_mismatch:%d!=%d" % [deck_cards.size(), DECK_SIZE])

	var counts: Dictionary = {}
	for entry: Variant in deck_cards:
		var cid: String = str(entry) if typeof(entry) == TYPE_STRING else str((entry as Dictionary).get("card_id", ""))
		if cid == "" or not gd.cards.has(cid):
			errors.append("unknown_card:%s" % cid)
			continue
		var cdef: Dictionary = gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			errors.append("uncollectible_card:%s" % cid)
			continue
		var scope: String = str(cdef.get("scope", "universal"))
		var elem: String = str(cdef.get("element", ""))
		if scope == "element" and not clean_elems.has(elem):
			errors.append("element_not_equipped:%s(%s)" % [cid, elem])
		counts[cid] = int(counts.get(cid, 0)) + 1

	for cid_var: Variant in counts.keys():
		var cid: String = str(cid_var)
		var cnt: int = int(counts[cid_var])
		var cdef: Dictionary = gd.get_card(cid)
		var limit: int = copy_limit_for_card(cdef)
		if cnt > limit:
			errors.append("copy_limit_exceeded:%s(%d>%d)" % [cid, cnt, limit])
		if enforce_collection:
			var owned: int = int(collection.get(cid, 0))
			if cnt > owned:
				errors.append("not_owned_in_collection:%s(%d>%d)" % [cid, cnt, owned])

	return {
		"ok": errors.is_empty(),
		"errors": errors,
		"deck_size": deck_cards.size(),
		"elements": clean_elems,
		"cost_curve": compute_cost_curve(gd, deck_cards),
	}


static func compute_cost_curve(gd: GameData, deck_cards: Array) -> Dictionary:
	var curve: Dictionary = { "0-1": 0, "2-3": 0, "4-6": 0, "7-10": 0, "11-14": 0 }
	if gd == null:
		return curve
	for entry: Variant in deck_cards:
		var cid: String = str(entry) if typeof(entry) == TYPE_STRING else str((entry as Dictionary).get("card_id", ""))
		var cdef: Dictionary = gd.get_card(cid)
		if cdef.is_empty():
			continue
		var cost: int = int(roundf(float(cdef.get("cost", 0))))
		if cost <= 1:
			curve["0-1"] = int(curve["0-1"]) + 1
		elif cost <= 3:
			curve["2-3"] = int(curve["2-3"]) + 1
		elif cost <= 6:
			curve["4-6"] = int(curve["4-6"]) + 1
		elif cost <= 10:
			curve["7-10"] = int(curve["7-10"]) + 1
		else:
			curve["11-14"] = int(curve["11-14"]) + 1
	return curve


static func build_default_presets(
	gd: GameData,
	collection: Dictionary,
	unlocked_elements: Array[String]
) -> Array[Dictionary]:
	var elems: Array[String] = _normalize_equipped_elements(gd, unlocked_elements, DEFAULT_STARTER_ELEMENTS)
	var is_early_pool: bool = count_total_copies(collection) <= 120
	var base_deck: Array[String] = _assemble_30_card_deck(gd, elems, collection, ["universal"], "", is_early_pool)
	var preset_tag_flavors: Array[Array] = [
		["universal", "shield_break"],
		["universal", "summon", "displacement"],
		["universal", "shield", "collision"],
		["universal", "vulnerable", "draw"],
		["universal", "aoe", "displacement"],
	]
	var presets: Array[Dictionary] = []
	for idx: int in range(PRESET_SLOTS):
		var slot_elems: Array[String] = elems.duplicate()
		if idx == 1 and elems.size() >= 2:
			slot_elems = [elems[1], elems[0]]
			if elems.size() >= 3:
				slot_elems.append(elems[2])
		elif idx == 2 and elems.size() >= 3:
			slot_elems = [elems[2], elems[0], elems[1]]
		var tags_slot: Array[String] = [slot_elems[0]]
		if idx < preset_tag_flavors.size():
			for tf_v: Variant in preset_tag_flavors[idx]:
				tags_slot.append(str(tf_v))
		var slot_cards: Array[String] = _assemble_30_card_deck(gd, slot_elems, collection, tags_slot, "", is_early_pool)
		if slot_cards.size() < DECK_SIZE:
			slot_cards = base_deck.duplicate()
		# Preset 1 (熔炉突击队): replace pure-shield insulation_tape copies with aggressive offensive universal cards
		if idx == 0 and gd != null:
			var offensive_replacements: Array[String] = ["uni_twin_blades", "uni_pierce_shot", "uni_rapid_burst", "uni_weakpoint_lock", "uni_rail_snipe"]
			for ci: int in range(slot_cards.size()):
				if slot_cards[ci] != "insulation_tape":
					continue
				for rep_id: String in offensive_replacements:
					if not gd.cards.has(rep_id):
						continue
					var rep_def: Dictionary = gd.get_card(rep_id)
					var lim: int = copy_limit_for_card(rep_def)
					var owned_rep: int = int(collection.get(rep_id, lim))
					var cur_rep: int = slot_cards.count(rep_id)
					if cur_rep < mini(lim, maxi(owned_rep, 1)):
						slot_cards[ci] = rep_id
						break
		presets.append({
			"id": "preset_%d" % (idx + 1),
			"name": PRESET_DEFAULT_NAMES[idx] if idx < PRESET_DEFAULT_NAMES.size() else ("预设 %d" % (idx + 1)),
			"elements": slot_elems,
			"cards": slot_cards,
		})
	return presets


## Smart deterministic pre-battle recommender: inspects encounter enemies & weather
## to pick up to 3 optimal unlocked elements and a legal 30-card deck from collection.
static func build_recommended_loadout(
	gd: GameData,
	encounter_id: String,
	unlocked_elements: Array[String],
	collection: Dictionary,
	battle_opts: Dictionary = {}
) -> Dictionary:
	if gd == null:
		return { "ok": false, "elements": [] as Array[String], "cards": [] as Array[String] }
	var enc: Dictionary = gd.get_encounter(encounter_id)
	var avail_elems: Array[String] = []
	for el: String in unlocked_elements:
		if gd.elements.has(el) and not avail_elems.has(el):
			avail_elems.append(el)
	if avail_elems.is_empty():
		avail_elems = DEFAULT_STARTER_ELEMENTS.duplicate()

	var elem_scores: Dictionary = {}
	for el: String in avail_elems:
		elem_scores[el] = 10

	var preferred_tags: Array[String] = []
	var resisted_elems: Array[String] = []
	for ent_raw: Variant in (enc.get("enemies", []) as Array):
		var eid: String = str((ent_raw as Dictionary).get("enemy_id", ""))
		var edef: Dictionary = gd.get_enemy(eid)
		var wk: String = str(edef.get("weak", ""))
		if wk != "" and elem_scores.has(wk):
			elem_scores[wk] = int(elem_scores[wk]) + 40
			if not preferred_tags.has(wk):
				preferred_tags.append(wk)
		for we_raw: Variant in (edef.get("weak_extra", []) as Array):
			var we: String = str(we_raw)
			if elem_scores.has(we):
				elem_scores[we] = int(elem_scores[we]) + 25
		var rs: String = str(edef.get("resist", ""))
		if rs != "" and elem_scores.has(rs):
			elem_scores[rs] = int(elem_scores[rs]) - 25
			if not resisted_elems.has(rs):
				resisted_elems.append(rs)
		if int(roundf(float(edef.get("shield", 0)))) >= 1200:
			if not preferred_tags.has("shield_break"):
				preferred_tags.append("shield_break")
			if elem_scores.has("gravity"):
				elem_scores["gravity"] = int(elem_scores["gravity"]) + 15
			if elem_scores.has("radiation"):
				elem_scores["radiation"] = int(elem_scores["radiation"]) + 18
		# Story counter priority: if boss has channel_transfer_shield (e.g. CH13 boss_fann), surface inverse_entropy!
		var p2_b: Dictionary = edef.get("phase2", {}) as Dictionary
		for a_raw: Variant in (p2_b.get("actions", []) as Array):
			if typeof(a_raw) == TYPE_DICTIONARY and (a_raw as Dictionary).has("channel_transfer_shield"):
				if not preferred_tags.has("channel_interrupt"):
					preferred_tags.append("channel_interrupt")
				break

	var start_w: String = str(battle_opts.get("start_weather", ""))
	if start_w != "" and gd.weathers.has(start_w):
		var wmults: Dictionary = gd.get_weather(start_w).get("element_mult_pct", {}) as Dictionary
		for el: String in avail_elems:
			var wm: int = int(roundf(float(wmults.get(el, 100))))
			elem_scores[el] = int(elem_scores[el]) + int(floor(float(wm - 100) / 3.0))

	# Also reward elements that the player actually owns cards for in collection
	for cid_var: Variant in collection.keys():
		var cnt: int = int(collection[cid_var])
		if cnt <= 0:
			continue
		var cdef: Dictionary = gd.get_card(str(cid_var))
		var cel: String = str(cdef.get("element", ""))
		if cel != "" and elem_scores.has(cel):
			elem_scores[cel] = int(elem_scores[cel]) + mini(cnt, 2) * 3

	var ranked: Array[String] = avail_elems.duplicate()
	ranked.sort_custom(func(a: String, b: String) -> bool:
		var sa: int = int(elem_scores.get(a, 0))
		var sb: int = int(elem_scores.get(b, 0))
		if sa != sb:
			return sa > sb
		return gd.element_order.find(a) < gd.element_order.find(b)
	)
	var chosen_elems: Array[String] = []
	for el: String in ranked:
		if chosen_elems.size() >= MAX_EQUIPPED_ELEMENTS:
			break
		chosen_elems.append(el)

	var avoid_el: String = resisted_elems[0] if not resisted_elems.is_empty() else ""
	var deck: Array[String] = _assemble_30_card_deck(gd, chosen_elems, collection, preferred_tags, avoid_el)
	var vres: Dictionary = validate_deck(gd, deck, chosen_elems, collection, false)
	return {
		"ok": bool(vres.get("ok", false)),
		"elements": chosen_elems,
		"cards": deck,
		"cost_curve": vres.get("cost_curve", {}),
		"validation_errors": vres.get("errors", []),
	}


static func build_enemy_briefing(
	gd: GameData,
	encounter_id: String,
	reg: OntologyRegistry = null,
	battle_opts: Dictionary = {}
) -> Dictionary:
	if gd == null:
		return {}
	var enc: Dictionary = gd.get_encounter(encounter_id)
	if enc.is_empty():
		return {}
	var roster: Array[Dictionary] = []
	var weak_summary: Array[String] = []
	var resist_summary: Array[String] = []
	var hints: Array[String] = []
	for ent_raw: Variant in (enc.get("enemies", []) as Array):
		var ent: Dictionary = ent_raw as Dictionary
		var eid: String = str(ent.get("enemy_id", ""))
		var edef: Dictionary = gd.get_enemy(eid)
		var wk: String = str(edef.get("weak", ""))
		var rs: String = str(edef.get("resist", ""))
		if wk != "" and not weak_summary.has(wk):
			weak_summary.append(wk)
		if rs != "" and not resist_summary.has(rs):
			resist_summary.append(rs)
		var actions: Array = edef.get("actions", []) as Array
		var preview_intents: Array[Dictionary] = []
		for ai: int in range(mini(2, actions.size())):
			var act: Dictionary = actions[ai] as Dictionary
			preview_intents.append({
				"turn": int(roundf(float(act.get("turn", ai + 1)))),
				"name": str(act.get("name", "")),
				"damage": int(roundf(float(act.get("damage", 0)))),
				"range_pattern": str(act.get("range_pattern", "self")),
			})
		roster.append({
			"enemy_id": eid,
			"name": str(edef.get("name", eid)),
			"hp": int(roundf(float(edef.get("hp", 0)))),
			"shield": int(roundf(float(edef.get("shield", 0)))),
			"size_tiles": int(roundf(float(edef.get("size_tiles", 1)))),
			"weak": wk,
			"weak_extra": (edef.get("weak_extra", []) as Array).duplicate(),
			"resist": rs,
			"tags": (edef.get("tags", []) as Array).duplicate(),
			"preview_intents": preview_intents,
		})
		if reg != null:
			var cnt: Dictionary = reg.get_enemy_counters(eid, gd)
			var hz: String = str(cnt.get("hint_zh", ""))
			if hz != "" and not hints.has(hz):
				hints.append(hz)
		if eid == "boss_fann":
			var fann_hint: String = "二阶段「相位换体蓄力」可由「逆熵脉冲」直接打断并眩晕，或以任意破盾/爆发手段击碎 3000 蓄力护盾强制打断！"
			if not hints.has(fann_hint):
				hints.append(fann_hint)

	var wp: String = str(battle_opts.get("weather_pool_override", enc.get("weather_pool", "zone_1")))
	var sw: String = str(battle_opts.get("start_weather", "calm"))
	var wdef: Dictionary = gd.get_weather(sw)
	return {
		"encounter_id": encounter_id,
		"tier": str(enc.get("tier", "normal")),
		"weather_pool": wp,
		"start_weather": sw,
		"weather_name": str(wdef.get("name", sw)),
		"weather_desc": str(wdef.get("desc", "")),
		"enemies": roster,
		"weak_elements": weak_summary,
		"resist_elements": resist_summary,
		"tactical_hints": hints,
	}


static func _normalize_equipped_elements(gd: GameData, unlocked: Array[String], fallback: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for el: String in unlocked:
		if (gd == null or gd.elements.has(el)) and not out.has(el):
			out.append(el)
			if out.size() >= MAX_EQUIPPED_ELEMENTS:
				return out
	for el2: String in fallback:
		if (gd == null or gd.elements.has(el2)) and not out.has(el2):
			out.append(el2)
			if out.size() >= MAX_EQUIPPED_ELEMENTS:
				return out
	return out


static func _assemble_30_card_deck(
	gd: GameData,
	equipped_elements: Array[String],
	collection: Dictionary,
	preferred_tags: Array[String],
	avoid_elem: String,
	early_universal_heavy: bool = false
) -> Array[String]:
	var working_col: Dictionary = collection.duplicate(true)
	if count_total_copies(working_col) < DECK_SIZE:
		var starter: Dictionary = build_starter_collection(gd)
		for sk: Variant in starter.keys():
			working_col[str(sk)] = maxi(int(working_col.get(str(sk), 0)), int(starter[sk]))

	var def_pool: Array[Dictionary] = []
	var util_pool: Array[Dictionary] = []
	var atk_low_pool: Array[Dictionary] = []
	var atk_mid_pool: Array[Dictionary] = []
	var atk_hi_pool: Array[Dictionary] = []
	var mythic_pool: Array[Dictionary] = []
	var all_pool: Array[Dictionary] = []

	for cid_var: Variant in working_col.keys():
		var cid: String = str(cid_var)
		var owned: int = int(working_col[cid_var])
		if owned <= 0 or not gd.cards.has(cid):
			continue
		var cdef: Dictionary = gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		var scope: String = str(cdef.get("scope", "universal"))
		var elem: String = str(cdef.get("element", ""))
		if scope == "element" and not equipped_elements.has(elem):
			continue
		var max_c: int = mini(owned, copy_limit_for_card(cdef))
		if max_c <= 0:
			continue
		var cost: int = int(roundf(float(cdef.get("cost", 1))))
		var cat: String = str(cdef.get("category", ""))
		var rar: String = str(cdef.get("rarity", "common"))
		var score: int = 20
		if early_universal_heavy:
			if scope == "universal":
				score += 24
			elif scope == "form":
				score += 18
			if is_offensive_or_hybrid_card(cdef):
				score += 12
		elif scope == "element" and equipped_elements.has(elem):
			score += 14
			if not equipped_elements.is_empty() and elem == equipped_elements[0]:
				score += 8
		if elem != "" and elem == avoid_elem:
			score -= 14
		if cid == "inverse_entropy" and preferred_tags.has("channel_interrupt"):
			score += 95
		if cid in ["tactical_dash", "phase_blink"]:
			score += 78
		elif cid in ["insulation_tape", "all_hands", "hard_shell", "coolant_shield"]:
			score += 32
		elif early_universal_heavy and cid in ["uni_overwatch_stance", "uni_counter_parry"]:
			score += 32
		elif cid in ["gravity_mass_barrier", "phase_anchor", "bio_mycelium_carapace"]:
			score += 14
		if cid in ["orbital_supply_drop", "capacitor_array_v2", "overcap_surge_cell", "backup_battery", "quiet_star", "warm_core", "entropy_nexus_overclock"]:
			score += 24
		elif early_universal_heavy and cid in ["uni_gun_drone", "uni_arm_blade_mod", "uni_arm_cleave_mod"]:
			score += 24
		# Reward cards with built-in card draw so 7-12 EP decks maintain crisp hand flow
		for op_r: Variant in (cdef.get("ops", []) as Array):
			if str((op_r as Dictionary).get("op", "")) == "draw":
				score += 18
				break
		for t_raw: Variant in (cdef.get("tags", []) as Array):
			if preferred_tags.has(str(t_raw)):
				score += 12
		var entry: Dictionary = { "card_id": cid, "max_copies": max_c, "score": score, "cost": cost, "cat": cat, "rar": rar }
		all_pool.append(entry)
		if rar == "mythic" or cost >= 11:
			mythic_pool.append(entry)
		elif cat == "defense":
			def_pool.append(entry)
		elif cat == "special" or cat == "buff" or cat == "summon":
			util_pool.append(entry)
		else:
			if cost <= 2:
				atk_low_pool.append(entry)
			elif cost <= 5:
				atk_mid_pool.append(entry)
			else:
				atk_hi_pool.append(entry)

	var sort_fn: Callable = func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["score"]) != int(b["score"]):
			return int(a["score"]) > int(b["score"])
		if int(a["cost"]) != int(b["cost"]):
			return int(a["cost"]) < int(b["cost"])
		return str(a["card_id"]) < str(b["card_id"])

	for arr: Array[Dictionary] in [def_pool, util_pool, atk_low_pool, atk_mid_pool, atk_hi_pool, mythic_pool, all_pool]:
		arr.sort_custom(sort_fn)

	var deck: Array[String] = []
	var used: Dictionary = {}
	var elem_used: Dictionary = {}
	var total_elem_used: Array[int] = [0]
	var max_per_elem: int = 4 if early_universal_heavy else (12 if equipped_elements.size() >= 3 else 16)
	var max_total_elem: int = 8 if early_universal_heavy else DECK_SIZE

	var add_from_bucket: Callable = func(bucket: Array[Dictionary], quota: int, max_per_card: int) -> void:
		var added: int = 0
		for item: Dictionary in bucket:
			if added >= quota or deck.size() >= DECK_SIZE:
				break
			var cid: String = str(item["card_id"])
			var cdef_b: Dictionary = gd.get_card(cid)
			var el_b: String = str(cdef_b.get("element", "")) if str(cdef_b.get("scope", "")) == "element" else ""
			var cur: int = int(used.get(cid, 0))
			var cap_c: int = mini(int(item["max_copies"]), max_per_card)
			var el_rem: int = mini(max_per_elem - int(elem_used.get(el_b, 0)), max_total_elem - total_elem_used[0]) if el_b != "" else DECK_SIZE
			var take: int = mini(maxi(0, cap_c - cur), mini(maxi(0, el_rem), mini(quota - added, DECK_SIZE - deck.size())))
			for _i: int in range(take):
				deck.append(cid)
				used[cid] = int(used.get(cid, 0)) + 1
				if el_b != "":
					elem_used[el_b] = int(elem_used.get(el_b, 0)) + 1
					total_elem_used[0] += 1
				added += 1

	# Balanced TCG deck skeleton with real card draw & mid/high curve for 5->12 EP:
	# - 6 defense/mobility (universal dodge/counter/dash-shot preferred), 5 draw/drone/mod/utility,
	# - up to 2 Mythic Overcap Ultimates,
	# - 8 midrange attacks (3-5 EP), 4 heavy finishers (6-9 EP), 6 low-curve attacks (0-2 EP)
	add_from_bucket.call(def_pool, 6, 2)
	add_from_bucket.call(util_pool, 5, 2)
	add_from_bucket.call(mythic_pool, 2, 1)
	add_from_bucket.call(atk_mid_pool, 8, 2)
	add_from_bucket.call(atk_hi_pool, 4, 2)
	add_from_bucket.call(atk_low_pool, 7, 2)

	# Fill remaining slots cleanly from non-mythic pools (preferring smooth curve & universal/tri-element balance)
	if deck.size() < DECK_SIZE:
		for item: Dictionary in all_pool:
			if deck.size() >= DECK_SIZE:
				break
			if str(item["rar"]) == "mythic":
				continue
			var cid: String = str(item["card_id"])
			var cdef_f: Dictionary = gd.get_card(cid)
			var el_f: String = str(cdef_f.get("element", "")) if str(cdef_f.get("scope", "")) == "element" else ""
			var rem: int = int(item["max_copies"]) - int(used.get(cid, 0))
			var el_rem2: int = mini(max_per_elem - int(elem_used.get(el_f, 0)), max_total_elem - total_elem_used[0]) if el_f != "" else DECK_SIZE
			var take2: int = mini(rem, mini(maxi(0, el_rem2), mini(2, DECK_SIZE - deck.size())))
			for _j: int in range(take2):
				deck.append(cid)
				used[cid] = int(used.get(cid, 0)) + 1
				if el_f != "":
					elem_used[el_f] = int(elem_used.get(el_f, 0)) + 1
					total_elem_used[0] += 1

	# Second overflow pass without element cap if collection is small (e.g. starter collection)
	if deck.size() < DECK_SIZE:
		for item: Dictionary in all_pool:
			if deck.size() >= DECK_SIZE:
				break
			if str(item["rar"]) == "mythic":
				continue
			var cid: String = str(item["card_id"])
			var rem3: int = int(item["max_copies"]) - int(used.get(cid, 0))
			var take3: int = mini(rem3, mini(2, DECK_SIZE - deck.size()))
			for _k: int in range(take3):
				deck.append(cid)
				used[cid] = int(used.get(cid, 0)) + 1

	# Safety pad from legal universal/form cards if collection had very few eligible cards
	if deck.size() < DECK_SIZE:
		for cid: String in gd.card_order:
			if deck.size() >= DECK_SIZE:
				break
			var cdef: Dictionary = gd.get_card(cid)
			if bool(cdef.get("uncollectible", false)) or str(cdef.get("rarity", "")) == "mythic":
				continue
			var sc: String = str(cdef.get("scope", ""))
			var el: String = str(cdef.get("element", ""))
			if sc == "element" and not equipped_elements.has(el):
				continue
			var lim: int = copy_limit_for_card(cdef)
			while int(used.get(cid, 0)) < lim and deck.size() < DECK_SIZE:
				deck.append(cid)
				used[cid] = int(used.get(cid, 0)) + 1

	return deck
