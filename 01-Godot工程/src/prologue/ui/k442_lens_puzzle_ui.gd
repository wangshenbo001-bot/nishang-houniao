class_name K442LensPuzzleUI
extends Control

## 第十一章 Kepler-442b《长庚》· 引力透镜三环调焦台
## 三座同心青铜-冷钢引力透镜环（内配重环 R1 / 中折射环 R2 / 外准直环 R3）各 4 档角位（1-4 档），
## 实时绘制三环旋转光路与三项唯一线性耦合仪表（焦距汇聚 F / 潮汐切变 A / 谐波锁相 S，64 态中唯一解）。
## 严禁在 UI 泄露任何字面答案序列：初始态、全 1 档与双绿偏焦诱饵伪解均触发潮汐偏焦震荡警报。

signal puzzle_solved(result: Dictionary)
signal closed
signal ring_shifted_sfx
signal lens_defocus_sfx
signal lens_locked_sfx

const START_RINGS: Dictionary = { "R1": 4, "R2": 2, "R3": 1 }
const RING_ORDER: Array[String] = ["R1", "R2", "R3"]
const LEVEL_LABELS: Array[String] = ["1 档 · 低角", "2 档 · 缓倾", "3 档 · 高倾", "4 档 · 满角"]
const RING_TITLES: Dictionary = {
	"R1": "内配重环 (R1)",
	"R2": "中折射环 (R2)",
	"R3": "外准直环 (R3)",
}
const COL_ACCENT: Color = Color("#B072FF")
const COL_AMBER: Color = Color("#E89B54")
const COL_WARN: Color = Color("#FF7B66")
const COL_IDLE: Color = Color("#D6DCE6")

var _state: PrologueStateManager = null
var _rings: Dictionary = { "R1": 4, "R2": 2, "R3": 1 }
var _error_count: int = 0
var _shake: float = 0.0

