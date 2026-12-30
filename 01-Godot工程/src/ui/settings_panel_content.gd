class_name SettingsPanelContent
extends VBoxContainer

## v3.0 商业级 5 标签设置面板内容（标题 / 探索暂停 / 战斗 三端共享，底层由 GameSettingsV3 驱动）。
## Tab 0: 画面与清晰度 | Tab 1: 音频混音 | Tab 2: 战斗与辅助 | Tab 3: 键位绑定 | Tab 4: 存档与战局
## 严格适配 1280x720 与 1920x1080 视口，零裁切、零重叠，Cosmic-Cyberpunk 风格。

signal settings_changed
signal text_speed_changed(chars_per_sec: float)
signal arrow_toggled(enabled: bool)
signal shake_toggled(reduce: bool)
signal flash_toggled(reduce: bool)
signal auto_shift_toggled(enabled: bool)
signal keybinds_changed
signal save_slot_requested(slot_idx: int)
signal load_slot_requested(slot_idx: int)
signal tactical_retreat_requested
signal return_to_menu_requested

const TAB_TITLES: Array[String] = [
	"画面与清晰度",
	"音频混音",
	"战斗与辅助",
	"键位绑定",
	"存档与战局",
]

const DISPLAY_MODE_LABELS: Array[String] = ["窗口化", "无边框全屏", "独占全屏"]
const CLARITY_LABELS: Array[String] = ["75% 流畅", "100% 标准", "125% 高清锐化", "150% 超采样极致"]
const MSAA_LABELS: Array[String] = ["关闭", "2x", "4x", "8x"]
const PARTICLE_LABELS: Array[String] = ["低 (40%)", "中 (75%)", "高 (100%)", "极致 (140%)"]
const FPS_LABELS: Array[String] = ["30 FPS", "60 FPS", "120 FPS", "144 FPS", "不限"]
const ANIM_SPEED_LABELS: Array[String] = ["1.0x 标准", "1.5x 疾速", "2.0x 极速"]
const TEXT_SPEED_LABELS: Array[String] = ["标准", "快速", "瞬显"]
const BATTLE_GRID_MODE_LABELS: Array[String] = ["智能悬停按需显示（默认推荐）", "常驻显示战术网格"]

const KEYBIND_ROWS: Array[Array] = [
	["move_up", "探索 · 向上移动"],
	["move_down", "探索 · 向下移动"],
	["move_left", "探索 · 向左移动"],
	["move_right", "探索 · 向右移动"],
	["interact", "探索 · 场景交互"],
	["prosthetic_strike", "战斗 · 右臂义体普攻"],
	["end_turn", "战斗 · 结束回合"],
	["open_armory", "探索 · 军需背包"],
	["open_tech", "探索 · 星象科技树"],
	["open_clues", "探索 · 线索板"],
	["open_map", "探索 · 星图"],
	["elem_1", "战斗 · 元素槽 1"],
	["elem_2", "战斗 · 元素槽 2"],
	["elem_3", "战斗 · 元素槽 3"],
]

var _prologue_audio: PrologueAudio = null
var _battle_sfx: SfxSynth = null
var _world_env: Environment = null
var _prologue_state: PrologueStateManager = null
var _show_explore_opts: bool = true
var _show_battle_opts: bool = true
var _in_battle: bool = false
var _weakness_stacks: int = 0

var _tab_btns: Array[Button] = []
var _pages: Array[Control] = []
var _active_tab: int = 0
var _capturing_action: String = ""

# Tab 0: Display & Clarity controls
var clarity_opt: OptionButton = null
var display_mode_opt: OptionButton = null
var resolution_opt: OptionButton = null
var resolution_hint_lbl: Label = null
var msaa_opt: OptionButton = null
var quality_opt: OptionButton = null
var quality_desc_lbl: Label = null
var bloom_chk: CheckButton = null
var vsync_chk: CheckButton = null
var fps_opt: OptionButton = null
var brightness_slider: HSlider = null

# Tab 1: Audio 5-Channel Mixer controls
var master_slider: HSlider = null
var bgm_slider: HSlider = null
var sfx_slider: HSlider = null
var voice_slider: HSlider = null
var ui_slider: HSlider = null
var amb_slider: HSlider = null
var _pct_lbls: Dictionary[String, Label] = {}
var mute_unfocused_chk: CheckButton = null
var mute_chk: CheckButton = null

# Tab 2: Gameplay & Accessibility controls
var anim_speed_opt: OptionButton = null
var grid_mode_opt: OptionButton = null
var auto_shift_chk: CheckButton = null
var shake_scale_slider: HSlider = null
var hitstop_chk: CheckButton = null
var speed_opt: OptionButton = null
var formula_detail_chk: CheckButton = null
var arrow_chk: CheckButton = null
var shake_chk: CheckButton = null
var flash_chk: CheckButton = null

# Tab 3: Keybindings controls
var _keybind_btns: Dictionary[String, Button] = {}
var _keybind_status_lbl: Label = null
var _reset_keys_btn: Button = null

# Tab 4: Save Slots & Tactical Retreat controls
var _save_slots_box: VBoxContainer = null
var _in_battle_box: VBoxContainer = null
var _save_status_lbl: Label = null
var retreat_battle_btn: Button = null
var _battle_weakness_lbl: Label = null
var _return_menu_btn: Button = null


func _init(show_explore: bool = true, show_battle: bool = true, in_battle: bool = false) -> void:
	_show_explore_opts = show_explore
	_show_battle_opts = show_battle
	_in_battle = in_battle
	add_theme_constant_override("separation", 8)
	_build_ui()


func bind_targets(
	prologue_audio: PrologueAudio = null,
	battle_sfx: SfxSynth = null,
	world_env: Environment = null
) -> void:
	if prologue_audio != null:
		_prologue_audio = prologue_audio
	if battle_sfx != null:
		_battle_sfx = battle_sfx
	if world_env != null:
		_world_env = world_env
	sync_from_settings()


