class_name ExpeditionEventEngine
extends RefCounted

## v3.0 Mature Hard-Sci-Fi Tactical Campfire & Moral Dilemma Event Engine.
## - Serves all 28 multi-choice expedition dilemma events across CH01-CH14 from chapter_deep_campaigns.json
## - Validates choice affordability (credits / non-lethal HP guard)
## - Computes deterministic outcome deltas (HP, Overload, Credits, Entropy Dust, Planet Materials,
##   Blueprint Shards, Buff Flags) and tracks completed events cleanly for save persistence.

var _events_by_id: Dictionary = {}
var _events_by_chapter: Dictionary = {}
var _event_order: Array[String] = []
var _completed_events: Dictionary = {}
var _active_buff_flags: Dictionary = {}
var _loaded: bool = false


func ensure_loaded(force_reload: bool = false) -> Dictionary:
	if _loaded and not force_reload:
		return { "ok": true, "event_count": _event_order.size() }
	_events_by_id.clear()
	_events_by_chapter.clear()
	_event_order.clear()
	var res: Dictionary = ChapterCampaignDirector.ensure_loaded(force_reload)
	if not bool(res.get("ok", false)):
		return res
	for ch: Dictionary in ChapterCampaignDirector.get_all_chapters():
		var ch_num: int = int(ch.get("chapter_num", 0))
		var ch_list: Array[Dictionary] = []
		for ev_raw: Variant in (ch.get("dilemma_events", []) as Array):
			if typeof(ev_raw) != TYPE_DICTIONARY:
				continue
			var ev: Dictionary = (ev_raw as Dictionary).duplicate(true)
			ev["chapter_num"] = ch_num
			ev["planet_id"] = str(ch.get("planet_id", ""))
			var evid: String = str(ev.get("id", ""))
			if evid != "":
				_events_by_id[evid] = ev
				_event_order.append(evid)
				ch_list.append(ev)
		_events_by_chapter[ch_num] = ch_list
	_loaded = true
	return { "ok": true, "event_count": _event_order.size() }


func get_all_events() -> Array[Dictionary]:
	ensure_loaded()
	var out: Array[Dictionary] = []
	for evid: String in _event_order:
		out.append((_events_by_id[evid] as Dictionary).duplicate(true))
	return out


func get_event(event_id: String) -> Dictionary:
	ensure_loaded()
	if not _events_by_id.has(event_id):
		return {}
	return (_events_by_id[event_id] as Dictionary).duplicate(true)


func get_events_for_chapter(chapter_num: int) -> Array[Dictionary]:
	ensure_loaded()
	if not _events_by_chapter.has(chapter_num):
		return []
	var out: Array[Dictionary] = []
	for ev: Dictionary in (_events_by_chapter[chapter_num] as Array):
		out.append(ev.duplicate(true))
	return out


func get_available_events_for_chapter(chapter_num: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ev: Dictionary in get_events_for_chapter(chapter_num):
		var evid: String = str(ev.get("id", ""))
		if not is_event_completed(evid):
			out.append(ev)
	return out


func is_event_completed(event_id: String) -> bool:
	return _completed_events.has(event_id)


func has_buff_flag(flag_id: String) -> bool:
	return bool(_active_buff_flags.get(flag_id, false))


func can_select_choice(event_id: String, choice_id: String, player_state: Dictionary = {}) -> Dictionary:
	var ev: Dictionary = get_event(event_id)
	if ev.is_empty():
		return { "ok": false, "reason": "unknown_event" }
	var ch_dict: Dictionary = _find_choice(ev, choice_id)
	if ch_dict.is_empty():
		return { "ok": false, "reason": "unknown_choice" }
	var cred_delta: int = int(roundf(float(ch_dict.get("credits_delta", 0))))
	if cred_delta < 0 and player_state.has("star_credits"):
		var cur_cred: int = int(player_state.get("star_credits", 0))
		if cur_cred + cred_delta < 0:
			return { "ok": false, "reason": "insufficient_credits", "required": -cred_delta, "current": cur_cred }
	return { "ok": true, "reason": "" }


func resolve_choice(event_id: String, choice_id: String, player_state: Dictionary = {}) -> Dictionary:
	var check: Dictionary = can_select_choice(event_id, choice_id, player_state)
	if not bool(check.get("ok", false)):
		return check
	var ev: Dictionary = get_event(event_id)
	var ch_dict: Dictionary = _find_choice(ev, choice_id)

	var hp_delta: int = int(roundf(float(ch_dict.get("hp_delta", 0))))
	var ov_delta: int = int(roundf(float(ch_dict.get("overload_delta", 0))))
	var cred_delta: int = int(roundf(float(ch_dict.get("credits_delta", 0))))
	var dust_delta: int = int(roundf(float(ch_dict.get("dust_delta", 0))))
	var mat_id: String = str(ch_dict.get("material_id", ""))
	var mat_qty: int = int(roundf(float(ch_dict.get("material_qty", 0))))
	var bp_shards: int = int(roundf(float(ch_dict.get("blueprint_shards", 0))))
	var buff_flag: String = str(ch_dict.get("buff_flag", ""))

	# Non-lethal HP clamp helper when player_state provides hp / max_hp
	var resulting_hp: int = -1
	if player_state.has("hp"):
		var cur_hp: int = int(player_state.get("hp", 6500))
		var max_hp: int = maxi(cur_hp, int(player_state.get("max_hp", 6500)))
		resulting_hp = clampi(cur_hp + hp_delta, 1, max_hp)

	_completed_events[event_id] = choice_id
	if buff_flag != "":
		_active_buff_flags[buff_flag] = true

	return {
		"ok": true,
		"event_id": event_id,
		"chapter_num": int(ev.get("chapter_num", 0)),
		"choice_id": choice_id,
		"hp_delta": hp_delta,
		"resulting_hp": resulting_hp,
		"overload_delta": ov_delta,
		"credits_delta": cred_delta,
		"dust_delta": dust_delta,
		"material_id": mat_id,
		"material_qty": mat_qty,
		"blueprint_shards": bp_shards,
		"buff_flag": buff_flag,
		"outcome": str(ch_dict.get("outcome", "")),
	}


func _find_choice(ev: Dictionary, choice_id: String) -> Dictionary:
	for c_raw: Variant in (ev.get("choices", []) as Array):
		if typeof(c_raw) != TYPE_DICTIONARY:
			continue
		var c: Dictionary = c_raw as Dictionary
		if str(c.get("id", "")) == choice_id:
			return c
	return {}


func to_dict() -> Dictionary:
	return {
		"completed_events": _completed_events.duplicate(true),
		"active_buff_flags": _active_buff_flags.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	_completed_events = (data.get("completed_events", {}) as Dictionary).duplicate(true)
	_active_buff_flags = (data.get("active_buff_flags", {}) as Dictionary).duplicate(true)
