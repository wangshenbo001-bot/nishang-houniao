extends SceneTree

## 第九章 · K2-18b《深蓝》全链路回归测试（test_prologue_ch09_k218b.gd）
## 覆盖：
## 1) 第七元素 biochemical 正式解封（PrologueBattleBridge + 4+3 元素栏 7 号位 + elem_biochemical.png）与完整 8 张生化卡
## 2) 生化对机械 -25% 引擎钩子 + 非机械有机敌（k218b_biomass / boss_d1 is_mechanical=false）+ blight_mat 菌毯 + no_ground 浮台规则（生化豁免）
## 3) 三培养槽 4 档耦合解谜（唯一真解 (4,1,3)、初始 (1,3,1)/全 1 档/双绿伪解 (3,4,2) 均失败 + Reset + 存档恢复）
## 4) D-1 两阶段 Boss（P1 自愈+菌毯，P2 吸盾 50% 上限 1500 + 孢子震荡）、多敌错列错行（d9_divers 异列异行）、bio_loop 与 bio_reactor EP 6->7 跨存档继承
## 5) 硬科幻与人设校验（1.27 g / CH4/CO2/DMS / 零大陆 / 417 右臂修正常数 / 副标《深蓝》/ 6 格动态漫《深蓝裂隙》/ 8 船员弧光 / 0 CH11-CH13 泄密）
## 6) S4 结算（宜居度 12%、解锁 kepler_186f）+ 无缝 k218b_ambient.ogg / SFX / 48 条真 BreezeBlue 配音 + 7 QA 预设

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

	_test_ch09_data_and_canon(gd, pd)
	_test_biovat_puzzle_and_bio_unlock(gd, pd)
	_test_biochemical_cards_and_mechanical_hook(gd)
	_test_deep_sea_and_no_ground_rule(gd)
	_test_boss_d1_two_phases(gd)
	_test_s4_starmap_and_bio_reactor_ep7(gd, pd)
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch09_stage_presets()


