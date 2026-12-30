class_name ProximaMirrorPuzzleUI
extends Control

## 第三章比邻星 b《永昼》· 晨昏镜三面反光镜定向控制台
## 4 档光学角度（0=遮蔽 0°, 1=偏转 30°, 2=折射 45°, 3=直射 90°）
## 初始：L=0(遮蔽), M=3(直射), R=0(遮蔽)；唯一安全稳态解：L=3(直射), M=2(折射), R=1(偏转)
## 统一暖黄铜 focus/hover/normal 按钮风格，带实时光路折线与核心温度预览，可无限重试不卡死。

signal puzzle_solved(result: Dictionary)
signal closed
signal mirror_rotated_sfx
signal overheat_sfx

const START_MIRRORS: Dictionary = { "L": 0, "M": 3, "R": 0 }
const TARGET_MIRRORS: Dictionary = { "L": 3, "M": 2, "R": 1 }
const ANGLE_LABELS: Array[String] = ["遮蔽 0°", "偏转 30°", "折射 45°", "直射 90°"]
const MIRROR_ORDER: Array[String] = ["L", "M", "R"]
const MIRROR_TITLES: Dictionary = {
	"L": "左镜 · 永昼采光镜",
	"M": "中镜 · 冷却塔导流镜",
	"R": "右镜 · 隔离舱偏转镜",
}

var _state: PrologueStateManager = null
var _mirrors: Dictionary = { "L": 0, "M": 3, "R": 0 }
var _error_count: int = 0
var _heat_flash: float = 0.0

