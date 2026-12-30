class_name VenusValvePuzzleUI
extends Control

## 第二章金星《熔压》· 三阀配平站（黄铜/铸铁工业面板）
## 4 档耦合阀门（0=闭, 1=低流, 2=半开, 3=全开），初始：A=0, B=3, C=0 -> [22, 69, 67]
## 唯一落入 50 ± 2 的平衡解：A=3(全开), B=1(低流), C=2(半开) -> [50, 50, 50]

signal puzzle_solved(result: Dictionary)
signal closed
signal valve_clicked_sfx
signal steam_hiss_sfx

const START_VALVES: Dictionary = { "A": 0, "B": 3, "C": 0 }
const TARGET_VALVES: Dictionary = { "A": 3, "B": 1, "C": 2 }
const STATE_LABELS: Array[String] = ["闭", "低流", "半开", "全开"]
const VALVE_ORDER: Array[String] = ["A", "B", "C"]
const VALVE_TITLES: Dictionary = {
	"A": "阀 A · 主进压阀",
	"B": "阀 B · 旁通平衡阀",
	"C": "阀 C · 高压泄流阀",
}
const GAUGE_LABELS: Array[String] = ["左管 · α", "中管 · β", "右管 · γ"]

var _state: PrologueStateManager = null
var _valves: Dictionary = { "A": 0, "B": 3, "C": 0 }
var _error_count: int = 0
var _steam_flash: float = 0.0

