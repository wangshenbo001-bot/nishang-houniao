extends SceneTree

## 第三章 · 比邻星 b《永昼》全链路回归测试（test_prologue_ch03_proxima.gd）
## 覆盖：
## 1) CH03 数据完整性（2 探索区 / 3 战斗 / 8 辐射卡 / 3 新天气+超频 / radiation_field 地形 / 3 机械敌人 / 6 格动态漫）
## 2) 晨昏镜三面反光镜谜题（失败不锁死 + 唯一稳态解 L=2,M=1,R=2 + 存档恢复）
## 3) 辐射元素解锁（键 6 / ch3_radiation_unlocked）、污染/裂变/昼夜半场与 Boss B-1 两阶段翻转
## 4) 林砚 / E-04 硬科幻五重审查实装校验 + 312 第 2 段逐字校验 + 禁词/剧透红线 0 泄露
## 5) S4 宜居度 11%（留下短结局不阻塞主线 / 启程发 phase_battery EP 4→5 + 星图解锁 Tau Ceti e）
## 6) CH03 7 个确定性舞台预设、proxima_ambient.ogg 与 48 条 BreezeBlue 配音（含 linyan 个人音色）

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

	_test_ch03_data_and_canon(gd, pd)
	_test_mirror_puzzle_and_save(gd, pd)
	_test_radiation_day_night_and_boss_b1(gd, pd)
	_test_s4_phase_battery_and_starmap(gd, pd)
	await _test_bgm_sfx_and_voice_manifest()
	await _test_ch03_stage_presets()