var _beam_canvas: _BeamPreviewCanvas = null
var _temp_bar: ProgressBar = null
var _temp_lbl: Label = null
var _mirror_btns: Dictionary = {}
var _mirror_state_lbls: Dictionary[String, Label] = {}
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
		PrologueTheme.make_panel(Color(0.048, 0.062, 0.072, 0.98), Color("#B7E34A"), 2, 10, 26, 20)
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
	title.text = "旧基地 B-1 · 晨昏镜光学控制台"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#F5D37E"))
	title_vb.add_child(title)

	var target_lbl: Label = Label.new()
	target_lbl.text = "目标：将永昼辐射光束导入冷却塔，并让地下医疗舱与核心保持阴影稳态"
	target_lbl.add_theme_font_size_override("font_size", 13)
	target_lbl.add_theme_color_override("font_color", Color("#C8D8CE"))
	title_vb.add_child(target_lbl)

	var close_btn: Button = Button.new()
	close_btn.text = "退出 [Esc]"
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# Clue banner
	var clue_box: PanelContainer = PanelContainer.new()
	clue_box.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.036, 0.052, 0.044, 0.94), Color("#B88934"), 1, 6, 14, 8)
	)
	vb.add_child(clue_box)

	var clue_lbl: Label = Label.new()
	clue_lbl.text = "光学链路原则：左镜须全通采光以驱动冷却塔，中镜须分光导流避免主光束直击隔离舱，右镜须将残余散射光偏出而不反照回炉。"
	clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clue_lbl.add_theme_font_size_override("font_size", 13)
	clue_lbl.add_theme_color_override("font_color", Color("#F3D58D"))
	clue_box.add_child(clue_lbl)

	# Optical beam preview + reactor core temperature bar
	var preview_card: PanelContainer = PanelContainer.new()
	preview_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.036, 0.048, 0.96), Color("#6E5A36"), 1, 8, 14, 10)
	)
	vb.add_child(preview_card)

	var pvb: VBoxContainer = VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 8)
	preview_card.add_child(pvb)

	_beam_canvas = _BeamPreviewCanvas.new()
	_beam_canvas.custom_minimum_size = Vector2(760.0, 134.0)
	pvb.add_child(_beam_canvas)

	var temp_hb: HBoxContainer = HBoxContainer.new()
	temp_hb.add_theme_constant_override("separation", 12)
	pvb.add_child(temp_hb)

	var t_cap: Label = Label.new()
	t_cap.text = "反应堆核心温度"
	t_cap.add_theme_font_size_override("font_size", 13)
	t_cap.add_theme_color_override("font_color", Color("#E8CE96"))
	temp_hb.add_child(t_cap)

	_temp_bar = ProgressBar.new()
	_temp_bar.min_value = 0.0
	_temp_bar.max_value = 100.0
	_temp_bar.show_percentage = false
	_temp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_temp_bar.custom_minimum_size = Vector2(360.0, 14.0)
	_temp_bar.add_theme_stylebox_override("background", PrologueTheme.make_button(Color("#121820"), Color("#6E542B"), 4, 0, 0))
	temp_hb.add_child(_temp_bar)

	_temp_lbl = Label.new()
	_temp_lbl.custom_minimum_size = Vector2(180.0, 0.0)
	_temp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_temp_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_temp_lbl.add_theme_font_size_override("font_size", 13)
	temp_hb.add_child(_temp_lbl)

	# Three mirror angle control rows
	var rows_vb: VBoxContainer = VBoxContainer.new()
	rows_vb.add_theme_constant_override("separation", 8)
	vb.add_child(rows_vb)

	_mirror_btns.clear()
	_mirror_state_lbls.clear()
	for mid: String in MIRROR_ORDER:
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override(
			"panel",
			PrologueTheme.make_panel(Color(0.052, 0.064, 0.072, 0.94), Color("#7D5F2C"), 1, 6, 14, 8)
		)
		rows_vb.add_child(row_panel)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_panel.add_child(rhb)

		var mtitle: Label = Label.new()
		mtitle.text = str(MIRROR_TITLES[mid])
		mtitle.custom_minimum_size = Vector2(205.0, 0.0)
		mtitle.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		mtitle.add_theme_font_size_override("font_size", 15)
		mtitle.add_theme_color_override("font_color", Color("#F0D395"))
		rhb.add_child(mtitle)

		var btn_arr: Array[Button] = []
		for av: int in range(ANGLE_LABELS.size()):
			var b: Button = Button.new()
			b.text = ANGLE_LABELS[av]
			b.custom_minimum_size = Vector2(96.0, 36.0)
			var mid_cap: String = mid
			var av_cap: int = av
			b.pressed.connect(func() -> void: set_mirror(mid_cap, av_cap))
			rhb.add_child(b)
			btn_arr.append(b)
		_mirror_btns[mid] = btn_arr

		var sp_row: Control = Control.new()
		sp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rhb.add_child(sp_row)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(115.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color("#D8C398"))
		rhb.add_child(st_lbl)
		_mirror_state_lbls[mid] = st_lbl

	# Footer
	_status_lbl = Label.new()
	_status_lbl.text = "当前光路未闭合。旋转三面晨昏镜后点击「锁定光路」。"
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
	reset_btn.pressed.connect(reset_mirrors)
	foot.add_child(reset_btn)

	_confirm_btn = Button.new()
	_confirm_btn.name = "ConfirmMirrorButton"
	_confirm_btn.text = "锁定光路"
	_confirm_btn.custom_minimum_size = Vector2(156.0, 40.0)
	PrologueTheme.style_primary_button(_confirm_btn)
	_confirm_btn.pressed.connect(confirm_alignment)
	foot.add_child(_confirm_btn)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.95, 0.36, 0.24, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func open_puzzle(p_state: PrologueStateManager) -> void:
	_state = p_state
	_error_count = 0
	_heat_flash = 0.0
	if _state != null and _state.is_flag_true("ch3_mirrors_aligned"):
		_mirrors = TARGET_MIRRORS.duplicate(true)
		_status_lbl.text = "晨昏镜已锁定稳态，地下医疗舱与反应堆保持供电。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	else:
		_mirrors = START_MIRRORS.duplicate(true)
		_status_lbl.text = "当前光路未闭合。旋转三面晨昏镜后点击「锁定光路」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()
	visible = true


func set_mirror(mirror_id: String, angle_idx: int) -> void:
	if not MIRROR_ORDER.has(mirror_id):
		return
	_mirrors[mirror_id] = clampi(angle_idx, 0, ANGLE_LABELS.size() - 1)
	mirror_rotated_sfx.emit()
	if _status_lbl != null and not is_aligned():
		_status_lbl.text = "光路角度已调整。确认核心降温至安全区后点击「锁定光路」。"
		_status_lbl.add_theme_color_override("font_color", Color("#E9C77B"))
	_refresh_visuals()


func get_mirror_angle(mirror_id: String) -> int:
	return int(_mirrors.get(mirror_id, 0))


func compute_core_temp() -> int:
	return PrologueStateManager.compute_proxima_mirror_temp(
		int(_mirrors.get("L", 0)),
		int(_mirrors.get("M", 3)),
		int(_mirrors.get("R", 0))
	)


func is_aligned() -> bool:
	return (
		int(_mirrors.get("L", -1)) == int(TARGET_MIRRORS["L"])
		and int(_mirrors.get("M", -1)) == int(TARGET_MIRRORS["M"])
		and int(_mirrors.get("R", -1)) == int(TARGET_MIRRORS["R"])
	)