func set_context(in_battle: bool, prologue_state: PrologueStateManager = null, weakness_stacks: int = 0) -> void:
	_in_battle = in_battle
	if prologue_state != null:
		_prologue_state = prologue_state
	_weakness_stacks = clampi(weakness_stacks, 0, 3)
	_refresh_save_and_battle_page()


func get_tab_count() -> int:
	return _pages.size()


func get_tab_titles() -> Array[String]:
	return TAB_TITLES.duplicate()


func get_active_tab() -> int:
	return _active_tab


func _build_ui() -> void:
	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.name = "SettingsTabBar"
	tab_hb.add_theme_constant_override("separation", 5)
	add_child(tab_hb)

	_tab_btns.clear()
	for ti: int in range(TAB_TITLES.size()):
		var btn: Button = Button.new()
		btn.name = "SettingsTab_%d" % ti
		btn.text = TAB_TITLES[ti]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0.0, 32.0)
		var idx_cap: int = ti
		btn.pressed.connect(func() -> void: select_tab(idx_cap))
		tab_hb.add_child(btn)
		_tab_btns.append(btn)

	var page_holder: Control = VBoxContainer.new()
	page_holder.name = "SettingsPageStack"
	page_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(page_holder)

	_pages = [
		_wrap_scroll("DisplaySettingsPage", _build_display_page()),
		_wrap_scroll("AudioSettingsPage", _build_audio_page()),
		_wrap_scroll("GameplaySettingsPage", _build_gameplay_page()),
		_wrap_scroll("KeybindsSettingsPage", _build_keybinds_page()),
		_wrap_scroll("SaveRetreatSettingsPage", _build_save_retreat_page()),
	]
	for p: Control in _pages:
		page_holder.add_child(p)

	select_tab(0)
	sync_from_settings()


func _wrap_scroll(page_name: String, inner: Control) -> ScrollContainer:
	var sc: ScrollContainer = ScrollContainer.new()
	sc.name = page_name
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var mc: MarginContainer = MarginContainer.new()
	mc.name = page_name + "Margin"
	mc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc.add_theme_constant_override("margin_left", 4)
	mc.add_theme_constant_override("margin_right", 16)
	mc.add_theme_constant_override("margin_top", 2)
	mc.add_theme_constant_override("margin_bottom", 6)
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc.add_child(inner)
	sc.add_child(mc)
	return sc


func _style_compact_option(opt: OptionButton) -> void:
	opt.custom_minimum_size = Vector2(168.0, 32.0)
	opt.add_theme_font_size_override("font_size", 13)
	var sb_n: StyleBoxFlat = PrologueTheme.make_button(Color(0.042, 0.090, 0.148, 0.92), Color("#2D6E8A"), 7, 10, 3)
	var sb_h: StyleBoxFlat = PrologueTheme.make_button(Color(0.068, 0.145, 0.220, 0.96), CommercialUiTheme.COL_CYBER_CYAN, 7, 10, 3)
	var sb_d: StyleBoxFlat = PrologueTheme.make_button(Color(0.028, 0.044, 0.068, 0.80), Color("#2B384A"), 7, 10, 3)
	opt.add_theme_stylebox_override("normal", sb_n)
	opt.add_theme_stylebox_override("hover", sb_h)
	opt.add_theme_stylebox_override("pressed", sb_h)
	opt.add_theme_stylebox_override("focus", sb_h)
	opt.add_theme_stylebox_override("disabled", sb_d)


func select_tab(idx: int) -> void:
	_capturing_action = ""
	_active_tab = clampi(idx, 0, _pages.size() - 1)
	for i: int in range(_pages.size()):
		_pages[i].visible = (i == _active_tab)
		var b: Button = _tab_btns[i]
		CommercialUiTheme.style_tab_button(b, i == _active_tab, CommercialUiTheme.COL_CYBER_CYAN)
	if _active_tab == 4:
		_refresh_save_and_battle_page()


# ---------------------------------------------------------------------------
# Tab 0: Display & Clarity (画面与清晰度)
# ---------------------------------------------------------------------------