func _test_ch09_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	# Existing elem_biochemical.png & k2_18b.png reused directly via ResourceLoader + key 7 of 4+3 bar
	assert_true(ResourceLoader.exists("res://assets/icons/elem_biochemical.png"), "elem_biochemical.png loadable via ResourceLoader")
	assert_true(ArtRegistry.get_element_icon("biochemical") != null, "ArtRegistry resolves elem_biochemical icon")
	assert_true(ResourceLoader.exists("res://assets/prologue/star/k2_18b.png"), "k2_18b.png sphere loadable via ResourceLoader")
	var esc: ElementShiftConsole = ElementShiftConsole.new()
	esc.setup_order(gd.element_order)
	assert_true(esc.is_compact(), "ElementShiftConsole uses 4+3 compact layout for 7 elements")
	assert_eq(esc.get_keycap("biochemical"), "7", "biochemical mapped to key 7 on 4+3 bar")
	esc.free()

	# Zero-fallback hardening: ALL 21 CH09 real art files exist + .import + ResourceLoader.exists + 0 CH09 aliases/fallbacks
	for ch09_u: String in ["k218b_diver", "k218b_biomass", "boss_d1"]:
		assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has(ch09_u), false, "CH09 enemy %s has zero fallback in UNIT_ART_FALLBACKS" % ch09_u)
	var ch09_art_files: Array[String] = [
		"res://assets/prologue/map/k218b_sea/background.png",
		"res://assets/prologue/map/k218b_lab/background.png",
		"res://assets/art/backgrounds/bg_k218b_lab_2d.png",
		"res://assets/art/units/k218b_diver.png",
		"res://assets/art/units/k218b_biomass.png",
		"res://assets/art/units/boss_d1.png",
		"res://assets/art/cards/bite.jpg",
		"res://assets/art/cards/corrode.jpg",
		"res://assets/art/cards/spore_cloud.jpg",
		"res://assets/art/cards/regrow.jpg",
		"res://assets/art/cards/parasite.jpg",
		"res://assets/art/cards/blight.jpg",
		"res://assets/art/cards/bio_armor.jpg",
		"res://assets/art/cards/spore_burst.jpg",
		"res://assets/prologue/comic/k218b_split/panel_01.png",
		"res://assets/prologue/comic/k218b_split/panel_02.png",
		"res://assets/prologue/comic/k218b_split/panel_03.png",
		"res://assets/prologue/comic/k218b_split/panel_04.png",
		"res://assets/prologue/comic/k218b_split/panel_05.png",
		"res://assets/prologue/comic/k218b_split/panel_06.png",
		"res://assets/prologue/star/kepler_186f.png",
	]
	for ap: String in ch09_art_files:
		assert_true(FileAccess.file_exists(ap), "CH09 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH09 art .import exists: %s" % ap)
		assert_true(ResourceLoader.exists(ap), "CH09 art ResourceLoader.exists: %s" % ap)

	# All 3 CH09 units registered in unit_layout.json + commercial Boss scale + accurate mech/organic shader profiles
	var ul_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for uid: String in ["k218b_diver", "k218b_biomass", "boss_d1"]:
		assert_true(ul_doc.has(uid), "unit_layout.json registers %s" % uid)
		assert_true(BattleStage.UNIT_HEIGHT_SCALE.has(uid), "BattleStage.UNIT_HEIGHT_SCALE registers %s" % uid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", uid)
		assert_true(utex != null and utex.resource_path.ends_with("/%s.png" % uid), "%s loads real texture with zero fallback" % uid)
		var tok_chk: UnitToken = UnitToken.new()
		tok_chk.entity_kind = "enemy"
		tok_chk.unit_def_id = uid
		var expected_prof: int = 2 if uid == "k218b_diver" else 5
		assert_eq(tok_chk._profile_for_unit(), expected_prof, "%s shader profile == %d" % [uid, expected_prof])
		tok_chk.free()
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE["boss_d1"]) >= 1.25 and float(BattleStage.UNIT_HEIGHT_SCALE["boss_d1"]) <= 1.30, "boss_d1 commercial scale in 1.25..1.30")

	# All 8 biochemical cards (real jpgs, zero aliases)
	var bio_cards: Array[String] = ["bite", "corrode", "blight", "spore_burst", "spore_cloud", "regrow", "parasite", "bio_armor"]
	for cid: String in bio_cards:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH09 biochemical card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "biochemical", "card %s element is biochemical" % cid)
		assert_eq(ArtRegistry.CARD_ART_ALIASES.has(cid), false, "card %s has no temporary alias" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path.ends_with("/%s.jpg" % cid), "card %s resolves real art with zero fallback" % cid)
		for op_raw: Variant in (cdef.get("ops", []) as Array):
			var od: Dictionary = op_raw as Dictionary
			var opn: String = str(od.get("op", ""))
			if opn == "damage" or opn == "shield" or opn == "heal":
				assert_eq(int(od.get("value", 0)) % 50, 0, "card %s %s multiple of 50" % [cid, opn])
	assert_eq(bool(gd.get_card("regrow").get("exhaust", false)), true, "regrow (heal op) strictly sets exhaust=true")

	# Element trait mechanical_pct = 75
	var bio_tr: Dictionary = gd.get_element("biochemical").get("trait", {}) as Dictionary
	assert_eq(int(bio_tr.get("mechanical_pct", 0)), 75, "biochemical trait mechanical_pct == 75")

	# blight_mat tile + deep_sea / hyper_deep_sea weathers + pools
	assert_true(gd.tiles.has("blight_mat"), "blight_mat tile registered")
	assert_true(gd.weathers.has("deep_sea"), "deep_sea weather exists")
	assert_true(gd.overclocks.has("hyper_deep_sea"), "hyper_deep_sea overclock exists")
	var ds: Dictionary = gd.get_weather("deep_sea")
	assert_eq(int((ds.get("element_mult_pct", {}) as Dictionary).get("biochemical", 0)), 200, "deep_sea biochemical x200")
	assert_eq(int((ds.get("element_mult_pct", {}) as Dictionary).get("pressure", 0)), 120, "deep_sea pressure x120")
	assert_eq(int(ds.get("bonus_draw", 0)), 1, "deep_sea +1 draw")
	assert_eq(int(ds.get("displacement_penalty", 0)), 1, "deep_sea displacement_penalty = 1")
	assert_true(gd.zone_pools.has("k218b_pool"), "k218b_pool exists")
	assert_true(gd.zone_pools.has("k218b_boss_pool"), "k218b_boss_pool exists")

	# Enemies: mechanical diver vs organic biomass & organic-hybrid boss_d1
	assert_eq(bool(gd.get_enemy("k218b_diver").get("is_mechanical", false)), true, "k218b_diver is_mechanical=true")
	assert_eq(bool(gd.get_enemy("k218b_biomass").get("is_mechanical", true)), false, "k218b_biomass is_mechanical=false")
	assert_eq(bool(gd.get_enemy("boss_d1").get("is_mechanical", true)), false, "boss_d1 is_mechanical=false")
	var boss_def: Dictionary = gd.get_enemy("boss_d1")
	assert_eq(int(boss_def.get("hp", 0)), 29000, "boss_d1 HP 29000")
	assert_eq(int(boss_def.get("shield", 0)), 3000, "boss_d1 shield 3000")
	assert_eq(str(boss_def.get("weak", "")), "biochemical", "boss_d1 weak biochemical")
	assert_eq(str(boss_def.get("resist", "")), "thermal", "boss_d1 resist thermal")
	assert_eq(int(boss_def.get("size_tiles", 0)), 2, "boss_d1 is a 2-tile boss")
	assert_true(BattleStage.BG_GRID.has("bg_k218b_lab_2d"), "BattleStage.BG_GRID registers bg_k218b_lab_2d")

	# Multi-enemy stagger: distinct col AND distinct row
	assert_eq(gd.k218b_encounters.size(), 3, "3 k218b encounters")
	var pair_enemies: Array = gd.get_encounter("d9_divers").get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "d9_divers has 2 divers")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "d9_divers staggered across distinct col & row")

	# Areas, battles, deterministic start_weather, no_ground
	for aid: String in ["k218b_sea", "k218b_lab"]:
		assert_true(pd.areas.has(aid), "area %s exists" % aid)
	for bid: String in ["D9-01", "D9-O1", "D9-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
		var bopts: Dictionary = pd.get_battle(bid).get("battle_opts", {}) as Dictionary
		assert_eq(str(bopts.get("start_weather", "")), "deep_sea", "%s has deterministic start_weather=deep_sea" % bid)
		assert_eq(bool(bopts.get("no_ground", false)), true, "%s enables no_ground floating-ring rule" % bid)
	assert_true((pd.get_battle("D9-01").get("reward_cards", []) as Array).has("spore_cloud"), "D9-01 rewards spore_cloud")
	assert_true((pd.get_battle("D9-01").get("reward_cards", []) as Array).has("regrow"), "D9-01 rewards regrow")
	assert_true((pd.get_battle("D9-O1").get("reward_cards", []) as Array).has("parasite"), "D9-O1 rewards parasite")
	assert_true((pd.get_battle("D9-O1").get("reward_modules", []) as Array).has("bio_loop"), "D9-O1 rewards bio_loop")
	assert_true((pd.get_battle("D9-BOSS").get("reward_cards", []) as Array).has("bio_armor"), "D9-BOSS rewards bio_armor")

	# 6-panel dynamic comic k218b_split (8 voiced lines)
	var comic_path: String = "res://data/prologue/comics/k218b_split.json"
	assert_true(ResourceLoader.exists(comic_path), "k218b_split.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "k218b_split has 6 panels")
	var comic_lines: int = 0
	for sc_raw: Variant in scenes:
		var sc_d: Dictionary = sc_raw as Dictionary
		assert_eq(sc_d.has("bg_fallback"), false, "k218b_split scene has zero bg_fallback")
		for _ln_raw: Variant in (sc_d.get("lines", []) as Array):
			comic_lines += 1
	assert_eq(comic_lines, 8, "k218b_split has 8 voiced lines")

	# Canonical 312 Segment 8 + right-arm fix (zero left-arm typo) + 12% S4 + 8 crew + 0 CH11-CH13 leaks
	var seg8_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_k9_312_seg8").get("nodes", []) as Array):
		seg8_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(seg8_txt.contains("凡恩按名单做事。他觉得名单是公平的。可名单是他写的。"), "312 Segment 8 verbatim line present")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_k9_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("12%"), "CH09 S4 states 12% habitability")
	assert_true(dec_txt.contains("Kepler-186f"), "CH09 S4 points next route to Kepler-186f")

	var reg_res: Dictionary = OntologyRegistry.load_all("res://data/ontology")
	assert_true(bool(reg_res.get("ok", false)), "OntologyRegistry loads")
	var reg: OntologyRegistry = reg_res.get("registry") as OntologyRegistry
	if reg == null:
		return
	var speakers: Dictionary[String, bool] = {}
	var ch09_locked: Array[String] = [
		"井", "归巢", "相位井", "那口井", "井主", "永生换体", "换体", "第13颗坐标", "第十三颗坐标", "守巢者", "隐藏之王", "牧者", "外方", "保留地", "左臂",
	]
	var all_txt: Array[String] = []
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_k9_"):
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
		for lk: String in ch09_locked:
			assert_true(not txt.contains(lk), "CH09 text keeps '%s' locked / zero left-arm typo" % lk)
		gate_hits += reg.validate_text_spoiler_gate(txt, 9, true).size()
	assert_eq(gate_hits, 0, "all CH09 dialogue + comic text passes chapter-9 epistemic spoiler gate")
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(speakers.has(spk), "CH09 dialogues include speaker %s" % spk)


func _test_biovat_puzzle_and_bio_unlock(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400901)
	st.claim_ch2_pressure_unlock()
	st.claim_ch3_radiation_unlock()
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()

	# Before puzzle: biochemical is locked in PrologueBattleBridge
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng_pre: BattleEngine = bridge.create_headless_engine("D9-01", st, pd, gd)
	assert_true(eng_pre.state.locked_elements.has("biochemical"), "biochemical locked before three-biovat puzzle")
	assert_eq(eng_pre.state.ep_max, 6, "CH09 starts at EP max = 6")

	# Puzzle anti-triviality & uniqueness
	assert_eq(bool(st.solve_k218b_biovats({ "V1": 1, "V2": 3, "V3": 1 }).get("ok", true)), false, "initial (1,3,1) fails")
	assert_eq(bool(st.solve_k218b_biovats({ "V1": 1, "V2": 1, "V3": 1 }).get("ok", true)), false, "all-1s (1,1,1) fails")
	var decoy: Dictionary = st.solve_k218b_biovats({ "V1": 3, "V2": 4, "V3": 2 })
	assert_eq(bool(decoy.get("ok", true)), false, "decoy (3,4,2) fails despite matching B1 and B2")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("biomass", 0)), 12, "decoy (3,4,2) biomass = 12")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("redox", 0)), 11, "decoy (3,4,2) redox = 11")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("osmotic", 0)), 1, "decoy (3,4,2) osmotic = 1 (turbid alarm)")

	var valid_count: int = 0
	for v1: int in range(1, 5):
		for v2: int in range(1, 5):
			for v3: int in range(1, 5):
				if bool(PrologueStateManager.compute_k218b_biovat_metrics(v1, v2, v3).get("aligned", false)):
					valid_count += 1
	assert_eq(valid_count, 1, "CH09 three-biovat puzzle has unique solution among 64 states")

	# Solve -> unlocks biochemical + grants 4 core cards
	var ok_res: Dictionary = st.solve_k218b_biovats({ "V1": 4, "V2": 1, "V3": 3 })
	assert_eq(bool(ok_res.get("ok", false)), true, "deduced biovat mix (4,1,3) succeeds")
	assert_true(st.is_flag_true("ch9_biovats_solved"), "ch9_biovats_solved flag set")
	assert_true(st.is_flag_true("ch9_biochemical_unlocked"), "ch9_biochemical_unlocked flag set")
	var deck_ids: Array[String] = []
	for c_raw: Variant in st.get_deck_copy():
		deck_ids.append(str((c_raw as Dictionary).get("card_id", "")))
	for core_c: String in ["bite", "corrode", "blight", "spore_burst"]:
		assert_true(deck_ids.has(core_c), "biochemical unlock grants core card: %s" % core_c)

	# After puzzle: PrologueBattleBridge unlocks 7th element biochemical!
	var eng_post: BattleEngine = bridge.create_headless_engine("D9-BOSS", st, pd, gd)
	assert_eq(eng_post.state.locked_elements.has("biochemical"), false, "biochemical unlocked in battle after puzzle")
	assert_eq(bool(eng_post.shift_element("biochemical").get("ok", false)), true, "can shift into 7th element biochemical")
	assert_eq(eng_post.state.active_phase_bonus, "proliferate", "biochemical shift arms proliferate")

	# Split comms reward idempotent
	var sc1: Dictionary = st.claim_ch9_split_comms_reward()
	assert_eq(bool(sc1.get("claimed", false)), true, "split comms reward claimed once")
	assert_eq(bool(st.claim_ch9_split_comms_reward().get("claimed", true)), false, "split comms reward idempotent")

	bridge.free()
	st.free()


