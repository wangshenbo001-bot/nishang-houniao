class_name CardView
extends PanelContainer

signal card_clicked(instance_id: int)
signal card_drag_started(instance_id: int, global_pos: Vector2)
signal card_hovered(instance_id: int, entering: bool)

var instance_id: int = -1
var is_playable: bool = true

var _accent: Color = UiTheme.COL_UNIVERSAL
var _category: String = "attack"
var _scope: String = "universal"
var _element: String = ""
var _frame_type: String = "attack"
var _is_overcap: bool = false
var _using_v2_frame: bool = false
var _active_sockets: Dictionary = {}
var _rarity: String = "common"
var _anim_t: float = 0.0

var _root_ctrl: Control = null
var _shadow_ctrl: Control = null
var _backing_ctrl: Control = null
var _art_holder: Control = null
var _art_rect: TextureRect = null
var _emblem: Control = null
var _frame_rect: TextureRect = null
var _frame_mat: ShaderMaterial = null
var _overcap_overlay: Control = null
var _cost_lbl: Label = null
var _elem_badge: TextureRect = null
var _name_lbl: Label = null
var _desc_bg: Panel = null
var _desc_holder: Control = null
var _desc_vb: VBoxContainer = null
var _stat_lbl: Label = null
var _desc_lbl: Label = null
var _branch_lbl: Label = null
var _mut_lbl: Label = null
var _status_lbl: Label = null
var _select_border: ReferenceRect = null

var _press_active: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _drag_emitted: bool = false
var _is_hovered: bool = false
var _is_mouse_hovered: bool = false
var _tilt_cur: Vector2 = Vector2.ZERO
var _tilt_target: Vector2 = Vector2.ZERO


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(154.0, 231.0)
	size = Vector2(154.0, 231.0)
	pivot_offset_ratio = Vector2(0.5, 0.88)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_build_ui()


func get_frame_texture() -> Texture2D:
	return _frame_rect.texture if _frame_rect != null else null


func get_art_texture() -> Texture2D:
	return _art_rect.texture if _art_rect != null else null


func is_overcap_card() -> bool:
	return _is_overcap


func _apply_norm_rect(ctrl: Control, r: Rect2) -> void:
	ctrl.anchor_left = r.position.x
	ctrl.anchor_top = r.position.y
	ctrl.anchor_right = r.end.x
	ctrl.anchor_bottom = r.end.y
	ctrl.offset_left = 0.0
	ctrl.offset_top = 0.0
	ctrl.offset_right = 0.0
	ctrl.offset_bottom = 0.0


