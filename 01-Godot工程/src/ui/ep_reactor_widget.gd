class_name EpReactorWidget
extends Control

var _ep: int = 4
var _ep_max: int = 4
var _stored_ep: int = 0
var _overcap_max: int = 18
var _fill_display: float = 1.0
var _target_fill: float = 1.0
var _element: String = "thermal"
var _in_overdrive: bool = false
var _capacitor: int = 0
var _pulse: float = 0.0
var _anim_t: float = 0.0

var _plasma_rect: ColorRect = null
var _plasma_mat: ShaderMaterial = null
var _bezel_rect: TextureRect = null
var _val_lbl: Label = null
var _sub_icon: TextureRect = null
var _sub_lbl: Label = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(96.0, 96.0)
	size = Vector2(96.0, 96.0)
	_build()


func _build() -> void:
	# Circular swirling HDR plasma core centered inside the brass bezel opening
	_plasma_rect = ColorRect.new()
	_plasma_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plasma_rect.anchor_left = 0.16
	_plasma_rect.anchor_top = 0.16
	_plasma_rect.anchor_right = 0.84
	_plasma_rect.anchor_bottom = 0.84
	var sh: Shader = load("res://src/shaders/ep_reactor.gdshader") as Shader
	if sh != null:
		_plasma_mat = ShaderMaterial.new()
		_plasma_mat.shader = sh
		_plasma_rect.material = _plasma_mat
	add_child(_plasma_rect)

	# Forged-iron & riveted brass reactor bezel overlay
	_bezel_rect = TextureRect.new()
	_bezel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bezel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bezel_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bezel_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bezel_rect)

	# Crisp numeric core readout
	var vb: VBoxContainer = VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", -2)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(vb)

	_val_lbl = Label.new()
	_val_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_val_lbl.text = "4/4"
	_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_val_lbl.add_theme_font_size_override("font_size", 22)
	_val_lbl.add_theme_color_override("font_color", Color("#FFF8EB"))
	_val_lbl.add_theme_color_override("font_outline_color", Color("#05070A"))
	_val_lbl.add_theme_constant_override("outline_size", 5)
	vb.add_child(_val_lbl)

	var sub_hb: HBoxContainer = HBoxContainer.new()
	sub_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	sub_hb.add_theme_constant_override("separation", 2)
	vb.add_child(sub_hb)

	_sub_icon = TextureRect.new()
	_sub_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_icon.custom_minimum_size = Vector2(14.0, 14.0)
	_sub_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sub_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sub_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sub_icon.texture = ArtRegistry.get_icon_texture("stat_ep")
	sub_hb.add_child(_sub_icon)

	_sub_lbl = Label.new()
	_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_lbl.text = "EP"
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_size_override("font_size", 9)
	_sub_lbl.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	_sub_lbl.add_theme_color_override("font_outline_color", Color("#05070A"))
	_sub_lbl.add_theme_constant_override("outline_size", 3)
	sub_hb.add_child(_sub_lbl)


func _ready() -> void:
	refresh_bezel()


func refresh_bezel() -> void:
	if _bezel_rect != null:
		var tex: Texture2D = ArtRegistry.get_hud_texture("hud_ep_reactor")
		_bezel_rect.texture = tex
	if _sub_icon != null:
		_sub_icon.texture = ArtRegistry.get_icon_texture("stat_ep")


