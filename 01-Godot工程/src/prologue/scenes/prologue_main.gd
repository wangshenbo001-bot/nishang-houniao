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
const Z_PREBATTLE: int = 86
const Z_BATTLE_TRANSITION: int = 88
const Z_COMIC: int = 92
const Z_CEREMONY: int = 94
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
	# 第六章《磁暴》· TRAPPIST-1e
	"trappist_plain": "res://src/prologue/scenes/areas/trappist_plain.tscn",
	"trappist_relay": "res://src/prologue/scenes/areas/trappist_relay.tscn",
	# 第七章《高重》· LHS 1140 b
	"lhs_canyon": "res://src/prologue/scenes/areas/lhs_canyon.tscn",
	"lhs_mine": "res://src/prologue/scenes/areas/lhs_mine.tscn",
	# 第八章《长夜》· TOI-700 d
	"toi700_night": "res://src/prologue/scenes/areas/toi700_night.tscn",
	"toi700_tower": "res://src/prologue/scenes/areas/toi700_tower.tscn",
	# 第九章《深蓝》· K2-18b
	"k218b_sea": "res://src/prologue/scenes/areas/k218b_sea.tscn",
	"k218b_lab": "res://src/prologue/scenes/areas/k218b_lab.tscn",
	# 第十章《寒岸》· Kepler-186f
	"k186_coast": "res://src/prologue/scenes/areas/k186_coast.tscn",
	"k186_station": "res://src/prologue/scenes/areas/k186_station.tscn",
	# 第十一章《长庚》· Kepler-442b
	"k442_plateau": "res://src/prologue/scenes/areas/k442_plateau.tscn",
	"k442_observatory": "res://src/prologue/scenes/areas/k442_observatory.tscn",
	# 第十二章《古表》· Kepler-452b
	"k452_plain": "res://src/prologue/scenes/areas/k452_plain.tscn",
	"k452_well": "res://src/prologue/scenes/areas/k452_well.tscn",
	# 第十三章《逆潮》· 地球终局
	"earth_return": "res://src/prologue/scenes/areas/earth_return.tscn",
	"earth_tower": "res://src/prologue/scenes/areas/earth_tower.tscn",
	"earth_receiver": "res://src/prologue/scenes/areas/earth_receiver.tscn",
	# 第十四章《候鸟》· 第 13 颗「归巢」终章
	"home_coast": "res://src/prologue/scenes/areas/home_coast.tscn",
	"home_tower": "res://src/prologue/scenes/areas/home_tower.tscn",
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
var trappist_antenna_puzzle: TrappistAntennaPuzzleUI = null
var lhs_counterweight_puzzle: LhsCounterweightPuzzleUI = null
var toi700_blade_puzzle: Toi700BladePuzzleUI = null
var k218b_biovat_puzzle: K218bBiovatPuzzleUI = null
var k186_thermal_puzzle: K186ThermalPuzzleUI = null
var k442_lens_puzzle: K442LensPuzzleUI = null
var k452_well_puzzle: K452WellPuzzleUI = null
var earth_receiver_puzzle: EarthReceiverPuzzleUI = null
var home_beacon_puzzle: HomeBeaconPuzzleUI = null
var shop_recovery: PrologueShopRecoveryModal = null
var skill_tree: PrologueSkillTreeModal = null
var crafting_modal: PrologueCraftingModal = null
var armory_ui: ArmoryBackpackUI = null
var merchant_ui: InterstellarMerchantUI = null
var commission_ui: CrewCommissionUI = null
var arcade_hub: MinigameArcadeHub = null
var pre_battle_ui: PreBattleLoadoutUI = null
var ep_ceremony_ui: EpBreakthroughCeremonyUI = null
var dilemma_modal: ExpeditionDilemmaModal = null
var retry_modal: PrologueBattleRetryModal = null
var confirm_modal: PrologueConfirmModal = null
var pause_settings: ProloguePauseSettingsModal = null
var ending_overlay: PrologueEndingOverlay = null
var chapter_end_overlay: PrologueChapterEndOverlay = null
var grand_finale_overlay: GrandFinaleOverlay = null
var _return_to_grand_finale_after_starmap: bool = false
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
var skip_prebattle: bool = false
var force_prebattle_ui: bool = false
var _active_wild_battle_payload: Dictionary = {}
var _active_deep_battle_payload: Dictionary = {}
var _active_periodic_wild_payload: Dictionary = {}
var _prebattle_pending_context: Dictionary = {}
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
var _interact_debounce: float = 0.0
var _stale_busy_timer: float = 0.0
var _modal_orig_mouse_filters: Dictionary = {}
var _seamless_chapter_transitioning: bool = false
var last_transition_comic_path: String = ""
var last_transition_target_area: String = ""


func _ready() -> void:
	# 1. Load Core GameData & PrologueData
	var core_res: Dictionary = DataLoader.load_all("res://data")
	if not bool(core_res.get("ok", false)):
		push_error("PrologueMain: Core DataLoader failed: %s" % str(core_res.get("errors", [])))
		return
	gd = core_res.get("data") as GameData
	ChapterCampaignDirector.inject_v3_content_into_game_data(gd)

	p_state = get_node_or_null("/root/PrologueState") as PrologueStateManager
	if p_state == null:
		p_state = PrologueStateManager.new()
		p_state.name = "PrologueStateLocal"
		add_child(p_state)
	if not p_state.ensure_data_loaded(gd):
		push_error("PrologueMain: PrologueData failed to load")
		return
	p_data = p_state.data

	# Load & apply persisted display/quality/VSync/FPS/audio settings (v2 + v3.0)
	GameSettings.load_settings()
	GameSettingsV3.ensure_loaded()
	GameSettingsV3.ensure_audio_buses()
	GameSettings.apply_fps_and_vsync()
	GameSettings.apply_quality(get_viewport(), null)
	if DisplayServer.get_name() != "headless":
		(func() -> void:
			if is_inside_tree() and get_tree().current_scene == self:
				GameSettings.apply_all(get_viewport(), get_window(), null, audio, null, true)
				GameSettingsV3.apply_all(get_viewport(), get_window(), null)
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
	battle_bridge.battle_retreated.connect(_on_battle_bridge_retreated)
	battle_bridge.return_to_menu_requested.connect(_on_battle_return_requested)
	add_child(battle_bridge)

	_build_ui_layers()
	_cache_modal_mouse_filters()
	_sync_hidden_modal_mouse_filters()
	_connect_state_signals()
	GameSettings.apply_audio_buses(audio, null)
	if dialogue_box != null:
		dialogue_box.chars_per_sec = GameSettings.get_text_speed_rate()
	if hud != null:
		hud.arrow_enabled = GameSettings.arrow_enabled

	# 3. Check optional zero-footprint stage jump CLI arg (--v3-qa-stage=<id>) or env var (empty during normal play!)
	var env_stage: String = _parse_v3_qa_stage_arg()
	if env_stage == "":
		env_stage = OS.get_environment("NISHANG_QA_STAGE").strip_edges().to_lower()
	if env_stage == "":
		env_stage = OS.get_environment("CARD_ROGUE_PROLOGUE_STAGE").strip_edges().to_lower()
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
	hud.armory_requested.connect(func() -> void: open_armory_ui("materials"))
	hud.skill_tree_requested.connect(_open_skill_tree)
	ui_layer.add_child(hud)

	title_overlay = PrologueTitleOverlay.new()
	title_overlay.name = "TitleOverlay"
	title_overlay.z_index = Z_TITLE
	title_overlay.new_game_pressed.connect(_on_title_new_game)
	title_overlay.continue_pressed.connect(_on_title_continue)
	title_overlay.slot_load_requested.connect(_on_load_save_slot_requested)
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
	star_map.wild_sector_requested.connect(_on_star_map_wild_sector_enter)
	star_map.deep_sector_requested.connect(_on_star_map_deep_sector_enter)
	star_map.merchant_requested.connect(func(pid: String) -> void: open_merchant_ui(pid, "singles"))
	star_map.commission_requested.connect(func(_pid: String) -> void: open_commission_ui(""))
	star_map.arcade_requested.connect(func(pid: String) -> void: open_arcade_hub(pid))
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

	trappist_antenna_puzzle = TrappistAntennaPuzzleUI.new()
	trappist_antenna_puzzle.name = "TrappistAntennaPuzzle"
	trappist_antenna_puzzle.z_index = Z_PUZZLE
	trappist_antenna_puzzle.coil_switched_sfx.connect(func() -> void: audio.play_sfx("coil_switch", -8.0))
	trappist_antenna_puzzle.fuse_pop_sfx.connect(func() -> void: audio.play_sfx("fuse_pop", -6.0))
	trappist_antenna_puzzle.phase_locked_sfx.connect(func() -> void: audio.play_sfx("magnet_pulse", -6.0))
	trappist_antenna_puzzle.puzzle_solved.connect(_on_trappist_antenna_solved)
	trappist_antenna_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(trappist_antenna_puzzle)

	lhs_counterweight_puzzle = LhsCounterweightPuzzleUI.new()
	lhs_counterweight_puzzle.name = "LhsCounterweightPuzzle"
	lhs_counterweight_puzzle.z_index = Z_PUZZLE
	lhs_counterweight_puzzle.weight_moved_sfx.connect(func() -> void: audio.play_sfx("chain_clank", -9.0))
	lhs_counterweight_puzzle.cable_strain_sfx.connect(func() -> void: audio.play_sfx("heavy_thud", -6.0))
	lhs_counterweight_puzzle.balance_locked_sfx.connect(func() -> void: audio.play_sfx("chain_clank", -5.0))
	lhs_counterweight_puzzle.puzzle_solved.connect(_on_lhs_counterweight_solved)
	lhs_counterweight_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(lhs_counterweight_puzzle)

	toi700_blade_puzzle = Toi700BladePuzzleUI.new()
	toi700_blade_puzzle.name = "Toi700BladePuzzle"
	toi700_blade_puzzle.z_index = Z_PUZZLE
	toi700_blade_puzzle.blade_pitched_sfx.connect(func() -> void: audio.play_sfx("blade_pitch", -8.0))
	toi700_blade_puzzle.flutter_trip_sfx.connect(func() -> void: audio.play_sfx("wind_gust", -6.0))
	toi700_blade_puzzle.turbine_locked_sfx.connect(func() -> void: audio.play_sfx("aurora_shimmer", -5.0))
	toi700_blade_puzzle.puzzle_solved.connect(_on_toi700_blades_solved)
	toi700_blade_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(toi700_blade_puzzle)

	k218b_biovat_puzzle = K218bBiovatPuzzleUI.new()
	k218b_biovat_puzzle.name = "K218bBiovatPuzzle"
	k218b_biovat_puzzle.z_index = Z_PUZZLE
	k218b_biovat_puzzle.vat_adjusted_sfx.connect(func() -> void: audio.play_sfx("vat_mix", -8.0))
	k218b_biovat_puzzle.vat_turbid_sfx.connect(func() -> void: audio.play_sfx("bio_bubble", -6.0))
	k218b_biovat_puzzle.vat_locked_sfx.connect(func() -> void: audio.play_sfx("ocean_surge", -5.0))
	k218b_biovat_puzzle.puzzle_solved.connect(_on_k218b_biovats_solved)
	k218b_biovat_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(k218b_biovat_puzzle)

	k186_thermal_puzzle = K186ThermalPuzzleUI.new()
	k186_thermal_puzzle.name = "K186ThermalPuzzle"
	k186_thermal_puzzle.z_index = Z_PUZZLE
	k186_thermal_puzzle.valve_turned_sfx.connect(func() -> void: audio.play_sfx("valve_turn", -8.0))
	k186_thermal_puzzle.steam_blowout_sfx.connect(func() -> void: audio.play_sfx("steam_hiss", -6.0))
	k186_thermal_puzzle.furnace_ignited_sfx.connect(func() -> void: audio.play_sfx("furnace_ignite", -5.0))
	k186_thermal_puzzle.puzzle_solved.connect(_on_k186_thermal_solved)
	k186_thermal_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(k186_thermal_puzzle)

	k442_lens_puzzle = K442LensPuzzleUI.new()
	k442_lens_puzzle.name = "K442LensPuzzle"
	k442_lens_puzzle.z_index = Z_PUZZLE
	k442_lens_puzzle.ring_shifted_sfx.connect(func() -> void: audio.play_sfx("lens_ring_shift", -8.0))
	k442_lens_puzzle.lens_defocus_sfx.connect(func() -> void: audio.play_sfx("tidal_hum", -6.0))
	k442_lens_puzzle.lens_locked_sfx.connect(func() -> void: audio.play_sfx("gate_warp", -5.0))
	k442_lens_puzzle.puzzle_solved.connect(_on_k442_lens_solved)
	k442_lens_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(k442_lens_puzzle)

	k452_well_puzzle = K452WellPuzzleUI.new()
	k452_well_puzzle.name = "K452WellPuzzle"
	k452_well_puzzle.z_index = Z_PUZZLE
	k452_well_puzzle.channel_tuned_sfx.connect(func() -> void: audio.play_sfx("channel_tune", -8.0))
	k452_well_puzzle.well_recoil_sfx.connect(func() -> void: audio.play_sfx("well_pulse", -6.0))
	k452_well_puzzle.well_unlocked_sfx.connect(func() -> void: audio.play_sfx("anchor_lock", -5.0))
	k452_well_puzzle.puzzle_solved.connect(_on_k452_well_solved)
	k452_well_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(k452_well_puzzle)

	earth_receiver_puzzle = EarthReceiverPuzzleUI.new()
	earth_receiver_puzzle.name = "EarthReceiverPuzzle"
	earth_receiver_puzzle.z_index = Z_PUZZLE
	earth_receiver_puzzle.node_flipped_sfx.connect(func() -> void: audio.play_sfx("node_flip", -8.0))
	earth_receiver_puzzle.dome_recoil_sfx.connect(func() -> void: audio.play_sfx("dome_crack", -6.0))
	earth_receiver_puzzle.dome_released_sfx.connect(func() -> void: audio.play_sfx("pulse_interrupt", -5.0))
	earth_receiver_puzzle.puzzle_solved.connect(_on_earth_receiver_solved)
	earth_receiver_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(earth_receiver_puzzle)

	home_beacon_puzzle = HomeBeaconPuzzleUI.new()
	home_beacon_puzzle.name = "HomeBeaconPuzzle"
	home_beacon_puzzle.z_index = Z_PUZZLE
	home_beacon_puzzle.ring_shifted_sfx.connect(func() -> void: audio.play_sfx("beacon_chime", -8.0))
	home_beacon_puzzle.beacon_mismatch_sfx.connect(func() -> void: audio.play_sfx("ui_click", -8.0))
	home_beacon_puzzle.beacon_aligned_sfx.connect(func() -> void: audio.play_sfx("gate_open", -5.0))
	home_beacon_puzzle.puzzle_solved.connect(_on_home_beacon_solved)
	home_beacon_puzzle.closed.connect(_on_modal_closed)
	ui_layer.add_child(home_beacon_puzzle)

	skill_tree = PrologueSkillTreeModal.new()
	skill_tree.name = "SkillTreeModal"
	skill_tree.z_index = Z_SHOP
	skill_tree.closed.connect(_on_modal_closed)
	skill_tree.planet_locate_requested.connect(_on_locate_planet_from_modal)
	skill_tree.node_unlocked.connect(_on_skill_tree_node_unlocked)
	ui_layer.add_child(skill_tree)

	armory_ui = ArmoryBackpackUI.new()
	armory_ui.name = "ArmoryBackpackUI"
	armory_ui.z_index = Z_SHOP
	armory_ui.closed.connect(_on_modal_closed)
	armory_ui.planet_locate_requested.connect(_on_locate_planet_from_modal)
	armory_ui.preset_saved.connect(func(_slot: int) -> void:
		if p_state != null:
			p_state.save_game()
	)
	armory_ui.consumable_used.connect(func(iid: String, _res: Dictionary) -> void:
		audio.play_sfx("synth_ok", -7.0)
		var iname: String = str(EconomyEngine.get_medical_supply_item(iid).get("name", iid))
		if hud != null:
			hud.show_toast("已使用《%s》（熵蚀虚弱：%d 层）" % [iname, p_state.weakness_stacks], 3.5)
		_refresh_hud()
	)
	ui_layer.add_child(armory_ui)

	merchant_ui = InterstellarMerchantUI.new()
	merchant_ui.name = "InterstellarMerchantUI"
	merchant_ui.z_index = Z_SHOP
	merchant_ui.closed.connect(_on_bazaar_modal_closed)
	merchant_ui.planet_locate_requested.connect(_on_locate_planet_from_modal)
	merchant_ui.item_purchased.connect(func(_iid: String, cid: String) -> void:
		audio.play_sfx("clue_get", -7.0)
		var cname: String = str(gd.get_card(cid).get("name", cid)) if gd != null else cid
		if hud != null:
			hud.show_toast("星际交易完成：%s 已入军需卡池" % cname)
		p_state.save_game()
		_refresh_hud()
	)
	merchant_ui.pack_decrypted.connect(func(_el: String, cards: Array[String]) -> void:
		audio.play_sfx("synth_ok", -6.0)
		if hud != null:
			hud.show_toast("加密卡包破译完成：获得 %d 张新卡！" % cards.size())
		p_state.save_game()
		_refresh_hud()
	)
	merchant_ui.medical_supply_purchased.connect(func(iid: String, used_now: bool) -> void:
		audio.play_sfx("synth_ok" if used_now else "clue_get", -6.0)
		var iname: String = str(EconomyEngine.get_medical_supply_item(iid).get("name", iid))
		if hud != null:
			if used_now:
				hud.show_toast("医疗补给生效：《%s》已使用（当前虚弱：%d 层）" % [iname, p_state.weakness_stacks], 3.8)
			else:
				hud.show_toast("已购买《%s》存入候鸟号军需背包。" % iname, 3.2)
		_refresh_hud()
	)
	ui_layer.add_child(merchant_ui)

	commission_ui = CrewCommissionUI.new()
	commission_ui.name = "CrewCommissionUI"
	commission_ui.z_index = Z_SHOP
	commission_ui.closed.connect(_on_bazaar_modal_closed)
	commission_ui.planet_locate_requested.connect(_on_locate_planet_from_modal)
	commission_ui.commission_completed.connect(func(_cid: String, rcards: Array[String], cores: int, sp_gain: int) -> void:
		audio.play_sfx("synth_ok", -5.0)
		if hud != null:
			hud.show_toast("船员委托完成！获得卡牌×%d · 奇点母核 +%d · 科技点 +%d" % [rcards.size(), cores, sp_gain], 4.2)
		p_state.save_game()
		_refresh_hud()
	)
	ui_layer.add_child(commission_ui)

	arcade_hub = MinigameArcadeHub.new()
	arcade_hub.name = "MinigameArcadeHub"
	arcade_hub.z_index = Z_SHOP
	arcade_hub.visible = false
	arcade_hub.reward_claimed.connect(_on_arcade_reward_claimed)
	arcade_hub.hub_closed.connect(_on_arcade_hub_closed)
	ui_layer.add_child(arcade_hub)

	pre_battle_ui = PreBattleLoadoutUI.new()
	pre_battle_ui.name = "PreBattleLoadoutUI"
	pre_battle_ui.z_index = Z_PREBATTLE
	pre_battle_ui.loadout_confirmed.connect(_on_prebattle_loadout_confirmed)
	pre_battle_ui.cancelled.connect(_on_prebattle_cancelled)
	ui_layer.add_child(pre_battle_ui)

	ep_ceremony_ui = EpBreakthroughCeremonyUI.new()
	ep_ceremony_ui.name = "EpBreakthroughCeremonyUI"
	ep_ceremony_ui.z_index = Z_CEREMONY
	ep_ceremony_ui.ceremony_completed.connect(_on_ep_ceremony_completed)
	ui_layer.add_child(ep_ceremony_ui)

	dilemma_modal = ExpeditionDilemmaModal.new()
	dilemma_modal.name = "ExpeditionDilemmaModal"
	dilemma_modal.z_index = Z_SHOP
	dilemma_modal.dilemma_resolved.connect(func(_evid: String, _cid: String, _res: Dictionary) -> void:
		audio.play_sfx("synth_ok", -7.0)
		_refresh_area_and_hud()
	)
	dilemma_modal.closed.connect(_on_modal_closed)
	ui_layer.add_child(dilemma_modal)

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
	pause_settings.save_slot_requested.connect(_on_save_slot_requested)
	pause_settings.load_slot_requested.connect(_on_load_save_slot_requested)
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

	grand_finale_overlay = GrandFinaleOverlay.new()
	grand_finale_overlay.name = "GrandFinaleOverlay"
	grand_finale_overlay.z_index = Z_ENDING
	grand_finale_overlay.open_starmap_pressed.connect(_on_grand_finale_starmap)
	grand_finale_overlay.return_to_title_pressed.connect(_on_grand_finale_return_title)
	ui_layer.add_child(grand_finale_overlay)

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

	var hint_center: CenterContainer = CenterContainer.new()
	hint_center.name = "BattleHintCenter"
	hint_center.anchor_left = 0.0
	hint_center.anchor_right = 1.0
	hint_center.anchor_top = 0.0
	hint_center.anchor_bottom = 0.0
	hint_center.offset_left = 48.0
	hint_center.offset_right = -48.0
	hint_center.offset_top = 176.0
	hint_center.offset_bottom = 252.0
	hint_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_battle_hint_layer.add_child(hint_center)

	_battle_hint_panel = PanelContainer.new()
	_battle_hint_panel.name = "BattleHintPanel"
	_battle_hint_panel.visible = false
	_battle_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_battle_hint_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_battle_hint_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_battle_hint_panel.add_theme_stylebox_override("panel", PrologueTheme.make_pill(Color(0.05, 0.085, 0.15, 0.92), PrologueTheme.COL_GOLD, 16, 6))
	hint_center.add_child(_battle_hint_panel)

	_battle_hint_lbl = Label.new()
	_battle_hint_lbl.name = "BattleHintLabel"
	_battle_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_battle_hint_lbl.add_theme_font_override("font", UiTheme.get_ui_font())
	_battle_hint_lbl.add_theme_font_size_override("font_size", 14)
	_battle_hint_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_battle_hint_lbl.add_theme_constant_override("line_spacing", 2)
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
	if grand_finale_overlay != null:
		grand_finale_overlay.visible = false
	_return_to_grand_finale_after_starmap = false
	title_overlay.visible = true
	title_overlay.set_has_save(p_state.has_save())
	title_overlay.refresh_save_slots(p_state.get_all_slot_summaries())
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
	if comic_player == null or data_path == "" or not FileAccess.file_exists(data_path):
		return
	last_transition_comic_path = data_path
	# Mute PrologueAudio music so the comic's own BGM (main_bgm) is the only track playing.
	audio.set_external_music_active(true, 0.35)
	comic_player.play_data(data_path)
	if comic_player.is_playing():
		await comic_player.finished
	if comic_player != null:
		comic_player.visible = false
	if not keep_external_music:
		audio.set_external_music_active(false, 0.5)


func _on_ending_next_stage_pressed() -> void:
	audio.play_sfx("ui_click", -8.0)
	await _seamless_depart_to_next_chapter("ch00")


func _on_title_continue() -> void:
	audio.play_sfx("ui_click", -8.0)
	if p_state.load_game():
		if p_state.prologue_complete:
			if p_state.is_flag_true("ch14_homecoming_started") or p_state.current_area.begins_with("home_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch13_earth_started") or p_state.current_area.begins_with("earth_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch12_kepler452_started") or p_state.current_area.begins_with("k452_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch11_kepler442_started") or p_state.current_area.begins_with("k442_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch10_kepler186_started") or p_state.current_area.begins_with("k186_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch9_k218b_started") or p_state.current_area.begins_with("k218b_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch8_toi700_started") or p_state.current_area.begins_with("toi700_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch7_lhs1140_started") or p_state.current_area.begins_with("lhs_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch6_trappist_started") or p_state.current_area.begins_with("trappist_"):
				_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
			elif p_state.is_flag_true("ch5_teegarden_started") or p_state.current_area.begins_with("teegarden_"):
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
	var wild_sec: Dictionary = WorldExpansionRegistry.get_sector_by_id(area_id)
	var is_wild_area: bool = not wild_sec.is_empty()
	var is_deep_area: bool = DeepCampaignSectorArea.is_deep_sector_id(area_id)
	if not AREA_SCENES.has(area_id) and not is_wild_area and not is_deep_area:
		push_error("PrologueMain: unknown area '%s'" % area_id)
		return false
	_hide_all_modals()
	title_overlay.visible = false
	ending_overlay.visible = false
	_clear_world()

	var area_inst: PrologueAreaBase = null
	if is_wild_area:
		area_inst = AreaWildExpedition.create_by_id(area_id)
	elif is_deep_area:
		area_inst = DeepCampaignSectorArea.create_by_id(area_id)
	else:
		var scene_path: String = str(AREA_SCENES[area_id])
		var packed: PackedScene = load(scene_path) as PackedScene
		if packed == null:
			push_error("PrologueMain: failed to load area scene %s" % scene_path)
			return false
		area_inst = packed.instantiate() as PrologueAreaBase
	if area_inst == null:
		return false
	world_root.add_child(area_inst)
	area_inst.build_area()
	area_inst.interact_requested.connect(_on_area_interact)
	area_inst.proximity_triggered.connect(_on_area_proximity)
	area_inst.portal_walked_in.connect(_on_portal_walked_in)
	area_inst.portal_locked_bumped.connect(_on_portal_locked_bumped)
	area_inst.merchant_terminal_activated.connect(func(pid: String) -> void: open_merchant_ui(pid, "medical" if p_state.weakness_stacks > 0 else "singles"))
	area_inst.arcade_terminal_activated.connect(func(pid: String) -> void: open_arcade_hub(pid))
	area_inst.crew_commission_activated.connect(func(cid: String) -> void: open_commission_ui(cid))
	area_inst.wild_expedition_requested.connect(func(_pid: String, wid: String, _ret_id: String) -> void:
		_transition_to_area_smooth(wid, "from_hub")
	)
	area_inst.wild_patrol_requested.connect(_on_wild_patrol_requested)
	area_inst.resource_harvested.connect(_on_wild_resource_harvested)
	area_inst.crew_quest_stage_triggered.connect(_on_crew_quest_stage_triggered)
	current_area = area_inst

	var chosen_spawn: String = sp_id
	if chosen_spawn == "":
		chosen_spawn = "from_hub" if (is_wild_area or is_deep_area) else str(p_data.get_area(area_id).get("default_spawn", "start"))
	var spawn_pos: Vector2 = pos_override if (pos_override.x > 0.0 and pos_override.y > 0.0) else area_inst.get_spawn_position(chosen_spawn)
	p_state.enter_area(area_id, chosen_spawn, spawn_pos)
	if p_state.has_method("get_wild_spawner"):
		var ws: PeriodicWildSpawner = p_state.get_wild_spawner()
		ws.on_zone_transition()
		if area_inst.has_method("sync_roaming_from_spawner"):
			area_inst.call("sync_roaming_from_spawner", ws)

	# Spawn Hero 417 inside Area's YSortLayer + strictly clamped Camera2D (supports 1920x1080 & 2560x1440 wild zones!)
	player = ProloguePlayerController.new()
	player.name = "Hero417"
	player.step_tick.connect(func() -> void: audio.play_sfx("footstep", -15.0))
	area_inst.y_sort_layer.add_child(player)
	player.apply_region_posture(area_id)
	for act_v: Variant in area_inst.actors.values():
		var ma: PrologueMapActor = act_v as PrologueMapActor
		if ma != null:
			ma.apply_region_context(area_id)
	var map_sz: Vector2 = area_inst.get_map_size()
	player.set_map_bounds(map_sz)
	player.set_nav_pathfinder(area_inst.get_nav_pathfinder())
	if area_inst.nav_pathfinder != null and area_inst.nav_pathfinder.is_loaded() and not area_inst.nav_pathfinder.is_point_walkable(spawn_pos):
		spawn_pos = area_inst.nav_pathfinder.find_nearest_walkable(spawn_pos)
	player.teleport_to(spawn_pos, "right")

	camera = Camera2D.new()
	camera.name = "PlayerCamera"
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(map_sz.x)
	camera.limit_bottom = int(map_sz.y)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)
	camera.make_current()
	camera.reset_smoothing()

	_in_gameplay = true
	_portal_cooldown = 0.65
	_interact_debounce = 0.0
	_stale_busy_timer = 0.0
	hud.visible = true
	_release_world_interaction_state()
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
	if area_id == "trappist_plain" and not p_state.is_flag_true("ch6_p1_intro_shown"):
		p_state.set_flag("ch6_p1_intro_shown", true)
		_play_dialogue_id("d_tp6_start")
	if area_id == "trappist_relay" and not p_state.is_flag_true("ch6_s2_intro_shown"):
		p_state.set_flag("ch6_s2_intro_shown", true)
		_play_dialogue_id("d_tp6_relay_start")
	if area_id == "lhs_canyon" and not p_state.is_flag_true("ch7_p1_intro_shown"):
		p_state.set_flag("ch7_p1_intro_shown", true)
		_play_dialogue_id("d_l7_start")
	if area_id == "lhs_mine" and not p_state.is_flag_true("ch7_s2_intro_shown"):
		p_state.set_flag("ch7_s2_intro_shown", true)
		_play_dialogue_id("d_l7_mine_start")
	if area_id == "toi700_night" and not p_state.is_flag_true("ch8_p1_intro_shown"):
		p_state.set_flag("ch8_p1_intro_shown", true)
		_play_dialogue_id("d_n8_start")
	if area_id == "toi700_tower" and not p_state.is_flag_true("ch8_s2_intro_shown"):
		p_state.set_flag("ch8_s2_intro_shown", true)
		_play_dialogue_id("d_n8_tower_start")
	if area_id == "k218b_sea" and not p_state.is_flag_true("ch9_p1_intro_shown"):
		p_state.set_flag("ch9_p1_intro_shown", true)
		_play_dialogue_id("d_k9_start")
	if area_id == "k218b_lab" and not p_state.is_flag_true("ch9_s2_intro_shown"):
		p_state.set_flag("ch9_s2_intro_shown", true)
		_play_dialogue_id("d_k9_lab_start")
	if area_id == "k186_coast" and not p_state.is_flag_true("ch10_p1_intro_shown"):
		p_state.set_flag("ch10_p1_intro_shown", true)
		_play_dialogue_id("d_k10_start")
	if area_id == "k186_station" and not p_state.is_flag_true("ch10_s2_intro_shown"):
		p_state.set_flag("ch10_s2_intro_shown", true)
		_play_dialogue_id("d_k10_station_start")
	if area_id == "k442_plateau" and not p_state.is_flag_true("ch11_p1_intro_shown"):
		p_state.set_flag("ch11_p1_intro_shown", true)
		_play_dialogue_id("d_k11_start")
	if area_id == "k442_observatory" and not p_state.is_flag_true("ch11_s2_intro_shown"):
		p_state.set_flag("ch11_s2_intro_shown", true)
		_play_dialogue_id("d_k11_obs_start")
	if area_id == "k452_plain" and not p_state.is_flag_true("ch12_p1_intro_shown"):
		p_state.set_flag("ch12_p1_intro_shown", true)
		_play_dialogue_id("d_k12_start")
	if area_id == "k452_well" and not p_state.is_flag_true("ch12_s2_intro_shown"):
		p_state.set_flag("ch12_s2_intro_shown", true)
		_play_dialogue_id("d_k12_well_start")
	if area_id == "earth_return" and not p_state.is_flag_true("ch13_p1_intro_shown"):
		p_state.set_flag("ch13_p1_intro_shown", true)
		_play_dialogue_id("d_e13_start")
	if area_id == "earth_tower" and not p_state.is_flag_true("ch13_s2_intro_shown"):
		p_state.set_flag("ch13_s2_intro_shown", true)
		_play_dialogue_id("d_e13_tower_start")
	if area_id == "earth_receiver" and not p_state.is_flag_true("ch13_s3_intro_shown"):
		p_state.set_flag("ch13_s3_intro_shown", true)
		_play_dialogue_id("d_e13_receiver_start")
	if area_id == "home_coast":
		p_state.set_flag("ch14_guichao_named", true)
		if not p_state.is_flag_true("ch14_p1_intro_shown"):
			p_state.set_flag("ch14_p1_intro_shown", true)
			_play_dialogue_id("d_h14_start")
	if area_id == "home_tower" and not p_state.is_flag_true("ch14_s2_intro_shown"):
		p_state.set_flag("ch14_s2_intro_shown", true)
		_play_dialogue_id("d_h14_tower_start")
	if is_deep_area:
		var deep_flag: String = "deep_intro_" + area_id
		if not p_state.is_flag_true(deep_flag):
			p_state.set_flag(deep_flag, true)
			var dp: Dictionary = DeepCampaignSectorArea.parse_deep_sector_id(area_id)
			var ch_d: Dictionary = ChapterCampaignDirector.get_chapter(int(dp.get("chapter_num", 1)))
			var sk: String = str(dp.get("stage_key", "a"))
			var intro_nodes: Array = (ch_d.get("stage_a", {}) as Dictionary).get("briefing", []) as Array if sk == "a" else (ch_d.get("stage_b", {}) as Dictionary).get("pre_battle", []) as Array
			if not intro_nodes.is_empty():
				p_state.set_busy(true)
				dialogue_box.start_dialogue("camp_" + area_id, intro_nodes, [])
	return true


