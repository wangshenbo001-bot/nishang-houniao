class_name PrologueTutorialOverlay
extends CanvasLayer
## 序章强制引导层（常见教学关做法）：
##  - 目标位置高亮、其余统一压暗（不是全屏黑）；
##  - 除高亮区域外点击/按键被拦截，玩家只能操作被指引的位置；
##  - 逐步指引（闪烁高亮 + 指向箭头），每步配 418 语音；
##  - 支持多块高亮（如手牌 + 合法目标格）。
##
## 步骤字典字段：
##   text:String              418 的引导文字
##   voice:String             语音 res:// 路径（可缺省；缺省用 418 音色库）
##   holes:Callable|Array     返回 Rect2 / Array[Rect2] 的高亮（屏幕坐标）或直接给数组
##   pad:float                高亮外扩像素（默认 8）
##   wait:String              click | key | both | event | custom | hover
##   keys:Array[int]          触发推进的按键（key / both）
##   allow_keys:Array[int]    允许通过但不推进的按键（移动等）
##   event:String             wait=event 时等待的事件名
##   custom:Callable          wait=custom 时返回 true 推进
##   panel:String             top | bottom | bottom_right（默认 top）
##   on_enter:Callable        进入该步时调用（记录基线）

signal tutorial_finished(sequence_id: String)
signal tutorial_skipped(sequence_id: String)

const DIM_COLOR: Color = Color(0.008, 0.014, 0.022, 0.76)
const HIGHLIGHT: Color = Color("#F0C975")
const HIGHLIGHT_SOFT: Color = Color("#3FE0C8")
const PANEL_WIDTH: float = 520.0
const PANEL_HEIGHT: float = 142.0

var _built: bool = false
var _ui_root: Control = null
var _blockers_root: Control = null
var _frame_layer: Control = null
var _hint_panel: PanelContainer = null
var _avatar_rect: TextureRect = null
var _name_lbl: Label = null
var _text_lbl: Label = null
var _progress_lbl: Label = null
var _skip_btn: Button = null
var _voice_player: AudioStreamPlayer = null

var _blockers: Array[ColorRect] = []
var _dim_rects: Array[Rect2] = []
var _holes: Array[Rect2] = []
var _hover_accum: float = 0.0
var _time: float = 0.0

var _active: bool = false
var _sequence_id: String = ""
var _steps: Array = []
var _step_idx: int = -1
var _speaker_name: String = "418"
var _panel_position: String = "top"


func _ready() -> void:
	if _built:
		return
	layer = 26
	_build()
	visible = false