func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_root_ctrl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_root_ctrl)

	# Dynamic soft drop shadow drifting opposite card tilt (chamfered card silhouette, zero flat ColorRect)
	_shadow_ctrl = Control.new()
	_shadow_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_norm_rect(_shadow_ctrl, Rect2(0.065, 0.065, 0.880, 0.905))
	_shadow_ctrl.draw.connect(func() -> void:
		var r: Rect2 = Rect2(Vector2.ZERO, _shadow_ctrl.size)
		var c: float = 8.0
		var poly: PackedVector2Array = PackedVector2Array([
			Vector2(c, 0.0), Vector2(r.size.x - c, 0.0), Vector2(r.size.x, c),
			Vector2(r.size.x, r.size.y - c), Vector2(r.size.x - c, r.size.y),
			Vector2(c, r.size.y), Vector2(0.0, r.size.y - c), Vector2(0.0, c),
		])
		CommercialUiTheme.safe_draw_polygon(_shadow_ctrl, poly, Color(0.0, 0.0, 0.0, 0.46))
	)
	_root_ctrl.add_child(_shadow_ctrl)

	# Layer 0: Brushed obsidian-titanium chamfered backing behind frame bezel
	_backing_ctrl = Control.new()
	_backing_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_norm_rect(_backing_ctrl, Rect2(0.055, 0.055, 0.890, 0.890))
	_backing_ctrl.draw.connect(func() -> void:
		var r: Rect2 = Rect2(Vector2.ZERO, _backing_ctrl.size)
		var rim: Color = CommercialUiTheme.COL_OVERCAP_GOLD if _is_overcap else _accent
		CommercialUiTheme.draw_chamfered_frame(_backing_ctrl, r, rim, Color("#0A1118"), 7.0, false, false, _anim_t)
	)
	_root_ctrl.add_child(_backing_ctrl)

	# Layer 1: Art cavity clipped behind physical card frame bezel
	_art_holder = Control.new()
	_art_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art_holder.clip_contents = true
	_root_ctrl.add_child(_art_holder)

	_art_rect = TextureRect.new()
	_art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art_holder.add_child(_art_rect)

	_emblem = Control.new()
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_emblem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_emblem.draw.connect(_draw_emblem)
	_art_holder.add_child(_emblem)

	# Layer 2: Physical hand-painted cutout frame + Balatro foil/holo shader
	_frame_rect = TextureRect.new()
	_frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_frame_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var foil_sh: Shader = load("res://src/shaders/card_foil.gdshader") as Shader
	if foil_sh != null:
		_frame_mat = ShaderMaterial.new()
		_frame_mat.shader = foil_sh
		_frame_rect.material = _frame_mat
	_root_ctrl.add_child(_frame_rect)

	# Layer 2b: Commercial v2 ornate Overcap halo (11-14 EP mythic cards) & rarity foil trim
	_overcap_overlay = Control.new()
	_overcap_overlay.name = "OvercapHaloOverlay"
	_overcap_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overcap_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overcap_overlay.draw.connect(_draw_overcap_overlay)
	_root_ctrl.add_child(_overcap_overlay)

	# Layer 3: Crisp dark backing tablet inside frame desc area for unmistakable legibility
	_desc_bg = Panel.new()
	_desc_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dbg_sb: StyleBoxFlat = UiTheme.make_box(Color(0.03, 0.04, 0.07, 0.52), Color.TRANSPARENT, 0, 5, 0, 0)
	_desc_bg.add_theme_stylebox_override("panel", dbg_sb)
	_root_ctrl.add_child(_desc_bg)

	_cost_lbl = _make_label("1", 19, Color("#FFF8EB"))
	_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_lbl.add_theme_color_override("font_outline_color", Color("#04060A"))
	_cost_lbl.add_theme_constant_override("outline_size", 5)
	_root_ctrl.add_child(_cost_lbl)

	# Top-right commercial element affinity badge (mipmapped 22x22)
	_elem_badge = TextureRect.new()
	_elem_badge.name = "ElementBadge"
	_elem_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elem_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_elem_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_elem_badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_elem_badge.anchor_left = 0.78
	_elem_badge.anchor_top = 0.035
	_elem_badge.anchor_right = 0.945
	_elem_badge.anchor_bottom = 0.145
	_elem_badge.visible = false
	_root_ctrl.add_child(_elem_badge)

	_name_lbl = _make_label("", 12, Color("#FFF7E4"))
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_lbl.clip_text = true
	_name_lbl.add_theme_color_override("font_outline_color", Color("#05070B"))
	_name_lbl.add_theme_constant_override("outline_size", 4)
	_root_ctrl.add_child(_name_lbl)

	_desc_holder = Control.new()
	_desc_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desc_holder.clip_contents = true
	_root_ctrl.add_child(_desc_holder)

	_desc_vb = VBoxContainer.new()
	_desc_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desc_vb.add_theme_constant_override("separation", 0)
	_desc_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_desc_vb.offset_left = 7.0
	_desc_vb.offset_right = -7.0
	_desc_vb.offset_top = 2.0
	_desc_vb.offset_bottom = -5.0
	_desc_holder.add_child(_desc_vb)

	_stat_lbl = _make_label("", 9, UiTheme.COL_GOLD)
	_stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stat_lbl.clip_text = true
	_stat_lbl.add_theme_color_override("font_outline_color", Color("#05070A"))
	_stat_lbl.add_theme_constant_override("outline_size", 3)
	_desc_vb.add_child(_stat_lbl)

	_desc_lbl = _make_label("", 9, Color("#F5EFE0"))
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_desc_lbl.clip_text = true
	_desc_lbl.max_lines_visible = -1
	_desc_lbl.add_theme_constant_override("line_spacing", -2)
	_desc_lbl.add_theme_color_override("font_outline_color", Color("#04060A"))
	_desc_lbl.add_theme_constant_override("outline_size", 2)
	_desc_vb.add_child(_desc_lbl)

	_branch_lbl = _make_label("", 8, UiTheme.COL_GOLD)
	_branch_lbl.clip_text = true
	_branch_lbl.add_theme_color_override("font_outline_color", Color("#04060A"))
	_branch_lbl.add_theme_constant_override("outline_size", 2)
	_desc_vb.add_child(_branch_lbl)

	_mut_lbl = _make_label("", 8, Color("#FDE68A"))
	_mut_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mut_lbl.clip_text = true
	_mut_lbl.add_theme_color_override("font_outline_color", Color("#04060A"))
	_mut_lbl.add_theme_constant_override("outline_size", 2)
	_desc_vb.add_child(_mut_lbl)

	_status_lbl = _make_label("", 8, UiTheme.COL_MUTED)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.clip_text = true
	_status_lbl.add_theme_color_override("font_outline_color", Color("#04060A"))
	_status_lbl.add_theme_constant_override("outline_size", 3)
	_desc_vb.add_child(_status_lbl)

	# Layer 4: Selection / discard frame highlight
	_select_border = ReferenceRect.new()
	_select_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_select_border.editor_only = false
	_select_border.border_width = 3.0
	_select_border.visible = false
	_select_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.add_child(_select_border)

	_apply_sockets("attack")

	mouse_entered.connect(func() -> void:
		_is_mouse_hovered = true
		_on_hover_changed(true)
	)
	mouse_exited.connect(func() -> void:
		_is_mouse_hovered = false
		_on_hover_changed(false)
	)
	focus_entered.connect(_on_hover_changed.bind(true))
	focus_exited.connect(_on_hover_changed.bind(false))


