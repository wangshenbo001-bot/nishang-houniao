class_name PrologueStarMapOverlay
extends Control
## 星域总图（从 M 夜城地图切换）——沿用旧工程的星域球图：
## 拖动旋转、滚轮缩放、点星球选择；地球=夜城，火星=第一章后解锁（预留给后续章节）。

signal closed
signal world_enter_requested(world_id: String)

const STAR_BG: String = "res://assets/prologue/ui/star_bg_v07.png"
const STAR_BG_FALLBACK: String = "res://assets/prologue/star/starfield.png"
const WORLDS_PATH: String = "res://data/prologue/star_worlds.json"
const GLOBE_SCRIPT: Script = preload("res://src/prologue/ui/prologue_star_globe.gd")
const COL_TEXT: Color = Color("#EAF3F1")
const COL_TEAL: Color = Color("#55C7B8")
const COL_DIM: Color = Color("#8FB0AD")
const COL_AMBER: Color = Color("#F0C975")

var _worlds: Array = []
var _globe: Control = null
var _selected_id: String = ""
var _title_lbl: Label = null
var _sub_lbl: Label = null
var _desc_lbl: Label = null
var _status_lbl: Label = null
var _action_btn: Button = null
var _back_btn: Button = null
var _info_panel: PanelContainer = null
var _t: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_worlds()
	_build_ui()
	_refresh_panel()


func _load_worlds() -> void:
	if not FileAccess.file_exists(WORLDS_PATH):
		_worlds = []
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORLDS_PATH))
	if typeof(parsed) == TYPE_DICTIONARY:
		_worlds = (parsed as Dictionary).get("worlds", []) as Array


