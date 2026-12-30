extends SceneTree

## 第十一章 · Kepler-442b《长庚》全链路回归测试（test_prologue_ch11_kepler442b.gd）
## 覆盖：
## 1) K1V 长寿橙矮星物理、长庚潮汐 long_dusk / hyper_long_dusk（不破坏既有 heavy_gravity）、EP=7 稳定继承
## 2) 3 张重力新卡（tidal_lash 敌方位移连击+拉近 1 格 / gravity_crush 1100 伤穿盾 50% 带盾或在井内 +30% / long_gate 铺 3T 重力井+单格换位砸井或拉近 2 格+叠坍缩）
## 3) 引力透镜三环 4 档耦合解谜（64 态唯一真解 (3,1,4)、初始 (4,2,1)/全 1 档/双绿诱饵 (2,2,3) & (1,3,2) 均失败 + Reset + 零字面剧透）
## 4) 长庚台 boss_k11 两阶段（P1 观测锁定挂易伤+叠盾，P2 双重力井+潮汐拉拽+AOE；多敌错列错行 k11_long_guards 异列异行；全机械 is_mechanical=true）
## 5) 核心剧透闸门翻转：312 第 10 段首次合法揭示「多了一口井」+ 418「井？」+ 417「去了就知道」，同时 CH00–CH10 仍严格拦截「井」且 CH11 100% 锁死 CH12/CH13！
## 6) 6 格动态漫《长庚古台》/ 8 船员弧光 / S4 26% 解锁 kepler_452b 跨存档 / 无缝 kepler442_ambient.ogg / 3 SFX / 42 条真 BreezeBlue 配音 / 7 个 QA 预设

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

	_test_ch11_data_and_epistemic_flip(gd, pd)
	_test_grav_lens_three_ring_puzzle(gd, pd)
	_test_long_dusk_and_ch11_cards(gd)
	_test_boss_k11_two_phases(gd)
	_test_s4_starmap_kepler452b_and_ep7_persistence(gd, pd)
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch11_stage_presets()


