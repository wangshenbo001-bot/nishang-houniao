class_name K452WellPuzzleUI
extends Control

## 第十二章 Kepler-452b《古表》· 相位井四通道谐波解析台
## 四组耦合相位调谐通道（引力锚 A / 热寂滤波 B / 磁相位 C / 生化基线 D）各 4 档（1-4 档），
## 实时绘制倒扣日晷井口相位环与四项唯一线性耦合仪表（井口相位和 M1 / 七系谱线差 M2 / 相位锚定矩 M3 / 逆熵残差校验 M4，256 态中唯一解）。
## 严禁在 UI 泄露任何字面答案序列：初始态、全 1 档与三绿反冲诱饵伪解均触发相位井反冲警报。

signal puzzle_solved(result: Dictionary)
signal closed
signal channel_tuned_sfx
signal well_recoil_sfx
signal well_unlocked_sfx

const START_CHANNELS: Dictionary = { "A": 4, "B": 1, "C": 4, "D": 1 }
const CHANNEL_ORDER: Array[String] = ["A", "B", "C", "D"]
const LEVEL_LABELS: Array[String] = ["1 档 · 低谐", "2 档 · 缓调", "3 档 · 高谐", "4 档 · 满谐"]
const CHANNEL_TITLES: Dictionary = {
	"A": "引力锚通道 (A)",
	"B": "热寂滤波 (B)",
	"C": "磁相位通道 (C)",
	"D": "生化基线 (D)",
}
const COL_ACCENT: Color = Color("#D9B266")
const COL_WELL: Color = Color("#9BB8E8")
const COL_WARN: Color = Color("#FF7B66")
const COL_IDLE: Color = Color("#D6DCE6")

var _state: PrologueStateManager = null
var _channels: Dictionary = { "A": 4, "B": 1, "C": 4, "D": 1 }
var _error_count: int = 0
var _shake: float = 0.0

