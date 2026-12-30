extends SceneTree

## 第十章 · Kepler-186f《寒岸》全链路回归测试（test_prologue_ch10_kepler186f.gd）
## 覆盖：
## 1) M1V 红矮星 HZ 外缘物理、寒岸极寒 cold_shore / hyper_cold_shore（不破坏既有 cold_snap）、EP=7 稳定继承
## 2) 3 张热能新卡（warm_core 持续暖核状态回正寒潮热减半+回合末回 250 HP 且不踩 heal 消耗门禁 / steam_burst 耗火+50%并溅射 350 / frostburn 寒潮或虚弱 +50% 并挂虚弱）
## 3) 热泉四阀 4 档耦合解谜（256 态唯一真解 (3,1,4,2)、初始 (1,4,1,4)/全 1 档/三绿伪解 (4,1,3,1) 均失败 + Reset + 零字面剧透）
## 4) 寒岸守炉者 boss_furnace 两阶段（P1 守炉铺火+叠盾，P2 切 heatwave+随机火格+引爆残火；多敌错列错行 k10_coast_guards 异列异行；全机械 is_mechanical=true）
## 5) 硬科幻与剧情门禁（312 第 9 段原话 / 6 格动态漫《寒岸孤火》/ 8 船员弧光 / 0 CH11 井及 CH12-CH13 泄密 / S4 22% 解锁 kepler_442b 跨存档）
## 6) 无缝 kepler186_ambient.ogg / 3 SFX / 40 条真 BreezeBlue 配音 / 7 个 QA 预设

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

	_test_ch10_data_and_canon(gd, pd)
	_test_thermal_four_valve_puzzle(gd, pd)
	_test_cold_shore_and_ch10_cards(gd)
	_test_boss_furnace_two_phases(gd)
	_test_s4_starmap_and_ep7_persistence(gd, pd)
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch10_stage_presets()


