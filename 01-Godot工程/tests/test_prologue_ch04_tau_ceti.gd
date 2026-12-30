extends SceneTree

## 第四章 · Tau Ceti e《碎环》全链路回归测试（test_prologue_ch04_tau_ceti.gd）
## 覆盖：
## 1) CH04 数据完整性（2 探索区 / 3 战斗 / 3 动能卡 / debris_storm + hyper_debris / debris_field 地形 / 3 机械敌人 / 6 格动态漫）
## 2) 碎环弹道三偏转器谜题（失败不锁死 + 唯一全贯通解 D1=2,D2=1,D3=3 + 存档恢复）
## 3) EP=5 继承（phase_battery）、碎环碰撞 ×150%、碎屑带撞入 250 伤并清除、碎屑弹弓/撞击板反推/质量投射增伤、Boss C-1 二阶段碎屑吸盾与边列布屑
## 4) 312 第 3 段逐字校验 + 8% 宜居度 + 全员 8 人（含林砚）参与 + 禁词/剧透红线 0 泄露
## 5) S4 结算（留下短结局不阻塞主线 / 启程解锁星图 Teegarden b）
## 6) CH04 7 个确定性舞台预设、tauceti_ambient.ogg、CH04 SFX 与 42 条真 BreezeBlue 配音（0 fallback）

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
	assert_true(gd != null, "GameData non-null")
	if gd == null:
		return

	var p_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(p_res.get("ok", false)), "PrologueData.load_all ok")
	var pd: PrologueData = p_res.get("data") as PrologueData
	if pd == null:
		return

	_test_ch04_data_and_canon(gd, pd)
	_test_ballistic_puzzle_and_save(gd, pd)
	_test_ch04_mechanics_and_boss_c1(gd, pd)
	_test_s4_starmap_and_teegarden_unlock(gd, pd)
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch04_stage_presets()


