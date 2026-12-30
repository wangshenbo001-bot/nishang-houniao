class_name EconomyEngine
extends RefCounted
## Pure-rules 3-Tier Resource Economy, Metroidvania Sealed Veins,
## Dynamic Sector Alerts (Star-Tide Surge & Elite Bounty),
## Cross-Planet Merchant Exchange, Medical & Tactical Supplies (v3.0),
## and 8 Crew Quartermaster Commissions.

const MERCHANT_CATALOG_JSON: String = "res://data/merchant_catalog.json"

static var _medical_catalog_loaded: bool = false
static var _medical_catalog_list: Array[Dictionary] = []
static var _medical_catalog_by_id: Dictionary = {}


static func clear_medical_catalog_cache() -> void:
	_medical_catalog_loaded = false
	_medical_catalog_list.clear()
	_medical_catalog_by_id.clear()


static func get_medical_supplies_catalog(catalog_path: String = MERCHANT_CATALOG_JSON) -> Array[Dictionary]:
	if _medical_catalog_loaded and catalog_path == MERCHANT_CATALOG_JSON:
		var cached: Array[Dictionary] = []
		for item: Dictionary in _medical_catalog_list:
			cached.append(item.duplicate(true))
		return cached
	var list_out: Array[Dictionary] = []
	var map_out: Dictionary = {}
	if FileAccess.file_exists(catalog_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(catalog_path))
		if typeof(parsed) == TYPE_DICTIONARY:
			for raw_item: Variant in ((parsed as Dictionary).get("medical_supplies", []) as Array):
				if typeof(raw_item) == TYPE_DICTIONARY:
					var d: Dictionary = (raw_item as Dictionary).duplicate(true)
					var iid: String = str(d.get("id", ""))
					if iid != "":
						list_out.append(d)
						map_out[iid] = d
	if catalog_path == MERCHANT_CATALOG_JSON:
		_medical_catalog_list = list_out
		_medical_catalog_by_id = map_out
		_medical_catalog_loaded = true
	var out_copy: Array[Dictionary] = []
	for entry: Dictionary in list_out:
		out_copy.append(entry.duplicate(true))
	return out_copy


static func get_medical_supply_item(item_id: String, catalog_path: String = MERCHANT_CATALOG_JSON) -> Dictionary:
	if not _medical_catalog_loaded or catalog_path != MERCHANT_CATALOG_JSON:
		get_medical_supplies_catalog(catalog_path)
	if _medical_catalog_by_id.has(item_id):
		return (_medical_catalog_by_id[item_id] as Dictionary).duplicate(true)
	return {}


static func _pick_specialty_material_for_purchase(gd: GameData, wallet: Dictionary, planet_id: String = "") -> String:
	if gd != null and planet_id != "" and gd.planet_materials_by_planet.has(planet_id):
		var local_mat: String = str(gd.get_planet_material_for_planet(planet_id).get("id", ""))
		if local_mat != "" and get_material_qty(wallet, local_mat) >= 1:
			return local_mat
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	var keys: Array[String] = []
	for k_var: Variant in mats.keys():
		keys.append(str(k_var))
	keys.sort()
	for mid: String in keys:
		if int(mats.get(mid, 0)) >= 1:
			return mid
	return ""


