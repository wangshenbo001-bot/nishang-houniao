class_name EarthReceiverPuzzleUI
extends Control

## 第十三章 地球《逆潮》· 天幕接收层三节点释放台
## 三座穹顶中继节点（天幕遮光 DOME / 名单收割 LIST / 太阳光通 SUN）各 4 档相位（1-4 档），
## 实时绘制天幕光通波形与三项唯一线性耦合仪表（穹顶谐振 R1 / 光通反演 R2 / 收割链路差 R3，64 态中唯一解）。
## 严禁在 UI 泄露任何字面答案序列：初始态、全 1 档与双绿截光诱饵伪解均触发天幕反冲警报。

signal puzzle_solved(result: Dictionary)
signal closed
signal node_flipped_sfx
signal dome_recoil_sfx
signal dome_released_sfx

const START_NODES: Dictionary = { "DOME": 4, "LIST": 1, "SUN": 1 }
const NODE_ORDER: Array[String] = ["DOME", "LIST", "SUN"]
const LEVEL_LABELS: Array[String] = ["1 档 · 封锁", "2 档 · 泄压", "3 档 · 反相", "4 档 · 释放"]
const NODE_TITLES: Dictionary = {
	"DOME": "天幕遮光节点 (DOME)",
	"LIST": "名单收割节点 (LIST)",
	"SUN": "太阳光通节点 (SUN)",
}
const COL_GOLD: Color = Color("#F0C36A")
const COL_DOME: Color = Color("#7CB4F0")
const COL_WARN: Color = Color("#FF7B66")
const COL_IDLE: Color = Color("#D6DCE6")

var _state: PrologueStateManager = null
var _nodes: Dictionary = { "DOME": 4, "LIST": 1, "SUN": 1 }
var _error_count: int = 0
var _shake: float = 0.0

