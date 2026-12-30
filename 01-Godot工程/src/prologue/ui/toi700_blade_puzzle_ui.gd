class_name Toi700BladePuzzleUI
extends Control

## 第八章 TOI-700 d《长夜》· 风带发电站三组涡轮叶片调角台
## 三级串联涡轮叶片（迎风导流翼 W1 / 涡轮增压翼 W2 / 尾流稳压翼 W3）各 4 档攻角（15° / 30° / 45° / 60°），
## 实时绘制极夜寒风粒子流线与三项线性耦合仪表（入流风压 P / 涡轮转速 R / 冰载抖振 V）。
## 严禁在 UI 泄露字面答案序列：初始失衡态、全 1 档与「压速凑对但抖振超限」伪解均触发叶片结冰抖振锁死失败。

signal puzzle_solved(result: Dictionary)
signal closed
signal blade_pitched_sfx
signal flutter_trip_sfx
signal turbine_locked_sfx

const START_BLADES: Dictionary = { "W1": 4, "W2": 1, "W3": 1 }
const BLADE_ORDER: Array[String] = ["W1", "W2", "W3"]
const ANGLE_LABELS: Array[String] = ["1 档 · 15°", "2 档 · 30°", "3 档 · 45°", "4 档 · 60°"]
const BLADE_TITLES: Dictionary = {
	"W1": "迎风导流翼 (W1)",
	"W2": "涡轮增压翼 (W2)",
	"W3": "尾流稳压翼 (W3)",
}
const COL_ACCENT: Color = Color("#58C4E0")
const COL_AURORA: Color = Color("#5AE6B5")
const COL_WARN: Color = Color("#FF8670")
const COL_IDLE: Color = Color("#B8DCE8")

var _state: PrologueStateManager = null
var _blades: Dictionary = { "W1": 4, "W2": 1, "W3": 1 }
var _error_count: int = 0
var _shake: float = 0.0

