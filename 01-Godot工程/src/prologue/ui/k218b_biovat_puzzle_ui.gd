class_name K218bBiovatPuzzleUI
extends Control

## 第九章 K2-18b《深蓝》· 三培养槽配比控制台
## 三座耐压玻璃培养槽（甲烷古菌主槽 V1 / 碳酸盐缓冲槽 V2 / 硫化物光养槽 V3）各 4 档配比（1-4 档），
## 实时绘制液面气泡色带与三项唯一线性耦合仪表（生物量平衡 B1 / 氧化还原比 B2 / 渗透压盐度 B3，det = -12 != 0）。
## 严禁在 UI 泄露字面答案序列：初始态、全 1 档与双绿过渗诱饵伪解均触发培养液浑浊警报失败。

signal puzzle_solved(result: Dictionary)
signal closed
signal vat_adjusted_sfx
signal vat_turbid_sfx
signal vat_locked_sfx

const START_VATS: Dictionary = { "V1": 1, "V2": 3, "V3": 1 }
const VAT_ORDER: Array[String] = ["V1", "V2", "V3"]
const LEVEL_LABELS: Array[String] = ["1 档 · 低流", "2 档 · 中低", "3 档 · 中高", "4 档 · 满载"]
const VAT_TITLES: Dictionary = {
	"V1": "甲烷古菌主槽 (V1)",
	"V2": "碳酸盐缓冲槽 (V2)",
	"V3": "硫化物光养槽 (V3)",
}
const COL_ACCENT: Color = Color("#C05A8B")
const COL_BIO_CYAN: Color = Color("#46D8C0")
const COL_WARN: Color = Color("#FF8670")
const COL_IDLE: Color = Color("#D8C6D6")

var _state: PrologueStateManager = null
var _vats: Dictionary = { "V1": 1, "V2": 3, "V3": 1 }
var _error_count: int = 0
var _shake: float = 0.0