func _make_engine(gd: GameData, enc_id: String, deck: Array, mods: Array[String], weather: String, no_ground: bool = true) -> BattleEngine:
	return BattleEngine.create_battle(
		gd, enc_id, "furnace", 40097, deck, mods,
		{
			"weather_pool_override": "k218b_pool",
			"start_weather": weather,
			"no_ground": no_ground,
			"unlocked_elements": ["pressure", "radiation", "biochemical"],
		}
	)


func _test_biochemical_cards_and_mechanical_hook(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "bite", "mutations": [] },
		{ "card_id": "corrode", "mutations": [] },
		{ "card_id": "blight", "mutations": [] },
		{ "card_id": "spore_burst", "mutations": [] },
		{ "card_id": "spore_cloud", "mutations": [] },
		{ "card_id": "regrow", "mutations": [] },
		{ "card_id": "parasite", "mutations": [] },
		{ "card_id": "bio_armor", "mutations": [] },
	]
	# 1. Biochemical -25% vs mechanical enemy (k218b_diver, neutral to bio) vs full damage vs organic (k218b_biomass)
	var mech_eng: BattleEngine = _make_engine(gd, "d9_divers", deck, [], "calm", false)
	var diver: Dictionary = mech_eng.state.enemies[0]
	assert_true(mech_eng.state.enemy_is_mechanical(diver), "k218b_diver detected as mechanical")
	var dmg_vs_mech: int = mech_eng.compute_damage(diver, 400, "element", "biochemical", 100, 100, 100)
	assert_eq(dmg_vs_mech, 300, "biochemical deals -25% vs mechanical (400 -> 300)")

	var org_eng: BattleEngine = _make_engine(gd, "d9_biomass", deck, ["bio_loop"], "calm", false)
	var bio: Dictionary = org_eng.state.enemies[0]
	assert_eq(org_eng.state.enemy_is_mechanical(bio), false, "k218b_biomass detected as non-mechanical organic")
	bio["shield"] = 0
	bio["hp"] = 5000
	org_eng.state.current_element = "biochemical"
	org_eng.state.ep = 10
	org_eng.state.player_hp = 5000

	# 2. bite: 400 x1.5 (weak bio) = 600, lifesteal 50% + bio_loop 15% = 65% -> +390 HP
	var ci_bite: CardInstance = org_eng._create_card_instance("bite", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_bite.instance_id, { "enemy_uid": int(bio["uid"]) }).get("ok", false)), true, "bite plays")
	assert_eq(int(bio["hp"]), 4400, "bite deals 600 to bio-weak organic target")
	assert_eq(org_eng.state.player_hp, 5390, "bite + bio_loop heals 65% of 600 = 390")

	# 3. corrode: 250 x1.5 = 375 + applies vulnerable 2T
	var ci_cor: CardInstance = org_eng._create_card_instance("corrode", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_cor.instance_id, { "enemy_uid": int(bio["uid"]) }).get("ok", false)), true, "corrode plays")
	assert_true((bio["statuses"] as Dictionary).has("vulnerable"), "corrode applies vulnerable")

	# 4. spore_burst: AOE 600 +50% vs vulnerable (600*1.5 weak * 1.5 cond * 1.2 vuln = 1620)
	var hp_pre_sb: int = int(bio["hp"])
	var ci_sb: CardInstance = org_eng._create_card_instance("spore_burst", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_sb.instance_id, {}).get("ok", false)), true, "spore_burst plays")
	assert_true(hp_pre_sb - int(bio["hp"]) >= 1500, "spore_burst gains +50%% vs vulnerable (%d)" % (hp_pre_sb - int(bio["hp"])))

	# 5. parasite: 500 dmg, lifesteal 30% + 15% bio_loop + 15% bonus_if_vulnerable = 60%
	org_eng.state.player_hp = 5000
	var hp_pre_par: int = int(bio["hp"])
	var ci_par: CardInstance = org_eng._create_card_instance("parasite", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_par.instance_id, { "enemy_uid": int(bio["uid"]) }).get("ok", false)), true, "parasite plays")
	var par_dealt: int = hp_pre_par - int(bio["hp"])
	assert_eq(org_eng.state.player_hp, 5000 + int(floor(float(par_dealt * 60) / 100.0)), "parasite + bio_loop + vulnerable bonus heals 60%")

	# 6. blight: places blight_mat on tile & lr; player EOT +200 shield; enemy takes +15%
	var ci_bl: CardInstance = org_eng._create_card_instance("blight", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_bl.instance_id, { "tile": 7 }).get("ok", false)), true, "blight plays on player tile 7")
	assert_eq(str(org_eng.state.tile_effects[7].get("kind", "")), "blight_mat", "blight_mat placed on tile 7")
	assert_eq(str(org_eng.state.tile_effects[6].get("kind", "")), "blight_mat", "blight_mat placed on left neighbor 6")
	assert_eq(str(org_eng.state.tile_effects[8].get("kind", "")), "blight_mat", "blight_mat placed on right neighbor 8")
	var dmg_no_mat: int = int(bio["hp"])
	org_eng.deal_direct_damage_to_enemy(int(bio["uid"]), 200, true, "test_no_mat")
	var loss_no_mat: int = dmg_no_mat - int(bio["hp"])
	GridSystem.place_tile(org_eng.state, int(bio["tile"]), "blight_mat", 2, org_eng, true)
	var dmg_on_mat: int = int(bio["hp"])
	org_eng.deal_direct_damage_to_enemy(int(bio["uid"]), 200, true, "test_on_mat")
	var loss_on_mat: int = dmg_on_mat - int(bio["hp"])
	assert_true(loss_on_mat > loss_no_mat, "blight_mat increases enemy damage taken by +15%% (%d > %d)" % [loss_on_mat, loss_no_mat])

	# 7. spore_cloud (AOE + draw 1), regrow (heal 500 + shield 300 + draw 1 + exhaust), bio_armor (shield 900 + next_turn_draw)
	org_eng.state.ep = 10
	org_eng.state.player_hp = 6000
	org_eng.state.player_shield = 0
	var ci_reg: CardInstance = org_eng._create_card_instance("regrow", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_reg.instance_id, {}).get("ok", false)), true, "regrow plays")
	assert_eq(org_eng.state.player_hp, 6500, "regrow heals 500 HP")
	assert_eq(org_eng.state.player_shield, 300, "regrow grants 300 shield")
	assert_true(org_eng.state.exhaust_pile.has(ci_reg), "regrow exhausts after play")

	var ci_ba: CardInstance = org_eng._create_card_instance("bio_armor", [], org_eng.state.hand)
	assert_eq(bool(org_eng.play_card(ci_ba.instance_id, {}).get("ok", false)), true, "bio_armor plays")
	assert_eq(org_eng.state.player_shield, 1200, "bio_armor adds 900 shield")
	assert_true(org_eng.state.player_statuses.has("next_turn_draw"), "bio_armor arms next_turn_draw")
	# End turn while standing on blight_mat -> +200 shield & next turn draws +1 extra card
	var sh_pre_eot: int = org_eng.state.player_shield
	while not org_eng.state.hand.is_empty():
		org_eng.state.discard_pile.append(org_eng.state.hand.pop_back() as CardInstance)
	org_eng.state.weather_queue[0] = "calm" # calm gives +1 draw (base 3 + 1 calm + 1 next_turn_draw = 5)
	org_eng.end_turn([])
	assert_eq(org_eng.state.hand.size(), 5, "bio_armor next_turn_draw adds +1 card next turn (3+1 calm+1 bio_armor=5)")
	assert_true(org_eng.state.logs.has("BLIGHT_MAT_PLAYER_SHIELD +200"), "standing on blight_mat grants +200 shield at EOT (was %d)" % sh_pre_eot)


