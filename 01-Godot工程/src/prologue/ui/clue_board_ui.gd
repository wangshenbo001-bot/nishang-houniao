class_name PrologueClueBoard
extends Control
## 《航行真相推演星图》——v2.0 商业旗舰关联式侦探线索推演板
## 100% 兼容序章 S01–S04 拖拽/点击三槽拼合教学、渐进分组标签页与所有既有自动化测试，
## 并升级为四主题认知星群 + 人物线/星轨线/异常线动态粒子因果连线 + 五阶防剧透阶段推演结论。

signal closed
signal synth_succeeded(synth_id: String, result_text: String, question: String)
signal synth_failed
signal tutorial_skipped

# Kept for backwards compatibility with any external readers of the old tab list.
const CATEGORIES: Array[Dictionary] = [
	{ "id": "all", "label": "全部" },
	{ "id": "father", "label": "父亲" },
	{ "id": "fan", "label": "凡恩" },
	{ "id": "city", "label": "夜城" },
	{ "id": "tech", "label": "技术" },
]

# Four short archive labels derived from synth.json's titles / results / questions.
const GROUP_TAB_LABELS: Dictionary = {
	"S01": "第七号载体",
	"S02": "封闭天幕",
	"S03": "父亲的线",
	"S04": "上行信号",
}

const BOARD_BG_PATH: String = "res://assets/prologue/ui/clue_board_bg.png"
const FALLBACK_CLUE_ICON: String = "res://assets/icons/map_clue.png"

const THREAD_TYPES: Array[Dictionary] = [
	{ "id": "all", "label": "全部连线", "color": Color("#EAF6FF") },
	{ "id": "person", "label": "人物线", "color": Color("#FFB830") },
	{ "id": "orbit", "label": "星轨线", "color": Color("#00E5FF") },
	{ "id": "anomaly", "label": "异常线", "color": Color("#C75CFF") },
]

## 证据节点间的因果关联边（构成互动星图推演网络；每条边均对应共享物证、编号、频率或人际关联，四组 S01–S04 各自闭合且跨组互印）
const CAUSAL_EDGES: Array[Dictionary] = [
	# S01 第七号载体闭合三角 (C01 + C03 + C04)
	{ "from": "C01", "to": "C03", "type": "person", "label": "312 工程与第七号绑定" },
	{ "from": "C03", "to": "C04", "type": "person", "label": "宿主 417 活体回收令" },
	{ "from": "C01", "to": "C04", "type": "person", "label": "312 载体优先级 0 密令" },
	# S03 父亲与凡恩闭合三角 + 跨组人际溯源 (C07 + C08 + C10)
	{ "from": "C01", "to": "C07", "type": "person", "label": "注销工程负责人溯源" },
	{ "from": "C04", "to": "C07", "type": "person", "label": "监督凡恩与回收密令" },
	{ "from": "C07", "to": "C10", "type": "person", "label": "312 隐瞒真相的抉择" },
	{ "from": "C08", "to": "C10", "type": "person", "label": "未入册缺口与最后留言" },
	{ "from": "C07", "to": "C08", "type": "person", "label": "逆熵项目与第七号建档" },
	# 核心异常跨组证据链
	{ "from": "C03", "to": "C08", "type": "anomaly", "label": "99.7% 零排异同步率" },
	{ "from": "C04", "to": "C08", "type": "anomaly", "label": "不得损坏核心的理由" },
	# S02 封闭天幕闭合三角 (C06 + C11 + C12)
	{ "from": "C06", "to": "C12", "type": "orbit", "label": "模拟天幕与 12 等距节点" },
	{ "from": "C06", "to": "C11", "type": "orbit", "label": "封闭边界与迁徙名册" },
	{ "from": "C11", "to": "C12", "type": "orbit", "label": "保留地外沿封锁中继" },
	{ "from": "C02", "to": "C06", "type": "orbit", "label": "第九层上行指向天幕" },
	{ "from": "C09", "to": "C12", "type": "orbit", "label": "外频中继与天幕上方残响" },
	# S04 上行信号闭合三角 (C02 + C05 + C09) + 保留地双证
	{ "from": "C02", "to": "C05", "type": "anomaly", "label": "配额计数与非市政上行" },
	{ "from": "C02", "to": "C09", "type": "anomaly", "label": "13 秒脉冲与上方接收" },
	{ "from": "C05", "to": "C09", "type": "anomaly", "label": "灯盏配额与外频「配额」" },
	{ "from": "C09", "to": "C11", "type": "anomaly", "label": "「保留地」双证互印" },
]

const SPEAKER_MEMO_QUOTES: Dictionary = {
	"C01": "418：「铜线是从箱子内部烧熔的——312 当年亲手掐断了市政追踪。」",
	"C02": "418：「每 13 秒一次上行脉冲，频率居然和你的右臂核心完全一致。」",
	"C03": "418：「先保命，后反抗——这不是常规义体固件的写法，312 给你的右臂核心写死了底层协议。」",
	"C04": "托马：「优先级 0、活体回收。普通巡逻队拿不到这种级别的密令。」",
	"C05": "伊内斯：「每一盏灯后面都是一个人。灯熄了，他们连汤都不肯留一碗。」",
	"C06": "418：「98% 亮度的模拟天空……我们头顶上根本没有星图。」",
	"C07": "7：「项目注销、负责人身亡，但监督者直到今天还坐在高处。」",
	"C08": "苗岚：「新历 381 年植入，同步率 99.7%，零排异——这不像是巧合。」",
	"C09": "7：「我把杂音滤掉了四层，残片是从天幕正上方压下来的。」",
	"C10": "418：「『名单上没有你，这是唯一的空』……他把整个缺口留给了你。」",
	"C11": "老陈：「写着自愿登记，可十年来走掉的人，一封回信都没寄回来。」",
	"C12": "418：「十二个等距节点，每三十秒同步一次——像一只悬在天上的锁。」",
}


class DraggableClueButton:
	extends Button
	var clue_id: String = ""
	var card_title: String = ""
	var card_icon: Texture2D = null

	func _get_drag_data(_at_position: Vector2) -> Variant:
		if disabled or clue_id == "":
			return null
		var preview: PanelContainer = PanelContainer.new()
		preview.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.025, 0.090, 0.100, 0.97), PrologueTheme.COL_GOLD_BRIGHT, 1, 8, 12, 8))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		preview.add_child(hb)
		if card_icon != null:
			var ir: TextureRect = TextureRect.new()
			ir.texture = card_icon
			ir.custom_minimum_size = Vector2(40.0, 40.0)
			ir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ir.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hb.add_child(ir)
		var lbl: Label = Label.new()
		lbl.text = card_title
		lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
		lbl.add_theme_font_size_override("font_size", 15)
		hb.add_child(lbl)
		set_drag_preview(preview)
		return { "clue_id": clue_id }


class DropSlotButton:
	extends Button
	signal clue_dropped(slot_index: int, clue_id: String)
	var slot_index: int = 0

	func _can_drop_data(_at_position: Vector2, drag_data: Variant) -> bool:
		return typeof(drag_data) == TYPE_DICTIONARY and (drag_data as Dictionary).has("clue_id")

	func _drop_data(_at_position: Vector2, drag_data: Variant) -> void:
		if typeof(drag_data) == TYPE_DICTIONARY:
			var cid: String = str((drag_data as Dictionary).get("clue_id", ""))
			if cid != "":
				clue_dropped.emit(slot_index, cid)


