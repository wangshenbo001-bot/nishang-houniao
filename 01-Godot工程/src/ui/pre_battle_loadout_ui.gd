class_name PreBattleLoadoutUI
extends Control
## Flagship v2.1 Cosmic-Cyberpunk Starship Bridge Tactical Briefing & 3-Element / 5x30 Loadout Console.
## Features:
## - Asymmetric 45° cut-corner hand-inked cosmic-nebula armor plates (letting painted holotable breathe)
## - Live Holographic Boss/Enemy Scanner Projection Stage with glowing emitter pedestal & segmented HP/Shield bar
## - Interlocking 3-Element Hexagonal Triad Reactor Matrix with glowing synergy plasma conduits
## - Glowing Neon Cyber-Equalizer Cost-Curve Spectrum (0-1..11-14 Overcap)
## - Commercial CCG Panoramic Card-Art Magazine Decklist Cartridges + Mecha Ignition ENGAGE Trigger
## Responsive from 1280x720 up to 1920x1080 with zero plain ColorRect placeholders.

signal loadout_confirmed(equipped_elements: Array, deck_cards: Array, active_preset_idx: int)
signal cancelled

const ROMAN_SLOTS: Array[String] = ["I", "II", "III", "IV", "V"]
const CURVE_BUCKETS: Array[String] = ["0-1", "2-3", "4-6", "7-10", "11-14"]
const CURVE_LABELS: Array[String] = ["0-1", "2-3", "4-6", "7-10", "11-14超限"]
const Z_PREBATTLE: int = 96

var auto_confirm_headless: bool = false
var skip_prebattle: bool = false

var _gd: GameData = null
var _reg: OntologyRegistry = null
var _prologue_state: Node = null
var _encounter_id: String = ""
var _battle_opts: Dictionary = {}
var _briefing: Dictionary = {}

var _unlocked_elements: Array[String] = []
var _collection: Dictionary = {}
var _presets: Array[Dictionary] = []
var _active_preset_idx: int = 0
var _equipped_elements: Array[String] = []
var _deck_cards: Array[String] = []
var _drawer_expanded: bool = false
var _selected_enemy_idx: int = 0

var _bg_tex: Texture2D = null
var _anim_t: float = 0.0

# Header widgets
var _title_lbl: Label = null
var _tier_badge: Label = null
var _weather_lbl: Label = null
var _weather_desc_lbl: Label = null
var _weather_glyph_ctrl: Control = null
var _back_btn: Button = null

# Left column: Live Holographic Target Scanner & Enemy Roster
var _holo_stage_ctrl: Control = null
var _holo_sprite_rect: TextureRect = null
var _holo_name_lbl: Label = null
var _holo_tags_lbl: Label = null
var _holo_hp_bar_ctrl: Control = null
var _holo_wr_hb: HBoxContainer = null
var _holo_intents_hb: HBoxContainer = null
var _enemy_list_vb: VBoxContainer = null
var _hints_lbl: Label = null

# Center-top: Interlocking Hexagonal 3-Element Triad Reactor + 7-Element Cartridge Arsenal
var _triad_reactor_ctrl: Control = null
var _triad_slot_rects: Array[Rect2] = []
var _elem_grid: GridContainer = null
var _elem_cards: Dictionary[String, Button] = {}
var _counter_match_lbl: Label = null
var _resonance_lbl: Label = null
var _elem_slot_lbl: Label = null

# Center-bottom & Right: 5x30 Presets, Cyber-Equalizer Curve & Panoramic Card-Art Decklist
var _preset_tabs: Array[Button] = []
var _preset_name_edit: LineEdit = null
var _smart_build_btn: Button = null
var _save_preset_btn: Button = null
var _toggle_drawer_btn: Button = null
var _curve_chart: Control = null
var _deck_count_lbl: Label = null
var _validation_lbl: Label = null
var _deck_list_vb: VBoxContainer = null
var _collection_drawer_panel: PanelContainer = null
var _collection_list_vb: VBoxContainer = null
var _prosthetic_cores_panel: PanelContainer = null
var _prosthetic_cores_lbl: Label = null
var _prosthetic_cores_hb: HFlowContainer = null
var _status_toast_lbl: Label = null
var _engage_btn: Button = null


func _init() -> void:
	name = "PreBattleLoadoutUI"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = Z_PREBATTLE
	visible = false
	_build_ui()


