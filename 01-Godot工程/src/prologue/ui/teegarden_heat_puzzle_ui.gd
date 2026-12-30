class_name TeegardenHeatPuzzleUI
extends Control

## 第五章 蒂加登星 b《灼缘》· 热交换回路三联阀控制台
## 初始：HF=1, CL=1, BP=4（热力回路失衡）
## 唯一稳态解：HF=4, CL=3, BP=2 -> [50, 50, 50]（三管同步落入绿色稳态区 50 ± 2）
## 统一暖黄铜 focus/hover/normal 按钮风格，三根联动温度梯度柱，即时已解状态更新，超温喷汽警告可无限重试。

signal puzzle_solved(result: Dictionary)
signal closed
signal valve_adjusted_sfx
signal steam_overheat_sfx
signal loop_stabilized_sfx

const START_VALVES: Dictionary = { "HF": 1, "CL": 1, "BP": 4 }
const TARGET_VALVES: Dictionary = { "HF": 4, "CL": 3, "BP": 2 }
const VALVE_ORDER: Array[String] = ["HF", "CL", "BP"]
const VALVE_TITLES: Dictionary = {
	"HF": "高热进流阀 (HF)",
	"CL": "冷却回流阀 (CL)",
	"BP": "旁通泄压阀 (BP)",
}
const GAUGE_LABELS: Array[String] = ["核心炉温 · α", "冷却塔温 · β", "旁路温差 · γ"]

var _state: PrologueStateManager = null
var _valves: Dictionary = { "HF": 1, "CL": 1, "BP": 4 }
var _error_count: int = 0
var _steam_flash: float = 0.0

