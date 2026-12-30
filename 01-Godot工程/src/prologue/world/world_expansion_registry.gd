class_name WorldExpansionRegistry
extends RefCounted

## Data loader & pure gameplay state facade for v2.0 World Expansion:
## - 14 Planetary Wild Expedition Sectors (res://data/wild_expeditions.json)
## - 8 Interwoven Crew Side-Story Chains / 24 Stages (res://data/crew_side_quests.json)
## - Specialty Vein harvesting with 2x Star-Tide Surge & battle/chapter anti-spam cooldown
## - Metroidvania Sealed Vein unlocking via EconomyEngine
## - Repeatable Wild Patrol & Elite Bounty battle payload generation + victory settlement
## - Decoupled persistent state stored cleanly in PrologueStateManager flags & wallet

const WILD_EXPEDITIONS_PATH: String = "res://data/wild_expeditions.json"
const CREW_SIDE_QUESTS_PATH: String = "res://data/crew_side_quests.json"

const PINK_PLANET_SPHERE_PATH: String = "res://assets/art/v2_commercial/pink_planet/pink_planet_sphere.png"
const PINK_PLANET_EXPLORE_MAIN_PATH: String = "res://assets/art/v2_commercial/pink_planet/pink_planet_explore_main.png"
const PINK_PLANET_EXPLORE_WILD_PATH: String = "res://assets/art/v2_commercial/pink_planet/pink_planet_explore_wild.png"
const PINK_PLANET_BATTLE_DECK_PATH: String = "res://assets/art/v2_commercial/pink_planet/pink_planet_battle_deck.png"

const ELEMENT_NAMES_ZH: Dictionary = {
	"kinetic": "动能",
	"thermal": "热能",
	"gravity": "重力",
	"electromagnetic": "电磁",
	"pressure": "气压",
	"radiation": "辐射",
	"biochemical": "生化",
}

static var _wild_doc: Dictionary = {}
static var _sectors_by_id: Dictionary = {}
static var _sectors_by_planet: Dictionary = {}
static var _sectors_by_hub: Dictionary = {}
static var _sector_order: Array[String] = []

static var _quests_doc: Dictionary = {}
static var _quests_by_id: Dictionary = {}
static var _quest_order: Array[String] = []
static var _loaded: bool = false


static func clear_cache() -> void:
	_wild_doc = {}
	_sectors_by_id = {}
	_sectors_by_planet = {}
	_sectors_by_hub = {}
	_sector_order = []
	_quests_doc = {}
	_quests_by_id = {}
	_quest_order = []
	_loaded = false


static func ensure_loaded(force_reload: bool = false) -> Dictionary:
	if _loaded and not force_reload:
		return { "ok": true, "errors": [] as Array[String] }
	clear_cache()
	var errors: Array[String] = []

	if not FileAccess.file_exists(WILD_EXPEDITIONS_PATH):
		errors.append("Missing %s" % WILD_EXPEDITIONS_PATH)
	else:
		var parsed_w: Variant = JSON.parse_string(FileAccess.get_file_as_string(WILD_EXPEDITIONS_PATH))
		if typeof(parsed_w) != TYPE_DICTIONARY:
			errors.append("Invalid JSON dictionary: %s" % WILD_EXPEDITIONS_PATH)
		else:
			_wild_doc = parsed_w as Dictionary
			for s_raw: Variant in (_wild_doc.get("sectors", []) as Array):
				if typeof(s_raw) != TYPE_DICTIONARY:
					continue
				var sec: Dictionary = s_raw as Dictionary
				var sid: String = str(sec.get("id", ""))
				var pid: String = str(sec.get("planet_id", ""))
				var hub_id: String = str(sec.get("hub_area_id", ""))
				if sid != "":
					_sectors_by_id[sid] = sec
					_sector_order.append(sid)
				if pid != "":
					_sectors_by_planet[pid] = sec
				if hub_id != "":
					_sectors_by_hub[hub_id] = sec

	if not FileAccess.file_exists(CREW_SIDE_QUESTS_PATH):
		errors.append("Missing %s" % CREW_SIDE_QUESTS_PATH)
	else:
		var parsed_q: Variant = JSON.parse_string(FileAccess.get_file_as_string(CREW_SIDE_QUESTS_PATH))
		if typeof(parsed_q) != TYPE_DICTIONARY:
			errors.append("Invalid JSON dictionary: %s" % CREW_SIDE_QUESTS_PATH)
		else:
			_quests_doc = parsed_q as Dictionary
			for q_raw: Variant in (_quests_doc.get("quests", []) as Array):
				if typeof(q_raw) != TYPE_DICTIONARY:
					continue
				var q: Dictionary = q_raw as Dictionary
				var qid: String = str(q.get("id", ""))
				if qid != "":
					_quests_by_id[qid] = q
					_quest_order.append(qid)

	_loaded = errors.is_empty()
	return { "ok": errors.is_empty(), "errors": errors }


