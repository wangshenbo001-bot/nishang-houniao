class_name OntologyRegistry
extends RefCounted

## Read-only runtime & headless query facade for the 3 Game Ontologies:
## 1) crew_lore_graph.json (characters, survival invariants, spoiler gates, foreshadowing)
## 2) combat_synergy_tags.json (tag vocab, weather synergies, enemy/boss counters, chapter prep)
## 3) chapter_templates.json (declarative CH00-CH14 chapter wiring registry)

const DEFAULT_ONTOLOGY_DIR: String = "res://data/ontology"

var _crew_doc: Dictionary = {}
var _combat_doc: Dictionary = {}
var _chapters_doc: Dictionary = {}

var _crew_by_id: Dictionary[String, Dictionary] = {}
var _tag_vocab_by_id: Dictionary[String, Dictionary] = {}
var _weather_syn_by_id: Dictionary[String, Dictionary] = {}
var _trait_rule_by_id: Dictionary[String, Dictionary] = {}
var _boss_profile_by_id: Dictionary[String, Dictionary] = {}
var _chapter_prep_by_id: Dictionary[String, Dictionary] = {}
var _chapter_tpl_by_id: Dictionary[String, Dictionary] = {}


static func load_all(ontology_dir: String = DEFAULT_ONTOLOGY_DIR) -> Dictionary:
	var errors: Array[String] = []
	var reg: OntologyRegistry = OntologyRegistry.new()

	var crew_res: Dictionary = _load_json_dict(ontology_dir.path_join("crew_lore_graph.json"))
	if not bool(crew_res.get("ok", false)):
		errors.append(str(crew_res.get("error", "crew_lore_graph load failed")))
	else:
		reg._crew_doc = crew_res["data"] as Dictionary

	var combat_res: Dictionary = _load_json_dict(ontology_dir.path_join("combat_synergy_tags.json"))
	if not bool(combat_res.get("ok", false)):
		errors.append(str(combat_res.get("error", "combat_synergy_tags load failed")))
	else:
		reg._combat_doc = combat_res["data"] as Dictionary

	var chapters_res: Dictionary = _load_json_dict(ontology_dir.path_join("chapter_templates.json"))
	if not bool(chapters_res.get("ok", false)):
		errors.append(str(chapters_res.get("error", "chapter_templates load failed")))
	else:
		reg._chapters_doc = chapters_res["data"] as Dictionary

	if not errors.is_empty():
		return { "ok": false, "registry": null, "errors": errors }

	reg._index_all()
	return { "ok": true, "registry": reg, "errors": [] as Array[String] }


func _index_all() -> void:
	_crew_by_id.clear()
	for c_raw: Variant in (_crew_doc.get("characters", []) as Array):
		if typeof(c_raw) == TYPE_DICTIONARY:
			var c: Dictionary = c_raw as Dictionary
			var cid: String = str(c.get("id", ""))
			if cid != "":
				_crew_by_id[cid] = c

	_tag_vocab_by_id.clear()
	for t_raw: Variant in (_combat_doc.get("tag_vocabulary", []) as Array):
		if typeof(t_raw) == TYPE_DICTIONARY:
			var t: Dictionary = t_raw as Dictionary
			var tid: String = str(t.get("id", ""))
			if tid != "":
				_tag_vocab_by_id[tid] = t

	_weather_syn_by_id.clear()
	for w_raw: Variant in (_combat_doc.get("weather_synergies", []) as Array):
		if typeof(w_raw) == TYPE_DICTIONARY:
			var w: Dictionary = w_raw as Dictionary
			var wid: String = str(w.get("weather_id", ""))
			if wid != "":
				_weather_syn_by_id[wid] = w

	_trait_rule_by_id.clear()
	for r_raw: Variant in (_combat_doc.get("trait_counter_rules", []) as Array):
		if typeof(r_raw) == TYPE_DICTIONARY:
			var r: Dictionary = r_raw as Dictionary
			var tr: String = str(r.get("trait", ""))
			if tr != "":
				_trait_rule_by_id[tr] = r

	_boss_profile_by_id.clear()
	for b_raw: Variant in (_combat_doc.get("boss_counter_profiles", []) as Array):
		if typeof(b_raw) == TYPE_DICTIONARY:
			var b: Dictionary = b_raw as Dictionary
			var eid: String = str(b.get("enemy_id", ""))
			if eid != "":
				_boss_profile_by_id[eid] = b

	_chapter_prep_by_id.clear()
	for p_raw: Variant in (_combat_doc.get("chapter_deck_prep", []) as Array):
		if typeof(p_raw) == TYPE_DICTIONARY:
			var p: Dictionary = p_raw as Dictionary
			var chid: String = str(p.get("chapter_id", ""))
			if chid != "":
				_chapter_prep_by_id[chid] = p

	_chapter_tpl_by_id.clear()
	for ch_raw: Variant in (_chapters_doc.get("chapters", []) as Array):
		if typeof(ch_raw) == TYPE_DICTIONARY:
			var ch: Dictionary = ch_raw as Dictionary
			var chid: String = str(ch.get("chapter_id", ""))
			if chid != "":
				_chapter_tpl_by_id[chid] = ch