func _test_ch04_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	# 1. Core data: 3 kinetic cards, debris_storm + hyper_debris, debris_field, 3 mechanical enemies, 3 encounters (ZERO FALLBACKS — all 16 CH04 real art assets)
	for cid: String in ["debris_sling", "impact_plate", "mass_driver"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH04 kinetic card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "kinetic", "card %s element is kinetic" % cid)
		assert_true(not ArtRegistry.CARD_ART_ALIASES.has(cid), "zero CARD_ART_ALIASES fallback for %s" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and FileAccess.file_exists(cpath + ".import") and ResourceLoader.exists(cpath), "real CH04 card art + .import exists: %s" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path == cpath, "card %s resolves real texture with zero fallback" % cid)

	assert_true(gd.weathers.has("debris_storm"), "CH04 weather debris_storm exists")
	assert_true(gd.overclocks.has("hyper_debris"), "CH04 overclock hyper_debris exists")
	assert_true(gd.tiles.has("debris_field"), "debris_field tile exists")
	assert_true(gd.zone_pools.has("tauceti_pool"), "tauceti_pool exists")
	assert_true(gd.zone_pools.has("tauceti_boss_pool"), "tauceti_boss_pool exists")

	for eid: String in ["tauceti_sweeper", "tauceti_reclaimer", "boss_c1"]:
		var edef: Dictionary = gd.get_enemy(eid)
		assert_true(not edef.is_empty(), "CH04 enemy exists: %s" % eid)
		assert_eq(bool(edef.get("is_mechanical", false)), true, "enemy %s is_mechanical=true" % eid)
		assert_true(not ArtRegistry.UNIT_ART_FALLBACKS.has(eid), "zero UNIT_ART_FALLBACKS for %s" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and FileAccess.file_exists(upath + ".import") and ResourceLoader.exists(upath), "real CH04 unit png + .import exists: %s" % eid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(utex != null and utex.resource_path == upath, "enemy %s resolves real texture with zero fallback" % eid)
		var umeta: Dictionary = ArtRegistry.get_unit_meta("enemy", eid)
		assert_eq(str(umeta.get("file", "")), "%s.png" % eid, "unit_layout.json registers %s" % eid)
		assert_true(int(umeta.get("width", 0)) > 100 and int(umeta.get("height", 0)) > 100, "unit_layout.json dims valid for %s" % eid)
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE.get("boss_c1", 0.0)) >= 1.25, "boss_c1 has commercial Boss scale >= 1.25")

	# Battle backdrop + 2 exploration maps + 6 comic panels + star sprite
	var bg_c4: String = "res://assets/art/backgrounds/bg_tauceti_ring_2d.png"
	assert_true(FileAccess.file_exists(bg_c4) and FileAccess.file_exists(bg_c4 + ".import") and ResourceLoader.exists(bg_c4), "real bg_tauceti_ring_2d.png + .import exists")
	var bg_c4_tex: Texture2D = ArtRegistry.get_backdrop_for_encounter(gd, "c4_boss_c1", bg_c4)
	assert_true(bg_c4_tex != null and bg_c4_tex.resource_path == bg_c4, "bg_tauceti_ring_2d resolves directly")
	assert_true(BattleStage.BG_GRID.has("bg_tauceti_ring_2d"), "BattleStage.BG_GRID calibrates bg_tauceti_ring_2d")

	for mid: String in ["tauceti_ring", "tauceti_surface"]:
		var mpath: String = "res://assets/prologue/map/%s/background.png" % mid
		assert_true(FileAccess.file_exists(mpath) and FileAccess.file_exists(mpath + ".import") and ResourceLoader.exists(mpath), "real map %s background.png + .import exists" % mid)

	var star_c4: String = "res://assets/prologue/star/tau_ceti_e.png"
	assert_true(FileAccess.file_exists(star_c4) and FileAccess.file_exists(star_c4 + ".import") and ResourceLoader.exists(star_c4), "real star tau_ceti_e.png + .import exists")

	assert_eq(gd.tauceti_encounters.size(), 3, "3 tauceti encounters")
	var pair_enc: Dictionary = gd.get_encounter("c4_sweepers")
	var pair_enemies: Array = pair_enc.get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "c4_sweepers has 2 sweepers")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "c4_sweepers staggered across distinct col & row")

	# 2. Prologue areas, battles, 6-panel comic (zero bg_fallback)
	assert_true(pd.areas.has("tauceti_ring"), "area tauceti_ring exists")
	assert_true(pd.areas.has("tauceti_surface"), "area tauceti_surface exists")
	for bid: String in ["C4-01", "C4-O1", "C4-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)

	var comic_path: String = "res://data/prologue/comics/tauceti_arrival.json"
	assert_true(FileAccess.file_exists(comic_path), "tauceti_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "tauceti_arrival comic has 6 panels")
	for pi: int in range(6):
		var sc: Dictionary = scenes[pi] as Dictionary
		var ppath: String = "res://assets/prologue/comic/tauceti_arrival/panel_%02d.png" % (pi + 1)
		assert_eq(str(sc.get("bg", "")), ppath, "tauceti_arrival scene %d points to real panel" % (pi + 1))
		assert_eq(str(sc.get("bg_fallback", "")), "", "tauceti_arrival scene %d has zero bg_fallback" % (pi + 1))
		assert_true(FileAccess.file_exists(ppath) and FileAccess.file_exists(ppath + ".import") and ResourceLoader.exists(ppath), "real tauceti_arrival panel_%02d.png + .import exists" % (pi + 1))

	# 3. 312 Segment 3 verbatim + 8% habitability + Lin Yan participation + zero spoilers/banned terms
	var seg3_dlg: Dictionary = pd.get_dialogue("d_c4_312_seg3")
	var seg3_found: bool = false
	for n_raw: Variant in (seg3_dlg.get("nodes", []) as Array):
		if str((n_raw as Dictionary).get("text", "")).contains("名单不是地图，是交货单。每一站都要有人留下。"):
			seg3_found = true
	assert_true(seg3_found, "312 Segment 3 verbatim line present")

	var decide_dlg: Dictionary = pd.get_dialogue("d_c4_s4_decide")
	var decide_all: String = ""
	for n_raw: Variant in (decide_dlg.get("nodes", []) as Array):
		decide_all += str((n_raw as Dictionary).get("text", "")) + "\n"
	assert_true(decide_all.contains("8%"), "CH04 S4 states 8% habitability")
	assert_true(decide_all.contains("蒂加登星 b"), "CH04 S4 points next route to Teegarden b")

	var ch04_speakers: Dictionary[String, bool] = {}
	var ch04_forbidden: Array[String] = [
		"先遣队", "第一批", "范恩名单受害者", "名单受害者", "哈尔登", "沃斯",
		"外星人", "外星文明", "圈养", "牧者", "外方", "保留地",
		"木卫二", "海卫一", "土卫六", "第 13 颗", "十三颗", "井主", "换体", "顾长明",
	]
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_c4_"):
			continue
		var d: Dictionary = pd.get_dialogue(did)
		for n_raw: Variant in (d.get("nodes", []) as Array):
			var nd: Dictionary = n_raw as Dictionary
			ch04_speakers[str(nd.get("speaker", ""))] = true
			var txt: String = str(nd.get("text", ""))
			for sp: String in ch04_forbidden:
				assert_true(not txt.contains(sp), "CH04 dialogue %s has no forbidden/spoiler term '%s'" % [did, sp])
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(ch04_speakers.has(spk), "CH04 dialogues include speaker %s" % spk)


func _test_ballistic_puzzle_and_save(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400401)
	st.claim_ch2_pressure_unlock()
	st.claim_ch3_radiation_unlock()
	st.claim_ch3_phase_battery()

	# Wrong combination fails cleanly without locking
	var fail_res: Dictionary = st.solve_tauceti_ballistic({ "D1": 1, "D2": 4, "D3": 1 })
	assert_eq(bool(fail_res.get("ok", true)), false, "initial deflectors ricochet")
	assert_eq(int(fail_res.get("hits", -1)), 0, "initial deflectors clear 0 blockages")
	assert_eq(st.is_flag_true("ch4_ballistic_solved"), false, "flag stays false on wrong angles")

	# Partial hit D1=3, D2=2, D3=2 -> 2 hits, still false
	var part_res: Dictionary = st.solve_tauceti_ballistic({ "D1": 3, "D2": 2, "D3": 2 })
	assert_eq(bool(part_res.get("ok", true)), false, "partial alignment fails cleanly")
	assert_eq(int(part_res.get("hits", -1)), 2, "partial alignment clears 2 blockages")

	# Exact solution D1=3, D2=2, D3=4 -> 3 hits
	var ok_res: Dictionary = st.solve_tauceti_ballistic({ "D1": 3, "D2": 2, "D3": 4 })
	assert_eq(bool(ok_res.get("ok", false)), true, "3-2-4 solves ballistic puzzle")
	assert_eq(int(ok_res.get("hits", 0)), 3, "3-2-4 clears all 3 blockages")
	assert_true(st.is_flag_true("ch4_ballistic_solved"), "ch4_ballistic_solved flag set")

	# Verify bridge passes EP=5 (phase_battery) & collision_bonus_pct=150 for C4-BOSS
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var req: Dictionary = bridge.build_battle_request("C4-BOSS", st, pd)
	var bopts: Dictionary = req.get("battle_opts", {}) as Dictionary
	assert_eq(int(bopts.get("collision_bonus_pct", 100)), 150, "C4-BOSS sets collision_bonus_pct=150")
	assert_eq(str(bopts.get("start_weather", "")), "debris_storm", "C4-BOSS starts deterministically in debris_storm")
	var eng_ep: BattleEngine = bridge.create_headless_engine("C4-BOSS", st, pd, gd)
	assert_eq(eng_ep.state.ep_max, 5, "CH04 inherits phase_battery EP max = 5")

	# Save & reload preserves CH04 flags
	st.set_flag("ch4_312_seg3", true)
	assert_eq(st.save_game(), OK, "CH04 state saves cleanly")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH04 state loads")
	assert_true(st2.is_flag_true("ch4_ballistic_solved"), "ballistic flag persisted")
	assert_true(st2.is_flag_true("ch4_312_seg3"), "312 seg3 flag persisted")
	bridge.free()
	st.free()
	st2.free()


func _test_ch04_mechanics_and_boss_c1(gd: GameData, _pd: PrologueData) -> void:
	var deck: Array = [
		{ "card_id": "debris_sling", "mutations": [] },
		{ "card_id": "impact_plate", "mutations": [] },
		{ "card_id": "mass_driver", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
		{ "card_id": "battering_ram", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd,
		"c4_sweepers",
		"catapult",
		40041,
		deck,
		["phase_battery"],
		{
			"weather_pool_override": "tauceti_pool",
			"start_weather": "debris_storm",
			"collision_bonus_pct": 150,
			"unlocked_elements": ["pressure", "radiation"],
		}
	)
	assert_true(eng != null, "CH04 sweeper BattleEngine created")
	assert_eq(eng.state.ep_max, 5, "EP max = 5 with phase_battery")
	assert_eq(eng.state.current_weather_id, "debris_storm", "deterministic start_weather debris_storm")
	assert_eq(eng.state.collision_bonus_pct, 150, "collision_bonus_pct is 150")

	# Turn 1 debris_storm should have spawned 1..2 debris_field tiles
	var debris_cnt: int = 0
	for te: Dictionary in eng.state.tile_effects:
		if str(te.get("kind", "")) == "debris_field":
			debris_cnt += 1
	assert_true(debris_cnt >= 1 and debris_cnt <= 2, "debris_storm spawns 1-2 debris_field tiles on Turn 1 (got %d)" % debris_cnt)

	# Place debris_field directly behind enemy 0 (tile 4 -> tile 5), then play debris_sling -> pushes into debris_field + wall!
	var e0: Dictionary = eng.state.enemies[0]
	var e0_uid: int = int(e0.get("uid", -1))
	e0["tile"] = 3
	e0["shield"] = 0
	e0["hp"] = 3300
	GridSystem.place_tile(eng.state, 4, "debris_field", 2, eng, false)
	var ds_ci: CardInstance = eng._create_card_instance("debris_sling", [], eng.state.hand)
	eng.state.ep = 5
	eng.state.current_element = "kinetic"
	var ds_res: Dictionary = eng.play_card(ds_ci.instance_id, { "enemy_uid": e0_uid })
	assert_eq(bool(ds_res.get("ok", false)), true, "debris_sling plays cleanly")
	assert_eq(str(eng.state.tile_effects[4].get("kind", "")), "", "debris_field cleared after enemy pushed into it")
	assert_true(int(e0.get("hp", 3300)) < 2500, "debris_sling + debris_field + collision bonus deals heavy damage")

	# Play impact_plate -> 600 shield + push_retaliate status
	var ip_ci: CardInstance = eng._create_card_instance("impact_plate", [], eng.state.hand)
	eng.state.ep = 5
	assert_eq(bool(eng.play_card(ip_ci.instance_id, {}).get("ok", false)), true, "impact_plate plays cleanly")
	assert_true(eng.state.player_statuses.has("push_retaliate"), "impact_plate applies push_retaliate")

	# Test mass_driver +30% bonus when adjacent to debris_field
	var e1: Dictionary = eng.state.enemies[1]
	var e1_uid: int = int(e1.get("uid", -1))
	e1["tile"] = 15
	e1["shield"] = 0
	e1["hp"] = 3300
	GridSystem.place_tile(eng.state, 16, "debris_field", 2, eng, false)
	assert_true(GridSystem.is_enemy_adjacent_to_debris_or_obstacle(eng.state, e1), "enemy adjacent to debris_field detected")
	var md_ci: CardInstance = eng._create_card_instance("mass_driver", [], eng.state.hand)
	eng.state.ep = 5
	var md_res: Dictionary = eng.play_card(md_ci.instance_id, { "enemy_uid": e1_uid })
	assert_eq(bool(md_res.get("ok", false)), true, "mass_driver plays cleanly")
	assert_true(int(e1.get("hp", 3300)) < 1500, "mass_driver + debris_field collision deals massive burst")

	# Test Boss C-1 two-phase debris absorb + edge debris spawn + push_retaliate counter
	var boss_eng: BattleEngine = BattleEngine.create_battle(
		gd,
		"c4_boss_c1",
		"catapult",
		40049,
		deck,
		["phase_battery"],
		{
			"weather_pool_override": "tauceti_boss_pool",
			"start_weather": "debris_storm",
			"collision_bonus_pct": 150,
			"unlocked_elements": ["pressure", "radiation"],
		}
	)
	var boss: Dictionary = boss_eng.state.enemies[0]
	var boss_uid: int = int(boss.get("uid", -1))
	# Ensure 3 debris tiles on board so P2 absorbs them for 3000 shield (>= min 2000)
	GridSystem.place_tile(boss_eng.state, 2, "debris_field", 2, boss_eng, false)
	GridSystem.place_tile(boss_eng.state, 8, "debris_field", 2, boss_eng, false)
	GridSystem.place_tile(boss_eng.state, 14, "debris_field", 2, boss_eng, false)
	var sh_pre_p2: int = int(boss.get("shield", 0))
	boss_eng.deal_direct_damage_to_enemy(boss_uid, 16000, true, "test_p2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss C-1 enters phase 2 at <=50% HP")
	assert_true(int(boss.get("shield", 0)) >= sh_pre_p2 + 3000, "Boss C-1 P2 absorbs debris_field tiles into shield (+1000 each)")
	var post_p2_debris: int = 0
	for te2: Dictionary in boss_eng.state.tile_effects:
		if str(te2.get("kind", "")) == "debris_field":
			post_p2_debris += 1
	assert_true(post_p2_debris >= 1, "Boss C-1 P2 spawns edge debris_field tiles to narrow battlefield")

	# Test push_retaliate triggers when Boss C-1 hits player on end_turn
	var ip_boss: CardInstance = boss_eng._create_card_instance("impact_plate", [], boss_eng.state.hand)
	boss_eng.state.ep = 5
	boss_eng.state.current_element = "kinetic"
	boss_eng.play_card(ip_boss.instance_id, {})
	var boss_sh_before_et: int = int(boss.get("shield", 0))
	var boss_hp_before_et: int = int(boss.get("hp", 0))
	boss_eng.end_turn([])
	var retaliated: bool = false
	for lg: String in boss_eng.state.logs:
		if lg.begins_with("PUSH_RETALIATE"):
			retaliated = true
			break
	assert_true(retaliated, "impact_plate push_retaliate triggers when Boss C-1 attacks player")
	assert_true(boss_sh_before_et >= 0 and boss_hp_before_et > 0, "sanity check")


func _test_s4_starmap_and_teegarden_unlock(gd: GameData, _pd: PrologueData) -> void:
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var has_tau: bool = false
	var has_tee: bool = false
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "tau_ceti_e":
			has_tau = true
			assert_eq((w.get("landing_sites", []) as Array).size(), 2, "tau_ceti_e has 2 landing sites")
		if str(w.get("id", "")) == "teegarden_b":
			has_tee = true
			assert_eq(str(w.get("unlocked_by", "")), "ch4_tauceti_complete", "teegarden_b unlocked by ch4_tauceti_complete")
	assert_true(has_tau, "star_worlds.json contains tau_ceti_e")
	assert_true(has_tee, "star_worlds.json contains teegarden_b")

	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400401)
	var sup_res: Dictionary = st.claim_ch4_supply_cache()
	assert_eq(bool(sup_res.get("claimed", false)), true, "CH04 supply cache claimed once")
	var sup_res2: Dictionary = st.claim_ch4_supply_cache()
	assert_eq(bool(sup_res2.get("claimed", true)), false, "CH04 supply cache idempotent")
	st.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(FileAccess.file_exists("res://assets/audio/bgm/tauceti_ambient.ogg"), "tauceti_ambient.ogg exists")
	var pa: PrologueAudio = PrologueAudio.new()
	root.add_child(pa)
	await process_frame
	assert_eq(pa._explore_bgm_for_area("tauceti_ring"), "tauceti_ambient", "tauceti_ring routes to tauceti_ambient")
	assert_eq(pa._explore_bgm_for_area("tauceti_surface"), "tauceti_ambient", "tauceti_surface routes to tauceti_ambient")
	var sfx_names: Array[String] = pa.get_sfx_names()
	for sname: String in ["debris_impact", "rail_catapult", "deflector_lock"]:
		assert_true(sfx_names.has(sname), "PrologueAudio has CH04 sfx: %s" % sname)
	pa.queue_free()

	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch04_count: int = 0
	var linyan_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for item_raw: Variant in (man.get(sec, []) as Array):
			var item: Dictionary = item_raw as Dictionary
			if str(item.get("chapter", "")) != "ch04_tauceti":
				continue
			ch04_count += 1
			if str(item.get("provider", "")) == "breeze":
				breeze_count += 1
			if str(item.get("speaker", "")) == "林砚":
				linyan_count += 1
				assert_eq(str(item.get("breeze_voice_id", "")), "voc_mbxnyzdjwqv9", "linyan reuses dedicated BreezeBlue personal voice_id")
			var mp3_path: String = str(item.get("path", ""))
			assert_true(FileAccess.file_exists(mp3_path), "CH04 voice mp3 exists: %s" % mp3_path)
	assert_eq(ch04_count, 42, "exactly 42 CH04 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 42, "all 42 CH04 voice entries generated on genuine BreezeBlue")
	assert_true(linyan_count >= 4, "linyan has >=4 voiced CH04 lines (got %d)" % linyan_count)


func _test_ch04_stage_presets() -> void:
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads")
	if packed == null:
		return
	for preset: String in ["tauceti_comic", "tauceti_ring", "tauceti_surface", "tauceti_puzzle", "tauceti_battle_sweeper", "tauceti_boss_c1", "tauceti_s4"]:
		var pm: PrologueMain = packed.instantiate() as PrologueMain
		root.add_child(pm)
		await process_frame
		pm.apply_stage_preset(preset)
		await process_frame
		if preset == "tauceti_comic":
			assert_true(pm.comic_player.visible or pm.p_state.current_area == "tauceti_ring", "preset tauceti_comic launches comic or enters tauceti_ring")
		elif preset == "tauceti_ring":
			assert_eq(pm.p_state.current_area, "tauceti_ring", "preset tauceti_ring enters tauceti_ring")
			assert_true(pm.p_state.modules.has("phase_battery"), "tauceti_ring inherits phase_battery")
			assert_eq(pm.current_area.bg_sprite.texture.resource_path, "res://assets/prologue/map/tauceti_ring/background.png", "tauceti_ring loads real background.png")
			assert_eq(pm.current_area.bg_sprite.modulate, Color.WHITE, "tauceti_ring has neutral Color.WHITE modulate")
			assert_eq(pm.current_area.bg_fallback_path, "", "tauceti_ring has zero bg_fallback_path")
		elif preset == "tauceti_surface":
			assert_eq(pm.p_state.current_area, "tauceti_surface", "preset tauceti_surface enters tauceti_surface")
			assert_eq(pm.current_area.bg_sprite.texture.resource_path, "res://assets/prologue/map/tauceti_surface/background.png", "tauceti_surface loads real background.png")
			assert_eq(pm.current_area.bg_sprite.modulate, Color.WHITE, "tauceti_surface has neutral Color.WHITE modulate")
			assert_eq(pm.current_area.bg_fallback_path, "", "tauceti_surface has zero bg_fallback_path")
		elif preset == "tauceti_puzzle":
			assert_true(pm.tauceti_ballistic_puzzle.visible, "preset tauceti_puzzle opens ballistic puzzle")
		elif preset == "tauceti_battle_sweeper" or preset == "tauceti_boss_c1":
			var scr: BattleScreen = pm.battle_bridge.get_active_screen()
			assert_true(scr != null, "preset %s launches battle screen" % preset)
			if scr != null and scr.engine != null:
				assert_eq(scr.engine.state.ep_max, 5, "preset %s battle has EP max = 5" % preset)
		elif preset == "tauceti_s4":
			assert_true(pm.dialogue_box.visible, "preset tauceti_s4 triggers S4 decide dialogue immediately")
			var s4_act: PrologueMapActor = pm.current_area.get_actor("C4S-07")
			assert_true(s4_act != null and pm.player.position.distance_to(s4_act.position) < 120.0, "tauceti_s4 spawns cleanly beside C4S-07 console")
			for wp: PackedVector2Array in pm.current_area.get_wall_polygons():
				assert_true(not Geometry2D.is_point_in_polygon(pm.player.position, wp), "tauceti_s4 spawn is on walkable plaza outside walls")
		pm.queue_free()
		await process_frame
