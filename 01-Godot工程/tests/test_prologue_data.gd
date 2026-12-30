extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	var tests: Array[String] = [
		"test_load_all_seven_files_and_cross_refs",
		"test_forbidden_old_draft_terms",
		"test_mainline_dialogue_spoiler_boundary",
		"test_optional_encounters_and_calm_weather_pool",
		"test_reject_bad_cross_refs",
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


func assert_has_error_containing(errors: Array[String], needle: String, label: String) -> void:
	var found: bool = false
	for err: String in errors:
		if err.contains(needle):
			found = true
			break
	if found:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected error containing '%s', got %s" % [label, needle, str(errors)])


func _collect_strings(v: Variant, out: Array[String]) -> void:
	var t: int = typeof(v)
	if t == TYPE_STRING:
		out.append(str(v))
	elif t == TYPE_ARRAY:
		for item: Variant in (v as Array):
			_collect_strings(item, out)
	elif t == TYPE_DICTIONARY:
		var d: Dictionary = v as Dictionary
		for k_var: Variant in d.keys():
			_collect_strings(d[k_var], out)


func test_load_all_seven_files_and_cross_refs() -> bool:
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "core DataLoader.load_all ok")
	var gd: GameData = core_res.get("data") as GameData
	assert_true(gd != null, "GameData non-null")
	if gd == null:
		return true

	var res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	var errs: Array = res.get("errors", []) as Array
	assert_true(bool(res.get("ok", false)), "PrologueData.load_all ok (errors=%s)" % str(errs))
	assert_eq(errs.size(), 0, "PrologueData zero validation errors")
	var pd: PrologueData = res.get("data") as PrologueData
	assert_true(pd != null, "PrologueData non-null")
	if pd == null:
		return true

	assert_eq(str(pd.config.get("default_hero_name", "")), "江渡", "default hero name is 江渡")
	assert_eq(str(pd.config.get("default_guide_name", "")), "苏未晞", "default guide name is 苏未晞")
	assert_eq(str(pd.config.get("start_area", "")), "p1_pipe", "start area p1_pipe")
	assert_eq(str(pd.config.get("start_core", "")), "furnace", "start core furnace")
	assert_eq((pd.config.get("start_deck", []) as Array).size(), 11, "start deck has 11 cards")
	assert_eq(pd.shop_order.size(), 4, "4 fixed shop items")

	assert_eq(pd.area_order.size(), 36, "36 areas: 6 prologue P1-P6 + Mars (3) + Venus (2) + Proxima b (2) + Tau Ceti e (2) + Teegarden b (2) + TRAPPIST-1e (2) + LHS 1140 b (2) + TOI-700 d (2) + K2-18b (2) + Kepler-186f (2) + Kepler-442b (2) + Kepler-452b (2) + Earth Return (3) + Homecoming (2)")
	for aid: String in ["p1_pipe", "p2_homes", "p3_bridge", "p4_market", "p5_dock", "p6_launch", "m1_utopia", "m2_valles", "m3_polar", "venus_cloud", "venus_anchor", "proxima_term", "proxima_base", "tauceti_ring", "tauceti_surface", "teegarden_hot", "teegarden_station", "trappist_plain", "trappist_relay", "lhs_canyon", "lhs_mine", "toi700_night", "toi700_tower", "k218b_sea", "k218b_lab", "k186_coast", "k186_station", "k442_plateau", "k442_observatory", "k452_plain", "k452_well", "earth_return", "earth_tower", "earth_receiver", "home_coast", "home_tower"]:
		assert_true(pd.areas.has(aid), "area exists: %s" % aid)

	assert_eq(pd.event_anchor_order.size(), 4, "4 event anchors B1/C1/D1/E1")
	for an_id: String in ["B1", "C1", "D1", "E1"]:
		var an: Dictionary = pd.get_event_anchor(an_id)
		assert_eq((an.get("variants", []) as Array).size(), 2, "anchor %s has 2 variants" % an_id)

	assert_eq(pd.clue_order.size(), 12, "12 clues C01-C12")
	assert_eq(pd.get_required_clue_ids().size(), 8, "8 required clues")
	assert_eq(pd.get_optional_clue_ids().size(), 4, "4 optional clues")
	var rec_ids: Array[String] = pd.get_recoverable_clue_ids()
	rec_ids.sort()
	var exp_rec: Array[String] = ["C05", "C09", "C11", "C12"]
	assert_eq(rec_ids, exp_rec, "recoverable optional clues are C05/C09/C11/C12")

	assert_eq(pd.synth_order.size(), 4, "4 synth recipes S01-S04")
	var s01: Dictionary = pd.get_synth("S01")
	assert_eq(bool(s01.get("tutorial", false)), true, "S01 is tutorial synth")
	assert_eq(s01.get("requires", []), ["C01", "C03", "C04"], "S01 requires C01+C03+C04")

	assert_eq(pd.battle_order.size(), 48, "48 battles: B01-B04 + O01-O02 + Mars (3) + Venus (4) + Proxima b (3) + Tau Ceti e (3) + Teegarden b (3) + TRAPPIST-1e (3) + LHS 1140 b (3) + TOI-700 d (3) + K2-18b (3) + Kepler-186f (3) + Kepler-442b (3) + Kepler-452b (3) + Earth Return (4) + Homecoming (1)")
	for bid: String in ["B01", "B02", "B03", "B04", "O01", "O02", "M1-01", "M2-01", "M3-01", "V1-01", "V1-O1", "V1-O2", "V2-BOSS", "P3-01", "P3-O1", "P3-BOSS", "C4-01", "C4-O1", "C4-BOSS", "T5-01", "T5-O1", "T5-BOSS", "E6-01", "E6-O1", "E6-BOSS", "L7-01", "L7-O1", "L7-BOSS", "N8-01", "N8-O1", "N8-BOSS", "D9-01", "D9-O1", "D9-BOSS", "K10-01", "K10-O1", "K10-BOSS", "K11-01", "K11-O1", "K11-BOSS", "K12-01", "K12-O1", "K12-BOSS", "E13-01", "E13-O1", "E13-BOSS-FANN", "E13-BOSS-SHEPHERD", "H14-BOSS-KEEPER"]:
		var bdef: Dictionary = pd.get_battle(bid)
		assert_true(not bdef.is_empty(), "battle exists: %s" % bid)
		assert_true(gd.has_encounter(str(bdef.get("encounter_id", ""))), "battle %s encounter exists in GameData" % bid)
	return true


