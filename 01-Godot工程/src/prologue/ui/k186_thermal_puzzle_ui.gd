class_name K186ThermalPuzzleUI
extends Control

## 第十章 Kepler-186f《寒岸》· 热泉四阀回路控制台
## 四组串联铸铁阀门（地热进水阀 H / 冰海冷补阀 C / 主回流阀 R / 蒸汽排压阀 E）各 4 档开度（1-4 档），
## 实时绘制蒸汽管网流线与四项唯一线性耦合仪表（回路压力 P / 核芯温差 T / 热泉通量 F / 露点防冻 D，256 态中唯一解）。
## 严禁在 UI 泄露任何字面答案序列：初始态、全 1 档与三绿超流诱饵伪解均触发蒸汽喷汽警报失败。

signal puzzle_solved(result: Dictionary)
signal closed
signal valve_turned_sfx
signal steam_blowout_sfx
signal furnace_ignited_sfx

const START_VALVES: Dictionary = { "H": 1, "C": 4, "R": 1, "E": 4 }
const VALVE_ORDER: Array[String] = ["H", "C", "R", "E"]
const LEVEL_LABELS: Array[String] = ["1 档 · 微开", "2 档 · 半开", "3 档 · 高流", "4 档 · 全开"]
const VALVE_TITLES: Dictionary = {
	"H": "地热进水阀 (H)",
	"C": "冰海冷补阀 (C)",
	"R": "主回流阀 (R)",
	"E": "蒸汽排压阀 (E)",
}
const COL_ACCENT: Color = Color("#E87A3A")
const COL_FROST: Color = Color("#74B8E8")
const COL_WARN: Color = Color("#FF7B66")
const COL_IDLE: Color = Color("#D6DCE6")

var _state: PrologueStateManager = null
var _valves: Dictionary = { "H": 1, "C": 4, "R": 1, "E": 4 }
var _error_count: int = 0
var _shake: float = 0.0