static func can_purchase_medical_supply(
	gd: GameData,
	item_id: String,
	wallet: Dictionary,
	chapter_num: int = 0,
	planet_id: String = ""
) -> Dictionary:
	var item: Dictionary = get_medical_supply_item(item_id)
	if item.is_empty():
		return { "ok": false, "reason": "unknown_medical_item" }
	var uch: int = int(roundf(float(item.get("unlock_chapter", 0))))
	if chapter_num < uch:
		return { "ok": false, "reason": "chapter_locked", "unlock_chapter": uch }
	var c_cred: int = int(roundf(float(item.get("cost_credits", 0))))
	var c_dust: int = int(roundf(float(item.get("cost_dust", 0))))
	var c_core: int = int(roundf(float(item.get("cost_cores", 0))))
	if int(wallet.get("star_credits", 0)) < c_cred:
		return { "ok": false, "reason": "insufficient_credits" }
	if int(wallet.get("entropy_dust", 0)) < c_dust:
		return { "ok": false, "reason": "insufficient_dust" }
	if int(wallet.get("singularity_cores", 0)) < c_core:
		return { "ok": false, "reason": "insufficient_singularity_cores" }
	var c_mats: Dictionary = item.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in c_mats.keys():
		var mid: String = str(mid_var)
		var need: int = int(roundf(float(c_mats[mid_var])))
		if get_material_qty(wallet, mid) < need:
			return { "ok": false, "reason": "insufficient_material", "material_id": mid, "need": need }
	var req_spec: int = int(roundf(float(item.get("requires_any_planet_specialty", 0))))
	var picked_spec: String = ""
	if req_spec > 0:
		picked_spec = _pick_specialty_material_for_purchase(gd, wallet, planet_id)
		if picked_spec == "" or get_material_qty(wallet, picked_spec) < req_spec:
			return { "ok": false, "reason": "insufficient_planet_specialty", "need": req_spec }
	return { "ok": true, "item": item, "consumed_specialty_id": picked_spec, "consumed_specialty_qty": req_spec }


static func execute_medical_purchase(
	gd: GameData,
	item_id: String,
	wallet: Dictionary,
	consumable_inventory: Dictionary,
	chapter_num: int = 0,
	planet_id: String = ""
) -> Dictionary:
	var chk: Dictionary = can_purchase_medical_supply(gd, item_id, wallet, chapter_num, planet_id)
	if not bool(chk.get("ok", false)):
		return chk
	var item: Dictionary = chk["item"] as Dictionary
	wallet["star_credits"] = int(wallet.get("star_credits", 0)) - int(roundf(float(item.get("cost_credits", 0))))
	wallet["entropy_dust"] = int(wallet.get("entropy_dust", 0)) - int(roundf(float(item.get("cost_dust", 0))))
	wallet["singularity_cores"] = int(wallet.get("singularity_cores", 0)) - int(roundf(float(item.get("cost_cores", 0))))
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	var c_mats: Dictionary = item.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in c_mats.keys():
		var mid: String = str(mid_var)
		mats[mid] = maxi(0, int(mats.get(mid, 0)) - int(roundf(float(c_mats[mid_var]))))
	var spec_id: String = str(chk.get("consumed_specialty_id", ""))
	var spec_qty: int = int(chk.get("consumed_specialty_qty", 0))
	if spec_id != "" and spec_qty > 0:
		mats[spec_id] = maxi(0, int(mats.get(spec_id, 0)) - spec_qty)
	wallet["materials"] = mats
	consumable_inventory[item_id] = int(consumable_inventory.get(item_id, 0)) + 1
	return {
		"ok": true,
		"item_id": item_id,
		"name": str(item.get("name", item_id)),
		"qty_owned": int(consumable_inventory[item_id]),
		"consumed_specialty_id": spec_id,
	}


static func make_empty_wallet() -> Dictionary:
	return {
		"star_credits": 0,
		"entropy_dust": 0,
		"singularity_cores": 0,
		"materials": {},
	}


static func add_material(wallet: Dictionary, mat_id: String, qty: int) -> void:
	if mat_id == "" or qty <= 0:
		return
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	mats[mat_id] = int(mats.get(mat_id, 0)) + qty
	wallet["materials"] = mats


static func get_material_qty(wallet: Dictionary, mat_id: String) -> int:
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	return maxi(0, int(mats.get(mat_id, 0)))


