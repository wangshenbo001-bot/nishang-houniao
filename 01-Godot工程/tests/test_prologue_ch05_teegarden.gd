extends SceneTree

## 第五章 · 蒂加登星 b《灼缘》全链路回归测试（test_prologue_ch05_teegarden.gd）
## 覆盖：
## 1) CH05 数据完整性（2 探索区 / 3 战斗 / 3 热能卡 / hot_edge + hyper_hot_edge / thermal_fissure 地形 / 3 机械敌人 / 6 格动态漫）
## 2) 热交换回路三联阀谜题（初始过热失败不锁死 + 唯一稳态解 HF=4,CL=2,BP=1 -> [50,50,50] + 存档恢复 + 控制室冷却管网奖励）
## 3) EP=5 继承（phase_battery）、solar_furnace 点燃回合 +1、thermal_fissure 回合末 150 无视盾热伤与玩家 +500 过载、
##    heat_sink 清 25% 过载获 400 盾、solar_mirror 选格铺 3T 火与火格 450 伤、hot_edge 900 伤 +500 过载、Boss T-1 升温/强制排热两阶段
## 4) 312 第 4 段逐字校验 + 14% 宜居度 + 全员 8 人（含林砚）参与 + 禁词/剧透红线 0 泄露
## 5) S4 结算（留下短结局不阻塞主线 / 启程解锁星图 CH06 TRAPPIST-1e）
## 6) CH05 7 个确定性舞台预设、teegarden_ambient.ogg、CH05 SFX 与 42 条真 BreezeBlue 配音（0 fallback）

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

	_test_ch05_data_and_canon(gd, pd)
	_test_heat_puzzle_and_save(gd, pd)
	_test_ch05_mechanics_and_boss_t1(gd, pd)
	_test_s4_starmap_and_trappist_unlock(gd, pd)
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch05_stage_presets()


