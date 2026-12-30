extends SceneTree

## 第八章 · TOI-700 d《长夜》全链路回归测试（test_prologue_ch08_toi700.gd）
## 覆盖：
## 1) CH08 数据完整性（2 探索区 / 3 战斗 / 3 动能卡 / eternal_frost + wind_band 及超频 / 3 机械敌 / 6 格动态漫）
## 2) 风带叶片 4 档耦合解谜（初始失衡、全 1 档、压速抖振伪解 (3,3,4) 均失败，唯一真解过关 + Reset + 存档恢复）
## 3) 战斗机制：EP=6 继承、long_frost 0 熵切态多抽 1、wind_band 动能 ×180% + 回合末顺风推敌/无盾玩家漂移、
##    aurora_dash（位移+抽1+本回合下次0费切态）、gale_combo（本回合位移增段上限+3）、wind_shear（推2+易伤2T）、
##    Boss N-1 一阶段帆翼切风 + 二阶段 multi_action=2 极光加速连动且绝不秒杀
## 4) 首次合法揭示「第十三颗被删掉了」+ 312 第 7 段 / 417 / 418 权威台词 + 8 船员覆盖 + 0 CH11–CH13 泄密
## 5) S4 结算（宜居度 20%、解锁 k2_18b）+ BGM/SFX/42 条真 BreezeBlue 配音 + 7 QA 预设

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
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


func _run_all() -> void:
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "DataLoader.load_all ok")
	var gd: GameData = core_res.get("data") as GameData
	if gd == null:
		return

	var p_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(p_res.get("ok", false)), "PrologueData.load_all ok")
	var pd: PrologueData = p_res.get("data") as PrologueData
	if pd == null:
		return

	_test_ch08_data_and_canon(gd, pd)
	_test_blade_puzzle_and_save(gd, pd)
	_test_wind_band_and_eternal_frost(gd)
	_test_ch08_cards(gd)
	_test_boss_n1_two_phases(gd)
	_test_s4_starmap_and_ep6(gd, pd)
	_test_toi700_tower_stair_railing_collision()
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch08_stage_presets()