func _build_ui() -> void:
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 7)
	margin.add_child(root_vb)

	# =========================================================================
	# 1. TOP COMMAND MASTHEAD (Angled Cyberpunk HUD Visor Bar)
	# =========================================================================
	var hdr_panel: PanelContainer = PanelContainer.new()
	hdr_panel.name = "PreBattleHeader"
	hdr_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CYBER_CYAN, 0.72, 10, 24, 14))
	CommercialUiTheme.attach_cyber_plate(hdr_panel, CommercialUiTheme.COL_CYBER_CYAN, 0.72, 18.0, 22.0, false, true, "cyber_header_banner_plate.png", true)
	root_vb.add_child(hdr_panel)

	var hdr_hb: HBoxContainer = HBoxContainer.new()
	hdr_hb.add_theme_constant_override("separation", 12)
	hdr_panel.add_child(hdr_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr_hb.add_child(title_vb)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	title_vb.add_child(title_row)

	var k_lbl: Label = _make_cyber_lbl("// TACTICAL.BRIEFING · 逆熵战前整备", 11, CommercialUiTheme.COL_CYBER_CYAN, "telemetry")
	title_row.add_child(k_lbl)

	_tier_badge = _make_cyber_lbl("【战术遭遇】", 10, CommercialUiTheme.COL_GOLD_BRIGHT, "header")
	title_row.add_child(_tier_badge)

	_title_lbl = _make_cyber_lbl("未知战区", 20, CommercialUiTheme.COL_GOLD_BRIGHT, "display")
	title_vb.add_child(_title_lbl)

	# Holographic Star-Sign Astrolabe Capsule (wide + smart 2-line wrap, 0 truncation)
	var w_panel: PanelContainer = PanelContainer.new()
	w_panel.name = "WeatherForecastPanel"
	w_panel.custom_minimum_size = Vector2(424.0, 0.0)
	w_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYBER_CYAN, CommercialUiTheme.COL_NEBULA_GLASS, 0.78, 7, 12, 6))
	hdr_hb.add_child(w_panel)

	var w_outer_hb: HBoxContainer = HBoxContainer.new()
	w_outer_hb.add_theme_constant_override("separation", 8)
	w_panel.add_child(w_outer_hb)

	_weather_glyph_ctrl = Control.new()
	_weather_glyph_ctrl.custom_minimum_size = Vector2(30.0, 30.0)
	_weather_glyph_ctrl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_weather_glyph_ctrl.draw.connect(_draw_weather_astrolabe_emblem)
	w_outer_hb.add_child(_weather_glyph_ctrl)

	var w_vb: VBoxContainer = VBoxContainer.new()
	w_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_vb.add_theme_constant_override("separation", 1)
	w_outer_hb.add_child(w_vb)

	_weather_lbl = _make_cyber_lbl("星象预报 · 静谧", 11, CommercialUiTheme.COL_CYAN_BRIGHT, "header")
	w_vb.add_child(_weather_lbl)

	_weather_desc_lbl = _make_cyber_lbl("常规星象环境", 10, CommercialUiTheme.COL_TEXT_SECONDARY, "tactical")
	_weather_desc_lbl.custom_minimum_size = Vector2(368.0, 0.0)
	_weather_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weather_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_weather_desc_lbl.clip_text = false
	w_vb.add_child(_weather_desc_lbl)

	_back_btn = Button.new()
	_back_btn.name = "BackButton"
	_back_btn.text = "ESC // 返回"
	_back_btn.custom_minimum_size = Vector2(108.0, 36.0)
	_back_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	CommercialUiTheme.style_tab_button(_back_btn, false, CommercialUiTheme.COL_ENTROPY_GOLD)
	_back_btn.pressed.connect(close_cancelled)
	hdr_hb.add_child(_back_btn)

	# =========================================================================
	# 2. MAIN 3-COLUMN STARSHIP BRIDGE BODY
	# =========================================================================
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 11)
	root_vb.add_child(body_hb)

	# -------------------------------------------------------------------------
	# LEFT BAY (340px-380px): Live Holographic Boss/Enemy Scanner Projection
	# -------------------------------------------------------------------------
	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.name = "OpponentDossierPanel"
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.06
	left_panel.custom_minimum_size = Vector2(340.0, 0.0)
	left_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CYBER_MAGENTA, 0.72, 10, 24, 14))
	CommercialUiTheme.attach_cyber_plate(left_panel, CommercialUiTheme.COL_CYBER_MAGENTA.lerp(CommercialUiTheme.COL_ENTROPY_GOLD, 0.25), 0.72, 18.0, 22.0, true, true, "", true)
	body_hb.add_child(left_panel)

	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 2)
	left_panel.add_child(left_vb)

	var left_hdr: HBoxContainer = HBoxContainer.new()
	left_hdr.add_theme_constant_override("separation", 6)
	left_vb.add_child(left_hdr)
	var left_title: Label = _make_cyber_lbl("// TARGET.SCAN · 敌情全息扫描", 12, CommercialUiTheme.COL_GOLD_BRIGHT, "header")
	left_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_hdr.add_child(left_title)
	var scan_tag: Label = _make_cyber_lbl("LOCK-ON", 10, CommercialUiTheme.COL_CYBER_MAGENTA, "telemetry")
	left_hdr.add_child(scan_tag)

	# Heroic Holographic Target Projection Stage (trimmed by 30px so AI tactical advice sits with >= 12px spare room!)
	_holo_stage_ctrl = Control.new()
	_holo_stage_ctrl.name = "HoloTargetProjectionStage"
	_holo_stage_ctrl.custom_minimum_size = Vector2(0.0, 126.0)
	_holo_stage_ctrl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_holo_stage_ctrl.size_flags_stretch_ratio = 1.25
	_holo_stage_ctrl.clip_contents = true
	_holo_stage_ctrl.draw.connect(_draw_holo_projection_stage)
	left_vb.add_child(_holo_stage_ctrl)

	_holo_sprite_rect = TextureRect.new()
	_holo_sprite_rect.name = "HoloEnemySprite"
	_holo_sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holo_sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_holo_sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_holo_sprite_rect.anchor_left = 0.14
	_holo_sprite_rect.anchor_right = 0.86
	_holo_sprite_rect.anchor_top = 0.04
	_holo_sprite_rect.anchor_bottom = 0.86
	_holo_stage_ctrl.add_child(_holo_sprite_rect)

	# Active Target Identity + Segmented Cyber-Armor HP/Shield Bar
	var target_hdr_hb: HBoxContainer = HBoxContainer.new()
	target_hdr_hb.add_theme_constant_override("separation", 6)
	left_vb.add_child(target_hdr_hb)
	_holo_name_lbl = _make_cyber_lbl("敌方目标", 15, CommercialUiTheme.COL_TEXT_PRIMARY, "display")
	_holo_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_holo_name_lbl.clip_text = true
	target_hdr_hb.add_child(_holo_name_lbl)
	_holo_tags_lbl = _make_cyber_lbl("◆ 机械", 10, CommercialUiTheme.COL_CYAN_BRIGHT, "telemetry")
	target_hdr_hb.add_child(_holo_tags_lbl)

	_holo_hp_bar_ctrl = Control.new()
	_holo_hp_bar_ctrl.name = "HoloSegmentedHpBar"
	_holo_hp_bar_ctrl.custom_minimum_size = Vector2(0.0, 22.0)
	_holo_hp_bar_ctrl.draw.connect(_draw_holo_hp_bar)
	left_vb.add_child(_holo_hp_bar_ctrl)

	# Glowing Weakness & Resistance Neon Chips
	_holo_wr_hb = HBoxContainer.new()
	_holo_wr_hb.add_theme_constant_override("separation", 5)
	left_vb.add_child(_holo_wr_hb)

	# Deterministic Tactical Intent Timeline Cards (T1 / T2)
	_holo_intents_hb = HBoxContainer.new()
	_holo_intents_hb.name = "HoloIntentTimeline"
	_holo_intents_hb.add_theme_constant_override("separation", 4)
	left_vb.add_child(_holo_intents_hb)

	# Selectable Enemy Roster List (1 compact cyber-chip per enemy in encounter)
	var enemy_sc: ScrollContainer = ScrollContainer.new()
	enemy_sc.custom_minimum_size = Vector2(0.0, 44.0)
	enemy_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	enemy_sc.size_flags_stretch_ratio = 0.58
	left_vb.add_child(enemy_sc)

	_enemy_list_vb = VBoxContainer.new()
	_enemy_list_vb.name = "EnemyRosterList"
	_enemy_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_enemy_list_vb.add_theme_constant_override("separation", 3)
	enemy_sc.add_child(_enemy_list_vb)

	# Bottom AI Tactical Counter-Tip (>= 56px tall with 10px bottom padding -> 2 full CJK lines unclipped!)
	var hint_box: PanelContainer = PanelContainer.new()
	hint_box.name = "AiTacticalHintBox"
	hint_box.custom_minimum_size = Vector2(0.0, 56.0)
	hint_box.size_flags_vertical = Control.SIZE_SHRINK_END
	var hint_sb: StyleBoxFlat = CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYAN_DIM, CommercialUiTheme.COL_NEBULA_GLASS, 0.86, 6, 10, 8)
	hint_sb.content_margin_bottom = 10.0
	hint_box.add_theme_stylebox_override("panel", hint_sb)
	left_vb.add_child(hint_box)

	_hints_lbl = _make_cyber_lbl("战术提示：针对敌方弱点配置 3 元素与 30 张构筑卡组。", 11, CommercialUiTheme.COL_TEXT_SECONDARY, "tactical")
	_hints_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hints_lbl.clip_text = false
	_hints_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hint_box.add_child(_hints_lbl)

	# -------------------------------------------------------------------------
	# CENTER BAY: Interlocking Hexagonal Triad Reactor + Cyber-Spectrum Presets
	# -------------------------------------------------------------------------
	var center_vb: VBoxContainer = VBoxContainer.new()
	center_vb.name = "CenterLoadoutColumn"
	center_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_vb.size_flags_stretch_ratio = 1.46
	center_vb.add_theme_constant_override("separation", 7)
	body_hb.add_child(center_vb)

	# Center-Top: 3-Element Triad Reactor Matrix
	var elem_panel: PanelContainer = PanelContainer.new()
	elem_panel.name = "ElementLoadoutRack"
	elem_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CYBER_CYAN, 0.72, 10, 24, 14))
	CommercialUiTheme.attach_cyber_plate(elem_panel, CommercialUiTheme.COL_CYBER_CYAN, 0.72, 18.0, 22.0, true, true, "", true)
	center_vb.add_child(elem_panel)

	var elem_vb: VBoxContainer = VBoxContainer.new()
	elem_vb.add_theme_constant_override("separation", 4)
	elem_panel.add_child(elem_vb)

	var elem_hdr: HBoxContainer = HBoxContainer.new()
	elem_vb.add_child(elem_hdr)
	var el_t: Label = _make_cyber_lbl("// TRIAD.REACTOR · 三元炉心挂载矩阵", 12, CommercialUiTheme.COL_CYAN_BRIGHT, "header")
	el_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elem_hdr.add_child(el_t)
	_elem_slot_lbl = _make_cyber_lbl("0 / 3", 13, CommercialUiTheme.COL_GOLD_BRIGHT, "display")
	elem_hdr.add_child(_elem_slot_lbl)

	# 3 Interlocking Sculptural Hexagonal Reactor Cores with Glowing Plasma Conduits
	_triad_reactor_ctrl = Control.new()
	_triad_reactor_ctrl.name = "TriadHexReactorMatrix"
	_triad_reactor_ctrl.custom_minimum_size = Vector2(0.0, 72.0)
	_triad_reactor_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	_triad_reactor_ctrl.draw.connect(_draw_triad_hex_reactor)
	_triad_reactor_ctrl.gui_input.connect(_on_triad_reactor_input)
	elem_vb.add_child(_triad_reactor_ctrl)

	# 7-Element Cartridge Arsenal Grid
	_elem_grid = GridContainer.new()
	_elem_grid.name = "ElementGrid"
	_elem_grid.columns = 4
	_elem_grid.add_theme_constant_override("h_separation", 6)
	_elem_grid.add_theme_constant_override("v_separation", 4)
	elem_vb.add_child(_elem_grid)

	var syn_box: PanelContainer = PanelContainer.new()
	syn_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_COSMIC_VIOLET, CommercialUiTheme.COL_NEBULA_GLASS, 0.84, 6, 10, 5))
	elem_vb.add_child(syn_box)

	var syn_vb: VBoxContainer = VBoxContainer.new()
	syn_vb.add_theme_constant_override("separation", 2)
	syn_box.add_child(syn_vb)

	_counter_match_lbl = _make_cyber_lbl("克制分析加载中...", 11, CommercialUiTheme.COL_EMERALD, "header")
	_counter_match_lbl.name = "CounterMatchLabel"
	syn_vb.add_child(_counter_match_lbl)

	_resonance_lbl = _make_cyber_lbl("", 10, CommercialUiTheme.COL_TEXT_SECONDARY, "tactical")
	_resonance_lbl.name = "ResonancePreviewLabel"
	_resonance_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	syn_vb.add_child(_resonance_lbl)

	# Center-Bottom: 5x30 Tactical Presets & Glowing Cyber-Equalizer Spectrum
	var preset_panel: PanelContainer = PanelContainer.new()
	preset_panel.name = "PresetWorkbenchPanel"
	preset_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preset_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_ENTROPY_GOLD, 0.72, 10, 24, 14))
	CommercialUiTheme.attach_cyber_plate(preset_panel, CommercialUiTheme.COL_ENTROPY_GOLD, 0.72, 18.0, 22.0, true, true, "", true)
	center_vb.add_child(preset_panel)

	var pr_vb: VBoxContainer = VBoxContainer.new()
	pr_vb.add_theme_constant_override("separation", 4)
	preset_panel.add_child(pr_vb)

	var pr_hdr: Label = _make_cyber_lbl("// LOADOUT.PRESETS · 战术构筑预设 & 能耗频谱", 11, CommercialUiTheme.COL_GOLD_BRIGHT, "header")
	pr_vb.add_child(pr_hdr)

	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.name = "PresetTabs"
	tab_hb.add_theme_constant_override("separation", 5)
	pr_vb.add_child(tab_hb)
	_preset_tabs.clear()
	for i: int in range(DeckBuilder.PRESET_SLOTS):
		var tb: Button = Button.new()
		tb.name = "PresetTab_%d" % i
		tb.text = "预设 %s" % ROMAN_SLOTS[i]
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 28.0)
		var slot_cap: int = i
		tb.pressed.connect(func() -> void: select_preset(slot_cap))
		tab_hb.add_child(tb)
		_preset_tabs.append(tb)

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 6)
	pr_vb.add_child(act_hb)

	_preset_name_edit = LineEdit.new()
	_preset_name_edit.name = "PresetNameEdit"
	_preset_name_edit.placeholder_text = "预设代号"
	_preset_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_name_edit.custom_minimum_size = Vector2(102.0, 30.0)
	_preset_name_edit.add_theme_font_override("font", CommercialUiTheme.get_tactical_font(false))
	_preset_name_edit.add_theme_stylebox_override("normal", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_GUNMETAL_BEVEL, CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.90, 5, 8, 4))
	_preset_name_edit.add_theme_stylebox_override("focus", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYBER_CYAN, CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.95, 5, 8, 4))
	_preset_name_edit.text_changed.connect(_on_preset_name_changed)
	act_hb.add_child(_preset_name_edit)

	_smart_build_btn = Button.new()
	_smart_build_btn.name = "SmartRecommendButton"
	_smart_build_btn.text = "★ 智能针对配卡"
	_smart_build_btn.custom_minimum_size = Vector2(142.0, 30.0)
	CommercialUiTheme.style_cta_button(_smart_build_btn, CommercialUiTheme.COL_CYBER_CYAN, Color("#0A2D42"))
	_smart_build_btn.pressed.connect(apply_smart_recommendation)
	act_hb.add_child(_smart_build_btn)

	_save_preset_btn = Button.new()
	_save_preset_btn.name = "SavePresetButton"
	_save_preset_btn.text = "保存预设"
	_save_preset_btn.custom_minimum_size = Vector2(78.0, 30.0)
	CommercialUiTheme.style_tab_button(_save_preset_btn, true, CommercialUiTheme.COL_ENTROPY_GOLD)
	_save_preset_btn.pressed.connect(save_current_preset)
	act_hb.add_child(_save_preset_btn)

	_toggle_drawer_btn = Button.new()
	_toggle_drawer_btn.name = "ToggleCollectionDrawerButton"
	_toggle_drawer_btn.text = "展开全牌库"
	_toggle_drawer_btn.custom_minimum_size = Vector2(88.0, 30.0)
	CommercialUiTheme.style_tab_button(_toggle_drawer_btn, false, CommercialUiTheme.COL_COSMIC_VIOLET)
	_toggle_drawer_btn.pressed.connect(toggle_collection_drawer)
	act_hb.add_child(_toggle_drawer_btn)

	# Glowing Neon Cyber-Equalizer Cost-Curve Spectrum (trimmed by 24px so prosthetic cores stay cleanly inside y <= 1064)
	var curve_box: PanelContainer = PanelContainer.new()
	curve_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYAN_DIM, CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.86, 6, 8, 4))
	pr_vb.add_child(curve_box)

	_curve_chart = Control.new()
	_curve_chart.name = "CostCurveChart"
	_curve_chart.custom_minimum_size = Vector2(0.0, 58.0)
	_curve_chart.draw.connect(_draw_cost_curve)
	curve_box.add_child(_curve_chart)

	# v3.0 3-Slot Right-Arm Prosthetic Tactical Cores Strip
	_prosthetic_cores_panel = PanelContainer.new()
	_prosthetic_cores_panel.name = "ProstheticCoresPanel"
	_prosthetic_cores_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_prosthetic_cores_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_ENTROPY_GOLD, CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.88, 6, 8, 4))
	pr_vb.add_child(_prosthetic_cores_panel)

	var pc_vb: VBoxContainer = VBoxContainer.new()
	pc_vb.add_theme_constant_override("separation", 3)
	_prosthetic_cores_panel.add_child(pc_vb)

	_prosthetic_cores_lbl = _make_cyber_lbl("【右臂义体核心插槽 (3 槽)】已装备 0/3", 10, CommercialUiTheme.COL_GOLD_BRIGHT, "header")
	_prosthetic_cores_lbl.name = "ProstheticCoresHeaderLabel"
	pc_vb.add_child(_prosthetic_cores_lbl)

	var pc_sc: ScrollContainer = ScrollContainer.new()
	pc_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pc_sc.custom_minimum_size = Vector2(0.0, 52.0)
	pc_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pc_vb.add_child(pc_sc)

	_prosthetic_cores_hb = HFlowContainer.new()
	_prosthetic_cores_hb.name = "ProstheticCoresStrip"
	_prosthetic_cores_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prosthetic_cores_hb.add_theme_constant_override("h_separation", 5)
	_prosthetic_cores_hb.add_theme_constant_override("v_separation", 3)
	pc_sc.add_child(_prosthetic_cores_hb)

	# Expandable Owned-Collection Swap Drawer
	_collection_drawer_panel = PanelContainer.new()
	_collection_drawer_panel.name = "CollectionSwapDrawer"
	_collection_drawer_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_collection_drawer_panel.visible = false
	_collection_drawer_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_COSMIC_VIOLET, CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.90, 6, 8, 6))
	pr_vb.add_child(_collection_drawer_panel)

	var col_sc: ScrollContainer = ScrollContainer.new()
	col_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_collection_drawer_panel.add_child(col_sc)

	_collection_list_vb = VBoxContainer.new()
	_collection_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_collection_list_vb.add_theme_constant_override("separation", 4)
	col_sc.add_child(_collection_list_vb)

	_status_toast_lbl = _make_cyber_lbl("", 10, CommercialUiTheme.COL_GOLD_BRIGHT, "tactical")
	_status_toast_lbl.name = "StatusToastLabel"
	_status_toast_lbl.visible = false
	pr_vb.add_child(_status_toast_lbl)

	# -------------------------------------------------------------------------
	# RIGHT BAY: Panoramic Card-Art Magazine Decklist (30/30) + Mecha ENGAGE
	# -------------------------------------------------------------------------
	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.name = "ActiveDeckPanel"
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.08
	right_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_ENTROPY_GOLD, 0.72, 10, 24, 14))
	CommercialUiTheme.attach_cyber_plate(right_panel, CommercialUiTheme.COL_ENTROPY_GOLD, 0.72, 18.0, 22.0, true, true, "", true)
	body_hb.add_child(right_panel)

	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.add_theme_constant_override("separation", 5)
	right_panel.add_child(right_vb)

	var d_hdr: HBoxContainer = HBoxContainer.new()
	right_vb.add_child(d_hdr)
	var d_title: Label = _make_cyber_lbl("// DECK.MAGAZINE · 构筑弹匣", 12, CommercialUiTheme.COL_GOLD_BRIGHT, "header")
	d_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_hdr.add_child(d_title)
	_deck_count_lbl = _make_cyber_lbl("30 / 30", 15, CommercialUiTheme.COL_EMERALD, "display")
	_deck_count_lbl.name = "DeckCountLabel"
	d_hdr.add_child(_deck_count_lbl)

	_validation_lbl = _make_cyber_lbl("✓ 构筑合法", 10, CommercialUiTheme.COL_EMERALD, "tactical")
	_validation_lbl.name = "DeckValidationLabel"
	right_vb.add_child(_validation_lbl)

	var deck_sc: ScrollContainer = ScrollContainer.new()
	deck_sc.custom_minimum_size = Vector2(0.0, 100.0)
	deck_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_child(deck_sc)

	_deck_list_vb = VBoxContainer.new()
	_deck_list_vb.name = "ActiveDeckList"
	_deck_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_list_vb.add_theme_constant_override("separation", 4)
	deck_sc.add_child(_deck_list_vb)

	_engage_btn = Button.new()
	_engage_btn.name = "EngageBattleButton"
	_engage_btn.text = "ENGAGE // 确认配装·出击"
	_engage_btn.custom_minimum_size = Vector2(0.0, 48.0)
	_engage_btn.size_flags_vertical = Control.SIZE_SHRINK_END
	CommercialUiTheme.style_cyber_engage_button(_engage_btn, CommercialUiTheme.COL_ENTROPY_GOLD)
	_engage_btn.pressed.connect(confirm_loadout)
	right_vb.add_child(_engage_btn)