func _test_ch11_data_and_epistemic_flip(gd: GameData, pd: PrologueData) -> void:
	# Zero-fallback hardening: ALL 16 CH11 real art files exist + .import + ResourceLoader.exists
	var ch11_art_files: Array[String] = [
		"res://assets/prologue/map/k442_plateau/background.png",
		"res://assets/prologue/map/k442_observatory/background.png",
		"res://assets/art/backgrounds/bg_k442_observatory_2d.png",
		"res://assets/art/units/k442_long_guard.png",
		"res://assets/art/units/k442_reclaimer.png",
		"res://assets/art/units/boss_k11.png",
		"res://assets/art/cards/tidal_lash.jpg",
		"res://assets/art/cards/long_gate.jpg",
		"res://assets/art/cards/gravity_crush.jpg",
		"res://assets/prologue/comic/kepler442_arrival/panel_01.png",
		"res://assets/prologue/comic/kepler442_arrival/panel_02.png",
		"res://assets/prologue/comic/kepler442_arrival/panel_03.png",
		"res://assets/prologue/comic/kepler442_arrival/panel_04.png",
		"res://assets/prologue/comic/kepler442_arrival/panel_05.png",
		"res://assets/prologue/comic/kepler442_arrival/panel_06.png",
		"res://assets/prologue/star/kepler_452b.png",
	]
	for ap: String in ch11_art_files:
		assert_true(FileAccess.file_exists(ap), "CH11 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH11 art .import exists: %s" % ap)
		assert_true(ResourceLoader.exists(ap), "CH11 art ResourceLoader.exists: %s" % ap)

	# All 3 CH11 units registered in unit_layout.json + commercial Boss scale + heavy-mech shader profile 2
	var ul_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for uid: String in ["k442_long_guard", "k442_reclaimer", "boss_k11"]:
		assert_true(ul_doc.has(uid), "unit_layout.json registers %s" % uid)
		assert_true(BattleStage.UNIT_HEIGHT_SCALE.has(uid), "BattleStage.UNIT_HEIGHT_SCALE registers %s" % uid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", uid)
		assert_true(utex != null and utex.resource_path.ends_with("/%s.png" % uid), "%s loads real texture with zero fallback" % uid)
		var tok_chk: UnitToken = UnitToken.new()
		tok_chk.entity_kind = "enemy"
		tok_chk.unit_def_id = uid
		assert_eq(tok_chk._profile_for_unit(), 2, "%s heavy-mech shader profile == 2" % uid)
		tok_chk.free()
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE["boss_k11"]) >= 1.25 and float(BattleStage.UNIT_HEIGHT_SCALE["boss_k11"]) <= 1.30, "boss_k11 commercial scale in 1.25..1.30")

	# 3 CH11 gravity cards (strict x100, multiples of 50, zero aliases)
	for cid: String in ["tidal_lash", "gravity_crush", "long_gate"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH11 gravity card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "gravity", "card %s element is gravity" % cid)
		assert_eq(ArtRegistry.CARD_ART_ALIASES.has(cid), false, "card %s has no temporary alias" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path.ends_with("/%s.jpg" % cid), "card %s resolves real art with zero fallback" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			var opn: String = str(od.get("op", ""))
			if opn == "damage" or opn == "shield" or opn == "heal":
				assert_eq(int(od.get("value", 0)) % 50, 0, "card %s %s multiple of 50" % [cid, opn])

	# Non-destructive long_dusk + hyper_long_dusk while preserving legacy heavy_gravity
	assert_true(gd.weathers.has("heavy_gravity"), "legacy heavy_gravity untouched")
	assert_true(gd.weathers.has("long_dusk"), "long_dusk weather exists")
	assert_true(gd.overclocks.has("hyper_long_dusk"), "hyper_long_dusk overclock exists")
	var ld: Dictionary = gd.get_weather("long_dusk")
	assert_eq(int((ld.get("element_mult_pct", {}) as Dictionary).get("gravity", 0)), 150, "long_dusk gravity x150")
	assert_eq(int((ld.get("element_mult_pct", {}) as Dictionary).get("thermal", 0)), 150, "long_dusk thermal x150")
	assert_eq(int(ld.get("tidal_pull_per_turn", 0)), 1, "long_dusk tidal_pull_per_turn = 1")
	assert_eq(int(gd.get_overclock("hyper_long_dusk").get("well_crush_dmg", 0)), 250, "hyper_long_dusk well_crush_dmg = 250")
	assert_true(gd.zone_pools.has("kepler442_pool"), "kepler442_pool exists")
	assert_true(gd.zone_pools.has("kepler442_boss_pool"), "kepler442_boss_pool exists")

	# All 3 CH11 enemies strictly is_mechanical = true
	for eid: String in ["k442_long_guard", "k442_reclaimer", "boss_k11"]:
		var ed: Dictionary = gd.get_enemy(eid)
		assert_true(not ed.is_empty(), "CH11 enemy exists: %s" % eid)
		assert_eq(bool(ed.get("is_mechanical", false)), true, "%s is_mechanical=true" % eid)
	var boss_def: Dictionary = gd.get_enemy("boss_k11")
	assert_eq(int(boss_def.get("hp", 0)), 29000, "boss_k11 HP 29000")
	assert_eq(int(boss_def.get("shield", 0)), 3500, "boss_k11 shield 3500")
	assert_eq(str(boss_def.get("weak", "")), "gravity", "boss_k11 weak gravity")
	assert_eq(str(boss_def.get("resist", "")), "kinetic", "boss_k11 resist kinetic")
	assert_eq(int(boss_def.get("size_tiles", 0)), 2, "boss_k11 is 2-tile boss")
	assert_true(BattleStage.BG_GRID.has("bg_k442_observatory_2d"), "BattleStage.BG_GRID registers bg_k442_observatory_2d")

	# Multi-enemy stagger: distinct col AND distinct row
	assert_eq(gd.kepler442_encounters.size(), 3, "3 kepler442 encounters")
	var pair_enemies: Array = gd.get_encounter("k11_long_guards").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "k11_long_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "k11_long_guards staggered across distinct col & row")

	# Areas, battles, deterministic start_weather
	for aid: String in ["k442_plateau", "k442_observatory"]:
		assert_true(pd.areas.has(aid), "area %s exists" % aid)
	for bid: String in ["K11-01", "K11-O1", "K11-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
		var bopts: Dictionary = pd.get_battle(bid).get("battle_opts", {}) as Dictionary
		assert_eq(str(bopts.get("start_weather", "")), "long_dusk", "%s has deterministic start_weather=long_dusk" % bid)
	assert_true((pd.get_battle("K11-01").get("reward_cards", []) as Array).has("tidal_lash"), "K11-01 rewards tidal_lash")
	assert_true((pd.get_battle("K11-O1").get("reward_cards", []) as Array).has("gravity_crush"), "K11-O1 rewards gravity_crush")
	assert_true((pd.get_battle("K11-BOSS").get("reward_cards", []) as Array).has("long_gate"), "K11-BOSS rewards long_gate")

	# 6-panel dynamic comic kepler442_arrival (6 voiced lines)
	var comic_path: String = "res://data/prologue/comics/kepler442_arrival.json"
	assert_true(ResourceLoader.exists(comic_path), "kepler442_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "kepler442_arrival has 6 panels")
	var comic_lines: int = 0
	for sc_raw: Variant in scenes:
		var sc_d: Dictionary = sc_raw as Dictionary
		assert_eq(sc_d.has("bg_fallback"), false, "kepler442_arrival scene has zero bg_fallback")
		for _ln_raw: Variant in (sc_d.get("lines", []) as Array):
			comic_lines += 1
	assert_eq(comic_lines, 6, "kepler442_arrival has 6 voiced lines")

	# Canonical 312 Segment 10 FIRST LEGAL LORE '井' REVEAL + 26% S4 + 8 crew + 0 CH12/CH13 leaks
	var seg10_nodes: Array = pd.get_dialogue("d_k11_312_seg10").get("nodes", []) as Array
	assert_eq(seg10_nodes.size(), 3, "d_k11_312_seg10 has 3 canonical beats (312 + 418 + 417)")
	assert_true(str((seg10_nodes[0] as Dictionary).get("text", "")).contains("第十二颗不是终点。他们在那颗星上停下来了，然后回来了。不是他们找到了家，是家和你们之间，多了一口井。"), "312 Segment 10 verbatim first legal '井' reveal present")
	assert_eq(str((seg10_nodes[1] as Dictionary).get("text", "")), "井？", "418 asks '井？'")
	assert_eq(str((seg10_nodes[2] as Dictionary).get("text", "")), "去了就知道。", "417 replies '去了就知道。'")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_k11_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("26%"), "CH11 S4 states 26% habitability")
	assert_true(dec_txt.contains("Kepler-452b"), "CH11 S4 points next route to Kepler-452b")

	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return
	# Verify epistemic gate flip: CH00-CH10 strictly reject lore '井', CH11 legally permits it, CH12/CH13 stay 100% locked
	for prev_ch: int in range(0, 11):
		assert_true(reg.validate_text_spoiler_gate("家和你们之间，多了一口井。", prev_ch, true).size() > 0, "CH%02d strictly rejects lore '井'" % prev_ch)
	assert_eq(reg.validate_text_spoiler_gate("家和你们之间，多了一口井。", 11, true).size(), 0, "CH11 legally permits lore '井'")

	var speakers: Dictionary[String, bool] = {}
	var ch11_still_locked: Array[String] = [
		"归巢", "相位井", "收割之井", "井主", "永生换体", "换体", "相位迁移",
		"第13颗坐标", "第十三颗坐标", "守巢者", "隐藏之王", "凡恩永生", "牧者", "外方", "保留地",
	]
	var all_txt: Array[String] = []
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_k11_"):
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
		for lk: String in ch11_still_locked:
			assert_true(not txt.contains(lk), "CH11 text keeps '%s' locked" % lk)
		gate_hits += reg.validate_text_spoiler_gate(txt, 11, true).size()
	assert_eq(gate_hits, 0, "all CH11 dialogue + comic text passes chapter-11 epistemic spoiler gate")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(speakers.has(spk), "CH11 dialogues include speaker %s" % spk)


func _test_grav_lens_three_ring_puzzle(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401101)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()

	# EP=7 inherited cleanly into CH11 battles
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng_ep7: BattleEngine = bridge.create_headless_engine("K11-01", st, pd, gd)
	assert_eq(eng_ep7.state.ep_max, 7, "CH11 inherits EP max = 7 via bio_reactor")
	assert_eq(eng_ep7.state.ep, 7, "long_dusk starts turn 1 at 7/7 EP")

	# Three-ring gravitational lens puzzle anti-triviality & mathematical uniqueness across 64 states
	assert_eq(bool(st.solve_k442_grav_lens({ "R1": 4, "R2": 2, "R3": 1 }).get("ok", true)), false, "initial (4,2,1) fails")
	assert_eq(bool(st.solve_k442_grav_lens({ "R1": 1, "R2": 1, "R3": 1 }).get("ok", true)), false, "all-1s (1,1,1) fails")
	var decoy1: Dictionary = st.solve_k442_grav_lens({ "R1": 2, "R2": 2, "R3": 3 })
	assert_eq(bool(decoy1.get("ok", true)), false, "dual-green decoy (2,2,3) fails")
	var dm1: Dictionary = decoy1.get("metrics", {}) as Dictionary
	assert_eq(int(dm1.get("focus", 0)), 9, "decoy (2,2,3) focus = 9")
	assert_eq(int(dm1.get("harmonic", 0)), 10, "decoy (2,2,3) harmonic = 10")
	assert_eq(int(dm1.get("shear", 0)), 5, "decoy (2,2,3) shear = 5 != 9 (defocus alarm)")

	var decoy2: Dictionary = st.solve_k442_grav_lens({ "R1": 1, "R2": 3, "R3": 2 })
	assert_eq(bool(decoy2.get("ok", true)), false, "dual-green decoy (1,3,2) fails")
	assert_eq(int((decoy2.get("metrics", {}) as Dictionary).get("shear", 0)), 1, "decoy (1,3,2) shear = 1 != 9")

	var valid_count: int = 0
	for r1: int in range(1, 5):
		for r2: int in range(1, 5):
			for r3: int in range(1, 5):
				if bool(PrologueStateManager.compute_k442_lens_metrics(r1, r2, r3).get("aligned", false)):
					valid_count += 1
	assert_eq(valid_count, 1, "CH11 three-ring lens puzzle has unique solution among 64 states")

	var ok_res: Dictionary = st.solve_k442_grav_lens({ "R1": 3, "R2": 1, "R3": 4 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced three-ring setting (3,1,4) succeeds")
	assert_true(st.is_flag_true("ch11_lens_solved"), "ch11_lens_solved flag set")

	# Photo log reward idempotent
	var pr1: Dictionary = st.claim_ch11_photo_log_reward()
	assert_eq(bool(pr1.get("claimed", false)), true, "photo log reward claimed once")
	assert_eq(bool(st.claim_ch11_photo_log_reward().get("claimed", true)), false, "photo log reward idempotent")

	bridge.free()
	st.free()


func _test_long_dusk_and_ch11_cards(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "tidal_lash", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "long_gate", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "k11_long_guards", "furnace", 40117, deck, ["phase_battery", "resonance_capacitor", "bio_reactor"],
		{
			"weather_pool_override": "kepler442_pool",
			"start_weather": "long_dusk",
			"unlocked_elements": ["pressure", "radiation", "biochemical"],
		}
	)
	assert_eq(eng.state.current_weather_id, "long_dusk", "starts in long_dusk")
	assert_eq(eng.state.ep_max, 7, "EP max = 7 with bio_reactor")
	eng.state.current_element = "gravity"
	eng.state.ep = 10
	var g0: Dictionary = eng.state.enemies[0]
	var g1: Dictionary = eng.state.enemies[1]
	g0["tile"] = 9 # col 3, row 1
	g1["tile"] = 14 # col 2, row 2
	g0["hp"] = 8000
	g0["shield"] = 1000
	g1["hp"] = 8000
	g1["shield"] = 0

	# 1. long_gate on single-tile g0 when another empty gravity_well exists at tile 4: places well at 9, swaps g0 -> 4, adds collapse
	GridSystem.place_tile(eng.state, 4, "gravity_well", 3, eng, false)
	var ci_lg: CardInstance = eng._create_card_instance("long_gate", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_lg.instance_id, { "enemy_uid": int(g0["uid"]) }).get("ok", false)), true, "long_gate plays")
	assert_eq(str(eng.state.tile_effects[9].get("kind", "")), "gravity_well", "long_gate places gravity_well at original tile 9")
	assert_eq(int(g0["tile"]), 4, "long_gate swaps 1-tile enemy into nearest empty gravity_well (tile 4)")
	assert_true((g0["statuses"] as Dictionary).has("collapse"), "long_gate applies collapse stack")
	assert_true(eng.state.enemies_displaced_this_turn >= 1, "long_gate swap increments enemies_displaced_this_turn")

	# 2. tidal_lash after 1 enemy displacement deals 2 hits (base 1 + 1 bonus) and pulls 1 tile
	var g1_hp_pre: int = int(g1["hp"])
	var g1_t_pre: int = int(g1["tile"])
	var ci_tl: CardInstance = eng._create_card_instance("tidal_lash", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_tl.instance_id, { "enemy_uid": int(g1["uid"]) }).get("ok", false)), true, "tidal_lash plays")
	# Each hit: 250 * 1.5 (weak) * 1.5 (long_dusk gravity) = 562 -> 2 hits = 1124
	assert_eq(g1_hp_pre - int(g1["hp"]), 1124, "tidal_lash gets +1 bonus hit after enemy displacement (562*2 = 1124)")
	assert_true(int(g1["tile"]) != g1_t_pre, "tidal_lash pulls target 1 tile toward player")

	# 3. gravity_crush on g0 (in gravity_well + has 1000 shield + 1 collapse stack -> 50% pierce + +30% bonus)
	var g0_hp_pre: int = int(g0["hp"])
	var g0_sh_pre: int = int(g0["shield"])
	var ci_gc: CardInstance = eng._create_card_instance("gravity_crush", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_gc.instance_id, { "enemy_uid": int(g0["uid"]) }).get("ok", false)), true, "gravity_crush plays")
	assert_true(int(g0["hp"]) < g0_hp_pre - 2000, "gravity_crush deals massive pierced well/shield-bonus damage (pre=%d post=%d)" % [g0_hp_pre, int(g0["hp"])])
	assert_true(int(g0["shield"]) < g0_sh_pre, "gravity_crush shreds shield")

	# 4. long_dusk odd turn end-of-turn tide: pushes unrooted out-of-well g1 RIGHT 1 tile, while g0 inside gravity_well at tile 4 stays IMMUNE!
	g1["tile"] = 14 # col 2, row 2 (not in well)
	var g0_well_tile: int = int(g0["tile"])
	eng.state.turn = 1
	eng.state.player_shield = 4000
	eng.end_turn([])
	assert_eq(int(g0["tile"]), g0_well_tile, "enemy inside gravity_well is immune to long_dusk tidal pull")
	assert_eq(int(g1["tile"]), 15, "long_dusk odd turn pushes out-of-well enemy right 1 tile (14->15)")

	# 5. long_dusk even turn end-of-turn tide: pulls out-of-well g1 LEFT 1 tile (15->14)
	eng.state.current_weather_id = "long_dusk"
	eng.state.turn = 2
	eng.state.player_shield = 4000
	eng.end_turn([])
	assert_eq(int(g1["tile"]), 14, "long_dusk even turn pulls out-of-well enemy left 1 tile (15->14)")


