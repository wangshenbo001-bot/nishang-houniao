class_name PrologueMain
extends Node

const Z_HUD: int = 10
const Z_TITLE: int = 20
const Z_DIALOGUE: int = 30
const Z_NAME_INPUT: int = 40
const Z_WORLD_MAP: int = 42
const Z_CLUE_BOARD: int = 45
const Z_PUZZLE: int = 50
const Z_SHOP: int = 55
const Z_RETRY: int = 60
const Z_CONFIRM: int = 62
const Z_PAUSE: int = 70
const Z_ENDING: int = 80
const Z_BATTLE_TRANSITION: int = 88
const Z_COMIC: int = 92
const Z_FADE: int = 95

const AREA_SCENES: Dictionary = {
	"p1_pipe": "res://src/prologue/scenes/areas/p1_pipe.tscn",
	"p2_homes": "res://src/prologue/scenes/areas/p2_homes.tscn",
	"p3_bridge": "res://src/prologue/scenes/areas/p3_bridge.tscn",
	"p4_market": "res://src/prologue/scenes/areas/p4_market.tscn",
	"p5_dock": "res://src/prologue/scenes/areas/p5_dock.tscn",
	"p6_launch": "res://src/prologue/scenes/areas/p6_launch.tscn",
	# 第一章《赤沙》· 火星
	"m1_utopia": "res://src/prologue/scenes/areas/m1_utopia.tscn",
	"m2_valles": "res://src/prologue/scenes/areas/m2_valles.tscn",
	"m3_polar": "res://src/prologue/scenes/areas/m3_polar.tscn",
	# 第二章《熔压》· 金星
	"venus_cloud": "res://src/prologue/scenes/areas/venus_cloud.tscn",
	"venus_anchor": "res://src/prologue/scenes/areas/venus_anchor.tscn",
	# 第三章《永昼》· 比邻星 b
	"proxima_term": "res://src/prologue/scenes/areas/proxima_term.tscn",
	"proxima_base": "res://src/prologue/scenes/areas/proxima_base.tscn",
	# 第四章《碎环》· Tau Ceti e
	"tauceti_ring": "res://src/prologue/scenes/areas/tauceti_ring.tscn",
	"tauceti_surface": "res://src/prologue/scenes/areas/tauceti_surface.tscn",
	# 第五章《灼缘》· 蒂加登星 b
	"teegarden_hot": "res://src/prologue/scenes/areas/teegarden_hot.tscn",
	"teegarden_station": "res://src/prologue/scenes/areas/teegarden_station.tscn",
}

var gd: GameData = null
var p_data: PrologueData = null
var p_state: PrologueStateManager = null

var world_root: Node2D = null
var current_area: PrologueAreaBase = null
var player: ProloguePlayerController = null
var camera: Camera2D = null
var audio: PrologueAudio = null
var battle_bridge: PrologueBattleBridge = null

var ui_layer: CanvasLayer = null
var hud: PrologueHud = null
var title_overlay: PrologueTitleOverlay = null
var dialogue_box: PrologueDialogueBox = null
var name_modal: PrologueNameInputModal = null
var world_map: PrologueWorldMapOverlay = null
var star_map: PrologueStarMapOverlay = null
var clue_board: PrologueClueBoard = null
var wiring_puzzle: PrologueWiringPuzzle = null
var terminal_puzzle: PrologueTerminalPuzzle = null
var venus_valve_puzzle: VenusValvePuzzleUI = null
var proxima_mirror_puzzle: ProximaMirrorPuzzleUI = null
var tauceti_ballistic_puzzle: TaucetiBallisticPuzzleUI = null
var teegarden_heat_puzzle: TeegardenHeatPuzzleUI = null
var shop_recovery: PrologueShopRecoveryModal = null
var skill_tree: PrologueSkillTreeModal = null
var crafting_modal: PrologueCraftingModal = null
var retry_modal: PrologueBattleRetryModal = null
var confirm_modal: PrologueConfirmModal = null
var pause_settings: ProloguePauseSettingsModal = null
var ending_overlay: PrologueEndingOverlay = null
var chapter_end_overlay: PrologueChapterEndOverlay = null
var battle_transition: PrologueBattleTransition = null
var comic_player: PrologueComicPlayer = null
var _fade_curtain: ColorRect = null

var _battle_hint_layer: CanvasLayer = null
var _battle_hint_panel: PanelContainer = null
var _battle_hint_lbl: Label = null
var _battle_hint_timer: float = 0.0
var tutorial_overlay: PrologueTutorialOverlay = null
var _free_battle_layer: CanvasLayer = null
var _free_battle_screen: BattleScreen = null

var _in_gameplay: bool = false
var _in_battle: bool = false
var _pending_battle_to_start: String = ""
var _pending_puzzle_to_open: String = ""
var _pending_clue_tutorial: bool = false
var _pending_event_anchor_id: String = ""
var _pending_post_dialogue_action: String = ""
var _pending_mars_repair: Dictionary = {}
var _pending_transition: Dictionary = {}
var _active_battle_id: String = ""
var _portal_cooldown: float = 0.0
var _locked_portal_toast_cd: float = 0.0
var _is_transitioning: bool = false


func _ready() -> void:
	# 1. Load Core GameData & PrologueData
	var core_res: Dictionary = DataLoader.load_all("res://data")
	if not bool(core_res.get("ok", false)):
		push_error("PrologueMain: Core DataLoader failed: %s" % str(core_res.get("errors", [])))
		return
	gd = core_res.get("data") as GameData

	p_state = get_node_or_null("/root/PrologueState") as PrologueStateManager
	if p_state == null:
		p_state = PrologueStateManager.new()
		p_state.name = "PrologueStateLocal"
		add_child(p_state)
	if not p_state.ensure_data_loaded(gd):
		push_error("PrologueMain: PrologueData failed to load")
		return
	p_data = p_state.data

	# Fit main window neatly on real macOS Retina displays (skipped in headless)
	if DisplayServer.get_name() != "headless":
		(func() -> void:
			if is_inside_tree() and get_tree().current_scene == self:
				WindowFit.fit_main_window(get_window())
		).call_deferred()

	# 2. Build Core Nodes
	world_root = Node2D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)

	audio = PrologueAudio.new()
	audio.name = "PrologueAudio"
	add_child(audio)

	battle_bridge = PrologueBattleBridge.new()
	battle_bridge.name = "PrologueBattleBridge"
	battle_bridge.layer = 20
	battle_bridge.battle_finished.connect(_on_battle_finished)
	battle_bridge.return_to_menu_requested.connect(_on_battle_return_requested)
	add_child(battle_bridge)

	_build_ui_layers()
	_connect_state_signals()

	# 3. Check optional zero-footprint stage jump env var (empty during normal play!)
	var env_stage: String = OS.get_environment("CARD_ROGUE_PROLOGUE_STAGE").strip_edges().to_lower()
	if env_stage != "":
		apply_stage_preset(env_stage)
	else:
		show_title()


func _build_ui_layers() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.name = "UiLayer"
	ui_layer.layer = 10
	add_child(ui_layer)

	hud = PrologueHud.new()
	hud.name = "PrologueHud"
	hud.z_index = Z_HUD
	hud.visible = false
	hud.clue_board_requested.connect(_on_hud_clue_board_requested)
	hud.pause_menu_requested.connect(_on_hud_pause_requested)
	hud.world_map_requested.connect(_on_hud_world_map_requested)
	ui_layer.add_child(hud)

	title_overlay = PrologueTitleOverlay.new()
	title_overlay.name = "TitleOverlay"
	title_overlay.z_index = Z_TITLE
	title_overlay.new_game_pressed.connect(_on_title_new_game)
	title_overlay.continue_pressed.connect(_on_title_continue)
	title_overlay.free_battle_pressed.connect(open_free_battle_demo)
	title_overlay.settings_pressed.connect(func() -> void: _open_pause_settings(false))
	title_overlay.quit_pressed.connect(func() -> void: get_tree().quit())
	ui_layer.add_child(title_overlay)

	dialogue_box = PrologueDialogueBox.new()
	dialogue_box.name = "DialogueBox"
	dialogue_box.z_index = Z_DIALOGUE
	dialogue_box.node_event_triggered.connect(_on_dialogue_node_event)
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	dialogue_box.blip_requested.connect(func() -> void: audio.play_sfx("dialogue_blip", -18.0))
	ui_layer.add_child(dialogue_box)

	name_modal = PrologueNameInputModal.new()
	name_modal.name = "NameInputModal"
	name_modal.z_index = Z_NAME_INPUT
	name_modal.name_confirmed.connect(_on_name_confirmed)
	ui_layer.add_child(name_modal)

	world_map = PrologueWorldMapOverlay.new()
	world_map.name = "WorldMapOverlay"
	world_map.z_index = Z_WORLD_MAP
	world_map.closed.connect(_on_modal_closed)
	world_map.fast_travel_requested.connect(_on_world_map_fast_travel)
	world_map.star_map_requested.connect(_on_star_map_requested)
	ui_layer.add_child(world_map)

	star_map = PrologueStarMapOverlay.new()
	star_map.name = "StarMapOverlay"
	star_map.z_index = Z_WORLD_MAP
	star_map.closed.connect(_on_star_map_closed)
	star_map.world_enter_requested.connect(_on_star_map_world_enter)
	ui_layer.add_child(star_map)

	clue_board = PrologueClueBoard.new()
	clue_board.name = "ClueBoard"
	clue_board.z_index = Z_CLUE_BOARD
	clue_board.closed.connect(_on_modal_closed)
	clue_board.closed.connect(_on_clue_board_closed_tutorial)
	clue_board.synth_succeeded.connect(_on_clue_synth_succeeded)
	clue_board.synth_failed.connect(func() -> void: audio.play_sfx("synth_fail", -8.0))
	clue_board.tutorial_skipped.connect(_on_clue_tutorial_skipped)
	ui_layer.add_child(clue_board)

	wiring_puzzle = PrologueWiringPuzzle.new()
	wiring_puzzle.name = "WiringPuzzle"
	wiring_puzzle.z_index = Z_PUZZLE
	wiring_puzzle.wire_snapped.connect(func() -> void: audio.play_sfx("wire_snap", -8.0))
	wiring_puzzle.puzzle_solved.connect(_on_wiring_solved)
	wiring_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(wiring_puzzle)

	terminal_puzzle = PrologueTerminalPuzzle.new()
	terminal_puzzle.name = "TerminalPuzzle"
	terminal_puzzle.z_index = Z_PUZZLE
	terminal_puzzle.key_pressed_sfx.connect(func() -> void: audio.play_sfx("term_key", -10.0))
	terminal_puzzle.error_sfx.connect(func() -> void: audio.play_sfx("term_err", -8.0))
	terminal_puzzle.puzzle_solved.connect(_on_terminal_solved)
	terminal_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(terminal_puzzle)

	venus_valve_puzzle = VenusValvePuzzleUI.new()
	venus_valve_puzzle.name = "VenusValvePuzzle"
	venus_valve_puzzle.z_index = Z_PUZZLE
	venus_valve_puzzle.valve_clicked_sfx.connect(func() -> void: audio.play_sfx("ui_click", -10.0))
	venus_valve_puzzle.steam_hiss_sfx.connect(func() -> void: audio.play_sfx("pressure_hiss", -6.0))
	venus_valve_puzzle.puzzle_solved.connect(_on_venus_valves_solved)
	venus_valve_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(venus_valve_puzzle)

	proxima_mirror_puzzle = ProximaMirrorPuzzleUI.new()
	proxima_mirror_puzzle.name = "ProximaMirrorPuzzle"
	proxima_mirror_puzzle.z_index = Z_PUZZLE
	proxima_mirror_puzzle.mirror_rotated_sfx.connect(func() -> void: audio.play_sfx("mirror_rotate", -8.0))
	proxima_mirror_puzzle.overheat_sfx.connect(func() -> void: audio.play_sfx("geiger_tick", -6.0))
	proxima_mirror_puzzle.puzzle_solved.connect(_on_proxima_mirrors_solved)
	proxima_mirror_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(proxima_mirror_puzzle)

	tauceti_ballistic_puzzle = TaucetiBallisticPuzzleUI.new()
	tauceti_ballistic_puzzle.name = "TaucetiBallisticPuzzle"
	tauceti_ballistic_puzzle.z_index = Z_PUZZLE
	tauceti_ballistic_puzzle.deflector_rotated_sfx.connect(func() -> void: audio.play_sfx("deflector_lock", -8.0))
	tauceti_ballistic_puzzle.probe_launch_sfx.connect(func() -> void: audio.play_sfx("rail_catapult", -6.0))
	tauceti_ballistic_puzzle.probe_ricochet_sfx.connect(func() -> void: audio.play_sfx("debris_impact", -6.0))
	tauceti_ballistic_puzzle.puzzle_solved.connect(_on_tauceti_ballistic_solved)
	tauceti_ballistic_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(tauceti_ballistic_puzzle)

	teegarden_heat_puzzle = TeegardenHeatPuzzleUI.new()
	teegarden_heat_puzzle.name = "TeegardenHeatPuzzle"
	teegarden_heat_puzzle.z_index = Z_PUZZLE
	teegarden_heat_puzzle.valve_adjusted_sfx.connect(func() -> void: audio.play_sfx("coolant_valve", -8.0))
	teegarden_heat_puzzle.steam_overheat_sfx.connect(func() -> void: audio.play_sfx("thermal_hiss", -6.0))
	teegarden_heat_puzzle.loop_stabilized_sfx.connect(func() -> void: audio.play_sfx("fissure_flare", -6.0))
	teegarden_heat_puzzle.puzzle_solved.connect(_on_teegarden_heat_solved)
	teegarden_heat_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(teegarden_heat_puzzle)

	skill_tree = PrologueSkillTreeModal.new()
	skill_tree.name = "SkillTreeModal"
	skill_tree.z_index = Z_SHOP
	skill_tree.closed.connect(_on_modal_closed)
	ui_layer.add_child(skill_tree)

	crafting_modal = PrologueCraftingModal.new()
	crafting_modal.name = "CraftingModal"
	crafting_modal.z_index = Z_SHOP
	crafting_modal.closed.connect(_on_modal_closed)
	ui_layer.add_child(crafting_modal)

	shop_recovery = PrologueShopRecoveryModal.new()
	shop_recovery.name = "ShopRecoveryModal"
	shop_recovery.z_index = Z_SHOP
	shop_recovery.item_purchased.connect(_on_shop_item_purchased)
	shop_recovery.clues_recovered.connect(_on_clues_recovered)
	shop_recovery.closed.connect(_on_modal_closed)
	ui_layer.add_child(shop_recovery)

	retry_modal = PrologueBattleRetryModal.new()
	retry_modal.name = "BattleRetryModal"
	retry_modal.z_index = Z_RETRY
	retry_modal.retry_requested.connect(_on_retry_battle_requested)
	retry_modal.return_to_title_requested.connect(show_title)
	ui_layer.add_child(retry_modal)

	confirm_modal = PrologueConfirmModal.new()
	confirm_modal.name = "ConfirmModal"
	confirm_modal.z_index = Z_CONFIRM
	confirm_modal.confirmed.connect(_on_confirm_accepted)
	confirm_modal.cancelled.connect(func(_aid: String) -> void: _on_modal_closed())
	ui_layer.add_child(confirm_modal)

	pause_settings = ProloguePauseSettingsModal.new()
	pause_settings.name = "PauseSettingsModal"
	pause_settings.z_index = Z_PAUSE
	pause_settings.bind_audio(audio)
	pause_settings.text_speed_changed.connect(func(rate: float) -> void: dialogue_box.chars_per_sec = rate)
	pause_settings.arrow_toggled.connect(func(en: bool) -> void: hud.arrow_enabled = en)
	pause_settings.return_to_title_requested.connect(_on_pause_return_to_title)
	pause_settings.closed.connect(_on_modal_closed)
	ui_layer.add_child(pause_settings)

	ending_overlay = PrologueEndingOverlay.new()
	ending_overlay.name = "EndingOverlay"
	ending_overlay.z_index = Z_ENDING
	ending_overlay.open_clue_board_pressed.connect(func() -> void: clue_board.open_board(p_state, p_data, false))
	ending_overlay.free_battle_pressed.connect(open_free_battle_demo)
	ending_overlay.return_to_title_pressed.connect(show_title)
	ending_overlay.next_stage_pressed.connect(_on_ending_next_stage_pressed)
	ui_layer.add_child(ending_overlay)

	# 第一章《赤沙》章末黑屏字幕（S5 启程）
	chapter_end_overlay = PrologueChapterEndOverlay.new()
	chapter_end_overlay.name = "ChapterEndOverlay"
	chapter_end_overlay.z_index = Z_ENDING
	chapter_end_overlay.return_to_title_pressed.connect(_on_chapter_end_return_title)
	chapter_end_overlay.next_chapter_pressed.connect(_on_chapter_end_next_chapter)
	ui_layer.add_child(chapter_end_overlay)

	# Full-screen 3s battle lead-in / "暂时安全了" outro (reused by every battle).
	battle_transition = PrologueBattleTransition.new()
	battle_transition.name = "BattleTransition"
	battle_transition.z_index = Z_BATTLE_TRANSITION
	ui_layer.add_child(battle_transition)

	# Reusable narration comic player: opening / departure / Mars prelude.
	comic_player = PrologueComicPlayer.new()
	comic_player.name = "ComicPlayer"
	comic_player.z_index = Z_COMIC
	ui_layer.add_child(comic_player)

	_fade_curtain = ColorRect.new()
	_fade_curtain.name = "PortalFadeCurtain"
	_fade_curtain.z_index = Z_FADE
	_fade_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_curtain.color = Color(0.02, 0.035, 0.07, 0.0)
	_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_curtain.visible = false
	ui_layer.add_child(_fade_curtain)

	# Non-blocking Battle Teaching Hint Ribbon (layer 25, above BattleBridge layer 20)
	_battle_hint_layer = CanvasLayer.new()
	_battle_hint_layer.name = "BattleHintLayer"
	_battle_hint_layer.layer = 25
	add_child(_battle_hint_layer)

	# Forced tutorial overlay (layer 26, above battles and dialogue, below free battle demo)
	tutorial_overlay = PrologueTutorialOverlay.new()
	tutorial_overlay.name = "TutorialOverlay"
	add_child(tutorial_overlay)
	tutorial_overlay.tutorial_skipped.connect(_on_tutorial_sequence_skipped)

	_battle_hint_panel = PanelContainer.new()
	_battle_hint_panel.anchor_left = 0.28
	_battle_hint_panel.anchor_right = 0.72
	_battle_hint_panel.offset_top = 180.0
	_battle_hint_panel.offset_bottom = 216.0
	_battle_hint_panel.visible = false
	_battle_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_battle_hint_panel.add_theme_stylebox_override("panel", PrologueTheme.make_pill(Color(0.05, 0.085, 0.15, 0.92), PrologueTheme.COL_GOLD, 16, 6))
	_battle_hint_layer.add_child(_battle_hint_panel)

	_battle_hint_lbl = Label.new()
	_battle_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_battle_hint_lbl.add_theme_font_size_override("font_size", 14)
	_battle_hint_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_battle_hint_panel.add_child(_battle_hint_lbl)

	# Standalone Free Battle Demo Layer
	_free_battle_layer = CanvasLayer.new()
	_free_battle_layer.name = "FreeBattleLayer"
	_free_battle_layer.layer = 30
	add_child(_free_battle_layer)


