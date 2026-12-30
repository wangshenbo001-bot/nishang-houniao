extends SceneTree

## 第十四章 终章 · 第 13 颗「归巢」《候鸟》全链路无头验收测试（第 37 套门禁）
## 覆盖：
## 1. 归巢静区天气（phase_bonus_mult=2 整数、超频 phase_bonus_mult=3、全系 ×125%、0 熵切态、多抽 1 张）与 3 张终章卡（all_hands / homecoming heal=1000 exhaust=true / nest non-heal 0-cost exhaust=true）
## 2. 试炼 Boss boss_keeper（is_mechanical=true、七系弱点轮换、两阶段）与 EP 8/9 继承
## 3. 迁徙信标三环解谜（64 态穷举唯一真解 (4,3,1)、立即确认/全 1 档/双绿诱饵失败、静区无伤、原子第%d次、Reset 有效）
## 4. 可行走区域 home_coast & home_tower + 门槛问答伪选项拒开/真选项放行 + 凡恩命运延续（witness_sun / let_fall）
## 5. GrandFinaleOverlay 真结局与完整 8 人船员尾声（含林砚 / E-04）、金字名字簿、制作致谢与干净返回标题/二周目
## 6. 五级剧透闸门（CH14 首放归巢/守巢者，CH00-CH13 严守）+ 星图第 14 节点 ch14_guichao_named 正名切换
## 7. homecoming_theme 48s BGM + 3 CH14 SFX + 6 格动态漫《候鸟归巢》+ 46 条 BreezeBlue 真配音 + 7 个 QA 预设

const TEST_SAVE_PATH: String = "user://test_ch14_guichao_save.json"

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run_all()
	_cleanup_save()
	ArtRegistry.clear_cache()
	PrologueTheme.clear_cache()
	UnitToken.clear_shared_mesh()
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


func _cleanup_save() -> void:
	for p: String in [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _run_all() -> void:
	await process_frame
	var tests: Array[String] = [
		"test_01_ch14_weather_cards_and_boss_mechanics",
		"test_02_ch14_beacon_puzzle_64_states_unique_solution",
		"test_03_ch14_areas_trial_choice_and_fann_continuity",
		"test_04_grand_finale_overlay_8_crew_epilogues_and_credits",
		"test_05_starmap_guichao_naming_and_epistemic_gate",
		"test_06_ch14_bgm_sfx_comic_and_46_breeze_voices",
		"test_07_ch14_all_7_qa_presets_and_return_to_title",
	]
	for t: String in tests:
		var ok_res: Variant = await call(t)
		if ok_res != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)


