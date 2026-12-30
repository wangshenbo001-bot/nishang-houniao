class_name TaucetiBallisticPuzzleUI
extends Control

## 第四章 Tau Ceti e《碎环》· 碎环弹道三偏转器定向控制台
## 4 档弹道偏角（1档 15°, 2档 30°, 3档 45°, 4档 60°）
## 初始：D1=1, D2=4, D3=1；唯一全贯通解：D1=3, D2=2, D3=4
## 统一暖黄铜 focus/hover/normal 按钮风格，实时质量探针轨道预览与贯通进度条，可无限重试不卡死。

signal puzzle_solved(result: Dictionary)
signal closed
signal deflector_rotated_sfx
signal probe_launch_sfx
signal probe_ricochet_sfx

const START_DEFLECTORS: Dictionary = { "D1": 1, "D2": 4, "D3": 1 }
const TARGET_DEFLECTORS: Dictionary = { "D1": 3, "D2": 2, "D3": 4 }
const ANGLE_LABELS: Array[String] = ["1档 15°", "2档 30°", "3档 45°", "4档 60°"]
const DEFLECTOR_ORDER: Array[String] = ["D1", "D2", "D3"]
const DEFLECTOR_TITLES: Dictionary = {
	"D1": "偏转器 1 · 外环切入炮",
	"D2": "偏转器 2 · 中继折流炮",
	"D3": "偏转器 3 · 下降走廊校准炮",
}

var _state: PrologueStateManager = null
var _deflectors: Dictionary = { "D1": 1, "D2": 4, "D3": 1 }
var _error_count: int = 0
var _ricochet_flash: float = 0.0