func _build_display_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)

	# 1. Render Clarity (渲染清晰度)
	var cl_hb: HBoxContainer = _make_row(vb, "渲染清晰度")
	clarity_opt = OptionButton.new()
	clarity_opt.name = "RenderClarityOption"
	clarity_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_compact_option(clarity_opt)
	for i: int in range(CLARITY_LABELS.size()):
		clarity_opt.add_item(CLARITY_LABELS[i], i)
	clarity_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.CLARITY_SCALES.size():
			GameSettingsV3.render_clarity_scale = GameSettingsV3.CLARITY_SCALES[idx]
			_apply_and_persist_graphics()
	)
	cl_hb.add_child(clarity_opt)

	# 2. Display Mode (显示模式)
	var dm_hb: HBoxContainer = _make_row(vb, "显示模式")
	display_mode_opt = OptionButton.new()
	display_mode_opt.name = "DisplayModeOption"
	display_mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_compact_option(display_mode_opt)
	for i: int in range(DISPLAY_MODE_LABELS.size()):
		display_mode_opt.add_item(DISPLAY_MODE_LABELS[i], i)
	display_mode_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.DISPLAY_MODES.size():
			GameSettingsV3.display_mode = GameSettingsV3.DISPLAY_MODES[idx]
			GameSettings.display_mode = idx
			_update_resolution_enabled()
			_apply_and_persist_graphics()
	)
	dm_hb.add_child(display_mode_opt)

	var fs_tip: Label = Label.new()
	fs_tip.text = "Alt+Enter / F11"
	CommercialUiTheme.apply_cyber_label_style(fs_tip, "telemetry", CommercialUiTheme.COL_TEXT_SECONDARY, 10)
	dm_hb.add_child(fs_tip)

	# 3. Window Resolution (窗口分辨率)
	var res_hb: HBoxContainer = _make_row(vb, "窗口分辨率")
	resolution_opt = OptionButton.new()
	resolution_opt.name = "ResolutionOption"
	resolution_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_compact_option(resolution_opt)
	for i: int in range(GameSettingsV3.WINDOW_RESOLUTIONS.size()):
		resolution_opt.add_item(GameSettingsV3.WINDOW_RESOLUTIONS[i].replace("x", " × "), i)
	resolution_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.WINDOW_RESOLUTIONS.size():
			GameSettingsV3.window_resolution = GameSettingsV3.WINDOW_RESOLUTIONS[idx]
			GameSettings.resolution_index = clampi(idx, 0, GameSettings.RESOLUTION_PRESETS.size() - 1)
			_apply_and_persist_graphics()
	)
	res_hb.add_child(resolution_opt)

	resolution_hint_lbl = Label.new()
	resolution_hint_lbl.text = "窗口化生效"
	CommercialUiTheme.apply_cyber_label_style(resolution_hint_lbl, "telemetry", CommercialUiTheme.COL_TEXT_SECONDARY, 10)
	res_hb.add_child(resolution_hint_lbl)

	# 4. 2D MSAA (2D 抗锯齿)
	var msaa_hb: HBoxContainer = _make_row(vb, "2D 抗锯齿")
	msaa_opt = OptionButton.new()
	msaa_opt.name = "Msaa2DOption"
	msaa_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_compact_option(msaa_opt)
	for i: int in range(MSAA_LABELS.size()):
		msaa_opt.add_item(MSAA_LABELS[i], i)
	msaa_opt.item_selected.connect(func(idx: int) -> void:
		GameSettingsV3.msaa_2d = clampi(idx, 0, 3)
		_apply_and_persist_graphics()
	)
	msaa_hb.add_child(msaa_opt)

	# 5. Particle Quality (粒子特效精度 / 画质预设)
	var q_hb: HBoxContainer = _make_row(vb, "粒子特效精度")
	quality_opt = OptionButton.new()
	quality_opt.name = "QualityOption"
	quality_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_compact_option(quality_opt)
	for i: int in range(PARTICLE_LABELS.size()):
		quality_opt.add_item(PARTICLE_LABELS[i], i)
	quality_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.PARTICLE_QUALITIES.size():
			GameSettingsV3.particle_quality = GameSettingsV3.PARTICLE_QUALITIES[idx]
			GameSettings.quality_preset = idx
			_refresh_quality_desc()
			_apply_and_persist_graphics()
	)
	q_hb.add_child(quality_opt)

	quality_desc_lbl = Label.new()
	quality_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CommercialUiTheme.apply_cyber_label_style(quality_desc_lbl, "telemetry", CommercialUiTheme.COL_CYAN_BRIGHT, 11)
	vb.add_child(quality_desc_lbl)

	# 6. Bloom & VSync toggles in one neat row
	var bv_hb: HBoxContainer = _make_row(vb, "辉光与同步")
	bloom_chk = CheckButton.new()
	bloom_chk.name = "BloomCheck"
	bloom_chk.text = "环境辉光 (Bloom)"
	bloom_chk.add_theme_font_size_override("font_size", 13)
	bloom_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bloom_chk.toggled.connect(func(on: bool) -> void:
		GameSettingsV3.bloom_glow = on
		_apply_and_persist_graphics()
	)
	bv_hb.add_child(bloom_chk)

	vsync_chk = CheckButton.new()
	vsync_chk.name = "VsyncCheck"
	vsync_chk.text = "垂直同步 (VSync)"
	vsync_chk.add_theme_font_size_override("font_size", 13)
	vsync_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vsync_chk.toggled.connect(func(on: bool) -> void:
		GameSettingsV3.vsync = on
		GameSettings.vsync_enabled = on
		_apply_and_persist_graphics()
	)
	bv_hb.add_child(vsync_chk)

	# 7. FPS Cap (帧率上限)
	var fps_hb: HBoxContainer = _make_row(vb, "帧率上限")
	fps_opt = OptionButton.new()
	fps_opt.name = "FpsCapOption"
	fps_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_compact_option(fps_opt)
	for i: int in range(FPS_LABELS.size()):
		fps_opt.add_item(FPS_LABELS[i], i)
	fps_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.FPS_CAPS.size():
			GameSettingsV3.fps_cap = GameSettingsV3.FPS_CAPS[idx]
			_apply_and_persist_graphics()
	)
	fps_hb.add_child(fps_opt)

	# 8. Brightness (画面亮度 80%-130%)
	brightness_slider = _add_range_slider_row(vb, "brightness", "画面亮度", 0.80, 1.30, 0.05, 1.00, func(v: float) -> void:
		GameSettingsV3.brightness = clampf(v, 0.80, 1.30)
		_apply_and_persist_graphics()
	)

	return vb


# ---------------------------------------------------------------------------
# Tab 1: Audio 5-Channel Mixer (音频混音)
# ---------------------------------------------------------------------------