static func get_all_sectors() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for sid: String in _sector_order:
		out.append((_sectors_by_id[sid] as Dictionary).duplicate(true))
	return out


static func get_sector_by_id(wild_area_id: String) -> Dictionary:
	ensure_loaded()
	if not _sectors_by_id.has(wild_area_id):
		return {}
	return (_sectors_by_id[wild_area_id] as Dictionary).duplicate(true)


static func get_sector_for_planet(planet_id: String) -> Dictionary:
	ensure_loaded()
	if not _sectors_by_planet.has(planet_id):
		return {}
	return (_sectors_by_planet[planet_id] as Dictionary).duplicate(true)


static func get_sector_for_hub_area(hub_area_id: String) -> Dictionary:
	ensure_loaded()
	if not _sectors_by_hub.has(hub_area_id):
		return {}
	return (_sectors_by_hub[hub_area_id] as Dictionary).duplicate(true)


static func get_pink_planet_art_paths() -> Dictionary:
	ensure_loaded()
	return (_wild_doc.get("pink_planet_art", {
		"planet_id": "toi_700_d",
		"sphere": PINK_PLANET_SPHERE_PATH,
		"explore_main": PINK_PLANET_EXPLORE_MAIN_PATH,
		"explore_wild": PINK_PLANET_EXPLORE_WILD_PATH,
		"battle_deck": PINK_PLANET_BATTLE_DECK_PATH,
	}) as Dictionary).duplicate(true)


static func resolve_guarded_art_path(preferred_path: String, fallback_path: String) -> String:
	if preferred_path != "" and ResourceLoader.exists(preferred_path):
		return preferred_path
	return fallback_path


static func get_all_crew_quests() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for qid: String in _quest_order:
		out.append((_quests_by_id[qid] as Dictionary).duplicate(true))
	return out


static func get_crew_quest(quest_id: String) -> Dictionary:
	ensure_loaded()
	if not _quests_by_id.has(quest_id):
		return {}
	return (_quests_by_id[quest_id] as Dictionary).duplicate(true)


static func get_quest_stages_for_wild_area(wild_area_id: String) -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for qid: String in _quest_order:
		var q: Dictionary = _quests_by_id[qid] as Dictionary
		for st_raw: Variant in (q.get("stages", []) as Array):
			if typeof(st_raw) != TYPE_DICTIONARY:
				continue
			var st: Dictionary = st_raw as Dictionary
			if str(st.get("wild_area_id", "")) == wild_area_id:
				var entry: Dictionary = st.duplicate(true)
				entry["quest_id"] = qid
				entry["crew_id"] = str(q.get("crew_id", ""))
				entry["crew_name"] = str(q.get("crew_name", ""))
				entry["quest_title"] = str(q.get("title", ""))
				entry["perk_id"] = str(q.get("perk_id", ""))
				entry["perk_name"] = str(q.get("perk_name", ""))
				entry["requires_flag"] = str(q.get("requires_flag", ""))
				out.append(entry)
	return out


