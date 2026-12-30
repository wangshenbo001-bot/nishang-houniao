extends SceneTree

## 第一章《赤沙》· S3 北极冰盖 + 播种机 A-7 无头测试
## 覆盖：S2 出口 → S3、冰桥（重力）、电梯、冰下湖、A-7 BOSS 数据（双弱点 / 两阶段 / 自爆倒计时）、
## 阶段切换后的沙暴周期 / 电磁瘫痪 / 无视护盾攻击、S3 收尾与存档。

const TEST_SAVE_PATH: String = "user://test_prologue_mars_s3_save.json"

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


func _drain_dialogue(main_node: PrologueMain, max_steps: int = 50) -> void:
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			break
		main_node.dialogue_box.advance_or_skip()
		await process_frame


## 推进到选项出现，点击第 idx 个选项（0 基）。
func _click_choice(main_node: PrologueMain, idx: int, max_steps: int = 50) -> bool:
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			return false
		if main_node.dialogue_box._choices_box.visible and main_node.dialogue_box._choices_box.get_child_count() > idx:
			var btn: Button = main_node.dialogue_box._choices_box.get_child(idx) as Button
			if btn != null:
				btn.pressed.emit()
			await process_frame
			return true
		main_node.dialogue_box.advance_or_skip()
		await process_frame
	return false


