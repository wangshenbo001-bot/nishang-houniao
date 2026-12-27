class_name PrologueWorldMapOverlay
extends Control

signal closed
signal fast_travel_requested(area_id: String)
signal star_map_requested

# Strictly follows 00-overview.png vertical Night City tower architecture:
# Top:    5F 发射台 -> [P6 发射台]
#         7F 旧船坞 -> [P5 旧船坞]
#         8F 黑市仓 -> [P4 黑市仓]
# Bottom: 9F 管廊 / 聚居区 / 断桥 -> [P1 管廊] -- [P2 聚居区] -- [P3 断桥]

const FLOOR_ROWS: Array[Dictionary] = [
	{ "floor": "5F", "title": "发射台", "areas": ["p6_launch"] },
	{ "floor": "7F", "title": "旧船坞", "areas": ["p5_dock"] },
	{ "floor": "8F", "title": "黑市仓", "areas": ["p4_market"] },
	{ "floor": "9F", "title": "管廊 / 聚居区 / 断桥", "areas": ["p1_pipe", "p2_homes", "p3_bridge"] },
]

const AREA_META: Dictionary = {
	"p1_pipe": { "code": "P1", "floor": "9F", "name": "管廊", "tag": "漏点修补 · 312 分线箱", "corridor": [Vector2(0.08, 0.78), Vector2(0.55, 0.78), Vector2(0.55, 0.45), Vector2(0.92, 0.45)] },
	"p2_homes": { "code": "P2", "floor": "9F", "name": "聚居区", "tag": "第一战 · 配额公示 · 侧巷", "corridor": [Vector2(0.06, 0.80), Vector2(0.68, 0.78), Vector2(0.86, 0.24)] },
	"p3_bridge": { "code": "P3", "floor": "9F", "name": "断桥", "tag": "418 会合 · 天幕观测 · 线索板", "corridor": [Vector2(0.10, 0.80), Vector2(0.42, 0.55), Vector2(0.58, 0.55), Vector2(0.90, 0.24)] },
	"p4_market": { "code": "P4", "floor": "8F", "name": "黑市仓", "tag": "固定商店 · 7号回收 · 接线 · 第二战 · O01", "corridor": [Vector2(0.14, 0.76), Vector2(0.76, 0.76), Vector2(0.76, 0.26), Vector2(0.90, 0.26)] },
	"p5_dock": { "code": "P5", "floor": "7F", "name": "旧船坞", "tag": "旧终端(417) · K-7 泊位 · 第三战 · O02", "corridor": [Vector2(0.10, 0.78), Vector2(0.88, 0.78), Vector2(0.88, 0.32)] },
	"p6_launch": { "code": "P6", "floor": "5F", "name": "发射台", "tag": "418 战前补给 · BOSS 凡恩(8回合) · 起飞", "corridor": [Vector2(0.12, 0.82), Vector2(0.56, 0.56), Vector2(0.82, 0.50)] },
}

const LINKS: Array[Dictionary] = [
	{ "from": "p1_pipe", "to": "p2_homes", "kind": "horiz", "label": "检修门", "lock": "修补3漏点+开分线箱" },
	{ "from": "p2_homes", "to": "p3_bridge", "kind": "horiz", "label": "东口通道", "lock": "击败凡恩核对组(B01)" },
	{ "from": "p3_bridge", "to": "p4_market", "kind": "vert", "label": "货梯 / 竖井", "lock": "在断桥与418会合" },
	{ "from": "p4_market", "to": "p5_dock", "kind": "vert", "label": "服务电梯 / 竖井", "lock": "完成配电箱接线通电" },
	{ "from": "p5_dock", "to": "p6_launch", "kind": "vert", "label": "发射台升降机", "lock": "解锁终端(417)+击败B03" },
]

# v0.7 full Night City cross-section (ui/world_map_v07.png, 4:3) anchor points.
# The generated key art is a true 5F -> 7F -> 8F -> 9F vertical cutaway, so every
# region pin is placed on its actual floor instead of in an abstract blueprint row.
const AREA_MAP_POS: Dictionary = {
	"p6_launch": Vector2(0.695, 0.145),
	"p5_dock": Vector2(0.405, 0.405),
	"p4_market": Vector2(0.365, 0.600),
	"p1_pipe": Vector2(0.485, 0.855),
	"p2_homes": Vector2(0.225, 0.835),
	"p3_bridge": Vector2(0.845, 0.825),
}
const FLOOR_MAP_POS: Dictionary = {
	"5F": 0.145,
	"7F": 0.405,
	"8F": 0.600,
	"9F": 0.835,
}
const SHAFT_X_NORM: float = 0.640
const MAP_FALLBACK_ASPECT: float = 4.0 / 3.0