func _connect_state_signals() -> void:
	if p_state == null:
		return
	if not p_state.clue_added.is_connected(_on_state_clue_added):
		p_state.clue_added.connect(_on_state_clue_added)
	if not p_state.save_completed.is_connected(_on_state_save_completed):
		p_state.save_completed.connect(_on_state_save_completed)


func _on_state_clue_added(clue_id: String, recovered: bool) -> void:
	if p_data == null or hud == null:
		return
	var cdef: Dictionary = p_data.get_clue(clue_id)
	var title: String = str(cdef.get("title", clue_id))
	var tag: String = "回收线索" if recovered else ("补充记录" if not bool(cdef.get("required", true)) else "获得线索")
	hud.show_toast("%s：%s · %s（Tab 查看）" % [tag, clue_id, title], 3.8)
	audio.play_sfx("clue_get", -7.0)
	_refresh_hud()


func _on_state_save_completed(ok: bool, _path: String) -> void:
	if ok and hud != null and _in_gameplay:
		hud.show_autosave_badge()


# ---------------------------------------------------------------------------
# Title / New Game / Continue / Free Battle Demo
# ---------------------------------------------------------------------------

func show_title() -> void:
	close_free_battle_demo()
	if battle_transition != null:
		battle_transition.stop()
	if comic_player != null:
		comic_player.stop()
		comic_player.visible = false
	if _in_battle:
		battle_bridge.close_battle()
		_in_battle = false
		audio.set_battle_ducked(false)
	_hide_all_modals()
	_clear_world()
	_in_gameplay = false
	hud.visible = false
	ending_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	title_overlay.visible = true
	title_overlay.set_has_save(p_state.has_save())
	title_overlay.grab_default_focus()
	audio.set_area_ambience("title")


func _on_title_new_game() -> void:
	audio.play_sfx("ui_click", -8.0)
	if p_state.has_save():
		confirm_modal.open_confirm(
			"overwrite_new_game",
			"覆盖当前进度？",
			"当前已有序章存档，开始新游戏将覆盖原有记录。",
			"开始新游戏",
			"取消"
		)
	else:
		_start_new_game_with_opening_comic()


func start_new_game(seed_override: int = 0) -> void:
	p_state.new_game(seed_override)
	p_state.save_game()
	_enter_gameplay_area(p_state.current_area, p_state.spawn_id)


func _start_new_game_with_opening_comic() -> void:
	# Button path only: presets/tests may still call start_new_game() directly and skip the comic.
	_hide_all_modals()
	title_overlay.visible = false
	if p_state != null:
		p_state.set_busy(true)
	await _play_comic_file("res://data/prologue/comics/opening.json", true)
	if not is_inside_tree():
		return
	if p_state != null:
		p_state.set_busy(false)
	start_new_game()
	# The comic player owns the music during a comic; hand it back to the area ambience after P1 loads.
	audio.set_external_music_active(false, 0.5)


func _play_comic_file(data_path: String, keep_external_music: bool = false) -> void:
	if comic_player == null or not ResourceLoader.exists(data_path):
		return
	# Mute PrologueAudio music so the comic's own BGM (main_bgm) is the only track playing.
	audio.set_external_music_active(true, 0.35)
	comic_player.play_data(data_path)
	if comic_player.is_playing():
		await comic_player.finished
	if not keep_external_music:
		audio.set_external_music_active(false, 0.5)


func _on_ending_next_stage_pressed() -> void:
	audio.play_sfx("ui_click", -8.0)
	_hide_all_modals()
	ending_overlay.visible = false
	if p_state != null:
		p_state.set_busy(true)
	# Prologue gate: leave Earth → next chapter (Mars) arrival prelude. The Mars segment is reused
	# at the actual Chapter 1 opening once that chapter enters production.
	await _play_comic_file("res://data/prologue/comics/departure.json", true)
	if not is_inside_tree():
		return
	await _play_comic_file("res://data/prologue/comics/mars_prelude.json", true)
	if not is_inside_tree():
		return
	if p_state != null:
		p_state.set_busy(false)
	# 第一章《赤沙》S1：序章结局 → 离地 → 火星开场动态漫 → 乌托邦平原迫降点
	if p_state != null:
		p_state.set_flag("mars_chapter_started", true)
		p_state.save_game()
	_enter_gameplay_area("m1_utopia", "start")
	audio.set_external_music_active(false, 0.5)


func _on_title_continue() -> void:
	audio.play_sfx("ui_click", -8.0)
	if p_state.load_game():
		if p_state.prologue_complete:
			if p_state.is_flag_true("ch5_teegarden_started") or p_state.current_area.begins_with("teegarden_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch4_tauceti_started") or p_state.current_area.begins_with("tauceti_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch3_proxima_started") or p_state.current_area.begins_with("proxima_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch2_venus_started") or p_state.current_area.begins_with("venus_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("mars_chapter_started") or p_state.current_area.begins_with("m1_") or p_state.current_area.begins_with("m2_") or p_state.current_area.begins_with("m3_"):
				# 第一章进行中 / S1 已完成：直接回到火星当前进度
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			else:
				_open_ending_screen()
		else:
			_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
	else:
		_start_new_game_with_opening_comic()


func open_free_battle_demo() -> void:
	close_free_battle_demo()
	audio.set_battle_ducked(true)
	var packed: PackedScene = load("res://src/ui/battle_screen.tscn") as PackedScene
	if packed == null:
		return
	_free_battle_screen = packed.instantiate() as BattleScreen
	_free_battle_screen.configure_shared(gd, null)
	_free_battle_screen.return_to_menu_requested.connect(close_free_battle_demo)
	_free_battle_layer.add_child(_free_battle_screen)
	title_overlay.visible = false
	ending_overlay.visible = false
	hud.visible = false


func close_free_battle_demo() -> void:
	if _free_battle_screen != null and is_instance_valid(_free_battle_screen):
		_free_battle_screen.queue_free()
	_free_battle_screen = null
	audio.set_battle_ducked(false)
	if not _in_gameplay:
		title_overlay.visible = true
		title_overlay.set_has_save(p_state.has_save())


# ---------------------------------------------------------------------------
# Area Loading & World Management
# ---------------------------------------------------------------------------

func _clear_world() -> void:
	if current_area != null and is_instance_valid(current_area):
		current_area.queue_free()
	current_area = null
	player = null
	camera = null


func _enter_gameplay_area(area_id: String, sp_id: String = "", pos_override: Vector2 = Vector2(-1.0, -1.0)) -> bool:
	if not AREA_SCENES.has(area_id):
		push_error("PrologueMain: unknown area '%s'" % area_id)
		return false
	_hide_all_modals()
	title_overlay.visible = false
	ending_overlay.visible = false
	_clear_world()

	var scene_path: String = str(AREA_SCENES[area_id])
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("PrologueMain: failed to load area scene %s" % scene_path)
		return false
	var area_inst: PrologueAreaBase = packed.instantiate() as PrologueAreaBase
	if area_inst == null:
		return false
	world_root.add_child(area_inst)
	area_inst.build_area()
	area_inst.interact_requested.connect(_on_area_interact)
	area_inst.proximity_triggered.connect(_on_area_proximity)
	area_inst.portal_walked_in.connect(_on_portal_walked_in)
	area_inst.portal_locked_bumped.connect(_on_portal_locked_bumped)
	current_area = area_inst

	var chosen_spawn: String = sp_id if sp_id != "" else str(p_data.get_area(area_id).get("default_spawn", "start"))
	var spawn_pos: Vector2 = pos_override if (pos_override.x > 0.0 and pos_override.y > 0.0) else area_inst.get_spawn_position(chosen_spawn)
	p_state.enter_area(area_id, chosen_spawn, spawn_pos)

	# Spawn Hero 417 inside Area's YSortLayer + strictly clamped Camera2D
	player = ProloguePlayerController.new()
	player.name = "Hero417"
	player.step_tick.connect(func() -> void: audio.play_sfx("footstep", -15.0))
	area_inst.y_sort_layer.add_child(player)
	player.teleport_to(spawn_pos, "right")

	camera = Camera2D.new()
	camera.name = "PlayerCamera"
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(PrologueAreaBase.MAP_WIDTH)
	camera.limit_bottom = int(PrologueAreaBase.MAP_HEIGHT)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)
	camera.make_current()
	camera.reset_smoothing()

	_in_gameplay = true
	_portal_cooldown = 0.65
	hud.visible = true
	p_state.set_busy(false)
	area_inst.refresh_visual_state(p_state)
	audio.set_area_ambience(area_id)
	_refresh_hud()
	p_state.save_game()

	# First entry auto dialogue for P1
	if area_id == "p1_pipe" and not p_state.is_flag_true("p1_intro_shown"):
		p_state.set_flag("p1_intro_shown", true)
		_play_dialogue_id("d_p1_start")
	# 第一章 S1 首次进入：出舱 + 低重力说明
	if area_id == "m1_utopia" and not p_state.is_flag_true("m1_intro_shown"):
		p_state.set_flag("m1_intro_shown", true)
		_play_dialogue_id("d_m1_start")
	# 第一章 S2 首次进入
	if area_id == "m2_valles" and not p_state.is_flag_true("m2_intro_shown"):
		p_state.set_flag("m2_intro_shown", true)
		_play_dialogue_id("d_m2_start")
	# 第一章 S3 首次进入
	if area_id == "m3_polar" and not p_state.is_flag_true("m3_intro_shown"):
		p_state.set_flag("m3_intro_shown", true)
		_play_dialogue_id("d_m3_start")
	# 第二章《熔压》首次进入
	if area_id == "venus_cloud" and not p_state.is_flag_true("ch2_v1_intro_shown"):
		p_state.set_flag("ch2_v1_intro_shown", true)
		_play_dialogue_id("d_v1_start")
	if area_id == "venus_anchor" and not p_state.is_flag_true("ch2_v2_intro_shown"):
		p_state.set_flag("ch2_v2_intro_shown", true)
		_play_dialogue_id("d_v2_start")
	# 第三章《永昼》首次进入
	if area_id == "proxima_term" and not p_state.is_flag_true("ch3_p1_intro_shown"):
		p_state.set_flag("ch3_p1_intro_shown", true)
		_play_dialogue_id("d_p3_start")
	if area_id == "proxima_base" and not p_state.is_flag_true("ch3_p2_intro_shown"):
		p_state.set_flag("ch3_p2_intro_shown", true)
		_play_dialogue_id("d_p3_base_start")
	# 第四章《碎环》首次进入
	if area_id == "tauceti_ring" and not p_state.is_flag_true("ch4_r1_intro_shown"):
		p_state.set_flag("ch4_r1_intro_shown", true)
		_play_dialogue_id("d_c4_start")
	if area_id == "tauceti_surface" and not p_state.is_flag_true("ch4_s2_intro_shown"):
		p_state.set_flag("ch4_s2_intro_shown", true)
		_play_dialogue_id("d_c4_surface_start")
	# 第五章《灼缘》首次进入
	if area_id == "teegarden_hot" and not p_state.is_flag_true("ch5_h1_intro_shown"):
		p_state.set_flag("ch5_h1_intro_shown", true)
		_play_dialogue_id("d_t5_start")
	if area_id == "teegarden_station" and not p_state.is_flag_true("ch5_s2_intro_shown"):
		p_state.set_flag("ch5_s2_intro_shown", true)
		_play_dialogue_id("d_t5_station_start")
	return true


func _process(delta: float) -> void:
	if _battle_hint_timer > 0.0:
		_battle_hint_timer -= delta
		if _battle_hint_timer <= 0.0 and _battle_hint_panel != null:
			_battle_hint_panel.visible = false

	if not _in_gameplay or _in_battle:
		return
	if p_state != null:
		p_state.playtime_seconds += delta
	if _portal_cooldown > 0.0:
		_portal_cooldown = maxf(0.0, _portal_cooldown - delta)
	if _locked_portal_toast_cd > 0.0:
		_locked_portal_toast_cd = maxf(0.0, _locked_portal_toast_cd - delta)

	var modal_open: bool = _is_any_modal_open() or _is_transitioning
	var tutorial_locks_move: bool = tutorial_overlay != null and tutorial_overlay.is_active() and not tutorial_overlay.allows_movement()
	if hud != null:
		hud.set_explore_controls_visible(not modal_open)
		hud.set_dialogue_focus(dialogue_box != null and dialogue_box.visible)
	if player != null:
		player.input_locked = modal_open or tutorial_locks_move
		p_state.player_pos = player.position
		if hud != null:
			hud.update_minimap_player(player.position, player.facing)

	if current_area != null and player != null:
		current_area.set_world_markers_visible(not modal_open)
		var allow_auto: bool = (not modal_open and not p_state.busy and not tutorial_locks_move)
		var allow_walkin: bool = (allow_auto and _portal_cooldown <= 0.0)
		var nearest: Dictionary = current_area.update_player_proximity(player.position, allow_auto, allow_walkin)
		hud.set_interact_prompt("" if modal_open else str(nearest.get("prompt", "")))

		# Update HUD edge objective arrow
		var obj_pos: Vector2 = current_area.get_active_objective_target(p_state)
		if obj_pos.x >= 0.0 and not modal_open:
			var diff: Vector2 = obj_pos - player.position
			hud.set_objective_direction(diff, diff.length() > 140.0)
		else:
			hud.set_objective_direction(Vector2.ZERO, false)


func _unhandled_input(ev: InputEvent) -> void:
	if not _in_gameplay or _in_battle or _is_transitioning or _is_any_modal_open():
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if not ke.pressed or ke.echo:
			return
		if ke.keycode == KEY_E or ke.keycode == KEY_SPACE:
			var interacted: bool = false
			if current_area != null and player != null:
				interacted = current_area.trigger_nearest_interact(player.position)
			if interacted:
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_SPACE and p_state != null and p_state.current_area == "m1_utopia":
				# 火星低重力：空格跳一下（仅 S1 区域）
				get_viewport().set_input_as_handled()
				if player != null:
					player.low_gravity_jump()
		elif ke.keycode == KEY_M:
			get_viewport().set_input_as_handled()
			_on_hud_world_map_requested()
		elif ke.keycode == KEY_TAB:
			get_viewport().set_input_as_handled()
			_on_hud_clue_board_requested()
		elif ke.keycode == KEY_T:
			get_viewport().set_input_as_handled()
			_open_skill_tree()
		elif ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_hud_pause_requested()


func _on_portal_walked_in(_portal_id: String, meta: Dictionary) -> void:
	if p_state.busy or _is_any_modal_open() or _is_transitioning or _portal_cooldown > 0.0:
		return
	_handle_area_exit(meta)


func _on_portal_locked_bumped(_portal_id: String, lock_hint: String) -> void:
	if _locked_portal_toast_cd > 0.0 or hud == null:
		return
	_locked_portal_toast_cd = 2.4
	hud.show_toast("通道锁定：%s" % lock_hint, 2.8)


# ---------------------------------------------------------------------------
# Hotspot Interaction & Story Trigger Chain (§6.1 - §6.6 & §7.2)
# ---------------------------------------------------------------------------

