extends SceneTree

var passed: int = 0
var failed: int = 0

const CH00_P3_DIALOGUES: Array[String] = [
	"d_p3_bridge_meet",
	"d_p3_sky_observation",
	"d_p3_clue_tutorial",
	"d_p3_scope",
]


func _initialize() -> void:
	var tests: Array[String] = [
		"test_01_crew_voice_ids_and_invariants",
		"test_02_linyan_zero_lines_before_ch03",
		"test_03_epistemic_spoiler_gates_and_banned_terms",
		"test_04_foreshadowing_ledger_ids_exist",
		"test_05_combat_tags_coverage_and_vocabulary",
		"test_06_chapter_boss_counter_synergy_cards",
		"test_07_chapter_templates_and_real_art_resolution",
		"test_08_area_base_reusable_helpers",
		"test_09_bundled_font_glyph_coverage_and_cjk_wrap",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func assert_true(cond: bool, label: String) -> void:
	assert_eq(cond, true, label)


func _load_core_and_registry() -> Dictionary:
	var core_res: Dictionary = DataLoader.load_all("res://data")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	var pd: PrologueData = pd_res.get("data") as PrologueData
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	return {
		"core_ok": bool(core_res.get("ok", false)),
		"pd_ok": bool(pd_res.get("ok", false)),
		"reg_ok": bool(reg_res.get("ok", false)),
		"reg_errors": reg_res.get("errors", []),
		"gd": gd,
		"pd": pd,
		"reg": reg,
	}


func _parse_breeze_voices_py() -> Dictionary[String, String]:
	var out: Dictionary[String, String] = {}
	var py_path: String = "res://tools/voice/generate_voice_breeze.py"
	if not FileAccess.file_exists(py_path):
		return out
	var text: String = FileAccess.get_file_as_string(py_path)
	var start_idx: int = text.find("VOICES = {")
	if start_idx == -1:
		return out
	var end_idx: int = text.find("}", start_idx)
	if end_idx == -1:
		return out
	var block: String = text.substr(start_idx, end_idx - start_idx + 1)
	var rx: RegEx = RegEx.new()
	rx.compile("\"([a-z0-9_]+)\"\\s*:\\s*\"(voc_[a-z0-9_]+)\"")
	for m: RegExMatch in rx.search_all(block):
		out[m.get_string(1)] = m.get_string(2)
	return out


func _chapter_num_for_dialogue_id(did: String) -> int:
	if CH00_P3_DIALOGUES.has(did):
		return 0
	if did.begins_with("d_p1_") or did.begins_with("d_p2_") or did.begins_with("d_p4_") \
		or did.begins_with("d_p5_") or did.begins_with("d_p6_") \
		or did.begins_with("d_b1_") or did.begins_with("d_c1_") \
		or did.begins_with("d_d1_") or did.begins_with("d_e1_") \
		or did.begins_with("d_retry_"):
		return 0
	if did.begins_with("d_m1_") or did.begins_with("d_m2_") or did.begins_with("d_m3_") \
		or did.begins_with("d_m4_") or did.begins_with("d_m5_"):
		return 1
	if did.begins_with("d_v1_") or did.begins_with("d_v2_") or did.begins_with("d_v4_") \
		or did.begins_with("tut_pressure"):
		return 2
	if did.begins_with("d_p3_"):
		return 3
	if did.begins_with("d_c4_"):
		return 4
	if did.begins_with("d_t5_"):
		return 5
	return -1


func test_01_crew_voice_ids_and_invariants() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	assert_true(bool(ctx["reg_ok"]), "OntologyRegistry.load_all ok (errors=%s)" % str(ctx["reg_errors"]))
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	if reg == null:
		return true

	var expected_ids: Array[String] = [
		"417", "418", "chen", "toma", "ines", "miaolan", "seven", "v312", "linyan", "vane",
	]
	assert_eq(reg.get_crew_ids().size(), expected_ids.size(), "crew_lore_graph has 10 canonical actors")
	for cid: String in expected_ids:
		assert_true(not reg.get_crew_entry(cid).is_empty(), "crew entry exists: %s" % cid)

	# Age and survival invariants
	assert_eq(int(reg.get_crew_entry("417").get("age", -1)), 17, "417 baseline age is 17")
	assert_eq(int(reg.get_crew_entry("418").get("age", -1)), 17, "418 baseline age is 17")

	var linyan: Dictionary = reg.get_crew_entry("linyan")
	assert_eq(int(linyan.get("join_chapter", -1)), 3, "linyan join_chapter == 3")
	var lin_inv: Dictionary = linyan.get("survival_invariants", {}) as Dictionary
	assert_eq(int(lin_inv.get("cryo_calendar_years", 0)), 7, "linyan cryo_calendar_years == 7")
	assert_eq(int(lin_inv.get("cryo_temp_c", 0)), -196, "linyan cryo_temp_c == -196")
	assert_true(int(lin_inv.get("max_awake_hours", 999)) <= 48, "linyan max_awake_hours <= 48")
	assert_true(absf(float(lin_inv.get("rtg_remaining_pct", 0.0)) - 1.7) < 0.01, "linyan RTG remaining 1.7%")
	assert_true(int(lin_inv.get("remaining_o2_hours_max", 999)) <= 42, "linyan remaining O2 <= 42h")
	assert_eq(int(lin_inv.get("proxima_b_open_surface_habitability_pct", -1)), 0, "Proxima b open surface habitability 0%")
	assert_eq(int(lin_inv.get("venus_living_humans", -1)), 0, "Venus living humans == 0")

	var world_inv: Dictionary = reg.get_world_invariants()
	var venus_inv: Dictionary = world_inv.get("venus", {}) as Dictionary
	assert_eq(int(venus_inv.get("living_humans", -1)), 0, "world_survival_invariants.venus.living_humans == 0")

	# Verify exact match against generate_voice_breeze.py VOICES + voice_manifest.json
	var py_voices: Dictionary[String, String] = _parse_breeze_voices_py()
	assert_true(py_voices.size() >= 11, "parsed VOICES from generate_voice_breeze.py (%d)" % py_voices.size())

	var vm_text: String = FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")
	var vm_parsed: Variant = JSON.parse_string(vm_text)
	assert_true(typeof(vm_parsed) == TYPE_DICTIONARY, "voice_manifest.json parses as Dictionary")
	var vm: Dictionary = vm_parsed as Dictionary
	var engine_note: String = str(vm.get("engine_note", ""))

	# Collect all recorded breeze_voice_ids by speaker in voice_manifest.json
	var speaker_breeze_ids: Dictionary = {}
	for sec: String in ["dialogues", "comics", "battle", "banks"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			if typeof(e_raw) != TYPE_DICTIONARY:
				continue
			var e: Dictionary = e_raw as Dictionary
			var sp: String = str(e.get("speaker", ""))
			var bvid: String = str(e.get("breeze_voice_id", ""))
			if sp != "" and bvid != "":
				if not speaker_breeze_ids.has(sp):
					speaker_breeze_ids[sp] = []
				var lst: Array = speaker_breeze_ids[sp] as Array
				if not lst.has(bvid):
					lst.append(bvid)

	for cid: String in expected_ids:
		var entry: Dictionary = reg.get_crew_entry(cid)
		var vkey: String = str(entry.get("voice_key", ""))
		var vid: String = str(entry.get("voice_id", ""))
		assert_true(py_voices.has(vkey), "generate_voice_breeze.py VOICES contains key '%s' for %s" % [vkey, cid])
		assert_eq(vid, py_voices.get(vkey, ""), "crew %s voice_id matches generate_voice_breeze.py VOICES[%s]" % [cid, vkey])

		var allowed: Array[String] = [vid]
		for leg: Variant in (entry.get("legacy_voice_ids", []) as Array):
			allowed.append(str(leg))

		var seen_canonical: bool = engine_note.contains(vid)
		for sp_raw: Variant in (entry.get("speaker_names", []) as Array):
			var sp: String = str(sp_raw)
			if not speaker_breeze_ids.has(sp):
				continue
			for rec_vid_raw: Variant in (speaker_breeze_ids[sp] as Array):
				var rec_vid: String = str(rec_vid_raw)
				if rec_vid == vid:
					seen_canonical = true
				assert_true(allowed.has(rec_vid), "voice_manifest speaker '%s' breeze_voice_id '%s' is registered for %s" % [sp, rec_vid, cid])
		assert_true(seen_canonical, "crew %s voice_id '%s' confirmed in voice_manifest.json entries or engine_note" % [cid, vid])

		var ppath: String = str(entry.get("portrait_path", ""))
		if ppath != "":
			assert_true(FileAccess.file_exists(ppath), "crew %s portrait exists: %s" % [cid, ppath])

	return true


func test_02_linyan_zero_lines_before_ch03() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(pd != null and reg != null, "PrologueData & OntologyRegistry loaded for linyan check")
	if pd == null or reg == null:
		return true

	var linyan: Dictionary = reg.get_crew_entry("linyan")
	var join_ch: int = int(linyan.get("join_chapter", 3))
	var lin_speakers: Array[String] = []
	for sp: Variant in (linyan.get("speaker_names", []) as Array):
		lin_speakers.append(str(sp))

	var early_linyan_lines: int = 0
	var post_join_linyan_lines: int = 0
	var unmapped_dlgs: Array[String] = []

	for did: String in pd.dialogue_order:
		var ch_num: int = _chapter_num_for_dialogue_id(did)
		if ch_num < 0:
			unmapped_dlgs.append(did)
			continue
		var dlg: Dictionary = pd.get_dialogue(did)
		for n_raw: Variant in (dlg.get("nodes", []) as Array):
			var sp: String = str((n_raw as Dictionary).get("speaker", ""))
			if lin_speakers.has(sp):
				if ch_num < join_ch:
					early_linyan_lines += 1
				else:
					post_join_linyan_lines += 1

	assert_eq(unmapped_dlgs.size(), 0, "all dialogues mapped to chapter 0..5 (unmapped=%s)" % str(unmapped_dlgs))
	assert_eq(early_linyan_lines, 0, "linyan has 0 spoken lines in CH00-CH02 (join_chapter=%d)" % join_ch)
	assert_true(post_join_linyan_lines >= 10, "linyan has spoken lines in CH03-CH05 (%d)" % post_join_linyan_lines)
	return true


func test_03_epistemic_spoiler_gates_and_banned_terms() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(pd != null and reg != null, "loaded for spoiler gate verification")
	if pd == null or reg == null:
		return true

	# 1. Scan ALL CH00-CH05 dialogues
	var dlg_violations: Array[String] = []
	for did: String in pd.dialogue_order:
		var ch_num: int = _chapter_num_for_dialogue_id(did)
		if ch_num < 0:
			ch_num = 5
		var dlg: Dictionary = pd.get_dialogue(did)
		var is_main: bool = (str(dlg.get("category", "")) == "main")
		for n_raw: Variant in (dlg.get("nodes", []) as Array):
			var txt: String = str((n_raw as Dictionary).get("text", ""))
			var v: Array[String] = reg.validate_text_spoiler_gate(txt, ch_num, is_main)
			for item: String in v:
				dlg_violations.append("%s(ch%02d):%s" % [did, ch_num, item])
	assert_eq(dlg_violations.size(), 0, "CH00-CH05 dialogues pass spoiler gates & banned terms (%s)" % str(dlg_violations))

	# 2. Scan ALL clues (optional clues are non-mainline so '保留地' in C09/C11 stays valid)
	var clue_violations: Array[String] = []
	for cid: String in pd.clue_order:
		var clue: Dictionary = pd.get_clue(cid)
		var combined: String = "%s %s %s" % [str(clue.get("title", "")), str(clue.get("summary", "")), str(clue.get("text", ""))]
		var v: Array[String] = reg.validate_text_spoiler_gate(combined, 0, false)
		for item: String in v:
			clue_violations.append("%s:%s" % [cid, item])
	assert_eq(clue_violations.size(), 0, "CH00 clues pass spoiler gates & banned terms (%s)" % str(clue_violations))

	# 3. Scan ALL CH00-CH05 comics
	var comic_map: Dictionary = {
		"opening": 0,
		"departure": 0,
		"mars_prelude": 1,
		"venus_arrival": 2,
		"proxima_arrival": 3,
		"tauceti_arrival": 4,
		"teegarden_arrival": 5,
	}
	var comic_violations: Array[String] = []
	for cname_var: Variant in comic_map.keys():
		var cname: String = str(cname_var)
		var ch_num: int = int(comic_map[cname_var])
		var cpath: String = "res://data/prologue/comics/%s.json" % cname
		assert_true(FileAccess.file_exists(cpath), "comic JSON exists: %s" % cpath)
		var cdoc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(cpath)) as Dictionary
		for sc_raw: Variant in (cdoc.get("scenes", []) as Array):
			var sc: Dictionary = sc_raw as Dictionary
			for ln_raw: Variant in (sc.get("lines", []) as Array):
				var txt: String = str((ln_raw as Dictionary).get("text", "")) if typeof(ln_raw) == TYPE_DICTIONARY else str(ln_raw)
				var v: Array[String] = reg.validate_text_spoiler_gate(txt, ch_num, true)
				for item: String in v:
					comic_violations.append("%s:%s" % [cname, item])
	assert_eq(comic_violations.size(), 0, "CH00-CH05 comics pass spoiler gates & banned terms (%s)" % str(comic_violations))

	# 4. Negative checks: verify spoiler gate catches real leaks and allows non-spoiler compounds
	assert_true(reg.validate_text_spoiler_gate("先遣队在这里留了标记", 5, true).size() > 0, "gate catches banned term '先遣队'")
	assert_true(reg.validate_text_spoiler_gate("被删掉的第13颗星球叫归巢", 5, true).size() > 0, "gate catches ch08 spoiler in ch05")
	assert_eq(reg.validate_text_spoiler_gate("第13颗星球的名字", 8, true).size(), 0, "gate allows ch08 term at ch08")
	assert_true(reg.validate_text_spoiler_gate("他们把所有人都送进了那口相位井", 5, true).size() > 0, "gate catches ch11 '井' spoiler in ch05")
	assert_eq(reg.validate_text_spoiler_gate("通风井下面的井水与重力井", 5, true).size(), 0, "gate allowlists non-spoiler compounds (通风井/井水/重力井)")
	assert_true(reg.validate_text_spoiler_gate("井主与永生换体交易", 11, true).size() > 0, "gate catches ch12 spoiler in ch11")
	assert_true(reg.validate_text_spoiler_gate("凡恩永生且每任王都是凡恩", 12, true).size() > 0, "gate catches ch13 spoiler in ch12")
	assert_true(reg.validate_text_spoiler_gate("外方与牧者的保留地", 5, true).size() > 0, "gate catches pre-ch12 mainline restricted terms")
	return true


func test_04_foreshadowing_ledger_ids_exist() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(pd != null and reg != null, "loaded for foreshadowing ledger check")
	if pd == null or reg == null:
		return true

	var ledger: Array[Dictionary] = reg.get_foreshadowing_ledger()
	assert_true(ledger.size() >= 6, "foreshadowing ledger has >= 6 tracked threads (%d)" % ledger.size())

	var total_refs: int = 0
	var saw_e04_beat: bool = false
	for item: Dictionary in ledger:
		var fid: String = str(item.get("id", ""))
		assert_true(fid != "", "foreshadowing entry has id")
		for cid_raw: Variant in (item.get("character_ids", []) as Array):
			assert_true(not reg.get_crew_entry(str(cid_raw)).is_empty(), "foreshadowing %s character exists: %s" % [fid, str(cid_raw)])

		var all_refs: Array = []
		all_refs.append_array(item.get("planted_refs", []) as Array)
		all_refs.append_array(item.get("payoff_refs", []) as Array)
		assert_true(not all_refs.is_empty(), "foreshadowing %s has at least 1 reference" % fid)

		for ref_raw: Variant in all_refs:
			var ref: Dictionary = ref_raw as Dictionary
			var kind: String = str(ref.get("kind", ""))
			var rid: String = str(ref.get("id", ""))
			total_refs += 1
			if kind == "dialogue":
				assert_true(pd.dialogues.has(rid), "foreshadowing %s dialogue exists: %s" % [fid, rid])
			elif kind == "clue":
				assert_true(pd.clues.has(rid), "foreshadowing %s clue exists: %s" % [fid, rid])
			else:
				assert_true(false, "foreshadowing %s unknown ref kind: %s" % [fid, kind])

		if fid == "fs_e04_outbound_tag":
			saw_e04_beat = true
			var planted_ids: Array[String] = []
			for pr: Variant in (item.get("planted_refs", []) as Array):
				planted_ids.append(str((pr as Dictionary).get("id", "")))
			var payoff_ids: Array[String] = []
			for po: Variant in (item.get("payoff_refs", []) as Array):
				payoff_ids.append(str((po as Dictionary).get("id", "")))
			assert_true(planted_ids.has("d_v2_logs"), "E-04 thread planted in d_v2_logs")
			assert_true(payoff_ids.has("d_p3_linyan_rescue"), "E-04 thread paid off in d_p3_linyan_rescue")

	assert_true(saw_e04_beat, "E-04 outbound tag -> Lin Yan rescue thread present")
	assert_true(total_refs >= 25, "verified >= 25 real dialogue/clue refs (%d)" % total_refs)
	return true


func test_05_combat_tags_coverage_and_vocabulary() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(bool(ctx["core_ok"]) and gd != null and reg != null, "GameData & OntologyRegistry loaded")
	if gd == null or reg == null:
		return true

	var vocab: Dictionary = reg.get_tag_vocab()
	assert_true(vocab.size() >= 30, "tag vocabulary has >= 30 canonical tags (%d)" % vocab.size())
	for tid_var: Variant in vocab.keys():
		var tdef: Dictionary = vocab[tid_var] as Dictionary
		assert_true(str(tdef.get("category", "")) != "", "tag %s has category" % str(tid_var))
		assert_true(str(tdef.get("label_zh", "")) != "", "tag %s has label_zh" % str(tid_var))
		assert_true(str(tdef.get("desc_zh", "")) != "", "tag %s has desc_zh" % str(tid_var))

	var missing_tags: Array[String] = []
	var unknown_tags: Array[String] = []

	# 1. Cards (100%)
	for cid: String in gd.card_order:
		_check_entry_tags("card:%s" % cid, gd.get_card(cid), vocab, missing_tags, unknown_tags)
	# 2. Modules (100%)
	for mid: String in gd.modules.keys():
		_check_entry_tags("module:%s" % mid, gd.get_module(mid), vocab, missing_tags, unknown_tags)
	# 3. Weathers & Overclocks (100%)
	for wid: String in gd.weathers.keys():
		_check_entry_tags("weather:%s" % wid, gd.get_weather(wid), vocab, missing_tags, unknown_tags)
	for ocid: String in gd.overclocks.keys():
		_check_entry_tags("overclock:%s" % ocid, gd.get_overclock(ocid), vocab, missing_tags, unknown_tags)
	# 4. Enemies (100%)
	for eid: String in gd.enemies.keys():
		_check_entry_tags("enemy:%s" % eid, gd.get_enemy(eid), vocab, missing_tags, unknown_tags)

	assert_eq(missing_tags.size(), 0, "100%% of cards/modules/weathers/enemies have non-empty tags (missing=%s)" % str(missing_tags))
	assert_eq(unknown_tags.size(), 0, "100%% of used tags exist in combat_synergy_tags.json (unknown=%s)" % str(unknown_tags))

	# 5. Weather synergies cover all 14 base weathers + overclocks resolve cleanly
	for wid: String in gd.weathers.keys():
		var syn: Dictionary = reg.get_weather_synergies(wid, gd)
		assert_true(not syn.is_empty(), "weather synergy defined for %s" % wid)
		for tk: String in ["boosted_tags", "counter_tags", "anti_tags"]:
			for t_raw: Variant in (syn.get(tk, []) as Array):
				assert_true(vocab.has(str(t_raw)), "weather %s %s tag '%s' in vocab" % [wid, tk, str(t_raw)])
	assert_true(not reg.get_weather_synergies("hyper_pressure", gd).is_empty(), "overclock weather resolves via base_id")

	# 6. Chapter deck prep for ch02..ch05
	for chid: String in ["ch02", "ch03", "ch04", "ch05"]:
		var prep: Dictionary = reg.get_chapter_deck_prep(chid)
		assert_true(not prep.is_empty(), "chapter_deck_prep exists for %s" % chid)
		var wp: String = str(prep.get("weather_pool", ""))
		assert_true(gd.zone_pools.has(wp), "chapter_deck_prep %s weather_pool exists: %s" % [chid, wp])
		for t_raw: Variant in (prep.get("recommended_tags", []) as Array):
			assert_true(vocab.has(str(t_raw)), "chapter_deck_prep %s recommended tag '%s' in vocab" % [chid, str(t_raw)])

	return true


func _check_entry_tags(
	label: String,
	entry: Dictionary,
	vocab: Dictionary,
	missing_out: Array[String],
	unknown_out: Array[String]
) -> void:
	var tags: Array = entry.get("tags", []) as Array
	if tags.is_empty():
		missing_out.append(label)
		return
	for t_raw: Variant in tags:
		var t: String = str(t_raw)
		if not vocab.has(t):
			unknown_out.append("%s:%s" % [label, t])


func test_06_chapter_boss_counter_synergy_cards() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(gd != null and reg != null, "loaded for boss counter checks")
	if gd == null or reg == null:
		return true

	var boss_unlock_scenarios: Array[Dictionary] = [
		{ "id": "boss_a1", "flags": ["ch2_pressure_unlocked"] as Array[String] },
		{ "id": "boss_b1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_c1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
		{ "id": "boss_t1", "flags": ["ch2_pressure_unlocked", "ch3_radiation_unlocked"] as Array[String] },
	]
	for sc: Dictionary in boss_unlock_scenarios:
		var bid: String = str(sc["id"])
		var flags: Array[String] = sc["flags"] as Array[String]
		var counters: Dictionary = reg.get_enemy_counters(bid, gd, flags)
		assert_true(not counters.is_empty(), "get_enemy_counters non-empty for %s" % bid)
		var cards: Array = counters.get("counter_cards", []) as Array
		assert_true(cards.size() >= 2, "Boss %s has >= 2 unlocked counter-synergy cards (got %d: %s)" % [bid, cards.size(), str(cards.slice(0, 6))])
		var resist_elem: String = str(counters.get("resist", ""))
		for cid_raw: Variant in cards:
			var cid: String = str(cid_raw)
			var cdef: Dictionary = gd.get_card(cid)
			assert_true(not cdef.is_empty(), "counter card exists: %s" % cid)
			assert_true(not bool(cdef.get("uncollectible", false)), "counter card collectible: %s" % cid)
			if resist_elem != "":
				assert_true(str(cdef.get("element", "")) != resist_elem, "counter card %s does not use %s resisted element %s" % [cid, bid, resist_elem])
	return true


func test_07_chapter_templates_and_real_art_resolution() -> bool:
	var ctx: Dictionary = _load_core_and_registry()
	var gd: GameData = ctx["gd"] as GameData
	var pd: PrologueData = ctx["pd"] as PrologueData
	var reg: OntologyRegistry = ctx["reg"] as OntologyRegistry
	assert_true(gd != null and pd != null and reg != null, "loaded for chapter template checks")
	if gd == null or pd == null or reg == null:
		return true

	# Load star_worlds.json, voice_manifest.json, and prologue_main.gd (for QA preset verification)
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var worlds_by_id: Dictionary = {}
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		worlds_by_id[str(w.get("id", ""))] = w

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var all_voice_ids: Array[String] = []
	for sec: String in ["dialogues", "comics", "battle", "banks"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			all_voice_ids.append(str((e_raw as Dictionary).get("id", "")))

	var pm_text: String = FileAccess.get_file_as_string("res://src/prologue/scenes/prologue_main.gd")

	var expected_chapters: Array[String] = ["ch00", "ch01", "ch02", "ch03", "ch04", "ch05"]
	assert_eq(reg.get_chapter_ids().size(), expected_chapters.size(), "chapter_templates covers CH00-CH05 (6 chapters)")

	var total_art_checked: int = 0
	for chid: String in expected_chapters:
		var tpl: Dictionary = reg.get_chapter_template(chid)
		assert_true(not tpl.is_empty(), "chapter template exists: %s" % chid)

		# Planet in star_worlds.json
		var pid: String = str(tpl.get("planet_id", ""))
		assert_true(worlds_by_id.has(pid), "%s planet_id exists in star_worlds.json: %s" % [chid, pid])

		# Areas in PrologueData
		var areas: Array = tpl.get("areas", []) as Array
		assert_true(areas.size() >= 2, "%s has >= 2 areas" % chid)
		for aid_raw: Variant in areas:
			assert_true(pd.areas.has(str(aid_raw)), "%s area exists in PrologueData: %s" % [chid, str(aid_raw)])

		# Comic JSON + all comic scene bg images on disk
		var comic_id: String = str(tpl.get("comic_id", ""))
		var comic_path: String = "res://data/prologue/comics/%s.json" % comic_id
		assert_true(FileAccess.file_exists(comic_path), "%s comic JSON exists: %s" % [chid, comic_path])
		if FileAccess.file_exists(comic_path):
			var cdoc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
			var scenes: Array = cdoc.get("scenes", []) as Array
			assert_true(scenes.size() >= 6, "%s comic %s has >= 6 scenes" % [chid, comic_id])
			for sc_raw: Variant in scenes:
				var bg: String = str((sc_raw as Dictionary).get("bg", ""))
				assert_true(bg != "" and FileAccess.file_exists(bg), "%s comic panel exists on disk: %s" % [chid, bg])

		# BGM in PrologueAudio.BGM_PATHS and OGG file exists on disk
		var bgm_id: String = str(tpl.get("bgm_id", ""))
		assert_true(PrologueAudio.BGM_PATHS.has(bgm_id), "%s bgm_id in PrologueAudio.BGM_PATHS: %s" % [chid, bgm_id])
		var bgm_path: String = str(PrologueAudio.BGM_PATHS.get(bgm_id, ""))
		assert_true(bgm_path.ends_with(".ogg") and FileAccess.file_exists(bgm_path), "%s BGM OGG exists on disk: %s" % [chid, bgm_path])

		# Boss battle + encounter + enemy
		var bbid: String = str(tpl.get("boss_battle_id", ""))
		var beid: String = str(tpl.get("boss_encounter_id", ""))
		var benid: String = str(tpl.get("boss_enemy_id", ""))
		assert_true(pd.battles.has(bbid), "%s boss_battle_id exists: %s" % [chid, bbid])
		assert_true(gd.has_encounter(beid), "%s boss_encounter_id exists: %s" % [chid, beid])
		assert_true(gd.enemies.has(benid), "%s boss_enemy_id exists: %s" % [chid, benid])

		# S4 decision dialogue
		var s4_dlg: String = str(tpl.get("s4_decision_dialogue", ""))
		assert_true(pd.dialogues.has(s4_dlg), "%s s4_decision_dialogue exists: %s" % [chid, s4_dlg])

		# Next planet Star Map unlock matches star_worlds.json
		var nxt: Dictionary = tpl.get("next_planet_unlock", {}) as Dictionary
		var nxt_pid: String = str(nxt.get("planet_id", ""))
		var nxt_flag: String = str(nxt.get("flag", ""))
		assert_true(worlds_by_id.has(nxt_pid), "%s next_planet_unlock planet exists: %s" % [chid, nxt_pid])
		if worlds_by_id.has(nxt_pid):
			var sw_entry: Dictionary = worlds_by_id[nxt_pid] as Dictionary
			assert_eq(str(sw_entry.get("unlocked_by", "")), nxt_flag, "%s next_planet_unlock flag matches star_worlds.json" % chid)

		# QA presets exist in prologue_main.gd
		var presets: Array = tpl.get("qa_presets", []) as Array
		assert_true(presets.size() >= 7, "%s has >= 7 QA presets" % chid)
		for pr_raw: Variant in presets:
			var pr: String = str(pr_raw)
			assert_true(pm_text.contains("\"%s\":" % pr), "%s QA preset '%s' exists in prologue_main.gd" % [chid, pr])

		# Voice prefix matches at least 1 entry in voice_manifest.json
		var vpfx: String = str(tpl.get("voice_prefix", ""))
		var vhit: bool = false
		for vid: String in all_voice_ids:
			if vid.begins_with(vpfx):
				vhit = true
				break
		assert_true(vhit, "%s voice_prefix '%s' matches entries in voice_manifest.json" % [chid, vpfx])

		# 100% real art files on disk (0 missing, 0 fallbacks)
		var art_paths: Array = tpl.get("required_art_paths", []) as Array
		assert_true(art_paths.size() >= 8, "%s lists >= 8 required_art_paths" % chid)
		for ap_raw: Variant in art_paths:
			var ap: String = str(ap_raw)
			total_art_checked += 1
			assert_true(FileAccess.file_exists(ap), "%s required art exists on disk: %s" % [chid, ap])

	assert_true(total_art_checked >= 80, "verified >= 80 required art paths on disk (%d)" % total_art_checked)

	# All Star Map worlds unlocked through trappist_1e must have real sphere PNGs + .import sidecars
	for wid: String in ["earth", "mars", "venus", "proxima_b", "tau_ceti_e", "teegarden_b", "trappist_1e"]:
		assert_true(worlds_by_id.has(wid), "star_worlds.json contains %s" % wid)
		if worlds_by_id.has(wid):
			var sp_path: String = str((worlds_by_id[wid] as Dictionary).get("sprite", ""))
			assert_true(sp_path.ends_with(".png"), "star world %s has PNG sprite path: %s" % [wid, sp_path])
			assert_true(FileAccess.file_exists(sp_path), "star world %s sphere PNG exists on disk: %s" % [wid, sp_path])
			assert_true(FileAccess.file_exists(sp_path + ".import"), "star world %s sphere .import exists: %s.import" % [wid, sp_path])
			assert_true(ResourceLoader.exists(sp_path), "star world %s sphere loadable via ResourceLoader: %s" % [wid, sp_path])
	return true


func test_08_area_base_reusable_helpers() -> bool:
	var area: PrologueAreaBase = PrologueAreaBase.new()
	root.add_child(area)
	area.build_area()
	area.register_s4_spawn(Vector2(1340.0, 645.0))
	assert_eq(area.get_s4_spawn_position(), Vector2(1340.0, 645.0), "AreaBase register_s4_spawn stores S4 position")

	var dummy_player: Node2D = Node2D.new()
	var cam: Camera2D = Camera2D.new()
	cam.position_smoothing_enabled = true
	dummy_player.add_child(cam)
	area.y_sort_layer.add_child(dummy_player)
	var placed: Vector2 = area.place_player_at_spawn(dummy_player, "s4_decision", "right", cam)
	assert_eq(placed, Vector2(1340.0, 645.0), "place_player_at_spawn returns S4 spawn pos")
	assert_eq(dummy_player.position, Vector2(1340.0, 645.0), "place_player_at_spawn moves player node")

	# Modal-safe marker hiding
	area.sync_modal_visibility(true)
	assert_true(area.is_world_markers_hidden(), "sync_modal_visibility(true) hides world markers")
	assert_eq(area.portal_floor_layer.visible, false, "portal_floor_layer hidden while modal open")
	assert_eq(area.portal_label_layer.visible, false, "portal_label_layer hidden while modal open")
	area.sync_modal_visibility(false)
	assert_eq(area.is_world_markers_hidden(), false, "sync_modal_visibility(false) restores world markers")
	assert_eq(area.portal_floor_layer.visible, true, "portal_floor_layer visible when modal closes")

	# Standardized marker & NPC hotspot helpers
	var m_act: PrologueMapActor = area.register_marker_hotspot("T_H1", Vector2(500.0, 600.0), "main", "测试节点", "交互测试", { "type": "test" }, 100.0, "interact", false)
	assert_true(m_act != null, "register_marker_hotspot returns actor")
	assert_eq(m_act.visible, false, "initially_visible=false respected")
	assert_eq(area.is_interactable_active("T_H1"), false, "interactable inactive when initially hidden")
	area.sync_hotspot_state("T_H1", true, true, true, "main")
	assert_eq(m_act.visible, true, "sync_hotspot_state makes actor visible")
	assert_eq(area.is_interactable_active("T_H1"), true, "sync_hotspot_state activates interactable")

	var n_act: PrologueMapActor = area.register_npc_hotspot("T_NPC1", Vector2(620.0, 610.0), "npc_seven.png", "7", "与 7 交谈", { "dialogue_id": "d_p3_seven" })
	assert_true(n_act != null and area.get_actor("T_NPC1") == n_act, "register_npc_hotspot registers actor cleanly")

	root.remove_child(area)
	area.free()
	return true


func _read_u16_be(buf: PackedByteArray, off: int) -> int:
	return (int(buf[off]) << 8) | int(buf[off + 1])


func _read_i16_be(buf: PackedByteArray, off: int) -> int:
	var v: int = _read_u16_be(buf, off)
	return v - 65536 if v >= 32768 else v


func _read_u32_be(buf: PackedByteArray, off: int) -> int:
	return (int(buf[off]) << 24) | (int(buf[off + 1]) << 16) | (int(buf[off + 2]) << 8) | int(buf[off + 3])


func _parse_otf_cmap(font_res_path: String) -> Dictionary:
	var cps: Dictionary = {}
	var buf: PackedByteArray = FileAccess.get_file_as_bytes(font_res_path)
	if buf.size() < 12:
		return cps
	var num_tables: int = _read_u16_be(buf, 4)
	var cmap_off: int = -1
	for i: int in range(num_tables):
		var rec_off: int = 12 + i * 16
		if rec_off + 16 > buf.size():
			break
		if buf[rec_off] == 99 and buf[rec_off + 1] == 109 and buf[rec_off + 2] == 97 and buf[rec_off + 3] == 112: # 'cmap'
			cmap_off = _read_u32_be(buf, rec_off + 8)
			break
	if cmap_off < 0 or cmap_off + 4 > buf.size():
		return cps
	var num_sub: int = _read_u16_be(buf, cmap_off + 2)
	for i: int in range(num_sub):
		var so: int = cmap_off + 4 + i * 8
		if so + 8 > buf.size():
			break
		var sub_rel: int = _read_u32_be(buf, so + 4)
		var sub_off: int = cmap_off + sub_rel
		if sub_off + 2 > buf.size():
			continue
		var fmt: int = _read_u16_be(buf, sub_off)
		if fmt == 4 and sub_off + 14 <= buf.size():
			var seg_count: int = _read_u16_be(buf, sub_off + 6) >> 1
			var end_off: int = sub_off + 14
			var start_off: int = end_off + seg_count * 2 + 2
			var delta_off: int = start_off + seg_count * 2
			var ro_off: int = delta_off + seg_count * 2
			for s: int in range(seg_count):
				var ec: int = _read_u16_be(buf, end_off + s * 2)
				var sc: int = _read_u16_be(buf, start_off + s * 2)
				if sc == 0xFFFF and ec == 0xFFFF:
					continue
				var id_delta: int = _read_i16_be(buf, delta_off + s * 2)
				var id_ro: int = _read_u16_be(buf, ro_off + s * 2)
				for cp: int in range(sc, ec + 1):
					var gid: int = 0
					if id_ro == 0:
						gid = (cp + id_delta) & 0xFFFF
					else:
						var g_off: int = ro_off + s * 2 + id_ro + (cp - sc) * 2
						if g_off + 2 <= buf.size():
							gid = _read_u16_be(buf, g_off)
							if gid != 0:
								gid = (gid + id_delta) & 0xFFFF
					if gid != 0:
						cps[cp] = true
		elif fmt == 12 and sub_off + 16 <= buf.size():
			var n_groups: int = _read_u32_be(buf, sub_off + 12)
			for g: int in range(n_groups):
				var go: int = sub_off + 16 + g * 12
				if go + 12 > buf.size():
					break
				var sc: int = _read_u32_be(buf, go)
				var ec: int = _read_u32_be(buf, go + 4)
				for cp: int in range(sc, ec + 1):
					cps[cp] = true
	return cps


func _collect_files_recursive(dir_path: String, exts: Array[String], out_paths: Array[String]) -> void:
	var d: DirAccess = DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var name: String = d.get_next()
	while name != "":
		if name.begins_with("."):
			name = d.get_next()
			continue
		var full: String = dir_path.path_join(name)
		if d.current_is_dir():
			_collect_files_recursive(full, exts, out_paths)
		else:
			for ext: String in exts:
				if name.ends_with(ext):
					out_paths.append(full)
					break
		name = d.get_next()
	d.list_dir_end()


func _scan_string_missing_glyphs(text: String, src: String, cmap: Dictionary, missing: Dictionary) -> void:
	var n: int = text.length()
	for i: int in range(n):
		var cp: int = text.unicode_at(i)
		if cp < 0x20 or cp == 0x7F:
			continue
		if not cmap.has(cp):
			if not missing.has(cp):
				missing[cp] = []
			var lst: Array = missing[cp] as Array
			if lst.size() < 5:
				lst.append("%s (%s)" % [src, text.substr(maxi(0, i - 10), 24).replace("\n", "\\n")])


func _walk_json_glyphs(val: Variant, src: String, cmap: Dictionary, missing: Dictionary) -> void:
	match typeof(val):
		TYPE_STRING:
			_scan_string_missing_glyphs(str(val), src, cmap, missing)
		TYPE_ARRAY:
			for item: Variant in (val as Array):
				_walk_json_glyphs(item, src, cmap, missing)
		TYPE_DICTIONARY:
			var d: Dictionary = val as Dictionary
			for k: Variant in d.keys():
				_walk_json_glyphs(k, src, cmap, missing)
				_walk_json_glyphs(d[k], src, cmap, missing)


func _scan_gd_string_literals(src_path: String, cmap: Dictionary, missing: Dictionary) -> void:
	var txt: String = FileAccess.get_file_as_string(src_path)
	var i: int = 0
	var n: int = txt.length()
	var ln: int = 1
	while i < n:
		var c: String = txt[i]
		if c == "\n":
			ln += 1
			i += 1
		elif c == "#":
			while i < n and txt[i] != "\n":
				i += 1
		elif c == "\"" or c == "'":
			var q: String = c
			var start_ln: int = ln
			var is_triple: bool = (i + 2 < n and txt[i + 1] == q and txt[i + 2] == q)
			if is_triple:
				i += 3
				var start_i: int = i
				while i < n and not (i + 2 < n and txt[i] == q and txt[i + 1] == q and txt[i + 2] == q):
					if txt[i] == "\n":
						ln += 1
					i += 1
				_scan_string_missing_glyphs(txt.substr(start_i, i - start_i), "%s:%d" % [src_path, start_ln], cmap, missing)
				i += 3
			else:
				i += 1
				var seg: String = ""
				while i < n and txt[i] != q and txt[i] != "\n":
					if txt[i] == "\\" and i + 1 < n:
						i += 2
						continue
					seg += txt[i]
					i += 1
				_scan_string_missing_glyphs(seg, "%s:%d" % [src_path, start_ln], cmap, missing)
				i += 1
		else:
			i += 1


func test_09_bundled_font_glyph_coverage_and_cjk_wrap() -> bool:
	var reg_cmap: Dictionary = _parse_otf_cmap(UiTheme.FONT_REGULAR_PATH)
	var bold_cmap: Dictionary = _parse_otf_cmap(UiTheme.FONT_BOLD_PATH)
	assert_true(reg_cmap.size() >= 20000, "NotoSansSC-Regular cmap parsed (%d glyphs)" % reg_cmap.size())
	assert_true(bold_cmap.size() >= 20000, "NotoSansSC-Bold cmap parsed (%d glyphs)" % bold_cmap.size())

	# Intersection of both bundled fonts guarantees zero tofu regardless of weight
	var shared_cmap: Dictionary = {}
	for cp: Variant in reg_cmap.keys():
		if bold_cmap.has(cp):
			shared_cmap[cp] = true

	var missing: Dictionary = {}
	var data_files: Array[String] = []
	_collect_files_recursive("res://data", [".json"], data_files)
	assert_true(data_files.size() >= 15, "scanned >= 15 JSON files in res://data (%d)" % data_files.size())
	for dp: String in data_files:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dp))
		_walk_json_glyphs(parsed, dp, shared_cmap, missing)

	var src_files: Array[String] = []
	_collect_files_recursive("res://src", [".gd", ".tscn"], src_files)
	assert_true(src_files.size() >= 50, "scanned >= 50 source files in res://src (%d)" % src_files.size())
	for sp: String in src_files:
		if sp.ends_with(".gd"):
			_scan_gd_string_literals(sp, shared_cmap, missing)
		else:
			_scan_string_missing_glyphs(FileAccess.get_file_as_string(sp), sp, shared_cmap, missing)

	var report: Array[String] = []
	for cp_var: Variant in missing.keys():
		var cp: int = int(cp_var)
		report.append("U+%04X:%s" % [cp, str(missing[cp_var])])
	assert_eq(missing.size(), 0, "0 missing bundled-font glyphs across all src/ and data/ strings (%s)" % str(report))

	# Verify CJK kinsoku wrapper prevents leading closing punctuation on wrapped lines
	var ui_font: Font = UiTheme.get_ui_font()
	assert_true(ui_font != null, "UiTheme.get_ui_font() loads cleanly")
	if ui_font != null:
		var linyan_line: String = "不是住，老哥。七个日历年，我加起来清醒不到四十八小时。靠的是一口地球造的低温铁棺材、三升液氧和一块快烧干的电池。走出这道铅门，红矮星一次耀斑就能把人烤穿。这颗星给活人的余地——是零。"
		for test_w: float in [600.0, 996.0, 1140.0, 1156.0]:
			var wrapped: String = UiTheme.wrap_cjk_kinsoku(linyan_line, ui_font, 21, test_w)
			var wlines: PackedStringArray = wrapped.split("\n")
			var bad_start: String = ""
			for li: int in range(1, wlines.size()):
				if wlines[li] != "" and UiTheme.CJK_NO_LINE_START.contains(wlines[li][0]):
					bad_start = wlines[li].left(8)
					break
			assert_eq(bad_start, "", "Lin Yan line wrapped at w=%.0f has zero orphan leading punctuation" % test_w)

		var comic_p2: String = "潮汐锁定把整颗行星劈成两半：\n一面赤红炙烤、耀斑横扫，一面蓝黑冰封、永不见日。"
		var wrapped_c: String = UiTheme.wrap_cjk_kinsoku(comic_p2, ui_font, 32, 1130.0)
		var clines: PackedStringArray = wrapped_c.split("\n")
		for li: int in range(clines.size()):
			assert_true(clines[li] == "" or not UiTheme.CJK_NO_LINE_START.contains(clines[li][0]), "CH03 comic panel 2 line %d has no leading closing punctuation" % li)
	return true