class DeductionThreadOverlay:
	extends Control
	var edges: Array[Dictionary] = []
	var card_lookup: Callable
	var selected_id: String = ""
	var _t: float = 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func set_graph(p_edges: Array[Dictionary], p_selected: String) -> void:
		edges = p_edges
		selected_id = p_selected
		queue_redraw()

	func _thread_color(ttype: String) -> Color:
		match ttype:
			"person":
				return V2MetaUiChrome.COL_ENTROPY_GOLD
			"orbit":
				return V2MetaUiChrome.COL_CYBER_CYAN
			"anomaly":
				return V2MetaUiChrome.COL_COSMIC_VIOLET
			_:
				return V2MetaUiChrome.COL_ENTROPY_GOLD

	func _draw() -> void:
		# 1. Cosmic constellation rings & telemetry coordinates behind the evidence board
		var sz: Vector2 = size
		if sz.x > 60.0 and sz.y > 60.0:
			var ctr: Vector2 = sz * 0.5
			var base_r: float = minf(sz.x, sz.y) * 0.44
			for rm: float in [0.45, 0.78, 1.08]:
				draw_arc(ctr, base_r * rm, 0.0, TAU, 72, Color(0.0, 0.90, 1.0, 0.10), 1.1, true)
			var rot: float = _t * 0.06
			draw_arc(ctr, base_r * 0.92, rot, rot + PI * 0.65, 32, Color(0.78, 0.36, 1.0, 0.18), 1.4, true)
			draw_arc(ctr, base_r * 0.92, rot + PI, rot + PI * 1.55, 32, Color(1.0, 0.72, 0.19, 0.18), 1.4, true)
			# Subtle star-chart coordinate grid & corner coordinates
			var step_x: float = 84.0
			var gx: float = step_x
			while gx < sz.x:
				draw_line(Vector2(gx, 0.0), Vector2(gx, sz.y), Color(0.0, 0.90, 1.0, 0.045), 1.0)
				gx += step_x
			var step_y: float = 64.0
			var gy: float = step_y
			while gy < sz.y:
				draw_line(Vector2(0.0, gy), Vector2(sz.x, gy), Color(0.0, 0.90, 1.0, 0.045), 1.0)
				gy += step_y

		if edges.is_empty() or not card_lookup.is_valid():
			return
		var my_pos: Vector2 = global_position
		for ei: int in range(edges.size()):
			var ed: Dictionary = edges[ei]
			var fid: String = str(ed["from"])
			var tid: String = str(ed["to"])
			var c_from: Control = card_lookup.call(fid) as Control
			var c_to: Control = card_lookup.call(tid) as Control
			if c_from == null or c_to == null or not is_instance_valid(c_from) or not is_instance_valid(c_to):
				continue
			if not c_from.is_visible_in_tree() or not c_to.is_visible_in_tree():
				continue
			var r_a: Rect2 = c_from.get_global_rect()
			var r_b: Rect2 = c_to.get_global_rect()
			var p_a: Vector2 = r_a.get_center() - my_pos
			var p_b: Vector2 = r_b.get_center() - my_pos
			var base_col: Color = _thread_color(str(ed.get("type", "person")))
			var is_hi: bool = (selected_id != "" and (fid == selected_id or tid == selected_id))
			var alpha: float = 0.96 if is_hi else (0.28 if selected_id != "" else 0.62)

			var mid: Vector2 = (p_a + p_b) * 0.5
			var diff: Vector2 = p_b - p_a
			var perp: Vector2 = Vector2(-diff.y, diff.x).normalized()
			var curve_sign: float = 1.0 if (ei % 2 == 0) else -1.0
			var ctrl: Vector2 = mid + perp * clampf(diff.length() * 0.14, 12.0, 34.0) * curve_sign

			var pts: PackedVector2Array = PackedVector2Array()
			var pts_hi: PackedVector2Array = PackedVector2Array()
			for s: int in range(17):
				var t: float = float(s) / 16.0
				var inv: float = 1.0 - t
				var pt: Vector2 = inv * inv * p_a + 2.0 * inv * t * ctrl + t * t * p_b
				pts.append(pt)
				pts_hi.append(pt + perp * 2.2)

			# Multi-filament glowing laser causal link
			draw_polyline(pts, Color(base_col.r, base_col.g, base_col.b, alpha * (0.34 if is_hi else 0.18)), 7.5 if is_hi else 4.5, true)
			draw_polyline(pts, Color(base_col.r, base_col.g, base_col.b, alpha), 2.4 if is_hi else 1.5, true)
			if is_hi:
				draw_polyline(pts_hi, Color(1.0, 0.98, 0.90, 0.72), 1.1, true)
				draw_arc(p_a, 7.0, 0.0, TAU, 16, base_col, 1.5, true)
				draw_arc(p_b, 7.0, 0.0, TAU, 16, base_col, 1.5, true)

			# Animated travelling laser pulse nodes
			var speed: float = 0.68 if is_hi else 0.36
			var pt_t: float = fmod(_t * speed + float(ei) * 0.17, 1.0)
			var inv_p: float = 1.0 - pt_t
			var pulse_pt: Vector2 = inv_p * inv_p * p_a + 2.0 * inv_p * pt_t * ctrl + pt_t * pt_t * p_b
			draw_circle(pulse_pt, 6.0 if is_hi else 3.8, Color(base_col.r, base_col.g, base_col.b, alpha * 0.42))
			draw_circle(pulse_pt, 3.2 if is_hi else 2.2, Color(1.0, 0.98, 0.92, alpha))


var _state: PrologueStateManager = null
var _data: PrologueData = null
var _tutorial_mode: bool = false
var _active_category: String = "all"
var _active_thread_filter: String = "all"
var _selected_clue_id: String = ""
var _slots: Array[String] = ["", "", ""]

var _header_lbl: Label = null
var _progress_lbl: Label = null
var _tutorial_banner: PanelContainer = null
var _tutorial_banner_lbl: Label = null
var _cluster_hb: HBoxContainer = null
var _cat_hb: HBoxContainer = null
var _cat_btns: Dictionary[String, Button] = {}
var _thread_btns: Dictionary[String, Button] = {}
var _clue_scroll: ScrollContainer = null
var _clue_grid: GridContainer = null
var _thread_overlay: DeductionThreadOverlay = null
var _clue_cards: Dictionary[String, Button] = {}
var _clue_icons: Dictionary[String, Texture2D] = {}
var _empty_state: CenterContainer = null
var _empty_icon: TextureRect = null
var _empty_title_lbl: Label = null
var _empty_body_lbl: Label = null
var _slot_btns: Array[Button] = []
var _synth_btn: Button = null
var _clear_btn: Button = null
var _status_lbl: Label = null
var _detail_icon: TextureRect = null
var _detail_title: Label = null
var _detail_meta: Label = null
var _detail_scroll: ScrollContainer = null
var _detail_inner: VBoxContainer = null
var _detail_body: Label = null
var _detail_quote_lbl: Label = null
var _syn_hdr_lbl: Label = null
var _synthesis_lbl: Label = null
var _conclusions_vb: VBoxContainer = null
var _questions_vb: VBoxContainer = null
var _close_btn: Button = null