# ---------------------------------------------------------------------------
# Sector Alerts & Anti-Spam Cooldown Epoch
# ---------------------------------------------------------------------------

static func get_active_sector_alert(p_state: PrologueStateManager, planet_id: String) -> Dictionary:
	if p_state == null or planet_id == "":
		return {}
	for al_raw: Variant in p_state.sector_alerts:
		if typeof(al_raw) != TYPE_DICTIONARY:
			continue
		var al: Dictionary = al_raw as Dictionary
		if str(al.get("planet_id", "")) == planet_id and not bool(al.get("completed", false)):
			return al.duplicate(true)
	return {}


static func has_active_alert_type(p_state: PrologueStateManager, planet_id: String, alert_type: String) -> bool:
	var al: Dictionary = get_active_sector_alert(p_state, planet_id)
	return not al.is_empty() and str(al.get("alert_type", "")) == alert_type


static func get_harvest_epoch(p_state: PrologueStateManager) -> String:
	if p_state == null:
		return "0:0:0"
	var wild_wins: int = int(p_state.get_flag("v2_wild_battle_epoch", 0))
	var story_wins: int = p_state.battles_won.size()
	var ch_epoch: int = int(p_state.get_flag("v2_chapter_transition_epoch", 0))
	return "%d:%d:%d" % [wild_wins, story_wins, ch_epoch]


static func notify_chapter_transition(p_state: PrologueStateManager) -> void:
	if p_state == null:
		return
	var cur: int = int(p_state.get_flag("v2_chapter_transition_epoch", 0))
	p_state.set_flag("v2_chapter_transition_epoch", cur + 1)


static func is_vein_on_cooldown(p_state: PrologueStateManager, vein_id: String) -> bool:
	if p_state == null or vein_id == "":
		return false
	var last_ep: String = str(p_state.get_flag("v2_vein_epoch_" + vein_id, ""))
	if last_ep == "":
		return false
	return last_ep == get_harvest_epoch(p_state)


# ---------------------------------------------------------------------------
# 1. Specialty Vein Harvesting (1x normal, 2x Star-Tide Surge, Battle Cooldown)
# ---------------------------------------------------------------------------

static func harvest_specialty_vein(
	p_state: PrologueStateManager,
	gd: GameData,
	planet_id: String,
	vein_id: String,
	base_yield: int = 2
) -> Dictionary:
	if p_state == null or gd == null:
		return { "ok": false, "reason": "missing_context" }
	if is_vein_on_cooldown(p_state, vein_id):
		return {
			"ok": false,
			"reason": "cooldown_active",
			"vein_id": vein_id,
			"hint": "该矿脉处于再生冷却期，完成一次野区巡猎或主线推进后即可再次采集。",
		}
	var pmat: Dictionary = gd.get_planet_material_for_planet(planet_id)
	var mat_id: String = str(pmat.get("id", ""))
	if mat_id == "":
		return { "ok": false, "reason": "unknown_planet", "planet_id": planet_id }

	var alert: Dictionary = get_active_sector_alert(p_state, planet_id)
	var is_surge: bool = (not alert.is_empty() and str(alert.get("alert_type", "")) == "star_tide_surge")
	var mult: int = maxi(1, int(roundf(float(alert.get("yield_mult", 2))))) if is_surge else 1
	var final_qty: int = maxi(1, base_yield) * mult
	var bonus_dust: int = int(roundf(float(alert.get("bonus_entropy_dust", 25)))) if is_surge else 8

	p_state.add_planet_material(mat_id, final_qty)
	p_state.entropy_dust += bonus_dust
	p_state.set_flag("v2_vein_epoch_" + vein_id, get_harvest_epoch(p_state))
	var total_harvests: int = int(p_state.get_flag("v2_total_vein_harvests", 0))
	p_state.set_flag("v2_total_vein_harvests", total_harvests + 1)

	return {
		"ok": true,
		"kind": "specialty_vein",
		"vein_id": vein_id,
		"planet_id": planet_id,
		"material_id": mat_id,
		"material_name": str(pmat.get("name", mat_id)),
		"base_yield": base_yield,
		"yield_mult": mult,
		"qty": final_qty,
		"bonus_dust": bonus_dust,
		"surge_active": is_surge,
	}


