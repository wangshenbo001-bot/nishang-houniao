class_name ElementShiftConsole
extends Control

## 元素切换面板：按 GameData.element_order 动态生成（最多 7 格）。
## ≤4 个元素时保持原竖排 4 行布局；>4 个元素时改为紧凑的两行「4 + 3」徽章布局（键 1–7）。
## 未解锁的元素灰锁显示、不可点击（快捷键由 BattleScreen 同步忽略）。

signal shift_requested(elem: String)
signal shift_hovered(elem: String, global_rect: Rect2, entering: bool)

const MAX_SLOTS: int = 7
const ROW_SPLIT: int = 4
const LIST_ROW_H: float = 29.0
const LIST_SEP: float = 4.0
const GRID_GAP: float = 3.0

var _switches: Dictionary[String, _ElementSwitch] = {}
var _order: Array[String] = []
var _compact: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout)
	_build(["kinetic", "thermal", "gravity", "electromagnetic"])


func setup_order(order: Array[String]) -> void:
	if order.is_empty():
		return
	var trimmed: Array[String] = []
	for i: int in range(mini(order.size(), MAX_SLOTS)):
		trimmed.append(order[i])
	if trimmed == _order:
		return
	_build(trimmed)


func get_order() -> Array[String]:
	return _order.duplicate()


func is_compact() -> bool:
	return _compact


## 每个元素对应的快捷键文本（"1".."7"）。
func get_keycap(elem: String) -> String:
	var idx: int = _order.find(elem)
	return str(idx + 1) if idx >= 0 else ""


func _build(order: Array[String]) -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_switches.clear()
	_order = order.duplicate()
	_compact = _order.size() > ROW_SPLIT
	for i: int in range(_order.size()):
		var el: String = _order[i]
		var sw: _ElementSwitch = _ElementSwitch.new(el, str(i + 1), _compact)
		var el_copy: String = el
		sw.pressed_sw.connect(func() -> void: shift_requested.emit(el_copy))
		sw.hovered_sw.connect(func(entering: bool) -> void: shift_hovered.emit(el_copy, sw.get_global_rect(), entering))
		add_child(sw)
		_switches[el] = sw
	_layout()


func _layout() -> void:
	var n: int = _order.size()
	if n <= 0:
		return
	var w: float = size.x if size.x > 1.0 else 114.0
	var h: float = size.y if size.y > 1.0 else 128.0
	if not _compact:
		var row_h: float = LIST_ROW_H
		if n <= 3 and h >= 92.0:
			row_h = floorf((h - LIST_SEP * float(maxi(0, n - 1))) / float(n))
		for i: int in range(n):
			var sw: _ElementSwitch = _switches[_order[i]]
			sw.position = Vector2(0.0, float(i) * (row_h + LIST_SEP))
			sw.size = Vector2(w, row_h)
		return
	var cols: int = ROW_SPLIT
	var rows: int = ceili(float(n) / float(cols))
	var cw: float = floorf((w - GRID_GAP * float(cols - 1)) / float(cols))
	var ch: float = floorf((h - GRID_GAP * float(rows - 1)) / float(rows))
	for i: int in range(n):
		var row: int = floori(float(i) / float(cols))
		var col: int = i - row * cols
		var in_row: int = mini(cols, n - row * cols)
		var row_w: float = float(in_row) * cw + float(in_row - 1) * GRID_GAP
		var x_off: float = floorf((w - row_w) * 0.5)
		var sw2: _ElementSwitch = _switches[_order[i]]
		sw2.position = Vector2(x_off + float(col) * (cw + GRID_GAP), float(row) * (ch + GRID_GAP))
		sw2.size = Vector2(cw, ch)


func update_state(current_elem: String, shift_cost: int, can_shift_map: Dictionary, locked_map: Dictionary = {}) -> void:
	for el: String in _switches.keys():
		var sw: _ElementSwitch = _switches[el]
		var is_active: bool = (el == current_elem)
		var can_do: bool = bool(can_shift_map.get(el, false))
		var locked: bool = bool(locked_map.get(el, false)) and not is_active
		sw.set_state(is_active, can_do and not locked, shift_cost, locked)


func get_switch_control(elem: String) -> Control:
	return _switches.get(elem, null) as Control


func is_switch_locked(elem: String) -> bool:
	var sw: _ElementSwitch = _switches.get(elem, null) as _ElementSwitch
	return sw != null and sw.is_locked()