var _state: PrologueStateManager = null
var _data: PrologueData = null
var _objective_text: String = ""
var _objective_world_pos: Vector2 = Vector2(-1.0, -1.0)
var _selected_area_id: String = "p1_pipe"
var _hovered_area_id: String = ""
var _card_rects: Dictionary[String, Rect2] = {}
var _travel_locked: bool = false
var _t: float = 0.0

var _map_canvas: Control = null
var _map_bg_tex: Texture2D = null
var _map_art_aspect: float = MAP_FALLBACK_ASPECT
var _cur_obj_lbl: Label = null
var _inspect_title_lbl: Label = null
var _inspect_scroll: ScrollContainer = null
var _inspect_body_lbl: Label = null
var _travel_btn: Button = null
var _summary_lbl: Label = null
var _close_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.015, 0.028, 0.055, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var frame: PanelContainer = PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 30.0
	frame.offset_right = -30.0
	frame.offset_top = 22.0
	frame.offset_bottom = -22.0
	frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.015, 0.050, 0.064, 0.98), Color("#3FAE9F"), 2, 10, 18, 14))
	add_child(frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	frame.add_child(root_vb)

	# Header
	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vb.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title_lbl: Label = Label.new()
	title_lbl.text = "夜城全图 · 垂直分层剖面"
	title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	title_vb.add_child(title_lbl)

	var sub_lbl: Label = Label.new()
	sub_lbl.text = "5F 发射台 → 7F 旧船坞 → 8F 黑市仓 → 9F 管廊 / 聚居区 / 断桥 · 点选区域查看详情与快速传送"
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	title_vb.add_child(sub_lbl)

	var star_btn: Button = Button.new()
	star_btn.name = "StarMapButton"
	star_btn.text = "星际地图"
	star_btn.custom_minimum_size = Vector2(112.0, 36.0)
	PrologueTheme.style_primary_button(star_btn)
	star_btn.pressed.connect(func() -> void: star_map_requested.emit())
	hdr.add_child(star_btn)

	_close_btn = Button.new()
	_close_btn.text = "关闭地图 [M / Esc]"
	_close_btn.custom_minimum_size = Vector2(156.0, 36.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(close_map)
	hdr.add_child(_close_btn)

	# Body: Left vertical tower canvas + Right inspector & legend sidebar
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 14)
	root_vb.add_child(body_hb)

	var map_panel: PanelContainer = PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_stretch_ratio = 2.05
	map_panel.clip_contents = true
	map_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.015, 0.050, 0.058, 0.98), Color("#2E8F86"), 2, 10, 0, 0))
	body_hb.add_child(map_panel)

	var map_stack: Control = Control.new()
	map_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_child(map_stack)

	# v0.7 full Night City cross-section: bright, edge-to-edge, never dimmed or
	# covered by an opaque blueprint panel. Pins/routes are drawn on top.
	var map_bg: TextureRect = TextureRect.new()
	map_bg.name = "WorldMapKeyArt"
	map_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	map_bg.texture = PrologueTheme.load_tex_optional("ui/world_map_v07.png")
	if map_bg.texture == null:
		map_bg.texture = PrologueTheme.load_tex_optional("ui/map_v05_full.png")
	_map_bg_tex = map_bg.texture
	if _map_bg_tex != null and _map_bg_tex.get_height() > 0:
		_map_art_aspect = float(_map_bg_tex.get_width()) / float(_map_bg_tex.get_height())
	map_bg.modulate = Color(1.0, 1.0, 1.0, 1.0)
	map_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_stack.add_child(map_bg)

	_map_canvas = Control.new()
	_map_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_map_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_map_canvas.draw.connect(_draw_world_map)
	_map_canvas.gui_input.connect(_on_map_gui_input)
	map_stack.add_child(_map_canvas)

	# Right sidebar
	var side_vb: VBoxContainer = VBoxContainer.new()
	side_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_vb.size_flags_stretch_ratio = 1.0
	side_vb.add_theme_constant_override("separation", 7)
	body_hb.add_child(side_vb)

	# Card 1: Current Active Objective
	var obj_panel: PanelContainer = PanelContainer.new()
	obj_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.040, 0.145, 0.155, 0.97), PrologueTheme.COL_GOLD, 1, 8, 12, 7))
	side_vb.add_child(obj_panel)

	var obj_vb: VBoxContainer = VBoxContainer.new()
	obj_vb.add_theme_constant_override("separation", 2)
	obj_panel.add_child(obj_vb)

	var obj_hdr: Label = Label.new()
	obj_hdr.text = "◆ 当前主线任务"
	obj_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	obj_hdr.add_theme_font_size_override("font_size", 13)
	obj_hdr.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	obj_vb.add_child(obj_hdr)

	_cur_obj_lbl = Label.new()
	_cur_obj_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cur_obj_lbl.add_theme_font_size_override("font_size", 12)
	_cur_obj_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	obj_vb.add_child(_cur_obj_lbl)

	# Card 2: Selected / Hovered Area Details
	var ins_panel: PanelContainer = PanelContainer.new()
	ins_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ins_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.120, 0.130, 0.97), PrologueTheme.COL_CYAN, 1, 8, 12, 8))
	side_vb.add_child(ins_panel)

	var ins_vb: VBoxContainer = VBoxContainer.new()
	ins_vb.add_theme_constant_override("separation", 4)
	ins_panel.add_child(ins_vb)

	_inspect_title_lbl = Label.new()
	_inspect_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_inspect_title_lbl.add_theme_font_size_override("font_size", 15)
	_inspect_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	ins_vb.add_child(_inspect_title_lbl)

	_inspect_scroll = ScrollContainer.new()
	_inspect_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inspect_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inspect_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	ins_vb.add_child(_inspect_scroll)

	_inspect_body_lbl = Label.new()
	_inspect_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspect_body_lbl.add_theme_font_size_override("font_size", 12)
	_inspect_body_lbl.add_theme_constant_override("line_spacing", 1)
	_inspect_body_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	_inspect_scroll.add_child(_inspect_body_lbl)

	_travel_btn = Button.new()
	_travel_btn.name = "FastTravelButton"
	_travel_btn.text = "前往此区域"
	_travel_btn.custom_minimum_size = Vector2(0.0, 32.0)
	_travel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_travel_btn.clip_text = true
	PrologueTheme.style_primary_button(_travel_btn)
	_travel_btn.pressed.connect(func() -> void: request_fast_travel_selected())
	ins_vb.add_child(_travel_btn)

	# Card 3: Prologue Overview Checklist & Legend (inspired by 00-overview.png sidebar)
	var sum_panel: PanelContainer = PanelContainer.new()
	sum_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.030, 0.110, 0.120, 0.97), PrologueTheme.COL_GOLD_DIM, 1, 8, 12, 7))
	side_vb.add_child(sum_panel)

	var sum_vb: VBoxContainer = VBoxContainer.new()
	sum_vb.add_theme_constant_override("separation", 3)
	sum_panel.add_child(sum_vb)

	var sum_hdr: Label = Label.new()
	sum_hdr.text = "序章进度 & 图例"
	sum_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	sum_hdr.add_theme_font_size_override("font_size", 13)
	sum_hdr.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	sum_vb.add_child(sum_hdr)

	_summary_lbl = Label.new()
	_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_lbl.add_theme_font_size_override("font_size", 11)
	_summary_lbl.add_theme_constant_override("line_spacing", 1)
	_summary_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	sum_vb.add_child(_summary_lbl)

	var leg_grid: GridContainer = GridContainer.new()
	leg_grid.columns = 2
	leg_grid.add_theme_constant_override("h_separation", 8)
	leg_grid.add_theme_constant_override("v_separation", 2)
	sum_vb.add_child(leg_grid)
	var legend_items: Array[Dictionary] = [
		{ "icon": "player", "text": "当前角色位置" },
		{ "icon": "quest", "text": "当前主线目标" },
		{ "icon": "clue", "text": "线索 / 解谜" },
		{ "icon": "battle", "text": "可选战斗" },
		{ "icon": "shop", "text": "商店 / 7号回收" },
		{ "icon": "door", "text": "平层互通门洞" },
		{ "icon": "elevator", "text": "跨层升降梯" },
		{ "icon": "k7", "text": "K-7 维护艇" },
	]
	for li: Dictionary in legend_items:
		var lhb: HBoxContainer = HBoxContainer.new()
		lhb.add_theme_constant_override("separation", 4)
		var licon: TextureRect = TextureRect.new()
		licon.custom_minimum_size = Vector2(15.0, 15.0)
		licon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		licon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		licon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		licon.texture = PrologueTheme.load_map_icon(str(li["icon"]))
		lhb.add_child(licon)
		var ltxt: Label = Label.new()
		ltxt.text = str(li["text"])
		ltxt.add_theme_font_size_override("font_size", 11)
		ltxt.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
		lhb.add_child(ltxt)
		leg_grid.add_child(lhb)