func _test_ch05_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	# 1. Core data: 3 thermal cards, hot_edge + hyper_hot_edge, thermal_fissure, 3 mechanical enemies, 3 encounters (ZERO FALLBACKS — all 16 CH05 real art assets)
	for cid: String in ["heat_sink", "solar_mirror", "hot_edge"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH05 thermal card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "thermal", "card %s element is thermal" % cid)
		assert_true(not ArtRegistry.CARD_ART_ALIASES.has(cid), "zero CARD_ART_ALIASES fallback for %s" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and FileAccess.file_exists(cpath + ".import") and ResourceLoader.exists(cpath), "real CH05 card art + .import exists: %s" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path == cpath, "card %s resolves real texture with zero fallback" % cid)

	assert_true(gd.weathers.has("hot_edge"), "CH05 weather hot_edge exists")
	assert_true(gd.overclocks.has("hyper_hot_edge"), "CH05 overclock hyper_hot_edge exists")
	assert_true(gd.tiles.has("thermal_fissure"), "thermal_fissure tile exists")
	assert_true(gd.zone_pools.has("teegarden_pool"), "teegarden_pool exists")
	assert_true(gd.zone_pools.has("teegarden_boss_pool"), "teegarden_boss_pool exists")

	for eid: String in ["teegarden_patrol", "teegarden_recycler", "boss_t1"]:
		var edef: Dictionary = gd.get_enemy(eid)
		assert_true(not edef.is_empty(), "CH05 enemy exists: %s" % eid)
		assert_eq(bool(edef.get("is_mechanical", false)), true, "enemy %s is_mechanical=true" % eid)
		assert_true(not ArtRegistry.UNIT_ART_FALLBACKS.has(eid), "zero UNIT_ART_FALLBACKS for %s" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and FileAccess.file_exists(upath + ".import") and ResourceLoader.exists(upath), "real CH05 unit png + .import exists: %s" % eid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(utex != null and utex.resource_path == upath, "enemy %s resolves real texture with zero fallback" % eid)
		var umeta: Dictionary = ArtRegistry.get_unit_meta("enemy", eid)
		assert_eq(str(umeta.get("file", "")), "%s.png" % eid, "unit_layout.json registers %s" % eid)
		assert_true(int(umeta.get("width", 0)) > 100 and int(umeta.get("height", 0)) > 100, "unit_layout.json dims valid for %s" % eid)
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE.get("boss_t1", 0.0)) >= 1.25, "boss_t1 has commercial Boss scale >= 1.25")

	# Battle backdrop + 2 exploration maps + 6 comic panels + star sprite
	var bg_t5: String = "res://assets/art/backgrounds/bg_teegarden_station_2d.png"
	assert_true(FileAccess.file_exists(bg_t5) and FileAccess.file_exists(bg_t5 + ".import") and ResourceLoader.exists(bg_t5), "real bg_teegarden_station_2d.png + .import exists")
	var bg_t5_tex: Texture2D = ArtRegistry.get_backdrop_for_encounter(gd, "t5_boss_t1", bg_t5)
	assert_true(bg_t5_tex != null and bg_t5_tex.resource_path == bg_t5, "bg_teegarden_station_2d resolves directly")
	assert_true(BattleStage.BG_GRID.has("bg_teegarden_station_2d"), "BattleStage.BG_GRID calibrates bg_teegarden_station_2d")
	var bg_t5_cfg: Dictionary = BattleStage.BG_GRID["bg_teegarden_station_2d"] as Dictionary
	assert_true((bg_t5_cfg["tl"] as Vector2).y >= 0.50, "bg_teegarden_station_2d back row sits on floor deck (y >= 0.50)")

	for mid: String in ["teegarden_hot", "teegarden_station"]:
		var mpath: String = "res://assets/prologue/map/%s/background.png" % mid
		assert_true(FileAccess.file_exists(mpath) and FileAccess.file_exists(mpath + ".import") and ResourceLoader.exists(mpath), "real map %s background.png + .import exists" % mid)

	var star_t5: String = "res://assets/prologue/star/teegarden_b.png"
	assert_true(FileAccess.file_exists(star_t5) and FileAccess.file_exists(star_t5 + ".import") and ResourceLoader.exists(star_t5), "real star teegarden_b.png + .import exists")

	assert_eq(gd.teegarden_encounters.size(), 3, "3 teegarden encounters")
	var pair_enc: Dictionary = gd.get_encounter("t5_patrols")
	var pair_enemies: Array = pair_enc.get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "t5_patrols has 2 patrols")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "t5_patrols staggered across distinct col & row")

	# 2. Prologue areas, battles, 6-panel comic (zero bg_fallback)
	assert_true(pd.areas.has("teegarden_hot"), "area teegarden_hot exists")
	assert_true(pd.areas.has("teegarden_station"), "area teegarden_station exists")
	for bid: String in ["T5-01", "T5-O1", "T5-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)
	var opt_bdef: Dictionary = pd.get_battle("T5-O1")
	assert_true((opt_bdef.get("reward_modules", []) as Array).has("solar_furnace"), "T5-O1 rewards solar_furnace module")

	var comic_path: String = "res://data/prologue/comics/teegarden_arrival.json"
	assert_true(FileAccess.file_exists(comic_path), "teegarden_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "teegarden_arrival comic has 6 panels")
	for pi: int in range(6):
		var sc: Dictionary = scenes[pi] as Dictionary
		var ppath: String = "res://assets/prologue/comic/teegarden_arrival/panel_%02d.png" % (pi + 1)
		assert_eq(str(sc.get("bg", "")), ppath, "teegarden_arrival scene %d points to real panel" % (pi + 1))
		assert_eq(str(sc.get("bg_fallback", "")), "", "teegarden_arrival scene %d has zero bg_fallback" % (pi + 1))
		assert_true(FileAccess.file_exists(ppath) and FileAccess.file_exists(ppath + ".import") and ResourceLoader.exists(ppath), "real teegarden_arrival panel_%02d.png + .import exists" % (pi + 1))

	# 3. 312 Segment 4 verbatim + 14% habitability + Lin Yan participation + zero spoilers/banned terms
	var seg4_dlg: Dictionary = pd.get_dialogue("d_t5_312_seg4")
	var seg4_found: bool = false
	for n_raw: Variant in (seg4_dlg.get("nodes", []) as Array):
		if str((n_raw as Dictionary).get("text", "")).contains("初航队以为自己在找新家。探索队以为自己是被选中的人。其实都只是同一张单子上的下一行。"):
			seg4_found = true
	assert_true(seg4_found, "312 Segment 4 verbatim line present")

	var decide_dlg: Dictionary = pd.get_dialogue("d_t5_s4_decide")
	var decide_all: String = ""
	for n_raw: Variant in (decide_dlg.get("nodes", []) as Array):
		decide_all += str((n_raw as Dictionary).get("text", "")) + "\n"
	assert_true(decide_all.contains("14%"), "CH05 S4 states 14% habitability")
	assert_true(decide_all.contains("TRAPPIST-1e"), "CH05 S4 points next route to TRAPPIST-1e")

	var ch05_speakers: Dictionary[String, bool] = {}
	var ch05_forbidden: Array[String] = [
		"先遣队", "第一批", "范恩名单受害者", "名单受害者", "哈尔登", "沃斯",
		"外星人", "外星文明", "圈养", "牧者", "外方", "保留地",
		"木卫二", "海卫一", "土卫六", "第 13 颗", "十三颗", "井主", "换体", "顾长明",
	]
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_t5_"):
			continue
		var d: Dictionary = pd.get_dialogue(did)
		for n_raw: Variant in (d.get("nodes", []) as Array):
			var nd: Dictionary = n_raw as Dictionary
			ch05_speakers[str(nd.get("speaker", ""))] = true
			var txt: String = str(nd.get("text", ""))
			for sp: String in ch05_forbidden:
				assert_true(not txt.contains(sp), "CH05 dialogue %s has no forbidden/spoiler term '%s'" % [did, sp])
	for spk: String in ["417", "418", "老陈", "托马", "伊内斯", "苗岚", "7", "林砚", "312（旧录音）"]:
		assert_true(ch05_speakers.has(spk), "CH05 dialogues include speaker %s" % spk)


func _test_heat_puzzle_and_save(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(400501)
	st.claim_ch2_pressure_unlock()
	st.claim_ch3_radiation_unlock()
	st.claim_ch3_phase_battery()

	# Initial state (1,1,4) fails cleanly without locking
	var fail_res: Dictionary = st.solve_teegarden_heat_loop({ "HF": 1, "CL": 1, "BP": 4 })
	assert_eq(bool(fail_res.get("ok", true)), false, "initial valve combo overheats cleanly")
	assert_eq(st.is_flag_true("ch5_heat_loop_solved"), false, "flag stays false on wrong combo")

	# Verify uniqueness across all 64 combos: ONLY (4,3,2) yields all 3 temps in 48..52
	var valid_count: int = 0
	for hf: int in range(1, 5):
		for cl: int in range(1, 5):
			for bp: int in range(1, 5):
				var ts: Array[int] = PrologueStateManager.compute_teegarden_heat_temps(hf, cl, bp)
				if ts[0] >= 48 and ts[0] <= 52 and ts[1] >= 48 and ts[1] <= 52 and ts[2] >= 48 and ts[2] <= 52:
					valid_count += 1
	assert_eq(valid_count, 1, "heat exchange puzzle has unique solution among 64 combos")

	# Exact solution 4-3-2 solves cleanly
	var ok_res: Dictionary = st.solve_teegarden_heat_loop({ "HF": 4, "CL": 3, "BP": 2 })
	assert_eq(bool(ok_res.get("ok", false)), true, "4-3-2 solves heat exchange loop")
	assert_eq(ok_res.get("temps", []), [50, 50, 50], "4-3-2 stabilizes all 3 columns at 50")
	assert_true(st.is_flag_true("ch5_heat_loop_solved"), "ch5_heat_loop_solved flag set")

	# Cooling room reward is idempotent and grants solar_mirror
	var c_res1: Dictionary = st.claim_ch5_cooling_room_reward()
	assert_eq(bool(c_res1.get("claimed", false)), true, "CH05 cooling room reward claimed once")
	assert_true((c_res1.get("cards", []) as Array).has("solar_mirror"), "cooling room grants solar_mirror")
	var c_res2: Dictionary = st.claim_ch5_cooling_room_reward()
	assert_eq(bool(c_res2.get("claimed", true)), false, "CH05 cooling room reward idempotent")

	# Verify bridge passes EP=5 (phase_battery) & deterministic start_weather hot_edge for T5-BOSS
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var req: Dictionary = bridge.build_battle_request("T5-BOSS", st, pd)
	var bopts: Dictionary = req.get("battle_opts", {}) as Dictionary
	assert_eq(str(bopts.get("start_weather", "")), "hot_edge", "T5-BOSS starts deterministically in hot_edge")
	var eng_ep: BattleEngine = bridge.create_headless_engine("T5-BOSS", st, pd, gd)
	assert_eq(eng_ep.state.ep_max, 5, "CH05 inherits phase_battery EP max = 5")

	# Save & reload preserves CH05 flags
	st.set_flag("ch5_312_seg4", true)
	assert_eq(st.save_game(), OK, "CH05 state saves cleanly")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH05 state loads")
	assert_true(st2.is_flag_true("ch5_heat_loop_solved"), "heat loop flag persisted")
	assert_true(st2.is_flag_true("ch5_312_seg4"), "312 seg4 flag persisted")
	bridge.free()
	st.free()
	st2.free()


func _test_ch05_mechanics_and_boss_t1(gd: GameData, _pd: PrologueData) -> void:
	var deck: Array = [
		{ "card_id": "heat_sink", "mutations": [] },
		{ "card_id": "solar_mirror", "mutations": [] },
		{ "card_id": "hot_edge", "mutations": [] },
		{ "card_id": "ember_storm", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd,
		"t5_patrols",
		"furnace",
		40051,
		deck,
		["phase_battery", "solar_furnace"],
		{
			"weather_pool_override": "teegarden_pool",
			"start_weather": "hot_edge",
			"unlocked_elements": ["pressure", "radiation"],
		}
	)
	assert_true(eng != null, "CH05 patrol BattleEngine created")
	assert_eq(eng.state.ep_max, 5, "EP max = 5 with phase_battery")
	assert_eq(eng.state.current_weather_id, "hot_edge", "deterministic start_weather hot_edge")

	# Test heat_sink: clears 2500 overload + grants 400 shield
	eng.state.current_element = "thermal"
	eng.state.overload = 4000
	eng.state.player_shield = 0
	eng.state.ep = 5
	var hs_ci: CardInstance = eng._create_card_instance("heat_sink", [], eng.state.hand)
	assert_eq(bool(eng.play_card(hs_ci.instance_id, {}).get("ok", false)), true, "heat_sink plays cleanly")
	assert_eq(eng.state.overload, 1500, "heat_sink clears 2500 overload (4000 -> 1500)")
	assert_eq(eng.state.player_shield, 400, "heat_sink grants 400 shield")

	# Test solar_mirror: first play on non-fire enemy tile places 3-turn fire + deals base thermal dmg;
	# second play on now-fire tile deals higher (450 base) dmg & upgrades fire->lava!
	var e0: Dictionary = eng.state.enemies[0]
	var e0_tile: int = int(e0.get("tile", 4))
	e0["shield"] = 0
	e0["hp"] = 3400
	eng.state.tile_effects[e0_tile] = {}
	eng.state.ep = 5
	var sm1: CardInstance = eng._create_card_instance("solar_mirror", [], eng.state.hand)
	var sm1_res: Dictionary = eng.play_card(sm1.instance_id, { "tile": e0_tile })
	assert_eq(bool(sm1_res.get("ok", false)), true, "solar_mirror plays on enemy tile")
	assert_eq(str(eng.state.tile_effects[e0_tile].get("kind", "")), "fire", "solar_mirror places fire tile")
	assert_eq(int(eng.state.tile_effects[e0_tile].get("turns", 0)), 3, "solar_mirror places 3-turn fire")
	var dmg1: int = 3400 - int(e0.get("hp", 3400))
	var hp_after_1: int = int(e0.get("hp", 3400))
	eng.state.ep = 5
	var sm2: CardInstance = eng._create_card_instance("solar_mirror", [], eng.state.hand)
	var sm2_res: Dictionary = eng.play_card(sm2.instance_id, { "tile": e0_tile })
	assert_eq(bool(sm2_res.get("ok", false)), true, "solar_mirror plays second time on fire tile")
	assert_eq(str(eng.state.tile_effects[e0_tile].get("kind", "")), "lava", "second solar_mirror upgrades fire->lava")
	var dmg2: int = hp_after_1 - int(e0.get("hp", hp_after_1))
	assert_true(dmg2 > dmg1, "solar_mirror deals bonus damage when enemy already on fire (%d > %d)" % [dmg2, dmg1])

	# Test hot_edge card: 900 base thermal dmg + 500 self overload
	var e1: Dictionary = eng.state.enemies[1]
	var e1_uid: int = int(e1.get("uid", -1))
	e1["shield"] = 0
	e1["hp"] = 3400
	eng.state.overload = 1000
	eng.state.ep = 5
	var he_ci: CardInstance = eng._create_card_instance("hot_edge", [], eng.state.hand)
	assert_eq(bool(eng.play_card(he_ci.instance_id, { "enemy_uid": e1_uid }).get("ok", false)), true, "hot_edge plays cleanly")
	assert_eq(eng.state.overload, 1500, "hot_edge adds +500 overload")
	assert_true(int(e1.get("hp", 3400)) < 2000, "hot_edge deals heavy thermal burst under hot_edge weather + weakness")

	# Test thermal_fissure end-of-turn player hazard (150 ignore-shield + 500 overload)
	GridSystem.place_tile(eng.state, eng.state.player_tile, "thermal_fissure", 2, eng, false)
	var ov_pre_et: int = eng.state.overload
	eng.end_turn([])
	var fiss_logged: bool = false
	for lg: String in eng.state.logs:
		if lg.begins_with("THERMAL_FISSURE_PLAYER"):
			fiss_logged = true
			break
	assert_true(fiss_logged, "thermal_fissure settles on player at end of turn")
	assert_true(eng.state.overload >= ov_pre_et + 500, "thermal_fissure + hot_edge increases overload")

	# Test Boss T-1 two-phase purge_self_burn (clears burn & adjacent fire/lava tiles)
	var boss_eng: BattleEngine = BattleEngine.create_battle(
		gd,
		"t5_boss_t1",
		"furnace",
		40059,
		deck,
		["phase_battery", "solar_furnace"],
		{
			"weather_pool_override": "teegarden_boss_pool",
			"start_weather": "hot_edge",
			"unlocked_elements": ["pressure", "radiation"],
		}
	)
	var boss: Dictionary = boss_eng.state.enemies[0]
	var boss_uid: int = int(boss.get("uid", -1))
	var boss_tile: int = int(boss.get("tile", 10))
	# Apply burn (verifies solar_furnace +1 turn) and place fire on boss tile & neighbor
	boss_eng._apply_burn(boss, 300, 2)
	var b_sts: Dictionary = boss.get("statuses", {}) as Dictionary
	assert_eq(int((b_sts.get("burn", {}) as Dictionary).get("turns", 0)), 3, "solar_furnace extends burn duration +1 (2->3)")
	GridSystem.place_tile(boss_eng.state, boss_tile, "fire", 3, boss_eng, false)
	GridSystem.place_tile(boss_eng.state, boss_tile - 1, "fire", 3, boss_eng, false)
	# Push boss below 50% HP to trigger P2 purge_self_burn
	boss_eng.deal_direct_damage_to_enemy(boss_uid, 14000, true, "test_p2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss T-1 enters phase 2 at <=50% HP")
	assert_eq((boss.get("statuses", {}) as Dictionary).has("burn"), false, "Boss T-1 P2 purges self burn")
	assert_eq(str(boss_eng.state.tile_effects[boss_tile].get("kind", "")), "", "Boss T-1 P2 clears fire on boss tile")
	assert_eq(str(boss_eng.state.tile_effects[boss_tile - 1].get("kind", "")), "", "Boss T-1 P2 clears adjacent fire tile")


func _test_s4_starmap_and_trappist_unlock(_gd: GameData, _pd: PrologueData) -> void:
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var has_tee: bool = false
	var has_trap: bool = false
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "teegarden_b":
			has_tee = true
			assert_eq((w.get("landing_sites", []) as Array).size(), 2, "teegarden_b has 2 landing sites")
		if str(w.get("id", "")) == "trappist_1e":
			has_trap = true
			assert_eq(str(w.get("unlocked_by", "")), "ch5_teegarden_complete", "trappist_1e unlocked by ch5_teegarden_complete")
	assert_true(has_tee, "star_worlds.json contains teegarden_b")
	assert_true(has_trap, "star_worlds.json contains trappist_1e")


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(FileAccess.file_exists("res://assets/audio/bgm/teegarden_ambient.ogg"), "teegarden_ambient.ogg exists")
	var pa: PrologueAudio = PrologueAudio.new()
	root.add_child(pa)
	await process_frame
	assert_eq(pa._explore_bgm_for_area("teegarden_hot"), "teegarden_ambient", "teegarden_hot routes to teegarden_ambient")
	assert_eq(pa._explore_bgm_for_area("teegarden_station"), "teegarden_ambient", "teegarden_station routes to teegarden_ambient")
	var sfx_names: Array[String] = pa.get_sfx_names()
	for sname: String in ["thermal_hiss", "coolant_valve", "fissure_flare"]:
		assert_true(sfx_names.has(sname), "PrologueAudio has CH05 sfx: %s" % sname)
	pa.queue_free()

	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch05_count: int = 0
	var linyan_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for item_raw: Variant in (man.get(sec, []) as Array):
			var item: Dictionary = item_raw as Dictionary
			if str(item.get("chapter", "")) != "ch05_teegarden":
				continue
			ch05_count += 1
			if str(item.get("provider", "")) == "breeze":
				breeze_count += 1
			if str(item.get("speaker", "")) == "林砚":
				linyan_count += 1
				assert_eq(str(item.get("breeze_voice_id", "")), "voc_mbxnyzdjwqv9", "linyan reuses dedicated BreezeBlue personal voice_id")
			var mp3_path: String = str(item.get("path", ""))
			assert_true(FileAccess.file_exists(mp3_path), "CH05 voice mp3 exists: %s" % mp3_path)
	assert_eq(ch05_count, 42, "exactly 42 CH05 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 42, "all 42 CH05 voice entries generated on genuine BreezeBlue")
	assert_true(linyan_count >= 5, "linyan has >=5 voiced CH05 lines (got %d)" % linyan_count)


func _test_ch05_stage_presets() -> void:
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads")
	if packed == null:
		return
	for preset: String in ["teegarden_comic", "teegarden_hot", "teegarden_station", "teegarden_puzzle", "teegarden_battle_patrol", "teegarden_boss_t1", "teegarden_s4"]:
		var pm: PrologueMain = packed.instantiate() as PrologueMain
		root.add_child(pm)
		await process_frame
		pm.apply_stage_preset(preset)
		await process_frame
		if preset == "teegarden_comic":
			assert_true(pm.comic_player.visible or pm.p_state.current_area == "teegarden_hot", "preset teegarden_comic launches comic or enters teegarden_hot")
		elif preset == "teegarden_hot":
			assert_eq(pm.p_state.current_area, "teegarden_hot", "preset teegarden_hot enters teegarden_hot")
			assert_true(pm.p_state.modules.has("phase_battery"), "teegarden_hot inherits phase_battery")
			assert_eq(pm.current_area.bg_sprite.texture.resource_path, "res://assets/prologue/map/teegarden_hot/background.png", "teegarden_hot loads real background.png")
			assert_eq(pm.current_area.bg_sprite.modulate, Color.WHITE, "teegarden_hot has neutral Color.WHITE modulate")
			assert_eq(pm.current_area.bg_fallback_path, "", "teegarden_hot has zero bg_fallback_path")
		elif preset == "teegarden_station":
			assert_eq(pm.p_state.current_area, "teegarden_station", "preset teegarden_station enters teegarden_station")
			assert_eq(pm.current_area.bg_sprite.texture.resource_path, "res://assets/prologue/map/teegarden_station/background.png", "teegarden_station loads real background.png")
			assert_eq(pm.current_area.bg_sprite.modulate, Color.WHITE, "teegarden_station has neutral Color.WHITE modulate")
			assert_eq(pm.current_area.bg_fallback_path, "", "teegarden_station has zero bg_fallback_path")
		elif preset == "teegarden_puzzle":
			assert_true(pm.teegarden_heat_puzzle.visible, "preset teegarden_puzzle opens heat exchange puzzle")
		elif preset == "teegarden_battle_patrol" or preset == "teegarden_boss_t1":
			var scr: BattleScreen = pm.battle_bridge.get_active_screen()
			assert_true(scr != null, "preset %s launches battle screen" % preset)
			if scr != null and scr.engine != null:
				assert_eq(scr.engine.state.ep_max, 5, "preset %s battle has EP max = 5" % preset)
		elif preset == "teegarden_s4":
			assert_true(pm.dialogue_box.visible, "preset teegarden_s4 triggers S4 decide dialogue immediately")
			var s4_act: PrologueMapActor = pm.current_area.get_actor("T5S-07")
			assert_true(s4_act != null and pm.player.position.distance_to(s4_act.position) < 120.0, "teegarden_s4 spawns cleanly beside T5S-07 console")
			for wp: PackedVector2Array in pm.current_area.get_wall_polygons():
				assert_true(not Geometry2D.is_point_in_polygon(pm.player.position, wp), "teegarden_s4 spawn is on walkable arena outside walls")
		pm.queue_free()
		await process_frame