# ============================================================================
# PUBLIC API (100% BACKWARDS-COMPATIBLE WITH BATTLESCREEN & HEADLESS TESTS)
# ============================================================================

func open_briefing(
	gd: GameData,
	encounter_id: String,
	unlocked_elements: Array[String],
	collection: Dictionary,
	presets: Array = [],
	active_preset_idx: int = 0,
	battle_opts: Dictionary = {},
	reg: OntologyRegistry = null,
	prologue_state: Node = null
) -> void:
	_gd = gd
	_reg = reg
	_prologue_state = prologue_state
	_encounter_id = encounter_id
	_battle_opts = battle_opts.duplicate(true)
	_bg_tex = CommercialUiTheme.load_v2_texture_safe("ui/prebattle_holotable_bg.png")
	_selected_enemy_idx = 0

	_unlocked_elements = []
	for el: String in unlocked_elements:
		if _gd != null and _gd.elements.has(el) and not _unlocked_elements.has(el):
			_unlocked_elements.append(el)
	if _unlocked_elements.is_empty():
		_unlocked_elements = DeckBuilder.DEFAULT_STARTER_ELEMENTS.duplicate()

	_collection = collection.duplicate(true)
	if DeckBuilder.count_total_copies(_collection) < DeckBuilder.DECK_SIZE:
		var starter: Dictionary = DeckBuilder.build_starter_collection(_gd)
		for sk: Variant in starter.keys():
			_collection[str(sk)] = maxi(int(_collection.get(str(sk), 0)), int(starter[sk]))

	_presets = []
	for pr_raw: Variant in presets:
		if typeof(pr_raw) == TYPE_DICTIONARY:
			_presets.append((pr_raw as Dictionary).duplicate(true))
	if _presets.size() != DeckBuilder.PRESET_SLOTS:
		_presets = DeckBuilder.build_default_presets(_gd, _collection, _unlocked_elements)

	_briefing = DeckBuilder.build_enemy_briefing(_gd, _encounter_id, _reg, _battle_opts)
	_active_preset_idx = clampi(active_preset_idx, 0, DeckBuilder.PRESET_SLOTS - 1)
	_load_preset_into_editor(_active_preset_idx)

	_rebuild_header_and_dossier()
	_rebuild_element_rack()
	_refresh_preset_tabs()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	_refresh_prosthetic_cores_strip()
	_set_toast("")

	if skip_prebattle or (auto_confirm_headless and DisplayServer.get_name() == "headless"):
		confirm_loadout()
		return

	visible = true
	if _engage_btn != null and is_inside_tree():
		_engage_btn.grab_focus()
	queue_redraw()


func get_briefing() -> Dictionary:
	return _briefing.duplicate(true)


func get_equipped_elements() -> Array[String]:
	return _equipped_elements.duplicate()


func get_deck_cards() -> Array[String]:
	return _deck_cards.duplicate()


func get_active_preset_index() -> int:
	return _active_preset_idx


func get_presets() -> Array[Dictionary]:
	return _presets.duplicate(true)


func get_equipped_prosthetic_cores() -> Array[String]:
	if _prologue_state != null and _prologue_state.has_method("get_equipped_prosthetic_cores"):
		return _prologue_state.call("get_equipped_prosthetic_cores") as Array[String]
	return []