var _dial_controls: Array[_AnalogDial] = []
var _gauge_bars: Array[ProgressBar] = []
var _gauge_pills: Array[Label] = []
var _valve_btns: Dictionary = {} # valve_id -> Array[Button]
var _valve_state_lbls: Dictionary[String, Label] = {}
var _status_lbl: Label = null
var _steam_rect: ColorRect = null
var _confirm_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.025, 0.018, 0.010, 0.84)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(820.0, 560.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.090, 0.068, 0.042, 0.98), Color("#E0B04A"), 2, 10, 26, 20)
	)
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	# Header
	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title: Label = Label.new()
	title.text = "压力阀廊 · 三阀配平站"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#F5D37E"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：三只表盘均处于 50 ± 2（绿灯锁定）"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#D8C398"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Clue banner
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.055, 0.042, 0.025, 0.94), Color("#B88934"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "管网耦合说明：调大阀 A 推升 α/β 并分流 γ；调大阀 B 推升 β/γ 并泄放 α；调大阀 C 抬升 γ 并降压 α/β。观察表盘联动并配平三管。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F3D58D"))
	clue_box.add_child(clue_lbl)

	# Three analog pressure dials + numeric bars
	var dials_hb: HBoxContainer = HBoxContainer.new()
	dials_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	dials_hb.add_theme_constant_override("separation", 24)
	vb.add_child(dials_hb)

	_dial_controls.clear()
	_gauge_bars.clear()
	_gauge_pills.clear()
	for i: int in range(3):
		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(226.0, 178.0)
		card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.052, 0.040, 0.028, 0.96), Color("#8B6930"), 1, 8, 12, 10)
		)
		dials_hb.add_child(card)

		var cvb: VBoxContainer = VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 6)
		card.add_child(cvb)

		var gname: Label = Label.new()
		gname.text = GAUGE_LABELS[i]
		gname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gname.add_theme_font_size_override("font_size", 13)
		gname.add_theme_color_override("font_color", Color("#E8CE96"))
		cvb.add_child(gname)

		var dial: _AnalogDial = _AnalogDial.new()
		dial.custom_minimum_size = Vector2(180.0, 96.0)
		cvb.add_child(dial)
		_dial_controls.append(dial)

		var bar: ProgressBar = ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(188.0, 12.0)
		bar.add_theme_stylebox_override("background", PrologueTheme.make_button(Color("#1A130B"), Color("#6E542B"), 4, 0, 0))
		cvb.add_child(bar)
		_gauge_bars.append(bar)

		var pill: Label = Label.new()
		pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pill.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		pill.add_theme_font_size_override("font_size", 13)
		cvb.add_child(pill)
		_gauge_pills.append(pill)

	# Three valve control rows
	var valves_vb: VBoxContainer = VBoxContainer.new()
	valves_vb.add_theme_constant_override("separation", 8)
	vb.add_child(valves_vb)

	_valve_btns.clear()
	_valve_state_lbls.clear()
	for vid: String in VALVE_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.068, 0.052, 0.032, 0.94), Color("#7D5F2C"), 1, 6, 14, 8)
		)
		valves_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 12)
		row_panel.add_child(rhb)

		var vtitle: Label = Label.new()
		vtitle.text = str(VALVE_TITLES[vid])
		vtitle.custom_minimum_size = Vector2(190.0, 0.0)
		vtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		vtitle.add_theme_font_size_override("font_size", 15)
		vtitle.add_theme_color_override("font_color", Color("#F0D395"))
		rhb.add_child(vtitle)

		var btn_arr: Array[Button] = []
		for sv: int in range(STATE_LABELS.size()):
			var b: Button = Button.new()
			b.text = STATE_LABELS[sv]
			b.custom_minimum_size = Vector2(92.0, 36.0)
			var vid_cap: String = vid
			var sv_cap: int = sv
			b.pressed.connect(func() -> void: set_valve(vid_cap, sv_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_valve_btns[vid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(120.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color("#D8C398"))
		rhb.add_child(st_lbl)
		_valve_state_lbls[vid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "当前三管压力失衡。观察耦合表盘变化，配平至 50 ± 2 bar 后点击「排气确认」。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 14)
	_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	vb.add_child(_status_lbl)

	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var reset_btn: Button = Button.new()
	reset_btn.text = "重置"
	reset_btn.custom_minimum_size = Vector2(116.0, 40.0)
	reset_btn.pressed.connect(reset_valves)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmVentButton"
	_confirm_btn.text = "排气确认"
	_confirm_btn.custom_minimum_size = Vector2(156.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_vent)
	foot.add_child(_confirm_btn)

	# Steam feedback flash overlay (non-blocking)
	_steam_rect = ColorRect.new()
	_steam_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_steam_rect.color = Color(0.96, 0.86, 0.66, 0.0)
	_steam_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_steam_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_steam_flash = 0.0
	if _state != null and _state.is_flag_true("ch2_valves_balanced"):
		_valves = TARGET_VALVES.duplicate(true)
		_status_lbl.text = "三阀已配平，压力控制室保持解锁。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_valves = START_VALVES.duplicate(true)
		_status_lbl.text = "当前三管压力失衡。观察耦合表盘变化，配平至 50 ± 2 bar 后点击「排气确认」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()
	visible = true


func set_valve(valve_id: String, state_val: int) -> void:
	if not VALVE_ORDER.has(valve_id):
		return
	_valves[valve_id] = clampi(state_val, 0, STATE_LABELS.size() - 1)
	valve_clicked_sfx.emit()
	if _status_lbl != null and not is_balanced():
		_status_lbl.text = "阀门档位已联动更新。确认三只表盘同步落入 50 ± 2 bar 后再点击「排气确认」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()


func get_valve_state(valve_id: String) -> int:
	return int(_valves.get(valve_id, 0))


func get_gauges() -> Array[int]:
	return PrologueStateManager.compute_venus_valve_gauges(
		int(_valves.get("A", 0)),
		int(_valves.get("B", 3)),
		int(_valves.get("C", 0))
	)


func is_balanced() -> bool:
	for g: int in get_gauges():
		if g < 48 or g > 52:
			return false
	return true


func reset_valves() -> void:
	_valves = START_VALVES.duplicate(true)
	if _status_lbl != null:
		_status_lbl.text = "阀门已复位至初始工况。"
		_status_lbl.add_theme_color_override("font_color", Color("#D8C398"))
	_refresh_visuals()


func confirm_vent() -> Dictionary:
	if _state == null:
		return { "ok": false, "solved": false, "reason": "no_state" }
	var cur_gauges: Array[int] = get_gauges()
	var res: Dictionary = _state.solve_venus_valves(_valves)
	if bool(res.get("ok", false)):
		_status_lbl.text = "排气完成！三只表盘锁定在 50 ± 2，压力控制室已解锁。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		_refresh_visuals()
		visible = false
		puzzle_solved.emit(res)
	else:
		_error_count += 1
		_steam_flash = 0.42
		steam_hiss_sfx.emit()
		var diag_parts: Array[String] = []
		var gnames: Array[String] = ["左管 α", "中管 β", "右管 γ"]
		for gi: int in range(3):
			if cur_gauges[gi] < 48:
				diag_parts.append("%s 欠压(%d)" % [gnames[gi], cur_gauges[gi]])
			elif cur_gauges[gi] > 52:
				diag_parts.append("%s 过压(%d)" % [gnames[gi], cur_gauges[gi]])
		_status_lbl.text = "安全阀喷汽告警：%s。请结合管网耦合方向重新配平（可随时点重置）。" % "、".join(diag_parts)
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
		_refresh_visuals()
	return res


func _refresh_visuals() -> void:
	if _dial_controls.size() < 3:
		return
	var gauges: Array[int] = get_gauges()
	for i: int in range(3):
		var g: int = gauges[i]
		var locked: bool = (g >= 48 and g <= 52)
		_dial_controls[i].set_reading(g, locked)
		var bar: ProgressBar = _gauge_bars[i]
		bar.value = float(g)
		var fill_col: Color = PrologueTheme.COL_GREEN if locked else (Color("#E0B04A") if absi(g - 50) <= 15 else PrologueTheme.COL_RED)
		bar.add_theme_stylebox_override("fill", PrologueTheme.make_button(fill_col, fill_col.lightened(0.2), 4, 0, 0))
		var pill: Label = _gauge_pills[i]
		pill.text = "%d bar · %s" % [g, "锁定 ✓" if locked else "未平衡"]
		pill.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if locked else Color("#E8C47B"))

	for vid: String in VALVE_ORDER:
		var cur_sv: int = int(_valves.get(vid, 0))
		var btn_arr: Array = _valve_btns.get(vid, []) as Array
		for sv: int in range(btn_arr.size()):
			var b: Button = btn_arr[sv] as Button
			var active: bool = (sv == cur_sv)
			var bg: Color = Color("#8A5F22") if active else Color("#241B10")
			var bg_hov: Color = Color("#9F6F28") if active else Color("#352717")
			var bd: Color = Color("#FFE08A") if active else Color("#6E542B")
			var sb_norm: StyleBoxFlat = PrologueTheme.make_button(bg, bd, 6, 12, 6)
			var sb_hov: StyleBoxFlat = PrologueTheme.make_button(bg_hov, bd, 6, 12, 6)
			var sb_foc: StyleBoxFlat = PrologueTheme.make_button(bg, Color("#FFF0B8") if active else Color("#A57E3E"), 6, 12, 6)
			b.add_theme_stylebox_override("normal", sb_norm)
			b.add_theme_stylebox_override("hover", sb_hov)
			b.add_theme_stylebox_override("pressed", sb_hov)
			b.add_theme_stylebox_override("focus", sb_foc)
			var txt_col: Color = Color("#FFF8E1") if active else Color("#BCA479")
			b.add_theme_color_override("font_color", txt_col)
			b.add_theme_color_override("font_hover_color", txt_col)
			b.add_theme_color_override("font_pressed_color", txt_col)
			b.add_theme_color_override("font_focus_color", txt_col)
		if _valve_state_lbls.has(vid):
			_valve_state_lbls[vid].text = "当前：%s" % STATE_LABELS[cur_sv]

	if _status_lbl != null and is_balanced():
		if _state != null and _state.is_flag_true("ch2_valves_balanced"):
			_status_lbl.text = "三阀已配平，压力控制室保持解锁。"
		else:
			_status_lbl.text = "三管气压已配平（50 bar 锁定），请点击「排气确认」开启控制室！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)


func _process(delta: float) -> void:
	if _steam_flash > 0.0:
		_steam_flash = maxf(0.0, _steam_flash - delta * 1.4)
		if _steam_rect != null:
			_steam_rect.color = Color(0.96, 0.86, 0.66, _steam_flash * 0.62)
	elif _steam_rect != null and _steam_rect.color.a > 0.0:
		_steam_rect.color = Color(0.96, 0.86, 0.66, 0.0)


func _close() -> void:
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


class _AnalogDial extends Control:

	var _value: int = 50
	var _locked: bool = false

	func set_reading(val: int, locked: bool) -> void:
		_value = clampi(val, 0, 100)
		_locked = locked
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 10.0 else 180.0
		var h: float = size.y if size.y > 10.0 else 96.0
		var c: Vector2 = Vector2(w * 0.5, h * 0.84)
		var r: float = minf(w * 0.40, h * 0.72)
		# Brass bezel backing
		draw_arc(c, r + 4.0, PI, TAU, 36, Color("#B88934"), 3.0, true)
		draw_arc(c, r, PI, TAU, 36, Color("#3A2B18"), 10.0, true)
		# Green target zone (48..52)
		var a0: float = PI + (46.0 / 100.0) * PI
		var a1: float = PI + (54.0 / 100.0) * PI
		draw_arc(c, r, a0, a1, 16, Color("#34D399"), 10.0, true)
		# Ticks
		for t: int in range(0, 101, 10):
			var ang: float = PI + (float(t) / 100.0) * PI
			var dir: Vector2 = Vector2(cos(ang), sin(ang))
			draw_line(c + dir * (r - 12.0), c + dir * (r - 4.0), Color("#E8CE96"), 2.0 if t % 50 == 0 else 1.2)
		# Needle
		var nang: float = PI + (float(_value) / 100.0) * PI
		var tip: Vector2 = c + Vector2(cos(nang), sin(nang)) * (r - 10.0)
		var ncol: Color = Color("#34D399") if _locked else Color("#EF6C5A")
		draw_line(c, tip, ncol, 3.0, true)
		draw_circle(c, 6.0, Color("#D4A853"))
		draw_circle(c, 3.0, ncol)