func _build() -> void:
	_built = true
	_ui_root = Control.new()
	_ui_root.name = "TutorialRoot"
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui_root)

	_blockers_root = Control.new()
	_blockers_root.name = "TutorialDim"
	_blockers_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blockers_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(_blockers_root)

	_frame_layer = Control.new()
	_frame_layer.name = "TutorialFrames"
	_frame_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_layer.draw.connect(_draw_frames)
	_ui_root.add_child(_frame_layer)

	_hint_panel = PanelContainer.new()
	_hint_panel.name = "TutorialHintPanel"
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.020, 0.065, 0.078, 0.97), PrologueTheme.COL_GOLD_BRIGHT, 2, 10, 12, 10)
	)
	_ui_root.add_child(_hint_panel)
	_apply_panel_position("top")

	var hb: HBoxContainer = HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 10)
	_hint_panel.add_child(hb)

	_avatar_rect = TextureRect.new()
	_avatar_rect.custom_minimum_size = Vector2(58.0, 58.0)
	_avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_avatar_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avatar_rect.texture = PrologueTheme.load_avatar("418")
	hb.add_child(_avatar_rect)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 4)
	hb.add_child(vb)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_theme_constant_override("separation", 8)
	vb.add_child(top_hb)

	_name_lbl = Label.new()
	_name_lbl.text = "418"
	_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_name_lbl.add_theme_font_size_override("font_size", 14)
	_name_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	top_hb.add_child(_name_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.text = "引导  1/1"
	_progress_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_lbl.add_theme_font_size_override("font_size", 12)
	_progress_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	top_hb.add_child(_progress_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(sp)

	_skip_btn = Button.new()
	_skip_btn.name = "TutorialSkipButton"
	_skip_btn.text = "跳过教学"
	_skip_btn.focus_mode = Control.FOCUS_NONE
	_skip_btn.add_theme_font_size_override("font_size", 12)
	_skip_btn.pressed.connect(_on_skip_pressed)
	top_hb.add_child(_skip_btn)

	_text_lbl = Label.new()
	_text_lbl.name = "TutorialText"
	_text_lbl.text = ""
	_text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_lbl.add_theme_font_size_override("font_size", 16)
	_text_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_text_lbl)

	GameSettings.ensure_audio_buses()
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "TutorialVoice418"
	_voice_player.bus = GameSettings.BUS_VOICE
	_voice_player.volume_db = -2.0
	add_child(_voice_player)


func _apply_panel_position(pos_name: String) -> void:
	if _hint_panel == null:
		return
	_panel_position = pos_name
	_hint_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	match pos_name:
		"bottom":
			_hint_panel.anchor_left = 0.5
			_hint_panel.anchor_right = 0.5
			_hint_panel.anchor_top = 1.0
			_hint_panel.anchor_bottom = 1.0
			_hint_panel.offset_left = -PANEL_WIDTH * 0.5
			_hint_panel.offset_right = PANEL_WIDTH * 0.5
			_hint_panel.offset_top = -PANEL_HEIGHT - 20.0
			_hint_panel.offset_bottom = -20.0
		"bottom_right":
			_hint_panel.anchor_left = 1.0
			_hint_panel.anchor_right = 1.0
			_hint_panel.anchor_top = 1.0
			_hint_panel.anchor_bottom = 1.0
			_hint_panel.offset_left = -PANEL_WIDTH - 24.0
			_hint_panel.offset_right = -24.0
			_hint_panel.offset_top = -PANEL_HEIGHT - 20.0
			_hint_panel.offset_bottom = -20.0
		"top_right":
			_hint_panel.anchor_left = 1.0
			_hint_panel.anchor_right = 1.0
			_hint_panel.anchor_top = 0.0
			_hint_panel.anchor_bottom = 0.0
			_hint_panel.offset_left = -PANEL_WIDTH - 24.0
			_hint_panel.offset_right = -24.0
			_hint_panel.offset_top = 90.0
			_hint_panel.offset_bottom = 90.0 + PANEL_HEIGHT
		_:
			_hint_panel.anchor_left = 0.5
			_hint_panel.anchor_right = 0.5
			_hint_panel.anchor_top = 0.0
			_hint_panel.anchor_bottom = 0.0
			_hint_panel.offset_left = -PANEL_WIDTH * 0.5
			_hint_panel.offset_right = PANEL_WIDTH * 0.5
			_hint_panel.offset_top = 86.0
			_hint_panel.offset_bottom = 86.0 + PANEL_HEIGHT


func is_active() -> bool:
	return _active


func get_sequence_id() -> String:
	return _sequence_id


func get_step_index() -> int:
	return _step_idx


## 当前步骤是否允许键盘移动（WASD/方向键）。主场景据此决定是否锁住探索角色。
func allows_movement() -> bool:
	if not _active:
		return true
	var allow: Array = _allowed_keys()
	for k: Variant in allow:
		if int(k) in [KEY_A, KEY_D, KEY_W, KEY_S, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			return true
	return false


func start_sequence(seq_id: String, steps: Array, speaker_name: String = "418") -> void:
	if steps.is_empty():
		return
	if not _built:
		_build()
	_sequence_id = seq_id
	_steps = steps
	_speaker_name = speaker_name
	_step_idx = -1
	_hover_accum = 0.0
	_name_lbl.text = _speaker_name
	_hint_panel.visible = true
	visible = true
	_begin_step(0)


func cancel() -> void:
	if not _active and _step_idx < 0:
		visible = false
		return
	_active = false
	_step_idx = -1
	_steps = []
	_holes.clear()
	_dim_rects.clear()
	if _voice_player != null:
		_voice_player.stop()
	visible = false
	queue_free_blockers()
	tutorial_skipped.emit(_sequence_id)


func finish() -> void:
	if not _active:
		return
	_active = false
	_step_idx = -1
	_steps = []
	_holes.clear()
	_dim_rects.clear()
	if _voice_player != null:
		_voice_player.stop()
	visible = false
	queue_free_blockers()
	tutorial_finished.emit(_sequence_id)


func notify_event(event_name: String) -> void:
	if not _active:
		return
	var st: Dictionary = _current_step()
	if str(st.get("wait", "")) == "event" and str(st.get("event", "")) == event_name:
		_advance()


func _current_step() -> Dictionary:
	if _step_idx >= 0 and _step_idx < _steps.size():
		return _steps[_step_idx] as Dictionary
	return {}


func _begin_step(idx: int) -> void:
	_step_idx = idx
	_hover_accum = 0.0
	var st: Dictionary = _current_step()
	if st.is_empty():
		finish()
		return
	_active = true
	visible = true
	_time = 0.0
	_apply_panel_position(str(st.get("panel", "top")))
	_speaker_name = _speaker_name
	_name_lbl.text = _speaker_name
	_text_lbl.text = str(st.get("text", ""))
	_progress_lbl.text = "引导  %d/%d" % [idx + 1, _steps.size()]
	var oe: Variant = st.get("on_enter", null)
	if oe is Callable and (oe as Callable).is_valid():
		(oe as Callable).call()
	_play_voice(str(st.get("voice", "")))
	_refresh_holes(true)


func _play_voice(voice_path: String) -> void:
	if _voice_player == null:
		return
	_voice_player.stop()
	if voice_path == "":
		return
	var stream: AudioStream = null
	if ResourceLoader.exists(voice_path):
		stream = load(voice_path) as AudioStream
	if stream == null:
		var bank_path: String = "res://assets/prologue/voice/banks/418_0.mp3"
		if ResourceLoader.exists(bank_path):
			stream = load(bank_path) as AudioStream
	if stream != null:
		_voice_player.stream = stream
		_voice_player.play()


func _advance() -> void:
	if not _active:
		return
	if _step_idx + 1 >= _steps.size():
		finish()
	else:
		_begin_step(_step_idx + 1)


func _on_skip_pressed() -> void:
	if not _active:
		return
	var sid: String = _sequence_id
	_active = false
	_step_idx = -1
	_steps = []
	_holes.clear()
	_dim_rects.clear()
	if _voice_player != null:
		_voice_player.stop()
	visible = false
	queue_free_blockers()
	tutorial_skipped.emit(sid)


func _allowed_keys() -> Array:
	var st: Dictionary = _current_step()
	var out: Array = []
	for k: Variant in (st.get("allow_keys", []) as Array):
		out.append(int(k))
	if str(st.get("wait", "")) in ["key", "both"]:
		for k2: Variant in (st.get("keys", []) as Array):
			out.append(int(k2))
	return out


func _input(event: InputEvent) -> void:
	if not _active:
		return
	var st: Dictionary = _current_step()
	if st.is_empty():
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if not ke.pressed or ke.echo:
			return
		var kc: int = int(ke.keycode)
		var wait: String = str(st.get("wait", ""))
		if wait in ["key", "both"]:
			var keys: Array = st.get("keys", []) as Array
			for k: Variant in keys:
				if int(k) == kc:
					_advance()
					return
		var allow: Array = _allowed_keys()
		for k2: Variant in allow:
			if int(k2) == kc:
				return
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			return
		if not mb.pressed:
			return
		# 只放行左键优先；右键在引导中会被吞掉（避免误取消）。
		if mb.button_index != MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			return
		var pos: Vector2 = mb.position
		# 引导层自己的“跳过教学”按钮必须可点（它不在高亮区域内）。
		if _skip_btn != null and is_instance_valid(_skip_btn) and _skip_btn.visible and _skip_btn.get_global_rect().has_point(pos):
			return
		if _inside_holes(pos):
			var wait2: String = str(st.get("wait", ""))
			if wait2 == "click" or wait2 == "both":
				_advance()
			return
		get_viewport().set_input_as_handled()
		return


func _current_holes() -> Array[Rect2]:
	var raw: Variant = null
	var st: Dictionary = _current_step()
	if st.has("holes"):
		raw = st.get("holes")
		if raw is Callable and (raw as Callable).is_valid():
			raw = (raw as Callable).call()
	elif st.has("hole"):
		raw = st.get("hole")
		if raw is Callable and (raw as Callable).is_valid():
			raw = (raw as Callable).call()
	var out: Array[Rect2] = []
	if raw is Rect2:
		out.append(raw)
	elif raw is Array:
		for item: Variant in raw:
			if item is Rect2:
				out.append(item)
	var pad: float = float(st.get("pad", 8.0))
	var bounds: Rect2 = Rect2(Vector2.ZERO, _ui_root.get_rect().size)
	var clipped: Array[Rect2] = []
	for r: Rect2 in out:
		if r.size.x <= 0.5 or r.size.y <= 0.5:
			continue
		var grown: Rect2 = r.grow(pad)
		if not grown.intersects(bounds):
			continue
		var c: Rect2 = grown.intersection(bounds)
		if c.size.x > 1.0 and c.size.y > 1.0:
			clipped.append(c)
	return clipped


func _refresh_holes(force: bool = false) -> void:
	var new_holes: Array[Rect2] = _current_holes()
	if not force and _rects_equal(new_holes, _holes):
		return
	_holes = new_holes
	_rebuild_blockers()
	if _frame_layer != null:
		_frame_layer.queue_redraw()


func _rects_equal(a: Array[Rect2], b: Array[Rect2]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in range(a.size()):
		if not a[i].is_equal_approx(b[i]):
			return false
	return true


func _rebuild_blockers() -> void:
	var screen: Rect2 = Rect2(Vector2.ZERO, _ui_root.get_rect().size)
	var dims: Array[Rect2] = _compute_dim_rects(_holes, screen)
	if _rects_equal(dims, _dim_rects):
		return
	_dim_rects = dims
	for r: ColorRect in _blockers:
		if is_instance_valid(r):
			r.queue_free()
	_blockers.clear()
	for r2: Rect2 in dims:
		var cr: ColorRect = ColorRect.new()
		cr.mouse_filter = Control.MOUSE_FILTER_STOP
		cr.color = DIM_COLOR
		cr.position = r2.position
		cr.size = r2.size
		_blockers_root.add_child(cr)
		_blockers.append(cr)


func _compute_dim_rects(holes: Array[Rect2], screen: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var w: float = screen.size.x
	var h: float = screen.size.y
	if w <= 0.0 or h <= 0.0:
		return out
	var ys: Array[float] = [0.0, h]
	for hole: Rect2 in holes:
		ys.append(clampf(hole.position.y, 0.0, h))
		ys.append(clampf(hole.position.y + hole.size.y, 0.0, h))
	ys.sort()
	var uniq: Array[float] = []
	for yv: float in ys:
		if uniq.is_empty() or absf(uniq[uniq.size() - 1] - yv) > 0.01:
			uniq.append(yv)
	for i: int in range(uniq.size() - 1):
		var y0: float = uniq[i]
		var y1: float = uniq[i + 1]
		if y1 - y0 <= 0.01:
			continue
		var spans: Array = []
		for hole2: Rect2 in holes:
			if hole2.position.y < y1 - 0.01 and (hole2.position.y + hole2.size.y) > y0 + 0.01:
				spans.append(Vector2(
					clampf(hole2.position.x, 0.0, w),
					clampf(hole2.position.x + hole2.size.x, 0.0, w)
				))
		spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var cursor: float = 0.0
		for s: Vector2 in spans:
			if s.x > cursor + 0.5:
				out.append(Rect2(cursor, y0, s.x - cursor, y1 - y0))
			cursor = maxf(cursor, s.y)
		if cursor < w - 0.5:
			out.append(Rect2(cursor, y0, w - cursor, y1 - y0))
	return out


func _inside_holes(pos: Vector2) -> bool:
	for r: Rect2 in _holes:
		if r.has_point(pos):
			return true
	return false


func queue_free_blockers() -> void:
	for r: ColorRect in _blockers:
		if is_instance_valid(r):
			r.queue_free()
	_blockers.clear()
	_dim_rects.clear()
	if _frame_layer != null:
		_frame_layer.queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	_refresh_holes(false)
	if _frame_layer != null:
		_frame_layer.queue_redraw()
	var st: Dictionary = _current_step()
	if st.is_empty():
		return
	var wait: String = str(st.get("wait", ""))
	if wait == "custom":
		var c: Variant = st.get("custom", null)
		if c is Callable and (c as Callable).is_valid() and bool((c as Callable).call()):
			_advance()
			return
	if wait == "hover":
		var mp: Vector2 = _ui_root.get_global_mouse_position()
		if _inside_holes(mp):
			_hover_accum += delta
			if _hover_accum >= 0.35:
				_advance()
		else:
			_hover_accum = 0.0


func _draw_frames() -> void:
	if not _active or _frame_layer == null:
		return
	var t: float = _time
	var pulse: float = 0.62 + 0.38 * sin(t * 5.0)
	for r: Rect2 in _holes:
		# 外侧柔光 / 主描边 / 内侧细线
		_frame_layer.draw_rect(r.grow(5.0), Color(HIGHLIGHT_SOFT.r, HIGHLIGHT_SOFT.g, HIGHLIGHT_SOFT.b, 0.14 + 0.10 * pulse), false, 8.0)
		_frame_layer.draw_rect(r, Color(HIGHLIGHT.r, HIGHLIGHT.g, HIGHLIGHT.b, 0.70 + 0.30 * pulse), false, 3.0)
		_frame_layer.draw_rect(r.grow(2.0), Color(1.0, 1.0, 1.0, 0.20 * pulse), false, 1.2)
		_draw_pointer(r, t)
	if _hint_panel != null and _hint_panel.visible:
		# 从提示面板向最近的高亮目标画一条脉动箭头
		if not _holes.is_empty():
			var pr: Rect2 = _hint_panel.get_global_rect()
			var start: Vector2 = Vector2(pr.position.x + pr.size.x * 0.5, pr.position.y + pr.size.y)
			var target: Rect2 = _holes[0]
			for hr: Rect2 in _holes:
				if hr.get_center().distance_to(start) < target.get_center().distance_to(start):
					target = hr
			_draw_arrow(start, target, t)


func _draw_pointer(r: Rect2, t: float) -> void:
	# 目标边缘的小箭头，朝目标方向轻浮动
	var center: Vector2 = r.get_center()
	var screen_center: Vector2 = _ui_root.get_rect().size * 0.5
	var toward: Vector2 = (screen_center - center)
	if toward.length() < 1.0:
		toward = Vector2(0.0, 1.0)
	var dir: Vector2 = toward.normalized()
	var edge_pt: Vector2 = center + dir * maxf(r.size.x, r.size.y) * 0.5
	var bob: float = sin(t * 6.0) * 5.0
	# 三角放在目标外侧，尖端朝目标
	var tip: Vector2 = edge_pt + dir * 5.0
	var base: Vector2 = edge_pt + dir * (28.0 + bob)
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var tri: PackedVector2Array = PackedVector2Array([
		tip, base + perp * 10.0, base - perp * 10.0
	])
	_frame_layer.draw_colored_polygon(tri, Color(HIGHLIGHT.r, HIGHLIGHT.g, HIGHLIGHT.b, 0.92))
	_frame_layer.draw_line(tip, base, Color(HIGHLIGHT.r, HIGHLIGHT.g, HIGHLIGHT.b, 0.55), 2.0)


func _draw_arrow(start: Vector2, target: Rect2, t: float) -> void:
	# 用一条细线 + 箭头三角，明确指向当前高亮
	var tgt: Vector2 = target.get_center()
	var v: Vector2 = tgt - start
	if v.length() < 4.0:
		return
	var dir: Vector2 = v.normalized()
	var d: float = clampf(v.length() - maxf(target.size.x, target.size.y) * 0.35, 0.0, 260.0)
	var pulse: float = 0.55 + 0.45 * sin(t * 4.0)
	var end_pt: Vector2 = start + dir * d
	_frame_layer.draw_line(start, end_pt, Color(HIGHLIGHT.r, HIGHLIGHT.g, HIGHLIGHT.b, 0.35 * pulse), 2.0)
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var head: PackedVector2Array = PackedVector2Array([
		end_pt + dir * 12.0, end_pt + perp * 7.0, end_pt - perp * 7.0
	])
	_frame_layer.draw_colored_polygon(head, Color(HIGHLIGHT.r, HIGHLIGHT.g, HIGHLIGHT.b, 0.85 * pulse))