func is_mouse_hovered() -> bool:
	return _is_mouse_hovered


func _on_hover_changed(entering: bool) -> void:
	_is_hovered = entering
	if not entering:
		_tilt_target = Vector2.ZERO
	if _frame_mat != null:
		_frame_mat.set_shader_parameter("hover_amount", 1.0 if entering else 0.0)
	card_hovered.emit(instance_id, entering)


func _apply_sockets(frame_type: String, custom_sockets: Dictionary = {}) -> void:
	_frame_type = frame_type
	var sockets: Dictionary = custom_sockets if not custom_sockets.is_empty() else ArtRegistry.get_frame_sockets(frame_type)
	_active_sockets = sockets
	_apply_norm_rect(_art_holder, sockets["cavity"] as Rect2)
	_apply_norm_rect(_cost_lbl, sockets["cost"] as Rect2)
	_apply_norm_rect(_name_lbl, sockets["name"] as Rect2)
	var dr: Rect2 = sockets["desc"] as Rect2
	_apply_norm_rect(_desc_holder, dr)
	_apply_norm_rect(_desc_bg, dr)
	if _desc_vb != null:
		var pad_h: float = 7.0 if _using_v2_frame else 4.0
		var pad_b: float = 3.0 if _using_v2_frame else 2.0
		_desc_vb.offset_left = pad_h
		_desc_vb.offset_right = -pad_h
		_desc_vb.offset_top = 1.0
		_desc_vb.offset_bottom = -pad_b
	if _elem_badge != null:
		if _using_v2_frame:
			var cav: Rect2 = sockets["cavity"] as Rect2
			_apply_norm_rect(_elem_badge, Rect2(cav.end.x - 0.145, cav.position.y + 0.025, 0.130, 0.088))
		else:
			_apply_norm_rect(_elem_badge, Rect2(0.78, 0.035, 0.165, 0.110))


func _make_label(txt: String, font_sz: int, col: Color) -> Label:
	var l: Label = Label.new()
	l.text = txt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", col)
	return l