var _hover_panel: PanelContainer = null
var _hover_icon: TextureRect = null
var _hover_title: Label = null
var _hover_meta: Label = null
var _hover_body: Label = null
var _hover_clue_id: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	var bg: V2MetaUiChrome.TitaniumAstrolabeBackdrop = V2MetaUiChrome.TitaniumAstrolabeBackdrop.new()
	bg.setup(V2MetaUiChrome.BG_CLUE_BOARD, V2MetaUiChrome.COL_COSMIC_VIOLET)
	add_child(bg)

	var frame: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 20.0
	frame.offset_right = -20.0
	frame.offset_top = 14.0
	frame.offset_bottom = -14.0
	frame.header_plate_enabled = true
	frame.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		Color(0.020, 0.042, 0.082, 0.68),
		16, 12, 20.0, 24.0, "// NEURO.DEDUCTION", true, true
	)
	add_child(frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	frame.add_child(root_vb)

	# Header bar
	var header_hb: HBoxContainer = HBoxContainer.new()
	header_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(header_hb)

	_header_lbl = Label.new()
	_header_lbl.text = "航行真相推演星图 · 线索拼合"
	V2MetaUiChrome.style_cyber_title(_header_lbl, 23, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	header_hb.add_child(_header_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.text = "必得 0/8 · 补充 0/4"
	V2MetaUiChrome.style_cyber_telemetry(_progress_lbl, 13, V2MetaUiChrome.COL_CYBER_CYAN)
	header_hb.add_child(_progress_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hb.add_child(sp)

	_close_btn = Button.new()
	_close_btn.text = "关闭 [Tab / Esc]"
	_close_btn.custom_minimum_size = Vector2(130.0, 36.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(_on_close_pressed)
	header_hb.add_child(_close_btn)

	# 4 Thematic Deduction Cluster Header Bar (Epistemic-Gated)
	_cluster_hb = HBoxContainer.new()
	_cluster_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(_cluster_hb)

	# Tutorial banner (S01 guided mode)
	_tutorial_banner = V2MetaUiChrome.CyberArmorPanel.new()
	_tutorial_banner.visible = false
	(_tutorial_banner as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.036, 0.080, 0.130, 0.92),
		12, 8, 12.0, 12.0, "", false, false
	)
	root_vb.add_child(_tutorial_banner)

	var tb_hb: HBoxContainer = HBoxContainer.new()
	tb_hb.add_theme_constant_override("separation", 12)
	_tutorial_banner.add_child(tb_hb)

	var tb_lbl: Label = Label.new()
	tb_lbl.text = "【418 引导教学】点击或拖拽 C01（312号封条）+ C03（逆熵核心）+ C04（回收优先级）进入下方 3 个拼合槽，点击「拼合」得出结论 S01。"
	_tutorial_banner_lbl = tb_lbl
	tb_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(tb_lbl, 13, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	tb_hb.add_child(tb_lbl)

	var skip_btn: Button = Button.new()
	skip_btn.text = "跳过教学"
	V2MetaUiChrome.style_cyber_button(skip_btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD)
	skip_btn.pressed.connect(skip_tutorial)
	tb_hb.add_child(skip_btn)

	# Main 2-column body
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(body_hb)

	# Column 1: unlocked conclusion tabs + thread filters + linked constellation board + workbench
	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.size_flags_stretch_ratio = 1.55
	left_vb.add_theme_constant_override("separation", 8)
	body_hb.add_child(left_vb)

	var filter_row: HBoxContainer = HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 8)
	left_vb.add_child(filter_row)

	_cat_hb = HBoxContainer.new()
	_cat_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cat_hb.add_theme_constant_override("separation", 6)
	filter_row.add_child(_cat_hb)

	var thread_hb: HBoxContainer = HBoxContainer.new()
	thread_hb.add_theme_constant_override("separation", 5)
	filter_row.add_child(thread_hb)
	for td: Dictionary in THREAD_TYPES:
		var t_id: String = str(td["id"])
		var tcol: Color = td["color"] as Color
		var tb: Button = Button.new()
		tb.text = str(td["label"])
		tb.toggle_mode = true
		tb.add_theme_font_size_override("font_size", 12)
		V2MetaUiChrome.style_cyber_button(tb, tcol, tcol.lightened(0.25), Color(0.028, 0.056, 0.104, 0.88), 10, 4, 8.0, 8.0, false)
		tb.add_theme_color_override("font_color", tcol)
		tb.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
		tb.pressed.connect(func() -> void: set_thread_filter(t_id))
		thread_hb.add_child(tb)
		_thread_btns[t_id] = tb
	(_thread_btns["all"] as Button).set_pressed_no_signal(true)

	_build_board(left_vb)
	_build_workbench(left_vb)
	_build_right_column(body_hb)
	_build_hover_panel()


func _build_board(parent: VBoxContainer) -> void:
	var board_frame: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	board_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_frame.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		Color(0.014, 0.030, 0.062, 0.72),
		6, 6, 16.0, 18.0, "", false, false
	)
	parent.add_child(board_frame)

	var board_stack: Control = Control.new()
	board_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_stack.custom_minimum_size = Vector2(0.0, 210.0)
	board_stack.clip_contents = true
	board_frame.add_child(board_stack)

	var bg_tex: TextureRect = TextureRect.new()
	bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tex.texture = PrologueTheme.load_tex_optional(BOARD_BG_PATH)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_TILE
	bg_tex.modulate = Color(0.55, 0.72, 0.76, 0.35)
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_stack.add_child(bg_tex)

	# Luminous Causal Threads Layer
	_thread_overlay = DeductionThreadOverlay.new()
	_thread_overlay.card_lookup = Callable(self, "_lookup_clue_card")
	board_stack.add_child(_thread_overlay)

	_clue_scroll = ScrollContainer.new()
	_clue_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clue_scroll.offset_left = 4.0
	_clue_scroll.offset_top = 4.0
	_clue_scroll.offset_right = -4.0
	_clue_scroll.offset_bottom = -4.0
	_clue_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	board_stack.add_child(_clue_scroll)

	var board_margin: MarginContainer = MarginContainer.new()
	board_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_margin.add_theme_constant_override("margin_left", 8)
	board_margin.add_theme_constant_override("margin_right", 10)
	board_margin.add_theme_constant_override("margin_top", 8)
	board_margin.add_theme_constant_override("margin_bottom", 20)
	_clue_scroll.add_child(board_margin)

	_clue_grid = GridContainer.new()
	_clue_grid.columns = 3
	_clue_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clue_grid.add_theme_constant_override("h_separation", 14)
	_clue_grid.add_theme_constant_override("v_separation", 14)
	board_margin.add_child(_clue_grid)

	_empty_state = _build_empty_state()
	_empty_state.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_empty_state.offset_left = 16.0
	_empty_state.offset_top = 12.0
	_empty_state.offset_right = -16.0
	_empty_state.offset_bottom = -12.0
	board_stack.add_child(_empty_state)


func _build_empty_state() -> CenterContainer:
	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	center.add_child(vb)

	_empty_icon = TextureRect.new()
	_empty_icon.texture = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	_empty_icon.custom_minimum_size = Vector2(64.0, 64.0)
	_empty_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_empty_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_empty_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_empty_icon.modulate = Color(1.0, 1.0, 1.0, 0.42)
	vb.add_child(_empty_icon)

	_empty_title_lbl = Label.new()
	_empty_title_lbl.text = "板上还没有线索"
	_empty_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_empty_title_lbl.add_theme_font_size_override("font_size", 19)
	_empty_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(_empty_title_lbl)

	_empty_body_lbl = Label.new()
	_empty_body_lbl.text = "继续探索夜城。获得的线索会像全息节点一样钉在这张星图上，自动浮现因果连线；完成拼合后，新的分组才会解锁。"
	_empty_body_lbl.custom_minimum_size = Vector2(420.0, 0.0)
	_empty_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_body_lbl.add_theme_font_size_override("font_size", 13)
	_empty_body_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	vb.add_child(_empty_body_lbl)

	_set_mouse_ignore_recursive(center)
	return center


func _build_workbench(parent: VBoxContainer) -> void:
	var synth_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	synth_panel.configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.024, 0.050, 0.096, 0.84),
		12, 8, 14.0, 16.0, "// DECRYPT.WORKBENCH", true, false
	)
	parent.add_child(synth_panel)

	var synth_vb: VBoxContainer = VBoxContainer.new()
	synth_vb.add_theme_constant_override("separation", 6)
	synth_panel.add_child(synth_vb)

	var sw_lbl: Label = Label.new()
	sw_lbl.text = "◆ 拼合解密工作台（点击线索高亮证据链并入槽，或拖拽到槽位；点击槽位取出）"
	V2MetaUiChrome.style_cyber_label(sw_lbl, 12, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	synth_vb.add_child(sw_lbl)

	var slot_hb: HBoxContainer = HBoxContainer.new()
	slot_hb.add_theme_constant_override("separation", 8)
	synth_vb.add_child(slot_hb)

	_slot_btns = []
	for si: int in range(3):
		var sb: DropSlotButton = DropSlotButton.new()
		sb.slot_index = si
		sb.custom_minimum_size = Vector2(140.0, 44.0)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.text = "槽位 %d（空）" % (si + 1)
		V2MetaUiChrome.style_cyber_button(sb, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.022, 0.048, 0.088, 0.90), 8, 6, 9.0, 9.0, false)
		sb.pressed.connect(func() -> void: clear_slot(si))
		sb.clue_dropped.connect(func(idx: int, cid: String) -> void: set_slot(idx, cid))
		slot_hb.add_child(sb)
		_slot_btns.append(sb)

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 8)
	synth_vb.add_child(act_hb)

	_status_lbl = Label.new()
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.text = "放入 3 条相关线索尝试拼合。"
	V2MetaUiChrome.style_cyber_label(_status_lbl, 12, Color("#A4C2D6"), false)
	act_hb.add_child(_status_lbl)

	_clear_btn = Button.new()
	_clear_btn.text = "清空"
	V2MetaUiChrome.style_cyber_button(_clear_btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD)
	_clear_btn.pressed.connect(clear_all_slots)
	act_hb.add_child(_clear_btn)

	_synth_btn = Button.new()
	_synth_btn.text = "拼合验证"
	_synth_btn.custom_minimum_size = Vector2(124.0, 36.0)
	PrologueTheme.style_primary_button(_synth_btn)
	_synth_btn.pressed.connect(attempt_current_synth)
	act_hb.add_child(_synth_btn)