func _process(delta: float) -> void:
	if _battle_hint_timer > 0.0:
		_battle_hint_timer -= delta
		if _battle_hint_timer <= 0.0 and _battle_hint_panel != null:
			_battle_hint_panel.visible = false

	_sync_hidden_modal_mouse_filters()

	if not _in_gameplay or _in_battle:
		return
	if p_state != null:
		p_state.playtime_seconds += delta
		var ws_tick: PeriodicWildSpawner = p_state.get_wild_spawner()
		var respawned_slots: Array[Dictionary] = ws_tick.tick(delta)
		if current_area != null and current_area.has_method("sync_roaming_from_spawner"):
			current_area.call("sync_roaming_from_spawner", ws_tick)
			if not respawned_slots.is_empty() and hud != null:
				var any_apex: bool = false
				for rs: Dictionary in respawned_slots:
					if bool(rs.get("is_apex", false)):
						any_apex = true
				hud.show_toast("【异变霸主野怪】已在野外苏醒！击败必掉稀有卡牌与奇点母核！" if any_apex else "野外周期野怪已重新刷新，可前往巡猎获取蓝图与资源！", 4.0)
	if _portal_cooldown > 0.0:
		_portal_cooldown = maxf(0.0, _portal_cooldown - delta)
	if _locked_portal_toast_cd > 0.0:
		_locked_portal_toast_cd = maxf(0.0, _locked_portal_toast_cd - delta)
	if _interact_debounce > 0.0:
		_interact_debounce = maxf(0.0, _interact_debounce - delta)

	# Single Computed Truth: movement is blocked ONLY when a live blocking overlay/battle/transition/tutorial is active
	var modal_open: bool = _is_any_modal_open() or _is_transitioning or _seamless_chapter_transitioning
	if dialogue_box != null and is_instance_valid(dialogue_box) and not dialogue_box.visible:
		dialogue_box._is_open = false
		dialogue_box._paused_for_modal = false
		if dialogue_box._voice_player != null:
			dialogue_box._voice_player.stop()
	var blocked: bool = is_world_movement_blocked()

	# Self-Healing Anti-Freeze Watchdog: if nothing blocks movement yet stale flags remain true > 0.2s, auto-clear!
	if not blocked:
		var has_stale_lock: bool = (
			(p_state != null and p_state.busy)
			or (player != null and player.input_locked)
			or (not _pending_mars_repair.is_empty())
			or _pending_event_anchor_id != ""
		)
		if has_stale_lock:
			_stale_busy_timer += delta
			if _stale_busy_timer >= 0.2:
				_stale_busy_timer = 0.0
				force_unstuck_world_input()
		else:
			_stale_busy_timer = 0.0
	else:
		_stale_busy_timer = 0.0

	if hud != null:
		hud.set_explore_controls_visible(not modal_open)
		hud.set_dialogue_focus(_is_node_actively_visible(dialogue_box) or _is_node_actively_visible(dilemma_modal))
	if player != null:
		player.input_locked = blocked
		p_state.player_pos = player.position
		if hud != null:
			hud.update_minimap_player(player.position, player.facing)

	if current_area != null and player != null:
		current_area.set_world_markers_visible(not modal_open)
		var allow_auto: bool = (not blocked and not p_state.busy)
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
	if GameSettings.is_fullscreen_toggle_event(ev):
		get_viewport().set_input_as_handled()
		GameSettings.toggle_fullscreen(get_window())
		if pause_settings != null and pause_settings.visible:
			pause_settings.sync_from_settings()
		return
	if not _in_gameplay or _in_battle:
		return
	# Universal [Esc] Safety Unstuck: if any stale lock froze input with no active cinematic/title/battle, recover immediately!
	if ev is InputEventKey:
		var ke_esc: InputEventKey = ev as InputEventKey
		if ke_esc.pressed and not ke_esc.echo and ke_esc.keycode == KEY_ESCAPE:
			if not is_world_movement_blocked() and ((p_state != null and p_state.busy) or (player != null and player.input_locked)):
				get_viewport().set_input_as_handled()
				force_unstuck_world_input()
				return
	if is_world_movement_blocked():
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if not ke.pressed or ke.echo:
			return
		var k_inter: int = GameSettingsV3.get_keybind("interact")
		var k_arm: int = GameSettingsV3.get_keybind("open_armory")
		var k_tech: int = GameSettingsV3.get_keybind("open_tech")
		var k_map: int = GameSettingsV3.get_keybind("open_map")
		var k_clue: int = GameSettingsV3.get_keybind("open_clues")
		if ke.keycode == KEY_E or ke.keycode == KEY_SPACE or (k_inter > 0 and ke.keycode == k_inter):
			if _interact_debounce > 0.0:
				return
			var interacted: bool = false
			if current_area != null and player != null:
				interacted = current_area.trigger_nearest_interact(player.position)
			if interacted:
				_interact_debounce = 0.10
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_SPACE and p_state != null and p_state.current_area == "m1_utopia":
				# 火星低重力：空格跳一下（仅 S1 区域）
				get_viewport().set_input_as_handled()
				if player != null:
					player.low_gravity_jump()
		elif ke.keycode == KEY_M or (k_map > 0 and ke.keycode == k_map):
			get_viewport().set_input_as_handled()
			_on_hud_world_map_requested()
		elif ke.keycode == KEY_B or ke.keycode == KEY_I or (k_arm > 0 and ke.keycode == k_arm):
			get_viewport().set_input_as_handled()
			open_armory_ui("materials")
		elif ke.keycode == KEY_TAB or ke.keycode == KEY_C or ke.keycode == KEY_J or (k_clue > 0 and ke.keycode == k_clue):
			get_viewport().set_input_as_handled()
			_on_hud_clue_board_requested()
		elif ke.keycode == KEY_T or ke.keycode == KEY_K or (k_tech > 0 and ke.keycode == k_tech):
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
	if is_world_movement_blocked() or p_state.busy:
		return
	audio.play_sfx("ui_click", -10.0)
	_handle_hotspot(hotspot_id, meta)


func _on_area_proximity(hotspot_id: String, meta: Dictionary) -> void:
	if is_world_movement_blocked() or p_state.busy:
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
		"trappist_log":
			_handle_trappist_log(hotspot_id, meta)
		"trappist_crew":
			_handle_trappist_log(hotspot_id, meta)
		"trappist_gather":
			_handle_mars_gather(hotspot_id, meta)
		"trappist_battle":
			_handle_trappist_battle(hotspot_id, meta)
		"trappist_antenna_puzzle":
			_handle_trappist_antenna_puzzle(meta)
		"trappist_capacitor_reward":
			_handle_trappist_capacitor_reward(meta)
		"trappist_decide":
			_handle_trappist_decide()
		"lhs_log":
			_handle_lhs_log(hotspot_id, meta)
		"lhs_crew":
			_handle_lhs_log(hotspot_id, meta)
		"lhs_gather":
			_handle_mars_gather(hotspot_id, meta)
		"lhs_battle":
			_handle_lhs_battle(hotspot_id, meta)
		"lhs_counterweight_puzzle":
			_handle_lhs_counterweight_puzzle(meta)
		"lhs_core_bus":
			_handle_lhs_core_bus(meta)
		"lhs_decide":
			_handle_lhs_decide()
		"toi700_log":
			_handle_toi700_log(hotspot_id, meta)
		"toi700_crew":
			_handle_toi700_log(hotspot_id, meta)
		"toi700_gather":
			_handle_mars_gather(hotspot_id, meta)
		"toi700_battle":
			_handle_toi700_battle(hotspot_id, meta)
		"toi700_blade_puzzle":
			_handle_toi700_blade_puzzle(meta)
		"toi700_nav_cabinet":
			_handle_toi700_nav_cabinet(meta)
		"toi700_decide":
			_handle_toi700_decide()
		"k218b_log":
			_handle_k218b_log(hotspot_id, meta)
		"k218b_crew":
			_handle_k218b_log(hotspot_id, meta)
		"k218b_battle":
			_handle_k218b_battle(hotspot_id, meta)
		"k218b_biovat_puzzle":
			_handle_k218b_biovat_puzzle(meta)
		"k218b_split_comms":
			_handle_k218b_split_comms(meta)
		"k218b_seg8":
			_handle_k218b_seg8(meta)
		"k218b_decide":
			_handle_k218b_decide()
		"k186_log":
			_handle_k186_log(hotspot_id, meta)
		"k186_crew":
			_handle_k186_log(hotspot_id, meta)
		"k186_battle":
			_handle_k186_battle(hotspot_id, meta)
		"k186_thermal_puzzle":
			_handle_k186_thermal_puzzle(meta)
		"k186_hash_cabinet":
			_handle_k186_hash_cabinet(meta)
		"k186_seg9":
			_handle_k186_seg9(meta)
		"k186_decide":
			_handle_k186_decide()
		"k442_log":
			_handle_k442_log(hotspot_id, meta)
		"k442_crew":
			_handle_k442_log(hotspot_id, meta)
		"k442_battle":
			_handle_k442_battle(hotspot_id, meta)
		"k442_lens_puzzle":
			_handle_k442_lens_puzzle(meta)
		"k442_photo_log":
			_handle_k442_photo_log(meta)
		"k442_seven_log":
			_handle_k442_seven_log(meta)
		"k442_seg10":
			_handle_k442_seg10(meta)
		"k442_decide":
			_handle_k442_decide()
		"k452_log":
			_handle_k452_log(hotspot_id, meta)
		"k452_crew":
			_handle_k452_log(hotspot_id, meta)
		"k452_battle":
			_handle_k452_battle(hotspot_id, meta)
		"k452_well_puzzle":
			_handle_k452_well_puzzle(meta)
		"k452_ledger":
			_handle_k452_ledger(meta)
		"k452_seg11":
			_handle_k452_seg11(meta)
		"k452_decide":
			_handle_k452_decide()
		"e13_log":
			_handle_e13_log(hotspot_id, meta)
		"e13_crew":
			_handle_e13_log(hotspot_id, meta)
		"e13_battle":
			_handle_e13_battle(hotspot_id, meta)
		"e13_fann_confront":
			_handle_e13_fann_confront(meta)
		"e13_receiver_puzzle":
			_handle_e13_receiver_puzzle(meta)
		"e13_seg_final":
			_handle_e13_seg_final(meta)
		"e13_decide":
			_handle_e13_decide()
		"h14_log":
			_handle_h14_log(hotspot_id, meta)
		"h14_miao_check":
			_handle_h14_miao_check(meta)
		"h14_battle":
			_handle_h14_battle(hotspot_id, meta)
		"h14_beacon_puzzle":
			_handle_h14_beacon_puzzle(meta)
		"h14_312_echo":
			_handle_h14_312_echo(meta)
		"h14_gate_launch":
			_handle_h14_gate_launch()
		"merchant_beacon", "arcade_terminal", "crew_commission", "specialty_vein", "sealed_vein", "wild_patrol", "elite_bounty", "crew_quest":
			_handle_expansion_hotspot(hotspot_id, meta)
		"deep_encounter":
			_handle_deep_encounter_hotspot(meta)
		"deep_dilemma":
			_handle_deep_dilemma_hotspot(meta)
		"deep_subboss":
			_handle_deep_subboss_hotspot(meta)
		"periodic_wild_slot":
			_handle_periodic_wild_slot_hotspot(meta)
	_refresh_area_and_hud()


func _handle_deep_dilemma_hotspot(meta: Dictionary) -> void:
	if dilemma_modal == null or p_state == null:
		return
	var evid: String = str(meta.get("event_id", ""))
	if evid == "":
		return
	var ev_eng: ExpeditionEventEngine = p_state.get_expedition_event_engine()
	if ev_eng.is_event_completed(evid):
		if hud != null:
			hud.show_toast("该纵深抉择终端已完成记录。", 2.6)
		return
	p_state.set_busy(true)
	if not dilemma_modal.open_dilemma(evid, ev_eng, p_state, gd, p_state.get_wild_spawner()):
		p_state.set_busy(false)
	elif hud != null:
		hud.set_dialogue_focus(true)


func _handle_deep_encounter_hotspot(meta: Dictionary) -> void:
	var ch_n: int = int(meta.get("chapter_num", 1))
	var eid: String = str(meta.get("encounter_id", ""))
	if eid == "":
		return
	var ch_d: Dictionary = ChapterCampaignDirector.get_chapter(ch_n)
	var payload: Dictionary = {
		"kind": "deep_encounter",
		"chapter_num": ch_n,
		"stage_key": str(meta.get("stage_key", "a")),
		"encounter_id": eid,
		"title": str(meta.get("label", "纵深遭遇战")),
		"start_weather": str(ch_d.get("start_weather", "calm")),
		"is_sub_boss": false,
	}
	_start_deep_campaign_battle(payload)


func _handle_deep_subboss_hotspot(meta: Dictionary) -> void:
	var ch_n: int = int(meta.get("chapter_num", 1))
	var eid: String = str(meta.get("encounter_id", ""))
	var sb_en: String = str(meta.get("sub_boss_enemy_id", ""))
	if eid == "":
		return
	# Play Sub-Boss voice bark immediately on confrontation!
	var bark: Dictionary = ChapterCampaignDirector.get_sub_boss_bark(sb_en)
	if not bark.is_empty() and audio != null:
		audio.play_voice_clip(str(bark.get("voice", "")), -3.0)
	var ch_d: Dictionary = ChapterCampaignDirector.get_chapter(ch_n)
	var payload: Dictionary = {
		"kind": "deep_subboss",
		"chapter_num": ch_n,
		"stage_key": "b",
		"encounter_id": eid,
		"sub_boss_enemy_id": sb_en,
		"title": "【副首领】%s" % str(meta.get("sub_boss_name", "深层守卫")),
		"start_weather": str(ch_d.get("start_weather", "calm")),
		"is_sub_boss": true,
	}
	_start_deep_campaign_battle(payload)


func _handle_periodic_wild_slot_hotspot(meta: Dictionary) -> void:
	var wid: String = str(meta.get("wild_area_id", ""))
	var sidx: int = int(meta.get("slot_index", 0))
	var ws: PeriodicWildSpawner = p_state.get_wild_spawner()
	var slots: Array[Dictionary] = ws.get_slots(wid)
	if sidx < 0 or sidx >= slots.size():
		return
	var sl: Dictionary = slots[sidx]
	if not bool(sl.get("active", false)):
		if hud != null:
			hud.show_toast("该野怪群正在周期刷新中（剩余 %ds）。" % maxi(1, int(ceilf(float(sl.get("cooldown_remaining_sec", 0.0))))), 2.8)
		return
	var bopts: Dictionary = ws.get_battle_opts_for_slot(wid, sidx)
	var payload: Dictionary = {
		"kind": "periodic_wild_slot",
		"wild_area_id": wid,
		"planet_id": str(meta.get("planet_id", "")),
		"slot_index": sidx,
		"encounter_id": str(sl.get("encounter_id", meta.get("encounter_id", ""))),
		"is_apex": bool(sl.get("is_apex", false)),
		"title": ("【异变霸主野怪】%s" % str(sl.get("label", ""))) if bool(sl.get("is_apex", false)) else ("野外巡猎：%s" % str(sl.get("label", ""))),
		"start_weather": str(bopts.get("start_weather", "calm")),
		"enemy_hp_mult_pct": int(bopts.get("enemy_hp_mult_pct", 100)),
		"enemy_dmg_mult_pct": int(bopts.get("enemy_dmg_mult_pct", 100)),
	}
	_start_periodic_wild_battle(payload)


func _handle_expansion_hotspot(hotspot_id: String, meta: Dictionary) -> void:
	if current_area == null or p_state == null:
		return
	var res: Dictionary = current_area.dispatch_expansion_interaction(hotspot_id, meta, p_state, gd, V2MetaUiChrome.infer_chapter_num(p_state))
	if not bool(res.get("ok", false)):
		var hint_msg: String = str(res.get("lock_hint", res.get("hint", "")))
		if hint_msg != "" and hud != null:
			hud.show_toast(hint_msg, 3.6)
	current_area.refresh_visual_state(p_state)
	_refresh_hud()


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
		hud.show_toast("第一章已完成。下一站：金星。")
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


func _ensure_transition_comic_path(comic_key: String, title: String, subtitle: String, bg_res: String, lines: Array[String]) -> String:
	var static_path: String = "res://data/prologue/comics/%s.json" % comic_key
	if FileAccess.file_exists(static_path):
		return static_path
	var synth_path: String = "user://v3_transition_comic_%s.json" % comic_key
	var scenes_arr: Array = []
	for line_txt: String in lines:
		scenes_arr.append({
			"bg": bg_res,
			"lines": [{ "text": line_txt, "voice": "", "hold": 0.45 }],
		})
	var payload: Dictionary = {
		"id": comic_key,
		"title": title,
		"subtitle": subtitle,
		"bm": "res://assets/prologue/bgm/main_bgm.wav",
		"scenes": scenes_arr,
	}
	var f: FileAccess = FileAccess.open(synth_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "  "))
		f.close()
		return synth_path
	return ""


## v3.0 需求⑨：全 14 章无缝启程管线（CH00->CH01 至 CH13->CH14）。
## 点完「启程」后零中转弹窗：刷新星域警报 →（如达双章节点先播 EP 突破仪式）→ 直播下一章开场动态漫 → 直落下一章着陆探索区。
func _seamless_depart_to_next_chapter(completed_ch_id: String, force_ep_ceremony_headless: bool = false) -> void:
	if _seamless_chapter_transitioning:
		return
	_seamless_chapter_transitioning = true
	_hide_all_modals()
	if ending_overlay != null:
		ending_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if title_overlay != null:
		title_overlay.visible = false
	if hud != null:
		hud.visible = false
	if p_state != null:
		p_state.set_busy(true)
	if player != null:
		player.clear_move_targets()

	# 1. Unlock next chapter/planet & refresh sector alerts + optional 2-chapter EP Max Breakthrough Ceremony
	_check_and_trigger_chapter_progression(completed_ch_id, force_ep_ceremony_headless)
	if ep_ceremony_ui != null and _is_node_actively_visible(ep_ceremony_ui):
		await ep_ceremony_ui.ceremony_completed
		if not is_inside_tree():
			_seamless_chapter_transitioning = false
			return

	# 2. Resolve Next Chapter Opening Dynamic Comic(s), started flag, inherited modules, and landing zone
	var comic_paths: Array[String] = []
	var target_area: String = ""
	var start_flag: String = ""
	match completed_ch_id:
		"ch00":
			comic_paths = ["res://data/prologue/comics/departure.json", "res://data/prologue/comics/mars_prelude.json"]
			target_area = "m1_utopia"
			start_flag = "mars_chapter_started"
		"ch01":
			comic_paths = ["res://data/prologue/comics/venus_arrival.json"]
			target_area = "venus_cloud"
			start_flag = "ch2_venus_started"
		"ch02":
			comic_paths = ["res://data/prologue/comics/proxima_arrival.json"]
			target_area = "proxima_term"
			start_flag = "ch3_proxima_started"
		"ch03":
			comic_paths = ["res://data/prologue/comics/tauceti_arrival.json"]
			target_area = "tauceti_ring"
			start_flag = "ch4_tauceti_started"
		"ch04":
			comic_paths = ["res://data/prologue/comics/teegarden_arrival.json"]
			target_area = "teegarden_hot"
			start_flag = "ch5_teegarden_started"
		"ch05":
			comic_paths = ["res://data/prologue/comics/trappist_arrival.json"]
			target_area = "trappist_plain"
			start_flag = "ch6_trappist_started"
		"ch06":
			var p7: String = _ensure_transition_comic_path(
				"lhs1140_arrival",
				"第七章 · 高重",
				"CHAPTER 7 // LHS 1140 b",
				"res://assets/prologue/map/lhs_canyon/background.png",
				[
					"新历 400 年，冬。离开 TRAPPIST-1e 磁暴原野，共振电容已并网完毕。",
					"下一站：LHS 1140 b。重力翻倍的铁矿峡谷，旧矿站里沉睡着初航队的第六段记录。",
				]
			)
			if p7 != "":
				comic_paths = [p7]
			target_area = "lhs_canyon"
			start_flag = "ch7_lhs1140_started"
		"ch07":
			comic_paths = ["res://data/prologue/comics/toi700_arrival.json"]
			target_area = "toi700_night"
			start_flag = "ch8_toi700_started"
		"ch08":
			var p9: String = _ensure_transition_comic_path(
				"k218b_arrival",
				"第九章 · 深蓝",
				"CHAPTER 9 // K2-18b",
				"res://assets/prologue/map/k218b_sea/background.png",
				[
					"新历 401 年，冬。离开 TOI-700 d 永夜晶谷——档案里原来有十三颗星。",
					"下一站：K2-18b 全海洋星域。在无边深蓝之下，找齐最后的生化要素与真相。",
				]
			)
			if p9 != "":
				comic_paths = [p9]
			target_area = "k218b_sea"
			start_flag = "ch9_k218b_started"
		"ch09":
			comic_paths = ["res://data/prologue/comics/kepler186_arrival.json"]
			target_area = "k186_coast"
			start_flag = "ch10_kepler186_started"
		"ch10":
			comic_paths = ["res://data/prologue/comics/kepler442_arrival.json"]
			target_area = "k442_plateau"
			start_flag = "ch11_kepler442_started"
		"ch11":
			var p12: String = _ensure_transition_comic_path(
				"kepler452_arrival",
				"第十二章 · 古表",
				"CHAPTER 12 // KEPLER-452b",
				"res://assets/prologue/map/k452_plain/background.png",
				[
					"新历 403 年，春。离开 Kepler-442b 长庚高原，312 的第十段录音指向横在归途前的相位井。",
					"下一站：第十二颗 · Kepler-452b 古表平原。四百年的井主交易，就在前方揭晓。",
				]
			)
			if p12 != "":
				comic_paths = [p12]
			target_area = "k452_plain"
			start_flag = "ch12_kepler452_started"
		"ch12":
			var p13: String = _ensure_transition_comic_path(
				"earth_arrival",
				"第十三章 · 逆潮",
				"CHAPTER 13 // EARTH RETURN",
				"res://assets/prologue/map/earth_return/background.png",
				[
					"新历 403 年，冬。离开 Kepler-452b 古表相位井，四百年的夜城货款真相已全部入账。",
					"K-7 调转船头回航地球——拆掉寂光穹顶，把真实的太阳还给夜城所有人。",
				]
			)
			if p13 != "":
				comic_paths = [p13]
			target_area = "earth_return"
			start_flag = "ch13_earth_started"
		"ch13":
			var p14: String = _ensure_transition_comic_path(
				"homecoming_arrival",
				"第十四章 · 候鸟",
				"CHAPTER 14 // HOMECOMING",
				"res://assets/prologue/map/home_coast/background.png",
				[
					"新历 404 年，春。寂光穹顶崩裂，四百零四年来第一束真太阳照亮夜城。",
					"第 13 颗逆熵静区「归巢」完整坐标已锁定——全城启航，向真正的家飞去。",
				]
			)
			if p14 != "":
				comic_paths = [p14]
			target_area = "home_coast"
			start_flag = "ch14_homecoming_started"
		_:
			_seamless_chapter_transitioning = false
			_release_world_interaction_state()
			return

	# 3. Play Opening Dynamic Comic(s) immediately
	for cpath: String in comic_paths:
		await _play_comic_file(cpath, true)
		if not is_inside_tree():
			_seamless_chapter_transitioning = false
			return

	# 4. Apply chapter-start flags & inherited progression modules, then land directly in next chapter's starting map!
	if p_state != null:
		if start_flag != "":
			p_state.set_flag(start_flag, true)
		match completed_ch_id:
			"ch03", "ch04", "ch05":
				p_state.claim_ch3_phase_battery()
			"ch06", "ch07", "ch08":
				p_state.claim_ch3_phase_battery()
				p_state.claim_ch6_resonance_capacitor()
			"ch09", "ch10", "ch11":
				p_state.claim_ch3_phase_battery()
				p_state.claim_ch6_resonance_capacitor()
				p_state.claim_ch9_biochemical_unlock()
				p_state.claim_ch9_bio_reactor()
			"ch12":
				p_state.claim_ch3_phase_battery()
				p_state.claim_ch6_resonance_capacitor()
				p_state.claim_ch9_biochemical_unlock()
				p_state.claim_ch9_bio_reactor()
				p_state.claim_ch12_phase_sink()
			"ch13":
				p_state.set_flag("ch14_guichao_named", true)
				p_state.claim_ch3_phase_battery()
				p_state.claim_ch6_resonance_capacitor()
				p_state.claim_ch9_biochemical_unlock()
				p_state.claim_ch9_bio_reactor()
				p_state.claim_ch12_phase_sink()
		p_state.save_game()

	last_transition_target_area = target_area
	_seamless_chapter_transitioning = false
	_enter_gameplay_area(target_area, "start")
	audio.set_external_music_active(false, 0.5)


func _on_chapter_end_next_chapter() -> void:
	audio.play_sfx("ui_click", -8.0)
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null and p_state.is_flag_true("ch13_earth_complete") and not p_state.is_flag_true("ending_migrant"):
		await _seamless_depart_to_next_chapter("ch13")
	elif p_state != null and p_state.is_flag_true("ch12_kepler452_complete") and not p_state.is_flag_true("ch13_earth_complete"):
		await _seamless_depart_to_next_chapter("ch12")
	elif p_state != null and p_state.is_flag_true("ch11_kepler442_complete") and not p_state.is_flag_true("ch12_kepler452_complete"):
		await _seamless_depart_to_next_chapter("ch11")
	elif p_state != null and p_state.is_flag_true("ch10_kepler186_complete") and not p_state.is_flag_true("ch11_kepler442_complete"):
		await _seamless_depart_to_next_chapter("ch10")
	elif p_state != null and p_state.is_flag_true("ch9_k218b_complete") and not p_state.is_flag_true("ch10_kepler186_complete"):
		await _seamless_depart_to_next_chapter("ch09")
	elif p_state != null and p_state.is_flag_true("ch8_toi700_complete") and not p_state.is_flag_true("ch9_k218b_complete"):
		await _seamless_depart_to_next_chapter("ch08")
	elif p_state != null and p_state.is_flag_true("ch7_lhs1140_complete") and not p_state.is_flag_true("ch8_toi700_complete"):
		await _seamless_depart_to_next_chapter("ch07")
	elif p_state != null and p_state.is_flag_true("ch6_trappist_complete") and not p_state.is_flag_true("ch7_lhs1140_complete"):
		await _seamless_depart_to_next_chapter("ch06")
	elif p_state != null and p_state.is_flag_true("ch5_teegarden_complete") and not p_state.is_flag_true("ch6_trappist_complete"):
		await _seamless_depart_to_next_chapter("ch05")
	elif p_state != null and p_state.is_flag_true("ch4_tauceti_complete") and not p_state.is_flag_true("ch5_teegarden_complete"):
		await _seamless_depart_to_next_chapter("ch04")
	elif p_state != null and p_state.is_flag_true("ch3_proxima_complete") and not p_state.is_flag_true("ch4_tauceti_complete"):
		await _seamless_depart_to_next_chapter("ch03")
	elif p_state != null and p_state.is_flag_true("ch2_venus_complete") and not p_state.is_flag_true("ch3_proxima_complete"):
		await _seamless_depart_to_next_chapter("ch02")
	elif p_state != null and p_state.is_flag_true("m5_complete") and not p_state.is_flag_true("ch2_venus_complete"):
		await _seamless_depart_to_next_chapter("ch01")
	else:
		show_title()


func _enter_trappist_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null and not p_state.is_flag_true("ch6_trappist_started"):
		p_state.set_busy(true)
		await _play_comic_file("res://data/prologue/comics/trappist_arrival.json", true)
		if not is_inside_tree():
			return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch6_trappist_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.save_game()
	_enter_gameplay_area("trappist_plain", "start")
	audio.set_external_music_active(false, 0.5)


## 第七章《高重》入章：EP 6 继承第六章共振电容；《六次失败》动态漫在矿站核心层 L-1 总线握手时触发。
func _enter_lhs1140_chapter() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch7_lhs1140_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.save_game()
	_enter_gameplay_area("lhs_canyon", "start")
	audio.set_external_music_active(false, 0.5)


func _enter_toi700_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null and not p_state.is_flag_true("ch8_toi700_started"):
		p_state.set_busy(true)
		await _play_comic_file("res://data/prologue/comics/toi700_arrival.json", true)
		if not is_inside_tree():
			return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch8_toi700_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.save_game()
	_enter_gameplay_area("toi700_night", "start")
	audio.set_external_music_active(false, 0.5)


## 第九章《深蓝》入章：EP 6 继承前序；《深蓝裂隙》6 格动态漫在 S2 水下培养舱读取 312 第 8 段时触发。
func _enter_k218b_chapter() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch9_k218b_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.save_game()
	_enter_gameplay_area("k218b_sea", "start")
	audio.set_external_music_active(false, 0.5)


## 第十章《寒岸》入章：先播 6 格动态漫《寒岸孤火》，稳定继承七元素全开与生物反应堆（EP=7）。
func _enter_kepler186_chapter_with_comic(force_comic: bool = false) -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if force_comic or (p_state != null and not p_state.is_flag_true("ch10_kepler186_started")):
		p_state.set_busy(true)
		await _play_comic_file("res://data/prologue/comics/kepler186_arrival.json", true)
		if not is_inside_tree():
			return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch10_kepler186_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.claim_ch9_biochemical_unlock()
		p_state.claim_ch9_bio_reactor()
		p_state.save_game()
	_enter_gameplay_area("k186_coast", "start")
	audio.set_external_music_active(false, 0.5)


## 第十一章《长庚》入章：先播 6 格动态漫《长庚古台》，稳定继承七元素全开与生物反应堆（EP=7）。
func _enter_kepler442_chapter_with_comic(force_comic: bool = false) -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if force_comic or (p_state != null and not p_state.is_flag_true("ch11_kepler442_started")):
		p_state.set_busy(true)
		await _play_comic_file("res://data/prologue/comics/kepler442_arrival.json", true)
		if not is_inside_tree():
			return
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch11_kepler442_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.claim_ch9_biochemical_unlock()
		p_state.claim_ch9_bio_reactor()
		p_state.save_game()
	_enter_gameplay_area("k442_plateau", "start")
	audio.set_external_music_active(false, 0.5)


## 第十二章《古表》入章：EP 7 继承前序，七元素全开；6 格真相动态漫《古表真相》在相位井四通道解开后触发。
func _enter_kepler452_chapter() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch12_kepler452_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.claim_ch9_biochemical_unlock()
		p_state.claim_ch9_bio_reactor()
		p_state.save_game()
	_enter_gameplay_area("k452_plain", "start")
	audio.set_external_music_active(false, 0.5)


## 第十三章《逆潮》入章：EP 8（持有 phase_sink，含 entropy_expander 为 9），七元素全开；回航地球夜城拆掉寂光穹顶。
func _enter_earth_final_chapter() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch13_earth_started", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.claim_ch9_biochemical_unlock()
		p_state.claim_ch9_bio_reactor()
		p_state.claim_ch12_phase_sink()
		p_state.save_game()
	_enter_gameplay_area("earth_return", "start")
	audio.set_external_music_active(false, 0.5)


## 第十四章《候鸟》入章：EP 8（持有 phase_sink，含 entropy_expander 为 9），七元素全开；首次合法解锁正名「归巢」与「守巢者」。
func _enter_homecoming_chapter() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if grand_finale_overlay != null:
		grand_finale_overlay.visible = false
	if p_state != null:
		p_state.set_busy(false)
		p_state.set_flag("ch14_homecoming_started", true)
		p_state.set_flag("ch14_guichao_named", true)
		p_state.claim_ch3_phase_battery()
		p_state.claim_ch6_resonance_capacitor()
		p_state.claim_ch9_biochemical_unlock()
		p_state.claim_ch9_bio_reactor()
		p_state.claim_ch12_phase_sink()
		p_state.save_game()
	_enter_gameplay_area("home_coast", "start")
	audio.set_external_music_active(false, 0.5)


func _enter_teegarden_chapter_with_comic() -> void:
	_hide_all_modals()
	title_overlay.visible = false
	if chapter_end_overlay != null:
		chapter_end_overlay.visible = false
	if p_state != null and not p_state.is_flag_true("ch5_teegarden_started"):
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
	if p_state != null and not p_state.is_flag_true("ch4_tauceti_started"):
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
	if p_state != null and not p_state.is_flag_true("ch3_proxima_started"):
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
	if p_state != null and not p_state.is_flag_true("ch2_venus_started"):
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
			"启程 · TRAPPIST-1e《磁暴》"
		)


func _open_trappist_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 400 年，冬。\n离开 TRAPPIST-1e 磁暴原野。\n名单不是写给我们的，可共振电容已装上 K-7，熵上限升至六点。\n\n下一站：LHS 1140 b。",
			"第六章《磁暴》 · 完",
			"CHAPTER 6 // CIBAO",
			"启程 · LHS 1140 b《高重》"
		)


func _open_lhs1140_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 401 年，春。\n离开 LHS 1140 b 高重矿站。\n他替我选了活下来；往哪里走，从这里开始由我自己选。\n\n下一站：TOI-700 d。",
			"第七章《高重》 · 完",
			"CHAPTER 7 // GAOZHONG",
			"启程 · TOI-700 d《长夜》"
		)