func render_card(
	ci: CardInstance,
	engine: BattleEngine,
	ui_mode: String,
	is_selected_target: bool,
	is_discard_marked: bool
) -> void:
	instance_id = ci.instance_id
	var st: BattleState = engine.state
	var cdef: Dictionary = st.gd.get_card(ci.card_id)
	_scope = str(cdef.get("scope", "universal"))
	_element = str(cdef.get("element", ""))
	_category = str(cdef.get("category", "special"))
	_rarity = str(cdef.get("rarity", "common"))
	var raw_base_cost: int = int(roundf(float(cdef.get("cost", 0))))
	_is_overcap = (raw_base_cost >= 11 or _rarity == "mythic")
	_accent = CommercialUiTheme.COL_OVERCAP_VIOLET if _is_overcap else UiTheme.element_color(_element if _scope == "element" else _scope)

	var ft: String = ArtRegistry.get_frame_type_for_card(cdef)
	_using_v2_frame = ArtRegistry.has_v2_card_frame(cdef)
	var v2_sockets: Dictionary = ArtRegistry.get_v2_frame_sockets(cdef)
	_apply_sockets(ft, v2_sockets)
	_frame_rect.texture = ArtRegistry.get_v2_card_frame_texture(cdef)
	if _backing_ctrl != null:
		_backing_ctrl.visible = not _using_v2_frame
	if _desc_bg != null:
		var dbg_alpha: float = 0.56 if _using_v2_frame else 0.52
		_desc_bg.add_theme_stylebox_override("panel", UiTheme.make_box(Color(0.03, 0.04, 0.07, dbg_alpha), Color.TRANSPARENT, 0, 5, 0, 0))

	var card_tex: Texture2D = ArtRegistry.get_card_texture(ci.card_id)
	_art_rect.texture = card_tex
	_emblem.visible = (card_tex == null)

	if _elem_badge != null:
		var badge_el: String = _element if _scope == "element" else (st.current_element if _scope == "form" else "")
		var b_tex: Texture2D = ArtRegistry.get_element_icon(badge_el) if badge_el != "" else null
		_elem_badge.texture = b_tex
		_elem_badge.visible = (b_tex != null)

	var is_rare_or_mut: bool = (_is_overcap or _rarity == "rare" or not ci.mutations.is_empty())
	if _frame_mat != null:
		var sheen_col: Color = CommercialUiTheme.COL_OVERCAP_GOLD if _is_overcap else _accent.lerp(UiTheme.COL_GOLD, 0.45)
		_frame_mat.set_shader_parameter("sheen_color", sheen_col)
		_frame_mat.set_shader_parameter("overdrive_amount", 1.0 if (st.in_overdrive or _is_overcap) else 0.0)
		_frame_mat.set_shader_parameter("rarity_holo", 1.0 if _is_overcap else (0.85 if is_rare_or_mut else 0.0))

	var base_cost: int = raw_base_cost
	var eff_cost: int = engine.get_effective_card_cost(ci)
	_cost_lbl.text = str(eff_cost)
	if eff_cost < base_cost:
		_cost_lbl.add_theme_color_override("font_color", UiTheme.COL_TARGET)
	elif st.ep < eff_cost:
		_cost_lbl.add_theme_color_override("font_color", Color("#FCA5A5"))
	elif _is_overcap:
		_cost_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_OVERCAP_GOLD)
	elif st.in_overdrive:
		_cost_lbl.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	else:
		_cost_lbl.add_theme_color_override("font_color", Color("#FFF8EB"))

	_name_lbl.text = str(cdef.get("name", ci.card_id))
	_stat_lbl.text = _extract_stat_strip(cdef)
	_stat_lbl.visible = (_stat_lbl.text != "")
	_stat_lbl.add_theme_color_override("font_color", _accent.lerp(Color.WHITE, 0.18))

	var raw_desc: String = UiTheme.format_card_compact_desc(cdef)
	_desc_lbl.text = raw_desc

	if _scope == "form":
		var by_e: Dictionary = cdef.get("by_element", {}) as Dictionary
		var cur_br: Dictionary = by_e.get(st.current_element, {}) as Dictionary
		_branch_lbl.text = "▶%s:%s" % [UiTheme.element_cn(st.current_element), str(cur_br.get("note", ""))]
		_branch_lbl.add_theme_color_override("font_color", UiTheme.element_color(st.current_element).lerp(Color.WHITE, 0.15))
		_branch_lbl.visible = true
	else:
		_branch_lbl.visible = false

	if not ci.mutations.is_empty():
		var m_names: Array[String] = []
		for mid: String in ci.mutations:
			var mdef: Dictionary = st.gd.get_mutation(mid)
			var mlabel: String = str(mdef.get("name", mid))
			if mid == "charged_retain" and ci.retain_turns > 0:
				mlabel += "+%d%%" % (ci.retain_turns * 40)
			m_names.append("★%s" % mlabel)
		_mut_lbl.text = " ".join(m_names)
		_mut_lbl.visible = true
	else:
		_mut_lbl.visible = false

	# Clean commercial card face: zero noisy "点击/上拖" footer on playable cards!
	is_playable = true
	if ui_mode == "discard":
		_status_lbl.text = "已选弃牌" if is_discard_marked else "点选弃牌"
		_status_lbl.add_theme_color_override("font_color", UiTheme.COL_DANGER if is_discard_marked else UiTheme.COL_MUTED)
		_status_lbl.visible = true
	elif is_selected_target:
		_status_lbl.text = "选择目标格"
		_status_lbl.add_theme_color_override("font_color", UiTheme.COL_TARGET)
		_status_lbl.visible = true
	else:
		var chk_reason: String = _get_disable_reason(ci, cdef, engine, eff_cost)
		if chk_reason != "":
			is_playable = false
			_status_lbl.text = chk_reason
			_status_lbl.add_theme_color_override("font_color", Color("#FCA5A5"))
			_status_lbl.visible = true
		else:
			_status_lbl.visible = false

	if ui_mode == "discard" and is_discard_marked:
		_select_border.border_color = UiTheme.COL_DANGER
		_select_border.border_width = 3.0
		_select_border.visible = true
	elif is_selected_target:
		_select_border.border_color = UiTheme.COL_TARGET
		_select_border.border_width = 3.0
		_select_border.visible = true
	else:
		_select_border.visible = false

	# Dynamically fit description font to the live frame socket so zero cards truncate or overflow
	var crowded_footer: bool = (_branch_lbl.visible and _status_lbl.visible) or (_branch_lbl.visible and _mut_lbl.visible) or (_using_v2_frame and _status_lbl.visible and _stat_lbl.visible)
	_stat_lbl.add_theme_font_size_override("font_size", 8 if crowded_footer else 9)
	_fit_desc_font(ft, crowded_footer, raw_desc)

	modulate = Color(0.68, 0.68, 0.72, 1.0) if (not is_playable and ui_mode != "discard" and not is_selected_target) else Color.WHITE
	if card_tex == null:
		_emblem.queue_redraw()
	if _backing_ctrl != null:
		_backing_ctrl.queue_redraw()
	if _overcap_overlay != null:
		_overcap_overlay.queue_redraw()