func _build_right_column(body_hb: HBoxContainer) -> void:
	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_stretch_ratio = 1.0
	right_vb.add_theme_constant_override("separation", 8)
	body_hb.add_child(right_vb)

	# Selected clue detail + Speaker Memo Quote
	var detail_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_stretch_ratio = 1.28
	detail_panel.configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.024, 0.048, 0.092, 0.78),
		12, 10, 16.0, 18.0, "// EVIDENCE.DOSSIER", true, true
	)
	right_vb.add_child(detail_panel)

	var det_vb: VBoxContainer = VBoxContainer.new()
	det_vb.add_theme_constant_override("separation", 4)
	detail_panel.add_child(det_vb)

	var det_header: HBoxContainer = HBoxContainer.new()
	det_header.add_theme_constant_override("separation", 10)
	det_vb.add_child(det_header)

	_detail_icon = TextureRect.new()
	_detail_icon.texture = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	_detail_icon.custom_minimum_size = Vector2(40.0, 40.0)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	det_header.add_child(_detail_icon)

	var det_title_vb: VBoxContainer = VBoxContainer.new()
	det_title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_title_vb.add_theme_constant_override("separation", 2)
	det_header.add_child(det_title_vb)

	_detail_title = Label.new()
	_detail_title.text = "悬停或选中一条线索查看原文"
	V2MetaUiChrome.style_cyber_title(_detail_title, 15, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det_title_vb.add_child(_detail_title)

	_detail_meta = Label.new()
	_detail_meta.text = "线索获得后会钉在推演星图上并点亮关联证据链"
	V2MetaUiChrome.style_cyber_telemetry(_detail_meta, 11, V2MetaUiChrome.COL_CYBER_CYAN)
	_detail_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det_title_vb.add_child(_detail_meta)

	var det_scroll: ScrollContainer = ScrollContainer.new()
	det_scroll.name = "EvidenceDossierScroll"
	det_scroll.clip_contents = true
	det_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	det_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	det_scroll.custom_minimum_size = Vector2(0.0, 124.0)
	det_vb.add_child(det_scroll)
	_detail_scroll = det_scroll

	var det_inner: VBoxContainer = VBoxContainer.new()
	det_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_inner.add_theme_constant_override("separation", 4)
	det_scroll.add_child(det_inner)
	_detail_inner = det_inner

	_detail_body = Label.new()
	_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2MetaUiChrome.style_cyber_label(_detail_body, 13, Color("#EBF5FC"), false)
	_detail_body.add_theme_constant_override("line_spacing", 1)
	det_inner.add_child(_detail_body)

	_detail_quote_lbl = Label.new()
	_detail_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_quote_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2MetaUiChrome.style_cyber_label(_detail_quote_lbl, 12, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
	_detail_quote_lbl.add_theme_constant_override("line_spacing", 1)
	det_inner.add_child(_detail_quote_lbl)

	# Current Epistemic Synthesis Panel (阶段推演结论)
	var syn_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	syn_panel.configure(
		V2MetaUiChrome.COL_CYBER_CYAN,
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		Color(0.026, 0.064, 0.114, 0.84),
		12, 8, 12.0, 14.0, "// EPISTEMIC.SYNC", false, false
	)
	right_vb.add_child(syn_panel)

	var syn_vb: VBoxContainer = VBoxContainer.new()
	syn_vb.add_theme_constant_override("separation", 4)
	syn_panel.add_child(syn_vb)

	_syn_hdr_lbl = Label.new()
	_syn_hdr_lbl.text = "阶段推演结论（417 & 418 当前认知层级）"
	V2MetaUiChrome.style_cyber_title(_syn_hdr_lbl, 13, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_COSMIC_VIOLET)
	syn_vb.add_child(_syn_hdr_lbl)

	_synthesis_lbl = Label.new()
	_synthesis_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(_synthesis_lbl, 12, Color("#FFF7E4"), false)
	syn_vb.add_child(_synthesis_lbl)

	# Conclusions + Unsolved Questions
	var cq_panel: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
	cq_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cq_panel.size_flags_stretch_ratio = 0.80
	cq_panel.configure(
		V2MetaUiChrome.COL_COSMIC_VIOLET,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		Color(0.022, 0.045, 0.088, 0.78),
		12, 8, 14.0, 16.0, "", false, false
	)
	right_vb.add_child(cq_panel)

	var cq_scroll: ScrollContainer = ScrollContainer.new()
	cq_scroll.clip_contents = true
	cq_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cq_panel.add_child(cq_scroll)

	var cq_vb: VBoxContainer = VBoxContainer.new()
	cq_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cq_vb.add_theme_constant_override("separation", 6)
	cq_scroll.add_child(cq_vb)

	var con_hdr: Label = Label.new()
	con_hdr.text = "◆ 已拼合结论（S01–S04）"
	V2MetaUiChrome.style_cyber_title(con_hdr, 14, V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN)
	cq_vb.add_child(con_hdr)

	_conclusions_vb = VBoxContainer.new()
	_conclusions_vb.add_theme_constant_override("separation", 5)
	cq_vb.add_child(_conclusions_vb)

	var q_hdr: Label = Label.new()
	q_hdr.text = "◆ 未解问题"
	V2MetaUiChrome.style_cyber_title(q_hdr, 14, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_COSMIC_VIOLET)
	cq_vb.add_child(q_hdr)

	_questions_vb = VBoxContainer.new()
	_questions_vb.add_theme_constant_override("separation", 4)
	cq_vb.add_child(_questions_vb)


func _build_hover_panel() -> void:
	_hover_panel = V2MetaUiChrome.CyberArmorPanel.new()
	_hover_panel.visible = false
	_hover_panel.z_index = 90
	_hover_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover_panel.custom_minimum_size = Vector2(392.0, 0.0)
	(_hover_panel as V2MetaUiChrome.CyberArmorPanel).configure(
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.020, 0.044, 0.084, 0.96),
		14, 10, 14.0, 16.0, "// HOLO.PREVIEW", false, false
	)
	add_child(_hover_panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_hover_panel.add_child(vb)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	vb.add_child(top_hb)

	_hover_icon = TextureRect.new()
	_hover_icon.custom_minimum_size = Vector2(50.0, 50.0)
	_hover_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hover_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_hb.add_child(_hover_icon)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 3)
	top_hb.add_child(title_vb)

	_hover_title = Label.new()
	_hover_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_hover_title.add_theme_font_size_override("font_size", 17)
	_hover_title.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_hover_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vb.add_child(_hover_title)

	_hover_meta = Label.new()
	_hover_meta.add_theme_font_size_override("font_size", 12)
	_hover_meta.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	_hover_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vb.add_child(_hover_meta)

	_hover_body = Label.new()
	_hover_body.custom_minimum_size = Vector2(356.0, 0.0)
	_hover_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hover_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hover_body.add_theme_font_size_override("font_size", 14)
	_hover_body.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_hover_body)

	_set_mouse_ignore_recursive(_hover_panel)


# ---------------------------------------------------------------------------
# Epistemic-Gated Thematic Clusters & Current Synthesis (CH00..CH14 Spoiler Safe)
# ---------------------------------------------------------------------------