# ---------------------------------------------------------------------------
# 2. Metroidvania Sealed Vein Unlocking (Wired Directly to EconomyEngine)
# ---------------------------------------------------------------------------

static func get_sealed_vein_lock_hint(check_res: Dictionary, gd: GameData, planet_id: String) -> String:
	var pmat: Dictionary = gd.get_planet_material_for_planet(planet_id) if gd != null else {}
	var vdef: Dictionary = pmat.get("sealed_vein", {}) as Dictionary
	var reason: String = str(check_res.get("reason", ""))
	if reason == "already_harvested":
		return "该深层封锁矿脉已被破障采空。"
	if reason == "missing_element":
		var req_el: String = str(check_res.get("requires_element", ""))
		var el_zh: String = str(ELEMENT_NAMES_ZH.get(req_el, req_el))
		return "封锁矿脉需掌握【%s】元素后返航破障开启。" % el_zh
	if reason == "missing_skill":
		var req_sk: String = str(check_res.get("requires_skill", ""))
		return "封锁矿脉需点亮科技节点【%s】后返航破障开启。" % req_sk
	var desc: String = str(vdef.get("desc", ""))
	return desc if desc != "" else "当前尚不满足深层封锁矿脉破障条件。"


static func harvest_sealed_vein(
	p_state: PrologueStateManager,
	gd: GameData,
	planet_id: String
) -> Dictionary:
	if p_state == null or gd == null:
		return { "ok": false, "reason": "missing_context" }
	var chk: Dictionary = EconomyEngine.can_harvest_sealed_vein(
		gd,
		planet_id,
		p_state.get_unlocked_elements(),
		p_state.skills,
		p_state.sealed_veins_harvested
	)
	if not bool(chk.get("ok", false)):
		var out_err: Dictionary = chk.duplicate(true)
		out_err["lock_hint"] = get_sealed_vein_lock_hint(chk, gd, planet_id)
		return out_err

	var vid: String = str(chk.get("vein_id", ""))
	var mat_id: String = str(chk.get("material_id", ""))
	var qty: int = int(chk.get("yield_qty", 4))
	var dust: int = int(chk.get("bonus_dust", 30))

	p_state.sealed_veins_harvested.append(vid)
	p_state.add_planet_material(mat_id, qty)
	p_state.entropy_dust += dust
	p_state.set_flag("v2_sealed_lore_" + vid, true)

	var sec: Dictionary = get_sector_for_planet(planet_id)
	var sv_sec: Dictionary = sec.get("sealed_vein", {}) as Dictionary
	var lore_log: String = str(sv_sec.get("lore_log", ""))
	var pmat: Dictionary = gd.get_planet_material_for_planet(planet_id)

	return {
		"ok": true,
		"kind": "sealed_vein",
		"planet_id": planet_id,
		"vein_id": vid,
		"material_id": mat_id,
		"material_name": str(pmat.get("name", mat_id)),
		"qty": qty,
		"bonus_dust": dust,
		"lore_log": lore_log,
	}


# ---------------------------------------------------------------------------
# 3. Repeatable Wild Patrol & Elite Bounty Trigger + Reward Settlement
# ---------------------------------------------------------------------------