func open_map(p_state: PrologueStateManager, p_data: PrologueData, objective_text: String, objective_world_pos: Vector2 = Vector2(-1.0, -1.0), travel_locked: bool = false) -> void:
	_state = p_state
	_data = p_data
	_objective_text = objective_text
	_objective_world_pos = objective_world_pos
	_travel_locked = travel_locked
	_selected_area_id = p_state.current_area if p_state != null else "p1_pipe"
	_hovered_area_id = ""
	refresh_view()
	visible = true
	if _close_btn != null:
		_close_btn.grab_focus()


func close_map() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_map_open() -> bool:
	return visible


func get_current_area_id() -> String:
	return _state.current_area if _state != null else ""


func get_player_marker_normalized() -> Vector2:
	if _state == null:
		return Vector2.ZERO
	return Vector2(clampf(_state.player_pos.x / 1920.0, 0.0, 1.0), clampf(_state.player_pos.y / 1080.0, 0.0, 1.0))


func get_marked_objective_area() -> String:
	return _state.current_area if _state != null else ""


func get_floor_order() -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in FLOOR_ROWS:
		out.append(str(row["floor"]))
	return out


func select_area(area_id: String) -> void:
	if AREA_META.has(area_id):
		_selected_area_id = area_id
		_refresh_inspector()
		if _map_canvas != null:
			_map_canvas.queue_redraw()