static func get_epistemic_cluster_summaries(chapter_num: int) -> Array[Dictionary]:
	var c1: Dictionary = {
		"id": "cluster_crew",
		"unlocked": true,
		"title": "候鸟号与船员往事",
		"sub": "312 工程与夜城同行者档案",
		"color": Color("#F0C975"),
	}
	var c2_un: bool = chapter_num >= 1
	var c2: Dictionary = {
		"id": "cluster_beacons",
		"unlocked": c2_un,
		"title": "异星航标与失落观测" if c2_un else "【未解锁认知层级】",
		"sub": "十四星域旧站与天幕外频测绘" if c2_un else "推进星际航程以解锁观测星群",
		"color": Color("#55C7B8"),
	}
	var c3_un: bool = chapter_num >= 6
	var c3: Dictionary = {
		"id": "cluster_reactor",
		"unlocked": c3_un,
		"title": "逆熵炉心与时间异常" if c3_un else "【未解锁认知层级】",
		"sub": "第七号载体零排异与旧录音线索" if c3_un else "深入外星域以解锁核心异常星群",
		"color": Color("#68B5E8"),
	}
	var c4_un: bool = chapter_num >= 8
	var c4_title: String = "【未解锁认知层级】"
	var c4_sub: String = "当前航程尚未触及终极星表层级"
	if chapter_num >= 14:
		c4_title = "归巢与第 13 颗真相"
		c4_sub = "逆熵静区晴空与全城迁徙终点"
	elif chapter_num >= 12:
		c4_title = "古表账本与第 13 颗坐标"
		c4_sub = "四百年账本、井主网络与回航决断"
	elif chapter_num >= 11:
		c4_title = "长庚观测与相位井异常"
		c4_sub = "引力观测台首次捕获跨星相位井读数"
	elif chapter_num >= 8:
		c4_title = "被抹除的航表残缺"
		c4_sub = "TOI-700 d 导航柜检出被删除的第 13 颗星表空位"
	var c4: Dictionary = {
		"id": "cluster_truth",
		"unlocked": c4_un,
		"title": c4_title,
		"sub": c4_sub,
		"color": Color("#C978D8"),
	}
	return [c1, c2, c3, c4]


static func get_current_epistemic_synthesis_text(chapter_num: int, synth_done_list: Array = []) -> String:
	if chapter_num >= 14:
		return "CH14 终局推演：寂光穹顶已落幕，候鸟号抵达天然逆熵静区「归巢」。守巢者之塔的迁徙巨门不再受限额封锁，夜城全员皆可走向真正的晴空。"
	if chapter_num >= 13:
		return "CH13 逆潮推演：凡恩亲口承认隐藏之王四百年的布局与交易。夺回接收层冷库中完整的第 13 颗坐标，是斩断穹顶封锁的最后一步。"
	if chapter_num >= 12:
		return "CH12 古表推演：312 留下的不是技术而是四百年账本——井主网络通过相位迁移维持永生换体。携带第 13 颗残缺坐标调头回航地球，才能打开真正的门。"
	if chapter_num >= 11:
		return "CH11 长庚推演：环形引力观测台首次确认了跨星系「相位井」的存在。初航队当年并未全员失联，他们留下的异常读数直指下一站古表。"
	if chapter_num >= 8:
		return "CH08–CH10 航程推演：永夜导航柜中发现被人为抹去的第 13 颗星表空位。从极夜风塔到深蓝全海洋与寒岸，所有旧站都在指向一个被藏起来的真正终点。"
	if chapter_num >= 3:
		return "CH03–CH07 航程推演：救出比邻星 b 的林砚后，312 遗留的旧录音逐步拼出昔日探索队没有返航授权码的事实，而 417 右臂核心的零排异稳定读数正引发更深的疑问。"
	if chapter_num >= 1:
		return "CH01–CH02 初航推演：离开夜城封闭天幕后，火星与金星均无宜居地表，但旧站残留的探索队焊缝与 312 旧录音证明，有人早在我们之前走过这条星路。"
	if synth_done_list.size() >= 3:
		return "CH00 序章推演：夜城天空是封闭的模拟天幕，312 把逆熵核心刻意留给了未入册的 417，而凡恩正试图活体回收。唯一出路是登上 K-7 冲出天幕。"
	return "CH00 序章推演：417 与 418 正在第九层追查 312 号工程封条与异常上行管线。收集更多证据并在下方拼合槽验证因果链，即可推进推演结论。"


func open_board(p_state: PrologueStateManager, p_data: PrologueData, tutorial_mode: bool = false) -> void:
	_state = p_state
	_data = p_data
	_tutorial_mode = tutorial_mode
	_active_category = "all"
	_active_thread_filter = "all"
	_slots = ["", "", ""]
	_selected_clue_id = ""
	_tutorial_banner.visible = tutorial_mode
	if tutorial_mode and _tutorial_banner_lbl != null:
		var guide_label: String = "418"
		if p_state != null and p_state.is_flag_true("guide_named"):
			guide_label = p_state.guide_name
		_tutorial_banner_lbl.text = "【%s 引导教学】点击或拖拽 C01（312号封条）+ C03（逆熵核心）+ C04（回收优先级）进入下方 3 个拼合槽，点击「拼合」得出结论 S01。" % guide_label
	_header_lbl.text = "航行真相推演星图 · 首次拼合教学（S01）" if tutorial_mode else "航行真相推演星图 · 线索拼合"
	_status_lbl.text = "放入 C01 + C03 + C04 拼合第一条结论。" if tutorial_mode else "放入 3 条相关线索尝试拼合。"
	_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT if tutorial_mode else PrologueTheme.COL_MUTED)
	_reset_clue_detail()
	hide_clue_hover()
	refresh_view()
	# Auto-select first available unlocked clue (C01 preferred) so archival reading pane & causal threads populate immediately!
	var avail_ids: Array[String] = _collect_visible_clue_ids()
	if not avail_ids.is_empty():
		_selected_clue_id = "C01" if avail_ids.has("C01") else avail_ids[0]
		_show_clue_detail(_selected_clue_id)
		_rebuild_clue_cards()
		_refresh_causal_threads()
	visible = true
	if _close_btn != null:
		_close_btn.grab_focus()


func is_tutorial_mode() -> bool:
	return _tutorial_mode


func get_tutorial_card_rect(cid: String) -> Rect2:
	if _clue_cards.has(cid):
		var c: Control = _clue_cards[cid] as Control
		if c != null and is_instance_valid(c) and c.is_visible_in_tree():
			return c.get_global_rect()
	return Rect2()


func get_tutorial_synth_rect() -> Rect2:
	if _synth_btn != null and is_instance_valid(_synth_btn) and _synth_btn.is_visible_in_tree():
		return _synth_btn.get_global_rect()
	return Rect2()


func get_tutorial_close_rect() -> Rect2:
	if _close_btn != null and is_instance_valid(_close_btn) and _close_btn.is_visible_in_tree():
		return _close_btn.get_global_rect()
	return Rect2()


func get_tutorial_banner_rect() -> Rect2:
	if _tutorial_banner != null and is_instance_valid(_tutorial_banner) and _tutorial_banner.is_visible_in_tree():
		return _tutorial_banner.get_global_rect()
	return Rect2()


func skip_tutorial() -> void:
	if _state != null:
		_state.set_flag("clue_tutorial_skipped", true)
	_tutorial_mode = false
	_tutorial_banner.visible = false
	_header_lbl.text = "航行真相推演星图 · 线索拼合"
	hide_clue_hover()
	tutorial_skipped.emit()
	refresh_view()


func set_thread_filter(thread_type: String) -> void:
	_active_thread_filter = thread_type
	for k: String in _thread_btns.keys():
		(_thread_btns[k] as Button).set_pressed_no_signal(k == _active_thread_filter)
	_refresh_causal_threads()


func get_active_thread_filter() -> String:
	return _active_thread_filter


func get_visible_causal_edges() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var vis_ids: Array[String] = _collect_visible_clue_ids()
	for ed: Dictionary in CAUSAL_EDGES:
		if _active_thread_filter != "all" and str(ed.get("type", "")) != _active_thread_filter:
			continue
		if vis_ids.has(str(ed["from"])) and vis_ids.has(str(ed["to"])):
			out.append(ed)
	return out


func refresh_view() -> void:
	if _state == null or _data == null:
		return
	var prog: Dictionary = _state.get_clue_progress()
	_progress_lbl.text = "必得 %d/%d · 补充 %d/%d" % [
		int(prog.get("required_found", 0)),
		int(prog.get("required_total", 8)),
		int(prog.get("optional_found", 0)),
		int(prog.get("optional_total", 4)),
	]
	_rebuild_cluster_bar()
	_rebuild_category_tabs()
	_rebuild_clue_cards()
	_refresh_slot_buttons()
	_refresh_conclusions_and_questions()
	_refresh_epistemic_synthesis()
	_refresh_causal_threads()
	if _selected_clue_id != "" and _state.has_clue(_selected_clue_id):
		_show_clue_detail(_selected_clue_id)
	else:
		_selected_clue_id = ""
		_reset_clue_detail()