## Deterministic Dynamic Backtracking Hook:
## Whenever a mainline chapter advances, selects up to 2 previously visited planets
## to enter Star-Tide Surge (2x Tier-2 yield) or Roaming Elite Bounty (guaranteed Tier-3 core).
static func refresh_sector_alerts(
	gd: GameData,
	visited_planets: Array[String],
	chapter_num: int,
	seed_val: int = 202602
) -> Array[Dictionary]:
	var alerts: Array[Dictionary] = []
	if gd == null or visited_planets.size() < 2:
		return alerts
	var candidates: Array[String] = []
	for pid: String in visited_planets:
		if gd.planet_materials_by_planet.has(pid) and not candidates.has(pid):
			candidates.append(pid)
	if candidates.size() < 2:
		return alerts
	var rng: BattleRng = BattleRng.new()
	rng.init_seed(seed_val + chapter_num * 9973)
	rng.shuffle_array(candidates)
	var picked_surge: String = candidates[0]
	var picked_bounty: String = candidates[1]
	var m_surge: Dictionary = gd.get_planet_material_for_planet(picked_surge)
	var m_bounty: Dictionary = gd.get_planet_material_for_planet(picked_bounty)
	alerts.append({
		"planet_id": picked_surge,
		"alert_type": "star_tide_surge",
		"name": "星象丰产潮",
		"material_id": str(m_surge.get("id", "")),
		"yield_mult": 2,
		"bonus_entropy_dust": 25,
		"chapter_generated": chapter_num,
		"completed": false,
	})
	alerts.append({
		"planet_id": picked_bounty,
		"alert_type": "elite_bounty",
		"name": "异变悬赏信标",
		"material_id": str(m_bounty.get("id", "")),
		"encounter_id": str(m_bounty.get("patrol_encounter_id", "")),
		"bonus_material_qty": 3,
		"guaranteed_singularity_core": 1,
		"bonus_star_credits": 55,
		"chapter_generated": chapter_num,
		"completed": false,
	})
	return alerts


static func can_harvest_sealed_vein(
	gd: GameData,
	planet_id: String,
	unlocked_elements: Array[String],
	skills: Array[String],
	harvested_veins: Array[String] = []
) -> Dictionary:
	if gd == null or not gd.planet_materials_by_planet.has(planet_id):
		return { "ok": false, "reason": "unknown_planet" }
	var mdef: Dictionary = gd.get_planet_material_for_planet(planet_id)
	var vein: Dictionary = mdef.get("sealed_vein", {}) as Dictionary
	if vein.is_empty():
		return { "ok": false, "reason": "no_sealed_vein" }
	var vid: String = str(vein.get("id", ""))
	if harvested_veins.has(vid):
		return { "ok": false, "reason": "already_harvested", "vein_id": vid }
	var req_el: String = str(vein.get("requires_element", ""))
	if req_el != "" and not unlocked_elements.has(req_el):
		return { "ok": false, "reason": "missing_element", "requires_element": req_el, "vein_id": vid }
	var req_sk: String = str(vein.get("requires_skill", ""))
	if req_sk != "" and not skills.has(req_sk):
		return { "ok": false, "reason": "missing_skill", "requires_skill": req_sk, "vein_id": vid }
	return {
		"ok": true,
		"vein_id": vid,
		"material_id": str(mdef.get("id", "")),
		"yield_qty": int(roundf(float(vein.get("yield_qty", 4)))),
		"bonus_dust": int(roundf(float(vein.get("bonus_dust", 30)))),
	}


static func can_purchase_item(
	gd: GameData,
	item_id: String,
	wallet: Dictionary,
	bought_counts: Dictionary,
	chapter_num: int
) -> Dictionary:
	if gd == null or not gd.merchant_catalog.has(item_id):
		return { "ok": false, "reason": "unknown_item" }
	var item: Dictionary = gd.get_merchant_item(item_id)
	var uch: int = int(roundf(float(item.get("unlock_chapter", 0))))
	if chapter_num < uch:
		return { "ok": false, "reason": "chapter_locked", "unlock_chapter": uch }
	var stock: int = int(roundf(float(item.get("stock", 1))))
	var bought: int = int(bought_counts.get(item_id, 0))
	if bought >= stock:
		return { "ok": false, "reason": "out_of_stock" }
	var c_cred: int = int(roundf(float(item.get("cost_credits", 0))))
	var c_dust: int = int(roundf(float(item.get("cost_dust", 0))))
	var c_core: int = int(roundf(float(item.get("cost_cores", 0))))
	if int(wallet.get("star_credits", 0)) < c_cred:
		return { "ok": false, "reason": "insufficient_credits" }
	if int(wallet.get("entropy_dust", 0)) < c_dust:
		return { "ok": false, "reason": "insufficient_dust" }
	if int(wallet.get("singularity_cores", 0)) < c_core:
		return { "ok": false, "reason": "insufficient_singularity_cores" }
	var c_mats: Dictionary = item.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in c_mats.keys():
		var mid: String = str(mid_var)
		var need: int = int(roundf(float(c_mats[mid_var])))
		if get_material_qty(wallet, mid) < need:
			return { "ok": false, "reason": "insufficient_material", "material_id": mid, "need": need }
	return { "ok": true, "item": item }


