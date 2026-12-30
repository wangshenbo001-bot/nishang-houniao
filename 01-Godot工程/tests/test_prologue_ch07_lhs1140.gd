extends SceneTree

## 第七章 · LHS 1140 b《高重》全链路回归测试（test_prologue_ch07_lhs1140.gd）
## 覆盖：
## 1) CH07 数据完整性（2 探索区 / 3 战斗 / 3 重力卡 / high_gravity 及其超频 / 3 机械敌 / 6 格《六次失败》8 句）
## 2) 既有 heavy_gravity 天气零覆写；high_gravity 硬科幻校准（重力 ×200%、displacement_penalty 1）
## 3) 配重升降 4 档耦合解谜（初始失衡、全 1 档、静载伪解 (3,3,4) 均失败，唯一真解过关 + 存档恢复 + L-1 总线深重力井）
## 4) 战斗机制：EP=6 继承、敌方推拉 -1、自身位移保底 1 格 +5% 过载、高重反射自动触发、配重坠落/深重力井/重压、
##    Boss L-1 一阶段锁地免疫推拉、二阶段解锚并撒重力井
## 5) 312 第 6 段逐字校验 + 417 右臂核心 L-1 总线本地解封（零因果悖论）+ 6% 宜居度 + 8 船员 + 0 CH08–CH13 泄露
## 6) S4 结算（解锁 toi_700_d）+ BGM/SFX/46 条真 BreezeBlue 配音 + 7 QA 预设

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

	_test_ch07_data_and_canon(gd, pd)
	_test_counterweight_puzzle_and_save(gd, pd)
	_test_high_gravity_displacement_rules(gd)
	_test_ch07_cards(gd)
	_test_boss_l1_two_phases(gd)
	_test_s4_starmap_and_ep6(gd, pd)
	await _test_lhs_mine_abyss_collision()
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch07_stage_presets()