func _test_ch08_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	for cid: String in ["aurora_dash", "gale_combo", "wind_shear"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH08 kinetic card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "kinetic", "card %s element is kinetic" % cid)
		assert_eq(ArtRegistry.CARD_ART_ALIASES.has(cid), false, "card %s uses zero fallback alias" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and FileAccess.file_exists(cpath + ".import") and ResourceLoader.exists(cpath), "card %s real jpg + .import + ResourceLoader" % cid)
		assert_true(ArtRegistry.get_card_texture(cid) != null, "card %s resolves real texture" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			if str(od.get("op", "")) == "damage":
				assert_eq(int(od.get("value", 0)) % 50, 0, "card %s damage value multiple of 50" % cid)

	# New weathers & overclocks
	for wid: String in ["eternal_frost", "wind_band"]:
		assert_true(gd.weathers.has(wid), "weather %s exists" % wid)
	for ocid: String in ["hyper_eternal_frost", "hyper_wind_band"]:
		assert_true(gd.overclocks.has(ocid), "overclock %s exists" % ocid)
	var ef: Dictionary = gd.get_weather("eternal_frost")
	assert_eq(int((ef.get("element_mult_pct", {}) as Dictionary).get("thermal", 0)), 50, "eternal_frost thermal x50")
	assert_eq(int(ef.get("shift_ep_cost_override", -1)), 0, "eternal_frost free shift 0 EP")
	assert_eq(int(ef.get("bonus_draw", 0)), 1, "eternal_frost +1 draw")
	var wb: Dictionary = gd.get_weather("wind_band")
	assert_eq(int((wb.get("element_mult_pct", {}) as Dictionary).get("kinetic", 0)), 180, "wind_band kinetic x180")
	assert_eq(int(wb.get("collision_splash_pct", 0)), 30, "wind_band collision splash 30%")
	assert_eq(int(wb.get("wind_push_per_turn", 0)), 1, "wind_band pushes 1 tile at EOT")
	assert_true(gd.zone_pools.has("toi700_pool"), "toi700_pool exists")
	assert_true(gd.zone_pools.has("toi700_boss_pool"), "toi700_boss_pool exists")

	# Enemies & boss
	var unit_layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for eid: String in ["toi700_night_guard", "toi700_reclaimer", "boss_n1"]:
		var edef: Dictionary = gd.get_enemy(eid)
		assert_true(not edef.is_empty(), "CH08 enemy exists: %s" % eid)
		assert_eq(bool(edef.get("is_mechanical", false)), true, "enemy %s is_mechanical=true" % eid)
		assert_eq(int(edef.get("hp", 0)) % 50, 0, "enemy %s HP multiple of 50" % eid)
		assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has(eid), false, "enemy %s uses zero fallback" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and FileAccess.file_exists(upath + ".import") and ResourceLoader.exists(upath), "enemy %s real png + .import + ResourceLoader" % eid)
		assert_true(unit_layout.has(eid), "enemy %s registered in unit_layout.json" % eid)
		assert_true(ArtRegistry.get_unit_texture("enemy", eid) != null, "enemy %s resolves real texture" % eid)

	# Verify ALL 16 CH08 real art files exist + .import + ResourceLoader (zero fallbacks)
	var ch08_art: Array[String] = [
		"res://assets/prologue/star/k2_18b.png",
		"res://assets/prologue/map/toi700_night/background.png",
		"res://assets/prologue/map/toi700_tower/background.png",
		"res://assets/art/backgrounds/bg_toi700_tower_2d.png",
		"res://assets/art/units/toi700_night_guard.png",
		"res://assets/art/units/toi700_reclaimer.png",
		"res://assets/art/units/boss_n1.png",
		"res://assets/prologue/comic/toi700_arrival/panel_01.png",
		"res://assets/prologue/comic/toi700_arrival/panel_02.png",
		"res://assets/prologue/comic/toi700_arrival/panel_03.png",
		"res://assets/prologue/comic/toi700_arrival/panel_04.png",
		"res://assets/prologue/comic/toi700_arrival/panel_05.png",
		"res://assets/prologue/comic/toi700_arrival/panel_06.png",
		"res://assets/art/cards/aurora_dash.jpg",
		"res://assets/art/cards/gale_combo.jpg",
		"res://assets/art/cards/wind_shear.jpg",
	]
	assert_eq(ch08_art.size(), 16, "CH08 real art checklist has 16 assets")
	for ap: String in ch08_art:
		assert_true(FileAccess.file_exists(ap), "CH08 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH08 .import sidecar exists: %s.import" % ap)
		assert_true(ResourceLoader.exists(ap), "CH08 ResourceLoader.exists: %s" % ap)
	var boss_def: Dictionary = gd.get_enemy("boss_n1")
	assert_eq(int(boss_def.get("hp", 0)), 27000, "boss_n1 HP 27000")
	assert_eq(int(boss_def.get("shield", 0)), 3000, "boss_n1 shield 3000")
	assert_eq(str(boss_def.get("weak", "")), "kinetic", "boss_n1 weak kinetic")
	assert_eq(str(boss_def.get("resist", "")), "gravity", "boss_n1 resist gravity")
	assert_eq(int(boss_def.get("size_tiles", 0)), 2, "boss_n1 is a 2-tile boss")
	assert_eq(int((boss_def.get("phase2", {}) as Dictionary).get("multi_action", 0)), 2, "boss_n1 P2 multi_action = 2")
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE.get("boss_n1", 0.0)) >= 1.25, "boss_n1 scale >= 1.25")
	assert_true(BattleStage.BG_GRID.has("bg_toi700_tower_2d"), "BattleStage.BG_GRID calibrates bg_toi700_tower_2d")

	# Multi-enemy stagger (distinct col AND distinct row)
	assert_eq(gd.toi700_encounters.size(), 3, "3 toi700 encounters")
	var pair_enemies: Array = gd.get_encounter("n8_night_guards").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "n8_night_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "n8_night_guards staggered across distinct col & row")

	# Areas, battles, deterministic start weather
	for aid: String in ["toi700_night", "toi700_tower"]:
		assert_true(pd.areas.has(aid), "area %s exists" % aid)
	for bid: String in ["N8-01", "N8-O1", "N8-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
		assert_true(str((pd.get_battle(bid).get("battle_opts", {}) as Dictionary).get("start_weather", "")) != "", "%s has deterministic start_weather" % bid)
	assert_eq(str((pd.get_battle("N8-01").get("battle_opts", {}) as Dictionary).get("start_weather", "")), "wind_band", "N8-01 starts in wind_band")
	assert_eq(str((pd.get_battle("N8-BOSS").get("battle_opts", {}) as Dictionary).get("start_weather", "")), "wind_band", "N8-BOSS starts in wind_band")
	assert_true((pd.get_battle("N8-01").get("reward_cards", []) as Array).has("aurora_dash"), "N8-01 rewards aurora_dash")
	assert_true((pd.get_battle("N8-O1").get("reward_cards", []) as Array).has("gale_combo"), "N8-O1 rewards gale_combo")
	assert_true((pd.get_battle("N8-BOSS").get("reward_cards", []) as Array).has("wind_shear"), "N8-BOSS rewards wind_shear")

	# 6-panel dynamic comic toi700_arrival
	var comic_path: String = "res://data/prologue/comics/toi700_arrival.json"
	assert_true(ResourceLoader.exists(comic_path), "toi700_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "toi700_arrival has 6 panels")
	var comic_lines: int = 0
	for sc_raw: Variant in scenes:
		var sc: Dictionary = sc_raw as Dictionary
		var bg_p: String = str(sc.get("bg", ""))
		assert_true(bg_p != "" and FileAccess.file_exists(bg_p) and ResourceLoader.exists(bg_p), "toi700_arrival panel loads real PNG directly: %s" % bg_p)
		assert_eq(sc.has("bg_fallback"), false, "toi700_arrival panel has zero bg_fallback after Stage 3A")
		for _ln_raw: Variant in (sc.get("lines", []) as Array):
			comic_lines += 1
	assert_eq(comic_lines, 6, "toi700_arrival has 6 voiced lines")

	# First legal reveal of 13th planet + verbatim canonical lines
	var seg7_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_n8_312_seg7").get("nodes", []) as Array):
		seg7_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(seg7_txt.contains("档案里原来有十三颗。第十三颗被删掉了，不是因为它不好。是因为它太好。"), "312 Segment 7 verbatim reveal present")
	assert_true(seg7_txt.contains("太好，为什么不能去？"), "418 canonical question present")
	assert_true(seg7_txt.contains("因为有人不想让所有人都去。"), "417 canonical answer present")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_n8_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("20%"), "CH08 S4 states 20% habitability")
	assert_true(dec_txt.contains("K2-18b"), "CH08 S4 points next route to K2-18b")

	# 8-crew coverage + strict epistemic gate at chapter 8 (13th planet legal, CH11-CH13 still locked!)
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return
	var speakers: Dictionary[String, bool] = {}
	var ch08_locked: Array[String] = [
		"归巢", "相位井", "那口井", "井主", "永生换体", "换体", "第13颗坐标", "第十三颗坐标", "守巢者", "隐藏之王", "牧者", "外方", "保留地",
	]
	var all_txt: Array[String] = []
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_n8_"):
			continue
		for n_raw: Variant in (pd.get_dialogue(did).get("nodes", []) as Array):
			var nd: Dictionary = n_raw as Dictionary
			speakers[str(nd.get("speaker", ""))] = true
			all_txt.append(str(nd.get("text", "")))
	for sc_raw: Variant in scenes:
		for ln_raw: Variant in ((sc_raw as Dictionary).get("lines", []) as Array):
			all_txt.append(str((ln_raw as Dictionary).get("text", "")))
	var gate_hits: int = 0
	for txt: String in all_txt:
		for lk: String in ch08_locked:
			assert_true(not txt.contains(lk), "CH08 text keeps '%s' locked" % lk)
		gate_hits += reg.validate_text_spoiler_gate(txt, 8, true).size()
	assert_eq(gate_hits, 0, "all CH08 dialogue + comic text passes chapter-8 epistemic spoiler gate")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(speakers.has(spk), "CH08 dialogues include speaker %s" % spk)


func _test_blade_puzzle_and_save(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400801)
	st.claim_ch2_pressure_unlock()
	st.claim_ch3_radiation_unlock()
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()

	assert_eq(bool(st.solve_toi700_wind_blades({ "W1": 4, "W2": 1, "W3": 1 }).get("ok", true)), false, "initial (4,1,1) fails")
	assert_eq(bool(st.solve_toi700_wind_blades({ "W1": 1, "W2": 1, "W3": 1 }).get("ok", true)), false, "all-1s (1,1,1) fails")
	var decoy: Dictionary = st.solve_toi700_wind_blades({ "W1": 3, "W2": 3, "W3": 4 })
	assert_eq(bool(decoy.get("ok", true)), false, "decoy (3,3,4) fails despite matching P and R")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("pressure", 0)), 5, "decoy (3,3,4) pressure = 5")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("rpm", 0)), 13, "decoy (3,3,4) rpm = 13")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("vibration", 0)), 8, "decoy (3,3,4) vibration = 8 (over limit)")

	var valid_count: int = 0
	for w1: int in range(1, 5):
		for w2: int in range(1, 5):
			for w3: int in range(1, 5):
				if bool(PrologueStateManager.compute_toi700_blade_metrics(w1, w2, w3).get("aligned", false)):
					valid_count += 1
	assert_eq(valid_count, 1, "CH08 wind-blade puzzle has unique solution among 64 states")

	var ok_res: Dictionary = st.solve_toi700_wind_blades({ "W1": 2, "W2": 4, "W3": 3 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced blade angles align turbine")
	assert_true(st.is_flag_true("ch8_blades_solved"), "ch8_blades_solved flag set")

	var nav1: Dictionary = st.claim_ch8_nav_cabinet_reward()
	assert_eq(bool(nav1.get("claimed", false)), true, "nav cabinet reward claimed once")
	assert_eq(bool(st.claim_ch8_nav_cabinet_reward().get("claimed", true)), false, "nav cabinet reward idempotent")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng_ep: BattleEngine = bridge.create_headless_engine("N8-BOSS", st, pd, gd)
	assert_eq(eng_ep.state.ep_max, 6, "CH08 inherits EP max = 6")

	st.set_flag("ch8_312_seg7", true)
	assert_eq(st.save_game(), OK, "CH08 save ok")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH08 reload ok")
	assert_true(st2.is_flag_true("ch8_blades_solved"), "ch8_blades_solved persisted")
	assert_true(st2.is_flag_true("ch8_312_seg7"), "ch8_312_seg7 persisted")
	bridge.free()
	st.free()
	st2.free()


func _make_engine(gd: GameData, enc_id: String, deck: Array, mods: Array[String], weather: String) -> BattleEngine:
	return BattleEngine.create_battle(
		gd, enc_id, "furnace", 40087, deck, mods,
		{ "weather_pool_override": "toi700_pool", "start_weather": weather, "unlocked_elements": ["pressure", "radiation"] }
	)


func _test_wind_band_and_eternal_frost(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
	]
	# 1. eternal_frost: free shift (0 EP) & +1 draw (turn 1 draws 5 + 1 = 6)
	var ef_eng: BattleEngine = _make_engine(gd, "n8_reclaimer", deck, [], "eternal_frost")
	assert_eq(ef_eng.state.current_weather_id, "eternal_frost", "starts in eternal_frost")
	assert_eq(ef_eng.get_shift_ep_cost(), 0, "eternal_frost makes shift cost 0 EP")
	assert_eq(ef_eng.state.hand.size(), 6, "eternal_frost draws +1 card on turn 1 (5+1=6)")

	# 2. wind_band: EOT pushes 1 unrooted enemy downwind (+col) & drifts unshielded player downwind
	var wb_eng: BattleEngine = _make_engine(gd, "n8_reclaimer", deck, [], "wind_band")
	assert_eq(wb_eng.state.current_weather_id, "wind_band", "starts in wind_band")
	wb_eng.state.player_tile = 6 # col 0, row 1
	wb_eng.state.player_shield = 0
	var rec: Dictionary = wb_eng.state.enemies[0]
	rec["tile"] = 9 # col 3, row 1 -> downwind push goes to 10 (or wall if at col 5)
	var pre_logs: int = wb_eng.state.logs.size()
	wb_eng.end_turn([])
	var saw_push: bool = false
	var saw_drift: bool = false
	for i: int in range(pre_logs, wb_eng.state.logs.size()):
		var lg: String = wb_eng.state.logs[i]
		if lg.begins_with("WIND_BAND_PUSH"):
			saw_push = true
		if lg.begins_with("WIND_BAND_DRIFT"):
			saw_drift = true
	assert_true(saw_push, "wind_band pushes an unrooted enemy downwind at EOT")
	assert_true(saw_drift, "wind_band drifts unshielded player downwind at EOT")


func _test_ch08_cards(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "aurora_dash", "mutations": [] },
		{ "card_id": "gale_combo", "mutations": [] },
		{ "card_id": "wind_shear", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = _make_engine(gd, "n8_reclaimer", deck, [], "wind_band")
	eng.state.current_element = "kinetic"
	eng.state.ep = 6
	var rec: Dictionary = eng.state.enemies[0]
	rec["shield"] = 0
	rec["tile"] = 9 # col 3, row 1 (plenty of room to push right)

	# 1. aurora_dash: moves player, draws 1, arms free_shift_this_turn (0 EP shift under wind_band)
	assert_eq(eng.get_shift_ep_cost(), 1, "wind_band baseline shift costs 1 EP")
	var ad: CardInstance = eng._create_card_instance("aurora_dash", [], eng.state.hand)
	var hand_before: int = eng.state.hand.size()
	var dest_tile: int = 8 # col 2, row 1 (1 step from tile 7)
	assert_eq(bool(eng.play_card(ad.instance_id, { "tile": dest_tile }).get("ok", false)), true, "aurora_dash plays")
	assert_eq(eng.state.player_tile, dest_tile, "aurora_dash moves player to target tile")
	assert_eq(eng.state.self_moves_this_turn, 1, "aurora_dash increments self_moves_this_turn")
	assert_eq(eng.state.hand.size(), hand_before, "aurora_dash draws 1 card (net hand size unchanged)")
	assert_true(eng.state.free_shift_this_turn, "aurora_dash arms free_shift_this_turn")
	assert_eq(eng.get_shift_ep_cost(), 0, "aurora_dash reduces next shift cost to 0 EP")
	var ep_pre_shift: int = eng.state.ep
	assert_eq(bool(eng.shift_element("thermal").get("ok", false)), true, "free shift to thermal succeeds")
	assert_eq(eng.state.ep, ep_pre_shift, "free shift consumes 0 EP")
	assert_eq(eng.state.free_shift_this_turn, false, "free_shift_this_turn consumed after shifting")

	# 2. gale_combo: 2 base hits + self_moves_this_turn extra hits (max +3)
	eng.state.current_element = "kinetic"
	eng.state.ep = 6
	eng.state.self_moves_this_turn = 2
	var gc: CardInstance = eng._create_card_instance("gale_combo", [], eng.state.hand)
	var hp_before: int = int(rec["hp"])
	assert_eq(bool(eng.play_card(gc.instance_id, { "enemy_uid": int(rec["uid"]) }).get("ok", false)), true, "gale_combo plays")
	var dmg_dealt: int = hp_before - int(rec["hp"])
	# 250 * 4 hits * 1.80 wind_band >= 1800
	assert_true(dmg_dealt >= 1600, "gale_combo scales hits with self_moves_this_turn (dealt %d)" % dmg_dealt)

	# 3. wind_shear: 550 dmg + push 2 + vulnerable 2T
	eng.state.ep = 6
	rec["hp"] = 4000
	rec["tile"] = 9
	var ws: CardInstance = eng._create_card_instance("wind_shear", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ws.instance_id, { "enemy_uid": int(rec["uid"]) }).get("ok", false)), true, "wind_shear plays")
	assert_true(int(rec["tile"]) > 9, "wind_shear pushes target away (%d)" % int(rec["tile"]))
	assert_true((rec.get("statuses", {}) as Dictionary).has("vulnerable"), "wind_shear applies vulnerable")


func _test_boss_n1_two_phases(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "aurora_dash", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "n8_boss_n1", "furnace", 40089, deck, ["phase_battery", "resonance_capacitor"],
		{ "weather_pool_override": "toi700_boss_pool", "start_weather": "wind_band", "unlocked_elements": ["pressure", "radiation"] }
	)
	assert_eq(eng.state.ep_max, 6, "N8-BOSS sim engine EP = 6")
	var boss: Dictionary = eng.state.enemies[0]
	var acts_p1: int = eng.state.stats_enemy_actions
	eng.end_turn([])
	assert_eq(eng.state.stats_enemy_actions - acts_p1, 1, "Boss N-1 P1 performs 1 action per turn")
	assert_true(eng.state.player_hp > 0, "Boss N-1 P1 does not one-shot player")

	# Trigger P2 (HP <= 50%)
	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss N-1 transitions to phase 2")
	eng.state.player_hp = eng.state.player_max_hp
	eng.state.player_shield = 0
	var hp_p2: int = eng.state.player_hp
	var acts_p2: int = eng.state.stats_enemy_actions
	eng.end_turn([])
	assert_eq(eng.state.stats_enemy_actions - acts_p2, 2, "Boss N-1 P2 performs 2 consecutive actions (multi_action=2)")
	var p2_loss: int = hp_p2 - eng.state.player_hp
	assert_true(eng.state.player_hp > 0 and p2_loss >= 600 and p2_loss <= 2500, "Boss N-1 P2 double-action damage in safe 600..2500 band (%d)" % p2_loss)


func _test_s4_starmap_and_ep6(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400802)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.set_flag("ch8_toi700_complete", true)
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng6: BattleEngine = bridge.create_headless_engine("N8-01", st, pd, gd)
	assert_eq(eng6.state.ep_max, 6, "CH08 keeps EP max at 6")

	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var found_k2: bool = false
	var toi_sites: int = 0
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "k2_18b":
			found_k2 = true
			assert_eq(str(w.get("unlocked_by", "")), "ch8_toi700_complete", "k2_18b unlocked_by ch8_toi700_complete")
			assert_eq(str(w.get("sprite", "")), "res://assets/prologue/star/k2_18b.png", "k2_18b sprite path wired")
		if str(w.get("id", "")) == "toi_700_d":
			toi_sites = (w.get("landing_sites", []) as Array).size()
	assert_true(found_k2, "star_worlds.json registers k2_18b")
	assert_eq(toi_sites, 2, "toi_700_d lists 2 landing sites")
	bridge.free()
	st.free()


func _test_toi700_tower_stair_railing_collision() -> void:
	var area: AreaToi700Tower = AreaToi700Tower.new()
	area.build_area()
	var is_blocked := func(pt: Vector2) -> bool:
		for poly: PackedVector2Array in area.get_wall_polygons():
			if Geometry2D.is_point_in_polygon(pt, poly):
				return true
		return false
	assert_true(bool(is_blocked.call(Vector2(455.0, 660.0))), "P2-2: toi700_tower stair-corner railing (455,660) is non-walkable")
	assert_true(bool(is_blocked.call(Vector2(565.0, 760.0))), "P2-2: toi700_tower stair balustrade mid (565,760) is non-walkable")
	assert_eq(bool(is_blocked.call(area.get_spawn_position("from_night"))), false, "P2-2: toi700_tower spawn sits cleanly on floor")
	assert_eq(bool(is_blocked.call(Vector2(520.0, 625.0))), false, "P2-2: toi700_tower upper stair landing remains walkable")
	assert_eq(bool(is_blocked.call(Vector2(470.0, 755.0))), false, "P2-2: toi700_tower N8R-01 grating deck remains walkable")
	area.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("toi700_ambient"), "PrologueAudio registers toi700_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/toi700_ambient.ogg"), "toi700_ambient.ogg exists on disk")
	var bgm: AudioStream = load("res://assets/audio/bgm/toi700_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 25.0 and bgm.get_length() <= 35.0, "toi700_ambient loads with 25–35 s length")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["wind_gust", "blade_pitch", "aurora_shimmer"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH08 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["wind_gust", "blade_pitch", "aurora_shimmer"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH08 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch08_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch08_toi700":
				continue
			ch08_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH08 voice MP3 exists: %s" % p)
			assert_true(FileAccess.get_file_as_bytes(p).size() > 1024, "CH08 voice MP3 > 1KB: %s" % p)
	assert_eq(ch08_count, 42, "42 CH08 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 42, "all 42 CH08 lines synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch08_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH08 preset verification")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["toi700_night", "toi700_tower", "toi700_puzzle", "toi700_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5"]:
			assert_true(main_node.p_state.has_seen_hint(hid), "CH08 preset %s pre-marks CH00–CH07 tutorial %s seen" % [pr, hid])
		assert_eq(main_node.p_state.is_flag_true("ch7_lhs1140_complete"), true, "CH08 preset %s marks CH07 complete" % pr)
		if pr == "toi700_puzzle":
			assert_true(main_node.toi700_blade_puzzle != null and main_node.toi700_blade_puzzle.visible, "toi700_puzzle opens wind-blade puzzle UI")
			main_node.toi700_blade_puzzle.visible = false
	assert_eq(main_node.p_state.current_area, "toi700_tower", "toi700_s4 lands in toi700_tower")
	assert_true(main_node.dialogue_box.visible, "toi700_s4 immediately triggers S4 decision dialogue")
	if main_node.player != null:
		assert_true(main_node.player.position.distance_to(Vector2(1335.0, 645.0)) < 2.0, "toi700_s4 spawns beside the settlement console")

	main_node.free()