func toggle_prosthetic_core(core_id: String) -> Dictionary:
	if _prologue_state == null or not _prologue_state.has_method("toggle_prosthetic_core"):
		return { "ok": false, "reason": "no_state" }
	var res: Dictionary = _prologue_state.call("toggle_prosthetic_core", core_id) as Dictionary
	if not bool(res.get("ok", false)):
		if str(res.get("reason", "")) == "slots_full":
			_set_toast("义体核心插槽已满 (3/3)，请先卸下 1 枚已装配核心。")
	else:
		var cdef: Dictionary = ProstheticArmSystem.get_core_def(core_id)
		var is_eq: bool = _prologue_state.call("is_prosthetic_core_equipped", core_id)
		_set_toast(("已装配义体核心【%s】" if is_eq else "已卸下义体核心【%s】") % str(cdef.get("name", core_id)))
	_refresh_prosthetic_cores_strip()
	return res


func _refresh_prosthetic_cores_strip() -> void:
	if _prosthetic_cores_hb == null or _prosthetic_cores_lbl == null:
		return
	for ch_n: Node in _prosthetic_cores_hb.get_children():
		ch_n.queue_free()
	var unlocked: Array[String] = []
	var equipped: Array[String] = []
	if _prologue_state != null and _prologue_state.has_method("get_unlocked_prosthetic_cores"):
		unlocked = _prologue_state.call("get_unlocked_prosthetic_cores") as Array[String]
		equipped = _prologue_state.call("get_equipped_prosthetic_cores") as Array[String]
	_prosthetic_cores_lbl.text = "【右臂义体核心插槽 (3 槽)】已装备 %d/3 · 已解锁 %d/14" % [equipped.size(), unlocked.size()]
	if unlocked.is_empty():
		var hint_l: Label = _make_cyber_lbl("击败各章纵深区副首领守卫可锻造专属义体核心（最多同时装配 3 枚）。", 10, CommercialUiTheme.COL_TEXT_SECONDARY, "tactical")
		_prosthetic_cores_hb.add_child(hint_l)
		return
	for cid: String in unlocked:
		var cdef: Dictionary = ProstheticArmSystem.get_core_def(cid)
		var is_eq: bool = equipped.has(cid)
		var btn: Button = Button.new()
		btn.name = "ProstheticCoreBtn_%s" % cid
		btn.text = ("%s %s" % ["◆" if is_eq else "◇", str(cdef.get("short_name", cdef.get("name", cid)))])
		btn.tooltip_text = "【%s】(CH%02d)\n%s" % [str(cdef.get("name", cid)), int(cdef.get("chapter_num", 0)), str(cdef.get("desc", ""))]
		btn.custom_minimum_size = Vector2(96.0, 24.0)
		CommercialUiTheme.style_tab_button(btn, is_eq, CommercialUiTheme.COL_ENTROPY_GOLD if is_eq else CommercialUiTheme.COL_CYBER_CYAN)
		var cid_cap: String = cid
		btn.pressed.connect(func() -> void: toggle_prosthetic_core(cid_cap))
		_prosthetic_cores_hb.add_child(btn)


func select_preset(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _presets.size():
		return
	_active_preset_idx = slot_idx
	_load_preset_into_editor(_active_preset_idx)
	_rebuild_element_rack()
	_refresh_preset_tabs()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	_set_toast("已切换至预设 %s「%s」" % [ROMAN_SLOTS[slot_idx], str(_presets[slot_idx].get("name", ""))])


func toggle_element(elem_id: String) -> bool:
	if not _unlocked_elements.has(elem_id):
		_set_toast("元素「%s」尚未解锁，推进主线章节后开启。" % UiTheme.element_cn(elem_id))
		return false
	if _equipped_elements.has(elem_id):
		if _equipped_elements.size() <= 1:
			_set_toast("至少保留 1 种主战元素。")
			return false
		_equipped_elements.erase(elem_id)
		_prune_illegal_element_cards()
	else:
		if _equipped_elements.size() >= DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			_set_toast("最多挂载 3 种元素，请先取消一种后再挂载「%s」。" % UiTheme.element_cn(elem_id))
			return false
		_equipped_elements.append(elem_id)
	_rebuild_element_rack()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	return true


func apply_smart_recommendation() -> Dictionary:
	if _gd == null:
		return {}
	var rec: Dictionary = DeckBuilder.build_recommended_loadout(_gd, _encounter_id, _unlocked_elements, _collection, _battle_opts)
	var rec_elems: Array[String] = []
	for ev: Variant in (rec.get("elements", []) as Array):
		rec_elems.append(str(ev))
	var rec_cards: Array[String] = []
	for cv: Variant in (rec.get("cards", []) as Array):
		rec_cards.append(str(cv))
	if not rec_elems.is_empty():
		_equipped_elements = rec_elems
	if not rec_cards.is_empty():
		_deck_cards = rec_cards
	_rebuild_element_rack()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	_set_toast("★ 已根据敌阵弱点与星象自动生成最优 3 元素 + 30 卡构筑！")
	return rec


func save_current_preset() -> Dictionary:
	if _gd == null or _active_preset_idx < 0 or _active_preset_idx >= _presets.size():
		return { "ok": false }
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _deck_cards, _equipped_elements, _collection, false)
	if not bool(vres.get("ok", false)):
		_set_toast("保存失败：请确保卡组满 30 张且符合元素与拷贝上限。")
		return vres
	var nm: String = _preset_name_edit.text.strip_edges() if _preset_name_edit != null else ""
	if nm == "":
		nm = "战术预设 %s" % ROMAN_SLOTS[_active_preset_idx]
	_presets[_active_preset_idx] = {
		"id": "preset_%d" % (_active_preset_idx + 1),
		"name": nm,
		"elements": _equipped_elements.duplicate(),
		"cards": _deck_cards.duplicate(),
	}
	if _prologue_state != null and _prologue_state.has_method("set_deck_preset"):
		_prologue_state.call("set_deck_preset", _active_preset_idx, nm, _equipped_elements, _deck_cards, _gd)
	_refresh_preset_tabs()
	_set_toast("✓ 已保存至预设 %s「%s」" % [ROMAN_SLOTS[_active_preset_idx], nm])
	return { "ok": true, "slot": _active_preset_idx }


func toggle_collection_drawer() -> void:
	_drawer_expanded = not _drawer_expanded
	if _collection_drawer_panel != null:
		_collection_drawer_panel.visible = _drawer_expanded
	if _toggle_drawer_btn != null:
		_toggle_drawer_btn.text = "收起全牌库" if _drawer_expanded else "展开全牌库"
		CommercialUiTheme.style_tab_button(_toggle_drawer_btn, _drawer_expanded, CommercialUiTheme.COL_COSMIC_VIOLET)
	if _drawer_expanded:
		_refresh_collection_drawer()


func add_card_to_deck(card_id: String) -> bool:
	if _gd == null or not _gd.cards.has(card_id):
		return false
	if _deck_cards.size() >= DeckBuilder.DECK_SIZE:
		_set_toast("卡组已满 30 张，请先移除 1 张卡牌。")
		return false
	var cdef: Dictionary = _gd.get_card(card_id)
	var scope: String = str(cdef.get("scope", "universal"))
	var el: String = str(cdef.get("element", ""))
	if scope == "element" and not _equipped_elements.has(el):
		_set_toast("需先挂载「%s」元素才可编入此卡。" % UiTheme.element_cn(el))
		return false
	var cur_cnt: int = _count_in_deck(card_id)
	var lim: int = mini(DeckBuilder.copy_limit_for_card(cdef), int(_collection.get(card_id, 0)))
	if cur_cnt >= lim:
		_set_toast("「%s」已达上限（当前 %d / %d）。" % [str(cdef.get("name", card_id)), cur_cnt, lim])
		return false
	_deck_cards.append(card_id)
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	return true


func remove_card_from_deck(card_id: String) -> bool:
	var idx: int = _deck_cards.find(card_id)
	if idx < 0:
		return false
	_deck_cards.remove_at(idx)
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	return true


func confirm_loadout() -> bool:
	if _gd == null:
		return false
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _deck_cards, _equipped_elements, _collection, false)
	if not bool(vres.get("ok", false)):
		_set_toast("构筑尚未合法，可点击「★ 智能针对配卡」一键补齐。")
		return false
	save_current_preset()
	if _prologue_state != null:
		if "active_preset_index" in _prologue_state:
			_prologue_state.set("active_preset_index", _active_preset_idx)
	visible = false
	loadout_confirmed.emit(_equipped_elements.duplicate(), _deck_cards.duplicate(), _active_preset_idx)
	return true


func close_cancelled() -> void:
	visible = false
	cancelled.emit()


# ============================================================================
# INTERNAL STATE & REBUILDERS
# ============================================================================

func _load_preset_into_editor(slot_idx: int) -> void:
	var pr: Dictionary = _presets[slot_idx]
	_equipped_elements = []
	for ev: Variant in (pr.get("elements", []) as Array):
		var s: String = str(ev)
		if _unlocked_elements.has(s) and not _equipped_elements.has(s) and _equipped_elements.size() < DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			_equipped_elements.append(s)
	if _equipped_elements.is_empty():
		for ul: String in _unlocked_elements:
			if _equipped_elements.size() < DeckBuilder.MAX_EQUIPPED_ELEMENTS:
				_equipped_elements.append(ul)
	_deck_cards = []
	for cv: Variant in (pr.get("cards", []) as Array):
		_deck_cards.append(str(cv))
	if _preset_name_edit != null:
		_preset_name_edit.text = str(pr.get("name", "战术预设 %s" % ROMAN_SLOTS[slot_idx]))


func _prune_illegal_element_cards() -> void:
	if _gd == null:
		return
	var kept: Array[String] = []
	var removed: int = 0
	for cid: String in _deck_cards:
		var cdef: Dictionary = _gd.get_card(cid)
		var sc: String = str(cdef.get("scope", "universal"))
		var el: String = str(cdef.get("element", ""))
		if sc == "element" and not _equipped_elements.has(el):
			removed += 1
		else:
			kept.append(cid)
	_deck_cards = kept
	if removed > 0:
		_set_toast("已自动卸下 %d 张未挂载元素的卡牌，请补足 30 张或点智能配卡。" % removed)


func _on_preset_name_changed(new_txt: String) -> void:
	if _active_preset_idx >= 0 and _active_preset_idx < _presets.size():
		_presets[_active_preset_idx]["name"] = new_txt


func _get_active_enemy() -> Dictionary:
	var enemies: Array = _briefing.get("enemies", []) as Array
	if enemies.is_empty():
		return {}
	var idx: int = clampi(_selected_enemy_idx, 0, enemies.size() - 1)
	return enemies[idx] as Dictionary