func test_forbidden_old_draft_terms() -> bool:
	var loaded: Dictionary = PrologueData.load_bundle("res://data/prologue")
	assert_true(bool(loaded.get("ok", false)), "bundle loads for forbidden term scan")
	var bundle: Dictionary = loaded.get("bundle", {}) as Dictionary
	var all_strings: Array[String] = []
	_collect_strings(bundle, all_strings)
	assert_true(all_strings.size() > 50, "scanned prologue text entries")

	var forbidden: Array[String] = [
		"先遣队",
		"第一批",
		"哈尔登",
		"沃斯",
		"名单受害者",
		"外星人",
		"外星文明",
		"圈养",
	]
	for term: String in forbidden:
		var hit: String = ""
		for s: String in all_strings:
			if s.contains(term):
				hit = s
				break
		assert_eq(hit, "", "forbidden old-draft/spoiler term absent: %s" % term)
	return true


func test_mainline_dialogue_spoiler_boundary() -> bool:
	var res: Dictionary = PrologueData.load_all("res://data/prologue")
	var pd: PrologueData = res.get("data") as PrologueData
	assert_true(pd != null, "PrologueData loaded for spoiler boundary check")
	if pd == null:
		return true

	var restricted_mainline_pre_ch12: Array[String] = ["牧者", "外方", "保留地"]
	var restricted_pre_ch08: Array[String] = ["第13颗", "第十三颗", "十三颗", "归巢", "守巢者", "井主", "永生换体", "第13颗坐标", "第十三颗坐标"]
	var restricted_ch08_to_ch10_locked: Array[String] = ["归巢", "井主", "永生换体", "换体", "第13颗坐标", "第十三颗坐标", "相位井", "那口井", "守巢者", "隐藏之王", "凡恩永生"]
	var restricted_ch11_still_locked: Array[String] = ["归巢", "井主", "永生换体", "换体", "相位迁移", "第13颗坐标", "第十三颗坐标", "相位井", "守巢者", "隐藏之王", "凡恩永生"]
	var restricted_ch12_still_locked: Array[String] = ["隐藏之王", "凡恩永生", "每任王都是凡恩", "凡恩与井主交易", "凡恩亲口承认", "归巢", "守巢者"]
	var restricted_ch13_still_locked: Array[String] = ["归巢", "守巢者"]
	var ch08_thirteenth_hits: int = 0
	var ch11_well_hits: int = 0
	var ch12_truth_hits: int = 0
	var ch13_fann_hits: int = 0
	var ch14_guichao_hits: int = 0
	for did: String in pd.dialogue_order:
		var dlg: Dictionary = pd.get_dialogue(did)
		var is_main: bool = (str(dlg.get("category", "")) == "main")
		var is_ch08_to_ch10: bool = did.begins_with("d_n8_") or did.begins_with("d_k9_") or did.begins_with("d_k10_")
		var is_ch11: bool = did.begins_with("d_k11_")
		var is_ch12: bool = did.begins_with("d_k12_")
		var is_ch13: bool = did.begins_with("d_e13_")
		var is_ch14: bool = did.begins_with("d_h14_")
		var is_pre_ch08: bool = (not is_ch08_to_ch10) and (not is_ch11) and (not is_ch12) and (not is_ch13) and (not is_ch14)
		for n_raw: Variant in (dlg.get("nodes", []) as Array):
			var txt: String = str((n_raw as Dictionary).get("text", ""))
			if is_main and not is_ch12 and not is_ch13 and not is_ch14:
				for word: String in restricted_mainline_pre_ch12:
					assert_true(not txt.contains(word), "pre-CH12 mainline dialogue %s does not leak '%s'" % [did, word])
			if is_pre_ch08:
				for sp: String in restricted_pre_ch08:
					assert_true(not txt.contains(sp), "pre-CH08 dialogue %s does not leak '%s'" % [did, sp])
			elif is_ch08_to_ch10:
				if txt.contains("十三颗"):
					ch08_thirteenth_hits += 1
				for lk: String in restricted_ch08_to_ch10_locked:
					assert_true(not txt.contains(lk), "CH08-CH10 dialogue %s keeps '%s' locked" % [did, lk])
			elif is_ch11:
				if txt.contains("一口井") or txt == "井？":
					ch11_well_hits += 1
				for lk11: String in restricted_ch11_still_locked:
					assert_true(not txt.contains(lk11), "CH11 dialogue %s keeps '%s' locked" % [did, lk11])
			elif is_ch12:
				if txt.contains("井主") or txt.contains("永生换体") or txt.contains("第13颗坐标"):
					ch12_truth_hits += 1
				for lk12: String in restricted_ch12_still_locked:
					assert_true(not txt.contains(lk12), "CH12 dialogue %s keeps '%s' locked (CH13/CH14 5-tier gate)" % [did, lk12])
			elif is_ch13:
				if txt.contains("隐藏之王") or txt.contains("每任王都是凡恩") or txt.contains("凡恩与井主交易"):
					ch13_fann_hits += 1
				for lk13: String in restricted_ch13_still_locked:
					assert_true(not txt.contains(lk13), "CH13 dialogue %s keeps '%s' locked (CH14 5-tier gate)" % [did, lk13])
			elif is_ch14:
				if txt.contains("归巢") or txt.contains("守巢者"):
					ch14_guichao_hits += 1
	assert_true(ch08_thirteenth_hits >= 1, "CH08+ executes legal reveal of 十三颗 (%d hits)" % ch08_thirteenth_hits)
	assert_true(ch11_well_hits >= 1, "CH11 executes first legal reveal of lore '井' (%d hits)" % ch11_well_hits)
	assert_true(ch12_truth_hits >= 1, "CH12 executes first legal reveal of 井主/永生换体/第13颗坐标 (%d hits)" % ch12_truth_hits)
	assert_true(ch13_fann_hits >= 1, "CH13 executes first legal reveal of 隐藏之王/凡恩永生 (%d hits)" % ch13_fann_hits)
	assert_true(ch14_guichao_hits >= 1, "CH14 executes first legal reveal of 归巢/守巢者 (%d hits)" % ch14_guichao_hits)
	return true