func _test_ch07_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	for cid: String in ["ballast_drop", "deep_well", "heavy_press"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH07 gravity card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "gravity", "card %s element is gravity" % cid)
		assert_eq(ArtRegistry.CARD_ART_ALIASES.has(cid), false, "card %s uses zero fallback alias" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and FileAccess.file_exists(cpath + ".import") and ResourceLoader.exists(cpath), "card %s real jpg + .import + ResourceLoader" % cid)
		assert_true(ArtRegistry.get_card_texture(cid) != null, "card %s resolves real texture" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			for k: String in ["value", "turns"]:
				if od.has(k) and k == "value" and str(od.get("op", "")) in ["damage", "add_overload"]:
					assert_eq(int(od.get(k, 0)) % 50, 0, "card %s %s value is a multiple of 50" % [cid, str(od.get("op", ""))])

	# Existing heavy_gravity is preserved byte-for-byte in behaviour (displacement doubled, no penalty)
	var hg_old: Dictionary = gd.get_weather("heavy_gravity")
	assert_eq(int(hg_old.get("displacement_mult", 0)), 2, "legacy heavy_gravity keeps displacement x2")
	assert_eq(int(hg_old.get("displacement_penalty", 0)), 0, "legacy heavy_gravity has no displacement_penalty")
	assert_eq(int((hg_old.get("element_mult_pct", {}) as Dictionary).get("gravity", 0)), 200, "legacy heavy_gravity gravity x200 preserved")

	# New high_gravity (1.87g): gravity x200%, displacement_penalty 1
	assert_true(gd.weathers.has("high_gravity"), "weather high_gravity exists")
	assert_true(gd.overclocks.has("hyper_high_gravity"), "overclock hyper_high_gravity exists")
	var hw: Dictionary = gd.get_weather("high_gravity")
	assert_eq(int((hw.get("element_mult_pct", {}) as Dictionary).get("gravity", 0)), 200, "high_gravity gravity x200")
	assert_eq(int(hw.get("displacement_penalty", 0)), 1, "high_gravity displacement_penalty = 1")
	var hoc: Dictionary = gd.get_overclock("hyper_high_gravity")
	assert_eq(int((hoc.get("element_mult_pct", {}) as Dictionary).get("gravity", 0)), 300, "hyper_high_gravity gravity x300")
	assert_eq(int(hoc.get("well_crush_dmg", 0)), 250, "hyper_high_gravity well crush +250")
	assert_eq(int(hoc.get("overload_per_play", 0)), 1000, "hyper_high_gravity +10% overload per play")
	assert_true(gd.zone_pools.has("lhs1140_pool"), "lhs1140_pool exists")
	assert_true(gd.zone_pools.has("lhs1140_boss_pool"), "lhs1140_boss_pool exists")

	var unit_layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for eid: String in ["lhs_ore_hauler", "lhs_mine_guard", "boss_l1"]:
		var edef: Dictionary = gd.get_enemy(eid)
		assert_true(not edef.is_empty(), "CH07 enemy exists: %s" % eid)
		assert_eq(bool(edef.get("is_mechanical", false)), true, "enemy %s is_mechanical=true" % eid)
		assert_eq(int(edef.get("hp", 0)) % 50, 0, "enemy %s HP multiple of 50" % eid)
		assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has(eid), false, "enemy %s uses zero fallback" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and FileAccess.file_exists(upath + ".import") and ResourceLoader.exists(upath), "enemy %s real png + .import + ResourceLoader" % eid)
		assert_true(unit_layout.has(eid), "enemy %s registered in unit_layout.json" % eid)
		assert_true(ArtRegistry.get_unit_texture("enemy", eid) != null, "enemy %s resolves real texture" % eid)

	# Verify ALL 16 CH07 real art files exist + .import + ResourceLoader (zero fallbacks)
	var ch07_art: Array[String] = [
		"res://assets/prologue/star/toi_700_d.png",
		"res://assets/prologue/map/lhs_canyon/background.png",
		"res://assets/prologue/map/lhs_mine/background.png",
		"res://assets/art/backgrounds/bg_lhs_mine_2d.png",
		"res://assets/art/units/lhs_ore_hauler.png",
		"res://assets/art/units/lhs_mine_guard.png",
		"res://assets/art/units/boss_l1.png",
		"res://assets/prologue/comic/lhs1140_six_failures/panel_01.png",
		"res://assets/prologue/comic/lhs1140_six_failures/panel_02.png",
		"res://assets/prologue/comic/lhs1140_six_failures/panel_03.png",
		"res://assets/prologue/comic/lhs1140_six_failures/panel_04.png",
		"res://assets/prologue/comic/lhs1140_six_failures/panel_05.png",
		"res://assets/prologue/comic/lhs1140_six_failures/panel_06.png",
		"res://assets/art/cards/ballast_drop.jpg",
		"res://assets/art/cards/deep_well.jpg",
		"res://assets/art/cards/heavy_press.jpg",
	]
	assert_eq(ch07_art.size(), 16, "CH07 real art checklist has 16 assets")
	for ap: String in ch07_art:
		assert_true(FileAccess.file_exists(ap), "CH07 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH07 .import sidecar exists: %s.import" % ap)
		assert_true(ResourceLoader.exists(ap), "CH07 ResourceLoader.exists: %s" % ap)
	var boss_def: Dictionary = gd.get_enemy("boss_l1")
	assert_eq(int(boss_def.get("hp", 0)), 27000, "boss_l1 HP 27000")
	assert_eq(int(boss_def.get("shield", 0)), 3000, "boss_l1 shield 3000")
	assert_eq(str(boss_def.get("weak", "")), "gravity", "boss_l1 weak gravity")
	assert_eq(str(boss_def.get("resist", "")), "kinetic", "boss_l1 resist kinetic")
	assert_eq(int(boss_def.get("size_tiles", 0)), 2, "boss_l1 is a 2-tile boss")
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE.get("boss_l1", 0.0)) >= 1.25, "boss_l1 Boss scale >= 1.25")
	assert_true(BattleStage.BG_GRID.has("bg_lhs_mine_2d"), "BattleStage.BG_GRID calibrates bg_lhs_mine_2d")

	# Multi-enemy stagger (distinct col AND distinct row)
	assert_eq(gd.lhs1140_encounters.size(), 3, "3 lhs1140 encounters")
	var pair_enemies: Array = gd.get_encounter("l7_ore_haulers").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "l7_ore_haulers has 2 haulers")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "l7_ore_haulers staggered across distinct col & row")

	# Areas, battles, deterministic start weather
	for aid: String in ["lhs_canyon", "lhs_mine"]:
		assert_true(pd.areas.has(aid), "area %s exists" % aid)
	for bid: String in ["L7-01", "L7-O1", "L7-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
		assert_eq(str((pd.get_battle(bid).get("battle_opts", {}) as Dictionary).get("start_weather", "")), "high_gravity", "%s deterministic start_weather high_gravity" % bid)
	assert_true((pd.get_battle("L7-01").get("reward_cards", []) as Array).has("ballast_drop"), "L7-01 rewards ballast_drop")
	assert_true((pd.get_battle("L7-O1").get("reward_modules", []) as Array).has("high_g_reflex"), "L7-O1 rewards high_g_reflex")
	assert_true((pd.get_battle("L7-BOSS").get("reward_cards", []) as Array).has("heavy_press"), "L7-BOSS rewards heavy_press")

	# 6-panel comic 《六次失败》
	var comic_path: String = "res://data/prologue/comics/lhs1140_six_failures.json"
	assert_true(ResourceLoader.exists(comic_path), "lhs1140_six_failures.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "six_failures has 6 panels")
	var comic_lines: int = 0
	var has_golden: bool = false
	for sc_raw: Variant in scenes:
		var sc: Dictionary = sc_raw as Dictionary
		var bg_p: String = str(sc.get("bg", ""))
		assert_true(bg_p != "" and FileAccess.file_exists(bg_p) and ResourceLoader.exists(bg_p), "six_failures panel loads real PNG directly: %s" % bg_p)
		assert_eq(sc.has("bg_fallback"), false, "six_failures panel has zero bg_fallback after Stage 3A")
		for ln_raw: Variant in (sc.get("lines", []) as Array):
			comic_lines += 1
			var ltxt: String = str((ln_raw as Dictionary).get("text", ""))
			if ltxt.contains("他不是第七个被选中的人。他是第七次，有人想要相信未来。"):
				has_golden = true
	assert_eq(comic_lines, 8, "six_failures has 8 voiced lines")
	assert_true(has_golden, "418 golden line present in six_failures panel 6")
	var pm_text: String = FileAccess.get_file_as_string("res://src/prologue/scenes/prologue_main.gd")
	assert_true(pm_text.contains("lhs1140_six_failures.json"), "prologue_main triggers six_failures comic at core handshake")

	# 312 Segment 6 verbatim, decrypted locally by 417's right-arm core via L-1 bus (zero causality paradox)
	var seg6_found: bool = false
	var bus_local: bool = false
	for n_raw: Variant in (pd.get_dialogue("d_l7_312_seg6").get("nodes", []) as Array):
		var nt: String = str((n_raw as Dictionary).get("text", ""))
		if nt.contains("我试过六次。每一次，核心都在第二个月烧穿载体。第七次，我没有再找孩子——我把核心放进我儿子身上。"):
			seg6_found = true
		if nt.contains("L-1 总线") and nt.contains("右臂只读扇区") and nt.contains("本地解封"):
			bus_local = true
	assert_true(seg6_found, "312 Segment 6 verbatim line present")
	assert_true(bus_local, "Segment 6 decrypted locally by 417 right-arm read-only sector via L-1 bus")
	var seven_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_l7_seven").get("nodes", []) as Array):
		seven_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(seven_txt.contains("不在矿站服务器里") and seven_txt.contains("右臂"), "7 confirms recording lives in 417 right arm, not mine server")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_l7_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("6%"), "CH07 S4 states 6% habitability")
	assert_true(dec_txt.contains("TOI-700 d"), "CH07 S4 points next route to TOI-700 d")

	# 8-crew coverage + 0 CH08–CH13 leaks via the ontology spoiler gate at chapter 7
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return
	var speakers: Dictionary[String, bool] = {}
	var ch07_forbidden: Array[String] = [
		"十三颗", "第13颗", "归巢", "相位井", "那口井", "井主", "换体", "顾长明", "牧者", "外方", "保留地",
	]
	var all_txt: Array[String] = []
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_l7_"):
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
		for fb: String in ch07_forbidden:
			assert_true(not txt.contains(fb), "CH07 text free of '%s'" % fb)
		gate_hits += reg.validate_text_spoiler_gate(txt, 7, true).size()
	assert_eq(gate_hits, 0, "all CH07 dialogue + comic text passes chapter-7 spoiler gate (lore 井 locked, mining compounds allowed)")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(speakers.has(spk), "CH07 dialogues include speaker %s" % spk)


func _test_counterweight_puzzle_and_save(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400701)
	st.claim_ch2_pressure_unlock()
	st.claim_ch3_radiation_unlock()
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()

	assert_eq(bool(st.solve_lhs_counterweight({ "A": 1, "B": 4, "C": 1 }).get("ok", true)), false, "initial (1,4,1) fails")
	assert_eq(bool(st.solve_lhs_counterweight({ "A": 1, "B": 1, "C": 1 }).get("ok", true)), false, "all-1s (1,1,1) fails")
	var decoy: Dictionary = st.solve_lhs_counterweight({ "A": 3, "B": 3, "C": 4 })
	assert_eq(bool(decoy.get("ok", true)), false, "decoy (3,3,4) fails despite green static load")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("static_load", 0)), 19, "decoy (3,3,4) static load trap = 19")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("moment", 0)), 1, "decoy (3,3,4) moment = 1 (off target)")

	var valid_count: int = 0
	for a: int in range(1, 5):
		for b: int in range(1, 5):
			for c: int in range(1, 5):
				if bool(PrologueStateManager.compute_lhs_counterweight_metrics(a, b, c).get("balanced", false)):
					valid_count += 1
	assert_eq(valid_count, 1, "CH07 counterweight puzzle has unique solution among 64 states")

	var ok_res: Dictionary = st.solve_lhs_counterweight({ "A": 4, "B": 2, "C": 3 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced counterweights balance the lift")
	assert_true(st.is_flag_true("ch7_counterweight_solved"), "ch7_counterweight_solved flag set")

	var bus1: Dictionary = st.claim_ch7_core_bus_reward()
	assert_eq(bool(bus1.get("claimed", false)), true, "L-1 core bus reward claimed once")
	assert_true((bus1.get("cards", []) as Array).has("deep_well"), "L-1 core bus grants deep_well")
	assert_eq(bool(st.claim_ch7_core_bus_reward().get("claimed", true)), false, "L-1 core bus reward idempotent")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var req: Dictionary = bridge.build_battle_request("L7-BOSS", st, pd)
	assert_eq(str((req.get("battle_opts", {}) as Dictionary).get("start_weather", "")), "high_gravity", "L7-BOSS deterministic high_gravity")
	var eng_ep: BattleEngine = bridge.create_headless_engine("L7-BOSS", st, pd, gd)
	assert_eq(eng_ep.state.ep_max, 6, "CH07 inherits EP max = 6 (phase_battery + resonance_capacitor)")

	st.set_flag("ch7_312_seg6", true)
	assert_eq(st.save_game(), OK, "CH07 save ok")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH07 reload ok")
	assert_true(st2.is_flag_true("ch7_counterweight_solved"), "ch7_counterweight_solved persisted")
	assert_true(st2.is_flag_true("ch7_312_seg6"), "ch7_312_seg6 persisted")
	bridge.free()
	st.free()
	st2.free()


func _make_engine(gd: GameData, enc_id: String, deck: Array, mods: Array[String], weather: String) -> BattleEngine:
	return BattleEngine.create_battle(
		gd, enc_id, "furnace", 40077, deck, mods,
		{ "weather_pool_override": "lhs1140_pool", "start_weather": weather, "unlocked_elements": ["pressure", "radiation"] }
	)


func _test_high_gravity_displacement_rules(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "gravity_lash", "mutations": [] },
		{ "card_id": "tactical_dash", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	# 1. Enemy pull -1 under high_gravity: gravity_lash (pull 2) only drags 1 tile
	var eng: BattleEngine = _make_engine(gd, "l7_mine_guard", deck, ["high_g_reflex"], "high_gravity")
	assert_eq(eng.state.current_weather_id, "high_gravity", "L7 battle starts in high_gravity")
	assert_eq(eng.get_displacement_penalty(), 1, "high_gravity displacement penalty resolves to 1")
	eng.state.current_element = "gravity"
	eng.state.ep = 6
	var guard: Dictionary = eng.state.enemies[0]
	var g_tile0: int = int(guard["tile"])
	var gl: CardInstance = eng._create_card_instance("gravity_lash", [], eng.state.hand)
	assert_eq(bool(eng.play_card(gl.instance_id, { "enemy_uid": int(guard["uid"]) }).get("ok", false)), true, "gravity_lash plays")
	assert_eq(absi(int(guard["tile"]) - g_tile0), 1, "high_gravity: enemy pulled 1 tile instead of 2")

	# 2. Self move: tactical_dash max 2 -> 1 (floor 1), +500 overload per move
	eng.state.ep = 6
	eng.state.overload = 0
	var td: CardInstance = eng._create_card_instance("tactical_dash", [], eng.state.hand)
	var far_tile: int = eng.state.player_tile - 6 + 1 if eng.state.player_tile >= 6 else eng.state.player_tile + 6 + 1
	assert_eq(str(eng.can_play_card(td.instance_id, { "tile": far_tile }).get("reason", "")), "out_of_range", "high_gravity: 2-step self move rejected")
	var near_tile: int = eng.state.player_tile - 6 if eng.state.player_tile >= 6 else eng.state.player_tile + 6
	var p0: int = eng.state.player_tile
	assert_eq(bool(eng.play_card(td.instance_id, { "tile": near_tile }).get("ok", false)), true, "high_gravity: 1-step self move still allowed (floor 1)")
	assert_true(eng.state.player_tile != p0, "player actually moved 1 tile")
	assert_true(eng.state.overload >= 500, "high_gravity self move adds +500 overload (%d)" % eng.state.overload)

	# 3. high_g_reflex auto-triggers under gravity x200% (first hit -30%), not under calm
	eng.state.high_g_reflex_used = false
	var red: int = eng._apply_defensive_modules(1000, [eng.state.player_tile] as Array[int])
	assert_eq(red, 700, "high_g_reflex reduces first hit 1000 -> 700 under high_gravity")
	var eng_calm: BattleEngine = _make_engine(gd, "l7_mine_guard", deck, ["high_g_reflex"], "calm")
	eng_calm.state.high_g_reflex_used = false
	assert_eq(eng_calm._apply_defensive_modules(1000, [eng_calm.state.player_tile] as Array[int]), 1000, "high_g_reflex inactive under calm")


func _test_ch07_cards(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "ballast_drop", "mutations": [] },
		{ "card_id": "deep_well", "mutations": [] },
		{ "card_id": "heavy_press", "mutations": [] },
	]
	var eng: BattleEngine = _make_engine(gd, "l7_mine_guard", deck, [], "high_gravity")
	eng.state.current_element = "gravity"
	var guard: Dictionary = eng.state.enemies[0]
	var g_tile: int = int(guard["tile"])

	# deep_well: plain tile -> gravity_well 3T; again -> singularity_well 4T; 300 dmg to enemy on tile
	eng.state.ep = 6
	guard["shield"] = 0
	var hp0: int = int(guard["hp"])
	var dw: CardInstance = eng._create_card_instance("deep_well", [], eng.state.hand)
	assert_eq(bool(eng.play_card(dw.instance_id, { "tile": g_tile }).get("ok", false)), true, "deep_well plays on enemy tile")
	assert_eq(str(eng.state.tile_effects[g_tile].get("kind", "")), "gravity_well", "deep_well places gravity_well")
	assert_eq(int(eng.state.tile_effects[g_tile].get("turns", 0)), 3, "deep_well gravity_well lasts 3 turns")
	assert_true(int(guard["hp"]) < hp0, "deep_well deals damage to enemy on tile")
	eng.state.ep = 6
	var dw2: CardInstance = eng._create_card_instance("deep_well", [], eng.state.hand)
	assert_eq(bool(eng.play_card(dw2.instance_id, { "tile": g_tile }).get("ok", false)), true, "second deep_well plays")
	assert_eq(str(eng.state.tile_effects[g_tile].get("kind", "")), "singularity_well", "deep_well upgrades existing well to singularity_well")
	assert_eq(int(eng.state.tile_effects[g_tile].get("turns", 0)), 4, "upgraded singularity_well lasts 4 turns")

	# ballast_drop: +1500 overload cost, bigger hit inside a well
	eng.state.ep = 6
	eng.state.overload = 0
	guard["shield"] = 0
	var hp1: int = int(guard["hp"])
	var bd: CardInstance = eng._create_card_instance("ballast_drop", [], eng.state.hand)
	assert_eq(bool(eng.play_card(bd.instance_id, { "enemy_uid": int(guard["uid"]) }).get("ok", false)), true, "ballast_drop plays")
	assert_true(eng.state.overload >= 1500, "ballast_drop self overload +1500 (%d)" % eng.state.overload)
	assert_true(hp1 - int(guard["hp"]) >= 1100, "ballast_drop in-well heavy hit (%d)" % (hp1 - int(guard["hp"])))

	# heavy_press: weaken 2T + ignores shield at critical overload (>= 60%)
	var eng2: BattleEngine = _make_engine(gd, "l7_mine_guard", deck, [], "high_gravity")
	eng2.state.current_element = "gravity"
	eng2.state.ep = 6
	var g2: Dictionary = eng2.state.enemies[0]
	g2["shield"] = 1200
	eng2.state.overload = 6500
	var hp2: int = int(g2["hp"])
	var hp_ci: CardInstance = eng2._create_card_instance("heavy_press", [], eng2.state.hand)
	assert_eq(bool(eng2.play_card(hp_ci.instance_id, { "enemy_uid": int(g2["uid"]) }).get("ok", false)), true, "heavy_press plays")
	assert_eq(int(g2["shield"]), 1200, "heavy_press at >=60% overload ignores shield")
	assert_true(int(g2["hp"]) < hp2, "heavy_press damages HP directly")
	assert_true((g2.get("statuses", {}) as Dictionary).has("weaken"), "heavy_press applies weaken")


func _test_boss_l1_two_phases(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "gravity_lash", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "l7_boss_l1", "furnace", 40079, deck, ["phase_battery", "resonance_capacitor"],
		{ "weather_pool_override": "lhs1140_boss_pool", "start_weather": "high_gravity", "unlocked_elements": ["pressure", "radiation"] }
	)
	assert_eq(eng.state.ep_max, 6, "L7-BOSS sim engine EP = 6")
	var boss: Dictionary = eng.state.enemies[0]
	var hp_before: int = eng.state.player_hp
	eng.end_turn([])
	assert_true((boss.get("statuses", {}) as Dictionary).has("anchored"), "Boss L-1 P1 self-anchors (沉锚锁地)")
	assert_true(eng.state.player_hp > 0 and hp_before - eng.state.player_hp < hp_before, "Boss P1 does not one-shot the player")
	eng.state.current_element = "gravity"
	eng.state.ep = 6
	var b_tile: int = int(boss["tile"])
	var gl: CardInstance = eng._create_card_instance("gravity_lash", [], eng.state.hand)
	eng.play_card(gl.instance_id, { "enemy_uid": int(boss["uid"]) })
	assert_eq(int(boss["tile"]), b_tile, "anchored Boss L-1 is immune to pull")

	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	var sh_before: int = int(boss.get("shield", 0))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss L-1 transitions to phase 2")
	assert_true(not (boss.get("statuses", {}) as Dictionary).has("anchored"), "Boss L-1 P2 releases the anchor (抬升)")
	assert_true(int(boss.get("shield", 0)) >= sh_before, "Boss L-1 P2 gains phase shield")
	eng.state.player_hp = eng.state.player_max_hp
	var wells_before: int = 0
	for te: Dictionary in eng.state.tile_effects:
		if str(te.get("kind", "")) == "gravity_well":
			wells_before += 1
	var hp_p2: int = eng.state.player_hp
	eng.end_turn([])
	var wells_after: int = 0
	for te2: Dictionary in eng.state.tile_effects:
		var k2: String = str(te2.get("kind", ""))
		if k2 == "gravity_well" or k2 == "singularity_well":
			wells_after += 1
	assert_true(wells_after >= wells_before + 1, "Boss L-1 P2 quake scatters gravity wells (%d -> %d)" % [wells_before, wells_after])
	assert_true(eng.state.player_hp > 0 and hp_p2 - eng.state.player_hp < 2500, "Boss L-1 P2 quake is not a one-shot (%d)" % (hp_p2 - eng.state.player_hp))


func _test_s4_starmap_and_ep6(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400702)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.set_flag("ch7_lhs1140_complete", true)
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng6: BattleEngine = bridge.create_headless_engine("L7-01", st, pd, gd)
	assert_eq(eng6.state.ep_max, 6, "CH07 keeps EP max at 6 (no new EP module this chapter)")

	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var found_toi: bool = false
	var lhs_sites: int = 0
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "toi_700_d":
			found_toi = true
			assert_eq(str(w.get("unlocked_by", "")), "ch7_lhs1140_complete", "toi_700_d unlocked_by ch7_lhs1140_complete")
			assert_eq(str(w.get("sprite", "")), "res://assets/prologue/star/toi_700_d.png", "toi_700_d sprite path wired")
		if str(w.get("id", "")) == "lhs_1140_b":
			lhs_sites = (w.get("landing_sites", []) as Array).size()
	assert_true(found_toi, "star_worlds.json registers toi_700_d")
	assert_eq(lhs_sites, 2, "lhs_1140_b lists 2 landing sites")
	bridge.free()
	st.free()


func _dist_point_to_segment(pt: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var l2: float = ab.length_squared()
	if l2 <= 0.0001:
		return pt.distance_to(a)
	var t: float = clampf((pt - a).dot(ab) / l2, 0.0, 1.0)
	return pt.distance_to(a + ab * t)


func _min_dist_to_walls(area: PrologueAreaBase, pt: Vector2) -> float:
	var best: float = 1e9
	for poly: PackedVector2Array in area.get_wall_polygons():
		if Geometry2D.is_point_in_polygon(pt, poly):
			return 0.0
		var n: int = poly.size()
		for i: int in range(n):
			var d: float = _dist_point_to_segment(pt, poly[i], poly[(i + 1) % n])
			if d < best:
				best = d
	return best


func _is_point_blocked_by_walls(area: PrologueAreaBase, pt: Vector2) -> bool:
	for poly: PackedVector2Array in area.get_wall_polygons():
		if Geometry2D.is_point_in_polygon(pt, poly):
			return true
	return false


func _is_player_circle_walkable(area: PrologueAreaBase, pt: Vector2, radius: float = 15.0) -> bool:
	if pt.x < 28.0 or pt.x > 1892.0 or pt.y < 48.0 or pt.y > 1052.0:
		return false
	return _min_dist_to_walls(area, pt) >= radius


func _is_segment_passable_with_radius(area: PrologueAreaBase, a: Vector2, b: Vector2, radius: float = 15.0, step_px: float = 6.0) -> bool:
	var dist: float = a.distance_to(b)
	var steps: int = maxi(1, int(ceil(dist / step_px)))
	for i: int in range(steps + 1):
		var p: Vector2 = a.lerp(b, float(i) / float(steps))
		if not _is_player_circle_walkable(area, p, radius):
			return false
	return true


func _test_lhs_mine_abyss_collision() -> void:
	var area: AreaLhsMine = AreaLhsMine.new()
	root.add_child(area)
	area.build_area()
	const PLAYER_RADIUS: float = 15.0

	# P1-3 / Stage 5A: Central abyss interior + ALL 3 R2 clipping spots + left-lower / bottom / lower-right curb edges MUST be strictly blocked
	var blocked_points: Array[Vector2] = [
		# Interior abyss chain shaft
		Vector2(560.0, 775.0),
		Vector2(620.0, 790.0),
		Vector2(460.0, 815.0),
		Vector2(735.0, 685.0),
		# Exact R2 viewport clipping world coordinates (clamped camera top-left = (0, 360), 1280x720)
		Vector2(381.4, 853.2), # R2 (29.8%, 68.5%) left-lower railing clip
		Vector2(417.3, 884.2), # R2 (32.6%, 72.8%) left-lower railing clip
		Vector2(586.2, 928.8), # R2 (45.8%, 79.0%) lower-right railing clip
		# Left-lower floor curb & railing inner strip
		Vector2(300.0, 858.0),
		Vector2(350.0, 892.0),
		Vector2(400.0, 928.0),
		Vector2(450.0, 964.0),
		# South V-corner railing & abyss tip (old walkable (510, 990) sat above curb!)
		Vector2(502.0, 995.0),
		Vector2(510.0, 990.0),
		# Lower-right floor curb & railing inner strip
		Vector2(550.0, 960.0),
		Vector2(630.0, 902.0),
		Vector2(700.0, 850.0),
		Vector2(770.0, 798.0),
		# Electrical cabinets & upper-left abyss railing edge
		Vector2(780.0, 700.0),
		Vector2(450.0, 725.0),
	]
	for abyss_pt: Vector2 in blocked_points:
		assert_true(_is_point_blocked_by_walls(area, abyss_pt), "Stage5A: lhs_mine abyss/curb %s is strictly inside wall polygon" % str(abyss_pt))
		assert_eq(_is_player_circle_walkable(area, abyss_pt, PLAYER_RADIUS), false, "Stage5A: player r=15 blocked at %s" % str(abyss_pt))

	# Surrounding catwalks, spawns, and main deck must remain walkable with full r=15 clearance
	for walk_pt: Vector2 in [
		area.get_spawn_position("from_canyon"),
		area.get_s4_spawn_position(),
		Vector2(145.0, 815.0),  # portal L7R-00
		Vector2(435.0, 675.0),  # upper-left catwalk (L7R-01)
		Vector2(375.0, 935.0),  # lower-left catwalk (L7R-05 Miao)
		Vector2(502.0, 1035.0), # south catwalk V-corner solid steel grating
		Vector2(710.0, 880.0),  # lower-right catwalk (L7R-11 Linyan)
		Vector2(795.0, 575.0),  # upper-right passage (L7R-02)
		Vector2(895.0, 695.0),  # main steel deck (L7R-10 Seven)
	]:
		assert_eq(_is_point_blocked_by_walls(area, walk_pt), false, "Stage5A: lhs_mine catwalk/deck %s not in wall" % str(walk_pt))
		assert_true(_is_player_circle_walkable(area, walk_pt, PLAYER_RADIUS), "Stage5A: lhs_mine catwalk/deck %s has full r=15 clearance" % str(walk_pt))

	# Stage 5A: Upper-left catwalk corridor width >= 2.5x collision diameter (75px total -> >= 45px center travel)
	for x_s: float in [262.0, 300.0, 360.0, 435.0, 520.0, 600.0, 680.0]:
		var y_min: float = 9999.0
		var y_max: float = -1.0
		var y_cur: float = 440.0
		while y_cur <= 860.0:
			if _is_player_circle_walkable(area, Vector2(x_s, y_cur), PLAYER_RADIUS):
				y_min = minf(y_min, y_cur)
				y_max = maxf(y_max, y_cur)
			y_cur += 2.0
		var perp_total_width: float = (y_max - y_min) * 0.866 + 2.0 * PLAYER_RADIUS
		assert_true(perp_total_width >= 75.0, "Stage5A: upper-left catwalk at x=%.0f width %.1fpx >= 75px (2.5x diam)" % [x_s, perp_total_width])

	# Stage 5A: Full continuous perimeter loop (START -> upper-left catwalk -> upper deck -> main deck -> lower-right -> south V-corner -> lower-left -> START)
	var perimeter_waypoints: Array[Vector2] = [
		area.get_spawn_position("from_canyon"),
		Vector2(225.0, 815.0),
		Vector2(262.0, 760.0),
		Vector2(435.0, 675.0),
		Vector2(695.0, 515.0),
		Vector2(795.0, 575.0),
		Vector2(895.0, 695.0),
		Vector2(855.0, 775.0),
		Vector2(710.0, 880.0),
		Vector2(575.0, 985.0),
		Vector2(502.0, 1035.0),
		Vector2(375.0, 945.0),
		area.get_spawn_position("from_canyon"),
	]
	for idx: int in range(perimeter_waypoints.size() - 1):
		var wa: Vector2 = perimeter_waypoints[idx]
		var wb: Vector2 = perimeter_waypoints[idx + 1]
		assert_true(
			_is_segment_passable_with_radius(area, wa, wb, PLAYER_RADIUS),
			"Stage5A: perimeter segment %s -> %s passable with r=15" % [str(wa), str(wb)]
		)

	# Stage 5A: Real Godot CharacterBody2D physics push test into left-lower & lower-right abyss edges
	var player: ProloguePlayerController = ProloguePlayerController.new()
	player.position = area.get_spawn_position("from_canyon")
	area.y_sort_layer.add_child(player)
	await physics_frame
	await physics_frame

	# Push from lower-left catwalk directly toward R2-1 / R2-2 abyss center
	player.teleport_to(Vector2(350.0, 945.0), "right")
	player.set_mouse_walk_target_for_test(true, Vector2(560.0, 775.0))
	for _f: int in range(45):
		await physics_frame
	assert_eq(_is_point_blocked_by_walls(area, player.position), false, "Stage5A physics: pushing into left-lower abyss stays outside wall")
	assert_true(player.position.distance_to(Vector2(381.4, 853.2)) > 40.0, "Stage5A physics: cannot reach R2-1 clip point (dist=%.1f)" % player.position.distance_to(Vector2(381.4, 853.2)))
	assert_true(player.position.distance_to(Vector2(417.3, 884.2)) > 35.0, "Stage5A physics: cannot reach R2-2 clip point (dist=%.1f)" % player.position.distance_to(Vector2(417.3, 884.2)))

	# Push from lower-right catwalk directly toward R2-3 abyss edge
	player.teleport_to(Vector2(660.0, 935.0), "left")
	player.set_mouse_walk_target_for_test(true, Vector2(560.0, 775.0))
	for _f: int in range(45):
		await physics_frame
	assert_eq(_is_point_blocked_by_walls(area, player.position), false, "Stage5A physics: pushing into lower-right abyss stays outside wall")
	assert_true(player.position.distance_to(Vector2(586.2, 928.8)) > 20.0, "Stage5A physics: cannot reach R2-3 clip point (dist=%.1f)" % player.position.distance_to(Vector2(586.2, 928.8)))

	# Walk up the upper-left catwalk from entry to L7R-01 without stalling
	player.teleport_to(Vector2(250.0, 775.0), "right")
	player.set_mouse_walk_target_for_test(true, Vector2(435.0, 675.0))
	for _f: int in range(75):
		await physics_frame
	assert_true(player.position.distance_to(Vector2(435.0, 675.0)) < 25.0, "Stage5A physics: upper-left catwalk reaches L7R-01 smoothly (pos=%s)" % str(player.position))

	player.set_mouse_walk_target_for_test(false)
	area.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("lhs1140_ambient"), "PrologueAudio registers lhs1140_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/lhs1140_ambient.ogg"), "lhs1140_ambient.ogg exists on disk")
	var bgm: AudioStream = load("res://assets/audio/bgm/lhs1140_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 25.0 and bgm.get_length() <= 35.0, "lhs1140_ambient loads with 25–35 s length")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["heavy_thud", "chain_clank", "core_unlock"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH07 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["heavy_thud", "chain_clank", "core_unlock"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH07 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch07_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch07_lhs1140":
				continue
			ch07_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH07 voice MP3 exists: %s" % p)
			assert_true(FileAccess.get_file_as_bytes(p).size() > 1024, "CH07 voice MP3 > 1KB: %s" % p)
	assert_eq(ch07_count, 46, "46 CH07 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 46, "all 46 CH07 lines synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch07_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH07 preset verification")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["lhs1140_canyon", "lhs1140_mine", "lhs1140_puzzle", "lhs1140_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5"]:
			assert_true(main_node.p_state.has_seen_hint(hid), "CH07 preset %s pre-marks CH00–CH06 tutorial %s seen" % [pr, hid])
		assert_eq(main_node.p_state.is_flag_true("ch6_trappist_complete"), true, "CH07 preset %s marks CH06 complete" % pr)
		if pr == "lhs1140_puzzle":
			assert_true(main_node.lhs_counterweight_puzzle != null and main_node.lhs_counterweight_puzzle.visible, "lhs1140_puzzle opens counterweight puzzle UI")
			main_node.lhs_counterweight_puzzle.visible = false
	assert_eq(main_node.p_state.current_area, "lhs_mine", "lhs1140_s4 lands in lhs_mine")
	assert_true(main_node.dialogue_box.visible, "lhs1140_s4 immediately triggers S4 decision dialogue")
	if main_node.player != null:
		assert_true(main_node.player.position.distance_to(Vector2(1335.0, 645.0)) < 2.0, "lhs1140_s4 spawns beside the settlement console")

	main_node.free()
