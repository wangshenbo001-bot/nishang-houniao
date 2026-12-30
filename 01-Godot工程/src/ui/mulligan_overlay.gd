class_name MulliganOverlay
extends PanelContainer
## v3.0 Turn-1 Optional Pre-Combat Mulligan Card Selector Overlay.
## Allows swapping up to 3 unwanted opening hand cards once on Turn 1 before playing any card.
## Completely non-blocking (players who like their opening hand can play immediately without opening it).

signal mulligan_confirmed(instance_ids: Array[int])
signal cancelled

const MAX_SELECT: int = 3

var _selected_ids: Array[int] = []
var _card_btns: Dictionary[int, Button] = {}
var _cards_hb: HBoxContainer = null
var _counter_lbl: Label = null
var _confirm_btn: Button = null
var _cancel_btn: Button = null


func _init() -> void:
	name = "MulliganOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel", UiTheme.make_box(Color(0.02, 0.03, 0.06, 0.84), Color.TRANSPARENT, 0, 0, 20, 20))
	visible = false
	_build_ui()


func _build_ui() -> void:
	var center: CenterContainer = CenterContainer.new()
	add_child(center)

	var box: PanelContainer = PanelContainer.new()
	box.name = "MulliganDialogBox"
	box.custom_minimum_size = Vector2(860.0, 380.0)
	box.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CYBER_CYAN, 0.90, 12, 24, 18))
	CommercialUiTheme.attach_cyber_plate(box, CommercialUiTheme.COL_CYBER_CYAN, 0.90, 18.0, 22.0, true, true, "", true)
	center.add_child(box)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	box.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var tag: Label = Label.new()
	tag.text = "// TURN 1 · TACTICAL OPENING MULLIGAN"
	CommercialUiTheme.apply_cyber_label_style(tag, "telemetry", CommercialUiTheme.COL_CYBER_CYAN, 10)
	title_vb.add_child(tag)

	var title: Label = Label.new()
	title.text = "起手战术调度 · 选择最多 3 张重抽"
	CommercialUiTheme.apply_cyber_label_style(title, "display", CommercialUiTheme.COL_GOLD_BRIGHT, 19)
	title_vb.add_child(title)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	_counter_lbl = Label.new()
	_counter_lbl.name = "MulliganCounterLabel"
	_counter_lbl.text = "已选 0 / 3 张"
	CommercialUiTheme.apply_cyber_label_style(_counter_lbl, "display", CommercialUiTheme.COL_CYAN_BRIGHT, 14)
	hdr.add_child(_counter_lbl)

	var hint_lbl: Label = Label.new()
	hint_lbl.text = "点击任意起手牌标记替换（最多 3 张），换出的牌将洗回抽牌堆并立即补抽等量新牌。"
	CommercialUiTheme.apply_cyber_label_style(hint_lbl, "tactical", CommercialUiTheme.COL_TEXT_SECONDARY, 12)
	vb.add_child(hint_lbl)

	_cards_hb = HBoxContainer.new()
	_cards_hb.name = "MulliganCardRow"
	_cards_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_hb.add_theme_constant_override("separation", 10)
	_cards_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_cards_hb)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 16)
	vb.add_child(foot)

	_cancel_btn = Button.new()
	_cancel_btn.name = "MulliganCancelButton"
	_cancel_btn.text = "保持当前手牌 [Esc]"
	_cancel_btn.custom_minimum_size = Vector2(180.0, 40.0)
	CommercialUiTheme.style_tab_button(_cancel_btn, false, CommercialUiTheme.COL_CYBER_CYAN)
	_cancel_btn.pressed.connect(close_cancel)
	foot.add_child(_cancel_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "MulliganConfirmButton"
	_confirm_btn.text = "确认换牌 (0 张)"
	_confirm_btn.custom_minimum_size = Vector2(200.0, 40.0)
	CommercialUiTheme.style_cta_button(_confirm_btn, CommercialUiTheme.COL_ENTROPY_GOLD, Color("#11473E"))
	_confirm_btn.pressed.connect(confirm_selection)
	foot.add_child(_confirm_btn)


func open_for_engine(engine: BattleEngine) -> void:
	if engine == null or engine.state == null:
		return
	_selected_ids.clear()
	_card_btns.clear()
	for ch: Node in _cards_hb.get_children():
		_cards_hb.remove_child(ch)
		ch.queue_free()

	for ci: CardInstance in engine.state.hand:
		var cdef: Dictionary = engine.state.gd.get_card(ci.card_id)
		var btn: Button = _build_card_tile(ci, cdef, engine)
		_cards_hb.add_child(btn)
		_card_btns[ci.instance_id] = btn

	_refresh_selection_visuals()
	visible = true
	if _confirm_btn != null:
		_confirm_btn.grab_focus()


func _build_card_tile(ci: CardInstance, cdef: Dictionary, engine: BattleEngine) -> Button:
	var elem: String = str(cdef.get("element", "universal"))
	var col: Color = UiTheme.element_color(elem)
	var cost: int = engine.get_effective_card_cost(ci)

	var btn: Button = Button.new()
	btn.name = "MulliganCard_%d" % ci.instance_id
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(142.0, 206.0)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cid_cap: int = ci.instance_id
	btn.pressed.connect(func() -> void: toggle_card(cid_cap))

	var margin: MarginContainer = MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	btn.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 5)
	margin.add_child(vb)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(top_hb)

	var cost_lbl: Label = Label.new()
	cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_lbl.text = "%d EP" % cost
	CommercialUiTheme.apply_cyber_label_style(cost_lbl, "display", CommercialUiTheme.COL_GOLD_BRIGHT, 11)
	top_hb.add_child(cost_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(sp)

	var tag_lbl: Label = Label.new()
	tag_lbl.name = "SwapTag"
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_lbl.text = UiTheme.element_cn(elem)
	CommercialUiTheme.apply_cyber_label_style(tag_lbl, "tactical", col.lerp(Color.WHITE, 0.25), 10)
	top_hb.add_child(tag_lbl)

	var art_rect: TextureRect = TextureRect.new()
	art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_rect.custom_minimum_size = Vector2(124.0, 72.0)
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art_rect.texture = ArtRegistry.get_card_texture(ci.card_id)
	vb.add_child(art_rect)

	var nm_lbl: Label = Label.new()
	nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nm_lbl.text = str(cdef.get("name", ci.card_id))
	nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl.clip_text = true
	CommercialUiTheme.apply_cyber_label_style(nm_lbl, "header", Color("#FFFFFF"), 12)
	vb.add_child(nm_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_lbl.text = str(cdef.get("desc", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_lbl.clip_text = true
	CommercialUiTheme.apply_cyber_label_style(desc_lbl, "tactical", CommercialUiTheme.COL_TEXT_SECONDARY, 10)
	vb.add_child(desc_lbl)

	return btn


func toggle_card(instance_id: int) -> bool:
	if not _card_btns.has(instance_id):
		return false
	if _selected_ids.has(instance_id):
		_selected_ids.erase(instance_id)
	else:
		if _selected_ids.size() >= MAX_SELECT:
			_refresh_selection_visuals()
			return false
		_selected_ids.append(instance_id)
	_refresh_selection_visuals()
	return true


func get_selected_ids() -> Array[int]:
	return _selected_ids.duplicate()


func _refresh_selection_visuals() -> void:
	for cid: int in _card_btns.keys():
		var btn: Button = _card_btns[cid]
		var sel: bool = _selected_ids.has(cid)
		btn.set_pressed_no_signal(sel)
		var border_c: Color = CommercialUiTheme.COL_GOLD_BRIGHT if sel else CommercialUiTheme.COL_CYAN_DIM
		var bg_c: Color = Color(0.14, 0.11, 0.04, 0.96) if sel else Color(0.032, 0.060, 0.125, 0.92)
		var sb: StyleBoxFlat = UiTheme.make_box(bg_c, border_c, 2 if sel else 1, 8, 2, 2)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", UiTheme.make_box(bg_c.lightened(0.08), CommercialUiTheme.COL_GOLD_BRIGHT if sel else CommercialUiTheme.COL_CYBER_CYAN, 2, 8, 2, 2))
		btn.add_theme_stylebox_override("pressed", sb)
		var tag_l: Label = btn.find_child("SwapTag", true, false) as Label
		if tag_l != null:
			if sel:
				tag_l.text = "● 待换"
				tag_l.add_theme_color_override("font_color", CommercialUiTheme.COL_GOLD_BRIGHT)
			else:
				tag_l.text = "保留"
				tag_l.add_theme_color_override("font_color", CommercialUiTheme.COL_TEXT_SECONDARY)

	if _counter_lbl != null:
		_counter_lbl.text = "已选 %d / %d 张" % [_selected_ids.size(), MAX_SELECT]
	if _confirm_btn != null:
		_confirm_btn.text = "确认换牌 (%d 张)" % _selected_ids.size()
		_confirm_btn.disabled = _selected_ids.is_empty()


func confirm_selection() -> void:
	if _selected_ids.is_empty():
		return
	var chosen: Array[int] = _selected_ids.duplicate()
	visible = false
	mulligan_confirmed.emit(chosen)


func close_cancel() -> void:
	visible = false
	cancelled.emit()
