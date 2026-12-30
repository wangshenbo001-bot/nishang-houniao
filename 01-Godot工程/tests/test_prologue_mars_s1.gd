extends SceneTree

## 第一章《赤沙》· S1 乌托邦平原（垂直切片）无头测试
## 覆盖：数据（区域/对白/战斗/遭遇/敌人）、区域场景、结局→S1 入口、三处元素修复、
## 7 的旧天线、清扫机战斗、S1 收尾、存档往返、标题「继续」回火星、低重力跳跃。

const TEST_SAVE_PATH: String = "user://test_prologue_mars_s1_save.json"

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


func _drain_dialogue(main_node: PrologueMain, choice_index: int = 0, max_steps: int = 40) -> void:
	var clicked_choice: bool = false
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			break
		var choices_visible: bool = main_node.dialogue_box._choices_box.visible and main_node.dialogue_box._choices_box.get_child_count() > 0
		if choices_visible:
			if clicked_choice:
				break
			clicked_choice = true
			var btn: Button = main_node.dialogue_box._choices_box.get_child(choice_index) as Button
			if btn != null:
				btn.pressed.emit()
			await process_frame
			continue
		main_node.dialogue_box.advance_or_skip()
		await process_frame


func _run_all() -> void:
	await process_frame
	_cleanup_save()

	# ---------------- 1. 数据 ----------------
	var core_res: Dictionary = DataLoader.load_all("res://data")
	assert_true(bool(core_res.get("ok", false)), "core data loads")
	var gd: GameData = core_res.get("data") as GameData
	var pd_res: Dictionary = PrologueData.load_all("res://data/prologue", gd)
	assert_true(bool(pd_res.get("ok", false)), "prologue+chapter1 data loads without validation errors (%s)" % str(pd_res.get("errors", [])))
	var pd: PrologueData = pd_res.get("data") as PrologueData
	assert_true(pd != null, "PrologueData non-null")
	if pd == null:
		return

	assert_true(pd.areas.has("m1_utopia"), "m1_utopia area exists")
	var area_def: Dictionary = pd.get_area("m1_utopia")
	assert_eq(str(area_def.get("name", "")), "火星 · 乌托邦平原", "m1_utopia display name")
	assert_eq((area_def.get("hotspots", []) as Array).size(), 10, "m1_utopia has 10 hotspots (incl. 3 gather nodes)")
	assert_eq(str(area_def.get("background", "")), "res://assets/prologue/map/m1_utopia/background.png", "m1 background path")

	assert_true(pd.battles.has("M1-01"), "M1-01 battle exists")
	var m1b: Dictionary = pd.get_battle("M1-01")
	assert_eq(str(m1b.get("encounter_id", "")), "m1_sweeper_pair", "M1-01 encounter id")
	assert_eq(str(m1b.get("area", "")), "m1_utopia", "M1-01 belongs to m1_utopia")
	assert_true(gd.has_encounter("m1_sweeper_pair"), "mars encounter loads in GameData")
	assert_eq(gd.mars_encounters.size(), 3, "3 mars encounters (sweeper pair + maintenance + seeder boss)")
	assert_eq(gd.prologue_encounters.size(), 2, "prologue optional encounters unchanged (2)")
	assert_true(gd.enemies.has("mars_sweeper"), "mars_sweeper enemy exists")
	var sw: Dictionary = gd.get_enemy("mars_sweeper")
	assert_eq(int(sw.get("hp", 0)), 2500, "mars_sweeper hp 2500")
	assert_eq(str(sw.get("weak", "")), "thermal", "mars_sweeper weak to thermal")
	assert_eq(str(sw.get("resist", "")), "kinetic", "mars_sweeper resists kinetic")

	# 修复对话的选择
	for dlg_id: String in ["d_m1_gear", "d_m1_intake", "d_m1_ice"]:
		var dlg: Dictionary = pd.get_dialogue(dlg_id)
		assert_eq((dlg.get("choices", []) as Array).size(), 3, "%s has 3 element choices" % dlg_id)
	var gear_dlg: Dictionary = pd.get_dialogue("d_m1_gear")
	var gear_choice_ids: Array[String] = []
	for c: Variant in (gear_dlg.get("choices", []) as Array):
		gear_choice_ids.append(str((c as Dictionary).get("id", "")))
	assert_true(gear_choice_ids.has("gravity") and gear_choice_ids.has("kinetic") and gear_choice_ids.has("thermal"), "gear choices cover gravity/kinetic/thermal")
	assert_true(pd.get_dialogue("d_m1_start").size() > 0, "S1 intro dialogue exists")
	assert_true(pd.get_dialogue("d_m1_antenna").size() > 0, "7 antenna dialogue exists")
	assert_true(pd.get_dialogue("d_m1_after_battle").size() > 0, "S1 post-battle dialogue exists")
	assert_true(pd.get_dialogue("d_m1_s1_end").size() > 0, "S1 end dialogue exists")

	# 火星对白不引入旧稿/禁用词（由 test_prologue_data 全文扫描，这里抽查关键台词）
	var antenna_dlg: Dictionary = pd.get_dialogue("d_m1_antenna")
	var antenna_text: String = str(((antenna_dlg.get("nodes", []) as Array)[0] as Dictionary).get("text", ""))
	assert_true(antenna_text.contains("很久以前"), "7 antenna line uses 很久以前 (no 三十年前 / 368)")

	# ---------------- 2. 区域场景 ----------------
	var area_scene: PackedScene = load("res://src/prologue/scenes/areas/m1_utopia.tscn") as PackedScene
	assert_true(area_scene != null, "m1_utopia.tscn loads")
	if area_scene != null:
		var area_inst: PrologueAreaBase = area_scene.instantiate() as PrologueAreaBase
		assert_true(area_inst != null, "m1_utopia.tscn instantiates PrologueAreaBase")
		if area_inst != null:
			root.add_child(area_inst)
			await process_frame
			assert_eq(area_inst.area_id, "m1_utopia", "area_id is m1_utopia")
			assert_true(area_inst.get_collision_polygon_count() >= 4, "m1_utopia has collision walls (%d)" % area_inst.get_collision_polygon_count())
			assert_eq(area_inst.get_spawn_position("start"), Vector2(1180.0, 700.0), "m1 spawn point")
			assert_true(area_inst.get_actor("M1-02") != null, "gear actor exists")
			assert_true(area_inst.get_actor("M1-03") != null, "intake actor exists")
			assert_true(area_inst.get_actor("M1-04") != null, "ice actor exists")
			assert_true(area_inst.get_actor("M1-05") != null, "7 actor exists")
			assert_true(area_inst.get_background_texture() != null, "m1 background texture loads")
			area_inst.queue_free()
			await process_frame

	# ---------------- 3. 结局 → 火星 S1 入口 ----------------
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads")
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	main_node.p_state.new_game(398001)
	main_node.p_state.set_flag("prologue_complete", true)
	main_node.p_state.set_busy(false)
	await main_node._on_ending_next_stage_pressed()
	await process_frame
	assert_eq(main_node.p_state.current_area, "m1_utopia", "ending 启程 enters Chapter 1 S1 (m1_utopia)")
	assert_true(main_node._in_gameplay, "gameplay active after entering S1")
	assert_true(main_node.p_state.is_flag_true("mars_chapter_started"), "mars_chapter_started flag set")
	assert_true(main_node.p_state.is_flag_true("m1_intro_shown"), "m1 intro dialogue shown on first entry")
	assert_true(main_node.dialogue_box.is_dialogue_open(), "S1 intro dialogue is open")
	await _drain_dialogue(main_node)
	assert_eq(main_node.p_state.current_area, "m1_utopia", "still in m1 after intro dialogue")

	# ---------------- 4. 三处元素修复 ----------------
	# 起落架：选错（索引 0 动能）不生效；再选索引 2 重力生效
	main_node._handle_hotspot("M1-02", { "type": "mars_repair", "repair_kind": "gear", "requires_element": "gravity", "label": "起落架", "dialogue_id": "d_m1_gear" })
	await process_frame
	await _drain_dialogue(main_node, 0)  # index 0 = kinetic (wrong)
	assert_eq(main_node.p_state.is_flag_true("m1_gear_fixed"), false, "wrong element (index 0) does not fix the gear")
	await _drain_dialogue(main_node, 2)  # index 2 = gravity (right)
	assert_true(main_node.p_state.is_flag_true("m1_gear_fixed"), "gravity fixes the gear")
	assert_true(main_node.p_state.is_flag_true("m1_gear_fixed"), "gear fixed flag stays set")

	# 进气口：索引 1 动能
	main_node._handle_hotspot("M1-03", { "type": "mars_repair", "repair_kind": "intake", "requires_element": "kinetic", "label": "进气口", "dialogue_id": "d_m1_intake" })
	await process_frame
	await _drain_dialogue(main_node, 1)  # index 1 = kinetic (right)
	assert_true(main_node.p_state.is_flag_true("m1_intake_fixed"), "kinetic clears the intake")

	# 冰层：索引 2 热能
	main_node._handle_hotspot("M1-04", { "type": "mars_repair", "repair_kind": "ice", "requires_element": "thermal", "label": "冰层", "dialogue_id": "d_m1_ice" })
	await process_frame
	await _drain_dialogue(main_node, 2)  # index 2 = thermal (right)
	assert_true(main_node.p_state.is_flag_true("m1_ice_fixed"), "thermal melts the ice")

	# ---------------- 5. 7 的旧天线 ----------------
	main_node._handle_hotspot("M1-05", { "type": "npc" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m1_antenna_found"), "7 antenna flag set")

	# ---------------- 6. 清扫机战斗 ----------------
	var eng: BattleEngine = main_node.battle_bridge.create_headless_engine("M1-01", main_node.p_state, main_node.p_data, main_node.gd)
	assert_true(eng != null, "M1-01 headless engine created")
	if eng != null:
		assert_eq(eng.state.enemies.size(), 2, "M1-01 has 2 sweepers")
		assert_eq(str(eng.state.enemies[0].get("enemy_id", "")), "mars_sweeper", "M1-01 enemy is mars_sweeper")
		var xy0: Vector2i = GridSystem.xy_of(eng.state, int(eng.state.enemies[0].get("tile", -1)))
		var xy1: Vector2i = GridSystem.xy_of(eng.state, int(eng.state.enemies[1].get("tile", -1)))
		assert_true(xy0.x != xy1.x, "M1-01 mars_sweeper pair occupies distinct columns (%s vs %s)" % [str(xy0), str(xy1)])
		assert_true(xy0.y != xy1.y, "M1-01 mars_sweeper pair occupies distinct rows (%s vs %s)" % [str(xy0), str(xy1)])

	main_node._handle_hotspot("M1-06", { "type": "mars_battle", "battle_id": "M1-01", "dialogue_id": "d_m1_sweeper" })
	await process_frame
	await _drain_dialogue(main_node)
	var wait_frames: int = 0
	while main_node.battle_bridge.get_active_screen() == null and wait_frames < 90:
		await process_frame
		wait_frames += 1
	var scr: BattleScreen = main_node.battle_bridge.get_active_screen()
	assert_true(scr != null, "M1-01 battle launched")
	if scr != null:
		for e: Dictionary in scr.engine.state.enemies:
			e["hp"] = 0
			e["alive"] = false
		scr.engine._check_battle_end()
		scr._check_result_modal()
		wait_frames = 0
		while not main_node.dialogue_box.is_dialogue_open() and wait_frames < 90:
			await process_frame
			wait_frames += 1
		await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_battle_won("M1-01"), "M1-01 victory recorded")

	# ---------------- 7. S1 收尾 ----------------
	main_node._handle_hotspot("M1-07", { "type": "mars_finish" })
	await process_frame
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m1_s1_complete"), "S1 complete flag set after end dialogue")

	# ---------------- 8. 存档往返 + 标题继续 ----------------
	var saved: Dictionary = main_node.p_state.to_save_dict()
	assert_eq(str(saved.get("current_area", "")), "m1_utopia", "save carries current_area m1_utopia")
	assert_true(bool((saved.get("flags", {}) as Dictionary).get("m1_s1_complete", false)), "save carries m1_s1_complete")
	var st2: PrologueStateManager = PrologueStateManager.new()
	st2.ensure_data_loaded(main_node.gd)
	st2.set_prologue_data(main_node.p_data)
	assert_true(st2.apply_save_dict(saved), "save round-trip applies")
	assert_eq(st2.current_area, "m1_utopia", "round-trip keeps m1_utopia")
	assert_true(st2.is_flag_true("m1_s1_complete"), "round-trip keeps m1_s1_complete")
	assert_true(st2.is_flag_true("m1_antenna_found"), "round-trip keeps m1_antenna_found")
	st2.free()

	main_node.show_title()
	await process_frame
	assert_true(main_node.title_overlay.visible, "title shown before continue")
	main_node._on_title_continue()
	await process_frame
	assert_eq(main_node.p_state.current_area, "m1_utopia", "title Continue returns to Mars S1 (not ending overlay)")
	assert_true(main_node._in_gameplay, "Continue enters Mars gameplay")
	assert_true(not main_node.ending_overlay.visible, "Continue does not reopen the prologue ending overlay")

	# ---------------- 9. 低重力跳跃 ----------------
	if main_node.player != null:
		main_node.player.facing = "right"
		var before: Vector2 = main_node.player.position
		main_node.player.low_gravity_jump()
		assert_true(main_node.player.position.x > before.x + 20.0, "low-gravity jump moves the player forward")
	else:
		assert_true(false, "player exists in S1")

	# ---------------- 10. 火星里按 M 不打开夜城地图 ----------------
	main_node._on_hud_world_map_requested()
	await process_frame
	assert_eq(main_node.world_map.visible, false, "Night City world map is not opened in Mars")

	main_node.queue_free()
	await process_frame
	await process_frame