func _fit_desc_font(frame_type: String, crowded_footer: bool, raw_desc: String = "") -> void:
	if _desc_lbl == null:
		return
	var base_desc: String = raw_desc if raw_desc != "" else _desc_lbl.text
	var sockets: Dictionary = _active_sockets if not _active_sockets.is_empty() else ArtRegistry.get_frame_sockets(frame_type)
	var dr: Rect2 = sockets["desc"] as Rect2
	var card_sz: Vector2 = size if (size.x > 10.0 and size.y > 10.0) else custom_minimum_size
	var h_inset: float = 14.0 if _using_v2_frame else 8.0
	var v_inset: float = 4.0 if _using_v2_frame else 3.0
	var inner_w: float = maxf(40.0, dr.size.x * card_sz.x - h_inset)
	var wrap_w: float = maxf(40.0, inner_w - 4.0)
	var inner_h: float = maxf(24.0, dr.size.y * card_sz.y - v_inset)
	var font: Font = _desc_lbl.get_theme_font("font")
	if font == null:
		font = UiTheme.get_ui_font()
	var used_h: float = 0.0
	if _stat_lbl != null and _stat_lbl.visible:
		used_h += ceilf(font.get_height(8 if crowded_footer else 9)) + 1.0
	if _branch_lbl != null and _branch_lbl.visible:
		used_h += ceilf(font.get_height(8)) + 1.0
	if _mut_lbl != null and _mut_lbl.visible:
		used_h += ceilf(font.get_height(8)) + 1.0
	if _status_lbl != null and _status_lbl.visible:
		used_h += ceilf(font.get_height(8)) + 1.0
	var avail_h: float = maxf(16.0, inner_h - used_h)
	var chosen_sz: int = 6
	var chosen_ls: int = -3
	var chosen_text: String = UiTheme.wrap_cjk_kinsoku(base_desc, font, 6, wrap_w)
	var is_long_or_mythic: bool = (base_desc.length() > 30 or _is_overcap)
	var candidates: Array[Vector2i] = [Vector2i(9, -2), Vector2i(8, -2), Vector2i(8, -3), Vector2i(7, -2), Vector2i(7, -3), Vector2i(6, -2), Vector2i(6, -3)]
	if is_long_or_mythic and base_desc.length() > 42:
		candidates = [Vector2i(7, -2), Vector2i(7, -3), Vector2i(6, -2), Vector2i(6, -3)]
	elif crowded_footer or is_long_or_mythic:
		candidates = [Vector2i(8, -2), Vector2i(8, -3), Vector2i(7, -2), Vector2i(7, -3), Vector2i(6, -2), Vector2i(6, -3)]
	var flags: int = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_GRAPHEME_BOUND
	for cand: Vector2i in candidates:
		var fsz: int = cand.x
		var ls: int = cand.y
		var wrapped: String = UiTheme.wrap_cjk_kinsoku(base_desc, font, fsz, wrap_w)
		var msz: Vector2 = font.get_multiline_string_size(wrapped, HORIZONTAL_ALIGNMENT_LEFT, inner_w, fsz, -1, flags)
		var line_h: float = font.get_height(fsz)
		var est_lines: int = maxi(wrapped.split("\n").size(), int(roundf(msz.y / maxf(1.0, line_h))))
		var req_h: float = float(est_lines) * ceilf(line_h) + float(maxi(0, est_lines - 1)) * float(ls)
		if req_h <= avail_h - 1.5:
			chosen_sz = fsz
			chosen_ls = ls
			chosen_text = wrapped
			break
	_desc_lbl.text = chosen_text
	_desc_lbl.add_theme_font_size_override("font_size", chosen_sz)
	_desc_lbl.add_theme_constant_override("line_spacing", chosen_ls)
	_desc_lbl.max_lines_visible = -1