var _traj_canvas: _TrajectoryPreviewCanvas = null
var _clear_bar: ProgressBar = null
var _clear_lbl: Label = null
var _defl_btns: Dictionary = {}
var _defl_state_lbls: Dictionary[String, Label] = {}
var _status_lbl: Label = null
var _flash_rect: ColorRect = null
var _launch_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.015, 0.022, 0.032, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(840.0, 575.0)
	panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.048, 0.058, 0.074, 0.98), Color("#58A6FF"), 2, 10, 26, 20)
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
	title.text = "旧轨道弹射站 · 碎环弹道控制台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#F5D37E"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：调校三台偏转器角度，令质量探针一发贯通 3 处碎屑堵塞点并劈开下降走廊"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#C8D8E6"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Clue banner
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.036, 0.048, 0.062, 0.94), Color("#B88934"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "轨道弹道测绘：外环岩核位于上象限，中继堵点沉在下象限，末端走廊需大仰角拉起。根据试射偏航遥测逐级校准。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F3D58D"))
	clue_box.add_child(clue_lbl)

	# Trajectory preview + clearance progress bar
	var preview_card: PanelContainer = PanelContainer.new()
	preview_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.026, 0.034, 0.048, 0.96), Color("#6E5A36"), 1, 8, 14, 10)
	)
	vb.add_child(preview_card)

	var pvb: VBoxContainer = VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 8)
	preview_card.add_child(pvb)

	_traj_canvas = _TrajectoryPreviewCanvas.new()
	_traj_canvas.custom_minimum_size = Vector2(760.0, 134.0)
	pvb.add_child(_traj_canvas)

	var clear_hb: HBoxContainer = HBoxContainer.new()
	clear_hb.add_theme_constant_override("separation", 12)
	pvb.add_child(clear_hb)

	var c_cap: Label = Label.new()
	c_cap.text = "碎屑堵塞贯通度"
	c_cap.add_theme_font_size_override("font_size", 13)
	c_cap.add_theme_color_override("font_color", Color("#E8CE96"))
	clear_hb.add_child(c_cap)

	_clear_bar = ProgressBar.new()
	_clear_bar.min_value = 0.0
	_clear_bar.max_value = 3.0
	_clear_bar.show_percentage = false
	_clear_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clear_bar.custom_minimum_size = Vector2(360.0, 14.0)
	_clear_bar.add_theme_stylebox_override("background", PrologueTheme.make_button(Color("#121820"), Color("#6E542B"), 4, 0, 0))
	clear_hb.add_child(_clear_bar)

	_clear_lbl = Label.new()
	_clear_lbl.custom_minimum_size = Vector2(180.0, 0.0)
	_clear_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clear_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_clear_lbl.add_theme_font_size_override("font_size", 13)
	clear_hb.add_child(_clear_lbl)

	# Three deflector control rows
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_defl_btns.clear()
	_defl_state_lbls.clear()
	for did: String in DEFLECTOR_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.052, 0.062, 0.076, 0.94), Color("#7D5F2C"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var dtitle: Label = Label.new()
		dtitle.text = str(DEFLECTOR_TITLES[did])
		dtitle.custom_minimum_size = Vector2(215.0, 0.0)
		dtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		dtitle.add_theme_font_size_override("font_size", 15)
		dtitle.add_theme_color_override("font_color", Color("#F0D395"))
		rhb.add_child(dtitle)

		var btn_arr: Array[Button] = []
		for av: int in range(1, ANGLE_LABELS.size() + 1):
			var b: Button = Button.new()
			b.text = ANGLE_LABELS[av - 1]
			b.custom_minimum_size = Vector2(92.0, 36.0)
			var did_cap: String = did
			var av_cap: int = av
			b.pressed.connect(func() -> void: set_deflector(did_cap, av_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_defl_btns[did] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(110.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color("#D8C398"))
		rhb.add_child(st_lbl)
		_defl_state_lbls[did] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "下降走廊被碎屑锁死。调整三台偏转器后点击「发射质量探针」。"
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
	reset_btn.pressed.connect(reset_deflectors)
	foot.add_child(reset_btn)

	_launch_btn = Button.new()
	_launch_btn.name = "LaunchProbeButton"
	_launch_btn.text = "发射质量探针"
	_launch_btn.custom_minimum_size = Vector2(168.0, 40.0)
	PrologueTheme.style_primary_button(_launch_btn)
	_launch_btn.pressed.connect(confirm_launch)
	foot.add_child(_launch_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.95, 0.52, 0.24, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_ricochet_flash = 0.0
	if _state != null and _state.is_flag_true("ch4_ballistic_solved"):
		_deflectors = TARGET_DEFLECTORS.duplicate(true)
		_status_lbl.text = "弹道已贯通！3 处碎屑堵塞点已清除，下降走廊维持开启。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_deflectors = START_DEFLECTORS.duplicate(true)
		_status_lbl.text = "下降走廊被碎屑锁死。调整三台偏转器后点击「发射质量探针」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()
	visible = true


func set_deflector(defl_id: String, setting_idx: int) -> void:
	if not DEFLECTOR_ORDER.has(defl_id):
		return
	_deflectors[defl_id] = clampi(setting_idx, 1, ANGLE_LABELS.size())
	deflector_rotated_sfx.emit()
	if _status_lbl != null and not is_aligned():
		_status_lbl.text = "偏转器角度已调整。试射质量探针以获取弹道遥测反馈。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()


func get_deflector_setting(defl_id: String) -> int:
	return int(_deflectors.get(defl_id, 1))


func compute_cleared_count() -> int:
	return PrologueStateManager.compute_tauceti_ballistic_hits(
		int(_deflectors.get("D1", 1)),
		int(_deflectors.get("D2", 4)),
		int(_deflectors.get("D3", 1))
	)


func is_aligned() -> bool:
	return (
		int(_deflectors.get("D1", 0)) == int(TARGET_DEFLECTORS["D1"])
		and int(_deflectors.get("D2", 0)) == int(TARGET_DEFLECTORS["D2"])
		and int(_deflectors.get("D3", 0)) == int(TARGET_DEFLECTORS["D3"])
	)


func reset_deflectors() -> void:
	_deflectors = START_DEFLECTORS.duplicate(true)
	if _status_lbl != null:
		_status_lbl.text = "三台偏转器已复位至初始角度。"
		_status_lbl.add_theme_color_override("font_color", Color("#D8C398"))
	_refresh_visuals()


func confirm_launch() -> Dictionary:
	if _state == null:
		return { "ok": false, "solved": false, "reason": "no_state" }
	var res: Dictionary = _state.solve_tauceti_ballistic(_deflectors)
	if bool(res.get("ok", false)):
		probe_launch_sfx.emit()
		_status_lbl.text = "质量探针命中全部 3 处碎屑堵塞点！下降走廊已劈开！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		_refresh_visuals()
		visible = false
		puzzle_solved.emit(res)
	else:
		_error_count += 1
		_ricochet_flash = 0.45
		probe_ricochet_sfx.emit()
		var d1: int = int(_deflectors.get("D1", 1))
		var d2: int = int(_deflectors.get("D2", 4))
		var d3: int = int(_deflectors.get("D3", 1))
		if d1 != int(TARGET_DEFLECTORS["D1"]):
			var dir1: String = "仰角偏低，探针从外环岩核下方擦飞" if d1 < int(TARGET_DEFLECTORS["D1"]) else "仰角过高，探针越过外环岩核顶缘"
			_status_lbl.text = "遥测回传 [第 1 级偏航]：偏转器 1 %s。" % dir1
		elif d2 != int(TARGET_DEFLECTORS["D2"]):
			var dir2: String = "折流角偏小，探针提前坠入外缘暗区" if d2 < int(TARGET_DEFLECTORS["D2"]) else "折流角偏大，探针越过下象限中继岩团"
			_status_lbl.text = "遥测回传 [第 2 级偏航]：已击穿外环，但偏转器 2 %s。" % dir2
		else:
			_status_lbl.text = "遥测回传 [第 3 级偏航]：已贯通前两级，但偏转器 3 仰角不足，未能拉起击中下降走廊岩堵。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
		_refresh_visuals()
	return res


func _refresh_visuals() -> void:
	if _traj_canvas == null:
		return
	var d1: int = int(_deflectors.get("D1", 1))
	var d2: int = int(_deflectors.get("D2", 3))
	var d3: int = int(_deflectors.get("D3", 1))
	var aligned: bool = is_aligned()
	var hits: int = compute_cleared_count()
	_traj_canvas.set_state(d1, d2, d3, hits, aligned)

	if _clear_bar != null:
		_clear_bar.value = float(hits)
		var fill_col: Color = PrologueTheme.COL_GREEN if aligned else (Color("#E0B04A") if hits >= 1 else PrologueTheme.COL_RED)
		_clear_bar.add_theme_stylebox_override("fill", PrologueTheme.make_button(fill_col, fill_col.lightened(0.2), 4, 0, 0))
	if _clear_lbl != null:
		_clear_lbl.text = "%d / 3 贯通 · %s" % [hits, "航道就绪 ✓" if aligned else "碎屑堵塞"]
		_clear_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if aligned else Color("#F59E0B"))

	for did: String in DEFLECTOR_ORDER:
		var cur_av: int = int(_deflectors.get(did, 1))
		var btn_arr: Array = _defl_btns.get(did, []) as Array
		for i: int in range(btn_arr.size()):
			var b: Button = btn_arr[i] as Button
			var active: bool = ((i + 1) == cur_av)
			var bg: Color = Color("#8A5F22") if active else Color("#1D2429")
			var bg_hov: Color = Color("#9F6F28") if active else Color("#2C353B")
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
		if _defl_state_lbls.has(did):
			_defl_state_lbls[did].text = ANGLE_LABELS[clampi(cur_av - 1, 0, ANGLE_LABELS.size() - 1)]

	if _status_lbl != null and aligned:
		if _state != null and _state.is_flag_true("ch4_ballistic_solved"):
			_status_lbl.text = "弹道已贯通！3 处碎屑堵塞点已清除，下降走廊维持开启。"
		else:
			_status_lbl.text = "预览弹道已锁定全部 3 处堵塞点，请点击「发射质量探针」清出下降航道！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)


func _process(delta: float) -> void:
	if _ricochet_flash > 0.0:
		_ricochet_flash = maxf(0.0, _ricochet_flash - delta * 1.4)
		if _flash_rect != null:
			_flash_rect.color = Color(0.95, 0.52, 0.24, _ricochet_flash * 0.48)
	elif _flash_rect != null and _flash_rect.color.a > 0.0:
		_flash_rect.color = Color(0.95, 0.52, 0.24, 0.0)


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


class _TrajectoryPreviewCanvas extends Control:

	var _d1: int = 1
	var _d2: int = 3
	var _d3: int = 1
	var _hits: int = 0
	var _aligned: bool = false

	func set_state(d1: int, d2: int, d3: int, hits: int, aligned: bool) -> void:
		_d1 = d1
		_d2 = d2
		_d3 = d3
		_hits = hits
		_aligned = aligned
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 20.0 else 760.0
		var h: float = size.y if size.y > 20.0 else 134.0
		# Orbital debris belt backdrop
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.04, 0.06, 0.10, 0.72))
		# Sweeping debris band stripes
		draw_line(Vector2(0.0, h * 0.20), Vector2(w, h * 0.34), Color(0.68, 0.58, 0.44, 0.16), 14.0)
		draw_line(Vector2(0.0, h * 0.68), Vector2(w, h * 0.80), Color(0.68, 0.58, 0.44, 0.14), 12.0)

		var src: Vector2 = Vector2(36.0, h * 0.54)
		var p1: Vector2 = Vector2(w * 0.24, h * 0.54)
		var b1: Vector2 = Vector2(w * 0.38, h * 0.32)
		var p2: Vector2 = Vector2(w * 0.52, h * 0.44)
		var b2: Vector2 = Vector2(w * 0.65, h * 0.72)
		var p3: Vector2 = Vector2(w * 0.76, h * 0.62)
		var b3: Vector2 = Vector2(w * 0.88, h * 0.36)
		var exit_pt: Vector2 = Vector2(w - 28.0, h * 0.36)

		# Mass catapult emitter
		draw_circle(src, 12.0, Color("#58A6FF"))
		draw_circle(src, 5.5, Color("#E8F5FF"))

		# Target descent corridor gate
		draw_rect(Rect2(exit_pt - Vector2(14.0, 22.0), Vector2(28.0, 44.0)), Color("#143A30") if _aligned else Color("#282B32"))
		draw_rect(Rect2(exit_pt - Vector2(14.0, 22.0), Vector2(28.0, 44.0)), Color("#34D399") if _aligned else Color("#7A694A"), false, 1.8)

		# 3 debris blockage nodes
		var blocks: Array[Vector2] = [b1, b2, b3]
		for bi: int in range(3):
			var bp: Vector2 = blocks[bi]
			var cleared: bool = (bi < _hits)
			var bcol: Color = Color("#34D399") if cleared else Color("#D48844")
			draw_circle(bp, 14.0, Color(bcol.r, bcol.g, bcol.b, 0.24))
			draw_arc(bp, 14.0, 0.0, TAU, 20, bcol, 2.0, true)
			draw_circle(bp, 5.0, bcol)

		# Mass probe trajectory polyline (unique solution D1=3, D2=2, D3=4)
		var line_col: Color = Color("#34D399") if _aligned else Color("#58A6FF")
		draw_line(src, p1, line_col, 3.0, true)
		if _d1 == 3:
			draw_line(p1, b1, line_col, 3.0, true)
			draw_line(b1, p2, line_col, 3.0, true)
			if _d2 == 2:
				draw_line(p2, b2, line_col, 3.0, true)
				draw_line(b2, p3, line_col, 3.0, true)
				if _d3 == 4:
					draw_line(p3, b3, Color("#34D399"), 3.4, true)
					draw_line(b3, exit_pt, Color("#34D399"), 3.4, true)
				else:
					var miss3: Vector2 = p3 + Vector2(74.0, 36.0 - float(_d3) * 10.0)
					draw_line(p3, miss3, Color("#F59E0B"), 2.4, true)
			else:
				var miss2: Vector2 = p2 + Vector2(88.0, 34.0 if _d2 < 2 else -28.0)
				draw_line(p2, miss2, Color("#F59E0B"), 2.4, true)
		else:
			var miss1: Vector2 = p1 + Vector2(92.0, 34.0 if _d1 < 3 else -46.0)
			draw_line(p1, miss1, Color("#F59E0B"), 2.4, true)

		# 3 deflector turrets
		var vals: Array[int] = [_d1, _d2, _d3]
		var pts: Array[Vector2] = [p1, p2, p3]
		for i: int in range(3):
			var dp: Vector2 = pts[i]
			var a_rad: float = -0.25 - float(vals[i] - 1) * 0.30
			var dir: Vector2 = Vector2(cos(a_rad), sin(a_rad)) * 20.0
			draw_circle(dp, 20.0, Color(0.06, 0.08, 0.12, 0.88))
			draw_arc(dp, 20.0, 0.0, TAU, 24, Color("#B88934"), 1.6, true)
			draw_line(dp - dir * 0.6, dp + dir, Color("#E8F5E9") if _aligned else Color("#F5D37E"), 3.8, true)
			draw_circle(dp, 4.0, Color("#58A6FF") if _aligned else Color("#E0B04A"))