func test_optional_encounters_and_calm_weather_pool() -> bool:
	var core_res: Dictionary = DataLoader.load_all("res://data")
	var gd: GameData = core_res.get("data") as GameData
	assert_true(gd != null, "GameData loaded")
	if gd == null:
		return true
	assert_eq(gd.encounters.size(), 10, "standard encounters count unchanged (10)")
	assert_eq(gd.prologue_encounters.size(), 2, "2 prologue optional encounters loaded")
	assert_true(gd.has_encounter("p_o01_cargo"), "p_o01_cargo accessible")
	assert_true(gd.has_encounter("p_o02_patrol"), "p_o02_patrol accessible")
	assert_true(gd.zone_pools.has("prologue_calm"), "prologue_calm weather pool exists")
	var calm_pool: Dictionary = gd.zone_pools["prologue_calm"] as Dictionary
	assert_eq(calm_pool.size(), 1, "prologue_calm has only 1 weather entry")
	assert_true(calm_pool.has("calm"), "prologue_calm contains calm")
	return true


func test_reject_bad_cross_refs() -> bool:
	var core_res: Dictionary = DataLoader.load_all("res://data")
	var gd: GameData = core_res.get("data") as GameData
	var loaded: Dictionary = PrologueData.load_bundle("res://data/prologue")
	var bad_bundle: Dictionary = (loaded.get("bundle", {}) as Dictionary).duplicate(true)

	# 1. Unknown card in start_deck
	var cfg: Dictionary = bad_bundle["config"] as Dictionary
	var sdeck: Array = cfg["start_deck"] as Array
	(sdeck[0] as Dictionary)["card_id"] = "nonexistent_card_xyz"
	# 2. Unknown encounter in battles
	var battles_arr: Array = (bad_bundle["battles"] as Dictionary)["battles"] as Array
	(battles_arr[0] as Dictionary)["encounter_id"] = "nonexistent_encounter_xyz"
	# 3. Unknown clue in synth
	var synth_arr: Array = (bad_bundle["synth"] as Dictionary)["recipes"] as Array
	((synth_arr[0] as Dictionary)["requires"] as Array)[0] = "C99"
	# 4. Unknown exit target in areas
	var areas_arr: Array = (bad_bundle["areas"] as Dictionary)["areas"] as Array
	(((areas_arr[0] as Dictionary)["exits"] as Array)[0] as Dictionary)["target_area"] = "p99_void"

	var errs: Array[String] = PrologueData.validate_bundle(bad_bundle, gd)
	assert_has_error_containing(errs, "nonexistent_card_xyz", "reject unknown start_deck card")
	assert_has_error_containing(errs, "nonexistent_encounter_xyz", "reject unknown encounter_id")
	assert_has_error_containing(errs, "C99", "reject unknown synth clue_id")
	assert_has_error_containing(errs, "p99_void", "reject unknown area exit")
	return true