func update_state(
	ep: int,
	ep_max: int,
	element: String,
	in_overdrive: bool,
	capacitor_ep: int,
	capacitor_turns: int,
	stored_ep: int = 0,
	overcap_max: int = 18
) -> void:
	var changed_down: bool = (ep < _ep)
	_ep = ep
	_ep_max = maxi(1, ep_max)
	_stored_ep = maxi(0, stored_ep)
	_overcap_max = maxi(_ep_max, overcap_max)
	_element = element
	_in_overdrive = in_overdrive
	_capacitor = capacitor_ep if capacitor_turns > 0 else 0
	_target_fill = clampf(float(_ep) / float(_ep_max), 0.0, 1.0)
	if changed_down:
		_pulse = 1.0
	var is_overcapped: bool = (_ep > _ep_max)
	if _val_lbl != null:
		_val_lbl.text = "%d/%d" % [_ep, _ep_max]
		if is_overcapped:
			_val_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_OVERCAP_GOLD)
		elif _in_overdrive:
			_val_lbl.add_theme_color_override("font_color", Color("#FFE8D6"))
		elif _ep > 0:
			_val_lbl.add_theme_color_override("font_color", Color("#FFF8EB"))
		else:
			_val_lbl.add_theme_color_override("font_color", Color("#9CA3AF"))
	if _sub_lbl != null:
		var total_bank: int = _stored_ep + _capacitor
		if is_overcapped:
			_sub_lbl.text = "超限+%d" % (_ep - _ep_max)
			_sub_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_OVERCAP_GOLD)
		elif total_bank > 0:
			_sub_lbl.text = "蓄+%d" % total_bank
			_sub_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_OVERCAP_VIOLET.lightened(0.22))
		else:
			_sub_lbl.text = "EP"
			_sub_lbl.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	if _plasma_mat != null:
		var col: Color = CommercialUiTheme.COL_OVERCAP_VIOLET if is_overcapped else UiTheme.element_color(_element)
		_plasma_mat.set_shader_parameter("core_color", col)
		_plasma_mat.set_shader_parameter("overdrive", 1.0 if (_in_overdrive or is_overcapped) else 0.0)
		_plasma_mat.set_shader_parameter("capacitor", 1.0 if (_capacitor > 0 or _stored_ep > 0) else 0.0)
		if DisplayServer.get_name() == "headless":
			_fill_display = _target_fill
			_plasma_mat.set_shader_parameter("fill_ratio", _fill_display)
	queue_redraw()


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	_fill_display = lerpf(_fill_display, _target_fill, clampf(delta * 9.0, 0.0, 1.0))
	if _plasma_mat != null:
		_plasma_mat.set_shader_parameter("fill_ratio", _fill_display)
	if _pulse > 0.0:
		_pulse = maxf(0.0, _pulse - delta * 3.5)
	queue_redraw()


func _draw() -> void:
	# Dual-Ring Overcap Entropy Reactor: inner base EP ring + outer radiant violet-gold Overcap/Reserve ring
	var c: Vector2 = size * 0.5
	var is_overcapped: bool = (_ep > _ep_max)
	var total_bank: int = _stored_ep + _capacitor
	var glow_col: Color = CommercialUiTheme.COL_OVERCAP_VIOLET if is_overcapped else (UiTheme.COL_OVERDRIVE if _in_overdrive else UiTheme.element_color(_element))
	var a: float = (0.34 if (_ep > 0 or total_bank > 0) else 0.06) + _pulse * 0.25
	draw_circle(c, size.x * 0.49, Color(glow_col.r, glow_col.g, glow_col.b, a * 0.36))
	draw_circle(c, size.x * 0.40, Color(0.02, 0.05, 0.08, 0.62))

	# Outer Overcap Capacitor Segmented Ring (shows 6 overcap/reserve slots up to overcap_max)
	var extra_slots: int = clampi(_overcap_max - _ep_max, 1, 6)
	var filled_extra: int = clampi(maxi(0, _ep - _ep_max) + total_bank, 0, extra_slots)
	var outer_r: float = size.x * 0.46
	var seg_span: float = TAU / float(extra_slots)
	var gap: float = 0.14
	for si: int in range(extra_slots):
		var a0: float = -PI * 0.5 + float(si) * seg_span + gap * 0.5
		var a1: float = -PI * 0.5 + float(si + 1) * seg_span - gap * 0.5
		var lit: bool = (si < filled_extra)
		var seg_col: Color = CommercialUiTheme.COL_OVERCAP_GOLD if (lit and is_overcapped) else (CommercialUiTheme.COL_OVERCAP_VIOLET if lit else Color(0.28, 0.34, 0.42, 0.35))
		draw_arc(c, outer_r, a0, a1, 10, seg_col, 3.2 if lit else 1.8, true)

	if _bezel_rect != null and _bezel_rect.texture == null:
		draw_arc(c, size.x * 0.38, 0.0, TAU, 36, UiTheme.COL_GOLD, 4.5, true)
		draw_arc(c, size.x * 0.34, 0.0, TAU, 32, Color("#1A2633"), 2.5, true)