func _process(delta: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	if _is_hovered:
		var mp: Vector2 = get_local_mouse_position()
		var nx: float = clampf((mp.x / maxf(1.0, size.x)) * 2.0 - 1.0, -1.0, 1.0)
		var ny: float = clampf((mp.y / maxf(1.0, size.y)) * 2.0 - 1.0, -1.0, 1.0)
		_tilt_target = Vector2(nx, ny)
	else:
		_tilt_target = Vector2.ZERO
	_tilt_cur = _tilt_cur.lerp(_tilt_target, clampf(delta * 14.0, 0.0, 1.0))
	if _frame_mat != null:
		_frame_mat.set_shader_parameter("tilt", _tilt_cur)
	if _shadow_ctrl != null:
		_shadow_ctrl.position = Vector2(-_tilt_cur.x * 7.0 + 4.0, -_tilt_cur.y * 5.0 + 6.0)
	if _root_ctrl != null:
		_root_ctrl.position = Vector2(_tilt_cur.x * 2.5, _tilt_cur.y * 2.0)
	if _is_overcap and _overcap_overlay != null:
		_overcap_overlay.queue_redraw()


func _draw_overcap_overlay() -> void:
	if _overcap_overlay == null:
		return
	var sz: Vector2 = _overcap_overlay.size
	if sz.x < 20.0 or sz.y < 20.0:
		return
	if _is_overcap:
		var pulse: float = 0.68 + 0.32 * sin(_anim_t * 5.2)
		var sockets: Dictionary = _active_sockets if not _active_sockets.is_empty() else ArtRegistry.get_frame_sockets(_frame_type)
		var cost_r: Rect2 = sockets["cost"] as Rect2
		var orb_c: Vector2 = Vector2((cost_r.position.x + cost_r.size.x * 0.5) * sz.x, (cost_r.position.y + cost_r.size.y * 0.5) * sz.y)
		if _using_v2_frame:
			# Subtle pulsing cosmic violet-gold halo around the hand-painted mythic cost orb (zero overlap over painted crown)
			var orb_r: float = minf(cost_r.size.x * sz.x, cost_r.size.y * sz.y) * 0.56
			_overcap_overlay.draw_arc(orb_c, orb_r + 2.0, 0.0, TAU, 32, Color(CommercialUiTheme.COL_OVERCAP_VIOLET.r, CommercialUiTheme.COL_OVERCAP_VIOLET.g, CommercialUiTheme.COL_OVERCAP_VIOLET.b, 0.52 * pulse), 2.2, true)
			_overcap_overlay.draw_arc(orb_c, orb_r, 0.0, TAU, 32, Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, 0.72 * pulse), 1.4, true)
		else:
			CommercialUiTheme.draw_cost_orb(_overcap_overlay, orb_c, minf(sz.x, sz.y) * 0.105, true, is_playable, false, _anim_t)
			# Golden-violet Overcap outer rim glow & top crest badge
			var border_r: Rect2 = Rect2(4.0, 4.0, sz.x - 8.0, sz.y - 8.0)
			_overcap_overlay.draw_rect(border_r, Color(CommercialUiTheme.COL_OVERCAP_VIOLET.r, CommercialUiTheme.COL_OVERCAP_VIOLET.g, CommercialUiTheme.COL_OVERCAP_VIOLET.b, 0.55 * pulse), false, 2.4)
			_overcap_overlay.draw_rect(border_r.grow(-2.5), Color(CommercialUiTheme.COL_OVERCAP_GOLD.r, CommercialUiTheme.COL_OVERCAP_GOLD.g, CommercialUiTheme.COL_OVERCAP_GOLD.b, 0.72 * pulse), false, 1.4)
			var badge_w: float = 46.0
			var badge_r: Rect2 = Rect2(sz.x * 0.5 - badge_w * 0.5, 5.0, badge_w, 14.0)
			_overcap_overlay.draw_rect(badge_r, Color(0.18, 0.05, 0.32, 0.94))
			_overcap_overlay.draw_rect(badge_r, CommercialUiTheme.COL_OVERCAP_GOLD, false, 1.2)
			var font: Font = UiTheme.get_ui_font_bold()
			if font != null:
				_overcap_overlay.draw_string(font, Vector2(badge_r.position.x, badge_r.position.y + 11.0), "超限", HORIZONTAL_ALIGNMENT_CENTER, badge_w, 9, CommercialUiTheme.COL_OVERCAP_GOLD)
	elif _rarity == "rare" and not _using_v2_frame:
		var rr: Rect2 = Rect2(6.0, 6.0, sz.x - 12.0, sz.y - 12.0)
		_overcap_overlay.draw_rect(rr, Color(CommercialUiTheme.COL_GOLD_CORE.r, CommercialUiTheme.COL_GOLD_CORE.g, CommercialUiTheme.COL_GOLD_CORE.b, 0.28), false, 1.2)


