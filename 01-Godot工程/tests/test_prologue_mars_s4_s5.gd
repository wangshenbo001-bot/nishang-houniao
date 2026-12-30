extends SceneTree

## 第一章《赤沙》· S4 决定 / S5 启程 无头测试
## 覆盖：S3 完成后回阿瑞斯-1、主控室结算（留下 / 启程 两分支）、S4 收尾、登舰、S5 黑屏字幕、章节完成旗标。

const TEST_SAVE_PATH: String = "user://test_prologue_mars_s4_s5_save.json"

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


func _drain_dialogue(main_node: PrologueMain, max_steps: int = 80) -> void:
	for _step: int in range(max_steps):
		if not main_node.dialogue_box.is_dialogue_open():
			break
		main_node.dialogue_box.advance_or_skip()
		await process_frame


## 推进到选项出现，点击第 idx 个选项（0 基），返回是否点到。
func _click_choice(main_node: PrologueMain, idx: int, max_steps: int = 60) -> bool:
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


func _set_s3_done_flags(main_node: PrologueMain) -> void:
	var st: PrologueStateManager = main_node.p_state
	st.new_game(398001)
	st.set_flag("prologue_complete", true)
	st.set_flag("mars_chapter_started", true)
	st.set_flag("m1_intro_shown", true)
	st.set_flag("m2_intro_shown", true)
	st.set_flag("m3_intro_shown", true)
	st.set_flag("m2_airlock_open", true)
	st.set_flag("m2_gardener_met", true)
	st.set_flag("m2_logs_read", true)
	st.set_flag("m2_greenhouse_seen", true)
	st.set_flag("m2_briefing_read", true)
	st.set_flag("m2_em_unlocked", true)
	st.set_flag("m2_s2_complete", true)
	st.record_battle_result("M2-01", "victory")
	st.set_flag("m3_bridge_fixed", true)
	st.set_flag("m3_elevator_fixed", true)
	st.set_flag("m3_subglacial_seen", true)
	st.record_battle_result("M3-01", "victory")
	st.set_flag("m3_s3_complete", true)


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
	var m2: Dictionary = pd.get_area("m2_valles")
	assert_eq((m2.get("hotspots", []) as Array).size(), 16, "m2_valles has 16 hotspots (incl. S4 decide, S5 launch, workbench, 4 gather nodes)")
	var decide_dlg: Dictionary = pd.get_dialogue("d_m4_decide")
	assert_true(decide_dlg.size() > 0, "d_m4_decide exists")
	var choices: Array = decide_dlg.get("choices", []) as Array
	assert_eq(choices.size(), 2, "d_m4_decide has 2 choices")
	assert_eq(str((choices[0] as Dictionary).get("id", "")), "stay", "first choice is stay")
	assert_eq(str((choices[1] as Dictionary).get("id", "")), "leave", "second choice is leave")
	for did: String in ["d_m4_stay", "d_m4_leave", "d_m4_after", "d_m5_k7"]:
		assert_true(pd.get_dialogue(did).size() > 0, "%s exists" % did)

	# ---------------- 2. 区域场景：S4 / S5 热点 ----------------
	var s2_scene: PackedScene = load("res://src/prologue/scenes/areas/m2_valles.tscn") as PackedScene
	var area: PrologueAreaBase = s2_scene.instantiate() as PrologueAreaBase
	root.add_child(area)
	await process_frame
	assert_true(area.get_actor("M2-10") != null, "M2-10 decide actor exists")
	assert_true(area.get_actor("M2-11") != null, "M2-11 launch actor exists")
	area.queue_free()
	await process_frame

	# ---------------- 3. 主场景：S4 留下分支 ----------------
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	_set_s3_done_flags(main_node)
	main_node._enter_gameplay_area("m2_valles", "from_s3")
	await process_frame
	assert_true(main_node._compute_objective_text().contains("留下"), "objective asks the stay/leave decision after S3")

	# 还没做决定时不能登舰
	main_node._handle_hotspot("M2-11", { "type": "mars_launch", "dialogue_id": "d_m5_k7" })
	await process_frame
	assert_eq(main_node.dialogue_box.is_dialogue_open(), false, "launch blocked before the decision")
	assert_eq(main_node.p_state.is_flag_true("m5_complete"), false, "launch blocked sets no m5 flag")

	main_node._handle_hotspot("M2-10", { "type": "mars_decide", "dialogue_id": "d_m4_decide" })
	await process_frame
	var clicked: bool = await _click_choice(main_node, 0)
	assert_true(clicked, "stay choice was offered")
	assert_true(main_node.p_state.is_flag_true("m4_found_left"), "stay choice sets m4_found_left")
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m4_s4_complete"), "stay branch reaches S4 complete")
	assert_true(main_node.p_state.is_flag_true("m4_found_left"), "stay branch keeps m4_found_left")
	assert_eq(main_node.p_state.is_flag_true("m4_found_depart"), false, "stay branch does not set depart")
	assert_true(main_node._compute_objective_text().contains("登舰"), "objective switches to launch after S4")

	# ---------------- 4. S5 登舰 → v3.0 无缝动态漫直达第二章金星 ----------------
	main_node._handle_hotspot("M2-11", { "type": "mars_launch", "dialogue_id": "d_m5_k7" })
	await process_frame
	await _drain_dialogue(main_node)
	# Drain headless dynamic comic frames until Venus landing zone loads
	var guard_c: int = 0
	while (main_node.comic_player.is_playing() or main_node._seamless_chapter_transitioning) and guard_c < 180:
		main_node.comic_player._process(0.05)
		await process_frame
		guard_c += 1
	await process_frame
	assert_true(main_node.p_state.is_flag_true("m5_complete"), "S5 launch sets m5_complete")
	assert_true(main_node.p_state.is_flag_true("chapter1_done"), "S5 launch sets chapter1_done")
	assert_eq(main_node.chapter_end_overlay.visible, false, "v3.0 seamless transition skips intermediate chapter end overlay")
	assert_true(main_node.last_transition_comic_path.contains("venus_arrival"), "S5 departure plays Venus opening dynamic comic directly")
	assert_eq(main_node.p_state.current_area, "venus_cloud", "S5 departure lands directly in CH02 venus_cloud")
	await _drain_dialogue(main_node)

	# 星图：S5 完成后金星解锁
	main_node._on_star_map_requested()
	await process_frame
	var venus_w: Dictionary = main_node.star_map._world_by_id("venus")
	assert_true(not venus_w.is_empty(), "star map has venus world entry")
	assert_true(main_node.star_map._world_unlocked(venus_w), "venus unlocks after S5")
	main_node.star_map.close_map()
	await process_frame

	# 返回标题
	main_node.show_title()
	await process_frame
	assert_eq(main_node.chapter_end_overlay.visible, false, "return-to-title hides chapter end overlay")
	assert_true(main_node.title_overlay.visible, "return-to-title shows the title screen")

	# ---------------- 5. S4 启程分支（另一个存档路径） ----------------
	_set_s3_done_flags(main_node)
	main_node._enter_gameplay_area("m2_valles", "from_s3")
	await process_frame
	main_node._handle_hotspot("M2-10", { "type": "mars_decide", "dialogue_id": "d_m4_decide" })
	await process_frame
	var clicked2: bool = await _click_choice(main_node, 1)
	assert_true(clicked2, "leave choice was offered")
	assert_true(main_node.p_state.is_flag_true("m4_found_depart"), "leave choice sets m4_found_depart")
	await _drain_dialogue(main_node)
	assert_true(main_node.p_state.is_flag_true("m4_s4_complete"), "leave branch reaches S4 complete")
	assert_eq(main_node.p_state.is_flag_true("m4_found_left"), false, "leave branch does not set stay")

	main_node.queue_free()
	await process_frame
	await process_frame