func is_area_unlocked(area_id: String) -> bool:
	if _state == null or not AREA_META.has(area_id):
		return false
	if _state.current_area == area_id:
		return true
	match area_id:
		"p1_pipe":
			return true
		"p2_homes":
			return _state.is_flag_true("p1_box_opened")
		"p3_bridge":
			return _state.is_battle_won("B01") or _state.is_flag_true("p2_battle1_won")
		"p4_market":
			return _state.is_flag_true("p3_bridge_crossed")
		"p5_dock":
			return _state.is_flag_true("p4_lift_powered")
		"p6_launch":
			return _state.is_battle_won("B03") or _state.is_flag_true("p5_battle3_won")
	return false


func get_area_unlock_hint(area_id: String) -> String:
	match area_id:
		"p2_homes":
			return "修补3漏点并开启312分线箱"
		"p3_bridge":
			return "击败凡恩核对组(B01)"
		"p4_market":
			return "在断桥与418会合"
		"p5_dock":
			return "完成配电箱接线通电"
		"p6_launch":
			return "解锁旧终端(417)并击败B03"
	return "尚未解锁"


func can_fast_travel_to(area_id: String) -> bool:
	if _state == null or _travel_locked or not AREA_META.has(area_id):
		return false
	if _state.current_area == area_id:
		return false
	if _state.current_area == "p6_launch" and _state.is_flag_true("p6_boss_won"):
		return false
	return is_area_unlocked(area_id)


func get_travel_button() -> Button:
	return _travel_btn


func request_fast_travel_selected() -> bool:
	if not can_fast_travel_to(_selected_area_id):
		return false
	fast_travel_requested.emit(_selected_area_id)
	return true


func refresh_view() -> void:
	if _state == null or _data == null:
		return
	var adef: Dictionary = _data.get_area(_state.current_area)
	var floor_str: String = str(adef.get("floor", ""))
	var area_name: String = str(adef.get("name", _state.current_area))
	_cur_obj_lbl.text = "所在位置：%s · %s\n%s" % [floor_str, area_name, _objective_text]

	var mand_done: int = int(_state.is_battle_won("B01")) + int(_state.is_battle_won("B02")) + int(_state.is_battle_won("B03")) + int(_state.is_battle_won("B04"))
	var opt_done: int = int(_state.is_battle_won("O01")) + int(_state.is_battle_won("O02"))
	var prog: Dictionary = _state.get_clue_progress()
	_summary_lbl.text = "6 区域 | 强制战斗 %d/4 | 可选战斗 %d/2\n必得线索 %d/%d | 补充线索 %d/%d | 结论 %d/4\n光铸点 %d | 持久牌组 %d 张" % [
		mand_done, opt_done,
		int(prog.get("required_found", 0)), int(prog.get("required_total", 8)),
		int(prog.get("optional_found", 0)), int(prog.get("optional_total", 4)),
		_state.synth_done.size(),
		_state.shards,
		_state.deck_entries.size(),
	]

	_refresh_inspector()
	if _map_canvas != null:
		_map_canvas.queue_redraw()