static func build_wild_patrol_payload(
	p_state: PrologueStateManager,
	gd: GameData,
	planet_id: String,
	force_elite: bool = false
) -> Dictionary:
	ensure_loaded()
	var sec: Dictionary = get_sector_for_planet(planet_id)
	if sec.is_empty():
		return { "ok": false, "reason": "unknown_planet", "planet_id": planet_id }
	var pmat: Dictionary = gd.get_planet_material_for_planet(planet_id) if gd != null else {}
	var alert: Dictionary = get_active_sector_alert(p_state, planet_id)
	var alert_type: String = str(alert.get("alert_type", ""))
	var is_elite: bool = force_elite or (alert_type == "elite_bounty")
	var is_surge: bool = (alert_type == "star_tide_surge")

	var enc_id: String = str(sec.get("elite_encounter_id", "")) if is_elite else str(sec.get("patrol_encounter_id", ""))
	if enc_id == "":
		enc_id = str(pmat.get("patrol_encounter_id", "z1_riot_pair"))

	var base_cred: int = int(roundf(float(pmat.get("patrol_credits", 30))))
	var base_dust: int = int(roundf(float(pmat.get("patrol_dust", 20))))
	var base_mat: int = int(roundf(float(pmat.get("patrol_drop_min", 2))))
	var mat_max: int = int(roundf(float(pmat.get("patrol_drop_max", 3))))
	var mat_qty: int = clampi(base_mat, 2, maxi(2, mat_max))
	var bonus_cred: int = int(roundf(float(alert.get("bonus_star_credits", 55)))) if is_elite else 0
	var bonus_mat: int = int(roundf(float(alert.get("bonus_material_qty", 3)))) if is_elite else 0
	var cores: int = int(roundf(float(alert.get("guaranteed_singularity_core", 1)))) if is_elite else 0

	if is_surge and not is_elite:
		mat_qty *= maxi(1, int(roundf(float(alert.get("yield_mult", 2)))))
	elif is_elite:
		mat_qty += bonus_mat

	var battle_bg: String = str(sec.get("battle_bg", ""))
	var bg_override: String = str(sec.get("battle_bg_override", ""))
	if bg_override != "" and ResourceLoader.exists(bg_override):
		battle_bg = bg_override

	return {
		"ok": true,
		"planet_id": planet_id,
		"wild_area_id": str(sec.get("id", "")),
		"encounter_id": enc_id,
		"is_elite_bounty": is_elite,
		"surge_active": is_surge,
		"start_weather": str(sec.get("start_weather", "calm")),
		"battle_bg": battle_bg,
		"title": str(sec.get("elite_label", "异变悬赏首领")) if is_elite else str(sec.get("patrol_label", "游荡野怪巡猎")),
		"reward_preview": {
			"star_credits": base_cred + bonus_cred,
			"entropy_dust": base_dust + (25 if is_elite else (15 if is_surge else 0)),
			"material_id": str(pmat.get("id", str(sec.get("material_id", "")))),
			"material_name": str(pmat.get("name", "")),
			"material_qty": mat_qty,
			"singularity_cores": cores,
		},
	}