func _select_enemy_target(idx: int) -> void:
	var enemies: Array = _briefing.get("enemies", []) as Array
	if enemies.is_empty():
		return
	_selected_enemy_idx = clampi(idx, 0, enemies.size() - 1)
	_refresh_holo_target_stage()
	_rebuild_enemy_roster_chips()


func _rebuild_header_and_dossier() -> void:
	var enc: Dictionary = _gd.get_encounter(_encounter_id) if _gd != null else {}
	_title_lbl.text = str(enc.get("name", _encounter_id))
	var tier: String = str(_briefing.get("tier", "normal"))
	_tier_badge.text = "【首领决战】" if tier == "boss" else ("【精英强敌】" if tier == "elite" else "【战术遭遇】")
	_tier_badge.add_theme_color_override("font_color", CommercialUiTheme.COL_CYBER_MAGENTA if tier == "boss" else CommercialUiTheme.COL_GOLD_BRIGHT)
	_weather_lbl.text = "星象预报 · %s" % str(_briefing.get("weather_name", "静谧"))
	_weather_desc_lbl.text = str(_briefing.get("weather_desc", ""))
	if _weather_glyph_ctrl != null:
		_weather_glyph_ctrl.queue_redraw()

	_selected_enemy_idx = 0
	_refresh_holo_target_stage()
	_rebuild_enemy_roster_chips()

	var hints: Array = _briefing.get("tactical_hints", []) as Array
	if not hints.is_empty():
		_hints_lbl.text = "AI 战术建议：" + "  ".join(hints)
	else:
		var wks: Array = _briefing.get("weak_elements", []) as Array
		var wk_names: Array[String] = []
		for wv: Variant in wks:
			wk_names.append(UiTheme.element_cn(str(wv)))
		_hints_lbl.text = ("AI 战术建议：优先挂载弱点元素 %s（×1.5 伤害）。" % " / ".join(wk_names)) if not wk_names.is_empty() else "AI 战术建议：保持低/中/高费平衡与蓄容终结手段。"


func _refresh_holo_target_stage() -> void:
	var e: Dictionary = _get_active_enemy()
	if e.is_empty():
		_holo_sprite_rect.texture = null
		_holo_name_lbl.text = "无目标"
		_holo_tags_lbl.text = ""
		return
	var eid: String = str(e.get("enemy_id", ""))
	var full_tex: Texture2D = ArtRegistry.get_unit_texture("enemy", eid)
	if full_tex == null:
		full_tex = ArtRegistry.get_unit_avatar("enemy", eid)
	_holo_sprite_rect.texture = full_tex
	_holo_name_lbl.text = str(e.get("name", eid))

	var tags: Array = e.get("tags", []) as Array
	var is_mech: bool = tags.has("mechanical")
	var sz_t: int = int(e.get("size_tiles", 1))
	var tag_parts: Array[String] = ["◆ 机械" if is_mech else "● 有机"]
	if sz_t >= 2:
		tag_parts.append("大型%d格" % sz_t)
	_holo_tags_lbl.text = " · ".join(tag_parts)
	_holo_tags_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_CYAN_BRIGHT if is_mech else CommercialUiTheme.COL_EMERALD)

	# Weak & Resist glowing neon chips
	for ch: Node in _holo_wr_hb.get_children():
		ch.queue_free()
	var weak: String = str(e.get("weak", ""))
	var resist: String = str(e.get("resist", ""))
	if weak != "":
		var wc: Color = UiTheme.element_color(weak)
		var wp: PanelContainer = PanelContainer.new()
		wp.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(wc.r * 0.24, wc.g * 0.24, wc.b * 0.26, 0.92), wc.lightened(0.20), 8, 2))
		wp.add_child(_make_cyber_lbl("★ 弱 %s ×1.5" % UiTheme.element_cn(weak), 11, wc.lerp(Color.WHITE, 0.30), "header"))
		_holo_wr_hb.add_child(wp)
	if resist != "":
		var rp: PanelContainer = PanelContainer.new()
		rp.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(0.08, 0.11, 0.18, 0.92), Color("#64748B"), 8, 2))
		rp.add_child(_make_cyber_lbl("■ 抗 %s ×0.5" % UiTheme.element_cn(resist), 10, Color("#CBD5E1"), "tactical"))
		_holo_wr_hb.add_child(rp)

	# Deterministic Tactical Intent Timeline Cards (T1 / T2)
	for ch2: Node in _holo_intents_hb.get_children():
		ch2.queue_free()
	var intents: Array = e.get("preview_intents", []) as Array
	var max_show: int = mini(intents.size(), 2)
	for ii: int in range(max_show):
		var ir: Dictionary = intents[ii] as Dictionary
		var d: int = int(ir.get("damage", 0))
		var iname: String = str(ir.get("name", "行动"))
		var turn_n: int = int(ir.get("turn", ii + 1))
		var icard: PanelContainer = PanelContainer.new()
		icard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var icol: Color = CommercialUiTheme.COL_CRIMSON if d > 0 else CommercialUiTheme.COL_CYBER_CYAN
		icard.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(Color(icol.r, icol.g, icol.b, 0.72), CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.88, 5, 7, 3))
		var ivb: VBoxContainer = VBoxContainer.new()
		ivb.add_theme_constant_override("separation", 0)
		icard.add_child(ivb)
		var itop: HBoxContainer = HBoxContainer.new()
		itop.add_theme_constant_override("separation", 4)
		ivb.add_child(itop)
		itop.add_child(_make_cyber_lbl("T%d" % turn_n, 10, CommercialUiTheme.COL_GOLD_BRIGHT, "display"))
		var nm_l: Label = _make_cyber_lbl(iname, 10, CommercialUiTheme.COL_TEXT_PRIMARY, "tactical")
		nm_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_l.clip_text = true
		itop.add_child(nm_l)
		if d > 0:
			itop.add_child(_make_cyber_lbl("%d" % d, 10, Color("#FF7B9C"), "display"))
		_holo_intents_hb.add_child(icard)

	if _holo_stage_ctrl != null:
		_holo_stage_ctrl.queue_redraw()
	if _holo_hp_bar_ctrl != null:
		_holo_hp_bar_ctrl.queue_redraw()


func _rebuild_enemy_roster_chips() -> void:
	for ch: Node in _enemy_list_vb.get_children():
		_enemy_list_vb.remove_child(ch)
		ch.queue_free()

	var enemies: Array = _briefing.get("enemies", []) as Array
	for idx: int in range(enemies.size()):
		var e: Dictionary = enemies[idx] as Dictionary
		_enemy_list_vb.add_child(_build_enemy_roster_chip(e, idx))


func _build_enemy_roster_chip(e: Dictionary, idx: int) -> PanelContainer:
	var eid: String = str(e.get("enemy_id", ""))
	var weak: String = str(e.get("weak", ""))
	var hp: int = int(e.get("hp", 0))
	var sh: int = int(e.get("shield", 0))
	var is_sel: bool = (idx == _selected_enemy_idx)
	var accent: Color = CommercialUiTheme.COL_CYBER_CYAN if is_sel else (UiTheme.element_color(weak) if weak != "" else CommercialUiTheme.COL_GUNMETAL_BEVEL)

	var card: PanelContainer = PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(
		accent,
		Color("#10243C") if is_sel else CommercialUiTheme.COL_OBSIDIAN_DEEP,
		0.92 if is_sel else 0.78, 5, 7, 4
	))
	var idx_cap: int = idx
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_select_enemy_target(idx_cap)
	)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 7)
	card.add_child(hb)

	var av: TextureRect = TextureRect.new()
	av.mouse_filter = Control.MOUSE_FILTER_IGNORE
	av.custom_minimum_size = Vector2(30.0, 30.0)
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av.texture = ArtRegistry.get_unit_avatar("enemy", eid)
	hb.add_child(av)

	var info_vb: VBoxContainer = VBoxContainer.new()
	info_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 1)
	hb.add_child(info_vb)

	var r1: HBoxContainer = HBoxContainer.new()
	r1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r1.add_theme_constant_override("separation", 5)
	info_vb.add_child(r1)
	var nm_lbl: Label = _make_cyber_lbl(str(e.get("name", eid)), 11, CommercialUiTheme.COL_GOLD_BRIGHT if is_sel else CommercialUiTheme.COL_TEXT_PRIMARY, "header")
	nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm_lbl.clip_text = true
	r1.add_child(nm_lbl)

	var hp_txt: String = "HP %d%s" % [hp, (" / SH %d" % sh) if sh > 0 else ""]
	var stat_l: Label = _make_cyber_lbl(hp_txt, 10, Color("#FF94B2"), "telemetry")
	stat_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r1.add_child(stat_l)

	if weak != "":
		var w_lbl: Label = _make_cyber_lbl("弱 %s ×1.5" % UiTheme.element_cn(weak), 9, UiTheme.element_color(weak).lerp(Color.WHITE, 0.25), "tactical")
		w_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_vb.add_child(w_lbl)

	return card