var _well_canvas: _PhaseWellCanvas = null
var _metric_pills: Array[Label] = []
var _chan_btns: Dictionary = {}
var _chan_state_lbls: Dictionary[String, Label] = {}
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
	dim.color = Color(0.016, 0.018, 0.028, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(920.0, 646.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.032, 0.036, 0.056, 0.98), COL_ACCENT, 2, 10, 24, 18)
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
	title.text = "相位井外环 · 四通道谐波解析台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#F8EBD0"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调平 A / B / C / D 四组谐波通道，令井口相位和、七系谱线差、相位锚定矩与逆熵残差同步进入绿区"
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
		PrologueTheme.make_panel(Color(0.022, 0.026, 0.044, 0.94), Color("#8B7144"), 1, 6, 14, 7)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.name = "RuleClueLabel"
	var clue_raw: String = "谐波规律：引力、热寂与生化叠加决定井口相位和；热寂加生化减去磁相位构成谱线差；引力双倍推高锚定矩；磁相位双倍压低且生化微降逆熵残差。"
	clue_lbl.text = UiTheme.wrap_cjk_kinsoku(clue_raw, UiTheme.get_ui_font(), 13, 832.0)
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F2E6CE"))
	clue_box.add_child(clue_lbl)

	# Live sundial phase-well canvas + 4 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.018, 0.022, 0.038, 0.96), Color("#6E5D40"), 1, 8, 12, 8)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 7)
	viz_card.add_child(vvb)

	_well_canvas = _PhaseWellCanvas.new()
	_well_canvas.custom_minimum_size = Vector2(840.0, 108.0)
	vvb.add_child(_well_canvas)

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
			PrologueTheme.make_panel(Color(0.028, 0.034, 0.056, 0.96), Color("#7F6A46"), 1, 6, 8, 5)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 12)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Four channel rows (1..4 notches)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 6)
	vb.add_child(rows_vb)

	_chan_btns.clear()
	_chan_state_lbls.clear()
	for cid: String in CHANNEL_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.036, 0.040, 0.064, 0.94), Color("#766242"), 1, 6, 12, 6)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 9)
		row_panel.add_child(rhb)

		var ctitle: Label = Label.new()
		ctitle.text = str(CHANNEL_TITLES[cid])
		ctitle.custom_minimum_size = Vector2(158.0, 0.0)
		ctitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		ctitle.add_theme_font_size_override("font_size", 14)
		ctitle.add_theme_color_override("font_color", Color("#F8EBD0"))
		rhb.add_child(ctitle)

		var btn_arr: Array[Button] = []
		for notch: int in range(1, 5):
			var b: Button = Button.new()
			b.text = LEVEL_LABELS[notch - 1]
			b.custom_minimum_size = Vector2(114.0, 34.0)
			var cid_cap: String = cid
			var notch_cap: int = notch
			b.pressed.connect(func() -> void: set_channel(cid_cap, notch_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_chan_btns[cid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(114.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_chan_state_lbls[cid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "相位井外环四通道处于失谐锁闭态，井心原始档案尚未解封。调平四项读数后点击「解析井心」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetChannelsButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(112.0, 38.0)
	reset_btn.pressed.connect(reset_channels)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmChannelsButton"
	_confirm_btn.text = "解析井心"
	_confirm_btn.custom_minimum_size = Vector2(158.0, 38.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_harmonics)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.88, 0.72, 0.36, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch12_well_solved"):
		_channels = _find_aligned_state()
		_set_status_text("相位井四通道已锁定谐振稳态，井心原始档案与四百年账本保持解封。", PrologueTheme.COL_GREEN)
	else:
		_channels = START_CHANNELS.duplicate(true)
		_set_status_text("相位井外环四通道处于失谐锁闭态，井心原始档案尚未解封。调平四项读数后点击「解析井心」。", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从耦合解算器反查稳态（UI 严禁硬编码任何字面答案序列）
func _find_aligned_state() -> Dictionary:
	for a: int in range(1, 5):
		for b: int in range(1, 5):
			for c: int in range(1, 5):
				for d: int in range(1, 5):
					if bool(PrologueStateManager.compute_k452_well_metrics(a, b, c, d).get("aligned", false)):
						return { "A": a, "B": b, "C": c, "D": d }
	return START_CHANNELS.duplicate(true)


func set_channel(cid: String, notch: int) -> void:
	if not CHANNEL_ORDER.has(cid):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_channels.get(cid, 1)) != clamped:
		_channels[cid] = clamped
		channel_tuned_sfx.emit()
	_refresh_visuals()


func reset_channels() -> void:
	_channels = START_CHANNELS.duplicate(true)
	_set_status_text("已将四组谐波通道复位到初始失谐档位，请对照四项耦合仪表重新配平。", COL_IDLE)
	channel_tuned_sfx.emit()
	_refresh_visuals()


func confirm_harmonics() -> Dictionary:
	var av: int = int(_channels.get("A", 4))
	var bv: int = int(_channels.get("B", 1))
	var cv: int = int(_channels.get("C", 4))
	var dv: int = int(_channels.get("D", 1))
	var res: Dictionary
	if _state != null:
		res = _state.solve_k452_phase_well(_channels)
	else:
		var m0: Dictionary = PrologueStateManager.compute_k452_well_metrics(av, bv, cv, dv)
		var ok0: bool = bool(m0.get("aligned", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_set_status_text("四通道谐振锁稳！倒扣日晷井心档案已向 K-7 核心解封！", PrologueTheme.COL_GREEN)
		well_unlocked_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	well_recoil_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var m1: int = int(m.get("phase_sum", 0))
	var m2: int = int(m.get("spectrum_diff", 0))
	var m3: int = int(m.get("anchor_moment", 0))
	var m4: int = int(m.get("negentropy_residual", 0))
	var parts: Array[String] = [
		"相位和%s" % _dir_word(m1, PrologueStateManager.K452_M1_TARGET),
		"谱线差%s" % _dir_word(m2, PrologueStateManager.K452_M2_TARGET),
		"锚定矩%s" % _dir_word(m3, PrologueStateManager.K452_M3_TARGET),
		"残差%s" % _dir_word(m4, PrologueStateManager.K452_M4_TARGET),
	]
	if m1 == PrologueStateManager.K452_M1_TARGET and m2 == PrologueStateManager.K452_M2_TARGET and m3 == PrologueStateManager.K452_M3_TARGET:
		_set_status_text("井口逆熵反冲警报（第%d次）：相位和、谱线差与锚定矩三项亮绿，但逆熵残差崩塌（%s）——磁相位与生化基线偏高拉垮残差，须压低磁相位并回调生化基线、拉升引力锚。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	else:
		_set_status_text("四通道谐波失谐警报（第%d次）：%s。核对引力锚对锚定矩的双倍权重、磁相位对谱线差与残差的反压，以及热寂与生化的协同配比。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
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
		if _well_canvas != null:
			_well_canvas.set_shake(_shake)
	if visible and _well_canvas != null and DisplayServer.get_name() != "headless":
		_well_canvas.step_ring(delta)


func _refresh_visuals() -> void:
	var av: int = int(_channels.get("A", 4))
	var bv: int = int(_channels.get("B", 1))
	var cv: int = int(_channels.get("C", 4))
	var dv: int = int(_channels.get("D", 1))
	var m: Dictionary = PrologueStateManager.compute_k452_well_metrics(av, bv, cv, dv)
	var m1: int = int(m.get("phase_sum", 0))
	var m2: int = int(m.get("spectrum_diff", 0))
	var m3: int = int(m.get("anchor_moment", 0))
	var m4: int = int(m.get("negentropy_residual", 0))

	if _well_canvas != null:
		_well_canvas.update_state(av, bv, cv, dv, m4 - PrologueStateManager.K452_M4_TARGET, bool(m.get("aligned", false)))

	if _metric_pills.size() == 4:
		_metric_pills[0].text = "井口相位和：%d（目标 %d）" % [m1, PrologueStateManager.K452_M1_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if m1 == PrologueStateManager.K452_M1_TARGET else COL_ACCENT)
		_metric_pills[1].text = "七系谱线差：%d（目标 %d）" % [m2, PrologueStateManager.K452_M2_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if m2 == PrologueStateManager.K452_M2_TARGET else COL_WELL)
		_metric_pills[2].text = "相位锚定矩：%d（目标 %d）" % [m3, PrologueStateManager.K452_M3_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if m3 == PrologueStateManager.K452_M3_TARGET else Color("#D6A5F5"))
		_metric_pills[3].text = "逆熵残差：%d（目标 %d）" % [m4, PrologueStateManager.K452_M4_TARGET]
		_metric_pills[3].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if m4 == PrologueStateManager.K452_M4_TARGET else COL_WARN)

	for cid: String in CHANNEL_ORDER:
		var cur_v: int = int(_channels.get(cid, 1))
		var arr: Array = _chan_btns.get(cid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#4D3A1C"), Color("#E6BE73"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#634C24"), Color("#F5D692"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#634C24"), Color("#F5D692"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#131826"), Color("#524A3C"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#202638"), Color("#877555"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#202638"), Color("#877555"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#C9D1DC"))
		if _chan_state_lbls.has(cid):
			_chan_state_lbls[cid].text = "当前：%s" % LEVEL_LABELS[cur_v - 1]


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


class _PhaseWellCanvas extends Control:
	var _a: int = 4
	var _b: int = 1
	var _c: int = 4
	var _d: int = 1
	var _res_err: int = -5
	var _ok: bool = false
	var _shake_amt: float = 0.0
	var _ring_t: float = 0.0

	func update_state(av: int, bv: int, cv: int, dv: int, res_offset: int, aligned: bool) -> void:
		_a = av
		_b = bv
		_c = cv
		_d = dv
		_res_err = res_offset
		_ok = aligned
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func step_ring(delta: float) -> void:
		_ring_t += delta * (2.2 if _ok else 1.2)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.014, 0.026, 0.94), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 4.5 * _shake_amt
		var cx: float = w * 0.50 + jitter
		var cy: float = h * 0.50
		var radii: Array[float] = [18.0, 29.0, 40.0, 50.0]
		var vals: Array[int] = [_a, _b, _c, _d]
		var cols: Array[Color] = [
			Color(0.88, 0.72, 0.42, 0.90),
			Color(0.95, 0.56, 0.34, 0.88),
			Color(0.54, 0.76, 0.96, 0.88),
			Color(0.46, 0.86, 0.68, 0.88),
		]
		var wave_col: Color = Color(0.46, 0.96, 0.74, 0.84) if _ok else (Color(0.98, 0.46, 0.36, 0.72) if _res_err < 0 else Color(0.86, 0.74, 0.48, 0.68))
		draw_line(Vector2(w * 0.08, cy), Vector2(cx - 52.0, cy), wave_col, 2.8, true)
		draw_line(Vector2(cx + 52.0, cy), Vector2(w * 0.92, cy), wave_col, 2.8, true)
		var pulse_r: float = 12.0 + fmod(_ring_t * 22.0, 38.0)
		draw_arc(Vector2(cx, cy), pulse_r, 0.0, TAU, 28, Color(wave_col.r, wave_col.g, wave_col.b, clampf(1.0 - pulse_r / 52.0, 0.1, 0.6)), 1.6, true)

		for i: int in range(4):
			var rc: Color = Color(0.46, 0.96, 0.74, 0.94) if _ok else cols[i]
			draw_arc(Vector2(cx, cy), radii[i], 0.0, TAU, 36, rc, 2.4, true)
			var ang: float = -PI * 0.75 + float(vals[i] - 1) * (PI * 0.5)
			var mx: float = cx + cos(ang) * radii[i]
			var my: float = cy + sin(ang) * radii[i]
			draw_circle(Vector2(mx, my), 4.4, rc)
			draw_circle(Vector2(mx, my), 1.9, Color(1.0, 0.96, 0.90, 0.96))

		var core_c: Color = Color(0.46, 0.96, 0.74, 0.95) if _ok else Color(0.86, 0.74, 0.48, 0.82)
		draw_circle(Vector2(cx, cy), 5.0, core_c)
