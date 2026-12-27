class_name PrologueChapterEndOverlay
extends Control

## 第一章《赤沙》· 完 —— 黑屏字幕收束（S5 启程，可复用于后续章节）
signal return_to_title_pressed
signal next_chapter_pressed

var _eyebrow_lbl: Label = null
var _title_lbl: Label = null
var _lines_lbl: Label = null
var _next_btn: Button = null
var _title_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	var veil: ColorRect = ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.008, 0.014, 0.022, 0.985)
	add_child(veil)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 22)
	center.add_child(vb)

	_eyebrow_lbl = Label.new()
	_eyebrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eyebrow_lbl.text = "CHAPTER 1 // CHISHA"
	_eyebrow_lbl.add_theme_font_size_override("font_size", 13)
	_eyebrow_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	vb.add_child(_eyebrow_lbl)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.text = "第一章《赤沙》 · 完"
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 34)
	_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(_title_lbl)

	_lines_lbl = Label.new()
	_lines_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lines_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lines_lbl.add_theme_font_size_override("font_size", 20)
	_lines_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_lines_lbl)

	var btn_hb: HBoxContainer = HBoxContainer.new()
	btn_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hb.add_theme_constant_override("separation", 16)
	vb.add_child(btn_hb)

	_next_btn = Button.new()
	_next_btn.name = "NextChapterButton"
	_next_btn.text = "前往下一章"
	_next_btn.custom_minimum_size = Vector2(220.0, 46.0)
	_next_btn.visible = false
	PrologueTheme.style_primary_button(_next_btn)
	_next_btn.pressed.connect(func() -> void: next_chapter_pressed.emit())
	btn_hb.add_child(_next_btn)

	_title_btn = Button.new()
	_title_btn.text = "返回标题"
	_title_btn.custom_minimum_size = Vector2(200.0, 46.0)
	PrologueTheme.style_primary_button(_title_btn)
	_title_btn.pressed.connect(func() -> void: return_to_title_pressed.emit())
	btn_hb.add_child(_title_btn)


func open_ending(lines_text: String, title_text: String = "第一章《赤沙》 · 完", eyebrow_text: String = "CHAPTER 1 // CHISHA", next_btn_text: String = "") -> void:
	if _eyebrow_lbl != null:
		_eyebrow_lbl.text = eyebrow_text
	_title_lbl.text = title_text
	_lines_lbl.text = lines_text
	if _next_btn != null:
		_next_btn.visible = (next_btn_text != "")
		if next_btn_text != "":
			_next_btn.text = next_btn_text
	visible = true
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	if _next_btn != null and _next_btn.visible:
		_next_btn.grab_focus()
	elif _title_btn != null:
		_title_btn.grab_focus()


func _process(delta: float) -> void:
	if not visible:
		return
	if modulate.a < 1.0:
		modulate.a = minf(1.0, modulate.a + delta * 1.4)