func _build_ui() -> void:
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = PrologueTheme.load_tex_optional(STAR_BG)
	if bg.texture == null:
		bg.texture = PrologueTheme.load_tex_optional(STAR_BG_FALLBACK)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var veil: ColorRect = ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.006, 0.028, 0.040, 0.30)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	_globe = GLOBE_SCRIPT.new() as Control
	_globe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_globe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_globe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_globe)
	_globe.call("setup", _worlds, Callable(self, "_world_unlocked"))
	_globe.connect("planet_picked", Callable(self, "_on_planet_picked"))

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.position = Vector2(44.0, 30.0)
	title_vb.add_theme_constant_override("separation", 2)
	add_child(title_vb)

	_title_lbl = Label.new()
	_title_lbl.text = "星域总图"
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 34)
	_title_lbl.add_theme_color_override("font_color", COL_AMBER)
	title_vb.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.text = "拖动旋转 · 滚轮缩放 · 点击星球"
	_sub_lbl.add_theme_font_size_override("font_size", 14)
	_sub_lbl.add_theme_color_override("font_color", COL_DIM)
	title_vb.add_child(_sub_lbl)

	# Right-side info / actions card (keeps the globe unobstructed).
	_info_panel = PanelContainer.new()
	_info_panel.anchor_left = 1.0
	_info_panel.anchor_right = 1.0
	_info_panel.anchor_top = 0.0
	_info_panel.anchor_bottom = 1.0
	_info_panel.offset_left = -350.0
	_info_panel.offset_right = -26.0
	_info_panel.offset_top = 136.0
	_info_panel.offset_bottom = -26.0
	_info_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.020, 0.075, 0.085, 0.94), PrologueTheme.COL_GOLD, 1, 10, 16, 14))
	add_child(_info_panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_info_panel.add_child(vb)

	var eye: Label = Label.new()
	eye.text = "逆熵 · 星域航线总图"
	eye.add_theme_font_size_override("font_size", 11)
	eye.add_theme_color_override("font_color", COL_TEAL)
	vb.add_child(eye)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 26)
	_title_lbl.add_theme_color_override("font_color", COL_AMBER)
	vb.add_child(_title_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_font_size_override("font_size", 14)
	_desc_lbl.add_theme_color_override("font_color", COL_TEXT)
	vb.add_child(_desc_lbl)

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", COL_DIM)
	vb.add_child(_status_lbl)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	_action_btn = Button.new()
	_action_btn.text = "返回夜城地图"
	_action_btn.custom_minimum_size = Vector2(0.0, 42.0)
	PrologueTheme.style_primary_button(_action_btn)
	_action_btn.pressed.connect(_on_action)
	vb.add_child(_action_btn)

	_back_btn = Button.new()
	_back_btn.text = "关闭星图 [M / Esc]"
	_back_btn.custom_minimum_size = Vector2(0.0, 40.0)
	PrologueTheme.style_primary_button(_back_btn)
	_back_btn.pressed.connect(close_map)
	vb.add_child(_back_btn)


func open_map() -> void:
	visible = true
	_selected_id = ""
	if _globe != null:
		_globe.call("clear_selection")
	_refresh_panel()
	_back_btn.grab_focus()


func close_map() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_map_open() -> bool:
	return visible


func _world_by_id(id: String) -> Dictionary:
	for w_raw: Variant in _worlds:
		if typeof(w_raw) == TYPE_DICTIONARY and str((w_raw as Dictionary).get("id", "")) == id:
			return w_raw as Dictionary
	return {}


var _unlock_flags: Dictionary = {}


## 由主场景在打开星图前注入章节完成旗标（chapter1_done / m5_complete …）
func set_unlocked_flags(flags: Dictionary) -> void:
	_unlock_flags = flags.duplicate(true)


func _world_unlocked(w: Dictionary) -> bool:
	var by: String = str(w.get("unlocked_by", ""))
	if by == "":
		return true
	if by == "chapter1_done":
		return true
	return bool(_unlock_flags.get(by, false))


func _on_planet_picked(id: String) -> void:
	var w: Dictionary = _world_by_id(id)
	if w.is_empty():
		return
	_selected_id = id
	if _globe != null:
		_globe.call("focus_world", w)
	_refresh_panel()


func _unlocked_world_names() -> Array[String]:
	var names: Array[String] = []
	for w_raw: Variant in _worlds:
		if typeof(w_raw) != TYPE_DICTIONARY:
			continue
		var w: Dictionary = w_raw as Dictionary
		if _world_unlocked(w):
			names.append(str(w.get("name", w.get("id", ""))))
	return names


func _refresh_panel() -> void:
	if _title_lbl == null:
		return
	if _selected_id == "":
		_title_lbl.text = "星域总图"
		_desc_lbl.text = "点击一颗星球。拖动可以旋转星图，滚轮缩放。点亮的星球可以进入；暗着的还没有抵达。"
		var unlocked_names: Array[String] = _unlocked_world_names()
		var unlocked_str: String = " / ".join(unlocked_names) if not unlocked_names.is_empty() else "地球"
		_status_lbl.text = "已解锁：%s。\n按航线逐站解锁：火星 → 金星 → 比邻星 b → Tau Ceti e → 蒂加登星 b → TRAPPIST-1e。" % unlocked_str
		_action_btn.text = "返回"
		return
	var w: Dictionary = _world_by_id(_selected_id)
	_title_lbl.text = str(w.get("name", _selected_id))
	_desc_lbl.text = str(w.get("desc", ""))
	var unlocked: bool = _world_unlocked(w)
	var status: String = "未抵达"
	if bool(w.get("current", false)):
		status = "当前所在"
	elif unlocked:
		status = "已解锁 · 可前往"
	var sites_text: String = ""
	var sites: Array = w.get("landing_sites", []) as Array
	if unlocked and not sites.is_empty():
		var site_names: Array[String] = []
		for sr: Variant in sites:
			if typeof(sr) == TYPE_DICTIONARY:
				site_names.append(str((sr as Dictionary).get("name", "")))
		if not site_names.is_empty():
			sites_text = "\n落点：%s" % " / ".join(site_names)
	var note: String = "尚未抵达 —— 后续章节会到达这里。"
	if unlocked:
		if _selected_id == "venus":
			note = "第二章《熔压》已就绪，点击下方按钮启程。"
		elif _selected_id == "proxima_b":
			note = "第三章《永昼》已就绪，点击下方按钮执行首次虫洞跃迁。"
		elif _selected_id == "tau_ceti_e":
			note = "第四章《碎环》已就绪，点击下方按钮前往天仓五碎屑带。"
		elif _selected_id == "teegarden_b":
			note = "第五章《灼缘》已就绪，点击下方按钮前往蒂加登星热边。"
		elif _selected_id == "trappist_1e":
			note = "已解锁 · 第六章《七星》（待续）。"
		else:
			note = "地球：夜城。火星：第一章《赤沙》。金星：第二章《熔压》。比邻星 b：第三章《永昼》。Tau Ceti e：第四章《碎环》。蒂加登星 b：第五章《灼缘》。"
	_status_lbl.text = "%s · %s%s\n%s" % [str(w.get("sub", "")), status, sites_text, note]
	if _selected_id == "venus" and unlocked:
		_action_btn.text = "前往金星 · 《熔压》"
	elif _selected_id == "proxima_b" and unlocked:
		_action_btn.text = "跃迁至比邻星 b · 《永昼》"
	elif _selected_id == "tau_ceti_e" and unlocked:
		_action_btn.text = "前往 Tau Ceti e · 《碎环》"
	elif _selected_id == "teegarden_b" and unlocked:
		_action_btn.text = "前往蒂加登星 b · 《灼缘》"
	else:
		_action_btn.text = "返回"


func _on_action() -> void:
	if (_selected_id == "venus" or _selected_id == "proxima_b" or _selected_id == "tau_ceti_e" or _selected_id == "teegarden_b") and _world_unlocked(_world_by_id(_selected_id)):
		var wid: String = _selected_id
		visible = false
		closed.emit()
		world_enter_requested.emit(wid)
		return
	close_map()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible or not (ev is InputEventKey):
		return
	var ke: InputEventKey = ev as InputEventKey
	if ke.pressed and not ke.echo and (ke.keycode == KEY_M or ke.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		close_map()
