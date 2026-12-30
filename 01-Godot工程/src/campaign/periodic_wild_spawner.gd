class_name PeriodicWildSpawner
extends RefCounted

## v3.0 Periodic Respawning Roaming Wild Monster Ecosystem (Requirement ⑧).
## - Maintains 3 active roaming monster spawn slots per planetary Wild Hunting Ground (CH01-CH14)
## - Deterministic real-time (90s timer) AND battle/zone-transition (1 cycle) respawn mechanics
## - Escalating Combo Hunt Rewards (star_credits, entropy_dust, Planet Tier-2 Specialty, Card Blueprint Shards)
## - Collecting 3 Blueprint Shards for a card automatically assembles an unowned card!
## - Every 3rd sector clear triggers an Apex Mutated Alpha Spawn (异变霸主野怪) with elevated stats
##   and a guaranteed Rare Card + Singularity Core drop!

const WILD_EXPEDITIONS_PATH: String = "res://data/wild_expeditions.json"
const DEFAULT_RESPAWN_SECONDS: float = 90.0
const DEFAULT_RESPAWN_BATTLES: int = 1
const DEFAULT_APEX_TRIGGER_CLEARS: int = 3
const SHARDS_PER_BLUEPRINT_CARD: int = 3

var _sector_configs: Dictionary = {}
var _sector_states: Dictionary = {}
var _blueprint_shards: Dictionary = {}
var _assembled_cards: Array[String] = []
var _total_wild_victories: int = 0
var _total_apex_victories: int = 0
var _config_loaded: bool = false