func _refresh_inspector() -> void:
	if _state == null or _data == null:
		return
	var aid: String = _hovered_area_id if _hovered_area_id != "" else _selected_area_id
	if not AREA_META.has(aid):
		aid = _state.current_area
	var adef: Dictionary = _data.get_area(aid)
	var meta: Dictionary = AREA_META[aid] as Dictionary
	var status_str: String = _area_status_label(aid)
	_inspect_title_lbl.text = "[%s] %s · %s（%s）" % [str(meta["code"]), str(meta["floor"]), str(meta["name"]), status_str]

	var lines: Array[String] = []
	lines.append("区域亮点：%s" % str(meta["tag"]))

	# Clues in this area
	var area_clues: Array[String] = []
	for cid: String in _data.clue_order:
		var cdef: Dictionary = _data.get_clue(cid)
		if str(cdef.get("source_area", "")) == aid:
			var got: String = "✓" if _state.has_clue(cid) else "○"
			area_clues.append("%s %s %s" % [got, cid, str(cdef.get("title", ""))])
	if not area_clues.is_empty():
		lines.append("线索记录：\n  " + "\n  ".join(area_clues))

	# Battles in this area
	var area_battles: Array[String] = []
	for bid: String in _data.battle_order:
		var bdef: Dictionary = _data.get_battle(bid)
		if str(bdef.get("area", "")) == aid:
			var won: String = "✓ 已击败" if _state.is_battle_won(bid) else ("▲ 可选待战" if bool(bdef.get("optional", false)) else "◆ 主线待战")
			area_battles.append("%s %s（%s）" % [won, str(bdef.get("name", bid)), bid])
	if not area_battles.is_empty():
		lines.append("遭遇战斗：\n  " + "\n  ".join(area_battles))

	# Connected physical portals
	var exits_lines: Array[String] = []
	for ex_raw: Variant in (adef.get("exits", []) as Array):
		if typeof(ex_raw) != TYPE_DICTIONARY:
			continue
		var ex: Dictionary = ex_raw as Dictionary
		var tgt: String = str(ex.get("target_area", ""))
		var ok: bool = _state.can_transition(aid, tgt)
		var lbl: String = str(ex.get("label", tgt))
		if ok:
			exits_lines.append("● [互通] %s" % lbl)
		else:
			exits_lines.append("○ [锁定] %s — %s" % [lbl, str(ex.get("unlock_hint", "未解锁"))])
	if not exits_lines.is_empty():
		lines.append("物理出入口：\n  " + "\n  ".join(exits_lines))

	_inspect_body_lbl.text = "\n".join(lines)
	_refresh_travel_button()
	_sync_inspector_scrollbar.call_deferred()


func _refresh_travel_button() -> void:
	if _travel_btn == null or _state == null:
		return
	var target_id: String = _selected_area_id if AREA_META.has(_selected_area_id) else _state.current_area
	var meta: Dictionary = AREA_META[target_id] as Dictionary
	if _travel_locked:
		_travel_btn.disabled = true
		_travel_btn.text = "当前剧情锁定 · 无法传送"
	elif target_id == _state.current_area:
		_travel_btn.disabled = true
		_travel_btn.text = "前往此区域（当前所在）"
	elif _state.current_area == "p6_launch" and _state.is_flag_true("p6_boss_won"):
		_travel_btn.disabled = true
		_travel_btn.text = "起飞在即 · 无法离开"
	elif not is_area_unlocked(target_id):
		_travel_btn.disabled = true
		_travel_btn.text = "未解锁：%s" % get_area_unlock_hint(target_id)
	else:
		_travel_btn.disabled = false
		_travel_btn.text = "前往此区域（%s %s）" % [str(meta["code"]), str(meta["name"])]


func _sync_inspector_scrollbar() -> void:
	if _inspect_scroll == null or _inspect_body_lbl == null:
		return
	var vbar: VScrollBar = _inspect_scroll.get_v_scroll_bar()
	var content_h: float = _inspect_body_lbl.get_combined_minimum_size().y
	var view_h: float = _inspect_scroll.size.y
	var overflows: bool = (view_h > 4.0 and content_h > view_h + 2.0)
	_inspect_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if overflows else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	if vbar != null:
		vbar.visible = overflows