func _extract_stat_strip(cdef: Dictionary) -> String:
	var parts: Array[String] = []
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var od: Dictionary = op_raw as Dictionary
		var op_n: String = str(od.get("op", ""))
		if op_n == "damage":
			var hits: int = int(roundf(float(od.get("hits", 1))))
			var v: int = int(roundf(float(od.get("value", 0))))
			parts.append("伤%d×%d" % [v, hits] if hits > 1 else "伤%d" % v)
		elif op_n == "shield":
			parts.append("盾%d" % int(roundf(float(od.get("value", 0)))))
		elif op_n == "push":
			parts.append("推%d" % int(roundf(float(od.get("value", 1)))))
		elif op_n == "pull":
			parts.append("拉%d" % int(roundf(float(od.get("value", 1)))))
		elif op_n == "pull_to_center":
			parts.append("聚%d" % int(roundf(float(od.get("steps", 1)))))
		elif op_n == "move_self":
			var d: int = int(roundf(float(od.get("delta", 0))))
			parts.append("%s%d" % ["退" if d < 0 else "进", absi(d)])
		elif op_n == "move_to_tile":
			parts.append("移≤%d" % int(roundf(float(od.get("max_steps", 2)))))
		elif op_n == "draw":
			parts.append("抽%d" % int(roundf(float(od.get("value", 1)))))
		elif op_n == "add_overload":
			parts.append("过+%d%%" % int(roundf(float(od.get("value", 0)) / 100.0)))
		elif op_n == "heal":
			parts.append("回+%d" % int(roundf(float(od.get("value", 0)))))
	if bool(cdef.get("exhaust", false)):
		parts.append("消耗")
	if parts.is_empty():
		return UiTheme.category_cn(_category)
	return " · ".join(parts.slice(0, 3))


