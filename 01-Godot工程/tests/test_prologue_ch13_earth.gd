extends SceneTree

## 第十三章 · 地球重返《逆潮》全链路回归测试（test_prologue_ch13_earth.gd）
## 覆盖：
## 1) 最终 EP 成长（4->8；含 entropy_expander 达 9）、天幕帷幕 receiver_veil / hyper_receiver_veil + 太阳风 solar_wind / hyper_solar_wind
## 2) 2 张通用高潮卡（inverse_entropy 2 费泄载 40%+600+50%破盾+瞬断换体晕 1T；sunrise 3 费消耗回血 1300+净化负面+全体灼烧+改天太阳风）
## 3) 接收层三节点 4 档耦合解谜（64 态唯一真解 (2,3,4)、初始 (4,1,1)/全 1 档/双绿伪解 (3,3,3) & (4,3,2) 均失败 + Reset + 零字面剧透 + receiver_disabled 下线汲取）
## 4) 双高潮 Boss：凡恩 boss_fann（双轨零软锁打断：Track A inverse_entropy 瞬断晕 1T OR Track B 任意牌击碎 3000 换体护盾同样打断晕 1T；未打断仅回 2500 HP + 1500 盾）与 天幕·牧者 boss_shepherd（每 2 回合 7 元素弱点确定性轮换 + 弱点命中减半吸盾/抽 EP + P2 自动改天 solar_wind）；精确 is_mechanical 标记；e13_guards 异列异行
## 5) 五级分章剧透闸门：CH13 合法解锁 隐藏之王/凡恩永生（CH00-CH12 仍锁死）；CH14 归巢/守巢者 100% 锁死（0 泄露）；王座厅 20 句辩论（418 揭露 312 真名顾长明）+ 312 最终录音 + 417 念出全员 8 人名字 + 8 船员高潮弧光（含林砚）
## 6) 6 格动态漫《逆潮》（12 句配音）/ S4 落点 (1335,645) 即刻触发 + 凡恩去留分支 + 星图解锁第 14 节点 guichao（反剧透命名「第 13 颗」直至 ch14_guichao_named）/ 无缝 earth_final_ambient.ogg / 3 SFX / 井主独占音色 voc_hbnv799kc7bz (13/20) + 68 条真 BreezeBlue 配音 / 9 个 QA 预设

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

	_test_ch13_data_and_epistemic_gate(gd, pd)
	_test_earth_receiver_puzzle_and_ep_progression(gd, pd)
	_test_ch13_weathers_and_cards(gd)
	_test_boss_fann_dual_track_interrupt(gd)
	_test_boss_shepherd_seven_elem_rotate_and_p2(gd)
	_test_s4_ending_and_guichao_star_map(gd, pd)
	await _test_bgm_sfx_well_master_and_68_voices()
	await _test_ch13_stage_presets()


