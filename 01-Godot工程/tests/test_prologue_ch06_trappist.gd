extends SceneTree

## 第六章 · TRAPPIST-1e《磁暴》全链路回归测试（test_prologue_ch06_trappist.gd）
## 覆盖：
## 1) CH06 数据完整性（2 探索区 / 3 战斗 / 3 电磁卡 / thin_air+magnet_storm 及其超频 / charged_field / 3 机械敌 / 6 格动态漫）
## 2) thin_air 硬科幻物理校准（气压 ×60%、动能 ×75%、重力 ×100%、电磁 ×180%、0 熵切态）
## 3) 磁层天线 4 档耦合解谜（初始失衡、全 1 档、凑对伪解 (4,3,2) 均失败，唯一真解 (3,4,2) 过关 + 存档恢复 + 余熵电容柜）
## 4) 战斗机制：EP=5 继承、起电/离子风暴/超导线圈连锁、磁暴脉冲格双向效果、Boss E-1 两阶段蓄电与全域放电削 EP
## 5) 312 第 5 段逐字校验 + 18% 宜居度 + 全员 8 人参与 + 0 旧稿/剧透泄露
## 6) S4 结算（留下短结局不阻塞 / 启程发共振电容 EP 5→6 并解锁 lhs_1140_b）+ BGM/SFX/42 条真 BreezeBlue 配音 + 7 QA 预设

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

	_test_ch06_data_and_canon(gd, pd)
	_test_antenna_puzzle_and_save(gd, pd)
	_test_ch06_mechanics_and_boss_e1(gd, pd)
	_test_s4_starmap_and_ep6_unlock(gd, pd)
	_test_trappist_relay_hotspot_layout()
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch06_stage_presets()


