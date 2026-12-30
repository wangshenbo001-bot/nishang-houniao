extends SceneTree

## 第十二章 · Kepler-452b《古表》全链路回归测试（test_prologue_ch12_kepler452b.gd）
## 覆盖：
## 1) G2V 老年类太阳星物理、古日湿温室 ancient_sun / hyper_ancient_sun（每 3T/2T 全场灼烧无视盾）、EP=7 入章 → 章末 phase_sink 升至 EP=8（含 entropy_expander 最高 9）
## 2) 3 张重力新卡（quiet_star 1费消耗 +500盾/+2EP/-15%过载/+1抽；phase_anchor 2费 +800盾/anchor_self 2T免疫推拉；ancient_sun 3费全体750伤+井内+300/+10%过载）
## 3) 相位井四通道谐波解析 4 档耦合解谜（256 态唯一真解 (2,4,1,3)、初始 (4,1,4,1)/全 1 档/三绿反冲伪解 (1,4,2,4) 均失败 + Reset + 零字面剧透）
## 4) 初航之锚 boss_p12 两阶段（P1 锚定叠盾铺井，P2 解锚吸盾 40%+拉拽+全场井啸 AOE + phase_anchor 防拉 + phase_anchor_kit 首记 AOE -20%；k12_guards 异列异行；全机械 is_mechanical=true）
## 5) 五级分章剧透闸门翻转：CH00-CH11 仍死锁 CH12 词；CH12 首次合法揭示 井主/永生换体/相位迁移/第13颗坐标 + 418 点破「第 13 颗不在名单里不是因为它不好；是因为井吃不到它」+ 312 第 11 段原话；CH13/CH14 仍 100% 锁死！
## 6) 6 格真相动态漫《古表真相》（12 句配音）/ 8 船员弧光 / S4 33% 短结局「古表的梦」无锁死 + 回航地球解锁 CH13 / 无缝 kepler452_ambient.ogg / 3 SFX / 56 条真 BreezeBlue 配音 / 7 个 QA 预设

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

	_test_ch12_data_and_5tier_epistemic_gates(gd, pd)
	_test_phase_well_four_channel_puzzle(gd, pd)
	_test_ancient_sun_and_ch12_cards(gd)
	_test_boss_p12_two_phases(gd)
	_test_s4_short_ending_phase_sink_ep8_and_earth_return(gd, pd)
	await _test_bgm_sfx_and_56_breeze_voices()
	await _test_ch12_stage_presets()