func test_01_ch14_weather_cards_and_boss_mechanics() -> bool:
	var loaded: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(loaded.get("ok", false)), "DataLoader loads CH14 data cleanly")
	var gd: GameData = loaded["data"] as GameData
	if gd == null:
		return true

	# 1. Homecoming & Hyper-Homecoming weather
	var hw: Dictionary = gd.get_weather("homecoming")
	assert_true(not hw.is_empty(), "weather homecoming exists")
	assert_eq(int(hw.get("phase_bonus_mult", 0)), 2, "homecoming phase_bonus_mult is integer 2")
	assert_eq(int(hw.get("shift_ep_cost_override", -1)), 0, "homecoming shift_ep_cost_override == 0")
	assert_eq(int(hw.get("bonus_draw", 0)), 1, "homecoming bonus_draw == 1")
	var mults: Dictionary = hw.get("element_mult_pct", {}) as Dictionary
	for elem: String in ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]:
		assert_eq(int(mults.get(elem, 0)), 125, "homecoming %s mult == 125%%" % elem)

	var hhw: Dictionary = gd.get_overclock("hyper_homecoming")
	assert_eq(int(hhw.get("phase_bonus_mult", 0)), 3, "hyper_homecoming phase_bonus_mult is integer 3")
	assert_eq(int(hhw.get("bonus_draw", 0)), 2, "hyper_homecoming bonus_draw == 2")
	assert_eq(int(hhw.get("shield_gain_pct", 0)), 125, "hyper_homecoming shield_gain_pct == 125")

	# 2. CH14 3 finale cards
	var c_all: Dictionary = gd.get_card("all_hands")
	var c_home: Dictionary = gd.get_card("homecoming")
	var c_nest: Dictionary = gd.get_card("nest")
	assert_eq(int(c_all.get("cost", -1)), 1, "all_hands cost == 1")
	assert_eq(bool(c_all.get("exhaust", true)), false, "all_hands exhaust == false")
	assert_eq(int(c_home.get("cost", -1)), 2, "homecoming cost == 2")
	assert_eq(bool(c_home.get("exhaust", false)), true, "homecoming heal card exhaust == true")
	assert_eq(int(c_nest.get("cost", -1)), 0, "nest cost == 0")
	assert_eq(bool(c_nest.get("exhaust", false)), true, "nest 0-cost exhaust == true")
	var nest_has_heal: bool = false
	for op_raw: Variant in (c_nest.get("ops", []) as Array):
		if str((op_raw as Dictionary).get("op", "")) == "heal":
			nest_has_heal = true
	assert_eq(nest_has_heal, false, "nest has NO heal op")

	# 3. Runtime card execution under homecoming vs calm weather
	var deck: Array = [
		{ "card_id": "all_hands", "mutations": [] },
		{ "card_id": "homecoming", "mutations": [] },
		{ "card_id": "nest", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
	]
	var mods: Array[String] = ["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink", "entropy_expander"]
	var eng: BattleEngine = BattleEngine.create_battle(gd, "h14_boss_keeper", "furnace", 40149, deck, mods, {
		"weather_pool_override": "homecoming_boss_pool",
		"start_weather": "homecoming",
		"unlocked_elements": ["pressure", "radiation", "biochemical"],
	})
	assert_true(eng != null, "BattleEngine created for h14_boss_keeper")
	assert_eq(eng.state.ep_max, 9, "EP max reaches 9 with 4 permanent EP modules + entropy_expander")
	assert_eq(eng.state.current_weather_id, "homecoming", "start_weather == homecoming")
	assert_eq(eng.state.enemies.size(), 1, "h14_boss_keeper spawns 1 trial Boss")
	var keeper: Dictionary = eng.state.enemies[0]
	assert_eq(str(keeper.get("enemy_id", "")), "boss_keeper", "Boss is boss_keeper")
	assert_eq(bool(gd.get_enemy("boss_keeper").get("is_mechanical", false)), true, "boss_keeper is_mechanical == true")
	assert_eq(int(keeper.get("max_hp", 0)), 26000, "boss_keeper HP == 26000")
	assert_eq(int(keeper.get("shield", 0)), 4000, "boss_keeper shield == 4000")
	assert_eq(int(keeper.get("weak_rotate_period", 0)), 2, "boss_keeper rotates weakness every 2 turns")

	# Zero-fallback hardening: all 15 CH14 real art files exist + .import + ResourceLoader.exists + boss_keeper in unit_layout.json + keeper portrait + guichao star
	var ch14_art: Array[String] = [
		"res://assets/prologue/map/home_coast/background.png",
		"res://assets/prologue/map/home_tower/background.png",
		"res://assets/art/backgrounds/bg_home_tower_2d.png",
		"res://assets/art/units/boss_keeper.png",
		"res://assets/prologue/portraits/keeper.png",
		"res://assets/prologue/star/guichao.png",
		"res://assets/art/cards/all_hands.jpg",
		"res://assets/art/cards/homecoming.jpg",
		"res://assets/art/cards/nest.jpg",
		"res://assets/prologue/comic/homecoming_migrant/panel_01.png",
		"res://assets/prologue/comic/homecoming_migrant/panel_02.png",
		"res://assets/prologue/comic/homecoming_migrant/panel_03.png",
		"res://assets/prologue/comic/homecoming_migrant/panel_04.png",
		"res://assets/prologue/comic/homecoming_migrant/panel_05.png",
		"res://assets/prologue/comic/homecoming_migrant/panel_06.png",
	]
	for ap: String in ch14_art:
		assert_true(FileAccess.file_exists(ap), "CH14 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH14 .import exists: %s" % ap)
		assert_true(ResourceLoader.exists(ap), "CH14 ResourceLoader.exists: %s" % ap)
	assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has("boss_keeper"), false, "CH14 zero unit fallbacks in ArtRegistry")
	assert_eq(ArtRegistry.CARD_ART_ALIASES.has("all_hands") or ArtRegistry.CARD_ART_ALIASES.has("homecoming") or ArtRegistry.CARD_ART_ALIASES.has("nest"), false, "CH14 zero card aliases in ArtRegistry")
	var ul_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	assert_true(ul_doc.has("boss_keeper"), "unit_layout.json registers boss_keeper")
	var kp_ptex: Texture2D = PrologueTheme.load_portrait("keeper")
	assert_true(kp_ptex != null and kp_ptex.get_size().x >= 512.0, "keeper portrait loads cleanly via PrologueTheme.load_portrait")

	# Test all_hands conditional +1 EP in homecoming weather
	eng.state.player_hp = 5000
	eng.state.overload = 5000
	var ep_before: int = eng.state.ep
	var sh_before: int = eng.state.player_shield
	eng.run_op_queue(_to_ops(c_all), { "element": "universal", "target_tile": -1, "card": c_all })
	assert_eq(eng.state.player_shield, sh_before + 700, "all_hands grants 700 shield")
	assert_eq(eng.state.ep, ep_before + 1, "all_hands grants +1 EP under homecoming weather")

	# Test homecoming heal=1000 + clear 100% overload
	eng.run_op_queue(_to_ops(c_home), { "element": "universal", "target_tile": -1, "card": c_home })
	assert_eq(eng.state.player_hp, 6000, "homecoming heals 1000 HP")
	assert_eq(eng.state.overload, 0, "homecoming clears 100% overload")

	# Test nest shield=500 + vent 20% + free_shift
	eng.state.overload = 5000
	var sh2: int = eng.state.player_shield
	eng.run_op_queue(_to_ops(c_nest), { "element": "universal", "target_tile": -1, "card": c_nest })
	assert_eq(eng.state.player_shield, sh2 + 500, "nest grants 500 shield")
	assert_eq(eng.state.overload, 4000, "nest vents 20% overload")
	assert_eq(eng.state.free_shift_this_turn, true, "nest activates free_shift_this_turn")
	return true


