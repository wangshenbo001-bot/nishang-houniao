class_name HomeBeaconPuzzleUI
extends Control

## 第十四章 终章 · 第 13 颗「归巢」《候鸟》· 迁徙信标三环解谜台
## 三座古文明同心信标环（全体通道 P / 无删名册 N / 静区相位锁 G）各 4 档（1-4 档），共 64 态。
## 实时绘制三环展开光阵与三项唯一线性耦合仪表（通道载量 H1 / 名册完整度 H2 / 静区相位锁 H3）。
## 归巢静区无敌意，调校偏差不扣血，仅门锁未全开并给出物理诊断反馈；含重置按钮与第%d次原子计数。
## 严禁在 UI 泄露任何字面答案序列：初始态、全 1 档与双绿诱饵伪解均须失败。

signal puzzle_solved(result: Dictionary)
signal closed
signal ring_shifted_sfx
signal beacon_mismatch_sfx
signal beacon_aligned_sfx

const START_RINGS: Dictionary = { "P": 1, "N": 4, "G": 4 }
const RING_ORDER: Array[String] = ["P", "N", "G"]
const LEVEL_LABELS: Array[String] = ["1 档 · 全开", "2 档 · 扩阈", "3 档 · 齐备", "4 档 · 满载"]
const RING_TITLES: Dictionary = {
	"P": "人 · 全体通道环 (P)",
	"N": "名 · 无删名册环 (N)",
	"G": "门 · 静区相位锁 (G)",
}
const COL_GOLD: Color = Color("#F0C975")
const COL_TEAL: Color = Color("#5EC7A8")
const COL_WARN: Color = Color("#F5A664")
const COL_IDLE: Color = Color("#D6E4DF")

var _state: PrologueStateManager = null
var _rings: Dictionary = { "P": 1, "N": 4, "G": 4 }
var _attempt_count: int = 0
var _pulse: float = 0.0