func _on_area_interact(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.busy or _is_any_modal_open():
		return
	audio.play_sfx("ui_click", -10.0)
	_handle_hotspot(hotspot_id, meta)


func _on_area_proximity(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.busy or _is_any_modal_open():
		return
	_handle_hotspot(hotspot_id, meta)


func _handle_hotspot(hotspot_id: String, meta: Dictionary) -> void:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		tutorial_overlay.notify_event("hotspot")
	var htype: String = str(meta.get("type", ""))
	match htype:
		"leak":
			_handle_p1_leak(int(meta.get("leak_index", 1)))
		"optional_cache":
			if p_state.claim_reward_once("P1_TOOL_CACHE", { "shards": 10 }).get("claimed", false):
				hud.show_toast("获得光铸点 +10（遗落工具柜）")
				_play_dialogue_id("d_p1_tool_cache")
				p_state.save_game()
		"story_box":
			var lcnt: int = int(p_state.get_flag("p1_leaks", 0))
			if lcnt < 3:
				hud.show_toast("先修好管廊全部 3 处漏点（当前 %d/3）。" % lcnt)
				return
			_play_dialogue_id("d_p1_box_312")
		"exit":
			_handle_area_exit(meta)
		"npc":
			_handle_npc_dialogue(hotspot_id)
		"clue_object":
			_handle_clue_object(hotspot_id, str(meta.get("clue_id", "")))
		"event_anchor":
			_handle_event_anchor(str(meta.get("anchor_id", "")))
		"story_battle":
			_handle_story_battle(hotspot_id, str(meta.get("battle_id", "")))
		"optional_battle":
			var obid: String = str(meta.get("battle_id", ""))
			if not p_state.is_battle_won(obid):
				_start_prologue_battle(obid)
		"bridge_cross":
			_pending_post_dialogue_action = "p3_after_bridge_meet"
			_play_dialogue_id("d_p3_bridge_meet")
		"bridge_hop":
			if player != null and meta.has("dest_pos"):
				var dp: Vector2 = meta["dest_pos"] as Vector2
				var fd: String = str(meta.get("facing", "right"))
				audio.play_sfx("door_slide", -10.0)
				player.teleport_to(dp, fd)
				p_state.player_pos = dp
				p_state.save_game()
		"npc_418_clue":
			if not p_state.is_flag_true("clue_tutorial_done"):
				_play_dialogue_id("d_p3_clue_tutorial")
			else:
				_open_clue_board(false)
		"supply_shelf":
			var r: Dictionary = p_state.claim_reward_once("P4_SUPPLIES", {
				"supplies": { "oxygen": 2, "fuel": 4, "biomaterial": 1 },
			})
			if bool(r.get("claimed", false)):
				hud.show_toast("补给清点完成：氧气罐×2、燃料棒×4、生物材料×1")
				_play_dialogue_id("d_p4_supplies")
				p_state.save_game()
		"npc_seven":
			_handle_p4_seven()
		"shop":
			_open_shop_modal()
		"puzzle_wiring":
			if not p_state.is_flag_true("p4_c07") and not p_state.is_flag_true("p4_puzzle_available"):
				hud.show_toast("配电箱锁着。先去正门处理补给，再找 7 号拿回路图。")
				return
			if not p_state.is_flag_true("p4_lift_powered"):
				_play_dialogue_id("d_p4_wiring_intro")
			else:
				_open_wiring_puzzle()
		"puzzle_terminal":
			if not p_state.is_flag_true("p5_terminal_unlocked"):
				_play_dialogue_id("d_p5_terminal_intro")
			else:
				_open_terminal_puzzle()
		"upgrade_bench":
			var up: Dictionary = p_state.claim_p5_upgrade()
			if bool(up.get("claimed", false)):
				hud.show_toast("已安装模块：余熵扩容（每回合 EP 上限 +1）")
				_play_dialogue_id("d_p5_upgrade")
				p_state.save_game()
		"pre_supply":
			var pre: Dictionary = p_state.claim_b04_pre_supply()
			if bool(pre.get("claimed", false)):
				hud.show_toast("获得 418 战前补给：压缩氧气×2、过载线圈、坍缩协议")
				_play_dialogue_id("d_p6_pre_supply")
				p_state.save_game()
		"ending_board":
			if p_state.is_battle_won("B04"):
				_pending_post_dialogue_action = "p6_ending_credits"
				_play_dialogue_id("d_p6_takeoff")
		"mars_repair":
			_handle_mars_repair(hotspot_id, meta)
		"mars_battle":
			_handle_mars_battle(hotspot_id, meta)
		"mars_finish":
			_handle_mars_finish()
		"mars_airlock":
			_handle_mars_airlock(hotspot_id, meta)
		"mars_gardener":
			_handle_mars_gardener(hotspot_id, meta)
		"mars_log":
			_handle_mars_log(hotspot_id, meta)
		"mars_unlock_em":
			_handle_mars_unlock_em(hotspot_id, meta)
		"mars_s2_finish":
			_handle_mars_s2_finish()
		"mars_elevator":
			_handle_mars_elevator(hotspot_id, meta)
		"mars_s3_finish":
			_handle_mars_s3_finish()
		"mars_decide":
			_handle_mars_decide()
		"mars_launch":
			_handle_mars_launch()
		"mars_gather":
			_handle_mars_gather(hotspot_id, meta)
		"mars_workbench":
			_handle_mars_workbench()
		"venus_log":
			_handle_venus_log(hotspot_id, meta)
		"venus_crew":
			_handle_venus_crew(hotspot_id, meta)
		"venus_gather":
			_handle_mars_gather(hotspot_id, meta)
		"venus_battle":
			_handle_venus_battle(hotspot_id, meta)
		"venus_valves":
			_handle_venus_valves(meta)
		"venus_unlock_pressure":
			_handle_venus_unlock_pressure(meta)
		"venus_decide":
			_handle_venus_decide()
		"proxima_log":
			_handle_proxima_log(hotspot_id, meta)
		"proxima_crew":
			_handle_proxima_log(hotspot_id, meta)
		"proxima_gather":
			_handle_mars_gather(hotspot_id, meta)
		"proxima_battle":
			_handle_proxima_battle(hotspot_id, meta)
		"proxima_mirrors":
			_handle_proxima_mirrors(meta)
		"proxima_linyan_rescue":
			_handle_proxima_linyan_rescue(meta)
		"proxima_unlock_radiation":
			_handle_proxima_unlock_radiation(meta)
		"proxima_decide":
			_handle_proxima_decide()
		"tauceti_log":
			_handle_tauceti_log(hotspot_id, meta)
		"tauceti_crew":
			_handle_tauceti_log(hotspot_id, meta)
		"tauceti_gather":
			_handle_mars_gather(hotspot_id, meta)
		"tauceti_battle":
			_handle_tauceti_battle(hotspot_id, meta)
		"tauceti_ballistic":
			_handle_tauceti_ballistic(meta)
		"tauceti_supply":
			_handle_tauceti_supply(meta)
		"tauceti_decide":
			_handle_tauceti_decide()
		"teegarden_log":
			_handle_teegarden_log(hotspot_id, meta)
		"teegarden_crew":
			_handle_teegarden_log(hotspot_id, meta)
		"teegarden_gather":
			_handle_mars_gather(hotspot_id, meta)
		"teegarden_battle":
			_handle_teegarden_battle(hotspot_id, meta)
		"teegarden_heat_puzzle":
			_handle_teegarden_heat_puzzle(meta)
		"teegarden_cooling_reward":
			_handle_teegarden_cooling_reward(meta)
		"teegarden_decide":
			_handle_teegarden_decide()
	_refresh_area_and_hud()


# ---------------------------------------------------------------------------
# 第一章《赤沙》· S1 乌托邦平原
# ---------------------------------------------------------------------------

func _handle_mars_repair(hotspot_id: String, meta: Dictionary) -> void:
	var kind: String = str(meta.get("repair_kind", ""))
	var area_prefix: String = p_state.current_area.left(2)   # m1 / m2 / m3
	if kind == "" or p_state.is_flag_true("%s_%s_fixed" % [area_prefix, kind]):
		return
	_pending_mars_repair = meta.duplicate(true)
	_pending_mars_repair["hotspot_id"] = hotspot_id
	_pending_mars_repair["area_prefix"] = area_prefix
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_mars_battle(hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "M1-01":
		if not (p_state.is_flag_true("m1_gear_fixed") and p_state.is_flag_true("m1_intake_fixed") and p_state.is_flag_true("m1_ice_fixed")):
			hud.show_toast("先把起落架、进气口和冰层都处理完。")
			return
		if not p_state.is_flag_true("m1_antenna_found"):
			hud.show_toast("7 号在旧太阳能板残骸那边，先去听听旧天线。")
			return
	elif bid == "M2-01":
		if not (p_state.is_flag_true("m2_airlock_open") and p_state.is_flag_true("m2_logs_read") and p_state.is_flag_true("m2_greenhouse_seen")):
			hud.show_toast("先打开气闸，读过日志、看过温室。")
			return
	elif bid == "M3-01":
		if not (p_state.is_flag_true("m3_bridge_fixed") and p_state.is_flag_true("m3_elevator_fixed") and p_state.is_flag_true("m3_subglacial_seen")):
			hud.show_toast("先处理冰桥、修好电梯，再下冰下湖。")
			return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_mars_finish() -> void:
	if not p_state.is_battle_won("M1-01"):
		return
	_play_dialogue_id("d_m1_s1_end")


func _handle_mars_airlock(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.is_flag_true("m2_airlock_open"):
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_m2_airlock")))


func _handle_mars_gardener(hotspot_id: String, meta: Dictionary) -> void:
	if not p_state.is_flag_true("m2_airlock_open"):
		hud.show_toast("先打开气闸门。")
		return
	if p_state.is_flag_true("m2_gardener_met"):
		return
	p_state.set_flag("m2_gardener_met", true)
	_pending_post_dialogue_action = "m2_after_gardener"
	_play_dialogue_id(str(meta.get("dialogue_id", "d_m2_gardener")))


func _handle_mars_log(hotspot_id: String, meta: Dictionary) -> void:
	if not p_state.is_flag_true("m2_airlock_open"):
		hud.show_toast("先打开气闸门。")
		return
	# 从区域数据里取 sets_flag（例如 m2_logs_read / m2_greenhouse_seen / m2_briefing_read）
	var area_def: Dictionary = p_data.get_area(p_state.current_area)
	for hs_raw: Variant in (area_def.get("hotspots", []) as Array):
		if typeof(hs_raw) == TYPE_DICTIONARY and str((hs_raw as Dictionary).get("id", "")) == hotspot_id:
			var hs: Dictionary = hs_raw as Dictionary
			var sf: String = str(hs.get("sets_flag", ""))
			if sf != "":
				p_state.set_flag(sf, true)
			var dlg_id: String = str(meta.get("dialogue_id", ""))
			if dlg_id == "":
				dlg_id = str(hs.get("dialogue_id", ""))
			if dlg_id != "":
				_play_dialogue_id(dlg_id)
			p_state.save_game()
			_refresh_area_and_hud()
			return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_mars_unlock_em(hotspot_id: String, meta: Dictionary) -> void:
	if not p_state.is_flag_true("m2_airlock_open"):
		hud.show_toast("先打开气闸门。")
		return
	if p_state.is_flag_true("m2_em_unlocked"):
		return
	_pending_post_dialogue_action = "m2_unlock_em"
	_play_dialogue_id(str(meta.get("dialogue_id", "d_m2_coil")))


func _handle_mars_s2_finish() -> void:
	if not p_state.is_battle_won("M2-01"):
		return
	_play_dialogue_id("d_m2_s2_end")


func _handle_mars_elevator(hotspot_id: String, meta: Dictionary) -> void:
	if not p_state.is_flag_true("m3_bridge_fixed"):
		hud.show_toast("先处理冰桥。")
		return
	if p_state.is_flag_true("m3_elevator_fixed"):
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_m3_elevator")))


func _handle_mars_s3_finish() -> void:
	if not p_state.is_battle_won("M3-01"):
		return
	_play_dialogue_id("d_m3_s3_end")


func _handle_mars_decide() -> void:
	if not p_state.is_flag_true("m3_s3_complete"):
		hud.show_toast("先完成北极冰盖。")
		return
	if p_state.is_flag_true("m4_s4_complete"):
		hud.show_toast("已经做过决定了。")
		return
	_play_dialogue_id("d_m4_decide")


func _handle_mars_launch() -> void:
	if not p_state.is_flag_true("m4_s4_complete"):
		hud.show_toast("先在主控室做决定。")
		return
	if p_state.is_flag_true("m5_complete"):
		hud.show_toast("第一章已完成。下一站：金星（待续）。")
		return
	_play_dialogue_id("d_m5_k7")


func _handle_mars_gather(hotspot_id: String, meta: Dictionary) -> void:
	var flag_key: String = "gathered_%s" % hotspot_id
	if p_state.is_flag_true(flag_key):
		return
	var res_id: String = str(meta.get("resource_id", ""))
	var amount: int = maxi(1, int(roundf(float(meta.get("amount", 1)))))
	if res_id != "" and p_state.add_resource(res_id, amount):
		p_state.set_flag(flag_key, true)
		p_state.save_game()
		var area_def: Dictionary = p_data.get_area(p_state.current_area)
		var res_name: String = res_id
		for rk: String in p_data.crafting_resource_order:
			if rk == res_id:
				res_name = str(p_data.crafting_resources[rk].get("name", res_id))
		hud.show_toast("拾取：%s ×%d" % [res_name, amount], 2.6)
		audio.play_sfx("clue_get", -10.0)
		_refresh_area_and_hud()


func _handle_mars_workbench() -> void:
	audio.play_sfx("ui_click", -10.0)
	p_state.set_busy(true)
	crafting_modal.open_bench(p_state, p_data)


func _on_chapter_end_return_title() -> void:
	audio.play_sfx("ui_click", -8.0)
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	show_title()


func _on_chapter_end_next_chapter() -> void:
	audio.play_sfx("ui_click", -8.0)
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null and p_state.is_flag_true("ch4_tauceti_complete") and not p_state.is_flag_true("ch5_teegarden_complete"):
		await _enter_teegarden_chapter_with_comic()
	elif p_state != null and p_state.is_flag_true("ch3_proxima_complete") and not p_state.is_flag_true("ch4_tauceti_complete"):
		await _enter_tauceti_chapter_with_comic()
	elif p_state != null and p_state.is_flag_true("ch2_venus_complete") and not p_state.is_flag_true("ch3_proxima_complete"):
		await _enter_proxima_chapter_with_comic()
	elif p_state != null and p_state.is_flag_true("m5_complete") and not p_state.is_flag_true("ch2_venus_complete"):
		await _enter_venus_chapter_with_comic()
	else:
		show_title()


func _enter_teegarden_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(true)
	await _play_comic_file("res://data/prologue/comics/teegarden_arrival.json", true)
	if not is_inside_tree():
		return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch5_teegarden_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.save_game()
	_enter_gameplay_area("teegarden_hot", "start")
	audio.set_external_music_active(false, 0.5)


func _enter_tauceti_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(true)
	await _play_comic_file("res://data/prologue/comics/tauceti_arrival.json", true)
	if not is_inside_tree():
		return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch4_tauceti_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.save_game()
	_enter_gameplay_area("tauceti_ring", "start")
	audio.set_external_music_active(false, 0.5)


func _enter_proxima_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(true)
	await _play_comic_file("res://data/prologue/comics/proxima_arrival.json", true)
	if not is_inside_tree():
		return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch3_proxima_started", true)
		p_state.save_game()
	_enter_gameplay_area("proxima_term", "start")
	audio.set_external_music_active(false, 0.5)


func _enter_venus_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(true)
	await _play_comic_file("res://data/prologue/comics/venus_arrival.json", true)
	if not is_inside_tree():
		return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch2_venus_started", true)
		p_state.save_game()
	_enter_gameplay_area("venus_cloud", "start")
	audio.set_external_music_active(false, 0.5)


func _open_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 398 年，冬。\n离开火星。\n船上七个人。\n\n下一站：金星。",
			"第一章《赤沙》 · 完",
			"CHAPTER 1 // CHISHA",
			"启程 · 金星《熔压》"
		)


func _open_venus_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 399 年，春。\n离开金星硫酸云海。\n航线：木星轨道导航站 → 太阳系外缘节点。\n\n下一站：比邻星 b。",
			"第二章《熔压》 · 完",
			"CHAPTER 2 // RONGYA",
			"跃迁 · 比邻星 b《永昼》"
		)


func _open_proxima_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 399 年，秋。\n离开比邻星 b 晨昏带。\nK-7 上多了一个名字：E-04 · 林砚。\n\n下一站：Tau Ceti e。",
			"第三章《永昼》 · 完",
			"CHAPTER 3 // YONGZHOU",
			"启程 · Tau Ceti e《碎环》"
		)


func _open_tauceti_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 400 年，春。\n离开 Tau Ceti e 碎屑带。\n带走弹射站的质量数据与第四段星图。\n\n下一站：蒂加登星 b。",
			"第四章《碎环》 · 完",
			"CHAPTER 4 // SUIHUAN",
			"启程 · 蒂加登星 b《灼缘》"
		)


func _open_teegarden_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 400 年，夏。\n离开蒂加登星 b 热边阴影带。\n我们在别人已经放弃的地方，捡他们的灯。\n\n下一站：TRAPPIST-1e。",
			"第五章《灼缘》 · 完",
			"CHAPTER 5 // ZHUOYUAN",
			""
		)


# ---------------------------------------------------------------------------
# 第二章《熔压》· 金星
# ---------------------------------------------------------------------------