func _rebuild_element_rack() -> void:
	for ch: Node in _elem_grid.get_children():
		ch.queue_free()
	_elem_cards.clear()

	var order: Array[String] = _gd.element_order if _gd != null else ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]
	var weak_list: Array = _briefing.get("weak_elements", []) as Array

	for el: String in order:
		var unlocked: bool = _unlocked_elements.has(el)
		var equipped_idx: int = _equipped_elements.find(el)
		var is_eq: bool = (equipped_idx >= 0)
		var is_counter: bool = weak_list.has(el)
		var el_col: Color = UiTheme.element_color(el)
		var el_def: Dictionary = _gd.get_element(el) if _gd != null else {}
		var unlock_ch: int = int(roundf(float(el_def.get("unlock_chapter", 0))))

		var btn: Button = Button.new()
		btn.name = "ElemBtn_%s" % el
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0.0, 44.0)
		btn.disabled = not unlocked
		var slot_tag: String = " [0%d]" % (equipped_idx + 1) if is_eq else (" [弱点]" if (unlocked and is_counter) else "")
		var sub_txt: String = CommercialUiTheme.element_short_role(el) if unlocked else ("[锁] CH%02d" % unlock_ch)
		btn.text = "%s%s\n%s" % [UiTheme.element_cn(el), slot_tag, sub_txt]
		btn.tooltip_text = CommercialUiTheme.element_tagline(el)
		btn.add_theme_font_size_override("font_size", 10)
		if not unlocked:
			CommercialUiTheme.style_tab_button(btn, false, Color("#293448"))
		elif is_eq:
			CommercialUiTheme.style_cta_button(btn, el_col.lightened(0.22), Color(el_col.r * 0.24 + 0.04, el_col.g * 0.24 + 0.05, el_col.b * 0.28 + 0.08, 0.96))
		else:
			CommercialUiTheme.style_tab_button(btn, false, el_col if is_counter else CommercialUiTheme.COL_GUNMETAL_BEVEL)
		var el_cap: String = el
		btn.pressed.connect(func() -> void: toggle_element(el_cap))
		_elem_grid.add_child(btn)
		_elem_cards[el] = btn

	_elem_slot_lbl.text = "%d / %d" % [_equipped_elements.size(), DeckBuilder.MAX_EQUIPPED_ELEMENTS]
	if _triad_reactor_ctrl != null:
		_triad_reactor_ctrl.queue_redraw()

	# Counter-match indicator & Tri-element resonance preview
	var matched_weaks: Array[String] = []
	for wv: Variant in weak_list:
		var ws: String = str(wv)
		if _equipped_elements.has(ws):
			matched_weaks.append(UiTheme.element_cn(ws))
	if not matched_weaks.is_empty():
		_counter_match_lbl.text = "★ 克制当前敌阵弱点! (%s ×1.5 伤害)" % " / ".join(matched_weaks)
		_counter_match_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_EMERALD)
	elif not weak_list.is_empty():
		var w_cns: Array[String] = []
		for wv2: Variant in weak_list:
			w_cns.append(UiTheme.element_cn(str(wv2)))
		_counter_match_lbl.text = "⚠ 未挂载敌方弱点元素（敌弱：%s）" % " / ".join(w_cns)
		_counter_match_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_ENTROPY_GOLD)
	else:
		_counter_match_lbl.text = "◆ 三元矩阵同步就绪"
		_counter_match_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_CYAN_BRIGHT)

	_resonance_lbl.text = CommercialUiTheme.describe_triad_resonance(_equipped_elements)


func _refresh_preset_tabs() -> void:
	for i: int in range(_preset_tabs.size()):
		var tb: Button = _preset_tabs[i]
		var active: bool = (i == _active_preset_idx)
		var nm: String = str(_presets[i].get("name", "预设 %s" % ROMAN_SLOTS[i])) if i < _presets.size() else ("预设 %s" % ROMAN_SLOTS[i])
		tb.text = "%s·%s" % [ROMAN_SLOTS[i], nm.left(4)]
		CommercialUiTheme.style_tab_button(tb, active, CommercialUiTheme.COL_ENTROPY_GOLD)


func _refresh_deck_and_curve() -> void:
	if _gd == null:
		return
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _deck_cards, _equipped_elements, _collection, false)
	var is_ok: bool = bool(vres.get("ok", false))
	_deck_count_lbl.text = "%d / %d" % [_deck_cards.size(), DeckBuilder.DECK_SIZE]
	_deck_count_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_EMERALD if _deck_cards.size() == DeckBuilder.DECK_SIZE else CommercialUiTheme.COL_CRIMSON)

	if is_ok:
		_validation_lbl.text = "✓ 构筑合法 · 30 张卡组与 3 元素校验通过"
		_validation_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_EMERALD)
	else:
		var errs: Array = vres.get("errors", []) as Array
		_validation_lbl.text = "× 构筑未合法（%d 项待修正）" % errs.size()
		_validation_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_CRIMSON)
	_engage_btn.disabled = not is_ok
	var eng_bg: Control = _engage_btn.find_child("CyberEngageBackdrop", false, false) as Control
	if eng_bg != null:
		eng_bg.queue_redraw()

	for ch: Node in _deck_list_vb.get_children():
		ch.queue_free()

	var counts: Dictionary = {}
	for cid: String in _deck_cards:
		counts[cid] = int(counts.get(cid, 0)) + 1
	var unique_ids: Array[String] = []
	for k_v: Variant in counts.keys():
		unique_ids.append(str(k_v))
	unique_ids.sort_custom(func(a: String, b: String) -> bool:
		var da: Dictionary = _gd.get_card(a)
		var db: Dictionary = _gd.get_card(b)
		var ca: int = int(roundf(float(da.get("cost", 0))))
		var cb: int = int(roundf(float(db.get("cost", 0))))
		if ca != cb:
			return ca < cb
		var oa: int = 0 if DeckBuilder.is_offensive_or_hybrid_card(da) else 1
		var ob: int = 0 if DeckBuilder.is_offensive_or_hybrid_card(db) else 1
		if oa != ob:
			return oa < ob
		return a < b
	)

	for cid: String in unique_ids:
		_deck_list_vb.add_child(_build_deck_art_cartridge(cid, int(counts[cid])))

	if _curve_chart != null:
		_curve_chart.queue_redraw()


## Commercial CCG Panoramic Mini-Card Art Cartridge (height 39px, 45° cut right corner):
## Left angular element-colored cost crystal + panoramic cropped card artwork strip with
## smooth horizontal dark-to-transparent gradient fade + bold outlined title + ×N chip + − eject.
func _build_deck_art_cartridge(cid: String, cnt: int) -> Control:
	var cdef: Dictionary = _gd.get_card(cid)
	var cost: int = int(roundf(float(cdef.get("cost", 0))))
	var is_overcap: bool = (cost >= 11 or str(cdef.get("rarity", "")) == "mythic")
	var el: String = str(cdef.get("element", ""))
	var accent: Color = CommercialUiTheme.COL_OVERCAP_VIOLET if is_overcap else UiTheme.element_color(el if el != "" else str(cdef.get("scope", "universal")))
	var art_tex: Texture2D = ArtRegistry.get_card_texture(cid)

	var cart: Control = Control.new()
	cart.custom_minimum_size = Vector2(0.0, 39.0)
	cart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cart.clip_contents = true

	# Custom-drawn panoramic artwork + smooth gradient fade + 45° chamfered cartridge silhouette
	cart.draw.connect(func() -> void:
		var r: Rect2 = Rect2(Vector2.ZERO, cart.size)
		if r.size.x < 32.0 or r.size.y < 14.0:
			return
		var cut_r: float = 10.0
		var poly: PackedVector2Array = PackedVector2Array([
			Vector2(r.position.x + 2.0, r.position.y + 1.0),
			Vector2(r.end.x - cut_r, r.position.y + 1.0),
			Vector2(r.end.x - 1.0, r.position.y + cut_r),
			Vector2(r.end.x - 1.0, r.end.y - 1.0),
			Vector2(r.position.x + 2.0, r.end.y - 1.0),
		])
		CommercialUiTheme.safe_draw_polygon(cart, poly, Color(0.042, 0.068, 0.135, 0.94))

		# Right-side panoramic cropped card artwork strip (masked cleanly inside cartridge)
		if art_tex != null:
			var art_x: float = r.size.x * 0.30
			var art_w: float = maxf(24.0, r.size.x - art_x - 2.0)
			var tex_sz: Vector2 = art_tex.get_size()
			var src_h: float = minf(tex_sz.y, tex_sz.x * (r.size.y / maxf(1.0, art_w)) * 1.35)
			var src_y: float = maxf(0.0, (tex_sz.y - src_h) * 0.28)
			var src_r: Rect2 = Rect2(0.0, src_y, tex_sz.x, src_h)
			cart.draw_texture_rect_region(art_tex, Rect2(art_x, 2.0, art_w, r.size.y - 4.0), src_r, Color(1.0, 1.0, 1.0, 0.88))

		# Smooth horizontal dark-to-transparent gradient fade so left card title reads at 100% contrast
		var grad_x0: float = r.size.x * 0.26
		var grad_w: float = r.size.x * 0.42
		var steps: int = 8
		for gi: int in range(steps):
			var u0: float = float(gi) / float(steps)
			var u1: float = float(gi + 1) / float(steps)
			var a: float = pow(1.0 - u0, 1.55) * 0.94
			cart.draw_rect(Rect2(grad_x0 + grad_w * u0, 2.0, grad_w * (u1 - u0) + 1.0, r.size.y - 4.0), Color(0.042, 0.068, 0.135, a))
		# Subtle right-edge dark vignette behind ×N chip & eject button
		cart.draw_rect(Rect2(r.end.x - 74.0, 2.0, 73.0, r.size.y - 4.0), Color(0.032, 0.052, 0.112, 0.56))

		# Left element-colored angular cost crystal housing
		var gem_w: float = 34.0
		var gem_poly: PackedVector2Array = PackedVector2Array([
			Vector2(r.position.x + 2.0, r.position.y + 1.0),
			Vector2(r.position.x + gem_w, r.position.y + 1.0),
			Vector2(r.position.x + gem_w - 7.0, r.end.y - 1.0),
			Vector2(r.position.x + 2.0, r.end.y - 1.0),
		])
		var gem_fill: Color = Color(0.24, 0.09, 0.44, 0.96) if is_overcap else Color(accent.r * 0.34, accent.g * 0.34, accent.b * 0.38, 0.95)
		CommercialUiTheme.safe_draw_polygon(cart, gem_poly, gem_fill)
		cart.draw_line(Vector2(r.position.x + 2.0, r.position.y + 2.0), Vector2(r.position.x + 2.0, r.end.y - 2.0), CommercialUiTheme.COL_OVERCAP_GOLD if is_overcap else accent.lightened(0.25), 3.0)

		# Hand-inked outer contour + glowing accent trim
		var loop: PackedVector2Array = poly.duplicate()
		loop.append(poly[0])
		cart.draw_polyline(loop, CommercialUiTheme.COL_INK_OUTLINE, 2.8, true)
		cart.draw_polyline(loop, Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, 0.90) if is_overcap else Color(accent.r, accent.g, accent.b, 0.72), 1.4, true)
	)

	var rhb: HBoxContainer = HBoxContainer.new()
	rhb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rhb.offset_left = 4.0
	rhb.offset_right = -6.0
	rhb.offset_top = 2.0
	rhb.offset_bottom = -2.0
	rhb.add_theme_constant_override("separation", 6)
	cart.add_child(rhb)

	var cost_l: Label = _make_cyber_lbl("%d" % cost, 14, CommercialUiTheme.COL_OVERCAP_GOLD if is_overcap else Color("#FFFDF4"), "display")
	cost_l.custom_minimum_size = Vector2(24.0, 0.0)
	cost_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rhb.add_child(cost_l)

	var title_txt: String = str(cdef.get("name", cid)) + (" ★超限" if is_overcap else "")
	var name_l: Label = _make_cyber_lbl(title_txt, 12, CommercialUiTheme.COL_OVERCAP_GOLD if is_overcap else Color("#FFFFFF"), "header")
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.clip_text = true
	rhb.add_child(name_l)

	var cnt_pill: PanelContainer = PanelContainer.new()
	cnt_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cnt_pill.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(0.05, 0.09, 0.18, 0.92), accent.lightened(0.18), 6, 1))
	var cnt_l: Label = _make_cyber_lbl("×%d" % cnt, 11, accent.lerp(Color.WHITE, 0.42), "display")
	cnt_pill.add_child(cnt_l)
	rhb.add_child(cnt_pill)

	var rem_btn: Button = Button.new()
	rem_btn.text = "−"
	rem_btn.custom_minimum_size = Vector2(24.0, 24.0)
	rem_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	CommercialUiTheme.style_tab_button(rem_btn, false, CommercialUiTheme.COL_CRIMSON)
	var cid_cap: String = cid
	rem_btn.pressed.connect(func() -> void: remove_card_from_deck(cid_cap))
	rhb.add_child(rem_btn)

	return cart