func is_switch_clickable(elem: String) -> bool:
	var sw: _ElementSwitch = _switches.get(elem, null) as _ElementSwitch
	return sw != null and sw.is_clickable()


## Pulses a specific element switch when Auto-Element Resonance Shift triggers.
func pulse_resonance(elem: String) -> void:
	var sw: _ElementSwitch = _switches.get(elem, null) as _ElementSwitch
	if sw != null:
		sw.trigger_resonance_pulse()


class _ElementSwitch extends Control:
	signal pressed_sw
	signal hovered_sw(entering: bool)

	var _elem: String = "kinetic"
	var _keycap: String = "1"
	var _compact: bool = false
	var _is_active: bool = false
	var _can_shift: bool = true
	var _locked: bool = false
	var _cost: int = 1
	var _hovered: bool = false
	var _pressed: bool = false
	var _anim_t: float = 0.0
	var _resonance_pulse: float = 0.0

	func trigger_resonance_pulse() -> void:
		_resonance_pulse = 1.0
		queue_redraw()

	func _init(elem: String, keycap: String, compact: bool = false) -> void:
		_elem = elem
		_keycap = keycap
		_compact = compact
		custom_minimum_size = Vector2(24.0, 40.0) if compact else Vector2(102.0, 29.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_ALL
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mouse_entered.connect(func() -> void:
			_hovered = true
			hovered_sw.emit(true)
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			_pressed = false
			hovered_sw.emit(false)
			queue_redraw()
		)

	func set_state(is_active: bool, can_shift: bool, cost: int, locked: bool = false) -> void:
		_is_active = is_active
		_can_shift = can_shift
		_locked = locked
		_cost = cost
		queue_redraw()

	func is_locked() -> bool:
		return _locked

	func is_clickable() -> bool:
		return not _is_active and _can_shift and not _locked

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					if is_clickable():
						_pressed = true
						queue_redraw()
				else:
					var trigger: bool = (_pressed and is_clickable())
					_pressed = false
					queue_redraw()
					if trigger:
						pressed_sw.emit()
				accept_event()
		elif event.is_action_pressed("ui_accept") and is_clickable():
			pressed_sw.emit()
			accept_event()

	func _process(delta: float) -> void:
		if DisplayServer.get_name() == "headless":
			return
		_anim_t += delta
		if _resonance_pulse > 0.0:
			_resonance_pulse = maxf(0.0, _resonance_pulse - delta * 1.8)
			queue_redraw()
		elif _is_active or _hovered:
			queue_redraw()

	func _draw() -> void:
		if _compact:
			_draw_compact()
		else:
			_draw_list()

	func _plate_colors(col: Color) -> Array[Color]:
		var bg: Color = Color(0.10, 0.12, 0.16, 0.94)
		var bd: Color = Color(0.42, 0.36, 0.28, 0.85)
		if _is_active:
			bg = Color(col.r * 0.24, col.g * 0.24, col.b * 0.24, 0.96)
			bd = col.lerp(Color.WHITE, 0.20 + _resonance_pulse * 0.55)
			if _resonance_pulse > 0.05:
				bg = bg.lerp(col, _resonance_pulse * 0.35)
		elif _locked:
			bg = Color(0.05, 0.06, 0.07, 0.86)
			bd = Color(0.20, 0.19, 0.18, 0.70)
		elif _hovered and _can_shift:
			bg = Color(0.16, 0.19, 0.25, 0.96)
			bd = col
		elif not _can_shift:
			bg = Color(0.03, 0.08, 0.09, 0.82)
			bd = Color(0.24, 0.22, 0.20, 0.72)
		return [bg, bd]

	## 元素徽章：有 PNG 时贴图，缺失（后续三系图标尚未合入）时画同色矢量徽章兜底。
	func _draw_badge(ic: Vector2, isz: float, col: Color) -> void:
		var elem_tex: Texture2D = ArtRegistry.get_element_icon(_elem)
		var dim: bool = _locked or (not _is_active and not _can_shift)
		if elem_tex != null:
			var icon_mod: Color = Color(1.12, 1.12, 1.12, 1.0) if _is_active else (Color(0.42, 0.42, 0.44, 0.60) if _locked else (Color.WHITE if _can_shift else Color(0.55, 0.55, 0.58, 0.72)))
			draw_texture_rect(elem_tex, Rect2(ic - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false, icon_mod)
			return
		var ic_col: Color = col.lerp(Color.WHITE, 0.25) if _is_active else (Color("#4A4740") if dim else col)
		var r: float = isz * 0.42
		draw_circle(ic, r + 1.5, Color(0.02, 0.03, 0.04, 0.90))
		draw_arc(ic, r, 0.0, TAU, 20, ic_col, 1.6, true)
		match _elem:
			"pressure":
				# 三道弧形气浪
				for k: int in range(3):
					var yy: float = ic.y - r * 0.45 + float(k) * r * 0.45
					draw_arc(Vector2(ic.x - r * 0.15, yy), r * 0.55, -0.9, 0.9, 8, ic_col, 1.4, true)
			"radiation":
				# 三叶辐射标
				draw_circle(ic, r * 0.20, ic_col)
				for k2: int in range(3):
					var a0: float = -PI * 0.5 + float(k2) * TAU / 3.0
					draw_arc(ic, r * 0.62, a0 - 0.45, a0 + 0.45, 6, ic_col, r * 0.42, false)
			"biochemical":
				# 双螺旋
				var pts_a: PackedVector2Array = PackedVector2Array()
				var pts_b: PackedVector2Array = PackedVector2Array()
				for k3: int in range(9):
					var u: float = float(k3) / 8.0
					var yv: float = ic.y - r * 0.75 + u * r * 1.5
					pts_a.append(Vector2(ic.x + sin(u * TAU) * r * 0.45, yv))
					pts_b.append(Vector2(ic.x - sin(u * TAU) * r * 0.45, yv))
				draw_polyline(pts_a, ic_col, 1.3, true)
				draw_polyline(pts_b, ic_col, 1.3, true)
			_:
				draw_circle(ic, r * 0.45, ic_col)

	func _draw_lock_glyph(c: Vector2, s: float) -> void:
		var body: Rect2 = Rect2(c.x - s * 0.5, c.y - s * 0.15, s, s * 0.7)
		draw_arc(Vector2(c.x, c.y - s * 0.15), s * 0.32, PI, TAU, 10, Color(0.80, 0.74, 0.62, 0.90), 1.4, true)
		draw_rect(body, Color(0.62, 0.52, 0.36, 0.92))
		draw_circle(Vector2(c.x, c.y + s * 0.18), s * 0.10, Color(0.08, 0.08, 0.08, 0.95))

	func _draw_compact() -> void:
		var w: float = size.x
		var h: float = size.y
		var press_y: float = 1.0 if _pressed else 0.0
		var r: Rect2 = Rect2(1.0, 1.0 + press_y, w - 2.0, h - 3.0)
		var col: Color = UiTheme.element_color(_elem)
		var cols: Array[Color] = _plate_colors(col)
		CommercialUiTheme.draw_chamfered_frame(self, r, cols[1], cols[0], 5.0, false, false, _anim_t)
		# Bottom plasma strip (element colour)
		var strip_a: float = 0.92 if _is_active else (0.55 if (_hovered and _can_shift and not _locked) else (0.08 if _locked else 0.18))
		if _is_active:
			strip_a = 0.78 + 0.22 * sin(_anim_t * 5.0)
		draw_rect(Rect2(r.position.x + 3.0, r.end.y - 4.0, r.size.x - 6.0, 2.5), Color(col.r, col.g, col.b, strip_a))
		var isz: float = minf(18.0, r.size.x - 6.0)
		var ic: Vector2 = Vector2(r.position.x + r.size.x * 0.5, r.position.y + 4.0 + isz * 0.5 + 2.0)
		_draw_badge(ic, isz, col)
		if _locked:
			_draw_lock_glyph(ic + Vector2(isz * 0.32, isz * 0.30), 8.0)
		var font: Font = CommercialUiTheme.get_tactical_font(true)
		var dfont: Font = CommercialUiTheme.get_display_font()
		if font != null:
			var label_col: Color = Color("#FFFDF5") if _is_active else (Color("#526075") if _locked else (Color("#F2F6FC") if _can_shift else Color("#6E7D92")))
			var name_y: float = minf(r.end.y - 7.0, ic.y + isz * 0.5 + 12.0)
			draw_string(font, Vector2(r.position.x, name_y), UiTheme.element_cn(_elem), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 10, label_col)
			if dfont != null:
				draw_string(dfont, Vector2(r.position.x + 3.0, r.position.y + 8.0), _keycap, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(CommercialUiTheme.COL_CYAN_BRIGHT.r, CommercialUiTheme.COL_CYAN_BRIGHT.g, CommercialUiTheme.COL_CYAN_BRIGHT.b, 0.78 if not _locked else 0.35))
			if _is_active:
				draw_circle(Vector2(r.end.x - 4.5, r.position.y + 5.0), 2.2, col.lerp(Color.WHITE, 0.35))
			elif _cost == 0 and _can_shift and not _locked and dfont != null:
				draw_string(dfont, Vector2(r.end.x - 9.0, r.position.y + 8.0), "0", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, CommercialUiTheme.COL_EMERALD)

	func _draw_list() -> void:
		var w: float = size.x
		var h: float = size.y
		var press_y: float = 1.5 if _pressed else 0.0
		var r: Rect2 = Rect2(1.0, 1.0 + press_y, w - 2.0, h - 3.0)
		var col: Color = UiTheme.element_color(_elem)
		var cols: Array[Color] = _plate_colors(col)

		CommercialUiTheme.draw_chamfered_frame(self, r, cols[1], cols[0], 6.0, false, false, _anim_t)

		# Backlit plasma indicator strip on left edge
		var strip_a: float = 0.92 if _is_active else (0.55 if (_hovered and _can_shift) else 0.16)
		if _is_active:
			var pulse: float = 0.78 + 0.22 * sin(_anim_t * 5.0)
			draw_rect(Rect2(r.position.x + 2.0, r.position.y + 3.0, 5.0, r.size.y - 6.0), Color(col.r * 1.35, col.g * 1.35, col.b * 1.35, pulse))
			draw_rect(Rect2(r.position.x + 7.0, r.position.y + 2.0, 26.0, r.size.y - 4.0), Color(col.r, col.g, col.b, 0.16 * pulse))
		else:
			draw_rect(Rect2(r.position.x + 2.0, r.position.y + 3.0, 4.0, r.size.y - 6.0), Color(col.r, col.g, col.b, strip_a))

		# Commercial element badge icon (20x20 mipmapped RGBA) with vector fallback
		var ic: Vector2 = Vector2(r.position.x + 21.0, r.position.y + r.size.y * 0.5)
		_draw_badge(ic, 21.0 if _is_active else 19.0, col)
		if _locked:
			_draw_lock_glyph(ic + Vector2(6.0, 5.0), 8.0)

		# Crisp brass corner rivets on right
		draw_circle(Vector2(r.end.x - 4.0, r.position.y + 4.0), 1.4, Color(0.75, 0.58, 0.34, 0.7))
		draw_circle(Vector2(r.end.x - 4.0, r.end.y - 4.0), 1.4, Color(0.75, 0.58, 0.34, 0.7))

		var font: Font = CommercialUiTheme.get_tactical_font(true)
		var dfont: Font = CommercialUiTheme.get_display_font()
		if font != null:
			var label_col: Color = Color("#FFFDF5") if (_is_active or _can_shift) else Color("#66748A")
			draw_string(font, Vector2(r.position.x + 31.0, r.position.y + r.size.y * 0.5 + 4.0), UiTheme.element_cn(_elem), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, label_col)
			# Small right keycap or cost chip
			var tag: String = "●" if _is_active else ("锁" if _locked else ("0" if _cost == 0 else "%dEP" % _cost))
			var tag_col: Color = col if _is_active else (CommercialUiTheme.COL_EMERALD if (_cost == 0 and _can_shift) else (CommercialUiTheme.COL_ENTROPY_GOLD if _can_shift else Color("#526074")))
			draw_string(dfont if (dfont != null and not _is_active and not _locked) else font, Vector2(r.end.x - 38.0, r.position.y + r.size.y * 0.5 + 4.0), tag, HORIZONTAL_ALIGNMENT_RIGHT, 30.0, 9, tag_col)
			# Tiny corner keycap number
			if dfont != null:
				draw_string(dfont, Vector2(r.position.x + 8.0, r.position.y + 8.5), _keycap, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(CommercialUiTheme.COL_CYAN_BRIGHT.r, CommercialUiTheme.COL_CYAN_BRIGHT.g, CommercialUiTheme.COL_CYAN_BRIGHT.b, 0.72))