func _build_audio_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)

	master_slider = _add_slider_row(vb, "master", "总音量", 0.85, func(v: float) -> void:
		GameSettingsV3.master_vol = v
		GameSettings.master_volume = v
		_apply_and_persist_audio()
	)
	bgm_slider = _add_slider_row(vb, "bgm", "背景音乐", 0.80, func(v: float) -> void:
		GameSettingsV3.bgm_vol = v
		GameSettings.bgm_volume = v
		_apply_and_persist_audio()
	)
	sfx_slider = _add_slider_row(vb, "sfx", "战斗音效", 0.85, func(v: float) -> void:
		GameSettingsV3.sfx_vol = v
		GameSettings.sfx_volume = v
		_apply_and_persist_audio()
	)
	voice_slider = _add_slider_row(vb, "voice", "角色语音", 0.90, func(v: float) -> void:
		GameSettingsV3.voice_vol = v
		GameSettings.voice_volume = v
		_apply_and_persist_audio()
	)
	ui_slider = _add_slider_row(vb, "ui", "界面反馈", 0.80, func(v: float) -> void:
		GameSettingsV3.ui_vol = v
		GameSettings.ambience_volume = v
		_apply_and_persist_audio()
	)
	amb_slider = ui_slider

	var toggles_hb: HBoxContainer = HBoxContainer.new()
	toggles_hb.add_theme_constant_override("separation", 14)
	vb.add_child(toggles_hb)

	mute_unfocused_chk = CheckButton.new()
	mute_unfocused_chk.name = "MuteUnfocusedCheck"
	mute_unfocused_chk.text = "后台窗口自动静音"
	mute_unfocused_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mute_unfocused_chk.toggled.connect(func(on: bool) -> void:
		GameSettingsV3.mute_unfocused = on
		_apply_and_persist_audio()
	)
	toggles_hb.add_child(mute_unfocused_chk)

	mute_chk = CheckButton.new()
	mute_chk.name = "MuteCheck"
	mute_chk.text = "全局静音"
	mute_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mute_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.muted = on
		if on:
			AudioServer.set_bus_mute(AudioServer.get_bus_index(GameSettingsV3.BUS_MASTER), true)
		else:
			GameSettingsV3.apply_audio()
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	toggles_hb.add_child(mute_chk)
	return vb


# ---------------------------------------------------------------------------
# Tab 2: Gameplay & Accessibility (战斗与辅助)
# ---------------------------------------------------------------------------

func _build_gameplay_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)

	var anim_hb: HBoxContainer = _make_row(vb, "战斗动画倍速")
	anim_speed_opt = OptionButton.new()
	anim_speed_opt.name = "BattleAnimSpeedOption"
	anim_speed_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	anim_speed_opt.custom_minimum_size = Vector2(180.0, 30.0)
	for i: int in range(ANIM_SPEED_LABELS.size()):
		anim_speed_opt.add_item(ANIM_SPEED_LABELS[i], i)
	anim_speed_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.BATTLE_ANIM_SPEEDS.size():
			GameSettingsV3.battle_anim_speed = GameSettingsV3.BATTLE_ANIM_SPEEDS[idx]
			_persist_v3_and_emit()
	)
	anim_hb.add_child(anim_speed_opt)

	var grid_hb: HBoxContainer = _make_row(vb, "战场网格显示模式")
	grid_mode_opt = OptionButton.new()
	grid_mode_opt.name = "BattleGridModeOption"
	grid_mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_mode_opt.custom_minimum_size = Vector2(210.0, 30.0)
	for i: int in range(BATTLE_GRID_MODE_LABELS.size()):
		grid_mode_opt.add_item(BATTLE_GRID_MODE_LABELS[i], i)
	grid_mode_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.BATTLE_GRID_MODES.size():
			GameSettingsV3.battle_grid_mode = GameSettingsV3.BATTLE_GRID_MODES[idx]
			_persist_v3_and_emit()
	)
	grid_hb.add_child(grid_mode_opt)

	auto_shift_chk = CheckButton.new()
	auto_shift_chk.name = "AutoElementShiftCheck"
	auto_shift_chk.text = "出牌自动切换元素（打已挂载元素牌时自动共鸣切换）"
	auto_shift_chk.toggled.connect(func(on: bool) -> void:
		GameSettingsV3.auto_element_shift = on
		_persist_v3_and_emit()
		auto_shift_toggled.emit(on)
	)
	vb.add_child(auto_shift_chk)

	shake_scale_slider = _add_range_slider_row(vb, "shake_scale", "震屏幅度", 0.0, 1.5, 0.1, 1.0, func(v: float) -> void:
		GameSettingsV3.screen_shake_scale = clampf(v, 0.0, 1.5)
		var reduced: bool = GameSettingsV3.screen_shake_scale <= 0.15
		GameSettings.reduce_shake = reduced
		if shake_chk != null:
			shake_chk.set_pressed_no_signal(reduced)
		_persist_v3_and_emit()
		shake_toggled.emit(reduced)
	)

	hitstop_chk = CheckButton.new()
	hitstop_chk.name = "HitstopCheck"
	hitstop_chk.text = "开启受击顿帧（重击 / 破盾 / 弱点打击感强化）"
	hitstop_chk.toggled.connect(func(on: bool) -> void:
		GameSettingsV3.hitstop_enabled = on
		_persist_v3_and_emit()
	)
	vb.add_child(hitstop_chk)

	var spd_hb: HBoxContainer = _make_row(vb, "对白文字速度")
	speed_opt = OptionButton.new()
	speed_opt.name = "TextSpeedOption"
	speed_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed_opt.custom_minimum_size = Vector2(180.0, 30.0)
	for i: int in range(TEXT_SPEED_LABELS.size()):
		speed_opt.add_item(TEXT_SPEED_LABELS[i], i)
	speed_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < GameSettingsV3.TEXT_SPEEDS.size():
			GameSettingsV3.text_speed = GameSettingsV3.TEXT_SPEEDS[idx]
			GameSettings.text_speed_index = idx
			_persist_v3_and_emit()
			text_speed_changed.emit(GameSettingsV3.get_text_speed_chars_per_sec())
	)
	spd_hb.add_child(speed_opt)

	formula_detail_chk = CheckButton.new()
	formula_detail_chk.name = "DamageFormulaDetailCheck"
	formula_detail_chk.text = "显示详细数值公式提示（弱点倍率 / 过载系数 / 破盾明细）"
	formula_detail_chk.toggled.connect(func(on: bool) -> void:
		GameSettingsV3.damage_formula_detail = on
		_persist_v3_and_emit()
	)
	vb.add_child(formula_detail_chk)

	arrow_chk = CheckButton.new()
	arrow_chk.name = "ArrowGuideCheck"
	arrow_chk.text = "显示屏幕边缘目标方向指引"
	arrow_chk.visible = _show_explore_opts
	arrow_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.arrow_enabled = on
		GameSettings.save_settings()
		arrow_toggled.emit(on)
		settings_changed.emit()
	)
	vb.add_child(arrow_chk)

	var acc_hb: HBoxContainer = HBoxContainer.new()
	acc_hb.visible = _show_battle_opts
	acc_hb.add_theme_constant_override("separation", 10)
	vb.add_child(acc_hb)

	shake_chk = CheckButton.new()
	shake_chk.name = "ReduceShakeCheck"
	shake_chk.text = "极低震屏模式"
	shake_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shake_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.reduce_shake = on
		GameSettingsV3.screen_shake_scale = 0.0 if on else 1.0
		_sync_slider(shake_scale_slider, "shake_scale", GameSettingsV3.screen_shake_scale)
		_persist_v3_and_emit()
		shake_toggled.emit(on)
	)
	acc_hb.add_child(shake_chk)

	flash_chk = CheckButton.new()
	flash_chk.name = "ReduceFlashCheck"
	flash_chk.text = "减弱狂暴强光闪烁"
	flash_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flash_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.reduce_flash = on
		GameSettings.save_settings()
		flash_toggled.emit(on)
		settings_changed.emit()
	)
	acc_hb.add_child(flash_chk)

	return vb