func _area_status_label(aid: String) -> String:
	if _state == null:
		return "未到达"
	if _state.current_area == aid:
		return "当前所在"
	match aid:
		"p1_pipe":
			return "已完成" if _state.is_flag_true("p1_box_opened") else "探索中"
		"p2_homes":
			if _state.is_battle_won("B01"):
				return "已完成"
			return "已解锁" if _state.is_flag_true("p1_box_opened") else "未解锁"
		"p3_bridge":
			if _state.is_flag_true("p3_bridge_crossed"):
				return "已完成"
			return "已解锁" if _state.is_battle_won("B01") else "未解锁"
		"p4_market":
			if _state.is_flag_true("p4_lift_powered"):
				return "已完成"
			return "已解锁" if _state.is_flag_true("p3_bridge_crossed") else "未解锁"
		"p5_dock":
			if _state.is_battle_won("B03"):
				return "已完成"
			return "已解锁" if _state.is_flag_true("p4_lift_powered") else "未解锁"
		"p6_launch":
			if _state.is_battle_won("B04"):
				return "已通关"
			return "已解锁" if _state.is_battle_won("B03") else "未解锁"
	return "未到达"


func _is_link_open(from_id: String, to_id: String) -> bool:
	if _state == null:
		return false
	return _state.can_transition(from_id, to_id)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _map_canvas != null:
		_map_canvas.queue_redraw()


func _on_map_gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var mm: InputEventMouseMotion = ev as InputEventMouseMotion
		var hit: String = ""
		for aid: String in _card_rects.keys():
			if (_card_rects[aid] as Rect2).has_point(mm.position):
				hit = aid
				break
		if hit != _hovered_area_id:
			_hovered_area_id = hit
			_refresh_inspector()
			if _map_canvas != null:
				_map_canvas.queue_redraw()
	elif ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			for aid: String in _card_rects.keys():
				if (_card_rects[aid] as Rect2).has_point(mb.position):
					select_area(aid)
					break


func _draw_map_icon(slot_key: String, center: Vector2, sz: float, mod: Color = Color.WHITE) -> bool:
	var tex: Texture2D = PrologueTheme.load_map_icon(slot_key)
	if tex == null:
		return false
	_map_canvas.draw_texture_rect(tex, Rect2(center - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), false, mod)
	return true


func _draw_dashed_line(p0: Vector2, p1: Vector2, col: Color, width: float = 2.0, dash_len: float = 7.0, gap_len: float = 5.0) -> void:
	var diff: Vector2 = p1 - p0
	var total: float = diff.length()
	if total < 1.0:
		return
	var dir: Vector2 = diff / total
	var d: float = 0.0
	while d < total:
		var seg_end: float = minf(d + dash_len, total)
		_map_canvas.draw_line(p0 + dir * d, p0 + dir * seg_end, col, width)
		d += dash_len + gap_len


func _art_rect() -> Rect2:
	var sz: Vector2 = _map_canvas.size
	var aspect: float = _map_art_aspect if _map_art_aspect > 0.01 else MAP_FALLBACK_ASPECT
	var canvas_aspect: float = sz.x / maxf(1.0, sz.y)
	# Cover-fit: the key art always fills the whole map canvas, markers use the
	# exact same rect so pins stay glued to their floors at any window size.
	if canvas_aspect > aspect:
		var h: float = sz.x / aspect
		return Rect2(0.0, (sz.y - h) * 0.5, sz.x, h)
	var w: float = sz.y * aspect
	return Rect2((sz.x - w) * 0.5, 0.0, w, sz.y)


func _area_map_point(aid: String, art: Rect2) -> Vector2:
	var norm: Vector2 = AREA_MAP_POS.get(aid, Vector2(0.5, 0.5)) as Vector2
	return Vector2(art.position.x + norm.x * art.size.x, art.position.y + norm.y * art.size.y)


func _draw_world_map() -> void:
	if _map_canvas == null or _state == null or _data == null:
		return
	var sz: Vector2 = _map_canvas.size
	if sz.x < 120.0 or sz.y < 120.0:
		return
	var font_reg: Font = UiTheme.get_ui_font()
	var font_bld: Font = UiTheme.get_ui_font_bold()
	var art: Rect2 = _art_rect()
	_card_rects.clear()

	_draw_floor_labels(art, font_reg, font_bld)
	_draw_route_links(art, font_reg)
	for aid: String in AREA_META.keys():
		_draw_area_marker(aid, art, font_reg, font_bld)