var _ring_canvas: _BeaconRingCanvas = null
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
	dim.color = Color(0.012, 0.026, 0.030, 0.84)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(920.0, 626.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.022, 0.056, 0.062, 0.98), COL_GOLD, 2, 10, 24, 18)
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
	title.text = "守巢者塔 · 迁徙信标三环控制台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#FAF0D6"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：将迁徙门从「名单筛选」切为「允许所有人」，令通道载量、名册完整度与静区相位锁同步入绿"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#C9DFD8"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Physical coupling diagnostic banner (zero literal answer spoilers)
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.018, 0.042, 0.048, 0.94), Color("#4E8878"), 1, 6, 14, 7)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.name = "RuleClueLabel"
	var clue_raw: String = "耦合规律：三环档位之和决定通道载量；名册完整度由双倍全体通道加静区门锁并扣除名册环决定；静区相位锁由通道与名册之和抬升，但会随门锁档位升高双倍衰减。"
	clue_lbl.text = UiTheme.wrap_cjk_kinsoku(clue_raw, UiTheme.get_ui_font(), 13, 832.0)
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#EAF5F0"))
	clue_box.add_child(clue_lbl)

	# Live concentric ring array + 3 coupled gauges
	var viz_card: PanelContainer = PanelContainer.new()
	viz_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.014, 0.036, 0.042, 0.96), Color("#4A7A6E"), 1, 8, 12, 8)
	)
	vb.add_child(viz_card)

	var vvb: VBoxContainer = VBoxContainer.new()
	vvb.add_theme_constant_override("separation", 8)
	viz_card.add_child(vvb)

	_ring_canvas = _BeaconRingCanvas.new()
	_ring_canvas.custom_minimum_size = Vector2(840.0, 114.0)
	vvb.add_child(_ring_canvas)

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
			PrologueTheme.make_panel(Color(0.022, 0.054, 0.062, 0.96), Color("#6D8A76"), 1, 6, 10, 6)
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
			PrologueTheme.make_panel(Color(0.026, 0.062, 0.070, 0.94), Color("#4E7D70"), 1, 6, 12, 7)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 9)
		row_panel.add_child(rhb)

		var ctitle: Label = Label.new()
		ctitle.text = str(RING_TITLES[rid])
		ctitle.custom_minimum_size = Vector2(180.0, 0.0)
		ctitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		ctitle.add_theme_font_size_override("font_size", 14)
		ctitle.add_theme_color_override("font_color", Color("#FAF0D6"))
		rhb.add_child(ctitle)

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
		st_lbl.custom_minimum_size = Vector2(110.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", COL_IDLE)
		rhb.add_child(st_lbl)
		_ring_state_lbls[rid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "迁徙门当前锁定于「旧名单模式」。归巢静区无反冲伤害，配平三项读数后点击「开启全体通道」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", COL_IDLE)
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.name = "ResetBeaconButton"
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(112.0, 38.0)
	reset_btn.pressed.connect(reset_rings)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmBeaconButton"
	_confirm_btn.text = "开启全体通道"
	_confirm_btn.custom_minimum_size = Vector2(168.0, 38.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_beacon)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.42, 0.88, 0.72, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_attempt_count = 0
	_pulse = 0.0
	if _state != null and _state.is_flag_true("ch14_beacon_solved"):
		_rings = _find_aligned_state()
		_set_status_text("三环迁徙信标已合鸣，相位巨门已切换为「允许所有人」全体通道。", PrologueTheme.COL_GREEN)
	else:
		_rings = START_RINGS.duplicate(true)
		_set_status_text("迁徙门当前锁定于「旧名单模式」。归巢静区无反冲伤害，配平三项读数后点击「开启全体通道」。", COL_IDLE)
	_refresh_visuals()
	visible = true
	if _confirm_btn != null and _confirm_btn.is_inside_tree():
		_confirm_btn.grab_focus()


func set_ring(ring_id: String, notch: int) -> void:
	if not _rings.has(ring_id):
		return
	var clamped: int = clampi(notch, 1, 4)
	if int(_rings[ring_id]) == clamped:
		return
	_rings[ring_id] = clamped
	ring_shifted_sfx.emit()
	_refresh_visuals()


func reset_rings() -> void:
	_rings = START_RINGS.duplicate(true)
	ring_shifted_sfx.emit()
	_set_status_text("三环信标已复位至初始名单锁定态，可重新推导全体通道配比。", COL_IDLE)
	_refresh_visuals()


func compute_metrics(r_override: Dictionary = {}) -> Dictionary:
	var r: Dictionary = r_override if not r_override.is_empty() else _rings
	var p_val: int = int(r.get("P", 1))
	var n_val: int = int(r.get("N", 4))
	var g_val: int = int(r.get("G", 4))
	var h1: int = p_val + n_val + g_val
	var h2: int = 2 * p_val - n_val + g_val
	var h3: int = 4 + p_val + n_val - 2 * g_val
	return {
		"h1": h1,
		"h2": h2,
		"h3": h3,
		"h1_ok": h1 == 8,
		"h2_ok": h2 == 6,
		"h3_ok": h3 == 9,
		"all_ok": (h1 == 8) and (h2 == 6) and (h3 == 9),
	}


func _find_aligned_state() -> Dictionary:
	for pv: int in range(1, 5):
		for nv: int in range(1, 5):
			for gv: int in range(1, 5):
				var cand: Dictionary = { "P": pv, "N": nv, "G": gv }
				if bool(compute_metrics(cand).get("all_ok", false)):
					return cand
	return START_RINGS.duplicate(true)


func confirm_beacon() -> Dictionary:
	var m: Dictionary = compute_metrics()
	if bool(m["all_ok"]):
		beacon_aligned_sfx.emit()
		_pulse = 1.0
		if _flash_rect != null:
			_flash_rect.color = Color(0.36, 0.88, 0.72, 0.24)
		var res: Dictionary = {
			"ok": true,
			"rings": _rings.duplicate(true),
			"attempts": _attempt_count + 1,
		}
		if _state != null:
			_state.set_flag("ch14_beacon_solved", true)
			_state.puzzles_solved["home_migration_beacon"] = true
			_state.save_game()
		_set_status_text("三环合鸣！门锁已彻底解除，全体通道与完整名册同步就位。", PrologueTheme.COL_GREEN)
		_refresh_visuals()
		puzzle_solved.emit(res)
		visible = false
		return res

	_attempt_count += 1
	beacon_mismatch_sfx.emit()
	_pulse = 0.65
	if _flash_rect != null:
		_flash_rect.color = Color(0.95, 0.68, 0.36, 0.16)
	var diag: String = _diagnose_mismatch(m)
	_set_status_text("第%d次校准未合鸣（静区无伤）：%s" % [_attempt_count, diag], COL_WARN)
	_refresh_visuals()
	return { "ok": false, "metrics": m, "attempts": _attempt_count, "diagnosis": diag }


func _diagnose_mismatch(m: Dictionary) -> String:
	var h1: int = int(m["h1"])
	var h2: int = int(m["h2"])
	var h3: int = int(m["h3"])
	var h1_ok: bool = bool(m["h1_ok"])
	var h2_ok: bool = bool(m["h2_ok"])
	var h3_ok: bool = bool(m["h3_ok"])
	if h1_ok and h2_ok and not h3_ok:
		return "门锁仍限死在旧名单筛选模式，须把静区相位锁压到最低并抬高全体通道。"
	if h1_ok and h3_ok and not h2_ok:
		return "载量与门锁已稳，但名册完整度偏离，须调整全体通道与名册环之差。"
	if not h3_ok and h3 < 9:
		return "静区相位锁阻力偏高（当前 %d / 目标 9），须进一步放低门锁环档位。" % h3
	if not h1_ok:
		return "三环总载量偏%s（当前 %d / 目标 8），须先配平三环总档位。" % ["高" if h1 > 8 else "低", h1]
	return "名册完整度偏%s（当前 %d / 目标 6），须提高全体通道环权重或下调名册环。" % ["高" if h2 > 6 else "低", h2]


func _set_status_text(raw: String, col: Color) -> void:
	if _status_lbl == null:
		return
	var f: Font = UiTheme.get_ui_font()
	_status_lbl.text = UiTheme.wrap_cjk_kinsoku(raw, f, 13, 836.0) if f != null else raw
	_status_lbl.add_theme_color_override("font_color", col)


func _refresh_visuals() -> void:
	var m: Dictionary = compute_metrics()
	if _metric_pills.size() >= 3:
		var specs: Array[Array] = [
			["通道载量 H1", int(m["h1"]), 8, bool(m["h1_ok"])],
			["名册完整度 H2", int(m["h2"]), 6, bool(m["h2_ok"])],
			["静区相位锁 H3", int(m["h3"]), 9, bool(m["h3_ok"])],
		]
		for i: int in range(3):
			var sp: Array = specs[i]
			var ok: bool = bool(sp[3])
			var lbl: Label = _metric_pills[i]
			lbl.text = "%s：%d / %d  %s" % [str(sp[0]), int(sp[1]), int(sp[2]), "合鸣" if ok else "偏移"]
			lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if ok else COL_WARN)
	for rid: String in RING_ORDER:
		var cur: int = int(_rings.get(rid, 1))
		if _ring_state_lbls.has(rid):
			_ring_state_lbls[rid].text = "当前：%s" % LEVEL_LABELS[cur - 1]
			_ring_state_lbls[rid].add_theme_color_override("font_color", COL_GOLD if bool(m["all_ok"]) else COL_TEAL)
		if _ring_btns.has(rid):
			var arr: Array = _ring_btns[rid] as Array
			for idx: int in range(arr.size()):
				var b: Button = arr[idx] as Button
				var active: bool = (idx + 1 == cur)
				b.modulate = Color(1.08, 1.04, 0.92, 1.0) if active else Color(0.76, 0.84, 0.84, 0.86)
	if _ring_canvas != null:
		_ring_canvas.set_state(_rings, m)


