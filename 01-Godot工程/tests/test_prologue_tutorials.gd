extends SceneTree

const TEST_SAVE_PATH: String = "user://test_prologue_tutorials_save.json"
const TUT_VOICE_IDS: Array[String] = [
	"tut_p1_move_0", "tut_p1_move_1",
	"tut_p1_clue_0", "tut_p1_clue_1", "tut_p1_clue_2",
	"tut_clue_synth_0", "tut_clue_synth_1", "tut_clue_synth_2", "tut_clue_synth_3",
	"tut_battle_0", "tut_battle_1", "tut_battle_2", "tut_battle_3", "tut_battle_4",
]

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await _run()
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


func _drain_dialogue(main_node: PrologueMain) -> void:
	for _step: int in range(40):
		if main_node.name_modal.visible:
			main_node.name_modal.submit()
			await process_frame
		if not main_node.dialogue_box.is_dialogue_open():
			break
		main_node.dialogue_box.advance_or_skip()
		await process_frame


func _run() -> void:
	await process_frame
	_cleanup_save()
	var autoload_ps: PrologueStateManager = root.get_node_or_null("PrologueState") as PrologueStateManager
	if autoload_ps != null:
		autoload_ps.set_save_path_for_test(TEST_SAVE_PATH)
	var packed: PackedScene = load("res://src/prologue/scenes/prologue_main.tscn") as PackedScene
	assert_true(packed != null, "prologue_main.tscn loads for tutorial tests")
	if packed == null:
		return
	var main_node: PrologueMain = packed.instantiate() as PrologueMain
	root.add_child(main_node)
	await process_frame
	main_node.p_state.set_save_path_for_test(TEST_SAVE_PATH)
	await process_frame

	# 1. 命名后说话人显示自定义名（对话框名牌），未命名保持编号
	main_node.p_state.new_game(398001)
	main_node.p_state.set_hero_name("林七")
	main_node.p_state.set_guide_name("未晞")
	assert_eq(main_node.p_state.display_speaker_name("417"), "林七", "named 417 speaker shows custom name")
	assert_eq(main_node.p_state.display_speaker_name("418"), "未晞", "named 418 speaker shows custom name")
	assert_eq(main_node.p_state.display_speaker_name("418（通讯器）"), "未晞（通讯器）", "named 418 radio variant shows custom name")
	assert_eq(main_node.p_state.display_speaker_name("系统"), "系统", "other speakers unchanged")
	main_node.dialogue_box.start_dialogue("probe_names", [
		{ "speaker": "417", "portrait_id": "417", "text": "试一句。" },
		{ "speaker": "418", "portrait_id": "418", "text": "再试一句。" },
	], [])
	await process_frame
	assert_eq(main_node.dialogue_box._speaker_lbl.text, "林七", "dialogue name plate shows custom hero name")
	main_node.dialogue_box.advance_or_skip()
	await process_frame
	assert_eq(main_node.dialogue_box._speaker_lbl.text, "未晞", "dialogue name plate shows custom guide name")
	await _drain_dialogue(main_node)
	main_node.p_state.new_game(398001)
	await process_frame
	assert_eq(main_node.p_state.display_speaker_name("417"), "417", "unnamed 417 still shows number")
	assert_eq(main_node.p_state.display_speaker_name("418"), "418", "unnamed 418 still shows number")

	# 2. 引导层与语音资源
	assert_true(main_node.tutorial_overlay != null, "tutorial overlay is created")
	assert_eq(TUT_VOICE_IDS.size(), 14, "14 tutorial voice lines expected")
	var voice_ok: int = 0
	for vid: String in TUT_VOICE_IDS:
		if FileAccess.file_exists("res://assets/prologue/voice/lines/%s.mp3" % vid):
			voice_ok += 1
	assert_eq(voice_ok, 14, "all 14 tutorial voice mp3 files exist")
	var manifest_txt: String = FileAccess.get_file_as_string("res://data/prologue/voice_manifest.json")
	assert_true(manifest_txt.contains("tut_p1_move_0") and manifest_txt.contains("tut_battle_4"), "tutorial lines exist in voice manifest")
	var tut_seq_count: int = 0
	for vid2: String in TUT_VOICE_IDS:
		if manifest_txt.contains(vid2):
			tut_seq_count += 1
	assert_eq(tut_seq_count, 14, "every tutorial voice id appears in manifest")

	# 3. P1 移动 + 互动引导
	main_node.start_new_game(3982026)
	await process_frame
	await _drain_dialogue(main_node)
	await process_frame
	assert_true(main_node.tutorial_overlay.is_active(), "P1 intro starts forced movement tutorial")
	assert_eq(main_node.tutorial_overlay.get_sequence_id(), "tut_p1_move", "P1 intro tutorial sequence is move")
	assert_eq(main_node.tutorial_overlay.get_step_index(), 0, "move tutorial starts at step 0")
	assert_true(main_node.tutorial_overlay._holes.size() > 0, "move step has a highlight hole")
	assert_true(main_node.tutorial_overlay._blockers.size() > 0, "move step dims the rest of the screen")
	assert_eq(main_node.player.input_locked, false, "movement step leaves the player able to move")
	var p0: Vector2 = main_node.player.global_position
	main_node.player.global_position = p0 + Vector2(140.0, 0.0)
	await process_frame
	await process_frame
	assert_eq(main_node.tutorial_overlay.get_step_index(), 1, "moving advances to interact step")
	assert_true(main_node.tutorial_overlay._holes.size() > 0, "interact step highlights the first leak")
	main_node._handle_hotspot("P1-02", { "type": "leak", "leak_index": 1 })
	await process_frame
	assert_true(not main_node.tutorial_overlay.is_active(), "interacting ends the P1 move tutorial")
	await _drain_dialogue(main_node)

	# 4. 首次线索卡：打开线索板 -> 点卡 -> 关闭
	main_node.p_state.set_flag("p1_leak_1", true)
	main_node.p_state.set_flag("p1_leak_2", true)
	main_node.p_state.set_flag("p1_leak_3", true)
	main_node.p_state.set_flag("p1_leaks", 3)
	main_node._handle_hotspot("P1-05", { "type": "story_box" })
	await process_frame
	await _drain_dialogue(main_node)
	await process_frame
	await process_frame
	assert_true(main_node.tutorial_overlay.is_active(), "first clue cards start the clue tutorial")
	assert_eq(main_node.tutorial_overlay.get_sequence_id(), "tut_p1_clue", "clue tutorial sequence id")
	assert_eq(main_node.tutorial_overlay.get_step_index(), 0, "clue tutorial starts at the HUD button")
	assert_true(main_node.tutorial_overlay._holes.size() > 0, "clue tutorial highlights the clue board button")
	assert_eq(main_node.player.input_locked, true, "clue-button step locks exploration movement")
	main_node.tutorial_overlay._advance()
	main_node._on_hud_clue_board_requested()
	await process_frame
	await process_frame
	assert_true(main_node.clue_board.visible, "clue board opens for the clue tutorial")
	assert_eq(main_node.tutorial_overlay.get_step_index(), 1, "clue tutorial moves to the card step")
	assert_true(main_node.tutorial_overlay._holes.size() > 0, "clue card C01 is highlighted in the board")
	main_node._hide_all_modals()
	await process_frame
	assert_true(not main_node.tutorial_overlay.is_active(), "hiding modals cancels the clue tutorial")

	# 4b. P3 S01 强制拼合教学（使用命名后的 418 名）
	main_node.p_state.set_guide_name("未晞")
	main_node.p_state.add_clue("C04", false)
	main_node.p_state.set_flag("p3_bridge_crossed", true)
	main_node.p_state.set_flag("p3_sky_seen", true)
	main_node._enter_gameplay_area("p3_bridge", "after_bridge")
	await process_frame
	main_node._open_clue_board(true)
	await process_frame
	assert_true(main_node.tutorial_overlay.is_active(), "S01 tutorial overlay starts with the clue board")
	assert_eq(main_node.tutorial_overlay.get_sequence_id(), "tut_clue_synth", "S01 tutorial sequence id")
	assert_eq(main_node.tutorial_overlay._name_lbl.text, "未晞", "S01 tutorial panel uses the named guide")
	assert_true(main_node.tutorial_overlay._holes.size() > 0, "S01 tutorial highlights the first clue card")
	main_node.clue_board.place_clue_in_next_slot("C01")
	main_node.clue_board.place_clue_in_next_slot("C03")
	main_node.clue_board.place_clue_in_next_slot("C04")
	var s01_res: Dictionary = main_node.clue_board.attempt_current_synth()
	assert_true(bool(s01_res.get("ok", false)), "S01 synthesis succeeds during tutorial")
	await process_frame
	assert_true(not main_node.tutorial_overlay.is_active(), "S01 success finishes the tutorial overlay")
	main_node.clue_board._on_close_pressed()
	await process_frame

	# 5. 首次战斗：敌人信息 -> 悬停 -> 切元素 -> 出牌 -> 结束回合
	main_node.p_state.set_flag("hero_named", true)
	main_node.p_state.set_hero_name("江渡")
	main_node._enter_gameplay_area("p2_homes", "start")
	await process_frame
	main_node._start_prologue_battle("B01")
	await process_frame
	var battle_ready: bool = false
	for _i: int in range(360):
		if main_node.battle_bridge.get_active_screen() != null:
			battle_ready = true
			break
		await process_frame
	assert_true(battle_ready, "B01 battle screen starts for the battle tutorial")
	await process_frame
	var scr: BattleScreen = main_node.battle_bridge.get_active_screen()
	assert_true(scr != null, "battle screen instance available")
	assert_true(main_node.tutorial_overlay.is_active(), "first battle starts the forced battle tutorial")
	assert_eq(main_node.tutorial_overlay.get_sequence_id(), "tut_battle_first", "battle tutorial sequence id")
	assert_true(scr.tutorial_rect("enemy_info").size.x > 0.0, "enemy info panel rect is available")
	main_node.tutorial_overlay._advance()
	await process_frame
	assert_eq(main_node.tutorial_overlay.get_step_index(), 1, "battle tutorial step: enemy hover")
	main_node.tutorial_overlay._advance()
	await process_frame
	assert_eq(main_node.tutorial_overlay.get_step_index(), 2, "battle tutorial step: element switch")
	scr.engine.state.stats_shifts += 1
	await process_frame
	await process_frame
	assert_eq(main_node.tutorial_overlay.get_step_index(), 3, "changing element advances the switch step")
	var card_before: int = scr.engine.state.stats_cards_played
	scr.engine.state.stats_cards_played = card_before + 1
	await process_frame
	await process_frame
	assert_eq(main_node.tutorial_overlay.get_step_index(), 4, "playing a card advances the play step")
	main_node.tutorial_overlay._advance()
	await process_frame
	assert_true(not main_node.tutorial_overlay.is_active(), "finishing the battle tutorial closes the overlay")

	# 清理
	if main_node.tutorial_overlay != null and main_node.tutorial_overlay._voice_player != null:
		main_node.tutorial_overlay._voice_player.stop()
		main_node.tutorial_overlay._voice_player.stream = null
	if main_node.battle_bridge != null:
		main_node.battle_bridge.close_battle()
	main_node.queue_free()
	await process_frame
	await process_frame
