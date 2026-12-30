class_name TrappistAntennaPuzzleUI
extends Control

## 第六章 TRAPPIST-1e《磁暴》· 磁层天线三线圈同相阵列控制台
## 4 档相位（1档 0° / 2档 90° / 3档 180° / 4档 270°），严禁在 UI 泄露字面答案序列。
## 初始失衡态、全 1 档与凑对伪解均烧断保险丝失败；唯一物理稳态解令主瓣相干 100%、接地感应流 4 kA 且磁暴抑制 ≥90%。

signal puzzle_solved(result: Dictionary)
signal closed
signal coil_switched_sfx
signal fuse_pop_sfx
signal phase_locked_sfx

const START_COILS: Dictionary = { "X": 1, "Y": 1, "Z": 4 }
const TARGET_COILS: Dictionary = { "X": 3, "Y": 4, "Z": 2 }
const COIL_ORDER: Array[String] = ["X", "Y", "Z"]
const PHASE_LABELS: Array[String] = ["1档 0°", "2档 90°", "3档 180°", "4档 270°"]
const COIL_TITLES: Dictionary = {
	"X": "极向线圈 (X)",
	"Y": "环向线圈 (Y)",
	"Z": "屏蔽线圈 (Z)",
}

var _state: PrologueStateManager = null
var _coils: Dictionary = { "X": 1, "Y": 1, "Z": 4 }
var _error_count: int = 0
var _spark_flash: float = 0.0