static func execute_purchase(
	gd: GameData,
	item_id: String,
	wallet: Dictionary,
	bought_counts: Dictionary,
	collection: Dictionary,
	chapter_num: int
) -> Dictionary:
	var chk: Dictionary = can_purchase_item(gd, item_id, wallet, bought_counts, chapter_num)
	if not bool(chk.get("ok", false)):
		return chk
	var item: Dictionary = chk["item"] as Dictionary
	wallet["star_credits"] = int(wallet.get("star_credits", 0)) - int(roundf(float(item.get("cost_credits", 0))))
	wallet["entropy_dust"] = int(wallet.get("entropy_dust", 0)) - int(roundf(float(item.get("cost_dust", 0))))
	wallet["singularity_cores"] = int(wallet.get("singularity_cores", 0)) - int(roundf(float(item.get("cost_cores", 0))))
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	var c_mats: Dictionary = item.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in c_mats.keys():
		var mid: String = str(mid_var)
		mats[mid] = maxi(0, int(mats.get(mid, 0)) - int(roundf(float(c_mats[mid_var]))))
	wallet["materials"] = mats
	bought_counts[item_id] = int(bought_counts.get(item_id, 0)) + 1
	var target_id: String = str(item.get("target_id", ""))
	var qty: int = maxi(1, int(roundf(float(item.get("qty", 1)))))
	if str(item.get("kind", "")) == "card" and target_id != "":
		collection[target_id] = int(collection.get(target_id, 0)) + qty
	return { "ok": true, "item_id": item_id, "target_id": target_id, "qty": qty }


static func can_complete_commission(
	gd: GameData,
	comm_id: String,
	wallet: Dictionary,
	completed_ids: Array[String],
	chapter_num: int
) -> Dictionary:
	if gd == null or not gd.crew_commissions.has(comm_id):
		return { "ok": false, "reason": "unknown_commission" }
	if completed_ids.has(comm_id):
		return { "ok": false, "reason": "already_completed" }
	var comm: Dictionary = gd.get_crew_commission(comm_id)
	var uch: int = int(roundf(float(comm.get("unlock_chapter", 0))))
	if chapter_num < uch:
		return { "ok": false, "reason": "chapter_locked", "unlock_chapter": uch }
	if int(wallet.get("star_credits", 0)) < int(roundf(float(comm.get("cost_credits", 0)))):
		return { "ok": false, "reason": "insufficient_credits" }
	if int(wallet.get("entropy_dust", 0)) < int(roundf(float(comm.get("cost_dust", 0)))):
		return { "ok": false, "reason": "insufficient_dust" }
	var c_mats: Dictionary = comm.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in c_mats.keys():
		var mid: String = str(mid_var)
		var need: int = int(roundf(float(c_mats[mid_var])))
		if get_material_qty(wallet, mid) < need:
			return { "ok": false, "reason": "insufficient_material", "material_id": mid, "need": need }
	return { "ok": true, "commission": comm }


static func execute_commission(
	gd: GameData,
	comm_id: String,
	wallet: Dictionary,
	completed_ids: Array[String],
	collection: Dictionary,
	chapter_num: int
) -> Dictionary:
	var chk: Dictionary = can_complete_commission(gd, comm_id, wallet, completed_ids, chapter_num)
	if not bool(chk.get("ok", false)):
		return chk
	var comm: Dictionary = chk["commission"] as Dictionary
	wallet["star_credits"] = int(wallet.get("star_credits", 0)) - int(roundf(float(comm.get("cost_credits", 0))))
	wallet["entropy_dust"] = int(wallet.get("entropy_dust", 0)) - int(roundf(float(comm.get("cost_dust", 0))))
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	var c_mats: Dictionary = comm.get("cost_materials", {}) as Dictionary
	for mid_var: Variant in c_mats.keys():
		var mid: String = str(mid_var)
		mats[mid] = maxi(0, int(mats.get(mid, 0)) - int(roundf(float(c_mats[mid_var]))))
	wallet["materials"] = mats
	completed_ids.append(comm_id)
	var granted_cards: Array[String] = []
	for cid_var: Variant in (comm.get("reward_cards", []) as Array):
		var cid: String = str(cid_var)
		collection[cid] = int(collection.get(cid, 0)) + 1
		granted_cards.append(cid)
	var cores: int = int(roundf(float(comm.get("reward_singularity_cores", 0))))
	wallet["singularity_cores"] = int(wallet.get("singularity_cores", 0)) + cores
	return {
		"ok": true,
		"commission_id": comm_id,
		"cards": granted_cards,
		"singularity_cores": cores,
		"skill_points": int(roundf(float(comm.get("reward_skill_points", 0)))),
	}