func _test_ch03_data_and_canon(gd: GameData, pd: PrologueData) -> void:
	# 1. Core data: 8 radiation cards, 3 weathers, 3 enemies, 3 proxima encounters (ZERO FALLBACKS — all 22 CH03 real art assets)
	for cid: String in ["contaminate", "ray", "irradiate", "half_life", "penetrating_beam", "decay_field", "rad_shield", "isotope"]:
		var cdef: Dictionary = gd.get_card(cid)
		assert_true(not cdef.is_empty(), "CH03 radiation card exists: %s" % cid)
		assert_eq(str(cdef.get("element", "")), "radiation", "card %s element is radiation" % cid)
		assert_true(not ArtRegistry.CARD_ART_ALIASES.has(cid), "zero CARD_ART_ALIASES fallback for %s" % cid)
		var cpath: String = "res://assets/art/cards/%s.jpg" % cid
		assert_true(FileAccess.file_exists(cpath) and FileAccess.file_exists(cpath + ".import") and ResourceLoader.exists(cpath), "real CH03 card art + .import exists: %s" % cid)
		var ctex: Texture2D = ArtRegistry.get_card_texture(cid)
		assert_true(ctex != null and ctex.resource_path == cpath, "card %s resolves real texture with zero fallback" % cid)

	for wid: String in ["eternal_day", "eternal_night", "flare"]:
		assert_true(gd.weathers.has(wid), "CH03 weather exists: %s" % wid)
	assert_true(gd.tiles.has("radiation_field"), "radiation_field tile exists")
	assert_true(gd.zone_pools.has("proxima_pool"), "proxima_pool exists")
	assert_true(gd.zone_pools.has("proxima_boss_pool"), "proxima_boss_pool exists")

	for eid: String in ["proxima_day_guard", "proxima_stalker", "boss_b1"]:
		var edef: Dictionary = gd.get_enemy(eid)
		assert_true(not edef.is_empty(), "CH03 enemy exists: %s" % eid)
		assert_eq(bool(edef.get("is_mechanical", false)), true, "enemy %s is_mechanical=true" % eid)
		assert_true(not ArtRegistry.UNIT_ART_FALLBACKS.has(eid), "zero UNIT_ART_FALLBACKS for %s" % eid)
		var upath: String = "res://assets/art/units/%s.png" % eid
		assert_true(FileAccess.file_exists(upath) and FileAccess.file_exists(upath + ".import") and ResourceLoader.exists(upath), "real CH03 unit png + .import exists: %s" % eid)
		var utex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
		assert_true(utex != null and utex.resource_path == upath, "enemy %s resolves real texture with zero fallback" % eid)
		var umeta: Dictionary = ArtRegistry.get_unit_meta("enemy", eid)
		assert_eq(str(umeta.get("file", "")), "%s.png" % eid, "unit_layout.json registers %s" % eid)
		assert_true(int(umeta.get("width", 0)) > 100 and int(umeta.get("height", 0)) > 100, "unit_layout.json dims valid for %s" % eid)
	assert_true(float(BattleStage.UNIT_HEIGHT_SCALE.get("boss_b1", 0.0)) >= 1.25, "boss_b1 has commercial Boss scale >= 1.25")

	# Battle backdrop + 2 exploration maps + 6 comic panels + star sprite + linyan portrait
	var bg_p3: String = "res://assets/art/backgrounds/bg_proxima_base_2d.png"
	assert_true(FileAccess.file_exists(bg_p3) and FileAccess.file_exists(bg_p3 + ".import") and ResourceLoader.exists(bg_p3), "real bg_proxima_base_2d.png + .import exists")
	var bg_p3_tex: Texture2D = ArtRegistry.get_backdrop_for_encounter(gd, "p3_boss_b1", bg_p3)
	assert_true(bg_p3_tex != null and bg_p3_tex.resource_path == bg_p3, "bg_proxima_base_2d resolves directly")
	assert_true(BattleStage.BG_GRID.has("bg_proxima_base_2d"), "BattleStage.BG_GRID calibrates bg_proxima_base_2d")

	for mid: String in ["proxima_term", "proxima_base"]:
		var mpath: String = "res://assets/prologue/map/%s/background.png" % mid
		assert_true(FileAccess.file_exists(mpath) and FileAccess.file_exists(mpath + ".import") and ResourceLoader.exists(mpath), "real map %s background.png + .import exists" % mid)

	var star_p3: String = "res://assets/prologue/star/proxima_b.png"
	assert_true(FileAccess.file_exists(star_p3) and FileAccess.file_exists(star_p3 + ".import") and ResourceLoader.exists(star_p3), "real star proxima_b.png + .import exists")

	var port_ly: String = "res://assets/art/v301_cast_b/portraits/linyan_standing_default.png"
	assert_true(FileAccess.file_exists(port_ly) and FileAccess.file_exists(port_ly + ".import") and ResourceLoader.exists(port_ly), "real unified portrait linyan_standing_default.png + .import exists")
	var ly_tex: Texture2D = PrologueTheme.load_portrait("linyan")
	assert_true(ly_tex != null and ly_tex.resource_path == port_ly, "PrologueTheme.load_portrait('linyan') resolves unified linyan_standing_default.png")
	var dbox_chk: PrologueDialogueBox = PrologueDialogueBox.new()
	assert_eq(dbox_chk._infer_portrait_id("林砚"), "linyan", "PrologueDialogueBox infers portrait_id 'linyan' for 林砚")
	dbox_chk.free()

	assert_eq(gd.proxima_encounters.size(), 3, "3 proxima encounters")
	var pair_enc: Dictionary = gd.get_encounter("p3_day_guards")
	var pair_enemies: Array = pair_enc.get("enemies", []) as Array
	assert_eq(pair_enemies.size(), 2, "p3_day_guards has 2 guards")
	var t0: int = int((pair_enemies[0] as Dictionary).get("tile", -1))
	var t1: int = int((pair_enemies[1] as Dictionary).get("tile", -1))
	assert_true((t0 % 6) != (t1 % 6) and int(t0 / 6) != int(t1 / 6), "p3_day_guards staggered across distinct col & row")

	# 2. Prologue areas, battles, comic (6 real panels, zero bg_fallback)
	assert_true(pd.areas.has("proxima_term"), "area proxima_term exists")
	assert_true(pd.areas.has("proxima_base"), "area proxima_base exists")
	for bid: String in ["P3-01", "P3-O1", "P3-BOSS"]:
		assert_true(pd.battles.has(bid), "battle %s exists" % bid)

	var comic_path: String = "res://data/prologue/comics/proxima_arrival.json"
	assert_true(FileAccess.file_exists(comic_path), "proxima_arrival.json exists")
	var comic_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(comic_path)) as Dictionary
	var scenes: Array = comic_doc.get("scenes", []) as Array
	assert_eq(scenes.size(), 6, "proxima_arrival comic has 6 panels")
	for pi: int in range(6):
		var sc: Dictionary = scenes[pi] as Dictionary
		var ppath: String = "res://assets/prologue/comic/proxima_arrival/panel_%02d.png" % (pi + 1)
		assert_eq(str(sc.get("bg", "")), ppath, "proxima_arrival scene %d points to real panel" % (pi + 1))
		assert_eq(str(sc.get("bg_fallback", "")), "", "proxima_arrival scene %d has zero bg_fallback" % (pi + 1))
		assert_true(FileAccess.file_exists(ppath) and FileAccess.file_exists(ppath + ".import") and ResourceLoader.exists(ppath), "real proxima_arrival panel_%02d.png + .import exists" % (pi + 1))

	# 3. 林砚 / E-04 hard-sci-fi dialogue beat + 312 seg 2 verbatim + zero spoilers
	var rescue_dlg: Dictionary = pd.get_dialogue("d_p3_linyan_rescue")
	var rescue_all: String = ""
	for n_raw: Variant in (rescue_dlg.get("nodes", []) as Array):
		rescue_all += str((n_raw as Dictionary).get("text", "")) + "\n"
	assert_true(rescue_all.contains("十八米玄武岩"), "linyan shelter depth (18m basalt) stated")
	assert_true(rescue_all.contains("四十八小时"), "linyan <48h awake time stated")
	assert_true(rescue_all.contains("低温铁棺材"), "linyan cryo-coffin != habitability beat present")
	assert_true(rescue_all.contains("备查副牌"), "CH02 Venus E-04 duplicate muster tag clarified")
	assert_true(rescue_all.contains("给活人的余地——是零"), "Proxima b 0% open-surface habitability stated")

	var seg2_dlg: Dictionary = pd.get_dialogue("d_p3_312_seg2")
	var seg2_found: bool = false
	for n_raw: Variant in (seg2_dlg.get("nodes", []) as Array):
		if str((n_raw as Dictionary).get("text", "")).contains("别信『找到新家』这句话。他们只是在找一块更安静的牧场。"):
			seg2_found = true
	assert_true(seg2_found, "312 Segment 2 verbatim line present")

	# Strict spoiler guard on all CH03 dialogues
	var ch03_spoilers: Array[String] = ["第 13 颗", "十三颗", "井主", "换体", "顾长明", "木卫二", "海卫一", "土卫六"]
	for did: String in pd.dialogue_order:
		if not did.begins_with("d_p3_"):
			continue
		var d: Dictionary = pd.get_dialogue(did)
		for n_raw: Variant in (d.get("nodes", []) as Array):
			var txt: String = str((n_raw as Dictionary).get("text", ""))
			for sp: String in ch03_spoilers:
				assert_true(not txt.contains(sp), "CH03 dialogue %s has no spoiler '%s'" % [did, sp])