var _pipe_canvas: _ThermalPipeCanvas = null
var _metric_pills: Array[Label] = []
var _valve_btns: Dictionary = {}
var _valve_state_lbls: Dictionary[String, Label] = {}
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
	dim.color = Color(0.016, 0.022, 0.036, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(920.0, 646.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.032, 0.044, 0.068, 0.98), COL_ACCENT, 2, 10, 24, 18)
	)
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 9)
	panel.add_child(vb)

	# Header
	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title: Label = Label.new()
	title.text = "旧热力站回路室 · 地热泉四阀控制台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#FCE6D4"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调平 H / C / R / E 四组铸铁手轮，令回路压力、核芯温差、热泉通量与露点防冻同步进入绿区"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#CFD8E6"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical coupling diagnostic banner (zero literal answer spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.022, 0.032, 0.052, 0.94), Color("#945534"), 1, 6, 14, 7)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.name = "RuleClueLabel"
	var clue_raw: String = "管网规律：进水、冷补与排压共同决定回路总压；进水双倍拉高热泉通量；冷补偏高会压垮核芯温差，而排压过高且回流不足会拉低露点导致凝冰。"
	clue_lbl.text = UiTheme.wrap_cjk_kinsoku(clue_raw, UiTheme.get_ui_font(), 13, 832.0)
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F5DFCF"))
	clue_box.add_child(clue_lbl)

	# Live steam manifold canvas + 4 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.018, 0.026, 0.044, 0.96), Color("#6E4632"), 1, 8, 12, 8)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 7)
	viz_card.add_child(vvb)

	_pipe_canvas = _ThermalPipeCanvas.new()
	_pipe_canvas.custom_minimum_size = Vector2(840.0, 108.0)
	vvb.add_child(_pipe_canvas)

	var metrics_hb: HBoxContainer = HBoxContainer.new()
	metrics_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	metrics_hb.add_theme_constant_override("separation", 10)
	vvb.add_child(metrics_hb)

	_metric_pills.clear()
	for _i: int in range(4):
		var m_card: PanelContainer = PanelContainer.new()
		m_card.custom_minimum_size = Vector2(202.0, 38.0)
		m_card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.028, 0.040, 0.064, 0.96), Color("#86533B"), 1, 6, 8, 5)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 12)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Four valve rows (1..4 notches)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 6)
	vb.add_child(rows_vb)

	_valve_btns.clear()
	_valve_state_lbls.clear()
	for vid: String in VALVE_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.036, 0.046, 0.072, 0.94), Color("#7D4E38"), 1, 6, 12, 6)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 9)
		row_panel.add_child(rhb)

		var vtitle: Label = Label.new()
		vtitle.text = str(VALVE_TITLES[vid])
		vtitle.custom_minimum_size = Vector2(158.0, 0.0)
		vtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		vtitle.add_theme_font_size_override("font_size", 14)
		vtitle.add_theme_color_override("font_color", Color("#FCE6D4"))
		rhb.add_child(vtitle)

		var btn_arr: Array[Button] = []
		for notch: int in range(1, 5):
			var b: Button = Button.new()
			b.text = LEVEL_LABELS[notch - 1]
			b.custom_minimum_size = Vector2(114.0, 34.0)
			var vid_cap: String = vid
			var notch_cap: int = notch
			b.pressed.connect(func() -> void: set_valve(vid_cap, notch_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_valve_btns[vid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(114.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_valve_state_lbls[vid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "四组铸铁阀处于冷停状态，全站主炉未复燃。调平四项仪表后点击「重启主炉」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetValvesButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(112.0, 38.0)
	reset_btn.pressed.connect(reset_valves)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmValvesButton"
	_confirm_btn.text = "重启主炉"
	_confirm_btn.custom_minimum_size = Vector2(158.0, 38.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_loop)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.95, 0.44, 0.24, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch10_thermal_loop_solved"):
		_valves = _find_aligned_state()
		_status_lbl.text = "四阀热泉回路已锁定稳态，旧热力站主炉保持复燃供暖。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_valves = START_VALVES.duplicate(true)
		_status_lbl.text = "四组铸铁阀处于冷停状态，全站主炉未复燃。调平四项仪表后点击「重启主炉」。"
		_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从耦合解算器反查稳态（UI 严禁硬编码任何字面答案序列）
func _find_aligned_state() -> Dictionary:
	for h: int in range(1, 5):
		for c: int in range(1, 5):
			for r: int in range(1, 5):
				for e: int in range(1, 5):
					if bool(PrologueStateManager.compute_k186_thermal_metrics(h, c, r, e).get("aligned", false)):
						return { "H": h, "C": c, "R": r, "E": e }
	return START_VALVES.duplicate(true)


func set_valve(vid: String, notch: int) -> void:
	if not VALVE_ORDER.has(vid):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_valves.get(vid, 1)) != clamped:
		_valves[vid] = clamped
		valve_turned_sfx.emit()
	_refresh_visuals()


func reset_valves() -> void:
	_valves = START_VALVES.duplicate(true)
	_status_lbl.text = "已将四组铸铁阀复位到冷停档位，请对照四项仪表重新配平。"
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	valve_turned_sfx.emit()
	_refresh_visuals()


func confirm_loop() -> Dictionary:
	var hv: int = int(_valves.get("H", 1))
	var cv: int = int(_valves.get("C", 4))
	var rv: int = int(_valves.get("R", 1))
	var ev: int = int(_valves.get("E", 4))
	var res: Dictionary
	if _state != null:
		res = _state.solve_k186_thermal_loop(_valves)
	else:
		var m0: Dictionary = PrologueStateManager.compute_k186_thermal_metrics(hv, cv, rv, ev)
		var ok0: bool = bool(m0.get("aligned", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_status_lbl.text = "回路锁稳！地热主炉复燃，冷备份铁柜与全站供暖管网已解冻！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		furnace_ignited_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	steam_blowout_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var pv: int = int(m.get("pressure", 0))
	var tv: int = int(m.get("temp_diff", 0))
	var fv: int = int(m.get("flux", 0))
	var dv: int = int(m.get("dew_point", 0))
	var parts: Array[String] = [
		"压力%s" % _dir_word(pv, PrologueStateManager.K186_P_TARGET),
		"温差%s" % _dir_word(tv, PrologueStateManager.K186_T_TARGET),
		"通量%s" % _dir_word(fv, PrologueStateManager.K186_F_TARGET),
		"露点%s" % _dir_word(dv, PrologueStateManager.K186_D_TARGET),
	]
	if pv == PrologueStateManager.K186_P_TARGET and tv == PrologueStateManager.K186_T_TARGET and dv == PrologueStateManager.K186_D_TARGET:
		_set_status_text("蒸汽超流喷汽警报（第%d次）：压力、温差与露点均进绿区，但热泉通量超标（%s）——进水过猛且排压不足，须退一档进水、拉满回流并补开排压。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	else:
		_set_status_text("热泉回路失衡报警（第%d次）：%s。核对进水对通量的双倍拉升、冷补对温差的压制与排压对露点防冻的拖累。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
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
		if _pipe_canvas != null:
			_pipe_canvas.set_shake(_shake)
	if visible and _pipe_canvas != null and DisplayServer.get_name() != "headless":
		_pipe_canvas.step_flow(delta)


func _refresh_visuals() -> void:
	var hv: int = int(_valves.get("H", 1))
	var cv: int = int(_valves.get("C", 4))
	var rv: int = int(_valves.get("R", 1))
	var ev: int = int(_valves.get("E", 4))
	var m: Dictionary = PrologueStateManager.compute_k186_thermal_metrics(hv, cv, rv, ev)
	var pv: int = int(m.get("pressure", 0))
	var tv: int = int(m.get("temp_diff", 0))
	var fv: int = int(m.get("flux", 0))
	var dv: int = int(m.get("dew_point", 0))

	if _pipe_canvas != null:
		_pipe_canvas.update_state(hv, cv, rv, ev, fv - PrologueStateManager.K186_F_TARGET, bool(m.get("aligned", false)))

	if _metric_pills.size() == 4:
		_metric_pills[0].text = "回路压力：%d bar（目标 %d）" % [pv, PrologueStateManager.K186_P_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if pv == PrologueStateManager.K186_P_TARGET else Color("#F4C47C"))
		_metric_pills[1].text = "核芯温差：%d K（目标 %d）" % [tv, PrologueStateManager.K186_T_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if tv == PrologueStateManager.K186_T_TARGET else COL_ACCENT)
		_metric_pills[2].text = "热泉通量：%d L/s（目标 %d）" % [fv, PrologueStateManager.K186_F_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if fv == PrologueStateManager.K186_F_TARGET else COL_WARN)
		_metric_pills[3].text = "露点防冻：%d（目标 %d）" % [dv, PrologueStateManager.K186_D_TARGET]
		_metric_pills[3].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if dv == PrologueStateManager.K186_D_TARGET else COL_FROST)

	for vid: String in VALVE_ORDER:
		var cur_v: int = int(_valves.get(vid, 1))
		var arr: Array = _valve_btns.get(vid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#5C2D18"), Color("#F29B62"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#733A20"), Color("#FFB684"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#733A20"), Color("#FFB684"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#121928"), Color("#54433B"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#1E283A"), Color("#8C624A"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#1E283A"), Color("#8C624A"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#C9D1DC"))
		if _valve_state_lbls.has(vid):
			_valve_state_lbls[vid].text = "当前：%s" % LEVEL_LABELS[cur_v - 1]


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


class _ThermalPipeCanvas extends Control:
	var _h: int = 1
	var _c: int = 4
	var _r: int = 1
	var _e: int = 4
	var _flux_err: int = -9
	var _ok: bool = false
	var _shake_amt: float = 0.0
	var _flow_t: float = 0.0

	func update_state(hv: int, cv: int, rv: int, ev: int, flux_offset: int, aligned: bool) -> void:
		_h = hv
		_c = cv
		_r = rv
		_e = ev
		_flux_err = flux_offset
		_ok = aligned
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func step_flow(delta: float) -> void:
		_flow_t += delta * (2.6 if _ok else 1.6)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.018, 0.032, 0.94), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 4.5 * _shake_amt
		var xs: Array[float] = [w * 0.16, w * 0.39, w * 0.61, w * 0.84]
		var vals: Array[int] = [_h, _c, _r, _e]
		var cols: Array[Color] = [
			Color(0.95, 0.46, 0.24, 0.88),
			Color(0.36, 0.72, 0.94, 0.84),
			Color(0.96, 0.68, 0.30, 0.86),
			Color(0.84, 0.88, 0.96, 0.82),
		]
		var pipe_col: Color = Color(0.46, 0.95, 0.72, 0.78) if _ok else (Color(0.98, 0.42, 0.32, 0.74) if _flux_err > 0 else Color(0.64, 0.48, 0.40, 0.52))
		for pi: int in range(3):
			draw_line(Vector2(xs[pi] + 34.0, h * 0.52), Vector2(xs[pi + 1] - 34.0, h * 0.52), pipe_col, 4.0, true)
			var bead_t: float = fmod(_flow_t * 0.55 + float(pi) * 0.31, 1.0)
			var bx: float = lerpf(xs[pi] + 36.0, xs[pi + 1] - 36.0, bead_t)
			draw_circle(Vector2(bx, h * 0.52), 3.6, Color(1.0, 0.90, 0.72, 0.82))

		for i: int in range(4):
			var cx: float = xs[i] + jitter
			var cy: float = h * 0.52
			var rad: float = 28.0
			draw_circle(Vector2(cx, cy), rad + 3.0, Color(0.032, 0.044, 0.066, 0.96))
			var ring_c: Color = Color(0.46, 0.96, 0.74, 0.94) if _ok else cols[i]
			draw_arc(Vector2(cx, cy), rad, 0.0, TAU, 24, ring_c, 3.0, true)
			var ang: float = -PI * 0.75 + float(vals[i] - 1) * (PI * 0.5)
			draw_line(Vector2(cx, cy), Vector2(cx + cos(ang) * (rad - 4.0), cy + sin(ang) * (rad - 4.0)), Color(1.0, 0.95, 0.88, 0.95), 3.0, true)
			draw_circle(Vector2(cx, cy), 5.0, ring_c)