func get_crew_entry(char_id: String) -> Dictionary:
	var item: Dictionary = _crew_by_id.get(char_id, {})
	return item.duplicate(true)


func get_crew_ids() -> Array[String]:
	var out: Array[String] = []
	for k: String in _crew_by_id.keys():
		out.append(k)
	return out


func get_world_invariants() -> Dictionary:
	return (_crew_doc.get("world_survival_invariants", {}) as Dictionary).duplicate(true)


func get_foreshadowing_ledger() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Variant in (_crew_doc.get("foreshadowing_ledger", []) as Array):
		if typeof(item) == TYPE_DICTIONARY:
			out.append((item as Dictionary).duplicate(true))
	return out


func get_spoiler_gates_doc() -> Dictionary:
	return (_crew_doc.get("epistemic_spoiler_gates", {}) as Dictionary).duplicate(true)


func get_tag_vocab(tag_id: String = "") -> Dictionary:
	if tag_id != "":
		var entry: Dictionary = _tag_vocab_by_id.get(tag_id, {})
		return entry.duplicate(true)
	var all_vocab: Dictionary = {}
	for k: String in _tag_vocab_by_id.keys():
		all_vocab[k] = (_tag_vocab_by_id[k] as Dictionary).duplicate(true)
	return all_vocab


func get_weather_synergies(weather_id: String, gd: GameData = null) -> Dictionary:
	var lookup_id: String = weather_id
	if not _weather_syn_by_id.has(lookup_id) and gd != null and gd.overclocks.has(weather_id):
		var oc: Dictionary = gd.get_overclock(weather_id)
		var base_id: String = str(oc.get("base_id", ""))
		if _weather_syn_by_id.has(base_id):
			lookup_id = base_id
	var syn: Dictionary = (_weather_syn_by_id.get(lookup_id, {}) as Dictionary).duplicate(true)
	if syn.is_empty():
		return {}
	syn["queried_weather_id"] = weather_id
	if gd != null:
		var w_def: Dictionary = gd.get_weather(weather_id)
		if not w_def.is_empty():
			syn["weather_tags"] = (w_def.get("tags", []) as Array).duplicate(true)
	return syn


func get_boss_profile(enemy_id: String) -> Dictionary:
	var prof: Dictionary = _boss_profile_by_id.get(enemy_id, {})
	return prof.duplicate(true)


func get_enemy_counters(
	enemy_id: String,
	gd: GameData = null,
	unlocked_flags: Array[String] = []
) -> Dictionary:
	var enemy_def: Dictionary = gd.get_enemy(enemy_id) if gd != null else {}
	var boss_profile: Dictionary = _boss_profile_by_id.get(enemy_id, {})
	if enemy_def.is_empty() and boss_profile.is_empty():
		return {}

	var weak_elem: String = str(enemy_def.get("weak", ""))
	var resist_elem: String = str(enemy_def.get("resist", ""))
	var counter_tags: Array[String] = []
	var avoid_tags: Array[String] = []

	if weak_elem != "":
		_append_unique_str(counter_tags, weak_elem)
	for we_raw: Variant in (enemy_def.get("weak_extra", []) as Array):
		var we: String = str(we_raw)
		if we != "":
			_append_unique_str(counter_tags, we)
	if resist_elem != "":
		_append_unique_str(avoid_tags, resist_elem)

	if not boss_profile.is_empty():
		for pt_raw: Variant in (boss_profile.get("primary_counter_tags", []) as Array):
			_append_unique_str(counter_tags, str(pt_raw))
		for at_raw: Variant in (boss_profile.get("avoid_tags", []) as Array):
			_append_unique_str(avoid_tags, str(at_raw))

	for trait_raw: Variant in (enemy_def.get("tags", []) as Array):
		var trait_id: String = str(trait_raw)
		if _trait_rule_by_id.has(trait_id):
			var rule: Dictionary = _trait_rule_by_id[trait_id]
			for ct_raw: Variant in (rule.get("counter_tags", []) as Array):
				var ct: String = str(ct_raw)
				if not avoid_tags.has(ct):
					_append_unique_str(counter_tags, ct)

	var matched_cards: Array[String] = []
	if gd != null:
		var unlocked_set: Dictionary[String, bool] = {}
		for fl: String in unlocked_flags:
			unlocked_set[fl] = true

		# Include boss-profile recommended cards first if unlocked & non-resisted
		var ordered_ids: Array[String] = []
		if not boss_profile.is_empty():
			for rcid_raw: Variant in (boss_profile.get("recommended_cards", []) as Array):
				var rcid: String = str(rcid_raw)
				if gd.cards.has(rcid):
					_append_unique_str(ordered_ids, rcid)
		for cid: String in gd.card_order:
			_append_unique_str(ordered_ids, cid)

		var primary_tags: Array[String] = []
		if not boss_profile.is_empty():
			for pt_raw: Variant in (boss_profile.get("primary_counter_tags", []) as Array):
				_append_unique_str(primary_tags, str(pt_raw))
		elif weak_elem != "":
			primary_tags.append(weak_elem)
		else:
			primary_tags = counter_tags

		for cid: String in ordered_ids:
			var card: Dictionary = gd.get_card(cid)
			if card.is_empty() or bool(card.get("uncollectible", false)):
				continue
			if not _is_card_unlocked(card, gd, unlocked_set):
				continue
			var c_tags: Array = card.get("tags", []) as Array
			var c_elem: String = str(card.get("element", ""))
			if c_elem != "" and avoid_tags.has(c_elem):
				continue
			var hits: int = 0
			for ct: String in primary_tags:
				if c_tags.has(ct):
					hits += 1
			if hits > 0:
				matched_cards.append(cid)

	return {
		"enemy_id": enemy_id,
		"weak": weak_elem,
		"resist": resist_elem,
		"counter_tags": counter_tags,
		"avoid_tags": avoid_tags,
		"counter_cards": matched_cards,
		"boss_profile": boss_profile.duplicate(true),
		"hint_zh": str(boss_profile.get("hint_zh", "")),
	}