var _wave_canvas: _ReceiverWaveCanvas = null
var _metric_pills: Array[Label] = []
var _node_btns: Dictionary = {}
var _node_state_lbls: Dictionary[String, Label] = {}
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
	dim.color = Color(0.014, 0.018, 0.030, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(920.0, 626.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.036, 0.056, 0.98), COL_GOLD, 2, 10, 24, 18)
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
	title.text = "天幕之上 · 接收层三节点释放台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#FCEFD2"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：配平天幕遮光、名单收割与太阳光通三座节点，令穹顶谐振、光通反演与收割链路差同步进入绿区"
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
		PrologueTheme.make_panel(Color(0.020, 0.028, 0.046, 0.94), Color("#7D6B42"), 1, 6, 14, 7)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.name = "RuleClueLabel"
	var clue_raw: String = "耦合规律：三节点总档位决定穹顶谐振；光通反演由双倍太阳光通加名单收割并扣除天幕遮光决定；名单收割双倍压低收割链路差，而遮光与光通同步抬升链路差。"
	clue_lbl.text = UiTheme.wrap_cjk_kinsoku(clue_raw, UiTheme.get_ui_font(), 13, 832.0)
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F2E6CE"))
	clue_box.add_child(clue_lbl)

	# Live receiver dome optical-flux waveform + 3 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.016, 0.022, 0.038, 0.96), Color("#5E5840"), 1, 8, 12, 8)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_wave_canvas = _ReceiverWaveCanvas.new()
	_wave_canvas.custom_minimum_size = Vector2(840.0, 114.0)
	vvb.add_child(_wave_canvas)

	var metrics_hb: HBoxContainer = HBoxContainer.new()
	metrics_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	metrics_hb.add_theme_constant_override("separation", 12)
	vvb.add_child(metrics_hb)

	_metric_pills.clear()
	for _i: int in range(3):
		var m_card: PanelContainer = PanelContainer.new()
		m_card.custom_minimum_size = Vector2(268.0, 40.0)
		m_card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.026, 0.034, 0.056, 0.96), Color("#7F6A46"), 1, 6, 10, 6)
		)
		metrics_hb.add_child(m_card)
		var mlbl: Label = Label.new()
		mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mlbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mlbl.add_theme_font_size_override("font_size", 13)
		m_card.add_child(mlbl)
		_metric_pills.append(mlbl)

	# Three node rows (1..4 notches)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_node_btns.clear()
	_node_state_lbls.clear()
	for nid: String in NODE_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.032, 0.040, 0.064, 0.94), Color("#6C5F42"), 1, 6, 12, 7)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 9)
		row_panel.add_child(rhb)

		var ctitle: Label = Label.new()
		ctitle.text = str(NODE_TITLES[nid])
		ctitle.custom_minimum_size = Vector2(174.0, 0.0)
		ctitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		ctitle.add_theme_font_size_override("font_size", 14)
		ctitle.add_theme_color_override("font_color", Color("#FCEFD2"))
		rhb.add_child(ctitle)

		var btn_arr: Array[Button] = []
		for notch: int in range(1, 5):
			var b: Button = Button.new()
			b.text = LEVEL_LABELS[notch - 1]
			b.custom_minimum_size = Vector2(114.0, 36.0)
			var nid_cap: String = nid
			var notch_cap: int = notch
			b.pressed.connect(func() -> void: set_node(nid_cap, notch_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_node_btns[nid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(114.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_node_state_lbls[nid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "寂光穹顶接收层仍处于遮蔽上传态。配平三项读数后点击「释放接收层」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetNodesButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(112.0, 38.0)
	reset_btn.pressed.connect(reset_nodes)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmNodesButton"
	_confirm_btn.text = "释放接收层"
	_confirm_btn.custom_minimum_size = Vector2(162.0, 38.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_release)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.96, 0.78, 0.36, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_shake = 0.0
	if _state != null and _state.is_flag_true("ch13_receiver_solved"):
		_nodes = _find_aligned_state()
		_set_status_text("三节点已锁定释放态，天幕汲取功能离线，井主接收核心完全暴露。", PrologueTheme.COL_GREEN)
	else:
		_nodes = START_NODES.duplicate(true)
		_set_status_text("寂光穹顶接收层仍处于遮蔽上传态。配平三项读数后点击「释放接收层」。", COL_IDLE)
	_refresh_visuals()
	visible = true


## 已解开时仅从耦合解算器反查稳态（UI 严禁硬编码任何字面答案序列）
func _find_aligned_state() -> Dictionary:
	for dv: int in range(1, 5):
		for lv: int in range(1, 5):
			for sv: int in range(1, 5):
				if bool(PrologueStateManager.compute_earth_receiver_metrics(dv, lv, sv).get("aligned", false)):
					return { "DOME": dv, "LIST": lv, "SUN": sv }
	return START_NODES.duplicate(true)


func set_node(nid: String, notch: int) -> void:
	if not NODE_ORDER.has(nid):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_nodes.get(nid, 1)) != clamped:
		_nodes[nid] = clamped
		node_flipped_sfx.emit()
	_refresh_visuals()


func reset_nodes() -> void:
	_nodes = START_NODES.duplicate(true)
	_set_status_text("已将三座中继节点复位到初始遮蔽档位，请对照三项耦合仪表重新配平。", COL_IDLE)
	node_flipped_sfx.emit()
	_refresh_visuals()


func confirm_release() -> Dictionary:
	var dv: int = int(_nodes.get("DOME", 4))
	var lv: int = int(_nodes.get("LIST", 1))
	var sv: int = int(_nodes.get("SUN", 1))
	var res: Dictionary
	if _state != null:
		res = _state.solve_earth_receiver_nodes(_nodes)
	else:
		var m0: Dictionary = PrologueStateManager.compute_earth_receiver_metrics(dv, lv, sv)
		var ok0: bool = bool(m0.get("aligned", false))
		res = { "ok": ok0, "solved": ok0, "metrics": m0 }
	_refresh_visuals()
	if bool(res.get("ok", false)):
		_set_status_text("三节点同步反相释放！寂光天幕汲取链路切断，真实日光开始撕裂云海！", PrologueTheme.COL_GREEN)
		dome_released_sfx.emit()
		visible = false
		puzzle_solved.emit(res)
		return res
	_error_count += 1
	_shake = 0.55
	dome_recoil_sfx.emit()
	var m: Dictionary = res.get("metrics", {}) as Dictionary
	var r1: int = int(m.get("dome_resonance", 0))
	var r2: int = int(m.get("flux_inversion", 0))
	var r3: int = int(m.get("harvest_delta", 0))
	var parts: Array[String] = [
		"穹顶谐振%s" % _dir_word(r1, PrologueStateManager.E13_R1_TARGET),
		"光通反演%s" % _dir_word(r2, PrologueStateManager.E13_R2_TARGET),
		"收割链路差%s" % _dir_word(r3, PrologueStateManager.E13_R3_TARGET),
	]
	if r1 == PrologueStateManager.E13_R1_TARGET and r3 == PrologueStateManager.E13_R3_TARGET:
		_set_status_text("天幕截断日光警报（第%d次）：穹顶谐振与收割链路差虽已亮绿，但光通反演仍不足（%s）——须拉满太阳光通并压低天幕遮光，日光才能穿透穹顶。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
	else:
		_set_status_text("接收层反冲警报（第%d次）：%s。核对太阳光通对光通反演的双倍增益，以及名单收割对链路差的双倍压制。" % [_error_count, "、".join(PackedStringArray(parts))], COL_WARN)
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
			_flash_rect.color.a = clampf(_shake * 0.42, 0.0, 0.24)
		if _wave_canvas != null:
			_wave_canvas.set_shake(_shake)
	if visible and _wave_canvas != null and DisplayServer.get_name() != "headless":
		_wave_canvas.step_wave(delta)


func _refresh_visuals() -> void:
	var dv: int = int(_nodes.get("DOME", 4))
	var lv: int = int(_nodes.get("LIST", 1))
	var sv: int = int(_nodes.get("SUN", 1))
	var m: Dictionary = PrologueStateManager.compute_earth_receiver_metrics(dv, lv, sv)
	var r1: int = int(m.get("dome_resonance", 0))
	var r2: int = int(m.get("flux_inversion", 0))
	var r3: int = int(m.get("harvest_delta", 0))

	if _wave_canvas != null:
		_wave_canvas.update_state(dv, lv, sv, r2 - PrologueStateManager.E13_R2_TARGET, bool(m.get("aligned", false)))

	if _metric_pills.size() == 3:
		_metric_pills[0].text = "穹顶谐振：%d（目标 %d）" % [r1, PrologueStateManager.E13_R1_TARGET]
		_metric_pills[0].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if r1 == PrologueStateManager.E13_R1_TARGET else COL_DOME)
		_metric_pills[1].text = "光通反演：%d（目标 %d）" % [r2, PrologueStateManager.E13_R2_TARGET]
		_metric_pills[1].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if r2 == PrologueStateManager.E13_R2_TARGET else COL_GOLD)
		_metric_pills[2].text = "收割链路差：%d（目标 %d）" % [r3, PrologueStateManager.E13_R3_TARGET]
		_metric_pills[2].add_theme_color_override("font_color", PrologueTheme.COL_GREEN if r3 == PrologueStateManager.E13_R3_TARGET else COL_WARN)

	for nid: String in NODE_ORDER:
		var cur_v: int = int(_nodes.get(nid, 1))
		var arr: Array = _node_btns.get(nid, []) as Array
		for i: int in range(arr.size()):
			var btn: Button = arr[i] as Button
			var selected: bool = (i + 1 == cur_v)
			if selected:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#4E3C1A"), Color("#F0C36A"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#664F24"), Color("#FCE09B"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#664F24"), Color("#FCE09B"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#121826"), Color("#4D5364"), 6, 8, 4))
				btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color("#1F273A"), Color("#867B5A"), 6, 8, 4))
				btn.add_theme_stylebox_override("focus", PrologueTheme.make_button(Color("#1F273A"), Color("#867B5A"), 6, 8, 4))
				btn.add_theme_color_override("font_color", Color("#C9D1DC"))
		if _node_state_lbls.has(nid):
			_node_state_lbls[nid].text = "当前：%s" % LEVEL_LABELS[cur_v - 1]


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


class _ReceiverWaveCanvas extends Control:
	var _dome: int = 4
	var _list: int = 1
	var _sun: int = 1
	var _flux_err: int = -10
	var _ok: bool = false
	var _shake_amt: float = 0.0
	var _wave_t: float = 0.0

	func update_state(dv: int, lv: int, sv: int, flux_offset: int, aligned: bool) -> void:
		_dome = dv
		_list = lv
		_sun = sv
		_flux_err = flux_offset
		_ok = aligned
		queue_redraw()

	func set_shake(amt: float) -> void:
		_shake_amt = amt
		queue_redraw()

	func step_wave(delta: float) -> void:
		_wave_t += delta * (3.0 if _ok else 1.6)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.010, 0.014, 0.026, 0.96), true)
		var jitter: float = sin(Time.get_ticks_msec() * 0.06) * 4.5 * _shake_amt
		var cy: float = h * 0.52

		# Dome canopy arc across the top; cracks open golden when aligned
		var dome_col: Color = Color(0.98, 0.80, 0.36, 0.90) if _ok else Color(0.36, 0.56, 0.88, 0.52 + float(_dome) * 0.08)
		var pts_dome: PackedVector2Array = PackedVector2Array()
		var pts_sun: PackedVector2Array = PackedVector2Array()
		var steps: int = 44
		for i: int in range(steps + 1):
			var u: float = float(i) / float(steps)
			var x: float = lerpf(26.0, w - 26.0, u) + jitter
			var dome_y: float = 24.0 + sin(u * PI) * (-12.0) + sin(u * TAU * float(_dome) + _wave_t) * (4.0 if not _ok else 1.5)
			pts_dome.append(Vector2(x, dome_y))
			var amp: float = 10.0 + float(_sun) * 6.5
			var freq: float = 1.5 + float(_list) * 0.65
			var sun_y: float = cy + sin(u * TAU * freq - _wave_t * 1.4) * amp * (0.45 if _flux_err < -3 else 0.85)
			pts_sun.append(Vector2(x, clampf(sun_y, 20.0, h - 14.0)))
		draw_polyline(pts_dome, dome_col, 2.6, true)
		var sun_col: Color = Color(0.46, 0.96, 0.74, 0.94) if _ok else (Color(0.98, 0.52, 0.36, 0.82) if _flux_err < 0 else Color(0.98, 0.80, 0.40, 0.88))
		draw_polyline(pts_sun, sun_col, 2.8, true)

		# 3 node pillars along the bottom
		var xs: Array[float] = [w * 0.24, w * 0.50, w * 0.76]
		var vals: Array[int] = [_dome, _list, _sun]
		var cols: Array[Color] = [
			Color(0.48, 0.74, 0.98, 0.92),
			Color(0.86, 0.56, 0.94, 0.92),
			Color(0.98, 0.80, 0.40, 0.94),
		]
		for i: int in range(3):
			var pc: Color = Color(0.46, 0.96, 0.74, 0.95) if _ok else cols[i]
			var bh: float = 14.0 + float(vals[i]) * 14.0
			draw_line(Vector2(xs[i], h - 12.0), Vector2(xs[i], h - 12.0 - bh), pc, 6.0, true)
			draw_circle(Vector2(xs[i], h - 12.0 - bh), 5.0, pc)
			draw_circle(Vector2(xs[i], h - 12.0 - bh), 2.2, Color(1.0, 0.98, 0.92, 0.96))
