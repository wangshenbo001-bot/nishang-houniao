class_name ProstheticArmHudWidget
extends Control
## v3.0 0-EP Right-Arm Mechanical Prosthetic Elemental Basic Attack Tactical Module.
## Docks cleanly above the Left Console Wing (zero overlap with FannedHand / UnitInfoPlayer).
## Displays active strike name & element badge from ProstheticArmSystem, 0 EP cost + custom keybind,
## damage/shield/status preview, and pulses golden-cyan Emergency Overdrive (+35%) whenever the
## player has 0 playable cards left in hand.

signal strike_requested
signal widget_hovered(entering: bool)

const AURA_SHADER_PATH: String = "res://assets/shaders/prosthetic_overdrive_aura.gdshader"
const OVERDRIVE_READY_SFX_PATH: String = "res://assets/audio/sfx_v3/prosthetic_overdrive_ready.wav"

static var _aura_shader: Shader = null

var _element: String = "kinetic"
var _strike_name: String = "义体液压重拳"
var _preview_summary: String = "伤 550 · 击退1格"
var _strike_desc: String = ""
var _can_use: bool = true
var _is_overdrive: bool = false
var _uses_remaining: int = 1
var _overdrive_mult_pct: int = 135
var _active_cores: Array[String] = []
var _key_label: String = "F"
var _hovered: bool = false
var _pressed: bool = false
var _anim_t: float = 0.0
var _was_overdrive: bool = false
var _overdrive_sfx_player: AudioStreamPlayer = null

var _aura_rect: ColorRect = null
var _aura_mat: ShaderMaterial = null
var _elem_icon: TextureRect = null
var _title_lbl: Label = null
var _status_lbl: Label = null
var _cost_badge_lbl: Label = null
var _cores_badge_lbl: Label = null
var _overdrive_banner: PanelContainer = null
var _overdrive_lbl: Label = null


func _init() -> void:
	name = "ProstheticArmHudWidget"
	custom_minimum_size = Vector2(226.0, 74.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	_build_ui()
	mouse_entered.connect(func() -> void:
		_hovered = true
		widget_hovered.emit(true)
		queue_redraw()
	)
	mouse_exited.connect(func() -> void:
		_hovered = false
		_pressed = false
		widget_hovered.emit(false)
		queue_redraw()
	)


func _build_ui() -> void:
	# Shader-backed overdrive aura overlay (has ShaderMaterial -> not a bare ColorRect!)
	if _aura_shader == null and ResourceLoader.exists(AURA_SHADER_PATH):
		_aura_shader = ResourceLoader.load(AURA_SHADER_PATH) as Shader
	if _aura_shader != null:
		_aura_rect = ColorRect.new()
		_aura_rect.name = "OverdriveAuraShader"
		_aura_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_aura_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_aura_mat = ShaderMaterial.new()
		_aura_mat.shader = _aura_shader
		_aura_mat.set_shader_parameter("overdrive_amount", 0.0)
		_aura_rect.material = _aura_mat
		add_child(_aura_rect)

	var margin: MarginContainer = MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 3)
	margin.add_child(vb)

	# Row 1: Element badge + Strike Name + [0 EP | F]
	var row1: HBoxContainer = HBoxContainer.new()
	row1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row1.add_theme_constant_override("separation", 6)
	vb.add_child(row1)

	_elem_icon = TextureRect.new()
	_elem_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elem_icon.custom_minimum_size = Vector2(18.0, 18.0)
	_elem_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_elem_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_elem_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_elem_icon.texture = ArtRegistry.get_element_icon("kinetic")
	row1.add_child(_elem_icon)

	_title_lbl = Label.new()
	_title_lbl.name = "ProstheticStrikeName"
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_lbl.text = _strike_name
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.clip_text = true
	CommercialUiTheme.apply_cyber_label_style(_title_lbl, "header", CommercialUiTheme.COL_TEXT_PRIMARY, 12)
	row1.add_child(_title_lbl)

	var cost_pill: PanelContainer = PanelContainer.new()
	cost_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_pill.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(0.03, 0.12, 0.16, 0.94), CommercialUiTheme.COL_CYBER_CYAN, 5, 1))
	row1.add_child(cost_pill)

	_cost_badge_lbl = Label.new()
	_cost_badge_lbl.name = "ProstheticCostKeyBadge"
	_cost_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_badge_lbl.text = "0 EP [F]"
	CommercialUiTheme.apply_cyber_label_style(_cost_badge_lbl, "display", CommercialUiTheme.COL_EMERALD, 9)
	cost_pill.add_child(_cost_badge_lbl)

	# Row 2: Live damage / knockback / shield / status preview + Active Core Count badge
	var row2: HBoxContainer = HBoxContainer.new()
	row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row2.add_theme_constant_override("separation", 4)
	vb.add_child(row2)

	_status_lbl = Label.new()
	_status_lbl.name = "ProstheticPreviewLabel"
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.text = _preview_summary
	_status_lbl.clip_text = true
	CommercialUiTheme.apply_cyber_label_style(_status_lbl, "telemetry", CommercialUiTheme.COL_TEXT_SECONDARY, 10)
	row2.add_child(_status_lbl)

	_cores_badge_lbl = Label.new()
	_cores_badge_lbl.name = "ProstheticCoreCountBadge"
	_cores_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cores_badge_lbl.text = ""
	_cores_badge_lbl.visible = false
	CommercialUiTheme.apply_cyber_label_style(_cores_badge_lbl, "display", CommercialUiTheme.COL_GOLD_BRIGHT, 9)
	row2.add_child(_cores_badge_lbl)

	# Row 3: Compact Emergency Overdrive Banner (visible when 0 playable cards & strike ready!)
	_overdrive_banner = PanelContainer.new()
	_overdrive_banner.name = "ProstheticOverdriveBanner"
	_overdrive_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overdrive_banner.visible = false
	_overdrive_banner.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(0.24, 0.14, 0.02, 0.95), CommercialUiTheme.COL_GOLD_BRIGHT, 6, 1))
	vb.add_child(_overdrive_banner)

	_overdrive_lbl = Label.new()
	_overdrive_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overdrive_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overdrive_lbl.text = "【义体超载就绪 +35% · 按 F 轰击】"
	CommercialUiTheme.apply_cyber_label_style(_overdrive_lbl, "header", CommercialUiTheme.COL_GOLD_BRIGHT, 9)
	_overdrive_banner.add_child(_overdrive_lbl)