func _to_ops(cdef: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		out.append(op_raw as Dictionary)
	return out


func test_02_ch14_beacon_puzzle_64_states_unique_solution() -> bool:
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue")
	var pd: PrologueData = pd_res["data"] as PrologueData
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.set_prologue_data(pd)
	st.new_game(40149)

	var ui: HomeBeaconPuzzleUI = HomeBeaconPuzzleUI.new()
	ui._build_ui()
	ui.open_puzzle(st)

	# Exhaustive mathematical uniqueness across all 64 (4^3) states
	var solutions: Array[String] = []
	for pv: int in range(1, 5):
		for nv: int in range(1, 5):
			for gv: int in range(1, 5):
				var m: Dictionary = ui.compute_metrics({ "P": pv, "N": nv, "G": gv })
				if bool(m.get("all_ok", false)):
					solutions.append("%d,%d,%d" % [pv, nv, gv])
	assert_eq(solutions.size(), 1, "HomeBeaconPuzzleUI has mathematically UNIQUE solution across 64 states")
	assert_eq(solutions[0], "4,3,1", "Unique solution is (P=4, N=3, G=1)")

	# Immediate confirm fails & reports atomic 第1次
	var r0: Dictionary = ui.confirm_beacon()
	assert_eq(bool(r0.get("ok", true)), false, "Immediate confirm fails")
	assert_true(ui._status_lbl.text.contains("第1次"), "Failure feedback contains atomic 第1次")

	# All-1s fails
	ui.set_ring("P", 1); ui.set_ring("N", 1); ui.set_ring("G", 1)
	assert_eq(bool(ui.confirm_beacon().get("ok", true)), false, "All-1s (1,1,1) fails")

	# Dual-green decoys fail with physical diagnostics
	ui.set_ring("P", 2); ui.set_ring("N", 2); ui.set_ring("G", 4)
	var d1: Dictionary = ui.confirm_beacon()
	assert_eq(bool(d1.get("ok", true)), false, "Dual-green list-lock decoy (2,2,4) fails")
	assert_true(str(d1.get("diagnosis", "")).contains("旧名单"), "Decoy (2,2,4) diagnoses list-lock trap")

	ui.set_ring("P", 3); ui.set_ring("N", 4); ui.set_ring("G", 1)
	assert_eq(bool(ui.confirm_beacon().get("ok", true)), false, "Dual-green decoy (3,4,1) fails")

	# Reset restores (1,4,4)
	ui.reset_rings()
	assert_eq(int(ui._rings["P"]), 1, "Reset restores P=1")
	assert_eq(int(ui._rings["N"]), 4, "Reset restores N=4")
	assert_eq(int(ui._rings["G"]), 4, "Reset restores G=4")

	# Unique solution solves and persists flag
	ui.set_ring("P", 4); ui.set_ring("N", 3); ui.set_ring("G", 1)
	var win_r: Dictionary = ui.confirm_beacon()
	assert_eq(bool(win_r.get("ok", false)), true, "Unique solution (4,3,1) solves puzzle")
	assert_eq(st.is_flag_true("ch14_beacon_solved"), true, "Solving beacon sets ch14_beacon_solved flag")

	ui.free()
	st.free()
	return true


func test_03_ch14_areas_trial_choice_and_fann_continuity() -> bool:
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue")
	var pd: PrologueData = pd_res["data"] as PrologueData
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.set_prologue_data(pd)
	st.new_game(40149)

	# AreaHomeCoast
	var coast: AreaHomeCoast = AreaHomeCoast.new()
	root.add_child(coast)
	coast.build_area()
	coast.refresh_visual_state(st)
	assert_eq(coast.area_id, "home_coast", "AreaHomeCoast id == home_coast")
	assert_true(coast.get_actor("H14C-01") != null, "home_coast has Ines forest actor")
	assert_true(coast.get_actor("H14C-03") != null, "home_coast has Lin Yan survey actor")
	assert_true(coast.get_actor("H14C-05") != null, "home_coast has Miao core check actor")
	# P2-1 regression gate: zero actors with orphaned ground shadows when sprite_tex == null (e.g. missing npc_linyan.png)
	var orphan_shadows: Array[String] = []
	for aid_k: Variant in coast.actors.keys():
		var act_n: PrologueMapActor = coast.actors[aid_k] as PrologueMapActor
		if act_n != null and act_n._shadow_rx > 1.0 and act_n.sprite_tex == null:
			orphan_shadows.append(str(aid_k))
	assert_eq(orphan_shadows.size(), 0, "P2-1: home_coast has 0 orphaned shadows without sprite textures (%s)" % ", ".join(orphan_shadows))
	var linyan_act: PrologueMapActor = coast.get_actor("H14C-03")
	assert_eq(linyan_act._shadow_rx, 0.0, "P2-1: H14C-03 Lin Yan survey point uses clean marker hotspot with 0 dark oval shadow")
	st.claim_ch14_coast_support()
	assert_eq(st.is_flag_true("ch14_bridge_open"), true, "claim_ch14_coast_support opens bridge")
	var has_all_hands: bool = false
	var has_homecoming: bool = false
	for de: Dictionary in st.deck_entries:
		if str(de.get("card_id", "")) == "all_hands":
			has_all_hands = true
		if str(de.get("card_id", "")) == "homecoming":
			has_homecoming = true
	assert_true(has_all_hands and has_homecoming, "CH14 coast support grants all_hands & homecoming cards")
	root.remove_child(coast)
	coast.free()

	# AreaHomeTower
	var tower: AreaHomeTower = AreaHomeTower.new()
	root.add_child(tower)
	tower.build_area()
	tower.refresh_visual_state(st)
	assert_eq(tower.area_id, "home_tower", "AreaHomeTower id == home_tower")
	assert_eq(tower.get_s4_spawn_position(), Vector2(1335.0, 645.0), "home_tower S4 spawn at (1335, 645)")
	assert_true(tower.is_interactable_active("H14T-01"), "Keeper trial hotspot active initially")
	assert_eq(tower.is_interactable_active("H14T-02"), false, "Beacon puzzle locked until Keeper trial accepted")
	st.claim_ch14_nest_card()
	tower.refresh_visual_state(st)
	assert_eq(tower.is_interactable_active("H14T-02"), true, "Beacon puzzle unlocks after Keeper accepts")
	root.remove_child(tower)
	tower.free()

	# Verify Keeper threshold dialogue choices: option #0 is NOT the winning answer!
	var kdlg: Dictionary = pd.get_dialogue("d_h14_keeper_choice")
	var kchoices: Array = kdlg.get("choices", []) as Array
	assert_eq(kchoices.size(), 3, "Keeper threshold has 3 choices (2 pseudo + 1 true)")
	assert_true(str((kchoices[0] as Dictionary).get("id", "")) != "all_people", "Keeper choice #0 is pseudo-option (not winning answer)")
	assert_eq(str((kchoices[2] as Dictionary).get("id", "")), "all_people", "Keeper choice #2 is true 'all_people' answer")

	# Verify Fann continuity dialogues exist for both witness_sun and let_fall
	assert_true(not pd.get_dialogue("d_h14_fann_witness").is_empty(), "d_h14_fann_witness exists")
	assert_true(not pd.get_dialogue("d_h14_fann_fall").is_empty(), "d_h14_fann_fall exists")
	st.free()
	return true


func test_04_grand_finale_overlay_8_crew_epilogues_and_credits() -> bool:
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue")
	var pd: PrologueData = pd_res["data"] as PrologueData
	var st: PrologueStateManager = PrologueStateManager.new()
	st.set_save_path_for_test(TEST_SAVE_PATH)
	st.set_prologue_data(pd)
	st.new_game(40149)
	st.set_flag("ch13_fann_fate", "witness_sun")
	for cid: String in pd.clue_order:
		st.add_clue(cid, false)
	for ob: String in ["O01", "O02", "K12-O1", "E13-O1"]:
		st.record_battle_result(ob, "victory")

	var ov: GrandFinaleOverlay = GrandFinaleOverlay.new()
	root.add_child(ov)
	await process_frame
	ov.open_finale(st)
	assert_eq(ov.visible, true, "GrandFinaleOverlay visible after open_finale")
	assert_eq(ov.is_all_names_complete(), true, "all_names_complete true when all 12 clues + optional battles done")
	assert_true(ov.get_fann_continuity_text().contains("远远站在迁徙门外侧"), "witness_sun reflects live Fann standing outside gate")

	var eps: Array[Dictionary] = ov.get_crew_epilogues()
	assert_eq(eps.size(), 8, "GrandFinaleOverlay displays ALL 8 crew epilogues")
	var expected_ids: Array[String] = ["417", "418", "chen", "toma", "ines", "miao", "seven", "linyan"]
	for i: int in range(8):
		var item: Dictionary = eps[i]
		assert_eq(str(item.get("id", "")), expected_ids[i], "Epilogue #%d is %s" % [i, expected_ids[i]])
		var vp: String = str(item.get("voice", ""))
		assert_true(FileAccess.file_exists(vp), "Crew %s epilogue BreezeBlue MP3 exists: %s" % [expected_ids[i], vp])
		ov.select_crew(i, false)
		assert_eq(ov.get_selected_crew_index(), i, "select_crew switches cleanly to index %d" % i)
	# Explicitly verify Lin Yan / E-04 epilogue
	assert_true(str(eps[7].get("name", "")).contains("林砚") and str(eps[7].get("name", "")).contains("E-04"), "8th epilogue is 林砚（E-04）")
	assert_true(str(eps[7].get("quote", "")).contains("百分之百"), "Lin Yan epilogue confirms 100% habitability")

	# Test let_fall continuity branch
	st.set_flag("ch13_fann_fate", "let_fall")
	ov.open_finale(st)
	assert_true(ov.get_fann_continuity_text().contains("空椅子"), "let_fall reflects empty chair & coat by memorial stone")

	# Test Credits toggle
	ov._set_credits_visible(true)
	assert_eq(ov.is_credits_visible(), true, "Credits view toggles open")
	assert_true(ov.get_credits_text().contains("名单不是命"), "Credits contains core thematic line")
	ov._set_credits_visible(false)
	assert_eq(ov.is_credits_visible(), false, "Credits view toggles back to 8-crew epilogues")

	root.remove_child(ov)
	ov.free()
	st.free()
	return true


func test_05_starmap_guichao_naming_and_epistemic_gate() -> bool:
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	var reg: OntologyRegistry = reg_res["registry"] as OntologyRegistry
	assert_true(reg != null, "OntologyRegistry loaded")
	if reg != null:
		assert_true(reg.validate_text_spoiler_gate("归巢与守巢者", 13, true).size() > 0, "5-tier gate locks 归巢/守巢者 at CH13")
		assert_eq(reg.validate_text_spoiler_gate("归巢与守巢者", 14, true).size(), 0, "5-tier gate unlocks 归巢/守巢者 at CH14")

	# Star Map spoiler-safe reveal toggle: CH13 -> "第 13 颗", CH14 -> "归巢"
	var sm: PrologueStarMapOverlay = PrologueStarMapOverlay.new()
	root.add_child(sm)
	await process_frame
	var guichao_w: Dictionary = sm._world_by_id("guichao")
	assert_true(not guichao_w.is_empty(), "star_worlds.json contains 14th node guichao")
	var p3: Array = guichao_w.get("pos3", []) as Array
	assert_true(p3.size() == 3 and absf(float(p3[0]) - (-0.13)) < 0.01 and absf(float(p3[1]) - 0.99) < 0.01, "guichao pos3 is [-0.13, 0.99, 0.00]")

	sm.set_unlocked_flags({ "ch13_earth_complete": true, "ch14_guichao_named": false })
	assert_eq(sm._world_display_name(guichao_w), "第 13 颗", "Before CH14 arrival, 14th node displays '第 13 颗'")
	sm._on_planet_picked("guichao")
	assert_true(not sm._status_lbl.text.contains("归巢"), "Before ch14_guichao_named, Star Map side panel leaks zero '归巢'")

	sm.set_unlocked_flags({ "ch13_earth_complete": true, "ch14_guichao_named": true })
	assert_eq(sm._world_display_name(guichao_w), "归巢", "After ch14_guichao_named, 14th node reveals '归巢'")
	sm._on_planet_picked("guichao")
	assert_true(sm._title_lbl.text == "归巢", "Selected title updates to 归巢")

	root.remove_child(sm)
	sm.free()
	return true


func test_06_ch14_bgm_sfx_comic_and_46_breeze_voices() -> bool:
	var aud: PrologueAudio = PrologueAudio.new()
	root.add_child(aud)
	await process_frame
	var info: Dictionary = aud.get_bgm_track_info()
	var tracks: Dictionary = info.get("tracks", {}) as Dictionary
	var hc_td: Dictionary = tracks.get("homecoming_theme", {}) as Dictionary
	assert_true(bool(hc_td.get("loaded", false)), "homecoming_theme.ogg loaded")
	assert_true(bool(hc_td.get("loop", false)), "homecoming_theme.ogg loop enabled")
	var hc_len: float = float(hc_td.get("length_sec", 0.0))
	assert_true(hc_len >= 46.0 and hc_len <= 50.0, "homecoming_theme length %.2fs in [46, 50]" % hc_len)

	aud.set_area_ambience("home_coast")
	assert_eq(aud.current_bgm_track, "homecoming_theme", "home_coast routes to homecoming_theme")
	aud.set_homecoming_ending_music()
	assert_eq(aud.active_bgm_mode, "ending_migrant", "ending_migrant mode active")
	assert_eq(aud.current_bgm_track, "homecoming_theme", "Grand Finale ending plays homecoming_theme")
	# Confirm legacy prologue ending still plays main_bgm
	aud.set_ending_music()
	assert_eq(aud.current_bgm_track, "main_bgm", "legacy prologue ending still plays main_bgm")

	var sfx_names: Array[String] = aud.get_sfx_names()
	for sname: String in ["beacon_chime", "gate_open", "flock_rise"]:
		assert_true(sfx_names.has(sname), "PrologueAudio registers CH14 SFX: %s" % sname)
	root.remove_child(aud)
	aud.free()

	# Verify 6-panel comic & exact 46 genuine BreezeBlue CH14 MP3s (0 fallback)
	var cdoc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/comics/homecoming_migrant.json")) as Dictionary
	assert_eq((cdoc.get("scenes", []) as Array).size(), 6, "homecoming_migrant.json has 6 panels")
	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch14_count: int = 0
	var ch14_non_breeze: int = 0
	var ch14_missing: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			var vid: String = str(e.get("id", ""))
			if vid.begins_with("d_h14_") or vid.begins_with("homecoming_migrant_"):
				ch14_count += 1
				if str(e.get("provider", "")) != "breeze":
					ch14_non_breeze += 1
				if not FileAccess.file_exists(str(e.get("path", ""))):
					ch14_missing += 1
	assert_eq(ch14_count, 46, "voice_manifest.json contains exact 46 CH14 voice lines")
	assert_eq(ch14_non_breeze, 0, "all 46 CH14 voice lines synthesized on genuine BreezeBlue (0 fallback)")
	assert_eq(ch14_missing, 0, "all 46 CH14 MP3 files exist on disk")
	return true


func test_07_ch14_all_7_qa_presets_and_return_to_title() -> bool:
	var pm_scene: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(pm_scene != null, "prologue_main.tscn loads")
	if pm_scene == null:
		return true
	var main: Node = pm_scene.instantiate()
	root.add_child(main)
	await process_frame
	main.p_state.set_save_path_for_test(TEST_SAVE_PATH)

	# 1. homecoming_coast
	main.apply_stage_preset("homecoming_coast")
	await process_frame
	assert_eq(main.p_state.current_area, "home_coast", "preset homecoming_coast enters home_coast")
	assert_eq(main.p_state.is_flag_true("ch14_guichao_named"), true, "preset homecoming_coast sets ch14_guichao_named")

	# 2. homecoming_tower
	main.apply_stage_preset("homecoming_tower")
	await process_frame
	assert_eq(main.p_state.current_area, "home_tower", "preset homecoming_tower enters home_tower")

	# 3. homecoming_puzzle
	main.apply_stage_preset("homecoming_puzzle")
	await process_frame
	assert_eq(main.home_beacon_puzzle.visible, true, "preset homecoming_puzzle opens HomeBeaconPuzzleUI")

	# 4. homecoming_ending -> GrandFinaleOverlay -> clean return to title
	main.apply_stage_preset("homecoming_ending")
	await process_frame
	assert_eq(main.grand_finale_overlay.visible, true, "preset homecoming_ending opens GrandFinaleOverlay")
	assert_eq(main.p_state.is_flag_true("ending_migrant"), true, "preset homecoming_ending sets ending_migrant")
	assert_eq(main.p_state.is_flag_true("ch14_homecoming_complete"), true, "preset homecoming_ending sets ch14_homecoming_complete")
	main._on_grand_finale_return_title()
	await process_frame
	assert_eq(main.grand_finale_overlay.visible, false, "return-to-title hides GrandFinaleOverlay")
	assert_eq(main.title_overlay.visible, true, "return-to-title shows TitleOverlay cleanly")

	# 5. homecoming_starmap_all14
	main.apply_stage_preset("homecoming_starmap_all14")
	await process_frame
	assert_eq(main.star_map.visible, true, "preset homecoming_starmap_all14 opens Star Map with all 14 stars")

	# 6. Verify homecoming_boss_keeper & homecoming_comic presets are registered in source
	var pm_src: String = FileAccess.get_file_as_string("res://src/prologue/scenes/prologue_main.gd")
	for pr: String in ["homecoming_comic", "homecoming_coast", "homecoming_tower", "homecoming_puzzle", "homecoming_boss_keeper", "homecoming_ending", "homecoming_starmap_all14"]:
		assert_true(pm_src.contains("\"%s\":" % pr), "QA preset registered in prologue_main.gd: %s" % pr)

	root.remove_child(main)
	main.free()
	return true