func _test_boss_k11_two_phases(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "tidal_lash", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "long_gate", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "k11_boss_k11", "furnace", 40119, deck, ["phase_battery", "resonance_capacitor", "bio_reactor"],
		{ "weather_pool_override": "kepler442_boss_pool", "start_weather": "long_dusk", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	assert_eq(eng.state.ep_max, 7, "K11-BOSS runs at EP max = 7")
	var boss: Dictionary = eng.state.enemies[0]
	eng.state.current_element = "gravity"
	eng.state.ep = 10

	# Verify long_gate safely handles 2-tile Boss (no out-of-bounds, places well + pulls + adds collapse)
	var ci_lg: CardInstance = eng._create_card_instance("long_gate", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_lg.instance_id, { "enemy_uid": int(boss["uid"]) }).get("ok", false)), true, "long_gate safely targets 2-tile boss_k11")
	assert_true((boss["statuses"] as Dictionary).has("collapse"), "long_gate applies collapse to 2-tile boss_k11")
	assert_true(int(boss["tile"]) >= 0 and (int(boss["tile"]) % 6) <= 4, "2-tile boss_k11 stays strictly in bounds")

	# P1 Turn 1 applies vulnerable to player and gains shield
	eng.end_turn([])
	assert_true(eng.state.player_statuses.has("vulnerable"), "Boss K-11 P1 T1 applies vulnerable to player")
	assert_true(eng.state.player_hp > 0, "Boss K-11 P1 does not one-shot player")

	# Transition to P2 (HP <= 50%) -> spawns 2 random gravity_wells
	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss K-11 transitions to phase 2")
	eng.state.player_hp = eng.state.player_max_hp
	eng.end_turn([])
	var well_cnt: int = 0
	for te: Dictionary in eng.state.tile_effects:
		var tk: String = str(te.get("kind", ""))
		if tk == "gravity_well" or tk == "singularity_well":
			well_cnt += 1
	assert_true(well_cnt >= 2, "Boss K-11 P2 T1 spawns >= 2 gravity wells (got %d)" % well_cnt)
	assert_true(eng.state.player_hp > 0, "Boss K-11 P2 T1 does not one-shot player")


