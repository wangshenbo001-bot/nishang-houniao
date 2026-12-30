class_name SettingsOverlay
extends PanelContainer

signal closed
signal shake_toggled(reduce: bool)
signal flash_toggled(reduce: bool)
signal auto_shift_toggled(enabled: bool)
signal keybinds_changed
signal tactical_retreat_requested
signal return_to_menu_requested

var _sfx: SfxSynth = null
var _world_env: Environment = null
var settings_content: SettingsPanelContent = null
var _close_btn: Button = null
var _box: PanelContainer = null


func _init() -> void:
	name = "SettingsOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel", UiTheme.make_box(Color(0.03, 0.04, 0.07, 0.88), Color.TRANSPARENT, 0, 0, 24, 24))
	visible = false
	z_index = 90
	_build_ui()


func bind_audio(sfx: SfxSynth) -> void:
	_sfx = sfx
	if settings_content != null:
		settings_content.bind_targets(null, _sfx, _world_env)


func bind_world_env(env: Environment) -> void:
	_world_env = env
	if settings_content != null:
		settings_content.bind_targets(null, _sfx, _world_env)


func set_battle_context(in_battle: bool, weakness_stacks: int = 0) -> void:
	if settings_content != null:
		settings_content.set_context(in_battle, null, weakness_stacks)


func sync_accessibility(reduce_shake: bool, reduce_flash: bool) -> void:
	GameSettings.reduce_shake = reduce_shake
	GameSettings.reduce_flash = reduce_flash
	if reduce_shake:
		GameSettingsV3.screen_shake_scale = 0.0
	if settings_content != null:
		settings_content.sync_from_settings()


func sync_from_settings() -> void:
	if settings_content != null:
		settings_content.sync_from_settings()


func open_overlay(in_battle: bool = true, weakness_stacks: int = 0) -> void:
	set_battle_context(in_battle, weakness_stacks)
	sync_from_settings()
	visible = true
	if _close_btn != null:
		_close_btn.grab_focus()


func close_overlay() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var center: CenterContainer = CenterContainer.new()
	add_child(center)

	_box = PanelContainer.new()
	_box.name = "SettingsModalBox"
	_box.custom_minimum_size = Vector2(780.0, 540.0)
	_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CYBER_CYAN, 0.86, 10, 26, 20))
	CommercialUiTheme.attach_cyber_plate(_box, CommercialUiTheme.COL_CYBER_CYAN, 0.86, 18.0, 22.0, true, true, "", true)
	center.add_child(_box)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_box.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 1)
	hdr.add_child(title_vb)

	var tag: Label = Label.new()
	tag.text = "// SYS.CONFIG v3.0 · 逆熵商业终端配置"
	CommercialUiTheme.apply_cyber_label_style(tag, "telemetry", CommercialUiTheme.COL_CYBER_CYAN, 10)
	title_vb.add_child(tag)

	var title: Label = Label.new()
	title.text = "系统设置 · 清晰度 / 音频 / 键位 / 战局"
	CommercialUiTheme.apply_cyber_label_style(title, "display", CommercialUiTheme.COL_GOLD_BRIGHT, 18)
	title_vb.add_child(title)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	_close_btn = Button.new()
	_close_btn.text = "ESC // 完成并返回"
	_close_btn.custom_minimum_size = Vector2(156.0, 34.0)
	_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	CommercialUiTheme.style_cta_button(_close_btn, CommercialUiTheme.COL_ENTROPY_GOLD, Color("#102A3E"))
	_close_btn.pressed.connect(close_overlay)
	hdr.add_child(_close_btn)

	settings_content = SettingsPanelContent.new(false, true, true)
	settings_content.name = "SettingsPanelContent"
	settings_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_content.shake_toggled.connect(func(on: bool) -> void: shake_toggled.emit(on))
	settings_content.flash_toggled.connect(func(on: bool) -> void: flash_toggled.emit(on))
	settings_content.auto_shift_toggled.connect(func(on: bool) -> void: auto_shift_toggled.emit(on))
	settings_content.keybinds_changed.connect(func() -> void: keybinds_changed.emit())
	settings_content.tactical_retreat_requested.connect(func() -> void:
		close_overlay()
		tactical_retreat_requested.emit()
	)
	settings_content.return_to_menu_requested.connect(func() -> void:
		close_overlay()
		return_to_menu_requested.emit()
	)
	vb.add_child(settings_content)