func _test_ch13_data_and_epistemic_gate(gd: GameData, pd: PrologueData) -> void:
	# 2 CH13 universal climax cards (strict x100, multiples of 50, sunrise heal=1300 & exhaust=true)
	for cid: String in ["inverse_entropy", "sunrise"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH13 card exists: %s" % cid)
		assert_eq(str(cdef.get("scope", "")), "universal", "card %s is universal scope" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null, "card %s resolves non-null texture" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			var opn: String = str(od.get("op", ""))
			if opn == "damage" or opn == "shield" or opn == "heal":
				assert_eq(int(od.get("value", 0)) % 50, 0, "card %s %s multiple of 50" % [cid, opn])
	var sr_card: Dictionary = gd.get_card("sunrise")
	assert_eq(bool(sr_card.get("exhaust", false)), true, "sunrise has exhaust=true")
	var found_heal_1300: bool = false
	var found_cleanse: bool = false
	for op_raw: Variant in (sr_card.get("ops", []) as Array):
		var od: Dictionary = op_raw as Dictionary
		if str(od.get("op", "")) == "heal" and int(od.get("value", 0)) == 1300:
			found_heal_1300 = true
		if str(od.get("op", "")) == "cleanse_player":
			found_cleanse = true
	assert_true(found_heal_1300, "sunrise heals 1300 HP")
	assert_true(found_cleanse, "sunrise cleanses player debuffs")

	# CH13 weathers, overclocks & pools
	for wid: String in ["receiver_veil", "solar_wind"]:
		assert_true(gd.weathers.has(wid), "CH13 weather exists: %s" % wid)
	for ocid: String in ["hyper_receiver_veil", "hyper_solar_wind"]:
		assert_true(gd.overclocks.has(ocid), "CH13 overclock exists: %s" % ocid)
	for pool_id: String in ["earth_final_pool", "earth_fann_pool", "earth_shepherd_pool"]:
		assert_true(gd.zone_pools.has(pool_id), "CH13 weather pool exists: %s" % pool_id)

	# 4 CH13 enemies with exact is_mechanical flags
	var mech_expect: Dictionary = {
		"earth_guard": true,
		"earth_reclaimer": true,
		"boss_fann": false,
		"boss_shepherd": false,
	}
	for eid_var: Variant in mech_expect.keys():
		var eid: String = str(eid_var)
		var ed: Dictionary = gd.get_enemy(eid)
		assert_true(not ed.is_empty(), "CH13 enemy exists: %s" % eid)
		assert_eq(bool(ed.get("is_mechanical", false)), bool(mech_expect[eid_var]), "%s is_mechanical=%s" % [eid, str(mech_expect[eid_var])])
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(utex != null and utex.get_size().x > 32.0, "%s resolves non-null texture" % eid)
		assert_true(BattleStage.UNIT_HEIGHT_SCALE.has(eid), "BattleStage.UNIT_HEIGHT_SCALE registers %s" % eid)

	assert_eq(int(gd.get_enemy("boss_fann").get("hp", 0)), 34000, "boss_fann HP 34000")
	assert_eq(int(gd.get_enemy("boss_fann").get("shield", 0)), 4500, "boss_fann shield 4500")
	assert_eq(int(gd.get_enemy("boss_shepherd").get("hp", 0)), 40000, "boss_shepherd HP 40000")
	assert_eq(int(gd.get_enemy("boss_shepherd").get("shield", 0)), 5000, "boss_shepherd shield 5000")
	assert_eq(int(gd.get_enemy("boss_shepherd").get("weak_rotate_period", 0)), 2, "boss_shepherd weak_rotate_period == 2")
	assert_true(BattleStage.BG_GRID.has("bg_earth_tower_2d"), "BattleStage.BG_GRID registers bg_earth_tower_2d")
	assert_true(BattleStage.BG_GRID.has("bg_earth_receiver_2d"), "BattleStage.BG_GRID registers bg_earth_receiver_2d")

	# Zero-fallback hardening: all 18 CH13 real art files exist + .import + ResourceLoader.exists + 4 units in unit_layout.json + well_master portrait + guichao star
	var ch13_art: Array[String] = [
		"res://assets/prologue/map/earth_return/background.png",
		"res://assets/prologue/map/earth_tower/background.png",
		"res://assets/prologue/map/earth_receiver/background.png",
		"res://assets/art/backgrounds/bg_earth_tower_2d.png",
		"res://assets/art/backgrounds/bg_earth_receiver_2d.png",
		"res://assets/art/units/earth_guard.png",
		"res://assets/art/units/earth_reclaimer.png",
		"res://assets/art/units/boss_fann.png",
		"res://assets/art/units/boss_shepherd.png",
		"res://assets/art/cards/inverse_entropy.jpg",
		"res://assets/art/cards/sunrise.jpg",
		"res://assets/prologue/comic/earth_tide/panel_01.png",
		"res://assets/prologue/comic/earth_tide/panel_02.png",
		"res://assets/prologue/comic/earth_tide/panel_03.png",
		"res://assets/prologue/comic/earth_tide/panel_04.png",
		"res://assets/prologue/comic/earth_tide/panel_05.png",
		"res://assets/prologue/comic/earth_tide/panel_06.png",
		"res://assets/prologue/portraits/well_master.png",
		"res://assets/prologue/star/guichao.png",
	]
	for ap: String in ch13_art:
		assert_true(FileAccess.file_exists(ap), "CH13 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH13 .import exists: %s" % ap)
		assert_true(ResourceLoader.exists(ap), "CH13 ResourceLoader.exists: %s" % ap)
	assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has("earth_guard") or ArtRegistry.UNIT_ART_FALLBACKS.has("earth_reclaimer") or ArtRegistry.UNIT_ART_FALLBACKS.has("boss_fann") or ArtRegistry.UNIT_ART_FALLBACKS.has("boss_shepherd"), false, "CH13 zero unit fallbacks in ArtRegistry")
	assert_eq(ArtRegistry.CARD_ART_ALIASES.has("inverse_entropy") or ArtRegistry.CARD_ART_ALIASES.has("sunrise"), false, "CH13 zero card aliases in ArtRegistry")
	var ul_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for eid_ul: String in ["earth_guard", "earth_reclaimer", "boss_fann", "boss_shepherd"]:
		assert_true(ul_doc.has(eid_ul), "unit_layout.json registers %s" % eid_ul)
	var wm_ptex: Texture2D = PrologueTheme.load_portrait("well_master")
	assert_true(wm_ptex != null and wm_ptex.get_size().x >= 512.0, "well_master portrait loads cleanly via PrologueTheme.load_portrait")

	# Multi-enemy stagger: e13_guards occupies distinct col AND distinct row
	assert_eq(gd.earth_final_encounters.size(), 4, "4 earth_final encounters")
	var pair_enemies: Array = gd.get_encounter("e13_guards").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "e13_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "e13_guards staggered across distinct col & row")

	# 3 walkable areas & 4 battles with deterministic start_weather + rewards
	for aid: String in ["earth_return", "earth_tower", "earth_receiver"]:
		assert_true(pd.areas.has(aid), "CH13 area exists: %s" % aid)
	for bid: String in ["E13-01", "E13-O1", "E13-BOSS-FANN", "E13-BOSS-SHEPHERD"]:
		assert_true(pd.battles.has(bid), "CH13 battle exists: %s" % bid)
		var bopts: Dictionary = pd.get_battle(bid).get("battle_opts", {}) as Dictionary
		assert_eq(str(bopts.get("start_weather", "")), "receiver_veil", "%s has deterministic start_weather=receiver_veil" % bid)
	assert_true((pd.get_battle("E13-01").get("reward_cards", []) as Array).has("inverse_entropy"), "E13-01 rewards inverse_entropy")
	assert_true((pd.get_battle("E13-BOSS-SHEPHERD").get("reward_cards", []) as Array).has("sunrise"), "E13-BOSS-SHEPHERD rewards sunrise")

	# 6-panel dynamic comic earth_tide (12 voiced lines)
	var comic_path: String = "res://data/prologue/comics/earth_tide.json"
	assert_true(FileAccess.file_exists(comic_path), "earth_tide.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "earth_tide has 6 panels")
	var comic_lines: int = 0
	for sc_raw: Variant in scenes:
		for _ln_raw: Variant in ((sc_raw as Dictionary).get("lines", []) as Array):
			comic_lines += 1
	assert_eq(comic_lines, 12, "earth_tide has 12 voiced lines")

	# 20-line Fann throne room debate + 418 reveals 312 true name 顾长明 + 312 final message + 417 recites 8 crew
	var fann_nodes: Array = pd.get_dialogue("d_e13_fann_confront").get("nodes", []) as Array
	assert_true(fann_nodes.size() >= 20, "d_e13_fann_confront has >= 20 debate lines (got %d)" % fann_nodes.size())
	var saw_418_gu: bool = false
	for fn_raw: Variant in fann_nodes:
		var fd: Dictionary = fn_raw as Dictionary
		if str(fd.get("speaker", "")) == "418" and str(fd.get("text", "")).contains("顾长明"):
			saw_418_gu = true
	assert_true(saw_418_gu, "418 reveals 312's true name '顾长明' in throne room debate")

	var final_nodes: Array = pd.get_dialogue("d_e13_312_final").get("nodes", []) as Array
	assert_eq(final_nodes.size(), 3, "d_e13_312_final has 3 canonical beats")
	var f_blob: String = ""
	for fn2: Variant in final_nodes:
		f_blob += str((fn2 as Dictionary).get("text", ""))
	assert_true(f_blob.contains("我不后悔逃回来") and f_blob.contains("替他们把门打开"), "312 final recording verbatim present")
	for crew_name: String in ["老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "顾长明"]:
		assert_true(f_blob.contains(crew_name), "417 recites crew/father name '%s' in d_e13_312_final" % crew_name)

	# 5-tier epistemic gate: CH13 unlocks 隐藏之王/凡恩永生, strictly locks 归巢/守巢者 (0 leaks!)
	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return
	for prev_ch: int in range(0, 13):
		assert_true(reg.validate_text_spoiler_gate("隐藏之王凡恩永生", prev_ch, true).size() > 0, "CH%02d locks CH13 Fann truth" % prev_ch)
	assert_eq(reg.validate_text_spoiler_gate("隐藏之王凡恩永生每任王都是凡恩", 13, true).size(), 0, "CH13 legally unlocks 隐藏之王/凡恩永生")
	assert_true(reg.validate_text_spoiler_gate("归巢", 13, true).size() > 0, "CH13 strictly locks '归巢'")
	assert_true(reg.validate_text_spoiler_gate("守巢者", 13, true).size() > 0, "CH13 strictly locks '守巢者'")
	assert_eq(reg.validate_text_spoiler_gate("归巢与守巢者", 14, true).size(), 0, "CH14 unlocks 归巢 & 守巢者")

	# Scan ALL CH13 dialogues + earth_tide comic: 0 CH14/banned leaks, all 8 crew + 312 + 凡恩 + 井主 present
	var speakers: Dictionary[String, bool] = {}
	var ch13_locked: Array[String] = ["归巢", "守巢者", "外星文明", "外星人", "先遣队", "圈养", "哈尔登", "沃斯"]
	var gate_hits: int = 0
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_e13_"):
			continue
		for n_raw: Variant in (pd.get_dialogue(did).get("nodes", []) as Array):
			var nd: Dictionary = n_raw as Dictionary
			speakers[str(nd.get("speaker", ""))] = true
			var txt: String = str(nd.get("text", ""))
			for lk: String in ch13_locked:
				assert_true(not txt.contains(lk), "CH13 dialogue %s has 0 '%s' leak" % [did, lk])
			gate_hits += reg.validate_text_spoiler_gate(txt, 13, true).size()
	for sc_raw: Variant in scenes:
		for ln_raw: Variant in ((sc_raw as Dictionary).get("lines", []) as Array):
			var ld: Dictionary = ln_raw as Dictionary
			speakers[str(ld.get("speaker", ""))] = true
			var txt2: String = str(ld.get("text", ""))
			for lk2: String in ch13_locked:
				assert_true(not txt2.contains(lk2), "earth_tide comic has 0 '%s' leak" % lk2)
			gate_hits += reg.validate_text_spoiler_gate(txt2, 13, true).size()
	assert_eq(gate_hits, 0, "all CH13 dialogue + comic text passes 5-tier chapter-13 epistemic gate")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）", "凡恩", "井主"]:
		assert_true(speakers.has(spk), "CH13 dialogues/comic include speaker %s" % spk)


func _test_earth_receiver_puzzle_and_ep_progression(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401301)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()
	st.claim_ch12_phase_sink()

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng8: BattleEngine = bridge.create_headless_engine("E13-01", st, pd, gd)
	assert_eq(eng8.state.ep_max, 8, "CH13 runs at final EP max = 8")
	assert_eq(eng8.state.ep, 8, "CH13 turn 1 refills EP to 8/8")
	assert_eq(eng8.state.receiver_disabled, false, "receiver_disabled starts false before puzzle")

	st.add_module("entropy_expander")
	var eng9: BattleEngine = bridge.create_headless_engine("E13-01", st, pd, gd)
	assert_eq(eng9.state.ep_max, 9, "CH13 reaches EP max = 9 with entropy_expander")

	# 64-state exhaustive mathematical uniqueness check on compute_earth_receiver_metrics
	var valid_states: Array[String] = []
	for d: int in range(1, 5):
		for l: int in range(1, 5):
			for s: int in range(1, 5):
				if bool(PrologueStateManager.compute_earth_receiver_metrics(d, l, s).get("aligned", false)):
					valid_states.append("%d-%d-%d" % [d, l, s])
	assert_eq(valid_states.size(), 1, "CH13 3-node receiver puzzle has mathematically unique solution among 64 states")
	assert_eq(valid_states[0], "2-3-4", "unique CH13 receiver solution is (2,3,4)")

	# Initial / all-1s / dual-green decoys fail; (2,3,4) succeeds & sets ch13_receiver_solved
	assert_eq(bool(st.solve_earth_receiver_nodes({ "DOME": 4, "LIST": 1, "SUN": 1 }).get("ok", true)), false, "initial (4,1,1) fails")
	assert_eq(bool(st.solve_earth_receiver_nodes({ "DOME": 1, "LIST": 1, "SUN": 1 }).get("ok", true)), false, "all-1s (1,1,1) fails")
	assert_eq(bool(st.solve_earth_receiver_nodes({ "DOME": 3, "LIST": 3, "SUN": 3 }).get("ok", true)), false, "dual-green decoy (3,3,3) fails")
	assert_eq(bool(st.solve_earth_receiver_nodes({ "DOME": 4, "LIST": 3, "SUN": 2 }).get("ok", true)), false, "dual-green decoy (4,3,2) fails")
	var ok_res: Dictionary = st.solve_earth_receiver_nodes({ "DOME": 2, "LIST": 3, "SUN": 4 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced (2,3,4) solves receiver puzzle")
	assert_true(st.is_flag_true("ch13_receiver_solved"), "ch13_receiver_solved flag set")

	# Bridge forwards receiver_disabled=true into E13-BOSS-SHEPHERD once puzzle is solved
	var eng_shep: BattleEngine = bridge.create_headless_engine("E13-BOSS-SHEPHERD", st, pd, gd)
	assert_eq(eng_shep.state.receiver_disabled, true, "PrologueBattleBridge forwards receiver_disabled=true after puzzle")

	# Coordinate claim idempotence
	var c1: Dictionary = st.claim_ch13_receiver_coord()
	assert_eq(bool(c1.get("claimed", false)), true, "claim_ch13_receiver_coord succeeds once")
	assert_eq(bool(st.claim_ch13_receiver_coord().get("claimed", true)), false, "claim_ch13_receiver_coord is idempotent")

	bridge.free()
	st.free()


func _test_ch13_weathers_and_cards(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "inverse_entropy", "mutations": [] },
		{ "card_id": "sunrise", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	# 1. receiver_veil periodic drain triggers on even turns when receiver_disabled=false, suppressed when true
	var eng_on: BattleEngine = BattleEngine.create_battle(
		gd, "e13_guards", "furnace", 40131, deck,
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{ "weather_pool_override": "earth_final_pool", "start_weather": "receiver_veil", "unlocked_elements": ["pressure", "radiation", "biochemical"], "receiver_disabled": false }
	)
	eng_on.state.turn = 2
	eng_on.state.player_shield = 1000
	eng_on._settle_end_of_turn()
	assert_eq(eng_on.state.player_shield, 750, "receiver_veil drains 25% shield (1000 -> 750) on turn 2 when receiver active")

	var eng_off: BattleEngine = BattleEngine.create_battle(
		gd, "e13_guards", "furnace", 40132, deck,
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{ "weather_pool_override": "earth_final_pool", "start_weather": "receiver_veil", "unlocked_elements": ["pressure", "radiation", "biochemical"], "receiver_disabled": true }
	)
	eng_off.state.turn = 2
	eng_off.state.player_shield = 1000
	eng_off._settle_end_of_turn()
	assert_eq(eng_off.state.player_shield, 1000, "receiver_veil drain suppressed when receiver_disabled=true")

	# 2. sunrise: heal 1300, cleanse_player, AoE burn, solar_wind weather, exhaust=true
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "e13_guards", "furnace", 40133, deck,
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{ "weather_pool_override": "earth_final_pool", "start_weather": "receiver_veil", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	eng.state.ep = 8
	eng.state.player_hp = 2000
	eng.state.player_statuses["emp_vuln"] = { "value": 20, "turns": 2 }
	eng.state.player_statuses["weaken"] = { "value": 25, "turns": 2 }
	var ci_sun: CardInstance = eng._create_card_instance("sunrise", [], eng.state.hand)
	var sres: Dictionary = eng.play_card(ci_sun.instance_id, {})
	assert_eq(bool(sres.get("ok", false)), true, "sunrise plays cleanly")
	assert_eq(eng.state.player_hp, 3300, "sunrise heals exactly +1300 HP (2000 -> 3300)")
	assert_eq(eng.state.player_statuses.has("emp_vuln"), false, "sunrise cleanse_player removes emp_vuln")
	assert_eq(eng.state.player_statuses.has("weaken"), false, "sunrise cleanse_player removes weaken")
	assert_eq(eng.state.current_weather_id, "solar_wind", "sunrise rewrites weather to solar_wind")
	assert_true(eng.state.exhaust_pile.has(ci_sun), "sunrise exhausts after play")
	for e: Dictionary in eng.state.get_alive_enemies():
		assert_true((e.get("statuses", {}) as Dictionary).has("burn"), "sunrise applies AoE burn to enemy %s" % str(e.get("enemy_id", "")))

	# 3. solar_wind weather grants 0-cost element shift + 125% all-element damage
	var ep_pre_shift: int = eng.state.ep
	var sh_res: Dictionary = eng.shift_element("gravity")
	assert_eq(bool(sh_res.get("ok", false)), true, "solar_wind allows shift to gravity")
	assert_eq(eng.state.ep, ep_pre_shift, "solar_wind makes element shift cost 0 EP")
	var g0: Dictionary = eng.state.enemies[0]
	g0["weak"] = ""
	g0["resist"] = ""
	assert_eq(eng.compute_damage(g0, 1000, "element", "gravity", 100, 100, 100), 1250, "solar_wind boosts all-element damage to 125%")

	# 4. inverse_entropy: vents 40% overload (6000 -> 3600) + 600 + 50% target shield pierce (ignore_shield=true -> direct HP)
	eng.state.ep = 8
	eng.state.overload = 6000
	g0["hp"] = 5000
	g0["shield"] = 2000
	var ci_ie: CardInstance = eng._create_card_instance("inverse_entropy", [], eng.state.hand)
	var ie_res: Dictionary = eng.play_card(ci_ie.instance_id, { "enemy_uid": int(g0["uid"]) })
	assert_eq(bool(ie_res.get("ok", false)), true, "inverse_entropy plays")
	assert_eq(eng.state.overload, 3600, "inverse_entropy vents 40% current overload (6000 -> 3600)")
	assert_true(int(g0["hp"]) <= 3400, "inverse_entropy pierces shield with 600 + 50%% target shield bonus (hp=%d <= 3400)" % int(g0["hp"]))


func _test_boss_fann_dual_track_interrupt(gd: GameData) -> void:
	# Track A: inverse_entropy instant-breaks channel_transfer + stuns 1T
	var eng_a: BattleEngine = BattleEngine.create_battle(
		gd, "e13_boss_fann", "furnace", 40134,
		[{ "card_id": "inverse_entropy", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] }],
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{ "weather_pool_override": "earth_fann_pool", "start_weather": "receiver_veil", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	var fann_a: Dictionary = eng_a.state.enemies[0]
	fann_a["hp"] = 20000
	fann_a["shield"] = 3000
	(fann_a["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "turns": 1, "post_shield": 1500 }
	eng_a.state.ep = 8
	var ci_ie: CardInstance = eng_a._create_card_instance("inverse_entropy", [], eng_a.state.hand)
	assert_eq(bool(eng_a.play_card(ci_ie.instance_id, { "enemy_uid": int(fann_a["uid"]) }).get("ok", false)), true, "Track A: inverse_entropy plays on channeling Fann")
	assert_eq((fann_a["statuses"] as Dictionary).has("channel_transfer"), false, "Track A: inverse_entropy clears channel_transfer immediately")
	assert_true((fann_a["statuses"] as Dictionary).has("stun"), "Track A: inverse_entropy stuns Fann for 1T")

	# Track B: universal 3000-shield break WITHOUT inverse_entropy also interrupts channel_transfer (zero softlock!)
	var eng_b: BattleEngine = BattleEngine.create_battle(
		gd, "e13_boss_fann", "furnace", 40135,
		[{ "card_id": "pulse", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] }],
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{ "weather_pool_override": "earth_fann_pool", "start_weather": "receiver_veil", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	var fann_b: Dictionary = eng_b.state.enemies[0]
	fann_b["hp"] = 20000
	fann_b["shield"] = 3000
	(fann_b["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "turns": 1, "post_shield": 1500 }
	eng_b.deal_direct_damage_to_enemy(int(fann_b["uid"]), 3200, false, "universal_shield_break")
	assert_eq(int(fann_b["shield"]), 0, "Track B: regular damage breaks Fann's 3000 channel shield")
	assert_eq((fann_b["statuses"] as Dictionary).has("channel_transfer"), false, "Track B: breaking channel shield interrupts channel_transfer without inverse_entropy")

	# Track C: unbroken channel resolves at end of Turn N+1 with bounded +2500 HP +1500 shield (never full heal)
	var eng_c: BattleEngine = BattleEngine.create_battle(
		gd, "e13_boss_fann", "furnace", 40136,
		[{ "card_id": "hard_shell", "mutations": [] }],
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{ "weather_pool_override": "earth_fann_pool", "start_weather": "receiver_veil", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	var fann_c: Dictionary = eng_c.state.enemies[0]
	fann_c["hp"] = 18000
	fann_c["shield"] = 3000
	(fann_c["statuses"] as Dictionary)["channel_transfer"] = { "value": 2500, "turns": 1, "post_shield": 1500 }
	eng_c.end_turn([])
	assert_eq((fann_c["statuses"] as Dictionary).has("channel_transfer"), false, "unbroken channel_transfer clears after resolving")
	assert_eq(int(fann_c["hp"]), 20500, "unbroken channel_transfer heals bounded +2500 HP (18000 -> 20500, never full heal)")
	assert_true(int(fann_c["shield"]) >= 4500, "unbroken channel_transfer grants +1500 post_shield")


func _test_boss_shepherd_seven_elem_rotate_and_p2(gd: GameData) -> void:
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "e13_boss_shepherd", "furnace", 40137,
		[{ "card_id": "pulse", "mutations": [] }, { "card_id": "hard_shell", "mutations": [] }],
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_sink"],
		{
			"weather_pool_override": "earth_shepherd_pool",
			"start_weather": "receiver_veil",
			"unlocked_elements": ["pressure", "radiation", "biochemical"],
			"receiver_disabled": true,
		}
	)
	var shep: Dictionary = eng.state.enemies[0]
	assert_eq(str(shep.get("weak", "")), "kinetic", "boss_shepherd starts weak to kinetic")

	# Verify deterministic 7-element weak_rotate every 2 turns through full cycle!
	var expected_order: Array[String] = ["thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical", "kinetic"]
	for step_i: int in range(expected_order.size()):
		eng.state.player_hp = eng.state.player_max_hp
		eng.state.player_shield = 4000
		eng.end_turn([]) # odd -> even
		eng.state.player_hp = eng.state.player_max_hp
		eng.state.player_shield = 4000
		eng.end_turn([]) # rotates weak
		assert_eq(str(shep.get("weak", "")), expected_order[step_i], "boss_shepherd deterministic weak_rotate step %d -> %s" % [step_i + 1, expected_order[step_i]])

	# P2 transition (HP <= 50%) auto-rewrites weather to solar_wind
	eng.state.current_weather_id = "receiver_veil"
	var drop_dmg: int = maxi(100, int(shep["hp"]) - int(floor(float(int(shep["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(shep["uid"]), drop_dmg, true, "test_shepherd_p2")
	assert_eq(int(shep.get("phase", 1)), 2, "boss_shepherd transitions to phase 2")
	assert_eq(eng.state.current_weather_id, "solar_wind", "boss_shepherd P2 auto-rewrites weather to solar_wind")


func _test_s4_ending_and_guichao_star_map(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401302)
	st.set_flag("ch12_kepler452_complete", true)
	st.set_flag("ch13_fann_fate", "witness")
	st.set_flag("ch13_earth_complete", true)
	assert_eq(st.save_game(), OK, "CH13 S4 save ok")

	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH13 S4 reload ok")
	assert_true(st2.is_flag_true("ch13_earth_complete"), "ch13_earth_complete persists across save/load")
	assert_eq(str(st2.flags.get("ch13_fann_fate", "")), "witness", "ch13_fann_fate choice persists across save/load")

	# Star Map 14th node guichao anti-spoiler naming ('第 13 颗' until ch14_guichao_named -> '归巢')
	var sm: PrologueStarMapOverlay = PrologueStarMapOverlay.new()
	sm._load_worlds()
	sm._build_ui()
	sm.set_unlocked_flags({ "ch12_kepler452_complete": true, "ch13_earth_complete": true })
	var guichao_w: Dictionary = {}
	for w: Dictionary in sm._worlds:
		if str(w.get("id", "")) == "guichao":
			guichao_w = w
			break
	assert_true(not guichao_w.is_empty(), "star_worlds.json registers 14th node guichao")
	assert_eq(str(guichao_w.get("unlocked_by", "")), "ch13_earth_complete", "guichao unlocked by ch13_earth_complete")
	assert_eq(sm._world_display_name(guichao_w), "第 13 颗", "guichao displays anti-spoiler name '第 13 颗' before ch14_guichao_named")
	sm.set_unlocked_flags({ "ch12_kepler452_complete": true, "ch13_earth_complete": true, "ch14_guichao_named": true })
	assert_eq(sm._world_display_name(guichao_w), "归巢", "guichao reveals canonical name '归巢' once ch14_guichao_named is set")
	sm.free()
	st.free()
	st2.free()


func _test_bgm_sfx_well_master_and_68_voices() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("earth_final_ambient"), "PrologueAudio registers earth_final_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/earth_final_ambient.ogg"), "earth_final_ambient.ogg exists via ResourceLoader")
	var bgm: AudioStream = load("res://assets/audio/bgm/earth_final_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 30.0 and bgm.get_length() <= 40.0, "earth_final_ambient loads with 30-40 s length")

	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["dome_crack", "node_flip", "pulse_interrupt"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH13 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["dome_crack", "node_flip", "pulse_interrupt"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH13 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	# Verify Well Master voice_id voc_hbnv799kc7bz in generate_voice_breeze.py + voice_manifest.json + 68 genuine BreezeBlue MP3s
	var py_src: String = FileAccess.get_file_as_string("res://tools/voice/generate_voice_breeze.py")
	assert_true(py_src.contains("\"well_master\": \"voc_hbnv799kc7bz\""), "generate_voice_breeze.py registers well_master -> voc_hbnv799kc7bz")

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch13_count: int = 0
	var breeze_count: int = 0
	var wm_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch13_earth":
				continue
			ch13_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			if str(e.get("breeze_voice_id", "")) == "voc_hbnv799kc7bz":
				wm_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH13 voice MP3 exists via ResourceLoader: %s" % p)
	assert_eq(ch13_count, 68, "voice_manifest contains all 68 CH13 lines (56 dialogue + 12 comic)")
	assert_eq(breeze_count, 68, "all 68 CH13 voice lines synthesized on genuine BreezeBlue (0 fallback)")
	assert_eq(wm_count, 4, "all 4 Well Master lines use new personal slot voc_hbnv799kc7bz")


func _test_ch13_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	var presets: Array[String] = [
		"earth_comic",
		"earth_return",
		"earth_tower",
		"earth_receiver",
		"earth_puzzle",
		"earth_s4",
	]
	for preset: String in presets:
		main_node.apply_stage_preset(preset)
		await process_frame
		await process_frame
		# Pre-marked CH00-CH12 tutorials as seen (no popup noise)
		assert_true(main_node.p_state.is_flag_true("ch12_kepler452_complete"), "preset %s pre-marks CH00-CH12 progression" % preset)
		if preset == "earth_comic":
			assert_true(main_node.comic_player.is_playing(), "earth_comic plays earth_tide comic")
			main_node.comic_player.stop()
		elif preset == "earth_return":
			assert_eq(main_node.p_state.current_area, "earth_return", "earth_return preset loads earth_return")
		elif preset == "earth_tower":
			assert_eq(main_node.p_state.current_area, "earth_tower", "earth_tower preset loads earth_tower")
		elif preset == "earth_receiver":
			assert_eq(main_node.p_state.current_area, "earth_receiver", "earth_receiver preset loads earth_receiver")
		elif preset == "earth_puzzle":
			assert_eq(main_node.p_state.current_area, "earth_receiver", "earth_puzzle preset loads earth_receiver")
			assert_true(main_node.earth_receiver_puzzle.visible, "earth_puzzle opens EarthReceiverPuzzleUI")
			main_node.earth_receiver_puzzle.visible = false
		elif preset == "earth_s4":
			assert_eq(main_node.p_state.current_area, "earth_receiver", "earth_s4 loads earth_receiver")
			assert_true(main_node.player.position.distance_to(Vector2(1335.0, 645.0)) <= 4.0, "earth_s4 spawns beside climax console at (1335, 645)")
			assert_true(main_node.dialogue_box.visible, "earth_s4 triggers climax ending dialogue immediately")

	main_node.free()
	await process_frame

	# Battle presets (isolated instances for clean teardown)
	for bpr: String in ["earth_battle_guard", "earth_boss_fann", "earth_boss_shepherd"]:
		var b_node: PrologueMain = packed.instantiate() as PrologueMain
		root.add_child(b_node)
		await process_frame
		b_node.apply_stage_preset(bpr)
		await process_frame
		assert_true(b_node._in_battle, "preset %s enters battle" % bpr)
		var bscr: BattleScreen = b_node.battle_bridge.get_active_screen()
		assert_true(bscr != null and bscr.engine != null, "preset %s has active BattleEngine" % bpr)
		if bscr != null and bscr.engine != null:
			assert_eq(bscr.engine.state.ep_max, 8, "preset %s battle runs at EP=8" % bpr)
		b_node.free()
		await process_frame