func _process(delta: float) -> void:
	if not visible:
		return
	if _pulse > 0.0:
		_pulse = maxf(0.0, _pulse - delta * 2.2)
		if _flash_rect != null:
			_flash_rect.color.a = _pulse * 0.22
	if _ring_canvas != null:
		_ring_canvas.step_anim(delta)


func _close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close()


class _BeaconRingCanvas extends Control:
	var _rings: Dictionary = { "P": 1, "N": 4, "G": 4 }
	var _metrics: Dictionary = {}
	var _t: float = 0.0

	func set_state(r: Dictionary, m: Dictionary) -> void:
		_rings = r.duplicate(true)
		_metrics = m.duplicate(true)
		queue_redraw()

	func step_anim(dt: float) -> void:
		_t += dt
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		if sz.x <= 10.0 or sz.y <= 10.0:
			return
		var bg: Color = Color(0.014, 0.038, 0.044, 1.0)
		draw_rect(Rect2(Vector2.ZERO, sz), bg, true)
		var all_ok: bool = bool(_metrics.get("all_ok", false))
		var cx: float = sz.x * 0.5
		var cy: float = sz.y * 0.52
		var p_n: int = int(_rings.get("P", 1))
		var n_n: int = int(_rings.get("N", 4))
		var g_n: int = int(_rings.get("G", 4))
		var radii: Array[float] = [20.0 + float(p_n) * 7.5, 16.0 + float(n_n) * 6.0, 12.0 + float(g_n) * 5.0]
		var cols: Array[Color] = [
			Color("#34D399") if bool(_metrics.get("h1_ok", false)) else Color("#5EC7A8"),
			Color("#F0C975") if bool(_metrics.get("h2_ok", false)) else Color("#D4A853"),
			Color("#6EE7B7") if bool(_metrics.get("h3_ok", false)) else Color("#F5A664"),
		]
		for i: int in range(3):
			var r: float = radii[i]
			var c: Color = cols[i]
			draw_arc(Vector2(cx, cy), r, 0.0, TAU, 48, Color(c.r, c.g, c.b, 0.85), 2.2, true)
			var ang: float = _t * (0.45 + float(i) * 0.28) * (1.0 if i % 2 == 0 else -1.0)
			var dot: Vector2 = Vector2(cx + cos(ang) * r, cy + sin(ang) * r)
			draw_circle(dot, 4.2, c)
		# Warm golden gate rays when aligned
		var ray_col: Color = Color(0.96, 0.84, 0.48, 0.45 if all_ok else 0.14)
		for k: int in range(12):
			var a: float = float(k) * (TAU / 12.0) + _t * 0.15
			var p0: Vector2 = Vector2(cx + cos(a) * 14.0, cy + sin(a) * 14.0)
			var p1: Vector2 = Vector2(cx + cos(a) * (54.0 if all_ok else 32.0), cy + sin(a) * (54.0 if all_ok else 32.0))
			draw_line(p0, p1, ray_col, 1.5, true)
		# Side wing waveforms symbolizing all-hands gate opening
		for side: int in [-1, 1]:
			var pts: PackedVector2Array = PackedVector2Array()
			for s: int in range(24):
				var frac: float = float(s) / 23.0
				var px: float = cx + float(side) * (76.0 + frac * (sz.x * 0.40))
				var amp: float = (18.0 if all_ok else 8.0 + float(p_n) * 2.2) * (1.0 - frac * 0.45)
				var py: float = cy + sin(frac * 8.0 - _t * 2.4 + float(n_n)) * amp
				pts.append(Vector2(px, py))
			draw_polyline(pts, Color("#34D399") if all_ok else Color("#5EC7A8"), 2.0, true)