func sync_from_engine(engine: BattleEngine, target_idx: int = 0) -> void:
	if engine == null or engine.state == null:
		return
	var spec: Dictionary = engine.get_prosthetic_strike_preview(target_idx)
	_element = str(spec.get("element", engine.state.current_element))
	_strike_name = str(spec.get("name", "义体普攻"))
	_strike_desc = str(spec.get("desc", ""))
	_can_use = bool(spec.get("can_use", false))
	var prev_od: bool = _is_overdrive
	_is_overdrive = bool(spec.get("overdrive", false)) and _can_use
	if _is_overdrive and not prev_od and not _was_overdrive:
		_play_overdrive_ready_sfx()
	_was_overdrive = _is_overdrive
	_uses_remaining = int(spec.get("uses_remaining", 0))
	_overdrive_mult_pct = int(spec.get("overdrive_mult_pct", ProstheticArmSystem.EMERGENCY_OVERDRIVE_MULT_PCT))
	_active_cores = []
	for cv: Variant in (spec.get("active_cores", []) as Array):
		_active_cores.append(str(cv))

	var kc: int = GameSettingsV3.get_keybind("prosthetic_strike")
	_key_label = OS.get_keycode_string(kc) if kc > 0 else "F"
	if _key_label == "":
		_key_label = "F"

	var el_col: Color = UiTheme.element_color(_element)
	if _elem_icon != null:
		_elem_icon.texture = ArtRegistry.get_element_icon(_element)
		_elem_icon.modulate = Color.WHITE if _can_use else Color(0.55, 0.58, 0.64, 0.72)

	var dmg_v: int = int(spec.get("effective_dmg", 450))
	var parts: Array[String] = ["伤 %d" % dmg_v]
	match _element:
		"kinetic":
			parts.append("击退%d格" % int(spec.get("push", 1)))
		"thermal":
			parts.append("点燃%d" % int(spec.get("ignite_val", 200)))
		"gravity":
			parts.append("+盾%d" % int(spec.get("effective_shield", 350)))
		"electromagnetic":
			parts.append("连锁%d +电荷" % int(spec.get("effective_chain_dmg", 250)))
		"pressure":
			parts.append("剥盾%d 穿盾50%%" % int(spec.get("effective_strip_shield", 300)))
		"radiation":
			parts.append("污染%d" % int(spec.get("pollution_dmg", 250)))
		"biochemical":
			parts.append("酸蚀 +血%d" % int(spec.get("effective_heal", 180)))
	if _uses_remaining > 1:
		parts.append("余%d次" % _uses_remaining)
	_preview_summary = " · ".join(parts)

	if _title_lbl != null:
		_title_lbl.text = _strike_name
		var title_col: Color = CommercialUiTheme.COL_GOLD_BRIGHT if _is_overdrive else (el_col.lerp(Color.WHITE, 0.35) if _can_use else Color("#6C7C92"))
		_title_lbl.add_theme_color_override("font_color", title_col)

	if _cost_badge_lbl != null:
		_cost_badge_lbl.text = "0 EP [%s]" % _key_label
		_cost_badge_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_GOLD_BRIGHT if _is_overdrive else (CommercialUiTheme.COL_EMERALD if _can_use else Color("#64748B")))

	if _status_lbl != null:
		if _can_use:
			_status_lbl.text = _preview_summary
			_status_lbl.add_theme_color_override("font_color", Color("#FFF3C4") if _is_overdrive else CommercialUiTheme.COL_TEXT_PRIMARY)
		else:
			_status_lbl.text = "本回合已激发 · 下回合充能"
			_status_lbl.add_theme_color_override("font_color", Color("#76869C"))

	if _cores_badge_lbl != null:
		if _active_cores.is_empty():
			_cores_badge_lbl.visible = false
		else:
			_cores_badge_lbl.visible = true
			_cores_badge_lbl.text = "核心 %d/3" % _active_cores.size()

	if _overdrive_banner != null:
		_overdrive_banner.visible = _is_overdrive
	if _overdrive_lbl != null:
		var bonus_pct: int = maxi(35, _overdrive_mult_pct - 100)
		_overdrive_lbl.text = "【义体超载就绪 +%d%% · 按 %s 轰击】" % [bonus_pct, _key_label]

	if _aura_mat != null:
		_aura_mat.set_shader_parameter("overdrive_amount", 1.0 if _is_overdrive else 0.0)
		_aura_mat.set_shader_parameter("accent_color", CommercialUiTheme.COL_GOLD_BRIGHT)
		_aura_mat.set_shader_parameter("secondary_color", el_col)

	queue_redraw()