func _rebuild_cluster_bar() -> void:
	if _cluster_hb == null:
		return
	_clear_children(_cluster_hb)
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_state)
	var clusters: Array[Dictionary] = get_epistemic_cluster_summaries(ch_now)
	for idx: int in range(clusters.size()):
		var cl: Dictionary = clusters[idx]
		var unlocked: bool = bool(cl["unlocked"])
		var col: Color = cl["color"] as Color
		var pc: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.configure(
			col if unlocked else Color("#2C3E54"),
			V2MetaUiChrome.COL_CYBER_CYAN if unlocked else Color("#2A3B4E"),
			Color(0.024, 0.052, 0.098, 0.84) if unlocked else Color(0.016, 0.028, 0.052, 0.76),
			10, 6, 10.0, 12.0, "", false, false
		)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 1)
		pc.add_child(vb)
		var tl: Label = Label.new()
		tl.text = "星群 %d · %s" % [idx + 1, str(cl["title"])]
		tl.clip_text = true
		V2MetaUiChrome.style_cyber_label(tl, 12, col if unlocked else Color("#7C90A4"), true)
		vb.add_child(tl)
		var sl: Label = Label.new()
		sl.text = str(cl["sub"])
		sl.clip_text = true
		V2MetaUiChrome.style_cyber_label(sl, 10, Color("#D8ECF8") if unlocked else Color("#667A8E"), false)
		vb.add_child(sl)
		_cluster_hb.add_child(pc)


func _refresh_epistemic_synthesis() -> void:
	if _synthesis_lbl == null:
		return
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_state)
	var sdone: Array = _state.synth_done if _state != null else []
	var raw_syn: String = get_current_epistemic_synthesis_text(ch_now, sdone)
	_synthesis_lbl.text = _state.format_display_text(raw_syn, "", true) if _state != null else raw_syn
	if _syn_hdr_lbl != null:
		var raw_hdr: String = "阶段推演结论（417 & 418 当前认知层级）"
		_syn_hdr_lbl.text = _state.format_display_text(raw_hdr, "", true) if _state != null else raw_hdr


func _refresh_causal_threads() -> void:
	if _thread_overlay == null:
		return
	_thread_overlay.set_graph(get_visible_causal_edges(), _selected_clue_id)


func _lookup_clue_card(cid: String) -> Control:
	if _clue_cards.has(cid):
		return _clue_cards[cid] as Control
	return null


# ---------------------------------------------------------------------------
# Tab / group unlocking (100% preserved for test_prologue_clues.gd)
# ---------------------------------------------------------------------------

func get_unlocked_group_ids() -> Array[String]:
	var out: Array[String] = []
	if _state == null or _data == null:
		return out
	for sid: String in _data.synth_order:
		if _state.synth_done.has(sid):
			out.append(sid)
	return out


func get_visible_tab_ids() -> Array[String]:
	var out: Array[String] = []
	for key: String in _cat_btns.keys():
		out.append(key)
	return out


func get_group_label(synth_id: String) -> String:
	if GROUP_TAB_LABELS.has(synth_id):
		return str(GROUP_TAB_LABELS[synth_id])
	if _data != null:
		var recipe: Dictionary = _data.get_synth(synth_id)
		if not recipe.is_empty():
			return str(recipe.get("title", synth_id))
	return synth_id


func get_active_category() -> String:
	return _active_category


func set_active_category(category_id: String) -> bool:
	if not _cat_btns.has(category_id):
		return false
	if _tutorial_mode and category_id != "all":
		return false
	if category_id != "all":
		if _state == null or _data == null:
			return false
		if not _state.synth_done.has(category_id) or not _data.synth_recipes.has(category_id):
			return false
	_active_category = category_id
	for key: String in _cat_btns.keys():
		_cat_btns[key].set_pressed_no_signal(key == _active_category)
	_rebuild_clue_cards()
	_refresh_causal_threads()
	return true


func _rebuild_category_tabs() -> void:
	if _cat_hb == null:
		return
	_clear_children(_cat_hb)
	_cat_btns.clear()
	_add_category_tab("all", "全部")
	if not _tutorial_mode:
		for sid: String in get_unlocked_group_ids():
			_add_category_tab(sid, get_group_label(sid))
	if not _cat_btns.has(_active_category):
		_active_category = "all"
	for key: String in _cat_btns.keys():
		_cat_btns[key].set_pressed_no_signal(key == _active_category)


func _add_category_tab(tab_id: String, label: String) -> void:
	var btn: Button = Button.new()
	btn.text = label
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(82.0, 32.0)
	btn.add_theme_font_size_override("font_size", 13)
	V2MetaUiChrome.style_cyber_button(btn, V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.032, 0.068, 0.122, 0.90), 12, 4, 8.0, 8.0, false)
	btn.pressed.connect(func() -> void: set_active_category(tab_id))
	_cat_hb.add_child(btn)
	_cat_btns[tab_id] = btn


func _make_category_tab_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = PrologueTheme.make_button(bg, border, 14, 12, 4)
	sb.border_width_bottom = 1
	return sb


# ---------------------------------------------------------------------------
# Clue cards / empty state / visibility
# ---------------------------------------------------------------------------

func get_visible_clue_ids() -> Array[String]:
	return _collect_visible_clue_ids()


func get_clue_card_icon(cid: String) -> Texture2D:
	if not _clue_icons.has(cid):
		return null
	return _clue_icons[cid] as Texture2D


func is_empty_state_visible() -> bool:
	return _empty_state != null and _empty_state.visible


func get_empty_state_title() -> String:
	if _empty_title_lbl == null:
		return ""
	return _empty_title_lbl.text


func _collect_visible_clue_ids() -> Array[String]:
	var out: Array[String] = []
	if _state == null or _data == null:
		return out
	if _tutorial_mode:
		return _collect_owned_for_recipe("S01")
	if _active_category != "all":
		if _state.synth_done.has(_active_category):
			return _collect_owned_for_recipe(_active_category)
		return out
	for cid: String in _data.clue_order:
		if _state.has_clue(cid):
			out.append(cid)
	return out


func _collect_owned_for_recipe(synth_id: String) -> Array[String]:
	var out: Array[String] = []
	if _state == null or _data == null:
		return out
	var recipe: Dictionary = _data.get_synth(synth_id)
	if recipe.is_empty():
		return out
	var required: Dictionary = {}
	for req_var: Variant in (recipe.get("requires", []) as Array):
		required[str(req_var)] = true
	for cid: String in _data.clue_order:
		if required.has(cid) and _state.has_clue(cid):
			out.append(cid)
	return out


func _rebuild_clue_cards() -> void:
	hide_clue_hover()
	if _clue_grid != null:
		_clear_children(_clue_grid)
	_clue_cards.clear()
	_clue_icons.clear()
	if _state == null or _data == null:
		_update_empty_state([])
		return
	var visible_ids: Array[String] = _collect_visible_clue_ids()
	for cid: String in visible_ids:
		var cdef: Dictionary = _data.get_clue(cid)
		var btn: DraggableClueButton = _make_clue_card(cid, cdef)
		_clue_grid.add_child(btn)
		_clue_cards[cid] = btn
	_update_empty_state(visible_ids)
	_refresh_causal_threads()


func _update_empty_state(visible_ids: Array[String]) -> void:
	var has_cards: bool = not visible_ids.is_empty()
	if _clue_scroll != null:
		_clue_scroll.visible = has_cards
	if _empty_state != null:
		_empty_state.visible = not has_cards
	if has_cards:
		return
	if _state != null and _state.clues_found.is_empty():
		if _empty_title_lbl != null:
			_empty_title_lbl.text = "板上还没有线索"
		if _empty_body_lbl != null:
			_empty_body_lbl.text = "继续探索夜城。获得的线索会像全息节点一样钉在这张星图上；完成拼合后，新的分组才会解锁。"
	elif _tutorial_mode:
		if _empty_title_lbl != null:
			_empty_title_lbl.text = "还没有可用于教学的线索"
		if _empty_body_lbl != null:
			_empty_body_lbl.text = "需要先取得 C01、C03、C04，才能完成第一次拼合。"
	else:
		if _empty_title_lbl != null:
			_empty_title_lbl.text = "这一组还没有线索"
		if _empty_body_lbl != null:
			_empty_body_lbl.text = "切换回「全部」查看已获得的其他线索。"