var _lens_canvas: _GravLensCanvas = null
var _metric_pills: Array[Label] = []
var _ring_btns: Dictionary = {}
var _ring_state_lbls: Dictionary[String, Label] = {}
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
	dim.color = Color(0.018, 0.016, 0.036, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(920.0, 620.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.034, 0.032, 0.064, 0.98), COL_ACCENT, 2, 10, 24, 18)
	)
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	# Header
	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title: Label = Label.new()
	title.text = "环形引力观测台 · 引力透镜三环调焦台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#EFE0FF"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：配平内 / 中 / 外三座同心透镜环角位，令焦距汇聚、潮汐切变与谐波锁相同步进入绿区"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#D2CCE6"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical diagnostic banner (zero literal answer spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.024, 0.022, 0.048, 0.94), Color("#7D58A8"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.name = "RuleClueLabel"
	var clue_raw: String = "光学规律：中环双倍影响焦距汇聚，同时抬高会拉垮潮汐切变；内环双倍支撑潮汐切变，但会轻微抵消谐波；外环双倍推高谐波锁相并同步增益焦距与切变。"
	clue_lbl.text = UiTheme.wrap_cjk_kinsoku(clue_raw, UiTheme.get_ui_font(), 13, 832.0)
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#EDE2FA"))
	clue_box.add_child(clue_lbl)

	# Live concentric lens canvas + 3 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.018, 0.018, 0.040, 0.96), Color("#694A92"), 1, 8, 12, 9)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_lens_canvas = _GravLensCanvas.new()
	_lens_canvas.custom_minimum_size = Vector2(840.0, 132.0)
	vvb.add_child(_lens_canvas)

	var metrics_hb: HBoxContainer = HBoxContainer.new()
	metrics_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	metrics_hb.add_theme_constant_override("separation", 14)
	vvb.add_child(metrics_hb)

	_metric_pills.clear()
	for _i: int in range(3):
		var m_card: PanelContainer = PanelContainer.new()
		m_card.custom_minimum_size = Vector2(262.0, 40.0)
		m_card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.028, 0.028, 0.056, 0.96), Color("#7B57A8"), 1, 6, 10, 5)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 13)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Three ring rows (1..4 notches)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_ring_btns.clear()
	_ring_state_lbls.clear()
	for rid: String in RING_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.036, 0.034, 0.068, 0.94), Color("#6C4C94"), 1, 6, 12, 7)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var rtitle: Label = Label.new()
		rtitle.text = str(RING_TITLES[rid])
		rtitle.custom_minimum_size = Vector2(158.0, 0.0)
		rtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		rtitle.add_theme_font_size_override("font_size", 14)
		rtitle.add_theme_color_override("font_color", Color("#EFE0FF"))
		rhb.add_child(rtitle)

		var btn_arr: Array[Button] = []
		for notch: int in range(1, 5):
			var b: Button = Button.new()
			b.text = LEVEL_LABELS[notch - 1]
			b.custom_minimum_size = Vector2(114.0, 36.0)
			var rid_cap: String = rid
			var notch_cap: int = notch
			b.pressed.connect(func() -> void: set_ring(rid_cap, notch_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_ring_btns[rid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(114.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_ring_state_lbls[rid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "三座同心引力透镜环尚未合焦，主轴档案柜处于锁闭态。调平三项读数后点击「汇聚暮光」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetRingsButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(112.0, 38.0)
	reset_btn.pressed.connect(reset_rings)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmRingsButton"
	_confirm_btn.text = "汇聚暮光"
	_confirm_btn.custom_minimum_size = Vector2(158.0, 38.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_focus)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.76, 0.42, 0.98, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch11_lens_solved"):
		_rings = _find_aligned_state()
		_status_lbl.text = "三环引力透镜已锁定合焦，主轴档案柜与第十段录音终端保持开启。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_rings = START_RINGS.duplicate(true)
		_status_lbl.text = "三座同心引力透镜环尚未合焦，主轴档案柜处于锁闭态。调平三项读数后点击「汇聚暮光」。"
		_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从耦合解算器反查稳态（UI 严禁硬编码任何字面答案序列）
func _find_aligned_state() -> Dictionary:
	for r1: int in range(1, 5):
		for r2: int in range(1, 5):
			for r3: int in range(1, 5):
				if bool(PrologueStateManager.compute_k442_lens_metrics(r1, r2, r3).get("aligned", false)):
					return { "R1": r1, "R2": r2, "R3": r3 }
	return START_RINGS.duplicate(true)


func set_ring(rid: String, notch: int) -> void:
	if not RING_ORDER.has(rid):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_rings.get(rid, 1)) != clamped:
		_rings[rid] = clamped
		ring_shifted_sfx.emit()
	_refresh_visuals()


func reset_rings() -> void:
	_rings = START_RINGS.duplicate(true)
	_status_lbl.text = "已将三座透镜环复位到初始偏焦角位，请对照三项耦合仪表重新配平。"
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	ring_shifted_sfx.emit()
	_refresh_visuals()


func confirm_focus() -> Dictionary:
	var v1: int = int(_rings.get("R1", 4))
	var v2: int = int(_rings.get("R2", 2))
	var v3: int = int(_rings.get("R3", 1))
	var res: Dictionary
	if _state != null:
		res = _state.solve_k442_grav_lens(_rings)
	else:
		var m0: Dictionary = PrologueStateManager.compute_k442_lens_metrics(v1, v2, v3)
		var ok0: bool = bool(m0.get("aligned", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_status_lbl.text = "合焦锁稳！K1V 暮光贯通三环透镜，初航队全员档案与主轴终端已解锁！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		lens_locked_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	lens_defocus_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var fv: int = int(m.get("focus", 0))
	var av: int = int(m.get("shear", 0))
	var sv: int = int(m.get("harmonic", 0))
	var parts: Array[String] = [
		"焦距%s" % _dir_word(fv, PrologueStateManager.K442_F_TARGET),
		"切变%s" % _dir_word(av, PrologueStateManager.K442_A_TARGET),
		"谐波%s" % _dir_word(sv, PrologueStateManager.K442_S_TARGET),
	]
	if fv == PrologueStateManager.K442_F_TARGET and sv == PrologueStateManager.K442_S_TARGET:
		_set_status_text("潮汐偏焦光斑震荡警报（第%d次）：焦距与谐波双绿，但潮汐切变坍塌（%s）——中环过高拉垮切变，须将中环压至最低并拉高内外双环。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	else:
		_set_status_text("引力透镜失焦警报（第%d次）：%s。核对中环对焦距的翻倍权重与切变反压、以及内外双环对切变与谐波的拉升。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	return res


func _set_status_text(raw: String, col: Color) -> void:
	if _status_lbl == null:
		return
	_status_lbl.text = UiTheme.wrap_cjk_kinsoku(raw, UiTheme.get_ui_font(), 13, 860.0)
	_status_lbl.add_theme_color_override("font_color", col)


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
		if _lens_canvas != null:
			_lens_canvas.set_shake(_shake)
	if visible and _lens_canvas != null and DisplayServer.get_name() != "headless":
		_lens_canvas.step_beam(delta)


func _refresh_visuals() -> void:
	var v1: int = int(_rings.get("R1", 4))
	var v2: int = int(_rings.get("R2", 2))
	var v3: int = int(_rings.get("R3", 1))
	var m: Dictionary = PrologueStateManager.compute_k442_lens_metrics(v1, v2, v3)
	var fv: int = int(m.get("focus", 0))
	var av: int = int(m.get("shear", 0))
	var sv: int = int(m.get("harmonic", 0))

	if _lens_canvas != null:
		_lens_canvas.update_state(v1, v2, v3, av - PrologueStateManager.K442_A_TARGET, bool(m.get("aligned", false)))

	if _metric_pills.size() == 3:
		_metric_pills[0].text = "焦距汇聚：%d（目标 %d）" % [fv, PrologueStateManager.K442_F_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if fv == PrologueStateManager.K442_F_TARGET else COL_AMBER)
		_metric_pills[1].text = "潮汐切变：%d（目标 %d）" % [av, PrologueStateManager.K442_A_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if av == PrologueStateManager.K442_A_TARGET else COL_WARN)
		_metric_pills[2].text = "谐波锁相：%d（目标 %d）" % [sv, PrologueStateManager.K442_S_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if sv == PrologueStateManager.K442_S_TARGET else COL_ACCENT)

	for rid: String in RING_ORDER:
		var cur_v: int = int(_rings.get(rid, 1))
		var arr: Array = _ring_btns.get(rid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#3D2562"), Color("#C28CFF"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#4E307A"), Color("#D6B0FF"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#4E307A"), Color("#D6B0FF"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#131526"), Color("#4B3F63"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#20223A"), Color("#785EA3"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#20223A"), Color("#785EA3"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#C9D1DC"))
		if _ring_state_lbls.has(rid):
			_ring_state_lbls[rid].text = "当前：%s" % LEVEL_LABELS[cur_v - 1]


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


class _GravLensCanvas extends Control:
	var _r1: int = 4
	var _r2: int = 2
	var _r3: int = 1
	var _shear_err: int = -2
	var _ok: bool = false
	var _shake_amt: float = 0.0
	var _beam_t: float = 0.0

	func update_state(v1: int, v2: int, v3: int, shear_offset: int, aligned: bool) -> void:
		_r1 = v1
		_r2 = v2
		_r3 = v3
		_shear_err = shear_offset
		_ok = aligned
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func step_beam(delta: float) -> void:
		_beam_t += delta * (2.4 if _ok else 1.4)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.012, 0.028, 0.94), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 4.5 * _shake_amt
		var cx: float = w * 0.50 + jitter
		var cy: float = h * 0.50
		var radii: Array[float] = [24.0, 41.0, 58.0]
		var vals: Array[int] = [_r1, _r2, _r3]
		var cols: Array[Color] = [
			Color(0.92, 0.62, 0.34, 0.90),
			Color(0.72, 0.46, 0.98, 0.88),
			Color(0.56, 0.78, 0.96, 0.86),
		]
		# Incoming K1V amber twilight beam from left -> refracted through concentric rings -> right archive focus
		var beam_col: Color = Color(0.46, 0.96, 0.74, 0.84) if _ok else (Color(0.98, 0.46, 0.36, 0.74) if _shear_err < 0 else Color(0.86, 0.62, 0.98, 0.68))
		var left_pt: Vector2 = Vector2(w * 0.07, cy)
		var focus_y: float = cy if _ok else clampf(cy + float(_shear_err) * 7.0, 14.0, h - 14.0)
		var right_pt: Vector2 = Vector2(w * 0.93, focus_y)
		draw_line(left_pt, Vector2(cx - 58.0, cy), Color(0.94, 0.64, 0.34, 0.80), 3.2, true)
		draw_line(Vector2(cx - 58.0, cy), Vector2(cx + 58.0, cy), beam_col, 3.6, true)
		draw_line(Vector2(cx + 58.0, cy), right_pt, beam_col, 3.0, true)
		var pulse_x: float = lerpf(w * 0.08, w * 0.92, fmod(_beam_t * 0.42, 1.0))
		var pulse_y: float = cy if pulse_x < cx + 58.0 else lerpf(cy, focus_y, clampf((pulse_x - (cx + 58.0)) / maxf(1.0, w * 0.93 - (cx + 58.0)), 0.0, 1.0))
		draw_circle(Vector2(pulse_x, pulse_y), 4.0, Color(1.0, 0.92, 0.82, 0.88))

		# Concentric bronze-steel lens rings
		for i: int in range(3):
			var rc: Color = Color(0.46, 0.96, 0.74, 0.94) if _ok else cols[i]
			draw_arc(Vector2(cx, cy), radii[i], 0.0, TAU, 36, rc, 2.8, true)
			var ang: float = -PI * 0.75 + float(vals[i] - 1) * (PI * 0.5)
			var mx: float = cx + cos(ang) * radii[i]
			var my: float = cy + sin(ang) * radii[i]
			draw_circle(Vector2(mx, my), 5.2, rc)
			draw_circle(Vector2(mx, my), 2.2, Color(1.0, 0.96, 0.90, 0.96))

		# Target archive core node on right
		var core_c: Color = Color(0.46, 0.96, 0.74, 0.95) if _ok else Color(0.70, 0.54, 0.88, 0.78)
		draw_arc(Vector2(w * 0.93, cy), 12.0, 0.0, TAU, 20, core_c, 2.4, true)
		draw_circle(Vector2(w * 0.93, cy), 4.5, core_c)