## Headless campaign economy simulator across CH00..CH14 for two player profiles:
## - "mainline_light": mainline rewards + 1 local patrol/harvest per planet (no backtracking grind)
## - "completionist": mainline + 2 patrols + sealed veins + sector alerts + crew commissions
static func simulate_campaign_economy(gd: GameData, mode: String = "mainline_light", seed_val: int = 202602) -> Dictionary:
	var wallet: Dictionary = make_empty_wallet()
	var collection: Dictionary = DeckBuilder.build_starter_collection(gd)
	var bought_counts: Dictionary = {}
	var completed_comms: Array[String] = []
	var harvested_veins: Array[String] = []
	var visited_planets: Array[String] = []
	var unlocked_elements: Array[String] = ["kinetic", "thermal", "gravity"]
	var skills: Array[String] = []

	var total_bought_cards: int = 0
	var mythic_cards_crafted: int = 0
	var alerts_cleared: int = 0
	var veins_opened: int = 0
	var total_credits_earned: int = 0
	var total_credits_spent: int = 0
	var chapter_snapshots: Array[Dictionary] = []

	for ch_entry: Dictionary in gd.chapter_mainline_income:
		var ch: int = int(roundf(float(ch_entry.get("chapter", 0))))
		var pid: String = str(ch_entry.get("planet_id", "earth"))
		if not visited_planets.has(pid):
			visited_planets.append(pid)

		# Story element unlocks
		if ch == 1 and not unlocked_elements.has("electromagnetic"):
			unlocked_elements.append("electromagnetic")
		elif ch == 2 and not unlocked_elements.has("pressure"):
			unlocked_elements.append("pressure")
		elif ch == 3 and not unlocked_elements.has("radiation"):
			unlocked_elements.append("radiation")
		elif ch == 9 and not unlocked_elements.has("biochemical"):
			unlocked_elements.append("biochemical")
		if ch == 6 and not skills.has("overcap_bank_1"):
			skills.append("overcap_bank_1")

		# 1. Mainline income
		var m_cred: int = int(roundf(float(ch_entry.get("star_credits", 0))))
		var m_dust: int = int(roundf(float(ch_entry.get("entropy_dust", 0))))
		var m_qty: int = int(roundf(float(ch_entry.get("material_qty", 0))))
		var m_cores: int = int(roundf(float(ch_entry.get("singularity_cores", 0))))
		wallet["star_credits"] = int(wallet["star_credits"]) + m_cred
		wallet["entropy_dust"] = int(wallet["entropy_dust"]) + m_dust
		wallet["singularity_cores"] = int(wallet["singularity_cores"]) + m_cores
		total_credits_earned += m_cred

		var pmat: Dictionary = gd.get_planet_material_for_planet(pid)
		var mat_id: String = str(pmat.get("id", ""))
		if mat_id != "":
			add_material(wallet, mat_id, m_qty)
			# Light explore: 1 local patrol + 1 harvest node
			var patrols: int = 1 if mode == "mainline_light" else 2
			var p_cred: int = int(roundf(float(pmat.get("patrol_credits", 25)))) * patrols
			var p_dust: int = int(roundf(float(pmat.get("patrol_dust", 15)))) * patrols
			var p_drop: int = int(roundf(float(pmat.get("patrol_drop_min", 2)))) * patrols + 1
			wallet["star_credits"] = int(wallet["star_credits"]) + p_cred
			wallet["entropy_dust"] = int(wallet["entropy_dust"]) + p_dust
			total_credits_earned += p_cred
			add_material(wallet, mat_id, p_drop)

		# 2. Completionist backtracking: sealed veins + dynamic sector alerts + crew commissions
		if mode == "completionist":
			for vp: String in visited_planets:
				var vchk: Dictionary = can_harvest_sealed_vein(gd, vp, unlocked_elements, skills, harvested_veins)
				if bool(vchk.get("ok", false)):
					harvested_veins.append(str(vchk["vein_id"]))
					add_material(wallet, str(vchk["material_id"]), int(vchk["yield_qty"]))
					wallet["entropy_dust"] = int(wallet["entropy_dust"]) + int(vchk["bonus_dust"])
					veins_opened += 1
			var alerts: Array[Dictionary] = refresh_sector_alerts(gd, visited_planets, ch, seed_val)
			for al: Dictionary in alerts:
				var al_mat: String = str(al.get("material_id", ""))
				if str(al.get("alert_type", "")) == "star_tide_surge":
					add_material(wallet, al_mat, 4)
					wallet["entropy_dust"] = int(wallet["entropy_dust"]) + int(al.get("bonus_entropy_dust", 25))
				else:
					add_material(wallet, al_mat, int(al.get("bonus_material_qty", 3)))
					wallet["singularity_cores"] = int(wallet["singularity_cores"]) + int(al.get("guaranteed_singularity_core", 1))
					var b_cred: int = int(al.get("bonus_star_credits", 55))
					wallet["star_credits"] = int(wallet["star_credits"]) + b_cred
					total_credits_earned += b_cred
				alerts_cleared += 1

			# Try completing unlocked crew commissions
			for comm_id: String in gd.crew_commission_order:
				var cred_before: int = int(wallet["star_credits"])
				var cres: Dictionary = execute_commission(gd, comm_id, wallet, completed_comms, collection, ch)
				if bool(cres.get("ok", false)):
					total_credits_spent += cred_before - int(wallet["star_credits"])

		# 3. Spend at merchant catalog (preferring mythic ultimates if completionist, then non-mythic upgrades)
		var buy_budget_this_ch: int = 1 if mode == "mainline_light" else 3
		var bought_this_ch: int = 0
		# Prioritize mythic synthesis for completionists first
		if mode == "completionist":
			for item_id: String in gd.merchant_catalog_order:
				if bought_this_ch >= buy_budget_this_ch:
					break
				var item: Dictionary = gd.get_merchant_item(item_id)
				if int(roundf(float(item.get("cost_cores", 0)))) <= 0:
					continue
				var cb: int = int(wallet["star_credits"])
				var pres: Dictionary = execute_purchase(gd, item_id, wallet, bought_counts, collection, ch)
				if bool(pres.get("ok", false)):
					total_credits_spent += cb - int(wallet["star_credits"])
					total_bought_cards += 1
					mythic_cards_crafted += 1
					bought_this_ch += 1
		for item_id: String in gd.merchant_catalog_order:
			if bought_this_ch >= buy_budget_this_ch:
				break
			var item: Dictionary = gd.get_merchant_item(item_id)
			if int(roundf(float(item.get("cost_cores", 0)))) > 0 and mode == "mainline_light":
				continue
			var cb2: int = int(wallet["star_credits"])
			var pres2: Dictionary = execute_purchase(gd, item_id, wallet, bought_counts, collection, ch)
			if bool(pres2.get("ok", false)):
				total_credits_spent += cb2 - int(wallet["star_credits"])
				total_bought_cards += 1
				bought_this_ch += 1

		chapter_snapshots.append({
			"chapter": ch,
			"credits": int(wallet["star_credits"]),
			"dust": int(wallet["entropy_dust"]),
			"cores": int(wallet["singularity_cores"]),
			"collection_copies": DeckBuilder.count_total_copies(collection),
			"unique_cards": collection.size(),
		})

	return {
		"mode": mode,
		"final_wallet": wallet,
		"total_credits_earned": total_credits_earned,
		"total_credits_spent": total_credits_spent,
		"total_bought_cards": total_bought_cards,
		"mythic_cards_crafted": mythic_cards_crafted,
		"commissions_completed": completed_comms.size(),
		"veins_opened": veins_opened,
		"alerts_cleared": alerts_cleared,
		"collection_copies": DeckBuilder.count_total_copies(collection),
		"unique_cards": collection.size(),
		"chapter_snapshots": chapter_snapshots,
	}