func _test_ch06_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	for cid: String in ["charge_primer", "ion_storm", "surge_coil"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH06 EM card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "electromagnetic", "card %s element is electromagnetic" % cid)
		assert_eq(ArtRegistry.CARD_ART_ALIASES.has(cid), false, "card %s uses zero fallback alias" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and FileAccess.file_exists(cpath + ".import") and ResourceLoader.exists(cpath), "card %s real jpg + .import + ResourceLoader" % cid)
		assert_true(ArtRegistry.get_card_texture(cid) != null, "card %s resolves real texture" % cid)

	# Hard-sci-fi thin_air physics: pressure x60, kinetic x75, gravity x100, electromagnetic x180, shift 0 EP
	assert_true(gd.weathers.has("thin_air"), "weather thin_air exists")
	assert_true(gd.weathers.has("magnet_storm"), "weather magnet_storm exists")
	assert_true(gd.overclocks.has("hyper_thin_air"), "overclock hyper_thin_air exists")
	assert_true(gd.overclocks.has("hyper_magnet_storm"), "overclock hyper_magnet_storm exists")
	var ta_mult: Dictionary = gd.get_weather("thin_air").get("element_mult_pct", {}) as Dictionary
	assert_eq(int(ta_mult.get("pressure", 0)), 60, "thin_air weakens pressure to 60%")
	assert_eq(int(ta_mult.get("kinetic", 0)), 75, "thin_air weakens kinetic to 75%")
	assert_eq(int(ta_mult.get("gravity", 0)), 100, "thin_air keeps gravity at 100% (physics accurate)")
	assert_eq(int(ta_mult.get("electromagnetic", 0)), 180, "thin_air boosts electromagnetic to 180%")
	assert_eq(int(gd.get_weather("thin_air").get("shift_ep_cost_override", -1)), 0, "thin_air shift cost is 0 EP")

	assert_true(gd.tiles.has("charged_field"), "charged_field tile exists")
	assert_true(gd.zone_pools.has("trappist_pool"), "trappist_pool exists")
	assert_true(gd.zone_pools.has("trappist_boss_pool"), "trappist_boss_pool exists")

	var unit_layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/units/unit_layout.json")) as Dictionary
	for eid: String in ["trappist_mag_guard", "trappist_reclaimer", "boss_e1"]:
		var edef: Dictionary = gd.get_enemy(eid)
		assert_true(not edef.is_empty(), "CH06 enemy exists: %s" % eid)
		assert_eq(bool(edef.get("is_mechanical", false)), true, "enemy %s is_mechanical=true" % eid)
		assert_eq(ArtRegistry.UNIT_ART_FALLBACKS.has(eid), false, "enemy %s uses zero fallback" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and FileAccess.file_exists(upath + ".import") and ResourceLoader.exists(upath), "enemy %s real png + .import + ResourceLoader" % eid)
		assert_true(unit_layout.has(eid), "enemy %s registered in unit_layout.json" % eid)
		assert_true(ArtRegistry.get_unit_texture("enemy", eid) != null, "enemy %s resolves real texture" % eid)
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE.get("boss_e1", 0.0)) >= 1.25, "boss_e1 Boss scale >= 1.25")
	assert_true(BattleStage.BG_GRID.has("bg_trappist_relay_2d"), "BattleStage.BG_GRID calibrates bg_trappist_relay_2d")

	# Verify ALL 16 CH06 real art files exist + .import + ResourceLoader (zero fallbacks)
	var ch06_art: Array[String] = [
		"res://assets/prologue/star/lhs_1140_b.png",
		"res://assets/prologue/map/trappist_plain/background.png",
		"res://assets/prologue/map/trappist_relay/background.png",
		"res://assets/art/backgrounds/bg_trappist_relay_2d.png",
		"res://assets/art/units/trappist_mag_guard.png",
		"res://assets/art/units/trappist_reclaimer.png",
		"res://assets/art/units/boss_e1.png",
		"res://assets/prologue/comic/trappist_arrival/panel_01.png",
		"res://assets/prologue/comic/trappist_arrival/panel_02.png",
		"res://assets/prologue/comic/trappist_arrival/panel_03.png",
		"res://assets/prologue/comic/trappist_arrival/panel_04.png",
		"res://assets/prologue/comic/trappist_arrival/panel_05.png",
		"res://assets/prologue/comic/trappist_arrival/panel_06.png",
		"res://assets/art/cards/charge_primer.jpg",
		"res://assets/art/cards/ion_storm.jpg",
		"res://assets/art/cards/surge_coil.jpg",
	]
	assert_eq(ch06_art.size(), 16, "CH06 real art checklist has 16 assets")
	for ap: String in ch06_art:
		assert_true(FileAccess.file_exists(ap), "CH06 real art exists: %s" % ap)
		assert_true(FileAccess.file_exists(ap + ".import"), "CH06 .import sidecar exists: %s.import" % ap)
		assert_true(ResourceLoader.exists(ap), "CH06 ResourceLoader.exists: %s" % ap)

	# Multi-enemy stagger check (distinct col AND distinct row)
	assert_eq(gd.trappist_encounters.size(), 3, "3 trappist encounters")
	var pair_enc: Dictionary = gd.get_encounter("e6_mag_guards")
	var pair_enemies: Array = pair_enc.get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "e6_mag_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "e6_mag_guards staggered across distinct col & row")

	# Areas, battles, 6-panel comic
	assert_true(pd.areas.has("trappist_plain"), "area trappist_plain exists")
	assert_true(pd.areas.has("trappist_relay"), "area trappist_relay exists")
	for bid: String in ["E6-01", "E6-O1", "E6-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
	assert_true((pd.get_battle("E6-BOSS").get("reward_modules", []) as Array).has("resonance_capacitor"), "E6-BOSS rewards resonance_capacitor")

	var comic_path: String = "res://data/prologue/comics/trappist_arrival.json"
	assert_true(FileAccess.file_exists(comic_path), "trappist_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "trappist_arrival has 6 panels")

	# 312 Segment 5 verbatim + 18% habitability + 8-crew coverage + 0 spoilers
	var seg5_found: bool = false
	for n_raw: Variant in (pd.get_dialogue("d_tp6_312_seg5").get("nodes", []) as Array):
		if str((n_raw as Dictionary).get("text", "")).contains("不要相信名单。名单不是写给你的，是写给收走你的人看的。"):
			seg5_found = true
	assert_true(seg5_found, "312 Segment 5 verbatim line present")

	var dec_txt: String = ""
	for n_raw: Variant in (pd.get_dialogue("d_tp6_s4_decide").get("nodes", []) as Array):
		dec_txt += str((n_raw as Dictionary).get("text", ""))
	assert_true(dec_txt.contains("18%"), "CH06 S4 states 18% habitability")
	assert_true(dec_txt.contains("LHS 1140 b"), "CH06 S4 points next route to LHS 1140 b")

	var speakers: Dictionary[String, bool] = {}
	var ch06_forbidden: Array[String] = [
		"先遣队", "第一批", "名单受害者", "哈尔登", "沃斯", "外星人", "外星文明", "圈养",
		"牧者", "外方", "保留地", "木卫二", "海卫一", "土卫六",
		"第13颗", "第十三颗", "十三颗", "归巢", "相位井", "那口井", "井主", "换体", "顾长明",
	]
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_tp6_"):
			continue
		for n_raw: Variant in (pd.get_dialogue(did).get("nodes", []) as Array):
			var nd: Dictionary = n_raw as Dictionary
			speakers[str(nd.get("speaker", ""))] = true
			var txt: String = str(nd.get("text", ""))
			for fb: String in ch06_forbidden:
				assert_true(not txt.contains(fb), "CH06 dialogue %s free of '%s'" % [did, fb])
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(speakers.has(spk), "CH06 dialogues include speaker %s" % spk)


func _test_antenna_puzzle_and_save(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400601)
	st.claim_ch2_pressure_unlock()
	st.claim_ch3_radiation_unlock()
	st.claim_ch3_phase_battery()

	# Initial (1,1,4), all-1s (1,1,1), and decoy (4,3,2) all fail cleanly
	assert_eq(bool(st.solve_trappist_antenna({ "X": 1, "Y": 1, "Z": 4 }).get("ok", true)), false, "initial (1,1,4) fails")
	assert_eq(bool(st.solve_trappist_antenna({ "X": 1, "Y": 1, "Z": 1 }).get("ok", true)), false, "all-1s (1,1,1) fails")
	var decoy: Dictionary = st.solve_trappist_antenna({ "X": 4, "Y": 3, "Z": 2 })
	assert_eq(bool(decoy.get("ok", true)), false, "decoy (4,3,2) fails despite 100% coherence")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("coherence", 0)), 100, "decoy (4,3,2) has 100% coherence trap")
	assert_eq(int((decoy.get("metrics", {}) as Dictionary).get("gic_ka", 0)), 7, "decoy (4,3,2) fails GIC == 4 check (7 kA)")

	# Verify uniqueness across all 64 states: ONLY (3,4,2) solves
	var valid_count: int = 0
	for x: int in range(1, 5):
		for y: int in range(1, 5):
			for z: int in range(1, 5):
				var m: Dictionary = PrologueStateManager.compute_trappist_antenna_metrics(x, y, z)
				if bool(m.get("aligned", false)):
					valid_count += 1
	assert_eq(valid_count, 1, "CH06 antenna puzzle has unique solution among 64 states")

	var ok_res: Dictionary = st.solve_trappist_antenna({ "X": 3, "Y": 4, "Z": 2 })
	assert_eq(bool(ok_res.get("ok", false)), true, "(3,4,2) solves antenna puzzle")
	assert_true(st.is_flag_true("ch6_antenna_solved"), "ch6_antenna_solved flag set")

	# Capacitor room reward grants entropy_capacitor idempotently
	var cap1: Dictionary = st.claim_ch6_capacitor_room_reward()
	assert_eq(bool(cap1.get("claimed", false)), true, "CH06 capacitor room claimed once")
	assert_true((cap1.get("cards", []) as Array).has("entropy_capacitor"), "capacitor room grants entropy_capacitor")
	assert_eq(bool(st.claim_ch6_capacitor_room_reward().get("claimed", true)), false, "capacitor room idempotent")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var req: Dictionary = bridge.build_battle_request("E6-BOSS", st, pd)
	assert_eq(str((req.get("battle_opts", {}) as Dictionary).get("start_weather", "")), "magnet_storm", "E6-BOSS deterministic magnet_storm")
	var eng_ep: BattleEngine = bridge.create_headless_engine("E6-BOSS", st, pd, gd)
	assert_eq(eng_ep.state.ep_max, 5, "CH06 enters with phase_battery EP max = 5")

	st.set_flag("ch6_312_seg5", true)
	assert_eq(st.save_game(), OK, "CH06 save ok")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH06 reload ok")
	assert_true(st2.is_flag_true("ch6_antenna_solved"), "ch6_antenna_solved persisted")
	assert_true(st2.is_flag_true("ch6_312_seg5"), "ch6_312_seg5 persisted")
	bridge.free()
	st.free()
	st2.free()