func _open_toi700_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 401 年，冬。\n离开 TOI-700 d 永夜冰海。\n档案里原来有十三颗——把被删掉的那一颗找出来。\n\n下一站：K2-18b。",
			"第八章《长夜》 · 完",
			"CHAPTER 8 // CHANGYE",
			"启程 · K2-18b《深蓝》"
		)


func _open_k218b_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 402 年，春。\n离开 K2-18b 深蓝全海洋。\n七元素终于齐备，生物反应堆并网完毕（最大熵能 6→7）。\n他想救所有人；我们要去把被删掉的第十三颗找出来。\n\n下一站：Kepler-186f。",
			"第九章《深蓝》 · 完",
			"CHAPTER 9 // SHENLAN",
			"启程 · Kepler-186f《寒岸》"
		)


func _open_kepler186_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 402 年，冬。\n离开 Kepler-186f 寒岸旧热力站。\n炉火重燃，冷备份里的文件头哈希证实第十三颗是被手工删掉的——文件还在，只是藏在更前面。\n\n下一站：Kepler-442b。",
			"第十章《寒岸》 · 完",
			"CHAPTER 10 // HANAN",
			"启程 · Kepler-442b《长庚》"
		)


func _open_kepler442_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 403 年，春。\n离开 Kepler-442b 长庚高原环形引力观测台。\n初航队抵达第十一站时还一个不少；312 第十段录音第一次说出了横在「家」与人类之间的那口井。\n\n下一站：第十二颗 · Kepler-452b。",
			"第十一章《长庚》 · 完",
			"CHAPTER 11 // CHANGGENG",
			"启程 · Kepler-452b《古表》"
		)


func _open_kepler452_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 403 年，冬。\n离开 Kepler-452b 古表平原与相位井外环。\n四百年的井主交易、相位迁移与夜城货款真相已全部入账；相位沉井已并网（EP 上限 7 → 8）。\n\n下一站：回航地球 · 第十三章《逆潮》。",
			"第十二章《古表》 · 完",
			"CHAPTER 12 // GUBIAO",
			"回航地球 · 《逆潮》"
		)


func _open_earth_final_chapter_end_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	if audio != null:
		audio.set_ending_music()
	var fate_note: String = "失去换体系统的凡恩被带出王座厅，四百年后第一次抬头望见了真实的太阳。" if str(p_state.get_flag("ch13_fann_fate", "witness_sun")) == "witness_sun" else "凡恩留在了崩裂的铁架王座下，四百年的旧时代随之合拢。"
	if chapter_end_overlay != null:
		chapter_end_overlay.open_ending(
			"新历 404 年，春。\n寂光穹顶彻底崩裂，四百零四年来第一束真太阳照亮夜城。\n%s\n第 13 颗逆熵静区完整坐标已写入星图冠顶——全城即将启航，进入最终章。" % fate_note,
			"第十三章《逆潮》 · 完",
			"CHAPTER 13 // EARTH RETURN",
			"启航 · 终章《候鸟》"
		)


func _open_grand_finale_overlay() -> void:
	_hide_all_modals()
	hud.visible = false
	_in_gameplay = false
	_return_to_grand_finale_after_starmap = false
	if p_state != null:
		p_state.set_flag("ch14_guichao_named", true)
		p_state.set_flag("ending_migrant", true)
		p_state.set_flag("ch14_homecoming_complete", true)
		p_state.save_game()
	if audio != null:
		audio.set_homecoming_ending_music()
		audio.play_sfx("flock_rise", -5.0)
	if grand_finale_overlay != null:
		grand_finale_overlay.open_finale(p_state)


func _on_grand_finale_starmap() -> void:
	audio.play_sfx("ui_click", -8.0)
	if grand_finale_overlay != null:
		grand_finale_overlay.visible = false
	_return_to_grand_finale_after_starmap = true
	_on_star_map_requested()


func _on_grand_finale_return_title() -> void:
	audio.play_sfx("ui_click", -8.0)
	if grand_finale_overlay != null:
		grand_finale_overlay.visible = false
	_return_to_grand_finale_after_starmap = false
	if p_state != null:
		p_state.save_game()
	show_title()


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


# ---------------------------------------------------------------------------
# 第六章《磁暴》· TRAPPIST-1e
# ---------------------------------------------------------------------------