var _wind_canvas: _WindTurbineCanvas = null
var _metric_pills: Array[Label] = []
var _blade_btns: Dictionary = {}
var _blade_state_lbls: Dictionary[String, Label] = {}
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
	dim.color = Color(0.012, 0.024, 0.036, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(880.0, 608.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.032, 0.056, 0.078, 0.98), COL_ACCENT, 2, 10, 26, 20)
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
	title.text = "风带发电站调角台 · 三级涡轮叶片配平"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#D8F6FF"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调节 W1 / W2 / W3 三级串联叶片攻角，令入流风压、涡轮转速与冰载抖振同时进绿区"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#C2DEE8"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical coupling diagnostic banner (zero literal solution spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.022, 0.042, 0.060, 0.94), Color("#3F8FA8"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "气动规律：导流翼拉高风压，增压翼主导转速并抑制抖振；尾流翼能泄掉多余风压，但攻角过高会急剧放大冰载抖振。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#DAF4FF"))
	clue_box.add_child(clue_lbl)

	# Live streamline wind canvas + 3 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.018, 0.036, 0.052, 0.96), Color("#36748A"), 1, 8, 14, 10)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_wind_canvas = _WindTurbineCanvas.new()
	_wind_canvas.custom_minimum_size = Vector2(800.0, 126.0)
	vvb.add_child(_wind_canvas)

	var metrics_hb: HBoxContainer = HBoxContainer.new()
	metrics_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	metrics_hb.add_theme_constant_override("separation", 18)
	vvb.add_child(metrics_hb)

	_metric_pills.clear()
	for _i: int in range(3):
		var m_card: PanelContainer = PanelContainer.new()
		m_card.custom_minimum_size = Vector2(246.0, 40.0)
		m_card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.028, 0.050, 0.072, 0.96), Color("#4687A0"), 1, 6, 10, 6)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 13)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Three blade pitch rows (1..4 notches)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_blade_btns.clear()
	_blade_state_lbls.clear()
	for bid: String in BLADE_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.036, 0.062, 0.086, 0.94), Color("#468198"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var btitle: Label = Label.new()
		btitle.text = str(BLADE_TITLES[bid])
		btitle.custom_minimum_size = Vector2(162.0, 0.0)
		btitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		btitle.add_theme_font_size_override("font_size", 15)
		btitle.add_theme_color_override("font_color", Color("#DDF7FF"))
		rhb.add_child(btitle)

		var btn_arr: Array[Button] = []
		for notch: int in range(1, 5):
			var b: Button = Button.new()
			b.text = ANGLE_LABELS[notch - 1]
			b.custom_minimum_size = Vector2(110.0, 36.0)
			var bid_cap: String = bid
			var notch_cap: int = notch
			b.pressed.connect(func() -> void: set_blade(bid_cap, notch_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_blade_btns[bid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(118.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_blade_state_lbls[bid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "涡轮叶片攻角失配，主母线断电。调整三级攻角后点击「合闸并网」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetBladesButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(116.0, 40.0)
	reset_btn.pressed.connect(reset_blades)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmBladesButton"
	_confirm_btn.text = "合闸并网"
	_confirm_btn.custom_minimum_size = Vector2(160.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_alignment)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(1.0, 0.42, 0.34, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch8_blades_solved"):
		_blades = _find_aligned_state()
		_status_lbl.text = "三级涡轮叶片已锁定稳态攻角，发电站主母线持续供电。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_blades = START_BLADES.duplicate(true)
		_status_lbl.text = "涡轮叶片攻角失配，主母线断电。调整三级攻角后点击「合闸并网」。"
		_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从物理解算器反查当前稳态攻角（UI 不硬编码任何答案序列）
func _find_aligned_state() -> Dictionary:
	for w1: int in range(1, 5):
		for w2: int in range(1, 5):
			for w3: int in range(1, 5):
				if bool(PrologueStateManager.compute_toi700_blade_metrics(w1, w2, w3).get("aligned", false)):
					return { "W1": w1, "W2": w2, "W3": w3 }
	return START_BLADES.duplicate(true)


func set_blade(bid: String, notch: int) -> void:
	if not BLADE_ORDER.has(bid):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_blades.get(bid, 1)) != clamped:
		_blades[bid] = clamped
		blade_pitched_sfx.emit()
	_refresh_visuals()


func reset_blades() -> void:
	_blades = START_BLADES.duplicate(true)
	_status_lbl.text = "已将三级叶片复位到初始攻角，请对照三项气动读数重新配平。"
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	blade_pitched_sfx.emit()
	_refresh_visuals()


func confirm_alignment() -> Dictionary:
	var w1: int = int(_blades.get("W1", 4))
	var w2: int = int(_blades.get("W2", 1))
	var w3: int = int(_blades.get("W3", 1))
	var res: Dictionary
	if _state != null:
		res = _state.solve_toi700_wind_blades(_blades)
	else:
		var m0: Dictionary = PrologueStateManager.compute_toi700_blade_metrics(w1, w2, w3)
		var ok0: bool = bool(m0.get("aligned", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_status_lbl.text = "并网成功！风压、转速与冰载抖振同步归稳，冷存导航柜已重新通电。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		turbine_locked_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	flutter_trip_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var p_val: int = int(m.get("pressure", 0))
	var r_val: int = int(m.get("rpm", 0))
	var v_val: int = int(m.get("vibration", 0))
	var parts: Array[String] = []
	parts.append("风压%s" % _dir_word(p_val, PrologueStateManager.TOI_P_TARGET))
	parts.append("转速%s" % _dir_word(r_val, PrologueStateManager.TOI_R_TARGET))
	parts.append("抖振%s" % _dir_word(v_val, PrologueStateManager.TOI_V_TARGET))
	if p_val == PrologueStateManager.TOI_P_TARGET and r_val == PrologueStateManager.TOI_R_TARGET:
		_status_lbl.text = "结冰抖振跳闸（第 %d 次）：风压与转速已达标，但冰载抖振超限（%s）——迎风翼与尾流翼攻角失配，须压低迎风攻角并拉高增压翼。" % [_error_count, "、".join(PackedStringArray(parts))]
	else:
		_status_lbl.text = "结冰抖振跳闸（第 %d 次）：%s。先平衡风压与转速，再通过压低迎风/尾流抖振让三表同时变绿。" % [_error_count, "、".join(PackedStringArray(parts))]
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
		if _wind_canvas != null:
			_wind_canvas.set_shake(_shake)
	if visible and _wind_canvas != null and DisplayServer.get_name() != "headless":
		_wind_canvas.step_flow(delta)


func _refresh_visuals() -> void:
	var w1: int = int(_blades.get("W1", 4))
	var w2: int = int(_blades.get("W2", 1))
	var w3: int = int(_blades.get("W3", 1))
	var m: Dictionary = PrologueStateManager.compute_toi700_blade_metrics(w1, w2, w3)
	var p_val: int = int(m.get("pressure", 0))
	var r_val: int = int(m.get("rpm", 0))
	var v_val: int = int(m.get("vibration", 0))

	if _wind_canvas != null:
		_wind_canvas.update_state(w1, w2, w3, v_val - PrologueStateManager.TOI_V_TARGET, bool(m.get("aligned", false)))

	if _metric_pills.size() == 3:
		_metric_pills[0].text = "入流风压：%d kPa（目标 %d）" % [p_val, PrologueStateManager.TOI_P_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if p_val == PrologueStateManager.TOI_P_TARGET else Color("#F5C97B"))
		_metric_pills[1].text = "涡轮转速：%d rpm（目标 %d）" % [r_val, PrologueStateManager.TOI_R_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if r_val == PrologueStateManager.TOI_R_TARGET else COL_IDLE)
		_metric_pills[2].text = "冰载抖振：%d Hz（目标 %d）" % [v_val, PrologueStateManager.TOI_V_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if v_val == PrologueStateManager.TOI_V_TARGET else COL_WARN)

	for bid: String in BLADE_ORDER:
		var cur_v: int = int(_blades.get(bid, 1))
		var arr: Array = _blade_btns.get(bid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#1A475C"), Color("#7EE6FF"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#235A73"), Color("#A6F2FF"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#235A73"), Color("#A6F2FF"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#0D1E2A"), Color("#3B687D"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#142C3C"), Color("#5C9BB6"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#142C3C"), Color("#5C9BB6"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#B6D3DF"))
		if _blade_state_lbls.has(bid):
			_blade_state_lbls[bid].text = "当前：%s" % ANGLE_LABELS[cur_v - 1]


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


class _WindTurbineCanvas extends Control:
	var _w1: int = 4
	var _w2: int = 1
	var _w3: int = 1
	var _vib_err: int = 1
	var _ok: bool = false
	var _shake_amt: float = 0.0
	var _flow_t: float = 0.0

	func update_state(w1: int, w2: int, w3: int, vib_offset: int, aligned: bool) -> void:
		_w1 = w1
		_w2 = w2
		_w3 = w3
		_vib_err = vib_offset
		_ok = aligned
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func step_flow(delta: float) -> void:
		_flow_t += delta * (2.6 if _ok else 1.5)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.026, 0.040, 0.94), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 5.0 * _shake_amt
		var flow_col: Color = Color(0.42, 0.96, 0.78, 0.65) if _ok else Color(0.45, 0.80, 0.98, 0.45)
		var vib_amp: float = 1.5 if _ok else clampf(absf(float(_vib_err)) * 2.4 + 2.0, 2.0, 12.0)

		# Cold katabatic wind streamlines passing through 3 turbine stages
		for row: int in range(5):
			var base_y: float = h * (0.16 + float(row) * 0.17)
			var pts: PackedVector2Array = PackedVector2Array()
			for s: int in range(25):
				var frac: float = float(s) / 24.0
				var x: float = frac * w
				var wave: float = sin(frac * TAU * 2.2 - _flow_t * 3.0 + float(row)) * vib_amp
				pts.append(Vector2(x, base_y + wave + jitter * 0.35))
			draw_polyline(pts, flow_col, 1.8 if _ok else 1.3, true)

		# Three blade airfoils rotated by notch angle (15 / 30 / 45 / 60 deg)
		var xs: Array[float] = [w * 0.24, w * 0.50, w * 0.76]
		var notches: Array[int] = [_w1, _w2, _w3]
		var blade_col: Color = Color(0.46, 0.96, 0.72, 0.95) if _ok else Color(0.60, 0.88, 1.0, 0.92)
		for i: int in range(3):
			var cx: float = xs[i] + jitter
			var cy: float = h * 0.50
			var deg: float = float(notches[i]) * 15.0
			var rad: float = deg_to_rad(-deg)
			var dir: Vector2 = Vector2(cos(rad), sin(rad)) * 36.0
			var perp: Vector2 = Vector2(-dir.y, dir.x).normalized() * 6.0
			var poly: PackedVector2Array = PackedVector2Array([
				Vector2(cx, cy) - dir,
				Vector2(cx, cy) + perp,
				Vector2(cx, cy) + dir,
				Vector2(cx, cy) - perp,
			])
			draw_colored_polygon(poly, blade_col)
			draw_circle(Vector2(cx, cy), 5.5, Color(0.08, 0.16, 0.22, 1.0))
			draw_arc(Vector2(cx, cy), 6.0, 0.0, TAU, 16, Color(0.82, 0.96, 1.0, 0.85), 1.6, true)