func get_chapter_template(chapter_id: String) -> Dictionary:
	var item: Dictionary = _chapter_tpl_by_id.get(chapter_id, {})
	return item.duplicate(true)


func get_chapter_ids() -> Array[String]:
	var out: Array[String] = []
	for k: String in _chapter_tpl_by_id.keys():
		out.append(k)
	return out


func get_chapter_deck_prep(chapter_id: String) -> Dictionary:
	var item: Dictionary = _chapter_prep_by_id.get(chapter_id, {})
	return item.duplicate(true)


func validate_text_spoiler_gate(
	text: String,
	chapter_num: int,
	is_mainline: bool = true
) -> Array[String]:
	var violations: Array[String] = []
	if text == "":
		return violations
	var gates_doc: Dictionary = _crew_doc.get("epistemic_spoiler_gates", {}) as Dictionary

	for banned_raw: Variant in (gates_doc.get("banned_old_draft_terms", []) as Array):
		var term: String = str(banned_raw)
		if term != "" and text.contains(term):
			violations.append("banned_old_draft_term:%s" % term)

	for sat_raw: Variant in (gates_doc.get("forbidden_satellite_names", []) as Array):
		var sat: String = str(sat_raw)
		if sat != "" and text.contains(sat):
			violations.append("forbidden_satellite:%s" % sat)

	if is_mainline and chapter_num < 12:
		for m_raw: Variant in (gates_doc.get("mainline_restricted_pre_ch12", []) as Array):
			var mterm: String = str(m_raw)
			if mterm != "" and text.contains(mterm):
				violations.append("mainline_pre_ch12:%s" % mterm)

	for g_raw: Variant in (gates_doc.get("gates", []) as Array):
		if typeof(g_raw) != TYPE_DICTIONARY:
			continue
		var gate: Dictionary = g_raw as Dictionary
		var unlock_ch: int = int(roundf(float(gate.get("unlock_chapter", 99))))
		if chapter_num >= unlock_ch:
			continue
		var gate_id: String = str(gate.get("id", "ch%02d" % unlock_ch))
		var scrubbed: String = text
		for ok_raw: Variant in (gate.get("allowlist_compounds", []) as Array):
			var ok_word: String = str(ok_raw)
			if ok_word != "":
				scrubbed = scrubbed.replace(ok_word, "")
		for fb_raw: Variant in (gate.get("forbidden_before_terms", []) as Array):
			var fb: String = str(fb_raw)
			if fb != "" and scrubbed.contains(fb):
				violations.append("spoiler_gate_%s:%s" % [gate_id, fb])

	return violations


static func _is_card_unlocked(
	card: Dictionary,
	gd: GameData,
	unlocked_set: Dictionary[String, bool]
) -> bool:
	var elem_id: String = str(card.get("element", ""))
	if elem_id == "":
		return true
	var elem_def: Dictionary = gd.get_element(elem_id)
	if not bool(elem_def.get("default_locked", false)):
		return true
	var req_flag: String = str(elem_def.get("unlock_flag", ""))
	if req_flag == "":
		return true
	return unlocked_set.has(req_flag)


static func _append_unique_str(arr: Array[String], value: String) -> void:
	if value != "" and not arr.has(value):
		arr.append(value)


static func _load_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return { "ok": false, "data": {}, "error": "Missing ontology file: %s" % path }
	var raw: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return { "ok": false, "data": {}, "error": "Invalid JSON dictionary: %s" % path }
	return { "ok": true, "data": parsed as Dictionary, "error": "" }