func _test_ch10_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	# Zero-fallback hardening: ALL 16 CH10 real art files exist + .import + ResourceLoader.exists
	var ch10_art_files: Array[String] = [
		"res://assets/prologue/map/k186_coast/background.png",
		"res://assets/prologue/map/k186_station/background.png",
		"res://assets/art/backgrounds/bg_k186_station_2d.png",
		"res://assets/art/units/k186_coast_guard.png",
		"res://assets/art/units/k186_reclaimer.png",
		"res://assets/art/units/boss_furnace.png",
		"res://assets/art/cards/warm_core.jpg",
		"res://assets/art/cards/frostburn.jpg",
		"res://assets/art/cards/steam_burst.jpg",
		"res://assets/prologue/comic/kepler186_arrival/panel_01.png",
		"res://assets/prologue/comic/kepler186_arrival/panel_02.png",
		"res://assets/prologue/comic/kepler186_arrival/panel_03.png",
		"res://assets/prologue/comic/kepler186_arrival/panel_04.png",
		"res://assets/prologue/comic/kepler186_arrival/panel_05.png",
		"res://assets/prologue/comic/kepler186_arrival/panel_06.png",
		"res://assets/prologue/star/kepler_442b.png",
	]
	for ap: String in ch10_art_files:
		assert_true(FileAccess.file_exists(ap), "CH10 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH10 art .import exists: %s" % ap)
		assert_true(ResourceLoader.exists(ap), "CH10 art ResourceLoader.exists: %s" % ap)

	# All 3 CH10 units registered in unit_layout.json + commercial Boss scale + heavy-mech shader profile 2
	var ul_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for uid: String in ["k186_coast_guard", "k186_reclaimer", "boss_furnace"]:
		assert_true(ul_doc.has(uid), "unit_layout.json registers %s" % uid)
		assert_true(BattleStage.UNIT_HEIGHT_SCALE.has(uid), "BattleStage.UNIT_HEIGHT_SCALE registers %s" % uid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", uid)
		assert_true(utex != null and utex.resource_path.ends_with("/%s.png" % uid), "%s loads real texture with zero fallback" % uid)
		var tok_chk: UnitToken = UnitToken.new()
		tok_chk.entity_kind = "enemy"
		tok_chk.unit_def_id = uid
		assert_eq(tok_chk._profile_for_unit(), 2, "%s heavy-mech shader profile == 2" % uid)
		tok_chk.free()
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE["boss_furnace"]) >= 1.25 and float(BattleStage.UNIT_HEIGHT_SCALE["boss_furnace"]) <= 1.30, "boss_furnace commercial scale in 1.25..1.30")

	# 3 CH10 thermal cards (strict x100, multiples of 50, warm_core non-exhaust via status, zero aliases)
	for cid: String in ["warm_core", "steam_burst", "frostburn"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH10 thermal card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "thermal", "card %s element is thermal" % cid)
		assert_eq(ArtRegistry.CARD_ART_ALIASES.has(cid), false, "card %s has no temporary alias" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path.ends_with("/%s.jpg" % cid), "card %s resolves real art with zero fallback" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			var opn: String = str(od.get("op", ""))
			if opn == "damage" or opn == "shield" or opn == "heal":
				assert_eq(int(od.get("value", 0)) % 50, 0, "card %s %s multiple of 50" % [cid, opn])
	assert_eq(bool(gd.get_card("warm_core").get("exhaust", true)), false, "warm_core stays non-exhaust via status instead of heal op")

	# Non-destructive cold_shore + hyper_cold_shore while preserving legacy cold_snap
	assert_true(gd.weathers.has("cold_snap"), "legacy cold_snap untouched")
	assert_true(gd.weathers.has("cold_shore"), "cold_shore weather exists")
	assert_true(gd.overclocks.has("hyper_cold_shore"), "hyper_cold_shore overclock exists")
	var cs: Dictionary = gd.get_weather("cold_shore")
	assert_eq(int((cs.get("element_mult_pct", {}) as Dictionary).get("thermal", 0)), 50, "cold_shore thermal x50")
	assert_eq(int(cs.get("ep_delta", 0)), -1, "cold_shore ep_delta = -1")
	assert_eq(int(cs.get("overload_per_play", 0)), -1000, "cold_shore overload_per_play = -1000")
	assert_eq(int(gd.get_overclock("hyper_cold_shore").get("warm_core_thermal_mult_pct", 0)), 125, "hyper_cold_shore warm_core restores to 125%")
	assert_true(gd.zone_pools.has("kepler186_pool"), "kepler186_pool exists")
	assert_true(gd.zone_pools.has("kepler186_boss_pool"), "kepler186_boss_pool exists")

	# All 3 CH10 enemies strictly is_mechanical = true
	for eid: String in ["k186_coast_guard", "k186_reclaimer", "boss_furnace"]:
		var ed: Dictionary = gd.get_enemy(eid)
		assert_true(not ed.is_empty(), "CH10 enemy exists: %s" % eid)
		assert_eq(bool(ed.get("is_mechanical", false)), true, "%s is_mechanical=true" % eid)
	var boss_def: Dictionary = gd.get_enemy("boss_furnace")
	assert_eq(int(boss_def.get("hp", 0)), 28000, "boss_furnace HP 28000")
	assert_eq(int(boss_def.get("shield", 0)), 3000, "boss_furnace shield 3000")
	assert_eq(str(boss_def.get("weak", "")), "thermal", "boss_furnace weak thermal")
	assert_eq(str(boss_def.get("resist", "")), "kinetic", "boss_furnace resist kinetic")
	assert_eq(int(boss_def.get("size_tiles", 0)), 2, "boss_furnace is 2-tile boss")
	assert_true(BattleStage.BG_GRID.has("bg_k186_station_2d"), "BattleStage.BG_GRID registers bg_k186_station_2d")

	# Multi-enemy stagger: distinct col AND distinct row
	assert_eq(gd.kepler186_encounters.size(), 3, "3 kepler186 encounters")
	var pair_enemies: Array = gd.get_encounter("k10_coast_guards").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "k10_coast_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "k10_coast_guards staggered across distinct col & row")

	# Areas, battles, deterministic start_weather
	for aid: String in ["k186_coast", "k186_station"]:
		assert_true(pd.areas.has(aid), "area %s exists" % aid)
	for bid: String in ["K10-01", "K10-O1", "K10-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
		var bopts: Dictionary = pd.get_battle(bid).get("battle_opts", {}) as Dictionary
		assert_eq(str(bopts.get("start_weather", "")), "cold_shore", "%s has deterministic start_weather=cold_shore" % bid)
	assert_true((pd.get_battle("K10-01").get("reward_cards", []) as Array).has("warm_core"), "K10-01 rewards warm_core")
	assert_true((pd.get_battle("K10-O1").get("reward_cards", []) as Array).has("steam_burst"), "K10-O1 rewards steam_burst")
	assert_true((pd.get_battle("K10-BOSS").get("reward_cards", []) as Array).has("frostburn"), "K10-BOSS rewards frostburn")

	# 6-panel dynamic comic kepler186_arrival (6 voiced lines)
	var comic_path: String = "res://data/prologue/comics/kepler186_arrival.json"
	assert_true(ResourceLoader.exists(comic_path), "kepler186_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "kepler186_arrival has 6 panels")
	var comic_lines: int = 0
	for sc_raw: Variant in scenes:
		var sc_d: Dictionary = sc_raw as Dictionary
		assert_eq(sc_d.has("bg_fallback"), false, "kepler186_arrival scene has zero bg_fallback")
		for _ln_raw: Variant in (sc_d.get("lines", []) as Array):
			comic_lines += 1
	assert_eq(comic_lines, 6, "kepler186_arrival has 6 voiced lines")

	# Canonical 312 Segment 9 + 22% S4 + 8 crew + 0 CH11/CH12/CH13 leaks
	var seg9_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_k10_312_seg9").get("nodes", []) as Array):
		seg9_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(seg9_txt.contains("第十三颗不是被毁掉的。它是被‘删掉’的。文件还在，只是没人再被允许想起它。"), "312 Segment 9 verbatim line present")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_k10_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("22%"), "CH10 S4 states 22% habitability")
	assert_true(dec_txt.contains("Kepler-442b"), "CH10 S4 points next route to Kepler-442b")

	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return
	var speakers: Dictionary[String, bool] = {}
	var ch10_locked: Array[String] = [
		"归巢", "相位井", "那口井", "一口井", "井主", "永生换体", "换体", "第13颗坐标", "第十三颗坐标", "守巢者", "隐藏之王", "牧者", "外方", "保留地",
	]
	var all_txt: Array[String] = []
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_k10_"):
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
		for lk: String in ch10_locked:
			assert_true(not txt.contains(lk), "CH10 text keeps '%s' locked" % lk)
		gate_hits += reg.validate_text_spoiler_gate(txt, 10, true).size()
	assert_eq(gate_hits, 0, "all CH10 dialogue + comic text passes chapter-10 epistemic spoiler gate")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(speakers.has(spk), "CH10 dialogues include speaker %s" % spk)


func _test_thermal_four_valve_puzzle(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401001)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()

	# EP=7 inherited cleanly into CH10 battles
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng_ep7: BattleEngine = bridge.create_headless_engine("K10-01", st, pd, gd)
	assert_eq(eng_ep7.state.ep_max, 7, "CH10 inherits EP max = 7 via bio_reactor")
	assert_eq(eng_ep7.state.ep, 6, "cold_shore ep_delta=-1 starts turn 1 at 6/7 EP")

	# Four-valve puzzle anti-triviality & mathematical uniqueness across 256 states
	assert_eq(bool(st.solve_k186_thermal_loop({ "H": 1, "C": 4, "R": 1, "E": 4 }).get("ok", true)), false, "initial (1,4,1,4) fails")
	assert_eq(bool(st.solve_k186_thermal_loop({ "H": 1, "C": 1, "R": 1, "E": 1 }).get("ok", true)), false, "all-1s (1,1,1,1) fails")
	var decoy: Dictionary = st.solve_k186_thermal_loop({ "H": 4, "C": 1, "R": 3, "E": 1 })
	assert_eq(bool(decoy.get("ok", true)), false, "triple-green decoy (4,1,3,1) fails")
	var dm: Dictionary = decoy.get("metrics", {}) as Dictionary
	assert_eq(int(dm.get("pressure", 0)), 6, "decoy (4,1,3,1) pressure = 6")
	assert_eq(int(dm.get("temp_diff", 0)), 6, "decoy (4,1,3,1) temp_diff = 6")
	assert_eq(int(dm.get("dew_point", 0)), 9, "decoy (4,1,3,1) dew_point = 9")
	assert_eq(int(dm.get("flux", 0)), 10, "decoy (4,1,3,1) flux = 10 != 8 (overflow alarm)")

	var valid_count: int = 0
	for h: int in range(1, 5):
		for c: int in range(1, 5):
			for r: int in range(1, 5):
				for e: int in range(1, 5):
					if bool(PrologueStateManager.compute_k186_thermal_metrics(h, c, r, e).get("aligned", false)):
						valid_count += 1
	assert_eq(valid_count, 1, "CH10 four-valve puzzle has unique solution among 256 states")

	var ok_res: Dictionary = st.solve_k186_thermal_loop({ "H": 3, "C": 1, "R": 4, "E": 2 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced four-valve setting (3,1,4,2) succeeds")
	assert_true(st.is_flag_true("ch10_thermal_loop_solved"), "ch10_thermal_loop_solved flag set")

	# Cold backup hash cabinet reward idempotent
	var hr1: Dictionary = st.claim_ch10_hash_cabinet_reward()
	assert_eq(bool(hr1.get("claimed", false)), true, "hash cabinet reward claimed once")
	assert_eq(bool(st.claim_ch10_hash_cabinet_reward().get("claimed", true)), false, "hash cabinet reward idempotent")

	bridge.free()
	st.free()


func _test_cold_shore_and_ch10_cards(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "warm_core", "mutations": [] },
		{ "card_id": "steam_burst", "mutations": [] },
		{ "card_id": "frostburn", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "k10_coast_guards", "furnace", 40107, deck, ["phase_battery", "resonance_capacitor", "bio_reactor"],
		{
			"weather_pool_override": "kepler186_pool",
			"start_weather": "cold_shore",
			"unlocked_elements": ["pressure", "radiation", "biochemical"],
		}
	)
	assert_eq(eng.state.current_weather_id, "cold_shore", "starts in cold_shore")
	assert_eq(eng.state.ep_max, 7, "EP max = 7 with bio_reactor")
	var g0: Dictionary = eng.state.enemies[0]
	var g1: Dictionary = eng.state.enemies[1]
	g0["shield"] = 0
	g0["hp"] = 5000
	g1["shield"] = 0
	g1["hp"] = 5000
	# Place g1 adjacent to g0 to test steam_burst 350 splash
	g0["tile"] = 9
	g1["tile"] = 10

	# 1. Under cold_shore without warm_core: thermal x50% (700 * 1.5 weak * 0.5 cold = 525)
	var dmg_cold: int = eng.compute_damage(g0, 700, "element", "thermal", 100, 100, 100)
	assert_eq(dmg_cold, 525, "cold_shore halves thermal damage without warm_core (700*1.5*0.5 = 525)")

	# 2. Play warm_core: grants warm_core status + 300 shield, pulls thermal back to 100%, cools overload -1000
	eng.state.current_element = "thermal"
	eng.state.ep = 10
	eng.state.player_hp = 6000
	eng.state.player_shield = 0
	eng.state.overload = 3000
	var ci_wc: CardInstance = eng._create_card_instance("warm_core", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_wc.instance_id, {}).get("ok", false)), true, "warm_core plays")
	assert_true(eng.state.player_statuses.has("warm_core"), "warm_core status active on player")
	assert_eq(eng.state.player_shield, 300, "warm_core grants 300 shield")
	assert_eq(eng.state.overload, 2000, "cold_shore cools overload by -1000 per card play")
	var dmg_warm: int = eng.compute_damage(g0, 700, "element", "thermal", 100, 100, 100)
	assert_eq(dmg_warm, 1050, "warm_core cancels cold_shore thermal halving (700*1.5 = 1050)")

	# Hyper cold shore + warm_core boosts thermal to 125%
	eng.state.weather_overclock_id = "hyper_cold_shore"
	eng.state.weather_overclock_turns = 2
	var dmg_hyper_warm: int = eng.compute_damage(g0, 400, "element", "thermal", 100, 100, 100)
	assert_eq(dmg_hyper_warm, 750, "hyper_cold_shore + warm_core raises thermal to 125% (400*1.5*1.25 = 750)")
	eng.state.weather_overclock_id = ""
	eng.state.weather_overclock_turns = 0

	# 3. steam_burst with adjacent fire tile: +50% damage, consumes fire tile, splashes 350 to adjacent g1
	GridSystem.place_tile(eng.state, 8, "fire", 3, eng, false)
	var hp0_pre: int = int(g0["hp"])
	var hp1_pre: int = int(g1["hp"])
	var ci_sb: CardInstance = eng._create_card_instance("steam_burst", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_sb.instance_id, { "enemy_uid": int(g0["uid"]) }).get("ok", false)), true, "steam_burst plays")
	assert_eq(hp0_pre - int(g0["hp"]), 1575, "steam_burst near fire deals +50% (700*1.5 weak * 1.5 near_fire = 1575)")
	assert_eq(str(eng.state.tile_effects[8].get("kind", "")), "", "steam_burst consumes adjacent fire tile")
	assert_eq(hp1_pre - int(g1["hp"]), 350, "steam_burst splashes 350 steam damage to adjacent enemy")

	# 4. frostburn under cold_shore: +50% damage (650*1.5*1.5 = 1462) + applies weaken 2T
	var hp0_fb_pre: int = int(g0["hp"])
	var ci_fb: CardInstance = eng._create_card_instance("frostburn", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_fb.instance_id, { "enemy_uid": int(g0["uid"]) }).get("ok", false)), true, "frostburn plays")
	assert_eq(hp0_fb_pre - int(g0["hp"]), 1462, "frostburn gains +50% in cold_shore (650*1.5*1.5 = 1462)")
	assert_true((g0["statuses"] as Dictionary).has("weaken"), "frostburn applies weaken to target")

	# 5. End of turn: warm_core heals 250 HP
	eng.state.player_shield = 4000 # block enemy attacks so heal is crisp
	var hp_pre_eot: int = eng.state.player_hp
	eng.end_turn([])
	assert_eq(eng.state.player_hp, hp_pre_eot + 250, "warm_core heals +250 HP at end of turn")