static func record_wild_patrol_victory(
	p_state: PrologueStateManager,
	gd: GameData,
	planet_id: String,
	is_elite: bool = false
) -> Dictionary:
	if p_state == null or gd == null:
		return { "ok": false, "reason": "missing_context" }
	var payload: Dictionary = build_wild_patrol_payload(p_state, gd, planet_id, is_elite)
	if not bool(payload.get("ok", false)):
		return payload
	var rew: Dictionary = payload.get("reward_preview", {}) as Dictionary
	var cred: int = int(rew.get("star_credits", 0))
	var dust: int = int(rew.get("entropy_dust", 0))
	var mat_id: String = str(rew.get("material_id", ""))
	var mat_qty: int = int(rew.get("material_qty", 0))
	var cores: int = int(rew.get("singularity_cores", 0))

	if cred > 0:
		p_state.add_shards(cred)
	if dust > 0:
		p_state.entropy_dust += dust
	if mat_id != "" and mat_qty > 0:
		p_state.add_planet_material(mat_id, mat_qty)
	if cores > 0:
		p_state.singularity_cores += cores

	# Mark matching elite_bounty alert completed so guaranteed core isn't farmed infinitely per alert
	if is_elite:
		for al_raw: Variant in p_state.sector_alerts:
			if typeof(al_raw) != TYPE_DICTIONARY:
				continue
			var al: Dictionary = al_raw as Dictionary
			if str(al.get("planet_id", "")) == planet_id and str(al.get("alert_type", "")) == "elite_bounty":
				al["completed"] = true

	# Advance battle epoch to refresh planet specialty vein cooldowns!
	var prev_epoch: int = int(p_state.get_flag("v2_wild_battle_epoch", 0))
	p_state.set_flag("v2_wild_battle_epoch", prev_epoch + 1)

	return {
		"ok": true,
		"planet_id": planet_id,
		"is_elite_bounty": is_elite,
		"star_credits": cred,
		"entropy_dust": dust,
		"material_id": mat_id,
		"material_qty": mat_qty,
		"singularity_cores": cores,
		"new_epoch": get_harvest_epoch(p_state),
	}


# ---------------------------------------------------------------------------
# 4. 8-Crew Multi-Stage Interwoven Side Quests (24 Stages)
# ---------------------------------------------------------------------------

static func _quest_stage_flag(quest_id: String, stage_index: int) -> String:
	return "v2_cquest_%s_s%d" % [quest_id, stage_index]


static func is_crew_quest_stage_done(p_state: PrologueStateManager, quest_id: String, stage_index: int) -> bool:
	if p_state == null:
		return false
	return p_state.is_flag_true(_quest_stage_flag(quest_id, stage_index))


static func get_crew_quest_completed_stages(p_state: PrologueStateManager, quest_id: String) -> int:
	if p_state == null:
		return 0
	var cnt: int = 0
	for idx: int in range(1, 4):
		if is_crew_quest_stage_done(p_state, quest_id, idx):
			cnt += 1
	return cnt


static func get_crew_quest_stage_def(quest_id: String, stage_index: int) -> Dictionary:
	var q: Dictionary = get_crew_quest(quest_id)
	if q.is_empty():
		return {}
	for st_raw: Variant in (q.get("stages", []) as Array):
		if typeof(st_raw) == TYPE_DICTIONARY:
			var st: Dictionary = st_raw as Dictionary
			if int(roundf(float(st.get("stage_index", 0)))) == stage_index:
				return st.duplicate(true)
	return {}


static func is_story_flag_satisfied(p_state: PrologueStateManager, req_flag: String) -> bool:
	if req_flag == "" or p_state == null:
		return true
	if p_state.is_flag_true(req_flag):
		return true
	# Rescue of Lin Yan in CH03 is satisfied by any canonical rescue/join/CH03-complete flag
	if req_flag == "ch3_linyan_rescued":
		return p_state.is_flag_true("crew_linyan_joined") or p_state.is_flag_true("ch3_proxima_complete")
	return false


static func can_trigger_crew_quest_stage(
	p_state: PrologueStateManager,
	quest_id: String,
	stage_index: int,
	current_chapter: int = 99,
	enforce_story_flags: bool = false
) -> Dictionary:
	var q: Dictionary = get_crew_quest(quest_id)
	if q.is_empty():
		return { "ok": false, "reason": "unknown_quest" }
	var st: Dictionary = get_crew_quest_stage_def(quest_id, stage_index)
	if st.is_empty():
		return { "ok": false, "reason": "unknown_stage" }
	if p_state != null and is_crew_quest_stage_done(p_state, quest_id, stage_index):
		return { "ok": false, "reason": "already_completed" }
	var req_ch: int = int(roundf(float(st.get("chapter_num", 0))))
	if current_chapter < req_ch:
		return { "ok": false, "reason": "chapter_locked", "required_chapter": req_ch }
	var req_flag: String = str(q.get("requires_flag", ""))
	if enforce_story_flags and req_flag != "" and p_state != null and not is_story_flag_satisfied(p_state, req_flag):
		return { "ok": false, "reason": "story_flag_locked", "requires_flag": req_flag }
	var stage_req_flag: String = str(st.get("requires_flag", ""))
	if enforce_story_flags and stage_req_flag != "" and p_state != null and not is_story_flag_satisfied(p_state, stage_req_flag):
		return { "ok": false, "reason": "story_flag_locked", "requires_flag": stage_req_flag }
	if stage_index > 1 and p_state != null and not is_crew_quest_stage_done(p_state, quest_id, stage_index - 1):
		return { "ok": false, "reason": "previous_stage_incomplete", "required_stage": stage_index - 1 }
	return { "ok": true, "quest": q, "stage": st }


