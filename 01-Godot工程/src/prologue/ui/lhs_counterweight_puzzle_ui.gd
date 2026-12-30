class_name LhsCounterweightPuzzleUI
extends Control

## 第七章 LHS 1140 b《高重》· 旧矿站配重升降控制台（三组配重静平衡）
## 三组铸铁配重（主缆配重 A / 副缆阻尼 B / 底锚拉索 C）各 4 档块数；实时显示主缆静载、偏矩与刹车阻尼三项耦合读数。
## 严禁在 UI 泄露字面答案序列：初始失衡态、全 1 档与「静载凑对」伪解均触发钢缆超载晃动失败；唯一物理静平衡解令三表同时进绿区。

signal puzzle_solved(result: Dictionary)
signal closed
signal weight_moved_sfx
signal cable_strain_sfx
signal balance_locked_sfx

const START_WEIGHTS: Dictionary = { "A": 1, "B": 4, "C": 1 }
const WEIGHT_ORDER: Array[String] = ["A", "B", "C"]
const BLOCK_LABELS: Array[String] = ["1 块", "2 块", "3 块", "4 块"]
const WEIGHT_TITLES: Dictionary = {
	"A": "主缆配重 (A)",
	"B": "副缆阻尼 (B)",
	"C": "底锚拉索 (C)",
}
const COL_ACCENT: Color = Color("#A98BFF")
const COL_WARN: Color = Color("#FF8A72")
const COL_IDLE: Color = Color("#C9B8F5")

var _state: PrologueStateManager = null
var _weights: Dictionary = { "A": 1, "B": 4, "C": 1 }
var _error_count: int = 0
var _shake: float = 0.0