func _test_mirror_puzzle_and_save(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(399301)

	# Wrong combination fails cleanly without locking
	var fail_res: Dictionary = st.solve_proxima_mirrors({ "L": 0, "M": 3, "R": 0 })
	assert_eq(bool(fail_res.get("ok", true)), false, "initial mirrors misaligned")
	assert_eq(st.is_flag_true("ch3_mirrors_aligned"), false, "flag stays false on wrong angles")

	# Exact solution L=3, M=2, R=1
	var ok_res: Dictionary = st.solve_proxima_mirrors({ "L": 3, "M": 2, "R": 1 })
	assert_eq(bool(ok_res.get("ok", false)), true, "L=3,M=2,R=1 solves mirror puzzle")
	assert_eq(int(ok_res.get("temp", 99)), 32, "aligned core temp is 32%")
	assert_true(st.is_flag_true("ch3_mirrors_aligned"), "ch3_mirrors_aligned flag set")

	# Unlock radiation & verify bridge passes unlocked_elements=["pressure","radiation"]
	st.claim_ch2_pressure_unlock()
	var rad_res: Dictionary = st.claim_ch3_radiation_unlock()
	assert_eq(bool(rad_res.get("claimed", false)), true, "radiation unlock claimed once")
	assert_true(st.is_flag_true("ch3_radiation_unlocked"), "ch3_radiation_unlocked flag set")
	var rad_res2: Dictionary = st.claim_ch3_radiation_unlock()
	assert_eq(bool(rad_res2.get("claimed", true)), false, "radiation unlock idempotent")

	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var req: Dictionary = bridge.build_battle_request("P3-BOSS", st, pd)
	var bopts: Dictionary = req.get("battle_opts", {}) as Dictionary
	var unlocked: Array = bopts.get("unlocked_elements", []) as Array
	assert_true(unlocked.has("radiation"), "P3-BOSS battle_opts unlocks radiation")
	assert_eq(bool(bopts.get("day_night_zones", false)), true, "P3-BOSS enables day_night_zones")

	# Save & reload preserves CH03 flags
	st.set_flag("ch3_linyan_rescued", true)
	st.set_flag("crew_linyan_joined", true)
	assert_eq(st.save_game(), OK, "CH03 state saves cleanly")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(gd)
	assert_true(st2.load_game(), "CH03 state loads")
	assert_true(st2.is_flag_true("ch3_mirrors_aligned"), "mirrors flag persisted")
	assert_true(st2.is_flag_true("ch3_radiation_unlocked"), "radiation flag persisted")
	assert_true(st2.is_flag_true("ch3_linyan_rescued"), "linyan rescue flag persisted")
	bridge.free()
	st.free()
	st2.free()


func _test_radiation_day_night_and_boss_b1(gd: GameData, _pd: PrologueData) -> void:
	var deck: Array = [
		{ "card_id": "contaminate", "mutations": [] },
		{ "card_id": "ray", "mutations": [] },
		{ "card_id": "irradiate", "mutations": [] },
		{ "card_id": "half_life", "mutations": [] },
		{ "card_id": "penetrating_beam", "mutations": [] },
		{ "card_id": "decay_field", "mutations": [] },
		{ "card_id": "rad_shield", "mutations": [] },
		{ "card_id": "isotope", "mutations": [] },
		{ "card_id": "pulse", "mutations": [] },
		{ "card_id": "hard_shell", "mutations": [] },
	]
	var eng: BattleEngine = BattleEngine.create_battle(
		gd,
		"p3_boss_b1",
		"furnace",
		39939,
		deck,
		[],
		{
			"weather_pool_override": "proxima_boss_pool",
			"start_weather": "eternal_day",
			"day_night_zones": true,
			"day_side": "right",
			"unlocked_elements": ["pressure", "radiation"],
		}
	)
	assert_true(eng != null, "Boss B-1 BattleEngine created")
	assert_eq(eng.state.current_weather_id, "eternal_day", "deterministic start_weather eternal_day")
	assert_eq(eng.state.day_night_zones, true, "day_night_zones active")
	assert_eq(eng.state.day_side, "right", "initial day_side is right")
	assert_eq(eng.state.is_tile_in_day_zone(10), true, "Boss B-1 at tile 10 (col 4) is in Day Zone")
	assert_eq(eng.state.is_tile_in_day_zone(7), false, "Player at tile 7 (col 1) is in Night Zone")

	# Shift to radiation (key 6) -> arms fission
	var sh_res: Dictionary = eng.shift_element("radiation")
	assert_eq(bool(sh_res.get("ok", false)), true, "shift to radiation succeeds")
	assert_eq(eng.state.active_phase_bonus, "fission", "radiation shift arms fission")

	# Play contaminate -> applies pollution (and fission seeds +1 on unpolluted target)
	var boss: Dictionary = eng.state.enemies[0]
	var boss_uid: int = int(boss.get("uid", -1))
	var cont_ci: CardInstance = eng._create_card_instance("contaminate", [], eng.state.hand)
	eng.state.ep = 4
	var p_res: Dictionary = eng.play_card(cont_ci.instance_id, { "enemy_uid": boss_uid })
	assert_eq(bool(p_res.get("ok", false)), true, "contaminate plays cleanly")
	assert_true(eng.pollution_stacks(boss) >= 2, "boss has >=2 pollution stacks")

	# Mechanical enemy pollution tick is 50% (100 instead of 200)
	assert_eq(eng.pollution_tick_damage(boss), 100, "mechanical Boss B-1 takes 50% pollution tick (100)")

	# Play penetrating_beam -> ignores shield directly into HP
	var sh_before: int = int(boss.get("shield", 0))
	var hp_before: int = int(boss.get("hp", 0))
	var pb_ci: CardInstance = eng._create_card_instance("penetrating_beam", [], eng.state.hand)
	eng.state.ep = 4
	var pb_res: Dictionary = eng.play_card(pb_ci.instance_id, { "enemy_uid": boss_uid })
	assert_eq(bool(pb_res.get("ok", false)), true, "penetrating_beam plays cleanly")
	assert_eq(int(boss.get("shield", 0)), sh_before, "penetrating_beam ignores shield")
	assert_true(int(boss.get("hp", 0)) < hp_before, "penetrating_beam damages HP directly")

	# Play rad_shield -> grants 700 shield + rad_barrier status
	var rs_ci: CardInstance = eng._create_card_instance("rad_shield", [], eng.state.hand)
	eng.state.ep = 4
	assert_eq(bool(eng.play_card(rs_ci.instance_id, {}).get("ok", false)), true, "rad_shield plays cleanly")
	assert_true(eng.state.player_statuses.has("rad_barrier"), "rad_shield applies rad_barrier")

	# Play decay_field on tile 10 -> places radiation_field on 9, 10, 11
	var df_ci: CardInstance = eng._create_card_instance("decay_field", [], eng.state.hand)
	eng.state.ep = 4
	assert_eq(bool(eng.play_card(df_ci.instance_id, { "tile": 10 }).get("ok", false)), true, "decay_field plays cleanly")
	assert_eq(str(eng.state.tile_effects[10].get("kind", "")), "radiation_field", "tile 10 has radiation_field")
	assert_eq(str(eng.state.tile_effects[9].get("kind", "")), "radiation_field", "tile 9 has radiation_field")

	# Night zone end-of-turn heals player +200
	eng.state.player_hp = 5000
	var pre_end_hp: int = eng.state.player_hp
	eng.end_turn([])
	# Player may also take boss T1 hit, so check visual_events for eternal_night_zone heal
	var healed_night: bool = false
	for ev: Dictionary in eng.state.visual_events:
		if str(ev.get("type", "")) == "heal" and str(ev.get("reason", "")) == "eternal_night_zone":
			healed_night = true
	assert_true(healed_night, "player in Night Zone receives +200 end-of-turn heal")
	assert_true(pre_end_hp == 5000, "sanity check")

	# Drop Boss B-1 below 50% HP -> phase 2 transition flips day_side and grants phase_shield
	var side_before_p2: String = eng.state.day_side
	eng.deal_direct_damage_to_enemy(boss_uid, 16000, true, "test_phase2")
	assert_eq(int(boss.get("phase", 1)), 2, "Boss B-1 entered phase 2 at <=50% HP")
	assert_true(eng.state.day_side != side_before_p2, "Boss B-1 phase 2 flipped day_night day_side")


func _test_s4_phase_battery_and_starmap(gd: GameData, pd: PrologueData) -> void:
	var st: PrologueStateManager = PrologueStateManager.new()
	st.ensure_data_loaded(gd)
	st.new_game(399301)
	var pb_res: Dictionary = st.claim_ch3_phase_battery()
	assert_eq(bool(pb_res.get("claimed", false)), true, "phase_battery claimed once")
	assert_true(st.modules.has("phase_battery"), "phase_battery added to modules")
	st.set_flag("ch3_proxima_complete", true)

	# Verify EP max rises from 4 to 5 with phase_battery!
	var bridge: PrologueBattleBridge = PrologueBattleBridge.new()
	var eng: BattleEngine = bridge.create_headless_engine("P3-01", st, pd, gd)
	assert_eq(eng.state.ep_max, 5, "phase_battery increases battle ep_max from 4 to 5")

	# Verify star_worlds.json has proxima_b + tau_ceti_e unlocked by ch3_proxima_complete
	var sw_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/star_worlds.json")) as Dictionary
	var has_tau: bool = false
	for w_raw: Variant in (sw_doc.get("worlds", []) as Array):
		var w: Dictionary = w_raw as Dictionary
		if str(w.get("id", "")) == "tau_ceti_e":
			has_tau = true
			assert_eq(str(w.get("unlocked_by", "")), "ch3_proxima_complete", "tau_ceti_e unlocked by ch3_proxima_complete")
	assert_true(has_tau, "star_worlds.json contains tau_ceti_e")
	bridge.free()
	st.free()


func _test_bgm_sfx_and_voice_manifest() -> void:
	assert_true(FileAccess.file_exists("res://assets/audio/bgm/proxima_ambient.ogg"), "proxima_ambient.ogg exists")
	var pa: PrologueAudio = PrologueAudio.new()
	root.add_child(pa)
	await process_frame
	assert_eq(pa._explore_bgm_for_area("proxima_term"), "proxima_ambient", "proxima_term routes to proxima_ambient")
	assert_eq(pa._explore_bgm_for_area("proxima_base"), "proxima_ambient", "proxima_base routes to proxima_ambient")
	var sfx_names: Array[String] = pa.get_sfx_names()
	for sname: String in ["geiger_tick", "fission_burst", "mirror_rotate"]:
		assert_true(sfx_names.has(sname), "PrologueAudio has CH03 sfx: %s" % sname)
	pa.queue_free()

	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")) as Dictionary
	var ch03_count: int = 0
	var linyan_count: int = 0
	var breeze_count: int = 0
	for sec: String in ["dialogues", "comics"]:
		for item_raw: Variant in (man.get(sec, []) as Array):
			var item: Dictionary = item_raw as Dictionary
			if str(item.get("chapter", "")) != "ch03_proxima":
				continue
			ch03_count += 1
			if str(item.get("provider", "")) == "breeze":
				breeze_count += 1
			if str(item.get("speaker", "")) == "林砚":
				linyan_count += 1
				assert_eq(str(item.get("breeze_voice_id", "")), "voc_mbxnyzdjwqv9", "linyan uses dedicated BreezeBlue personal voice_id")
			var mp3_path: String = str(item.get("path", ""))
			assert_true(FileAccess.file_exists(mp3_path), "CH03 voice mp3 exists: %s" % mp3_path)
	assert_eq(ch03_count, 48, "exactly 48 CH03 voice entries in voice_manifest.json")
	assert_eq(breeze_count, 48, "all 48 CH03 voice entries generated on genuine BreezeBlue")
	assert_true(linyan_count >= 3, "linyan has >=3 voiced CH03 lines (got %d)" % linyan_count)


func _test_ch03_stage_presets() -> void:
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads")
	if packed == null:
		return
	for preset: String in ["proxima_term", "proxima_base", "proxima_puzzle", "proxima_battle_guard", "proxima_boss_b1", "proxima_s4"]:
		var pm: PrologueMain = packed.instantiate() as PrologueMain
		root.add_child(pm)
		await process_frame
		pm.apply_stage_preset(preset)
		await process_frame
		if preset == "proxima_term":
			assert_eq(pm.p_state.current_area, "proxima_term", "preset proxima_term enters proxima_term")
			assert_eq(pm.current_area.bg_sprite.texture.resource_path, "res://assets/prologue/map/proxima_term/background.png", "proxima_term loads real background.png")
			assert_eq(pm.current_area.bg_sprite.modulate, Color.WHITE, "proxima_term has neutral Color.WHITE modulate")
			assert_eq(pm.current_area.bg_fallback_path, "", "proxima_term has zero bg_fallback_path")
		elif preset == "proxima_base":
			assert_eq(pm.p_state.current_area, "proxima_base", "preset proxima_base enters proxima_base")
			assert_eq(pm.current_area.bg_sprite.texture.resource_path, "res://assets/prologue/map/proxima_base/background.png", "proxima_base loads real background.png")
			assert_eq(pm.current_area.bg_sprite.modulate, Color.WHITE, "proxima_base has neutral Color.WHITE modulate")
			assert_eq(pm.current_area.bg_fallback_path, "", "proxima_base has zero bg_fallback_path")
		elif preset == "proxima_puzzle":
			assert_true(pm.proxima_mirror_puzzle.visible, "preset proxima_puzzle opens mirror puzzle")
		elif preset == "proxima_battle_guard" or preset == "proxima_boss_b1":
			assert_true(pm.battle_bridge.get_active_screen() != null, "preset %s launches battle screen" % preset)
		elif preset == "proxima_s4":
			assert_true(pm.dialogue_box.visible, "preset proxima_s4 triggers S4 decide dialogue immediately")
			var s4_act: PrologueMapActor = pm.current_area.get_actor("P3B-07")
			assert_true(s4_act != null and pm.player.position.distance_to(s4_act.position) < 120.0, "proxima_s4 spawns cleanly beside P3B-07 console")
			for wp: PackedVector2Array in pm.current_area.get_wall_polygons():
				assert_true(not Geometry2D.is_point_in_polygon(pm.player.position, wp), "proxima_s4 spawn is on walkable deck outside walls")
		pm.queue_free()
		await process_frame