func _handle_venus_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "venus_cloud" and hotspot_id != "V1-01" and not p_state.is_flag_true("ch2_v1_airlock"):
		hud.show_toast("先检查气闸对接环。")
		return
	if p_state.current_area == "venus_anchor" and hotspot_id in ["V2-03", "V2-04"] and not p_state.is_flag_true("ch2_valves_balanced"):
		hud.show_toast("先在三阀配平站调平压力，打开控制室。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_venus_crew(hotspot_id: String, meta: Dictionary) -> void:
	_handle_venus_log(hotspot_id, meta)


func _handle_venus_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "V1-01":
		if not (p_state.is_flag_true("ch2_v1_airlock") and p_state.is_flag_true("ch2_v1_gauge") and p_state.is_flag_true("ch2_v1_fuel")):
			hud.show_toast("先检查气闸、压力表和加油口。")
			return
	elif bid == "V1-O1" and not p_state.is_flag_true("ch2_v1_supply"):
		hud.show_toast("先检查废弃补给舱。")
		return
	elif bid == "V1-O2" and not p_state.is_flag_true("ch2_v1_comms"):
		hud.show_toast("先监听旧通信机。")
		return
	elif bid == "V2-BOSS" and not p_state.is_flag_true("ch2_pressure_unlocked"):
		hud.show_toast("先在压力控制室接入压力调节模块。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_venus_valves(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch2_valves_balanced"):
		_open_venus_valves_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_v2_valves_intro")))


func _open_venus_valves_puzzle() -> void:
	if venus_valve_puzzle == null:
		return
	p_state.set_busy(true)
	venus_valve_puzzle.open_puzzle(p_state)


func _on_venus_valves_solved(_res: Dictionary) -> void:
	audio.play_sfx("pressure_hiss", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	hud.show_toast("三阀配平完成！压力控制室已解锁。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_v2_valves_done")


func _handle_venus_unlock_pressure(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch2_312_seg1"):
		hud.show_toast("先读取控制室终端里 312 的录音。")
		return
	if p_state.is_flag_true("ch2_pressure_unlocked"):
		return
	_pending_post_dialogue_action = "ch2_unlock_pressure"
	_play_dialogue_id(str(meta.get("dialogue_id", "d_v2_regulator")))


func _handle_venus_decide() -> void:
	if not p_state.is_battle_won("V2-BOSS"):
		hud.show_toast("先停下旧锚 A-1。")
		return
	_play_dialogue_id("d_v4_decide")


# ---------------------------------------------------------------------------
# 第三章《永昼》· 比邻星 b
# ---------------------------------------------------------------------------

func _handle_proxima_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "proxima_term" and hotspot_id != "P3-01" and hotspot_id != "P3-12" and not p_state.is_flag_true("ch3_p1_lander"):
		hud.show_toast("先检查 K-7 外壳剂量读数。")
		return
	if p_state.current_area == "proxima_base" and hotspot_id in ["P3B-04", "P3B-05"] and not p_state.is_flag_true("ch3_mirrors_aligned"):
		hud.show_toast("先校准晨昏镜，恢复基地与地下医疗舱供电。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_proxima_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "P3-01":
		if not (p_state.is_flag_true("ch3_p1_lander") and p_state.is_flag_true("ch3_p1_monitor") and p_state.is_flag_true("ch3_p1_gate")):
			hud.show_toast("先检查着陆点、辐射监测桩与旧基地外闸。")
			return
	elif bid == "P3-O1" and not p_state.is_flag_true("ch3_p1_vent"):
		hud.show_toast("先监听暗区通风井。")
		return
	elif bid == "P3-BOSS" and not p_state.is_flag_true("ch3_radiation_unlocked"):
		hud.show_toast("先在基地内接入耐辐射屏蔽模块，解锁辐射元素。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_proxima_mirrors(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch3_mirrors_aligned"):
		_open_proxima_mirrors_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_p3_mirrors_intro")))


func _open_proxima_mirrors_puzzle() -> void:
	if proxima_mirror_puzzle == null:
		return
	p_state.set_busy(true)
	proxima_mirror_puzzle.open_puzzle(p_state)


func _on_proxima_mirrors_solved(_res: Dictionary) -> void:
	audio.play_sfx("mirror_rotate", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	hud.show_toast("晨昏镜光路锁定！地下医疗隔离舱与终端供电恢复。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_p3_mirrors_done")


func _handle_proxima_linyan_rescue(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch3_mirrors_aligned"):
		hud.show_toast("先校准晨昏镜恢复供电，再开启地下医疗隔离舱。")
		return
	if p_state.is_flag_true("ch3_linyan_rescued"):
		_play_dialogue_id("d_p3_linyan_after")
		return
	_pending_post_dialogue_action = "ch3_linyan_joined"
	_play_dialogue_id(str(meta.get("dialogue_id", "d_p3_linyan_rescue")))


func _handle_proxima_unlock_radiation(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch3_312_seg2"):
		hud.show_toast("先读取医疗导航终端里 312 的第 2 段记录。")
		return
	if p_state.is_flag_true("ch3_radiation_unlocked"):
		return
	_pending_post_dialogue_action = "ch3_unlock_radiation"
	_play_dialogue_id(str(meta.get("dialogue_id", "d_p3_rad_module")))


func _handle_proxima_decide() -> void:
	if not p_state.is_battle_won("P3-BOSS"):
		hud.show_toast("先停下旧基地 B-1 核心。")
		return
	_play_dialogue_id("d_p3_s4_decide")


# ---------------------------------------------------------------------------
# 第四章《碎环》· Tau Ceti e
# ---------------------------------------------------------------------------

func _handle_tauceti_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "tauceti_ring" and hotspot_id != "C4-01" and hotspot_id != "C4-10" and hotspot_id != "C4-12" and not p_state.is_flag_true("ch4_r1_dock"):
		hud.show_toast("先检查停靠坞里的 K-7 船壳伤。")
		return
	if p_state.current_area == "tauceti_surface" and hotspot_id == "C4S-04" and not (p_state.is_flag_true("ch4_s2_dome") and p_state.is_flag_true("ch4_s2_layers")):
		hud.show_toast("先勘察击穿穹顶与两层旧着陆架。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_tauceti_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "C4-01":
		if not (p_state.is_flag_true("ch4_r1_dock") and p_state.is_flag_true("ch4_ballistic_clue_read")):
			hud.show_toast("先检查停靠坞与偏转器观测台。")
			return
	elif bid == "C4-O1" and not p_state.is_flag_true("ch4_crew_toma"):
		hud.show_toast("先找托马确认外舱异常频段。")
		return
	elif bid == "C4-BOSS" and not p_state.is_flag_true("ch4_312_seg3"):
		hud.show_toast("先在旧营地导航终端读取 312 的第 3 段记录。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_tauceti_ballistic(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch4_r1_dock"):
		hud.show_toast("先检查停靠坞里的 K-7 船壳伤。")
		return
	if p_state.is_flag_true("ch4_ballistic_solved"):
		_open_tauceti_ballistic_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_c4_puzzle_intro")))


func _open_tauceti_ballistic_puzzle() -> void:
	if tauceti_ballistic_puzzle == null:
		return
	p_state.set_busy(true)
	tauceti_ballistic_puzzle.open_puzzle(p_state)


func _on_tauceti_ballistic_solved(_res: Dictionary) -> void:
	audio.play_sfx("rail_catapult", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	hud.show_toast("碎环弹道贯通！3 处碎屑堵塞点已清除。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_c4_puzzle_done")


func _handle_tauceti_supply(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch4_s2_supply"):
		return
	var res: Dictionary = p_state.claim_ch4_supply_cache()
	audio.play_sfx("clue_get", -6.0)
	var added: Array = res.get("cards_added", []) as Array
	if not added.is_empty():
		hud.show_toast("搜检补给箱：获得动能卡「碎屑弹弓」+ 40 光铸点！", 3.6)
	else:
		hud.show_toast("搜检补给箱：获得 40 光铸点！", 3.0)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_c4_supply")))


func _handle_tauceti_decide() -> void:
	if not p_state.is_battle_won("C4-BOSS"):
		hud.show_toast("先停下撞击平原的清道夫 C-1。")
		return
	_play_dialogue_id("d_c4_s4_decide")


# ---------------------------------------------------------------------------
# 第五章《灼缘》· 蒂加登星 b
# ---------------------------------------------------------------------------

func _handle_teegarden_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "teegarden_hot" and hotspot_id != "T5-01" and hotspot_id != "T5-10" and hotspot_id != "T5-11" and not p_state.is_flag_true("ch5_h1_landing"):
		hud.show_toast("先核查 K-7 阴影停泊带的热载读数。")
		return
	if p_state.current_area == "teegarden_station" and hotspot_id == "T5S-04" and not p_state.is_flag_true("ch5_heat_loop_solved"):
		hud.show_toast("先在热交换回路控制台稳住三联冷却阀，打开控制室。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_teegarden_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "T5-01":
		if not (p_state.is_flag_true("ch5_h1_landing") and p_state.is_flag_true("ch5_h1_fissure")):
			hud.show_toast("先检查阴影停泊带与地热裂隙勘测点。")
			return
	elif bid == "T5-O1" and not p_state.is_flag_true("ch5_crew_toma"):
		hud.show_toast("先找托马确认裂隙区的过热回收机热源。")
		return
	elif bid == "T5-BOSS" and not p_state.is_flag_true("ch5_312_seg4"):
		hud.show_toast("先在热站主控记录仪读取 312 的第 4 段记录。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_teegarden_heat_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch5_heat_loop_solved"):
		_open_teegarden_heat_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_t5_puzzle_intro")))


func _open_teegarden_heat_puzzle() -> void:
	if teegarden_heat_puzzle == null:
		return
	p_state.set_busy(true)
	teegarden_heat_puzzle.open_puzzle(p_state)


func _on_teegarden_heat_solved(_res: Dictionary) -> void:
	audio.play_sfx("fissure_flare", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	hud.show_toast("热交换回路稳定合闸！控制室冷却管网与主控记录仪已开启。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_t5_puzzle_done")


func _handle_teegarden_cooling_reward(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch5_heat_loop_solved"):
		hud.show_toast("先稳定热交换回路打开控制室。")
		return
	if p_state.is_flag_true("ch5_s2_cooling_claimed"):
		return
	p_state.claim_ch5_cooling_room_reward()
	audio.play_sfx("clue_get", -6.0)
	hud.show_toast("接入冷却管网模块：获得热能卡「聚光镜」+ 40 光铸点！", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_t5_cooling_room")))


func _handle_teegarden_decide() -> void:
	if not p_state.is_battle_won("T5-BOSS"):
		hud.show_toast("先停下旧热力站 T-1 主炉核心。")
		return
	_play_dialogue_id("d_t5_s4_decide")


func _mars_element_label(elem_id: String) -> String:
	match elem_id:
		"gravity":
			return "重力"
		"kinetic":
			return "动能"
		"thermal":
			return "热能"
	return elem_id


func _handle_p1_leak(idx: int) -> void:
	var l1: bool = p_state.is_flag_true("p1_leak_1")
	var l2: bool = p_state.is_flag_true("p1_leak_2")
	if idx == 3 and (not l1 or not l2):
		hud.show_toast("下层两处漏点还没封紧，先修补下层漏点 1 和 2。")
		return
	p_state.set_flag("p1_leak_%d" % idx, true)
	var total: int = int(p_state.is_flag_true("p1_leak_1")) + int(p_state.is_flag_true("p1_leak_2")) + int(p_state.is_flag_true("p1_leak_3"))
	p_state.set_flag("p1_leaks", total)
	audio.play_sfx("leak_fix", -7.0)
	_play_dialogue_id("d_p1_leak_%d" % idx)
	p_state.save_game()


func _handle_npc_dialogue(hotspot_id: String) -> void:
	var area_def: Dictionary = p_data.get_area(p_state.current_area)
	for hs_raw: Variant in (area_def.get("hotspots", []) as Array):
		if typeof(hs_raw) == TYPE_DICTIONARY and str((hs_raw as Dictionary).get("id", "")) == hotspot_id:
			var hs: Dictionary = hs_raw as Dictionary
			var sf: String = str(hs.get("sets_flag", ""))
			if sf != "":
				p_state.set_flag(sf, true)
			_play_dialogue_id(str(hs.get("dialogue_id", "")))
			return


func _handle_clue_object(hotspot_id: String, clue_id: String) -> void:
	var area_def: Dictionary = p_data.get_area(p_state.current_area)
	var dlg_id: String = ""
	for hs_raw: Variant in (area_def.get("hotspots", []) as Array):
		if typeof(hs_raw) == TYPE_DICTIONARY and str((hs_raw as Dictionary).get("id", "")) == hotspot_id:
			dlg_id = str((hs_raw as Dictionary).get("dialogue_id", ""))
			break
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	elif clue_id != "":
		p_state.add_clue(clue_id, false)
	p_state.save_game()


func _handle_event_anchor(anchor_id: String) -> void:
	if p_state.is_event_resolved(anchor_id):
		return
	var vid: String = p_state.get_or_roll_event_variant(anchor_id)
	var vdef: Dictionary = p_data.get_event_variant(anchor_id, vid)
	if vdef.is_empty():
		return
	_pending_event_anchor_id = anchor_id
	var dlg_id: String = str(vdef.get("dialog_id", ""))
	var dlg: Dictionary = p_data.get_dialogue(dlg_id)
	var choices: Array = vdef.get("choices", []) as Array
	p_state.set_busy(true)
	if hud != null:
		hud.set_explore_controls_visible(false)
		hud.set_dialogue_focus(true)
	dialogue_box.start_dialogue(dlg_id, dlg.get("nodes", []) as Array, choices)


func _handle_story_battle(hotspot_id: String, battle_id: String) -> void:
	if p_state.is_battle_won(battle_id):
		return
	if battle_id == "B02" and not p_state.has_required_supplies():
		hud.show_toast("先到市场中段货架清点齐补给（氧2/燃4/生1）再前往正门。")
		return
	var area_def: Dictionary = p_data.get_area(p_state.current_area)
	var dlg_id: String = ""
	for hs_raw: Variant in (area_def.get("hotspots", []) as Array):
		if typeof(hs_raw) == TYPE_DICTIONARY and str((hs_raw as Dictionary).get("id", "")) == hotspot_id:
			dlg_id = str((hs_raw as Dictionary).get("dialogue_id", ""))
			break
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	else:
		_start_prologue_battle(battle_id)


func _handle_p4_seven() -> void:
	if not p_state.is_battle_won("B02"):
		hud.show_toast("7 号正盯着正门动静，先去清点补给并突破正门。")
		return
	if not p_state.is_flag_true("p4_c07"):
		_play_dialogue_id("d_p4_seven_main")
		return
	if not p_state.has_clue("C09") and not p_state.is_flag_true("p4_seven_listen_done"):
		p_state.set_flag("p4_seven_listen_done", true)
		_pending_post_dialogue_action = "open_seven_recovery"
		_play_dialogue_id("d_p4_seven_listen")
		return
	_open_recovery_modal()


func _handle_area_exit(meta: Dictionary) -> void:
	var target_area: String = str(meta.get("target_area", ""))
	var target_spawn: String = str(meta.get("target_spawn", "start"))
	if not p_state.can_transition(p_state.current_area, target_area):
		var reason: String = p_state.get_transition_lock_reason(p_state.current_area, target_area)
		hud.show_toast("通道锁定：%s" % reason, 3.0)
		return
	if bool(meta.get("confirm_no_return", false)):
		_pending_transition = { "area": target_area, "spawn": target_spawn }
		p_state.set_busy(true)
		confirm_modal.open_confirm(
			"enter_p6_no_return",
			"前往第五层 · 发射台？",
			"进入发射台后将无法返回黑市仓与旧船坞。\n如需兑换卡牌或找 7 号回收遗漏线索，请先返回准备。",
			"前往发射台",
			"回去准备"
		)
		return
	_transition_to_area_smooth(target_area, target_spawn)


func _transition_to_area_smooth(target_area: String, target_spawn: String) -> void:
	if _is_transitioning:
		return
	audio.play_sfx("door_slide", -8.0)
	if DisplayServer.get_name() == "headless" or _fade_curtain == null:
		_enter_gameplay_area(target_area, target_spawn)
		return
	_is_transitioning = true
	p_state.set_busy(true)
	_fade_curtain.visible = true
	_fade_curtain.color = Color(0.02, 0.035, 0.07, 0.0)
	var tw_out: Tween = create_tween()
	tw_out.tween_property(_fade_curtain, "color:a", 1.0, 0.125)
	await tw_out.finished
	if not is_inside_tree():
		_is_transitioning = false
		return
	_enter_gameplay_area(target_area, target_spawn)
	_is_transitioning = true
	p_state.set_busy(true)
	var tw_in: Tween = create_tween()
	tw_in.tween_property(_fade_curtain, "color:a", 0.0, 0.125)
	await tw_in.finished
	if is_inside_tree():
		_fade_curtain.visible = false
	_is_transitioning = false
	if not _is_any_modal_open() and not _in_battle:
		p_state.set_busy(false)


# ---------------------------------------------------------------------------
# Dialogue & Modal Callbacks
# ---------------------------------------------------------------------------

func _play_dialogue_id(dialogue_id: String) -> void:
	if dialogue_id == "" or p_data == null:
		return
	var dlg: Dictionary = p_data.get_dialogue(dialogue_id)
	if dlg.is_empty():
		return
	p_state.set_busy(true)
	if hud != null:
		hud.set_explore_controls_visible(false)
		hud.set_dialogue_focus(true)
	dialogue_box.start_dialogue(dialogue_id, dlg.get("nodes", []) as Array, dlg.get("choices", []) as Array)


func _on_dialogue_node_event(node_data: Dictionary) -> void:
	for cid_var: Variant in (node_data.get("give_clues", []) as Array):
		p_state.add_clue(str(cid_var), false)
	var fset: Variant = node_data.get("flags_set", null)
	if typeof(fset) == TYPE_DICTIONARY:
		var fd: Dictionary = fset as Dictionary
		for k_var: Variant in fd.keys():
			p_state.set_flag(str(k_var), fd[k_var])
	var name_role: String = str(node_data.get("trigger_name_input", ""))
	if name_role != "":
		dialogue_box.set_paused_for_modal(true)
		var def_name: String = str(p_data.config.get("default_hero_name", "江渡")) if name_role == "hero" else str(p_data.config.get("default_guide_name", "苏未晞"))
		name_modal.open_for_role(name_role, def_name)
	var tb: String = str(node_data.get("trigger_battle", ""))
	if tb != "":
		_pending_battle_to_start = tb
	var tp: String = str(node_data.get("trigger_puzzle", ""))
	if tp != "":
		_pending_puzzle_to_open = tp
	if bool(node_data.get("trigger_clue_tutorial", false)) and not p_state.is_flag_true("clue_tutorial_done"):
		_pending_clue_tutorial = true
	_refresh_area_and_hud()


func _on_name_confirmed(role: String, final_name: String) -> void:
	audio.play_sfx("ui_click", -8.0)
	if role == "hero":
		p_state.set_hero_name(final_name)
	else:
		p_state.set_guide_name(final_name)
		if hud != null:
			hud.set_comm_speaker_name(p_state.display_speaker_name("418"))
	p_state.save_game()
	dialogue_box.set_paused_for_modal(false)
	dialogue_box.advance_or_skip()


func _on_dialogue_finished(dialogue_id: String, choice_id: String) -> void:
	# 0. 第一章 S1：元素修复选择（重力 / 动能 / 热能）
	if not _pending_mars_repair.is_empty():
		var rep: Dictionary = _pending_mars_repair
		_pending_mars_repair = {}
		var rkind: String = str(rep.get("repair_kind", ""))
		var need: String = str(rep.get("requires_element", ""))
		var rpref: String = str(rep.get("area_prefix", p_state.current_area.left(2)))
		if rkind != "" and choice_id == need:
			p_state.set_flag("%s_%s_fixed" % [rpref, rkind], true)
			audio.play_sfx("leak_fix", -7.0)
			p_state.save_game()
			_refresh_area_and_hud()
			_play_dialogue_id("d_%s_%s_ok" % [rpref, rkind])
		else:
			hud.show_toast("不对。%s得用%s来处理。" % [str(rep.get("label", "这里")), _mars_element_label(need)])
			_refresh_area_and_hud()
			# 选错后重新打开同一段对话，继续等待下一次选择
			_pending_mars_repair = rep
			_play_dialogue_id(str(rep.get("dialogue_id", "")))
		return

	# 1. Resolve pending random event anchor
	if _pending_event_anchor_id != "":
		var aid: String = _pending_event_anchor_id
		_pending_event_anchor_id = ""
		var ev_res: Dictionary = p_state.trigger_event_anchor(aid, choice_id)
		if bool(ev_res.get("ok", false)):
			for eff: Dictionary in (ev_res.get("applied_effects", []) as Array):
				if str(eff.get("type", "")) == "shards":
					hud.show_toast("偶遇收获：光铸点 +%d" % int(eff.get("value", 0)))
				elif str(eff.get("type", "")) == "supply":
					hud.show_toast("偶遇收获：补给 +1")
			p_state.save_game()

	# 2. Special post-dialogue chains
	var post_act: String = _pending_post_dialogue_action
	_pending_post_dialogue_action = ""

	if dialogue_id == "d_p1_box_312":
		hud.show_toast("管廊熄灯！右侧检修门应急灯亮起。")
		p_state.save_game()
	elif dialogue_id == "d_p2_after_b01":
		hud.show_comm_bubble(p_state.display_speaker_name("418"), "别停。往东跑。", "418", 4.5)
	elif dialogue_id == "d_m1_s1_end":
		p_state.set_flag("m1_s1_complete", true)
		p_state.save_game()
		hud.show_toast("第一章 · S1 乌托邦平原 完成（下一段：水手谷 · 阿瑞斯-1，待续）")
	elif dialogue_id == "d_m2_airlock":
		p_state.set_flag("m2_airlock_open", true)
		p_state.save_game()
		_refresh_area_and_hud()
	elif dialogue_id == "d_m2_s2_end":
		p_state.set_flag("m2_s2_complete", true)
		p_state.save_game()
		hud.show_toast("第一章 · S2 水手谷 完成（下一段：北极冰盖，待续）")
	elif dialogue_id == "d_m3_elevator":
		p_state.set_flag("m3_elevator_fixed", true)
		p_state.save_game()
		_refresh_area_and_hud()
	elif dialogue_id == "d_m3_bridge_ok":
		p_state.save_game()
		_refresh_area_and_hud()
	elif dialogue_id == "d_m3_s3_end":
		p_state.set_flag("m3_s3_complete", true)
		p_state.save_game()
		hud.show_toast("第一章 · S3 北极冰盖 完成（下一段：回阿瑞斯-1 决定留下还是启程）")
	elif dialogue_id == "d_m4_decide":
		if choice_id == "stay":
			p_state.set_flag("m4_found_left", true)
			p_state.save_game()
			_play_dialogue_id("d_m4_stay")
		elif choice_id == "leave":
			p_state.set_flag("m4_found_depart", true)
			p_state.save_game()
			_play_dialogue_id("d_m4_leave")
		else:
			_play_dialogue_id("d_m4_decide")
		return
	elif dialogue_id == "d_m4_stay" or dialogue_id == "d_m4_leave":
		_play_dialogue_id("d_m4_after")
		return
	elif dialogue_id == "d_m4_after":
		p_state.set_flag("m4_s4_complete", true)
		p_state.save_game()
		_refresh_area_and_hud()
		hud.show_toast("S4 决定完成。前哨外可以登舰了。", 4.0)
	elif dialogue_id == "d_m5_k7":
		p_state.set_flag("m5_complete", true)
		p_state.set_flag("chapter1_done", true)
		p_state.save_game()
		_open_chapter_end_overlay()
	elif dialogue_id == "d_v4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch2_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_v4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch2_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_v4_leave")
		else:
			_play_dialogue_id("d_v4_decide")
		return
	elif dialogue_id == "d_v4_stay":
		p_state.set_busy(false)
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("云上定居点日志已记录。主线仍需返回主控台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_v4_leave":
		p_state.set_flag("ch2_venus_complete", true)
		p_state.save_game()
		_open_venus_chapter_end_overlay()
		return
	elif dialogue_id == "d_p3_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch3_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_p3_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch3_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_p3_s4_leave")
		else:
			_play_dialogue_id("d_p3_s4_decide")
		return
	elif dialogue_id == "d_p3_s4_stay":
		p_state.set_busy(false)
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("晨昏带避难记录已存档。主线仍需返回主控台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_p3_s4_leave":
		p_state.claim_ch3_phase_battery()
		p_state.set_flag("ch3_proxima_complete", true)
		p_state.save_game()
		hud.show_toast("获得永久模块：相位电池（EP 上限 4 → 5）！星图已解锁 Tau Ceti e。", 4.5)
		_open_proxima_chapter_end_overlay()
		return
	elif dialogue_id == "d_c4_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch4_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_c4_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch4_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_c4_s4_leave")
		else:
			_play_dialogue_id("d_c4_s4_decide")
		return
	elif dialogue_id == "d_c4_s4_stay":
		p_state.set_busy(false)
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("碎环驻留记录已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_c4_s4_leave":
		p_state.set_flag("ch4_tauceti_complete", true)
		p_state.save_game()
		hud.show_toast("带走弹射站质量数据与第四段星图！星图已解锁蒂加登星 b。", 4.5)
		_open_tauceti_chapter_end_overlay()
		return
	elif dialogue_id == "d_t5_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch5_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_t5_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch5_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_t5_s4_leave")
		else:
			_play_dialogue_id("d_t5_s4_decide")
		return
	elif dialogue_id == "d_t5_s4_stay":
		p_state.set_busy(false)
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("阴影边缘短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_t5_s4_leave":
		p_state.set_flag("ch5_teegarden_complete", true)
		p_state.save_game()
		hud.show_toast("第五段星图已入库！星图已解锁 TRAPPIST-1e。", 4.5)
		_open_teegarden_chapter_end_overlay()
		return
	elif post_act == "ch3_linyan_joined":
		p_state.set_flag("ch3_linyan_rescued", true)
		p_state.set_flag("crew_linyan_joined", true)
		p_state.save_game()
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("E-04 · 林砚已转移至 K-7 医务室康复，加入勘测与导航组。", 4.5)
		_refresh_area_and_hud()
		return
	elif post_act == "ch3_unlock_radiation":
		p_state.claim_ch3_radiation_unlock()
		p_state.save_game()
		audio.play_sfx("fission_burst", -5.0)
		audio.play_sfx("synth_ok", -6.0)
		hud.show_toast("解锁新元素：辐射（键 6）。获得 4 张核心辐射牌！", 4.5)
		_refresh_area_and_hud()
		return
	elif post_act == "ch2_unlock_pressure":
		p_state.claim_ch2_pressure_unlock()
		p_state.save_game()
		audio.play_sfx("pressure_thump", -5.0)
		audio.play_sfx("synth_ok", -6.0)
		hud.show_toast("解锁新元素：气压（键 5）。获得 4 张核心气压牌！", 4.5)
		_refresh_area_and_hud()
		return
	elif post_act == "p3_after_bridge_meet":
		if player != null and current_area != null:
			player.teleport_to(current_area.get_spawn_position("after_bridge"), "right")
		p_state.save_game()
		_play_dialogue_id("d_p3_sky_observation")
		return
	elif post_act == "open_seven_recovery":
		_open_recovery_modal()
		return
	elif post_act == "p6_ending_credits":
		audio.play_sfx("takeoff", -4.0)
		_pending_post_dialogue_action = "show_ending_overlay"
		_play_dialogue_id("d_p6_ending_credits")
		return
	elif post_act == "show_ending_overlay":
		p_state.set_flag("prologue_complete", true)
		p_state.save_game()
		_open_ending_screen()
		return
	elif post_act == "m2_after_gardener":
		p_state.save_game()
		_refresh_area_and_hud()
		return
	elif post_act == "m2_unlock_em":
		p_state.set_flag("m2_em_unlocked", true)
		p_state.save_game()
		audio.play_sfx("synth_ok", -6.0)
		hud.show_toast("解锁新元素：电磁（静电 / 磁砂）。战斗中可用 4 号键切换。按 T 打开元素树。", 4.5)
		_refresh_area_and_hud()
		return

	# 3. Pending triggered battle / puzzle / tutorial
	if _pending_battle_to_start != "":
		var bid: String = _pending_battle_to_start
		_pending_battle_to_start = ""
		_start_prologue_battle(bid)
		return
	if _pending_puzzle_to_open != "":
		var pid: String = _pending_puzzle_to_open
		_pending_puzzle_to_open = ""
		if pid == "p4_wiring":
			_open_wiring_puzzle()
			return
		elif pid == "p5_terminal":
			_open_terminal_puzzle()
			return
		elif pid == "venus_valves":
			_open_venus_valves_puzzle()
			return
		elif pid == "proxima_mirrors":
			_open_proxima_mirrors_puzzle()
			return
		elif pid == "tauceti_ballistic":
			_open_tauceti_ballistic_puzzle()
			return
		elif pid == "teegarden_heat":
			_open_teegarden_heat_puzzle()
			return
	if _pending_clue_tutorial:
		_pending_clue_tutorial = false
		_open_clue_board(true)
		return

	p_state.set_busy(false)
	if hud != null:
		hud.set_dialogue_focus(false)
	_refresh_area_and_hud()
	# 序章强制引导：移动/互动、首次拿到线索卡（只在相应对话结束时触发一次）
	if dialogue_id == "d_p1_start" and not p_state.has_seen_hint("tut_p1_move"):
		_start_tutorial_sequence("tut_p1_move", _build_tutorial_p1_move_steps())
	elif dialogue_id == "d_p1_box_312" and not p_state.has_seen_hint("tut_p1_clue"):
		_start_tutorial_sequence("tut_p1_clue", _build_tutorial_p1_clue_steps())


func _open_clue_board(tutorial_mode: bool) -> void:
	p_state.set_busy(true)
	clue_board.open_board(p_state, p_data, tutorial_mode)
	if tutorial_mode and not p_state.has_seen_hint("tut_clue_synth"):
		_start_tutorial_sequence("tut_clue_synth", _build_tutorial_s01_steps())


# ---------------------------------------------------------------------------
# Forced tutorial (序章首次出现的新操作 / 新系统)
# ---------------------------------------------------------------------------
func _movement_keys() -> Array:
	return [KEY_A, KEY_D, KEY_W, KEY_S, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]


func _start_tutorial_sequence(seq_id: String, steps: Array) -> void:
	if tutorial_overlay == null or steps.is_empty():
		return
	p_state.mark_hint_seen(seq_id)
	tutorial_overlay.start_sequence(seq_id, steps, p_state.display_speaker_name("418"))


func _on_tutorial_sequence_skipped(seq_id: String) -> void:
	# 引导层自己的“跳过教学”：如果正压着线索板的 S01 教学，也把线索板的教学关闭
	if seq_id == "tut_clue_synth" and clue_board != null and clue_board.visible and clue_board.is_tutorial_mode():
		clue_board.skip_tutorial()


func _on_clue_tutorial_skipped() -> void:
	# 线索板自己的“跳过教学”
	if tutorial_overlay != null and tutorial_overlay.is_active() and tutorial_overlay.get_sequence_id() == "tut_clue_synth":
		tutorial_overlay.cancel()


func _on_clue_board_closed_tutorial() -> void:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		var sid: String = tutorial_overlay.get_sequence_id()
		if sid == "tut_p1_clue" or sid == "tut_clue_synth":
			tutorial_overlay.cancel()


func _tutorial_mark_done_sequence(seq_id: String) -> void:
	if p_state != null:
		p_state.mark_hint_seen(seq_id)


func _tutorial_player_holes(pl: ProloguePlayerController) -> Array:
	var out: Array = []
	if pl != null and is_instance_valid(pl):
		var pp: Vector2 = pl.get_global_transform_with_canvas().origin
		out.append(Rect2(pp + Vector2(-44.0, -116.0), Vector2(88.0, 146.0)))
	return out


func _tutorial_actor_hole(actor_id: String) -> Array:
	var out: Array = []
	if current_area != null:
		var actor: Variant = current_area.get_actor(actor_id)
		if actor != null and is_instance_valid(actor) and actor is Node2D:
			var sp: Vector2 = (actor as Node2D).get_global_transform_with_canvas().origin
			out.append(Rect2(sp + Vector2(-54.0, -100.0), Vector2(108.0, 126.0)))
	return out


func _tutorial_hud_clue_hole() -> Array:
	var out: Array = []
	if hud != null:
		var r: Rect2 = hud.get_tutorial_clue_button_rect()
		if r.size.x > 0.5 and r.size.y > 0.5:
			out.append(r)
	return out


func _tutorial_clue_card_hole(cid: String) -> Array:
	var out: Array = []
	if clue_board != null and clue_board.visible:
		var r: Rect2 = clue_board.get_tutorial_card_rect(cid)
		if r.size.x > 0.5 and r.size.y > 0.5:
			out.append(r)
	return out


func _tutorial_clue_close_hole() -> Array:
	var out: Array = []
	if clue_board != null and clue_board.visible:
		var r: Rect2 = clue_board.get_tutorial_close_rect()
		if r.size.x > 0.5 and r.size.y > 0.5:
			out.append(r)
	return out


func _tutorial_clue_synth_hole() -> Array:
	var out: Array = []
	if clue_board != null and clue_board.visible:
		var r: Rect2 = clue_board.get_tutorial_synth_rect()
		if r.size.x > 0.5 and r.size.y > 0.5:
			out.append(r)
	return out


func _tutorial_battle_hole(scr: BattleScreen, key: String) -> Array:
	var out: Array = []
	if scr != null and is_instance_valid(scr):
		var r: Rect2 = scr.tutorial_rect(key)
		if r.size.x > 0.5 and r.size.y > 0.5:
			out.append(r)
	return out


func _tutorial_battle_hover_holes(scr: BattleScreen) -> Array:
	var out: Array = []
	if scr != null and is_instance_valid(scr):
		var r: Rect2 = scr.tutorial_rect("enemy_unit")
		if r.size.x > 0.5 and r.size.y > 0.5:
			out.append(r)
		out.append_array(scr.tutorial_extra_rects())
	return out


func _tutorial_battle_play_holes(scr: BattleScreen) -> Array:
	var out: Array = []
	if scr != null and is_instance_valid(scr):
		for key: String in ["hand", "player_info", "ep"]:
			var r: Rect2 = scr.tutorial_rect(key)
			if r.size.x > 0.5 and r.size.y > 0.5:
				out.append(r)
		out.append_array(scr.tutorial_target_rects())
		out.append_array(scr.tutorial_extra_rects())
	return out


func _build_tutorial_p1_move_steps() -> Array:
	var pl: ProloguePlayerController = player
	var start_pos: Vector2 = pl.global_position if pl != null else Vector2.ZERO
	var steps: Array = []
	steps.append({
		"text": "先熟悉怎么走。按 W、A、S、D，或者方向键移动。",
		"voice": "res://assets/prologue/voice/lines/tut_p1_move_0.mp3",
		"wait": "custom",
		"allow_keys": _movement_keys(),
		"holes": func() -> Array:
			var arr: Array = []
			arr.append_array(_tutorial_player_holes(pl))
			arr.append_array(_tutorial_actor_hole("P1-02"))
			return arr,
		"custom": func() -> bool:
			return pl != null and is_instance_valid(pl) and pl.global_position.distance_to(start_pos) > 110.0,
		"panel": "top",
	})
	steps.append({
		"text": "看到发光的标记了吗？走到它旁边，按 E 互动。",
		"voice": "res://assets/prologue/voice/lines/tut_p1_move_1.mp3",
		"wait": "event",
		"event": "hotspot",
		"allow_keys": _movement_keys() + [KEY_E],
		"holes": func() -> Array:
			var arr: Array = []
			arr.append_array(_tutorial_player_holes(pl))
			arr.append_array(_tutorial_actor_hole("P1-02"))
			return arr,
		"panel": "top",
	})
	return steps


func _build_tutorial_p1_clue_steps() -> Array:
	var steps: Array = []
	steps.append({
		"text": "线索卡收好了。按 Tab，或者点右下角的〔线索板〕，打开看看。",
		"voice": "res://assets/prologue/voice/lines/tut_p1_clue_0.mp3",
		"wait": "both",
		"keys": [KEY_TAB],
		"holes": func() -> Array: return _tutorial_hud_clue_hole(),
		"panel": "top",
	})
	steps.append({
		"text": "这是线索板。点一张线索卡，它会进入下方的槽位。",
		"voice": "res://assets/prologue/voice/lines/tut_p1_clue_1.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_clue_card_hole("C01"),
		"panel": "bottom_right",
	})
	steps.append({
		"text": "把相关的三张卡放进槽位，再点「拼合验证」，就能得出结论。先点「关闭」，回到管廊。",
		"voice": "res://assets/prologue/voice/lines/tut_p1_clue_2.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_clue_close_hole(),
		"panel": "bottom_right",
	})
	return steps


func _build_tutorial_s01_steps() -> Array:
	var ps: PrologueStateManager = p_state
	var steps: Array = []
	steps.append({
		"text": "把 C01、C03、C04 依次放进槽位。先点 C01（312 号封条）。",
		"voice": "res://assets/prologue/voice/lines/tut_clue_synth_0.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_clue_card_hole("C01"),
		"panel": "bottom_right",
	})
	steps.append({
		"text": "接着点 C03（逆熵核心）。",
		"voice": "res://assets/prologue/voice/lines/tut_clue_synth_1.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_clue_card_hole("C03"),
		"panel": "bottom_right",
	})
	steps.append({
		"text": "最后点 C04（回收优先级）。",
		"voice": "res://assets/prologue/voice/lines/tut_clue_synth_2.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_clue_card_hole("C04"),
		"panel": "bottom_right",
	})
	steps.append({
		"text": "三张都齐了。点「拼合验证」。",
		"voice": "res://assets/prologue/voice/lines/tut_clue_synth_3.mp3",
		"wait": "custom",
		"custom": func() -> bool:
			return ps != null and ps.is_flag_true("clue_tutorial_done"),
		"holes": func() -> Array: return _tutorial_clue_synth_hole(),
		"panel": "bottom_right",
	})
	return steps


func _build_tutorial_battle_steps(scr: BattleScreen) -> Array:
	var ctx: Dictionary = {}
	var steps: Array = []
	steps.append({
		"text": "战斗开始。先看右上角的敌人信息：名字旁边写着弱点和抗性，红色数字是它这回合的意图。点一下这里继续。",
		"voice": "res://assets/prologue/voice/lines/tut_battle_0.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_battle_hole(scr, "enemy_info"),
		"panel": "top",
	})
	steps.append({
		"text": "把鼠标移到敌人身上，能看到它的完整信息。知道弱点，才知道该用什么元素打它。",
		"voice": "res://assets/prologue/voice/lines/tut_battle_1.mp3",
		"wait": "hover",
		"holes": func() -> Array: return _tutorial_battle_hover_holes(scr),
		"panel": "top",
	})
	steps.append({
		"text": "这是元素切换台。点一个不是当前元素的图标，或者按对应的数字键，切换主元素。",
		"voice": "res://assets/prologue/voice/lines/tut_battle_2.mp3",
		"wait": "custom",
		"allow_keys": [KEY_1, KEY_2, KEY_3, KEY_4],
		"on_enter": func() -> void: ctx["shifts"] = scr.engine.state.stats_shifts,
		"custom": func() -> bool:
			return scr != null and is_instance_valid(scr) and scr.engine.state.stats_shifts > int(ctx.get("shifts", 0)),
		"holes": func() -> Array: return _tutorial_battle_hole(scr, "shift"),
		"panel": "top",
	})
	steps.append({
		"text": "左上角是你的血量和护盾，护盾会先替你吃伤害；左下是 EP，打牌要花它。现在点一张手牌，再点绿色目标格，也可以直接拖上去。",
		"voice": "res://assets/prologue/voice/lines/tut_battle_3.mp3",
		"wait": "custom",
		"on_enter": func() -> void: ctx["cards"] = scr.engine.state.stats_cards_played,
		"custom": func() -> bool:
			return scr != null and is_instance_valid(scr) and scr.engine.state.stats_cards_played > int(ctx.get("cards", 0)),
		"holes": func() -> Array: return _tutorial_battle_play_holes(scr),
		"panel": "top",
	})
	steps.append({
		"text": "这一回合做完了，点右下角的结束回合。敌人还会行动——别忘了看它们的意图。",
		"voice": "res://assets/prologue/voice/lines/tut_battle_4.mp3",
		"wait": "click",
		"holes": func() -> Array: return _tutorial_battle_hole(scr, "end_turn"),
		"panel": "top",
	})
	return steps


func _on_clue_synth_succeeded(synth_id: String, _result_text: String, question: String) -> void:
	audio.play_sfx("synth_ok", -6.0)
	hud.show_toast("得出结论 %s！解锁未解问题：「%s」" % [synth_id, question], 4.2)
	if tutorial_overlay != null and tutorial_overlay.is_active() and tutorial_overlay.get_sequence_id() == "tut_clue_synth":
		tutorial_overlay.finish()
	p_state.save_game()
	_refresh_area_and_hud()


func _open_wiring_puzzle() -> void:
	p_state.set_busy(true)
	wiring_puzzle.open_puzzle(p_state)


func _on_wiring_solved(_res: Dictionary) -> void:
	audio.play_sfx("term_unlock", -6.0)
	hud.show_toast("服务电梯恢复供电！获得 20 光铸点。")
	p_state.set_busy(false)
	p_state.save_game()
	_refresh_area_and_hud()


func _open_terminal_puzzle() -> void:
	p_state.set_busy(true)
	terminal_puzzle.open_terminal(p_state)


func _on_terminal_solved(_res: Dictionary) -> void:
	audio.play_sfx("term_unlock", -6.0)
	hud.show_toast("旧终端解锁！K-7 泊位闸锁已解除。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_p5_k7_inspect")


func _open_skill_tree() -> void:
	if _in_battle or _is_transitioning or _is_any_modal_open():
		return
	if p_state == null or p_data == null:
		return
	audio.play_sfx("ui_click", -10.0)
	p_state.set_busy(true)
	skill_tree.open_tree(p_state, p_data)


func _open_shop_modal() -> void:
	p_state.set_busy(true)
	shop_recovery.open_shop(p_state, p_data, gd)


func _open_recovery_modal() -> void:
	p_state.set_busy(true)
	shop_recovery.open_recovery(p_state, p_data)


func _on_shop_item_purchased(card_id: String, _price: int) -> void:
	audio.play_sfx("clue_get", -8.0)
	var cdef: Dictionary = gd.get_card(card_id) if gd != null else {}
	hud.show_toast("已兑换卡牌：%s（加入持久牌组）" % str(cdef.get("name", card_id)))
	p_state.save_game()
	_refresh_hud()


func _on_clues_recovered(clue_ids: Array[String]) -> void:
	audio.play_sfx("synth_ok", -7.0)
	hud.show_toast("7 号已回收 %d 条遗漏线索：%s" % [clue_ids.size(), ", ".join(clue_ids)])
	p_state.save_game()
	_refresh_hud()


func _on_confirm_accepted(action_id: String) -> void:
	audio.play_sfx("door_slide", -8.0)
	if action_id == "overwrite_new_game":
		_start_new_game_with_opening_comic()
	elif action_id == "enter_p6_no_return":
		var ta: String = str(_pending_transition.get("area", "p6_launch"))
		var ts: String = str(_pending_transition.get("spawn", "start"))
		_pending_transition = {}
		_enter_gameplay_area(ta, ts)


func _open_pause_settings(in_game: bool) -> void:
	if in_game:
		p_state.set_busy(true)
	pause_settings.bind_audio(audio)
	pause_settings.open_menu(p_state, gd, in_game)


func _on_star_map_requested() -> void:
	if _in_battle or _is_transitioning:
		return
	audio.play_sfx("ui_click", -10.0)
	world_map.visible = false
	# 章节完成旗标：火星亮；S5 启程后金星亮；第二章完成后比邻星 b 亮
	star_map.set_unlocked_flags({
		"chapter1_done": true,
		"m5_complete": p_state.is_flag_true("m5_complete"),
		"ch2_venus_complete": p_state.is_flag_true("ch2_venus_complete"),
		"ch3_proxima_complete": p_state.is_flag_true("ch3_proxima_complete"),
		"ch4_tauceti_complete": p_state.is_flag_true("ch4_tauceti_complete"),
		"ch5_teegarden_complete": p_state.is_flag_true("ch5_teegarden_complete"),
	})
	star_map.open_map()
	audio.set_star_map_active(true)


func _on_star_map_world_enter(world_id: String) -> void:
	if world_id == "venus":
		await _enter_venus_chapter_with_comic()
	elif world_id == "proxima_b":
		await _enter_proxima_chapter_with_comic()
	elif world_id == "tau_ceti_e":
		await _enter_tauceti_chapter_with_comic()
	elif world_id == "teegarden_b":
		await _enter_teegarden_chapter_with_comic()


func _on_star_map_closed() -> void:
	# Returning from the star chart lands back on the Night City map (same modal session).
	audio.set_star_map_active(false)
	if p_state == null or p_data == null:
		return
	# 火星 / 金星 / 比邻星 / 天仓五 / 蒂加登星章节：星图关闭后不回夜城 6 区图
	if p_state.current_area.begins_with("m1_") or p_state.current_area.begins_with("m2_") or p_state.current_area.begins_with("m3_") or p_state.current_area.begins_with("venus_") or p_state.current_area.begins_with("proxima_") or p_state.current_area.begins_with("tauceti_") or p_state.current_area.begins_with("teegarden_"):
		if not _is_any_modal_open() and not _in_battle:
			p_state.set_busy(false)
		return
	var obj_pos: Vector2 = current_area.get_active_objective_target(p_state) if current_area != null else Vector2(-1.0, -1.0)
	world_map.open_map(p_state, p_data, _compute_objective_text(), obj_pos, false)


func _on_hud_world_map_requested() -> void:
	if _in_battle or _is_transitioning:
		return
	# 金星 / 比邻星 / 天仓五 / 蒂加登星章节：按 M 打开星域总图，可查看已解锁星域与落点
	if p_state != null and (p_state.current_area.begins_with("venus_") or p_state.current_area.begins_with("proxima_") or p_state.current_area.begins_with("tauceti_") or p_state.current_area.begins_with("teegarden_")):
		if star_map != null and star_map.visible:
			star_map.close_map()
		elif not _is_any_modal_open():
			p_state.set_busy(true)
			_on_star_map_requested()
		return
	# 火星章节：夜城地图（6 区）不适用于火星，S1 切片先不打开；等火星全图做出来再接
	if p_state != null and (p_state.current_area.begins_with("m1_") or p_state.current_area.begins_with("m2_") or p_state.current_area.begins_with("m3_")):
		if hud != null:
			hud.show_toast("火星地图尚未绘制（S1–S3 切片）。")
		return
	if world_map.visible:
		world_map.close_map()
		return
	if _is_any_modal_open():
		return
	audio.play_sfx("ui_click", -10.0)
	p_state.set_busy(true)
	var obj_pos: Vector2 = current_area.get_active_objective_target(p_state) if current_area != null else Vector2(-1.0, -1.0)
	world_map.open_map(p_state, p_data, _compute_objective_text(), obj_pos, false)
	if hud != null:
		hud.set_explore_controls_visible(false)


func _get_fast_travel_spawn(area_id: String) -> String:
	if area_id == "p3_bridge" and p_state != null and p_state.is_flag_true("p3_bridge_crossed"):
		return "after_bridge"
	if area_id == "p5_dock":
		return "from_p4"
	if p_data != null:
		return str(p_data.get_area(area_id).get("default_spawn", "start"))
	return "start"


func _on_world_map_fast_travel(target_area: String) -> void:
	if _in_battle or _is_transitioning or p_state == null or world_map == null:
		return
	if not world_map.can_fast_travel_to(target_area):
		return
	world_map.close_map()
	var sp_id: String = _get_fast_travel_spawn(target_area)
	await _transition_to_area_smooth(target_area, sp_id)
	if is_inside_tree() and hud != null and p_data != null:
		var adef: Dictionary = p_data.get_area(target_area)
		hud.show_toast("已快速传送至 %s · %s" % [str(adef.get("floor", "")), str(adef.get("name", target_area))], 2.6)


func _on_hud_clue_board_requested() -> void:
	if _is_any_modal_open() or _in_battle:
		return
	var use_tut: bool = (p_state.is_flag_true("p3_sky_seen") and not p_state.is_flag_true("clue_tutorial_done") and p_state.has_clue("C01") and p_state.has_clue("C03") and p_state.has_clue("C04"))
	_open_clue_board(use_tut)


func _on_hud_pause_requested() -> void:
	if _is_any_modal_open() or _in_battle:
		return
	_open_pause_settings(true)


func _on_pause_return_to_title() -> void:
	if p_state != null:
		p_state.save_game()
	show_title()


func _on_modal_closed() -> void:
	if not _is_any_modal_open() and not _in_battle:
		p_state.set_busy(false)
	if hud != null:
		hud.set_dialogue_focus(false)
	_refresh_area_and_hud()


func _open_ending_screen() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	ending_overlay.open_ending(p_state)


# ---------------------------------------------------------------------------
# Battle Bridge Integration (B01-B04 & O01-O02)
# ---------------------------------------------------------------------------

func _battle_intro_for(battle_id: String) -> Dictionary:
	var path: String = "res://data/prologue/battle_intro.json"
	if not FileAccess.file_exists(path):
		return {}
	var raw: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var battles: Variant = (parsed as Dictionary).get("battles", {})
	if typeof(battles) != TYPE_DICTIONARY:
		return {}
	var entry: Variant = (battles as Dictionary).get(battle_id, {})
	if typeof(entry) != TYPE_DICTIONARY:
		return {}
	return (entry as Dictionary).duplicate(true)

func _start_prologue_battle(battle_id: String) -> void:
	if _in_battle:
		return
	_active_battle_id = battle_id
	_in_battle = true
	p_state.set_busy(true)
	p_state.save_game()
	hud.visible = false
	if player != null:
		player.input_locked = true
	audio.set_battle_ducked(true)

	# Reusable lead-in card: tells the player why the next fight starts, then fades into battle.
	var lead_in: Dictionary = _battle_intro_for(battle_id)
	if lead_in.is_empty():
		lead_in = {
			"eyebrow": "HOSTILE CONTACT",
			"title": "遭遇战",
			"line": "对方已经动手了。",
			"boss": false,
		}
	battle_transition.play_intro(lead_in)
	if battle_transition.is_playing():
		await battle_transition.finished
	if not is_inside_tree():
		return

	var req: Dictionary = await battle_bridge.start_battle(battle_id, p_state, p_data, gd, null)
	if req.is_empty():
		_in_battle = false
		hud.visible = true
		audio.set_battle_ducked(false)
		p_state.set_busy(false)
		return

	# 首次战斗：强制引导（看敌人信息/弱点抗性/切元素/出牌/结束回合）
	if tutorial_overlay != null and not p_state.has_seen_hint("tut_battle_first"):
		var scr: BattleScreen = battle_bridge.get_active_screen()
		if scr != null:
			tutorial_overlay.finish()
			_battle_hint_panel.visible = false
			_start_tutorial_sequence("tut_battle_first", _build_tutorial_battle_steps(scr))
			return

	# 金星解锁气压后的可选单步引导（指向元素栏第 5 格，可跳过）
	if tutorial_overlay != null and p_state.is_flag_true("ch2_pressure_unlocked") and not p_state.has_seen_hint("tut_pressure_5") and p_state.has_seen_hint("tut_battle_first"):
		var scr_p: BattleScreen = battle_bridge.get_active_screen()
		if scr_p != null:
			_start_tutorial_sequence("tut_pressure_5", [{
				"text": "气压接进切换台了，就是第 5 格。按 5 切过去，用击退和窒息打乱它们的站位。",
				"voice": "res://assets/prologue/voice/lines/tut_pressure_5_0.mp3",
				"wait": "both",
				"keys": [KEY_5, KEY_KP_5],
				"holes": func() -> Array: return _tutorial_battle_hole(scr_p, "shift_pressure"),
				"panel": "top",
			}])
			return

	# Show first-time non-blocking teaching hint if unseen
	var hints: Array = req.get("teaching_hints", []) as Array
	for h_raw: Variant in hints:
		if typeof(h_raw) == TYPE_DICTIONARY:
			var h: Dictionary = h_raw as Dictionary
			var hid: String = str(h.get("id", ""))
			if not p_state.has_seen_hint(hid):
				p_state.mark_hint_seen(hid)
				_battle_hint_lbl.text = "提示：%s" % str(h.get("text", ""))
				_battle_hint_panel.visible = true
				_battle_hint_timer = 4.2
				break


func _on_battle_finished(battle_id: String, outcome: String, _final_state: BattleState) -> void:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		tutorial_overlay.finish()
	battle_bridge.close_battle()
	_in_battle = false
	_battle_hint_panel.visible = false
	audio.set_battle_ducked(false)
	hud.visible = true

	if outcome != "victory":
		var bdef: Dictionary = p_data.get_battle(battle_id)
		p_state.set_busy(true)
		retry_modal.open_for_battle(battle_id, str(bdef.get("name", battle_id)))
		return

	# Victory outro: 3s "暂时安全了" beat with 417's sigh, then resume the story.
	p_state.set_busy(true)
	hud.visible = false
	battle_transition.play_outro("暂时安全了", "res://assets/prologue/voice/battle/battle_end_safe.mp3")
	if battle_transition.is_playing():
		await battle_transition.finished
	if not is_inside_tree():
		return
	hud.visible = true
	p_state.save_game()
	_refresh_area_and_hud()

	# Post-victory dialogues for mandatory battles
	var post_dlg: String = ""
	if battle_id == "B01":
		post_dlg = "d_p2_after_b01"
	elif battle_id == "B02":
		post_dlg = "d_p4_after_b02"
	elif battle_id == "B03":
		post_dlg = "d_p5_after_b03"
	elif battle_id == "B04":
		post_dlg = "d_p6_after_b04"
	elif battle_id == "O01":
		hud.show_toast("击败失控搬运机！获得 60 光铸点 + 氧气罐×1。")
	elif battle_id == "O02":
		hud.show_toast("击败废弃巡逻机！获得 80 光铸点 + 燃料棒×1。")
	elif battle_id == "M1-01":
		post_dlg = "d_m1_after_battle"
	elif battle_id == "M2-01":
		post_dlg = "d_m2_after_battle"
	elif battle_id == "M3-01":
		post_dlg = "d_m3_after_battle"
	elif battle_id == "V1-01":
		p_state.set_flag("ch2_v1_door_open", true)
		p_state.save_game()
		post_dlg = "d_v1_after_battle"
	elif battle_id == "V1-O1":
		hud.show_toast("熄灭熔炉机！获得气压卡：泄压阀。")
	elif battle_id == "V1-O2":
		post_dlg = "d_v1_toma_confession"
	elif battle_id == "V2-BOSS":
		post_dlg = "d_v2_after_boss"
	elif battle_id == "P3-01":
		p_state.set_flag("ch3_p1_gate_open", true)
		p_state.save_game()
		post_dlg = "d_p3_after_guards"
	elif battle_id == "P3-O1":
		hud.show_toast("击退暗区潜伏者！获得辐射卡：衰变场。")
	elif battle_id == "P3-BOSS":
		post_dlg = "d_p3_after_boss"
	elif battle_id == "C4-01":
		if p_state.is_flag_true("ch4_ballistic_solved"):
			p_state.set_flag("ch4_drop_corridor_open", true)
			p_state.save_game()
		hud.show_toast("击退碎屑清扫机！获得动能卡：碎屑弹弓。")
		post_dlg = "d_c4_after_sweepers"
	elif battle_id == "C4-O1":
		hud.show_toast("击毁轨道回收机！获得动能卡：撞击板。")
		post_dlg = "d_c4_toma_reclaimer"
	elif battle_id == "C4-BOSS":
		hud.show_toast("停下清道夫 C-1！获得动能卡：质量投射。")
		post_dlg = "d_c4_after_boss"
	elif battle_id == "T5-01":
		p_state.set_flag("ch5_h1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退热边巡游机！获得热能卡：散热片。")
		post_dlg = "d_t5_after_patrols"
	elif battle_id == "T5-O1":
		hud.show_toast("击毁过热回收机！获得模块：日冕炉（点燃回合 +1）。")
		post_dlg = "d_t5_toma_recycler"
	elif battle_id == "T5-BOSS":
		hud.show_toast("停下灼缘热站 T-1！获得热能卡：灼缘。")
		post_dlg = "d_t5_after_boss"

	var sp_gain: int = int(roundf(float(p_data.get_battle(battle_id).get("reward_skill_points", 0))))
	if sp_gain > 0:
		hud.show_toast("获得科技点 +%d（按 T 打开元素树加点）" % sp_gain, 3.5)
	if post_dlg != "":
		_play_dialogue_id(post_dlg)
	else:
		p_state.set_busy(false)


func _start_battle_vfx_showcase() -> void:
	await _start_prologue_battle("B04")
	var scr: BattleScreen = battle_bridge.get_active_screen()
	if scr == null or scr.engine == null:
		return
	var eng: BattleEngine = scr.engine
	var st: BattleState = eng.state
	# Place rich ground effects across visible 6x3 tiles: fire, emp_field, gravity_well, oxygen
	GridSystem.place_tile(st, 8, "fire", 3, eng, false)
	GridSystem.place_tile(st, 9, "emp_field", 3, eng, false)
	GridSystem.place_tile(st, 10, "gravity_well", 3, eng, false)
	GridSystem.place_tile(st, 14, "oxygen", 3, eng, false)
	# Seed player statuses (verifies Chinese status dictionary + stat_* icons, 0 snake_case leaks!)
	st.player_statuses["burn_mult_turn"] = { "value": 50, "turns": 2 }
	st.player_statuses["next_thermal_extra_turn"] = { "value": 1, "turns": 2 }
	st.player_statuses["emp_vuln"] = { "value": 20, "turns": 1 }
	st.player_statuses["anchor_self"] = { "value": 1, "turns": 2 }
	st.player_shield = 800
	st.player_dodge = 1
	st.overload = 6500
	st.ep = maxi(4, st.ep_max)
	# Ensure playable cards are in hand
	if st.hand.is_empty():
		eng._create_card_instance("pulse", [], st.hand)
		eng._create_card_instance("ember_spark", [], st.hand)
		eng._create_card_instance("micro_well", [], st.hand)
	eng.drain_visual_events()
	scr.refresh_all(false)
	# On GPU runs, trigger a clean showcase burst after a short beat so screenshots capture new VFX
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		var tmr: SceneTreeTimer = get_tree().create_timer(0.95, true, false, true)
		tmr.timeout.connect(func() -> void:
			if is_instance_valid(scr) and scr.vfx != null and scr._stage != null and scr.engine != null:
				var p_pos: Vector2 = scr._stage.get_tile_center_global(scr.engine.state.player_tile)
				var alive_e: Array[Dictionary] = scr.engine.state.get_alive_enemies()
				var e_tile: int = int(alive_e[0].get("tile", 10)) if not alive_e.is_empty() else 10
				var e_pos: Vector2 = scr._stage.get_tile_center_global(e_tile)
				scr.vfx.spawn_thermal_blast(p_pos, e_pos, true)
				scr.vfx.spawn_shield_ripple(p_pos, false)
				scr.vfx.spawn_gravity_implosion(scr._stage.get_tile_center_global(10), 96.0, false)
				scr.vfx.spawn_cross_slash(e_pos, 112.0, Color(1.98, 1.44, 0.36))
		)


func _on_retry_battle_requested(battle_id: String) -> void:
	audio.play_sfx("ui_click", -8.0)
	_start_prologue_battle(battle_id)


func _on_battle_return_requested(battle_id: String) -> void:
	battle_bridge.close_battle()
	_in_battle = false
	_battle_hint_panel.visible = false
	audio.set_battle_ducked(false)
	hud.visible = true
	var bdef: Dictionary = p_data.get_battle(battle_id)
	p_state.set_busy(true)
	retry_modal.open_for_battle(battle_id, str(bdef.get("name", battle_id)))


# ---------------------------------------------------------------------------
# HUD & Helpers
# ---------------------------------------------------------------------------

func _refresh_area_and_hud() -> void:
	if current_area != null:
		current_area.refresh_visual_state(p_state)
	_refresh_hud()


func _refresh_hud() -> void:
	if hud == null or p_state == null or p_data == null:
		return
	var area_def: Dictionary = p_data.get_area(p_state.current_area)
	var area_title: String = str(area_def.get("name", p_state.current_area))
	var obj_txt: String = _compute_objective_text()
	hud.sync_state(p_state, area_title, obj_txt)
	if p_state.is_flag_true("guide_named"):
		hud.set_comm_speaker_name(p_state.display_speaker_name("418"))
	if current_area != null:
		var floor_tag: String = str(area_def.get("floor", ""))
		var short_nm: String = str(area_def.get("short_name", area_title))
		var mini_title: String = ("%s · %s" % [floor_tag, short_nm]) if floor_tag != "" else area_title
		hud.sync_minimap_snapshot(current_area.get_minimap_snapshot(p_state), mini_title)
		if player != null:
			hud.update_minimap_player(player.position, player.facing)


func _compute_objective_text() -> String:
	match p_state.current_area:
		"p1_pipe":
			var lc: int = int(p_state.get_flag("p1_leaks", 0))
			if lc < 3:
				return "目标：沿走道修补管廊漏点（%d/3）" % lc
			if not p_state.is_flag_true("p1_box_opened"):
				return "目标：前往上层平台撬开 312 号分线箱"
			return "目标：从右侧检修门离开管廊"
		"p2_homes":
			if not p_state.is_battle_won("B01"):
				return "目标：穿过聚居区主巷前往东口封锁点"
			return "目标：沿东口通道撤往第九层断桥"
		"p3_bridge":
			if not p_state.is_flag_true("p3_bridge_crossed"):
				return "目标：前往断桥西侧桥头与 418 会合"
			if not p_state.is_flag_true("clue_tutorial_done"):
				return "目标：按 Tab 打开线索板拼合 S01"
			return "目标：乘右上货梯下行前往第八层黑市仓"
		"p4_market":
			if not p_state.is_reward_claimed("P4_SUPPLIES"):
				return "目标：前往黑市货架清点补给（氧2/燃4/生1）"
			if not p_state.is_battle_won("B02"):
				return "目标：突破黑市东侧正门堵截"
			if not p_state.is_flag_true("p4_c07"):
				return "目标：找 7 号了解 312 号工程与后仓电梯"
			if not p_state.is_flag_true("p4_lift_powered"):
				return "目标：前往后仓配电箱完成接线通电"
			return "目标：乘后仓服务电梯前往第七层旧船坞"
		"p5_dock":
			if not p_state.is_flag_true("p5_terminal_unlocked"):
				return "目标：在旧船坞终端输入密码解锁 K-7"
			if not p_state.is_battle_won("B03"):
				return "目标：前往 K-7 泊位清除船坞守卫机"
			return "目标：乘右上发射台升降机前往第五层发射台"
		"p6_launch":
			if not p_state.is_flag_true("p6_pre_supply_claimed"):
				return "目标：沿栈桥与 418 汇合领取战前补给"
			if not p_state.is_battle_won("B04"):
				return "目标：迎战凡恩清道机群（撑过 8 回合）"
			return "目标：登上 K-7 维护艇起飞离开夜城"
		"m3_polar":
			if not p_state.is_flag_true("m3_bridge_fixed"):
				return "目标：用重力压塌冰桥，走过冰缝"
			if not p_state.is_flag_true("m3_elevator_fixed"):
				return "目标：修好钻井平台电梯（7 接线 / 托马旧电池 / 老陈）"
			if not p_state.is_flag_true("m3_subglacial_seen"):
				return "目标：下到冰下湖，看苗岚取样"
			if not p_state.is_battle_won("M3-01"):
				return "目标：打掉播种机 A-7 的核心（10 回合内）"
			if not p_state.is_flag_true("m3_s3_complete"):
				return "目标：听平台喇叭"
			return "目标：S3 北极冰盖完成 · 下一段回阿瑞斯-1（待续）"
		"m2_valles":
			if not p_state.is_flag_true("m2_airlock_open"):
				return "目标：接上旧电缆，打开阿瑞斯-1 的气闸门"
			if not p_state.is_flag_true("m2_gardener_met"):
				return "目标：与园丁交谈（旧环境控制主机）"
			if not p_state.is_flag_true("m2_logs_read"):
				return "目标：读取前哨日志"
			if not p_state.is_flag_true("m2_greenhouse_seen"):
				return "目标：查看荒废的温室"
			if not p_state.is_battle_won("M2-01"):
				return "目标：击退园丁的维护机"
			if not p_state.is_flag_true("m2_em_unlocked"):
				return "目标：前往磁选机房，接入旧电磁线圈"
			if not p_state.is_flag_true("m2_s2_complete"):
				return "目标：回到前哨出口"
			if p_state.is_flag_true("m3_s3_complete") and not p_state.is_flag_true("m4_s4_complete"):
				return "目标：在前哨主控室做决定 —— 留下，还是启程"
			if p_state.is_flag_true("m4_s4_complete") and not p_state.is_flag_true("m5_complete"):
				return "目标：登舰 —— K-7 驾驶舱，准备启程"
			if p_state.is_flag_true("m5_complete"):
				return "目标：第一章《赤沙》完成 · 下一站：金星（待续）"
			return "目标：S2 水手谷完成 · 下一段北极冰盖（待续）"
		"m1_utopia":
			if not p_state.is_flag_true("m1_gear_fixed"):
				return "目标：用重力压塌沙丘，露出 K-7 起落架"
			if not p_state.is_flag_true("m1_intake_fixed"):
				return "目标：用动能吹开被沙堵死的进气口"
			if not p_state.is_flag_true("m1_ice_fixed"):
				return "目标：用热能融化岩架下的冰层，取水"
			if not p_state.is_flag_true("m1_antenna_found"):
				return "目标：去旧太阳能板残骸旁找 7 号，听旧天线的信号"
			if not p_state.is_battle_won("M1-01"):
				return "目标：击退两台清扫机（沙暴逼近）"
			if not p_state.is_flag_true("m1_s1_complete"):
				return "目标：回到 K-7 舱门前，听老陈的检查结论"
			return "目标：S1 乌托邦平原完成 · 下一段水手谷（待续）"
		"venus_cloud":
			if not p_state.is_flag_true("ch2_v1_airlock"):
				return "目标：检查 K-7 与锚站 A-1 的气闸对接环"
			if not p_state.is_flag_true("ch2_v1_gauge"):
				return "目标：查看外甲板主压力表"
			if not p_state.is_flag_true("ch2_v1_fuel"):
				return "目标：检查加油口管路"
			if not p_state.is_battle_won("V1-01"):
				return "目标：击退甲板上的两台压力阀机"
			return "目标：从右侧耐压隔舱门进入压力阀廊"
		"venus_anchor":
			if not p_state.is_flag_true("ch2_valves_balanced"):
				return "目标：操作三阀配平站，把三只表调回 50 ± 2"
			if not p_state.is_flag_true("ch2_312_seg1"):
				return "目标：进入压力控制室读取 312 的录音"
			if not p_state.is_flag_true("ch2_pressure_unlocked"):
				return "目标：接入压力调节模块，解锁气压元素"
			if not p_state.is_battle_won("V2-BOSS"):
				return "目标：停下旧锚 A-1 核心"
			if not p_state.is_flag_true("ch2_venus_complete"):
				return "目标：在锚站主控台结算（留下 / 启程）"
			return "目标：第二章《熔压》完成 · 下一站：比邻星 b"
		"proxima_term":
			if not p_state.is_flag_true("ch3_p1_lander"):
				return "目标：检查 K-7 外壳辐射剂量读数"
			if not p_state.is_flag_true("ch3_p1_monitor"):
				return "目标：读取晨昏线辐射监测桩"
			if not p_state.is_flag_true("ch3_p1_gate"):
				return "目标：检查旧基地 B-1 外闸"
			if not p_state.is_battle_won("P3-01"):
				return "目标：击退永昼守卫，解除外闸封锁"
			return "目标：从右侧闸门进入旧基地 B-1 内部"
		"proxima_base":
			if not p_state.is_flag_true("ch3_mirrors_aligned"):
				return "目标：校准晨昏镜（三面反光镜定向）恢复基地供电"
			if not p_state.is_flag_true("ch3_linyan_rescued"):
				return "目标：开启地下医疗隔离舱（查探 E-04 休眠信号）"
			if not p_state.is_flag_true("ch3_312_seg2"):
				return "目标：读取医疗导航终端里 312 的第 2 段记录"
			if not p_state.is_flag_true("ch3_radiation_unlocked"):
				return "目标：接入耐辐射屏蔽模块，解锁辐射元素"
			if not p_state.is_battle_won("P3-BOSS"):
				return "目标：停下旧基地 B-1 核心"
			if not p_state.is_flag_true("ch3_proxima_complete"):
				return "目标：在 B-1 导航主控台结算（留下 / 启程）"
			return "目标：第三章《永昼》完成 · 下一站：Tau Ceti e"
		"tauceti_ring":
			if not p_state.is_flag_true("ch4_r1_dock"):
				return "目标：在停靠坞检查 K-7 船壳撞击伤"
			if not p_state.is_flag_true("ch4_ballistic_clue_read"):
				return "目标：前往偏转器观测台读取旧弹射日志"
			if not p_state.is_flag_true("ch4_ballistic_solved"):
				return "目标：操作碎环弹道控制台，清出下降走廊"
			if not p_state.is_battle_won("C4-01"):
				return "目标：击退轨道上的碎屑清扫机×2"
			return "目标：从右侧弹射降落舱口切入撞击平原"
		"tauceti_surface":
			if not p_state.is_flag_true("ch4_s2_dome"):
				return "目标：勘察被陨石洞穿的旧穹顶残骸"
			if not p_state.is_flag_true("ch4_s2_layers"):
				return "目标：比对旧营地的两层旧着陆架"
			if not p_state.is_flag_true("ch4_312_seg3"):
				return "目标：读取旧营地导航终端里 312 的第 3 段记录"
			if not p_state.is_battle_won("C4-BOSS"):
				return "目标：停下撞击平原的清道夫 C-1"
			if not p_state.is_flag_true("ch4_tauceti_complete"):
				return "目标：在营地航线结算台结算（留下 / 启程）"
			return "目标：第四章《碎环》完成 · 下一站：蒂加登星 b"
		"teegarden_hot":
			if not p_state.is_flag_true("ch5_h1_landing"):
				return "目标：核查 K-7 阴影停泊带的热载读数"
			if not p_state.is_flag_true("ch5_h1_fissure"):
				return "目标：前往玄武岩地热裂隙与林砚测绘温度梯度"
			if not p_state.is_battle_won("T5-01"):
				return "目标：击退堵在热力站外的热边巡游机×2"
			return "目标：从右侧外闸进入旧热力站 T-1"
		"teegarden_station":
			if not p_state.is_flag_true("ch5_s2_manual"):
				return "目标：在旧操作手册终端核对热交换稳态序列"
			if not p_state.is_flag_true("ch5_heat_loop_solved"):
				return "目标：操作热交换回路三联阀，稳住冷却塔温度"
			if not p_state.is_flag_true("ch5_s2_cooling_claimed"):
				return "目标：检查控制室冷却管网，领取聚光镜模块"
			if not p_state.is_flag_true("ch5_312_seg4"):
				return "目标：在主控记录仪读取 312 的第 4 段记录"
			if not p_state.is_battle_won("T5-BOSS"):
				return "目标：停下旧热力站 T-1 主炉核心"
			if not p_state.is_flag_true("ch5_teegarden_complete"):
				return "目标：在热站航线结算台结算（留下 / 启程）"
			return "目标：第五章《灼缘》完成 · 下一站：TRAPPIST-1e"
	return "目标：探索夜城"


func _is_any_modal_open() -> bool:
	return (
		dialogue_box.visible
		or name_modal.visible
		or world_map.visible
		or clue_board.visible
		or wiring_puzzle.visible
		or terminal_puzzle.visible
		or (venus_valve_puzzle != null and venus_valve_puzzle.visible)
		or (proxima_mirror_puzzle != null and proxima_mirror_puzzle.visible)
		or (tauceti_ballistic_puzzle != null and tauceti_ballistic_puzzle.visible)
		or (teegarden_heat_puzzle != null and teegarden_heat_puzzle.visible)
		or shop_recovery.visible
		or skill_tree.visible
		or crafting_modal.visible
		or retry_modal.visible
		or confirm_modal.visible
		or pause_settings.visible
		or ending_overlay.visible
		or title_overlay.visible
		or (battle_transition != null and battle_transition.visible)
		or (comic_player != null and comic_player.visible)
		or (star_map != null and star_map.visible)
	)


func _hide_all_modals() -> void:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		tutorial_overlay.cancel()
	dialogue_box.visible = false
	name_modal.visible = false
	world_map.visible = false
	var star_was_open: bool = star_map != null and star_map.visible
	if star_map != null:
		star_map.visible = false
	if star_was_open:
		audio.set_star_map_active(false)
	clue_board.visible = false
	wiring_puzzle.visible = false
	terminal_puzzle.visible = false
	if venus_valve_puzzle != null:
		venus_valve_puzzle.visible = false
	if proxima_mirror_puzzle != null:
		proxima_mirror_puzzle.visible = false
	if tauceti_ballistic_puzzle != null:
		tauceti_ballistic_puzzle.visible = false
	if teegarden_heat_puzzle != null:
		teegarden_heat_puzzle.visible = false
	shop_recovery.visible = false
	skill_tree.visible = false
	crafting_modal.visible = false
	retry_modal.visible = false
	confirm_modal.visible = false
	pause_settings.visible = false
	if battle_transition != null:
		battle_transition.stop()
	if comic_player != null:
		var comic_was_playing: bool = comic_player.is_playing()
		comic_player.stop()
		comic_player.visible = false
		if comic_was_playing:
			audio.set_external_music_active(false, 0.3)


# ---------------------------------------------------------------------------
# Zero-Footprint Deterministic Stage Preset Hook (CARD_ROGUE_PROLOGUE_STAGE)
# ---------------------------------------------------------------------------

func _mark_ch03_plus_tutorials_seen() -> void:
	for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5"]:
		p_state.mark_hint_seen(hid)


func apply_stage_preset(stage_key: String) -> void:
	match stage_key:
		"title":
			show_title()
		"p1":
			p_state.new_game(398001)
			p_state.set_flag("p1_intro_shown", true)
			_enter_gameplay_area("p1_pipe", "start")
		"p1_minimap":
			p_state.new_game(398001)
			p_state.set_flag("p1_intro_shown", true)
			p_state.set_flag("p1_leak_1", true)
			p_state.set_flag("p1_leaks", 1)
			_enter_gameplay_area("p1_pipe", "start", Vector2(560.0, 855.0))
		"world_map":
			p_state.new_game(398001)
			p_state.set_flag("p1_intro_shown", true)
			p_state.set_flag("p1_box_opened", true)
			p_state.record_battle_result("B01", "victory")
			p_state.set_flag("p3_bridge_crossed", true)
			p_state.set_flag("p3_sky_seen", true)
			p_state.set_flag("clue_tutorial_done", true)
			for cid: String in ["C01", "C02", "C03", "C04", "C06", "C07"]:
				p_state.add_clue(cid, false)
			p_state.attempt_synth(["C01", "C03", "C04"])
			p_state.claim_reward_once("P4_SUPPLIES", { "supplies": { "oxygen": 2, "fuel": 4, "biomaterial": 1 } })
			p_state.record_battle_result("B02", "victory")
			p_state.set_flag("p4_c07", true)
			p_state.set_flag("p4_puzzle_available", true)
			p_state.solve_p4_wiring({ "lighting": "red", "power": "yellow", "access": "blue" })
			p_state.add_shards(60)
			_enter_gameplay_area("p4_market", "start", Vector2(820.0, 780.0))
			_on_hud_world_map_requested()
		"p2":
			p_state.new_game(398001)
			p_state.set_flag("p1_box_opened", true)
			_enter_gameplay_area("p2_homes", "start")
		"p3":
			p_state.new_game(398001)
			p_state.set_flag("p3_bridge_crossed", true)
			_enter_gameplay_area("p3_bridge", "after_bridge")
		"p3_clue_board":
			p_state.new_game(398001)
			for cid: String in ["C01", "C02", "C03", "C04", "C06"]:
				p_state.add_clue(cid, false)
			p_state.set_flag("p3_bridge_crossed", true)
			p_state.set_flag("p3_sky_seen", true)
			_enter_gameplay_area("p3_bridge", "after_bridge")
			_open_clue_board(true)
		"p4_market":
			p_state.new_game(398001)
			p_state.add_shards(80)
			_enter_gameplay_area("p4_market", "start")
		"p4_wiring":
			p_state.new_game(398001)
			p_state.set_flag("p4_battle2_won", true)
			p_state.set_flag("p4_c07", true)
			p_state.set_flag("p4_puzzle_available", true)
			_enter_gameplay_area("p4_market", "from_p5")
			_open_wiring_puzzle()
		"p4_shop":
			p_state.new_game(398001)
			p_state.add_shards(100)
			_enter_gameplay_area("p4_market", "start")
			_open_shop_modal()
		"p5_dock":
			p_state.new_game(398001)
			p_state.set_flag("p4_lift_powered", true)
			_enter_gameplay_area("p5_dock", "from_p4")
			if player != null:
				player.teleport_to(Vector2(1020.0, 845.0), "up")
		"p5_terminal":
			p_state.new_game(398001)
			p_state.set_flag("p4_lift_powered", true)
			_enter_gameplay_area("p5_dock", "from_p4")
			_open_terminal_puzzle()
		"p6":
			p_state.new_game(398001)
			p_state.set_flag("p5_battle3_won", true)
			_enter_gameplay_area("p6_launch", "start")
		"p6_boss":
			p_state.new_game(398001)
			p_state.set_flag("p5_battle3_won", true)
			p_state.claim_p5_upgrade()
			p_state.claim_b04_pre_supply()
			_enter_gameplay_area("p6_launch", "retry_b04")
			_start_prologue_battle("B04")
		"battle_vfx_showcase":
			p_state.new_game(398001)
			p_state.set_flag("p5_battle3_won", true)
			p_state.claim_p5_upgrade()
			p_state.claim_b04_pre_supply()
			_enter_gameplay_area("p6_launch", "retry_b04")
			_start_battle_vfx_showcase()
		"mars_s1":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			_enter_gameplay_area("m1_utopia", "start")
		"mars_s1_battle":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m1_gear_fixed", true)
			p_state.set_flag("m1_intake_fixed", true)
			p_state.set_flag("m1_ice_fixed", true)
			p_state.set_flag("m1_antenna_found", true)
			_enter_gameplay_area("m1_utopia", "start")
			_start_prologue_battle("M1-01")
		"mars_s2":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			_enter_gameplay_area("m2_valles", "from_m1")
		"mars_s2_battle":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m2_airlock_open", true)
			p_state.set_flag("m2_gardener_met", true)
			p_state.set_flag("m2_logs_read", true)
			p_state.set_flag("m2_greenhouse_seen", true)
			_enter_gameplay_area("m2_valles", "from_m1")
			_start_prologue_battle("M2-01")
		"mars_s3":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m3_intro_shown", true)
			_enter_gameplay_area("m3_polar", "from_m2")
		"mars_skills":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m2_airlock_open", true)
			p_state.set_flag("m2_gardener_met", true)
			p_state.set_flag("m2_logs_read", true)
			p_state.set_flag("m2_greenhouse_seen", true)
			p_state.set_flag("m2_briefing_read", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m2_s2_complete", true)
			p_state.record_battle_result("M2-01", "victory")
			p_state.add_skill_points(1)
			_enter_gameplay_area("m2_valles", "from_s3")
		"mars_crafting":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m2_airlock_open", true)
			p_state.set_flag("m2_gardener_met", true)
			p_state.set_flag("m2_logs_read", true)
			p_state.set_flag("m2_greenhouse_seen", true)
			p_state.set_flag("m2_briefing_read", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m2_s2_complete", true)
			p_state.record_battle_result("M2-01", "victory")
			_enter_gameplay_area("m2_valles", "from_s3")
		"mars_s4":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m3_intro_shown", true)
			p_state.set_flag("m2_airlock_open", true)
			p_state.set_flag("m2_gardener_met", true)
			p_state.set_flag("m2_logs_read", true)
			p_state.set_flag("m2_greenhouse_seen", true)
			p_state.set_flag("m2_briefing_read", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m2_s2_complete", true)
			p_state.record_battle_result("M2-01", "victory")
			p_state.set_flag("m3_bridge_fixed", true)
			p_state.set_flag("m3_elevator_fixed", true)
			p_state.set_flag("m3_subglacial_seen", true)
			p_state.record_battle_result("M3-01", "victory")
			p_state.set_flag("m3_s3_complete", true)
			_enter_gameplay_area("m2_valles", "from_s3")
		"mars_s5":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m3_intro_shown", true)
			p_state.set_flag("m2_airlock_open", true)
			p_state.set_flag("m2_gardener_met", true)
			p_state.set_flag("m2_logs_read", true)
			p_state.set_flag("m2_greenhouse_seen", true)
			p_state.set_flag("m2_briefing_read", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m2_s2_complete", true)
			p_state.record_battle_result("M2-01", "victory")
			p_state.set_flag("m3_bridge_fixed", true)
			p_state.set_flag("m3_elevator_fixed", true)
			p_state.set_flag("m3_subglacial_seen", true)
			p_state.record_battle_result("M3-01", "victory")
			p_state.set_flag("m3_s3_complete", true)
			p_state.set_flag("m4_found_depart", true)
			p_state.set_flag("m4_s4_complete", true)
			_enter_gameplay_area("m2_valles", "from_s3")
		"mars_s3_boss":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m3_intro_shown", true)
			p_state.set_flag("m3_bridge_fixed", true)
			p_state.set_flag("m3_elevator_fixed", true)
			p_state.set_flag("m3_subglacial_seen", true)
			_enter_gameplay_area("m3_polar", "from_m2")
			_start_prologue_battle("M3-01")
		"venus_comic":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			_enter_venus_chapter_with_comic()
		"venus_cloud":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.set_flag("ch2_v1_intro_shown", true)
			_enter_gameplay_area("venus_cloud", "start")
		"venus_anchor":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.set_flag("ch2_v1_intro_shown", true)
			p_state.set_flag("ch2_v1_door_open", true)
			p_state.set_flag("ch2_v2_intro_shown", true)
			p_state.record_battle_result("V1-01", "victory")
			_enter_gameplay_area("venus_anchor", "from_cloud")
		"venus_puzzle":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.set_flag("ch2_v1_intro_shown", true)
			p_state.set_flag("ch2_v1_door_open", true)
			p_state.set_flag("ch2_v2_intro_shown", true)
			p_state.record_battle_result("V1-01", "victory")
			_enter_gameplay_area("venus_anchor", "from_cloud")
			_open_venus_valves_puzzle()
		"venus_battle_valve":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.set_flag("ch2_v1_intro_shown", true)
			p_state.set_flag("ch2_v1_airlock", true)
			p_state.set_flag("ch2_v1_gauge", true)
			p_state.set_flag("ch2_v1_fuel", true)
			p_state.mark_hint_seen("tut_battle_first")
			_enter_gameplay_area("venus_cloud", "start")
			_start_prologue_battle("V1-01")
		"venus_boss_a1":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.set_flag("ch2_v1_intro_shown", true)
			p_state.set_flag("ch2_v1_door_open", true)
			p_state.set_flag("ch2_v2_intro_shown", true)
			p_state.set_flag("ch2_valves_balanced", true)
			p_state.set_flag("ch2_312_seg1", true)
			p_state.record_battle_result("V1-01", "victory")
			p_state.record_battle_result("V1-O1", "victory")
			p_state.claim_ch2_pressure_unlock()
			p_state.mark_hint_seen("tut_battle_first")
			p_state.mark_hint_seen("tut_pressure_5")
			_enter_gameplay_area("venus_anchor", "from_cloud")
			_start_prologue_battle("V2-BOSS")
		"venus_s4":
			p_state.new_game(399001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.set_flag("ch2_v1_intro_shown", true)
			p_state.set_flag("ch2_v1_door_open", true)
			p_state.set_flag("ch2_v2_intro_shown", true)
			p_state.set_flag("ch2_valves_balanced", true)
			p_state.set_flag("ch2_312_seg1", true)
			p_state.set_flag("ch2_v2_logs", true)
			p_state.record_battle_result("V1-01", "victory")
			p_state.record_battle_result("V1-O1", "victory")
			p_state.claim_ch2_pressure_unlock()
			p_state.record_battle_result("V2-BOSS", "victory")
			_enter_gameplay_area("venus_anchor", "from_cloud", Vector2(1310.0, 650.0))
			_play_dialogue_id("d_v4_decide")
		"proxima_comic":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_proxima_chapter_with_comic()
		"proxima_term":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_p1_intro_shown", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("proxima_term", "start")
		"proxima_base":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_p1_intro_shown", true)
			p_state.set_flag("ch3_p1_gate_open", true)
			p_state.set_flag("ch3_p2_intro_shown", true)
			p_state.record_battle_result("P3-01", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("proxima_base", "from_term")
		"proxima_puzzle":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_p1_intro_shown", true)
			p_state.set_flag("ch3_p1_gate_open", true)
			p_state.set_flag("ch3_p2_intro_shown", true)
			p_state.record_battle_result("P3-01", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("proxima_base", "from_term")
			_open_proxima_mirrors_puzzle()
		"proxima_battle_guard":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_p1_intro_shown", true)
			p_state.set_flag("ch3_p1_lander", true)
			p_state.set_flag("ch3_p1_monitor", true)
			p_state.set_flag("ch3_p1_gate", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("proxima_term", "start")
			_start_prologue_battle("P3-01")
		"proxima_boss_b1":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_p1_intro_shown", true)
			p_state.set_flag("ch3_p1_gate_open", true)
			p_state.set_flag("ch3_p2_intro_shown", true)
			p_state.set_flag("ch3_mirrors_aligned", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.set_flag("ch3_312_seg2", true)
			p_state.record_battle_result("P3-01", "victory")
			p_state.record_battle_result("P3-O1", "victory")
			p_state.claim_ch3_radiation_unlock()
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("proxima_base", "from_term")
			_start_prologue_battle("P3-BOSS")
		"proxima_s4":
			p_state.new_game(399301)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_p1_intro_shown", true)
			p_state.set_flag("ch3_p1_gate_open", true)
			p_state.set_flag("ch3_p2_intro_shown", true)
			p_state.set_flag("ch3_mirrors_aligned", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.set_flag("ch3_312_seg2", true)
			p_state.record_battle_result("P3-01", "victory")
			p_state.record_battle_result("P3-O1", "victory")
			p_state.claim_ch3_radiation_unlock()
			p_state.record_battle_result("P3-BOSS", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("proxima_base", "from_term", Vector2(1345.0, 645.0))
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_p3_s4_decide")
		"tauceti_comic":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_tauceti_chapter_with_comic()
		"tauceti_ring":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_r1_intro_shown", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("tauceti_ring", "start")
		"tauceti_surface":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_r1_intro_shown", true)
			p_state.set_flag("ch4_r1_dock", true)
			p_state.set_flag("ch4_ballistic_clue_read", true)
			p_state.set_flag("ch4_ballistic_solved", true)
			p_state.set_flag("ch4_drop_corridor_open", true)
			p_state.set_flag("ch4_s2_intro_shown", true)
			p_state.record_battle_result("C4-01", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("tauceti_surface", "from_ring")
		"tauceti_puzzle":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_r1_intro_shown", true)
			p_state.set_flag("ch4_r1_dock", true)
			p_state.set_flag("ch4_ballistic_clue_read", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("tauceti_ring", "start")
			_open_tauceti_ballistic_puzzle()
		"tauceti_battle_sweeper":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_r1_intro_shown", true)
			p_state.set_flag("ch4_r1_dock", true)
			p_state.set_flag("ch4_ballistic_clue_read", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("tauceti_ring", "start")
			_start_prologue_battle("C4-01")
		"tauceti_boss_c1":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_r1_intro_shown", true)
			p_state.set_flag("ch4_r1_dock", true)
			p_state.set_flag("ch4_ballistic_clue_read", true)
			p_state.set_flag("ch4_ballistic_solved", true)
			p_state.set_flag("ch4_drop_corridor_open", true)
			p_state.set_flag("ch4_s2_intro_shown", true)
			p_state.set_flag("ch4_s2_dome", true)
			p_state.set_flag("ch4_s2_layers", true)
			p_state.set_flag("ch4_312_seg3", true)
			p_state.record_battle_result("C4-01", "victory")
			p_state.record_battle_result("C4-O1", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("tauceti_surface", "from_ring")
			_start_prologue_battle("C4-BOSS")
		"tauceti_s4":
			p_state.new_game(400401)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_r1_intro_shown", true)
			p_state.set_flag("ch4_r1_dock", true)
			p_state.set_flag("ch4_ballistic_clue_read", true)
			p_state.set_flag("ch4_ballistic_solved", true)
			p_state.set_flag("ch4_drop_corridor_open", true)
			p_state.set_flag("ch4_s2_intro_shown", true)
			p_state.set_flag("ch4_s2_dome", true)
			p_state.set_flag("ch4_s2_layers", true)
			p_state.set_flag("ch4_312_seg3", true)
			p_state.record_battle_result("C4-01", "victory")
			p_state.record_battle_result("C4-O1", "victory")
			p_state.record_battle_result("C4-BOSS", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("tauceti_surface", "from_ring", Vector2(1335.0, 645.0))
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_c4_s4_decide")
		"teegarden_comic":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_teegarden_chapter_with_comic()
		"teegarden_hot":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			p_state.set_flag("ch5_teegarden_started", true)
			p_state.set_flag("ch5_h1_intro_shown", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("teegarden_hot", "start")
		"teegarden_station":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			p_state.set_flag("ch5_teegarden_started", true)
			p_state.set_flag("ch5_h1_intro_shown", true)
			p_state.set_flag("ch5_h1_landing", true)
			p_state.set_flag("ch5_h1_fissure", true)
			p_state.set_flag("ch5_h1_gate_open", true)
			p_state.set_flag("ch5_s2_intro_shown", true)
			p_state.record_battle_result("T5-01", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("teegarden_station", "from_hot")
		"teegarden_puzzle":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			p_state.set_flag("ch5_teegarden_started", true)
			p_state.set_flag("ch5_h1_intro_shown", true)
			p_state.set_flag("ch5_h1_landing", true)
			p_state.set_flag("ch5_h1_fissure", true)
			p_state.set_flag("ch5_h1_gate_open", true)
			p_state.set_flag("ch5_s2_intro_shown", true)
			p_state.set_flag("ch5_s2_manual", true)
			p_state.record_battle_result("T5-01", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("teegarden_station", "from_hot")
			_open_teegarden_heat_puzzle()
		"teegarden_battle_patrol":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			p_state.set_flag("ch5_teegarden_started", true)
			p_state.set_flag("ch5_h1_intro_shown", true)
			p_state.set_flag("ch5_h1_landing", true)
			p_state.set_flag("ch5_h1_fissure", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("teegarden_hot", "start")
			_start_prologue_battle("T5-01")
		"teegarden_boss_t1":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			p_state.set_flag("ch5_teegarden_started", true)
			p_state.set_flag("ch5_h1_intro_shown", true)
			p_state.set_flag("ch5_h1_landing", true)
			p_state.set_flag("ch5_h1_fissure", true)
			p_state.set_flag("ch5_h1_gate_open", true)
			p_state.set_flag("ch5_s2_intro_shown", true)
			p_state.set_flag("ch5_s2_manual", true)
			p_state.set_flag("ch5_heat_loop_solved", true)
			p_state.claim_ch5_cooling_room_reward()
			p_state.set_flag("ch5_312_seg4", true)
			p_state.record_battle_result("T5-01", "victory")
			p_state.record_battle_result("T5-O1", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("teegarden_station", "from_hot")
			_start_prologue_battle("T5-BOSS")
		"teegarden_s4":
			p_state.new_game(400501)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m2_em_unlocked", true)
			p_state.set_flag("m5_complete", true)
			p_state.set_flag("chapter1_done", true)
			p_state.set_flag("ch2_venus_started", true)
			p_state.claim_ch2_pressure_unlock()
			p_state.set_flag("ch2_venus_complete", true)
			p_state.set_flag("ch3_proxima_started", true)
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			p_state.claim_ch3_radiation_unlock()
			p_state.claim_ch3_phase_battery()
			p_state.set_flag("ch3_proxima_complete", true)
			p_state.set_flag("ch4_tauceti_started", true)
			p_state.set_flag("ch4_tauceti_complete", true)
			p_state.set_flag("ch5_teegarden_started", true)
			p_state.set_flag("ch5_h1_intro_shown", true)
			p_state.set_flag("ch5_h1_landing", true)
			p_state.set_flag("ch5_h1_fissure", true)
			p_state.set_flag("ch5_h1_gate_open", true)
			p_state.set_flag("ch5_s2_intro_shown", true)
			p_state.set_flag("ch5_s2_manual", true)
			p_state.set_flag("ch5_heat_loop_solved", true)
			p_state.claim_ch5_cooling_room_reward()
			p_state.set_flag("ch5_312_seg4", true)
			p_state.record_battle_result("T5-01", "victory")
			p_state.record_battle_result("T5-O1", "victory")
			p_state.record_battle_result("T5-BOSS", "victory")
			_mark_ch03_plus_tutorials_seen()
			_enter_gameplay_area("teegarden_station", "from_hot", Vector2(1335.0, 650.0))
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_t5_s4_decide")
		"ending":
			p_state.new_game(398001)
			for cid: String in p_data.clue_order:
				p_state.add_clue(cid, false)
			p_state.attempt_synth(["C01", "C03", "C04"])
			p_state.attempt_synth(["C06", "C11", "C12"])
			p_state.attempt_synth(["C07", "C08", "C10"])
			p_state.add_shards(40)
			p_state.playtime_seconds = 1842.0
			p_state.record_battle_result("B01", "victory")
			p_state.record_battle_result("B02", "victory")
			p_state.record_battle_result("B03", "victory")
			p_state.record_battle_result("B04", "victory")
			p_state.record_battle_result("O01", "victory")
			p_state.claim_b04_pre_supply()
			p_state.set_flag("prologue_complete", true)
			_open_ending_screen()
		_:
			show_title()