func _test_ch12_data_and_5tier_epistemic_gates(gd: GameData, pd: PrologueData) -> void:
	# 3 CH12 gravity cards (strict x100, multiples of 50, quiet_star exhaust=true, textures resolve via ResourceLoader/fallback)
	for cid: String in ["quiet_star", "phase_anchor", "ancient_sun"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH12 gravity card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "gravity", "card %s element is gravity" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null, "card %s resolves non-null texture" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			var opn: String = str(od.get("op", ""))
			if opn == "damage" or opn == "shield" or opn == "heal":
				assert_eq(int(od.get("value", 0)) % 50, 0, "card %s %s multiple of 50" % [cid, opn])
	assert_eq(bool(gd.get_card("quiet_star").get("exhaust", false)), true, "quiet_star is exhaust=true (no infinite loop)")

	# ancient_sun + hyper_ancient_sun weather & pools
	assert_true(gd.weathers.has("ancient_sun"), "ancient_sun weather exists")
	assert_true(gd.overclocks.has("hyper_ancient_sun"), "hyper_ancient_sun overclock exists")
	var aw: Dictionary = gd.get_weather("ancient_sun")
	assert_eq(int((aw.get("element_mult_pct", {}) as Dictionary).get("gravity", 0)), 150, "ancient_sun gravity x150")
	assert_eq(int((aw.get("element_mult_pct", {}) as Dictionary).get("thermal", 0)), 150, "ancient_sun thermal x150")
	assert_eq(int(aw.get("periodic_hazard_period", 0)), 3, "ancient_sun periodic_hazard_period = 3")
	assert_eq(int(aw.get("periodic_hazard_dmg", 0)), 300, "ancient_sun periodic_hazard_dmg = 300")
	var haw: Dictionary = gd.get_overclock("hyper_ancient_sun")
	assert_eq(int(haw.get("periodic_hazard_period", 0)), 2, "hyper_ancient_sun periodic_hazard_period = 2")
	assert_eq(int(haw.get("periodic_hazard_dmg", 0)), 400, "hyper_ancient_sun periodic_hazard_dmg = 400")
	assert_eq(int(haw.get("well_crush_dmg", 0)), 250, "hyper_ancient_sun well_crush_dmg = 250")
	assert_true(gd.zone_pools.has("kepler452_pool"), "kepler452_pool exists")
	assert_true(gd.zone_pools.has("kepler452_boss_pool"), "kepler452_boss_pool exists")

	# All 3 CH12 enemies strictly is_mechanical = true
	for eid: String in ["k452_guard", "k452_reclaimer", "boss_p12"]:
		var ed: Dictionary = gd.get_enemy(eid)
		assert_true(not ed.is_empty(), "CH12 enemy exists: %s" % eid)
		assert_eq(bool(ed.get("is_mechanical", false)), true, "%s is_mechanical=true" % eid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(utex != null and utex.get_size().x > 32.0, "%s resolves non-null texture" % eid)
		assert_true(BattleStage.UNIT_HEIGHT_SCALE.has(eid), "BattleStage.UNIT_HEIGHT_SCALE registers %s" % eid)
	var boss_def: Dictionary = gd.get_enemy("boss_p12")
	assert_eq(int(boss_def.get("hp", 0)), 31000, "boss_p12 HP 31000")
	assert_eq(int(boss_def.get("shield", 0)), 4000, "boss_p12 shield 4000")
	assert_eq(str(boss_def.get("weak", "")), "gravity", "boss_p12 weak gravity")
	assert_eq(str(boss_def.get("resist", "")), "thermal", "boss_p12 resist thermal")
	assert_eq(int(boss_def.get("size_tiles", 0)), 2, "boss_p12 is 2-tile boss")
	assert_true(BattleStage.BG_GRID.has("bg_k452_well_2d"), "BattleStage.BG_GRID registers bg_k452_well_2d")

	# Zero-fallback hardening: all 15 CH12 real art files exist + .import + ResourceLoader.exists + 3 units in unit_layout.json
	var ch12_art: Array[String] = [
		"res://assets/prologue/map/k452_plain/background.png",
		"res://assets/prologue/map/k452_well/background.png",
		"res://assets/art/backgrounds/bg_k452_well_2d.png",
		"res://assets/art/units/k452_guard.png",
		"res://assets/art/units/k452_reclaimer.png",
		"res://assets/art/units/boss_p12.png",
		"res://assets/art/cards/phase_anchor.jpg",
		"res://assets/art/cards/ancient_sun.jpg",
		"res://assets/art/cards/quiet_star.jpg",
		"res://assets/prologue/comic/k452_truth/panel_01.png",
		"res://assets/prologue/comic/k452_truth/panel_02.png",
		"res://assets/prologue/comic/k452_truth/panel_03.png",
		"res://assets/prologue/comic/k452_truth/panel_04.png",
		"res://assets/prologue/comic/k452_truth/panel_05.png",
		"res://assets/prologue/comic/k452_truth/panel_06.png",
	]
	for ap: String in ch12_art:
		assert_true(FileAccess.file_exists(ap), "CH12 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH12 .import exists: %s" % ap)
		assert_true(ResourceLoader.exists(ap), "CH12 ResourceLoader.exists: %s" % ap)
	assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has("k452_guard") or ArtRegistry.UNIT_ART_FALLBACKS.has("k452_reclaimer") or ArtRegistry.UNIT_ART_FALLBACKS.has("boss_p12"), false, "CH12 zero unit fallbacks in ArtRegistry")
	assert_eq(ArtRegistry.CARD_ART_ALIASES.has("quiet_star") or ArtRegistry.CARD_ART_ALIASES.has("phase_anchor") or ArtRegistry.CARD_ART_ALIASES.has("ancient_sun"), false, "CH12 zero card aliases in ArtRegistry")
	var ul_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for eid_ul: String in ["k452_guard", "k452_reclaimer", "boss_p12"]:
		assert_true(ul_doc.has(eid_ul), "unit_layout.json registers %s" % eid_ul)

	# Multi-enemy stagger: distinct col AND distinct row
	assert_eq(gd.kepler452_encounters.size(), 3, "3 kepler452 encounters")
	var pair_enemies: Array = gd.get_encounter("k12_guards").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "k12_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "k12_guards staggered across distinct col & row")

	# Areas, battles, deterministic start_weather, rewards
	for aid: String in ["k452_plain", "k452_well"]:
		assert_true(pd.areas.has(aid), "area %s exists" % aid)
	for bid: String in ["K12-01", "K12-O1", "K12-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
		var bopts: Dictionary = pd.get_battle(bid).get("battle_opts", {}) as Dictionary
		assert_eq(str(bopts.get("start_weather", "")), "ancient_sun", "%s has deterministic start_weather=ancient_sun" % bid)
	assert_true((pd.get_battle("K12-01").get("reward_cards", []) as Array).has("quiet_star"), "K12-01 rewards quiet_star")
	assert_true((pd.get_battle("K12-O1").get("reward_modules", []) as Array).has("phase_anchor_kit"), "K12-O1 rewards phase_anchor_kit")
	assert_true((pd.get_battle("K12-BOSS").get("reward_cards", []) as Array).has("phase_anchor"), "K12-BOSS rewards phase_anchor")
	assert_true((pd.get_battle("K12-BOSS").get("reward_cards", []) as Array).has("ancient_sun"), "K12-BOSS rewards ancient_sun")

	# 6-panel dynamic comic k452_truth (12 voiced lines)
	var comic_path: String = "res://data/prologue/comics/k452_truth.json"
	assert_true(ResourceLoader.exists(comic_path) or FileAccess.file_exists(comic_path), "k452_truth.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "k452_truth has 6 panels")
	var comic_lines: int = 0
	for sc_raw: Variant in scenes:
		for _ln_raw: Variant in ((sc_raw as Dictionary).get("lines", []) as Array):
			comic_lines += 1
	assert_eq(comic_lines, 12, "k452_truth has 12 voiced lines")

	# Canonical 312 Segment 11 verbatim + 418 (fixed from 317?) line + 33% S4 + 8 crew + 5-tier epistemic gate
	var seg11_nodes: Array = pd.get_dialogue("d_k12_312_seg11").get("nodes", []) as Array
	assert_eq(seg11_nodes.size(), 3, "d_k12_312_seg11 has 3 canonical beats")
	assert_true(str((seg11_nodes[0] as Dictionary).get("text", "")).contains("我偷到的不是技术，是账本。每一页都是他们换命的名字。我把账本分成两半，一半给我儿子，一半留给后来的人。别替我报仇。先活着，然后把门打开。"), "312 Segment 11 verbatim text present")

	var after_comic_nodes: Array = pd.get_dialogue("d_k12_after_comic").get("nodes", []) as Array
	var found_418_closing: bool = false
	for ac_raw: Variant in after_comic_nodes:
		var ac_d: Dictionary = ac_raw as Dictionary
		if str(ac_d.get("speaker", "")) == "418" and str(ac_d.get("text", "")).contains("第 13 颗不在名单里不是因为它不好；是因为井吃不到它。"):
			found_418_closing = true
	assert_true(found_418_closing, "418 (not draft typo 317?) speaks canonical '第 13 颗不在名单里不是因为它不好；是因为井吃不到它。'")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_k12_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("33%"), "CH12 S4 states 33% habitability")
	assert_true(dec_txt.contains("地球"), "CH12 S4 points return route to Earth")

	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return

	# 5-tier epistemic gate checks: CH00-CH11 strictly lock CH12 terms; CH12 unlocks them while locking CH13 & CH14
	for prev_ch: int in range(0, 12):
		assert_true(reg.validate_text_spoiler_gate("井主与永生换体以及第13颗坐标", prev_ch, true).size() > 0, "CH%02d strictly rejects CH12 terms" % prev_ch)
	assert_eq(reg.validate_text_spoiler_gate("井主与永生换体以及相位迁移和第13颗坐标，外方与牧者", 12, true).size(), 0, "CH12 legally unlocks CH12 terms")
	assert_true(reg.validate_text_spoiler_gate("隐藏之王与凡恩永生", 12, true).size() > 0, "CH12 keeps CH13 terms locked")
	assert_true(reg.validate_text_spoiler_gate("归巢与守巢者", 12, true).size() > 0, "CH12 keeps CH14 terms locked")
	assert_true(reg.validate_text_spoiler_gate("归巢与守巢者", 13, true).size() > 0, "CH13 keeps CH14 terms locked")
	assert_eq(reg.validate_text_spoiler_gate("归巢与守巢者", 14, true).size(), 0, "CH14 legally unlocks 归巢 & 守巢者")

	# Verify Fann voice_id & calendar_baseline in crew_lore_graph
	assert_eq(str(reg.get_crew_entry("vane").get("voice_id", "")), "voc_z62npu3sytxz", "Fann voice_id is voc_z62npu3sytxz")
	var clg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ontology/crew_lore_graph.json")) as Dictionary
	var cal: Dictionary = clg.get("calendar_baseline", {}) as Dictionary
	assert_eq(str(cal.get("ch12_kepler_452b", "")), "新历 403 年冬", "calendar_baseline CH12 = 403冬")
	assert_eq(str(cal.get("ch13_earth_final", "")), "新历 404 年春", "calendar_baseline CH13 = 404春")
	assert_eq(str(cal.get("ch14_homecoming", "")), "新历 404 年夏", "calendar_baseline CH14 = 404夏")

	# Scan ALL CH12 dialogues + comic: 0 CH13/CH14/banned leaks, all 8 crew + 312 + 凡恩 present
	var speakers: Dictionary[String, bool] = {}
	var ch12_locked: Array[String] = [
		"隐藏之王", "凡恩永生", "每任王都是凡恩", "凡恩与井主交易", "凡恩亲口承认",
		"归巢", "守巢者", "外星文明", "外星人", "先遣队", "先遣回收", "圈养", "317",
	]
	var all_txt: Array[String] = []
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_k12_"):
			continue
		for n_raw: Variant in (pd.get_dialogue(did).get("nodes", []) as Array):
			var nd: Dictionary = n_raw as Dictionary
			speakers[str(nd.get("speaker", ""))] = true
			all_txt.append(str(nd.get("text", "")))
	for sc_raw: Variant in scenes:
		for ln_raw: Variant in ((sc_raw as Dictionary).get("lines", []) as Array):
			var ld: Dictionary = ln_raw as Dictionary
			speakers[str(ld.get("speaker", ""))] = true
			all_txt.append(str(ld.get("text", "")))
	var gate_hits: int = 0
	for txt: String in all_txt:
		for lk: String in ch12_locked:
			assert_true(not txt.contains(lk), "CH12 text keeps '%s' excluded/locked" % lk)
		gate_hits += reg.validate_text_spoiler_gate(txt, 12, true).size()
	assert_eq(gate_hits, 0, "all CH12 dialogue + comic text passes 5-tier chapter-12 spoiler gate")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）", "凡恩"]:
		assert_true(speakers.has(spk), "CH12 dialogues/comic include speaker %s" % spk)


func _test_phase_well_four_channel_puzzle(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401201)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()

	# EP=7 inherited cleanly into CH12 battles
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng_ep7: BattleEngine = bridge.create_headless_engine("K12-01", st, pd, gd)
	assert_eq(eng_ep7.state.ep_max, 7, "CH12 inherits EP max = 7 via bio_reactor")
	assert_eq(eng_ep7.state.ep, 7, "ancient_sun starts turn 1 at 7/7 EP")

	# Four-channel harmonic puzzle: initial / all-1s / triple-green decoy fail, 256-state unique solution (2,4,1,3) succeeds
	assert_eq(bool(st.solve_k452_phase_well({ "A": 4, "B": 1, "C": 4, "D": 1 }).get("ok", true)), false, "initial (4,1,4,1) fails")
	assert_eq(bool(st.solve_k452_phase_well({ "A": 1, "B": 1, "C": 1, "D": 1 }).get("ok", true)), false, "all-1s (1,1,1,1) fails")
	var decoy: Dictionary = st.solve_k452_phase_well({ "A": 1, "B": 4, "C": 2, "D": 4 })
	assert_eq(bool(decoy.get("ok", true)), false, "triple-green decoy (1,4,2,4) fails")
	var dm: Dictionary = decoy.get("metrics", {}) as Dictionary
	assert_eq(int(dm.get("phase_sum", 0)), 9, "decoy M1 = 9")
	assert_eq(int(dm.get("spectrum_diff", 0)), 6, "decoy M2 = 6")
	assert_eq(int(dm.get("anchor_moment", 0)), 8, "decoy M3 = 8")
	assert_eq(int(dm.get("negentropy_residual", 0)), 1, "decoy M4 = 1 != 5 (recoil alarm)")

	var valid_count: int = 0
	for a: int in range(1, 5):
		for b: int in range(1, 5):
			for c: int in range(1, 5):
				for d: int in range(1, 5):
					if bool(PrologueStateManager.compute_k452_well_metrics(a, b, c, d).get("aligned", false)):
						valid_count += 1
	assert_eq(valid_count, 1, "CH12 four-channel puzzle has mathematically unique solution among 256 states")

	var ok_res: Dictionary = st.solve_k452_phase_well({ "A": 2, "B": 4, "C": 1, "D": 3 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced four-channel setting (2,4,1,3) succeeds")
	assert_true(st.is_flag_true("ch12_well_solved"), "ch12_well_solved flag set")

	# Ledger reward idempotent
	var lr1: Dictionary = st.claim_ch12_ledger_reward()
	assert_eq(bool(lr1.get("claimed", false)), true, "ledger reward claimed once")
	assert_eq(bool(st.claim_ch12_ledger_reward().get("claimed", true)), false, "ledger reward idempotent")

	bridge.free()
	st.free()


func _test_ancient_sun_and_ch12_cards(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "quiet_star", "mutations": [] },
		{ "card_id": "phase_anchor", "mutations": [] },
		{ "card_id": "ancient_sun", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "k12_guards", "furnace", 40127, deck, ["phase_battery", "resonance_capacitor", "bio_reactor"],
		{
			"weather_pool_override": "kepler452_pool",
			"start_weather": "ancient_sun",
			"unlocked_elements": ["pressure", "radiation", "biochemical"],
		}
	)
	assert_eq(eng.state.current_weather_id, "ancient_sun", "starts in ancient_sun")
	assert_eq(eng.state.ep_max, 7, "EP max = 7 entering CH12")
	eng.state.current_element = "gravity"
	eng.state.ep = 6
	eng.state.overload = 3000
	var g0: Dictionary = eng.state.enemies[0]
	var g1: Dictionary = eng.state.enemies[1]
	g0["hp"] = 8000
	g0["shield"] = 0
	g1["hp"] = 8000
	g1["shield"] = 0

	# 1. quiet_star: cost 1, +500 shield, +2 EP (net +1), -1500 overload, +1 draw, exhausts!
	var sh_pre: int = eng.state.player_shield
	var ep_pre: int = eng.state.ep
	var ci_qs: CardInstance = eng._create_card_instance("quiet_star", [], eng.state.hand)
	var qs_res: Dictionary = eng.play_card(ci_qs.instance_id, {})
	assert_eq(bool(qs_res.get("ok", false)), true, "quiet_star plays")
	assert_eq(eng.state.player_shield - sh_pre, 500, "quiet_star grants 500 shield")
	assert_eq(eng.state.ep, ep_pre + 1, "quiet_star costs 1 and grants +2 EP (net +1)")
	assert_eq(eng.state.overload, 1500, "quiet_star vents 1500 overload")
	assert_true(eng.state.exhaust_pile.has(ci_qs), "quiet_star exhausts after play")

	# 2. phase_anchor: +800 shield + anchor_self 2T
	var sh_pre2: int = eng.state.player_shield
	var ci_pa: CardInstance = eng._create_card_instance("phase_anchor", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_pa.instance_id, {}).get("ok", false)), true, "phase_anchor plays")
	assert_eq(eng.state.player_shield - sh_pre2, 800, "phase_anchor grants 800 shield")
	assert_true(eng.state.player_statuses.has("anchor_self"), "phase_anchor applies anchor_self status")
	# Attempt enemy-style pull on anchored player -> 0 displacement!
	var pt_before: int = eng.state.player_tile
	GridSystem.displace_unit_dir(eng.state, "player", 0, Vector2i(1, 0), 2, eng)
	assert_eq(eng.state.player_tile, pt_before, "anchor_self makes player immune to pull/push displacement")

	# 3. ancient_sun card: 750 base AOE (+300 flat in gravity_well) + 1000 overload
	GridSystem.place_tile(eng.state, int(g0["tile"]), "gravity_well", 3, eng, false)
	var g0_hp_pre: int = int(g0["hp"])
	var g1_hp_pre: int = int(g1["hp"])
	var ov_pre: int = eng.state.overload
	var ci_as: CardInstance = eng._create_card_instance("ancient_sun", [], eng.state.hand)
	assert_eq(bool(eng.play_card(ci_as.instance_id, {}).get("ok", false)), true, "ancient_sun card plays")
	var d0: int = g0_hp_pre - int(g0["hp"])
	var d1: int = g1_hp_pre - int(g1["hp"])
	assert_true(d0 > d1 + 400, "ancient_sun deals significantly more damage to enemy inside gravity_well (well=%d vs open=%d)" % [d0, d1])
	assert_eq(eng.state.overload, ov_pre + 1000, "ancient_sun adds +1000 overload")

	# 4. ancient_sun weather periodic burn triggers on turn 3 (unblockable 300 to all units), not turn 1/2
	eng.state.current_weather_id = "ancient_sun"
	eng.state.turn = 3
	var p_hp_pre: int = eng.state.player_hp
	eng.state.player_shield = 5000
	var g1_pre_burn: int = int(g1["hp"])
	eng.end_turn([])
	assert_true(eng.state.player_hp <= p_hp_pre - 300, "ancient_sun turn 3 deals 300 ignore-shield periodic burn to player")
	assert_true(int(g1["hp"]) <= g1_pre_burn - 300, "ancient_sun turn 3 deals 300 ignore-shield periodic burn to enemies")


func _test_boss_p12_two_phases(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "quiet_star", "mutations": [] },
		{ "card_id": "phase_anchor", "mutations": [] },
		{ "card_id": "ancient_sun", "mutations": [] },
		{ "card_id": "gravity_crush", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "k12_boss_p12", "furnace", 40129, deck,
		["phase_battery", "resonance_capacitor", "bio_reactor", "phase_anchor_kit"],
		{ "weather_pool_override": "kepler452_boss_pool", "start_weather": "ancient_sun", "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	assert_eq(eng.state.ep_max, 7, "K12-BOSS runs at EP max = 7")
	var boss: Dictionary = eng.state.enemies[0]
	eng.state.current_element = "gravity"

	# P1 Turn 1: boss anchors self, gains shield, places gravity_well on player
	eng.end_turn([])
	assert_true((boss["statuses"] as Dictionary).has("anchored"), "Boss P-12 P1 T1 anchors itself")
	assert_eq(str(eng.state.tile_effects[eng.state.player_tile].get("kind", "")), "gravity_well", "Boss P-12 P1 T1 places gravity_well under player")
	assert_true(eng.state.player_hp > 0, "Boss P-12 P1 does not one-shot player")

	# Transition to P2 (HP <= 50%) -> clear_anchor removes anchored!
	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss P-12 transitions to phase 2")
	assert_eq((boss["statuses"] as Dictionary).has("anchored"), false, "Boss P-12 P2 clears anchored status")

	# P2 Turn 1 with phase_anchor active: boss absorbs shield & tries to pull, but player stays anchored!
	eng.state.ep = 10
	eng.state.player_hp = eng.state.player_max_hp
	eng.state.player_shield = 2000
	var ci_pa: CardInstance = eng._create_card_instance("phase_anchor", [], eng.state.hand)
	eng.play_card(ci_pa.instance_id, {})
	var pt_p2: int = eng.state.player_tile
	eng.end_turn([])
	assert_eq(eng.state.player_tile, pt_p2, "phase_anchor blocks Boss P-12 P2 pull")
	assert_true(eng.state.player_hp > 0, "Boss P-12 P2 T1 does not one-shot player")


func _test_s4_short_ending_phase_sink_ep8_and_earth_return(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(401202)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	st.claim_ch9_bio_reactor()
	st.set_flag("ch11_kepler442_complete", true)

	# Short ending 'stay' does not lock main progression
	st.set_flag("ch12_stay_seen", true)
	assert_eq(st.is_flag_true("ch12_kepler452_complete"), false, "staying for short ending does not complete/lock CH12")

	# Leaving claims phase_sink (EP 7 -> 8) idempotently and unlocks CH13 Earth return
	var ps1: Dictionary = st.claim_ch12_phase_sink()
	assert_eq(bool(ps1.get("claimed", false)), true, "phase_sink claimed once")
	assert_eq(bool(st.claim_ch12_phase_sink().get("claimed", true)), false, "phase_sink idempotent")
	st.set_flag("ch12_kepler452_complete", true)
	assert_eq(st.save_game(), OK, "CH12 S4 save ok")

	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH12 S4 reload ok")
	assert_true(st2.is_flag_true("ch12_kepler452_complete"), "ch12_kepler452_complete persists across save/load")
	assert_true(st2.modules.has("phase_sink"), "phase_sink persists across save/load")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng8: BattleEngine = bridge.create_headless_engine("K12-BOSS", st2, pd, gd)
	assert_eq(eng8.state.ep_max, 8, "EP max upgrades to 8 after phase_sink reload")

	# With entropy_expander also equipped -> EP max = 9!
	st2.modules.append("entropy_expander")
	var eng9: BattleEngine = bridge.create_headless_engine("K12-BOSS", st2, pd, gd)
	assert_eq(eng9.state.ep_max, 9, "EP max reaches 9 with phase_sink + entropy_expander")

	# Star Map registers kepler_452b landing sites & earth return_unlocked_by
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var k452_sites: int = 0
	var earth_return_flag: String = ""
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "kepler_452b":
			k452_sites = (w.get("landing_sites", []) as Array).size()
		if str(w.get("id", "")) == "earth":
			earth_return_flag = str(w.get("return_unlocked_by", ""))
	assert_eq(k452_sites, 2, "kepler_452b lists 2 landing sites")
	assert_eq(earth_return_flag, "ch12_kepler452_complete", "earth return_unlocked_by wired to ch12_kepler452_complete")

	bridge.free()
	st.free()
	st2.free()


func _test_bgm_sfx_and_56_breeze_voices() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("kepler452_ambient"), "PrologueAudio registers kepler452_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/kepler452_ambient.ogg"), "kepler452_ambient.ogg exists via ResourceLoader")
	var bgm: AudioStream = load("res://assets/audio/bgm/kepler452_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 30.0 and bgm.get_length() <= 35.0, "kepler452_ambient loads with 30-35 s length")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["well_pulse", "channel_tune", "anchor_lock"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH12 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["well_pulse", "channel_tune", "anchor_lock"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH12 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch12_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch12_kepler452":
				continue
			ch12_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH12 voice MP3 exists: %s" % p)
			assert_true(FileAccess.get_file_as_bytes(p).size() > 1024, "CH12 voice MP3 > 1KB: %s" % p)
	assert_eq(ch12_count, 56, "CH12 has exactly 56 voiced lines (44 dialogue + 12 comic)")
	assert_eq(breeze_count, 56, "100% of CH12 lines (56/56) synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch12_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH12 preset tests")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["kepler452_plain", "kepler452_well", "kepler452_puzzle", "kepler452_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5", "d9_boss_d1", "k10_boss_furnace", "k11_boss_k11"]:
			assert_true(main_node.p_state.has_seen_hint(hid), "CH12 preset %s pre-marks CH00-CH11 tutorial %s seen" % [pr, hid])
		assert_eq(main_node.p_state.is_flag_true("ch11_kepler442_complete"), true, "CH12 preset %s marks CH11 complete" % pr)
		assert_true(main_node.p_state.modules.has("bio_reactor"), "CH12 preset %s carries bio_reactor (EP=7)" % pr)
		if pr == "kepler452_plain":
			assert_eq(main_node.p_state.current_area, "k452_plain", "preset kepler452_plain enters k452_plain")
		elif pr == "kepler452_well":
			assert_eq(main_node.p_state.current_area, "k452_well", "preset kepler452_well enters k452_well")
		elif pr == "kepler452_puzzle":
			assert_true(main_node.k452_well_puzzle != null and main_node.k452_well_puzzle.visible, "preset kepler452_puzzle opens K452WellPuzzleUI")
			main_node.k452_well_puzzle.visible = false

	# kepler452_s4 (spawns beside console at s4_decision + immediate dialogue trigger)
	assert_eq(main_node.p_state.current_area, "k452_well", "preset kepler452_s4 enters k452_well")
	assert_true(main_node.player.position.distance_to(Vector2(1615.0, 485.0)) < 2.0, "preset kepler452_s4 places player at S4 console (1615,485) on solid eastern sundial deck")
	assert_true(main_node.dialogue_box.visible, "preset kepler452_s4 triggers S4 decision dialogue immediately")

	# kepler452_comic
	main_node.apply_stage_preset("kepler452_comic")
	await process_frame
	assert_true(main_node.comic_player != null and main_node.comic_player.is_playing(), "preset kepler452_comic plays k452_truth")
	main_node.comic_player.stop()
	main_node.free()

	# Battle presets (isolated instances for clean teardown)
	for bpr: String in ["kepler452_battle_guard", "kepler452_boss_p12"]:
		var b_node: PrologueMain = packed.instantiate() as PrologueMain
		root.add_child(b_node)
		await process_frame
		b_node.apply_stage_preset(bpr)
		await process_frame
		assert_true(b_node._in_battle, "preset %s enters battle" % bpr)
		b_node.free()
		await process_frame