func _test_s4_starmap_kepler452b_and_ep7_persistence(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401102)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()
	st.set_flag("ch10_kepler186_complete", true)
	st.set_flag("ch11_kepler442_complete", true)
	assert_eq(st.save_game(), OK, "CH11 S4 save ok")

	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH11 S4 reload ok")
	assert_true(st2.is_flag_true("ch11_kepler442_complete"), "ch11_kepler442_complete persists across save/load")
	assert_true(st2.modules.has("bio_reactor"), "bio_reactor persists across CH11 save/load")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng7: BattleEngine = bridge.create_headless_engine("K11-BOSS", st2, pd, gd)
	assert_eq(eng7.state.ep_max, 7, "EP max stays 7 after CH11 reload")

	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var found_k452: bool = false
	var k442_sites: int = 0
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "kepler_442b":
			k442_sites = (w.get("landing_sites", []) as Array).size()
		if str(w.get("id", "")) == "kepler_452b":
			found_k452 = true
			assert_eq(str(w.get("unlocked_by", "")), "ch11_kepler442_complete", "kepler_452b unlocked_by ch11_kepler442_complete")
			assert_eq(str(w.get("sprite", "")), "res://assets/prologue/star/kepler_452b.png", "kepler_452b sprite path wired")
	assert_eq(k442_sites, 2, "kepler_442b lists 2 landing sites")
	assert_true(found_k452, "star_worlds.json registers kepler_452b")
	bridge.free()
	st.free()
	st2.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("kepler442_ambient"), "PrologueAudio registers kepler442_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/kepler442_ambient.ogg"), "kepler442_ambient.ogg exists on disk")
	var bgm: AudioStream = load("res://assets/audio/bgm/kepler442_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 25.0 and bgm.get_length() <= 35.0, "kepler442_ambient loads with 25-35 s length")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["lens_ring_shift", "tidal_hum", "gate_warp"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH11 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["lens_ring_shift", "tidal_hum", "gate_warp"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH11 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch11_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch11_kepler442":
				continue
			ch11_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH11 voice MP3 exists: %s" % p)
			assert_true(FileAccess.get_file_as_bytes(p).size() > 1024, "CH11 voice MP3 > 1KB: %s" % p)
	assert_eq(ch11_count, 42, "42 CH11 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 42, "all 42 CH11 lines synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch11_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH11 preset verification")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["kepler442_plateau", "kepler442_observatory", "kepler442_puzzle", "kepler442_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5", "d9_boss_d1", "k10_boss_furnace"]:
			assert_true(main_node.p_state.has_seen_hint(hid), "CH11 preset %s pre-marks CH00-CH10 tutorial %s seen" % [pr, hid])
		assert_eq(main_node.p_state.is_flag_true("ch10_kepler186_complete"), true, "CH11 preset %s marks CH10 complete" % pr)
		assert_true(main_node.p_state.modules.has("bio_reactor"), "CH11 preset %s carries bio_reactor (EP=7)" % pr)
		if pr == "kepler442_puzzle":
			assert_true(main_node.k442_lens_puzzle != null and main_node.k442_lens_puzzle.visible, "kepler442_puzzle opens three-ring gravitational lens puzzle UI")
			main_node.k442_lens_puzzle.visible = false
	assert_eq(main_node.p_state.current_area, "k442_observatory", "kepler442_s4 lands in k442_observatory")
	assert_true(main_node.dialogue_box.visible, "kepler442_s4 immediately triggers S4 decision dialogue")
	if main_node.player != null:
		assert_true(main_node.player.position.distance_to(Vector2(1335.0, 645.0)) < 2.0, "kepler442_s4 spawns beside the settlement console")

	main_node.free()