func _run_all() -> void:
	await process_frame
	_cleanup_save()
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "core data loads")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "data loads without validation errors (%s)" % str(pd_res.get("errors", [])))
	var pd: PrologueData = pd_res.get("data") as PrologueData
	if pd == null:
		return

	# ---------------- 1. 数据 ----------------
	assert_true(pd.areas.has("m3_polar"), "m3_polar area exists")
	var m3: Dictionary = pd.get_area("m3_polar")
	assert_eq(str(m3.get("name", "")), "火星 · 北极冰盖", "S3 display name")
	assert_eq((m3.get("hotspots", []) as Array).size(), 10, "m3_polar has 10 hotspots (incl. 5 gather nodes)")
	assert_true(pd.battles.has("M3-01"), "M3-01 battle exists")
	var b3: Dictionary = pd.get_battle("M3-01")
	assert_eq(str(b3.get("encounter_id", "")), "m3_seeder", "M3-01 encounter id")
	assert_eq(str((b3.get("battle_opts", {}) as Dictionary).get("backdrop_override", "")), "bg_mars_polar", "M3-01 backdrop")
	assert_true(bool((b3.get("battle_opts", {}) as Dictionary).get("sandstorm", false)), "M3-01 sandstorm enabled")

	assert_true(gd.enemies.has("boss_mars_seeder"), "boss_mars_seeder exists")
	var seeder: Dictionary = gd.get_enemy("boss_mars_seeder")
	assert_eq(int(seeder.get("hp", 0)), 18000, "seeder hp 18000")
	assert_eq(int(seeder.get("shield", 0)), 3000, "seeder shield 3000")
	assert_eq(str(seeder.get("weak", "")), "electromagnetic", "seeder weak to electromagnetic")
	assert_true((seeder.get("weak_extra", []) as Array).has("thermal"), "seeder also weak to thermal")
	assert_eq(str(seeder.get("resist", "")), "kinetic", "seeder resists kinetic")
	var p2: Dictionary = seeder.get("phase2", {}) as Dictionary
	assert_eq(int(p2.get("hp_pct", 0)), 60, "phase2 triggers at 60%")
	assert_eq(int(p2.get("sandstorm_period", 0)), 2, "phase2 sandstorm every 2 turns")
	assert_eq(str(p2.get("lock_element", "")), "electromagnetic", "phase2 paralyses electromagnetic")
	assert_eq(int(p2.get("self_destruct_turn", 0)), 10, "phase2 self-destruct from turn 10")
	assert_eq(int(p2.get("self_destruct_dmg", 0)), 800, "phase2 self-destruct 800")
	assert_true(pd.get_dialogue("d_m3_seeder").size() > 0, "seeder dialogue exists")
	assert_true(pd.get_dialogue("d_m3_elevator").size() > 0, "elevator dialogue exists")

	# S2 → S3 出口
	var m2: Dictionary = pd.get_area("m2_valles")
	var has_exit: bool = false
	for e: Variant in (m2.get("exits", []) as Array):
		if str((e as Dictionary).get("target_area", "")) == "m3_polar":
			has_exit = true
	assert_true(has_exit, "m2_valles has exit to m3_polar")

	# ---------------- 2. 区域场景 ----------------
	var s3_scene: PackedScene = load("res://src/prologue/scenes/areas/m3_polar.tscn") as PackedScene
	assert_true(s3_scene != null, "m3_polar.tscn loads")
	if s3_scene != null:
		var a: PrologueAreaBase = s3_scene.instantiate() as PrologueAreaBase
		root.add_child(a)
		await process_frame
		assert_eq(a.area_id, "m3_polar", "area_id m3_polar")
		assert_true(a.get_collision_polygon_count() >= 4, "m3 collisions exist")
		assert_true(a.get_actor("M3-01") != null and a.get_actor("M3-02") != null and a.get_actor("M3-04") != null, "S3 actors exist")
		assert_true(a.get_background_texture() != null, "S3 background loads")
		a.queue_free()
		await process_frame

	# ---------------- 3. BOSS 核心机制 ----------------
	var boss_eng: BattleEngine = BattleEngine.create_battle(gd, "m3_seeder", "furnace", 39861, [], [], { "weather_pool_override": "mars_pool", "sandstorm": true, "sandstorm_period": 3 })
	var bs: BattleState = boss_eng.state
	assert_eq(bs.enemies.size(), 1, "BOSS battle has 1 enemy")
	var be: Dictionary = bs.enemies[0]
	assert_eq(str(be.get("enemy_id", "")), "boss_mars_seeder", "enemy is mars seeder")
	assert_true(bs.enemy_is_weak(be, "electromagnetic"), "seeder weak: electromagnetic")
	assert_true(bs.enemy_is_weak(be, "thermal"), "seeder weak: thermal (weak_extra)")
	assert_true(not bs.enemy_is_weak(be, "kinetic"), "seeder not weak: kinetic")
	bs.current_weather_id = "calm"
	bs.weather_overclock_id = ""
	assert_eq(boss_eng.compute_damage(be, 1000, "element", "thermal", 100, 100, 100), 1500, "thermal hits seeder x1.5")
	assert_eq(boss_eng.compute_damage(be, 1000, "element", "electromagnetic", 100, 100, 100), 1500, "electromagnetic hits seeder x1.5")
	assert_eq(boss_eng.compute_damage(be, 1000, "element", "kinetic", 100, 100, 100), 500, "kinetic resisted x0.5")

	# 阶段切换：60% 以上保持一阶段
	be["hp"] = int(be.get("max_hp", 0)) * 61 / 100
	boss_eng._check_enemy_phase_transition(be)
	assert_eq(int(be.get("phase", 1)), 1, "still phase 1 at 61%")
	# 降到 59% → 阶段二
	be["hp"] = int(be.get("max_hp", 0)) * 59 / 100
	boss_eng._check_enemy_phase_transition(be)
	assert_eq(int(be.get("phase", 1)), 2, "phase 2 at 59%")
	assert_eq(bs.sandstorm_period, 2, "phase 2 sandstorm every 2 turns")
	assert_eq(int(be.get("action_index", -1)), 0, "phase 2 resets action index")
	assert_true(bs.element_locked_ids.has("electromagnetic"), "phase 2 paralyses electromagnetic")
	assert_eq(bs.element_locked_turns, 2, "paralysis lasts 2 turns")
	assert_eq(str((bs.get_enemy_actions(be)[0] as Dictionary).get("name", "")), "钻头全速", "phase 2 first action is 钻头全速")

	# 被瘫痪的电磁不能切；其他元素能切
	bs.current_element = "kinetic"
	bs.ep = 4
	assert_eq(str(boss_eng.can_shift_element("electromagnetic").get("reason", "")), "element_locked", "electromagnetic shift blocked while paralysed")
	assert_eq(bool(boss_eng.can_shift_element("thermal").get("ok", false)), true, "thermal still shiftable")
	bs.current_element = "thermal"
	bs.ep = 4
	# 阶段二钻头全速：无视护盾，扣 2400
	be["action_index"] = 0
	bs.player_hp = 6500
	bs.player_shield = 5000
	bs.player_tile = 7
	bs.current_weather_id = "calm"
	boss_eng._execute_enemy_turn()
	assert_eq(bs.player_hp, 4100, "phase 2 drill hits 2400 hp")
	assert_eq(bs.player_shield, 5000, "phase 2 drill ignores shield")

	# 自爆倒计时：第 10 回合起每回合 800（无视护盾）
	bs.turn = 10
	bs.player_hp = 6500
	bs.player_shield = 5000
	bs.weather_overclock_turns = 0
	bs.weather_lock_turns = 0
	boss_eng._settle_end_of_turn()
	assert_eq(bs.player_hp, 5700, "turn 10 self-destruct hits 800")
	assert_eq(bs.player_shield, 5000, "self-destruct ignores shield")
	bs.turn = 9
	bs.player_hp = 6500
	boss_eng._settle_end_of_turn()
	assert_eq(bs.player_hp, 6500, "no self-destruct before turn 10")

	# ---------------- 4. 主场景：S2 完成 → S3 ----------------
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	main_node.p_state.new_game(398001)
	main_node.p_state.set_flag("prologue_complete", true)
	main_node.p_state.set_flag("mars_chapter_started", true)
	main_node.p_state.set_flag("m1_intro_shown", true)
	main_node.p_state.set_flag("m2_intro_shown", true)
	main_node.p_state.set_flag("m2_airlock_open", true)
	main_node.p_state.set_flag("m2_gardener_met", true)
	main_node.p_state.set_flag("m2_logs_read", true)
	main_node.p_state.set_flag("m2_greenhouse_seen", true)
	main_node.p_state.set_flag("m2_briefing_read", true)
	main_node.p_state.set_flag("m2_em_unlocked", true)
	main_node.p_state.set_flag("m2_s2_complete", true)
	main_node.p_state.record_battle_result("M2-01", "victory")
	main_node._enter_gameplay_area("m2_valles", "from_m1")
	await process_frame
	main_node._handle_hotspot("M2-09", { "type": "exit", "target_area": "m3_polar", "target_spawn": "from_m2" })
	await process_frame
	await process_frame
	assert_eq(main_node.p_state.current_area, "m3_polar", "S2 exit enters m3_polar")
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m3_intro_shown"), "S3 intro dialogue shown")

	# ---------------- 5. 冰桥 / 电梯 / 冰下湖 ----------------
	# 先点错（索引 0 热能）→ 不生效
	main_node._handle_hotspot("M3-01", { "type": "mars_repair", "repair_kind": "bridge", "requires_element": "gravity", "label": "冰桥", "dialogue_id": "d_m3_bridge" })
	await process_frame
	var clicked_wrong: bool = await _click_choice(main_node, 0)
	assert_true(clicked_wrong, "bridge offered choices")
	assert_eq(main_node.p_state.is_flag_true("m3_bridge_fixed"), false, "wrong element (index 0) does not fix the bridge")
	# 电梯：冰桥未修时被拦下
	main_node._handle_hotspot("M3-02", { "type": "mars_elevator", "dialogue_id": "d_m3_elevator" })
	await process_frame
	assert_eq(main_node.p_state.is_flag_true("m3_elevator_fixed"), false, "elevator locked until the bridge is fixed")

	# 重力压实冰桥（索引 1）
	main_node._handle_hotspot("M3-01", { "type": "mars_repair", "repair_kind": "bridge", "requires_element": "gravity", "label": "冰桥", "dialogue_id": "d_m3_bridge" })
	await process_frame
	var clicked_right: bool = await _click_choice(main_node, 1)
	assert_true(clicked_right, "gravity choice was offered")
	assert_true(main_node.p_state.is_flag_true("m3_bridge_fixed"), "gravity collapses the bridge")
	await _drain_dialogue(main_node)

	main_node._handle_hotspot("M3-02", { "type": "mars_elevator", "dialogue_id": "d_m3_elevator" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m3_elevator_fixed"), "elevator fixed via dialogue")

	main_node._handle_hotspot("M3-03", { "type": "mars_log", "dialogue_id": "d_m3_subglacial" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m3_subglacial_seen"), "subglacial lake seen")

	# ---------------- 6. 播种机 BOSS 战斗 ----------------
	main_node._handle_hotspot("M3-04", { "type": "mars_battle", "battle_id": "M3-01", "dialogue_id": "d_m3_seeder" })
	await process_frame
	await _drain_dialogue(main_node)
	var wait_frames: int = 0
	while main_node.battle_bridge.get_active_screen() == null and wait_frames < 120:
		await process_frame
		wait_frames += 1
	var scr: BattleScreen = main_node.battle_bridge.get_active_screen()
	assert_true(scr != null, "M3-01 boss battle launched")
	if scr != null:
		assert_eq(scr.engine.state.enemies.size(), 1, "boss battle has 1 enemy")
		assert_eq(str(scr.engine.state.enemies[0].get("enemy_id", "")), "boss_mars_seeder", "boss is seeder A-7")
		for e: Dictionary in scr.engine.state.enemies:
			e["hp"] = 0
			e["alive"] = false
		scr.engine._check_battle_end()
		scr._check_result_modal()
		wait_frames = 0
		while not main_node.dialogue_box.is_dialogue_open() and wait_frames < 120:
			await process_frame
			wait_frames += 1
		await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_battle_won("M3-01"), "M3-01 victory recorded")

	# ---------------- 7. S3 收尾 + 存档 ----------------
	main_node._handle_hotspot("M3-05", { "type": "mars_s3_finish", "dialogue_id": "d_m3_s3_end" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m3_s3_complete"), "S3 complete flag set")
	var saved: Dictionary = main_node.p_state.to_save_dict()
	assert_eq(str(saved.get("current_area", "")), "m3_polar", "save carries m3_polar")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(main_node.gd)
	st2.set_prologue_data(main_node.p_data)
	assert_true(st2.apply_save_dict(saved), "S3 save round-trip applies")
	assert_true(st2.is_flag_true("m3_s3_complete"), "round-trip keeps m3_s3_complete")
	st2.free()

	main_node.queue_free()
	await process_frame
	await process_frame