func _test_deep_sea_and_no_ground_rule(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "rocket_punch", "mutations": [] },
		{ "card_id": "phase_blink", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = _make_engine(gd, "d9_biomass", deck, [], "deep_sea", true)
	assert_eq(eng.state.current_weather_id, "deep_sea", "starts in deep_sea")
	assert_eq(eng.state.no_ground, true, "no_ground enabled")
	assert_eq(eng.state.hand.size(), 6, "deep_sea draws +1 card on turn 1 (5+1=6)")
	assert_eq(eng.get_displacement_penalty("kinetic"), 1, "kinetic suffers -1 displacement penalty on floating ring")
	assert_eq(eng.get_displacement_penalty("biochemical"), 0, "biochemical exempt from no_ground displacement penalty")
	# Non-biochemical 2-tile push (rocket_punch) reduced by 1 to 1 tile (9 -> 10 instead of 11)
	var bio: Dictionary = eng.state.enemies[0]
	bio["tile"] = 9
	var rp: CardInstance = eng._create_card_instance("rocket_punch", [], eng.state.hand)
	eng.state.current_element = "kinetic"
	eng.state.ep = 6
	eng.play_card(rp.instance_id, { "enemy_uid": int(bio["uid"]) })
	assert_eq(int(bio["tile"]), 10, "non-biochemical 2-tile push reduced by 1 under no_ground (9 -> 10)")


func _test_boss_d1_two_phases(gd: GameData) -> void:
	var deck: Array = [
		{ "card_id": "bio_armor", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "d9_boss_d1", "furnace", 40099, deck, ["phase_battery", "resonance_capacitor"],
		{ "weather_pool_override": "k218b_boss_pool", "start_weather": "deep_sea", "no_ground": true, "unlocked_elements": ["pressure", "radiation", "biochemical"] }
	)
	assert_eq(eng.state.ep_max, 6, "D9-BOSS starts at EP max = 6")
	var boss: Dictionary = eng.state.enemies[0]
	boss["hp"] = 25000
	eng.end_turn([])
	assert_true(int(boss["hp"]) > 25000, "Boss D-1 P1 self-heals 1000 during deep-sea breath (%d)" % int(boss["hp"]))
	assert_true(eng.state.player_hp > 0, "Boss D-1 P1 does not one-shot player")

	# Trigger P2 (HP <= 50%)
	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss D-1 transitions to phase 2")
	eng.state.player_hp = eng.state.player_max_hp
	eng.state.player_shield = 2000
	var boss_sh_pre: int = int(boss.get("shield", 0))
	eng.end_turn([])
	assert_true(eng.state.logs.has("BOSS_ABSORB_SHIELD boss_d1 +1000"), "Boss D-1 P2 absorbs 50% of player 2000 shield (+1000)")
	assert_true(int(boss.get("shield", 0)) >= boss_sh_pre + 1000, "Boss D-1 gains absorbed shield")
	assert_true(eng.state.player_hp > 0, "Boss D-1 P2 does not one-shot player")


func _test_s4_starmap_and_bio_reactor_ep7(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400902)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.claim_ch9_biochemical_unlock()
	var br1: Dictionary = st.claim_ch9_bio_reactor()
	assert_eq(bool(br1.get("claimed", false)), true, "bio_reactor claimed once at CH09 S4")
	assert_eq(bool(st.claim_ch9_bio_reactor().get("claimed", true)), false, "bio_reactor claim idempotent")
	st.set_flag("ch9_k218b_complete", true)
	assert_eq(st.save_game(), OK, "CH09 S4 save ok")

	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH09 S4 reload ok")
	assert_true(st2.modules.has("bio_reactor"), "bio_reactor persists across save/load")
	assert_true(st2.is_flag_true("ch9_biochemical_unlocked"), "ch9_biochemical_unlocked persists across save/load")
	assert_true(st2.is_flag_true("ch9_k218b_complete"), "ch9_k218b_complete persists across save/load")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng7: BattleEngine = bridge.create_headless_engine("D9-01", st2, pd, gd)
	assert_eq(eng7.state.ep_max, 7, "bio_reactor raises EP max from 6 to 7 after reload")
	assert_eq(eng7.state.locked_elements.has("biochemical"), false, "7th element biochemical remains unlocked after reload")

	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var found_k186: bool = false
	var k2_sub: String = ""
	var k2_sites: int = 0
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "k2_18b":
			k2_sub = str(w.get("sub", ""))
			k2_sites = (w.get("landing_sites", []) as Array).size()
		if str(w.get("id", "")) == "kepler_186f":
			found_k186 = true
			assert_eq(str(w.get("unlocked_by", "")), "ch9_k218b_complete", "kepler_186f unlocked_by ch9_k218b_complete")
			assert_eq(str(w.get("sprite", "")), "res://assets/prologue/star/kepler_186f.png", "kepler_186f sprite path wired")
	assert_true(k2_sub.contains("深蓝"), "k2_18b subtitle fixed to 深蓝 (got '%s')" % k2_sub)
	assert_eq(k2_sites, 2, "k2_18b lists 2 landing sites")
	assert_true(found_k186, "star_worlds.json registers kepler_186f")
	bridge.free()
	st.free()
	st2.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("k218b_ambient"), "PrologueAudio registers k218b_ambient")
	assert_true(ResourceLoader.exists("res://assets/audio/bgm/k218b_ambient.ogg"), "k218b_ambient.ogg exists on disk")
	var bgm: AudioStream = load("res://assets/audio/bgm/k218b_ambient.ogg") as AudioStream
	assert_true(bgm != null and bgm.get_length() >= 25.0 and bgm.get_length() <= 35.0, "k218b_ambient loads with 25-35 s length")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["bio_bubble", "vat_mix", "ocean_surge"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH09 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["shift_biochemical", "bio_bubble", "vat_mix", "ocean_surge"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH09 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch09_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch09_k218b":
				continue
			ch09_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(ResourceLoader.exists(p), "CH09 voice MP3 exists: %s" % p)
			assert_true(FileAccess.get_file_as_bytes(p).size() > 1024, "CH09 voice MP3 > 1KB: %s" % p)
	assert_eq(ch09_count, 48, "48 CH09 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 48, "all 48 CH09 lines synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch09_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH09 preset verification")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["k218b_sea", "k218b_lab", "k218b_puzzle", "k218b_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5"]:
			assert_true(main_node.p_state.has_seen_hint(hid), "CH09 preset %s pre-marks CH00-CH08 tutorial %s seen" % [pr, hid])
		assert_eq(main_node.p_state.is_flag_true("ch8_toi700_complete"), true, "CH09 preset %s marks CH08 complete" % pr)
		if pr == "k218b_puzzle":
			assert_true(main_node.k218b_biovat_puzzle != null and main_node.k218b_biovat_puzzle.visible, "k218b_puzzle opens three-biovat puzzle UI")
			main_node.k218b_biovat_puzzle.visible = false
	assert_eq(main_node.p_state.current_area, "k218b_lab", "k218b_s4 lands in k218b_lab")
	assert_true(main_node.dialogue_box.visible, "k218b_s4 immediately triggers S4 decision dialogue")
	if main_node.player != null:
		assert_true(main_node.player.position.distance_to(Vector2(1335.0, 645.0)) < 2.0, "k218b_s4 spawns beside the settlement console")

	main_node.free()