func reset_mirrors() -> void:
	_mirrors = START_MIRRORS.duplicate(true)
	if _status_lbl != null:
		_status_lbl.text = "三面反光镜已复位至初始角度。"
		_status_lbl.add_theme_color_override("font_color", Color("#D8C398"))
	_refresh_visuals()


func confirm_alignment() -> Dictionary:
	if _state == null:
		return { "ok": false, "solved": false, "reason": "no_state" }
	var res: Dictionary = _state.solve_proxima_mirrors(_mirrors)
	if bool(res.get("ok", false)):
		_status_lbl.text = "光路锁定！冷却塔回流稳定，地下医疗隔离舱供电恢复！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		_refresh_visuals()
		visible = false
		puzzle_solved.emit(res)
	else:
		_error_count += 1
		_heat_flash = 0.45
		overheat_sfx.emit()
		var l_v: int = int(_mirrors.get("L", 0))
		var m_v: int = int(_mirrors.get("M", 3))
		var r_v: int = int(_mirrors.get("R", 0))
		var issues: Array[String] = []
		if l_v != int(TARGET_MIRRORS["L"]):
			issues.append("采光镜进光量不足，主光束未能满功率送达中镜")
		if m_v != int(TARGET_MIRRORS["M"]):
			issues.append("导流镜分光角偏离冷却塔入口，热负荷回积堆芯")
		if r_v != int(TARGET_MIRRORS["R"]):
			issues.append("右镜偏转角异常，地下医疗舱散射辐射或回返热流超标")
		_status_lbl.text = "光学稳态校验失败：%s。" % "；".join(issues)
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
		_refresh_visuals()
	return res


func _refresh_visuals() -> void:
	if _beam_canvas == null:
		return
	var l_ang: int = int(_mirrors.get("L", 0))
	var m_ang: int = int(_mirrors.get("M", 0))
	var r_ang: int = int(_mirrors.get("R", 1))
	var aligned: bool = is_aligned()
	var temp_val: int = compute_core_temp()
	_beam_canvas.set_state(l_ang, m_ang, r_ang, aligned)

	if _temp_bar != null:
		_temp_bar.value = float(temp_val)
		var fill_col: Color = PrologueTheme.COL_GREEN if aligned else (Color("#E0B04A") if temp_val <= 65 else PrologueTheme.COL_RED)
		_temp_bar.add_theme_stylebox_override("fill", PrologueTheme.make_button(fill_col, fill_col.lightened(0.2), 4, 0, 0))
	if _temp_lbl != null:
		_temp_lbl.text = "%d%% · %s" % [temp_val, "安全稳态 ✓" if aligned else "核心过热"]
		_temp_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if aligned else Color("#F59E0B"))

	for mid: String in MIRROR_ORDER:
		var cur_av: int = int(_mirrors.get(mid, 0))
		var btn_arr: Array = _mirror_btns.get(mid, []) as Array
		for av: int in range(btn_arr.size()):
			var b: Button = btn_arr[av] as Button
			var active: bool = (av == cur_av)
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
		if _mirror_state_lbls.has(mid):
			_mirror_state_lbls[mid].text = ANGLE_LABELS[cur_av]

	if _status_lbl != null and aligned:
		if _state != null and _state.is_flag_true("ch3_mirrors_aligned"):
			_status_lbl.text = "晨昏镜已锁定稳态，地下医疗舱与反应堆保持供电。"
		else:
			_status_lbl.text = "光路与屏蔽已达稳态（安全绿区），请点击「锁定光路」恢复基地供电！"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)


func _process(delta: float) -> void:
	if _heat_flash > 0.0:
		_heat_flash = maxf(0.0, _heat_flash - delta * 1.4)
		if _flash_rect != null:
			_flash_rect.color = Color(0.95, 0.36, 0.24, _heat_flash * 0.52)
	elif _flash_rect != null and _flash_rect.color.a > 0.0:
		_flash_rect.color = Color(0.95, 0.36, 0.24, 0.0)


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