# ---------------------------------------------------------------------------
# Tab 3: Custom Keybindings (键位绑定)
# ---------------------------------------------------------------------------

func _build_keybinds_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	vb.add_child(top_hb)

	_keybind_status_lbl = Label.new()
	_keybind_status_lbl.name = "KeybindStatusLabel"
	_keybind_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keybind_status_lbl.text = "点击任意按键槽后按下新键即可重绑（键位冲突自动互换，按 Esc 取消录入）。"
	_keybind_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CommercialUiTheme.apply_cyber_label_style(_keybind_status_lbl, "telemetry", CommercialUiTheme.COL_CYAN_BRIGHT, 11)
	top_hb.add_child(_keybind_status_lbl)

	_reset_keys_btn = Button.new()
	_reset_keys_btn.name = "ResetKeybindsButton"
	_reset_keys_btn.text = "恢复默认键位"
	_reset_keys_btn.custom_minimum_size = Vector2(118.0, 28.0)
	CommercialUiTheme.style_tab_button(_reset_keys_btn, false, CommercialUiTheme.COL_ENTROPY_GOLD)
	_reset_keys_btn.pressed.connect(func() -> void:
		_capturing_action = ""
		GameSettingsV3.reset_keybinds()
		_persist_v3_and_emit()
		_refresh_keybind_labels()
		_keybind_status_lbl.text = "已恢复全部默认键位。"
		keybinds_changed.emit()
	)
	top_hb.add_child(_reset_keys_btn)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 5)
	vb.add_child(grid)

	_keybind_btns.clear()
	for row: Array in KEYBIND_ROWS:
		var act_id: String = str(row[0])
		var act_lbl: String = str(row[1])
		var cell: HBoxContainer = HBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 6)
		grid.add_child(cell)

		var lbl: Label = Label.new()
		lbl.text = act_lbl
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		CommercialUiTheme.apply_cyber_label_style(lbl, "tactical", CommercialUiTheme.COL_TEXT_PRIMARY, 11)
		cell.add_child(lbl)

		var btn: Button = Button.new()
		btn.name = "KeybindBtn_%s" % act_id
		btn.custom_minimum_size = Vector2(82.0, 26.0)
		CommercialUiTheme.style_tab_button(btn, false, CommercialUiTheme.COL_CYBER_CYAN)
		var act_cap: String = act_id
		btn.pressed.connect(func() -> void: begin_key_capture(act_cap))
		cell.add_child(btn)
		_keybind_btns[act_id] = btn

	return vb


func begin_key_capture(action_name: String) -> void:
	_capturing_action = action_name
	_refresh_keybind_labels()
	if _keybind_status_lbl != null:
		_keybind_status_lbl.text = "正在等待按键录入：%s …（按 Esc 取消）" % _action_cn(action_name)


func apply_captured_key(action_name: String, keycode: int) -> Dictionary:
	var res: Dictionary = GameSettingsV3.rebind_key(action_name, keycode, true)
	_capturing_action = ""
	if bool(res.get("ok", false)):
		_persist_v3_and_emit()
		_refresh_keybind_labels()
		var swapped: String = str(res.get("swapped_with", ""))
		if _keybind_status_lbl != null:
			if swapped != "":
				_keybind_status_lbl.text = "键位冲突提示：已将 [%s] 绑定为 %s，并与 [%s] 自动互换键位。" % [
					_action_cn(action_name), OS.get_keycode_string(keycode), _action_cn(swapped)
				]
			else:
				_keybind_status_lbl.text = "已将 [%s] 绑定为 %s。" % [_action_cn(action_name), OS.get_keycode_string(keycode)]
		keybinds_changed.emit()
	return res


func _input(event: InputEvent) -> void:
	if _capturing_action == "" or not is_visible_in_tree():
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if not ek.pressed or ek.echo:
			return
		get_viewport().set_input_as_handled()
		if ek.keycode == KEY_ESCAPE:
			_capturing_action = ""
			_refresh_keybind_labels()
			if _keybind_status_lbl != null:
				_keybind_status_lbl.text = "已取消键位录入。"
			return
		apply_captured_key(_capturing_action, int(ek.keycode))


func _action_cn(act_id: String) -> String:
	for row: Array in KEYBIND_ROWS:
		if str(row[0]) == act_id:
			return str(row[1])
	return act_id


func _refresh_keybind_labels() -> void:
	for act_id: String in _keybind_btns.keys():
		var btn: Button = _keybind_btns[act_id]
		if _capturing_action == act_id:
			btn.text = "请按键..."
			CommercialUiTheme.style_tab_button(btn, true, CommercialUiTheme.COL_GOLD_BRIGHT)
		else:
			var kc: int = GameSettingsV3.get_keybind(act_id)
			var ktxt: String = OS.get_keycode_string(kc) if kc > 0 else "---"
			btn.text = "[%s]" % (ktxt if ktxt != "" else str(kc))
			CommercialUiTheme.style_tab_button(btn, false, CommercialUiTheme.COL_CYBER_CYAN)