func _draw_emblem() -> void:
	var sz: Vector2 = _emblem.size
	var c: Vector2 = sz * 0.5
	var col: Color = _accent
	_emblem.draw_rect(Rect2(Vector2.ZERO, sz), Color("#10141C"))
	_emblem.draw_circle(c, 22.0, Color(col.r, col.g, col.b, 0.16))
	_emblem.draw_arc(c, 16.0, 0.0, TAU, 16, col, 2.0, true)


func _get_disable_reason(ci: CardInstance, cdef: Dictionary, engine: BattleEngine, eff_cost: int) -> String:
	var st: BattleState = engine.state
	var scope: String = str(cdef.get("scope", "universal"))
	var elem: String = str(cdef.get("element", ""))
	if scope == "element" and elem != st.current_element:
		return "需%s" % UiTheme.element_cn(elem)
	if st.ep < eff_cost:
		return "EP不足"
	if bool(cdef.get("needs_target", false)):
		var tgt_kind: String = _infer_target_kind(cdef)
		if tgt_kind == "enemy":
			var any_ok: bool = false
			for e: Dictionary in st.get_alive_enemies():
				if bool(engine.can_play_card(ci.instance_id, { "enemy_uid": int(e.get("uid", -1)) }).get("ok", false)):
					any_ok = true
					break
			if not any_ok:
				return "超射程"
		elif tgt_kind == "empty_tile":
			var any_empty: bool = false
			for t: int in range(st.grid_size):
				if st.get_entity_at_tile(t).is_empty():
					any_empty = true
					break
			if not any_empty:
				return "无空格"
		elif tgt_kind == "move_tile":
			var anchor_st: Dictionary = st.player_statuses.get("anchor_self", {}) as Dictionary
			if int(anchor_st.get("turns", 0)) > 0:
				return "禁位移"
			var any_move: bool = false
			for t2: int in range(st.grid_size):
				if bool(engine.can_play_card(ci.instance_id, { "tile": t2 }).get("ok", false)):
					any_move = true
					break
			if not any_move:
				return "无空位"
	return ""


func _infer_target_kind(cdef: Dictionary) -> String:
	for op_raw: Variant in (cdef.get("ops", []) as Array):
		var od: Dictionary = op_raw as Dictionary
		var op_n: String = str(od.get("op", ""))
		if op_n == "move_to_tile":
			return "move_tile"
		if op_n == "spawn_obstacle":
			return "empty_tile"
		if op_n == "place_tile" and str(od.get("target", "")) == "tile":
			return "tile"
		if op_n == "pull_to_center" and str(od.get("center", "target_tile")) == "target_tile":
			return "tile"
		if str(od.get("target", "")) == "enemy":
			return "enemy"
	return "enemy"


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press_active = true
				_press_pos = mb.global_position
				_drag_emitted = false
			else:
				if _press_active and not _drag_emitted:
					card_clicked.emit(instance_id)
				_press_active = false
				_drag_emitted = false
			accept_event()
	elif event is InputEventMouseMotion:
		if _press_active and not _drag_emitted:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			if mm.global_position.distance_to(_press_pos) >= 12.0:
				_drag_emitted = true
				card_drag_started.emit(instance_id, mm.global_position)
				accept_event()
	elif event.is_action_pressed("ui_accept"):
		card_clicked.emit(instance_id)
		accept_event()