var _vat_canvas: _BiovatCanvas = null
var _metric_pills: Array[Label] = []
var _vat_btns: Dictionary = {}
var _vat_state_lbls: Dictionary[String, Label] = {}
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
	dim.color = Color(0.016, 0.020, 0.036, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(880.0, 608.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.034, 0.044, 0.072, 0.98), COL_ACCENT, 2, 10, 26, 20)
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
	title.text = "水下耐压培养舱 · 三培养槽菌群配比台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#F8DEEE"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调节 V1 / V2 / V3 三座耐压培养槽档位，令生物量、氧化还原比与渗透压盐度同步进入绿区"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#D8CEDC"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical coupling diagnostic banner (zero literal solution spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.024, 0.032, 0.056, 0.94), Color("#8B4D70"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.name = "RuleClueLabel"
	var clue_raw: String = "生化规律：甲烷主槽双倍拉高生物量，硫化物光养槽双倍主导氧化还原比；碳酸盐缓冲槽偏高会反向拉垮渗透压盐度导致浑浊。"
	clue_lbl.text = UiTheme.wrap_cjk_kinsoku(clue_raw, UiTheme.get_ui_font(), 13, 788.0)
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F2DCE8"))
	clue_box.add_child(clue_lbl)

	# Live liquid & bubble canvas + 3 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.020, 0.028, 0.048, 0.96), Color("#6E3D5A"), 1, 8, 14, 10)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_vat_canvas = _BiovatCanvas.new()
	_vat_canvas.custom_minimum_size = Vector2(800.0, 126.0)
	vvb.add_child(_vat_canvas)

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
			PrologueTheme.make_panel(Color(0.032, 0.042, 0.068, 0.96), Color("#844A6A"), 1, 6, 10, 6)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 13)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Three vat control rows (1..4 notches)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_vat_btns.clear()
	_vat_state_lbls.clear()
	for vid: String in VAT_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.040, 0.048, 0.076, 0.94), Color("#7D4968"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var vtitle: Label = Label.new()
		vtitle.text = str(VAT_TITLES[vid])
		vtitle.custom_minimum_size = Vector2(168.0, 0.0)
		vtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		vtitle.add_theme_font_size_override("font_size", 15)
		vtitle.add_theme_color_override("font_color", Color("#F8DEEE"))
		rhb.add_child(vtitle)

		var btn_arr: Array[Button] = []
		for notch: int in range(1, 5):
			var b: Button = Button.new()
			b.text = LEVEL_LABELS[notch - 1]
			b.custom_minimum_size = Vector2(108.0, 36.0)
			var vid_cap: String = vid
			var notch_cap: int = notch
			b.pressed.connect(func() -> void: set_vat(vid_cap, notch_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_vat_btns[vid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(118.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_vat_state_lbls[vid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "三座培养槽配比失衡，生化接口锁定。调平三项指标后点击「稳定菌群」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetVatsButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(116.0, 40.0)
	reset_btn.pressed.connect(reset_vats)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmVatsButton"
	_confirm_btn.text = "稳定菌群"
	_confirm_btn.custom_minimum_size = Vector2(160.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_mix)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.88, 0.30, 0.42, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch9_biovats_solved"):
		_vats = _find_aligned_state()
		_status_lbl.text = "三培养槽已锁定稳态菌群，第七元素「生化」接口保持畅通。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_vats = START_VATS.duplicate(true)
		_status_lbl.text = "三座培养槽配比失衡，生化接口锁定。调平三项指标后点击「稳定菌群」。"
		_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从生化耦合解算器反查当前稳态档位（UI 不硬编码任何字面答案序列）
func _find_aligned_state() -> Dictionary:
	for v1: int in range(1, 5):
		for v2: int in range(1, 5):
			for v3: int in range(1, 5):
				if bool(PrologueStateManager.compute_k218b_biovat_metrics(v1, v2, v3).get("aligned", false)):
					return { "V1": v1, "V2": v2, "V3": v3 }
	return START_VATS.duplicate(true)


func set_vat(vid: String, notch: int) -> void:
	if not VAT_ORDER.has(vid):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_vats.get(vid, 1)) != clamped:
		_vats[vid] = clamped
		vat_adjusted_sfx.emit()
	_refresh_visuals()


func reset_vats() -> void:
	_vats = START_VATS.duplicate(true)
	_status_lbl.text = "已将三座培养槽复位到初始档位，请对照三项生化指标重新配平。"
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vat_adjusted_sfx.emit()
	_refresh_visuals()


func confirm_mix() -> Dictionary:
	var v1: int = int(_vats.get("V1", 1))
	var v2: int = int(_vats.get("V2", 3))
	var v3: int = int(_vats.get("V3", 1))
	var res: Dictionary
	if _state != null:
		res = _state.solve_k218b_biovats(_vats)
	else:
		var m0: Dictionary = PrologueStateManager.compute_k218b_biovat_metrics(v1, v2, v3)
		var ok0: bool = bool(m0.get("aligned", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_status_lbl.text = "配平成功！三槽菌群稳态发光，主机舱门解锁，第七元素「生化」已接入右臂核心！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		vat_locked_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	vat_turbid_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var b1: int = int(m.get("biomass", 0))
	var b2: int = int(m.get("redox", 0))
	var b3: int = int(m.get("osmotic", 0))
	var parts: Array[String] = []
	parts.append("生物量%s" % _dir_word(b1, PrologueStateManager.K218_B1_TARGET))
	parts.append("氧化还原%s" % _dir_word(b2, PrologueStateManager.K218_B2_TARGET))
	parts.append("渗透压%s" % _dir_word(b3, PrologueStateManager.K218_B3_TARGET))
	if b1 == PrologueStateManager.K218_B1_TARGET and b2 == PrologueStateManager.K218_B2_TARGET:
		_set_status_text("过渗浑浊警报（第%d次）：生物量与氧化还原已进绿区，但渗透压严重失衡（%s）——缓冲槽偏高拉垮渗透压，须压低缓冲槽并拉满甲烷主槽。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	else:
		_set_status_text("培养液失衡报警（第%d次）：%s。平衡主槽生物量与光养槽氧化还原，同时严控缓冲槽对渗透压的压制。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	return res


func _set_status_text(raw: String, col: Color) -> void:
	if _status_lbl == null:
		return
	_status_lbl.text = UiTheme.wrap_cjk_kinsoku(raw, UiTheme.get_ui_font(), 14, 816.0)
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
		if _vat_canvas != null:
			_vat_canvas.set_shake(_shake)
	if visible and _vat_canvas != null and DisplayServer.get_name() != "headless":
		_vat_canvas.step_flow(delta)


func _refresh_visuals() -> void:
	var v1: int = int(_vats.get("V1", 1))
	var v2: int = int(_vats.get("V2", 3))
	var v3: int = int(_vats.get("V3", 1))
	var m: Dictionary = PrologueStateManager.compute_k218b_biovat_metrics(v1, v2, v3)
	var b1: int = int(m.get("biomass", 0))
	var b2: int = int(m.get("redox", 0))
	var b3: int = int(m.get("osmotic", 0))

	if _vat_canvas != null:
		_vat_canvas.update_state(v1, v2, v3, b3 - PrologueStateManager.K218_B3_TARGET, bool(m.get("aligned", false)))

	if _metric_pills.size() == 3:
		_metric_pills[0].text = "生物量平衡：%d g/L（目标 %d）" % [b1, PrologueStateManager.K218_B1_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if b1 == PrologueStateManager.K218_B1_TARGET else Color("#F5C97B"))
		_metric_pills[1].text = "氧化还原比：%d mV（目标 %d）" % [b2, PrologueStateManager.K218_B2_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if b2 == PrologueStateManager.K218_B2_TARGET else COL_BIO_CYAN)
		_metric_pills[2].text = "渗透压盐度：%d bar（目标 %d）" % [b3, PrologueStateManager.K218_B3_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if b3 == PrologueStateManager.K218_B3_TARGET else COL_WARN)

	for vid: String in VAT_ORDER:
		var cur_v: int = int(_vats.get(vid, 1))
		var arr: Array = _vat_btns.get(vid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#4E1E3A"), Color("#E682B4"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#64284B"), Color("#FFA4D2"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#64284B"), Color("#FFA4D2"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#121728"), Color("#5C3C52"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#1E243A"), Color("#8E5B7C"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#1E243A"), Color("#8E5B7C"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#CFC0D2"))
		if _vat_state_lbls.has(vid):
			_vat_state_lbls[vid].text = "当前：%s" % LEVEL_LABELS[cur_v - 1]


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


class _BiovatCanvas extends Control:
	var _v1: int = 1
	var _v2: int = 3
	var _v3: int = 1
	var _osm_err: int = -9
	var _ok: bool = false
	var _shake_amt: float = 0.0
	var _flow_t: float = 0.0

	func update_state(v1: int, v2: int, v3: int, osm_offset: int, aligned: bool) -> void:
		_v1 = v1
		_v2 = v2
		_v3 = v3
		_osm_err = osm_offset
		_ok = aligned
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func step_flow(delta: float) -> void:
		_flow_t += delta * (2.4 if _ok else 1.5)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.020, 0.036, 0.94), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 5.0 * _shake_amt
		var xs: Array[float] = [w * 0.22, w * 0.50, w * 0.78]
		var levels: Array[int] = [_v1, _v2, _v3]
		var cols: Array[Color] = [
			Color(0.76, 0.36, 0.58, 0.85),
			Color(0.32, 0.76, 0.84, 0.82),
			Color(0.34, 0.86, 0.66, 0.85),
		]
		# Connecting manifold pipes
		var pipe_col: Color = Color(0.42, 0.96, 0.78, 0.72) if _ok else Color(0.62, 0.42, 0.56, 0.50)
		draw_line(Vector2(xs[0] + 54.0, h * 0.56), Vector2(xs[1] - 54.0, h * 0.56), pipe_col, 4.0, true)
		draw_line(Vector2(xs[1] + 54.0, h * 0.56), Vector2(xs[2] - 54.0, h * 0.56), pipe_col, 4.0, true)

		for i: int in range(3):
			var cx: float = xs[i] + jitter
			var tank_r: Rect2 = Rect2(cx - 52.0, 14.0, 104.0, h - 28.0)
			draw_rect(tank_r, Color(0.022, 0.036, 0.056, 0.95), true)
			var fill_frac: float = clampf(0.20 + float(levels[i]) * 0.18, 0.22, 0.92)
			var fill_h: float = tank_r.size.y * fill_frac
			var liq_r: Rect2 = Rect2(tank_r.position.x + 3.0, tank_r.end.y - fill_h, tank_r.size.x - 6.0, fill_h - 2.0)
			var lc: Color = Color(0.42, 0.92, 0.72, 0.84) if _ok else (Color(0.64, 0.58, 0.28, 0.74) if abs(_osm_err) >= 6 else cols[i])
			draw_rect(liq_r, lc, true)
			# Rising bioluminescent bubbles
			for bi: int in range(4):
				var phase: float = fmod(_flow_t * (0.45 + 0.12 * float(bi)) + float(i) * 0.37 + float(bi) * 0.24, 1.0)
				var bx: float = liq_r.position.x + 14.0 + float(bi) * 22.0 + sin(_flow_t * 2.0 + float(bi)) * 3.0
				var by: float = liq_r.end.y - phase * maxf(10.0, liq_r.size.y - 8.0)
				draw_circle(Vector2(bx, by), 3.0 + float(bi % 2) * 1.5, Color(0.95, 0.98, 1.0, 0.55))
			# Brass/glass tank frame
			var rim_c: Color = Color(0.48, 0.96, 0.76, 0.94) if _ok else Color(0.84, 0.56, 0.72, 0.88)
			draw_rect(tank_r, rim_c, false, 2.0)