# ---------------------------------------------------------------------------
# Tab 4: 3 Save Slots + Autosave & In-Battle Tactical Retreat (存档与战局)
# ---------------------------------------------------------------------------

func _build_save_retreat_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)

	# Out-of-battle 3 Manual Save Slots + Autosave view
	_save_slots_box = VBoxContainer.new()
	_save_slots_box.name = "SaveSlotsContainer"
	_save_slots_box.add_theme_constant_override("separation", 6)
	vb.add_child(_save_slots_box)

	_save_status_lbl = Label.new()
	_save_status_lbl.name = "SaveStatusLabel"
	_save_status_lbl.text = "多槽位存档：支持 1 个自动存档 + 3 个独立手动存档位。"
	CommercialUiTheme.apply_cyber_label_style(_save_status_lbl, "telemetry", CommercialUiTheme.COL_CYAN_BRIGHT, 11)
	_save_slots_box.add_child(_save_status_lbl)

	# In-battle Tactical Retreat & Safe Lock view
	_in_battle_box = VBoxContainer.new()
	_in_battle_box.name = "InBattleRetreatContainer"
	_in_battle_box.add_theme_constant_override("separation", 10)
	_in_battle_box.visible = false
	vb.add_child(_in_battle_box)

	var lock_card: PanelContainer = PanelContainer.new()
	lock_card.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYAN_DIM, CommercialUiTheme.COL_OBSIDIAN_DEEP, 0.88, 6, 12, 8))
	_in_battle_box.add_child(lock_card)

	var lock_lbl: Label = Label.new()
	lock_lbl.text = "战局安全保护：战斗进行期间手动存档覆写已锁定，脱离战斗或结算胜利后自动恢复存档读写。"
	lock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CommercialUiTheme.apply_cyber_label_style(lock_lbl, "tactical", CommercialUiTheme.COL_TEXT_SECONDARY, 12)
	lock_card.add_child(lock_lbl)

	var retreat_card: PanelContainer = PanelContainer.new()
	retreat_card.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(Color("#F43F5E"), Color(0.14, 0.03, 0.05, 0.90), 0.92, 8, 14, 12))
	_in_battle_box.add_child(retreat_card)

	var rvb: VBoxContainer = VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 8)
	retreat_card.add_child(rvb)

	var r_title: Label = Label.new()
	r_title.text = "战术紧急脱离（退出当前战斗）"
	CommercialUiTheme.apply_cyber_label_style(r_title, "header", Color("#FEF08A"), 14)
	rvb.add_child(r_title)

	_battle_weakness_lbl = Label.new()
	_battle_weakness_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CommercialUiTheme.apply_cyber_label_style(_battle_weakness_lbl, "tactical", Color("#FECDD3"), 11)
	rvb.add_child(_battle_weakness_lbl)

	retreat_battle_btn = Button.new()
	retreat_battle_btn.name = "EmergencyRetreatButton"
	retreat_battle_btn.text = "【紧急脱离战斗 (脱离并承受熵蚀虚弱)】"
	retreat_battle_btn.custom_minimum_size = Vector2(0.0, 42.0)
	CommercialUiTheme.style_cta_button(retreat_battle_btn, Color("#FB7185"), Color("#4C1022"))
	retreat_battle_btn.pressed.connect(func() -> void: tactical_retreat_requested.emit())
	rvb.add_child(retreat_battle_btn)

	return vb