func _refresh_collection_drawer() -> void:
	if _gd == null or _collection_list_vb == null:
		return
	for ch: Node in _collection_list_vb.get_children():
		ch.queue_free()

	var eligible: Array[String] = []
	for k_v: Variant in _collection.keys():
		var cid: String = str(k_v)
		if int(_collection[k_v]) <= 0 or not _gd.cards.has(cid):
			continue
		var cdef: Dictionary = _gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		var sc: String = str(cdef.get("scope", "universal"))
		var el: String = str(cdef.get("element", ""))
		if sc == "element" and not _equipped_elements.has(el):
			continue
		eligible.append(cid)

	eligible.sort_custom(func(a: String, b: String) -> bool:
		var ca: int = int(roundf(float(_gd.get_card(a).get("cost", 0))))
		var cb: int = int(roundf(float(_gd.get_card(b).get("cost", 0))))
		if ca != cb:
			return ca < cb
		return a < b
	)

	for cid: String in eligible:
		var cdef: Dictionary = _gd.get_card(cid)
		var cost: int = int(roundf(float(cdef.get("cost", 0))))
		var owned: int = int(_collection.get(cid, 0))
		var lim: int = mini(owned, DeckBuilder.copy_limit_for_card(cdef))
		var in_deck: int = _count_in_deck(cid)
		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 6)
		_collection_list_vb.add_child(rhb)

		var c_lbl: Label = _make_cyber_lbl("[%dEP] %s" % [cost, str(cdef.get("name", cid))], 10, CommercialUiTheme.COL_TEXT_PRIMARY, "tactical")
		c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_lbl.clip_text = true
		rhb.add_child(c_lbl)

		var u_lbl: Label = _make_cyber_lbl("%d/%d" % [in_deck, lim], 10, CommercialUiTheme.COL_CYAN_BRIGHT, "telemetry")
		rhb.add_child(u_lbl)

		var add_btn: Button = Button.new()
		add_btn.text = "+"
		add_btn.custom_minimum_size = Vector2(24.0, 22.0)
		add_btn.disabled = (in_deck >= lim or _deck_cards.size() >= DeckBuilder.DECK_SIZE)
		CommercialUiTheme.style_tab_button(add_btn, false, CommercialUiTheme.COL_EMERALD)
		var cid_cap: String = cid
		add_btn.pressed.connect(func() -> void: add_card_to_deck(cid_cap))
		rhb.add_child(add_btn)


func _count_in_deck(card_id: String) -> int:
	var n: int = 0
	for cid: String in _deck_cards:
		if cid == card_id:
			n += 1
	return n


func _set_toast(msg: String) -> void:
	if _status_toast_lbl != null:
		_status_toast_lbl.text = msg
		_status_toast_lbl.visible = (msg != "")


# ============================================================================
# BESPOKE COSMIC-CYBERPUNK CANVAS RENDERERS
# ============================================================================

func _draw_weather_astrolabe_emblem() -> void:
	if _weather_glyph_ctrl == null:
		return
	var c: Vector2 = _weather_glyph_ctrl.size * 0.5
	var r: float = minf(c.x, c.y) - 2.0
	var wid: String = str(_briefing.get("weather_id", "calm"))
	var col: Color = UiTheme.weather_badge_color(wid)
	_weather_glyph_ctrl.draw_circle(c, r, Color(0.03, 0.06, 0.12, 0.92))
	_weather_glyph_ctrl.draw_arc(c, r, 0.0, TAU, 24, col, 1.8, true)
	_weather_glyph_ctrl.draw_arc(c, r * 0.62, _anim_t * 0.7, _anim_t * 0.7 + TAU * 0.72, 18, CommercialUiTheme.COL_ENTROPY_GOLD, 1.2, true)
	var star: PackedVector2Array = PackedVector2Array([
		c + Vector2(0.0, -r * 0.48), c + Vector2(r * 0.16, -r * 0.16),
		c + Vector2(r * 0.48, 0.0), c + Vector2(r * 0.16, r * 0.16),
		c + Vector2(0.0, r * 0.48), c + Vector2(-r * 0.16, r * 0.16),
		c + Vector2(-r * 0.48, 0.0), c + Vector2(-r * 0.16, -r * 0.16),
	])
	CommercialUiTheme.safe_draw_polygon(_weather_glyph_ctrl, star, col.lerp(Color.WHITE, 0.35))


func _draw_holo_projection_stage() -> void:
	if _holo_stage_ctrl == null:
		return
	var r: Rect2 = Rect2(Vector2.ZERO, _holo_stage_ctrl.size)
	if r.size.x < 40.0 or r.size.y < 40.0:
		return
	var e: Dictionary = _get_active_enemy()
	var weak: String = str(e.get("weak", ""))
	var accent: Color = UiTheme.element_color(weak) if weak != "" else CommercialUiTheme.COL_CYBER_CYAN
	var threat: Color = CommercialUiTheme.COL_CYBER_MAGENTA if str(_briefing.get("tier", "")) == "boss" else CommercialUiTheme.COL_ENTROPY_GOLD

	# Translucent holographic scanner chamber backing
	var chamber: PackedVector2Array = CommercialUiTheme.build_asymmetric_cyber_poly(r.grow(-1.0), 12.0, 4.0, 12.0, 4.0, false)
	CommercialUiTheme.safe_draw_polygon(_holo_stage_ctrl, chamber, Color(0.025, 0.048, 0.105, 0.74))
	CommercialUiTheme.draw_holo_emitter_pedestal(_holo_stage_ctrl, r, accent, threat, _anim_t)

	var loop: PackedVector2Array = chamber.duplicate()
	loop.append(chamber[0])
	_holo_stage_ctrl.draw_polyline(loop, CommercialUiTheme.COL_INK_OUTLINE, 2.4, true)
	_holo_stage_ctrl.draw_polyline(loop, Color(accent.r, accent.g, accent.b, 0.45), 1.2, true)

	# Micro telemetry tags in upper corners of projection stage
	var mfont: Font = CommercialUiTheme.get_telemetry_font()
	if mfont != null:
		_holo_stage_ctrl.draw_string(mfont, Vector2(20.0, 22.0), "// HOLO.PROJ", HORIZONTAL_ALIGNMENT_LEFT, 110.0, 9, Color(accent.r, accent.g, accent.b, 0.78))
		_holo_stage_ctrl.draw_string(mfont, Vector2(r.size.x - 102.0, 22.0), "SCAN.100%", HORIZONTAL_ALIGNMENT_RIGHT, 82.0, 9, Color(CommercialUiTheme.COL_GOLD_BRIGHT.r, CommercialUiTheme.COL_GOLD_BRIGHT.g, CommercialUiTheme.COL_GOLD_BRIGHT.b, 0.75))


func _draw_holo_hp_bar() -> void:
	if _holo_hp_bar_ctrl == null:
		return
	var r: Rect2 = Rect2(Vector2.ZERO, _holo_hp_bar_ctrl.size)
	if r.size.x < 40.0 or r.size.y < 14.0:
		return
	var e: Dictionary = _get_active_enemy()
	var hp: int = int(e.get("hp", 0))
	var sh: int = int(e.get("shield", 0))
	var sh_ratio: float = clampf(float(sh) / float(maxi(1, hp)), 0.0, 1.0)
	var bar_r: Rect2 = Rect2(0.0, 12.0, r.size.x, r.size.y - 12.0)
	CommercialUiTheme.draw_segmented_cyber_bar(_holo_hp_bar_ctrl, bar_r, 1.0, Color("#E6325F"), sh_ratio, 14, 5.0)

	var dfont: Font = CommercialUiTheme.get_display_font()
	if dfont != null:
		_holo_hp_bar_ctrl.draw_string(dfont, Vector2(2.0, 10.0), "HP %d" % hp, HORIZONTAL_ALIGNMENT_LEFT, r.size.x * 0.56, 11, Color("#FF94B2"))
		if sh > 0:
			_holo_hp_bar_ctrl.draw_string(dfont, Vector2(r.size.x * 0.45, 10.0), "SHIELD %d" % sh, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x * 0.55 - 2.0, 11, CommercialUiTheme.COL_CYAN_BRIGHT)