var _cable_canvas: _CounterweightCanvas = null
var _metric_pills: Array[Label] = []
var _weight_btns: Dictionary = {}
var _weight_state_lbls: Dictionary[String, Label] = {}
var _status_lbl: Label = null
var _flash_rect: ColorRect = null
var _confirm_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.020, 0.018, 0.032, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(860.0, 600.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.050, 0.044, 0.074, 0.98), COL_ACCENT, 2, 10, 26, 20)
	)
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 11)
	panel.add_child(vb)

	# Header
	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title: Label = Label.new()
	title.text = "旧矿站配重升降台 · 三组配重静平衡"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#D9CCFF"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调节 A / B / C 三组铸铁配重块数，令主缆静载、偏矩与刹车阻尼三项读数同时进入绿区"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#D6CCEB"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical coupling diagnostic banner (zero literal solution spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.036, 0.032, 0.056, 0.94), Color("#7C66C4"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "力学原理：1.87g 下主缆按三倍力臂、副缆两倍、底锚一倍计静载；副缆每加一块都会反向拉偏主缆偏矩，底锚与副缆共同承担刹车阻尼。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#E6DDFF"))
	clue_box.add_child(clue_lbl)

	# Live cable canvas + 3 coupled physical readouts
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.030, 0.026, 0.046, 0.96), Color("#5E4E92"), 1, 8, 14, 10)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_cable_canvas = _CounterweightCanvas.new()
	_cable_canvas.custom_minimum_size = Vector2(780.0, 124.0)
	vvb.add_child(_cable_canvas)

	var metrics_hb: HBoxContainer = HBoxContainer.new()
	metrics_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	metrics_hb.add_theme_constant_override("separation", 18)
	vvb.add_child(metrics_hb)

	_metric_pills.clear()
	for _i: int in range(3):
		var m_card: PanelContainer = PanelContainer.new()
		m_card.custom_minimum_size = Vector2(240.0, 40.0)
		m_card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.044, 0.038, 0.068, 0.96), Color("#6E5CA8"), 1, 6, 10, 6)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 13)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Three counterweight rows (1..4 blocks)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_weight_btns.clear()
	_weight_state_lbls.clear()
	for wid: String in WEIGHT_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.054, 0.048, 0.080, 0.94), Color("#6A58A6"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var wtitle: Label = Label.new()
		wtitle.text = str(WEIGHT_TITLES[wid])
		wtitle.custom_minimum_size = Vector2(158.0, 0.0)
		wtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		wtitle.add_theme_font_size_override("font_size", 15)
		wtitle.add_theme_color_override("font_color", Color("#E4DAFF"))
		rhb.add_child(wtitle)

		var btn_arr: Array[Button] = []
		for blk: int in range(1, 5):
			var b: Button = Button.new()
			b.text = BLOCK_LABELS[blk - 1]
			b.custom_minimum_size = Vector2(104.0, 36.0)
			var wid_cap: String = wid
			var blk_cap: int = blk
			b.pressed.connect(func() -> void: set_weight(wid_cap, blk_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_weight_btns[wid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(110.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_weight_state_lbls[wid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "主缆配重失衡，升降闸待放。调整三组配重后点击「放闸下降」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetWeightsButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(116.0, 40.0)
	reset_btn.pressed.connect(reset_weights)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmCounterweightButton"
	_confirm_btn.text = "放闸下降"
	_confirm_btn.custom_minimum_size = Vector2(160.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_balance)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(1.0, 0.45, 0.36, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch7_counterweight_solved"):
		_weights = _find_balanced_state()
		_status_lbl.text = "三组配重已锁定静平衡，电梯保持接通核心层。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_weights = START_WEIGHTS.duplicate(true)
		_status_lbl.text = "主缆配重失衡，升降闸待放。调整三组配重后点击「放闸下降」。"
		_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从物理解算器反查当前静平衡状态（UI 不硬编码任何答案序列）
func _find_balanced_state() -> Dictionary:
	for a: int in range(1, 5):
		for b: int in range(1, 5):
			for c: int in range(1, 5):
				if bool(PrologueStateManager.compute_lhs_counterweight_metrics(a, b, c).get("balanced", false)):
					return { "A": a, "B": b, "C": c }
	return START_WEIGHTS.duplicate(true)


func set_weight(wid: String, blocks: int) -> void:
	if not WEIGHT_ORDER.has(wid):
		return
	var clamped: int = clampi(blocks, 1, 4)
	if int(_weights.get(wid, 1)) != clamped:
		_weights[wid] = clamped
		weight_moved_sfx.emit()
	_refresh_visuals()


func reset_weights() -> void:
	_weights = START_WEIGHTS.duplicate(true)
	_status_lbl.text = "已把三组配重复位到初始块数，请对照三项实时读数重新配平。"
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	weight_moved_sfx.emit()
	_refresh_visuals()


func confirm_balance() -> Dictionary:
	var a: int = int(_weights.get("A", 1))
	var b: int = int(_weights.get("B", 4))
	var c: int = int(_weights.get("C", 1))
	var res: Dictionary
	if _state != null:
		res = _state.solve_lhs_counterweight(_weights)
	else:
		var m0: Dictionary = PrologueStateManager.compute_lhs_counterweight_metrics(a, b, c)
		var ok0: bool = bool(m0.get("balanced", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_status_lbl.text = "放闸成功！三组配重静平衡，电梯正平稳下降到矿站核心层。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		balance_locked_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	cable_strain_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var t1: int = int(m.get("static_load", 0))
	var t2: int = int(m.get("moment", 0))
	var b3: int = int(m.get("brake", 0))
	var parts: Array[String] = []
	parts.append("静载%s" % _dir_word(t1, PrologueStateManager.LHS_T1_TARGET))
	parts.append("偏矩%s" % _dir_word(t2, PrologueStateManager.LHS_T2_TARGET))
	parts.append("刹车%s" % _dir_word(b3, PrologueStateManager.LHS_B3_TARGET))
	if t1 == PrologueStateManager.LHS_T1_TARGET:
		_status_lbl.text = "钢缆超载晃动（第 %d 次）：静载已压进绿区，但偏矩与刹车没配平（%s）——静载相同不等于平衡，三组的分配还要再推。" % [_error_count, "、".join(PackedStringArray(parts))]
	else:
		_status_lbl.text = "钢缆超载晃动（第 %d 次）：%s。先让主缆静载进绿区，再用副缆与底锚的此消彼长配平偏矩和刹车。" % [_error_count, "、".join(PackedStringArray(parts))]
	_status_lbl.add_theme_color_override("font_color", COL_WARN)
	return res


func _dir_word(val: int, target: int) -> String:
	if val > target:
		return "偏高"
	if val < target:
		return "偏低"
	return "达标"


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		if _flash_rect != null:
			_flash_rect.color.a = clampf(_shake * 0.40, 0.0, 0.22)
		if _cable_canvas != null:
			_cable_canvas.set_shake(_shake)


func _refresh_visuals() -> void:
	var a: int = int(_weights.get("A", 1))
	var b: int = int(_weights.get("B", 4))
	var c: int = int(_weights.get("C", 1))
	var m: Dictionary = PrologueStateManager.compute_lhs_counterweight_metrics(a, b, c)
	var t1: int = int(m.get("static_load", 0))
	var t2: int = int(m.get("moment", 0))
	var b3: int = int(m.get("brake", 0))

	if _cable_canvas != null:
		_cable_canvas.update_state(a, b, c, t2 - PrologueStateManager.LHS_T2_TARGET, bool(m.get("balanced", false)))

	if _metric_pills.size() == 3:
		_metric_pills[0].text = "主缆静载：%d t（绿区 %d）" % [t1, PrologueStateManager.LHS_T1_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if t1 == PrologueStateManager.LHS_T1_TARGET else Color("#F5C97B"))
		_metric_pills[1].text = "偏矩：%d（绿区 %d）" % [t2, PrologueStateManager.LHS_T2_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if t2 == PrologueStateManager.LHS_T2_TARGET else COL_WARN)
		_metric_pills[2].text = "刹车阻尼：%d（绿区 %d）" % [b3, PrologueStateManager.LHS_B3_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if b3 == PrologueStateManager.LHS_B3_TARGET else COL_IDLE)

	for wid: String in WEIGHT_ORDER:
		var cur_v: int = int(_weights.get(wid, 1))
		var arr: Array = _weight_btns.get(wid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#33285A"), Color("#B89CFF"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#3D3068"), Color("#D2BDFF"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#3D3068"), Color("#D2BDFF"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#17131F"), Color("#57497D"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#221B30"), Color("#8470B8"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#221B30"), Color("#8470B8"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#C4B9DA"))
		if _weight_state_lbls.has(wid):
			_weight_state_lbls[wid].text = "当前：%s" % BLOCK_LABELS[cur_v - 1]


func _close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible or not (ev is InputEventKey):
		return
	var ke: InputEventKey = ev as InputEventKey
	if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()


class _CounterweightCanvas extends Control:
	var _a: int = 1
	var _b: int = 4
	var _c: int = 1
	var _tilt: int = 0
	var _ok: bool = false
	var _shake_amt: float = 0.0

	func update_state(a: int, b: int, c: int, moment_offset: int, balanced: bool) -> void:
		_a = a
		_b = b
		_c = c
		_tilt = moment_offset
		_ok = balanced
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.022, 0.020, 0.034, 0.92), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 6.0 * _shake_amt
		# Head beam tilts with moment offset (clamped), green when balanced
		var tilt_px: float = clampf(float(_tilt), -6.0, 6.0) * 3.0
		var beam_y: float = 18.0
		var beam_l: Vector2 = Vector2(w * 0.12 + jitter, beam_y - tilt_px)
		var beam_r: Vector2 = Vector2(w * 0.88 + jitter, beam_y + tilt_px)
		var beam_col: Color = Color(0.46, 0.96, 0.66, 0.95) if _ok else Color(0.86, 0.66, 1.0, 0.90)
		draw_line(beam_l, beam_r, beam_col, 4.0, true)
		draw_circle(Vector2(w * 0.5 + jitter, beam_y), 6.0, Color(0.70, 0.62, 0.86, 0.95))
		# Three hanging counterweight stacks
		var cols: Array[Color] = [
			Color(0.66, 0.54, 1.0, 0.85),
			Color(0.52, 0.70, 0.98, 0.85),
			Color(0.86, 0.60, 0.92, 0.85),
		]
		var xs: Array[float] = [w * 0.24, w * 0.50, w * 0.76]
		var counts: Array[int] = [_a, _b, _c]
		for i: int in range(3):
			var t: float = (xs[i] - w * 0.12) / (w * 0.76)
			var top_y: float = lerpf(beam_l.y, beam_r.y, t)
			var x: float = xs[i] + jitter
			var block_h: float = 14.0
			var stack_h: float = float(counts[i]) * (block_h + 3.0)
			var bottom_y: float = h - 8.0
			var cable_end: float = bottom_y - stack_h
			draw_line(Vector2(x, top_y), Vector2(x, cable_end), Color(0.78, 0.74, 0.86, 0.85), 2.0, true)
			for k: int in range(counts[i]):
				var by: float = bottom_y - float(k + 1) * (block_h + 3.0)
				draw_rect(Rect2(Vector2(x - 34.0, by), Vector2(68.0, block_h)), cols[i], true)
				draw_rect(Rect2(Vector2(x - 34.0, by), Vector2(68.0, block_h)), Color(0.10, 0.08, 0.16, 0.9), false, 1.4)