func _refresh_save_and_battle_page() -> void:
	if _save_slots_box == null or _in_battle_box == null:
		return
	_save_slots_box.visible = not _in_battle
	_in_battle_box.visible = _in_battle

	if _in_battle:
		if _battle_weakness_lbl != null:
			var cur_pen: int = mini(50, _weakness_stacks * 20)
			var next_s: int = mini(3, _weakness_stacks + 1)
			var next_pen: int = mini(50, next_s * 20)
			_battle_weakness_lbl.text = "当前熵蚀虚弱：%d 层（生命上限 -%d%%）。立即撤退将叠加至 %d 层（生命上限 -%d%%），可前往【星际商人 → 医疗与战术补给】购买《逆熵活性修复剂》解除。" % [
				_weakness_stacks, cur_pen, next_s, next_pen
			]
		return

	# Rebuild save slot cards (keep _save_status_lbl at index 0)
	for i: int in range(_save_slots_box.get_child_count() - 1, 0, -1):
		var ch: Node = _save_slots_box.get_child(i)
		_save_slots_box.remove_child(ch)
		ch.queue_free()

	var summaries: Array[Dictionary] = []
	if _prologue_state != null:
		summaries = _prologue_state.get_all_slot_summaries()
	else:
		var tmp_st: PrologueStateManager = PrologueStateManager.new()
		summaries = tmp_st.get_all_slot_summaries()
		tmp_st.free()

	for s: Dictionary in summaries:
		var sidx: int = int(s.get("slot_idx", 0))
		var is_auto: bool = bool(s.get("is_autosave", false))
		var exists: bool = bool(s.get("exists", false))
		var card: PanelContainer = PanelContainer.new()
		card.name = "SaveSlotCard_%d" % sidx
		card.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(
			CommercialUiTheme.COL_ENTROPY_GOLD if is_auto else CommercialUiTheme.COL_CYAN_DIM,
			Color(0.030, 0.056, 0.112, 0.90), 0.90, 6, 10, 6
		))
		_save_slots_box.add_child(card)

		var row_hb: HBoxContainer = HBoxContainer.new()
		row_hb.add_theme_constant_override("separation", 8)
		card.add_child(row_hb)

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		row_hb.add_child(info_vb)

		var area_cn: String = str(s.get("area_title", "")).strip_edges()
		if area_cn == "":
			area_cn = PrologueStateManager.get_localized_area_title(str(s.get("current_area", "")))
		var raw_lbl: String = str(s.get("label", "")).strip_edges()
		var clean_prefix: String = ""
		if is_auto:
			if raw_lbl == "" or raw_lbl == "自动存档":
				clean_prefix = ("自动存档 · %s" % area_cn) if (exists and area_cn != "") else "自动存档"
			elif raw_lbl.begins_with("自动存档"):
				clean_prefix = raw_lbl
			else:
				clean_prefix = "自动存档 · %s" % raw_lbl
		else:
			if raw_lbl == "":
				clean_prefix = ("存档槽 %d · %s" % [sidx, area_cn]) if (exists and area_cn != "") else ("存档槽 %d" % sidx)
			else:
				clean_prefix = raw_lbl

		var hdr_l: Label = Label.new()
		hdr_l.name = "SaveSlotHeader_%d" % sidx
		hdr_l.text = "%s · %s" % [clean_prefix, "已保存" if exists else "空槽位"]
		CommercialUiTheme.apply_cyber_label_style(hdr_l, "header", CommercialUiTheme.COL_GOLD_BRIGHT if is_auto else CommercialUiTheme.COL_TEXT_PRIMARY, 12)
		info_vb.add_child(hdr_l)

		var meta_l: Label = Label.new()
		meta_l.name = "SaveSlotMeta_%d" % sidx
		if exists:
			var mins: int = int(floor(float(s.get("playtime_seconds", 0.0)) / 60.0))
			var wk: int = int(s.get("weakness_stacks", 0))
			var wk_s: String = (" · 虚弱×%d" % wk) if wk > 0 else ""
			meta_l.text = "主角 %s · 区域 %s · 胜场 %d · 时长 %dm%s" % [
				str(s.get("hero_name", "417")), area_cn,
				int(s.get("battles_won_count", 0)), mins, wk_s
			]
		else:
			meta_l.text = "暂无存档记录"
		CommercialUiTheme.apply_cyber_label_style(meta_l, "telemetry", CommercialUiTheme.COL_TEXT_SECONDARY, 10)
		info_vb.add_child(meta_l)

		if not is_auto:
			var save_b: Button = Button.new()
			save_b.name = "SaveToSlotBtn_%d" % sidx
			save_b.text = "保存至此槽位"
			save_b.custom_minimum_size = Vector2(96.0, 28.0)
			CommercialUiTheme.style_tab_button(save_b, false, CommercialUiTheme.COL_ENTROPY_GOLD)
			var sc_idx: int = sidx
			save_b.pressed.connect(func() -> void:
				if _prologue_state != null:
					var err: Error = _prologue_state.save_to_slot(sc_idx)
					if _save_status_lbl != null:
						_save_status_lbl.text = "已保存至手动档位 %d。" % sc_idx if err == OK else "保存失败（错误码 %d）。" % int(err)
					_refresh_save_and_battle_page()
				save_slot_requested.emit(sc_idx)
			)
			row_hb.add_child(save_b)

		var load_b: Button = Button.new()
		load_b.name = "LoadFromSlotBtn_%d" % sidx
		load_b.text = "读取此存档"
		load_b.disabled = not exists
		load_b.custom_minimum_size = Vector2(88.0, 28.0)
		CommercialUiTheme.style_tab_button(load_b, false, CommercialUiTheme.COL_CYBER_CYAN)
		var lc_idx: int = sidx
		load_b.pressed.connect(func() -> void:
			if _prologue_state != null:
				var ok_l: bool = _prologue_state.load_from_slot(lc_idx)
				if _save_status_lbl != null:
					_save_status_lbl.text = "已读取档位 %d。" % lc_idx if ok_l else "读取档位 %d 失败。" % lc_idx
				_refresh_save_and_battle_page()
			load_slot_requested.emit(lc_idx)
		)
		row_hb.add_child(load_b)

	_return_menu_btn = Button.new()
	_return_menu_btn.name = "ReturnToMainMenuButton"
	_return_menu_btn.text = "返回主菜单"
	_return_menu_btn.custom_minimum_size = Vector2(0.0, 32.0)
	CommercialUiTheme.style_tab_button(_return_menu_btn, false, Color("#FB7185"))
	_return_menu_btn.pressed.connect(func() -> void: return_to_menu_requested.emit())
	_save_slots_box.add_child(_return_menu_btn)


# ---------------------------------------------------------------------------
# Helpers & Bidirectional Sync with GameSettingsV3 + legacy GameSettings
# ---------------------------------------------------------------------------

func _apply_and_persist_graphics() -> void:
	var vp: Viewport = get_viewport() if is_inside_tree() else null
	var win: Window = get_window() if is_inside_tree() else null
	GameSettingsV3.apply_graphics(vp, win, _world_env)
	GameSettingsV3.sync_to_legacy_game_settings()
	GameSettingsV3.save_settings()
	GameSettings.save_settings()
	settings_changed.emit()


func _apply_and_persist_audio() -> void:
	GameSettingsV3.apply_audio()
	GameSettingsV3.sync_to_legacy_game_settings()
	GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
	GameSettingsV3.save_settings()
	GameSettings.save_settings()
	settings_changed.emit()


func _persist_v3_and_emit() -> void:
	GameSettingsV3.sync_to_legacy_game_settings()
	GameSettingsV3.save_settings()
	GameSettings.save_settings()
	settings_changed.emit()


func _make_row(parent: VBoxContainer, label_txt: String) -> HBoxContainer:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	parent.add_child(hb)

	var lbl: Label = Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(96.0, 0.0)
	CommercialUiTheme.apply_cyber_label_style(lbl, "header", CommercialUiTheme.COL_TEXT_PRIMARY, 12)
	hb.add_child(lbl)
	return hb


func _add_slider_row(parent: VBoxContainer, key: String, label_txt: String, init_val: float, cb: Callable) -> HSlider:
	return _add_range_slider_row(parent, key, label_txt, 0.0, 1.0, 0.05, init_val, cb)