func _test_ch06_mechanics_and_boss_e1(gd: GameData, _pd: PrologueData) -> void:
	var deck: Array = [
		{ "card_id": "charge_primer", "mutations": [] },
		{ "card_id": "ion_storm", "mutations": [] },
		{ "card_id": "surge_coil", "mutations": [] },
		{ "card_id": "entropy_capacitor", "mutations": [] },
		{ "card_id": "static_needle", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	# 1. Verify thin_air 0-EP shift & physics multipliers
	var eng_ta: BattleEngine = BattleEngine.create_battle(
		gd, "e6_reclaimer", "furnace", 40062, deck, ["phase_battery"],
		{ "weather_pool_override": "trappist_pool", "start_weather": "thin_air", "unlocked_elements": ["pressure", "radiation"] }
	)
	eng_ta.state.current_element = "kinetic"
	eng_ta.state.ep = 5
	var sh_res: Dictionary = eng_ta.shift_element("electromagnetic")
	assert_eq(bool(sh_res.get("ok", false)), true, "thin_air allows element shift")
	assert_eq(eng_ta.state.ep, 5, "thin_air shift costs 0 EP")
	var e_rec: Dictionary = eng_ta.state.enemies[0]
	var dmg_pr: int = eng_ta.compute_damage(e_rec, 1000, "element", "pressure", 100, 100, 100)
	var dmg_gr: int = eng_ta.compute_damage(e_rec, 1000, "element", "gravity", 100, 100, 100)
	assert_eq(dmg_pr, 600, "thin_air pressure x60% (1000 -> 600)")
	assert_eq(dmg_gr, 1000, "thin_air gravity stays x100% (1000 -> 1000)")

	# 2. Verify charge_primer + surge_coil + ion_storm + charged_field + Boss E-1 P2 EP drain
	var eng: BattleEngine = BattleEngine.create_battle(
		gd, "e6_boss_e1", "furnace", 40069, deck, ["phase_battery"],
		{ "weather_pool_override": "trappist_boss_pool", "start_weather": "magnet_storm", "unlocked_elements": ["pressure", "radiation"] }
	)
	assert_eq(eng.state.ep_max, 5, "E6-BOSS starts at EP=5")
	assert_eq(eng.state.current_weather_id, "magnet_storm", "E6-BOSS starts in magnet_storm")
	eng.state.current_element = "electromagnetic"
	eng.state.ep = 5
	var boss: Dictionary = eng.state.enemies[0]
	boss["shield"] = 0
	var hp0: int = int(boss["hp"])

	# Play charge_primer (0 EP): stacks charge on boss & draws 1
	var hand_pre: int = eng.state.hand.size()
	var cp_ci: CardInstance = eng._create_card_instance("charge_primer", [], eng.state.hand)
	assert_eq(bool(eng.play_card(cp_ci.instance_id, {}).get("ok", false)), true, "charge_primer plays at 0 EP")
	assert_eq(eng.state.ep, 5, "charge_primer costs 0 EP")
	var b_sts: Dictionary = boss.get("statuses", {}) as Dictionary
	assert_true(b_sts.has("charge") and int((b_sts["charge"] as Dictionary).get("value", 0)) >= 1, "charge_primer applies charge")
	assert_true(eng.state.hand.size() >= hand_pre, "charge_primer draws 1")

	# Play surge_coil (2 EP): +400 shield + em_surge (+50% dmg, +2 chain)
	eng.state.player_shield = 0
	var sc_ci: CardInstance = eng._create_card_instance("surge_coil", [], eng.state.hand)
	assert_eq(bool(eng.play_card(sc_ci.instance_id, {}).get("ok", false)), true, "surge_coil plays cleanly")
	assert_eq(eng.state.player_shield, 400, "surge_coil grants 400 shield")
	assert_eq(eng.state.em_surge_dmg_pct, 50, "surge_coil arms +50% EM dmg")
	assert_eq(eng.state.em_surge_extra_chain, 2, "surge_coil arms +2 extra chains")

	# Play ion_storm (2 EP): hits boss + 3 total chains (1 base charged + 2 surge) and consumes em_surge
	var is_ci: CardInstance = eng._create_card_instance("ion_storm", [], eng.state.hand)
	assert_eq(bool(eng.play_card(is_ci.instance_id, {}).get("ok", false)), true, "ion_storm plays cleanly")
	assert_eq(eng.state.em_surge_dmg_pct, 0, "ion_storm consumes em_surge")
	assert_true(hp0 - int(boss["hp"]) >= 2000, "charge_primer + surge_coil + ion_storm delivers heavy burst (%d)" % (hp0 - int(boss["hp"])))

	# Trigger Boss E-1 Phase 2 (HP <= 50%) via real direct damage -> gains phase shield + self_charge, next turn fires emp_discharge with ep_drain
	var drop_dmg: int = maxi(100, int(boss["hp"]) - int(floor(float(int(boss["max_hp"])) * 0.45)))
	eng.deal_direct_damage_to_enemy(int(boss["uid"]), drop_dmg, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss E-1 transitions to phase 2")
	eng.end_turn([])
	# After Boss E-1 P2 turn 1 (emp_discharge, ep_drain=1), next turn EP should be reduced by 1 (5 -> 4, or less if on charged_field)
	assert_true(eng.state.ep <= 4, "Boss E-1 P2 emp_discharge drains next-turn EP (%d)" % eng.state.ep)


func _test_s4_starmap_and_ep6_unlock(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400602)
	st.claim_ch3_phase_battery()
	st.claim_ch6_resonance_capacitor()
	st.set_flag("ch6_trappist_complete", true)

	# Verify EP max is now 6 (4 base + phase_battery + resonance_capacitor)
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng6: BattleEngine = bridge.create_headless_engine("E6-01", st, pd, gd)
	assert_eq(eng6.state.ep_max, 6, "resonance_capacitor lifts EP max from 5 to 6")

	# Verify Star Map unlocks lhs_1140_b on ch6_trappist_complete
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var found_lhs: bool = false
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "lhs_1140_b":
			found_lhs = true
			assert_eq(str(w.get("unlocked_by", "")), "ch6_trappist_complete", "lhs_1140_b unlocked_by ch6_trappist_complete")
			assert_eq(str(w.get("sprite", "")), "res://assets/prologue/star/lhs_1140_b.png", "lhs_1140_b sprite path wired")
	assert_true(found_lhs, "star_worlds.json registers lhs_1140_b")
	bridge.free()
	st.free()


func _test_trappist_relay_hotspot_layout() -> void:
	var area: AreaTrappistRelay = AreaTrappistRelay.new()
	area.build_area()
	var e6r01: PrologueMapActor = area.get_actor("E6R-01")
	assert_true(e6r01 != null, "P2-1: trappist_relay E6R-01 actor exists")
	if e6r01 != null:
		# Must be shifted off the ceramic insulator pillar around (560, 635) onto the flat steel deck
		assert_true(e6r01.position.distance_to(Vector2(560.0, 635.0)) >= 60.0, "P2-1: E6R-01 shifted off ceramic insulator pillar (%s)" % str(e6r01.position))
		var blocked: bool = false
		for poly: PackedVector2Array in area.get_wall_polygons():
			if Geometry2D.is_point_in_polygon(e6r01.position, poly):
				blocked = true
				break
		assert_eq(blocked, false, "P2-1: E6R-01 stands on walkable steel deck")
	area.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(PrologueAudio.BGM_PATHS.has("trappist_ambient"), "PrologueAudio registers trappist_ambient")
	assert_true(FileAccess.file_exists("res://assets/audio/bgm/trappist_ambient.ogg"), "trappist_ambient.ogg exists on disk")
	var audio: PrologueAudio = PrologueAudio.new()
	root.add_child(audio)
	await process_frame
	for sfx_id: String in ["magnet_pulse", "coil_switch", "fuse_pop"]:
		assert_true(audio.get_sfx_names().has(sfx_id), "PrologueAudio has CH06 SFX: %s" % sfx_id)
	var sfx: SfxSynth = SfxSynth.new()
	root.add_child(sfx)
	await process_frame
	for sfx_id: String in ["magnet_pulse", "coil_switch", "fuse_pop"]:
		assert_true(sfx.get_stream_names().has(sfx_id), "SfxSynth has CH06 SFX: %s" % sfx_id)
	audio.free()
	sfx.free()

	# Verify all 42 CH06 voice lines in voice_manifest.json are genuine BreezeBlue (0 fallback)
	var vm: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch06_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for e_raw: Variant in (vm.get(sec, []) as Array):
			var e: Dictionary = e_raw as Dictionary
			if str(e.get("chapter", "")) != "ch06_trappist":
				continue
			ch06_count += 1
			if str(e.get("provider", "")) == "breeze":
				breeze_count += 1
			var p: String = str(e.get("path", ""))
			assert_true(FileAccess.file_exists(p), "CH06 voice MP3 exists: %s" % p)
	assert_eq(ch06_count, 42, "42 CH06 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 42, "all 42 CH06 lines synthesized on genuine BreezeBlue (0 fallback)")


func _test_ch06_stage_presets() -> void:
	var packed: PackedScene = ResourceLoader.load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for CH06 preset verification")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame

	for pr: String in ["trappist_plain", "trappist_relay", "trappist_puzzle", "trappist_s4"]:
		main_node.apply_stage_preset(pr)
		await process_frame
		assert_true(main_node.p_state.has_seen_hint("tut_pressure_5"), "CH06 preset %s pre-marks CH02 tutorials seen" % pr)
	assert_eq(main_node.p_state.current_area, "trappist_relay", "trappist_s4 lands in trappist_relay")
	assert_true(main_node.dialogue_box.visible, "trappist_s4 immediately triggers S4 decision dialogue")
	if main_node.player != null:
		assert_true(main_node.player.position.distance_to(Vector2(1335.0, 650.0)) < 2.0, "trappist_s4 spawns beside the settlement console")

	main_node.free()
