class_name TacticalRetreatConfirmModal
extends PanelContainer
## v3.0 In-Battle Tactical Retreat Confirmation Modal.
## Explains the exact Entropic Weakness penalty (-20% Max HP per stack, cap -50%)
## and explicitly guides players to Interstellar Merchant -> Medical & Tactical Supplies
## to buy Negentropy Recovery Potions and cure weakness.

signal retreat_confirmed(payload: Dictionary)
signal cancelled

var _cur_stacks: int = 0
var _next_stacks: int = 1
var _cur_pen_pct: int = 0
var _next_pen_pct: int = 20

var _penalty_lbl: Label = null
var _guide_lbl: Label = null
var _confirm_btn: Button = null
var _cancel_btn: Button = null


func _init() -> void:
	name = "TacticalRetreatConfirmModal"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel", UiTheme.make_box(Color(0.04, 0.015, 0.025, 0.88), Color.TRANSPARENT, 0, 0, 20, 20))
	visible = false
	_build_ui()


func _build_ui() -> void:
	var center: CenterContainer = CenterContainer.new()
	add_child(center)

	var box: PanelContainer = PanelContainer.new()
	box.name = "RetreatDialogBox"
	box.custom_minimum_size = Vector2(580.0, 310.0)
	box.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(Color("#FB7185"), 0.92, 12, 26, 20))
	CommercialUiTheme.attach_cyber_plate(box, Color("#FB7185"), 0.92, 18.0, 22.0, true, true, "", true)
	center.add_child(box)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	box.add_child(vb)

	var tag: Label = Label.new()
	tag.text = "// TACTICAL EMERGENCY EXTRACTION · 紧急脱离协议"
	CommercialUiTheme.apply_cyber_label_style(tag, "telemetry", Color("#FDA4AF"), 10)
	vb.add_child(tag)

	var title: Label = Label.new()
	title.text = "确认紧急撤退脱离当前战斗？"
	CommercialUiTheme.apply_cyber_label_style(title, "display", Color("#FEF08A"), 20)
	vb.add_child(title)

	var warn_card: PanelContainer = PanelContainer.new()
	warn_card.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(Color("#F43F5E"), Color(0.14, 0.03, 0.05, 0.92), 0.92, 8, 14, 10))
	vb.add_child(warn_card)

	var wvb: VBoxContainer = VBoxContainer.new()
	wvb.add_theme_constant_override("separation", 6)
	warn_card.add_child(wvb)

	_penalty_lbl = Label.new()
	_penalty_lbl.name = "RetreatPenaltyLabel"
	_penalty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CommercialUiTheme.apply_cyber_label_style(_penalty_lbl, "header", Color("#FECDD3"), 13)
	wvb.add_child(_penalty_lbl)

	_guide_lbl = Label.new()
	_guide_lbl.name = "RetreatMerchantGuideLabel"
	_guide_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_guide_lbl.text = "撤退后可前往各星球/航站【星际商人 → 医疗与战术补给】消耗星币与资源购买《逆熵活性修复剂》解除虚弱并恢复生命。"
	CommercialUiTheme.apply_cyber_label_style(_guide_lbl, "tactical", Color("#A7F3D0"), 12)
	wvb.add_child(_guide_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	_cancel_btn = Button.new()
	_cancel_btn.name = "RetreatCancelButton"
	_cancel_btn.text = "继续战斗 [Esc]"
	_cancel_btn.custom_minimum_size = Vector2(150.0, 40.0)
	CommercialUiTheme.style_tab_button(_cancel_btn, false, CommercialUiTheme.COL_CYBER_CYAN)
	_cancel_btn.pressed.connect(close_cancel)
	foot.add_child(_cancel_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "RetreatConfirmButton"
	_confirm_btn.text = "确认紧急撤退"
	_confirm_btn.custom_minimum_size = Vector2(170.0, 40.0)
	CommercialUiTheme.style_cta_button(_confirm_btn, Color("#FB7185"), Color("#4C1022"))
	_confirm_btn.pressed.connect(confirm_retreat)
	foot.add_child(_confirm_btn)


func open_modal(current_weakness_stacks: int = 0) -> void:
	_cur_stacks = clampi(current_weakness_stacks, 0, 3)
	_next_stacks = mini(3, _cur_stacks + 1)
	_cur_pen_pct = mini(50, _cur_stacks * 20)
	_next_pen_pct = mini(50, _next_stacks * 20)
	if _penalty_lbl != null:
		_penalty_lbl.text = "【熵蚀虚弱惩罚】当前：%d 层（生命上限 -%d%%） → 撤退后：%d 层（生命上限 -%d%%，单次叠加 -20%%，最高 -50%%），并损失 20%% 当前生命值。" % [
			_cur_stacks, _cur_pen_pct, _next_stacks, _next_pen_pct
		]
	visible = true
	if _cancel_btn != null:
		_cancel_btn.grab_focus()


func confirm_retreat() -> void:
	visible = false
	retreat_confirmed.emit({
		"current_weakness_stacks": _cur_stacks,
		"next_weakness_stacks": _next_stacks,
		"current_penalty_pct": _cur_pen_pct,
		"next_penalty_pct": _next_pen_pct,
	})


func close_cancel() -> void:
	visible = false
	cancelled.emit()