var _wave_canvas: _PhaseWaveCanvas = null
var _metric_pills: Array[Label] = []
var _coil_btns: Dictionary = {}
var _coil_state_lbls: Dictionary[String, Label] = {}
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
	panel.custom_minimum_size = Vector2(860.0, 595.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.044, 0.058, 0.088, 0.98), Color("#64B8FF"), 2, 10, 26, 20)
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
	title.text = "磁层天线中继台 · 三线圈同相阵列"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#A8D8FF"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调节 X / Y / Z 三组超导线圈相位，令主瓣相干 100%、接地感应流稳在 4 kA 且磁暴抑制达 90% 以上"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#C9DEEF"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical coupling diagnostic banner (zero literal solution spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.040, 0.064, 0.94), Color("#4E8EC4"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "耦合原理：极向 X 与环向 Y 须形成互补相位并保持环向高于极向以回拉地磁感应流；屏蔽 Z 须置正交偏置档以压制星风侧压。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#DCEBFF"))
	clue_box.add_child(clue_lbl)

	# Live phase waveform canvas + 3 coupled physical readouts
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.024, 0.032, 0.052, 0.96), Color("#4A749E"), 1, 8, 14, 10)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_wave_canvas = _PhaseWaveCanvas.new()
	_wave_canvas.custom_minimum_size = Vector2(780.0, 118.0)
	vvb.add_child(_wave_canvas)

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
			PrologueTheme.make_panel(Color(0.038, 0.050, 0.078, 0.96), Color("#5A82AA"), 1, 6, 10, 6)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 13)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Three coil control rows (1..4)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_coil_btns.clear()
	_coil_state_lbls.clear()
	for cid: String in COIL_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.048, 0.062, 0.092, 0.94), Color("#547BA3"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var ctitle: Label = Label.new()
		ctitle.text = str(COIL_TITLES[cid])
		ctitle.custom_minimum_size = Vector2(158.0, 0.0)
		ctitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		ctitle.add_theme_font_size_override("font_size", 15)
		ctitle.add_theme_color_override("font_color", Color("#D8EBFF"))
		rhb.add_child(ctitle)

		var btn_arr: Array[Button] = []
		for ph: int in range(1, 5):
			var b: Button = Button.new()
			b.text = PHASE_LABELS[ph - 1]
			b.custom_minimum_size = Vector2(104.0, 36.0)
			var cid_cap: String = cid
			var ph_cap: int = ph
			b.pressed.connect(func() -> void: set_coil(cid_cap, ph_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_coil_btns[cid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(110.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color("#B9D5EC"))
		rhb.add_child(st_lbl)
		_coil_state_lbls[cid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "磁层天线相位失锁，接地保险丝待合闸。调校三组线圈后点击「合闸发信」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", Color("#9ECBFF"))
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetCoilsButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(116.0, 40.0)
	reset_btn.pressed.connect(reset_coils)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmAntennaButton"
	_confirm_btn.text = "合闸发信"
	_confirm_btn.custom_minimum_size = Vector2(160.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_alignment)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.45, 0.78, 1.0, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_spark_flash = 0.0
	if _state != null and _state.is_flag_true("ch6_antenna_solved"):
		_coils = TARGET_COILS.duplicate(true)
		_status_lbl.text = "磁层天线已锁定同相稳态，余熵电容柜与中继记录仪保持接通。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_coils = START_COILS.duplicate(true)
		_status_lbl.text = "磁层天线相位失锁，接地保险丝待合闸。调校三组线圈后点击「合闸发信」。"
		_status_lbl.add_theme_color_override("font_color", Color("#9ECBFF"))
	_refresh_visuals()
	visible = true


func set_coil(cid: String, phase_slot: int) -> void:
	if not COIL_ORDER.has(cid):
		return
	var clamped: int = clampi(phase_slot, 1, 4)
	if int(_coils.get(cid, 1)) != clamped:
		_coils[cid] = clamped
		coil_switched_sfx.emit()
	_refresh_visuals()


func reset_coils() -> void:
	_coils = START_COILS.duplicate(true)
	_status_lbl.text = "已复位三组线圈至初始相位，请结合三项实时指标重新校准。"
	_status_lbl.add_theme_color_override("font_color", Color("#9ECBFF"))
	coil_switched_sfx.emit()
	_refresh_visuals()


func confirm_alignment() -> Dictionary:
	var x: int = int(_coils.get("X", 1))
	var y: int = int(_coils.get("Y", 1))
	var z: int = int(_coils.get("Z", 4))
	var res: Dictionary
	if _state != null:
		res = _state.solve_trappist_antenna(_coils)
	else:
		var m: Dictionary = PrologueStateManager.compute_trappist_antenna_metrics(x, y, z)
		var ok: bool = bool(m.get("aligned", false))
		res = { "ok": ok, "solved": ok, "metrics": m }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_status_lbl.text = "合闸成功！三线圈同相覆盖全站，接地感应流稳在 4 kA，控制室已接通。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		phase_locked_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_spark_flash = 0.45
	fuse_pop_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var coh: int = int(m.get("coherence", 0))
	var gic: int = int(m.get("gic_ka", 0))
	var sup: int = int(m.get("suppression", 0))
	if coh >= 100 and (gic != 4 or sup < 90):
		_status_lbl.text = "保险丝跳断（第 %d 次）：主瓣已对齐，但接地感应流 %d kA 偏离 4 kA 且抑制比仅 %d%%——需调高环向 Y 并降低极向 X。" % [_error_count, gic, sup]
	elif z != 2:
		_status_lbl.text = "保险丝跳断（第 %d 次）：星风侧压未抵消（主瓣 %d%%），先核查屏蔽线圈 Z 的正交相位偏置。" % [_error_count, coh]
	else:
		_status_lbl.text = "保险丝跳断（第 %d 次）：主瓣相干 %d%%、接地感应流 %d kA、抑制比 %d%%。继续微调 X 与 Y 令三项全绿。" % [_error_count, coh, gic, sup]
	_status_lbl.add_theme_color_override("font_color", Color("#FF8A72"))
	return res


func _process(delta: float) -> void:
	if _spark_flash > 0.0 and _flash_rect != null:
		_spark_flash = maxf(0.0, _spark_flash - delta)
		_flash_rect.color.a = clampf(_spark_flash * 0.65, 0.0, 0.30)


func _refresh_visuals() -> void:
	var x: int = int(_coils.get("X", 1))
	var y: int = int(_coils.get("Y", 1))
	var z: int = int(_coils.get("Z", 4))
	var m: Dictionary = PrologueStateManager.compute_trappist_antenna_metrics(x, y, z)
	var coh: int = int(m.get("coherence", 0))
	var gic: int = int(m.get("gic_ka", 0))
	var sup: int = int(m.get("suppression", 0))

	if _wave_canvas != null:
		_wave_canvas.update_state(x, y, z, bool(m.get("aligned", false)))

	if _metric_pills.size() == 3:
		_metric_pills[0].text = "主瓣相干：%d%%（目标 100%%）" % coh
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if coh >= 100 else Color("#F5C97B"))
		_metric_pills[1].text = "接地感应流：%d kA（稳态 4）" % gic
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if gic == 4 else Color("#FF8A72"))
		_metric_pills[2].text = "磁暴抑制：%d%%（目标 ≥90%%）" % sup
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if sup >= 90 else Color("#9ECBFF"))

	for cid: String in COIL_ORDER:
		var cur_v: int = int(_coils.get(cid, 1))
		var arr: Array = _coil_btns.get(cid, []) as Array
		for i: int in range(arr.size()):
			var b: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				b.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#1A3A58"), Color("#7FD0FF"), 6, 8, 4))
				b.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#20466A"), Color("#A8E2FF"), 6, 8, 4))
				b.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#20466A"), Color("#A8E2FF"), 6, 8, 4))
				b.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				b.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#121A26"), Color("#4A637D"), 6, 8, 4))
				b.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#1A2638"), Color("#6E97BF"), 6, 8, 4))
				b.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#1A2638"), Color("#6E97BF"), 6, 8, 4))
				b.add_theme_color_override("font_color", Color("#B9C9DA"))
		if _coil_state_lbls.has(cid):
			_coil_state_lbls[cid].text = "当前：%s" % PHASE_LABELS[cur_v - 1]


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


class _PhaseWaveCanvas extends Control:
	var _x: int = 1
	var _y: int = 1
	var _z: int = 4
	var _ok: bool = false

	func update_state(x: int, y: int, z: int, aligned: bool) -> void:
		_x = x
		_y = y
		_z = z
		_ok = aligned
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		var mid_y: float = h * 0.5
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.026, 0.042, 0.92), true)
		draw_line(Vector2(12.0, mid_y), Vector2(w - 12.0, mid_y), Color(0.30, 0.45, 0.62, 0.35), 1.0)
		var phases: Array[float] = [float(_x - 1) * PI * 0.5, float(_y - 1) * PI * 0.5, float(_z - 1) * PI * 0.5]
		var cols: Array[Color] = [
			Color(0.42, 0.78, 1.0, 0.55),
			Color(0.68, 0.52, 1.0, 0.55),
			Color(0.38, 0.92, 0.74, 0.55),
		]
		var steps: int = 64
		for ci: int in range(3):
			var pts: PackedVector2Array = PackedVector2Array()
			for s: int in range(steps + 1):
				var t: float = float(s) / float(steps)
				var px: float = lerpf(16.0, w - 16.0, t)
				var py: float = mid_y - sin(t * TAU * 2.0 + phases[ci]) * (h * 0.24)
				pts.append(Vector2(px, py))
			draw_polyline(pts, cols[ci], 1.6, true)

		# Combined envelope wave
		var sum_pts: PackedVector2Array = PackedVector2Array()
		var env_col: Color = Color(0.42, 0.98, 0.68, 0.96) if _ok else Color(1.0, 0.68, 0.36, 0.90)
		for s: int in range(steps + 1):
			var t: float = float(s) / float(steps)
			var px: float = lerpf(16.0, w - 16.0, t)
			var vy: float = (sin(t * TAU * 2.0 + phases[0]) + sin(t * TAU * 2.0 + phases[1]) + sin(t * TAU * 2.0 + phases[2])) / 3.0
			var py: float = mid_y - vy * (h * 0.38)
			sum_pts.append(Vector2(px, py))
		draw_polyline(sum_pts, env_col, 2.8, true)