var _temp_bars: Array[_ThermalColumn] = []
var _temp_pills: Array[Label] = []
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
	dim.color = Color(0.028, 0.016, 0.012, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(850.0, 585.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.088, 0.056, 0.038, 0.98), Color("#E09B4A"), 2, 10, 26, 20)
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
	title.text = "旧热力站 T-1 · 热交换回路控制台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#F5D37E"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调节三联冷却阀门（1–4 档），使三根温度梯度柱同时稳定在绿色安全区（50 ± 2）"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#E4C9A4"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Clue banner
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.052, 0.034, 0.024, 0.94), Color("#B88934"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "热力学耦合原理：调高 HF 升 α/γ 而降 β；调高 CL 降 α 而升 β/γ；调高 BP 升 α/β 而骤降 γ。观察三柱联动并配平至 50 ± 2°。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F3D58D"))
	clue_box.add_child(clue_lbl)

	# Three linked temperature gradient columns
	var gauges_hb: HBoxContainer = HBoxContainer.new()
	gauges_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	gauges_hb.add_theme_constant_override("separation", 22)
	vb.add_child(gauges_hb)

	_temp_bars.clear()
	_temp_pills.clear()
	for i: int in range(3):
		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(236.0, 174.0)
		card.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.048, 0.032, 0.024, 0.96), Color("#8B6930"), 1, 8, 12, 10)
		)
		gauges_hb.add_child(card)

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

		var col_viz: _ThermalColumn = _ThermalColumn.new()
		col_viz.custom_minimum_size = Vector2(196.0, 106.0)
		cvb.add_child(col_viz)
		_temp_bars.append(col_viz)

		var pill: Label = Label.new()
		pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pill.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		pill.add_theme_font_size_override("font_size", 13)
		cvb.add_child(pill)
		_temp_pills.append(pill)

	# Three valve control rows (1..4)
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_valve_btns.clear()
	_valve_state_lbls.clear()
	for vid: String in VALVE_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.064, 0.044, 0.030, 0.94), Color("#7D5F2C"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var vtitle: Label = Label.new()
		vtitle.text = str(VALVE_TITLES[vid])
		vtitle.custom_minimum_size = Vector2(178.0, 0.0)
		vtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		vtitle.add_theme_font_size_override("font_size", 15)
		vtitle.add_theme_color_override("font_color", Color("#F0D395"))
		rhb.add_child(vtitle)

		var btn_arr: Array[Button] = []
		for lv: int in range(1, 5):
			var b: Button = Button.new()
			b.text = "%d 档" % lv
			b.custom_minimum_size = Vector2(96.0, 36.0)
			var vid_cap: String = vid
			var lv_cap: int = lv
			b.pressed.connect(func() -> void: set_valve(vid_cap, lv_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_valve_btns[vid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(96.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color("#D8C398"))
		rhb.add_child(st_lbl)
		_valve_state_lbls[vid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "热交换回路过热失衡。调整三联阀门档位后点击「合闸稳压」。"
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
	_confirm_btn.name = "ConfirmLoopButton"
	_confirm_btn.text = "合闸稳压"
	_confirm_btn.custom_minimum_size = Vector2(160.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_loop)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.98, 0.42, 0.18, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_steam_flash = 0.0
	if _state != null and _state.is_flag_true("ch5_heat_loop_solved"):
		_valves = TARGET_VALVES.duplicate(true)
		_status_lbl.text = "热交换回路已稳定（绿区锁定），控制室冷却管网保持开启。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_valves = START_VALVES.duplicate(true)
		_status_lbl.text = "热交换回路过热失衡。调整三联阀门档位后点击「合闸稳压」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()
	visible = true


func set_valve(valve_id: String, level: int) -> void:
	if not VALVE_ORDER.has(valve_id):
		return
	_valves[valve_id] = clampi(level, 1, 4)
	valve_adjusted_sfx.emit()
	if _status_lbl != null and not is_stabilized():
		_status_lbl.text = "阀门档位已联动更新。三根温度柱同时落入绿区（50 ± 2）后点击「合闸稳压」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()


func get_valve_level(valve_id: String) -> int:
	return int(_valves.get(valve_id, 1))


func get_temperatures() -> Array[int]:
	return PrologueStateManager.compute_teegarden_heat_temps(
		int(_valves.get("HF", 1)),
		int(_valves.get("CL", 1)),
		int(_valves.get("BP", 4))
	)


func is_stabilized() -> bool:
	for t: int in get_temperatures():
		if t < 48 or t > 52:
			return false
	return true


func reset_valves() -> void:
	_valves = START_VALVES.duplicate(true)
	if _status_lbl != null:
		_status_lbl.text = "三联阀门已复位至初始工况。"
		_status_lbl.add_theme_color_override("font_color", Color("#D8C398"))
	_refresh_visuals()


func confirm_loop() -> Dictionary:
	if _state == null:
		return { "ok": false, "solved": false, "reason": "no_state" }
	var cur_temps: Array[int] = get_temperatures()
	var res: Dictionary = _state.solve_teegarden_heat_loop(_valves)
	if bool(res.get("ok", false)):
		loop_stabilized_sfx.emit()
		_status_lbl.text = "热交换回路稳定合闸！三柱绿灯锁定，控制室冷却管网已开启！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		_refresh_visuals()
		visible = false
		puzzle_solved.emit(res)
	else:
		_error_count += 1
		_steam_flash = 0.45
		steam_overheat_sfx.emit()
		var diag: Array[String] = []
		var cnames: Array[String] = ["核心炉温 α", "冷却塔温 β", "旁路温差 γ"]
		for ci: int in range(3):
			if cur_temps[ci] > 52:
				diag.append("%s 过高(%d°)" % [cnames[ci], cur_temps[ci]])
			elif cur_temps[ci] < 48:
				diag.append("%s 偏低(%d°)" % [cnames[ci], cur_temps[ci]])
		_status_lbl.text = "安全阀喷汽告警：%s。请结合热力学耦合方向重新配平。" % "、".join(diag)
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
		_refresh_visuals()
	return res


func _refresh_visuals() -> void:
	if _temp_bars.size() < 3:
		return
	var temps: Array[int] = get_temperatures()
	for i: int in range(3):
		var tv: int = temps[i]
		var locked: bool = (tv >= 48 and tv <= 52)
		_temp_bars[i].set_reading(tv, locked)
		var pill: Label = _temp_pills[i]
		var status_str: String = "稳态 ✓" if locked else ("过热！" if tv > 65 else ("偏冷" if tv < 35 else "偏移"))
		pill.text = "%d° · %s" % [tv, status_str]
		pill.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if locked else (PrologueTheme.COL_RED if tv > 65 else Color("#E8C47B")))

	for vid: String in VALVE_ORDER:
		var cur_lv: int = int(_valves.get(vid, 1))
		var btn_arr: Array = _valve_btns.get(vid, []) as Array
		for i: int in range(btn_arr.size()):
			var b: Button = btn_arr[i] as Button
			var active: bool = ((i + 1) == cur_lv)
			var bg: Color = Color("#8A5F22") if active else Color("#241911")
			var bg_hov: Color = Color("#9F6F28") if active else Color("#352418")
			var bd: Color = Color("#FFE08A") if active else Color("#6E542B")
			var sb_norm: StyleBoxFlat = PrologueTheme.make_button(bg, bd, 6, 10, 6)
			var sb_hov: StyleBoxFlat = PrologueTheme.make_button(bg_hov, bd, 6, 10, 6)
			var sb_foc: StyleBoxFlat = PrologueTheme.make_button(bg, Color("#FFF0B8") if active else Color("#A57E3E"), 6, 10, 6)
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
			_valve_state_lbls[vid].text = "当前：%d 档" % cur_lv

	if _status_lbl != null and is_stabilized():
		if _state != null and _state.is_flag_true("ch5_heat_loop_solved"):
			_status_lbl.text = "热交换回路已稳定（绿区锁定），控制室冷却管网保持开启。"
		else:
			_status_lbl.text = "三根温度梯度柱已全部落入绿色稳态区（50 ± 2），请点击「合闸稳压」！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)


func _process(delta: float) -> void:
	if _steam_flash > 0.0:
		_steam_flash = maxf(0.0, _steam_flash - delta * 1.4)
		if _flash_rect != null:
			_flash_rect.color = Color(0.98, 0.42, 0.18, _steam_flash * 0.50)
	elif _flash_rect != null and _flash_rect.color.a > 0.0:
		_flash_rect.color = Color(0.98, 0.42, 0.18, 0.0)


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


class _ThermalColumn extends Control:

	var _value: int = 50
	var _locked: bool = false

	func set_reading(val: int, locked: bool) -> void:
		_value = clampi(val, 0, 100)
		_locked = locked
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 20.0 else 196.0
		var h: float = size.y if size.y > 20.0 else 106.0
		# Dark industrial housing
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.035, 0.025, 0.020, 0.92))
		var pad_x: float = 18.0
		var bar_w: float = w - pad_x * 2.0
		var bar_y: float = h * 0.36
		var bar_h: float = 28.0
		# Track background
		draw_rect(Rect2(pad_x, bar_y, bar_w, bar_h), Color("#1C130E"))
		# Cold / green safe / hot gradient bands
		draw_rect(Rect2(pad_x, bar_y, bar_w * 0.46, bar_h), Color(0.18, 0.40, 0.62, 0.25))
		draw_rect(Rect2(pad_x + bar_w * 0.46, bar_y, bar_w * 0.08, bar_h), Color(0.20, 0.83, 0.60, 0.46))
		draw_rect(Rect2(pad_x + bar_w * 0.54, bar_y, bar_w * 0.46, bar_h), Color(0.92, 0.34, 0.18, 0.25))
		# Active fill
		var fill_w: float = bar_w * (float(_value) / 100.0)
		var fill_col: Color = Color("#34D399") if _locked else (Color("#EF5A3C") if _value > 65 else (Color("#5CA8E6") if _value < 35 else Color("#E0B04A")))
		draw_rect(Rect2(pad_x, bar_y + 4.0, maxf(4.0, fill_w), bar_h - 8.0), fill_col)
		# Brass frame & safe zone markers
		draw_rect(Rect2(pad_x, bar_y, bar_w, bar_h), Color("#B88934"), false, 1.8)
		var gx0: float = pad_x + bar_w * 0.48
		var gx1: float = pad_x + bar_w * 0.52
		draw_line(Vector2(gx0, bar_y - 8.0), Vector2(gx0, bar_y + bar_h + 8.0), Color("#34D399"), 1.6)
		draw_line(Vector2(gx1, bar_y - 8.0), Vector2(gx1, bar_y + bar_h + 8.0), Color("#34D399"), 1.6)
		# Pointer triangle
		var px: float = pad_x + fill_w
		var tri: PackedVector2Array = PackedVector2Array([
			Vector2(px, bar_y - 2.0),
			Vector2(px - 6.0, bar_y - 12.0),
			Vector2(px + 6.0, bar_y - 12.0),
		])
		draw_colored_polygon(tri, Color("#FFF3CC") if _locked else fill_col)