func is_overdrive_highlighted() -> bool:
	return _is_overdrive


func is_strike_ready() -> bool:
	return _can_use


func get_strike_name() -> String:
	return _strike_name


func get_tooltip_info() -> Dictionary:
	var header: String = "右臂义体普攻 · %s [0 EP / %s]" % [_strike_name, _key_label]
	var body: String = "%s\n实时预览：%s" % [_strike_desc, _preview_summary]
	if not _active_cores.is_empty():
		var cnames: Array[String] = []
		for cid: String in _active_cores:
			var cdef: Dictionary = ProstheticArmSystem.get_core_def(cid)
			cnames.append("【%s】%s" % [str(cdef.get("name", cid)), str(cdef.get("desc", ""))])
		body += "\n已装配义体核心 (%d/3)：\n%s" % [_active_cores.size(), "\n".join(cnames)]
	if _is_overdrive:
		body += "\n【应急超载已激活】手牌无牌可出时伤害/护盾/回复 +%d%%！" % maxi(35, _overdrive_mult_pct - 100)
	elif not _can_use:
		body += "\n本回合已激发，下回合自动完成充能。"
	return {
		"title": header,
		"body": body,
		"color": CommercialUiTheme.COL_GOLD_BRIGHT if _is_overdrive else UiTheme.element_color(_element),
	}


func get_active_core_count() -> int:
	return _active_cores.size()


func _play_overdrive_ready_sfx() -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var st: AudioStream = null
	if ResourceLoader.exists(OVERDRIVE_READY_SFX_PATH):
		st = ResourceLoader.load(OVERDRIVE_READY_SFX_PATH) as AudioStream
	if st == null:
		return
	if _overdrive_sfx_player == null:
		_overdrive_sfx_player = AudioStreamPlayer.new()
		_overdrive_sfx_player.bus = &"SFX"
		add_child(_overdrive_sfx_player)
	_overdrive_sfx_player.stream = st
	_overdrive_sfx_player.volume_db = -5.0
	_overdrive_sfx_player.play()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _can_use:
					_pressed = true
					queue_redraw()
			else:
				var fire: bool = _pressed and _can_use
				_pressed = false
				queue_redraw()
				if fire:
					strike_requested.emit()
			accept_event()
	elif event.is_action_pressed("ui_accept") and _can_use:
		strike_requested.emit()
		accept_event()


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	if _is_overdrive or _hovered:
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var py: float = 1.5 if _pressed else 0.0
	var r: Rect2 = Rect2(1.0, 1.0 + py, w - 2.0, h - 3.0)
	var el_col: Color = UiTheme.element_color(_element)
	var border_col: Color = CommercialUiTheme.COL_GUNMETAL_BEVEL
	var fill_col: Color = Color(0.030, 0.044, 0.072, 0.88)

	if _is_overdrive:
		var pulse: float = 0.5 + 0.5 * sin(_anim_t * 6.4)
		border_col = CommercialUiTheme.COL_GOLD_BRIGHT.lerp(CommercialUiTheme.COL_CYBER_CYAN, pulse * 0.45)
		fill_col = Color(0.095, 0.072, 0.032, 0.94)
	elif _can_use:
		border_col = el_col.lerp(Color.WHITE, 0.25) if _hovered else el_col.lerp(CommercialUiTheme.COL_CYBER_CYAN, 0.35)
		fill_col = Color(0.042, 0.078, 0.145, 0.94) if _hovered else Color(0.026, 0.052, 0.108, 0.90)

	CommercialUiTheme.draw_cyber_armor_plate(self, r, border_col, fill_col.a, 10.0, 12.0, false, false, "", _anim_t)
	# Left kinetic plasma charge bar
	var strip_col: Color = border_col if (_can_use or _is_overdrive) else Color(0.26, 0.30, 0.38, 0.55)
	draw_rect(Rect2(r.position.x + 2.0, r.position.y + 8.0, 4.0, r.size.y - 16.0), strip_col)