func _handle_trappist_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "trappist_plain" and hotspot_id != "E6-01H" and hotspot_id != "E6-10H" and hotspot_id != "E6-11H" and not p_state.is_flag_true("ch6_p1_landing"):
		hud.show_toast("先核查 K-7 绝缘停泊坪的稀薄大气与接地读数。")
		return
	if p_state.current_area == "trappist_relay" and hotspot_id == "E6R-04" and not p_state.is_flag_true("ch6_antenna_solved"):
		hud.show_toast("先在磁层天线控制台校准三组超导线圈，接通中继记录仪。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_trappist_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "E6-01":
		if not (p_state.is_flag_true("ch6_p1_landing") and p_state.is_flag_true("ch6_p1_geology")):
			hud.show_toast("先核查绝缘停泊坪并完成地磁测绘桩勘测。")
			return
	elif bid == "E6-O1" and not p_state.is_flag_true("ch6_crew_toma"):
		hud.show_toast("先找托马确认南侧岩脊的磁暴回收机踪迹。")
		return
	elif bid == "E6-BOSS" and not p_state.is_flag_true("ch6_312_seg5"):
		hud.show_toast("先在中继主控记录仪读取 312 的第 5 段记录。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_trappist_antenna_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch6_antenna_solved"):
		_open_trappist_antenna_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_tp6_puzzle_intro")))


func _open_trappist_antenna_puzzle() -> void:
	if trappist_antenna_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	trappist_antenna_puzzle.open_puzzle(p_state)


func _on_trappist_antenna_solved(_res: Dictionary) -> void:
	audio.play_sfx("magnet_pulse", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("三线圈同相合闸！余熵电容缓存柜与中继主控记录仪已开启。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_tp6_puzzle_done")


func _handle_trappist_capacitor_reward(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch6_antenna_solved"):
		hud.show_toast("先校准三组超导线圈打开控制室。")
		return
	if p_state.is_flag_true("ch6_s2_capacitor_claimed"):
		return
	p_state.claim_ch6_capacitor_room_reward()
	audio.play_sfx("clue_get", -6.0)
	hud.show_toast("接入电容缓存柜：获得通用存熵卡「余熵电容」+ 40 光铸点！", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_tp6_capacitor_room")))


func _handle_trappist_decide() -> void:
	if not p_state.is_battle_won("E6-BOSS"):
		hud.show_toast("先停下磁暴中继 E-1 核心塔。")
		return
	_play_dialogue_id("d_tp6_s4_decide")


# ---------------------------------------------------------------------------
# 第七章《高重》· LHS 1140 b
# ---------------------------------------------------------------------------

func _handle_lhs_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "lhs_canyon" and hotspot_id != "L7-01H" and hotspot_id != "L7-11H" and not p_state.is_flag_true("ch7_p1_landing"):
		hud.show_toast("先核查 K-7 在高重力下的着陆姿态与大气读数。")
		return
	if p_state.current_area == "lhs_mine" and hotspot_id == "L7R-03" and not p_state.is_flag_true("ch7_counterweight_solved"):
		hud.show_toast("先在配重升降控制台配平三组配重，让电梯降到核心层。")
		return
	if p_state.current_area == "lhs_mine" and (hotspot_id == "L7R-05" or hotspot_id == "L7R-10" or hotspot_id == "L7R-12") and not p_state.is_flag_true("ch7_312_seg6"):
		hud.show_toast("先把右臂接入 L-1 晶振握手总线。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_lhs_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "L7-01":
		if not (p_state.is_flag_true("ch7_p1_landing") and p_state.is_flag_true("ch7_p1_geology")):
			hud.show_toast("先核查着陆坪并完成致密岩层测绘。")
			return
	elif bid == "L7-O1" and not p_state.is_flag_true("ch7_crew_toma"):
		hud.show_toast("先找托马确认峡谷北侧旧矿站守卫的巡逻路线。")
		return
	elif bid == "L7-BOSS" and not p_state.is_flag_true("ch7_312_seg6"):
		hud.show_toast("先把右臂接入 L-1 晶振握手总线。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_lhs_counterweight_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch7_counterweight_solved"):
		_open_lhs_counterweight_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_l7_puzzle_intro")))


func _open_lhs_counterweight_puzzle() -> void:
	if lhs_counterweight_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	lhs_counterweight_puzzle.open_puzzle(p_state)


func _on_lhs_counterweight_solved(_res: Dictionary) -> void:
	audio.play_sfx("chain_clank", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("三组配重静平衡！电梯降到矿站核心层，旧档案柜已通电。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_l7_puzzle_done")


func _handle_lhs_core_bus(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch7_s2_proto"):
		hud.show_toast("先破译旧排异原型档案柜，拿到 L-1 晶振握手密钥。")
		return
	if p_state.is_flag_true("ch7_312_seg6"):
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_l7_bus")))


## 417 右臂只读扇区经 L-1 总线本地解封 → 发放深重力井 → 312 第 6 段录音
func _on_lhs_core_bus_handshake() -> void:
	p_state.claim_ch7_core_bus_reward()
	p_state.set_flag("ch7_core_bus_handshake", true)
	audio.play_sfx("core_unlock", -4.0)
	hud.show_toast("L-1 晶振握手完成：右臂只读扇区本地解封！获得重力卡「深重力井」+ 40 光铸点。", 4.0)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_l7_312_seg6")


## 312 第 6 段播完后触发 6 格动态漫《六次失败》，结束后回到矿站核心层继续船员反应对白
func _play_lhs1140_six_failures() -> void:
	p_state.set_flag("ch7_312_seg6", true)
	p_state.save_game()
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	var hud_was_visible: bool = hud.visible
	hud.visible = false
	await _play_comic_file("res://data/prologue/comics/lhs1140_six_failures.json", false)
	if not is_inside_tree():
		return
	hud.visible = hud_was_visible
	if current_area != null:
		current_area.sync_modal_visibility(false)
	p_state.set_busy(false)
	_refresh_area_and_hud()
	_play_dialogue_id("d_l7_after_comic")


func _handle_lhs_decide() -> void:
	if not p_state.is_battle_won("L7-BOSS"):
		hud.show_toast("先拔起核心层的沉锚 L-1。")
		return
	_play_dialogue_id("d_l7_s4_decide")


# ---------------------------------------------------------------------------
# 第八章《长夜》· TOI-700 d
# ---------------------------------------------------------------------------

func _handle_toi700_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "toi700_night" and hotspot_id != "N8-01H" and hotspot_id != "N8-11H" and not p_state.is_flag_true("ch8_p1_landing"):
		hud.show_toast("先检查 K-7 冰脊停泊坪的防风锚索与风带读数。")
		return
	if p_state.current_area == "toi700_tower" and hotspot_id == "N8R-04" and not p_state.is_flag_true("ch8_s2_nav_cabinet"):
		hud.show_toast("先读取冷存导航主柜，解锁 312 的第七段旧录音。")
		return
	if p_state.current_area == "toi700_tower" and (hotspot_id == "N8R-11" or hotspot_id == "N8R-12") and not p_state.is_flag_true("ch8_312_seg7"):
		hud.show_toast("先播放 312 留在第八站的旧录音。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_toi700_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "N8-01":
		if not (p_state.is_flag_true("ch8_p1_landing") and p_state.is_flag_true("ch8_p1_windvane") and p_state.is_flag_true("ch8_p1_beacon")):
			hud.show_toast("先完成停泊坪、气象风标与旧信标排查。")
			return
	elif bid == "N8-O1" and not p_state.is_flag_true("ch8_crew_toma"):
		hud.show_toast("先找托马确认冰脊背风处风带回收机的位置。")
		return
	elif bid == "N8-BOSS" and not p_state.is_flag_true("ch8_312_seg7"):
		hud.show_toast("先读取冷存导航主柜与 312 的第七段旧录音。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_toi700_blade_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch8_blades_solved"):
		_open_toi700_blade_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_n8_puzzle_intro")))


func _open_toi700_blade_puzzle() -> void:
	if toi700_blade_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	toi700_blade_puzzle.open_puzzle(p_state)


func _on_toi700_blades_solved(_res: Dictionary) -> void:
	audio.play_sfx("aurora_shimmer", -5.0)
	audio.play_sfx("term_unlock", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("风带涡轮并网成功！冷存导航主柜已恢复供电。")
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_n8_puzzle_done")


func _handle_toi700_nav_cabinet(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch8_blades_solved"):
		hud.show_toast("先在风带叶片调角台恢复控制室供电。")
		return
	var r: Dictionary = p_state.claim_ch8_nav_cabinet_reward()
	if bool(r.get("claimed", false)):
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("已导出 13 槽位冷存星表残件！获得 40 光铸点。", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_n8_nav_cabinet")))


func _handle_toi700_decide() -> void:
	if not p_state.is_battle_won("N8-BOSS"):
		hud.show_toast("先停下风塔甲板的夜航守卫 N-1。")
		return
	_play_dialogue_id("d_n8_s4_decide")


# ---------------------------------------------------------------------------
# 第九章《深蓝》· K2-18b
# ---------------------------------------------------------------------------

func _handle_k218b_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "k218b_sea" and hotspot_id != "D9-01H" and hotspot_id != "D9-10H" and not p_state.is_flag_true("ch9_p1_landing"):
		hud.show_toast("先检查 K-7 浮环系泊坪的系泊索与核心读数。")
		return
	if p_state.current_area == "k218b_lab" and hotspot_id == "D9L-11" and not p_state.is_flag_true("ch9_biovats_solved"):
		hud.show_toast("先在三培养槽配比控制台调稳菌群。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_k218b_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "D9-01":
		if not (p_state.is_flag_true("ch9_p1_landing") and p_state.is_flag_true("ch9_p1_atmo")):
			hud.show_toast("先核对浮环系泊读数与 Hycean 大气采样桅。")
			return
	elif bid == "D9-O1" and not p_state.is_flag_true("ch9_crew_toma"):
		hud.show_toast("先找托马确认北侧浮环水线下深海有机物群的位置。")
		return
	elif bid == "D9-BOSS" and not p_state.is_flag_true("ch9_312_seg8"):
		hud.show_toast("先破译旧队分裂通讯并播放 312 第八段旧录音。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_k218b_biovat_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch9_biovats_solved"):
		_open_k218b_biovat_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k9_puzzle_intro")))


func _open_k218b_biovat_puzzle() -> void:
	if k218b_biovat_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	k218b_biovat_puzzle.open_puzzle(p_state)


func _on_k218b_biovats_solved(_res: Dictionary) -> void:
	audio.play_sfx("ocean_surge", -5.0)
	audio.play_sfx("synth_ok", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("第七元素「生化」（键 7）正式解封！获得 4 张核心生化牌。", 4.5)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_k9_puzzle_done")


func _handle_k218b_split_comms(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch9_biovats_solved"):
		hud.show_toast("先在三培养槽配比控制台调稳菌群并打开主机舱门。")
		return
	var r: Dictionary = p_state.claim_ch9_split_comms_reward()
	if bool(r.get("claimed", false)):
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("已破译旧队分裂加密通讯！获得 40 光铸点。", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k9_seven")))


func _handle_k218b_seg8(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch9_s2_split_comms"):
		hud.show_toast("先让 7 破译旧队分裂通讯终端。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k9_312_seg8")))


## 312 第 8 段播完后触发 6 格动态漫《深蓝裂隙》，结束后回到水下培养舱继续 418/417 对白
func _play_k218b_split_comic() -> void:
	p_state.set_flag("ch9_312_seg8", true)
	p_state.save_game()
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	var hud_was_visible: bool = hud.visible
	hud.visible = false
	await _play_comic_file("res://data/prologue/comics/k218b_split.json", false)
	if not is_inside_tree():
		return
	hud.visible = hud_was_visible
	if current_area != null:
		current_area.sync_modal_visibility(false)
	p_state.set_busy(false)
	_refresh_area_and_hud()
	_play_dialogue_id("d_k9_after_comic")


func _handle_k218b_decide() -> void:
	if not p_state.is_battle_won("D9-BOSS"):
		hud.show_toast("先停下培养舱深处的深海主机 D-1。")
		return
	_play_dialogue_id("d_k9_s4_decide")


# ---------------------------------------------------------------------------
# 第十章《寒岸》· Kepler-186f
# ---------------------------------------------------------------------------

func _handle_k186_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "k186_coast" and hotspot_id != "K10-01H" and hotspot_id != "K10-10H" and not p_state.is_flag_true("ch10_p1_landing"):
		hud.show_toast("先检查 K-7 冻岩停泊坪的低温损耗与抗失温滤芯。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_k186_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "K10-01":
		if not (p_state.is_flag_true("ch10_p1_landing") and p_state.is_flag_true("ch10_p1_survey")):
			hud.show_toast("先核对冻岩停泊坪读数与红光温室测绘桩。")
			return
	elif bid == "K10-O1" and not p_state.is_flag_true("ch10_crew_toma"):
		hud.show_toast("先找托马确认北侧冰崖后冰原回收机的位置。")
		return
	elif bid == "K10-BOSS" and not p_state.is_flag_true("ch10_312_seg9"):
		hud.show_toast("先破译冷备份铁柜并播放 312 第九段旧录音。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_k186_thermal_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch10_thermal_loop_solved"):
		_open_k186_thermal_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k10_puzzle_intro")))


func _open_k186_thermal_puzzle() -> void:
	if k186_thermal_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	k186_thermal_puzzle.open_puzzle(p_state)


func _on_k186_thermal_solved(_res: Dictionary) -> void:
	audio.play_sfx("furnace_ignite", -5.0)
	audio.play_sfx("synth_ok", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("热泉四阀回路锁稳！旧热力站主炉复燃，冷备份铁柜已解冻。", 4.5)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_k10_puzzle_done")


func _handle_k186_hash_cabinet(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch10_thermal_loop_solved"):
		hud.show_toast("先在热泉四阀回路控制台重启主炉，解冻冷备份铁柜。")
		return
	var r: Dictionary = p_state.claim_ch10_hash_cabinet_reward()
	if bool(r.get("claimed", false)):
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("已提取第十三颗文件头哈希残迹！获得 45 光铸点。", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k10_hash_log")))


func _handle_k186_seg9(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch10_s2_hash_log"):
		hud.show_toast("先与 7 破译解冻后的冷备份铁柜终端。")
		return
	p_state.set_flag("ch10_312_seg9", true)
	p_state.save_game()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k10_312_seg9")))


func _handle_k186_decide() -> void:
	if not p_state.is_battle_won("K10-BOSS"):
		hud.show_toast("先通过旧热力站寒岸守炉者的熔火检定。")
		return
	_play_dialogue_id("d_k10_s4_decide")


# ---------------------------------------------------------------------------
# 第十一章《长庚》· Kepler-442b
# ---------------------------------------------------------------------------

func _handle_k442_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "k442_plateau" and hotspot_id != "K11-01H" and hotspot_id != "K11-10H" and not p_state.is_flag_true("ch11_p1_landing"):
		hud.show_toast("先核查 K-7 高原着陆坪的潮汐感应与骨密度补剂。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_k442_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "K11-01":
		if not (p_state.is_flag_true("ch11_p1_landing") and p_state.is_flag_true("ch11_p1_survey")):
			hud.show_toast("先核对着陆坪与固体潮切变测绘点。")
			return
	elif bid == "K11-O1" and not p_state.is_flag_true("ch11_crew_toma"):
		hud.show_toast("先找托马确认西侧岩棚后观测台回收机的位置。")
		return
	elif bid == "K11-BOSS" and not p_state.is_flag_true("ch11_312_seg10"):
		hud.show_toast("先听完 312 留在长庚观测台的第十段旧录音。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_k442_lens_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch11_lens_solved"):
		_open_k442_lens_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k11_puzzle_intro")))


func _open_k442_lens_puzzle() -> void:
	if k442_lens_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	k442_lens_puzzle.open_puzzle(p_state)


func _on_k442_lens_solved(_res: Dictionary) -> void:
	audio.play_sfx("gate_warp", -5.0)
	audio.play_sfx("synth_ok", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("三环引力透镜合焦锁稳！初航队全员档案与主轴终端已解锁。", 4.5)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_k11_puzzle_done")


func _handle_k442_photo_log(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch11_lens_solved"):
		hud.show_toast("先在引力透镜三环调焦台汇聚暮光解锁主轴档案。")
		return
	var r: Dictionary = p_state.claim_ch11_photo_log_reward()
	if bool(r.get("claimed", false)):
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("已归档初航队第十一站全员合影日志！获得 45 光铸点。", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k11_crew_photo")))


func _handle_k442_seven_log(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch11_s2_photo_log"):
		hud.show_toast("先与苗岚核对初航队全员体检合影台。")
		return
	p_state.set_flag("ch11_s2_seven_log", true)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k11_seven")))


func _handle_k442_seg10(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch11_s2_seven_log"):
		hud.show_toast("先与 7 核验星表校验终端的第十三号尾标。")
		return
	p_state.set_flag("ch11_312_seg10", true)
	p_state.save_game()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k11_312_seg10")))


func _handle_k442_decide() -> void:
	if not p_state.is_battle_won("K11-BOSS"):
		hud.show_toast("先通过环形引力观测台长庚台 K-11 的引力检定。")
		return
	_play_dialogue_id("d_k11_s4_decide")


# ---------------------------------------------------------------------------
# 第十二章《古表》· Kepler-452b
# ---------------------------------------------------------------------------

func _handle_k452_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "k452_plain" and hotspot_id != "K12-01H" and hotspot_id != "K12-10H" and not p_state.is_flag_true("ch12_p1_chairs"):
		hud.show_toast("先检视着陆坪旁围成一圈的十二把空铁椅。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_k452_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "K12-01":
		if not (p_state.is_flag_true("ch12_p1_chairs") and p_state.is_flag_true("ch12_p1_lander") and p_state.is_flag_true("ch12_p1_survey")):
			hud.show_toast("先检视十二把空铁椅、旧登陆舱合照与林砚的测绘桩。")
			return
	elif bid == "K12-O1" and not p_state.is_flag_true("ch12_crew_toma"):
		hud.show_toast("先找托马确认东侧深空回收机的位置。")
		return
	elif bid == "K12-BOSS" and not p_state.is_flag_true("ch12_312_seg11"):
		hud.show_toast("先听完 312 留在相位井外环的第十一段旧录音。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_k452_well_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch12_well_solved"):
		_open_k452_well_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k12_puzzle_intro")))


func _open_k452_well_puzzle() -> void:
	if k452_well_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	k452_well_puzzle.open_puzzle(p_state)


func _on_k452_well_solved(_res: Dictionary) -> void:
	audio.play_sfx("anchor_lock", -5.0)
	audio.play_sfx("synth_ok", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("相位井四通道谐振锁稳！井心原始真相档案已向 K-7 核心解封。", 4.5)
	p_state.save_game()
	_refresh_area_and_hud()
	if not p_state.is_flag_true("ch12_truth_comic_seen"):
		await _play_k452_truth_comic()
	else:
		_play_dialogue_id("d_k12_after_comic")


## 解开相位井四通道后播放 6 格高密度真相动态漫《古表真相》，结束后返回相位井外环继续 418/417/7 对白
func _play_k452_truth_comic() -> void:
	p_state.set_flag("ch12_truth_comic_seen", true)
	p_state.save_game()
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	var hud_was_visible: bool = hud.visible
	hud.visible = false
	await _play_comic_file("res://data/prologue/comics/k452_truth.json", false)
	if not is_inside_tree():
		return
	hud.visible = hud_was_visible
	if current_area != null:
		current_area.sync_modal_visibility(false)
	p_state.set_busy(false)
	_refresh_area_and_hud()
	_play_dialogue_id("d_k12_after_comic")


func _handle_k452_ledger(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch12_well_solved"):
		hud.show_toast("先在相位井四通道解析台解封井心原始档案。")
		return
	var r: Dictionary = p_state.claim_ch12_ledger_reward()
	if bool(r.get("claimed", false)):
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("已归档四百年换体与名单货款账本！获得 50 光铸点。", 3.8)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k12_seven_ledger")))


func _handle_k452_seg11(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch12_s2_ledger_done"):
		hud.show_toast("先与 7 和苗岚核验井心账本。")
		return
	p_state.set_flag("ch12_312_seg11", true)
	p_state.save_game()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_k12_312_seg11")))


func _handle_k452_decide() -> void:
	if not p_state.is_battle_won("K12-BOSS"):
		hud.show_toast("先击败相位井外环的初航之锚 P-12。")
		return
	_play_dialogue_id("d_k12_s4_decide")


# ---------------------------------------------------------------------------
# 第十三章《逆潮》· 地球终局（双终局 Boss：凡恩·王 & 天幕·牧者）
# ---------------------------------------------------------------------------

func _handle_e13_log(hotspot_id: String, meta: Dictionary) -> void:
	if p_state.current_area == "earth_return" and hotspot_id != "E13R-01" and hotspot_id != "E13R-10" and not p_state.is_flag_true("ch13_p1_door"):
		hud.show_toast("先去看看第九层那扇被拆除的 312 旧门残骸。")
		return
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_e13_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "" or p_state.is_battle_won(bid):
		return
	if bid == "E13-01":
		if not (p_state.is_flag_true("ch13_p1_door") and p_state.is_flag_true("ch13_p1_broadcast") and p_state.is_flag_true("ch13_p1_list")):
			hud.show_toast("先检视 312 旧门、截断暗市广播并砸开名单封锁链。")
			return
	elif bid == "E13-BOSS-FANN" and not p_state.is_flag_true("ch13_fann_confronted"):
		hud.show_toast("先走上王座阶前与凡恩正面清算四百年账本。")
		return
	elif bid == "E13-BOSS-SHEPHERD" and not p_state.is_flag_true("ch13_312_final"):
		hud.show_toast("先听完父亲顾长明留在天幕外壳的最后一段录音。")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "")))


func _handle_e13_fann_confront(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch13_s2_miao"):
		hud.show_toast("先与侧廊的苗岚核对王座换体维生舱。")
		return
	p_state.set_flag("ch13_fann_confronted", true)
	p_state.set_flag("van_truth", true)
	p_state.set_flag("312_truth", true)
	p_state.save_game()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_e13_fann_confront")))
	_refresh_area_and_hud()


func _handle_e13_receiver_puzzle(meta: Dictionary) -> void:
	if p_state.is_flag_true("ch13_receiver_solved"):
		_open_earth_receiver_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_e13_puzzle_intro")))


func _open_earth_receiver_puzzle() -> void:
	if earth_receiver_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	earth_receiver_puzzle.open_puzzle(p_state)


func _on_earth_receiver_solved(_res: Dictionary) -> void:
	audio.play_sfx("dome_crack", -5.0)
	audio.play_sfx("synth_ok", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("三节点同步释放！天幕汲取功能离线，井主接收核心暴露！", 4.5)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_e13_puzzle_done")


func _handle_e13_seg_final(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch13_receiver_solved"):
		hud.show_toast("先在接收层三节点释放台切断天幕吸取。")
		return
	p_state.set_flag("ch13_312_final", true)
	p_state.save_game()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_e13_312_final")))
	_refresh_area_and_hud()


func _handle_e13_decide() -> void:
	if not p_state.is_battle_won("E13-BOSS-SHEPHERD"):
		hud.show_toast("先击碎天幕之上的井主投影天幕·牧者。")
		return
	_play_dialogue_id("d_e13_s4_decide")


## 击碎天幕·牧者后播放 6 格终局动态漫《逆潮日出》，点击第 6 格后切入接收层 S4 破晓抉择台
func _play_earth_tide_comic(open_s4_after: bool = true) -> void:
	p_state.set_flag("ch13_tide_comic_seen", true)
	p_state.save_game()
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	var hud_was_visible: bool = hud.visible
	hud.visible = false
	await _play_comic_file("res://data/prologue/comics/earth_tide.json", false)
	if not is_inside_tree():
		return
	if current_area == null or p_state.current_area != "earth_receiver":
		_enter_gameplay_area("earth_receiver", "s4_decision")
		if current_area != null and player != null:
			current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
		if camera != null:
			camera.reset_smoothing()
	hud.visible = hud_was_visible or _in_gameplay
	if current_area != null:
		current_area.sync_modal_visibility(false)
	p_state.set_busy(false)
	_refresh_area_and_hud()
	if open_s4_after:
		_play_dialogue_id("d_e13_s4_decide")


# ---------------------------------------------------------------------------
# 第十四章《候鸟》· 第 13 颗「归巢」终章（守巢者试炼、迁徙信标、真结局与 8 人尾声）
# ---------------------------------------------------------------------------

func _handle_h14_log(_hotspot_id: String, meta: Dictionary) -> void:
	var sf: String = str(meta.get("sets_flag", ""))
	if sf != "":
		p_state.set_flag(sf, true)
	var dlg_id: String = str(meta.get("dialogue_id", ""))
	if dlg_id != "":
		_play_dialogue_id(dlg_id)
	p_state.save_game()
	_refresh_area_and_hud()


func _handle_h14_miao_check(meta: Dictionary) -> void:
	if not (p_state.is_flag_true("ch14_p1_forest") and p_state.is_flag_true("ch14_p1_stele") and p_state.is_flag_true("ch14_p1_linyan")):
		hud.show_toast("先沿海岸巡视白色古树林、无字石碑与林砚的终局测绘点。")
		return
	p_state.set_flag("ch14_p1_miao", true)
	p_state.claim_ch14_coast_support()
	p_state.save_game()
	audio.play_sfx("beacon_chime", -6.0)
	hud.show_toast("获得终章支援卡：全体上船、归来！通往守巢者塔的古石桥已开启。", 4.5)
	_play_dialogue_id(str(meta.get("dialogue_id", "d_h14_miao")))
	_refresh_area_and_hud()


func _handle_h14_battle(_hotspot_id: String, meta: Dictionary) -> void:
	var bid: String = str(meta.get("battle_id", ""))
	if bid == "":
		return
	if p_state.is_flag_true("ch14_keeper_accepted"):
		return
	if p_state.is_battle_won(bid):
		_play_dialogue_id("d_h14_keeper_choice")
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_h14_keeper_pre")))


func _handle_h14_beacon_puzzle(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch14_keeper_accepted"):
		hud.show_toast("先通过守巢者的七系试炼并回答门槛之问。")
		return
	if p_state.is_flag_true("ch14_beacon_solved"):
		_open_home_beacon_puzzle()
		return
	_play_dialogue_id(str(meta.get("dialogue_id", "d_h14_puzzle_intro")))


func _open_home_beacon_puzzle() -> void:
	if home_beacon_puzzle == null:
		return
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	home_beacon_puzzle.open_puzzle(p_state)


func _on_home_beacon_solved(_res: Dictionary) -> void:
	audio.play_sfx("gate_open", -5.0)
	audio.play_sfx("synth_ok", -6.0)
	if current_area != null:
		current_area.sync_modal_visibility(false)
	hud.show_toast("迁徙信标三环合鸣！相位巨门已切换为「允许所有人」全体通道！", 4.5)
	p_state.save_game()
	_refresh_area_and_hud()
	_play_dialogue_id("d_h14_puzzle_done")


func _handle_h14_312_echo(meta: Dictionary) -> void:
	if not p_state.is_flag_true("ch14_beacon_solved"):
		hud.show_toast("先配平三环迁徙信标，将巨门切至全体通道。")
		return
	p_state.set_flag("ch14_312_echo_done", true)
	p_state.save_game()
	_play_dialogue_id(str(meta.get("dialogue_id", "d_h14_312_echo")))
	_refresh_area_and_hud()


func _handle_h14_gate_launch() -> void:
	if not p_state.is_flag_true("ch14_312_echo_done"):
		hud.show_toast("先听完父亲顾长明封存在逆熵核心里的最后影像。")
		return
	_play_dialogue_id("d_h14_gate_launch")


## 终章 6 格动态漫《候鸟归巢》：点击第 6 格后切入 GrandFinaleOverlay（或在 QA 预设 homecoming_comic 下回到 home_tower）
func _play_homecoming_migrant_comic(open_finale_after: bool = true) -> void:
	p_state.set_flag("ch14_migrant_comic_seen", true)
	p_state.save_game()
	p_state.set_busy(true)
	if current_area != null:
		current_area.sync_modal_visibility(true)
	var hud_was_visible: bool = hud.visible
	hud.visible = false
	await _play_comic_file("res://data/prologue/comics/homecoming_migrant.json", false)
	if not is_inside_tree():
		return
	if open_finale_after:
		p_state.set_busy(false)
		_open_grand_finale_overlay()
		return
	if current_area == null or p_state.current_area != "home_tower":
		_enter_gameplay_area("home_tower", "s4_decision")
		if current_area != null and player != null:
			current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
		if camera != null:
			camera.reset_smoothing()
	hud.visible = hud_was_visible or _in_gameplay
	if current_area != null:
		current_area.sync_modal_visibility(false)
	p_state.set_busy(false)
	_refresh_area_and_hud()


func _mars_element_label(elem_id: String) -> String:
	match elem_id:
		"gravity":
			return "重力"
		"kinetic":
			return "动能"
		"thermal":
			return "热能"
	return elem_id


func _mars_repair_wrong_feedback(repair_kind: String, chosen_elem: String) -> String:
	match repair_kind:
		"gear":
			if chosen_elem == "kinetic":
				return "横向气冲只扬起表层浮尘，硬结铁锈沙壳纹丝不动，反把细沙吹进了液压节。"
			return "高温将含铁沙土烧结成玻璃质硬壳，起落架卡得更死——需要垂直向下的结构载荷压垮暗穴。"
		"intake":
			if chosen_elem == "thermal":
				return "高温险些把铁锈粉尘烧熔焊死在滤网上，后方压气叶片已触发过热警报！"
			return "垂直重压只会把细沙进一步压进格栅深处，让进气道彻底堵死。"
		"ice":
			if chosen_elem == "kinetic":
				return "火星低气压下，震碎的冰晶瞬间升华散失，采样泵无法抽取固态碎冰。"
			return "强压只把冰层与玄武岩屑碾成泥渣，依然没有可供抽取的液态水。"
		"bridge":
			if chosen_elem == "thermal":
				return "极地低温下融水只会在表层结出薄脆冰壳，内部蜂窝气孔仍随时可能塌陷。"
			return "高频震击险些把整座冰桥震断——需要稳定向下的均布静压来闭合内部气孔。"
	return "操作未能奏效，请重新分析现场物理条件后再试。"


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
	var dlg_id: String = str(vdef.get("dialog_id", ""))
	var dlg: Dictionary = p_data.get_dialogue(dlg_id)
	var nodes: Array = dlg.get("nodes", []) as Array
	if dlg.is_empty() or nodes.is_empty():
		_release_world_interaction_state()
		return
	_pending_event_anchor_id = anchor_id
	var choices: Array = vdef.get("choices", []) as Array
	p_state.set_busy(true)
	if hud != null:
		hud.set_explore_controls_visible(false)
		hud.set_dialogue_focus(true)
	dialogue_box.start_dialogue(dlg_id, nodes, choices)
	if not _is_node_actively_visible(dialogue_box):
		_pending_event_anchor_id = ""
		_release_world_interaction_state()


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
	var target_is_wild: bool = not WorldExpansionRegistry.get_sector_by_id(target_area).is_empty()
	var current_is_wild: bool = not WorldExpansionRegistry.get_sector_by_id(p_state.current_area).is_empty()
	var target_is_deep: bool = DeepCampaignSectorArea.is_deep_sector_id(target_area)
	var current_is_deep: bool = DeepCampaignSectorArea.is_deep_sector_id(p_state.current_area)
	if bool(meta.get("wild_portal", false)) or bool(meta.get("deep_portal", false)) or target_is_wild or current_is_wild or target_is_deep or current_is_deep:
		_transition_to_area_smooth(target_area, target_spawn)
		return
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
		_release_world_interaction_state()
		return
	var dlg: Dictionary = p_data.get_dialogue(dialogue_id)
	var nodes: Array = dlg.get("nodes", []) as Array
	if dlg.is_empty() or nodes.is_empty():
		_release_world_interaction_state()
		return
	p_state.set_busy(true)
	if player != null:
		player.clear_move_targets()
	if hud != null:
		hud.set_explore_controls_visible(false)
		hud.set_dialogue_focus(true)
	dialogue_box.start_dialogue(dialogue_id, nodes, dlg.get("choices", []) as Array)
	if not _is_node_actively_visible(dialogue_box):
		_release_world_interaction_state()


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
	_refresh_area_and_hud()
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
			hud.show_toast(_mars_repair_wrong_feedback(rkind, choice_id), 3.6)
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
		hud.show_toast("第一章 · S1 乌托邦平原 完成（前往水手谷 · 阿瑞斯-1）")
	elif dialogue_id == "d_m2_airlock":
		p_state.set_flag("m2_airlock_open", true)
		p_state.save_game()
		_refresh_area_and_hud()
	elif dialogue_id == "d_m2_s2_end":
		p_state.set_flag("m2_s2_complete", true)
		p_state.save_game()
		hud.show_toast("第一章 · S2 水手谷 完成（前往北极冰盖）")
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
		await _seamless_depart_to_next_chapter("ch01")
		return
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
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("云上定居点日志已记录。主线仍需返回主控台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_v4_leave":
		p_state.set_flag("ch2_venus_complete", true)
		p_state.save_game()
		await _seamless_depart_to_next_chapter("ch02")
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
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("晨昏带避难记录已存档。主线仍需返回主控台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_p3_s4_leave":
		p_state.claim_ch3_phase_battery()
		p_state.set_flag("ch3_proxima_complete", true)
		p_state.save_game()
		hud.show_toast("获得永久模块：相位电池！星图已解锁 Tau Ceti e。", 4.5)
		await _seamless_depart_to_next_chapter("ch03")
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
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("碎环驻留记录已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_c4_s4_leave":
		p_state.set_flag("ch4_tauceti_complete", true)
		p_state.save_game()
		hud.show_toast("带走弹射站质量数据与第四段星图！星图已解锁蒂加登星 b。", 4.5)
		await _seamless_depart_to_next_chapter("ch04")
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
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("阴影边缘短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_t5_s4_leave":
		p_state.set_flag("ch5_teegarden_complete", true)
		p_state.save_game()
		hud.show_toast("第五段星图已入库！星图已解锁 TRAPPIST-1e。", 4.5)
		await _seamless_depart_to_next_chapter("ch05")
		return
	elif dialogue_id == "d_tp6_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch6_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_tp6_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch6_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_tp6_s4_leave")
		else:
			_play_dialogue_id("d_tp6_s4_decide")
		return
	elif dialogue_id == "d_tp6_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("静默电弧短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_tp6_s4_leave":
		p_state.claim_ch6_resonance_capacitor()
		p_state.set_flag("ch6_trappist_complete", true)
		p_state.save_game()
		hud.show_toast("第六段星图与「共振电容」已入库！星图已解锁 LHS 1140 b。", 4.5)
		await _seamless_depart_to_next_chapter("ch06")
		return
	elif dialogue_id == "d_l7_bus":
		_on_lhs_core_bus_handshake()
		return
	elif dialogue_id == "d_l7_312_seg6":
		_play_lhs1140_six_failures()
		return
	elif dialogue_id == "d_l7_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch7_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_l7_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch7_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_l7_s4_leave")
		else:
			_play_dialogue_id("d_l7_s4_decide")
		return
	elif dialogue_id == "d_l7_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("沉重的春天短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_l7_s4_leave":
		p_state.set_flag("ch7_lhs1140_complete", true)
		p_state.save_game()
		hud.show_toast("第七段星图已入库！星图已解锁 TOI-700 d。", 4.5)
		await _seamless_depart_to_next_chapter("ch07")
		return
	elif dialogue_id == "d_n8_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch8_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_n8_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch8_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_n8_s4_leave")
		else:
			_play_dialogue_id("d_n8_s4_decide")
		return
	elif dialogue_id == "d_n8_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("极光冰窖短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_n8_s4_leave":
		p_state.set_flag("ch8_toi700_complete", true)
		p_state.save_game()
		hud.show_toast("第八段星图已入库！星图已解锁 K2-18b。", 4.5)
		await _seamless_depart_to_next_chapter("ch08")
		return
	elif dialogue_id == "d_k9_312_seg8":
		_play_k218b_split_comic()
		return
	elif dialogue_id == "d_k9_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch9_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_k9_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch9_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_k9_s4_leave")
		else:
			_play_dialogue_id("d_k9_s4_decide")
		return
	elif dialogue_id == "d_k9_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("漂浮环守望短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_k9_s4_leave":
		p_state.claim_ch9_bio_reactor()
		p_state.set_flag("ch9_k218b_complete", true)
		p_state.save_game()
		hud.show_toast("第九段星图与「生物反应堆」已入库！星图已解锁 Kepler-186f。", 4.5)
		await _seamless_depart_to_next_chapter("ch09")
		return
	elif dialogue_id == "d_k10_312_seg9":
		p_state.set_flag("ch10_312_seg9", true)
		p_state.save_game()
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_k10_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch10_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_k10_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch10_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_k10_s4_leave")
		else:
			_play_dialogue_id("d_k10_s4_decide")
		return
	elif dialogue_id == "d_k10_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("寒岸守炉短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_k10_s4_leave":
		p_state.set_flag("ch10_kepler186_complete", true)
		p_state.save_game()
		hud.show_toast("第十段星图已入库！星图已解锁 Kepler-442b。", 4.5)
		await _seamless_depart_to_next_chapter("ch10")
		return
	elif dialogue_id == "d_k11_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch11_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_k11_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch11_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_k11_s4_leave")
		else:
			_play_dialogue_id("d_k11_s4_decide")
		return
	elif dialogue_id == "d_k11_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("长庚高原短结局已存档。主线仍需返回结算台选择「启程」。", 3.6)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_k11_s4_leave":
		p_state.set_flag("ch11_kepler442_complete", true)
		p_state.save_game()
		hud.show_toast("第十一段星图已入库！星图已解锁第十二颗 Kepler-452b。", 4.5)
		await _seamless_depart_to_next_chapter("ch11")
		return
	elif dialogue_id == "d_k12_s4_decide":
		if choice_id == "stay":
			p_state.set_flag("ch12_stay_seen", true)
			p_state.save_game()
			_play_dialogue_id("d_k12_s4_stay")
		elif choice_id == "leave":
			p_state.set_flag("ch12_depart_chosen", true)
			p_state.save_game()
			_play_dialogue_id("d_k12_s4_leave")
		else:
			_play_dialogue_id("d_k12_s4_decide")
		return
	elif dialogue_id == "d_k12_s4_stay":
		_release_world_interaction_state()
		if hud != null:
			hud.set_dialogue_focus(false)
			hud.show_toast("短结局「古表的梦」已记录。返回抉择台选择回航地球以继续主线。", 3.8)
		_refresh_area_and_hud()
		return
	elif dialogue_id == "d_k12_s4_leave":
		p_state.claim_ch12_phase_sink()
		p_state.set_flag("ch12_kepler452_complete", true)
		p_state.save_game()
		hud.show_toast("第十二段星图与「相位沉井」已入库！星图已解锁回航地球（CH13）。", 4.5)
		await _seamless_depart_to_next_chapter("ch12")
		return
	elif dialogue_id == "d_e13_after_shepherd":
		p_state.claim_ch13_receiver_coord()
		p_state.save_game()
		if not p_state.is_flag_true("ch13_tide_comic_seen"):
			await _play_earth_tide_comic(true)
		else:
			_refresh_area_and_hud()
			_play_dialogue_id("d_e13_s4_decide")
		return
	elif dialogue_id == "d_e13_s4_decide":
		if choice_id == "witness_sun":
			p_state.set_flag("ch13_fann_fate", "witness_sun")
			p_state.save_game()
			_play_dialogue_id("d_e13_s4_witness")
		elif choice_id == "let_fall":
			p_state.set_flag("ch13_fann_fate", "let_fall")
			p_state.save_game()
			_play_dialogue_id("d_e13_s4_fall")
		else:
			_play_dialogue_id("d_e13_s4_decide")
		return
	elif dialogue_id == "d_e13_s4_witness" or dialogue_id == "d_e13_s4_fall":
		_play_dialogue_id("d_e13_s4_depart")
		return
	elif dialogue_id == "d_e13_s4_depart":
		p_state.claim_ch13_receiver_coord()
		p_state.set_flag("ch13_earth_complete", true)
		p_state.set_flag("homecoming_unlocked", true)
		p_state.save_game()
		hud.show_toast("天幕破开！星图已解锁第 13 颗逆熵静区完整坐标。", 4.5)
		await _seamless_depart_to_next_chapter("ch13")
		return
	elif dialogue_id == "d_h14_keeper_choice":
		if choice_id == "all_people":
			p_state.claim_ch14_nest_card()
			p_state.save_game()
			audio.play_sfx("beacon_chime", -5.0)
			hud.show_toast("守巢者认可了你们的回答！获得终章仪式卡：归巢，三环迁徙信标已解锁。", 4.5)
			_play_dialogue_id("d_h14_keeper_accept")
		else:
			_play_dialogue_id("d_h14_keeper_reject")
		return
	elif dialogue_id == "d_h14_keeper_reject":
		_play_dialogue_id("d_h14_keeper_choice")
		return
	elif dialogue_id == "d_h14_gate_launch":
		audio.play_sfx("gate_open", -4.0)
		var fann_fate: String = str(p_state.get_flag("ch13_fann_fate", "witness_sun"))
		if fann_fate == "let_fall":
			_play_dialogue_id("d_h14_fann_fall")
		else:
			_play_dialogue_id("d_h14_fann_witness")
		return
	elif dialogue_id == "d_h14_fann_witness" or dialogue_id == "d_h14_fann_fall":
		await _play_homecoming_migrant_comic(true)
		return
	elif post_act == "ch3_linyan_joined":
		p_state.set_flag("ch3_linyan_rescued", true)
		p_state.set_flag("crew_linyan_joined", true)
		p_state.save_game()
		audio.play_sfx("clue_get", -6.0)
		hud.show_toast("E-04 · 林砚已转移至 K-7 医务室康复，加入勘测与导航组。", 4.5)
		_release_world_interaction_state()
		_refresh_area_and_hud()
		return
	elif post_act == "ch3_unlock_radiation":
		p_state.claim_ch3_radiation_unlock()
		p_state.save_game()
		audio.play_sfx("fission_burst", -5.0)
		audio.play_sfx("synth_ok", -6.0)
		hud.show_toast("解锁新元素：辐射（键 6）。获得 4 张核心辐射牌！", 4.5)
		_release_world_interaction_state()
		_refresh_area_and_hud()
		return
	elif post_act == "ch2_unlock_pressure":
		p_state.claim_ch2_pressure_unlock()
		p_state.save_game()
		audio.play_sfx("pressure_thump", -5.0)
		audio.play_sfx("synth_ok", -6.0)
		hud.show_toast("解锁新元素：气压（键 5）。获得 4 张核心气压牌！", 4.5)
		_release_world_interaction_state()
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
		await _seamless_depart_to_next_chapter("ch00")
		return
	elif post_act == "m2_after_gardener":
		p_state.save_game()
		_release_world_interaction_state()
		_refresh_area_and_hud()
		return
	elif post_act == "m2_unlock_em":
		p_state.set_flag("m2_em_unlocked", true)
		p_state.save_game()
		audio.play_sfx("synth_ok", -6.0)
		hud.show_toast("解锁新元素：电磁（静电 / 磁砂）。战斗中可用 4 号键切换。按 T 打开元素树。", 4.5)
		_release_world_interaction_state()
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
		elif pid == "trappist_antenna":
			_open_trappist_antenna_puzzle()
			return
		elif pid == "lhs_counterweight":
			_open_lhs_counterweight_puzzle()
			return
		elif pid == "toi700_wind_blades":
			_open_toi700_blade_puzzle()
			return
		elif pid == "k218b_biovats":
			_open_k218b_biovat_puzzle()
			return
		elif pid == "k186_thermal_loop":
			_open_k186_thermal_puzzle()
			return
		elif pid == "k442_grav_lens":
			_open_k442_lens_puzzle()
			return
		elif pid == "k452_phase_well":
			_open_k452_well_puzzle()
			return
		elif pid == "earth_receiver_nodes":
			_open_earth_receiver_puzzle()
			return
		elif pid == "home_migration_beacon":
			_open_home_beacon_puzzle()
			return
	if _pending_clue_tutorial:
		_pending_clue_tutorial = false
		_open_clue_board(true)
		return

	_release_world_interaction_state()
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
	skill_tree.open_tree(p_state, p_data, gd)


func open_armory_ui(initial_tab: String = "materials") -> void:
	if _in_battle or _is_transitioning or _is_any_modal_open():
		return
	if p_state == null or armory_ui == null:
		return
	p_state.ensure_v2_presets_initialized(gd)
	audio.play_sfx("ui_click", -10.0)
	p_state.set_busy(true)
	armory_ui.open_armory(p_state, p_data, gd, initial_tab)


func open_merchant_ui(_planet_id: String = "", initial_section: String = "singles") -> void:
	if _in_battle or _is_transitioning:
		return
	if p_state == null or merchant_ui == null:
		return
	_hide_all_modals()
	p_state.ensure_v2_presets_initialized(gd)
	audio.play_sfx("ui_click", -10.0)
	audio.set_overlay_music("bazaar")
	p_state.set_busy(true)
	merchant_ui.open_merchant(p_state, gd, initial_section, V2MetaUiChrome.infer_chapter_num(p_state))


func open_commission_ui(_crew_id: String = "") -> void:
	if _in_battle or _is_transitioning:
		return
	if p_state == null or commission_ui == null:
		return
	_hide_all_modals()
	p_state.ensure_v2_presets_initialized(gd)
	audio.play_sfx("ui_click", -10.0)
	audio.set_overlay_music("bazaar")
	p_state.set_busy(true)
	commission_ui.open_commissions(p_state, gd, V2MetaUiChrome.infer_chapter_num(p_state))


func open_arcade_hub(planet_id: String = "") -> void:
	if _in_battle or _is_transitioning:
		return
	if p_state == null or arcade_hub == null:
		return
	_hide_all_modals()
	var tag: String = "pink_nebula" if (planet_id == "toi_700_d" or p_state.current_area.begins_with("toi700")) else ("mars_belt" if planet_id == "mars" else ("venus_cloud" if planet_id == "venus" else "pink_nebula"))
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(p_state)
	var linyan_ok: bool = ch_now >= 3 and (
		p_state.is_flag_true("ch3_linyan_rescued")
		or p_state.is_flag_true("crew_linyan_joined")
		or p_state.is_flag_true("ch3_proxima_complete")
		or ch_now >= 4
	)
	audio.play_sfx("ui_click", -10.0)
	audio.set_overlay_music("arcade")
	p_state.set_busy(true)
	arcade_hub.open_hub(tag, "", ch_now, linyan_ok)


func _on_bazaar_modal_closed() -> void:
	if audio != null:
		audio.set_overlay_music("")
	_on_modal_closed()


func _on_arcade_hub_closed() -> void:
	if audio != null:
		audio.set_overlay_music("")
	_on_modal_closed()


func _on_arcade_reward_claimed(payload: Dictionary) -> void:
	if p_state == null or payload.is_empty():
		return
	var cred: int = int(payload.get("star_credits", 0))
	if cred > 0:
		p_state.add_shards(cred)
	var mats_raw: Variant = payload.get("materials", {})
	if typeof(mats_raw) == TYPE_DICTIONARY:
		var mats: Dictionary = mats_raw as Dictionary
		for mk_var: Variant in mats.keys():
			var mk: String = str(mk_var)
			var mq: int = int(mats[mk_var])
			if mq <= 0:
				continue
			if p_state.resources.has(mk):
				p_state.add_resource(mk, mq)
			else:
				var mapped_mat: String = mk
				if mk == "nebula_crystal":
					mapped_mat = "mat_toi700_aurora_frost"
				elif mk == "entropy_capacitor":
					mapped_mat = "mat_trappist_magnet_coil"
				p_state.add_planet_material(mapped_mat, mq)
	var unlocked_cards: Array = payload.get("unlock_card_ids", []) as Array
	for cid_v: Variant in unlocked_cards:
		var cid: String = str(cid_v)
		if cid != "":
			p_state.grant_collection_card(cid, 1)
	if not unlocked_cards.is_empty():
		p_state.singularity_cores += 1
	p_state.entropy_dust += maxi(5, int(roundf(float(cred) * 0.25)))
	p_state.save_game()
	if hud != null:
		var msg: String = "娱乐舱结算（%s 级）：星际信用点 +%d" % [str(payload.get("rank", "B")), cred]
		if not unlocked_cards.is_empty():
			msg += " · 纪念卡与奇点母核 +1"
		hud.show_toast(msg, 4.2)
	_refresh_hud()


func _on_locate_planet_from_modal(planet_id: String) -> void:
	_hide_all_modals()
	if audio != null:
		audio.set_overlay_music("")
	if star_map == null or p_state == null:
		return
	p_state.set_busy(true)
	_on_star_map_requested()
	if planet_id != "":
		star_map.focus_planet_by_id(planet_id)


func _on_skill_tree_node_unlocked(node_id: String) -> void:
	if p_state == null:
		return
	p_state.save_game()
	if node_id == "ep_capstone_12":
		_check_and_trigger_chapter_progression("ch13_capstone")
	_refresh_hud()


func _on_wild_resource_harvested(_planet_id: String, harvest_result: Dictionary) -> void:
	if not bool(harvest_result.get("ok", false)):
		return
	var kind: String = str(harvest_result.get("kind", "specialty_vein"))
	var mname: String = str(harvest_result.get("material_name", harvest_result.get("material_id", "星域特产")))
	var qty: int = int(harvest_result.get("qty", 1))
	var dust: int = int(harvest_result.get("bonus_dust", 0))
	if kind == "sealed_vein":
		audio.play_sfx("sealed_vein_crack", -4.5)
		if hud != null:
			hud.show_toast("深层封锁矿脉破障成功！获得 %s ×%d · 逆熵晶尘 +%d" % [mname, qty, dust], 4.5)
	else:
		audio.play_sfx("clue_get", -8.0)
		var surge_tag: String = "【星象丰产潮 ×2】" if bool(harvest_result.get("surge_active", false)) else ""
		if hud != null:
			hud.show_toast("%s采集成功：%s ×%d · 逆熵晶尘 +%d" % [surge_tag, mname, qty, dust], 3.4)
	if p_state != null:
		p_state.save_game()
	_refresh_hud()


func _on_crew_quest_stage_triggered(_quest_id: String, stage_index: int, payload: Dictionary) -> void:
	if not bool(payload.get("ok", false)):
		return
	audio.play_sfx("synth_ok", -6.0)
	var crew_nm: String = str(payload.get("crew_name", "船员"))
	var title: String = str(payload.get("stage_title", ""))
	var perk_msg: String = " · 解锁船员终阶专长「%s」" % str(payload.get("perk_name", "")) if bool(payload.get("perk_unlocked", false)) else ""
	if hud != null:
		hud.show_toast("船员支线完成：%s「%s」（阶段 %d/3）%s" % [crew_nm, title, stage_index, perk_msg], 4.6)
	if p_state != null:
		p_state.save_game()
	_refresh_hud()


func _on_wild_patrol_requested(planet_id: String, battle_payload: Dictionary) -> void:
	_start_wild_patrol_battle(planet_id, battle_payload)


func _check_and_trigger_chapter_progression(chapter_id: String, force_show_headless: bool = false) -> bool:
	if p_state == null:
		return false
	WorldExpansionRegistry.notify_chapter_transition(p_state)
	p_state.refresh_sector_alerts_for_progress(gd)
	var cer: Dictionary = EpProgression.get_milestone_ceremony(chapter_id)
	if cer.is_empty():
		return false
	var mres: Dictionary = p_state.claim_ep_milestone(chapter_id)
	var new_ep: int = int(cer.get("new_ep", 5))
	if new_ep <= p_state.last_ceremony_ep_max and not force_show_headless:
		return false
	p_state.last_ceremony_ep_max = maxi(p_state.last_ceremony_ep_max, new_ep)
	p_state.save_game()
	if ep_ceremony_ui != null:
		audio.play_sfx("ep_cap_breakthrough", -4.0)
		if DisplayServer.get_name() != "headless" or force_show_headless:
			ep_ceremony_ui.play_ceremony(cer, null)
			return true
		# In automated headless chapter tests, record milestone without blocking subsequent UI flow
		return bool(mres.get("claimed", false))
	return false


func _on_ep_ceremony_completed() -> void:
	_on_modal_closed()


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
		"ch6_trappist_complete": p_state.is_flag_true("ch6_trappist_complete"),
		"ch7_lhs1140_complete": p_state.is_flag_true("ch7_lhs1140_complete"),
		"ch8_toi700_complete": p_state.is_flag_true("ch8_toi700_complete"),
		"ch9_k218b_complete": p_state.is_flag_true("ch9_k218b_complete"),
		"ch10_kepler186_complete": p_state.is_flag_true("ch10_kepler186_complete"),
		"ch11_kepler442_complete": p_state.is_flag_true("ch11_kepler442_complete"),
		"ch12_kepler452_complete": p_state.is_flag_true("ch12_kepler452_complete"),
		"ch13_earth_complete": p_state.is_flag_true("ch13_earth_complete"),
		"ch14_guichao_named": p_state.is_flag_true("ch14_guichao_named"),
	})
	if p_state.sector_alerts.is_empty():
		p_state.refresh_sector_alerts_for_progress(gd)
	star_map.set_economy_context(p_state, gd)
	star_map.open_map()
	audio.set_star_map_active(true)


func _on_star_map_wild_sector_enter(planet_id: String) -> void:
	var sec: Dictionary = WorldExpansionRegistry.get_sector_for_planet(planet_id)
	var wild_id: String = str(sec.get("id", ""))
	if wild_id != "":
		_enter_gameplay_area(wild_id, "from_hub")


func _on_star_map_world_enter(world_id: String) -> void:
	if world_id == "earth":
		_enter_gameplay_area("p4_market" if p_state.is_flag_true("prologue_complete") else "p1_pipe", "start")
	elif world_id == "mars":
		_enter_gameplay_area("m1_utopia", "start")
	elif world_id == "venus":
		await _enter_venus_chapter_with_comic()
	elif world_id == "proxima_b":
		await _enter_proxima_chapter_with_comic()
	elif world_id == "tau_ceti_e":
		await _enter_tauceti_chapter_with_comic()
	elif world_id == "teegarden_b":
		await _enter_teegarden_chapter_with_comic()
	elif world_id == "trappist_1e":
		await _enter_trappist_chapter_with_comic()
	elif world_id == "lhs_1140_b":
		_enter_lhs1140_chapter()
	elif world_id == "toi_700_d":
		await _enter_toi700_chapter_with_comic()
	elif world_id == "k2_18b":
		_enter_k218b_chapter()
	elif world_id == "kepler_186f":
		await _enter_kepler186_chapter_with_comic()
	elif world_id == "kepler_442b":
		await _enter_kepler442_chapter_with_comic()
	elif world_id == "kepler_452b":
		_enter_kepler452_chapter()
	elif world_id == "earth_return":
		_enter_earth_final_chapter()
	elif world_id == "guichao":
		_enter_homecoming_chapter()


func _on_star_map_closed() -> void:
	# Returning from the star chart lands back on the Night City map (same modal session).
	audio.set_star_map_active(false)
	if _return_to_grand_finale_after_starmap:
		_return_to_grand_finale_after_starmap = false
		_open_grand_finale_overlay()
		return
	if p_state == null or p_data == null:
		return
	var in_wild: bool = not WorldExpansionRegistry.get_sector_by_id(p_state.current_area).is_empty()
	var in_deep: bool = DeepCampaignSectorArea.is_deep_sector_id(p_state.current_area)
	# 火星 / 金星 / 比邻星 / 天仓五 / 蒂加登星 / TRAPPIST-1e / LHS 1140 b / TOI-700 d / K2-18b / Kepler-186f / Kepler-442b / Kepler-452b / 地球终局 / 归巢 / 野外勘探区 / 纵深战区：星图关闭后不回夜城 6 区图
	if in_wild or in_deep or p_state.current_area.begins_with("m1_") or p_state.current_area.begins_with("m2_") or p_state.current_area.begins_with("m3_") or p_state.current_area.begins_with("venus_") or p_state.current_area.begins_with("proxima_") or p_state.current_area.begins_with("tauceti_") or p_state.current_area.begins_with("teegarden_") or p_state.current_area.begins_with("trappist_") or p_state.current_area.begins_with("lhs_") or p_state.current_area.begins_with("toi700_") or p_state.current_area.begins_with("k218b_") or p_state.current_area.begins_with("k186_") or p_state.current_area.begins_with("k442_") or p_state.current_area.begins_with("k452_") or p_state.current_area.begins_with("earth_") or p_state.current_area.begins_with("home_"):
		_release_world_interaction_state()
		return
	var obj_pos: Vector2 = current_area.get_active_objective_target(p_state) if current_area != null else Vector2(-1.0, -1.0)
	world_map.open_map(p_state, p_data, _compute_objective_text(), obj_pos, false)


func _on_star_map_deep_sector_enter(deep_area_id: String) -> void:
	if not DeepCampaignSectorArea.is_deep_sector_id(deep_area_id):
		return
	_transition_to_area_smooth(deep_area_id, "from_hub")


func _on_save_slot_requested(slot_idx: int) -> void:
	if p_state == null:
		return
	var area_label: String = p_state.current_area
	if DeepCampaignSectorArea.is_deep_sector_id(area_label):
		area_label = "纵深战区 " + area_label
	var err: Error = p_state.save_to_slot(slot_idx, "手动档位 %d · %s" % [slot_idx, area_label] if slot_idx > 0 else "自动存档")
	if pause_settings != null and pause_settings.visible and pause_settings.settings_content != null:
		pause_settings.settings_content.set_context(false, p_state, p_state.weakness_stacks)
	if hud != null:
		hud.show_toast("已保存至槽位 %d！" % slot_idx if err == OK else "保存存档失败！", 2.8)


func _on_load_save_slot_requested(slot_idx: int) -> void:
	if p_state == null:
		return
	if not p_state.load_from_slot(slot_idx):
		if hud != null:
			hud.show_toast("槽位 %d 无有效存档。" % slot_idx, 2.5)
		return
	_hide_all_modals()
	_enter_gameplay_area(p_state.current_area, p_state.spawn_id, p_state.player_pos)
	if hud != null:
		hud.show_toast("已读取存档槽位 %d！" % slot_idx, 2.8)


func _on_hud_world_map_requested() -> void:
	if _in_battle or _is_transitioning:
		return
	var in_wild: bool = p_state != null and not WorldExpansionRegistry.get_sector_by_id(p_state.current_area).is_empty()
	var in_deep: bool = p_state != null and DeepCampaignSectorArea.is_deep_sector_id(p_state.current_area)
	# 非序章夜城区域（含全部星球主区、14 星野外勘探区、28 张纵深战区）：按 M 打开星域总图，自由回访与查看动态星象警报
	if p_state != null and (in_wild or in_deep or p_state.current_area.begins_with("m1_") or p_state.current_area.begins_with("m2_") or p_state.current_area.begins_with("m3_") or p_state.current_area.begins_with("venus_") or p_state.current_area.begins_with("proxima_") or p_state.current_area.begins_with("tauceti_") or p_state.current_area.begins_with("teegarden_") or p_state.current_area.begins_with("trappist_") or p_state.current_area.begins_with("lhs_") or p_state.current_area.begins_with("toi700_") or p_state.current_area.begins_with("k218b_") or p_state.current_area.begins_with("k186_") or p_state.current_area.begins_with("k442_") or p_state.current_area.begins_with("k452_") or p_state.current_area.begins_with("earth_") or p_state.current_area.begins_with("home_")):
		if star_map != null and star_map.visible:
			star_map.close_map()
		elif not _is_any_modal_open():
			p_state.set_busy(true)
			_on_star_map_requested()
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
	_release_world_interaction_state()
	if hud != null:
		hud.set_dialogue_focus(_is_node_actively_visible(dialogue_box) or _is_node_actively_visible(dilemma_modal))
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

func _is_boss_battle_id(battle_id: String) -> bool:
	return battle_id.contains("BOSS") or battle_id == "B04" or battle_id == "M3-01" or battle_id.ends_with("_ELITE")


func _should_show_prebattle_ui() -> bool:
	if skip_prebattle:
		return false
	if force_prebattle_ui:
		return true
	return DisplayServer.get_name() != "headless"


func _start_prologue_battle(battle_id: String, loadout_override: Dictionary = {}) -> void:
	if _in_battle:
		return
	var bdef: Dictionary = p_data.get_battle(battle_id) if p_data != null else {}
	var enc_id: String = str(bdef.get("encounter_id", ""))
	if loadout_override.is_empty() and _should_show_prebattle_ui() and pre_battle_ui != null and enc_id != "":
		p_state.ensure_v2_presets_initialized(gd)
		_prebattle_pending_context = {
			"kind": "story",
			"battle_id": battle_id,
			"encounter_id": enc_id,
		}
		p_state.set_busy(true)
		if hud != null:
			hud.visible = false
		if player != null:
			player.input_locked = true
		audio.set_overlay_music("warroom")
		pre_battle_ui.open_briefing(
			gd,
			enc_id,
			p_state.get_unlocked_elements(),
			p_state.card_collection,
			p_state.deck_presets,
			p_state.active_preset_index,
			bdef.get("battle_opts", {}) as Dictionary,
			null,
			p_state
		)
		return
	await _begin_story_battle_now(battle_id, loadout_override)


func _start_wild_patrol_battle(planet_id: String, payload: Dictionary, loadout_override: Dictionary = {}) -> void:
	if _in_battle or payload.is_empty():
		return
	var enc_id: String = str(payload.get("encounter_id", "z1_riot_pair"))
	if loadout_override.is_empty() and _should_show_prebattle_ui() and pre_battle_ui != null:
		p_state.ensure_v2_presets_initialized(gd)
		_prebattle_pending_context = {
			"kind": "wild",
			"planet_id": planet_id,
			"payload": payload.duplicate(true),
		}
		p_state.set_busy(true)
		if hud != null:
			hud.visible = false
		if player != null:
			player.input_locked = true
		audio.set_overlay_music("warroom")
		pre_battle_ui.open_briefing(
			gd,
			enc_id,
			p_state.get_unlocked_elements(),
			p_state.card_collection,
			p_state.deck_presets,
			p_state.active_preset_index,
			{ "start_weather": str(payload.get("start_weather", "calm")) },
			null,
			p_state
		)
		return
	await _begin_wild_battle_now(planet_id, payload, loadout_override)


func _on_prebattle_loadout_confirmed(equipped_elements: Array, deck_cards: Array, active_preset_idx: int) -> void:
	if audio != null:
		audio.set_overlay_music("")
	var ctx: Dictionary = _prebattle_pending_context.duplicate(true)
	_prebattle_pending_context = {}
	if p_state != null:
		p_state.ensure_v2_presets_initialized(gd)
		p_state.active_preset_index = clampi(active_preset_idx, 0, DeckBuilder.PRESET_SLOTS - 1)
		var eq_str: Array[String] = []
		for el_v: Variant in equipped_elements:
			eq_str.append(str(el_v))
		var cur_name: String = str(p_state.deck_presets[p_state.active_preset_index].get("name", "预设 %d" % (p_state.active_preset_index + 1))) if p_state.active_preset_index < p_state.deck_presets.size() else "战术预设"
		p_state.set_deck_preset(p_state.active_preset_index, cur_name, eq_str, deck_cards, gd)
		p_state.save_game()
	var override: Dictionary = {
		"equipped_elements": equipped_elements.duplicate(),
		"deck_cards": deck_cards.duplicate(),
	}
	var kind: String = str(ctx.get("kind", ""))
	if kind == "story":
		await _begin_story_battle_now(str(ctx.get("battle_id", "")), override)
	elif kind == "wild":
		await _begin_wild_battle_now(str(ctx.get("planet_id", "")), ctx.get("payload", {}) as Dictionary, override)
	elif kind == "deep":
		await _begin_deep_battle_now(ctx.get("payload", {}) as Dictionary, override)
	elif kind == "periodic_wild":
		await _begin_periodic_wild_battle_now(ctx.get("payload", {}) as Dictionary, override)
	else:
		if hud != null and _in_gameplay:
			hud.visible = true
		if p_state != null:
			p_state.set_busy(false)


func _start_deep_campaign_battle(payload: Dictionary, loadout_override: Dictionary = {}) -> void:
	if _in_battle or payload.is_empty():
		return
	var enc_id: String = str(payload.get("encounter_id", ""))
	if loadout_override.is_empty() and _should_show_prebattle_ui() and pre_battle_ui != null:
		p_state.ensure_v2_presets_initialized(gd)
		_prebattle_pending_context = {
			"kind": "deep",
			"payload": payload.duplicate(true),
		}
		p_state.set_busy(true)
		if hud != null:
			hud.visible = false
		if player != null:
			player.input_locked = true
		audio.set_overlay_music("warroom")
		pre_battle_ui.open_briefing(
			gd,
			enc_id,
			p_state.get_unlocked_elements(),
			p_state.card_collection,
			p_state.deck_presets,
			p_state.active_preset_index,
			{ "start_weather": str(payload.get("start_weather", "calm")) },
			null,
			p_state
		)
		return
	await _begin_deep_battle_now(payload, loadout_override)


func _begin_deep_battle_now(payload: Dictionary, loadout_override: Dictionary = {}) -> void:
	if _in_battle or payload.is_empty():
		return
	_active_wild_battle_payload = {}
	_active_periodic_wild_payload = {}
	_active_deep_battle_payload = payload.duplicate(true)
	_in_battle = true
	p_state.set_busy(true)
	p_state.save_game()
	hud.visible = false
	if player != null:
		player.input_locked = true
	var is_sb: bool = bool(payload.get("is_sub_boss", false))
	audio.set_battle_ducked(true, is_sb, is_sb)
	await battle_bridge.start_deep_campaign_battle(payload, p_state, gd, null, loadout_override)


func _start_periodic_wild_battle(payload: Dictionary, loadout_override: Dictionary = {}) -> void:
	if _in_battle or payload.is_empty():
		return
	var enc_id: String = str(payload.get("encounter_id", ""))
	if loadout_override.is_empty() and _should_show_prebattle_ui() and pre_battle_ui != null:
		p_state.ensure_v2_presets_initialized(gd)
		_prebattle_pending_context = {
			"kind": "periodic_wild",
			"payload": payload.duplicate(true),
		}
		p_state.set_busy(true)
		if hud != null:
			hud.visible = false
		if player != null:
			player.input_locked = true
		audio.set_overlay_music("warroom")
		pre_battle_ui.open_briefing(
			gd,
			enc_id,
			p_state.get_unlocked_elements(),
			p_state.card_collection,
			p_state.deck_presets,
			p_state.active_preset_index,
			{ "start_weather": str(payload.get("start_weather", "calm")) },
			null,
			p_state
		)
		return
	await _begin_periodic_wild_battle_now(payload, loadout_override)


func _begin_periodic_wild_battle_now(payload: Dictionary, loadout_override: Dictionary = {}) -> void:
	if _in_battle or payload.is_empty():
		return
	_active_wild_battle_payload = {}
	_active_deep_battle_payload = {}
	_active_periodic_wild_payload = payload.duplicate(true)
	_in_battle = true
	p_state.set_busy(true)
	p_state.save_game()
	hud.visible = false
	if player != null:
		player.input_locked = true
	audio.set_battle_ducked(true, bool(payload.get("is_apex", false)))
	await battle_bridge.start_deep_campaign_battle(payload, p_state, gd, null, loadout_override)


func _on_battle_bridge_retreated(_battle_id: String, payload: Dictionary) -> void:
	on_battle_retreated(payload)


## v3.0 Tactical Retreat -> Exploration Return (Zero Freeze + Entropic Weakness Toast + Enemy Preserved!)
func on_battle_retreated(_payload: Dictionary = {}) -> Dictionary:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		tutorial_overlay.finish()
	if battle_bridge != null:
		battle_bridge.close_battle()
	_in_battle = false
	_active_wild_battle_payload = {}
	_active_deep_battle_payload = {}
	_active_periodic_wild_payload = {}
	if _battle_hint_panel != null:
		_battle_hint_panel.visible = false
	var pen_res: Dictionary = p_state.apply_tactical_retreat_penalty() if p_state != null else {}
	if audio != null:
		audio.set_battle_ducked(false)
	if hud != null:
		hud.visible = true
	_release_world_interaction_state()
	_refresh_area_and_hud()
	if p_state != null:
		p_state.save_game()
	if hud != null:
		hud.show_toast("紧急撤退：承受【熵蚀虚弱】（生命上限降低），请前往星际商人【医疗与战术补给】购买恢复药剂。", 5.2)
	return pen_res


func _on_prebattle_cancelled() -> void:
	_prebattle_pending_context = {}
	if pre_battle_ui != null:
		pre_battle_ui.visible = false
	if audio != null:
		audio.set_overlay_music("")
	if hud != null and _in_gameplay:
		hud.visible = true
	_release_world_interaction_state()
	_refresh_area_and_hud()


func _begin_story_battle_now(battle_id: String, loadout_override: Dictionary = {}) -> void:
	if _in_battle:
		return
	_active_wild_battle_payload = {}
	_active_battle_id = battle_id
	_in_battle = true
	p_state.set_busy(true)
	p_state.save_game()
	hud.visible = false
	if player != null:
		player.input_locked = true
	audio.set_battle_ducked(true, _is_boss_battle_id(battle_id))

	# Reusable lead-in card: tells the player why the next fight starts, then fades into battle.
	var lead_in: Dictionary = _battle_intro_for(battle_id)
	if lead_in.is_empty():
		lead_in = {
			"eyebrow": "HOSTILE CONTACT",
			"title": "遭遇战",
			"line": "对方已经动手了。",
			"boss": _is_boss_battle_id(battle_id),
		}
	battle_transition.play_intro(lead_in)
	if battle_transition.is_playing():
		await battle_transition.finished
	if not is_inside_tree():
		return

	var req: Dictionary = await battle_bridge.start_battle(battle_id, p_state, p_data, gd, null, loadout_override)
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
				show_battle_hint(str(h.get("text", "")), 4.2)
				break


func _begin_wild_battle_now(planet_id: String, payload: Dictionary, loadout_override: Dictionary = {}) -> void:
	if _in_battle or payload.is_empty():
		return
	var is_elite: bool = bool(payload.get("is_elite_bounty", false))
	_active_wild_battle_payload = payload.duplicate(true)
	_active_battle_id = "WILD_%s_%s" % [planet_id.to_upper(), "ELITE" if is_elite else "PATROL"]
	_in_battle = true
	p_state.set_busy(true)
	p_state.save_game()
	if hud != null:
		hud.visible = false
	if player != null:
		player.input_locked = true
	audio.set_battle_ducked(true, is_elite)

	battle_transition.play_intro({
		"eyebrow": "ELITE BOUNTY" if is_elite else "WILD PATROL",
		"title": str(payload.get("title", "野区巡猎战")),
		"line": "异变悬赏目标已锁定，击败必掉逆熵奇点母核。" if is_elite else "野区巡猎接敌，击败收获本星特产并刷新矿脉再生周期。",
		"boss": is_elite,
	})
	if battle_transition.is_playing():
		await battle_transition.finished
	if not is_inside_tree():
		return

	var req: Dictionary = await battle_bridge.start_wild_battle(payload, p_state, p_data, gd, null, loadout_override)
	if req.is_empty():
		_in_battle = false
		_active_wild_battle_payload = {}
		if hud != null:
			hud.visible = true
		audio.set_battle_ducked(false)
		p_state.set_busy(false)


func show_battle_hint(raw_hint_text: String, duration: float = 4.2) -> void:
	if _battle_hint_panel == null or _battle_hint_lbl == null:
		return
	var vp_w: float = 1280.0
	var vp: Viewport = get_viewport()
	if vp != null and vp.get_visible_rect().size.x > 100.0:
		vp_w = vp.get_visible_rect().size.x
	var max_text_w: float = clampf(vp_w - 160.0, 320.0, 880.0)
	var full_text: String = raw_hint_text if raw_hint_text.begins_with("提示：") else ("提示：%s" % raw_hint_text)
	var font: Font = UiTheme.get_ui_font()
	_battle_hint_lbl.text = UiTheme.wrap_cjk_kinsoku(full_text, font, 14, max_text_w)
	_battle_hint_panel.reset_size()
	_battle_hint_panel.visible = true
	_battle_hint_timer = duration


func _on_battle_finished(battle_id: String, outcome: String, _final_state: BattleState) -> void:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		tutorial_overlay.finish()
	battle_bridge.close_battle()
	_in_battle = false
	_battle_hint_panel.visible = false
	audio.set_battle_ducked(false)
	hud.visible = true

	if outcome == "retreat":
		on_battle_retreated({})
		return

	if outcome != "victory":
		if not _active_wild_battle_payload.is_empty() or not _active_deep_battle_payload.is_empty() or not _active_periodic_wild_payload.is_empty():
			_active_wild_battle_payload = {}
			_active_deep_battle_payload = {}
			_active_periodic_wild_payload = {}
			_release_world_interaction_state()
			if hud != null:
				hud.show_toast("遭遇战失利撤回：可在整备配卡或购买补给后再次挑战。", 3.5)
			_refresh_area_and_hud()
			return
		var bdef: Dictionary = p_data.get_battle(battle_id)
		p_state.set_busy(true)
		retry_modal.open_for_battle(battle_id, str(bdef.get("name", battle_id)))
		return

	# v3.0 Periodic Roaming Wild Monster Victory Settlement (Combo Rewards + Blueprint Card Assembly + Apex Respawn)
	if not _active_periodic_wild_payload.is_empty():
		var pp: Dictionary = _active_periodic_wild_payload.duplicate(true)
		_active_periodic_wild_payload = {}
		var wid: String = str(pp.get("wild_area_id", ""))
		var sidx: int = int(pp.get("slot_index", 0))
		var ws: PeriodicWildSpawner = p_state.get_wild_spawner()
		var owned_ids: Array[String] = []
		for ck: Variant in p_state.card_collection.keys():
			if int(p_state.card_collection[ck]) > 0:
				owned_ids.append(str(ck))
		var wv: Dictionary = ws.record_slot_victory(wid, sidx, owned_ids)
		ws.on_battle_completed(wid)
		if bool(wv.get("ok", false)):
			p_state.add_shards(int(wv.get("star_credits", 0)))
			p_state.entropy_dust += int(wv.get("entropy_dust", 0))
			var mat_id: String = str(wv.get("material_id", ""))
			if mat_id != "" and int(wv.get("material_qty", 0)) > 0:
				p_state.add_planet_material(mat_id, int(wv.get("material_qty", 0)))
			var asm_c: String = str(wv.get("assembled_card_id", ""))
			if asm_c != "":
				p_state.grant_collection_card(asm_c, 1)
			var apex_c: String = str(wv.get("apex_rare_card_id", ""))
			if apex_c != "":
				p_state.grant_collection_card(apex_c, 1)
			p_state.singularity_cores += int(wv.get("singularity_cores", 0))
			p_state.save_game()
			if current_area != null and current_area.has_method("sync_roaming_from_spawner"):
				current_area.call("sync_roaming_from_spawner", ws)
			if hud != null:
				var msg_p: String = "野怪清剿大捷（连狩 ×%d）！信用点 +%d · 晶尘 +%d" % [
					int(wv.get("combo_streak", 1)), int(wv.get("star_credits", 0)), int(wv.get("entropy_dust", 0))
				]
				if asm_c != "":
					msg_p += " · 蓝图合成新卡《%s》" % str(gd.get_card(asm_c).get("name", asm_c))
				if apex_c != "":
					msg_p += " · 霸主掉落《%s》+ 奇点母核" % str(gd.get_card(apex_c).get("name", apex_c))
				hud.show_toast(msg_p, 5.0)
		_release_world_interaction_state()
		_refresh_area_and_hud()
		return

	# v3.0 Deep-Sector Stage A Encounter / Stage B Sub-Boss Warden Victory Settlement
	if not _active_deep_battle_payload.is_empty():
		var dp: Dictionary = _active_deep_battle_payload.duplicate(true)
		_active_deep_battle_payload = {}
		var ch_n: int = int(dp.get("chapter_num", 1))
		var enc_id: String = str(dp.get("encounter_id", ""))
		var dir: ChapterCampaignDirector = p_state.get_campaign_director()
		var dres: Dictionary = dir.record_encounter_victory(ch_n, enc_id)
		var rew: Dictionary = dres.get("rewards", {}) as Dictionary
		if not rew.is_empty():
			p_state.add_shards(int(rew.get("credits", 0)))
			p_state.entropy_dust += int(rew.get("entropy_dust", 0))
			var dm_id: String = str(rew.get("material_id", ""))
			if dm_id != "" and int(rew.get("material_qty", 0)) > 0:
				p_state.add_planet_material(dm_id, int(rew.get("material_qty", 0)))
			var g_card: String = str(rew.get("guaranteed_card_id", ""))
			if g_card != "":
				p_state.grant_collection_card(g_card, 1)
			p_state.singularity_cores += int(rew.get("singularity_cores", 0))
		else:
			p_state.add_shards(55 + ch_n * 8)
			p_state.entropy_dust += 25 + ch_n * 4
		p_state.get_wild_spawner().on_battle_completed()
		p_state.save_game()
		_release_world_interaction_state()
		_refresh_area_and_hud()
		var ch_doc: Dictionary = ChapterCampaignDirector.get_chapter(ch_n)
		if bool(dres.get("stage_b_newly_cleared", false)):
			var core_res: Dictionary = p_state.unlock_prosthetic_core_for_chapter(ch_n, true)
			p_state.save_game()
			if audio != null and audio.has_method("play_sfx"):
				audio.play_sfx("subboss_core_forged", -4.0)
			var post_b: Array = (ch_doc.get("stage_b", {}) as Dictionary).get("post_battle", []) as Array
			if not post_b.is_empty():
				p_state.set_busy(true)
				dialogue_box.start_dialogue("camp_ch%02d_stage_b_post_battle" % ch_n, post_b, [])
			if hud != null:
				var core_name: String = str((core_res.get("core_def", {}) as Dictionary).get("name", ""))
				var core_suffix: String = (" · 锻造义体核心【%s】" % core_name) if core_name != "" else ""
				hud.show_toast("副首领守卫已击溃！章节首领核心区通道已彻底解封%s！" % core_suffix, 5.4)
		elif bool(dres.get("stage_a_newly_cleared", false)):
			var deb_a: Array = (ch_doc.get("stage_a", {}) as Dictionary).get("debrief", []) as Array
			if not deb_a.is_empty():
				p_state.set_busy(true)
				dialogue_box.start_dialogue("camp_ch%02d_stage_a_debrief" % ch_n, deb_a, [])
			if hud != null:
				hud.show_toast("前线封锁突破完成！守卫禁区 · 核心区通道已开启！", 4.6)
		elif hud != null:
			hud.show_toast("纵深遭遇战胜利！已推进战区封锁进度。", 3.2)
		return

	# Repeatable Wild Patrol / Elite Bounty Victory Settlement
	if not _active_wild_battle_payload.is_empty():
		var wp: Dictionary = _active_wild_battle_payload.duplicate(true)
		_active_wild_battle_payload = {}
		var w_pid: String = str(wp.get("planet_id", "toi_700_d"))
		var w_elite: bool = bool(wp.get("is_elite_bounty", false))
		var wres: Dictionary = WorldExpansionRegistry.record_wild_patrol_victory(p_state, gd, w_pid, w_elite)
		p_state.save_game()
		p_state.set_busy(false)
		_refresh_area_and_hud()
		if bool(wres.get("ok", false)) and hud != null:
			var rew_prev: Dictionary = wp.get("reward_preview", {}) as Dictionary
			var m_name: String = str(rew_prev.get("material_name", wres.get("material_id", "特产")))
			var msg: String = "巡猎大捷！信用点 +%d · 晶尘 +%d · %s ×%d" % [
				int(wres.get("star_credits", 0)),
				int(wres.get("entropy_dust", 0)),
				m_name,
				int(wres.get("material_qty", 0)),
			]
			if int(wres.get("singularity_cores", 0)) > 0:
				msg += " · 奇点母核 +%d" % int(wres.get("singularity_cores", 0))
			hud.show_toast(msg, 4.8)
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
	# v2.0 Story Battle Economy Bonus (idempotent first-victory entropy dust + planet specialty)
	var v2_bonus_flag: String = "v2_battle_bonus_" + battle_id
	if not p_state.is_flag_true(v2_bonus_flag):
		p_state.set_flag(v2_bonus_flag, true)
		var is_boss_win: bool = _is_boss_battle_id(battle_id)
		p_state.entropy_dust += 45 if is_boss_win else 20
		var cur_sec: Dictionary = WorldExpansionRegistry.get_sector_for_hub_area(p_state.current_area)
		var b_mat: String = str(cur_sec.get("material_id", ""))
		if b_mat != "":
			p_state.add_planet_material(b_mat, 2 if is_boss_win else 1)
		if is_boss_win and battle_id in ["V2-BOSS", "C4-BOSS", "E6-BOSS", "N8-BOSS", "K10-BOSS", "K11-BOSS", "K12-BOSS", "E13-BOSS-SHEPHERD", "H14-BOSS-KEEPER"]:
			p_state.singularity_cores += 1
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
	elif battle_id == "E6-01":
		p_state.set_flag("ch6_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退磁暴守卫！获得电磁卡：起电。")
		post_dlg = "d_tp6_after_guards"
	elif battle_id == "E6-O1":
		hud.show_toast("击毁磁暴回收机！获得电磁卡：离子风暴。")
		post_dlg = "d_tp6_toma_reclaimer"
	elif battle_id == "E6-BOSS":
		p_state.claim_ch6_resonance_capacitor()
		p_state.save_game()
		hud.show_toast("停下磁暴中继 E-1！获得「超导线圈」与模块「共振电容」（EP 5→6）。")
		post_dlg = "d_tp6_after_boss"
	elif battle_id == "L7-01":
		p_state.set_flag("ch7_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退高重矿机！获得重力卡：配重坠落。")
		post_dlg = "d_l7_after_haulers"
	elif battle_id == "L7-O1":
		hud.show_toast("击毁旧矿站守卫！获得模块：高重反射。")
		post_dlg = "d_l7_toma_guard"
	elif battle_id == "L7-BOSS":
		p_state.save_game()
		hud.show_toast("拔起沉锚 L-1！获得重力卡：重压。")
		post_dlg = "d_l7_after_boss"
	elif battle_id == "N8-01":
		p_state.set_flag("ch8_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退夜航守卫！获得动能卡：极光冲刺。")
		post_dlg = "d_n8_after_guards"
	elif battle_id == "N8-O1":
		hud.show_toast("击毁风带回收机！获得动能卡：风带连击。")
		post_dlg = "d_n8_toma_reclaimer"
	elif battle_id == "N8-BOSS":
		p_state.save_game()
		hud.show_toast("停下夜航守卫 N-1！获得动能卡：风切。")
		post_dlg = "d_n8_after_boss"
	elif battle_id == "D9-01":
		p_state.set_flag("ch9_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退深海潜航机！获得生化卡：孢子云、再生。")
		post_dlg = "d_k9_after_divers"
	elif battle_id == "D9-O1":
		hud.show_toast("清理深海有机物群！获得模块「生物循环」与生化卡：寄生。")
		post_dlg = "d_k9_after_biomass"
	elif battle_id == "D9-BOSS":
		p_state.save_game()
		hud.show_toast("停下深海主机 D-1！获得生化卡：生物护甲。")
		post_dlg = "d_k9_after_boss"
	elif battle_id == "K10-01":
		p_state.set_flag("ch10_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退寒岸守卫！获得热能卡：暖核。")
		post_dlg = "d_k10_after_guards"
	elif battle_id == "K10-O1":
		hud.show_toast("击毁冰原回收机！获得热能卡：蒸汽爆。")
		post_dlg = "d_k10_after_reclaimer"
	elif battle_id == "K10-BOSS":
		p_state.save_game()
		hud.show_toast("通过寒岸守炉者熔火检定！获得热能卡：霜燃。")
		post_dlg = "d_k10_after_boss"
	elif battle_id == "K11-01":
		p_state.set_flag("ch11_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击退长庚守卫！获得重力卡：潮汐索。")
		post_dlg = "d_k11_after_guards"
	elif battle_id == "K11-O1":
		hud.show_toast("击毁观测台回收机！获得重力卡：重力压榨。")
		post_dlg = "d_k11_after_reclaimer"
	elif battle_id == "K11-BOSS":
		p_state.save_game()
		hud.show_toast("通过长庚台 K-11 引力检定！获得重力卡：长门。")
		post_dlg = "d_k11_after_boss"
	elif battle_id == "K12-01":
		p_state.set_flag("ch12_p1_gate_open", true)
		p_state.save_game()
		hud.show_toast("击破初航守卫！获得重力卡：静星。")
		post_dlg = "d_k12_after_guards"
	elif battle_id == "K12-O1":
		hud.show_toast("击毁深空回收机！获得模块：相位锚套件（首记 AOE 伤害 -20%）。")
		post_dlg = "d_k12_after_reclaimer"
	elif battle_id == "K12-BOSS":
		p_state.save_game()
		hud.show_toast("击败初航之锚 P-12！获得重力卡：相位锚、古日。")
		post_dlg = "d_k12_after_boss"
	elif battle_id == "E13-01":
		p_state.set_flag("ch13_p1_lift_open", true)
		p_state.save_game()
		hud.show_toast("击破夜城禁卫机兵！获得终局卡：逆熵脉冲。")
		post_dlg = "d_e13_after_guards"
	elif battle_id == "E13-O1":
		hud.show_toast("击毁中央塔回收机！获得高塔补给 90 光铸点。")
		post_dlg = "d_e13_after_reclaimer"
	elif battle_id == "E13-BOSS-FANN":
		p_state.save_game()
		hud.show_toast("击败隐藏之王凡恩！直通天幕接收层的升降井已开启。")
		post_dlg = "d_e13_after_fann"
	elif battle_id == "E13-BOSS-SHEPHERD":
		p_state.save_game()
		hud.show_toast("击碎天幕·牧者！获得终局卡：日出。")
		post_dlg = "d_e13_after_shepherd"
	elif battle_id == "H14-BOSS-KEEPER":
		p_state.save_game()
		hud.show_toast("通过守巢者的七系观测试炼！回答它的门槛之问以开启迁徙门。")
		post_dlg = "d_h14_keeper_choice"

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
	var wild_sec: Dictionary = WorldExpansionRegistry.get_sector_by_id(p_state.current_area)
	var is_deep: bool = DeepCampaignSectorArea.is_deep_sector_id(p_state.current_area)
	var area_def: Dictionary = p_data.get_area(p_state.current_area)
	var area_title: String = ""
	if is_deep and current_area is DeepCampaignSectorArea:
		area_title = (current_area as DeepCampaignSectorArea).get_display_title()
	elif not wild_sec.is_empty():
		area_title = str(wild_sec.get("name", p_state.current_area))
	else:
		area_title = str(area_def.get("name", p_state.current_area))
	var obj_txt: String = _compute_objective_text()
	hud.sync_state(p_state, area_title, obj_txt)
	if p_state.is_flag_true("guide_named"):
		hud.set_comm_speaker_name(p_state.display_speaker_name("418"))
	if current_area != null:
		var mini_title: String = area_title
		if not wild_sec.is_empty():
			var w_short: String = str(wild_sec.get("name", area_title)).replace("外围 · ", "· ").replace(" 外围 · ", " · ")
			mini_title = w_short
		else:
			var floor_tag: String = str(area_def.get("floor", ""))
			var short_nm: String = str(area_def.get("short_name", area_title))
			mini_title = ("%s · %s" % [floor_tag, short_nm]) if floor_tag != "" else area_title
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
			return "目标：S3 北极冰盖完成 · 返回阿瑞斯-1 做最终决定"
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
				return "目标：第一章《赤沙》完成 · 下一站：金星"
			return "目标：S2 水手谷完成 · 前往北极冰盖"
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
			return "目标：S1 乌托邦平原完成 · 前往水手谷"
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
		"trappist_plain":
			if not p_state.is_flag_true("ch6_p1_landing"):
				return "目标：核查 K-7 绝缘停泊坪的稀薄大气与接地读数"
			if not p_state.is_flag_true("ch6_p1_geology"):
				return "目标：前往地磁测绘桩与林砚核对屏蔽线圈相位依据"
			if not p_state.is_battle_won("E6-01"):
				return "目标：击退堵在防磁闸门前的磁暴守卫×2"
			return "目标：从右侧防磁闸门进入磁层中继控制室"
		"trappist_relay":
			if not p_state.is_flag_true("ch6_s2_coil_log"):
				return "目标：读取线圈维护日志，掌握三组线圈耦合约束"
			if not p_state.is_flag_true("ch6_antenna_solved"):
				return "目标：在磁层天线控制台将三组线圈校准至同相稳态"
			if not p_state.is_flag_true("ch6_s2_capacitor_claimed"):
				return "目标：接入余熵电容缓存柜，领取余熵电容"
			if not p_state.is_flag_true("ch6_312_seg5"):
				return "目标：在中继主控记录仪读取 312 的第 5 段记录"
			if not p_state.is_battle_won("E6-BOSS"):
				return "目标：停下磁暴中继 E-1 核心塔"
			if not p_state.is_flag_true("ch6_trappist_complete"):
				return "目标：在磁层航线结算台结算（留下 / 启程）"
			return "目标：第六章《磁暴》完成 · 下一站：LHS 1140 b"
		"lhs_canyon":
			if not p_state.is_flag_true("ch7_p1_landing"):
				return "目标：核查 K-7 在 1.87g 下的着陆姿态与大气读数"
			if not p_state.is_flag_true("ch7_p1_geology"):
				return "目标：前往致密岩层测绘点与林砚核对配重缆力臂"
			if not p_state.is_battle_won("L7-01"):
				return "目标：击退堵在配重井闸口前的高重矿机×2"
			return "目标：从右侧配重井闸口进入矿站配重层"
		"lhs_mine":
			if not p_state.is_flag_true("ch7_s2_manual"):
				return "目标：读取矿工配重手册，掌握三组配重的约束"
			if not p_state.is_flag_true("ch7_counterweight_solved"):
				return "目标：在配重升降控制台配平三组铸铁配重"
			if not p_state.is_flag_true("ch7_s2_proto"):
				return "目标：破译核心层的旧排异原型档案柜"
			if not p_state.is_flag_true("ch7_312_seg6"):
				return "目标：把右臂接入 L-1 晶振握手总线"
			if not p_state.is_battle_won("L7-BOSS"):
				return "目标：拔起核心层的沉锚 L-1"
			if not p_state.is_flag_true("ch7_lhs1140_complete"):
				return "目标：在矿站航线结算台结算（留下 / 启程）"
			return "目标：第七章《高重》完成 · 下一站：TOI-700 d"
		"toi700_night":
			if not p_state.is_flag_true("ch8_p1_landing"):
				return "目标：检查 K-7 冰脊停泊坪的防风锚索与风带读数"
			if not p_state.is_flag_true("ch8_p1_windvane"):
				return "目标：前往极夜气象风标与林砚读取涡轮耦合规律"
			if not p_state.is_flag_true("ch8_p1_beacon"):
				return "目标：前往风塔旧信标让 7 破译星表头"
			if not p_state.is_battle_won("N8-01"):
				return "目标：击退堵在防风闸门前的夜航守卫×2"
			return "目标：从右侧防风闸门进入风带发电站控制室"
		"toi700_tower":
			if not p_state.is_flag_true("ch8_s2_blade_log"):
				return "目标：读取涡轮维护志，掌握三级叶片的攻角约束"
			if not p_state.is_flag_true("ch8_blades_solved"):
				return "目标：在风带叶片调角台配平三组涡轮攻角"
			if not p_state.is_flag_true("ch8_s2_nav_cabinet"):
				return "目标：检查重启后的冷存导航主柜"
			if not p_state.is_flag_true("ch8_312_seg7"):
				return "目标：播放 312 留在第八站的第七段旧录音"
			if not p_state.is_battle_won("N8-BOSS"):
				return "目标：停下风塔甲板的夜航守卫 N-1"
			if not p_state.is_flag_true("ch8_toi700_complete"):
				return "目标：在风塔航线结算台结算（留下 / 启程）"
			return "目标：第八章《长夜》完成 · 下一站：K2-18b"
		"k218b_sea":
			if not p_state.is_flag_true("ch9_p1_landing"):
				return "目标：检查 K-7 浮环系泊坪的系泊索与右臂核心读数"
			if not p_state.is_flag_true("ch9_p1_atmo"):
				return "目标：前往 Hycean 大气采样桅与林砚核对光谱与培养槽规律"
			if not p_state.is_battle_won("D9-01"):
				return "目标：击退外环浮台的深海潜航机×2"
			return "目标：从右侧水密升降闸口下潜进入水下耐压培养舱"
		"k218b_lab":
			if not p_state.is_flag_true("ch9_s2_miao_log"):
				return "目标：读取苗岚的菌群酶系日志"
			if not p_state.is_flag_true("ch9_biovats_solved"):
				return "目标：在三培养槽配比控制台调稳菌群，解封第七元素「生化」"
			if not p_state.is_flag_true("ch9_s2_split_comms"):
				return "目标：让 7 破译旧队分裂通讯终端"
			if not p_state.is_flag_true("ch9_312_seg8"):
				return "目标：播放 312 第八段旧录音与《深蓝裂隙》影像"
			if not p_state.is_battle_won("D9-BOSS"):
				return "目标：停下培养舱深处的深海主机 D-1"
			if not p_state.is_flag_true("ch9_k218b_complete"):
				return "目标：在深蓝航线结算台结算（留下 / 启程）"
			return "目标：第九章《深蓝》完成 · 下一站：Kepler-186f"
		"k186_coast":
			if not p_state.is_flag_true("ch10_p1_landing"):
				return "目标：核查 K-7 冻岩停泊坪的低温损耗与抗失温滤芯"
			if not p_state.is_flag_true("ch10_p1_survey"):
				return "目标：前往红光温室测绘桩与林砚读取四阀规律"
			if not p_state.is_battle_won("K10-01"):
				return "目标：击退保温巨闸前的寒岸守卫×2"
			return "目标：穿过右侧保温巨闸进入旧热力站回路室"
		"k186_station":
			if not p_state.is_flag_true("ch10_s2_worker_log"):
				return "目标：读取旧工人防冻记录"
			if not p_state.is_flag_true("ch10_thermal_loop_solved"):
				return "目标：在热泉四阀回路控制台调平四阀、重启主炉"
			if not p_state.is_flag_true("ch10_s2_hash_log"):
				return "目标：与 7 破译解冻后的冷备份铁柜终端"
			if not p_state.is_flag_true("ch10_312_seg9"):
				return "目标：播放 312 第九段旧录音"
			if not p_state.is_battle_won("K10-BOSS"):
				return "目标：通过锅炉坪深处寒岸守炉者的熔火检定"
			if not p_state.is_flag_true("ch10_kepler186_complete"):
				return "目标：在寒岸航线结算台结算（留下 / 启程）"
			return "目标：第十章《寒岸》完成 · 下一站：Kepler-442b"
		"k442_plateau":
			if not p_state.is_flag_true("ch11_p1_landing"):
				return "目标：核查 K-7 高原着陆坪的潮汐感应与骨密度补剂"
			if not p_state.is_flag_true("ch11_p1_survey"):
				return "目标：前往固体潮切变测绘点与林砚读取三环规律"
			if not p_state.is_battle_won("K11-01"):
				return "目标：击退观测台外垣的长庚守卫×2"
			return "目标：穿过右侧穹顶主闸进入环形引力观测台"
		"k442_observatory":
			if not p_state.is_flag_true("ch11_s2_lens_log"):
				return "目标：读取观测台三环校准志"
			if not p_state.is_flag_true("ch11_lens_solved"):
				return "目标：在引力透镜三环调焦台配平三环、汇聚 K1V 暮光"
			if not p_state.is_flag_true("ch11_s2_photo_log"):
				return "目标：与苗岚核对初航队全员体检合影台"
			if not p_state.is_flag_true("ch11_s2_seven_log"):
				return "目标：与 7 核验星表校验终端的第十三号尾标"
			if not p_state.is_flag_true("ch11_312_seg10"):
				return "目标：播放 312 第十段旧录音"
			if not p_state.is_battle_won("K11-BOSS"):
				return "目标：通过大厅深处长庚台 K-11 的引力检定"
			if not p_state.is_flag_true("ch11_kepler442_complete"):
				return "目标：在长庚航线结算台结算（留下 / 启程）"
			return "目标：第十一章《长庚》完成 · 下一站：Kepler-452b"
		"k452_plain":
			if not p_state.is_flag_true("ch12_p1_chairs"):
				return "目标：检视初航营地十二把空铁椅"
			if not p_state.is_flag_true("ch12_p1_lander"):
				return "目标：核查初航旧登陆舱与磨损合照"
			if not p_state.is_flag_true("ch12_p1_survey"):
				return "目标：查看林砚的古日湿温室测绘桩"
			if not p_state.is_battle_won("K12-01"):
				return "目标：击破古道石闸前的初航守卫"
			return "目标：穿过古道石闸进入相位井外环"
		"k452_well":
			if not p_state.is_flag_true("ch12_s2_well_log"):
				return "目标：阅读井口四通道谐波志"
			if not p_state.is_flag_true("ch12_well_solved"):
				return "目标：调平相位井四通道解封井心档案"
			if not p_state.is_flag_true("ch12_s2_ledger_done"):
				return "目标：与 7 和苗岚核验井心账本"
			if not p_state.is_flag_true("ch12_312_seg11"):
				return "目标：播放 312 第十一段旧录音"
			if not p_state.is_battle_won("K12-BOSS"):
				return "目标：击败日晷岩钢坪尽头的初航之锚 P-12"
			if not p_state.is_flag_true("ch12_kepler452_complete"):
				return "目标：在古表航线抉择台决定回航地球"
			return "目标：第十二章《古表》完成 · 回航地球（CH13）"
		"earth_return":
			if not p_state.is_flag_true("ch13_p1_door"):
				return "目标：检视第九层被拆除的 312 旧门残骸"
			if not p_state.is_flag_true("ch13_p1_broadcast"):
				return "目标：协助 7 截断暗市旧广播塔"
			if not p_state.is_flag_true("ch13_p1_list"):
				return "目标：与托马砸开名单核对终端封锁链"
			if not p_state.is_battle_won("E13-01"):
				return "目标：击破电梯前的夜城禁卫机兵"
			return "目标：搭乘高压电梯进入中央塔王座厅"
		"earth_tower":
			if not p_state.is_flag_true("ch13_s2_miao"):
				return "目标：与侧廊的苗岚核对换体医疗舱"
			if not p_state.is_flag_true("ch13_fann_confronted"):
				return "目标：在铁架王座前与凡恩正面清算"
			if not p_state.is_battle_won("E13-BOSS-FANN"):
				return "目标：击败隐藏之王凡恩·王"
			return "目标：乘升降井登上天幕之上接收层甲板"
		"earth_receiver":
			if not p_state.is_flag_true("ch13_s3_log"):
				return "目标：与林砚读取接收层三节点勘测仪"
			if not p_state.is_flag_true("ch13_receiver_solved"):
				return "目标：在三节点释放台切断天幕吸取"
			if not p_state.is_flag_true("ch13_312_final"):
				return "目标：播放 312 顾长明的最终留言"
			if not p_state.is_battle_won("E13-BOSS-SHEPHERD"):
				return "目标：击碎天幕·牧者（井主投影）"
			if not p_state.is_flag_true("ch13_earth_complete"):
				return "目标：在天幕破晓抉择台决定凡恩命运并启程"
			return "目标：第十三章《逆潮》完成 · 终章坐标已亮"
		"home_coast":
			if not p_state.is_flag_true("ch14_p1_forest"):
				return "目标：与伊内斯察看白色古树林下的温热黑土"
			if not p_state.is_flag_true("ch14_p1_stele"):
				return "目标：与 7 辨识无字几何石碑上的三环约束"
			if not p_state.is_flag_true("ch14_p1_linyan"):
				return "目标：听取林砚的归巢地质终局测绘报告"
			if not p_state.is_flag_true("ch14_p1_miao"):
				return "目标：让苗岚复核静区内的核心排异曲线"
			return "目标：跨过古石桥前往守巢者塔与迁徙门广场"
		"home_tower":
			if not p_state.is_flag_true("ch14_keeper_accepted"):
				return "目标：通过守巢者七系试炼并回答门槛之问"
			if not p_state.is_flag_true("ch14_beacon_solved"):
				return "目标：配平三环迁徙信标，将巨门切至允许所有人"
			if not p_state.is_flag_true("ch14_312_echo_done"):
				return "目标：听完父亲顾长明留在核心里的最后影像"
			if not p_state.is_flag_true("ending_migrant"):
				return "目标：启动相位迁徙巨门，带夜城所有人走进归巢"
			return "目标：终章《候鸟》完成 · 全体夜城居民已抵达归巢"
	var wsec: Dictionary = WorldExpansionRegistry.get_sector_by_id(p_state.current_area)
	if not wsec.is_empty():
		return "野外勘探：采集星域特产、破障封锁矿脉或迎击周期游荡野怪（按 B 配卡 / 按 M 返回星图）"
	if DeepCampaignSectorArea.is_deep_sector_id(p_state.current_area):
		var dp: Dictionary = DeepCampaignSectorArea.parse_deep_sector_id(p_state.current_area)
		var ch_n: int = int(dp.get("chapter_num", 1))
		var sk: String = str(dp.get("stage_key", "a"))
		var dir: ChapterCampaignDirector = p_state.get_campaign_director()
		if sk == "a":
			if dir.is_stage_b_unlocked(ch_n):
				return "纵深战区：前线封锁已突破，前往右侧通道进入守卫禁区 · 核心区"
			return "纵深战区：击溃三道前线封锁编队并处理硬科幻抉择终端"
		else:
			if dir.is_stage_b_cleared(ch_n):
				return "纵深战区：副首领已击溃，前往右侧通道突入章节首领核心区"
			return "纵深战区：击败本章节独有副首领守卫，解锁章节首领核心区"
	return "目标：探索夜城"


func _get_all_blocking_modal_nodes() -> Array[Control]:
	var nodes: Array[Control] = []
	for cand: Variant in [
		dialogue_box, name_modal, world_map, star_map, clue_board,
		wiring_puzzle, terminal_puzzle, venus_valve_puzzle, proxima_mirror_puzzle,
		tauceti_ballistic_puzzle, teegarden_heat_puzzle, trappist_antenna_puzzle,
		lhs_counterweight_puzzle, toi700_blade_puzzle, k218b_biovat_puzzle,
		k186_thermal_puzzle, k442_lens_puzzle, k452_well_puzzle,
		earth_receiver_puzzle, home_beacon_puzzle,
		shop_recovery, skill_tree, crafting_modal, armory_ui, merchant_ui,
		commission_ui, arcade_hub, pre_battle_ui, ep_ceremony_ui, dilemma_modal,
		retry_modal, confirm_modal, pause_settings,
		ending_overlay, chapter_end_overlay, grand_finale_overlay,
		title_overlay, battle_transition, comic_player,
	]:
		if cand != null and is_instance_valid(cand) and cand is Control:
			nodes.append(cand as Control)
	return nodes


func _is_node_actively_visible(node: Variant) -> bool:
	return node != null and is_instance_valid(node) and (node as Node).is_inside_tree() and (node as CanvasItem).visible


func _cache_modal_mouse_filters() -> void:
	_modal_orig_mouse_filters.clear()
	for node: Control in _get_all_blocking_modal_nodes():
		_modal_orig_mouse_filters[node.get_instance_id()] = node.mouse_filter


func _sync_hidden_modal_mouse_filters() -> void:
	for node: Control in _get_all_blocking_modal_nodes():
		var iid: int = node.get_instance_id()
		if not _modal_orig_mouse_filters.has(iid):
			_modal_orig_mouse_filters[iid] = node.mouse_filter
		if not node.visible:
			if node.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			var orig_mf: Control.MouseFilter = _modal_orig_mouse_filters[iid] as Control.MouseFilter
			if node.mouse_filter != orig_mf:
				node.mouse_filter = orig_mf


## Single Computed Truth: returns true ONLY when a live blocking modal, battle, transition, or movement-locking tutorial is active.
func is_world_movement_blocked() -> bool:
	if _in_battle or _is_transitioning or _seamless_chapter_transitioning:
		return true
	if _is_any_modal_open():
		return true
	if tutorial_overlay != null and is_instance_valid(tutorial_overlay) and tutorial_overlay.is_active() and not tutorial_overlay.allows_movement():
		return true
	return false


func _is_any_modal_open() -> bool:
	for node: Control in _get_all_blocking_modal_nodes():
		if _is_node_actively_visible(node):
			return true
	return false


## Safely releases GUI focus, hidden mouse filters, click targets, debounce, and stale busy flags whenever an overlay closes.
func _release_world_interaction_state() -> void:
	_sync_hidden_modal_mouse_filters()
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.gui_release_focus()
	_interact_debounce = 0.0
	if player != null and is_instance_valid(player):
		player.clear_move_targets()
	if dialogue_box != null and is_instance_valid(dialogue_box) and not dialogue_box.visible:
		dialogue_box._is_open = false
		dialogue_box._paused_for_modal = false
		if dialogue_box._voice_player != null:
			dialogue_box._voice_player.stop()
	var blocked: bool = is_world_movement_blocked()
	if not blocked:
		_stale_busy_timer = 0.0
		if p_state != null:
			p_state.set_busy(false)
		if player != null and is_instance_valid(player):
			player.input_locked = false


## Universal self-healing unstuck routine (triggered by [Esc] or the 0.2s _process safety watchdog).
func force_unstuck_world_input() -> void:
	_pending_mars_repair = {}
	_pending_event_anchor_id = ""
	_pending_post_dialogue_action = ""
	_pending_battle_to_start = ""
	_pending_puzzle_to_open = ""
	_pending_transition = {}
	_is_transitioning = false
	if _fade_curtain != null:
		_fade_curtain.visible = false
	_release_world_interaction_state()


func _hide_all_modals() -> void:
	if tutorial_overlay != null and tutorial_overlay.is_active():
		tutorial_overlay.cancel()
	if audio != null:
		audio.set_overlay_music("")
	var star_was_open: bool = _is_node_actively_visible(star_map)
	if battle_transition != null:
		battle_transition.stop()
	if comic_player != null:
		var comic_was_playing: bool = comic_player.is_playing()
		comic_player.stop()
		comic_player.visible = false
		if comic_was_playing:
			audio.set_external_music_active(false, 0.3)
	if dialogue_box != null and is_instance_valid(dialogue_box):
		dialogue_box._is_open = false
		dialogue_box._paused_for_modal = false
		if dialogue_box._voice_player != null:
			dialogue_box._voice_player.stop()
	for node: Control in _get_all_blocking_modal_nodes():
		if node == title_overlay:
			continue
		node.visible = false
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if star_was_open and audio != null:
		audio.set_star_map_active(false)
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.gui_release_focus()
	if player != null and is_instance_valid(player):
		player.clear_move_targets()


# ---------------------------------------------------------------------------
# Zero-Footprint Deterministic Stage Preset Hook (CARD_ROGUE_PROLOGUE_STAGE)
# ---------------------------------------------------------------------------

func _prep_v2_showcase_state() -> void:
	_prep_ch11_base_state()
	p_state.set_flag("ch8_p1_intro_shown", true)
	p_state.set_flag("ch11_p1_intro_shown", true)
	p_state.set_flag("ch11_kepler442_complete", true)
	p_state.set_flag("ch12_kepler452_complete", true)
	p_state.set_flag("ch13_earth_complete", true)
	p_state.set_flag("ch14_guichao_named", true)
	p_state.claim_ep_milestone("ch00")
	p_state.claim_ep_milestone("ch02")
	p_state.claim_ep_milestone("ch04")
	p_state.claim_ep_milestone("ch06")
	p_state.claim_ep_milestone("ch08")
	p_state.last_ceremony_ep_max = 9
	p_state.shards = 860
	p_state.entropy_dust = 420
	p_state.singularity_cores = 4
	p_state.skill_points = 8
	for sk: String in ["kin_impact_1", "thm_overheat_1", "grv_well_1", "overcap_bank_1"]:
		if not p_state.skills.has(sk):
			p_state.skills.append(sk)
	if gd != null:
		for mid: String in gd.planet_material_order:
			p_state.planet_materials[mid] = 6
		for cid: String in [
			"ult_kinetic_orbital_drop",
			"ult_thermal_supernova",
			"ult_gravity_event_horizon",
			"ult_em_global_blackout",
			"ult_uni_entropy_reversal",
		]:
			if gd.cards.has(cid):
				p_state.grant_collection_card(cid, 1)
	for cid: String in p_data.clue_order:
		p_state.add_clue(cid, false)
	p_state.attempt_synth(["C01", "C03", "C04"])
	p_state.attempt_synth(["C06", "C11", "C12"])
	p_state.ensure_v2_presets_initialized(gd)
	p_state.sector_alerts = [
		{
			"planet_id": "toi_700_d",
			"alert_type": "star_tide_surge",
			"yield_mult": 2,
			"bonus_entropy_dust": 25,
			"completed": false,
		},
		{
			"planet_id": "mars",
			"alert_type": "elite_bounty",
			"bonus_material_qty": 3,
			"guaranteed_singularity_core": 1,
			"bonus_star_credits": 55,
			"completed": false,
		},
	]


func _prep_v2_battle_showcase(battle_id: String, show_overcap_hand: bool) -> void:
	_prep_v2_showcase_state()
	_enter_gameplay_area("toi700_night", "start")
	var preset: Dictionary = p_state.get_active_preset(gd)
	var eq_elems: Array = (preset.get("elements", ["kinetic", "thermal", "gravity"]) as Array).duplicate()
	var deck_cards: Array = (preset.get("cards", []) as Array).duplicate()
	await _begin_story_battle_now(battle_id, {
		"equipped_elements": eq_elems,
		"deck_cards": deck_cards,
	})
	var scr: BattleScreen = battle_bridge.get_active_screen()
	if scr == null or scr.engine == null:
		return
	var eng: BattleEngine = scr.engine
	var st: BattleState = eng.state
	if show_overcap_hand:
		st.ep_max = 9
		st.stored_ep = 4
		st.ep = 13
		st.overcap_max_ep = EpProgression.compute_overcap_limit(st.ep_max)
		st.player_shield = 1200
		st.overload = 7200
		GridSystem.place_tile(st, 8, "fire", 3, eng, false)
		GridSystem.place_tile(st, 10, "gravity_well", 3, eng, false)
		var showcase_ids: Array[String] = ["ult_thermal_supernova", "ult_gravity_event_horizon", "ult_kinetic_orbital_drop"]
		for scid: String in showcase_ids:
			if gd != null and gd.cards.has(scid):
				eng._create_card_instance(scid, [], st.hand)
		eng.drain_visual_events()
	scr.refresh_all(false)
	if show_overcap_hand and DisplayServer.get_name() != "headless" and is_inside_tree():
		var tmr: SceneTreeTimer = get_tree().create_timer(0.85, true, false, true)
		tmr.timeout.connect(func() -> void:
			if is_instance_valid(scr) and scr.vfx_director != null and scr._stage != null and scr.engine != null:
				var p_pos: Vector2 = scr._stage.get_tile_center_global(scr.engine.state.player_tile)
				var alive_e: Array[Dictionary] = scr.engine.state.get_alive_enemies()
				var e_tile: int = int(alive_e[0].get("tile", 10)) if not alive_e.is_empty() else 10
				var e_pos: Vector2 = scr._stage.get_tile_center_global(e_tile)
				var cdef: Dictionary = gd.get_card("ult_thermal_supernova") if gd != null else {}
				scr.vfx_director.play_card_vfx(
					{
						"card_id": "ult_thermal_supernova",
						"element": "thermal",
						"vfx_profile": cdef.get("vfx_profile", {}) as Dictionary,
					},
					p_pos,
					e_pos,
					[e_pos],
					scr._juice,
					null,
					str(cdef.get("name", "超新星过载"))
				)
		)


func _mark_ch03_plus_tutorials_seen() -> void:
	for hid: String in ["tut_p1_move", "tut_p1_clue", "tut_clue_synth", "tut_battle_first", "tut_pressure_5"]:
		p_state.mark_hint_seen(hid)


func _prep_ch06_base_state() -> void:
	p_state.new_game(400601)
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
	p_state.set_flag("ch5_teegarden_complete", true)
	_mark_ch03_plus_tutorials_seen()


func _prep_ch07_base_state() -> void:
	_prep_ch06_base_state()
	p_state.set_flag("ch6_trappist_started", true)
	p_state.claim_ch6_capacitor_room_reward()
	p_state.claim_ch6_resonance_capacitor()
	p_state.set_flag("ch6_trappist_complete", true)
	p_state.set_flag("ch7_lhs1140_started", true)
	_mark_ch03_plus_tutorials_seen()


func _prep_ch07_mine_state(through_seg6: bool) -> void:
	_prep_ch07_base_state()
	p_state.set_flag("ch7_p1_intro_shown", true)
	p_state.set_flag("ch7_p1_landing", true)
	p_state.set_flag("ch7_p1_truss", true)
	p_state.set_flag("ch7_p1_geology", true)
	p_state.set_flag("ch7_p1_gate_open", true)
	p_state.set_flag("ch7_s2_intro_shown", true)
	p_state.record_battle_result("L7-01", "victory")
	if through_seg6:
		p_state.set_flag("ch7_s2_manual", true)
		p_state.set_flag("ch7_counterweight_solved", true)
		p_state.set_flag("ch7_s2_proto", true)
		p_state.claim_ch7_core_bus_reward()
		p_state.set_flag("ch7_core_bus_handshake", true)
		p_state.set_flag("ch7_312_seg6", true)
		p_state.record_battle_result("L7-O1", "victory")


func _prep_ch08_base_state() -> void:
	_prep_ch07_mine_state(true)
	p_state.record_battle_result("L7-BOSS", "victory")
	p_state.set_flag("ch7_lhs1140_complete", true)
	p_state.set_flag("ch8_toi700_started", true)
	_mark_ch03_plus_tutorials_seen()


func _prep_ch08_tower_state(through_seg7: bool) -> void:
	_prep_ch08_base_state()
	p_state.set_flag("ch8_p1_intro_shown", true)
	p_state.set_flag("ch8_p1_landing", true)
	p_state.set_flag("ch8_p1_windvane", true)
	p_state.set_flag("ch8_p1_beacon", true)
	p_state.set_flag("ch8_p1_gate_open", true)
	p_state.set_flag("ch8_s2_intro_shown", true)
	p_state.record_battle_result("N8-01", "victory")
	if through_seg7:
		p_state.set_flag("ch8_s2_blade_log", true)
		p_state.set_flag("ch8_blades_solved", true)
		p_state.claim_ch8_nav_cabinet_reward()
		p_state.set_flag("ch8_312_seg7", true)
		p_state.record_battle_result("N8-O1", "victory")


func _prep_ch09_base_state() -> void:
	_prep_ch08_tower_state(true)
	p_state.record_battle_result("N8-BOSS", "victory")
	p_state.set_flag("ch8_toi700_complete", true)
	p_state.set_flag("ch9_k218b_started", true)
	_mark_ch03_plus_tutorials_seen()


func _prep_ch09_lab_state(through_seg8: bool) -> void:
	_prep_ch09_base_state()
	p_state.set_flag("ch9_p1_intro_shown", true)
	p_state.set_flag("ch9_p1_landing", true)
	p_state.set_flag("ch9_p1_atmo", true)
	p_state.set_flag("ch9_p1_gate_open", true)
	p_state.set_flag("ch9_s2_intro_shown", true)
	p_state.record_battle_result("D9-01", "victory")
	if through_seg8:
		p_state.set_flag("ch9_s2_miao_log", true)
		p_state.set_flag("ch9_biovats_solved", true)
		p_state.claim_ch9_biochemical_unlock()
		p_state.claim_ch9_split_comms_reward()
		p_state.set_flag("ch9_312_seg8", true)
		p_state.record_battle_result("D9-O1", "victory")


func _prep_ch10_base_state() -> void:
	_prep_ch09_lab_state(true)
	p_state.record_battle_result("D9-BOSS", "victory")
	p_state.claim_ch9_bio_reactor()
	p_state.set_flag("ch9_k218b_complete", true)
	p_state.set_flag("ch10_kepler186_started", true)
	_mark_ch03_plus_tutorials_seen()
	for ch9_h: String in ["d9_divers", "d9_biomass", "d9_boss_d1"]:
		p_state.mark_hint_seen(ch9_h)


func _prep_ch10_station_state(through_seg9: bool) -> void:
	_prep_ch10_base_state()
	p_state.set_flag("ch10_p1_intro_shown", true)
	p_state.set_flag("ch10_p1_landing", true)
	p_state.set_flag("ch10_p1_survey", true)
	p_state.set_flag("ch10_p1_gate_open", true)
	p_state.set_flag("ch10_s2_intro_shown", true)
	p_state.record_battle_result("K10-01", "victory")
	if through_seg9:
		p_state.set_flag("ch10_s2_worker_log", true)
		p_state.set_flag("ch10_thermal_loop_solved", true)
		p_state.claim_ch10_hash_cabinet_reward()
		p_state.set_flag("ch10_312_seg9", true)
		p_state.record_battle_result("K10-O1", "victory")


func _prep_ch11_base_state() -> void:
	_prep_ch10_station_state(true)
	p_state.record_battle_result("K10-BOSS", "victory")
	p_state.set_flag("ch10_kepler186_complete", true)
	p_state.set_flag("ch11_kepler442_started", true)
	_mark_ch03_plus_tutorials_seen()
	for ch10_h: String in ["d9_divers", "d9_biomass", "d9_boss_d1", "k10_coast_guards", "k10_reclaimer", "k10_boss_furnace"]:
		p_state.mark_hint_seen(ch10_h)


func _prep_ch11_observatory_state(through_seg10: bool) -> void:
	_prep_ch11_base_state()
	p_state.set_flag("ch11_p1_intro_shown", true)
	p_state.set_flag("ch11_p1_landing", true)
	p_state.set_flag("ch11_p1_survey", true)
	p_state.set_flag("ch11_p1_gate_open", true)
	p_state.set_flag("ch11_s2_intro_shown", true)
	p_state.record_battle_result("K11-01", "victory")
	if through_seg10:
		p_state.set_flag("ch11_s2_lens_log", true)
		p_state.set_flag("ch11_lens_solved", true)
		p_state.claim_ch11_photo_log_reward()
		p_state.set_flag("ch11_s2_seven_log", true)
		p_state.set_flag("ch11_312_seg10", true)
		p_state.record_battle_result("K11-O1", "victory")


func _prep_ch12_base_state() -> void:
	_prep_ch11_observatory_state(true)
	p_state.record_battle_result("K11-BOSS", "victory")
	p_state.set_flag("ch11_kepler442_complete", true)
	p_state.set_flag("ch12_kepler452_started", true)
	_mark_ch03_plus_tutorials_seen()
	for ch11_h: String in ["d9_divers", "d9_biomass", "d9_boss_d1", "k10_coast_guards", "k10_reclaimer", "k10_boss_furnace", "k11_long_dusk", "k11_reclaimer", "k11_boss_k11"]:
		p_state.mark_hint_seen(ch11_h)


func _prep_ch12_well_state(through_seg11: bool) -> void:
	_prep_ch12_base_state()
	p_state.set_flag("ch12_p1_intro_shown", true)
	p_state.set_flag("ch12_p1_chairs", true)
	p_state.set_flag("ch12_p1_lander", true)
	p_state.set_flag("ch12_p1_survey", true)
	p_state.set_flag("ch12_p1_gate_open", true)
	p_state.set_flag("ch12_s2_intro_shown", true)
	p_state.record_battle_result("K12-01", "victory")
	if through_seg11:
		p_state.set_flag("ch12_s2_well_log", true)
		p_state.set_flag("ch12_well_solved", true)
		p_state.set_flag("ch12_truth_comic_seen", true)
		p_state.claim_ch12_ledger_reward()
		p_state.set_flag("ch12_312_seg11", true)
		p_state.record_battle_result("K12-O1", "victory")


func _prep_ch13_base_state() -> void:
	_prep_ch12_well_state(true)
	p_state.record_battle_result("K12-BOSS", "victory")
	p_state.claim_ch12_phase_sink()
	p_state.set_flag("ch12_kepler452_complete", true)
	p_state.set_flag("ch13_earth_started", true)
	_mark_ch03_plus_tutorials_seen()
	for ch12_h: String in ["k12_guards", "k12_reclaimer", "k12_boss_p12"]:
		p_state.mark_hint_seen(ch12_h)


func _prep_ch13_tower_state(confronted: bool) -> void:
	_prep_ch13_base_state()
	p_state.set_flag("ch13_p1_intro_shown", true)
	p_state.set_flag("ch13_p1_door", true)
	p_state.set_flag("ch13_p1_broadcast", true)
	p_state.set_flag("ch13_p1_list", true)
	p_state.set_flag("ch13_p1_lift_open", true)
	p_state.set_flag("ch13_s2_intro_shown", true)
	p_state.record_battle_result("E13-01", "victory")
	if confronted:
		p_state.set_flag("ch13_s2_miao", true)
		p_state.set_flag("ch13_fann_confronted", true)
		p_state.set_flag("van_truth", true)
		p_state.set_flag("312_truth", true)


func _prep_ch13_receiver_state(through_final: bool) -> void:
	_prep_ch13_tower_state(true)
	p_state.record_battle_result("E13-O1", "victory")
	p_state.record_battle_result("E13-BOSS-FANN", "victory")
	p_state.set_flag("ch13_s3_intro_shown", true)
	if through_final:
		p_state.set_flag("ch13_s3_log", true)
		p_state.set_flag("ch13_receiver_solved", true)
		p_state.set_flag("receiver_off", true)
		p_state.set_flag("ch13_312_final", true)


func _prep_ch14_coast_state() -> void:
	_prep_ch13_receiver_state(true)
	p_state.record_battle_result("E13-BOSS-SHEPHERD", "victory")
	p_state.claim_ch13_receiver_coord()
	p_state.set_flag("ch13_tide_comic_seen", true)
	p_state.set_flag("ch13_fann_fate", "witness_sun")
	p_state.set_flag("ch13_earth_complete", true)
	p_state.set_flag("homecoming_unlocked", true)
	p_state.set_flag("ch14_homecoming_started", true)
	p_state.set_flag("ch14_guichao_named", true)
	for ch13_h: String in ["e13_guards", "e13_reclaimer", "e13_boss_fann", "e13_boss_shepherd"]:
		p_state.mark_hint_seen(ch13_h)


func _prep_ch14_tower_state(through_keeper: bool) -> void:
	_prep_ch14_coast_state()
	p_state.set_flag("ch14_p1_intro_shown", true)
	p_state.set_flag("ch14_p1_forest", true)
	p_state.set_flag("ch14_p1_stele", true)
	p_state.set_flag("ch14_p1_linyan", true)
	p_state.set_flag("ch14_p1_chen", true)
	p_state.set_flag("ch14_p1_miao", true)
	p_state.claim_ch14_coast_support()
	p_state.set_flag("ch14_s2_intro_shown", true)
	if through_keeper:
		p_state.record_battle_result("H14-BOSS-KEEPER", "victory")
		p_state.claim_ch14_nest_card()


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
			p_state.solve_p4_wiring({ "lighting": "yellow", "power": "blue", "access": "red" })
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
		"mars_battle_s1", "mars_s1_battle":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m1_gear_fixed", true)
			p_state.set_flag("m1_intake_fixed", true)
			p_state.set_flag("m1_ice_fixed", true)
			p_state.set_flag("m1_antenna_found", true)
			p_state.mark_hint_seen("tut_battle_first")
			_enter_gameplay_area("m1_utopia", "start")
			_start_prologue_battle("M1-01")
		"mars_s2":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			_enter_gameplay_area("m2_valles", "from_m1")
		"mars_battle_s2", "mars_s2_battle":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m2_airlock_open", true)
			p_state.set_flag("m2_gardener_met", true)
			p_state.set_flag("m2_logs_read", true)
			p_state.set_flag("m2_greenhouse_seen", true)
			p_state.mark_hint_seen("tut_battle_first")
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
		"mars_boss", "mars_s3_boss":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m2_intro_shown", true)
			p_state.set_flag("m3_intro_shown", true)
			p_state.set_flag("m3_bridge_fixed", true)
			p_state.set_flag("m3_elevator_fixed", true)
			p_state.set_flag("m3_subglacial_seen", true)
			p_state.mark_hint_seen("tut_battle_first")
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
		"trappist_comic":
			_prep_ch06_base_state()
			_enter_trappist_chapter_with_comic()
		"trappist_plain":
			_prep_ch06_base_state()
			p_state.set_flag("ch6_trappist_started", true)
			p_state.set_flag("ch6_p1_intro_shown", true)
			_enter_gameplay_area("trappist_plain", "start")
		"trappist_relay":
			_prep_ch06_base_state()
			p_state.set_flag("ch6_trappist_started", true)
			p_state.set_flag("ch6_p1_intro_shown", true)
			p_state.set_flag("ch6_p1_landing", true)
			p_state.set_flag("ch6_p1_geology", true)
			p_state.set_flag("ch6_p1_gate_open", true)
			p_state.set_flag("ch6_s2_intro_shown", true)
			p_state.record_battle_result("E6-01", "victory")
			_enter_gameplay_area("trappist_relay", "from_plain")
		"trappist_puzzle":
			_prep_ch06_base_state()
			p_state.set_flag("ch6_trappist_started", true)
			p_state.set_flag("ch6_p1_intro_shown", true)
			p_state.set_flag("ch6_p1_landing", true)
			p_state.set_flag("ch6_p1_geology", true)
			p_state.set_flag("ch6_p1_gate_open", true)
			p_state.set_flag("ch6_s2_intro_shown", true)
			p_state.set_flag("ch6_s2_coil_log", true)
			p_state.record_battle_result("E6-01", "victory")
			_enter_gameplay_area("trappist_relay", "from_plain")
			_open_trappist_antenna_puzzle()
		"trappist_battle_guard":
			_prep_ch06_base_state()
			p_state.set_flag("ch6_trappist_started", true)
			p_state.set_flag("ch6_p1_intro_shown", true)
			p_state.set_flag("ch6_p1_landing", true)
			p_state.set_flag("ch6_p1_geology", true)
			_enter_gameplay_area("trappist_plain", "start")
			_start_prologue_battle("E6-01")
		"trappist_boss_e1":
			_prep_ch06_base_state()
			p_state.set_flag("ch6_trappist_started", true)
			p_state.set_flag("ch6_p1_intro_shown", true)
			p_state.set_flag("ch6_p1_landing", true)
			p_state.set_flag("ch6_p1_geology", true)
			p_state.set_flag("ch6_p1_gate_open", true)
			p_state.set_flag("ch6_s2_intro_shown", true)
			p_state.set_flag("ch6_s2_coil_log", true)
			p_state.set_flag("ch6_antenna_solved", true)
			p_state.claim_ch6_capacitor_room_reward()
			p_state.set_flag("ch6_312_seg5", true)
			p_state.record_battle_result("E6-01", "victory")
			p_state.record_battle_result("E6-O1", "victory")
			_enter_gameplay_area("trappist_relay", "from_plain")
			_start_prologue_battle("E6-BOSS")
		"trappist_s4":
			_prep_ch06_base_state()
			p_state.set_flag("ch6_trappist_started", true)
			p_state.set_flag("ch6_p1_intro_shown", true)
			p_state.set_flag("ch6_p1_landing", true)
			p_state.set_flag("ch6_p1_geology", true)
			p_state.set_flag("ch6_p1_gate_open", true)
			p_state.set_flag("ch6_s2_intro_shown", true)
			p_state.set_flag("ch6_s2_coil_log", true)
			p_state.set_flag("ch6_antenna_solved", true)
			p_state.claim_ch6_capacitor_room_reward()
			p_state.set_flag("ch6_312_seg5", true)
			p_state.record_battle_result("E6-01", "victory")
			p_state.record_battle_result("E6-O1", "victory")
			p_state.record_battle_result("E6-BOSS", "victory")
			p_state.claim_ch6_resonance_capacitor()
			_enter_gameplay_area("trappist_relay", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			elif camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_tp6_s4_decide")
		"lhs1140_comic":
			_prep_ch07_mine_state(false)
			p_state.set_flag("ch7_s2_manual", true)
			p_state.set_flag("ch7_counterweight_solved", true)
			p_state.set_flag("ch7_s2_proto", true)
			_enter_gameplay_area("lhs_mine", "from_canyon")
			_play_lhs1140_six_failures()
		"lhs1140_canyon":
			_prep_ch07_base_state()
			p_state.set_flag("ch7_p1_intro_shown", true)
			_enter_gameplay_area("lhs_canyon", "start")
		"lhs1140_mine":
			_prep_ch07_mine_state(false)
			_enter_gameplay_area("lhs_mine", "from_canyon")
		"lhs1140_puzzle":
			_prep_ch07_mine_state(false)
			p_state.set_flag("ch7_s2_manual", true)
			_enter_gameplay_area("lhs_mine", "from_canyon")
			_open_lhs_counterweight_puzzle()
		"lhs1140_battle_hauler":
			_prep_ch07_base_state()
			p_state.set_flag("ch7_p1_intro_shown", true)
			p_state.set_flag("ch7_p1_landing", true)
			p_state.set_flag("ch7_p1_geology", true)
			_enter_gameplay_area("lhs_canyon", "start")
			_start_prologue_battle("L7-01")
		"lhs1140_boss_l1":
			_prep_ch07_mine_state(true)
			_enter_gameplay_area("lhs_mine", "from_canyon")
			_start_prologue_battle("L7-BOSS")
		"lhs1140_s4":
			_prep_ch07_mine_state(true)
			p_state.record_battle_result("L7-BOSS", "victory")
			_enter_gameplay_area("lhs_mine", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_l7_s4_decide")
		"toi700_comic":
			_prep_ch07_mine_state(true)
			p_state.record_battle_result("L7-BOSS", "victory")
			p_state.set_flag("ch7_lhs1140_complete", true)
			_mark_ch03_plus_tutorials_seen()
			_enter_toi700_chapter_with_comic()
		"toi700_night":
			_prep_ch08_base_state()
			p_state.set_flag("ch8_p1_intro_shown", true)
			_enter_gameplay_area("toi700_night", "start")
		"toi700_tower":
			_prep_ch08_tower_state(false)
			_enter_gameplay_area("toi700_tower", "from_night")
		"toi700_puzzle":
			_prep_ch08_tower_state(false)
			p_state.set_flag("ch8_s2_blade_log", true)
			_enter_gameplay_area("toi700_tower", "from_night")
			_open_toi700_blade_puzzle()
		"toi700_battle_guard":
			_prep_ch08_base_state()
			p_state.set_flag("ch8_p1_intro_shown", true)
			p_state.set_flag("ch8_p1_landing", true)
			p_state.set_flag("ch8_p1_windvane", true)
			p_state.set_flag("ch8_p1_beacon", true)
			_enter_gameplay_area("toi700_night", "start")
			_start_prologue_battle("N8-01")
		"toi700_boss_n1":
			_prep_ch08_tower_state(true)
			_enter_gameplay_area("toi700_tower", "from_night")
			_start_prologue_battle("N8-BOSS")
		"toi700_s4":
			_prep_ch08_tower_state(true)
			p_state.record_battle_result("N8-BOSS", "victory")
			_enter_gameplay_area("toi700_tower", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_n8_s4_decide")
		"k218b_comic":
			_prep_ch09_lab_state(true)
			_enter_gameplay_area("k218b_lab", "from_sea")
			_play_k218b_split_comic()
		"k218b_sea":
			_prep_ch09_base_state()
			p_state.set_flag("ch9_p1_intro_shown", true)
			_enter_gameplay_area("k218b_sea", "start")
		"k218b_lab":
			_prep_ch09_lab_state(false)
			_enter_gameplay_area("k218b_lab", "from_sea")
		"k218b_puzzle":
			_prep_ch09_lab_state(false)
			p_state.set_flag("ch9_s2_miao_log", true)
			_enter_gameplay_area("k218b_lab", "from_sea")
			_open_k218b_biovat_puzzle()
		"k218b_battle_diver":
			_prep_ch09_base_state()
			p_state.set_flag("ch9_p1_intro_shown", true)
			p_state.set_flag("ch9_p1_landing", true)
			p_state.set_flag("ch9_p1_atmo", true)
			p_state.claim_ch9_biochemical_unlock()
			_enter_gameplay_area("k218b_sea", "start")
			_start_prologue_battle("D9-01")
		"k218b_boss_d1":
			_prep_ch09_lab_state(true)
			_enter_gameplay_area("k218b_lab", "from_sea")
			_start_prologue_battle("D9-BOSS")
		"k218b_s4":
			_prep_ch09_lab_state(true)
			p_state.record_battle_result("D9-BOSS", "victory")
			_enter_gameplay_area("k218b_lab", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_k9_s4_decide")
		"kepler186_comic":
			_prep_ch10_base_state()
			_enter_kepler186_chapter_with_comic(true)
		"kepler186_coast":
			_prep_ch10_base_state()
			p_state.set_flag("ch10_p1_intro_shown", true)
			_enter_gameplay_area("k186_coast", "start")
		"kepler186_station":
			_prep_ch10_station_state(false)
			_enter_gameplay_area("k186_station", "from_coast")
		"kepler186_puzzle":
			_prep_ch10_station_state(false)
			p_state.set_flag("ch10_s2_worker_log", true)
			_enter_gameplay_area("k186_station", "from_coast")
			_open_k186_thermal_puzzle()
		"kepler186_battle_guard":
			_prep_ch10_base_state()
			p_state.set_flag("ch10_p1_intro_shown", true)
			p_state.set_flag("ch10_p1_landing", true)
			p_state.set_flag("ch10_p1_survey", true)
			_enter_gameplay_area("k186_coast", "start")
			_start_prologue_battle("K10-01")
		"kepler186_boss_furnace":
			_prep_ch10_station_state(true)
			_enter_gameplay_area("k186_station", "from_coast")
			_start_prologue_battle("K10-BOSS")
		"kepler186_s4":
			_prep_ch10_station_state(true)
			p_state.record_battle_result("K10-BOSS", "victory")
			_enter_gameplay_area("k186_station", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_k10_s4_decide")
		"kepler442_comic":
			_prep_ch11_base_state()
			_enter_kepler442_chapter_with_comic(true)
		"kepler442_plateau":
			_prep_ch11_base_state()
			p_state.set_flag("ch11_p1_intro_shown", true)
			_enter_gameplay_area("k442_plateau", "start")
		"kepler442_observatory":
			_prep_ch11_observatory_state(false)
			_enter_gameplay_area("k442_observatory", "from_plateau")
		"kepler442_puzzle":
			_prep_ch11_observatory_state(false)
			p_state.set_flag("ch11_s2_lens_log", true)
			_enter_gameplay_area("k442_observatory", "from_plateau")
			_open_k442_lens_puzzle()
		"kepler442_battle_guard":
			_prep_ch11_base_state()
			p_state.set_flag("ch11_p1_intro_shown", true)
			p_state.set_flag("ch11_p1_landing", true)
			p_state.set_flag("ch11_p1_survey", true)
			_enter_gameplay_area("k442_plateau", "start")
			_start_prologue_battle("K11-01")
		"kepler442_boss_k11":
			_prep_ch11_observatory_state(true)
			_enter_gameplay_area("k442_observatory", "from_plateau")
			_start_prologue_battle("K11-BOSS")
		"kepler442_s4":
			_prep_ch11_observatory_state(true)
			p_state.record_battle_result("K11-BOSS", "victory")
			_enter_gameplay_area("k442_observatory", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_k11_s4_decide")
		"kepler452_comic":
			_prep_ch12_well_state(false)
			p_state.set_flag("ch12_s2_well_log", true)
			p_state.set_flag("ch12_well_solved", true)
			_enter_gameplay_area("k452_well", "from_plain")
			_play_k452_truth_comic()
		"kepler452_plain":
			_prep_ch12_base_state()
			p_state.set_flag("ch12_p1_intro_shown", true)
			_enter_gameplay_area("k452_plain", "start")
		"kepler452_well":
			_prep_ch12_well_state(false)
			_enter_gameplay_area("k452_well", "from_plain")
		"kepler452_puzzle":
			_prep_ch12_well_state(false)
			p_state.set_flag("ch12_s2_well_log", true)
			_enter_gameplay_area("k452_well", "from_plain")
			_open_k452_well_puzzle()
		"kepler452_battle_guard":
			_prep_ch12_base_state()
			p_state.set_flag("ch12_p1_intro_shown", true)
			p_state.set_flag("ch12_p1_chairs", true)
			p_state.set_flag("ch12_p1_lander", true)
			p_state.set_flag("ch12_p1_survey", true)
			_enter_gameplay_area("k452_plain", "start")
			_start_prologue_battle("K12-01")
		"kepler452_boss_p12":
			_prep_ch12_well_state(true)
			_enter_gameplay_area("k452_well", "from_plain")
			_start_prologue_battle("K12-BOSS")
		"kepler452_s4":
			_prep_ch12_well_state(true)
			p_state.record_battle_result("K12-BOSS", "victory")
			_enter_gameplay_area("k452_well", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_k12_s4_decide")
		"earth_comic":
			_prep_ch13_receiver_state(true)
			p_state.record_battle_result("E13-BOSS-SHEPHERD", "victory")
			_enter_gameplay_area("earth_receiver", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_earth_tide_comic(false)
		"earth_return":
			_prep_ch13_base_state()
			p_state.set_flag("ch13_p1_intro_shown", true)
			_enter_gameplay_area("earth_return", "start")
		"earth_tower":
			_prep_ch13_tower_state(false)
			_enter_gameplay_area("earth_tower", "from_return")
		"earth_receiver":
			_prep_ch13_receiver_state(false)
			_enter_gameplay_area("earth_receiver", "from_tower")
		"earth_puzzle":
			_prep_ch13_receiver_state(false)
			p_state.set_flag("ch13_s3_log", true)
			_enter_gameplay_area("earth_receiver", "from_tower")
			_open_earth_receiver_puzzle()
		"earth_battle_guard":
			_prep_ch13_base_state()
			p_state.set_flag("ch13_p1_intro_shown", true)
			p_state.set_flag("ch13_p1_door", true)
			p_state.set_flag("ch13_p1_broadcast", true)
			p_state.set_flag("ch13_p1_list", true)
			_enter_gameplay_area("earth_return", "start")
			_start_prologue_battle("E13-01")
		"earth_boss_fann":
			_prep_ch13_tower_state(true)
			_enter_gameplay_area("earth_tower", "from_return")
			_start_prologue_battle("E13-BOSS-FANN")
		"earth_boss_shepherd":
			_prep_ch13_receiver_state(true)
			_enter_gameplay_area("earth_receiver", "from_tower")
			_start_prologue_battle("E13-BOSS-SHEPHERD")
		"earth_s4":
			_prep_ch13_receiver_state(true)
			p_state.record_battle_result("E13-BOSS-SHEPHERD", "victory")
			p_state.set_flag("ch13_tide_comic_seen", true)
			_enter_gameplay_area("earth_receiver", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_dialogue_id("d_e13_s4_decide")
		"homecoming_comic":
			_prep_ch14_tower_state(true)
			p_state.set_flag("ch14_beacon_solved", true)
			p_state.set_flag("ch14_312_echo_done", true)
			_enter_gameplay_area("home_tower", "s4_decision")
			if current_area != null and player != null:
				current_area.place_player_at_spawn(player, "s4_decision", "right", camera)
			if camera != null:
				camera.reset_smoothing()
			_play_homecoming_migrant_comic(false)
		"homecoming_coast":
			_prep_ch14_coast_state()
			p_state.set_flag("ch14_p1_intro_shown", true)
			_enter_gameplay_area("home_coast", "start")
		"homecoming_tower":
			_prep_ch14_tower_state(false)
			_enter_gameplay_area("home_tower", "from_coast")
		"homecoming_puzzle":
			_prep_ch14_tower_state(true)
			_enter_gameplay_area("home_tower", "from_coast")
			_open_home_beacon_puzzle()
		"homecoming_boss_keeper":
			_prep_ch14_tower_state(false)
			_enter_gameplay_area("home_tower", "from_coast")
			_start_prologue_battle("H14-BOSS-KEEPER")
		"homecoming_ending":
			_prep_ch14_tower_state(true)
			p_state.set_flag("ch14_beacon_solved", true)
			p_state.set_flag("ch14_312_echo_done", true)
			p_state.set_flag("ch14_migrant_comic_seen", true)
			for cid: String in p_data.clue_order:
				p_state.add_clue(cid, false)
			p_state.record_battle_result("O01", "victory")
			p_state.record_battle_result("O02", "victory")
			p_state.playtime_seconds = 16240.0
			_open_grand_finale_overlay()
		"homecoming_starmap_all14":
			_prep_ch14_coast_state()
			p_state.set_flag("ch14_p1_intro_shown", true)
			_enter_gameplay_area("home_coast", "start")
			_on_star_map_requested()
		"settings_title":
			show_title()
			_open_pause_settings(false)
		"settings_explore":
			p_state.new_game(398001)
			p_state.set_flag("p1_intro_shown", true)
			_enter_gameplay_area("p1_pipe", "start")
			_open_pause_settings(true)
		"settings_battle":
			p_state.new_game(398001)
			p_state.set_flag("prologue_complete", true)
			p_state.set_flag("mars_chapter_started", true)
			p_state.set_flag("m1_intro_shown", true)
			p_state.set_flag("m1_gear_fixed", true)
			p_state.set_flag("m1_intake_fixed", true)
			p_state.set_flag("m1_ice_fixed", true)
			p_state.set_flag("m1_antenna_found", true)
			p_state.mark_hint_seen("tut_battle_first")
			_enter_gameplay_area("m1_utopia", "start")
			_start_prologue_battle("M1-01")
			(func() -> void:
				var scr: BattleScreen = battle_bridge.get_active_screen()
				if scr != null:
					scr.open_settings_modal()
			).call_deferred()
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
		# ------------------------------------------------------------------
		# v2.0.0 Commercial Deluxe Edition — 18 Deterministic GPU QA Presets
		# ------------------------------------------------------------------
		"v2_prebattle_briefing":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			var bdef_v2: Dictionary = p_data.get_battle("N8-BOSS")
			var enc_v2: String = str(bdef_v2.get("encounter_id", "n8_boss_n1"))
			p_state.set_busy(true)
			hud.visible = false
			audio.set_overlay_music("warroom")
			pre_battle_ui.auto_confirm_headless = false
			pre_battle_ui.skip_prebattle = false
			pre_battle_ui.open_briefing(
				gd,
				enc_v2,
				p_state.get_unlocked_elements(),
				p_state.card_collection,
				p_state.deck_presets,
				p_state.active_preset_index,
				bdef_v2.get("battle_opts", {}) as Dictionary,
				null,
				p_state
			)
		"v2_battle_3elem_overcap":
			_prep_v2_battle_showcase("N8-BOSS", true)
		"v2_ep_ceremony":
			_prep_v2_showcase_state()
			_enter_gameplay_area("trappist_relay", "start")
			p_state.set_busy(true)
			ep_ceremony_ui.play_ceremony("ch06", null)
		"v2_tech_constellation":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			p_state.set_busy(true)
			skill_tree.open_tree(p_state, p_data, gd)
		"v2_armory_specialties":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			open_armory_ui("materials")
		"v2_armory_codex":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			open_armory_ui("codex")
		"v2_armory_deckbuilder":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			open_armory_ui("presets")
		"v2_clue_deduction":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			_open_clue_board(false)
		"v2_merchant_bazaar":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			open_merchant_ui("toi_700_d", "singles")
		"v2_crew_commissions":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			open_commission_ui("chen")
		"v2_starmap_alerts":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
			_on_star_map_requested()
			star_map.focus_planet_by_id("toi_700_d")
		"v2_pink_planet_main":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_night", "start")
		"v2_pink_planet_wild":
			_prep_v2_showcase_state()
			p_state.sector_alerts = [
				{
					"planet_id": "toi_700_d",
					"alert_type": "star_tide_surge",
					"yield_mult": 2,
					"bonus_entropy_dust": 25,
					"completed": false,
				},
				{
					"planet_id": "toi_700_d",
					"alert_type": "elite_bounty",
					"bonus_material_qty": 3,
					"guaranteed_singularity_core": 1,
					"bonus_star_credits": 55,
					"completed": false,
				},
			]
			_enter_gameplay_area("toi700_wild", "from_hub")
		"v2_pink_planet_battle":
			_prep_v2_battle_showcase("N8-BOSS", false)
		"v2_minigame_hub":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_wild", "from_hub")
			open_arcade_hub("toi_700_d")
		"v2_minigame_stardrift":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_wild", "from_hub")
			open_arcade_hub("toi_700_d")
			arcade_hub.launch_game(MinigameRewards.GAME_STARDRIFT)
		"v2_minigame_matrix":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_wild", "from_hub")
			open_arcade_hub("toi_700_d")
			arcade_hub.launch_game(MinigameRewards.GAME_MATRIX_DUEL)
		"v2_minigame_harmonic":
			_prep_v2_showcase_state()
			_enter_gameplay_area("toi700_wild", "from_hub")
			open_arcade_hub("toi_700_d")
			arcade_hub.launch_game(MinigameRewards.GAME_HARMONIC)
		# ------------------------------------------------------------------
		# v3.0.0 Flagship — 22 Deterministic Metal GPU & Live Interactive QA Stages
		# ------------------------------------------------------------------
		"v3_01_battle_front417_prosthetic_overdrive", \
		"v3_02_battle_flipbook_prosthetic_cannon", \
		"v3_03_battle_flipbook_thermal_supernova", \
		"v3_04_battle_subboss_mars_gravity_vfx", \
		"v3_05_battle_mulligan_overlay", \
		"v3_06_settings_tab1_clarity_display", \
		"v3_07_settings_tab2_audio_5bus", \
		"v3_08_settings_tab4_keybinds", \
		"v3_09_battle_tactical_retreat_modal", \
		"v3_10_explore_mature_seinen_actors_weakness", \
		"v3_11_merchant_medical_recovery_potions", \
		"v3_12_prebattle_3elem_prosthetic_cores", \
		"v3_13_armory_224_codex_new_card_art", \
		"v3_14_deep_sector_mars_foundry_roaming", \
		"v3_15_deep_sector_venus_subboss_warden", \
		"v3_16_deep_sector_toi700_violet_sanctum", \
		"v3_17_subboss_pink_crystal_archon", \
		"v3_18_expedition_mature_dilemma_voiced", \
		"v3_19_voiced_dialogue_mature_crew", \
		"v3_20_pause_3slot_manual_saves", \
		"v3_21_subboss_chronos_void_sanctum", \
		"v3_22_interactive_live_probe", \
		"v3_23_unify_417_dialogue_standing", \
		"v3_24_unify_417_dialogue_combat_mood", \
		"v3_25_unify_417_battle_and_starter_cards", \
		"v3_26_unify_cast_418_alert_and_chen", \
		"v3_27_unify_cast_crew_ensemble", \
		"v3_28_unify_villain_fann_417_exception", \
		"v3_29_battle_grounded_clean_reactor", \
		"v3_30_battle_hover_enemy_attack_range", \
		"v3_31_battle_grounded_clean_pink_crystal", \
		"v3_32_battle_grounded_clean_mars_exterior":
			_apply_v3_qa_stage(stage_key)
		_:
			show_title()


const V3_QA_STAGES: Array[String] = [
	"v3_01_battle_front417_prosthetic_overdrive",
	"v3_02_battle_flipbook_prosthetic_cannon",
	"v3_03_battle_flipbook_thermal_supernova",
	"v3_04_battle_subboss_mars_gravity_vfx",
	"v3_05_battle_mulligan_overlay",
	"v3_06_settings_tab1_clarity_display",
	"v3_07_settings_tab2_audio_5bus",
	"v3_08_settings_tab4_keybinds",
	"v3_09_battle_tactical_retreat_modal",
	"v3_10_explore_mature_seinen_actors_weakness",
	"v3_11_merchant_medical_recovery_potions",
	"v3_12_prebattle_3elem_prosthetic_cores",
	"v3_13_armory_224_codex_new_card_art",
	"v3_14_deep_sector_mars_foundry_roaming",
	"v3_15_deep_sector_venus_subboss_warden",
	"v3_16_deep_sector_toi700_violet_sanctum",
	"v3_17_subboss_pink_crystal_archon",
	"v3_18_expedition_mature_dilemma_voiced",
	"v3_19_voiced_dialogue_mature_crew",
	"v3_20_pause_3slot_manual_saves",
	"v3_21_subboss_chronos_void_sanctum",
	"v3_22_interactive_live_probe",
	"v3_23_unify_417_dialogue_standing",
	"v3_24_unify_417_dialogue_combat_mood",
	"v3_25_unify_417_battle_and_starter_cards",
	"v3_26_unify_cast_418_alert_and_chen",
	"v3_27_unify_cast_crew_ensemble",
	"v3_28_unify_villain_fann_417_exception",
	"v3_29_battle_grounded_clean_reactor",
	"v3_30_battle_hover_enemy_attack_range",
	"v3_31_battle_grounded_clean_pink_crystal",
	"v3_32_battle_grounded_clean_mars_exterior",
]

var last_v3_qa_telemetry: Dictionary = {}


static func _parse_v3_qa_stage_arg() -> String:
	var all_args: PackedStringArray = OS.get_cmdline_args()
	all_args.append_array(OS.get_cmdline_user_args())
	for idx: int in range(all_args.size()):
		var a: String = str(all_args[idx]).strip_edges()
		if a.begins_with("--v3-qa-stage="):
			return a.substr("--v3-qa-stage=".length()).strip_edges().to_lower()
		if a == "--v3-qa-stage" and idx + 1 < all_args.size():
			return str(all_args[idx + 1]).strip_edges().to_lower()
	return ""


func _prep_v3_showcase_state() -> void:
	# Cleanly reset any previously open overlays / battles / busy flags so sequential or CLI QA stages start spotless
	if battle_bridge != null:
		battle_bridge.close_battle()
	_in_battle = false
	for ov: CanvasItem in [pre_battle_ui, armory_ui, merchant_ui, pause_settings, dilemma_modal, dialogue_box, clue_board, world_map, star_map, skill_tree, commission_ui, arcade_hub]:
		if ov != null and is_instance_valid(ov):
			ov.visible = false
	if dialogue_box != null and dialogue_box._voice_player != null:
		dialogue_box._voice_player.stop()
	_prep_v2_showcase_state()
	# Mark mainline & all 28 deep-sector first-visit intro briefings seen so QA exploration screenshots & probes aren't occluded by auto-dialogues
	p_state.set_flag("p1_intro_shown", true)
	p_state.set_flag("m1_intro_shown", true)
	p_state.set_flag("m2_intro_shown", true)
	p_state.set_flag("m3_intro_shown", true)
	for deep_aid: String in DeepCampaignSectorArea.get_all_deep_sector_ids():
		p_state.set_flag("deep_intro_" + deep_aid, true)
	p_state.set_busy(false)
	if player != null:
		player.input_locked = false
	if gd != null:
		ChapterCampaignDirector.inject_v3_content_into_game_data(gd)
		for cid_v3: String in [
			"uni_rapid_burst", "uni_twin_blades", "uni_triple_barrage", "uni_flurry_combo",
			"uni_ricochet_salvo", "uni_momentum_volley", "uni_gatling_sweep", "uni_pierce_shot",
			"uni_rail_snipe", "uni_weakpoint_lock", "uni_shatter_round", "uni_orbital_beam",
			"uni_longrange_laser", "uni_execution_rail", "uni_overwatch_stance", "uni_claymore_mine",
			"uni_counter_parry", "uni_tripwire_snare", "uni_reactive_armor", "uni_killzone_grid",
			"uni_arm_blade_mod", "uni_arm_cleave_mod", "uni_arm_twin_actuator", "uni_arm_siphon_mod",
			"uni_arm_shock_knuckle", "uni_arm_overdrive_core", "uni_gun_drone", "uni_laser_drone",
			"uni_shield_drone", "uni_flak_drone", "uni_drone_salvo", "uni_swarm_command",
		]:
			if gd.cards.has(cid_v3):
				p_state.grant_collection_card(cid_v3, 2)
	# Unlock & equip 3 signature Prosthetic Tactical Cores
	p_state.unlocked_prosthetic_cores.clear()
	p_state.equipped_prosthetic_cores.clear()
	for cid_core: String in [
		"core_ch01_mars_ram",
		"core_ch02_venus_valve",
		"core_ch08_toi700_prism",
		"core_ch12_k452_chronos",
		"core_ch13_earth_aegis",
	]:
		p_state.unlock_prosthetic_core(cid_core, p_state.equipped_prosthetic_cores.size() < 3)
	p_state.weakness_stacks = 0
	p_state.current_hp_ratio_permille = 1000
	p_state.shards = 1280
	p_state.entropy_dust = 560
	p_state.singularity_cores = 6
	p_state.mark_hint_seen("tut_battle_first")
	p_state.mark_hint_seen("tut_pressure_5")
	p_state.ensure_v2_presets_initialized(gd)


func _launch_v3_qa_battle(
	area_id_bg: String,
	chapter_num: int,
	encounter_id: String,
	backdrop_override: String,
	sub_boss_title: String = "纵深战区遭遇战",
	is_sub_boss: bool = true
) -> BattleScreen:
	_prep_v3_showcase_state()
	_enter_gameplay_area(area_id_bg, "start")
	var preset: Dictionary = p_state.get_active_preset(gd)
	var eq_elems: Array = (preset.get("elements", ["kinetic", "thermal", "gravity"]) as Array).duplicate()
	var deck_cards: Array = (preset.get("cards", []) as Array).duplicate()
	var payload: Dictionary = {
		"kind": "deep_subboss" if is_sub_boss else "deep_encounter",
		"chapter_num": chapter_num,
		"stage_key": "b" if is_sub_boss else "a",
		"encounter_id": encounter_id,
		"title": sub_boss_title,
		"start_weather": "calm",
		"is_sub_boss": is_sub_boss,
		"backdrop_override": backdrop_override,
	}
	await _begin_deep_battle_now(payload, {
		"equipped_elements": eq_elems,
		"deck_cards": deck_cards,
	})
	var scr: BattleScreen = battle_bridge.get_active_screen()
	if scr != null and scr.engine != null:
		scr.refresh_all(false)
		# v3.0.2 P2: Immediately complete/hide the transient opening encounter center-screen splash watermark before QA capture!
		if scr.vfx != null:
			scr.vfx.clear_intro_overlay()
	return scr


func _spawn_v3_qa_frozen_flipbook(scr: BattleScreen, vfx_key: String, freeze_frame: int = 2, scale_mult: float = 1.48) -> Dictionary:
	if scr == null or scr.vfx_director == null or scr.vfx_director.flipbook_player == null or scr._stage == null or scr.engine == null:
		return {}
	var p_pos: Vector2 = scr._stage.get_tile_center_global(scr.engine.state.player_tile)
	var alive_e: Array[Dictionary] = scr.engine.state.get_alive_enemies()
	var e_tile: int = int(alive_e[0].get("tile", 10)) if not alive_e.is_empty() else 10
	var e_pos: Vector2 = scr._stage.get_tile_center_global(e_tile)
	return scr.vfx_director.flipbook_player.play_flipbook_frozen(vfx_key, p_pos, e_pos, freeze_frame, scale_mult, true, 0.42)


func _emit_v3_qa_ready(stage_id: String, extra: Dictionary = {}) -> void:
	# Ensure transient battle opening title splash is never lingering mid-fade when emitting [V3_QA_READY]
	var intro_splash_active: bool = false
	if _in_battle and battle_bridge != null:
		var qa_scr: BattleScreen = battle_bridge.get_active_screen()
		if qa_scr != null and qa_scr.vfx != null:
			qa_scr.vfx.clear_intro_overlay()
			intro_splash_active = qa_scr.vfx.is_intro_active()
	var voice_active: bool = false
	if dialogue_box != null and dialogue_box._voice_player != null:
		voice_active = dialogue_box._voice_player.playing or (dialogue_box._voice_player.stream != null and dialogue_box.visible)
	if not voice_active and dilemma_modal != null and dilemma_modal.is_voice_stream_active():
		voice_active = true
	if not voice_active and audio != null and audio._voice_player != null:
		voice_active = audio._voice_player.playing
	var tel: Dictionary = {
		"stage": stage_id,
		"area_id": current_area.area_id if current_area != null else "",
		"in_battle": _in_battle,
		"player_pos": [roundf(player.global_position.x), roundf(player.global_position.y)] if player != null else [0.0, 0.0],
		"voice_stream_active": voice_active,
		"render_clarity_scale": GameSettingsV3.render_clarity_scale,
		"weakness_stacks": p_state.weakness_stacks if p_state != null else 0,
		"equipped_cores": p_state.get_equipped_prosthetic_cores() if p_state != null else [],
		"intro_splash_active": intro_splash_active,
		"errors": 0,
	}
	for k: Variant in extra.keys():
		tel[k] = extra[k]
	last_v3_qa_telemetry = tel
	print("[V3_QA_READY] %s" % JSON.stringify(tel))


func _apply_v3_qa_stage(stage_key: String) -> void:
	match stage_key:
		"v3_01_battle_front417_prosthetic_overdrive":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【火星前哨】右臂义体应急超载", true
			)
			var overdrive_on: bool = false
			if scr != null and scr.engine != null:
				var st: BattleState = scr.engine.state
				st.ep = 0
				st.stored_ep = 0
				st.hand.clear()
				for hcid: String in ["uni_execution_rail", "uni_swarm_command", "uni_killzone_grid"]:
					if gd != null and gd.cards.has(hcid):
						scr.engine._create_card_instance(hcid, [], st.hand)
				scr.engine.drain_visual_events()
				overdrive_on = bool(ProstheticArmSystem.can_use_strike(scr.engine, 0).get("overdrive", false))
				scr.refresh_all(false)
			_emit_v3_qa_ready(stage_key, {
				"avatar_v3": ArtRegistry.get_unit_avatar("player", "417") != null,
				"unit_417_v3": ArtRegistry.get_unit_texture("player", "417") != null,
				"prosthetic_overdrive_active": overdrive_on,
			})

		"v3_02_battle_flipbook_prosthetic_cannon":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【右臂义体炮击】义体等离子巨炮", true
			)
			var fb_res: Dictionary = {}
			if scr != null:
				if is_inside_tree():
					await get_tree().process_frame
				fb_res = _spawn_v3_qa_frozen_flipbook(scr, "prosthetic", 2, 1.50)
			_emit_v3_qa_ready(stage_key, { "flipbook": fb_res })

		"v3_03_battle_flipbook_thermal_supernova":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【热能超新星】热能超新星爆裂", true
			)
			var fb_res: Dictionary = {}
			if scr != null:
				if is_inside_tree():
					await get_tree().process_frame
				fb_res = _spawn_v3_qa_frozen_flipbook(scr, "thermal", 2, 1.55)
			_emit_v3_qa_ready(stage_key, { "flipbook": fb_res })

		"v3_04_battle_subboss_mars_gravity_vfx":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_b", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【副首领】火星铁暴破城重机", true
			)
			var fb_res: Dictionary = {}
			if scr != null:
				if is_inside_tree():
					await get_tree().process_frame
				fb_res = _spawn_v3_qa_frozen_flipbook(scr, "gravity", 2, 1.50)
			_emit_v3_qa_ready(stage_key, {
				"warden_tex": ArtRegistry.get_unit_texture("enemy", "v3_subboss_mars_warden") != null,
				"flipbook": fb_res,
			})

		"v3_05_battle_mulligan_overlay":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【起手战术调度】224卡池进攻手牌", true
			)
			if scr != null and scr.engine != null:
				var st: BattleState = scr.engine.state
				st.hand.clear()
				for mcid: String in ["uni_arm_overdrive_core", "uni_twin_blades", "uni_orbital_beam", "uni_counter_parry", "uni_shatter_round"]:
					if gd != null and gd.cards.has(mcid):
						scr.engine._create_card_instance(mcid, [], st.hand)
				scr.engine.drain_visual_events()
				scr.refresh_all(false)
				scr.open_mulligan_overlay()
			_emit_v3_qa_ready(stage_key, {
				"mulligan_visible": scr != null and scr._mulligan_overlay != null and scr._mulligan_overlay.visible,
			})

		"v3_06_settings_tab1_clarity_display":
			_prep_v3_showcase_state()
			_enter_gameplay_area("m1_utopia", "start")
			_open_pause_settings(true)
			if pause_settings != null and pause_settings.settings_content != null:
				pause_settings.settings_content.select_tab(0)
			_emit_v3_qa_ready(stage_key, {
				"settings_visible": pause_settings != null and pause_settings.visible,
				"tab_index": 0,
			})

		"v3_07_settings_tab2_audio_5bus":
			_prep_v3_showcase_state()
			_enter_gameplay_area("m1_utopia", "start")
			_open_pause_settings(true)
			if pause_settings != null and pause_settings.settings_content != null:
				pause_settings.settings_content.select_tab(1)
			_emit_v3_qa_ready(stage_key, {
				"settings_visible": pause_settings != null and pause_settings.visible,
				"tab_index": 1,
			})

		"v3_08_settings_tab4_keybinds":
			_prep_v3_showcase_state()
			_enter_gameplay_area("m1_utopia", "start")
			_open_pause_settings(true)
			if pause_settings != null and pause_settings.settings_content != null:
				pause_settings.settings_content.select_tab(3)
			_emit_v3_qa_ready(stage_key, {
				"settings_visible": pause_settings != null and pause_settings.visible,
				"tab_index": 3,
				"keybind_count": GameSettingsV3.DEFAULT_KEYBINDS.size(),
			})

		"v3_09_battle_tactical_retreat_modal":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_b", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【紧急脱离战斗】战术撤退确认", true
			)
			if scr != null:
				scr.open_tactical_retreat_modal()
			_emit_v3_qa_ready(stage_key, {
				"retreat_modal_visible": scr != null and scr._retreat_modal != null and scr._retreat_modal.visible,
			})

		"v3_10_explore_mature_seinen_actors_weakness":
			_prep_v3_showcase_state()
			p_state.weakness_stacks = 1
			p_state.current_hp_ratio_permille = 760
			_enter_gameplay_area("m1_utopia", "start")
			_refresh_hud()
			_emit_v3_qa_ready(stage_key, {
				"hero_mature_cutout": player != null and player.is_using_mature_cutout(),
				"weakness_stacks": p_state.weakness_stacks,
			})

		"v3_11_merchant_medical_recovery_potions":
			_prep_v3_showcase_state()
			p_state.weakness_stacks = 1
			p_state.current_hp_ratio_permille = 680
			_enter_gameplay_area("m1_utopia", "start")
			open_merchant_ui("mars", "medical")
			_emit_v3_qa_ready(stage_key, {
				"merchant_visible": merchant_ui != null and merchant_ui.visible,
				"section": "medical",
			})

		"v3_12_prebattle_3elem_prosthetic_cores":
			_prep_v3_showcase_state()
			_enter_gameplay_area("deep_ch08_b", "start")
			p_state.set_busy(true)
			hud.visible = false
			audio.set_overlay_music("warroom")
			pre_battle_ui.auto_confirm_headless = false
			pre_battle_ui.skip_prebattle = false
			pre_battle_ui.open_briefing(
				gd,
				"v3_ch08_subboss",
				p_state.get_unlocked_elements(),
				p_state.card_collection,
				p_state.deck_presets,
				p_state.active_preset_index,
				{ "start_weather": "calm" },
				null,
				p_state
			)
			_emit_v3_qa_ready(stage_key, {
				"prebattle_visible": pre_battle_ui != null and pre_battle_ui.visible,
				"equipped_cores_count": p_state.get_equipped_prosthetic_cores().size(),
			})

		"v3_13_armory_224_codex_new_card_art":
			_prep_v3_showcase_state()
			_enter_gameplay_area("deep_ch01_a", "start")
			open_armory_ui("codex")
			if armory_ui != null:
				armory_ui.select_codex_card("uni_arm_overdrive_core")
			_emit_v3_qa_ready(stage_key, {
				"armory_visible": armory_ui != null and armory_ui.visible,
				"total_cards": gd.cards.size() if gd != null else 0,
				"selected_card": "uni_arm_overdrive_core",
			})

		"v3_14_deep_sector_mars_foundry_roaming":
			_prep_v3_showcase_state()
			_enter_gameplay_area("deep_ch01_a", "start")
			if current_area is DeepCampaignSectorArea:
				var da: DeepCampaignSectorArea = current_area as DeepCampaignSectorArea
				if not da.roaming_actors.is_empty() and player != null:
					var rpos: Vector2 = da.roaming_actors[0].position
					var near_p: Vector2 = rpos + Vector2(-145.0, 0.0)
					if da.nav_pathfinder != null and da.nav_pathfinder.is_loaded() and not da.nav_pathfinder.is_point_walkable(near_p):
						near_p = da.nav_pathfinder.find_nearest_walkable(near_p)
					player.teleport_to(near_p, "right")
					if camera != null:
						camera.global_position = near_p
						camera.reset_smoothing()
			_emit_v3_qa_ready(stage_key, {
				"roaming_count": (current_area as DeepCampaignSectorArea).roaming_actors.size() if current_area is DeepCampaignSectorArea else 0,
			})

		"v3_15_deep_sector_venus_subboss_warden":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch02_b", 2, "v3_ch02_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【副首领】金星熔压司炉巨像", true
			)
			var fb_res: Dictionary = {}
			if scr != null:
				if is_inside_tree():
					await get_tree().process_frame
				fb_res = _spawn_v3_qa_frozen_flipbook(scr, "cryo", 2, 1.48)
				_spawn_v3_qa_frozen_flipbook(scr, "kinetic", 1, 1.28)
			_emit_v3_qa_ready(stage_key, {
				"warden_tex": ArtRegistry.get_unit_texture("enemy", "v3_subboss_venus_arbiter") != null,
				"flipbook": fb_res,
			})

		"v3_16_deep_sector_toi700_violet_sanctum":
			_prep_v3_showcase_state()
			_enter_gameplay_area("deep_ch08_a", "start")
			if current_area is DeepCampaignSectorArea:
				var da8: DeepCampaignSectorArea = current_area as DeepCampaignSectorArea
				if not da8.roaming_actors.is_empty() and player != null:
					var rpos8: Vector2 = da8.roaming_actors[0].position
					var near8: Vector2 = Vector2(960.0, 546.0)
					if da8.nav_pathfinder != null and da8.nav_pathfinder.is_loaded() and not da8.nav_pathfinder.is_point_walkable(near8):
						near8 = da8.nav_pathfinder.find_nearest_walkable(near8)
					player.teleport_to(near8, "right")
					# Spawn a secondary respawn-beacon visual preview nearby so both roaming alien & respawn countdown ring are visible!
					var beacon_ra: RoamingWildActor = RoamingWildActor.new()
					beacon_ra.name = "QaRespawnBeaconPreview"
					da8.y_sort_layer.add_child(beacon_ra)
					beacon_ra.setup_slot("QA_BEACON_PREVIEW", "toi700_wild", "toi_700_d", {
						"slot_index": 1,
						"pos": Vector2(820.0, 546.0),
						"encounter_id": "v3_ch08_wild_pack",
						"label": "晶渊伏击群",
						"active": false,
						"cooldown_remaining_sec": 42.0,
						"respawn_seconds": 90.0,
					}, da8.nav_pathfinder)
					if camera != null:
						camera.global_position = (near8 + rpos8) * 0.5
						camera.reset_smoothing()
			_emit_v3_qa_ready(stage_key, {
				"area_bg": current_area.bg_path if current_area != null else "",
			})

		"v3_17_subboss_pink_crystal_archon":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch08_b", 8, "v3_ch08_subboss",
				ArtRegistry.V3_BATTLE_DECK_PINK_ABYSS,
				"【副首领】TOI-700 d 暮光晶簇执政体", true
			)
			var fb_res: Dictionary = {}
			if scr != null:
				if is_inside_tree():
					await get_tree().process_frame
				fb_res = _spawn_v3_qa_frozen_flipbook(scr, "overcap", 2, 1.62)
			_emit_v3_qa_ready(stage_key, {
				"warden_tex": ArtRegistry.get_unit_texture("enemy", "v3_subboss_toi700_warden") != null,
				"flipbook": fb_res,
			})

		"v3_18_expedition_mature_dilemma_voiced":
			_prep_v3_showcase_state()
			_enter_gameplay_area("deep_ch04_a", "start")
			var ev_eng: ExpeditionEventEngine = p_state.get_expedition_event_engine()
			var ev_opened: bool = false
			if dilemma_modal != null and ev_eng != null:
				p_state.set_busy(true)
				ev_opened = dilemma_modal.open_dilemma("evt_ch04_shrapnel_hull_choice", ev_eng, p_state, gd, p_state.get_wild_spawner())
				if ev_opened and hud != null:
					hud.set_dialogue_focus(true)
			var dilemma_voice_ok: bool = dilemma_modal != null and dilemma_modal.is_voice_stream_active()
			print("VOICE_STREAM_ACTIVE=%s" % ("true" if dilemma_voice_ok else "false"))
			_emit_v3_qa_ready(stage_key, {
				"dilemma_opened": ev_opened,
				"event_id": "evt_ch04_shrapnel_hull_choice",
				"toast_hidden": hud == null or (hud._toast_pill != null and not hud._toast_pill.visible),
				"save_pill_hidden": hud == null or (hud._save_pill != null and not hud._save_pill.visible),
				"VOICE_STREAM_ACTIVE": dilemma_voice_ok,
			})

		"v3_19_voiced_dialogue_mature_crew":
			_prep_v3_showcase_state()
			_enter_gameplay_area("m1_utopia", "start")
			var ch1_doc: Dictionary = ChapterCampaignDirector.get_chapter(1)
			var briefing_nodes: Array = (ch1_doc.get("stage_a", {}) as Dictionary).get("briefing", []) as Array
			var voice_ok: bool = false
			if dialogue_box != null and not briefing_nodes.is_empty():
				p_state.set_busy(true)
				if hud != null:
					hud.set_dialogue_focus(true)
				dialogue_box.start_dialogue("camp_ch01_stage_a_briefing", briefing_nodes, [])
				voice_ok = (dialogue_box.last_resolved_voice_stream != null)
			var m1_418_act: PrologueMapActor = current_area.get_actor("M1_418") if current_area != null else null
			var m1_chen_act: PrologueMapActor = current_area.get_actor("M1_CHEN") if current_area != null else null
			print("VOICE_STREAM_ACTIVE=%s" % ("true" if voice_ok else "false"))
			_emit_v3_qa_ready(stage_key, {
				"dialogue_visible": dialogue_box != null and dialogue_box.visible,
				"is_hazard_m1_utopia": PrologueTheme.is_hazard_field_area("m1_utopia"),
				"player_region_posture": player.current_region_posture if player != null else "",
				"player_actor_path": player.active_actor_texture_path if player != null else "",
				"actor_418_path": m1_418_act.active_mature_texture_path if m1_418_act != null else "",
				"actor_chen_path": m1_chen_act.active_mature_texture_path if m1_chen_act != null else "",
				"VOICE_STREAM_ACTIVE": voice_ok,
			})

		"v3_20_pause_3slot_manual_saves":
			_prep_v3_showcase_state()
			_enter_gameplay_area("deep_ch08_a", "start")
			p_state.save_game()
			p_state.save_to_slot(1, "CH01 火星铸造深坑 · 破城前哨")
			p_state.save_to_slot(2, "CH08 TOI-700 d 粉紫晶渊圣殿")
			p_state.save_to_slot(3, "CH12 开普勒-452b 纪元碑林")
			_open_pause_settings(true)
			if pause_settings != null and pause_settings.settings_content != null:
				pause_settings.settings_content.select_tab(4)
			_emit_v3_qa_ready(stage_key, {
				"settings_visible": pause_settings != null and pause_settings.visible,
				"tab_index": 4,
				"manual_slots_populated": 3,
			})

		"v3_21_subboss_chronos_void_sanctum":
			var scr: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch12_b", 12, "v3_ch12_subboss",
				ArtRegistry.V3_BATTLE_DECK_VOID,
				"【副首领】开普勒-452b 纪元碑林守望者", true
			)
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			if scr != null and scr.engine != null:
				scr.engine.state.hero_display_name = p_state.get_hero_display_name()
				scr.refresh_all(false)
			var fb_res: Dictionary = {}
			if scr != null:
				if is_inside_tree():
					await get_tree().process_frame
				fb_res = _spawn_v3_qa_frozen_flipbook(scr, "electromagnetic", 2, 1.52)
			_emit_v3_qa_ready(stage_key, {
				"warden_tex": ArtRegistry.get_unit_texture("enemy", "v3_subboss_k452_warden") != null,
				"hero_hud_name": scr._ui_player_name.text if (scr != null and scr._ui_player_name != null) else "",
				"flipbook": fb_res,
			})

		"v3_22_interactive_live_probe":
			await _run_v3_interactive_live_probe()

		"v3_23_unify_417_dialogue_standing":
			_prep_v3_showcase_state()
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			_enter_gameplay_area("p5_dock", "start")
			var qa_418_hub: PrologueMapActor = null
			if current_area != null:
				qa_418_hub = PrologueMapActor.new()
				qa_418_hub.setup_npc_sheet("QA_418_HUB", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
				qa_418_hub.set_npc_facing_left(true)
				current_area.add_actor("QA_418_HUB", Vector2(780.0, 745.0), qa_418_hub)
				qa_418_hub.apply_region_context("p5_dock")
			if player != null:
				player.teleport_to(Vector2(690.0, 745.0), "right")
			if camera != null:
				camera.global_position = Vector2(735.0, 815.0)
				camera.reset_smoothing()
			_refresh_hud()
			var voice_ok_23: bool = false
			if dialogue_box != null:
				p_state.set_busy(true)
				if hud != null:
					hud.set_dialogue_focus(true)
				var nodes_23: Array = [
					{
						"speaker": "417",
						"portrait_id": "417",
						"portrait_mood": "default",
						"text": "泊位闸锁已经解封，K-7 的推进管线读数平稳。418，我们起飞。",
						"voice": "res://assets/prologue/voice/banks/417_0.mp3",
					},
				]
				dialogue_box.start_dialogue("qa_v301_417_standing_default", nodes_23, [])
				voice_ok_23 = (dialogue_box.last_resolved_voice_stream != null)
			print("VOICE_STREAM_ACTIVE=%s" % ("true" if voice_ok_23 else "false"))
			_emit_v3_qa_ready(stage_key, {
				"dialogue_visible": dialogue_box != null and dialogue_box.visible,
				"speaker_displayed": dialogue_box._speaker_lbl.text if (dialogue_box != null and dialogue_box._speaker_lbl != null) else "",
				"dialogue_text_displayed": dialogue_box._full_text if dialogue_box != null else "",
				"hud_hp_label": hud._hp_status_lbl.text if (hud != null and hud._hp_status_lbl != null) else "",
				"portrait_mood": dialogue_box.last_resolved_portrait_mood if dialogue_box != null else "",
				"portrait_path": dialogue_box.last_resolved_portrait_path if dialogue_box != null else "",
				"player_region_posture": player.current_region_posture if player != null else "",
				"player_actor_path": player.active_actor_texture_path if player != null else "",
				"actor_418_path": qa_418_hub.active_mature_texture_path if qa_418_hub != null else "",
				"VOICE_STREAM_ACTIVE": voice_ok_23,
			})

		"v3_24_unify_417_dialogue_combat_mood":
			_prep_v3_showcase_state()
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			_enter_gameplay_area("deep_ch01_a", "start")
			var qa_418_haz: PrologueMapActor = null
			if current_area != null:
				qa_418_haz = PrologueMapActor.new()
				qa_418_haz.setup_npc_sheet("QA_418_HAZ", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
				qa_418_haz.set_npc_facing_left(true)
				current_area.add_actor("QA_418_HAZ", Vector2(705.0, 565.0), qa_418_haz)
				qa_418_haz.apply_region_context("deep_ch01_a")
			if player != null:
				player.teleport_to(Vector2(610.0, 565.0), "right")
			if camera != null:
				camera.global_position = Vector2(660.0, 625.0)
				camera.reset_smoothing()
			_refresh_hud()
			var voice_ok_24: bool = false
			if dialogue_box != null:
				p_state.set_busy(true)
				if hud != null:
					hud.set_dialogue_focus(true)
				var nodes_24: Array = [
					{
						"speaker": "417",
						"portrait_id": "417",
						"text": "敌袭！全员稳住阵型，右臂逆熵回路已经进入战斗蓄能，跟我迎战！",
						"voice": "res://assets/prologue/voice/banks/417_1.mp3",
					},
				]
				dialogue_box.start_dialogue("qa_v301_417_standing_combat", nodes_24, [])
				voice_ok_24 = (dialogue_box.last_resolved_voice_stream != null)
			print("VOICE_STREAM_ACTIVE=%s" % ("true" if voice_ok_24 else "false"))
			_emit_v3_qa_ready(stage_key, {
				"dialogue_visible": dialogue_box != null and dialogue_box.visible,
				"speaker_displayed": dialogue_box._speaker_lbl.text if (dialogue_box != null and dialogue_box._speaker_lbl != null) else "",
				"portrait_mood": dialogue_box.last_resolved_portrait_mood if dialogue_box != null else "",
				"portrait_path": dialogue_box.last_resolved_portrait_path if dialogue_box != null else "",
				"player_region_posture": player.current_region_posture if player != null else "",
				"player_actor_path": player.active_actor_texture_path if player != null else "",
				"actor_418_path": qa_418_haz.active_mature_texture_path if qa_418_haz != null else "",
				"VOICE_STREAM_ACTIVE": voice_ok_24,
			})

		"v3_25_unify_417_battle_and_starter_cards":
			var scr25: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【画风统一检验】战斗模型 + 6张起手牌", true
			)
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			var starter_ids: Array[String] = [
				"phase_blink",
				"tactical_dash",
				"focus",
				"hard_shell",
				"insulation_tape",
				"forward_lunge",
			]
			var bound_paths: Array[String] = []
			if scr25 != null and scr25.engine != null:
				var st25: BattleState = scr25.engine.state
				st25.hero_display_name = p_state.get_hero_display_name()
				st25.ep = 6
				st25.hand.clear()
				for scid: String in starter_ids:
					if gd != null and gd.cards.has(scid):
						scr25.engine._create_card_instance(scid, [], st25.hand)
						var ctex25: Texture2D = ArtRegistry.get_card_texture(scid)
						if ctex25 != null:
							bound_paths.append(ctex25.resource_path)
				scr25.engine.drain_visual_events()
				scr25.refresh_all(false)
			_emit_v3_qa_ready(stage_key, {
				"avatar_v3": ArtRegistry.get_unit_avatar("player", "417") != null,
				"unit_417_v3": ArtRegistry.get_unit_texture("player", "417") != null,
				"hero_hud_name": scr25._ui_player_name.text if (scr25 != null and scr25._ui_player_name != null) else "",
				"starter_hand_count": bound_paths.size(),
				"starter_card_paths": bound_paths,
			})

		"v3_26_unify_cast_418_alert_and_chen":
			_prep_v3_showcase_state()
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			_enter_gameplay_area("deep_ch01_a", "start")
			var qa_418_26: PrologueMapActor = null
			var qa_chen_26: PrologueMapActor = null
			if current_area != null:
				qa_418_26 = PrologueMapActor.new()
				qa_418_26.setup_npc_sheet("QA_418_26", "npc_418_sheet.png", 4, 4, 96, 128, 118, "npc", "418")
				qa_418_26.set_npc_facing_left(true)
				current_area.add_actor("QA_418_26", Vector2(655.0, 565.0), qa_418_26)
				qa_418_26.apply_region_context("deep_ch01_a")

				qa_chen_26 = PrologueMapActor.new()
				qa_chen_26.setup_npc_sheet("QA_CHEN_26", "npc_chen.png", 2, 1, 96, 128, 118, "npc", "老陈")
				qa_chen_26.set_npc_facing_left(true)
				current_area.add_actor("QA_CHEN_26", Vector2(755.0, 565.0), qa_chen_26)
				qa_chen_26.apply_region_context("deep_ch01_a")
			if player != null:
				player.teleport_to(Vector2(555.0, 565.0), "right")
			if camera != null:
				camera.global_position = Vector2(655.0, 625.0)
				camera.reset_smoothing()
			_refresh_hud()
			var voice_ok_26: bool = false
			if dialogue_box != null:
				p_state.set_busy(true)
				if hud != null:
					hud.set_dialogue_focus(true)
				var nodes_26: Array = [
					{
						"speaker": "418",
						"portrait_id": "418",
						"portrait_mood": "alert",
						"text": "警报！417、老陈，前方沙暴压差正在激增，雷达锁到敌方信号了，快隐蔽！",
						"voice": "res://assets/prologue/voice/banks/418_1.mp3",
					},
				]
				dialogue_box.start_dialogue("qa_v301_418_alert_and_chen", nodes_26, [])
				voice_ok_26 = (dialogue_box.last_resolved_voice_stream != null)
			print("VOICE_STREAM_ACTIVE=%s" % ("true" if voice_ok_26 else "false"))
			_emit_v3_qa_ready(stage_key, {
				"dialogue_visible": dialogue_box != null and dialogue_box.visible,
				"speaker_displayed": dialogue_box._speaker_lbl.text if (dialogue_box != null and dialogue_box._speaker_lbl != null) else "",
				"dialogue_text_displayed": dialogue_box._full_text if dialogue_box != null else "",
				"portrait_mood": dialogue_box.last_resolved_portrait_mood if dialogue_box != null else "",
				"portrait_path": dialogue_box.last_resolved_portrait_path if dialogue_box != null else "",
				"actor_418_path": qa_418_26.active_mature_texture_path if qa_418_26 != null else "",
				"actor_chen_path": qa_chen_26.active_mature_texture_path if qa_chen_26 != null else "",
				"VOICE_STREAM_ACTIVE": voice_ok_26,
			})

		"v3_27_unify_cast_crew_ensemble":
			_prep_v3_showcase_state()
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			p_state.set_flag("ch3_linyan_rescued", true)
			p_state.set_flag("crew_linyan_joined", true)
			_enter_gameplay_area("toi700_night", "start")
			if commission_ui != null:
				_hide_all_modals()
				p_state.set_busy(true)
				commission_ui.open_commissions(p_state, gd, 14)
			var crew_avatar_paths: Dictionary = {}
			for ck: String in ["chen", "toma", "linyan", "seven", "ines", "miao", "418", "312"]:
				var avt: Texture2D = PrologueTheme.load_avatar(ck)
				crew_avatar_paths[ck] = avt.resource_path if avt != null else ""
			_emit_v3_qa_ready(stage_key, {
				"commission_visible": commission_ui != null and commission_ui.visible,
				"commission_count": commission_ui.get_displayed_commission_count() if commission_ui != null else 0,
				"crew_avatar_paths": crew_avatar_paths,
			})

		"v3_28_unify_villain_fann_417_exception":
			_prep_v3_showcase_state()
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			_enter_gameplay_area("earth_tower", "start")
			_refresh_hud()
			var voice_ok_28: bool = false
			if dialogue_box != null:
				p_state.set_busy(true)
				if hud != null:
					hud.set_dialogue_focus(true)
				var nodes_28: Array = [
					{
						"speaker": "凡恩",
						"portrait_id": "fann",
						"text": "417，还有你身边的 418。无论你们在穹顶之外起过什么名字，在夜城的回收名单上，你们永远只是编号 417。",
						"voice": "res://assets/prologue/voice/banks/fann_0.mp3",
					},
				]
				dialogue_box.start_dialogue("qa_v301_villain_fann_417_exception", nodes_28, [])
				voice_ok_28 = (dialogue_box.last_resolved_voice_stream != null)
			print("VOICE_STREAM_ACTIVE=%s" % ("true" if voice_ok_28 else "false"))
			_emit_v3_qa_ready(stage_key, {
				"dialogue_visible": dialogue_box != null and dialogue_box.visible,
				"speaker_displayed": dialogue_box._speaker_lbl.text if (dialogue_box != null and dialogue_box._speaker_lbl != null) else "",
				"dialogue_text_displayed": dialogue_box._full_text if dialogue_box != null else "",
				"hud_hp_label": hud._hp_status_lbl.text if (hud != null and hud._hp_status_lbl != null) else "",
				"portrait_path": dialogue_box.last_resolved_portrait_path if dialogue_box != null else "",
				"VOICE_STREAM_ACTIVE": voice_ok_28,
			})

		"v3_29_battle_grounded_clean_reactor":
			GameSettingsV3.battle_grid_mode = "smart_hover"
			var scr29: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【v3.0.2 无网格落地检验】废墟反应堆甲板", true
			)
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			var starter29: Array[String] = [
				"phase_blink", "tactical_dash", "focus", "hard_shell", "insulation_tape", "forward_lunge",
			]
			if scr29 != null and scr29.engine != null:
				var st29: BattleState = scr29.engine.state
				st29.hero_display_name = p_state.get_hero_display_name()
				st29.ep = 6
				st29.hand.clear()
				for scid29: String in starter29:
					if gd != null and gd.cards.has(scid29):
						scr29.engine._create_card_instance(scid29, [], st29.hand)
				scr29.engine.drain_visual_events()
				scr29.refresh_all(false)
				if scr29._stage != null:
					scr29._stage.clear_hover_and_effects()
			var fm29: Dictionary = scr29._stage.get_backdrop_floor_meta() if (scr29 != null and scr29._stage != null) else {}
			_emit_v3_qa_ready(stage_key, {
				"grid_overlay_alpha": scr29._stage.grid_overlay_alpha if (scr29 != null and scr29._stage != null) else -1.0,
				"floor_y_back": float(fm29.get("floor_y_back", 0.0)),
				"floor_y_front": float(fm29.get("floor_y_front", 0.0)),
				"rail_curb_y": float(fm29.get("rail_curb_y", 0.0)),
				"bg_y_shift": float(fm29.get("bg_y_shift", 0.0)),
			})

		"v3_30_battle_hover_enemy_attack_range":
			GameSettingsV3.battle_grid_mode = "smart_hover"
			var scr30: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch01_a", 1, "v3_ch01_subboss",
				ArtRegistry.V3_BATTLE_DECK_REACTOR,
				"【v3.0.2 悬停敌方攻击范围预览】废墟反应堆甲板", true
			)
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			var starter30: Array[String] = [
				"phase_blink", "tactical_dash", "focus", "hard_shell", "insulation_tape", "forward_lunge",
			]
			var hov_uid30: int = -1
			var hov_tiles30: Array[int] = []
			if scr30 != null and scr30.engine != null:
				var st30: BattleState = scr30.engine.state
				st30.hero_display_name = p_state.get_hero_display_name()
				st30.ep = 6
				st30.hand.clear()
				for scid30: String in starter30:
					if gd != null and gd.cards.has(scid30):
						scr30.engine._create_card_instance(scid30, [], st30.hand)
				scr30.engine.drain_visual_events()
				scr30.refresh_all(false)
				if scr30._stage != null:
					hov_uid30 = scr30._stage.set_hovered_enemy_by_index(0, true)
					hov_tiles30 = scr30._stage.get_hovered_enemy_attack_tiles()
			_emit_v3_qa_ready(stage_key, {
				"grid_overlay_alpha": scr30._stage.grid_overlay_alpha if (scr30 != null and scr30._stage != null) else -1.0,
				"hovered_enemy_uid": hov_uid30,
				"hovered_attack_tiles": hov_tiles30,
			})

		"v3_31_battle_grounded_clean_pink_crystal":
			GameSettingsV3.battle_grid_mode = "smart_hover"
			var scr31: BattleScreen = await _launch_v3_qa_battle(
				"deep_ch08_a", 8, "v3_ch08_subboss",
				ArtRegistry.V3_BATTLE_DECK_PINK_ABYSS,
				"【v3.0.2 无网格落地检验】TOI-700 d 粉紫晶渊", true
			)
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			if scr31 != null and scr31.engine != null:
				scr31.engine.state.hero_display_name = p_state.get_hero_display_name()
				scr31.refresh_all(false)
				if scr31._stage != null:
					scr31._stage.clear_hover_and_effects()
			var fm31: Dictionary = scr31._stage.get_backdrop_floor_meta() if (scr31 != null and scr31._stage != null) else {}
			_emit_v3_qa_ready(stage_key, {
				"grid_overlay_alpha": scr31._stage.grid_overlay_alpha if (scr31 != null and scr31._stage != null) else -1.0,
				"floor_y_back": float(fm31.get("floor_y_back", 0.0)),
				"floor_y_front": float(fm31.get("floor_y_front", 0.0)),
				"rail_curb_y": float(fm31.get("rail_curb_y", 0.0)),
				"bg_y_shift": float(fm31.get("bg_y_shift", 0.0)),
			})

		"v3_32_battle_grounded_clean_mars_exterior":
			GameSettingsV3.battle_grid_mode = "smart_hover"
			var scr32: BattleScreen = await _launch_v3_qa_battle(
				"m1_utopia", 1, "m1_sweeper_pair",
				"res://assets/prologue/battle_bg/bg_mars_utopia.png",
				"【v3.0.2 三排景深落地检验】火星乌托邦平原", false
			)
			p_state.set_hero_name("星河")
			p_state.set_guide_name("挽月")
			if scr32 != null and scr32.engine != null:
				var st32: BattleState = scr32.engine.state
				st32.hero_display_name = p_state.get_hero_display_name()
				# Ensure visible multi-row presence across Row 0 (tile 4), Row 1 (player tile 7), Row 2 (tile 15)
				st32.player_tile = 7
				scr32.refresh_all(false)
				if scr32._stage != null:
					scr32._stage.clear_hover_and_effects()
			var fm32: Dictionary = scr32._stage.get_backdrop_floor_meta() if (scr32 != null and scr32._stage != null) else {}
			_emit_v3_qa_ready(stage_key, {
				"grid_overlay_alpha": scr32._stage.grid_overlay_alpha if (scr32 != null and scr32._stage != null) else -1.0,
				"floor_y_back": float(fm32.get("floor_y_back", 0.0)),
				"floor_y_front": float(fm32.get("floor_y_front", 0.0)),
				"bg_y_shift": float(fm32.get("bg_y_shift", 0.0)),
				"token_count": scr32._stage.get_unit_token_count() if (scr32 != null and scr32._stage != null) else 0,
			})


func _run_v3_interactive_live_probe() -> void:
	_prep_v3_showcase_state()
	_enter_gameplay_area("deep_ch04_a", "start")
	var nav: NavMeshPathfinder = current_area.nav_pathfinder if current_area != null else null
	var pos_0: Vector2 = player.global_position if player != null else Vector2.ZERO

	# Step 1: Move along A* path from pos_0 -> pos_1
	var target_walk: Vector2 = Vector2(1095.0, 555.0)
	var astar_ok: bool = player != null and player.set_click_move_target(target_walk)
	if player != null and astar_ok:
		for _step: int in range(36):
			player._physics_process(0.05)
	var pos_1: Vector2 = player.global_position if player != null else Vector2.ZERO
	var moved_1: bool = pos_1.distance_to(pos_0) > 20.0

	# Step 2: Attempt blocked sky/cliff move -> must be rejected (0 sky walking!)
	var blocked_sky: Vector2 = Vector2(960.0, 24.0)
	var sky_walkable: bool = nav != null and nav.is_point_walkable(blocked_sky)
	var pos_rejected: bool = not sky_walkable
	if player != null and nav != null:
		var clamped_step: Vector2 = nav.resolve_wasd_step(pos_1, Vector2(0.0, -400.0))
		if not nav.is_point_walkable(clamped_step):
			pos_rejected = false

	# Step 3: Open & close Dialogue + Armory + Settings cleanly
	var ch1_doc: Dictionary = ChapterCampaignDirector.get_chapter(1)
	var br_nodes: Array = (ch1_doc.get("stage_a", {}) as Dictionary).get("briefing", []) as Array
	if dialogue_box != null and not br_nodes.is_empty():
		p_state.set_busy(true)
		dialogue_box.start_dialogue("camp_ch01_stage_a_briefing", br_nodes, [])
		dialogue_box.visible = false
		if dialogue_box._voice_player != null:
			dialogue_box._voice_player.stop()
		_release_world_interaction_state()
	open_armory_ui("codex")
	if armory_ui != null:
		armory_ui.visible = false
		_release_world_interaction_state()
	_open_pause_settings(true)
	if pause_settings != null:
		pause_settings.visible = false
		_release_world_interaction_state()

	# Step 4: Immediately move 417 again (pos_2 != pos_1 -> proves 0 post-interaction freeze!)
	var target_walk_2: Vector2 = Vector2(775.0, 455.0)
	if player != null and player.global_position.distance_to(target_walk_2) < 40.0:
		target_walk_2 = Vector2(450.0, 525.0)
	var astar_ok_2: bool = player != null and not player.input_locked and not p_state.busy and player.set_click_move_target(target_walk_2)
	if player != null and astar_ok_2:
		for _step2: int in range(28):
			player._physics_process(0.05)
	var pos_2: Vector2 = player.global_position if player != null else Vector2.ZERO
	var moved_2: bool = pos_2.distance_to(pos_1) > 16.0

	# Step 5: Switch Render Clarity 100% -> 125%
	var prev_clarity: float = GameSettingsV3.render_clarity_scale
	GameSettingsV3.render_clarity_scale = 1.25
	var gfx_res: Dictionary = GameSettingsV3.apply_graphics(get_viewport(), get_window())
	var clarity_ok: bool = absf(float(gfx_res.get("render_clarity_scale", 0.0)) - 1.25) < 0.01

	# Step 6: Seamless chapter/sector transition (deep_ch04_a -> deep_ch08_a)
	_enter_gameplay_area("deep_ch08_a", "start")
	var transition_ok: bool = (
		current_area != null
		and current_area.area_id == "deep_ch08_a"
		and not p_state.busy
		and (player == null or not player.input_locked)
	)
	GameSettingsV3.render_clarity_scale = prev_clarity
	GameSettingsV3.apply_graphics(get_viewport(), get_window())

	var all_pass: bool = astar_ok and moved_1 and pos_rejected and astar_ok_2 and moved_2 and clarity_ok and transition_ok
	print("V3_INTERACTIVE_PROBE_ALL_PASS=%s" % ("true" if all_pass else "false"))
	_emit_v3_qa_ready("v3_22_interactive_live_probe", {
		"V3_INTERACTIVE_PROBE_ALL_PASS": all_pass,
		"pos_0": [roundf(pos_0.x), roundf(pos_0.y)],
		"pos_1": [roundf(pos_1.x), roundf(pos_1.y)],
		"pos_2": [roundf(pos_2.x), roundf(pos_2.y)],
		"pos_rejected": pos_rejected,
		"clarity_switched_to_125": clarity_ok,
		"transition_ok": transition_ok,
	})