func _add_range_slider_row(parent: VBoxContainer, key: String, label_txt: String, min_v: float, max_v: float, step_v: float, init_val: float, cb: Callable) -> HSlider:
	var hb: HBoxContainer = _make_row(parent, label_txt)
	var sl: HSlider = HSlider.new()
	sl.name = "Slider_%s" % key
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value = init_val
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(sl)

	var pct_lbl: Label = Label.new()
	pct_lbl.text = "%d%%" % int(roundf(init_val * 100.0))
	pct_lbl.custom_minimum_size = Vector2(52.0, 0.0)
	pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CommercialUiTheme.apply_cyber_label_style(pct_lbl, "display", CommercialUiTheme.COL_CYAN_BRIGHT, 12)
	hb.add_child(pct_lbl)
	_pct_lbls[key] = pct_lbl

	sl.value_changed.connect(func(v: float) -> void:
		pct_lbl.text = "%d%%" % int(roundf(v * 100.0))
		cb.call(v)
	)
	return sl


func _update_resolution_enabled() -> void:
	if resolution_opt == null:
		return
	var is_win: bool = (GameSettingsV3.display_mode == "windowed")
	resolution_opt.disabled = not is_win
	if resolution_hint_lbl != null:
		resolution_hint_lbl.text = "窗口化生效" if is_win else "全屏自动适配"


func _refresh_quality_desc() -> void:
	if quality_desc_lbl == null:
		return
	var scale_pct: int = int(roundf(FlipbookVfxPlayer.get_particle_quality_multiplier() * 100.0))
	quality_desc_lbl.text = "当前特效粒子缩放：%d%% · 渲染清晰度：%d%%" % [
		scale_pct, int(roundf(GameSettingsV3.render_clarity_scale * 100.0))
	]


func _find_float_index(val: float, arr: Array[float], fallback: int) -> int:
	var best: int = fallback
	var best_d: float = 9999.0
	for i: int in range(arr.size()):
		var d: float = absf(val - arr[i])
		if d < best_d:
			best_d = d
			best = i
	return best


func sync_from_settings() -> void:
	GameSettingsV3.ensure_loaded()
	GameSettings.ensure_loaded()

	if clarity_opt != null:
		clarity_opt.selected = _find_float_index(GameSettingsV3.render_clarity_scale, GameSettingsV3.CLARITY_SCALES, 1)
	if display_mode_opt != null:
		display_mode_opt.selected = maxi(0, GameSettingsV3.DISPLAY_MODES.find(GameSettingsV3.display_mode))
	if resolution_opt != null:
		resolution_opt.selected = maxi(0, GameSettingsV3.WINDOW_RESOLUTIONS.find(GameSettingsV3.window_resolution))
	_update_resolution_enabled()
	if msaa_opt != null:
		msaa_opt.selected = clampi(GameSettingsV3.msaa_2d, 0, 3)
	if quality_opt != null:
		quality_opt.selected = maxi(0, GameSettingsV3.PARTICLE_QUALITIES.find(GameSettingsV3.particle_quality))
	_refresh_quality_desc()
	if bloom_chk != null:
		bloom_chk.set_pressed_no_signal(GameSettingsV3.bloom_glow)
	if vsync_chk != null:
		vsync_chk.set_pressed_no_signal(GameSettingsV3.vsync)
	if fps_opt != null:
		fps_opt.selected = maxi(0, GameSettingsV3.FPS_CAPS.find(GameSettingsV3.fps_cap))
	_sync_slider(brightness_slider, "brightness", GameSettingsV3.brightness)

	_sync_slider(master_slider, "master", GameSettingsV3.master_vol)
	_sync_slider(bgm_slider, "bgm", GameSettingsV3.bgm_vol)
	_sync_slider(sfx_slider, "sfx", GameSettingsV3.sfx_vol)
	_sync_slider(voice_slider, "voice", GameSettingsV3.voice_vol)
	_sync_slider(ui_slider, "ui", GameSettingsV3.ui_vol)
	if mute_unfocused_chk != null:
		mute_unfocused_chk.set_pressed_no_signal(GameSettingsV3.mute_unfocused)
	if mute_chk != null:
		mute_chk.set_pressed_no_signal(GameSettings.muted)

	if anim_speed_opt != null:
		anim_speed_opt.selected = _find_float_index(GameSettingsV3.battle_anim_speed, GameSettingsV3.BATTLE_ANIM_SPEEDS, 0)
	if grid_mode_opt != null:
		grid_mode_opt.selected = maxi(0, GameSettingsV3.BATTLE_GRID_MODES.find(GameSettingsV3.battle_grid_mode))
	if auto_shift_chk != null:
		auto_shift_chk.set_pressed_no_signal(GameSettingsV3.auto_element_shift)
	_sync_slider(shake_scale_slider, "shake_scale", GameSettingsV3.screen_shake_scale)
	if hitstop_chk != null:
		hitstop_chk.set_pressed_no_signal(GameSettingsV3.hitstop_enabled)
	if speed_opt != null:
		speed_opt.selected = maxi(0, GameSettingsV3.TEXT_SPEEDS.find(GameSettingsV3.text_speed))
	if formula_detail_chk != null:
		formula_detail_chk.set_pressed_no_signal(GameSettingsV3.damage_formula_detail)
	if arrow_chk != null:
		arrow_chk.set_pressed_no_signal(GameSettings.arrow_enabled)
	if shake_chk != null:
		shake_chk.set_pressed_no_signal(GameSettingsV3.screen_shake_scale <= 0.15)
	if flash_chk != null:
		flash_chk.set_pressed_no_signal(GameSettings.reduce_flash)

	_refresh_keybind_labels()
	_refresh_save_and_battle_page()


func _sync_slider(sl: HSlider, key: String, val: float) -> void:
	if sl != null:
		sl.set_value_no_signal(val)
	if _pct_lbls.has(key):
		_pct_lbls[key].text = "%d%%" % int(roundf(val * 100.0))