static func complete_crew_quest_stage(
	p_state: PrologueStateManager,
	gd: GameData,
	quest_id: String,
	stage_index: int,
	current_chapter: int = 99,
	enforce_story_flags: bool = false
) -> Dictionary:
	if p_state == null:
		return { "ok": false, "reason": "missing_state" }
	var chk: Dictionary = can_trigger_crew_quest_stage(p_state, quest_id, stage_index, current_chapter, enforce_story_flags)
	if not bool(chk.get("ok", false)):
		return chk
	var q: Dictionary = chk["quest"] as Dictionary
	var st: Dictionary = chk["stage"] as Dictionary
	var crew_id: String = str(q.get("crew_id", ""))
	var reward_card: String = str(st.get("reward_card", ""))
	var reward_mat_id: String = str(st.get("reward_material_id", ""))
	var reward_mat_qty: int = int(roundf(float(st.get("reward_material_qty", 0))))
	var reward_cred: int = int(roundf(float(st.get("reward_credits", 0))))
	var reward_dust: int = int(roundf(float(st.get("reward_dust", 0))))
	var reward_cores: int = int(roundf(float(st.get("reward_singularity_cores", 0))))

	p_state.set_flag(_quest_stage_flag(quest_id, stage_index), true)
	var card_granted: bool = false
	if reward_card != "":
		var card_valid: bool = (gd == null) or gd.cards.has(reward_card)
		if card_valid:
			card_granted = p_state.grant_collection_card(reward_card, 1)
	if reward_mat_id != "" and reward_mat_qty > 0:
		p_state.add_planet_material(reward_mat_id, reward_mat_qty)
	if reward_cred > 0:
		p_state.add_shards(reward_cred)
	if reward_dust > 0:
		p_state.entropy_dust += reward_dust
	if reward_cores > 0:
		p_state.singularity_cores += reward_cores

	var prev_tier: int = int(p_state.get_flag("v2_crew_bond_" + crew_id + "_tier", 0))
	var new_tier: int = maxi(prev_tier, stage_index)
	p_state.set_flag("v2_crew_bond_" + crew_id + "_tier", new_tier)
	var perk_unlocked: bool = (new_tier >= 3)
	if perk_unlocked:
		p_state.set_flag("v2_crew_perk_" + str(q.get("perk_id", crew_id)), true)

	return {
		"ok": true,
		"quest_id": quest_id,
		"crew_id": crew_id,
		"crew_name": str(q.get("crew_name", "")),
		"stage_index": stage_index,
		"stage_title": str(st.get("title", "")),
		"dialogue": (st.get("dialogue", []) as Array).duplicate(true),
		"reward_card": reward_card,
		"card_granted": card_granted,
		"reward_material_id": reward_mat_id,
		"reward_material_qty": reward_mat_qty,
		"reward_credits": reward_cred,
		"reward_dust": reward_dust,
		"reward_singularity_cores": reward_cores,
		"bond_tier": new_tier,
		"perk_id": str(q.get("perk_id", "")),
		"perk_name": str(q.get("perk_name", "")),
		"perk_unlocked": perk_unlocked,
	}