func _draw_floor_labels(art: Rect2, font_reg: Font, font_bld: Font) -> void:
	for row: Dictionary in FLOOR_ROWS:
		var fl: String = str(row["floor"])
		var fy: float = float(FLOOR_MAP_POS.get(fl, 0.5))
		var base: Vector2 = Vector2(art.position.x + 14.0, art.position.y + fy * art.size.y + 6.0)
		var shadow: Color = Color(0.0, 0.025, 0.03, 0.90)
		# Brass floor stamp with a heavy dark outline so it reads over bright art.
		_map_canvas.draw_string_outline(font_bld, base, fl, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 8, shadow)
		_map_canvas.draw_string(font_bld, base, fl, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, PrologueTheme.COL_GOLD_BRIGHT)
		var title: String = str(row["title"])
		if fl == "9F":
			# Keep the long 9F subtitle narrow so it never collides with the P2 pin.
			var l1: String = "管廊 · 聚居区"
			var l2: String = "断桥"
			_map_canvas.draw_string_outline(font_reg, base + Vector2(2.0, 17.0), l1, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, shadow)
			_map_canvas.draw_string(font_reg, base + Vector2(2.0, 17.0), l1, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PrologueTheme.COL_TEXT_WARM)
			_map_canvas.draw_string_outline(font_reg, base + Vector2(2.0, 29.0), l2, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, shadow)
			_map_canvas.draw_string(font_reg, base + Vector2(2.0, 29.0), l2, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PrologueTheme.COL_TEXT_WARM)
		else:
			_map_canvas.draw_string_outline(font_reg, base + Vector2(2.0, 17.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, shadow)
			_map_canvas.draw_string(font_reg, base + Vector2(2.0, 17.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, PrologueTheme.COL_TEXT_WARM)


func _draw_route_links(art: Rect2, _font_reg: Font) -> void:
	for lk: Dictionary in LINKS:
		var fa: String = str(lk["from"])
		var ta: String = str(lk["to"])
		if not AREA_META.has(fa) or not AREA_META.has(ta):
			continue
		var open: bool = _is_link_open(fa, ta)
		var kind: String = str(lk["kind"])
		var a: Vector2 = _area_map_point(fa, art)
		var b: Vector2 = _area_map_point(ta, art)
		var pts: Array[Vector2] = []
		var mid: Vector2 = (a + b) * 0.5
		if kind == "horiz":
			# 9F's three regions share one continuous floor; a through-line would
			# visually run P2 -> P1 -> P3. Show the door icon only, and let the
			# inspector list the real exits.
			_draw_map_icon("door", mid, 22.0, Color(1, 1, 1, 0.96) if open else Color(0.62, 0.72, 0.70, 0.85))
			continue
		# Route the lift links down the elevator shaft that is already drawn
		# in the key art, then spur out to each floor's region pin.
		var sx: float = art.position.x + SHAFT_X_NORM * art.size.x
		pts.append(a)
		pts.append(Vector2(sx, a.y))
		pts.append(Vector2(sx, b.y))
		pts.append(b)
		mid = Vector2(sx, (a.y + b.y) * 0.5)
		var line_col: Color = PrologueTheme.COL_GOLD_BRIGHT if open else Color("#8FB0AD")
		var shadow_col: Color = Color(0.0, 0.02, 0.025, 0.66)
		if open:
			for i: int in range(pts.size() - 1):
				_map_canvas.draw_line(pts[i], pts[i + 1], shadow_col, 5.0, true)
			for i: int in range(pts.size() - 1):
				_map_canvas.draw_line(pts[i], pts[i + 1], Color(line_col.r, line_col.g, line_col.b, 0.96), 2.2, true)
		else:
			for i: int in range(pts.size() - 1):
				_draw_dashed_line(pts[i], pts[i + 1], shadow_col, 4.0, 7.0, 5.0)
				_draw_dashed_line(pts[i], pts[i + 1], Color(line_col.r, line_col.g, line_col.b, 0.92), 1.8, 7.0, 5.0)
		var icon_slot: String = "elevator" if kind == "vert" else "door"
		_draw_map_icon(icon_slot, mid, 22.0, Color(1, 1, 1, 0.96) if open else Color(0.62, 0.72, 0.70, 0.85))


func _draw_area_marker(aid: String, art: Rect2, font_reg: Font, font_bld: Font) -> void:
	var meta: Dictionary = AREA_META[aid] as Dictionary
	var pos: Vector2 = _area_map_point(aid, art)
	var is_current: bool = (_state.current_area == aid)
	var is_selected: bool = (_selected_area_id == aid)
	var is_hovered: bool = (_hovered_area_id == aid)
	var status_str: String = _area_status_label(aid)
	var is_locked: bool = (status_str == "未解锁")
	var pin_r: float = 21.0
	var label_w: float = 154.0
	var label_h: float = 40.0
	var label_rect: Rect2 = Rect2(pos.x - label_w * 0.5, pos.y + pin_r + 4.0, label_w, label_h)
	# Keep the label inside the art so it never disappears under the panel edge.
	label_rect.position.x = clampf(label_rect.position.x, art.position.x + 4.0, art.end.x - label_w - 4.0)
	label_rect.position.y = clampf(label_rect.position.y, art.position.y + 4.0, art.end.y - label_h - 4.0)
	var hit_left: float = minf(pos.x - pin_r - 6.0, label_rect.position.x)
	var hit_right: float = maxf(pos.x + pin_r + 6.0, label_rect.end.x)
	var hit_top: float = pos.y - pin_r - 6.0
	var hit_bottom: float = label_rect.end.y + 4.0
	_card_rects[aid] = Rect2(hit_left, hit_top, hit_right - hit_left, hit_bottom - hit_top)

	var fill: Color = Color("#D4A853") if is_current else (Color(0.035, 0.135, 0.145, 0.96) if not is_locked else Color(0.025, 0.065, 0.070, 0.92))
	var rim: Color = PrologueTheme.COL_GOLD_BRIGHT if is_current else (PrologueTheme.COL_CYAN if (is_selected or is_hovered) else (PrologueTheme.COL_GOLD if not is_locked else Color("#4E6664")))
	var label_bg: Color = Color(0.012, 0.045, 0.050, 0.90) if not is_locked else Color(0.010, 0.030, 0.032, 0.86)
	var label_rim: Color = PrologueTheme.COL_CYAN if (is_selected or is_hovered) else rim
	_map_canvas.draw_rect(label_rect, label_bg)
	_map_canvas.draw_rect(label_rect, label_rim, false, 1.6 if (is_selected or is_hovered or is_current) else 1.0)

	var title_txt: String = "%s %s · %s" % [str(meta["code"]), str(meta["name"]), str(meta["floor"])]
	var title_col: Color = PrologueTheme.COL_GOLD_BRIGHT if is_current else (PrologueTheme.COL_TEXT_WARM if not is_locked else Color("#9DB5B2"))
	_map_canvas.draw_string(font_bld, label_rect.position + Vector2(8.0, 16.0), title_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, title_col)
	var status_col: Color = PrologueTheme.COL_GREEN if (status_str == "已完成" or status_str == "已通关") else (PrologueTheme.COL_GOLD_BRIGHT if is_current else (PrologueTheme.COL_CYAN if status_str == "已解锁" else Color("#7F9694")))
	_map_canvas.draw_string(font_reg, label_rect.position + Vector2(8.0, 32.0), status_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, status_col)

	# Pin with a dark halo so it reads over busy key art.
	_map_canvas.draw_circle(pos + Vector2(0.0, 2.0), pin_r + 4.0, Color(0.0, 0.02, 0.025, 0.55))
	_map_canvas.draw_circle(pos, pin_r, fill)
	_map_canvas.draw_arc(pos, pin_r, 0.0, TAU, 40, rim, 2.6, true)
	_map_canvas.draw_arc(pos, pin_r - 3.0, 0.0, TAU, 40, Color(1, 1, 1, 0.18 if not is_locked else 0.06), 1.2, true)
	var code_txt: String = str(meta["code"])
	var code_size: Vector2 = font_bld.get_string_size(code_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
	var code_col: Color = Color("#081A1C") if is_current else (PrologueTheme.COL_TEXT_WARM if not is_locked else Color("#7F9694"))
	_map_canvas.draw_string(font_bld, pos + Vector2(-code_size.x * 0.5, 5.0), code_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, code_col)

	if is_current:
		var pulse: float = 0.6 + 0.4 * sin(_t * 4.5)
		_map_canvas.draw_arc(pos, pin_r + 5.0 + 2.0 * pulse, 0.0, TAU, 44, Color(0.94, 0.79, 0.46, 0.45 + 0.35 * pulse), 2.0, true)
		# Main-objective diamond above the current pin.
		var dpos: Vector2 = pos + Vector2(16.0, -16.0)
		var dia: PackedVector2Array = PackedVector2Array([dpos + Vector2(0, -7), dpos + Vector2(6, 0), dpos + Vector2(0, 7), dpos + Vector2(-6, 0)])
		_map_canvas.draw_colored_polygon(dia, PrologueTheme.COL_GOLD_BRIGHT)
		_map_canvas.draw_polyline(PackedVector2Array([dia[0], dia[1], dia[2], dia[3], dia[0]]), Color(0.02, 0.06, 0.06, 0.9), 1.4, true)
	if is_selected or is_hovered:
		_map_canvas.draw_arc(pos, pin_r + 4.0, 0.0, TAU, 44, Color(0.84, 1.0, 0.95, 0.92), 2.0, true)


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_M or ke.keycode == KEY_ESCAPE):
			get_viewport().set_input_as_handled()
			close_map()