func _is_linked_to_selected(cid: String) -> bool:
	if _selected_clue_id == "" or cid == _selected_clue_id:
		return false
	for ed: Dictionary in CAUSAL_EDGES:
		if (str(ed["from"]) == _selected_clue_id and str(ed["to"]) == cid) or (str(ed["to"]) == _selected_clue_id and str(ed["from"]) == cid):
			return true
	return false


func _make_clue_card(cid: String, cdef: Dictionary) -> DraggableClueButton:
	var title: String = str(cdef.get("title", cid))
	var icon_path: String = str(cdef.get("icon", ""))
	var icon_tex: Texture2D = _load_clue_icon(icon_path)
	_clue_icons[cid] = icon_tex
	var accent: Color = Color(str(cdef.get("color", "#D4A853")))
	var in_slot: bool = _slots.has(cid)
	var is_sel: bool = (cid == _selected_clue_id)
	var is_linked: bool = _is_linked_to_selected(cid)

	var btn: DraggableClueButton = DraggableClueButton.new()
	btn.name = "ClueCard_" + cid
	btn.clue_id = cid
	btn.card_title = title
	btn.card_icon = icon_tex
	btn.text = ""
	btn.custom_minimum_size = Vector2(180.0, 90.0)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var bg: Color = Color(0.056, 0.120, 0.188, 0.94) if (in_slot or is_sel) else (Color(0.040, 0.088, 0.148, 0.92) if is_linked else Color(0.024, 0.050, 0.094, 0.88))
	var border: Color = V2MetaUiChrome.COL_ENTROPY_GOLD if (in_slot or is_sel) else (V2MetaUiChrome.COL_CYBER_CYAN if is_linked else accent)
	V2MetaUiChrome.style_cyber_button(btn, border, V2MetaUiChrome.COL_ENTROPY_GOLD, bg, 0, 0, 12.0, 14.0, false, accent)
	btn.pressed.connect(func() -> void: _on_clue_card_clicked(cid))
	btn.mouse_entered.connect(func() -> void: _on_clue_card_hover(cid))
	btn.mouse_exited.connect(func() -> void: hide_clue_hover())

	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14.0
	row.offset_top = 6.0
	row.offset_right = -8.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 8)
	btn.add_child(row)

	var icon_rect: TextureRect = TextureRect.new()
	icon_rect.texture = icon_tex
	icon_rect.custom_minimum_size = Vector2(52.0, 52.0)
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon_rect)

	var text_vb: VBoxContainer = VBoxContainer.new()
	text_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	text_vb.add_theme_constant_override("separation", 2)
	row.add_child(text_vb)

	var meta_lbl: Label = Label.new()
	meta_lbl.text = "%s · %s" % [cid, _clue_category_label(cdef)]
	meta_lbl.clip_text = true
	V2MetaUiChrome.style_cyber_telemetry(meta_lbl, 11, accent.lightened(0.20))
	text_vb.add_child(meta_lbl)

	var title_lbl: Label = Label.new()
	title_lbl.text = title
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2MetaUiChrome.style_cyber_label(title_lbl, 13, Color("#FFF7E4"), true)
	text_vb.add_child(title_lbl)

	if in_slot:
		var slot_lbl: Label = Label.new()
		slot_lbl.text = "● 已入解密槽"
		V2MetaUiChrome.style_cyber_label(slot_lbl, 10, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
		text_vb.add_child(slot_lbl)
	elif is_linked:
		var lnk_lbl: Label = Label.new()
		lnk_lbl.text = "◆ 激光因果关联"
		V2MetaUiChrome.style_cyber_label(lnk_lbl, 10, V2MetaUiChrome.COL_CYBER_CYAN, true)
		text_vb.add_child(lnk_lbl)

	# Holographic circuit node pin at top center
	var pin: Panel = Panel.new()
	pin.anchor_left = 0.5
	pin.anchor_right = 0.5
	pin.anchor_top = 0.0
	pin.anchor_bottom = 0.0
	pin.offset_left = -5.0
	pin.offset_top = -5.0
	pin.offset_right = 5.0
	pin.offset_bottom = 5.0
	var pin_sb: StyleBoxFlat = StyleBoxFlat.new()
	pin_sb.bg_color = V2MetaUiChrome.COL_CYBER_CYAN if is_linked else V2MetaUiChrome.COL_ENTROPY_GOLD
	pin_sb.border_color = V2MetaUiChrome.COL_INK_DEEP
	pin_sb.set_border_width_all(2)
	pin_sb.set_corner_radius_all(5)
	pin.add_theme_stylebox_override("panel", pin_sb)
	btn.add_child(pin)

	_set_mouse_ignore_recursive(row)
	_set_mouse_ignore_recursive(pin)
	return btn


func _make_card_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = PrologueTheme.make_button(bg, border, 8, 0, 0)
	sb.border_width_bottom = 3
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


func _load_clue_icon(icon_path: String) -> Texture2D:
	var tex: Texture2D = null
	if icon_path != "":
		tex = PrologueTheme.load_tex(icon_path)
	if tex == null:
		tex = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	return tex


func _clue_category_label(cdef: Dictionary) -> String:
	var cat: String = str(cdef.get("category", ""))
	if _data != null:
		var cat_def: Dictionary = _data.clue_categories.get(cat, {})
		var label: String = str(cat_def.get("label", ""))
		if label != "":
			return label
	return cat


func _clue_meta_text(cdef: Dictionary) -> String:
	var kind: String = "必得线索" if bool(cdef.get("required", false)) else "可选补充记录"
	return "%s · 来源：%s" % [kind, str(cdef.get("source_hint", ""))]


func _on_clue_card_clicked(cid: String) -> void:
	_selected_clue_id = cid
	_show_clue_detail(cid)
	place_clue_in_next_slot(cid)


func _on_clue_card_hover(cid: String) -> void:
	show_clue_hover(cid)


func show_clue_hover(cid: String) -> bool:
	if _state == null or _data == null or not _state.has_clue(cid):
		return false
	var cdef: Dictionary = _data.get_clue(cid)
	if cdef.is_empty() or _hover_panel == null:
		return false
	_hover_clue_id = cid
	_hover_icon.texture = _load_clue_icon(str(cdef.get("icon", "")))
	_hover_title.text = "%s · %s" % [cid, str(cdef.get("title", ""))]
	_hover_meta.text = _clue_meta_text(cdef)
	_hover_body.text = str(cdef.get("text", ""))
	_hover_panel.visible = true
	_hover_panel.reset_size()
	var hover_min: Vector2 = _hover_panel.get_combined_minimum_size()
	_hover_panel.size = Vector2(maxf(392.0, hover_min.x), hover_min.y)
	var holder: Control = null
	if _clue_cards.has(cid):
		holder = _clue_cards[cid] as Control
	if holder != null and is_instance_valid(holder):
		_position_hover_panel(holder)
	else:
		_hover_panel.position = Vector2(36.0, 96.0)
	call_deferred("_reposition_hover_panel", cid)
	return true


func hide_clue_hover() -> void:
	if _hover_panel != null:
		_hover_panel.visible = false
	_hover_clue_id = ""


func is_clue_hover_visible() -> bool:
	return _hover_panel != null and _hover_panel.visible


func get_hover_clue_text() -> String:
	if _hover_body == null:
		return ""
	return _hover_body.text


func _position_hover_panel(card: Control) -> void:
	var root_rect: Rect2 = get_global_rect()
	var card_rect: Rect2 = card.get_global_rect()
	var local_pos: Vector2 = card_rect.position - root_rect.position
	var panel_size: Vector2 = _hover_panel.size
	var x: float = local_pos.x + card_rect.size.x + 14.0
	if x + panel_size.x > size.x - 10.0:
		x = local_pos.x - panel_size.x - 14.0
	var y: float = local_pos.y
	x = maxf(10.0, x)
	y = clampf(y, 10.0, maxf(10.0, size.y - panel_size.y - 10.0))
	_hover_panel.position = Vector2(x, y)


func _reposition_hover_panel(cid: String) -> void:
	if _hover_panel == null or not _hover_panel.visible or cid != _hover_clue_id:
		return
	if not _clue_cards.has(cid):
		return
	var card: Control = _clue_cards[cid] as Control
	if card == null or not is_instance_valid(card):
		return
	await get_tree().process_frame
	if not _hover_panel.visible or cid != _hover_clue_id:
		return
	_hover_panel.reset_size()
	var hover_min: Vector2 = _hover_panel.get_combined_minimum_size()
	_hover_panel.size = Vector2(maxf(392.0, hover_min.x), hover_min.y)
	_position_hover_panel(card)


# ---------------------------------------------------------------------------
# Slots / synthesis
# ---------------------------------------------------------------------------

func place_clue_in_next_slot(cid: String) -> bool:
	if _state == null or not _state.has_clue(cid):
		return false
	if _slots.has(cid):
		_rebuild_clue_cards()
		return true
	for i: int in range(_slots.size()):
		if _slots[i] == "":
			_slots[i] = cid
			_refresh_slot_buttons()
			_rebuild_clue_cards()
			return true
	return false


func set_slot(slot_idx: int, cid: String) -> bool:
	if slot_idx < 0 or slot_idx >= _slots.size() or _state == null or not _state.has_clue(cid):
		return false
	for i: int in range(_slots.size()):
		if _slots[i] == cid:
			_slots[i] = ""
	_slots[slot_idx] = cid
	_selected_clue_id = cid
	_show_clue_detail(cid)
	_refresh_slot_buttons()
	_rebuild_clue_cards()
	return true


func clear_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _slots.size():
		return
	_slots[slot_idx] = ""
	_refresh_slot_buttons()
	_rebuild_clue_cards()


func clear_all_slots() -> void:
	_slots = ["", "", ""]
	_refresh_slot_buttons()
	_rebuild_clue_cards()


func _refresh_slot_buttons() -> void:
	for i: int in range(_slot_btns.size()):
		var cid: String = _slots[i]
		if cid == "":
			_slot_btns[i].text = "槽位 %d（空）" % (i + 1)
			V2MetaUiChrome.style_cyber_button(_slot_btns[i], V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, Color(0.022, 0.048, 0.088, 0.90), 8, 6, 9.0, 9.0, false)
		else:
			var title: String = str(_data.get_clue(cid).get("title", cid)) if _data != null else cid
			_slot_btns[i].text = "%s · %s" % [cid, title]
			V2MetaUiChrome.style_cyber_button(_slot_btns[i], V2MetaUiChrome.COL_ENTROPY_GOLD, V2MetaUiChrome.COL_CYBER_CYAN, Color(0.068, 0.132, 0.196, 0.95), 8, 6, 9.0, 9.0, false, V2MetaUiChrome.COL_ENTROPY_GOLD)


func attempt_current_synth() -> Dictionary:
	if _state == null:
		return { "ok": false, "reason": "no_state" }
	var chosen: Array[String] = []
	for cid: String in _slots:
		if cid != "":
			chosen.append(cid)
	if chosen.size() < 3:
		_status_lbl.text = "需要放满 3 条线索才能拼合。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
		synth_failed.emit()
		return { "ok": false, "reason": "incomplete_slots" }
	var res: Dictionary = _state.attempt_synth(chosen)
	if bool(res.get("ok", false)):
		var sid: String = str(res.get("synth_id", ""))
		var rtxt: String = str(res.get("result_text", ""))
		var qtxt: String = str(res.get("question", ""))
		_status_lbl.text = "拼合成功：%s — 已解锁未解问题「%s」" % [sid, qtxt]
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		if _tutorial_mode and sid == "S01":
			_tutorial_mode = false
			_tutorial_banner.visible = false
			_header_lbl.text = "航行真相推演星图 · 线索拼合"
		clear_all_slots()
		refresh_view()
		synth_succeeded.emit(sid, rtxt, qtxt)
	else:
		_status_lbl.text = "这三条线索无法直接拼出结论，已重置槽位。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
		clear_all_slots()
		synth_failed.emit()
	return res


# ---------------------------------------------------------------------------
# Detail / conclusions
# ---------------------------------------------------------------------------

func _show_clue_detail(cid: String) -> void:
	if _data == null or _state == null or not _state.has_clue(cid):
		return
	var cdef: Dictionary = _data.get_clue(cid)
	_detail_icon.texture = _load_clue_icon(str(cdef.get("icon", "")))
	_detail_title.text = _state.format_display_text("%s · %s" % [cid, str(cdef.get("title", ""))], "", true)
	_detail_meta.text = _state.format_display_text(_clue_meta_text(cdef), "", true)
	_detail_body.text = _state.format_display_text(str(cdef.get("text", "")), "", true)
	if _detail_quote_lbl != null:
		var q: String = str(SPEAKER_MEMO_QUOTES.get(cid, ""))
		_detail_quote_lbl.text = _state.format_display_text("语音备忘：" + q, "", true) if q != "" else ""


func _reset_clue_detail() -> void:
	if _detail_title == null:
		return
	_detail_icon.texture = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	_detail_title.text = "悬停或选中一条线索查看原文"
	_detail_meta.text = "线索获得后会钉在推演星图上并点亮关联证据链"
	_detail_body.text = ""
	if _detail_quote_lbl != null:
		_detail_quote_lbl.text = ""


func get_detail_text() -> String:
	if _detail_body == null:
		return ""
	return _detail_body.text


func _refresh_conclusions_and_questions() -> void:
	_clear_children(_conclusions_vb)
	_clear_children(_questions_vb)
	if _state == null or _data == null:
		return

	var has_any_question: bool = false
	for sid: String in _data.synth_order:
		var rec: Dictionary = _data.get_synth(sid)
		var done: bool = _state.synth_done.has(sid)
		var card: V2MetaUiChrome.CyberArmorPanel = V2MetaUiChrome.CyberArmorPanel.new()
		card.configure(
			V2MetaUiChrome.COL_ENTROPY_GOLD if done else Color("#2C4256"),
			V2MetaUiChrome.COL_CYBER_CYAN if done else Color("#243648"),
			Color(0.028, 0.072, 0.120, 0.90) if done else Color(0.018, 0.036, 0.068, 0.80),
			10, 6, 8.0, 10.0, "", false, false
		)
		_conclusions_vb.add_child(card)
		var lbl: Label = Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if done:
			lbl.text = _state.format_display_text("[%s · %s]\n%s" % [sid, str(rec.get("title", "")), str(rec.get("result_text", ""))], "", true)
			V2MetaUiChrome.style_cyber_label(lbl, 12, Color("#FFF7E4"), false)
			var ql: Label = Label.new()
			ql.text = _state.format_display_text("？ %s" % str(rec.get("question", "")), "", true)
			ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			V2MetaUiChrome.style_cyber_label(ql, 13, V2MetaUiChrome.COL_ENTROPY_GOLD, true)
			_questions_vb.add_child(ql)
			has_any_question = true
		else:
			lbl.text = "[%s] 未拼合（需要 3 条线索）" % sid
			V2MetaUiChrome.style_cyber_label(lbl, 12, Color("#7A92A6"), false)
		card.add_child(lbl)

	if not has_any_question:
		var q_def: Label = Label.new()
		q_def.text = _state.format_display_text("？ 为什么是 417？（完成拼合 S01 解锁）", "", true)
		q_def.add_theme_font_size_override("font_size", 12)
		q_def.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
		_questions_vb.add_child(q_def)


func _on_close_pressed() -> void:
	hide_clue_hover()
	if _tutorial_mode and _state != null and not _state.is_flag_true("clue_tutorial_done"):
		_state.set_flag("clue_tutorial_skipped", true)
	visible = false
	closed.emit()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_TAB or ke.keycode == KEY_ESCAPE):
			get_viewport().set_input_as_handled()
			_on_close_pressed()


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _set_mouse_ignore_recursive(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		_set_mouse_ignore_recursive(child)