func _test_boss_furnace_two_phases(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "warm_core", "mutations": [] },
		{ "card_id": "steam_burst", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "k10_boss_furnace", "furnace", 40109, deck, ["phase_battery", "resonance_capacitor", "bio_reactor"],
		{ "weather_pool_override": "kepler186_boss_pool", "start_weather": "cold_shore", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	assert_eq(eng.state.ep_max, 7, "K10-BOSS runs at EP max = 7")
	var boss: Dictionary = eng.state.enemies[0]
	eng.end_turn([])
	# P1 Turn 1 places fire on self & adjacent tile
	var fire_cnt_p1: int = 0
	for te: Dictionary in eng.state.tile_effects:
		if str(te.get("kind", "")) == "fire":
			fire_cnt_p1 += 1
	assert_true(fire_cnt_p1 >= 2, "Boss Furnace P1 places fire on self + adjacent tile (got %d)" % fire_cnt_p1)
	assert_true(eng.state.player_hp > 0, "Boss Furnace P1 does not one-shot player")

	# Transition to P2 (HP <= 50%)
	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss Furnace transitions to phase 2")
	eng.state.player_hp = eng.state.player_max_hp
	eng.end_turn([])
	assert_eq(eng.state.current_weather_id, "heatwave", "Boss Furnace P2 T1 opens furnace and rewrites weather to heatwave")
	assert_true(eng.state.player_hp > 0, "Boss Furnace P2 T1 does not one-shot player")

	# P2 T2 detonates remaining fire tiles
	eng.state.player_hp = eng.state.player_max_hp
	eng.end_turn([])
	var det_logged: bool = false
	for lg: String in eng.state.logs:
		if lg.begins_with("BOSS_DETONATE_FIRE_TILES boss_furnace"):
			det_logged = true
			break
	assert_true(det_logged, "Boss Furnace P2 T2 detonates remaining fire tiles")
	assert_true(eng.state.player_hp > 0, "Boss Furnace P2 T2 does not one-shot player")


func _test_s4_starmap_and_ep7_persistence(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401002)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()
	st.set_flag("ch10_kepler186_complete", true)
	assert_eq(st.save_game(), OK, "CH10 S4 save ok")

	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH10 S4 reload ok")
	assert_true(st2.is_flag_true("ch10_kepler186_complete"), "ch10_kepler186_complete persists across save/load")
	assert_true(st2.modules.has("bio_reactor"), "bio_reactor persists across CH10 save/load")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng7: BattleEngine = bridge.create_headless_engine("K10-BOSS", st2, pd, gd)
	assert_eq(eng7.state.ep_max, 7, "EP max stays 7 after CH10 reload")

	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var found_k442: bool = false
	var k186_sites: int = 0
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "kepler_186f":
			k186_sites = (w.get("landing_sites", []) as Array).size()
		if str(w.get("id", "")) == "kepler_442b":
			found_k442 = true
			assert_eq(str(w.get("unlocked_by", "")), "ch10_kepler186_complete", "kepler_442b unlocked_by ch10_kepler186_complete")
			assert_eq(str(w.get("sprite", "")), "res://assets/prologue/star/kepler_442b.png", "kepler_442b sprite path wired")
	assert_eq(k186_sites, 2, "kepler_186f lists 2 landing sites")
	assert_true(found_k442, "star_worlds.json registers kepler_442b")
	bridge.free()
	st.free()
	st2.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("kepler186_ambient"), "PrologueAudio registers kepler186_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/kepler186_ambient.ogg"), "kepler186_ambient.ogg exists on disk")
	var bgm: AudioStream = load("res://assets/audio/bgm/kepler186_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 24.0 and bgm.get_length() <= 32.0, "kepler186_ambient loads with 24-32 s length")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["furnace_ignite", "valve_turn", "steam_hiss"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH10 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["furnace_ignite", "valve_turn", "steam_hiss"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH10 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch10_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch10_kepler186":
				continue
			ch10_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH10 voice MP3 exists: %s" % p)
			assert_true(FileAccess.get_file_as_bytes(p).size() > 1024, "CH10 voice MP3 > 1KB: %s" % p)
	assert_eq(ch10_count, 40, "40 CH10 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 40, "all 40 CH10 lines synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch10_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH10 preset verification")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["kepler186_coast", "kepler186_station", "kepler186_puzzle", "kepler186_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5", "d9_boss_d1"]:
			assert_true(main_node.p_state.has_seen_hint(hid), "CH10 preset %s pre-marks CH00-CH09 tutorial %s seen" % [pr, hid])
		assert_eq(main_node.p_state.is_flag_true("ch9_k218b_complete"), true, "CH10 preset %s marks CH09 complete" % pr)
		assert_true(main_node.p_state.modules.has("bio_reactor"), "CH10 preset %s carries bio_reactor (EP=7)" % pr)
		if pr == "kepler186_puzzle":
			assert_true(main_node.k186_thermal_puzzle != null and main_node.k186_thermal_puzzle.visible, "kepler186_puzzle opens four-valve thermal puzzle UI")
			main_node.k186_thermal_puzzle.visible = false
	assert_eq(main_node.p_state.current_area, "k186_station", "kepler186_s4 lands in k186_station")
	assert_true(main_node.dialogue_box.visible, "kepler186_s4 immediately triggers S4 decision dialogue")
	if main_node.player != null:
		assert_true(main_node.player.position.distance_to(Vector2(1335.0, 645.0)) < 2.0, "kepler186_s4 spawns beside the settlement console")

	main_node.free()