class _BeamPreviewCanvas extends Control:

	var _l: int = 0
	var _m: int = 0
	var _r: int = 1
	var _aligned: bool = false

	func set_state(l_ang: int, m_ang: int, r_ang: int, aligned: bool) -> void:
		_l = l_ang
		_m = m_ang
		_r = r_ang
		_aligned = aligned
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x if size.x > 20.0 else 760.0
		var h: float = size.y if size.y > 20.0 else 134.0
		# Day / Night backdrop split
		draw_rect(Rect2(0.0, 0.0, w * 0.5, h), Color(0.22, 0.07, 0.06, 0.45))
		draw_rect(Rect2(w * 0.5, 0.0, w * 0.5, h), Color(0.05, 0.11, 0.20, 0.52))
		draw_line(Vector2(w * 0.5, 0.0), Vector2(w * 0.5, h), Color(0.88, 0.72, 0.40, 0.35), 1.5)

		var src: Vector2 = Vector2(36.0, h * 0.52)
		var p_l: Vector2 = Vector2(w * 0.26, h * 0.52)
		var p_m: Vector2 = Vector2(w * 0.52, h * 0.52)
		var p_r: Vector2 = Vector2(w * 0.76, h * 0.52)
		var cool_tower: Vector2 = Vector2(w * 0.52, 20.0)
		var med_bay: Vector2 = Vector2(w - 42.0, h * 0.52)

		# Source red dwarf emitter
		draw_circle(src, 14.0, Color("#FF5A40"))
		draw_circle(src, 7.0, Color("#FFD2A6"))
		# Cooling tower target (top center) & underground med bay (right)
		draw_rect(Rect2(cool_tower - Vector2(28.0, 10.0), Vector2(56.0, 20.0)), Color("#1A4236") if _aligned else Color("#282C34"))
		draw_rect(Rect2(cool_tower - Vector2(28.0, 10.0), Vector2(56.0, 20.0)), Color("#34D399") if _aligned else Color("#7A694A"), false, 1.5)
		draw_rect(Rect2(med_bay - Vector2(24.0, 22.0), Vector2(48.0, 44.0)), Color("#143442") if _r == 1 else Color("#3D1E1E"))
		draw_rect(Rect2(med_bay - Vector2(24.0, 22.0), Vector2(48.0, 44.0)), Color("#55C7B8") if _r == 1 else Color("#E06C75"), false, 1.5)

		# Optical beam path (4-state: 0=block, 1=30deg, 2=45deg, 3=90deg)
		var beam_col: Color = Color("#B7E34A") if _aligned else Color("#FF7A45")
		draw_line(src, p_l, beam_col, 3.2, true)
		if _l == 3:
			draw_line(p_l, p_m, beam_col, 3.2, true)
			if _m == 2:
				draw_line(p_m, cool_tower + Vector2(0.0, 10.0), Color("#34D399") if _aligned else beam_col, 3.4, true)
				draw_line(p_m, p_r, Color("#76C893") if _r == 1 else Color("#F59E0B"), 2.0, true)
				if _r == 1:
					draw_line(p_r, p_r + Vector2(44.0, -48.0), Color("#55C7B8"), 2.2, true)
				elif _r != 0:
					draw_line(p_r, med_bay - Vector2(24.0, 0.0), Color("#E5484D"), 2.6, true)
			elif _m == 3:
				draw_line(p_m, p_r, Color("#FF5A40"), 3.2, true)
				draw_line(p_r, med_bay - Vector2(24.0, 0.0), Color("#E5484D"), 3.2, true)
			elif _m == 1:
				draw_line(p_m, p_m + Vector2(56.0, -34.0), Color("#F59E0B"), 2.4, true)
			else:
				draw_line(p_m, p_m + Vector2(0.0, 42.0), Color("#E06C75"), 2.4, true)
		elif _l == 2 or _l == 1:
			draw_line(p_l, p_l + Vector2(54.0, -40.0 if _l == 2 else 34.0), Color("#F59E0B"), 2.4, true)

		# Draw 3 mirrors
		var angles: Array[int] = [_l, _m, _r]
		var pts: Array[Vector2] = [p_l, p_m, p_r]
		for i: int in range(3):
			var mp: Vector2 = pts[i]
			var a_rad: float = 0.0 if angles[i] == 0 else (-PI / 6.0 if angles[i] == 1 else (-PI * 0.25 if angles[i] == 2 else PI * 0.5))
			var dir: Vector2 = Vector2(cos(a_rad), sin(a_rad)) * 22.0
			draw_circle(mp, 24.0, Color(0.06, 0.08, 0.11, 0.85))
			draw_arc(mp, 24.0, 0.0, TAU, 28, Color("#B88934"), 1.6, true)
			draw_line(mp - dir, mp + dir, Color("#E8F5E9") if _aligned else Color("#F5D37E"), 4.2, true)
			draw_circle(mp, 4.0, Color("#B7E34A") if _aligned else Color("#E0B04A"))