func _draw_triad_hex_reactor() -> void:
	if _triad_reactor_ctrl == null:
		return
	var r: Rect2 = Rect2(Vector2.ZERO, _triad_reactor_ctrl.size)
	if r.size.x < 120.0 or r.size.y < 48.0:
		return
	var weak_list: Array = _briefing.get("weak_elements", []) as Array
	var has_syn: bool = CommercialUiTheme.has_triad_synergy(_equipped_elements)
	var pulse: float = 0.72 + 0.28 * sin(_anim_t * 4.2)

	# 3 evenly spaced sculptural hexagonal reactor sockets across the horizontal chamber
	var cy: float = r.size.y * 0.48
	var hex_r: float = minf(26.0, r.size.y * 0.36)
	var span: float = minf(r.size.x * 0.64, 240.0)
	var c0: Vector2 = Vector2(r.size.x * 0.5 - span * 0.5, cy)
	var c1: Vector2 = Vector2(r.size.x * 0.5, cy)
	var c2: Vector2 = Vector2(r.size.x * 0.5 + span * 0.5, cy)
	var centers: Array[Vector2] = [c0, c1, c2]

	_triad_slot_rects.clear()
	for c: Vector2 in centers:
		_triad_slot_rects.append(Rect2(c - Vector2(hex_r + 6.0, hex_r + 6.0), Vector2((hex_r + 6.0) * 2.0, (hex_r + 6.0) * 2.0)))

	# Glowing plasma energy conduits linking the 3 reactor cores
	var conduit_col: Color = CommercialUiTheme.COL_ENTROPY_GOLD if has_syn else CommercialUiTheme.COL_CYBER_CYAN
	var lit_01: bool = _equipped_elements.size() >= 2
	var lit_12: bool = _equipped_elements.size() >= 3
	for pair_i: int in range(2):
		var pa: Vector2 = centers[pair_i] + Vector2(hex_r + 2.0, 0.0)
		var pb: Vector2 = centers[pair_i + 1] - Vector2(hex_r + 2.0, 0.0)
		var is_lit: bool = lit_01 if pair_i == 0 else lit_12
		if is_lit:
			_triad_reactor_ctrl.draw_line(pa, pb, Color(conduit_col.r, conduit_col.g, conduit_col.b, 0.32 * pulse), 7.0, true)
			_triad_reactor_ctrl.draw_line(pa, pb, conduit_col.lerp(Color.WHITE, 0.35), 2.4, true)
			# Travelling plasma pulse node along conduit
			var t_u: float = fmod(_anim_t * 0.85 + float(pair_i) * 0.5, 1.0)
			var pulse_p: Vector2 = pa.lerp(pb, t_u)
			_triad_reactor_ctrl.draw_circle(pulse_p, 3.2, Color("#FFFFFF"))
		else:
			_triad_reactor_ctrl.draw_line(pa, pb, Color(CommercialUiTheme.COL_GUNMETAL_BEVEL.r, CommercialUiTheme.COL_GUNMETAL_BEVEL.g, CommercialUiTheme.COL_GUNMETAL_BEVEL.b, 0.55), 2.0, true)

	var dfont: Font = CommercialUiTheme.get_display_font()
	var tfont: Font = CommercialUiTheme.get_tactical_font(true)
	for si: int in range(3):
		var el: String = _equipped_elements[si] if si < _equipped_elements.size() else ""
		var is_counter: bool = (el != "" and weak_list.has(el))
		CommercialUiTheme.draw_hex_reactor_socket(_triad_reactor_ctrl, centers[si], hex_r, el, el != "", is_counter, si, _anim_t)
		if el != "":
			var col: Color = UiTheme.element_color(el)
			if tfont != null:
				_triad_reactor_ctrl.draw_string(tfont, Vector2(centers[si].x - 36.0, r.size.y - 2.0), UiTheme.element_cn(el), HORIZONTAL_ALIGNMENT_CENTER, 72.0, 10, col.lerp(Color.WHITE, 0.35))
			if is_counter and dfont != null:
				_triad_reactor_ctrl.draw_string(dfont, Vector2(centers[si].x + hex_r * 0.45, centers[si].y - hex_r * 0.55), "×1.5", HORIZONTAL_ALIGNMENT_LEFT, 42.0, 9, CommercialUiTheme.COL_ENTROPY_GOLD)
		elif dfont != null:
			_triad_reactor_ctrl.draw_string(dfont, Vector2(centers[si].x - 24.0, centers[si].y + 4.0), "0%d" % (si + 1), HORIZONTAL_ALIGNMENT_CENTER, 48.0, 10, CommercialUiTheme.COL_TEXT_MUTED)


func _on_triad_reactor_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			for si: int in range(mini(_triad_slot_rects.size(), _equipped_elements.size())):
				if _triad_slot_rects[si].has_point(mb.position):
					toggle_element(_equipped_elements[si])
					return


## Glowing Neon Cyber-Equalizer Cost-Curve Spectrum (segmented equalizer bars + gridlines + Orbitron counts).
func _draw_cost_curve() -> void:
	if _curve_chart == null:
		return
	var curve: Dictionary = DeckBuilder.compute_cost_curve(_gd, _deck_cards) if _gd != null else {}
	var w: float = _curve_chart.size.x
	var h: float = _curve_chart.size.y
	if w < 40.0 or h < 30.0:
		return
	var dfont: Font = CommercialUiTheme.get_display_font()
	var tfont: Font = CommercialUiTheme.get_tactical_font(false)
	var max_v: int = 1
	for bk: String in CURVE_BUCKETS:
		max_v = maxi(max_v, int(curve.get(bk, 0)))

	var pad_x: float = 12.0
	var top_y: float = 13.0
	var base_y: float = h - 15.0
	var avail_h: float = maxf(16.0, base_y - top_y)
	var col_w: float = (w - pad_x * 2.0) / float(CURVE_BUCKETS.size())

	# Subtle equalizer horizontal gridlines
	for gl: int in range(3):
		var gy: float = lerpf(top_y, base_y, float(gl) / 2.0)
		_curve_chart.draw_line(Vector2(pad_x, gy), Vector2(w - pad_x, gy), Color(CommercialUiTheme.COL_CYBER_CYAN.r, CommercialUiTheme.COL_CYBER_CYAN.g, CommercialUiTheme.COL_CYBER_CYAN.b, 0.14), 1.0)
	_curve_chart.draw_line(Vector2(pad_x, base_y), Vector2(w - pad_x, base_y), Color(CommercialUiTheme.COL_GUNMETAL_BEVEL.r, CommercialUiTheme.COL_GUNMETAL_BEVEL.g, CommercialUiTheme.COL_GUNMETAL_BEVEL.b, 0.85), 1.5)

	var total_cells: int = 6 if avail_h < 38.0 else 8
	var cell_gap: float = 1.5 if total_cells <= 6 else 2.0
	var cell_h: float = maxf(2.0, (avail_h - cell_gap * float(total_cells - 1)) / float(total_cells))

	for i: int in range(CURVE_BUCKETS.size()):
		var bk: String = CURVE_BUCKETS[i]
		var val: int = int(curve.get(bk, 0))
		var ratio: float = float(val) / float(max_v) if val > 0 else 0.0
		var lit_cells: int = clampi(int(ceil(ratio * float(total_cells))), 0, total_cells) if val > 0 else 0
		var bw: float = minf(38.0, col_w - 14.0)
		var bx: float = pad_x + float(i) * col_w + (col_w - bw) * 0.5
		var bar_col: Color = CommercialUiTheme.COL_COSMIC_VIOLET if i == 4 else (CommercialUiTheme.COL_ENTROPY_GOLD if i == 3 else CommercialUiTheme.COL_CYBER_CYAN)

		for ci: int in range(total_cells):
			var cy_bot: float = base_y - float(ci) * (cell_h + cell_gap)
			var cell_r: Rect2 = Rect2(bx, cy_bot - cell_h, bw, cell_h)
			if ci < lit_cells:
				var top_boost: float = float(ci) / float(maxi(1, lit_cells - 1)) if lit_cells > 1 else 1.0
				var c_col: Color = bar_col.lerp(CommercialUiTheme.COL_OVERCAP_GOLD if i == 4 else Color.WHITE, top_boost * 0.28)
				_curve_chart.draw_rect(cell_r, Color(c_col.r, c_col.g, c_col.b, 0.90))
			else:
				_curve_chart.draw_rect(cell_r, Color(0.08, 0.13, 0.22, 0.34))

		var peak_y: float = base_y - float(lit_cells) * (cell_h + cell_gap)
		if lit_cells > 0:
			_curve_chart.draw_line(Vector2(bx, peak_y), Vector2(bx + bw, peak_y), bar_col.lightened(0.45), 2.0)
		if dfont != null:
			_curve_chart.draw_string(dfont, Vector2(bx - 8.0, peak_y - 3.0), str(val), HORIZONTAL_ALIGNMENT_CENTER, bw + 16.0, 10, CommercialUiTheme.COL_OVERCAP_GOLD if (i == 4 and val > 0) else CommercialUiTheme.COL_TEXT_PRIMARY)
		if tfont != null:
			_curve_chart.draw_string(tfont, Vector2(pad_x + float(i) * col_w, h - 3.0), CURVE_LABELS[i], HORIZONTAL_ALIGNMENT_CENTER, col_w, 9, CommercialUiTheme.COL_OVERCAP_GOLD if i == 4 else CommercialUiTheme.COL_TEXT_MUTED)


func _make_cyber_lbl(txt: String, sz: int, col: Color, tier: String = "tactical") -> Label:
	var l: Label = Label.new()
	l.text = txt
	CommercialUiTheme.apply_cyber_label_style(l, tier, col, sz)
	return l


func _process(delta: float) -> void:
	if not visible or DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	if _holo_stage_ctrl != null:
		_holo_stage_ctrl.queue_redraw()
	if _triad_reactor_ctrl != null:
		_triad_reactor_ctrl.queue_redraw()
	if _weather_glyph_ctrl != null:
		_weather_glyph_ctrl.queue_redraw()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and ek.keycode == KEY_ESCAPE:
			close_cancelled()
			get_viewport().set_input_as_handled()


func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	if _bg_tex != null:
		draw_texture_rect(_bg_tex, rect, false)
		# Lighter cosmic-navy atmospheric tint (alpha 0.36) so the painted holotable shines vividly!
		draw_rect(rect, Color(0.020, 0.035, 0.080, 0.36))
	else:
		CommercialUiTheme.draw_holo_astrolabe_bg(self, rect, CommercialUiTheme.COL_CYBER_CYAN, _anim_t)