func ensure_loaded(force_reload: bool = false) -> Dictionary:
	if _config_loaded and not force_reload:
		return { "ok": true, "sector_count": _sector_configs.size() }
	_sector_configs.clear()
	if not FileAccess.file_exists(WILD_EXPEDITIONS_PATH):
		return { "ok": false, "error": "Missing " + WILD_EXPEDITIONS_PATH }
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(WILD_EXPEDITIONS_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return { "ok": false, "error": "Invalid JSON in " + WILD_EXPEDITIONS_PATH }
	var doc: Dictionary = parsed as Dictionary
	for s_raw: Variant in (doc.get("sectors", []) as Array):
		if typeof(s_raw) != TYPE_DICTIONARY:
			continue
		var sec: Dictionary = s_raw as Dictionary
		var sid: String = str(sec.get("id", ""))
		if sid == "":
			continue
		var ps: Variant = sec.get("periodic_spawns", null)
		if typeof(ps) != TYPE_DICTIONARY:
			ps = sec.get("return_periodic_spawns", null)
		if typeof(ps) != TYPE_DICTIONARY:
			continue
		var cfg: Dictionary = (ps as Dictionary).duplicate(true)
		cfg["wild_area_id"] = sid
		cfg["planet_id"] = str(sec.get("planet_id", ""))
		cfg["material_id"] = str(sec.get("material_id", ""))
		cfg["start_weather"] = str(sec.get("start_weather", "calm"))
		_sector_configs[sid] = cfg
	_config_loaded = true
	return { "ok": true, "sector_count": _sector_configs.size() }


func get_configured_sector_ids() -> Array[String]:
	ensure_loaded()
	var out: Array[String] = []
	for k: Variant in _sector_configs.keys():
		out.append(str(k))
	out.sort()
	return out


func ensure_sector(wild_area_id: String) -> Dictionary:
	ensure_loaded()
	if not _sector_configs.has(wild_area_id):
		return {}
	if _sector_states.has(wild_area_id):
		return _sector_states[wild_area_id] as Dictionary
	var cfg: Dictionary = _sector_configs[wild_area_id] as Dictionary
	var respawn_sec: float = float(cfg.get("respawn_seconds", DEFAULT_RESPAWN_SECONDS))
	var slots: Array[Dictionary] = []
	for sl_raw: Variant in (cfg.get("spawn_slots", []) as Array):
		if typeof(sl_raw) != TYPE_DICTIONARY:
			continue
		var sl: Dictionary = sl_raw as Dictionary
		var p_arr: Array = sl.get("pos", [1360, 560]) as Array
		var pos_v: Vector2 = Vector2(float(p_arr[0]), float(p_arr[1])) if p_arr.size() >= 2 else Vector2(1360.0, 560.0)
		var base_enc: String = str(sl.get("encounter_id", ""))
		var base_lbl: String = str(sl.get("label", "周期野怪"))
		slots.append({
			"slot_index": int(roundf(float(sl.get("slot_index", slots.size())))),
			"id": str(sl.get("id", "slot_%d" % slots.size())),
			"pos": pos_v,
			"encounter_id": base_enc,
			"base_encounter_id": base_enc,
			"label": base_lbl,
			"base_label": base_lbl,
			"active": true,
			"is_apex": false,
			"cooldown_remaining_sec": 0.0,
			"cooldown_battles": 0,
			"respawn_seconds": respawn_sec,
			"clear_count": 0,
		})
	var state: Dictionary = {
		"wild_area_id": wild_area_id,
		"chapter_num": int(roundf(float(cfg.get("chapter_num", 1)))),
		"sector_clears": 0,
		"combo_streak": 0,
		"pending_apex_spawn": false,
		"slots": slots,
	}
	_sector_states[wild_area_id] = state
	return state


func get_slots(wild_area_id: String) -> Array[Dictionary]:
	var st: Dictionary = ensure_sector(wild_area_id)
	if st.is_empty():
		return []
	var out: Array[Dictionary] = []
	for s: Dictionary in (st["slots"] as Array):
		out.append(s.duplicate(true))
	return out


func get_active_slots(wild_area_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in get_slots(wild_area_id):
		if bool(s.get("active", false)):
			out.append(s)
	return out


func get_respawn_progress(wild_area_id: String, slot_idx: int) -> float:
	var st: Dictionary = ensure_sector(wild_area_id)
	if st.is_empty():
		return 0.0
	var slots: Array = st["slots"] as Array
	if slot_idx < 0 or slot_idx >= slots.size():
		return 0.0
	var sl: Dictionary = slots[slot_idx] as Dictionary
	if bool(sl.get("active", false)):
		return 1.0
	var total: float = maxf(1.0, float(sl.get("respawn_seconds", DEFAULT_RESPAWN_SECONDS)))
	var rem: float = clampf(float(sl.get("cooldown_remaining_sec", 0.0)), 0.0, total)
	return clampf(1.0 - rem / total, 0.0, 1.0)


func has_active_apex(wild_area_id: String) -> bool:
	var st: Dictionary = ensure_sector(wild_area_id)
	if st.is_empty():
		return false
	for sl_raw: Variant in (st["slots"] as Array):
		var sl: Dictionary = sl_raw as Dictionary
		if bool(sl.get("active", false)) and bool(sl.get("is_apex", false)):
			return true
	return false


## Advance real-time respawn timers. Returns an array of newly respawned slot snapshots.
func tick(delta_sec: float, target_wild_area_id: String = "") -> Array[Dictionary]:
	if delta_sec <= 0.0:
		return []
	ensure_loaded()
	var respawned: Array[Dictionary] = []
	var keys: Array = [target_wild_area_id] if target_wild_area_id != "" else _sector_states.keys()
	for k_var: Variant in keys:
		var sid: String = str(k_var)
		if not _sector_states.has(sid):
			continue
		var st: Dictionary = _sector_states[sid] as Dictionary
		var cfg: Dictionary = _sector_configs.get(sid, {}) as Dictionary
		for sl_raw: Variant in (st["slots"] as Array):
			var sl: Dictionary = sl_raw as Dictionary
			if bool(sl.get("active", false)):
				continue
			var rem: float = maxf(0.0, float(sl.get("cooldown_remaining_sec", 0.0)) - delta_sec)
			sl["cooldown_remaining_sec"] = rem
			if rem <= 0.0:
				_activate_slot(st, cfg, sl)
				respawned.append(sl.duplicate(true))
	return respawned


## Step/battle-driven respawn cycle: completing a battle or zone transition decrements cooldown_battles.
func on_battle_completed(target_wild_area_id: String = "") -> Array[Dictionary]:
	return _advance_cycle(target_wild_area_id)


func on_zone_transition(target_wild_area_id: String = "") -> Array[Dictionary]:
	return _advance_cycle(target_wild_area_id)


func _advance_cycle(target_wild_area_id: String) -> Array[Dictionary]:
	ensure_loaded()
	var respawned: Array[Dictionary] = []
	var keys: Array = [target_wild_area_id] if target_wild_area_id != "" else _sector_states.keys()
	for k_var: Variant in keys:
		var sid: String = str(k_var)
		if not _sector_states.has(sid):
			continue
		var st: Dictionary = _sector_states[sid] as Dictionary
		var cfg: Dictionary = _sector_configs.get(sid, {}) as Dictionary
		for sl_raw: Variant in (st["slots"] as Array):
			var sl: Dictionary = sl_raw as Dictionary
			if bool(sl.get("active", false)):
				continue
			var cb: int = maxi(0, int(sl.get("cooldown_battles", 1)) - 1)
			sl["cooldown_battles"] = cb
			if cb <= 0:
				_activate_slot(st, cfg, sl)
				respawned.append(sl.duplicate(true))
	return respawned


func _activate_slot(st: Dictionary, cfg: Dictionary, sl: Dictionary) -> void:
	sl["active"] = true
	sl["cooldown_remaining_sec"] = 0.0
	sl["cooldown_battles"] = 0
	var want_apex: bool = bool(st.get("pending_apex_spawn", false)) and not has_active_apex(str(st.get("wild_area_id", "")))
	if want_apex:
		st["pending_apex_spawn"] = false
		sl["is_apex"] = true
		sl["encounter_id"] = str(cfg.get("apex_encounter_id", sl.get("base_encounter_id", "")))
		sl["label"] = str(cfg.get("apex_label", "异变霸主野怪"))
	else:
		sl["is_apex"] = false
		sl["encounter_id"] = str(sl.get("base_encounter_id", ""))
		sl["label"] = str(sl.get("base_label", "周期野怪"))


func get_battle_opts_for_slot(wild_area_id: String, slot_idx: int) -> Dictionary:
	var st: Dictionary = ensure_sector(wild_area_id)
	if st.is_empty():
		return {}
	var cfg: Dictionary = _sector_configs.get(wild_area_id, {}) as Dictionary
	var slots: Array = st["slots"] as Array
	if slot_idx < 0 or slot_idx >= slots.size():
		return {}
	var sl: Dictionary = slots[slot_idx] as Dictionary
	var is_apex: bool = bool(sl.get("is_apex", false))
	return {
		"start_weather": str(cfg.get("start_weather", "calm")),
		"enemy_hp_mult_pct": 120 if is_apex else 100,
		"enemy_dmg_mult_pct": 115 if is_apex else 100,
		"is_apex_wild": is_apex,
		"wild_slot_index": slot_idx,
		"wild_area_id": wild_area_id,
	}


## Record defeating a roaming monster slot: starts respawn cycle, escalates Combo Hunt Rewards,
## accumulates Blueprint Shards (3 shards -> assembles unowned card!), and triggers Apex Mutated Alpha on every 3rd clear!
func record_slot_victory(
	wild_area_id: String,
	slot_idx: int,
	owned_cards: Array = []
) -> Dictionary:
	var st: Dictionary = ensure_sector(wild_area_id)
	if st.is_empty():
		return { "ok": false, "reason": "unknown_sector" }
	var cfg: Dictionary = _sector_configs.get(wild_area_id, {}) as Dictionary
	var slots: Array = st["slots"] as Array
	if slot_idx < 0 or slot_idx >= slots.size():
		return { "ok": false, "reason": "invalid_slot" }
	var sl: Dictionary = slots[slot_idx] as Dictionary
	if not bool(sl.get("active", false)):
		return { "ok": false, "reason": "slot_on_cooldown" }

	var was_apex: bool = bool(sl.get("is_apex", false))
	var ch_num: int = int(st.get("chapter_num", 1))
	var respawn_sec: float = float(cfg.get("respawn_seconds", DEFAULT_RESPAWN_SECONDS))
	var respawn_bat: int = int(roundf(float(cfg.get("respawn_battles", DEFAULT_RESPAWN_BATTLES))))
	var apex_every: int = maxi(1, int(roundf(float(cfg.get("apex_trigger_clears", DEFAULT_APEX_TRIGGER_CLEARS)))))

	# Put slot on respawn cooldown
	sl["active"] = false
	sl["is_apex"] = false
	sl["cooldown_remaining_sec"] = respawn_sec
	sl["cooldown_battles"] = respawn_bat
	sl["clear_count"] = int(sl.get("clear_count", 0)) + 1

	st["sector_clears"] = int(st.get("sector_clears", 0)) + 1
	st["combo_streak"] = int(st.get("combo_streak", 0)) + 1
	_total_wild_victories += 1
	if was_apex:
		_total_apex_victories += 1

	var combo: int = int(st["combo_streak"])
	var combo_mult: float = 1.0 + float(mini(combo - 1, 5)) * 0.25
	var base_credits: int = (120 if was_apex else 50) + ch_num * (12 if was_apex else 6)
	var base_dust: int = (65 if was_apex else 25) + ch_num * (6 if was_apex else 3)
	var credits: int = int(roundf(float(base_credits) * combo_mult))
	var dust: int = int(roundf(float(base_dust) * combo_mult))
	var mat_id: String = str(cfg.get("material_id", ""))
	var mat_qty: int = (3 if was_apex else 1) + (1 if combo >= 3 else 0)

	# Blueprint Shard accumulation & automatic unowned card assembly
	var pool: Array = cfg.get("blueprint_shard_pool", []) as Array
	var target_bp_card: String = _pick_unowned_card(pool, owned_cards)
	var shards_gained: int = 2 if was_apex else 1
	var assembled_card: String = ""
	if target_bp_card != "":
		var cur_shards: int = int(_blueprint_shards.get(target_bp_card, 0)) + shards_gained
		if cur_shards >= SHARDS_PER_BLUEPRINT_CARD:
			cur_shards -= SHARDS_PER_BLUEPRINT_CARD
			assembled_card = target_bp_card
			if not _assembled_cards.has(assembled_card):
				_assembled_cards.append(assembled_card)
		_blueprint_shards[target_bp_card] = cur_shards

	# Guaranteed Apex Mutated Alpha drop: Rare Card + Singularity Core
	var apex_rare_card: String = ""
	var singularity_cores: int = 0
	if was_apex:
		singularity_cores = 1
		if not pool.is_empty():
			apex_rare_card = _pick_unowned_card(pool, owned_cards, assembled_card)
			if apex_rare_card == "":
				apex_rare_card = str(pool[pool.size() - 1])

	# Every 3rd clear triggers Apex Mutated Alpha on next respawn (and notifies UI!)
	var apex_triggered: bool = false
	if (not was_apex) and (int(st["sector_clears"]) % apex_every == 0):
		st["pending_apex_spawn"] = true
		apex_triggered = true

	return {
		"ok": true,
		"wild_area_id": wild_area_id,
		"slot_index": slot_idx,
		"was_apex": was_apex,
		"combo_streak": combo,
		"combo_mult": combo_mult,
		"sector_clears": int(st["sector_clears"]),
		"star_credits": credits,
		"entropy_dust": dust,
		"material_id": mat_id,
		"material_qty": mat_qty,
		"blueprint_card_id": target_bp_card,
		"blueprint_shards_gained": shards_gained,
		"blueprint_shards_total": int(_blueprint_shards.get(target_bp_card, 0)),
		"assembled_card_id": assembled_card,
		"apex_rare_card_id": apex_rare_card,
		"singularity_cores": singularity_cores,
		"apex_triggered_for_next_respawn": apex_triggered,
		"respawn_seconds": respawn_sec,
	}


func _pick_unowned_card(pool: Array, owned_cards: Array, exclude_id: String = "") -> String:
	for c_var: Variant in pool:
		var cid: String = str(c_var)
		if cid == "" or cid == exclude_id:
			continue
		if (not owned_cards.has(cid)) and (not _assembled_cards.has(cid)):
			return cid
	if not pool.is_empty():
		return str(pool[0])
	return ""


func get_blueprint_shards(card_id: String) -> int:
	return int(_blueprint_shards.get(card_id, 0))


func get_assembled_cards() -> Array[String]:
	return _assembled_cards.duplicate()


func to_dict() -> Dictionary:
	var ser_sectors: Dictionary = {}
	for sid: Variant in _sector_states.keys():
		var st: Dictionary = (_sector_states[sid] as Dictionary).duplicate(true)
		var ser_slots: Array = []
		for sl_raw: Variant in (st.get("slots", []) as Array):
			var sl: Dictionary = (sl_raw as Dictionary).duplicate(true)
			var p: Variant = sl.get("pos", Vector2.ZERO)
			if p is Vector2:
				sl["pos"] = [p.x, p.y]
			ser_slots.append(sl)
		st["slots"] = ser_slots
		ser_sectors[str(sid)] = st
	return {
		"sector_states": ser_sectors,
		"blueprint_shards": _blueprint_shards.duplicate(true),
		"assembled_cards": _assembled_cards.duplicate(),
		"total_wild_victories": _total_wild_victories,
		"total_apex_victories": _total_apex_victories,
	}


func from_dict(data: Dictionary) -> void:
	ensure_loaded()
	_sector_states.clear()
	var raw_sec: Variant = data.get("sector_states", {})
	if typeof(raw_sec) == TYPE_DICTIONARY:
		for sid: Variant in (raw_sec as Dictionary).keys():
			var st: Dictionary = ((raw_sec as Dictionary)[sid] as Dictionary).duplicate(true)
			var slots: Array[Dictionary] = []
			for sl_raw: Variant in (st.get("slots", []) as Array):
				if typeof(sl_raw) != TYPE_DICTIONARY:
					continue
				var sl: Dictionary = (sl_raw as Dictionary).duplicate(true)
				var p: Variant = sl.get("pos", [1360, 560])
				if typeof(p) == TYPE_ARRAY and (p as Array).size() >= 2:
					sl["pos"] = Vector2(float((p as Array)[0]), float((p as Array)[1]))
				slots.append(sl)
			st["slots"] = slots
			_sector_states[str(sid)] = st
	_blueprint_shards = (data.get("blueprint_shards", {}) as Dictionary).duplicate(true)
	_assembled_cards = []
	for c_var: Variant in (data.get("assembled_cards", []) as Array):
		_assembled_cards.append(str(c_var))
	_total_wild_victories = int(data.get("total_wild_victories", 0))
	_total_apex_victories = int(data.get("total_apex_victories", 0))
